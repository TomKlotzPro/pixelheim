"""The live game in Chrome on Windows, its shaders built by Direct3D (WARP, no
graphics card): what each program costs to link, what the pages look like."""
import json, os, time
from playwright.sync_api import sync_playwright

URL = os.environ.get("LOOK_URL", "https://tomklotzpro.github.io/pixelheim/")
SHIM = """(() => { const k = window.kept = {frames: 0, long: [], slow: [], gl: {}, marks: []};
const real = window.requestAnimationFrame.bind(window);
window.requestAnimationFrame = cb => real(t => { const a = performance.now(); cb(t); const m = performance.now() - a; k.frames++; if (m > 200) k.long.push([k.frames, Math.round(m)]); });
const P = WebGL2RenderingContext.prototype;
for (const name of Object.getOwnPropertyNames(P)) { const d = Object.getOwnPropertyDescriptor(P, name); if (typeof d.value !== 'function') continue; const f = d.value;
  P[name] = function (...x) { const a = performance.now(); const r = f.apply(this, x); const m = performance.now() - a; const g = k.gl[name] ||= [0, 0, 0]; g[0]++; g[1] += m; if (m > g[2]) g[2] = m;
    if (name === 'shaderSource') x[0].src = x[1]; if (name === 'attachShader') (x[0].parts ||= []).push(x[1]);
    if (name === 'getProgramParameter' && x[1] === 0x8B82 && !r) k.slow.push(['LINK FAILED', 0, Math.round(a), String(this.getProgramInfoLog(x[0])).slice(0, 900)]);
    if (m > 100) { let who = ''; const pr = x[0] && x[0].parts ? x[0] : null; if (pr) { const src = pr.parts.map(q => q.src || '').sort((u, v) => v.length - u.length)[0]; who = src.length + ' ' + (src.match(/uniform [a-z0-9 ]+ m_[a-z_0-9]+/g) || []).slice(0, 6).map(q => q.split(' ').pop()).join(','); } k.slow.push([name, Math.round(m), Math.round(a), who]); } return r; }; }
})();"""
READ = """() => { const c = document.createElement('canvas').getContext('webgl2'); const e = c && c.getExtension('WEBGL_debug_renderer_info');
return {device: e ? c.getParameter(e.UNMASKED_RENDERER_WEBGL) : '', frames: kept.frames, slow: kept.slow, long: kept.long.slice(0, 40),
gl: Object.entries(kept.gl).map(([n, g]) => [n, g[0], Math.round(g[1]), Math.round(g[2])]).sort((x, y) => y[2] - x[2]).slice(0, 8)}; }"""
RUNS = [
    ("title", None, 150),
    ("road", "-- --screenshot alone --map overworld --at 48,40 --day 3 --hour 11:00 --level 9 --lang en --wait 900", 240),
    ("mine", "-- --screenshot alone --map shafts --at 19,8 --day 3 --hour 11:00 --level 9 --lang en --wait 900", 150),
]
os.makedirs("out", exist_ok=True)
with sync_playwright() as p:
    for name, args, seconds in RUNS:
        b = p.chromium.launch(channel="chrome", headless=True, args=["--mute-audio", "--use-gl=angle", "--use-angle=d3d11-warp", "--ignore-gpu-blocklist", "--enable-gpu"])
        page = b.new_page(viewport={"width": 1280, "height": 720})
        said = []
        page.on("console", lambda m: said.append(m.type + ": " + m.text[:1500]))
        page.add_init_script(SHIM)
        if args:
            page.add_init_script("window.pixelheimArgs = " + json.dumps(args.split()))
        page.goto(URL, wait_until="load", timeout=120000)
        began = time.time()
        for part in range(3):
            page.wait_for_timeout(seconds * 1000 / 3)
            try:
                page.screenshot(path="out/%s_%d.png" % (name, part), timeout=60000)
            except Exception as error:
                print("no picture", str(error)[:200])
        try:
            got = page.evaluate(READ)
        except Exception as error:
            got = {"error": str(error)[:300]}
        got["seconds"] = round(time.time() - began)
        json.dump({**got, "said": said}, open("out/%s.json" % name, "w"), indent=1)
        print("==", name, json.dumps(got)[:6000])
        print("\n".join(line for line in said if "error" in line.lower())[:3000])
        b.close()

"""How the game's own page starts in a Windows browser: when the title shows, how long the page holds still, what the game waits for."""
import functools, http.server, json, os, sys, threading, time
from playwright.sync_api import sync_playwright
MODE = sys.argv[1]
# The page's own building of the shaders, given to Windows too: with the game's extensions and no others (every set but `without`),
# and a few at a time (`steps`: the longest first).
NAMES = ["ANGLE_instanced_arrays", "EXT_clip_control", "EXT_color_buffer_float", "EXT_color_buffer_half_float", "EXT_conservative_depth", "EXT_depth_clamp", "EXT_disjoint_timer_query_webgl2",
    "EXT_float_blend", "EXT_polygon_offset_clamp", "EXT_texture_compression_bptc", "EXT_texture_compression_rgtc", "EXT_texture_filter_anisotropic", "EXT_texture_norm16", "KHR_parallel_shader_compile",
    "NV_shader_noperspective_interpolation", "OES_texture_float_linear", "OVR_multiview2", "WEBGL_blend_func_extended", "WEBGL_clip_cull_distance", "WEBGL_compressed_texture_astc", "WEBGL_compressed_texture_etc",
    "WEBGL_compressed_texture_etc1", "WEBGL_compressed_texture_s3tc", "WEBGL_compressed_texture_s3tc_srgb", "WEBGL_draw_instanced_base_vertex_base_instance", "WEBGL_multi_draw",
    "WEBGL_multi_draw_instanced_base_vertex_base_instance", "WEBGL_polygon_mode"]
def patched(html):
    def sub(a, b):
        nonlocal html
        assert html.count(a) == 1, (a, html.count(a))
        html = html.replace(a, b)
    if MODE == "without": return html
    sub("navigator.userAgentData.platform === 'macOS' && ", "")
    sub("gl.getSupportedExtensions().filter((name) => !/lose_context|debug/.test(name)).forEach((name) => gl.getExtension(name));", "%s.forEach((name) => gl.getExtension(name));" % json.dumps(NAMES))
    if MODE != "same":
        a, z = html.index("\t\tlet left = programs.map("), html.index("}).catch(over);\n") + len("}).catch(over);\n")
        html = html[:a] + "window.lookAtOnce = %d; window.lookOrder = 'longest';\n" % (8 if MODE == "steps8" else 4) + open("tools-look/steps.js").read() + html[z:]
    return html
at = os.path.join("site", "index.html")
html = open(at, encoding="utf-8").read()
if MODE.startswith(("new", "edge")):
    # The new page itself (its engine's settings are the build's own), and the extensions its export now notes.
    import re
    line = re.compile(r"^const GODOT_CONFIG = .*$", re.M); own = line.search(html).group(0)
    html = line.sub(lambda _: own, open("tools-look/page.html", encoding="utf-8").read())
    kept = json.load(open("site/shaders.json", encoding="utf-8")); kept["extensions"] = json.load(open("tools-look/extensions.json")); json.dump(kept, open("site/shaders.json", "w", encoding="utf-8"))
else: html = patched(html)
open(at, "w", encoding="utf-8", newline="\n").write(html)
class Quiet(http.server.SimpleHTTPRequestHandler):
    extensions_map = {**http.server.SimpleHTTPRequestHandler.extensions_map, ".wasm": "application/wasm", ".js": "text/javascript"}
    def log_message(self, *a): pass
site = http.server.ThreadingHTTPServer(("127.0.0.1", 8123), functools.partial(Quiet, directory="site"))
threading.Thread(target=site.serve_forever, daemon=True).start()
SPY = """(() => { const P = WebGL2RenderingContext.prototype; window.asked = []; window.holds = []; window.marks = []; window.made = 0; window.exts = [new Set(), new Set()]; let last = performance.now();
const g = P.getExtension; P.getExtension = function (n) { const r = g.call(this, n); if (r) exts[this.canvas.isConnected ? 0 : 1].add(n); return r; };
const a = P.attachShader, src = P.shaderSource, q = P.getProgramParameter;
P.shaderSource = function (x, y) { x.n = y.length; return src.call(this, x, y); };
P.attachShader = function (p, x) { p.n = Math.max(p.n || 0, x.n); return a.call(this, p, x); };
P.getProgramParameter = function (p, w) { const t = performance.now(), r = q.call(this, p, w), d = performance.now() - t; if (w === this.LINK_STATUS) { if (this.canvas.isConnected) asked.push([Math.round(t), p.n, Math.round(d)]); else window.made = Math.round(t); } return r; };
(function beat() { const n = performance.now(); if (n - last > 100) holds.push([Math.round(last), Math.round(n - last)]); last = n; setTimeout(beat, 4); })();
let kept; Object.defineProperty(window, 'pixelheimShown', {get() { return kept && ((...x) => { marks.push(Math.round(performance.now())); return kept(...x); }); }, set(f) { kept = f; }}); })();"""
ARGS = ["--mute-audio", "--use-gl=angle", "--use-angle=d3d11-warp", "--ignore-gpu-blocklist", "--enable-gpu", "--disable-gpu-watchdog"]
def told(page, name, quiet_s, most_s):
    """Waits until the title shows and nothing more has been asked for in `quiet_s`."""
    began = time.time(); count = -1; since = began
    while time.time() - began < most_s:
        time.sleep(2); n, shown = page.evaluate("[asked.length, marks.length]")
        if n != count: count, since = n, time.time()
        if shown and time.time() - since > quiet_s: break
    asked, holds, marks, made = page.evaluate("[asked, holds, marks, made]")
    at = marks[0] if marks else None
    print("BUILT", json.dumps({"name": name, "title at": at, "made ahead by": made, "programs": len(asked), "the game waited": sum(x[2] for x in asked), "before the title": sum(x[2] for x in asked if at is None or x[0] <= at),
        "longest waits": sorted((x[2] for x in asked), reverse=True)[:5], "holds over 100 ms after the title": len([h for h in holds if at and h[0] >= at]), "in all": sum(h[1] for h in holds if at and h[0] >= at),
        "longest holds": sorted(holds, key=lambda h: -h[1])[:5], "last asked": asked[-1][0] if asked else None}), flush=True)
os.makedirs("out", exist_ok=True)
channel = "msedge" if MODE.startswith("edge") else "chrome"
with sync_playwright() as p:
    for turn in ("first launch", "second launch"):
        b = p.chromium.launch_persistent_context(os.path.abspath("profile"), channel=channel, headless=True, viewport={"width": 1280, "height": 720}, args=ARGS)
        page = b.new_page(); page.set_default_timeout(600000); page.add_init_script(SPY)
        if MODE == "without": page.add_init_script("Object.defineProperty(Navigator.prototype, 'userAgentData', {get() { return undefined; }})")
        page.goto("http://127.0.0.1:8123/index.html", wait_until="commit"); told(page, MODE + ", " + turn, 12, 260)
        page.screenshot(path="out/%s_%s_title.png" % (MODE, turn.split()[0]))
        game, ours, built, took = page.evaluate("[[...exts[0]].sort(), [...exts[1]].sort(), window.built || [], window.builtIn || 0]")
        print("EXTS", json.dumps({"only the game": sorted(set(game) - set(ours)), "only the page": sorted(set(ours) - set(game)), "both": len(set(game) & set(ours))}), flush=True)
        if built: print("STEPS", json.dumps({"in all": round(took), "programs": len(built), "compiling": sum(x[3] for x in built), "asking": sum(x[4] for x in built), "linking": sum(x[5] for x in built), "longest [at, size, start, compile, ask, link]": sorted(built, key=lambda x: -x[5])[:8], "last": sorted(built, key=lambda x: x[2] + x[3] + x[4] + x[5])[-3:]}), flush=True)
        page.add_init_script("window.pixelheimArgs = " + json.dumps("-- --screenshot alone --map overworld --at 48,34 --town-tier 3 --day 3 --hour 11:00 --level 9 --wait 3".split()))
        page.goto("http://127.0.0.1:8123/index.html", wait_until="commit"); told(page, MODE + ", " + turn + ", then the road", 12, 200)
        page.screenshot(path="out/%s_%s_road.png" % (MODE, turn.split()[0]))
        time.sleep(25); print("PROFILE", {d: sum(os.path.getsize(os.path.join(r, f)) for r, _, fs in os.walk(os.path.join("profile", "Default", d)) for f in fs) for d in ("GPUCache", "DawnGraphiteCache", "DawnWebGPUCache")}, [d for d in os.listdir("profile") if "ache" in d], flush=True)
        threading.Timer(30, lambda: os._exit(0)).start() if turn == "second launch" else None
        b.close()
os._exit(0)

"""How the game's own page starts in a Windows browser: when the title shows, how long the page holds still, what the game waits for."""
import functools, http.server, json, os, sys, threading, time
from playwright.sync_api import sync_playwright
MODE = sys.argv[1]
class Quiet(http.server.SimpleHTTPRequestHandler):
    extensions_map = {**http.server.SimpleHTTPRequestHandler.extensions_map, ".wasm": "application/wasm", ".js": "text/javascript"}
    def log_message(self, *a): pass
site = http.server.ThreadingHTTPServer(("127.0.0.1", 8123), functools.partial(Quiet, directory="site"))
threading.Thread(target=site.serve_forever, daemon=True).start()
SPY = """(() => { const P = WebGL2RenderingContext.prototype; window.asked = []; window.holds = []; window.marks = []; window.made = 0; let last = performance.now();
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
channel = "msedge" if MODE == "edge" else "chrome"
with sync_playwright() as p:
    for turn in ("first launch", "second launch"):
        b = p.chromium.launch_persistent_context(os.path.abspath("profile"), channel=channel, headless=True, viewport={"width": 1280, "height": 720}, args=ARGS)
        page = b.new_page(); page.set_default_timeout(600000); page.add_init_script(SPY)
        if MODE == "without": page.add_init_script("Object.defineProperty(Navigator.prototype, 'userAgentData', {get() { return undefined; }})")
        page.goto("http://127.0.0.1:8123/index.html", wait_until="commit"); told(page, MODE + ", " + turn, 12, 260)
        page.screenshot(path="out/%s_%s_title.png" % (MODE, turn.split()[0]))
        page.add_init_script("window.pixelheimArgs = " + json.dumps("-- --screenshot alone --map overworld --at 48,34 --town-tier 3 --day 3 --hour 11:00 --level 9 --wait 3".split()))
        page.goto("http://127.0.0.1:8123/index.html", wait_until="commit"); told(page, MODE + ", " + turn + ", then the road", 12, 200)
        page.screenshot(path="out/%s_%s_road.png" % (MODE, turn.split()[0]))
        time.sleep(25); print("PROFILE", {d: sum(os.path.getsize(os.path.join(r, f)) for r, _, fs in os.walk(os.path.join("profile", "Default", d)) for f in fs) for d in ("GPUCache", "DawnGraphiteCache", "DawnWebGPUCache")}, [d for d in os.listdir("profile") if "ache" in d], flush=True)
        threading.Timer(30, lambda: os._exit(0)).start() if turn == "second launch" else None
        b.close()
os._exit(0)

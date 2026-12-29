"""How long the page takes to build the shaders on Windows, so many at a time: lab.py AT_ONCE ORDER. The game itself never starts."""
import functools, http.server, json, os, sys, tempfile, threading, time
from playwright.sync_api import sync_playwright
AT_ONCE, ORDER = int(sys.argv[1]), sys.argv[2]
src = open("tools-look/look.py", encoding="utf-8").read(); MODE = "steps"
space = {"json": json, "MODE": MODE}
exec(src[src.index("NAMES = ["):src.index('at = os.path.join("site"')], space)
spy = src[src.index('SPY = """') + len('SPY = """'):]; spy = spy[:spy.index('"""')]
page_text = space["patched"](open("site/index.html", encoding="utf-8").read())
page_text = page_text.replace("window.lookAtOnce = 4; window.lookOrder = 'longest';", "window.lookAtOnce = %d; window.lookOrder = '%s';" % (AT_ONCE, ORDER))
page_text = page_text.replace("engine.start = () => shaders.then(() => start.call(engine));", "engine.start = () => new Promise(() => {});")
assert "new Promise(() => {})" in page_text
class Quiet(http.server.SimpleHTTPRequestHandler):
    extensions_map = {**http.server.SimpleHTTPRequestHandler.extensions_map, ".wasm": "application/wasm", ".js": "text/javascript"}
    def do_GET(self):
        if not self.path.endswith("/lab.html"): return super().do_GET()
        body = page_text.encode(); self.send_response(200); self.send_header("Content-Type", "text/html; charset=utf-8"); self.send_header("Content-Length", str(len(body))); self.end_headers(); self.wfile.write(body)
    def log_message(self, *a): pass
site = http.server.ThreadingHTTPServer(("127.0.0.1", 0), functools.partial(Quiet, directory="site"))
threading.Thread(target=site.serve_forever, daemon=True).start()
ARGS = ["--mute-audio", "--use-gl=angle", "--use-angle=d3d11-warp", "--ignore-gpu-blocklist", "--enable-gpu", "--disable-gpu-watchdog"]
with sync_playwright() as p:
    b = p.chromium.launch_persistent_context(tempfile.mkdtemp(), channel="chrome", headless=True, viewport={"width": 1280, "height": 720}, args=ARGS)
    page = b.new_page(); page.set_default_timeout(300000); page.add_init_script(spy)
    page.goto("http://127.0.0.1:%d/lab.html" % site.server_address[1], wait_until="commit"); began = time.time()
    while time.time() - began < 170:
        time.sleep(1)
        try:
            if page.evaluate("!!window.builtIn"): break
        except Exception as wrong: print("LAB lost the page:", str(wrong)[:120], flush=True)
    built, took, holds, cores = page.evaluate("[window.built || [], window.builtIn || 0, holds, navigator.hardwareConcurrency]")
    print("LAB", json.dumps({"at once": AT_ONCE, "order": ORDER, "cores": cores, "in all": round(took / 1000, 1), "built": len(built), "linking": round(sum(x[5] for x in built) / 1000), "longest": [[x[0], round(x[5] / 1000, 1)] for x in sorted(built, key=lambda x: -x[5])[:6]],
        "holds over 1 s": [[round(h[0] / 1000, 1), round(h[1] / 1000, 1)] for h in holds if h[1] > 1000]}), flush=True)
os.system("taskkill /IM chrome.exe /F > NUL 2>&1" if os.name == "nt" else "true"); os._exit(0)

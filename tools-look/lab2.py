"""How long the finished page takes to build the shaders on Windows and how long it stands still: lab2.py AT_ONCE one|two. The game itself never starts.
one: a program is linked as soon as its shaders are given; two: once they are compiled."""
import functools, http.server, json, os, re, sys, tempfile, threading, time
from playwright.sync_api import sync_playwright
AT_ONCE, PHASES = int(sys.argv[1]), sys.argv[2]
src = open("tools-look/look.py", encoding="utf-8").read()
spy = src[src.index('SPY = """') + len('SPY = """'):]; spy = spy[:spy.index('"""')]
line = re.compile(r"^const GODOT_CONFIG = .*$", re.M); own = line.search(open("site/index.html", encoding="utf-8").read()).group(0)
page_text = line.sub(lambda _: own, open("tools-look/page.html", encoding="utf-8").read())
def sub(a, b):
    global page_text
    assert page_text.count(a) == 1, (a, page_text.count(a)); page_text = page_text.replace(a, b)
if AT_ONCE: sub("const AT_ONCE = 8;", "const AT_ONCE = %d;" % AT_ONCE)
sub("engine.start = () => shaders.then(() => start.call(engine));", "engine.start = () => new Promise(() => {}); shaders.then(() => { window.builtIn = performance.now(); });")
if PHASES == "two":
    sub("\t\t\tgl.linkProgram(program);\n\t\t\treturn program;\n", "\t\t\treturn program;\n")
    sub("\t\t\t\tif (!gl.getProgramParameter(program, ahead.COMPLETION_STATUS_KHR)) {\n\t\t\t\t\treturn true;\n\t\t\t\t}\n",
        "\t\t\t\tif (!program.linking) {\n\t\t\t\t\tif (gl.getAttachedShaders(program).every((shader) => gl.getShaderParameter(shader, ahead.COMPLETION_STATUS_KHR))) {\n\t\t\t\t\t\tgl.linkProgram(program); program.linking = true;\n\t\t\t\t\t}\n\t\t\t\t\treturn true;\n\t\t\t\t}\n"
        "\t\t\t\tif (!gl.getProgramParameter(program, ahead.COMPLETION_STATUS_KHR)) {\n\t\t\t\t\treturn true;\n\t\t\t\t}\n")
kept = json.load(open("site/shaders.json", encoding="utf-8")); kept["extensions"] = json.load(open("tools-look/extensions.json")); json.dump(kept, open("site/shaders.json", "w", encoding="utf-8"))
class Quiet(http.server.SimpleHTTPRequestHandler):
    extensions_map = {**http.server.SimpleHTTPRequestHandler.extensions_map, ".wasm": "application/wasm", ".js": "text/javascript"}
    def do_GET(self):
        if not self.path.endswith("/lab.html"): return super().do_GET()
        body = page_text.encode(); self.send_response(200); self.send_header("Content-Type", "text/html; charset=utf-8"); self.send_header("Content-Length", str(len(body))); self.end_headers(); self.wfile.write(body)
    def log_message(self, *a): pass
site = http.server.ThreadingHTTPServer(("127.0.0.1", 0), functools.partial(Quiet, directory="site"))
threading.Thread(target=site.serve_forever, daemon=True).start()
ARGS = ["--mute-audio", "--use-gl=angle", "--use-angle=d3d11-warp", "--ignore-gpu-blocklist", "--enable-gpu", "--disable-gpu-watchdog"]
TRACED = len(sys.argv) > 3
def longest(events):
    """What the page's and the graphics process's own threads were doing whenever one thing took them long."""
    names = {(e["pid"], e["tid"]): e["args"]["name"] for e in events if e.get("ph") == "M" and e.get("name") == "thread_name"}
    first = min(e["ts"] for e in events if e.get("ts"))
    open_, out = {}, []
    for e in sorted((e for e in events if e.get("ph") in "XBE" and "ts" in e), key=lambda e: e["ts"]):
        who = (e["pid"], e["tid"])
        if e["ph"] == "B": open_.setdefault(who, []).append(e)
        elif e["ph"] == "E":
            if open_.get(who): was = open_[who].pop(); out.append((who, was, e["ts"] - was["ts"]))
        else: out.append((who, e, e.get("dur", 0)))
    for who, e, took in sorted(out, key=lambda x: x[1]["ts"]):
        thread = names.get(who, "?")
        if took > 700000 and not thread.startswith("ThreadPool") and "Watchdog" not in thread:
            print("TRACE", round((e["ts"] - first) / 1e6, 2), round(took / 1e6, 2), thread, e.get("cat", "")[:30], e["name"], json.dumps(e.get("args", {}))[:160], flush=True)
with sync_playwright() as p:
    b = p.chromium.launch_persistent_context(tempfile.mkdtemp(), channel="chrome", headless=True, viewport={"width": 1280, "height": 720}, args=ARGS if os.name == "nt" else ["--mute-audio", "--use-angle=metal", "--enable-gpu", "--ignore-gpu-blocklist"])
    page = b.new_page(); page.set_default_timeout(300000); page.add_init_script(spy)
    if TRACED:
        cdp = b.new_cdp_session(page); done = []
        cdp.on("Tracing.tracingComplete", lambda e: done.append(e))
        cdp.send("Tracing.start", {"transferMode": "ReturnAsStream", "traceConfig": {"recordMode": "recordUntilFull", "includedCategories": ["gpu", "gpu.angle", "toplevel", "blink", "cc", "viz", "devtools.timeline", "v8", "v8.wasm", "ipc", "base", "disabled-by-default-gpu.service"]}})
    page.goto("http://127.0.0.1:%d/lab.html" % site.server_address[1], wait_until="commit"); began = time.time()
    if TRACED:
        page.wait_for_timeout(18000); cdp.send("Tracing.end")
        while not done: page.wait_for_timeout(200)
        text = []
        while True:
            part = cdp.send("IO.read", {"handle": done[0]["stream"], "size": 4000000}); text.append(part["data"])
            if part.get("eof"): break
        longest(json.loads("".join(text))["traceEvents"])
    while time.time() - began < 170:
        time.sleep(1)
        if page.evaluate("!!window.builtIn"): break
    took, holds, cores = page.evaluate("[window.builtIn || 0, holds, navigator.hardwareConcurrency]")
    print("LAB", json.dumps({"at once": AT_ONCE, "phases": PHASES, "cores": cores, "in all": round(took / 1000, 1), "holds over half a second": [[round(h[0] / 1000, 1), round(h[1] / 1000, 1)] for h in holds if h[1] > 500]}), flush=True)
os.system("taskkill /IM chrome.exe /F > NUL 2>&1" if os.name == "nt" else "true"); os._exit(0)

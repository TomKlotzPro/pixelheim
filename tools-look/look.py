"""Which programs Chrome on Windows keeps from one launch to the next, and what the game's own look like there."""
import json, os, sys, time, hashlib
from playwright.sync_api import sync_playwright
exec(open("tools-look/build.py").read())
ARGS = ["--mute-audio", "--use-gl=angle", "--use-angle=d3d11-warp", "--ignore-gpu-blocklist", "--enable-gpu", "--disable-gpu-watchdog"]
def say(got): print("BUILT", json.dumps(got), flush=True)
os.makedirs("out", exist_ok=True)
with sync_playwright() as p:
    if sys.argv[1] == "keep":
        rows = json.load(open("tools-look/sets/keep.json"))
        for turn in ("first", "second", "third"):
            b = p.chromium.launch_persistent_context(os.path.abspath("profile"), channel="chrome", headless=True, args=ARGS)
            page = b.new_page(); page.set_default_timeout(600000); page.goto("about:blank")
            for one in rows:
                got = page.evaluate(BUILD, one); got.pop("hlsl", ""); got["log"] = ""; got["name"] = turn + " " + one["name"]; say(got)
            time.sleep(20); b.close()
    else:
        SHIM = """(() => { const P = WebGL2RenderingContext.prototype; window.programs = []; const s = P.shaderSource, a = P.attachShader, l = P.linkProgram;
        P.shaderSource = function (x, y) { x.src = y; x.kind = this.getShaderParameter(x, this.SHADER_TYPE) === this.VERTEX_SHADER ? 'v' : 'f'; return s.call(this, x, y); };
        P.attachShader = function (p, x) { (p.parts ||= {})[x.kind] = x.src; return a.call(this, p, x); };
        P.linkProgram = function (p) { programs.push({v: p.parts.v, f: p.parts.f}); return l.call(this, p); }; })();"""
        b = p.chromium.launch(channel="chrome", headless=True, args=ARGS); page = b.new_page(viewport={"width": 1280, "height": 720}); page.add_init_script(SHIM)
        page.goto("https://tomklotzpro.github.io/pixelheim/", wait_until="load", timeout=120000); page.wait_for_timeout(110000); page.set_default_timeout(300000)
        got = page.evaluate("programs"); info = page.evaluate("(() => { const g = document.createElement('canvas').getContext('webgl2'); return [g.getParameter(g.MAX_UNIFORM_BLOCK_SIZE), g.getParameter(g.MAX_TEXTURE_IMAGE_UNITS), g.getParameter(g.MAX_VERTEX_UNIFORM_BLOCKS)]; })()")
        json.dump(got, open("out/programs.json", "w")); say({"name": "dump", "front": len(got), "link": 1, "linked": True, "log": "", "info": info}); print("INFO", info); b.close()

"""Whether programs built ahead, in the background, spare the game's own building of them (Chrome on Windows, Direct3D's compiler)."""
import json, os, sys, time
from playwright.sync_api import sync_playwright
BUILD = """async ([rows, mark]) => { const gl = document.createElement('canvas').getContext('webgl2'); const par = gl.getExtension('KHR_parallel_shader_compile');
let worst = 0, last = performance.now(), on = true; (function tick() { const n = performance.now(); worst = Math.max(worst, n - last); last = n; if (on) setTimeout(tick, 5); })();
const t = performance.now(); const live = rows.map(p => { const made = (kind, src) => { const s = gl.createShader(kind); gl.shaderSource(s, src + mark); gl.compileShader(s); return s; };
const prog = gl.createProgram(); gl.attachShader(prog, made(gl.VERTEX_SHADER, p.v)); gl.attachShader(prog, made(gl.FRAGMENT_SHADER, p.f)); for (const [i, n] of p.at) gl.bindAttribLocation(prog, i, n); gl.linkProgram(prog); return [prog, p.f.length]; });
const asked = performance.now() - t; const done = []; while (live.length) { await new Promise(r => setTimeout(r, 20)); for (const x of live.slice()) if (!par || gl.getProgramParameter(x[0], 0x91B1)) { done.push([x[1], gl.getProgramParameter(x[0], gl.LINK_STATUS), Math.round(performance.now() - t)]); live.splice(live.indexOf(x), 1); } }
on = false; return {par: !!par, asked: Math.round(asked), all: Math.round(performance.now() - t), longestFreeze: Math.round(worst), firsts: done.slice(0, 4), lasts: done.slice(-5)}; }"""
ARGS = ["--use-gl=angle", "--use-angle=d3d11-warp", "--ignore-gpu-blocklist", "--enable-gpu", "--disable-gpu-watchdog"]
rows = json.load(open("tools-look/sets/all.json"))
def say(name, got): print("BUILT", json.dumps({"name": name, **got}), flush=True)
with sync_playwright() as p:
    where = os.path.abspath("profile")
    for turn in ("first launch", "second launch"):
        b = p.chromium.launch_persistent_context(where, channel="chrome", headless=True, args=ARGS)
        page = b.new_page(); page.set_default_timeout(600000); page.goto("about:blank")
        say(turn + ", all at once", page.evaluate(BUILD, [rows, ""]))
        say(turn + ", again in another canvas", page.evaluate(BUILD, [rows, ""]))
        page.close(); page = b.new_page(); page.set_default_timeout(600000); page.goto("about:blank")
        say(turn + ", again in another page", page.evaluate(BUILD, [rows, ""]))
        time.sleep(5); b.close()

"""Programs of the game built by Chrome on Windows (ANGLE, Direct3D's compiler):
how long each takes, and what ANGLE handed on."""
import json, os, sys, time
from playwright.sync_api import sync_playwright
BUILD = """async p => { const gl = window.gl ||= document.createElement('canvas').getContext('webgl2'); gl.getExtension('KHR_parallel_shader_compile');
const made = (kind, src) => { const s = gl.createShader(kind); gl.shaderSource(s, src); gl.compileShader(s); return s; };
let t = performance.now(); const v = made(gl.VERTEX_SHADER, p.v), f = made(gl.FRAGMENT_SHADER, p.f); const ok = gl.getShaderParameter(f, gl.COMPILE_STATUS) && gl.getShaderParameter(v, gl.COMPILE_STATUS);
const front = performance.now() - t; if (!ok) return {name: p.name, failed: gl.getShaderInfoLog(f).slice(0, 1500)};
const prog = gl.createProgram(); gl.attachShader(prog, v); gl.attachShader(prog, f); for (const [i, n] of p.at) gl.bindAttribLocation(prog, i, n);
t = performance.now(); gl.linkProgram(prog); while (!gl.getProgramParameter(prog, 0x91B1)) await new Promise(r => setTimeout(r, 15)); const linked = gl.getProgramParameter(prog, gl.LINK_STATUS);
const link = performance.now() - t; const d = gl.getExtension('WEBGL_debug_shaders');
return {name: p.name, front: Math.round(front), link: Math.round(link), linked, log: linked ? '' : String(gl.getProgramInfoLog(prog)).slice(0, 1500), hlsl: p.keep && d ? d.getTranslatedShaderSource(f) : ''}; }"""
os.makedirs("out", exist_ok=True)
which = sys.argv[1]
with sync_playwright() as p:
    for one in json.load(open("tools-look/sets/%s.json" % which)):
        b = p.chromium.launch(channel="chrome", headless=True, args=["--use-gl=angle", "--use-angle=d3d11-warp", "--ignore-gpu-blocklist", "--enable-gpu", "--disable-gpu-watchdog"])
        page = b.new_page(); page.set_default_timeout(400000); page.goto("about:blank")
        try: got = page.evaluate(BUILD, one)
        except Exception as error: got = {"name": one["name"], "error": str(error)[:400]}
        hlsl = got.pop("hlsl", "")
        if hlsl: open("out/%s.hlsl" % one["name"], "w", encoding="utf-8").write(hlsl)
        print("BUILT", json.dumps(got), flush=True)
        b.close()

#!/usr/bin/env python3
"""The sources of every shader the web export asks a browser to build, kept
beside it (shaders.json): web/shell.html has the browser build them in the
background while the game arrives, and the game then finds them made. Without
it each is built as it is first asked for, the page frozen: up to a minute of
that on Windows, whose browsers go through Direct3D's slow compiler.

    python3 godot/tools/web_shaders.py godot/export/web

It opens the export in a headless Chrome of its own (CHROME: another one than
the usual), where ShaderWarm asks for them all from the title's first frames.
Each is given to that browser as an empty one, so it takes seconds on any
machine. Run it after each export: the sources must be the game's to the letter.
"""
import functools
import http.server
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import threading

CHROME = os.environ.get("CHROME") or shutil.which("google-chrome") or "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
WAIT_S = 240
# How many the engine builds before its first picture and the game's list
# after it (ShaderWarm), at the least: fewer means the list never ran.
FEWEST = 100
# What the game's sources say of the machine they run on: the page puts its own.
LIGHTS = re.compile(r"^#define MAX_LIGHTS \d+$", re.M)
YOURS = "#define MAX_LIGHTS ?"
# Put before the page's own scripts: what is asked for is noted, and an empty
# shader built in its place; once no more has come for a while, all are sent.
SPY = """<script>(() => {
	const GL = WebGL2RenderingContext.prototype, asked = new Map(), {shaderSource, attachShader, linkProgram} = GL;
	let quiet = 0;
	GL.shaderSource = function (shader, source) {
		shader.source = source;
		shader.kind = this.getShaderParameter(shader, this.SHADER_TYPE) === this.VERTEX_SHADER ? 'v' : 'f';
		shaderSource.call(this, shader, '#version 300 es\\nprecision highp float;' + (shader.kind === 'v' ? 'void main() { gl_Position = vec4(0.0); }' : 'out vec4 ink; void main() { ink = vec4(0.0); }'));
	};
	GL.attachShader = function (program, shader) {
		program[shader.kind] = shader.source;
		attachShader.call(this, program, shader);
	};
	GL.linkProgram = function (program) {
		const {v, f} = program;
		asked.set(v + f, {v, f});
		quiet = 0;
		linkProgram.call(this, program);
	};
	requestAnimationFrame(function look() {
		if (asked.size < FEWEST || quiet++ < 150) {
			requestAnimationFrame(look);
		} else {
			fetch('shaders', {method: 'POST', body: JSON.stringify([...asked.values()])});
		}
	});
})();</script>"""


def packed(programs):
    """Their sources cut at the blank lines, each piece once: they share most."""
    pieces = {}

    def cut(source):
        return [pieces.setdefault(piece, len(pieces)) for piece in LIGHTS.sub(YOURS, source).split("\n\n")]

    return {"programs": [[cut(one["v"]), cut(one["f"])] for one in programs], "pieces": list(pieces)}


def asked_by(export):
    """The programs the game in `export` asks for, in its order."""
    came, got = threading.Event(), []

    class Site(http.server.SimpleHTTPRequestHandler):
        extensions_map = {**http.server.SimpleHTTPRequestHandler.extensions_map, ".wasm": "application/wasm"}

        def do_GET(self):
            if self.path != "/":
                super().do_GET()
                return
            with open(os.path.join(export, "index.html"), encoding="utf-8") as page:
                body = page.read().replace("<head>", "<head>" + SPY.replace("FEWEST", str(FEWEST)), 1).encode()
            self.send_response(200)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)

        def do_POST(self):
            got.extend(json.loads(self.rfile.read(int(self.headers["Content-Length"]))))
            self.send_response(204)
            self.end_headers()
            came.set()

        def log_message(self, *args):
            pass

    site = http.server.ThreadingHTTPServer(("127.0.0.1", 0), functools.partial(Site, directory=export))
    threading.Thread(target=site.serve_forever, daemon=True).start()
    profile = tempfile.mkdtemp()
    chrome = subprocess.Popen(
        [CHROME, "--headless=new", "--user-data-dir=" + profile, "--no-first-run", "--mute-audio", "--window-size=640,360",
         "--use-angle=swiftshader", "--enable-unsafe-swiftshader", "http://127.0.0.1:%d/" % site.server_address[1]],
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    came.wait(WAIT_S)
    chrome.terminate()
    chrome.wait()
    shutil.rmtree(profile, ignore_errors=True)
    site.shutdown()
    return got


def main():
    export = os.path.abspath(sys.argv[1])
    programs = asked_by(export)
    if not programs:
        raise SystemExit("web_shaders.py: the game in %s never came to its title, or never asked for its shaders" % export)
    with open(os.path.join(export, "shaders.json"), "w", encoding="utf-8") as kept:
        json.dump(packed(programs), kept, separators=(",", ":"))
    print("web_shaders.py: %d shaders kept" % len(programs))


if __name__ == "__main__":
    main()

"""The real game played unseen, one move at a time (PIX-423): an agent's
hands on the web build in headless Chrome, for playtests.

    play.py start [--port N] [--dir D] [--lang xx] [--role r --level n] [--map id --at x,y] [--export D] [--kbps N]
    play.py keys "right:1.2, e, esc"      # held 1.2 s, tapped, tapped; its answer lists the stutters
    play.py point "click 640,360; wait .4"  # the mouse; with start --touch, a finger too
    play.py look [--out D]                # a screenshot and what the game knows, as JSON
    play.py stop

`start` leaves a small daemon on the port (8642, or the next free one; give
each its own --port when several start at once; the other commands take
--port too). It serves godot/export/web as web_perf.py does and opens it in
headless Chrome, muted, on a fresh profile in the session's folder that
`stop` throws away with its saves. Without options it is a plain launch
from the title, as a new player sees it; --role, --level, --map and --at
start a harness run's throwaway hero with those presets instead (`fight`
always `hurt`, never `kill`), the game's command line then:
--fixed-fps 60 -- --screenshot play --lang fr --role mage --level 5 --map overworld --at 93,33

The game runs only during a command: between commands the page gives the
engine no frames at all (the shim below; scripts/play_bridge.gd says when a
command is done), so thinking costs it nothing, and stepped at 60 a frame
is a sixtieth of a second however slowly Chrome draws it. A key is a Godot
key name (e, esc, enter, space, up, right, shift, 1, R...); `a+b` holds keys
together, `name:s` holds for s seconds (else a tap), `wait:s` waits.
`point` takes moves apart by `;`, in the page's pixels: `move x,y`, `click x,y`,
`right x,y`, `drag x,y x2,y2`, `wheel x,y dy`, `wait s`; for a finger `tap x,y`,
`hold x,y s`, `swipe x,y x2,y2`. `--view 844x390 --scale 3 --touch` is a phone.
`keys` also says how the frames went (the stutters a player feels,
2026-12-04): `frames`, the `worst` one's ms, and `long`, each frame over
LONG_MS with what the browser did for the game in it (`did`: calls and the
ms inside them by kind - `shader` with the shaders compiled, `programs`
linked, `audio` buffers made and their seconds, `audioCopy`, `texture`
uploads, `readPixels`, `save`, `fetched` files, `memoryGrown`); `between`
is the page's own work since the frame before (a pack landing). What the game
copies (a hero's code from Saves, the pause menu's "Report a problem") is kept:
`look` puts it in copied.txt beside its picture and says so. `--export`
plays another build's export (main's beside a branch's), `--kbps` holds the
page's downloads back so the audio packs land mid-play.
Needs the export (with the private art copied in) and Playwright for Python
in a venv, run with the venv's python:

    mkdir -p godot/export/web && godot --headless --path godot --export-release Web export/web/index.html
    godot --headless --audio-driver Dummy --path godot -s tools/audio_packs.gd   # with the paid audio installed (PIX-518)
    python3 -m venv /tmp/pw && /tmp/pw/bin/pip install playwright==1.56.0
    /tmp/pw/bin/python godot/tools/play.py start --dir /tmp/play
"""
import argparse
import functools
import http.server
import json
import os
import re
import shutil
import signal
import socket
import subprocess
import sys
import tempfile
import threading
import time
import urllib.error
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
EXPORT = os.path.join(HERE, "..", "export", "web")
FIRST_PORT = 8642
# A session nobody has spoken to this long shuts itself, Chrome and all.
IDLE_S = 30 * 60
# The printed state's `text` keeps to about this many characters (PIX-435).
TEXT_CAP = 2000
# The headless Chrome's WebGL warnings play.py counts apart from `errors`
# (PIX-435): INVALID_OPERATION on bindBuffer and the like, and the line
# saying it stops repeating them.
WEBGL_NOISE = ("INVALID_OPERATION", "GL_INVALID", "WebGL: too many errors")
# What PaidArt.error says (scripts/paid_art.gd): the game refused to start.
NO_PACKS = "needs its paid packs"
# What the harness says of a few keys, as Godot names them.
ALIASES = {"esc": "Escape", "pgup": "PageUp", "pgdn": "PageDown"}
# A frame this long is a stutter a player feels (a 60 Hz frame is 16.7): `keys` lists each.
LONG_MS = 20
# Before the page's own scripts: the game's command line, the first command
# (a plain launch's second to boot into), the frames held back while a
# command isn't running, and each frame timed with what the browser did in it.
SHIM = """
window.pixelheimArgs = %s;
(() => {
  const raf = window.requestAnimationFrame.bind(window);
  let held = [];
  const play = window.pixelheimPlay = {command: %s, state: null, frozen: false, long: [], frames: 0, worst: 0, did: {}, thaw() {
    play.frozen = false;
    thawed = true;
    const ready = held;
    held = [];
    ready.forEach((callback) => raf(callback));
  }};
  // What the browser did for the game since the last frame ended, by kind:
  // calls and the ms inside them (a call that only starts work counts 0 ms).
  let did = {}, ended = 0, thawed = true, number = 0;
  const note = (kind, ms, what) => {
    for (const into of [did, play.did]) {
      const entry = into[kind] = into[kind] || {n: 0, ms: 0};
      entry.n += 1;
      entry.ms += ms;
      if (what) (entry.what = entry.what || []).push(what);
    }
  };
  const timed = (owner, name, kind, what) => {
    const real = owner && owner[name];
    if (!real) return;
    owner[name] = function (...args) {
      const began = performance.now();
      try {
        return real.apply(this, args);
      } finally {
        note(kind, performance.now() - began, what && what.apply(this, args));
      }
    };
  };
  const gl = window.WebGL2RenderingContext && WebGL2RenderingContext.prototype;
  // A shader's compile and link land in the call that first asks how it went;
  // which shader: its own uniforms (the game's are m_<name>) and the variant's defines.
  const sources = new WeakMap();
  const source = gl && gl.shaderSource;
  if (source) gl.shaderSource = function (shader, text) {
    sources.set(shader, text);
    return source.call(this, shader, text);
  };
  const named = (shader) => {
    const text = sources.get(shader) || "";
    const own = [...new Set((text.match(/uniform [^;]*? m_\\w+/g) || []).map((line) => line.split(" m_").pop()))].slice(-5);
    const defines = (text.match(/#define [A-Z_]+/g) || []).map((line) => line.slice(8)).slice(0, 5);
    return (own.join("+") || "engine") + ":" + defines.join("+");
  };
  timed(gl, "compileShader", "shader", named);
  for (const name of ["linkProgram", "getShaderParameter", "getProgramParameter", "getUniformLocation", "getProgramInfoLog"]) timed(gl, name, "shader");
  timed(gl, "linkProgram", "programs");
  for (const name of ["texImage2D", "texSubImage2D", "texStorage2D", "compressedTexImage2D"]) timed(gl, name, "texture");
  timed(gl, "readPixels", "readPixels");
  const audio = window.BaseAudioContext && BaseAudioContext.prototype;
  timed(audio, "createBuffer", "audio", (channels, length, rate) => Math.round(length / rate * 10) / 10 + " s");
  timed(audio, "decodeAudioData", "audioDecode");
  // The engine copies a sound's whole buffer each time it plays: read out, then written to the new one.
  timed(window.AudioBuffer && AudioBuffer.prototype, "getChannelData", "audioCopy");
  timed(window.AudioBuffer && AudioBuffer.prototype, "copyToChannel", "audioCopy");
  timed(window.IDBObjectStore && IDBObjectStore.prototype, "put", "save");
  const grow = WebAssembly.Memory.prototype.grow;
  WebAssembly.Memory.prototype.grow = function (pages) {
    play.heap = this;
    return grow.call(this, pages);
  };
  timed(WebAssembly.Memory.prototype, "grow", "memoryGrown");
  // What the game copied last: a hero's code, a problem's note (`look` puts it in a file).
  if (navigator.clipboard) navigator.clipboard.writeText = (text) => Promise.resolve(void (play.copied = text));
  const fetched = window.fetch.bind(window);
  window.fetch = (...args) => fetched(...args).then((answer) => {
    note("fetched", 0, String(args[0] && args[0].url || args[0]).split("/").pop());
    return answer;
  });
  window.requestAnimationFrame = (callback) => {
    const frame = (time) => {
      const began = performance.now();
      const gap = thawed ? 0 : began - ended;
      thawed = false;
      number += 1;
      callback(time);
      ended = performance.now();
      play.frames += 1;
      play.worst = Math.max(play.worst, ended - began);
      // `between`: the page's own work since the frame before (a pack landing, a decode's callback).
      if (ended - began > %d || gap > %d) play.long.push({ms: Math.round((ended - began) * 10) / 10, between: Math.round(gap * 10) / 10, frame: number, did});
      did = {};
    };
    if (!play.frozen) return raf(frame);
    held.push(frame);
    return 0;
  };
})();
"""


def parse_keys(text):
    """`"right:1.2, e+up, wait:2"` as the bridge's steps: the keys pressed
    together and the seconds held (None: a tap)."""
    steps = []
    for part in text.split(","):
        part = part.strip()
        if not part:
            continue
        name, _, seconds = part.partition(":")
        if seconds:
            try:
                seconds = float(seconds)
            except ValueError:
                raise ValueError("%r: the time is seconds, as right:1.5" % part)
            if seconds < 0:
                raise ValueError("%r: a time can't be negative" % part)
        else:
            seconds = None
        names = [ALIASES.get(key.strip().lower(), key.strip()) for key in name.split("+")]
        if names == ["wait"]:
            if seconds is None:
                raise ValueError("wait takes its seconds, as wait:2")
            names = []
        elif "" in names:
            raise ValueError("%r: a key has no name" % part)
        steps.append({"keys": names, "seconds": seconds})
    if not steps:
        raise ValueError("no keys given")
    return steps


# What a mouse or a finger does, and how many numbers it takes: where, then
# where to, how far or how long.
POINTS = {"move": 2, "click": 2, "right": 2, "drag": 4, "wheel": 3, "tap": 2, "hold": 3, "swipe": 4, "wait": 1}


def parse_point(text):
    """`"click 640,360; drag 10,10 200,10; wait .4"` as [name, numbers...] each."""
    steps = []
    for part in filter(None, (part.strip() for part in text.split(";"))):
        name, *numbers = part.replace(",", " ").split()
        if len(numbers) != POINTS.get(name):
            raise ValueError("%r: a move and its numbers, one of %s" % (part, ", ".join("%s (%d)" % one for one in POINTS.items())))
        steps.append([name, *map(float, numbers)])
    if not steps:
        raise ValueError("no move given")
    return steps


def view(text):
    """`1280x720` as [1280, 720]."""
    width, height = map(int, text.split("x"))
    return [width, height]


def game_args(options):
    """The game's command line for `start`: a plain launch, or with presets
    a harness run's (scripts/harness_flags.txt) that `play` keeps up."""
    presets = []
    for flag, value in (("--role", options.role), ("--level", options.level), ("--map", options.map), ("--at", options.at)):
        if value is not None:
            presets += [flag, str(value)]
    more = (options.flags or "").split()
    if "kill" in more:
        raise SystemExit("no kill: it swings for up to five minutes of play, through your own keys; fight with yours")
    # A playtest's fighter is hit, dodges and can fall: the harness's is untouchable without `hurt`.
    if "fight" in more and "hurt" not in more:
        more.append("hurt")
    presets += more
    flags = (["--screenshot", "play"] + (["--lang", options.lang] if options.lang else []) + presets) if presets else ["play"]
    return ["--fixed-fps", "60", "--"] + flags


def free_port(first=FIRST_PORT):
    for port in range(first, first + 100):
        with socket.socket() as probe:
            # As the daemon's server binds: a session just stopped leaves its port free, not taken.
            probe.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
            try:
                probe.bind(("127.0.0.1", port))
                return port
            except OSError:
                continue
    raise SystemExit("no free port from %d" % first)


def parser():
    top = argparse.ArgumentParser(prog="play.py", description=__doc__.split("\n\n")[0])
    commands = top.add_subparsers(dest="command", required=True)
    start = commands.add_parser("start", help="open the game and leave it waiting")
    start.add_argument("--port", type=int, help="the session's port (default: %d or the next free one)" % FIRST_PORT)
    start.add_argument("--dir", help="the session's folder: its screenshots, log and Chrome profile (default: a new temp folder)")
    start.add_argument("--lang", help="the game's language (en, fr): the browser's, and a harness run's --lang")
    start.add_argument("--role", help="a new hero of that role (a harness preset)")
    start.add_argument("--level", type=int, help="a hero of that level (a harness preset)")
    start.add_argument("--map", help="start on that map's spawn (a harness preset)")
    start.add_argument("--at", help="x,y: stand the hero on that cell (a harness preset)")
    start.add_argument("--flags", help='more harness flags, as "fight --foe orc --foe-distance 3" (scripts/harness_flags.txt)')
    start.add_argument("--export", default=EXPORT, help="the web export's folder (default: godot/export/web)")
    start.add_argument("--kbps", type=int, help="the page's downloads held to this many kilobits a second (the audio packs then land mid-play)")
    point = commands.add_parser("point", help="the mouse's or a finger's moves, the game running only meanwhile")
    point.add_argument("moves", help='as "click 640,360; wheel 900,400 300; tap 80,650; wait .4"')
    look = commands.add_parser("look", help="a screenshot and the game's state, as JSON")
    look.add_argument("--out", help="the folder the screenshot goes to (default: the session's)")
    keys = commands.add_parser("keys", help="press and hold keys, the game running only meanwhile")
    keys.add_argument("keys", help='as "right:1.2, e, esc, up+left:0.5, wait:2"')
    commands.add_parser("stop", help="close the game, Chrome and the daemon")
    serve = commands.add_parser("serve", help=argparse.SUPPRESS)
    serve.add_argument("--dir", required=True)
    serve.add_argument("--lang")
    serve.add_argument("--args", required=True)
    serve.add_argument("--export", default=EXPORT)
    serve.add_argument("--kbps", type=int)
    for command in (start, serve):
        command.add_argument("--view", type=view, default=[1280, 720], help="the page's size, as 844x390 (default: 1280x720)")
        command.add_argument("--scale", type=float, default=1, help="a screen's pixels to the page's one (a phone's 3)")
        command.add_argument("--touch", action="store_true", help="a screen a finger touches")
    for command in (look, keys, point, commands.choices["stop"], serve):
        command.add_argument("--port", type=int, default=FIRST_PORT, help="the session's port (default: %d)" % FIRST_PORT)
    return top


def call(port, request, timeout=600):
    """One command to the session on `port`, its JSON answer."""
    body = json.dumps(request).encode()
    try:
        with urllib.request.urlopen("http://127.0.0.1:%d/" % port, body, timeout=timeout) as answer:
            return json.load(answer)
    except (ConnectionError, urllib.error.URLError) as error:
        raise SystemExit("no session on port %d (play.py start): %s" % (port, error))


def start(options):
    args = game_args(options)
    if not os.path.exists(os.path.join(options.export, "index.html")):
        raise SystemExit("no web export in %s: mkdir -p godot/export/web && godot --headless --path godot --export-release Web export/web/index.html, then (paid audio installed) godot --headless --audio-driver Dummy --path godot -s tools/audio_packs.gd" % options.export)
    port = options.port or free_port()
    if options.port and free_port(port) != port:
        raise SystemExit("port %d is taken" % port)
    folder = os.path.abspath(options.dir or tempfile.mkdtemp(prefix="pixelheim-play-"))
    os.makedirs(folder, exist_ok=True)
    log = os.path.join(folder, "daemon.log")
    with open(log, "w") as out:
        daemon = subprocess.Popen(
            [sys.executable, os.path.abspath(__file__), "serve", "--port", str(port), "--dir", folder,
             "--lang", options.lang or "", "--args", json.dumps(args), "--export", os.path.abspath(options.export),
             "--view", "%dx%d" % tuple(options.view), "--scale", str(options.scale)]
            + (["--kbps", str(options.kbps)] if options.kbps else []) + (["--touch"] if options.touch else []),
            stdout=out, stderr=subprocess.STDOUT, stdin=subprocess.DEVNULL, start_new_session=True)
    # The daemon binds its port at once and answers once the game has booted: is it this one?
    for _ in range(300):
        if daemon.poll() is not None:
            break
        try:
            answer = call(port, {"command": "hello"})
        except SystemExit:
            time.sleep(0.2)
            continue
        # Two starts at once can both find the same port free: the other one's game isn't ours.
        if answer.get("pid") != daemon.pid:
            daemon.terminate()
            raise SystemExit("port %d answers another session: give each session its own --port" % port)
        print(json.dumps({"port": port, "dir": folder, **call(port, {"command": "look"})}, ensure_ascii=False))
        return
    with open(log) as out:
        sys.stderr.write(out.read()[-3000:])
    if daemon.poll() is None:
        daemon.terminate()
    raise SystemExit("the session didn't start (its log: %s)" % log)


def gone(pid, timeout_s=30, what="the session"):
    """Until the daemon (or Chrome) has gone; its whole group killed past the timeout."""
    for _ in range(timeout_s * 10):
        try:
            os.kill(pid, 0)
        except ProcessLookupError:
            return
        time.sleep(0.1)
    sys.stderr.write("%s didn't close in %d s: killed\n" % (what, timeout_s))
    os.killpg(pid, signal.SIGKILL)


def capped(state):
    """The state with `text` kept to about TEXT_CAP characters, saying what
    was cut (What's new open once printed 340 KB)."""
    text = state.get("text") or []
    total = sum(map(len, text))
    if total <= TEXT_CAP:
        return state
    kept, room = [], TEXT_CAP
    for line in text:
        if room <= 0:
            break
        kept.append(line[:room])
        room -= len(line)
    return {**state, "text": kept + ["[%d more characters cut]" % (total - TEXT_CAP)]}


def forget(profile):
    """The session's Chrome profile deleted, its saves with it; Chrome's
    last helpers may still be writing as it goes: until it's gone."""
    for _ in range(50):
        shutil.rmtree(profile, ignore_errors=True)
        if not os.path.exists(profile):
            return
        time.sleep(0.1)


class Quiet(http.server.SimpleHTTPRequestHandler):
    extensions_map = {**http.server.SimpleHTTPRequestHandler.extensions_map, ".wasm": "application/wasm"}

    def log_message(self, *args):
        pass


class Session:
    """The daemon's side: the page, and what it said since the last look."""

    def __init__(self, page, folder):
        self.page = page
        self.folder = folder
        self.said = []
        self.webgl = 0
        self.looks = 0
        self.done = False
        page.on("console", lambda message: self.heard("%s: %s" % (message.type, message.text))
                if message.type in ("error", "warning") else None)
        page.on("pageerror", lambda error: self.said.append("pageerror: %s" % error))

    def heard(self, line):
        # The headless Chrome's software WebGL complains of the engine's
        # buffers, dozens a look in the burning village: counted apart. Only
        # that noise: a lost context or no WebGL2 is the game's to report.
        if any(noise in line for noise in WEBGL_NOISE):
            self.webgl += 1
        else:
            self.said.append(line)

    def state(self):
        return capped(json.loads(self.page.evaluate("window.pixelheimPlay.state")))

    def wait(self, timeout_s):
        """Until the bridge has answered the command and frozen the page."""
        self.page.wait_for_function("window.pixelheimPlay.frozen", polling=100, timeout=timeout_s * 1000)
        return self.state()

    def boot(self, timeout_s):
        """Until the game is up, or has said it can't start (PaidArt, PIX-558:
        an export without the paid packs never brings the bridge up)."""
        for _ in range(timeout_s):
            try:
                return self.wait(1)
            except Exception:  # not yet: what has the page said?
                refused = [line for line in self.said if NO_PACKS in line]
                if refused:
                    self.page.screenshot(path=os.path.join(self.folder, "boot-error.png"))
                    raise SystemExit(refused[0])
        return self.wait(1)

    def run(self, steps):
        """The page let go until the bridge has done `steps`, then frozen again."""
        self.page.evaluate("(command) => { window.pixelheimPlay.command = command; window.pixelheimPlay.thaw(); }", json.dumps(steps))
        return self.wait(60 + 20 * sum(step["seconds"] or 0.1 for step in steps))

    def point(self, steps):
        """The mouse's or a finger's moves, the game running a little between
        the parts of each: it sees a press, then a release."""
        mouse, cdp, state = self.page.mouse, self.page.context.new_cdp_session(self.page), {}
        go = lambda seconds: self.run([{"keys": [], "seconds": seconds}])
        finger = lambda kind, *at: cdp.send("Input.dispatchTouchEvent", {
            "type": kind, "touchPoints": [{"x": at[0], "y": at[1], "id": 1}] if at else []})
        for name, *n in steps:
            if name == "wait":
                state = go(n[0])
                continue
            touch, button = name in ("tap", "hold", "swipe"), "right" if name == "right" else "left"
            if not touch:
                mouse.move(*n[:2])
                go(0.05)
            if name == "wheel":
                for _ in range(max(1, int(abs(n[2]) // 100))):
                    mouse.wheel(0, 100 if n[2] > 0 else -100)
                    go(0.05)
            elif name != "move":
                finger("touchStart", *n[:2]) if touch else mouse.down(button=button)
                go(n[2] if name == "hold" else 0.06)
                for i in range(1, 9) if len(n) == 4 else []:
                    at = n[0] + (n[2] - n[0]) * i / 8, n[1] + (n[3] - n[1]) * i / 8
                    finger("touchMove", *at) if touch else mouse.move(*at)
                    go(0.03)
                finger("touchEnd") if touch else mouse.up(button=button)
            state = go(0.4 if name == "swipe" else 0.2)
        return state

    def answer(self, request):
        command = request["command"]
        if command in ("keys", "point"):
            state = (self.run if command == "keys" else self.point)(request["steps"])
            # The command's frames, and each over LONG_MS with what the browser did in it.
            return {**state, **self.page.evaluate(
                "(() => { const p = window.pixelheimPlay, out = {frames: p.frames, worst: Math.round(p.worst * 10) / 10, did: p.did, long: p.long};"
                " p.frames = 0; p.worst = 0; p.did = {}; p.long = []; return out; })()")}
        if command == "look":
            self.looks += 1
            folder = request.get("out") or self.folder
            os.makedirs(folder, exist_ok=True)
            shot = os.path.abspath(os.path.join(folder, "look-%03d.png" % self.looks))
            self.page.screenshot(path=shot)
            # Each line once, with how often it came (an error a frame would bury the rest).
            counted = {}
            for line in self.said:
                counted[line] = counted.get(line, 0) + 1
            self.said = []
            webgl, self.webgl = self.webgl, 0
            copied = self.page.evaluate("window.pixelheimPlay.copied")
            if copied:
                with open(os.path.join(folder, "copied.txt"), "w") as file:
                    file.write(copied)
            return {"shot": shot, **self.state(), "errors": [line if n == 1 else "%s (x%d)" % (line, n) for line, n in counted.items()],
                    "heapMB": self.page.evaluate("window.pixelheimPlay.heap ? Math.round(window.pixelheimPlay.heap.buffer.byteLength / 1048576) : 0"),
                    "webgl": webgl, **({"copied": os.path.abspath(file.name)} if copied else {})}
        if command == "hello":  # `start`'s: whose session it is (the pid every answer carries)
            return {}
        if command == "stop":
            self.done = True
            return {"stopped": True, "profile": os.path.join(self.folder, "chrome-profile")}
        return {"error": "no command %s" % command}


def serve(options):
    """The daemon: the export served, Chrome on it, commands answered on the
    port until `stop` (or IDLE_S of silence)."""
    from playwright.sync_api import sync_playwright  # only here: the tests import this file

    signal.signal(signal.SIGTERM, lambda *_: sys.exit(0))
    session = None

    class Control(http.server.BaseHTTPRequestHandler):
        def do_POST(self):
            request = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
            try:
                answer = session.answer(request)
            except Exception as error:  # the game hung or Chrome went: say so, keep serving
                answer = {"error": str(error).split("\n")[0], "errors": session.said[-20:]}
            # Whose answer it is: `start` checks it's its own daemon's, `stop` waits for it to go.
            answer["pid"] = os.getpid()
            body = json.dumps(answer, ensure_ascii=False).encode()
            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)

        def log_message(self, *args):
            pass

    control = http.server.HTTPServer(("127.0.0.1", options.port), Control)
    files = http.server.ThreadingHTTPServer(("127.0.0.1", 0), functools.partial(Quiet, directory=options.export))
    threading.Thread(target=files.serve_forever, daemon=True).start()
    profile = os.path.join(options.dir, "chrome-profile")
    shutil.rmtree(profile, ignore_errors=True)
    try:
        with sync_playwright() as playwright:
            # Unseen and unheard, uncapped frames, WebGL in software where there's no GPU.
            context = playwright.chromium.launch_persistent_context(
                profile, channel="chrome", headless=True, viewport={"width": options.view[0], "height": options.view[1]},
                device_scale_factor=options.scale, has_touch=options.touch,
                locale=options.lang or "en-US",
                args=["--mute-audio", "--disable-frame-rate-limit", "--disable-gpu-vsync", "--enable-unsafe-swiftshader"])
            # Nothing played here leaves the laptop: the pause menu's « Write to us »
            # posts a real letter to a real box.
            context.route(re.compile(r"(http|ws)s?://(?!127\.0\.0\.1:)"), lambda route: route.abort())
            page = context.pages[0] if context.pages else context.new_page()
            session = Session(page, options.dir)
            # A plain launch boots a second; a harness run's first look is its
            # hand-over itself (PIX-435: a second more and a fight's foe had closed in).
            boot = json.dumps([] if "--screenshot" in json.loads(options.args) else [{"keys": [], "seconds": 1}])
            if options.kbps:
                context.new_cdp_session(page).send("Network.emulateNetworkConditions", {
                    "offline": False, "latency": 40, "downloadThroughput": options.kbps * 125, "uploadThroughput": -1})
            page.add_init_script(SHIM % (options.args, json.dumps(boot), LONG_MS, LONG_MS))
            page.goto("http://127.0.0.1:%d/index.html" % files.server_address[1])
            try:
                session.boot(300)
            except Exception:
                print("\n".join(session.said[-30:]), flush=True)  # what the page said, into daemon.log
                raise
            # The page's loading picture fades in its own time (web/shell.html), not the game's.
            page.wait_for_function("!document.getElementById('status')", polling=100, timeout=15000)
            print("ready on port %d" % options.port, flush=True)
            # Chrome's pid, as the lock in its profile names it ("host-pid").
            chrome = int(os.readlink(os.path.join(profile, "SingletonLock")).rpartition("-")[2])
            control.timeout = IDLE_S
            control.handle_timeout = lambda: setattr(session, "done", True)
            while not session.done:
                control.handle_request()
            # Not context.close(), nor leaving Playwright: both wait for Chrome's
            # output to close, and the GoogleUpdater Chrome wakes now and then
            # holds it open long after Chrome has gone (PIX-435: `stop` took
            # 30 s). Chrome closed, its profile gone, the driver goes with us.
            try:
                os.kill(chrome, signal.SIGTERM)
            except ProcessLookupError:  # it crashed: still forget and go
                pass
            gone(chrome, 10, "Chrome")
            forget(profile)
            os.killpg(0, signal.SIGKILL)
    finally:
        files.shutdown()
        control.server_close()
        forget(profile)


def main(argv=None):
    options = parser().parse_args(argv)
    if options.command == "start":
        start(options)
    elif options.command == "serve":
        serve(options)
    else:
        request = {"command": options.command}
        if options.command in ("keys", "point"):
            try:
                request["steps"] = parse_keys(options.keys) if options.command == "keys" else parse_point(options.moves)
            except ValueError as error:
                raise SystemExit(str(error))
        if options.command == "look" and options.out:
            request["out"] = os.path.abspath(options.out)
        answer = call(options.port, request)
        if options.command == "stop":
            gone(answer["pid"])
            # A daemon killed or fallen on the way out left the profile behind: its Chrome has gone with it.
            forget(answer["profile"])
        print(json.dumps(answer, ensure_ascii=False))
        if "error" in answer:
            sys.exit(1)


if __name__ == "__main__":
    main()

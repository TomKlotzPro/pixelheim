"""The web build measured (PIX-361): serves a web export, opens it in
headless Chrome with a harness command line (the page's
window.pixelheimArgs, which web/shell.html hands the engine), and reads the
numbers the harness leaves on the page (window.pixelheimPerf).

The export is single-threaded, so it needs no COOP/COEP headers: it is
served as GitHub Pages serves it, the .wasm as application/wasm. Chrome's
frame rate is uncapped and the run stepped (--fixed-fps 60, as flows.sh's),
so frames run back to back and cpu= is what a frame costs, as headless on
the desktop. Needs Playwright for Python and Google Chrome (no browser
download):

    godot --headless --path godot --export-release Web export/web/index.html
    godot --headless --audio-driver Dummy --path godot -s tools/audio_packs.gd   # with the paid audio installed (PIX-518)
    python3 -m venv /tmp/pw && /tmp/pw/bin/pip install playwright==1.56.0
    /tmp/pw/bin/python godot/tools/web_perf.py [--out web-perf.json]
"""
import argparse
import functools
import http.server
import json
import os
import sys
import threading
import time

EXPORT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "export", "web")
# The desktop's cpu-night and cpu-line flows (flows.d/cost.txt), with PerfProbe's
# sample and the crossing's frames, and cpu-town's City at night, where the
# lamps cast shadows beside the lantern (PIX-490); and that City under a
# thunderstorm (PIX-491: the rain, the wet ground and its puddles), then
# with a flash held, the bolt's light casting every frame, as no storm
# ever does for more than a few. Light relief (PIX-528): the Reach's and
# the City's nights with it on, and again with it off (`-flat`), so its cost
# reads off one run. Saltmere's coast at night, its lighthouse and the
# jetty's lamps lit (PIX-532: the sea's foam), its foes felled (PIX-603: the
# night's packs felled the hero within the run, and it measured the inn he
# woke in). The City at night with the
# relief off and the lights' rim held back too (`town-norim`, PIX-531), so
# the rim's cost reads off `town-flat`. The sea cave with the Tin Lantern
# (`cave`, PIX-547: its larger pool underground). The busiest places after
# v0.420-v0.428 (PIX-603): the line into the Deepwood walked at night, then
# the frames standing past it (`reach`); the line into Saltmere, whose camps
# are the longest to plan (`shore`); the Mirefen's reed beds in the wind
# (`reeds`); a pack of wolves hunting the hero under the Deepwood's crowns,
# the trees open round each (`hunt`); the City's square at dusk, its lamps
# lighting (`square`); `coast` has the lighthouse's beam; the desktop's
# cpu-fight, a pack of goblins felled, with its blows' juice and with Reduce
# motion, which holds the shake, the hit stop and the flashes back (`fight`,
# `fight-still`); and the painted title (`title`).
# The City's square at a festival's noon, the sun's rim on everyone, and
# without it (`noon`, `noon-norim`). The hero's first house on a night of
# storm, the most of its yard showing round it (`room`). The Frostgate at
# sunrise, its drifts, its lake and its trodden road (`snow`).
# test_harness_flags reads these lines.
RUNS = {
    "storm": "--fixed-fps 60 -- --screenshot --map town --town-tier 4 night storm cpu perf --wait 2 --shot user://web_perf.png",
    "strike": "--fixed-fps 60 -- --screenshot --map town --town-tier 4 night storm --strike held cpu perf --wait 2 --shot user://web_perf.png",
    "night": "--fixed-fps 60 -- --screenshot --map overworld night --relief on cpu perf --wait 2 --shot user://web_perf.png",
    "night-flat": "--fixed-fps 60 -- --screenshot --map overworld night --relief off cpu perf --wait 2 --shot user://web_perf.png",
    "town": "--fixed-fps 60 -- --screenshot --map town --town-tier 4 night --relief on cpu perf --wait 2 --shot user://web_perf.png",
    "ashes": "--fixed-fps 60 -- --screenshot --prologue 4 cpu perf --wait 2 --shot user://web_perf.png",
    "town-flat": "--fixed-fps 60 -- --screenshot --map town --town-tier 4 night --relief off cpu perf --wait 2 --shot user://web_perf.png",
    "town-norim": "--fixed-fps 60 -- --screenshot --map town --town-tier 4 night --relief off --rim off cpu perf --wait 2 --shot user://web_perf.png",
    "noon": "--fixed-fps 60 -- --screenshot --map town --town-tier 4 --at 40,24 --hour 12:00 festival cpu perf --wait 2 --shot user://web_perf.png",
    "noon-norim": "--fixed-fps 60 -- --screenshot --map town --town-tier 4 --at 40,24 --hour 12:00 festival --rim off cpu perf --wait 2 --shot user://web_perf.png",
    "line": "--fixed-fps 60 -- --screenshot --map overworld --at 93,33 seamless --walk r,r,r cpu crossing --wait 1 --shot user://web_perf.png",
    "cave": "--fixed-fps 60 -- --screenshot --map seacave handlantern --relief on cpu perf --wait 2 --shot user://web_perf.png",
    "reach": "--fixed-fps 60 -- --screenshot --map overworld --hour 22:00 --at 93,33 seamless --walk r,r,r cpu crossing perf --wait 1 --shot user://web_perf.png",
    "shore": "--fixed-fps 60 -- --screenshot --map overworld --seen maren_tin --at 16,61 seamless --walk d,d,d cpu crossing --wait 1 --shot user://web_perf.png",
    "reeds": "--fixed-fps 60 -- --screenshot --map mirefen --at 30,20 cpu perf --wait 2 --shot user://web_perf.png",
    "hunt": "--fixed-fps 60 -- --screenshot --map deepwood fight pack --foe wolf cpu perf --wait 2 --shot user://web_perf.png",
    "square": "--fixed-fps 60 -- --screenshot --map town --town-tier 4 --at 40,24 --hour 19:30 cpu perf --wait 2 --shot user://web_perf.png",
    "fight": "--fixed-fps 60 -- --screenshot --role ranger --level 10 cpu fight kill pack --foe goblin perf --shot user://web_perf.png",
    "fight-still": "--fixed-fps 60 -- --screenshot --role ranger --level 10 still cpu fight kill pack --foe goblin perf --shot user://web_perf.png",
    "room": "--fixed-fps 60 -- --screenshot --map town_house --house-tier 1 night storm cpu perf --wait 2 --shot user://web_perf.png",
    "snow": "--fixed-fps 60 -- --screenshot --map frostgate --at 31,20 --hour 06:36 clear cpu perf --wait 2 --shot user://web_perf.png",
    "title": "--fixed-fps 60 -- --screenshot title cpu perf --wait 2 --shot user://web_perf.png",
    "coast": "--fixed-fps 60 -- --screenshot --map saltmere --routes saltmere:7 --at 33,27 --hour 23:00 clear cpu perf --wait 2 --shot user://web_perf.png",
}


class Quiet(http.server.SimpleHTTPRequestHandler):
    extensions_map = {**http.server.SimpleHTTPRequestHandler.extensions_map, ".wasm": "application/wasm"}

    def log_message(self, *args):
        pass


def measure(browser, url, args, timeout_s):
    """One harness run on the page: its numbers, timed from the page's load."""
    page = browser.new_page(viewport={"width": 1280, "height": 720})
    said = []
    page.on("console", lambda message: said.append(message.text))
    page.add_init_script("window.pixelheimArgs = " + json.dumps(args.split()))
    began = time.monotonic()
    try:
        page.goto(url)
        page.wait_for_function("window.pixelheimPerf", timeout=timeout_s * 1000)
        # The loading screen hands over to the game (PIX-517): gone by now.
        if page.evaluate("!!document.getElementById('status')"):
            raise SystemExit("the loading screen never left (window.pixelheimShown)")
    except Exception:
        print("\n".join(said[-30:]), file=sys.stderr)
        raise
    # A shader the browser refuses draws nothing there, and the numbers look fine.
    refused = [line for line in said if "linking failed" in line or "compilation failed" in line or "SHADER ERROR" in line]
    if refused:
        raise SystemExit("the browser refused %d shaders:\n%s" % (len(refused), refused[0][:2000]))
    numbers = page.evaluate("window.pixelheimPerf")
    numbers["seconds"] = round(time.monotonic() - began, 1)
    # The crossing's own lines (its longest frames, what the maps beside did when), for --out.
    numbers["crossing"] = [line for line in said if line.startswith("CROSSING")]
    page.close()
    return numbers


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("export", nargs="?", default=EXPORT, help="the web export's folder")
    parser.add_argument("--out", help="write the numbers here as JSON")
    parser.add_argument("--only", help="just these runs, a comma between")
    parser.add_argument("--timeout", type=int, default=240, help="seconds a run may take")
    options = parser.parse_args()
    from playwright.sync_api import sync_playwright  # only here: the tests import this file

    server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), functools.partial(Quiet, directory=options.export))
    threading.Thread(target=server.serve_forever, daemon=True).start()
    url = "http://127.0.0.1:%d/index.html" % server.server_address[1]
    with sync_playwright() as playwright:
        # Uncapped frames; WebGL in software where there's no GPU (CI).
        browser = playwright.chromium.launch(channel="chrome", args=[
            "--disable-frame-rate-limit", "--disable-gpu-vsync", "--enable-unsafe-swiftshader"])
        result = {"chrome": browser.version, "runs": {}}
        for name, args in RUNS.items():
            if options.only and name not in options.only.split(","):
                continue
            numbers = measure(browser, url, args, options.timeout)
            result["runs"][name] = numbers
            print("WEB %s: map=%s cpu=%s frames=%s %ss | %s" % (
                name, numbers["map"], numbers["cpu"], numbers["frames"] or "-", numbers["seconds"], numbers["perf"] or "-"))
        browser.close()
    server.shutdown()
    if options.out:
        with open(options.out, "w") as out:
            json.dump(result, out, indent=1)


if __name__ == "__main__":
    main()

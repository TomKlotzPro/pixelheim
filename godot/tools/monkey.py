#!/usr/bin/env python3
"""Somebody who presses everything (scripts/monkey.gd), let loose from every start, and what they found summed up by cause.

    python3 tools/monkey.py OUT                                # every start, one seed, a minute of play each
    python3 tools/monkey.py OUT city king --seeds 1-5 --seconds 600
    python3 tools/monkey.py OUT --with "--lang fr large"       # those words added to each start
    python3 tools/monkey.py OUT --flows night --seconds 20     # from where each flow with that tag ends (all: every flow)
    python3 tools/monkey.py OUT --flows all --every 10         # every tenth of them, others with another seed
    python3 tools/monkey.py OUT letter.save --seeds 1-9        # from a save: a file, such as a player's letter carries
    python3 tools/monkey.py OUT --fps 8                        # a machine that stutters: several keys and ticks in one frame
    python3 tools/monkey.py --list

A run is one Godot, unseen and unheard, in a home folder of its own (OUT/home), so no save of the player's is read or
written; what each said is OUT/<start>-<seed>.txt. A seed is the same run every time. -j 3 runs three at a time.
"""
import argparse
import collections
import concurrent.futures
import os
import re
import shlex
import subprocess
import sys
import time

import flows

GODOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
# What every start has: a player's seasons, foes that bite, slots with room for another hero.
ALWAYS = "--calendar hurt --slots res://test/fixtures/slots_room"
SAVES = "--load res://test/fixtures/alpha/%s.save"
CITY = "--town-tier 4 --house-tier 4 --level 20 --purse 20000 --settlers loras,tomas,mira,wren,iva,mirelle,serra,fenn --routes all --savings 6000"
CROWNED = CITY + " --seen crowned,crown:king,guard:captain,guard:twins,guard:nan,guard:john --pet dog:2:fawn:Biscuit --day 30"
ROLES = ("warrior", "mage", "ranger", "cleric", "paladin", "rogue", "necromancer")
# Where a hero of each level has business, and who they are there, so the seven classes all fight.
PLACES = {
    "overworld": 4, "deepwood": 6, "mirefen": 7, "blackiron": 8, "saltmere": 10, "offing": 11, "mountain_road": 12, "greyhold": 13, "frostgate": 14,
    "glass_slope": 15, "observatory": 15, "morvax_forge": 18, "summit": 20, "keep": 20,
    "seacave": 9, "seacave_galleries": 9, "seacave_grotto": 10, "shafts": 10, "shafts_gallery": 11, "shafts_blackseam": 12, "cellars": 13, "cellars_crypt": 13,
    "cellars_hall": 14, "icecave": 15, "icecave_lake": 15, "icecave_glass": 16, "vault_1": 20, "vault_2": 21, "vault_3": 22, "vault_4": 23, "vault_5": 24, "mine_heart": 18,
}
STARTS = {
    "title": "title", "launch": "title launch",
    **{"ash-%d" % beat: "--prologue %d --role %s" % (beat, ROLES[beat % 7]) for beat in range(1, 10)},
    "first-day": "--map town --town-tier 0 --day 1",
    "first-quests": "--map town --town-tier 0 --day 1 --role mage --seen maren_tin",
    "inn": "--map town --town-tier 0 --built the_inn --day 2 --seen maren_tin --delivered slime_trouble",
    "hamlet": "--map town --town-tier 1 --house-tier 1 --level 5 --purse 2000 --day 4",
    "village": "--map town --town-tier 2 --house-tier 2 --level 9 --purse 6000 --settlers iva,wren,mirelle --post open --own town_shop --pet cat:1:black:Mina --day 9 --role ranger",
    "town": "--map town --town-tier 3 --house-tier 3 --level 14 --purse 12000 --settlers iva,wren,mirelle --post open --own town_shop,town_smith --savings 6000 --day 16 --role cleric",
    "city": "--map town " + CITY + " --post open --own town_shop,town_smith,town_alchemist --pet dog:2:fawn:Biscuit --day 24",
    "home": "--map town_house " + CITY + " --day 24 --role rogue",
    "poor": "--map town --town-tier 2 --house-tier 1 --level 6 --purse 0 --day 7 --role necromancer",
    "crowned": "--map town " + CROWNED,
    "castle": "--map town_house " + CROWNED + " --hour 11:00",
    "banquet": "--map town_house " + CROWNED + " --at 19,18 --hour 18:55 --banquet autumn:laid",
    "court": "--map castle_library " + CROWNED + " --hour 15:00",
    "first": SAVES % "first", "french": SAVES % "french" + " --lang fr", "king": SAVES % "king", "sea": SAVES % "sea", "winter": SAVES % "winter",
    **{"bells-%d" % beat: "--map town --town-tier %d --house-tier 2 --level 18 --bells %d --joined saltmere,frostgate" % (beat + 1, beat) for beat in (1, 2, 3)},
    "march": "--march town --level 20", "march-ledge": "--march ledge --level 20", "sit": "--sit lamps --map town --at 31,12 --level 20", "retell": "--retell asked",
    "collar": "--collar hand --town-tier 2 --map town --at 40,30 --hour 07:00 --level 20",
    "kept": "--collar kept --town-tier 3 --map town --level 20", "choice": "--map town --level 20 choice", "after-home": "--map town --level 20 ending", "after-stay": "--map town --level 20 ending stay",
    "boat": "--map offing --at 98,26 --day 3 --hour 11:00 --boat at:76,25 --level 12",
    **{place: "--map %s --level %d --role %s --town-tier 2 --purse 800" % (place, level, ROLES[at % 7]) for at, (place, level) in enumerate(PLACES.items())},
}

def words(start, extra, seed, seconds):
    return shlex.split("%s %s %s --monkey %d:%d" % (STARTS[start], ALWAYS, extra, seed, seconds))


def command(given, fps=60):
    return ["godot", "--headless", "--fixed-fps", str(fps), "--audio-driver", "Dummy", "--path", GODOT, "--", "--screenshot", *given]


def run(out, start, extra, seed, seconds, fps):
    given = words(start, extra, seed, seconds)
    home = os.path.join(out, "home")
    os.makedirs(home, exist_ok=True)
    name = "%s-%d" % (start, seed)
    began = time.time()
    try:
        done = subprocess.run(command(given, fps), stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, env={**os.environ, "HOME": home}, timeout=120 + seconds)
        said, ended = done.stdout.decode(errors="replace"), done.returncode
    except subprocess.TimeoutExpired as late:
        said, ended = (late.stdout or b"").decode(errors="replace"), "never"
    with open(os.path.join(out, name + ".txt"), "w", encoding="utf-8") as file:
        file.write(said)
    return name, given, found(said, ended), time.time() - began, said


def found(said, ended):
    """[(cause, the rest of its line)] of a run that said `said`."""
    causes = [tuple(line[len("MONKEY "):].split(" :: ", 2)) for line in said.splitlines() if line.startswith("MONKEY ")]
    out = [("%s: %s" % (kind, cause), rest) for kind, cause, rest in causes]
    if "screenshot saved;" not in said:
        out.append(("it stopped" if ended != "never" else "it hangs", "ended %s, last words: %s" % (ended, " / ".join(said.strip().splitlines()[-3:])[:400])))
    elif ended != 0:
        out.append(("it crashed at the quit", str(ended)))
    for leak in re.findall(r"ObjectDB instances? (?:was |were )?leaked|resources? still in use at exit", said):
        out.append(("left behind at the quit", leak))
    return out


def seeds(text):
    first, _, last = text.partition("-")
    return range(int(first), int(last or first) + 1)


def main():
    ask = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ask.add_argument("out", nargs="?")
    ask.add_argument("starts", nargs="*")
    ask.add_argument("--seeds", type=seeds, default=seeds("1"))
    ask.add_argument("--seconds", type=int, default=60)
    ask.add_argument("--with", dest="extra", default="")
    ask.add_argument("--flows", default="")
    ask.add_argument("--every", type=int, default=1)
    ask.add_argument("--fps", type=int, default=60)
    ask.add_argument("-j", type=int, default=3)
    ask.add_argument("--list", action="store_true")
    given = ask.parse_args()
    if given.flows:
        mine = [(name, args) for name, args, _, tags in flows.read_flows() if given.flows == "all" or given.flows in tags.split()]
        mine = [flow for flow in mine if "--monkey" not in flow[1]][given.seeds[0] % given.every::given.every]
        STARTS.clear()
        STARTS.update(mine)
    if given.list or not given.out:
        print("\n".join("%-14s %s" % pair for pair in STARTS.items()))
        return 0
    out = os.path.abspath(given.out)
    os.makedirs(out, exist_ok=True)
    for at, start in enumerate(given.starts):
        if start not in STARTS and os.path.isfile(start):
            given.starts[at] = os.path.basename(start).split(".")[0]
            STARTS[given.starts[at]] = shlex.join(["--load", os.path.abspath(start)])
    unknown = [start for start in given.starts if start not in STARTS]
    if unknown:
        raise SystemExit("no start called %s (--list)" % ", ".join(unknown))
    told, when = collections.defaultdict(list), {}
    with concurrent.futures.ThreadPoolExecutor(given.j) as several:
        runs = [several.submit(run, out, start, given.extra, seed, given.seconds, given.fps) for seed in given.seeds for start in given.starts or STARTS]
        for one in concurrent.futures.as_completed(runs):
            name, line, causes, took, said = one.result()
            report = re.search(r" monkey=(.*?)(?= [a-z_]+=|$)", said, re.M)
            print("%-18s %5.0f s  %s" % (name, took, report.group(1) if report else "no report"), flush=True)
            for cause, rest in causes:
                told[cause].append(name)
                when.setdefault(cause, (line, rest))
    print("\n%d runs, %.1f hours of play, %d causes" % (len(runs), len(runs) * given.seconds / 3600, len(told)))
    for cause in sorted(told, key=lambda one: -len(told[one])):
        line, rest = when[cause]
        print("\n%3dx %s\n     in %s\n     %s\n     %s" % (len(told[cause]), cause, " ".join(told[cause][:8]), rest, "HOME=%s/home %s" % (out, shlex.join(command(line, given.fps)))))
    return 1 if told else 0


if __name__ == "__main__":
    sys.exit(main())

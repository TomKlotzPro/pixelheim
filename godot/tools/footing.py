#!/usr/bin/env python3
"""What stands on what, over every map and every age of the village: a game's run a scene, its `footing=` read back (scripts/footing.gd), and what looks like an accident.

    python3 tools/footing.py OUT                 # every scene (five minutes), then what is wrong in them
    python3 tools/footing.py OUT town saltmere   # the scenes whose names begin so
    python3 tools/footing.py --read OUT [names]  # again from the runs already there

Six kinds: `ground`, two things whose feet share it; `way`, a thing on a road, a bridge, or before a door; `lost`, one half hidden behind another;
`fire`, one right by a flame that isn't its own; `crowd`, more kinds of things in five cells by four than a painter would put there; `door`, indoors, one on the step.
It only points: a barrel against a barrel is a composition, a sign in a fire isn't. Look before moving anything. What no picture needs (two things on one ground) is refused by test_footing.
"""
import concurrent.futures
import json
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
GODOT = os.path.dirname(HERE)
CELL = 16
BY_DAY = "--day 3 --hour 11:00 --lang en alone footing"
# What grows, and who walks: neither is set down by anybody.
GROWS = ("nature/",)
WALKS = ("folk/", "beasts/", "foes/", "bosses/", "great/", "hero/", "pets/", "player", "figure")
FIRES = re.compile(r"camp_fire|campfire|fire_bowl|cook_|yard_stove|brazier|hearth")
# A run of one thing, or what is hung over others: never a crowd.
RUNS = re.compile(r"fence|hedge|garden|rope|flowerbed|garland|wheat|rail|wall|hopscotch|cable|water_buckets")
LOST, SHARED, CROWD = 50, 3, 7


def data(name):
    with open(os.path.join(GODOT, "assets", "data", name + ".json"), encoding="utf-8") as file:
        return json.load(file)


def ids(rows):
    return list(rows) if isinstance(rows, dict) else [one["id"] for one in rows]


def scenes():
    """{name: harness words}: every place, and those that change with what the hero did in each of their states."""
    town, realm, combat = data("town"), data("realm"), data("combat")
    joined = ",".join(one["id"] for one in realm["places"])
    settlers = ",".join(one["id"].split("_", 1)[1] for one in data("npcs")["recruits"])
    works = [one["id"] for one in town["works"]["list"]]
    wishes = ",".join(one for one in works if one.startswith("wish_"))
    royal = "statue_of_the_five,royal_road,great_market,royal_walls,muster_yard,royal_gardens"
    guard = ",".join("guard:" + one for one in ("captain", "twins", "nan", "john", "wick"))
    hearings = [[hearing["id"], [option["id"] for option in hearing["options"]]] for hearing in town["court"]["hearings"]]
    cases = [[case["id"], [option["id"] for option in case["options"]]] for case in data("desk")["cases"]]
    ruled = [",".join(["court:%s:%s" % (one, options[min(nth, len(options) - 1)]) for one, options in hearings] + ["desk:%s:%s" % (one, options[min(nth, len(options) - 1)]) for one, options in cases]) for nth in range(3)]
    chosen = [",".join("%s:%s" % (quest["id"], quest["choice"]["options"][min(nth, len(quest["choice"]["options"]) - 1)]["id"]) for quest in data("progression")["quests"] if "choice" in quest) for nth in range(2)]
    hunted = ",".join(one["id"] for one in combat["named"]) if isinstance(combat["named"], list) else ",".join(combat["named"])
    out = {}
    for age in range(5):
        out["town-%d" % age] = "--map town --town-tier %d" % age
    for age in range(1, 5):
        out["town-%d-home" % age] = "--map town --town-tier %d --house-tier %d --settlers %s --built %s" % (age, min(age, 3), settlers, wishes + (",town_bank" if age > 2 else ""))
    told = ",".join("tale:" + file[5:-5] for file in sorted(os.listdir(os.path.join(GODOT, "assets", "data"))) if file.startswith("tale_"))
    share = "--pebbles " + ",".join(town["share"]["bought"])
    own = "--own town_shop,town_smith,town_alchemist --expanded town_shop,town_smith,town_alchemist --post open"
    for nth in range(3):
        out["town-4-crown-%d" % nth] = "--map town --town-tier 4 --house-tier 4 --settlers %s --built %s,%s,town_bank,post_house,pet_shop %s --seen standing:4,crowned,crown:king,maren_tam,maren_ingot,maren_oskar,maren_liane,%s,%s,%s --joined %s --chose %s %s %s" % (
            settlers, wishes, royal, own, guard, ruled[nth], told if nth else "one_side:nell", joined, chosen[nth % 2], share, "--country postmark:blue:tower" if nth == 2 else "")
    out["town-3-grown"] = "--map town --town-tier 3 --house-tier 3 --settlers %s --built %s,town_bank,post_house,pet_shop %s --chose %s --seen %s" % (settlers, wishes, own, chosen[1], guard)
    for kind, words in {"market": "--day 7", "festival": "festival", "dusk": "--hour 18:30", "night": "--hour 22:30"}.items():
        out["town-4-" + kind] = "--map town --town-tier 4 --house-tier 3 --settlers %s --built %s,town_bank %s" % (settlers, wishes, words)
    far = "--hunted %s --routes all --joined %s --freed %s --chose %s" % (hunted, joined, ",".join(one["id"] for one in realm["camps"]), chosen[0])
    homes = [name for file in sorted(os.listdir(os.path.join(GODOT, "assets", "data"))) if file.startswith("homes_") for name in ids(data(file[:-5])["homes"])]
    for place in ids(data("catalog")["places"]) + homes:
        if place in ("town", "demo", "demo_hut"):
            continue
        out[place] = "--map " + place
        if place in data("plane")["origins"]:
            out[place + "-after"] = "--map %s %s" % (place, far)
    for tier in range(2, 5):
        out["town_house-%d" % tier] = "--map town_house --town-tier 4 --house-tier %d --improved all" % tier
    for shop in ("town_shop", "town_smith", "town_alchemist"):
        out[shop + "-grown"] = "--map %s --town-tier 4 --expanded %s" % (shop, shop)
    return out


def run(folder, name, words):
    """One scene stood up, and what its run said kept."""
    given = words.split() + [word for word in BY_DAY.split("  ") for word in word.split()]
    # A word of the scene's own wins over the day's.
    for flag in ("--day", "--hour"):
        while given.count(flag) > 1:
            at = len(given) - 1 - given[::-1].index(flag)
            del given[at : at + 2]
    said = subprocess.run(["godot", "--headless", "--audio-driver", "Dummy", "--path", GODOT, "--", "--screenshot", *given],
                          stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True).stdout
    with open(os.path.join(folder, name + ".txt"), "w", encoding="utf-8") as out:
        out.write(said)
    return name


def read(path):
    """What a run's report says stands there; None for a run that said nothing."""
    with open(path, encoding="utf-8") as file:
        found = re.search(r" footing=(\{.*?\})(?: [a-z]+=|$)", file.read(), re.M)
    if not found:
        return None
    said = json.loads(found.group(1))
    said["things"] = [dict(zip(("name", "y", "box", "foot", "on", "open", "hidden", "by"), one)) for one in said["things"]]
    return said


def cell(box):
    return ((box[0] + box[2] // 2) // CELL, (box[1] + box[3] - 1) // CELL)


def shared(one, other):
    """How many pixels across two feet share, when they do in depth too."""
    if not (one[2] and other[2]) or min(one[1] + one[3], other[1] + other[3]) - max(one[1], other[1]) < SHARED:
        return 0
    return max(0, min(one[0] + one[2], other[0] + other[2]) - max(one[0], other[0]))


def piece(thing):
    """Its picture's own name, without its node's."""
    return thing["name"].split(":")[-1]


def is_set(thing):
    """Whether somebody set it down there: no plant, nobody who walks."""
    return not piece(thing).startswith(GROWS + WALKS)


def kin(one, other):
    """Whether the two were drawn to stand against each other: a fire and its log, a ruin's wall and its pillar (`things` is everybody's)."""
    family = piece(one).split("/")[0]
    return family != "things" and family == piece(other).split("/")[0]


def suspects(said):
    """[(kind, thing, its cell, what it is against, how much)] of one scene."""
    out = []
    things = [thing for thing in said["things"] if not thing["name"].startswith(("player", "hero/"))]
    down = [thing for thing in things if is_set(thing)]
    homes = [thing for thing in down if thing["name"].startswith("houses_")]
    inside = said["size"][0] * said["size"][1] < 900
    for i, one in enumerate(down):
        for other in down[i + 1 :]:
            much = shared(one["foot"], other["foot"])
            # One length of fence goes after another.
            if much >= SHARED and not kin(one, other) and not (RUNS.search(one["name"]) and RUNS.search(other["name"])):
                out.append(("ground", one["name"], cell(one["foot"]), "%s@%d,%d" % ((other["name"],) + cell(other["foot"])), much))
    for thing in down:
        at = cell(thing["foot"] if thing["foot"][2] else thing["box"])
        if thing["foot"][2] and thing["on"] in ("path", "bridge", "dock") and not thing["name"].startswith(("houses_", "places/gate")):
            out.append(("way", thing["name"], at, thing["on"], thing["foot"][2]))
        for door in said["doors"]:
            if thing["foot"][2] and thing not in homes and abs(at[0] - door[0]) <= 0 and 0 <= at[1] - door[1] <= (2 if inside else 1):
                out.append(("door", thing["name"], at, "door@%d,%d" % tuple(door), at[1] - door[1]))
        if thing["hidden"] >= LOST and not RUNS.search(thing["name"]):
            out.append(("lost", thing["name"], at, thing["by"], thing["hidden"]))
    for fire in (thing for thing in down if FIRES.search(thing["name"])):
        near = [fire["foot"][0] - 10, fire["foot"][1] - 6, fire["foot"][2] + 20, fire["foot"][3] + 14]
        for thing in things:
            if thing is not fire and not thing["name"].startswith("beasts/") and shared(near, thing["foot"]) and not re.search(r"bedroll|camp_log|tent|cook", thing["name"]):
                out.append(("fire", fire["name"], cell(fire["foot"]), "%s@%d,%d" % ((thing["name"],) + cell(thing["foot"])), shared(near, thing["foot"])))
    worst = {}
    kinds = [(thing["name"], cell(thing["foot"])) for thing in down if thing["foot"][2] and not RUNS.search(thing["name"]) and not thing["name"].startswith("houses_")]
    for x in range(said["size"][0] - 4):
        for y in range(said["size"][1] - 3):
            there = sorted({name for name, at in kinds if x <= at[0] < x + 5 and y <= at[1] < y + 4})
            if len(there) >= CROWD:
                worst[(x, y)] = there
    while worst:
        at = max(worst, key=lambda one: len(worst[one]))
        out.append(("crowd", "%d kinds" % len(worst[at]), at, "+".join(name.split("/")[-1] for name in worst[at]), len(worst[at])))
        worst = {one: there for one, there in worst.items() if abs(one[0] - at[0]) > 4 or abs(one[1] - at[1]) > 3}
    return out


def main():
    words = sys.argv[1:]
    again = "--read" in words
    words = [word for word in words if word != "--read"]
    if not words or words[0].startswith("-"):
        raise SystemExit(__doc__)
    folder = os.path.abspath(words[0])
    os.makedirs(folder, exist_ok=True)
    asked = {name: args for name, args in scenes().items() if not words[1:] or name.startswith(tuple(words[1:]))}
    if not again:
        with concurrent.futures.ThreadPoolExecutor(int(os.environ.get("P", 2))) as several:
            list(several.map(lambda one: run(folder, *one), asked.items()))
    seen = {}
    for name in asked:
        path = os.path.join(folder, name + ".txt")
        said = read(path) if os.path.exists(path) else None
        if said is None:
            print("%-20s said nothing: %s" % (name, path))
            continue
        for kind, thing, at, against, much in suspects(said):
            # Said once: the village is the same village at five ages.
            key = (name.split("-")[0], kind, thing, at, against)
            seen.setdefault(key, [much, []])[1].append(name)
    for (place, kind, thing, at, against), (much, where) in sorted(seen.items(), key=lambda one: (one[0][1], one[0][0], -one[1][0])):
        print("%-7s %-18s %-34s %-9s %-44s %4d  %s" % (kind, place, thing, "%d,%d" % at, against, much, " ".join(where)))


if __name__ == "__main__":
    main()

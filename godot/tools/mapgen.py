"""mapgen.py: every map as text, a character a cell, to read whole and to draw on.

    python3 godot/tools/mapgen.py [names]          the maps from their sketches
    python3 godot/tools/mapgen.py --read [names]   the sketches from their maps, for one edited as JSON

A map is assets/maps/<name>.json, which the game reads; its sketch is maps-src/<name>.txt. test_mapgen.py holds the two
together, so change either and run the way that brings the other up to it. A sketch:

    # What the place is, and why it stands as it does (kept by --read).
    id saltmere
    style cave                                  drawn in dungeon stone
    spawn 4 20
    portal 0 20 map overworld 16 61             x y, the map it leads to, x y there
    portal 22 2 map vault_1 3 9 barred vault    a way the story keeps shut, and for what (Ways.barred)
    key . grass coast                           a character, its tile, its region or -
    map
    ^^..~~

Every row as long as the first, every character with its key.

A map may be put together from several: `isle letters 80 14` lays maps-src/isle_letters.txt over it, its top left cell there. An isle is a sketch
of its own, with its own keys, its portals in its own cells and neither id nor spawn; a key whose tile is `-` leaves what lies under it. Changing
one, run this with its name (isle_letters) or its map's: the map is written whole."""
import json
import os
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
SKETCHES = os.path.join(ROOT, "maps-src")
MAPS = os.path.join(ROOT, "assets", "maps")
# What a tile is drawn as when its sketch doesn't say; the others take a letter of their name.
USUAL = {"grass": ".", "path": ":", "forest": "T", "mountain": "^", "water": "~", "wall": "#", "floor": ".", "snow": ",", "ash": ".", "sea": "=",
         "deep_sea": "%", "shore": "~", "sand": ",", "ice": "*", "lamp": "L", "fence": "F", "door": "D", "door_shut": "d", "crops": '"', "bridge": "H", "rock": "o"}


ISLE = "isle_"


def names_of(folder, end):
    """Every map's; an isle's sketch is a part of one."""
    return sorted(f[: -len(end)] for f in os.listdir(folder) if f.endswith(end) and f != "interactables.json" and not f.startswith(ISLE))


def isles_of(text):
    """The isles a sketch lays over its own: (name, x, y)."""
    head = text.splitlines()[: text.splitlines().index("map")] if "map" in text.splitlines() else []
    return [(w[1], int(w[2]), int(w[3])) for w in (line.split() for line in head) if w and w[0] == "isle"]


def whole(name):
    """The map a sketch is a part of: an isle's, or its own."""
    if not name.startswith(ISLE):
        return name
    return next(m for m in names_of(SKETCHES, ".txt") if name[len(ISLE):] in [isle[0] for isle in isles_of(drawn(m))])


def read(text, name):
    """What a sketch says: its own lines, its ways, its rows of tiles and of regions."""
    doc, keys, rows, portals, lines = {}, {}, [], [], text.splitlines()
    start = lines.index("map")
    for line in lines[:start]:
        word = line.split()
        if not word or line.startswith("#"):
            continue
        if word[0] in ("id", "style"):
            doc[word[0]] = word[1]
        elif word[0] == "spawn":
            doc["spawn"] = {"x": int(word[1]), "y": int(word[2])}
        elif word[0] == "portal":
            if word[3] != "map":
                raise SystemExit("%s: a portal leads to a map, not %s" % (name, word[3]))
            to = {"kind": "map", "mapId": word[4], "x": int(word[5]), "y": int(word[6])}
            if word[7:8] == ["barred"]:
                to["barred"] = word[8] if len(word) > 8 else True
            portals.append({"x": int(word[1]), "y": int(word[2]), "to": to})
        elif word[0] == "key":
            keys[word[1]] = (word[2], None if word[3] == "-" else word[3])
        elif word[0] == "isle":
            continue
        else:
            raise SystemExit("%s: what is « %s »?" % (name, line))
    rows = [row.rstrip() for row in lines[start + 1:] if row.strip()]
    for y, row in enumerate(rows):
        if len(row) != len(rows[0]):
            raise SystemExit("%s: row %d is %d wide, not %d" % (name, y, len(row), len(rows[0])))
        for x, char in enumerate(row):
            if char not in keys:
                raise SystemExit("%s: '%s' at %d,%d has no key" % (name, char, x, y))
    return doc, portals, [[keys[c][0] for c in row] for row in rows], [[keys[c][1] for c in row] for row in rows]


def parse(text, name):
    """The map a sketch draws, as the game reads it, its isles laid over it."""
    doc, portals, tiles, regions = read(text, name)
    for isle, x0, y0 in isles_of(text):
        _, its, land, lands = read(drawn(ISLE + isle), ISLE + isle)
        if y0 + len(land) > len(tiles) or x0 + len(land[0]) > len(tiles[0]):
            raise SystemExit("%s: %s runs off it" % (name, ISLE + isle))
        for y, row in enumerate(land):
            for x, tile in enumerate(row):
                if tile != "-":
                    tiles[y0 + y][x0 + x], regions[y0 + y][x0 + x] = tile, lands[y][x]
        portals += [dict(way, x=way["x"] + x0, y=way["y"] + y0) for way in its]
    out = {"id": doc["id"], "width": len(tiles[0]), "height": len(tiles)}
    if "style" in doc:
        out["style"] = doc["style"]
    out.update(spawn=doc["spawn"], portals=portals, tiles=tiles)
    if any(region for row in regions for region in row):
        out["regions"] = regions
    return out


def regions_of(doc):
    return doc.get("regions") or [[None] * doc["width"] for _ in range(doc["height"])]


def sketch(doc, old=""):
    """The sketch of a map; what the old one said of the place and its characters stay."""
    told, chars = [], {}
    for line in old.splitlines():
        if line == "map":
            break
        word = line.split()
        if line.startswith("#"):
            told.append(line)
        elif word and word[0] == "key":
            chars[(word[2], None if word[3] == "-" else word[3])] = word[1]
    cells = [list(zip(tiles, regions)) for tiles, regions in zip(doc["tiles"], regions_of(doc))]
    used = {cell for row in cells for cell in row}
    for cell in (cell for row in cells for cell in row):
        if cell not in chars:
            taken = [char for held, char in chars.items() if held in used]
            tile = cell[0]
            chars[cell] = next(c for c in USUAL.get(tile, "") + tile + tile.upper() + "+-/\\|<>()[]{}&$!?;'`0123456789" if c not in taken and c != "_")
    out = told + ["id " + doc["id"]]
    if "style" in doc:
        out.append("style " + doc["style"])
    out.append("spawn %d %d" % (doc["spawn"]["x"], doc["spawn"]["y"]))
    for way in doc["portals"]:
        to = way["to"]
        why = to.get("barred")
        barred = "" if not why else " barred" if why is True else " barred " + why
        out.append("portal %d %d map %s %d %d%s" % (way["x"], way["y"], to["mapId"], to["x"], to["y"], barred))
    out += ["key %s %s %s" % (char, cell[0], cell[1] or "-") for cell, char in chars.items() if cell in used]
    out.append("map")
    out += ["".join(chars[cell] for cell in row) for row in cells]
    return "\n".join(out) + "\n"


def form(doc):
    """A map's file: a line a field, a way and a row."""
    lines = []
    for key, value in doc.items():
        if key in ("portals", "tiles", "regions"):
            lines.append("  %s: [\n    %s\n  ]" % (json.dumps(key), ",\n    ".join(json.dumps(row) for row in value)) if value else "  %s: []" % json.dumps(key))
        else:
            lines.append("  %s: %s" % (json.dumps(key), json.dumps(value)))
    return "{\n" + ",\n".join(lines) + "\n}\n"


def load(name):
    with open(os.path.join(MAPS, name + ".json"), encoding="utf-8") as file:
        return json.load(file)


def drawn(name):
    path = os.path.join(SKETCHES, name + ".txt")
    if not os.path.exists(path):
        return ""
    with open(path, encoding="utf-8") as file:
        return file.read()


def main(words):
    reading = "--read" in words
    names = [w for w in words if w != "--read"] or names_of(MAPS if reading else SKETCHES, ".json" if reading else ".txt")
    for name in dict.fromkeys(whole(name) for name in names):
        if reading and isles_of(drawn(name)):
            print("kept maps-src/%s.txt: it is put together from its isles, change those" % name)
            continue
        path, text = (os.path.join(SKETCHES, name + ".txt"), sketch(load(name), drawn(name))) if reading else (os.path.join(MAPS, name + ".json"), form(parse(drawn(name), name)))
        with open(path, "w", encoding="utf-8") as file:
            file.write(text)
        print("wrote", os.path.relpath(path))


if __name__ == "__main__":
    main(sys.argv[1:])

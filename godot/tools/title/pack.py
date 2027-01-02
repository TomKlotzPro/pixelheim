#!/usr/bin/env python3
# The title's painting made ready for the game (TitlePicture): the layers
# title.py draws in their golden hour's colours, each pixel's colour swapped
# for its column in hours.png, kept in the red. The game's shader reads the
# column back and finds the pixel's colour at any hour, exactly, with nothing
# to search. hours.png's first row is the key, so nothing is lost: a layer
# laid over that row is the painting again (`layer`, which splash.py uses).
#
#   python3 godot/tools/title/title.py        (draws out/, beside it)
#   python3 godot/tools/title/pack.py [DIR]   (out/, or DIR, into godot/assets/title/)
import json
import os
import shutil
import sys

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
TITLE = os.path.join(HERE, "..", "..", "assets", "title")
SIZE = (560, 320)
LAYERS = ["sky", "clouds_far", "clouds_near", "range", "lands", "valley", "hill", "grass"]
# The range with the dragon gone from it, for while he is out; and the valley
# at the four ages before the title's, for the hill in the world (HillPicture).
SPARES = ["perch", "valley_0", "valley_1", "valley_2", "valley_3"]
SHEETS = ["courier", "cat", "dragon", "letter"]
MOST = 200


def packed(picture, columns, name):
    """`picture` with each pixel's column of hours.png in its red."""
    out = []
    for r, g, b, a in picture.convert("RGBA").getdata():
        if a not in (0, 255):
            sys.exit("%s: a pixel half see-through" % name)
        if a and (r, g, b) not in columns:
            sys.exit("%s: %02x%02x%02x has no column in hours.png" % (name, r, g, b))
        out.append((columns[r, g, b], 0, 0, 255) if a else (0, 0, 0, 0))
    image = Image.new("RGBA", picture.size)
    image.putdata(out)
    return image


def layer(name, row=0):
    """A packed layer in its colours again, at an hour (hours.png's `row`)."""
    hours = Image.open(os.path.join(TITLE, "hours.png")).convert("RGB")
    ink = [hours.getpixel((x, row)) + (255,) for x in range(hours.width)]
    image = Image.open(os.path.join(TITLE, name + ".png")).convert("RGBA")
    back = Image.new("RGBA", image.size)
    back.putdata([ink[r] if a else (0, 0, 0, 0) for r, _, _, a in image.getdata()])
    return back


def main():
    source = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "out")
    hours = Image.open(os.path.join(source, "hours.png")).convert("RGB")
    keys = [hours.getpixel((x, 0)) for x in range(hours.width)]
    if hours.height != 15 or hours.width > MOST or len(set(keys)) != len(keys):
        sys.exit("hours.png: five rows a look of the year, of %d colours at the most, each once in the first" % MOST)
    columns = {key: x for x, key in enumerate(keys)}
    os.makedirs(TITLE, exist_ok=True)
    for name in LAYERS + SPARES + SHEETS:
        picture = Image.open(os.path.join(source, name + ".png"))
        if name not in SHEETS and picture.size != ((840, 320) if name.startswith("clouds") else SIZE):
            sys.exit("%s: %s" % (name, picture.size))
        packed(picture, columns, name).save(os.path.join(TITLE, name + ".png"), optimize=True)
    hours.save(os.path.join(TITLE, "hours.png"), optimize=True)
    with open(os.path.join(source, "title.json"), encoding="utf-8") as places:
        said = json.load(places)
    # Where the grass begins: its blades lean from their roots (the foot of
    # the picture) by how far up they reach.
    said["blades"] = Image.open(os.path.join(source, "grass.png")).convert("RGBA").getbbox()[1]
    with open(os.path.join(TITLE, "title.json"), "w", encoding="utf-8") as out:
        out.write(json.dumps(said, separators=(",", ":")) + "\n")
    print("%d layers and sheets, %d colours" % (len(LAYERS + SPARES + SHEETS), len(keys)))


if __name__ == "__main__":
    main()

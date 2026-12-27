#!/usr/bin/env python3
"""The opening's paintings made ready for the game (scripts/story_picture.gd).

The scripts beside it draw the pictures into folders of their own, one a
picture (never in git): its layers, its sheets and <n>.json, which says how
they lie (preview.py plays them there). This cuts every piece to its ink,
draws the rings its lights are made of, and writes it all into
godot/assets/ui/opening/ with one opening.json.

    python3 godot/tools/opening/pack.py [FOLDER ...]   (needs Pillow; a later folder's picture wins)
"""
import json
import math
import os
import random
import sys

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "..", "assets", "ui", "opening")
SIZE = (480, 270)
# What the web pays: the opening's nine 400 KB, the endings' two 100.
MOST = 500 * 1024
# A light's rings, widest first: how far out each reaches, and how strongly
# it adds the light's colour.
RINGS = ((1.0, 8), (0.62, 18), (0.34, 30))


def ink_of(image, frames=1):
    """The box every frame's ink lies in."""
    wide = image.width // frames
    boxes = [image.crop((wide * i, 0, wide * (i + 1), image.height)).getbbox() for i in range(frames)]
    boxes = [box for box in boxes if box]
    return (min(b[0] for b in boxes), min(b[1] for b in boxes), max(b[2] for b in boxes), max(b[3] for b in boxes))


def save(image, name):
    """As a palette's when its colours are few enough: the same pixels, a third of the weight."""
    pixels = [p if p[3] else (0, 0, 0, 0) for p in image.convert("RGBA").getdata()]
    colours = sorted(set(pixels))
    path = os.path.join(OUT, name)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    if len(colours) > 256:
        image.save(path, optimize=True)
        return
    at = {colour: i for i, colour in enumerate(colours)}
    flat = Image.new("P", image.size)
    flat.putdata([at[p] for p in pixels])
    flat.putpalette([v for colour in colours for v in colour[:3]])
    flat.save(path, optimize=True, transparency=bytes(colour[3] for colour in colours))


def glow(radius):
    """A light's rings in greys, their edges broken in clumps, never a clean circle."""
    dice, reach = random.Random(radius), math.ceil(radius * 1.12)
    clump = {}
    image = Image.new("L", (reach * 2 + 1,) * 2)
    for y in range(image.height):
        for x in range(image.width):
            rag = clump.setdefault((x // 3, y // 2), dice.random() - 0.5)
            far = math.hypot(x - reach, y - reach) / radius * (1 + 0.2 * rag)
            image.putpixel((x, y), max([light for out, light in RINGS if far <= out], default=0))
    image.save(os.path.join(OUT, "glow_%d.png" % radius), optimize=True)


def picture(folder, name):
    """One painting's pieces, written; how they lie."""
    with open(os.path.join(folder, name + ".json"), encoding="utf-8") as said:
        spec = json.load(said)
    layers = []
    for file, depth in spec["layers"]:
        image = Image.open(os.path.join(folder, file)).convert("RGBA")
        if image.size != SIZE:
            sys.exit("%s/%s: %s, not %s" % (name, file, image.size, SIZE))
        box = ink_of(image)
        save(image.crop(box), "%s/%s" % (name, file))
        layers.append(["%s/%s" % (name, file), depth, box[0], box[1]])
    spec["layers"] = layers
    for sheet in spec["sheets"]:
        image, frames = Image.open(os.path.join(folder, sheet["file"])).convert("RGBA"), sheet["frames"]
        wide, box = image.width // frames, ink_of(image, frames)
        cut = Image.new("RGBA", ((box[2] - box[0]) * frames, box[3] - box[1]))
        for i in range(frames):
            cut.paste(image.crop((wide * i + box[0], box[1], wide * i + box[2], box[3])), ((box[2] - box[0]) * i, 0))
        save(cut, "%s/%s" % (name, sheet["file"]))
        for key in sheet.get("path") or [sheet["at"]]:
            key[0], key[1] = key[0] + box[0], key[1] + box[1]
        sheet["file"] = "%s/%s" % (name, sheet["file"])
    for light in spec["lights"]:
        light[2] = round(light[2])
        glow(light[2])
    return spec


def main():
    folders = sys.argv[1:] or [HERE]
    found = {n: os.path.join(f, n) for f in folders for n in sorted(os.listdir(f)) if os.path.exists(os.path.join(f, n, n + ".json"))}
    pictures = {name: picture(folder, name) for name, folder in sorted(found.items())}
    kept = {"strip.png"} | {"glow_%d.png" % light[2] for spec in pictures.values() for light in spec["lights"]}
    kept |= {layer[0] for spec in pictures.values() for layer in spec["layers"]} | {sheet["file"] for spec in pictures.values() for sheet in spec["sheets"]}
    with open(os.path.join(OUT, "opening.json"), "w", encoding="utf-8") as out:
        out.write("{\n" + ",\n".join('"%s": %s' % (n, json.dumps(spec, separators=(", ", ": "))) for n, spec in pictures.items()) + "\n}\n")
    weight = {n: 0 for n in list(pictures) + ["."]}
    for folder, _, files in os.walk(OUT):
        for file in files:
            # What no picture is made of any more goes, with Godot's note of it.
            if file.endswith((".png", ".png.import")) and os.path.relpath(os.path.join(folder, file), OUT).removesuffix(".import") not in kept:
                os.remove(os.path.join(folder, file))
            elif file.endswith(".png"):
                weight[os.path.relpath(folder, OUT)] += os.path.getsize(os.path.join(folder, file))
    print("%d paintings, %.0f KB: %s" % (len(pictures), sum(weight.values()) / 1024, ", ".join("%s %.0f" % (n, w / 1024) for n, w in weight.items())))
    if sum(weight.values()) > MOST:
        sys.exit("over %d KB: the web pays for each" % (MOST // 1024))


if __name__ == "__main__":
    main()

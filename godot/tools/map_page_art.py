#!/usr/bin/env python3
"""The courier's field book: what the map's double page has of its own (the
land on it is scripts/map_ground.gd's, its stamps map_ink.py's), drawn in code
with book_art.py's pen. Our own art, CC0 like the rest of the repo's code.

A layer is a PNG cropped to what is drawn on it, in map/. map.json says where
they go, as the journal's (BookSheet): "stamps" the pixel of a layer that
stands on the mark it is stamped on, "strips" the size and number of the
frames that lie side by side in one picture, "slices" the edges (left, top,
right, bottom) of a picture that stretches between them, "marks" the page's
middles [x, y] and its boxes [x, y, wide, tall].

Run from godot/: python3 tools/map_page_art.py [OUT] (needs Pillow).
"""
import json
import os
import sys

from PIL import Image

from book_art import AND, CARD, INK, LAMP, SUB, box_of, disc, hx, noise, over, put, sheet, shift, shrink, sprite

OUT = "assets/ui/book"
STAMPS: dict = {}
SHADE = hx("a88656")
AT = (100, 100)  # where what is stamped is drawn, clear of the sheet's edges

# The key to the marks, as wide as the column it stands at the foot of.
KEY = (120, 40)
STAR = """
......K......
.....KRK.....
.....KRK.....
...KKKRKKK...
...KRRYRRK...
.KKKRYYYRKKK.
KRRRYYWYYRRRK
.KKKRYYYRKKK.
...KRRYRRK...
...KKKRKKK...
.....KRK.....
.....KRK.....
......K......
"""
ON = """
RR....
RRR...
.RRR..
..RRR.
...RRR
..RRR.
.RRR..
RRR...
RR....
"""


def save(img: Image.Image, name: str, at: tuple) -> None:
    x0, y0, x1, y1 = img.getchannel("A").getbbox()
    path = os.path.join(OUT, "map/%s.png" % name)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.crop((x0, y0, x1, y1)).save(path, optimize=True)
    STAMPS["map/%s.png" % name] = [at[0] - x0, at[1] - y0]


def plaque(x0: int, y0: int, x1: int, y1: int, notch: int) -> Image.Image:
    """A box whose corners are bitten round, as an engraver frames his title."""
    m = box_of(x0, y0, x1, y1)
    for cx, cy in ((x0, y0), (x1, y0), (x0, y1), (x1, y1)):
        m = SUB(m, disc(cx, cy, notch))
    return m


def key(img: Image.Image) -> None:
    """The mapmaker's cartouche: two pen lines round paler paper, a star of
    the winds over its head."""
    x0, y0 = 10, 20
    x1, y1 = x0 + KEY[0] - 2, y0 + KEY[1] - 2
    whole, inner = plaque(x0, y0, x1, y1, 5), plaque(x0 + 3, y0 + 3, x1 - 3, y1 - 3, 3)
    put(img, shift(whole, 1, 1), SHADE)
    put(img, whole, CARD[0])
    put(img, AND(whole, over(noise(20, 7), 150)), CARD[1])
    put(img, SUB(whole, shrink(whole)), INK)
    put(img, SUB(inner, shrink(inner)), CARD[2])
    for cx in (x0 + 1, x1 - 2):
        for cy in (y0 + 1, y1 - 2):
            put(img, box_of(cx, cy, cx + 1, cy + 1), LAMP)
    star = sprite(STAR)
    img.paste(star, ((x0 + x1) // 2 - 7, y0 - 6), star.getchannel("A"))


def turn(img: Image.Image, back: bool) -> None:
    """The way to the next page, or the last: a stroke of the red pen."""
    art = sprite(ON)
    art = art.transpose(Image.FLIP_LEFT_RIGHT) if back else art
    img.paste(art, (AT[0] - 4, AT[1] - 5), art.getchannel("A"))


def marks() -> dict:
    return {
        "title": [19, 11, 260, 14],
        # The land's top left corner: its 800 by 540 canvas pixels run on
        # past the fold, which lies on the ridge between the forest and the Deepwood.
        "land": [19, 26],
        "blank": [118, 178, 100],
        "head": [292, 18], "count": [380, 16], "turn": 29,
        "side": [292, 25, 120, 183],
    }


def main() -> None:
    img = sheet()
    key(img)
    save(img, "key", (9, 15))
    for name in ("turn_back", "turn_on"):
        img = sheet()
        turn(img, name == "turn_back")
        save(img, name, AT)
    tall = Image.open(os.path.join(OUT, "map/key.png")).size
    # The pieces of the other pages it stretches, as pack.json and journal.json cut them.
    slices = {"map/key.png": [58, 14, 58, 10], "shared/row_loop.png": [8, 7, 8, 7], "shared/row_light.png": [8, 7, 8, 7], "shared/label_on.png": [3, 3, 4, 4], "shared/heading_rule.png": [1, 0, 1, 0]}
    assert slices["map/key.png"][0] + slices["map/key.png"][2] < tall[0], "nothing left of the key to stretch"
    book = {
        "about": "The map (tools/map_page_art.py). `land`: the corner of what MapPainting draws; `blank`: the middle and the width of the line a bare page says; `count`: the middle of « Map 1 / 15 », `turn` how far either side of it the pen's arrows stand; `head`, `side`: the waypoints' title, their list and, at its foot, the key to the marks.",
        "scale": 3, "page": [427, 240], "places": {}, "stamps": dict(STAMPS, **{"shared/heading_rule.png": [0, 0], "shared/pin.png": [2, 2]}), "strips": {"shared/row_loop.png": [193, 18, 4]}, "slices": slices, "marks": marks(),
    }
    with open(os.path.join(OUT, "map.json"), "w", encoding="utf-8") as out:
        json.dump(book, out, indent=1)
        out.write("\n")


if __name__ == "__main__":
    if len(sys.argv) > 1:
        OUT = sys.argv[1]
    main()

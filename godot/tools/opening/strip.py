#!/usr/bin/env python3
"""The strip of the book's paper the opening's words are written on
(scripts/cutscene.gd), by the light of the night it is read in: lit where
the words stand, browner towards its ends, its upper edge torn.

    python3 godot/tools/opening/strip.py   (needs Pillow; reads nothing)
"""
import os
import random
import sys

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
from desk_art import hx, noise, ramp  # noqa: E402

# As wide as a painting; taller than it stands, for a line in the large type
# and a tablet's taller screen.
W, H = 480, 90
INK = hx("2e2036")
PAPER = ramp("e9d5a5 dfc692 cfb079 b8965e 97743f")
FIBRE, FLECK = ramp("fbf0d0 c4a56a")


def main():
    img = Image.new("RGBA", (W, H))
    px, rnd = img.load(), random.Random(11)
    long, mid, fine = (noise(W, H, scale, seed).load() for scale, seed in ((74, 5), (21, 9), (5, 2)))
    # The tear: slow, with a snag here and there.
    top, at = [], 3.0
    for x in range(W):
        at += rnd.choice((-0.5, -0.25, 0, 0, 0.25, 0.5)) + (3 - at) * 0.06
        top.append(max(1, min(5, round(at))))
    for x in range(W):
        px[x, top[x] - 1] = INK
        for y in range(top[x], H):
            # Calm where the words stand, stained and browned past them.
            out = max(0.0, abs(x - W / 2) / (W / 2) - 0.5) * 2
            deep = 0.62 + out * 2.1 + ((long[x, y] - 128) / 80 + (mid[x, y] - 128) / 130 + (fine[x, y] - 128) / 260) * (0.45 + out)
            px[x, y] = PAPER[max(0, min(len(PAPER) - 1, int(deep)))]
        # Its torn fibres catch the light, thicker where it tore slowly.
        for y in range(top[x], top[x] + (2 if fine[x, 9] > 150 else 1)):
            px[x, y] = FIBRE
        if x and top[x - 1] > top[x]:
            for y in range(top[x], top[x - 1] - 1):
                px[x - 1, y] = INK
    for _ in range(130):
        x, y = rnd.randrange(W - 3), rnd.randrange(9, H)
        # None by the words or the keys: one after « Il » read as a full stop.
        if -155 < x - W / 2 < 205 and y < 46:
            continue
        for i in range(rnd.choice((1, 1, 2, 3))):
            px[x + i, y] = FLECK
    img.save(os.path.join(HERE, "..", "..", "assets", "ui", "opening", "strip.png"), optimize=True)


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""The book's first page, « This book belongs to… », and the saves: their
layers, drawn in code by the hand of book_art.py. Our own art, CC0.

The pages' grid, inks and helpers are book_art.py's, beside this file. Writes
OUT/first/*.png and OUT/first.json, in book.json's shape:
"places" a layer's top left corner on the 427 by 240 page, "stamps" the pixel
of a layer that stands on its mark, "strips" the size and number of frames
side by side, "slices" how much of each end of a layer keeps its size and what
its middle does, "create" and "saves" the two pages' marks; in their "sizes",
the words' own, plain and in large text, "small_dyes" doll.json's `dyes` for
the hero at half size.

The hero of the saves' portraits, in OUT/first/hero/, is doll_art.py's at half
size: run that one first.

Run from godot/: python3 tools/first_art.py [OUT] (needs Pillow).
"""
import json
import math
import os
import random
import sys

from PIL import Image, ImageDraw

import book_art as book
import doll_art
import journal_art
import pack_art
from book_art import (AND, CARD, FADED, FOLD, INK, KINDS, LAMP, NIGHT, OR, PENCIL, PENCIL_PALE, SUB, TALL, WIDE, blank, blob, box_of, cel, clear, disc,
                      dots, grow, hatch, hx, limb, line_of, mark, mix, noise, over, painted, part, pen, poly, put, rag, ramp, ring, save, sheet, shift,
                      shrink, slip, spline, sprite, stamp, stroke, wash)

ROLES = ("warrior", "mage", "rogue", "cleric", "ranger", "paladin", "necromancer")
STRIPS: dict = {}
SLICES: dict = {}
RED = ramp("dd7150 b6432b 832a1e 561911")
# The numbers, each a coloured pencil: lit, dark.
NUMBERS = {"maxHp": "e2664e a8321f", "mana": "7fb0dc 3f6ea6", "energy": "f0c052 b07a1e", "strength": "e8913e a8541c",
           "intelligence": "b294dc 6f4f9c", "dexterity": "a8c060 647c30", "defense": "b3bccc 68738c"}
SKY = [(17, 76), (20, 48), (66, 43), (130, 45), (190, 43), (206, 56), (207, 110), (206, 168), (203, 184), (150, 190), (80, 190), (22, 187), (15, 130)]
LIGHT = (31, 61)                                # the moon's middle, and the sun's
SEATS = [(149, 61), (190, 61), (181, 102)]      # the young tree's three skills
WINDOW = (58, 44)                               # a portrait's picture
FACE = (40, 46)                                 # and a face's alone, as one chooses it


def lay(img: Image.Image, name: str, box: tuple = None) -> None:
    book.lay(img, "first/%s.png" % name, box)


def strip(frames: list, name: str, at: tuple = None) -> None:
    """Frames of one size side by side; `at`, the pixel that stands on its
    mark, else they have a place of their own."""
    whole = frames[0].getchannel("A")
    for frame in frames[1:]:
        whole = OR(whole, frame.getchannel("A"))
    x0, y0, x1, y1 = whole.getbbox()
    wide, tall = x1 - x0, y1 - y0
    out = Image.new("RGBA", (wide * len(frames), tall), (0, 0, 0, 0))
    for i, frame in enumerate(frames):
        out.paste(frame.crop((x0, y0, x1, y1)), (i * wide, 0))
    path = "first/%s.png" % name
    out.save(os.path.join(book.OUT, path), optimize=True)
    STRIPS[path] = [wide, tall, len(frames)]
    if at:
        book.STAMPS[path] = [at[0] - x0, at[1] - y0]
    else:
        book.PLACES[path] = [x0, y0]


def pencilled(art: Image.Image) -> Image.Image:
    """A picture as it is before the ink: its outline and its darks."""
    out = Image.new("RGBA", art.size, (0, 0, 0, 0))
    a, o = art.load(), out.load()
    for y in range(art.height):
        for x in range(art.width):
            if a[x, y][3] < 128:
                continue
            rim = any(not (0 <= x + i < art.width and 0 <= y + j < art.height) or a[x + i, y + j][3] < 128 for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)))
            light = sum(a[x, y][:3]) / 3
            if rim or (light < 110 and (x + y) % 2):
                o[x, y] = PENCIL + (255,)
            elif light < 110 or (light < 170 and (x + y) % 3 == 0):
                o[x, y] = PENCIL_PALE + (255,)
    return out


# The desk while the quill is at work: laid over spread.png's.
OPEN_BOTTLE = """
.....KKKK.....
....KNNNNK....
.....KKKK.....
...KKcBBBKK...
..KcWcccBBbK..
..KcWccBBBbK..
..KcnnnnnNbK..
..KcnnNNNNbK..
..KcnNNNNNbK..
..KBnNNNNNbK..
..KBNNNNNNbK..
...KKKKKKKK...
"""
CORK = """
.KKKK.
KTTttK
KTtttK
KKKKKK
"""


def desk() -> None:
    img, box = Image.new("RGBA", (WIDE, TALL), NIGHT + (255,)), (6, 220, 104, 240)
    px, tones = img.load(), ramp("3a2616 33210f 2b1b0d 22150a 1a1008 140c06")
    fine = noise(6, 72).load()
    grain = noise(5, 73).resize((WIDE * 6, TALL), Image.BICUBIC).crop((0, 0, WIDE, TALL)).load()
    for y in range(box[1], TALL):
        for x in range(box[0], box[2]):
            step = math.hypot((x - 214) / 250.0, (y - 150) / 105.0) * 3.0 + (fine[x, y] - 128) / 400.0 + (0.8 if grain[x, y] > 172 else 0)
            px[x, y] = tones[max(0, min(5, int(step)))] + (255,)
    for x in range(box[0], box[2]):
        px[x, 232] = tones[5] + (255,)
        px[x, 233] = mix(px[x, 233], tones[0], 0.5) + (255,)
    cover = box_of(book.LEFT - 6, book.TOP - 2, book.RIGHT + 6, book.FOOT + 6, 4)
    put(img, shift(grow(cover, 2), 2, 4), hx("120a05"))
    put(img, shift(disc(29, 236, 11, 3), 1, 2), hx("0d0703"))
    stamp(img, sprite(OPEN_BOTTLE, hx("4a3220")), 24, 229)
    stamp(img, sprite(CORK, hx("4a3220")), 44, 235)
    lay(img, "desk", box)


def quill() -> None:
    """At work: still, then the two strokes of writing. The nib is the mark."""
    x, y, frames = 60, 60, []
    for lean, up in ((0.0, 0), (0.16, 1), (-0.14, 0)):
        def on(px, py, *r):
            return (x + px, y - up - py * (1 - lean)) + r
        img = sheet()
        spine = [on(0, 0), on(9, 4), on(24, 9), on(42, 13.5), on(62, 16)]
        vane = limb([on(13, 5.2, 0.7), on(20, 8.2, 2.4), on(32, 12, 4), on(46, 15, 4.4), on(58, 16.8, 2.8), on(66, 17, 0.7)])
        shade = OR(vane, limb([on(1, 0, 0.6), on(14, 8, 0.8)]))
        wash(img, SUB(shift(shade, 3, 5), shade), hx("5a3a1c"), 0.34)
        part(img, vane, ramp("fffdf4 f0e2c0 cdb387 97784f"), 2)
        way = spline(spine, 8)
        for k in range(18, 62, 3):
            sx, sy = way[min(len(way) - 1, int(k / 62 * (len(way) - 1)))]
            for side, tone in ((1, "cdb387"), (-1, "b2946a")):
                barb = blank()
                stroke(barb, [(sx, sy), (sx + 4, sy - 5 * side)], 255)
                put(img, AND(barb, vane), hx(tone))
        stroke(img, [(px, py + 1) for px, py in spine], hx("97784f"))
        stroke(img, spine, hx("fffdf4"))
        stroke(img, spine[:2], INK)
        stroke(img, [(px + 1, py) for px, py in spine[:2]], INK)
        dots(img, [(x, y - up), (x + 1, y - up)], NIGHT)
        frames.append(img)
    strip(frames, "quill", (x, y))


# The scene: the first night, or the morning after it.
HOUSES = ((18, 149, 14, 10, 9), (35, 154, 17, 11, 10), (130, 150, 15, 9, 9), (146, 155, 13, 9, 8))
FIRES = ((22, 142, 5), (29, 145, 3.4), (43, 146, 7), (50, 149, 4), (136, 143, 4.4), (141, 146, 2.8), (153, 149, 3.4))


def splash() -> Image.Image:
    """The sky's wash: whole inside, its edge as the brush left it."""
    m = blob(SKY)
    return OR(shrink(m, 5), AND(m, over(noise(5, 31), 104)))


def houses(img: Image.Image, night: bool) -> None:
    for x, y, w, h, roof in HOUSES:
        wall, top = box_of(x, y, x + w, y + h), poly([(x - 2, y), (x + w / 2, y - roof), (x + w + 2, y)])
        if night:
            put(img, grow(OR(wall, top)), hx("141a33"))
            put(img, OR(wall, top), hx("1f2748"))
            put(img, SUB(top, shift(top, 1, 1)), hx("d9702e"))
            for wx in (x + 3, x + w - 5):
                put(img, box_of(wx, y + 3, wx + 2, y + 6), hx("ffc65a"))
        else:
            part(img, wall, ramp("fff6df f0dfb8 d2b888 a98a58"), 2)
            part(img, top, ramp("e58a62 c25a36 923c22 6b2a18"), 2)
            put(img, box_of(round(x + w / 2 - 1), y + 4, round(x + w / 2 + 1), y + h), hx("6b4a2c"))


def scenes() -> None:
    far = splash()
    x, y = LIGHT
    # The night: the village burns behind the hero.
    img = sheet()
    wash(img, grow(far, 2), hx("8a93b4"), 0.5)
    put(img, far, hx("46568a"))
    put(img, AND(shrink(far, 3), rag(33, 40, 20)), hx("3c4b7e"))
    put(img, AND(shrink(far, 4), poly(spline([(0, 40), (427, 40), (427, 104), (150, 112), (90, 98), (0, 108)], 6, True))), hx("2e3b69"))
    for cx, big in ((38, 1), (142, 0.62)):
        for r, tone in ((46, "7c4660"), (35, "b9553c"), (23, "ee9640")):
            wash(img, AND(AND(disc(cx, 156, r * 1.15 * big, r * 0.8 * big), far), over(noise(5, r), 50)), hx(tone), 0.75)
    rnd = random.Random(3)
    for _ in range(26):
        sx, sy = rnd.randrange(20, 204), rnd.randrange(46, 128)
        if far.getpixel((sx, sy)):
            dots(img, [(sx, sy)], hx("f6e8c3"))
    for sx, sy in ((74, 58), (96, 49), (24, 104), (140, 52)):
        dots(img, [(sx, sy), (sx + 1, sy), (sx - 1, sy), (sx, sy + 1), (sx, sy - 1)], hx("fff3c4"))
    hills(img, far, "3a4468 28324f")
    houses(img, True)
    lay(img, "sky_night")
    # The morning after it.
    img = sheet()
    wash(img, grow(far, 2), hx("d8e0c8"), 0.6)
    put(img, far, hx("cfe0d8"))
    put(img, AND(shrink(far, 3), rag(33, 74, 20)), hx("bcd6d6"))
    for r, tone, k in ((40, "f7e2a0", 0.7), (28, "f9d98a", 0.8)):
        wash(img, AND(disc(x, y, r), far), hx(tone), k)
    for cx, cy, r in ((92, 58, 9), (104, 55, 7), (82, 60, 6), (20, 122, 6), (31, 119, 8)):
        put(img, disc(cx, cy, r, r * 0.5), hx("f8f2de"))
    hills(img, far, "c2d096 a5bd78")
    houses(img, False)
    lay(img, "sky_day")
    # What a finger turns: the moon, the sun.
    img = sheet()
    wash(img, disc(x, y, 17), hx("8f9fce"), 0.35)
    part(img, disc(x, y, 11), ramp("fffdf0 f8ecc0 dcc68c b99a62"), 3, hx("1c2444"))
    for dx, dy, r in ((-3, -2, 2.6), (4, 3, 3.2), (-3, 6, 1.6), (3, -5, 1.6)):
        put(img, disc(x + dx, y + dy, r), hx("e2cf98"))
    lay(img, "moon")
    img = sheet()
    for i in range(12):
        a, end = i * math.pi / 6, 19 if i % 2 else 17
        stroke(img, [(x + 14 * math.cos(a), y + 14 * math.sin(a)), (x + end * math.cos(a), y + end * math.sin(a))], hx("c9862c"))
    part(img, disc(x, y, 11), ramp("fff3b8 f8cf62 e2a236 b8742a"), 3, hx("7c4c1e"))
    lay(img, "sun")
    fire()


def hills(img: Image.Image, far: Image.Image, tones: str) -> None:
    for up, tone in zip((0, 9), ramp(tones)):
        crest = spline([(14, 162 + up), (40, 157 + up), (80, 163 + up), (130, 158 + up), (180, 162 + up), (207, 159 + up)], 8)
        put(img, AND(poly(crest + [(207, 200), (14, 200)]), far), tone)


def fire() -> None:
    """The flames on the roofs and what flies up from them, four frames."""
    frames, rnd = [], random.Random(9)
    sparks = [(rnd.choice((22, 30, 43, 50, 138, 152)) + rnd.randrange(-5, 6), rnd.random()) for _ in range(16)]
    for f in range(4):
        img, sway = sheet(), (0, 1, 0, -1)[f]
        for i, (x, y, s) in enumerate(FIRES):
            lean, tall = sway * (1 if i % 2 else -1), 1 + 0.14 * math.sin(f * math.pi / 2 + i)
            for k, tone in ((1.0, "c8401c"), (0.72, "f08a2c"), (0.42, "ffdf7a")):
                r = s * k
                put(img, blob([(x + lean, y - r * 2.2 * tall), (x + r * 0.5, y - r * 1.1), (x + r, y - r * 0.2), (x + r * 0.5, y + r * 0.5),
                               (x - r * 0.5, y + r * 0.5), (x - r, y - r * 0.3), (x - r * 0.35 + lean * 0.5, y - r * 1.0)]), hx(tone))
        for i, (x, start) in enumerate(sparks):
            up = (start + f / 4) % 1
            dots(img, [(x + round(math.sin(i + up * 6) * 2), round(138 - up * 32))], hx("ffb04a") if up < 0.6 else hx("c8683c"))
        frames.append(img)
    strip(frames, "fire")


# The trees: a class's own leaves, on the wood of its first year and of later.
def crown(img: Image.Image, role: str, middle: tuple, reach: tuple, size: tuple, rnd: random.Random) -> None:
    (cx, cy), (rx, ry), tufts = middle, reach, []
    for row, gy in enumerate(range(int(cy - ry), int(cy + ry) + 1, 9)):
        for gx in range(int(cx - rx) + (row % 2) * 6, int(cx + rx) + 1, 12):
            x, y = gx + rnd.uniform(-2, 2), gy + rnd.uniform(-2, 2)
            tuft = (x, y, rnd.uniform(*size), rnd.randrange(9999))
            if ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 0.98 and not (KINDS[role]["cut"] == "wisps" and tuft[3] % 5 == 0):
                tufts.append(tuft)
    for tuft in sorted(tufts, key=lambda t: t[1]):
        painted(img, *tuft, KINDS[role])


def timber(img: Image.Image, role: str, m: Image.Image, grain: list, turn: int) -> None:
    """Wood inked along its grain."""
    tones = KINDS[role]["bark"]
    put(img, shift(grow(m), 1, 1), hx("2c1a0e"))
    pen(img, m)
    put(img, m, tones[1])
    put(img, SUB(m, shift(m, -turn, -1)), tones[2])
    put(img, AND(SUB(shift(m, 1, 0), shift(m, turn, 0)), m), tones[0])
    for i, line in enumerate(grain):
        way = blank()
        stroke(way, line, 255)
        put(img, AND(way, shrink(m)), tones[2 if turn > 2 and i % 3 else 3])


def hang(img: Image.Image, role: str, middle: tuple, reach: tuple, taken: list, count: int, off, rnd: random.Random) -> None:
    """What grows in it, clear of what is `taken`."""
    things, spots = [sprite(rows, INK) for rows in KINDS[role]["grown"]], list(taken)
    for _ in range(900):
        x, y = middle[0] + rnd.uniform(-1, 1) * reach[0] * 0.9, middle[1] + rnd.uniform(-1, 1) * reach[1] * 0.9
        if len(spots) - len(taken) >= count:
            return
        if ((x - middle[0]) / reach[0]) ** 2 + ((y - middle[1]) / reach[1]) ** 2 < 0.8 and all(math.hypot(x - a, y - b) > 19 for a, b in spots) and not off(x, y):
            stamp(img, things[len(spots) % 3], x, y)
            spots.append((x, y))


def young(role: str) -> None:
    """The first year: thin, tied to its stake, a twig for each first skill."""
    img, rnd, x, foot, middle, reach = sheet(), random.Random(4), 170, 188, (170, 86), (35, 41)
    crown(img, role, middle, reach, (7.5, 10.5), rnd)
    m = limb([(x + 1, foot, 5.6), (x - 1, foot - 14, 4), (x + 1, foot - 32, 3.4), (x, middle[1] + 8, 2.6), (x - 1, middle[1] - reach[1] * 0.45, 1.2)])
    for pts in ([(x, foot - 2, 3), (x - 9, foot + 1, 1)], [(x + 2, foot - 2, 3), (x + 11, foot + 1, 1)]):
        m = OR(m, limb(pts))
    for sx, sy in SEATS:
        m = OR(m, limb([(x, min(foot - 34, sy + 16), 2.4), ((x + sx) / 2, sy + 8, 1.9), (sx, sy, 1.4)]))
    grain = []
    for _ in range(26):
        gx, gy = x + rnd.randrange(-3, 4), foot - rnd.randrange(2, 58)
        grain.append([(gx, gy), (gx, gy + rnd.randrange(2, 6))])
    timber(img, role, m, grain, 2)
    part(img, box_of(x + 9, foot - 46, x + 12, foot + 2), ramp("e8c48c c0935a 8a6236 5e3b1d"), 1)
    part(img, limb([(x - 3, foot - 36, 1), (x + 5, foot - 38, 1), (x + 12, foot - 37, 1)]), ramp("f08a62 c9452a 8c2a18 5c1a10"), 1)
    hang(img, role, middle, reach, list(SEATS), 4, lambda px, py: abs(px - x) < 8, rnd)
    lay(img, "young_%s" % role)


def grown(role: str) -> None:
    """Some years on, the hero before it."""
    img, rnd, x, foot, middle, reach = sheet(), random.Random(6), 176, 185, (126, 84), (77, 42)
    crown(img, role, middle, reach, (8.5, 12), rnd)
    m = blank()
    for pts in ([(x, foot, 11), (x, foot - 12, 8.4), (x - 1, foot - 34, 7), (x - 3, foot - 56, 6), (x - 9, foot - 76, 4.4), (x - 24, foot - 96, 3), (x - 40, foot - 110, 1.6)],
                [(x - 2, foot - 52, 5), (x + 8, foot - 72, 3.6), (x + 17, foot - 92, 2.4), (x + 20, foot - 108, 1.4)],
                [(x - 7, foot - 72, 3.4), (x - 4, foot - 96, 2.6), (x + 1, foot - 120, 1.5)], [(x - 20, foot - 92, 2.8), (x - 42, foot - 98, 2.2), (x - 66, foot - 104, 1.4)],
                [(x - 4, foot - 5, 6), (x - 15, foot, 3), (x - 24, foot + 2, 1)], [(x + 4, foot - 5, 6), (x + 14, foot - 1, 3), (x + 22, foot + 1, 1)]):
        m = OR(m, limb(pts))
    grain = []
    for _ in range(150):
        gy = foot - rnd.randrange(-2, 92)
        gx = x - max(0, foot - 50 - gy) * 0.2 + rnd.uniform(-10, 9)
        grain.append([(gx, gy), (gx + rnd.choice((-1, 0, 0, 1)), gy + rnd.randrange(3, 10))])
    timber(img, role, m, grain, 3)
    tones = KINDS[role]["bark"]
    for r, tone in ((4.2, tones[3]), (3, tones[1]), (1.6, hx("2c1a0e"))):
        put(img, disc(x - 2, foot - 40, r * 0.75, r), tone)
    hang(img, role, middle, reach, [], 11, lambda px, py: (60 < px < 128 and py > 50) or m.getpixel((round(px), round(py))), rnd)
    lay(img, "grown_%s" % role)


def turf(role: str) -> None:
    lit, mid, dark = KINDS[role]["turf"]
    img, x, y, rx = sheet(), 112, 188, 91
    wash(img, AND(disc(x, y, rx, 9), rag(91, 92, 9)), lit, 0.85)
    shade = AND(disc(x + 6, y + 1, rx * 0.78, 4.6), rag(93, 84, 8))
    put(img, shade, mid)
    hatch(img, shade, dark, 3)
    rnd = random.Random(12)
    for _ in range(63):
        gx, gy, tone = x + rnd.uniform(-rx, rx) * 0.94, y - 1 + rnd.randrange(0, 5), rnd.choice((mid, dark, dark))
        for lean, tall in ((-1, 3), (0, 4), (1, 2)):
            stroke(img, [(gx + lean, gy), (gx + lean * 2, gy - tall)], tone)
    lay(img, "turf_%s" % role)


def of_a_class(role: str) -> None:
    turf(role)
    young(role)
    grown(role)
    # Where its animal sat in the list: it has gone over to the hero.
    pet = sprite(KINDS[role]["animal"])
    img = sheet()
    stamp(img, pencilled(pet), 60, 60)
    mark(img, "first/gone_%s.png" % role, 60, 60)
    # Its leaves, behind a portrait.
    img, rnd, (w, h) = sheet(), random.Random(5), WINDOW
    put(img, box_of(40, 40, 39 + w, 39 + h), hx("cfe0d8"))
    for gy in range(36, 48 + h, 9):
        for gx in range(36, 48 + w, 12):
            painted(img, gx + rnd.uniform(-2, 2), gy + rnd.uniform(-2, 2), rnd.uniform(8, 11), rnd.randrange(9999), KINDS[role])
    wash(img, box_of(40, 40, 39 + w, 39 + h), hx("fff3d0"), 0.16)
    save(img, "first/leaves_%s.png" % role, (40, 40, 40 + w, 40 + h))


# What is written on, and with.
def loop() -> None:
    """The red pen round a word, in four strokes; stretched to the word."""
    way: list = []
    for i in range(0, 392, 2):
        a, more = math.radians(i - 100), 1 + i / 392 * 0.05
        c, s = math.cos(a), math.sin(a)
        p = (round(60 + 24 * more * math.copysign(abs(c) ** 0.62, c)), round(60.4 + 6.6 * (more + i / 392 * 0.12) * math.copysign(abs(s) ** 0.8, s)))
        if not way or p != way[-1]:
            way.append(p)
    way = [p for a, b in zip(way, way[1:]) for p in line_of([a, b])]
    frames = []
    for step in range(1, 5):
        img = sheet()
        dots(img, way[:len(way) * step // 4], LAMP)
        frames.append(img)
    strip(frames, "loop", (60, 60))
    SLICES["first/loop.png"] = [18, 18, "stretch"]


def begin() -> None:
    """The way in: the book's red ribbon, tied over its corner; and gone pale
    while the hero has no name."""
    for name, tones, stitch, edge in (("begin", RED, "e98f6a", "ee9270"), ("begin_pale", ramp("e8d2ac d0b388 aa8a5e 8a6b42"), "f1e0b5", "f3e2bc")):
        img, x, y, right = sheet(), 100, 100, 153
        m = poly([(x, y), (right, y), (right, y + 16), (x, y + 16), (x + 6, y + 8)])
        wash(img, SUB(shift(m, 2, 3), m), hx("1c0f06"), 0.5)
        part(img, m, tones, 2)
        put(img, AND(m, box_of(x, y + 1, right, y + 1)), hx(edge))
        dots(img, [(px, py) for px in range(x + 7, right - 3, 3) for py in (y + 3, y + 13) if m.getpixel((px, py))], hx(stitch))
        put(img, box_of(right - 3, y, right, y + 16), tones[2])
        mark(img, "first/%s.png" % name, right, y)
        SLICES["first/%s.png" % name] = [14, 12, "tile"]


def crayons() -> None:
    """The six numbers as coloured pencils. Standing: the game shows as many
    rows from the top as the number is worth. Lying in their box: as many
    columns from the right."""
    for name, pale in (("crayons", 0.0), ("crayons_pale", 0.3)):
        out = Image.new("RGBA", (3 * 7, 10), (0, 0, 0, 0))
        d = ImageDraw.Draw(out)
        for i, tones in enumerate(NUMBERS.values()):
            lit, dark = (mix(tone, hx("ead6a6"), pale) for tone in ramp(tones))
            d.rectangle([i * 3, 2, i * 3 + 2, 9], fill=lit)
            d.line([i * 3 + 2, 2, i * 3 + 2, 9], fill=dark)
            d.line([i * 3, 1, i * 3 + 2, 1], fill=hx("cfab78") if pale else hx("c9995c"))
            d.point([i * 3 + 1, 0], fill=dark)
        out.save(os.path.join(book.OUT, "first/%s.png" % name), optimize=True)
        STRIPS["first/%s.png" % name] = [3, 10, 7]
    for name, tone in (("shelf", INK), ("shelf_pale", PENCIL)):
        Image.new("RGBA", (25, 1), tone + (255,)).save(os.path.join(book.OUT, "first/%s.png" % name))
    out = Image.new("RGBA", (25 * 7, 4), (0, 0, 0, 0))
    d = ImageDraw.Draw(out)
    for i, tones in enumerate(NUMBERS.values()):
        x, (lit, dark) = i * 25, ramp(tones)
        d.rectangle([x, 0, x + 21, 3], fill=lit)
        d.line([x, 1, x + 21, 1], fill=mix(lit, hx("fffaea"), 0.45))
        d.line([x, 3, x + 21, 3], fill=dark)
        d.line([x + 22, 0, x + 22, 3], fill=hx("f0d6a0"))
        d.line([x + 23, 1, x + 23, 2], fill=hx("f0d6a0"))
        d.line([x + 24, 1, x + 24, 2], fill=dark)
    out.save(os.path.join(book.OUT, "first/pencils.png"), optimize=True)
    STRIPS["first/pencils.png"] = [25, 4, 7]
    out = Image.new("RGBA", (27, 6), hx("8d6a3f") + (255,))
    d = ImageDraw.Draw(out)
    d.rectangle([1, 1, 25, 4], fill=hx("a88656"))
    d.line([1, 5, 25, 5], fill=hx("c9ab74"))
    out.save(os.path.join(book.OUT, "first/pencil_box.png"))
    Image.new("RGBA", (1, 3), hx("8d6a3f") + (255,)).save(os.path.join(book.OUT, "first/notch.png"))


def looks() -> None:
    """The list's other leaf, how the courier looks: the two ribbons over the
    page, the stamp a portrait is printed on (its window, FACE, is for the
    hero's own head), a pan of paint for each hair and each skin, and the
    pen round the chosen ones."""
    for name, foot, tones, edge in (("tab", 15, journal_art.LINEN, hx("7a5a34")), ("tab_open", 18, journal_art.RED, INK)):
        img = sheet()
        journal_art.tab(img, 40, 80, foot, tones, edge)
        mark(img, "first/%s.png" % name, 40, 4)
        SLICES["first/%s.png" % name] = [10, 12, "stretch"]
    x, y, w, h = 40, 40, FACE[0] + 6, FACE[1] + 6
    img, paper = sheet(), pack_art.teeth(40, 40, w, h, 5, 1.5)
    put(img, shift(grow(paper), 2, 2), hx("cdb27c"))
    pen(img, paper, hx("7a5a34"))
    put(img, paper, hx("fffaea"))
    # Printed in one ink, in lines: an oval of light behind the head.
    window = box_of(x + 3, y + 3, x + w - 4, y + h - 4)
    put(img, window, hx("86a5a2"))
    lines = blank()
    ImageDraw.Draw(lines).line([0, 0, 0, 0], fill=0)
    for row in range(y + 3, y + h - 3, 2):
        ImageDraw.Draw(lines).line([x, row, x + w, row], fill=255)
    put(img, AND(window, lines), hx("779693"))
    cx, cy = x + w / 2 - 0.5, y + h / 2 - 1.5
    put(img, AND(window, disc(cx, cy, 18.4, 22.4)), hx("4f6f70"))
    put(img, AND(window, disc(cx, cy, 17.4, 21.4)), hx("dfe6cf"))
    put(img, AND(window, SUB(disc(cx, cy, 17.4, 21.4), disc(cx + 1.5, cy + 1.5, 17, 21))), hx("f4f2dc"))
    put(img, SUB(window, shrink(window)), hx("4f6f70"))
    mark(img, "first/portrait.png", x, y)
    penned("round", (cx, cy + 1), (w / 2 + 1, h / 2 + 0.6), 0.55)
    # Pans out of a paint box: the hair's combed, the skin's wet.
    for name, colours in (("hairs", list(doll_art.HAIRS.values())), ("skins", [skin[0] for skin in doll_art.SKINS.values()])):
        frames = []
        for tones in colours:
            img, (lit, mid, low, dark) = sheet(), [hx(tone) for tone in tones]
            pan, wet = box_of(56, 55, 73, 66, 3), box_of(58, 57, 71, 64, 2)
            put(img, shift(pan, 1, 1), hx("c3a56c"))
            put(img, pan, hx("fffaea"))
            put(img, SUB(pan, shrink(pan)), hx("8d6a3f"))
            put(img, wet, mid)
            if name == "hairs":
                for col, row in ((c, r) for c in range(58, 72) for r in range(57, 65)):
                    strand = round(row + 1.7 * math.sin((col - 57) / 2.6)) % 4
                    if wet.getpixel((col, row)) and strand != 1:
                        img.putpixel((col, row), {0: lit, 2: low, 3: dark}[strand] + (255,))
            else:
                put(img, SUB(wet, shift(wet, 1, 1)), low)
                put(img, AND(wet, blob([(61, 61), (64, 60), (69, 60), (69, 62), (65, 63), (61, 63)], 6)), lit)
            frames.append(img)
        strip(frames, name, (65, 60))
    penned("ring", (65, 60), (13, 8.6), 0.7)


def penned(name: str, middle: tuple, half_size: tuple, square: float) -> None:
    """The red pen round a thing, in four strokes; the less `square`, the
    nearer its corners."""
    way, frames = [], []
    for i in range(0, 392, 2):
        a, more = math.radians(i - 100), 1 + i / 392 * 0.04
        c, s = math.cos(a), math.sin(a)
        p = (round(middle[0] + half_size[0] * more * math.copysign(abs(c) ** square, c)), round(middle[1] + half_size[1] * more * math.copysign(abs(s) ** square, s)))
        if not way or p != way[-1]:
            way.append(p)
    way = [p for a, b in zip(way, way[1:]) for p in line_of([a, b])]
    for step in range(1, 5):
        img = sheet()
        dots(img, way[:len(way) * step // 4], LAMP)
        frames.append(img)
    strip(frames, name, (round(middle[0]), round(middle[1])))


def cards() -> None:
    x0, y0, x1, y1 = 222, 124, 408, 208
    lay(slip((x0, y0, x1, y1), (), ((1, 1), (-1, 1), (1, -1)), 12), "card")
    img = sheet()
    dots(img, [(x, 38) for x in range(19, 206)], hx("a98a58"))
    lay(img, "rule")
    img = sheet()
    put(img, disc(60, 60, 17.6), hx("fbefc2"))
    mark(img, "first/glow.png", 60, 60)
    # A page of the album, and one still blank.
    x0, y0, x1, y1 = 40, 40, 224, 93
    img, m = sheet(), box_of(x0, y0, x1, y1)
    put(img, shift(m, 2, 2), hx("b99a62"))
    put(img, m, CARD[0])
    put(img, AND(m, over(noise(20, 7), 150)), CARD[1])
    put(img, SUB(m, shrink(m)), hx("c9ab74"))
    mark(img, "first/page.png", x0, y0)
    img = sheet()
    edge = [(x, y) for x in range(x0, x1 + 1) for y in (y0, y1)] + [(x, y) for y in range(y0, y1 + 1) for x in (x0, x1)]
    dots(img, [p for p in edge if (p[0] + p[1]) % 6 < 4], PENCIL)
    mark(img, "first/page_empty.png", x0, y0)
    for name, inside in (("photo", "fffaea"), ("photo_empty", "f8edcc")):
        img, m = sheet(), box_of(37, 37, 42 + WINDOW[0], 42 + WINDOW[1])
        put(img, shift(m, 2, 2), hx("b99a62"))
        put(img, m, hx("8d6a3f"))
        put(img, shrink(m), hx(inside))
        put(img, box_of(40, 40, 39 + WINDOW[0], 39 + WINDOW[1]), hx("f1e0b5"))
        mark(img, "first/%s.png" % name, 40, 40)
    # The red pen round the page chosen, in four strokes.
    way = [p for a, b in (((-2, 9), (-2, -1)), ((-1, -2), (186, -2)), ((187, -1), (187, 55)), ((186, 56), (-1, 56)), ((-2, 55), (-2, 4)), ((-2, 3), (-3, -5)))
           for p in line_of([(x0 + a[0], y0 + a[1]), (x0 + b[0], y0 + b[1])])]
    frames = []
    for step in range(1, 5):
        img, n = sheet(), len(way) * step // 4
        dots(img, way[:n], LAMP)
        dots(img, [(x, y - 1) for x, y in way[len(way) // 8:min(n, len(way) // 3)]], LAMP)
        frames.append(img)
    strip(frames, "page_chosen", (x0, y0))
    # Where the player left off.
    img, x, y = sheet(), 60, 60
    m = poly([(x, y - 4), (x + 8, y - 4), (x + 8, y + 17), (x + 4, y + 13), (x, y + 17)])
    put(img, shift(m, 2, 2), hx("c9ab74"))
    part(img, m, RED, 1)
    dots(img, [(px, py) for py in range(y, y + 13, 2) for px in (x + 1, x + 7)], hx("e98f6a"))
    mark(img, "first/bookmark.png", x, y)
    # A slip for what the page has to ask or say, over the left page's foot.
    for name, y0 in (("note", 177), ("note_large", 167)):
        img, m = sheet(), box_of(17, y0, 207, 209)
        put(img, shift(m, 2, 2), hx("8d6a3f"))
        put(img, m, CARD[0])
        put(img, AND(m, over(noise(20, 11), 150)), CARD[1])
        put(img, SUB(m, shrink(m)), hx("9a7a4a"))
        put(img, disc(112, y0 + 1, 2.6), INK)
        put(img, disc(112, y0 + 1, 1.7), LAMP)
        dots(img, [(111, y0)], hx("ffd9c4"))
        lay(img, name)


# The mark of each letter carried: Saltmere, Blackiron, Greyhold, the
# Frostgate, and the fifth.
MARKS = (("""
....KKKK....K
..KKKKKKK..KK
.KK.KKKKKKKKK
KKKKKKKKKKKKK
.KKKKKKKKK.KK
..KKKKKKK..KK
....KKKK....K
""", "3f5f7c"), ("""
..KKKKK..
KKK.K.KKK
KK..K..KK
K...K...K
....K....
....K....
....K....
....K....
""", "3a2414"), ("""
K.K.K...K.K.K
KKKKK...KKKKK
.KKK.K.K.KKK.
.KKKKKKKKKKK.
.KKKKKKKKKKK.
.KKKKK.KKKKK.
.KKKK...KKKK.
.KKKK...KKKK.
""", "b03a1e"), ("""
....K....
.K..K..K.
..K.K.K..
...KKK...
KKKKKKKKK
...KKK...
..K.K.K..
.K..K..K.
....K....
""", "4f7ba4"), ("""
......K......
.....KKK.....
.....K.K.....
....K...K....
...K.K.K.K...
..K.K.K...KK.
.K.........KK
KKKKKKKKKKKKK
""", "5e4b8e"))


def postmarks() -> None:
    for i, (rows, ink) in enumerate(MARKS):
        x, y, m, img = 60, 60, blank(), sheet()
        for r in (11.4, 12.2, 8.8):
            dots(m, ring(x, y, r), 255)
        emblem = sprite(rows)
        for ey in range(emblem.height):
            for ex in range(emblem.width):
                if emblem.getpixel((ex, ey))[3]:
                    m.putpixel((x - emblem.width // 2 + ex, y - emblem.height // 2 + ey), 255)
        wash(img, AND(m, over(noise(2.6, 9 + i * 3), 34)), hx(ink), 0.66)
        mark(img, "first/mark_%d.png" % (i + 1), x, y)


# The hero at half size, for the portraits.
def half(art: Image.Image, other: Image.Image = None) -> Image.Image:
    """Of each four pixels the one that says most, then inked round afresh. `other`: the same drawing in other colours,
    halved by the very same pixels."""
    w, h = art.width // 2, art.height // 2
    out, a, b = Image.new("RGBA", (w, h), (0, 0, 0, 0)), art.load(), (other or art).load()
    o = out.load()

    def light(at):
        return a[at][0] * 0.3 + a[at][1] * 0.6 + a[at][2] * 0.1
    for y in range(h):
        for x in range(w):
            four = sorted((at for at in ((x * 2 + i, y * 2 + j) for j in (0, 1) for i in (0, 1)) if a[at][3] > 128), key=light)
            if len(four) < 2:
                continue
            dark, lit = [at for at in four if light(at) < 62], [at for at in four if light(at) >= 62]
            tones = [a[at] for at in lit]
            pick = dark[0] if len(dark) > 2 or not lit else max(lit, key=lambda at: (tones.count(a[at]), light(at)))
            o[x, y] = (mix(b[dark[0]][:3], b[pick][:3], 0.38) if len(dark) == 2 and lit else b[pick][:3]) + (255,)
    solid = [(x, y) for y in range(h) for x in range(w) if o[x, y][3]]
    for x, y in solid:
        if any(not (0 <= x + i < w and 0 <= y + j < h) or not o[x + i, y + j][3] for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))):
            o[x, y] = INK + (255,)
    return out


def small_hero(folder: str) -> dict:
    """Each layer of the doll halved where it lies; doll.json's order holds."""
    doll, places = json.load(open(os.path.join(folder, "doll.json"), encoding="utf-8")), {}
    flat = Image.new("RGBA", (214, 160), (0, 0, 0, 0))
    plain = {"head": "Human-Worker-Red", "body": "Human-Worker-Red", "weapon": "none", "shield": "none", "hands": "bare", "feet": "plain"}
    whole = {}
    for name, at in doll["at"].items():
        art = Image.new("RGBA", (214, 160), (0, 0, 0, 0))
        art.paste(Image.open(os.path.join(folder, name + ".png")).convert("RGBA"), tuple(at))
        whole[name] = art
        small = half(art)
        box = small.getchannel("A").getbbox()
        if box:
            path = os.path.join(book.OUT, "first/hero", name + ".png")
            os.makedirs(os.path.dirname(path), exist_ok=True)
            small.crop(box).save(path, optimize=True)
            places[name] = list(box[:2])
    # Nobody yet: the plain hero in pencil, in the window of an empty page.
    for step in doll["order"]:
        name = step["layer"].format(**plain)
        if name in whole:
            flat.alpha_composite(whole[name])
    img = Image.new("RGBA", WINDOW, (0, 0, 0, 0))
    img.paste(pencilled(half(flat)), (-23, -4))
    img.save(os.path.join(book.OUT, "first/nobody.png"), optimize=True)
    # And at full size, on the left page of a book not begun.
    page = sheet()
    page.paste(pencilled(flat), (-15, 32))
    lay(page, "nobody_page")
    return places


def marks() -> dict:
    """The two pages' marks: boxes [x, y, w, h], middles [x, y]."""
    left = {
        "sentence": [19, 12, 110, 9], "name": [20, 21, 185, 17], "name_sizes": [44, 40, 36, 32, 28, 24], "name_room": 132, "nib": [3, 37],
        "sky": [13, 41, 196, 152], "light": [20, 50, 22, 22], "hero": [-15, 32], "seats": [list(s) for s in SEATS], "icon": [-8, -8],
    }
    create = dict(left, **{
        "sizes": {"sentence": [22, 28], "seat": [18, 24], "choice": [18, 24], "lead": [18, 22], "legend": [16, 20], "row": [20, 24], "line": [18, 24], "class": [30, 30],
                  "words": [18, 24], "tag": [18, 20], "value": [26, 26], "begin": [22, 26], "tab": [18, 20]},
        "animal": [145, 194], "seat_names": {"under": 16.4, "lead": 6.6, "wide": 38, "right": 210},
        "night": {"words": [23, 199, 160, 9], "gap": 12, "loop": 4, "finger": 15, "key": [205, 198], "lit": [17, 195]},
        "lead": [243, 10, 80, 7], "tabs": {"right": 410, "gap": 2, "pad": 5, "touch": [2, 15], "words": [9.8, 10.8], "key": 5}, "lit": [219, -7],
        "faces": {"at": [221, 21], "step": 47, "size": [FACE[0] + 6, FACE[1] + 6], "window": [4, 4, FACE[0] - 2, FACE[1] - 2], "from": [89, 7], "unlit": "efe4c6"},
        "pans": {"name": 226, "first": 278, "step": 27, "rows": {"hair": 85, "skin": 105}, "room": [27, 18]},
        "rows": {"first": 24.4, "step": 14.7, "count": 7, "box": [219, -7, 191, 15], "animal": [[228, 8], [231, 8]], "name": 243, "gap": 6, "loop": 3,
                 "crayons": [386, 4], "crayon_step": 4, "crayon_tall": 10},
        "card": {"box": [222, 124, 187, 85], "name": [234, 128, 84, 13], "notches": [328, 131, 74, 7], "words": [234, 142, 168, 15], "leads": [7.2, 8.4],
                 "numbers": {"at": [234, 159], "step": 28.17, "tag": [0, 6], "value": 5, "gap": 2, "box": [0, 10], "pencil": [1, 11], "long": 25, "notch": [1, 16]},
                 "skill": [234, 184, 168, 15], "rules": [[234, 158, 168], [234, 181, 168]], "rule_tone": "d8c08c"},
        "begin": {"at": [424, 200], "tall": 17, "key": [13, 3], "after_key": 4, "end": 12},
    })
    saves = dict(left, **{
        "sizes": {"sentence": [22, 28], "title": [22, 28], "legend": [16, 20], "hero": [26, 30], "line": [18, 24], "number": [18, 18], "empty": [24, 28], "act": [18, 24],
                  "note": [18, 24], "begin": [22, 26]},
        "animal": [31, 194], "grown_from": 8, "postmarks": {"last": [190, 24], "step": 23, "span": 60, "half": 12},
        "acts": {"at": [19, 199], "tall": 13, "finger": 15, "words": 204, "gap": 14, "right": 205}, "note": [24, 182, 176, 25], "note_large": [24, 172, 176, 35],
        "title": [224, 10, 90, 9], "legend": [320, 11, 86, 7],
        "pages": {"first": [223, 24], "step": 58, "count": 3, "box": [0, 0, 185, 54], "window": [5, 5, WINDOW[0], WINDOW[1]], "hero": [-22, -4],
                  "name": [73, 4, 96, 12], "words": [73, 16, 110, 34], "lead": 7.8, "number": [168, 5, 11, 8], "bookmark": [170, 0], "bare": 8, "faint": 0.4},
        "begin": {"at": [424, 200], "tall": 17, "key": [13, 3], "after_key": 4, "end": 12},
    })
    return {"create": create, "saves": saves}


def main() -> None:
    if len(sys.argv) > 1:
        book.OUT = sys.argv[1]
    os.makedirs(os.path.join(book.OUT, "first"), exist_ok=True)
    desk()
    quill()
    scenes()
    for role in ROLES:
        of_a_class(role)
    loop()
    begin()
    crayons()
    looks()
    cards()
    postmarks()
    out = {"scale": 3, "page": [WIDE, TALL], "places": book.PLACES, "stamps": book.STAMPS, "strips": STRIPS, "slices": SLICES, "numbers": list(NUMBERS), **marks()}
    out["small_hero"] = small_hero(os.path.join(book.OUT, "doll"))
    out["small_dyes"] = doll_art.dyes(doll_art.layers(), lambda art, other: (half(art), half(art, other)))
    with open(os.path.join(book.OUT, "first.json"), "w", encoding="utf-8") as f:
        json.dump(out, f, indent=1)


if __name__ == "__main__":
    main()

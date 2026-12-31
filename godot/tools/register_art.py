#!/usr/bin/env python3
"""Captain Hale's register, a page of the courier's field book: the ruled
spread, the lamp and the red pencil by a name, what each of the seven left
behind (from the garrison's own sheet, tools/hand/garrison.py: pack that
first), the captain's signature. Drawn with the journal's pen (journal_kit.py,
journal_art.py) and saved the same way: assets/ui/book/register/ and
register.json, which says where it lies.

Run from godot/: python3 tools/register_art.py assets/ui/book (needs Pillow).
"""
import sys

import journal_art
from journal_art import *

RULE, MARGIN, DAMP = hx("cfb079"), hx("c98a6a"), hx("d9bb82")
RED_LT, RED_DK = hx("c8483a"), hx("8f2a20")
# Where a row begins on each page, and how tall it is.
PAGES_X, ROW_Y, ROW_H = (20, 222), 36, 43
SPOTS = [(PAGES_X[0], ROW_Y + ROW_H * i) for i in range(4)] + [(PAGES_X[1], ROW_Y + ROW_H * i) for i in range(3)]
MEN = ["dunn", "cobb", "hask", "ness", "orrin", "fitch", "tully"]


def keep(img, x, y, ink=INK):
    """Greyhold's keep, as the fort's clerk drew it at the head of a page: two towers, a gate, a flag."""
    stone = [hx(c) for c in ("e8dcc0", "cdbb95", "a48f68", "7d6a4a")]
    for x0, w, h in ((x - 17, 9, 22), (x + 8, 9, 22), (x - 9, 18, 16)):
        m = blank()
        d = ImageDraw.Draw(m)
        d.rectangle([x0, y - h, x0 + w, y], fill=255)
        for k in range(x0, x0 + w + 1, 4):
            d.rectangle([k, y - h - 3, k + 1, y - h], fill=255)
        part(img, m, stone, 2, ink)
    put(img, poly([(x - 3, y), (x - 3, y - 6), (x, y - 9), (x + 3, y - 6), (x + 3, y)]), hx("5e4a30"))
    for a, b in ((x - 13, y - 14), (x + 12, y - 14), (x - 5, y - 12), (x + 4, y - 12)):
        dots(img, [(a, b), (a, b + 1), (a, b + 2)], ink)
    stroke(img, [(x, y - 17), (x, y - 27)], ink)
    part(img, poly([(x + 1, y - 27), (x + 9, y - 25), (x + 1, y - 22)]), RED, 1, ink)
    stroke(img, [(x - 24, y + 1), (x + 24, y + 1)], ink)
    dots(img, [(x - 28, y + 1), (x - 26, y + 1), (x + 26, y + 1), (x + 28, y + 1)], ink)


def ruled(img):
    """The spread as he ruled it: a double line under the head, one under each man, the margin in red; a mug stood here, damp got in there."""
    wash(img, AND(AND(over(noise(26, 41), 150), journal_art.PAGES), OR(disc(20, 206, 46, 30), disc(404, 14, 40, 26))), DAMP, 0.35)
    for r, k in ((15, 0.42), (14, 0.2), (12.6, 0.3)):
        m = blank()
        dots(m, ring(188, 196, r), 255)
        wash(img, AND(m, over(noise(5, 8), 84)), hx("8a5a2c"), k)
    for x0 in PAGES_X:
        for y in (32, 34):
            stroke(img, [(x0 - 2, y), (x0 + 184, y)], hx("a88656") if y == 34 else RULE)
        for i in range(4):
            y = ROW_Y + ROW_H * (i + 1) - 3
            stroke(img, [(x0, y), (x0 + 182, y)], RULE)
        stroke(img, [(x0 + 15, 34), (x0 + 15, 206)], MARGIN)
        stroke(img, [(x0 + 145, 34), (x0 + 145, 206 if x0 == PAGES_X[0] else ROW_Y + ROW_H * 3 - 3)], RULE)
    # A blot where the pen rested, and three that flew off it.
    put(img, blob([(203, 150), (206, 152), (205, 156), (201, 155)]), hx("5a3a20"))
    dots(img, [(199, 159), (207, 160), (204, 162)], hx("7d5f3e"))


def lamp(img, x, y, lit):
    """The post's lamp in the margin."""
    glass = blank()
    ImageDraw.Draw(glass).rectangle([x - 2, y - 2, x + 2, y + 3], fill=255)
    if lit:
        wash(img, disc(x, y + 1, 7), hx("f6c96a"), 0.55)
        wash(img, disc(x, y + 1, 5), hx("fbe3a4"), 0.8)
    pen(img, glass)
    put(img, glass, hx("f5b840") if lit else hx("e2d0a0"))
    if lit:
        dots(img, [(x + 1, y - 1), (x, y), (x + 1, y), (x - 1, y + 1), (x, y + 1), (x + 1, y + 1), (x - 1, y + 2), (x, y + 2), (x + 1, y + 2)], hx("fdeeb0"))
        dots(img, [(x, y + 1), (x, y + 2)], hx("fffdf0"))
    else:
        stroke(img, [(x + 1, y - 2), (x + 1, y + 3)], hx("c4aa74"))
    stroke(img, [(x - 3, y + 5), (x + 3, y + 5)], INK)
    stroke(img, [(x - 2, y - 4), (x + 2, y - 4)], INK)
    dots(img, [(x - 1, y - 5), (x + 1, y - 5), (x - 1, y - 6), (x + 1, y - 6), (x, y - 7)], INK)


def struck(img, y, seed):
    """A red pencil drawn through a name, there and most of the way back, no harder than it takes: two soft lines that lean on each other."""
    rnd = random.Random(seed)
    lean = rnd.choice((-1, 1))
    there = [(3, y + 4), (34, y + 4 + (lean > 0)), (72, y + 4), (112, y + 3 + (lean < 0))]
    back = [(112, y + 3 + (lean < 0)), (80, y + 6), (40, y + 7), (16 + seed % 9, y + 6)]
    m = blank()
    for way in (there, back):
        stroke(m, way, 255)
    wash(img, OR(m, shift(m, 0, 1)), RED_LT, 0.5)
    wash(img, m, RED_DK, 0.85)
    wash(img, AND(m, over(noise(4, seed), 140)), RED_LT, 0.8)


def pencil(img, x, y):
    """Sharpened to its last third by fifty years of duty lists: its point on the name."""
    a = math.radians(-24)
    c, s = math.cos(a), math.sin(a)
    to = lambda u, v: (x + u * c - v * s, y + u * s + v * c)
    body = poly([to(9, -3), to(40, -3), to(40, 3), to(9, 3)])
    put(img, shift(OR(body, poly([to(0, 0), to(9, -3), to(9, 3)])), 2, 3), hx("cfb079"))
    pen(img, OR(body, poly([to(0, 0), to(9, -3), to(9, 3)])))
    put(img, poly([to(0, 0), to(9, -3), to(9, 3)]), hx("e6c28c"))
    put(img, poly([to(0, 0), to(3, -1), to(3, 1)]), RED_DK)
    put(img, body, hx("b3352c"))
    put(img, poly([to(9, -3), to(40, -3), to(40, -1), to(9, -1)]), hx("dd7150"))
    put(img, poly([to(9, 2), to(40, 2), to(40, 3), to(9, 3)]), hx("832a1e"))
    put(img, poly([to(37, -3), to(40, -3), to(40, 3), to(37, 3)]), hx("d9a441"))


def thing(img, name, x, y):
    """What he left, from the world's own sheet, in this book's inks."""
    here = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../assets/world/garrison")
    at = json.load(open(here + ".json"))[name + "_left"]["at"]
    art = Image.open(here + ".png").convert("RGBA").crop((at[0], at[1], at[0] + at[2], at[1] + at[3]))
    px = art.load()
    for j in range(art.height):
        for i in range(art.width):
            r, g, b, a = px[i, j]
            if a:
                px[i, j] = (INK if r + g + b < 190 else mix((r, g, b), hx("f1d9a4"), 0.22)) + (255,)
    wash(img, disc(x, y + art.height // 2 - 1, art.width // 2 + 2, 3), hx("cfb079"), 0.8)
    lay(img, art, x - art.width // 2, y - art.height // 2)


def seal(img, x, y):
    """Greyhold's red wax, the keep pressed in it."""
    m = OR(OR(disc(x, y, 9), disc(x - 5, y + 5, 5)), OR(disc(x + 5, y + 4, 5.4), disc(x + 5, y - 5, 4.6)))
    put(img, shift(grow(m), 1, 2), hx("b99a62"))
    part(img, m, [hx("e2734f"), LAMP, hx("8a2816"), hx("641a10")], 2, hx("4a160e"))
    dots(img, ring(x, y, 7), hx("8a2816"))
    rows_ = ["#.#.#", "#####", ".###.", ".###.", ".#.#.", "##.##"]
    for dy, tone in ((1, hx("7c2414")), (0, hx("f0906c"))):
        dots(img, [(x - 2 + i, y - 3 + j + dy) for j, row in enumerate(rows_) for i, k in enumerate(row) if k == "#"], tone)


def scrawl(img, x, y):
    """How a captain signs: fast, once, with a tail."""
    pts = [(x, y + 2), (x + 5, y - 9), (x + 7, y - 1), (x + 3, y + 4), (x + 12, y - 4), (x + 17, y - 5), (x + 15, y + 1), (x + 21, y - 3), (x + 25, y + 1),
           (x + 31, y - 10), (x + 30, y + 1), (x + 37, y - 3), (x + 41, y + 1), (x + 58, y - 2), (x + 70, y - 6)]
    stroke(img, pts, INK)
    stroke(img, [(a + 1, b) for a, b in pts[:12]], INK)
    stroke(img, [(x + 66, y + 4), (x + 30, y + 7), (x + 2, y + 6), (x + 14, y + 9), (x + 52, y + 8)], INK)


def dry_pen(img, x, y):
    """The captain's pen, laid down before the last line."""
    m = limb([(x, y, 0.8), (x + 8, y - 3, 1.3), (x + 26, y - 9, 1.6), (x + 40, y - 13, 1.0)])
    put(img, shift(grow(m), 1, 2), hx("cfb079"))
    part(img, m, [hx("c98f5c"), hx("8c5a2e"), hx("5e3b1d"), hx("40230f")], 1)
    part(img, limb([(x - 4, y + 2, 0.7), (x, y, 1.2), (x + 5, y - 2, 1.2)]), [hx("d6d8de"), hx("9aa0b2"), hx("626880"), hx("4a5878")], 1)


def register(out):
    page = Layers(out, "register")
    page.lay("register/ruled", ruled)
    page.stamp("register/keep", lambda i: keep(i, 60, 60), (60, 60))
    page.stamp("register/lamp", lambda i: lamp(i, 60, 60, False), (60, 60))
    page.stamp("register/lamp_lit", lambda i: lamp(i, 60, 60, True), (60, 60))
    page.stamp("register/pencil", lambda i: pencil(i, 60, 90), (60, 90))
    page.stamp("register/seal", lambda i: seal(i, 60, 60), (60, 60))
    page.stamp("register/scrawl", lambda i: scrawl(i, 60, 60), (60, 60))
    page.stamp("register/pen", lambda i: dry_pen(i, 60, 60), (60, 60))
    page.strip("register/stroke", [lambda i, k=k: struck(i, 40, 11 + k * 7) for k in range(3)], (3, 44))
    for name in MEN:
        page.stamp("register/" + name, lambda i: thing(i, name, 60, 60), (60, 60))
    page.lay("register/slip", lambda i: paper(i, 224, 11, 404, 28))
    rows_ = []
    for x, y in SPOTS:
        rows_.append({"touch": [x - 2, y - 1, 186, ROW_H - 2], "lamp": [x + 6, y + 14], "name": [x + 20, y + 3, 78, 11], "relieved": [x + 98, y + 4, 44, 9],
                      "remark": [x + 20, y + 16, 122, 22], "thing": [x + 165, y + 19]})
    x, y = PAGES_X[1], ROW_Y + ROW_H * 3
    page.save({"title": [66, 14, 136, 14], "said": [222, 15, 184, 10], "asks": [228, 16, 172, 8], "keep": [44, 30], "rows": rows_,
               "closing": [x + 20, y + 3, 160, 9], "scrawl": [x + 30, y + 27], "seal": [x + 160, y + 18], "pen": [x + 122, y + 32]})


if __name__ == "__main__":
    journal_art.DESK, _, journal_art.PAGES = book()
    journal_art.CLEAN = journal_art.DESK.copy()
    journal_art.FLAT = Image.new("RGB", (W, H), PAPER[0])
    register(sys.argv[1])
    check(sys.argv[1], "register")

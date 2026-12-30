#!/usr/bin/env python3
"""The courier's desk: the pieces every menu that isn't a page of the field
book is made of (UiStyle), drawn in code by the hand that drew the book. Our
own art, CC0 like the rest of the repo's code.

A big sheet of paper is cut from paper.png, so its stains never stretch and
never meet a seam; its worn edge, its leaf beneath and its leather corners are
laid over it. Everything else is a nine-slice whose middle is plain or dashed
in step. A pixel here is SCALE on the canvas; the table's are the book's, 3.

desk.json says how each piece is cut, in canvas pixels, left, top, right and
bottom: "margins" the slices, "content" where the words begin (what the pages
were laid out for: a piece redrawn keeps it), "expand" what is drawn past the
control's own edge.

Run from godot/: python3 tools/desk_art.py [OUT] (needs Pillow; reads nothing).
"""
import json
import math
import os
import random
import sys

from PIL import Image, ImageChops, ImageDraw

SCALE = 2
TABLE_SCALE = 3
OUT = "assets/ui/desk"


def hx(code: str, alpha: int = 255) -> tuple:
    return tuple(int(code[i:i + 2], 16) for i in (0, 2, 4)) + (alpha,)


def ramp(codes: str) -> list:
    """Tones from the lit to the darkest."""
    return [hx(code) for code in codes.split()]


INK, NIGHT, LAMP = ramp("3a2414 1c120a b03a1e")
WOOD, LINE, RULE = ramp("5e3b1d 9a7a4a d8c08c")
# The page's tones, the darkest still 4.5 to 1 under the faded ink
# (test_ui_kit).
PAGE = ramp("f7e9c6 f4e5be f2e2b8")
CARD = ramp("fffdf2 fbf3da e8d8ae")
RED = ramp("e2734f b03a1e 7c2414 4a160e")
LINEN = ramp("f3e4ba e0ca98 b99a62 7a5a34")
LEATHER = ramp("dcb47a b98a50 9a6e3c 7c5630")
BRASS = ramp("f6dc8a d9a441 8a6420")
PENCIL = hx("a98f68")
SHADE = hx("3a2414", 84)
DUSKY = hx("0d0703", 140)

PIECES: dict = {}


# Masks, 255 where the thing is.
def none(w: int, h: int) -> Image.Image:
    return Image.new("L", (w, h), 0)


def shift(m: Image.Image, dx: int, dy: int) -> Image.Image:
    out = none(*m.size)
    out.paste(m, (dx, dy))
    return out


AND, OR, SUB = ImageChops.darker, ImageChops.lighter, ImageChops.subtract


def grow(m: Image.Image) -> Image.Image:
    return OR(OR(OR(OR(m, shift(m, 1, 0)), shift(m, -1, 0)), shift(m, 0, 1)), shift(m, 0, -1))


def shrink(m: Image.Image, n: int = 1) -> Image.Image:
    for _ in range(n):
        inside = AND(AND(shift(m, 1, 0), shift(m, -1, 0)), AND(shift(m, 0, 1), shift(m, 0, -1)))
        m = AND(m, inside)
    return m


def ring(m: Image.Image, inset: int = 0) -> Image.Image:
    """The line `inset` in from a shape's edge, following it."""
    return SUB(shrink(m, inset), shrink(m, inset + 1))


def poly(size: tuple, points: list) -> Image.Image:
    m = none(*size)
    ImageDraw.Draw(m).polygon(points, fill=255, outline=255)
    return m


def disc(size: tuple, cx: float, cy: float, r: float, ry: float = 0) -> Image.Image:
    m, ry = none(*size), ry or r
    m.putdata([255 if ((x - cx) / r) ** 2 + ((y - cy) / ry) ** 2 <= 1 else 0 for y in range(size[1]) for x in range(size[0])])
    return m


def block(size: tuple, x0: int, y0: int, x1: int, y1: int, corner: str = "") -> Image.Image:
    """A rectangle, its corners stepped ("step") or bitten as an old label's
    are ("bite")."""
    m = none(*size)
    ImageDraw.Draw(m).rectangle([x0, y0, x1, y1], fill=255)
    bite = {"": [], "step": [(0, 0)], "round": [(0, 0), (1, 0), (0, 1)],
            "bite": [(x, y) for x in range(3) for y in range(3) if x * x + y * y <= 6]}[corner]
    for dx, dy in bite:
        for x, y in ((x0 + dx, y0 + dy), (x1 - dx, y0 + dy), (x0 + dx, y1 - dy), (x1 - dx, y1 - dy)):
            if 0 <= x < size[0] and 0 <= y < size[1]:
                m.putpixel((x, y), 0)
    return m


def noise(w: int, h: int, scale: float, seed: int) -> Image.Image:
    """Smooth noise, 0 to 255."""
    rnd = random.Random(seed)
    small = Image.new("L", (int(w / scale) + 3, int(h / scale) + 3))
    small.putdata([rnd.randrange(256) for _ in range(small.width * small.height)])
    return small.resize((int(small.width * scale), int(small.height * scale)), Image.BICUBIC).crop((0, 0, w, h))


def put(img: Image.Image, m: Image.Image, color: tuple) -> None:
    img.paste(color, (0, 0) + img.size, m)


def dots(img: Image.Image, points: list, color: tuple, dash: int = 1, gap: int = 0) -> None:
    """Pixels in order, `dash` drawn and `gap` skipped."""
    for i, (x, y) in enumerate(points):
        if i % (dash + gap) < dash and 0 <= x < img.width and 0 <= y < img.height:
            img.putpixel((x, y), color)


def line(x0: int, y0: int, x1: int, y1: int) -> list:
    n = max(abs(x1 - x0), abs(y1 - y0), 1)
    return [(round(x0 + (x1 - x0) * i / n), round(y0 + (y1 - y0) * i / n)) for i in range(n + 1)]


def round_of(w: int, h: int, inset: int = 0) -> list:
    """The pixels round a rectangle, from its top left corner."""
    x1, y1 = w - 1 - inset, h - 1 - inset
    return (line(inset, inset, x1, inset) + line(x1, inset + 1, x1, y1) + line(x1 - 1, y1, inset, y1) + line(inset, y1 - 1, inset, inset + 1))


def sheet(w: int, h: int) -> Image.Image:
    return Image.new("RGBA", (w, h), (0, 0, 0, 0))


# What a thing drawn by hand is written in, a letter a pixel.
LETTERS = {"K": INK, "W": hx("fffaea"), "T": hx("b47c44"), "t": hx("8c5a2e"), "B": hx("6d93a8"), "b": hx("3f5f7c"), "c": hx("b4d0d6"),
           "N": hx("1f2638"), "n": hx("4a5878"), "r": RED[0], "R": RED[1], "q": RED[2],
           "Y": BRASS[0], "y": BRASS[1], "z": BRASS[2]}


def drawn(img: Image.Image, rows: str, x: int = 0, y: int = 0) -> Image.Image:
    """`rows` written on `img` from x, y; the mask of what they cover."""
    m = none(*img.size)
    for j, row in enumerate(rows.strip("\n").split("\n")):
        for i, letter in enumerate(row):
            if letter != ".":
                img.putpixel((x + i, y + j), LETTERS[letter])
                m.putpixel((x + i, y + j), 255)
    return m


def save(img: Image.Image, name: str, scale: int = SCALE) -> None:
    os.makedirs(OUT, exist_ok=True)
    img.resize((img.width * scale, img.height * scale), Image.NEAREST).save(os.path.join(OUT, name + ".png"), optimize=True)


def piece(img: Image.Image, name: str, margins: tuple, content: tuple, expand: tuple = (0, 0, 0, 0)) -> None:
    """A nine-slice: `margins` and `expand` in art pixels, `content` on the
    canvas, where the pages count."""
    save(img, name)
    PIECES[name] = {"margins": [v * SCALE for v in margins], "content": list(content), "expand": [v * SCALE for v in expand]}


# The big sheet.
PAPER = (640, 368)


def paper() -> None:
    """What every sheet is cut from, mottled and flecked, and the ring a cup
    left, laid by UiStyle.Sheet in a corner, where no words stand."""
    w, h = PAPER
    img = Image.new("RGBA", PAPER)
    broad, mid, fine = (noise(w, h, scale, seed).load() for scale, seed in ((66, 3), (25, 4), (6, 5)))
    px, rnd = img.load(), random.Random(8)
    for y in range(h):
        for x in range(w):
            dark = (broad[x, y] - 128) * 0.75 + (mid[x, y] - 128) * 0.45 + (fine[x, y] - 128) * 0.22
            px[x, y] = PAGE[0 if dark < -6 else 1 if dark < 26 else 2]
    for _ in range(300):
        x, y = rnd.randrange(w - 2), rnd.randrange(h - 2)
        for i in range(rnd.choice((1, 1, 2, 3))):
            px[min(w - 1, x + i), y] = hx("e6d2a0")
    save(img, "paper")
    cup = sheet(62, 60)
    for step in range(720):
        a = step * math.pi / 360
        # Wettest at its top left: the rest is off the page.
        wet = math.cos(a - 3.9) + rnd.uniform(-0.3, 0.3)
        for k in (0, 1):
            if wet > (-0.3 if k == 0 else 0.35):
                cup.putpixel((round(30 + (28 + k) * math.cos(a)), round(29 + (28 + k) * math.sin(a) * 0.97)), hx("d6bc84", 165 if wet > 0.2 else 100))
    save(cup, "cup")


def worn(img: Image.Image, seed: int, reach: int) -> None:
    """Browned along the edge, more in some places than others."""
    w, h = img.size
    swell = noise(w, h, 9, seed).load()
    px = img.load()
    for y in range(h):
        for x in range(w):
            edge = min(x, y, w - 1 - x, h - 1 - y)
            deep = reach + (swell[x, y] - 128) / 128 * 2.2
            if 0 < edge <= deep:
                px[x, y] = hx("8d6a3f", 96 if edge <= deep * 0.4 else 44)


def big_sheet() -> None:
    """Round the paper: a second leaf stepped out under it and its shadow on
    the table; over it its edge, chipped, browned and ruled in thin ink. The
    outermost pixel is drawn here, not cut from the paper."""
    w, h = 60, 60
    img = sheet(w, h)
    body = (3, 2, 50, 49)
    put(img, block(img.size, body[0] + 4, body[1] + 5, body[2] + 5, body[3] + 7, "step"), DUSKY)
    under = block(img.size, body[0] + 2, body[1] + 2, body[2] + 2, body[3] + 2)
    put(img, under, hx("dfc692"))
    put(img, ring(under), WOOD)
    piece(img, "sheet_under", (10, 10, 16, 16), (22, 22, 22, 22), (3, 2, 9, 10))
    # Long, so the worn places come round once on most pages.
    img = sheet(360, 220)
    whole = block(img.size, 0, 0, 359, 219)
    worn(img, 21, 6)
    d = ImageDraw.Draw(whole)
    for x, n in ((58, 7), (139, 3), (236, 12), (302, 4)):
        d.line([(x, 0), (x + n, 0)], fill=0)
        d.line([(x - 27, 219), (x - 27 + n, 219)], fill=0)
    for y, n in ((61, 5), (133, 11)):
        d.line([(0, y), (0, y + n)], fill=0)
        d.line([(359, y + 22), (359, y + 22 + n)], fill=0)
    dots(img, line(1, 1, 358, 1) + line(1, 2, 1, 218), hx("fffaea", 150))
    put(img, SUB(none(360, 220).point(lambda _: 255), whole), (0, 0, 0, 0))
    put(img, ring(whole), WOOD)
    # The rule, where the pen skipped here and there.
    rule = round_of(360, 220, 5)
    dots(img, rule, hx("a8854e", 190))
    for at in (120, 121, 430, 431, 432, 700, 905, 906):
        dots(img, [rule[at]], hx("a8854e", 70))
    piece(img, "sheet_edge", (16, 16, 16, 16), (22, 22, 22, 22))


CORNER = 22


def corners() -> None:
    """The leather the sheet is tucked under: four in a row, from the top left
    round by lines; each starts 2 out from the sheet's corner."""
    img = sheet(CORNER * 4, CORNER)
    for i, (sx, sy) in enumerate(((1, 1), (-1, 1), (1, -1), (-1, -1))):
        one, size = sheet(CORNER, CORNER), (CORNER, CORNER)
        at = lambda x, y: (x if sx > 0 else CORNER - 1 - x, y if sy > 0 else CORNER - 1 - y)
        tri = poly(size, [at(1, 1), at(19, 1), at(1, 19)])
        put(one, shift(grow(tri), 1, 1), hx("5a3a1c", 90))
        put(one, tri, LEATHER[1])
        put(one, SUB(tri, shift(tri, -1, -1)), LEATHER[3])
        put(one, SUB(tri, shift(tri, 1, 1)), LEATHER[0])
        # Stitched along the slant, a brass stud where it folds.
        dots(one, [at(x, 17 - x) for x in range(2, 16)], LEATHER[3], 1, 1)
        px, py = 5 if sx > 0 else CORNER - 8, 5 if sy > 0 else CORNER - 8
        put(one, block(size, px - 1, py - 1, px + 3, py + 3, "step"), WOOD)
        for y, row in enumerate(("001", "011", "112")):
            for x, tone in enumerate(row):
                one.putpixel((px + x, py + y), BRASS[int(tone)])
        put(one, SUB(grow(tri), tri), WOOD)
        img.paste(one, (i * CORNER, 0))
    save(img, "corners")


PIN = """
...KKKKK...
.KKrrRRRKK.
.KrWrRRRRK.
KrrrRRRRRqK
KrrRRRRRRqK
KRRRRRRRRqK
KRRRRRRRqqK
.KRRRRRqqK.
.KKRqqqqKK.
...KKKKK...
"""


def note() -> None:
    """A small box is a note pinned over the world: a slip with its foot torn.
    The paper stops 3 short of the foot, which is drawn here."""
    w, h, rnd = 150, 60, random.Random(14)
    teeth = [0]
    for _ in range(w - 1):
        teeth.append(max(0, min(2, teeth[-1] + rnd.choice((-1, 0, 0, 0, 1)))))
    img = sheet(w + 5, h + 6)
    shadow = block(img.size, 3, 4, w + 2, h + 2)
    put(img, shadow, DUSKY)
    piece(img.crop((0, 0, w + 5, h + 5)), "note_under", (8, 8, 8, 10), (20, 20, 20, 20), (0, 0, 5, 5))
    img = sheet(w, h)
    worn(img, 33, 4)
    foot = block(img.size, 0, h - 4, w - 1, h - 1)
    whole = block(img.size, 0, 0, w - 1, h - 1)
    for x, deep in enumerate(teeth):
        for k in range(deep):
            whole.putpixel((x, h - 1 - k), 0)
    put(img, AND(foot, whole), hx("e6d09c"))
    put(img, SUB(img.getchannel("A").point(lambda v: 255), whole), (0, 0, 0, 0))
    put(img, ring(whole), WOOD)
    dots(img, line(1, 1, w - 2, 1), hx("fffaea", 150))
    dots(img, line(4, 4, w - 5, 4) + line(w - 5, 5, w - 5, h - 8) + line(w - 6, h - 8, 4, h - 8) + line(4, h - 9, 4, 5), hx("a8854e", 150))
    piece(img, "note_edge", (9, 9, 9, 11), (20, 20, 20, 20))
    img = sheet(13, 14)
    put(img, disc(img.size, 7.5, 10.5, 4.4, 2.9), hx("5a3a1c", 110))
    drawn(img, PIN)
    save(img, "pin")


# What lies on a sheet.
def cards() -> None:
    """A card on the page, the one read (a second line round it), an empty
    place for one (pencilled), and a row of a list, ruled off in dashes."""
    for name, edge, second in (("card", LINE, None), ("card_read", WOOD, RULE)):
        img = sheet(18, 18)
        body = block(img.size, 0, 0, 16, 16, "step")
        put(img, shift(body, 1, 1), SHADE)
        put(img, body, CARD[1])
        put(img, AND(ring(body, 1), block(img.size, 1, 15, 15, 15)), CARD[2])
        put(img, AND(ring(body, 1), block(img.size, 1, 1, 15, 1)), CARD[0])
        if second:
            put(img, ring(block(img.size, 0, 0, 16, 16), 1), second)
        put(img, ring(body), edge)
        piece(img, name, (4, 4, 5, 5), (6, 6, 6, 6), (0, 0, 1, 1))
    img = sheet(24, 24)
    put(img, block(img.size, 0, 0, 23, 23), hx("fbf3da", 90))
    dots(img, round_of(24, 24), PENCIL, 4, 2)
    for x, y in ((1, 0), (0, 1), (22, 0), (23, 1), (0, 22), (1, 23), (23, 22), (22, 23)):
        img.putpixel((x, y), PENCIL)
    piece(img, "card_empty", (3, 3, 3, 3), (6, 6, 6, 6))
    img = sheet(24, 8)
    dots(img, line(2, 7, 21, 7), hx("b99a62"), 3, 2)
    piece(img, "row", (2, 1, 2, 2), (6, 6, 6, 6))


def penned(w: int, h: int, color: tuple) -> Image.Image:
    """A box drawn round a thing by hand: the pen bears down along the head
    and the foot, two pixels thick, and thins where it lifts, to the outer row
    or the inner."""
    img = sheet(w, h)
    for y, inward, lifts in ((0, 1, ((0.06, 0.15, 1), (0.45, 0.6, 0), (0.86, 0.97, 1))), (h - 1, -1, ((0.03, 0.12, 0), (0.28, 0.42, 1), (0.74, 0.83, 0)))):
        for x in range(2, w - 2):
            kept = [row for start, stop, row in lifts if start * w <= x < stop * w]
            for row in kept or (0, 1):
                img.putpixel((x, y + row * inward), color)
    dots(img, line(0, 2, 0, h - 3) + line(w - 1, 2, w - 1, h - 3), color)
    dots(img, [(1, 1), (w - 2, 1), (1, h - 2), (w - 2, h - 2)], color)
    return img


def chosen() -> None:
    """The one chosen: lit, and ringed in the red pen. Round a tab, which is
    red itself, the ring is chalked on the dark in gold."""
    w, h = 260, 40
    img = sheet(w, h)
    put(img, block(img.size, 0, 0, w - 1, h - 1, "round"), hx("ffefb8"))
    img.alpha_composite(penned(w, h, LAMP))
    # Lit inside the line only.
    for x in range(w):
        for y in (0, h - 1):
            if img.getpixel((x, y)) != LAMP:
                img.putpixel((x, y), (0, 0, 0, 0))
    piece(img, "card_chosen", (6, 5, 6, 5), (6, 6, 6, 6))
    piece(penned(60, 26, hx("f2c14e")), "ring", (6, 5, 6, 5), (6, 6, 6, 6), (2, 2, 2, 0))


def buttons() -> None:
    """The label a button is written on, an apothecary's, its corners bitten:
    at rest; under the mouse, its rule red; pressed flat; pencilled when it
    can't be pressed. The one chosen is a ribbon, its ends cut in a V."""
    size, content = (40, 22), (16, 10, 16, 12)
    label = block(size, 0, 0, 39, 20, "bite")
    for name, face, edge, rule, down in (("button", CARD[1], WOOD, RULE, 0), ("button_hover", CARD[0], INK, RED[0], 0), ("button_pressed", PAGE[2], INK, LINE, 1)):
        img, body = sheet(*size), shift(label, 0, down)
        if not down:
            put(img, shift(label, 0, 1), WOOD)
        put(img, body, face)
        put(img, AND(ring(body, 1), block(size, 0, 19, 39, 19)), CARD[2])
        put(img, ring(body, 2), rule)
        put(img, ring(body), edge)
        piece(img, name, (8, 7, 8, 8), content if not down else (16, 11, 16, 11))
    img = sheet(*size)
    put(img, label, hx("fbf3da", 120))
    px = img.load()
    edge = ring(label).load()
    for y in range(22):
        for x in range(40):
            if edge[x, y] and (x + y) % 4 != 3:
                px[x, y] = PENCIL
    piece(img, "button_disabled", (8, 7, 8, 8), content)
    ribbon = poly(size, [(0, 0), (39, 0), (35, 10), (39, 20), (0, 20), (4, 10)])
    for name, down in (("button_chosen", 0), ("button_chosen_pressed", 1)):
        img, body = sheet(*size), shift(ribbon, 0, down)
        if not down:
            put(img, shift(ribbon, 0, 1), RED[3])
        put(img, body, RED[1])
        put(img, AND(body, block(size, 0, 17 + down, 39, 19 + down)), hx("96301a"))
        put(img, AND(ring(body, 1), block(size, 0, 1 + down, 39, 1 + down)), RED[0])
        for y in (3 + down, 17 + down):
            dots(img, line(8, y, 31, y), hx("f0a184"), 2, 2)
        # Where it turns under at each end.
        for x in (6, 33):
            dots(img, line(x, 1 + down, x, 19 + down), RED[2])
        put(img, ring(body), RED[3])
        piece(img, name, (8, 7, 8, 8), content if not down else (16, 11, 16, 11))


def tabs() -> None:
    """A tab is a ribbon sewn to the head of the sheet: linen; the open one
    dyed, taller, its end cut."""
    content = (13, 8, 13, 6)
    img = sheet(24, 18)
    body = block(img.size, 0, 3, 23, 18, "step")
    put(img, body, LINEN[1])
    put(img, AND(body, block(img.size, 0, 3, 23, 5)), LINEN[2])
    dots(img, line(1, 6, 22, 6), LINEN[0])
    for x in (2, 21):
        dots(img, line(x, 8, x, 17), hx("a07f4c"), 1, 1)
    put(img, OR(AND(ring(body), block(img.size, 0, 0, 23, 17)), none(24, 18)), LINEN[3])
    piece(img, "tab", (6, 7, 6, 4), content)
    img = sheet(24, 21)
    body = poly(img.size, [(0, 0), (1, 0), (6, 3), (17, 3), (22, 0), (23, 0), (23, 21), (0, 21)])
    put(img, body, RED[1])
    put(img, SUB(body, shift(body, 0, 2)), RED[2])
    put(img, SUB(shift(body, 0, 2), shift(body, 0, 3)), RED[0])
    for x in (2, 21):
        dots(img, line(x, 5, x, 20), hx("f0a184"), 1, 1)
    put(img, SUB(body, AND(shift(body, 0, 1), AND(shift(body, 1, 0), shift(body, -1, 0)))), RED[3])
    piece(img, "tab_selected", (7, 7, 7, 4), content, (0, 3, 0, 0))


def slots() -> None:
    """An item's place is a stamp: its paper bitten at the edge, its ground
    its rarity's. A fine one has a dot in each corner, an epic one a star's
    points; a place spent is a stamp taken off, its outline left."""
    for name, frame, ground, marks in (
            ("slot", "b99a62", "f1e0b5", []), ("slot_ready", "a06a24", "f6dc8a", []), ("slot_focus", "b03a1e", "f6d9bc", []),
            ("slot_fine", "1f5a9a", "c3d8ea", [(0, 0)]), ("slot_epic", "6e2d8c", "dfcaec", [(0, 0), (1, 0), (2, 0), (0, 1), (0, 2), (1, 1)])):
        n = 24
        img = sheet(n + 1, n + 1)
        whole = block(img.size, 0, 0, n - 1, n - 1)
        put(img, shift(whole, 1, 1), SHADE)
        put(img, whole, CARD[0])
        # The holes, a tooth between two.
        for i in range(0, n // 2):
            tone = LINE if i % 2 else hx("cdb283")
            for x, y in ((i, 0), (n - 1 - i, 0), (i, n - 1), (n - 1 - i, n - 1), (0, i), (0, n - 1 - i), (n - 1, i), (n - 1, n - 1 - i)):
                img.putpixel((x, y), tone)
        inner = block(img.size, 3, 3, n - 4, n - 4)
        put(img, inner, hx(ground))
        put(img, ring(inner), hx(frame))
        for x, y in marks:
            for px, py in ((4 + x, 4 + y), (n - 5 - x, 4 + y), (4 + x, n - 5 - y), (n - 5 - x, n - 5 - y)):
                img.putpixel((px, py), hx(frame))
        piece(img, name, (8, 8, 9, 9), (12, 12, 12, 12), (0, 0, 1, 1))
    img = sheet(24, 24)
    dots(img, round_of(24, 24), PENCIL, 2, 2)
    dots(img, round_of(24, 24, 3), hx("cdb283"))
    piece(img, "slot_spent", (8, 8, 8, 8), (12, 12, 12, 12))


HOOP = """
...KKKKK...
..KYYYyyK..
.KYyyyyyzK.
KYyyKKKyyzK
KYyK...KyzK
KyyK...KyzK
KyyK...KyzK
KyyyKKKyzzK
.KyyyyyzzK.
..KzzzzzK..
...KKKKK...
"""


def toss() -> None:
    """The ring toss: its hoop, and a throw to come (pencilled), on the peg (a
    hoop) and off it (crossed out)."""
    img = sheet(18, 18)
    cel(img, SUB(disc(img.size, 8.5, 8.5, 7.8), disc(img.size, 8.5, 8.5, 4.2)), [BRASS[0], BRASS[1], hx("b47c2c"), BRASS[2]])
    for step in range(12):
        a = step * math.pi / 6 + 0.2
        dots(img, [(round(8.5 + 6 * math.cos(a)), round(8.5 + 6 * math.sin(a)))], BRASS[2])
    save(img, "hoop")
    img = sheet(11, 11)
    whole = OR(drawn(img, HOOP), block(img.size, 3, 3, 7, 7))
    save(img, "throw_hit")
    img = sheet(11, 11)
    put(img, ring(whole), PENCIL)
    for x, y in ((2, 1), (8, 1), (10, 5), (8, 9), (2, 9), (0, 5)):
        img.putpixel((x, y), (0, 0, 0, 0))
    save(img, "throw")
    img = sheet(11, 11)
    for k in (0, 1):
        dots(img, line(1 + k, 1, 9, 9 - k) + line(9 - k, 1, 1, 9 - k), LAMP)
    save(img, "throw_miss")


def tube() -> None:
    """A bar's glass, held in brass."""
    img = sheet(28, 11)
    whole = block(img.size, 0, 0, 27, 10, "round")
    put(img, whole, BRASS[1])
    put(img, AND(whole, block(img.size, 0, 1, 27, 1)), BRASS[0])
    put(img, AND(whole, block(img.size, 0, 9, 27, 9)), BRASS[2])
    for x in (2, 25):
        dots(img, line(x, 3, x, 7), BRASS[0] if x == 2 else BRASS[2])
    put(img, ring(whole), INK)
    put(img, block(img.size, 3, 2, 24, 8), INK)
    put(img, block(img.size, 4, 3, 23, 7), WOOD)
    piece(img, "bar_frame", (7, 4, 7, 4), (8, 6, 8, 6))


def rail() -> None:
    """What a scrollbar slides on: a line down the page."""
    img = sheet(4, 8)
    dots(img, line(1, 0, 1, 7), RULE)
    dots(img, line(2, 0, 2, 7), hx("b99a62"))
    piece(img, "rail", (0, 2, 0, 2), (4, 4, 4, 4))


def over_the_world() -> None:
    """What the game says over the world as it is played: on a strip torn off
    the book, both its ends rough; its first word on a red ribbon; a key on
    the letter's own cap; a level or a sum on a small tag."""
    w, h, rnd = 60, 17, random.Random(12)
    img = sheet(w, h)
    body = block(img.size, 0, 0, w - 1, h - 1)
    for side in (0, 1):
        deep = 1
        for y in range(h):
            deep = max(0, min(3, deep + rnd.choice((-1, 0, 1))))
            for x in range(deep):
                body.putpixel((w - 1 - x if side else x, y), 0)
    put(img, body, CARD[1])
    put(img, AND(body, block(img.size, 0, h - 4, w, h - 1)), CARD[2])
    put(img, AND(ring(body, 1), block(img.size, 0, 1, w, 1)), CARD[0])
    put(img, ring(body), WOOD)
    # The tear shows the paper's white, inside its line.
    torn = SUB(ring(body, 1), block(img.size, 4, 0, w - 5, h))
    put(img, torn, hx("fffdf6"))
    out = sheet(w + 1, h + 1)
    under = none(*out.size)
    under.paste(body, (1, 1))
    put(out, under, DUSKY)
    out.alpha_composite(img)
    piece(out, "strip", (6, 8, 7, 8), (12, 6, 12, 10))
    w, h = 40, 17
    img = sheet(w + 1, h + 1)
    body = poly((w + 1, h + 1), [(0, 0), (w - 1, 0), (w - 6, h // 2), (w - 1, h - 1), (0, h - 1)])
    put(img, shift(body, 1, 1), DUSKY)
    put(img, body, RED[1])
    put(img, AND(body, block(img.size, 0, h - 4, w, h - 2)), hx("96301a"))
    put(img, AND(ring(body, 1), block(img.size, 0, 1, w, 1)), RED[0])
    for y in (3, h - 5):
        dots(img, line(3, y, w - 9, y), hx("f0a184"), 2, 2)
    put(img, ring(body), RED[3])
    piece(img, "ribbon", (7, 8, 12, 8), (12, 6, 26, 10), (2, 0, 0, 0))
    img = sheet(12, 12)
    body = block(img.size, 0, 0, 10, 10, "step")
    put(img, shift(body, 1, 1), DUSKY)
    put(img, body, CARD[1])
    put(img, AND(ring(body, 1), block(img.size, 1, 1, 9, 1)), CARD[0])
    put(img, AND(body, block(img.size, 1, 8, 9, 9)), hx("cdb283"))
    put(img, ring(body), INK)
    piece(img, "cap", (3, 3, 4, 5), (4, 2, 4, 6))
    # E's tag over whoever E would meet (PromptTag): the cap's paper, larger,
    # its foot sewn in the courier's red, and the point laid under its middle.
    w, h = 15, 15
    img = sheet(w + 1, h + 1)
    body = block(img.size, 0, 0, w - 1, h - 1, "step")
    put(img, shift(body, 1, 1), DUSKY)
    put(img, body, CARD[1])
    put(img, AND(ring(body, 1), block(img.size, 1, 1, w - 2, 1)), CARD[0])
    put(img, AND(body, block(img.size, 1, h - 4, w - 2, h - 2)), RED[1])
    put(img, AND(body, block(img.size, 1, h - 4, w - 2, h - 4)), RED[0])
    put(img, AND(body, block(img.size, 1, h - 2, w - 2, h - 2)), hx("96301a"))
    dots(img, line(2, h - 3, w - 3, h - 3), hx("f0a184"), 1, 1)
    put(img, ring(body), INK)
    piece(img, "hail", (4, 3, 4, 6), (4, 2, 4, 10))
    img = sheet(10, 6)
    point = poly(img.size, [(0, 0), (8, 0), (4, 4)])
    put(img, shift(point, 1, 1), DUSKY)
    put(img, point, INK)
    put(img, poly(img.size, [(1, 0), (7, 0), (4, 3)]), hx("96301a"))
    save(img, "hail_point")
    # A title, pinned on silk (hud_art.py's tails): two rules round it, brass
    # at its corners.
    w, h = 40, 32
    img = sheet(w + 1, h + 2)
    body = block(img.size, 0, 0, w - 1, h - 1, "step")
    put(img, shift(body, 1, 2), DUSKY)
    put(img, body, CARD[1])
    put(img, AND(body, block(img.size, 0, h - 5, w, h - 1)), CARD[2])
    put(img, AND(ring(body, 1), block(img.size, 0, 1, w, 1)), CARD[0])
    inner = block(img.size, 3, 3, w - 4, h - 4)
    put(img, ring(inner), hx("b03a1e"))
    dots(img, line(5, 5, w - 6, 5) + line(5, h - 6, w - 6, h - 6), hx("d9b98a"))
    put(img, ring(body), INK)
    for x, y, sx, sy in ((1, 1, 1, 1), (w - 2, 1, -1, 1), (1, h - 2, 1, -1), (w - 2, h - 2, -1, -1)):
        for i in range(5):
            for j in range(5 - i):
                img.putpixel((x + sx * i, y + sy * j), BRASS[0] if i + j == 1 else BRASS[1] if i + j < 4 else BRASS[2])
    piece(img, "title", (9, 9, 10, 10), (30, 10, 30, 16))
    w, h = 22, 14
    img = sheet(w + 1, h + 1)
    body = poly((w + 1, h + 1), [(3, 0), (w - 1, 0), (w - 1, h - 1), (3, h - 1), (0, h - 4), (0, 3)])
    put(img, shift(body, 1, 1), DUSKY)
    put(img, body, CARD[1])
    put(img, AND(body, block(img.size, 0, h - 3, w, h - 1)), CARD[2])
    put(img, ring(body), WOOD)
    piece(img, "tag", (5, 4, 4, 5), (10, 2, 10, 6))


def slip() -> None:
    """What the mouse is told: a slip of card."""
    img = sheet(12, 12)
    body = block(img.size, 0, 0, 10, 10, "step")
    put(img, shift(body, 1, 1), DUSKY)
    put(img, body, CARD[1])
    put(img, AND(ring(body, 1), block(img.size, 1, 1, 9, 1)), CARD[0])
    put(img, ring(body), WOOD)
    piece(img, "tooltip", (3, 3, 4, 4), (8, 4, 8, 6), (0, 0, 1, 1))


# The table, on the book's own grid: 427 by 240.
BOTTLE = """
....KKKKKK....
....KTTttK....
....KTtttK....
.....KKKK.....
...KKcBBBKK...
..KcWcccBBbK..
..KcWccBBBbK..
..KcnnnnnNbK..
..KcnnNNNNbK..
..KcnNNNNNbK..
..KBnNNNNNbK..
..KBNNNNNNbK..
..KbNNNNNNbK..
...KKKKKKKK...
"""
PLANK = 48


def boards(w: int, h: int, light: bool) -> Image.Image:
    """The table's dark boards, lit from over the page or not at all: the light
    is gone by the picture's edge, where the bare boards carry on."""
    img = Image.new("RGBA", (w, h))
    tones = ramp("3a2616 33210f 2b1b0d 22150a 1a1008 140c06")
    fine = noise(w, h, 6, 72).load()
    grain = noise(max(2, w // 6), h, 5, 73).resize((w, h), Image.BICUBIC).load()
    px = img.load()
    for y in range(h):
        for x in range(w):
            far = max(math.hypot((x - 214) / 250.0, (y - 150) / 105.0) * 3.0, 5.4 - min(x, y, w - 1 - x, h - 1 - y) * 0.11) if light else 6.0
            px[x, y] = tones[max(0, min(5, int(far + (fine[x, y] - 128) / 400.0 + (0.8 if grain[x, y] > 172 else 0))))]
    for y in range(12, h, PLANK):
        for x in range(w):
            px[x, y] = tones[5]
            if y + 1 < h:
                px[x, y + 1] = tuple(round((a + b) / 2) for a, b in zip(px[x, y + 1], tones[0]))
    return img


def cel(img: Image.Image, m: Image.Image, tones: list, turn: int = 2) -> None:
    """A thing inked round, in four tones: lit top left, shaded low right."""
    put(img, SUB(grow(m), m), NIGHT)
    put(img, m, tones[1])
    put(img, SUB(m, shift(m, -turn, -turn)), tones[2])
    put(img, SUB(m, shift(m, -1, -1)), tones[3])
    put(img, AND(SUB(shift(m, 1, 1), shift(m, turn, turn)), m), tones[0])


def table() -> None:
    """The courier's table by lamplight. What lies on it keeps to the corners,
    clear of a sheet's sides and of the longest line of keys: the quill beside
    the page, the ink under it, a letter still to carry."""
    img = boards(427, 240, True)
    size = img.size
    quill = none(*size)
    d = ImageDraw.Draw(quill)
    for step in range(121):
        t = step / 120.0
        x, y = 8.5 + 7.5 * t - 5.0 * math.sin(t * math.pi) * 0.7, 216 - 62 * t
        r = 0.6 if t < 0.2 else 3.6 * math.sin(min(1.0, (t - 0.2) / 0.8 * 0.93 + 0.07) * math.pi) ** 0.7 + 0.3
        d.ellipse([round(x - r), round(y - 0.6), round(x + r), round(y + 0.6)], fill=255)
    put(img, shift(grow(quill), 1, 2), hx("0d0703"))
    cel(img, quill, ramp("fff6df e4d3ab bfa478 8d7048"))
    spine = [(round(8.5 + 7.5 * t - 5.0 * math.sin(t * math.pi) * 0.7), round(216 - 62 * t)) for t in (i / 60.0 for i in range(55))]
    dots(img, spine, hx("8d7048"))
    for x, y in ((10, 176), (5, 186), (14, 166)):
        dots(img, [(x, y), (x + (1 if x > 8 else -1), y - 1)], NIGHT)
    put(img, shift(disc(size, 15, 235, 11, 3), 1, 1), hx("0d0703"))
    glass = drawn(img, BOTTLE, 8, 222)
    put(img, SUB(grow(glass), glass), hx("4a3220"))
    letter = poly(size, [(393, 221), (420, 217), (422, 233), (395, 237)])
    put(img, shift(grow(letter), 1, 3), hx("0d0703"))
    cel(img, letter, ramp("fffaea ecdab0 c9b07c 9a7c4c"))
    dots(img, line(393, 222, 409, 229) + line(409, 229, 420, 218), hx("9a7c4c"))
    cel(img, disc(size, 408, 228, 3), ramp("e2734f b03a1e 7c2414 561911"), 1)
    save(img, "table", TABLE_SCALE)
    # Past its edges on a screen of another shape: the boards alone, unlit.
    save(boards(120, PLANK, False), "boards", TABLE_SCALE)


def main() -> None:
    global OUT
    if len(sys.argv) > 1:
        OUT = sys.argv[1]
    for part in (paper, big_sheet, corners, note, cards, chosen, buttons, tabs, slots, toss, tube, rail, slip, over_the_world, table):
        part()
    with open(os.path.join(OUT, "desk.json"), "w", encoding="utf-8") as file:
        file.write("{\n\t\"pieces\": {\n%s\n\t}\n}\n" % ",\n".join("\t\t%s: %s" % (json.dumps(name), json.dumps(PIECES[name])) for name in sorted(PIECES)))


if __name__ == "__main__":
    main()

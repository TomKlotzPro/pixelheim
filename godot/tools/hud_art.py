#!/usr/bin/env python3
"""What stands over the world as it is played, drawn by the hand that drew the
courier's book (book_art.py) and its desk (desk_art.py): the hero's medallion
and the tubes at its side, the stamps the skills are on, the potion's pocket,
the book that opens the menus, the sky's window and the boss's tube. Our own art, CC0 like the rest of the repo's code.

One pixel here is two on the canvas, as on the desk: the pieces are saved at
twice their size. hud.json says where their parts lie, on the canvas: "at" the
glass of each tube, "hero" each layer of the hero on the medallion.

The hero in the medallion is the book's (doll_art.py): the layers of
assets/ui/book/doll, the body cut to the window, the head free to stand out of
it, above: a braid goes no lower than the glass.

Run from godot/: python3 tools/hud_art.py [OUT] (needs Pillow).
"""
import json
import math
import os
import random
import sys

from PIL import Image

from desk_art import (AND, BRASS, CARD, DUSKY, LEATHER, LINE, LINEN, OR, RED, SUB, block, disc, dots, grow, hx, line, none, poly,
                      put, ramp, ring, sheet, shift, shrink)

OUT = "assets/ui/hud"
DOLL = "assets/ui/book/doll"
BEASTS = "assets/ui/book/beasts"
WORLD = "assets/world/bosses"
SCALE = 2

INK = hx("2b1a10")
SOFT = hx("5e3b1d")
GOLD = ramp("fff0b0 f2c75c c98f34 8a5c20 54340f")
HIDE = ramp("d9a066 b5763f 8c5429 623518 3f2110")
GLASS = ramp("5c4a44 33241f 20140f")
HEALTH = ramp("ffb4a0 ea5a48 c23a34 86232a")
ENERGY = ramp("fff0ae f3bf46 cf8f28 8f5b1b")
MANA = ramp("c2e4ff 5f9cec 3a6cc2 254785")
AILING = {"poison": ramp("f0c4f8 b45cc8 8a3fa0 5b2670"), "burn": ramp("ffd9a0 f08c34 c8621e 8a3c14")}
SPROUT = ramp("dff39a 9acb48 6a9c34 47702a")
SKY = ramp("bfe3e6 9ad0d8 7dbccb")

DOC: dict = {"at": {}}


def save(img: Image.Image, name: str) -> None:
    path = os.path.join(OUT, name + ".png")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.resize((img.width * SCALE, img.height * SCALE), Image.NEAREST).save(path, optimize=True)


def spot(*at: int) -> list:
    """Where a part lies, on the canvas."""
    return [v * SCALE for v in at]


def way(x: float, y: float) -> float:
    """How much a round thing's edge faces the light, up and to the left:
    1 to -1."""
    n = math.hypot(x, y) or 1
    return (-x * 0.6 - y * 0.8) / n


def tone(tones: list, lit: float) -> tuple:
    """`tones` from the lit to the darkest, for a light of 1 to -1."""
    return tones[max(0, min(len(tones) - 1, int((1 - lit) / 2 * len(tones))))]


def thrown(img: Image.Image, dx: int = 1, dy: int = 1, color: tuple = DUSKY) -> Image.Image:
    """`img` over the shade it throws, on a canvas grown by as much."""
    out = sheet(img.width + dx, img.height + dy)
    shade = none(*out.size)
    shade.paste(img.getchannel("A").point(lambda v: 255 if v > 127 else 0), (dx, dy))
    put(out, shade, color)
    out.alpha_composite(img)
    return out


# --- the hero's medallion ---------------------------------------------------
ROUND = 54
MID = (ROUND - 1) / 2
WINDOW = 18.4
GROOVE = (20.2, 23.2)


def medallion() -> None:
    """A brass medallion: its rim, the groove experience fills, the window the
    hero looks out of (one of three: well, hurt, ailing)."""
    img = sheet(ROUND, ROUND)
    px = img.load()
    groove = []
    for y in range(ROUND):
        for x in range(ROUND):
            dx, dy = x - MID, y - MID
            d = math.hypot(dx, dy)
            if d > 26.4:
                continue
            lit = way(dx, dy)
            if d > 25.3:
                color = INK
            elif d > GROOVE[1]:
                # The rim: a bevel, its outer step in the light, its inner in shade.
                color = tone(GOLD[:4], lit if d > 24.3 else lit * 0.7 - 0.25)
            elif d > GROOVE[0]:
                color = GLASS[2] if d > GROOVE[1] - 1 and lit > 0 else GLASS[1]
                groove.append((x, y))
            elif d > 19.2:
                color = tone(GOLD[:4], -lit * 0.8)
            elif d > WINDOW:
                color = INK
            else:
                continue
            px[x, y] = color
    # The groove is bridged at its quarters, by brass.
    for x, y in list(groove):
        if min(abs(x - MID), abs(y - MID)) < 1 and not (y > MID and abs(x - MID) < 1):
            px[x, y] = GOLD[2] if (x < MID or y < MID) else GOLD[3]
            groove.remove((x, y))
    save(thrown(img, 1, 2), "medallion")

    lit = sheet(ROUND, ROUND)
    for x, y in groove:
        d = math.hypot(x - MID, y - MID)
        lit.putpixel((x, y), SPROUT[0] if d > GROOVE[1] - 1 and way(x - MID, y - MID) > 0.1 else SPROUT[1] if d > GROOVE[0] + 1 else SPROUT[2])
    save(lit, "medallion_xp")
    grounds = {"well": ("a9d7da", "bfe4e0"), "hurt": ("d8564a", "e97c62"), "poison": ("a467b8", "bb82cc"), "burn": ("e88a3c", "f4a955")}
    for name, (deep, pale) in grounds.items():
        img = sheet(ROUND, ROUND)
        for y in range(ROUND):
            for x in range(ROUND):
                dx, dy = x - MID, y - MID + 2
                if math.hypot(x - MID, y - MID) <= WINDOW:
                    # A stamp's sunburst behind the head.
                    ray = int((math.atan2(dy, dx) % math.tau) / math.tau * 20) % 2
                    img.putpixel((x, y), hx(pale if ray else deep))
        # The rim's shade on the sky.
        for y in range(ROUND):
            for x in range(ROUND):
                d = math.hypot(x - MID, y - MID)
                if WINDOW - 1.2 < d <= WINDOW and y < MID + 4:
                    p = img.getpixel((x, y))
                    img.putpixel((x, y), tuple(int(v * 0.72) for v in p[:3]) + (255,))
        save(img, "window_" + name)


def animal() -> None:
    """The small sister of the hero's medallion, for the animal beside them: its
    health in the groove, grey while it lies down, and its level in a drop of wax."""
    n, mid = 34, 16.5
    img, well = sheet(n, n), sheet(n, n)
    groove = []
    for y in range(n):
        for x in range(n):
            dx, dy = x - mid, y - mid
            d, lit = math.hypot(dx, dy), way(dx, dy)
            if d > 16.6:
                continue
            if d > 15.6:
                color = INK
            elif d > 14.1:
                color = tone(GOLD[:4], lit if d > 14.9 else lit * 0.7 - 0.25)
            elif d > 12.1:
                color = GLASS[2] if d > 13.1 and lit > 0 else GLASS[1]
                groove.append((x, y))
            elif d > 11.2:
                color = INK
            else:
                # The hero's own sky, and the rim's shade on it.
                ray = int((math.atan2(dy + 2, dx) % math.tau) / math.tau * 16) % 2
                sky = hx("bfe4e0" if ray else "a9d7da")
                well.putpixel((x, y), tuple(int(v * 0.72) for v in sky[:3]) + (255,) if d > 10.1 and dy < 3 else sky)
                continue
            img.putpixel((x, y), color)
    save(thrown(img, 1, 2), "animal_medal")
    save(well, "animal_well")
    for name, tones in (("animal_hp", HEALTH), ("animal_rest", ramp("e4dccb b3a894 8c816e 5f574a"))):
        lit = sheet(n, n)
        for x, y in groove:
            lit.putpixel((x, y), tones[0] if math.hypot(x - mid, y - mid) > 13.1 and way(x - mid, y - mid) > 0.1 else tones[1] if math.hypot(x - mid, y - mid) > 13.1 else tones[2])
        save(lit, name)
    n, mid = 14, 6.5
    wax = sheet(n, n)
    for y in range(n):
        for x in range(n):
            dx, dy = x - mid, y - mid
            edge = 6.2 + 0.45 * math.sin(math.atan2(dy, dx) * 5 + 0.7)
            d, lit = math.hypot(dx, dy), way(dx, dy)
            if d <= edge:
                wax.putpixel((x, y), RED[3] if d > edge - 1 else RED[0] if d > 4.2 and lit > 0.45 else RED[2] if d > 4.2 and lit < -0.45 else RED[1])
    save(thrown(wax), "animal_seal")


# Where the book's page lies in the medallion: the face's middle on the
# window's, a little low, the shoulders cut by its foot.
SEAT = (-87, -7)
# How far a hat may stand out of the medallion.
ROOM = 16


def hero() -> None:
    doc = json.load(open(os.path.join(DOLL, "doll.json")))
    window = disc((ROUND, ROUND), MID, MID, WINDOW)
    DOC["hero"] = {}
    for name, corner in sorted(doc["at"].items()):
        kind = name.split("/")[0]
        if kind not in ("head", "body", "blink", "cloak"):
            continue
        whole = sheet(ROUND + 2 * ROOM, ROUND + 2 * ROOM)
        whole.paste(Image.open(os.path.join(DOLL, name + ".png")).convert("RGBA"), (corner[0] + SEAT[0] + ROOM, corner[1] + SEAT[1] + ROOM))
        if kind in ("body", "cloak") or name.endswith("_braid"):
            cut = none(*whole.size)
            cut.paste(window, (ROOM, ROOM))
            if kind == "head":
                cut.paste(255, (0, 0, whole.width, ROOM + int(MID)))
            whole.putalpha(AND(whole.getchannel("A"), cut))
        box = whole.getbbox()
        if box is None:
            continue
        save(whole.crop(box), "hero/" + name)
        DOC["hero"][name] = spot(box[0] - ROOM, box[1] - ROOM)


def seal() -> None:
    """The level, in red wax."""
    n = 20
    img = sheet(n, n)
    rnd = random.Random(7)
    lumps = [rnd.uniform(-0.8, 0.9) for _ in range(9)]
    mid = (n - 1) / 2
    for y in range(n):
        for x in range(n):
            dx, dy = x - mid, y - mid
            d, turn = math.hypot(dx, dy), (math.atan2(dy, dx) % math.tau) / math.tau * 9
            i = int(turn) % 9
            edge = 8.6 + lumps[i] * (1 - turn % 1) + lumps[(i + 1) % 9] * (turn % 1)
            if d > edge:
                continue
            lit = way(dx, dy)
            if d > edge - 1:
                color = RED[3]
            elif d > 6.6:
                color = RED[0] if lit > 0.35 else RED[1] if lit > -0.5 else RED[2]
            elif d > 5.6:
                color = RED[2] if lit > -0.2 else RED[0]
            else:
                color = RED[1]
            img.putpixel((x, y), color)
    save(thrown(img), "seal")


def ranks() -> None:
    """A foe's level, on a small seal over its bar: red for one far above the
    hero, orange a step above, paper a match, pewter far below."""
    n = 14
    mid = (n - 1) / 2
    for name, tones in {"far": RED, "above": ramp("f0a050 a84f18 7a3410 45190a"), "match": CARD[:2] + ramp("cdb283 5e3b1d"),
                        "below": ramp("a69c8c 6b6256 4d463d 2b2621")}.items():
        img = sheet(n, n)
        for y in range(n):
            for x in range(n):
                d, lit = math.hypot(x - mid, y - mid), way(x - mid, y - mid)
                if d <= 6.9:
                    img.putpixel((x, y), INK if d > 5.9 else tones[0] if d > 4.9 and lit > 0.2 else tones[2] if d > 4.9 and lit < -0.2 else tones[1])
        save(thrown(img), "rank_" + name)


# --- a foe with a name -------------------------------------------------------
# The middle of each beast's face in its picture for the bestiary
# (tools/beasts/): what looks out of the medallion by the boss's tube.
FACES = {
    "boneknight": (37, 19), "crab": (54, 42), "cutthroat": (38, 24), "frost_drake": (32, 18), "frost_mammoth": (32, 33),
    "frost_wolf": (21, 34), "ghost": (29, 24), "goblin": (30, 32), "goblin_digger": (48, 28), "goblin_spear": (42, 22), "golem": (46, 32),
    "hollow_guard": (33, 24), "imp": (52, 30), "iron_demon": (50, 28), "king_slime": (70, 62), "mimic": (52, 37), "orc": (27, 26), "pirate": (48, 18),
    "pirate_captain": (46, 24), "pirate_gunner": (62, 23), "shade": (49, 32), "skeleton": (41, 17), "slime": (25, 24), "troll": (36, 42),
    "turncoat": (43, 17), "turncoat_bowman": (55, 20), "wendigo": (28, 30), "wolf": (20, 24), "wyvern": (18, 52), "yeti": (28, 34),
}
# Where a named foe's head is on the first cell of its own sheet in the world,
# what shines of it over it. Fafnyr is the only dragon.
BOSSES = {
    "greymaw": (107, 80), "drowned_knight": (79, 64), "cinderjaw": (90, 70), "mossback": (85, 86), "gulp": (78, 76), "tidecaller": (67, 66),
    "seam_warden": (72, 71), "hollow_captain": (67, 50), "rimefang": (122, 78), "grimshade": (82, 66), "bone_abbot": (87, 70),
    "hollowmother": (98, 68), "ironheart": (78, 68), "hollow_king": (83, 54), "fafnyr": (152, 62),
}


def foes() -> None:
    """Each foe's head, cut to the medallion's window: its kind's from the
    codex's page, a named one's from its sheet in the world."""
    with open(os.path.join(WORLD, "bosses.json"), encoding="utf-8") as f:
        cells = {name: line["cell"] for name, line in json.load(f).items()}
    for name, at in FACES.items():
        head(name, Image.open(os.path.join(BEASTS, name + ".png")).convert("RGBA"), at)
    for name, at in BOSSES.items():
        body, lit = (Image.open(os.path.join(WORLD, name + end)).convert("RGBA").crop((0, 0, *cells[name])) for end in (".png", "_lit.png"))
        head("dragon" if name == "fafnyr" else name, Image.alpha_composite(body, lit), at)


def head(name: str, drawn: Image.Image, at: tuple) -> None:
    img = sheet(ROUND, ROUND)
    img.paste(drawn, (ROUND // 2 - at[0], ROUND // 2 - at[1]))
    img.putalpha(AND(img.getchannel("A"), disc((ROUND, ROUND), MID, MID, WINDOW)))
    save(img, "foe/" + name)


# --- tubes ------------------------------------------------------------------
def tube(name: str, long: int, tall: int, fills: dict) -> None:
    """Glass held in brass: its dark inside, and over what fills it the light
    along its top; the fill apart, as long as the glass, cut where it ends."""
    size = (long, tall)
    img = sheet(*size)
    body = block(size, 3, 0, long - 1, tall - 1, "round")
    put(img, body, INK)
    # The brass round the glass, and the cap at its end.
    metal = shrink(body)
    for y in range(tall):
        put(img, AND(metal, block(size, 0, y, long, y)), GOLD[1] if y == 1 else GOLD[2] if y < tall - 3 else GOLD[3])
    inside = block(size, 5, 2, long - 5, tall - 3, "step")
    put(img, inside, GLASS[2])
    put(img, AND(inside, block(size, 0, 2, long, 2)), INK)
    put(img, AND(inside, block(size, 0, tall - 3, long, tall - 3)), GLASS[1])
    for x in (long - 4,):
        dots(img, line(x, 2, x, tall - 3), GOLD[3])
        dots(img, line(x + 1, 2, x + 1, tall - 3), GOLD[1])
    save(thrown(img, 1, 1), name)
    room = [5, 2, long - 9, tall - 4]
    DOC["at"][name] = spot(*room)
    for key, tones in fills.items():
        wet = sheet(room[2], room[3])
        for y in range(room[3]):
            color = tones[0] if y == 1 else tones[1] if y <= room[3] // 2 else tones[2] if y < room[3] - 1 else tones[3]
            dots(wet, line(0, y, room[2] - 1, y), color)
        # The light breaks on the glass.
        dots(wet, line(0, 1, room[2] - 1, 1), tones[1], 2, 13)
        save(wet, "fill_" + key)


def emblems() -> None:
    """What a tube holds, on its brass collar: a heart, a bolt, a drop."""
    shapes = {
        "heart": (HEALTH, ["..kkk.kkk..", ".kaabkbbbk.", "kaabbbbbbck", "kabbbbbbbck", "kbbbbbbbcck", ".kbbbbbcck.", "..kbbbcck..", "...kbcck...", "....kck....", ".....k....."]),
        "bolt": (ENERGY, ["....kkkkk", "...kabbk.", "..kabbk..", ".kabbkkk.", "kabbbbck.", "kkkkbck..", "..kbck...", ".kbck....", ".kck.....", ".kk......"]),
        "drop": (MANA, ["....k....", "...kak...", "..kabbk..", "..kabbk..", ".kabbbbk.", "kabbbbbck", "kabbbbbck", "kbbbbbcck", ".kbbbcck.", "..kkkkk.."]),
    }
    for name, (tones, rows) in shapes.items():
        inks = {"k": INK, "a": tones[0], "b": tones[1], "c": tones[2]}
        img = sheet(len(rows[0]), len(rows))
        for y, row in enumerate(rows):
            for x, key in enumerate(row):
                if key in inks:
                    img.putpixel((x, y), inks[key])
        save(img, name)


# --- the right hand's things ------------------------------------------------
STAMP = (28, 34)


def bitten(w: int, h: int, step: int = 4) -> Image.Image:
    """A stamp's shape: its edge bitten every `step` pixels."""
    m = block((w, h), 0, 0, w - 1, h - 1)
    for i in range(0, w):
        if i % step in (0, 1) and 1 < i < w - 2:
            m.putpixel((i, 0), 0)
            m.putpixel((i, h - 1), 0)
    for i in range(0, h):
        if i % step in (0, 1) and 1 < i < h - 2:
            m.putpixel((0, i), 0)
            m.putpixel((w - 1, i), 0)
    return m


def stamps() -> None:
    """A skill's place: a stamp, its picture's ground bright while it can be
    used, faded while it can't; its price is written in its foot."""
    w, h = STAMP
    for name, ground, rays, rule, paper in (("stamp", "f2d47c", "f8e6a8", "a06a24", CARD[1]), ("stamp_faded", "d3c096", "cbb88c", "9a7a4a", hx("e6d9b8"))):
        img = sheet(w + 2, h + 2)
        body = none(*img.size)
        body.paste(bitten(w, h), (1, 1))
        put(img, grow(body), INK)
        put(img, body, paper)
        put(img, SUB(body, shift(body, -1, -1)), CARD[2])
        room = block(img.size, 4, 4, w - 3, 25)
        for y in range(4, 26):
            for x in range(4, w - 2):
                ray = int((math.atan2(y - 15, x - 14.5) % math.tau) / math.tau * 16) % 2
                img.putpixel((x, y), hx(rays if ray else ground))
        put(img, ring(room), hx(rule))
        save(thrown(img), name)
    # Spent: a postmark struck across it.
    img = sheet(w + 2, h + 2)
    mark = hx("7c2414", 150)
    for y0 in (8, 12, 16, 20):
        dots(img, [(x, y0 + (0, 0, 1, 1, 1, 0, 0, -1, -1, -1)[x % 10]) for x in range(2, w)], mark)
    save(img, "postmark")


def pocket() -> None:
    """A quick slot: a pocket of the satchel's leather, stitched, that a flask
    stands in. Narrower than a stamp: three of them hang side by side."""
    w, h = 22, 34
    img = sheet(w + 1, h + 2)
    back = block(img.size, 1, 6, w - 1, h, "round")
    put(img, grow(back), INK)
    put(img, back, HIDE[4])
    put(img, AND(back, block(img.size, 0, 0, w + 1, 9)), HIDE[3])
    save(thrown(img), "pocket_back")
    img = sheet(w + 1, h + 2)
    front = AND(block(img.size, 1, 6, w - 1, h, "round"), poly(img.size, [(0, 20), (6, 20), (10, 23), (11, 23), (15, 20), (w + 1, 20), (w + 1, h + 2), (0, h + 2)]))
    put(img, front, HIDE[1])
    put(img, SUB(front, shift(front, 0, -4)), HIDE[2])
    top = SUB(front, shift(front, 0, 1))
    put(img, shift(top, 0, 1), HIDE[0])
    put(img, top, INK)
    put(img, AND(SUB(front, shift(front, -1, 0)), block(img.size, 0, 22, w + 1, h)), HIDE[3])
    stitches = [at for at in line(3, 23, 3, h - 3) + line(4, h - 2, w - 4, h - 2) + line(w - 3, h - 3, w - 3, 23)]
    dots(img, stitches, hx("f0cf94"), 1, 1)
    save(img, "pocket")


def book() -> None:
    """The book itself, shut, its strap done up: what opens the menus. Its
    label is bare: the game writes on it. And open a hand's breadth, under the
    mouse."""
    w, h = 40, 42
    for name, lift in (("book", 0), ("book_lit", 1)):
        img = sheet(w, h)
        # The leaves, seen past the cover's foot and side.
        leaves = block(img.size, 4, 4, w - 3, h - 2, "step")
        put(img, leaves, INK)
        put(img, shrink(leaves), CARD[1])
        for y in range(h - 5, h - 2, 1):
            dots(img, line(5, y, w - 5, y), LINE if y % 2 else CARD[1])
        for x in range(w - 6, w - 4):
            dots(img, line(x, 6, x, h - 4), LINE if x % 2 else CARD[1])
        # A red ribbon to keep the page.
        ribbon = poly(img.size, [(24, h - 6), (28, h - 6), (28, h - 1), (26, h - 3), (24, h - 1)])
        put(img, grow(ribbon), INK)
        put(img, ribbon, RED[1])
        cover = block(img.size, 1, 1, w - 6, h - 6, "round")
        put(img, cover, INK)
        inner = shrink(cover)
        put(img, inner, HIDE[1])
        put(img, SUB(inner, shift(inner, 0, 1)), HIDE[0])
        put(img, SUB(inner, shift(inner, 1, 0)), HIDE[0])
        put(img, SUB(inner, shift(inner, 0, -2)), HIDE[2])
        put(img, SUB(inner, shift(inner, -1, 0)), HIDE[2])
        # Its spine.
        spine = AND(inner, block(img.size, 2, 2, 6, h - 7))
        put(img, spine, HIDE[2])
        dots(img, line(7, 2, 7, h - 7), HIDE[4])
        dots(img, line(2, 3, 2, h - 8), HIDE[1])
        for y in (9, 10, h - 14, h - 13):
            dots(img, line(2, y, 6, y), GOLD[1] if y % 2 else GOLD[2])
        dots(img, [at for at in line(10, 4, w - 9, 4) + line(w - 9, 5, w - 9, h - 9) + line(w - 10, h - 9, 10, h - 9) + line(10, h - 10, 10, 5)], hx("e8bf84"), 2, 2)
        # Brass at its corners.
        for cx, cy, sx, sy in ((w - 7, 2, -1, 1), (w - 7, h - 7, -1, -1)):
            for i in range(6):
                for j in range(6 - i):
                    img.putpixel((cx + sx * i, cy + sy * j), GOLD[0] if i + j == 0 else GOLD[1] if i + j < 4 else GOLD[3])
        if lift:
            px = img.load()
            for y in range(h):
                for x in range(w):
                    p = px[x, y]
                    if p[3] and p != INK:
                        px[x, y] = tuple(min(255, int(v * 1.13) + 6) for v in p[:3]) + (255,)
        save(thrown(img, 1, 2), name)
    # The envelope on its cover, sealed.
    rows = ["kkkkkkkkkkkkkkk", "kwwwwwwwwwwwwwk", "kpwwwwwwwwwwwpk", "kwpwwwwwwwwwpwk", "kwwpwwrrrwwpwwk", "kwwwprrrrrpwwwk", "kwwwwrrorrwwwwk", "kwwwwrrrrrwwwwk", "kwwwwwrrrwwwwwk", "kpppppppppppppk", "kkkkkkkkkkkkkkk"]
    inks = {"k": INK, "w": CARD[0], "p": hx("cdb283"), "r": RED[1], "o": RED[0]}
    img = sheet(len(rows[0]), len(rows))
    for y, row in enumerate(rows):
        for x, key in enumerate(row):
            img.putpixel((x, y), inks[key])
    save(img, "envelope")


# --- along the top ----------------------------------------------------------
def sky() -> None:
    """The hour: a window on the sky, held in brass, the sun or the moon going
    over the hills in it; what is behind them is the game's to colour."""
    w, h = 40, 25
    mx, my = (w - 1) / 2, h - 3
    img, glass = sheet(w, h), none(w, h)
    for y in range(h):
        for x in range(w):
            d = math.hypot((x - mx) / 1.0, (y - my) / 1.06)
            if y > my:
                continue
            lit = way(x - mx, y - my)
            if d <= 19.6:
                if d > 18.6 or y == my:
                    color = INK
                elif d > 16.6:
                    color = tone(GOLD[:4], lit if d > 17.6 else lit * 0.5 - 0.3)
                elif d > 15.6:
                    color = INK
                else:
                    glass.putpixel((x, y), 255)
                    continue
                img.putpixel((x, y), color)
    # Its sill.
    sill = block(img.size, 0, h - 5, w - 1, h - 2, "step")
    put(img, sill, INK)
    dots(img, line(1, h - 4, w - 2, h - 4), GOLD[1])
    dots(img, line(1, h - 3, w - 2, h - 3), GOLD[3])
    save(thrown(img), "sky_frame")
    white = sheet(w, h)
    put(white, SUB(glass, block(img.size, 0, h - 5, w, h)), (255, 255, 255, 255))
    save(white, "sky_glass")
    hills = sheet(w, h)
    for x in range(w):
        top = h - 9 + round(2.2 * math.sin(x / 5.0) + 1.4 * math.sin(x / 2.7 + 1))
        far = h - 12 + round(2.6 * math.sin(x / 7.0 + 2.2))
        for y in range(min(top, far), h):
            if glass.getpixel((x, y)):
                hills.putpixel((x, y), (150, 150, 150, 255) if y < top else (255, 255, 255, 255) if y == top else (205, 205, 205, 255))
    save(hills, "sky_hills")
    sun = sheet(13, 13)
    put(sun, disc(sun.size, 6, 6, 3.6), GOLD[1])
    put(sun, disc(sun.size, 5.5, 5.5, 2.4), GOLD[0])
    for i in range(8):
        a = i * math.tau / 8
        sun.putpixel((round(6 + 5.6 * math.cos(a)), round(6 + 5.6 * math.sin(a))), GOLD[0])
    save(sun, "sun")
    moon = sheet(11, 11)
    put(moon, SUB(disc(moon.size, 5, 5, 4.2), disc(moon.size, 7, 4, 3.7)), hx("fff6d0"))
    save(moon, "moon")


def title() -> None:
    """The tail of the silk a title is pinned on: out from under the paper at
    its left, and turned over at its right (desk_art.py's "title")."""
    w, h = 26, 17
    img = sheet(w, h)
    body = poly((w, h), [(0, 0), (w - 1, 0), (w - 1, h - 1), (0, h - 1), (6, h // 2)])
    put(img, body, RED[1])
    put(img, AND(body, block(img.size, 0, h - 4, w, h - 1)), hx("96301a"))
    put(img, AND(ring(body, 1), block(img.size, 0, 1, w, 1)), RED[0])
    for y in (3, h - 4):
        dots(img, [at for at in line(5, y, w - 1, y)], GOLD[1], 2, 1)
    # In the shade of the paper it goes under.
    put(img, AND(body, block(img.size, w - 7, 0, w, h)), RED[2])
    put(img, ring(body), RED[3])
    save(img, "title_tail")


def props() -> None:
    """What the Seam Warden's plate has in place of a tube (BossBar): a beam,
    and the pit prop under it, sound and broken."""
    wood = ramp("e9bd80 c98f5c a26a4a 7b4a42 55303e")

    def timber(img: Image.Image, x: int, y: int, w: int, h: int, upright: bool) -> None:
        across = w if upright else h
        for i in range(w):
            for j in range(h):
                at = (i if upright else j) / max(1, across - 1)
                grain = (i * 7 + j * 3 if upright else i * 3 + j * 7) % 23 == 0
                img.putpixel((x + i, y + j), wood[min(4, int(at * 3.4) + grain)])

    def inked(img: Image.Image) -> Image.Image:
        mask = img.getchannel("A").point(lambda v: 255 if v else 0)
        out = sheet(*img.size)
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            shade = none(*img.size)
            shade.paste(mask, (dx, dy))
            put(out, shade, INK)
        out.alpha_composite(img)
        return out

    beam = sheet(134, 9)
    timber(beam, 1, 1, 132, 7, False)
    for x in (22, 66, 110):
        for y in (3, 5):
            beam.putpixel((x, y), wood[4])
    save(inked(beam), "prop_beam")
    whole = sheet(17, 24)
    timber(whole, 1, 1, 15, 4, False)
    timber(whole, 4, 5, 9, 15, True)
    timber(whole, 2, 20, 13, 3, False)
    for x in range(4, 13):
        whole.putpixel((x, 5), wood[4])
        whole.putpixel((x, 12), hx("625f78") if x < 9 else hx("46435c"))
    save(inked(whole), "prop")
    broken = sheet(17, 24)
    timber(broken, 1, 1, 15, 4, False)
    timber(broken, 2, 20, 13, 3, False)
    for i, (down, up) in enumerate(((4, 5), (2, 3), (5, 6), (3, 7), (1, 4), (3, 5), (2, 2), (4, 1), (1, 3))):
        for j in range(down):
            broken.putpixel((4 + i, 5 + j), wood[min(4, 1 + i // 3)])
        for j in range(up):
            broken.putpixel((4 + i, 19 - j), wood[min(4, i // 3)])
    save(inked(broken), "prop_broken")


def main() -> None:
    os.makedirs(OUT, exist_ok=True)
    medallion()
    animal()
    hero()
    seal()
    ranks()
    foes()
    tube("tube_health", 104, 14, {"hp": HEALTH, **AILING})
    tube("tube_energy", 88, 12, {"en": ENERGY, "mp": MANA})
    tube("tube_boss", 220, 14, {"hp_boss": HEALTH, "ghost_boss": ramp("fff6d8 ffe9b0 f2d58a d8b468")})
    tube("tube_friend", 48, 9, {"hp_friend": HEALTH, "rest_friend": ramp("e4dccb b3a894 8c816e 5f574a")})
    emblems()
    stamps()
    pocket()
    book()
    sky()
    title()
    props()
    with open(os.path.join(OUT, "hud.json"), "w", encoding="utf-8") as f:
        json.dump(DOC, f, separators=(",", ":"))
        f.write("\n")


if __name__ == "__main__":
    if len(sys.argv) > 1:
        OUT = sys.argv[1]
    main()

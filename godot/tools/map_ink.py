#!/usr/bin/env python3
"""The map's ink stamps: the peaks, trees, reeds and landmarks the map
screen's drawing is made of (MapGround), drawn in code on one sheet,
assets/map/ink.png. Our own art, CC0 like the rest of the repo's code.

Each kind is a row of its variants, light and nearly grey, so MapGround
tints a stamp to the ground it stands on: a peak white over the snow and
rust over the mines, every tree its own green. A peak is worked out row by
row from a seed: a lit west face, a shaded east one, the ridge winding down
between them and the creases that run off it, its foot left open so it
stands on the wash. The small things are drawn by hand below, a letter a
pixel (INKS).

MapGround.STAMPS holds the same names, sizes and counts (test_map_ground
checks them against the sheet). Run from godot/: python3 tools/map_ink.py
[--preview FILE] (needs Pillow, as tools/fire.py does).
"""
import math
import sys

from PIL import Image, ImageDraw

OUT = "assets/map/ink.png"
WIDE = 256

# The letters of the hand-drawn stamps.
INKS = {
    ".": (0, 0, 0, 0),
    "K": (58, 36, 20, 255),       # the pen's ink
    "k": (58, 36, 20, 150),       # the pen lifted
    "s": (58, 36, 20, 70),        # a thing's shade on the ground
    "h": (255, 252, 240, 255),    # the light's own side
    "l": (232, 226, 206, 255),
    "m": (196, 190, 172, 255),
    "d": (150, 143, 134, 255),
    "D": (112, 104, 100, 255),
    "t": (132, 92, 58, 255),      # wood, and its lit side
    "T": (203, 163, 112, 255),
    # The marks' own colours, which no ground tints.
    "R": (176, 58, 30, 255),      # rubric red (UiStyle.LAMP) and its lit side
    "r": (216, 98, 62, 255),
    "W": (255, 250, 234, 255),    # the page's white
    "w": (226, 207, 162, 255),
    "G": (242, 193, 78, 255),     # the story's gold
    "g": (190, 132, 44, 255),
    "V": (134, 84, 178, 255),     # a lair's violet
    "v": (196, 158, 226, 255),
    "E": (74, 158, 82, 255),      # a quest's green
    "e": (152, 214, 128, 255),
    "L": (150, 156, 222, 255),    # Hessa's lilac
    "i": (206, 210, 246, 255),
    "N": (142, 136, 128, 255),    # not open yet
    "n": (190, 184, 172, 255),
    "S": (62, 104, 118, 255),     # the sea's ink
    "Y": (250, 214, 110, 255),    # a lit lamp
    "O": (232, 116, 46, 255),     # fire in the mountain
    "A": (186, 160, 142, 255),    # its rock: lit, turning, shaded, dark
    "a": (152, 124, 110, 255),
    "B": (112, 90, 84, 255),
    "b": (84, 66, 64, 255),
    "P": (238, 226, 204, 255),    # smoke
    "p": (206, 188, 164, 255),
    "U": (112, 136, 176, 255),    # slate roofs: lit, own, shaded
    "u": (79, 104, 144, 255),
    "c": (56, 76, 110, 255),
}


def noise(seed: int, at: float) -> float:
    """Smooth noise along a line, -1 to 1."""
    def dot(i: int) -> float:
        n = (i * 374761393 + seed * 1442695041) & 0xFFFFFFFF
        n = ((n ^ (n >> 13)) * 1274126177) & 0xFFFFFFFF
        return ((n ^ (n >> 16)) & 0xFFFF) / 32767.5 - 1.0
    i = math.floor(at)
    t = at - i
    t = t * t * (3 - 2 * t)
    return dot(i) * (1 - t) + dot(i + 1) * t


def peak(wide: int, tall: int, seed: int) -> Image.Image:
    """One mountain `wide` by `tall`."""
    art = Image.new("RGBA", (wide, tall), (0, 0, 0, 0))
    apex = wide * (0.46 + 0.07 * noise(seed, 0.5))
    # Its slopes' jags: as many up a tall one as up a small one, or it is a fir.
    rough = min(max(0.6, wide / 16.0), 2.8)
    beat = 0.42 * min(1.0, 34 / tall)
    edges = []
    for y in range(tall):
        t = y / (tall - 1)
        # Steep at the head, spreading at the foot.
        spread = 0.72 * t + 0.28 * t * t
        west = apex - apex * spread + rough * noise(seed + 1, y * beat) * min(1.0, t * 3)
        east = apex + (wide - 1 - apex) * spread + rough * noise(seed + 2, y * beat) * min(1.0, t * 3)
        ridge = apex + (wide * 0.10) * t + rough * 1.5 * noise(seed + 3, y * beat * 0.86) * min(1.0, t * 2.5)
        west = max(0, round(west))
        east = min(wide - 1, round(east))
        edges.append((west, min(max(round(ridge), west + 1), east - 1) if east - west > 2 else round(apex), east))
    pixels = art.load()
    for y, (west, ridge, east) in enumerate(edges):
        for x in range(west, east + 1):
            if x <= ridge:
                # The lit face, a little greyer toward its foot and its edge.
                tone = "h" if x > west + 1 or y < tall * 0.5 else "l"
            else:
                tone = "d" if x < east - 1 else "D"
            pixels[x, y] = INKS[tone]
    # Creases: off the ridge every few rows, down each face.
    step = max(3, round(tall / 5))
    for n, top in enumerate(range(step // 2 + 1, tall - 1, step)):
        x, y = edges[top][1], top
        run = max(2, round((tall - top) * (0.55 + 0.25 * noise(seed + 9, n))))
        for i in range(run):
            px, py = x + 1 + round(i * 0.8), y + i
            if py < tall and px < edges[py][2]:
                pixels[px, py] = INKS["D"]
        for i in range(max(2, run // 2)):
            px, py = x - 1 - round(i * 0.7), y + 1 + i
            if py < tall and px > edges[py][0]:
                pixels[px, py] = INKS["m"]
    # The pen: the slopes' lines, darker down the shaded side.
    for y, (west, ridge, east) in enumerate(edges):
        before = edges[y - 1] if y else (west, ridge, east)
        for x in range(west, max(west, before[0] - 1) + 1):
            pixels[x, y] = INKS["K"]
        for x in range(min(east, before[2] + 1), east + 1):
            pixels[x, y] = INKS["K"]
    # The foot fades into the ground, a pixel in two, then one in three.
    for x in range(wide):
        for up, keep in ((0, 3), (1, 2)):
            y = tall - 1 - up
            r, g, b, a = pixels[x, y]
            if a and (x + up) % keep:
                pixels[x, y] = (r, g, b, 90)
    return art


def massif(seed: int, shoulders: list) -> Image.Image:
    """A great peak and its `shoulders` before it: [wide, tall, x] each."""
    art = Image.new("RGBA", (84, 64), (0, 0, 0, 0))
    art.alpha_composite(peak(68, 64, seed), (8, 0))
    for i, (wide, tall, x) in enumerate(shoulders):
        art.alpha_composite(peak(wide, tall, seed + 11 * (i + 1)), (x, 64 - tall))
    return art


def drawn(rows: str, inks: dict = {}) -> Image.Image:
    """A stamp drawn by hand, a letter a pixel, some in `inks` of its own."""
    lines = rows.strip("\n").split("\n")
    wide = max(len(line) for line in lines)
    art = Image.new("RGBA", (wide, len(lines)), (0, 0, 0, 0))
    for y, line in enumerate(lines):
        for x, letter in enumerate(line):
            art.putpixel((x, y), inks.get(letter) or INKS[letter])
    return art


TREES = ["""
...KKKK...
..KhhlmK..
.KhhhllmK.
KhhhlllmdK
KhllllmmdK
KllllmmmdK
KmllmmmddK
.KmmmmddK.
..KKddKK..
....tK....
..sstKss..
""", """
....KKK...
..KKhhlK..
.KhhhllmK.
.KhhlllmK.
KhhllKmmdK
KhlllmmmdK
KllKmmmddK
.KmmmmddK.
..KKmdKK..
...KtK....
..sstsss..
""", """
...KKK....
.KKhhlKK..
KhhhhllmK.
KhhllllmmK
KlhllmmmdK
KllmmmmddK
.KmmKmddK.
.KmmmddK..
..KKKKK...
....tK....
..sstsss..
""", """
..........
..KKKK....
.KhhhlKK..
KhhhlllmK.
KhhllllmdK
KhlllmmmdK
.KllmmmddK
.KKmmdddK.
...KKKKK..
....Kt....
..ssstss..
"""]

PINES = ["""
...K...
..KhK..
..KlK..
.KhmdK.
..KmK..
.KlmdK.
KhlmddK
.KlmdK.
KhlmmdK
KllmddK
.KKtKK.
.sstsss
""", """
...K...
..KhK..
.KhmK..
..KmdK.
.KlmK..
.KhmdK.
KhlmddK
..KmdK.
.KlmmdK
KhlmmdK
.KKtKK.
.sstsss
""", """
.......
...K...
..KhK..
..KlK..
.KhmdK.
.KlmdK.
..KmK..
.KhmmdK
KhlmmdK
KlmmddK
.KKtKK.
.sstsss
"""]

SNAGS = ["""
.K...K...
..K.K..K.
..KK..K..
K..KKK...
.KKK.....
...K.....
...K.....
..KKs....
""", """
...K.....
K..K..K..
.K.K.K...
..KKK..K.
....KKK..
....K....
....K....
...KKss..
""", """
..K......
..K..K...
.KK.K....
...KK.K..
...K.K...
...KK....
...K.....
..KKs....
"""]

REEDS = ["""
..K....
..K..K.
K.K..K.
K.kK.k.
.KkK.k.
.kkkkk.
sskkks.
""", """
.K..K..
.K..K..
.k.Kk.K
Kk.Kk.K
.kkkkK.
..kkkk.
.sskkss
""", """
....K..
.K..K..
.KK.k..
.kK.kK.
..kkk.K
..kkkk.
.sskkss
"""]

TUFTS = ["""
k...k
.k.k.
.kkk.
""", """
.k...
.k.k.
..kk.
""", """
...k.
k..k.
.kkk.
"""]

ROCKS = ["""
..KKK...
.KhhdK..
KhhlddK.
KhllddDK
.kkkkkks
""", """
...KK...
.KKhdK..
KhhldK..
KhlldDKK
.kkkkkks
""", """
.KK..K..
KhdKKhK.
KhldKhdK
KhldDldK
.kkkkkks
"""]

MOUTHS = ["""
...KKKKK...
.KKlhhlmKK.
KlhKKKKKmdK
KhKKKKKKKdK
KlKKKKKKKdK
KmKKKKKKKDK
KmKKKKKKKDK
KdKKKKKKKDK
.kKKKKKKKk.
"""]

SHRINES = ["""
..KKK..
.KhhlK.
.KhllK.
.KhldK.
.KlldK.
KKlddKK
KhllddK
.kkkkks
"""]

WELLS = ["""
..KKKKK..
.KtttttK.
KtttttttK
.K.....K.
.KKKKKKK.
.KlSSSdK.
.KmllldK.
..KKKKK..
"""]

LAMPS = ["""
.KKK.
KWYYK
KYYgK
.KKK.
..K..
..K..
.KKKs
"""]

CRATES = ["""
KKKKKK
KhllmK
KlKmKK
KlmKdK
KmKddK
KKKKKK
"""]

STAIRS = ["""
KKKKKKKKK
KhhhhhhhK
KllllllKK
KmmmmmKKK
KddddKKKK
KDDDKKKKK
KDDKKKKKK
KKKKKKKKK
"""]

STATUES = ["""
..KK...
.KhlK..
.KldK..
KhlldK.
KllddK.
.KldK..
KKKKKK.
KllddKs
"""]

# The same things drawn large, for a page close up (MapGround.LARGE).
BOXES = ["""
KKKKKKKKKKK.
KTTTTTTTTtK.
KTKKTTTKKtKs
KTTKKTKKTtKs
KTTTKKKTTtKs
KTTTKKKTTtKs
KTTKKTKKTtKs
KTKKTTTKKtKs
KtttttttttKs
KKKKKKKKKKKs
.sssssssssss
"""]

BARRELS = ["""
..KKKKK...
.KTTTttK..
KTTTTTttK.
KKKKKKKKKs
KTTTTTttKs
KTTTTTttKs
KTTTTTttKs
KKKKKKKKKs
KTTTTTttKs
.KTTTttK.s
..KKKKKss.
"""]

FLIGHTS = ["""
KKKKKKKKKKKKKKKKK
KhhhKKKKKKKKKKKKK
KhhhKlllKKKKKKKKK
KhhhKlllKmmmKKKKK
KhhhKlllKmmmKdddK
KhhhKlllKmmmKdddK
KhhhKlllKmmmKdddK
KhhhKlllKmmmKdddK
KhhhKlllKmmmKdddK
KhhhKlllKmmmKdddK
KhhhKlllKmmmKdddK
KKKKKKKKKKKKKKKKK
"""]

FIGURES = ["""
...KKKK....
..KhhldK...
..KhlldK...
..KKlddK...
.KhhllddK..
KhhKlldKdK.
KhlKlldKdK.
KhlKlldKdK.
.KKhlldKK..
..KhlldK...
..KhlldK...
.KKKKKKKK..
KhlllllddK.
KhlllllddKs
KKKKKKKKKKs
.ssssssssss
"""]

TORCHES = ["""
...O...
..OYO..
.OYWYO.
.OYWYO.
..OYO..
.KKKKK.
.KTttK.
..KtK..
..KtK..
...K...
"""]

BOULDERS = ["""
....KKKKK......
..KKhhhldKK....
.KhhhhllddDK...
KhhhllllddDDK..
KhhlllKlddDDDK.
KhllllKKdddDDDK
KlllddddKddDDDK
.KKKKKKKKKKKKKK
..ssssssssssss.
""", """
.....KKKK......
....KhhldK.....
.KKKhhlldDK....
KhhKhllldDDKKK.
KhlKhllddDKhldK
KhldKlldDDKlldD
KlldDKddDKKlddD
.KKKKKKKKKKKKKK
..ssssssssssss.
"""]

SHIPS = ["""
..........K..........
..........KRR........
..........KRRRr......
..........K..........
....KKKKKKKKKKKKK....
...KhhhhlKKhhhllmK...
..KhhhhllKKhhhlllmK..
..KhhhlllKKhhllllmK..
..KhhllllKKhlllmmdK..
...KllllmKKlllmmdK...
....KKKKKKKKKKKKK....
..........K..........
..KKKKKKKKKKKKKKKKKK.
..KtttttttttttttttK..
...KtttttttttttttK...
....KKKKKKKKKKKKK....
.SS...SSSS...SSS..SS.
...SS.....SS....S....
"""]

SERPENTS = ["""
...KKKK....................
..KeeEEK...................
.KeKeEEEK......KKKK........
.KeeeEEEK....KKeeEEKK....KK
..KKKeEEK...KeeEKKEEEK..KeK
...rKeEEK..KeeEK..KEEEK.KEK
....KeEEK..KeEK....KEEKKEEK
SSS.KeEEK.SKeEK.SS.KEEEEEKS
..SSSKKKSSS.KKSSS.SSKKKKKSS
"""]

WAVES = ["""
.SS...SS.
S..SSS..S
""", """
..SS.....
SS..SSS..
""", """
...SSS...
SSS...SS.
"""]

# The marks, thirteen pixels square: each its own shape, so none is told
# from another by its colour alone.
MARKS = ["""
....KKKKK....
...KWWWWWK...
..KWWRRRWWK..
..KWRRRRRWK..
..KWRRRRRWK..
..KWWRRRWWK..
...KWWWWWK...
...KWWWWwK...
....KWWwK....
....KWWwK....
.....KWK.....
.....KwK.....
......K......
""", """
...KK........
..KWRKKK.....
..KWRrrRKKK..
..KWRrRRRRRKK
..KWRRRRRRRRK
..KWRRRRRKKK.
..KWRRKKK....
..KWKK.......
..KwK........
..KwK........
..KwK........
.KKwKKs......
.KKKKKsss....
""", """
...KK........
..KWNKKK.....
..KWNnnNKKK..
..KWn.....NKK
..KWN......nK
..KWn..NNKKK.
..KWNnKK.....
..KWKK.......
..KwK........
..KwK........
..KwK........
.KKwKKs......
.KKKKKsss....
""", """
...KKKKKKK...
..KvWWWWWvK..
.KvWWWWWWWvK.
.KWWWWWWWWVK.
.KWKKKWKKKVK.
.KWKVKWKVKVK.
.KWKKKWKKKVK.
.KvWWKWKWWVK.
..KKWWWWWKK..
...KWKWKVK...
...KWKWKVK...
....KKKKK....
.............
""", """
....KKKKK....
..KKeeeeeKK..
.KeeeWWWeEEK.
.KeeeWWWEEEK.
.KeeEWWWEEEK.
.KeEEWWWEEEK.
.KeEEEWEEEEK.
.KeEEEEEEEEK.
.KEEEWWWEEEK.
..KKEWWWEKK..
....KKKEK....
......KEK....
.......KK....
""", """
.............
.KKKKKKKKKKK.
KWWWWWWWWWWwK
KKWWWWWWWWwKK
KWKWWWWWWwKwK
KWWKWWWWwKwwK
KWWWKRRRKwwwK
KWWKwRRRwKwwK
KWKwwwwwwwKwK
KKwwwwwwwwwKK
KwwwwwwwwwwwK
.KKKKKKKKKKK.
.............
""", """
......K......
.....KiK.....
.....KiKK....
....KiiLK....
...KiWiLLK...
..KiWWiLLK...
..KiWWWiLLK..
..KiWWWiLLK..
..KLiWWiLLK..
...KLiiLLK...
..KKKKKKKKK..
..KNnnnnNNK..
...KKKKKKK...
""", """
.KK.......KK.
KrRK.....KrRK
KRRRK...KrRRK
.KRRRK.KrRRK.
..KRRRKrRRK..
...KRRRRRK...
....KRRRK....
...KrRRRRK...
..KrRRKRRRK..
.KrRRK.KRRRK.
KrRRK...KRRRK
KRRK.....KRRK
.KK.......KK.
"""]

# A camp the crown keeps: its tent, and its colours over it ("R" the cloth's).
CAMP = """
.......KK......
.......KRRKK...
.......KRRRRK..
.......KRrKK...
.......KKK.....
.......KK......
......KWwK.....
.....KWWwwK....
.....KWWKwK....
....KWWKKwwK...
...KWWWKKKwwK..
...KWWKKKKwwK..
..KWWWKKKKwwwK.
.KKKKKKKKKKKKKK
...ssssssssssss
"""

# The crown's standard beside a place's name, and the country's flag in the
# cartouche: a cloth ("L" lit, "M", "D" in shade) hung from a gilt bar.
STANDARD = """
......K......
.....KYK.....
KKKKKKYKKKKKK
KYYYYYYYYYYgK
KKKKKKKKKKKKK
.KLMMMMMMMDK.
.KLMMMMMMMDK.
.KLMMMMMMMDK.
.KLMMMMMMMDK.
.KLMMMMMMMDK.
.KLMMMMMMMDK.
.KLMMMMMMMDK.
.KLMMMMMMMDK.
.KLMMMMMMMDK.
.KLMMMMMMMDK.
.KLMMMKMMMDK.
.KLMMKtKMMDK.
.KLMKKtKKMDK.
.KKK.KtK.KKK.
.....KtK.....
.....KtKs....
.....KKKsss..
"""
# Pixelheim's own sign, before there is a crown: a letter, sealed.
LETTER = """
.......
WgWWWgW
WWgrgWW
WWWrWWW
WWWWWWW
ggggggg
.......
.......
"""
# The four cloths and what goes on them (tools/hand/places_walls.py's CLOTHS
# and DEVICES, in the map's inks).
CLOTHS = {
    "red": ((216, 82, 58), (176, 50, 34), (126, 32, 28)),
    "blue": ((104, 146, 192), (66, 104, 156), (44, 72, 116)),
    "green": ((112, 152, 78), (74, 116, 60), (48, 82, 48)),
    "plum": ((150, 98, 150), (112, 66, 116), (78, 44, 84)),
}
DEVICES = {
    "crown": """
.......
Y..Y..Y
YY.Y.YY
YYYYYYY
ggggggg
.......
YYYYYYg
.......
""", "flame": """
...Y...
..YY...
..YYY..
.YYYYY.
.YYWYY.
YYWWWYg
.YWWWg.
..ggg..
""", "tower": """
Y.YYY.g
YYYYYgg
.YYYYg.
.YY.Yg.
.YY.Yg.
.YYYYg.
.YYYYg.
YYYYYgg
""", "feather": """
.....YY
...YYgY
..YYgYY
.YYgYY.
.YgY...
..gYY..
.g.....
g......
"""}
ARMS = {
    "crown": """
........Y........
.......YWY.......
.Y......Y......Y.
YWY....YYY....YWY
.Y....YYYYY....Y.
.YY...YYYYY...Yg.
.YYY.YYYYYYY.YYg.
.YYYYYYYYYYYYYgg.
.YYYYYYYYYYYYYgg.
..YYYYYYYYYYYgg..
..ggggggggggggg..
..YWYYYWYWYYYWg..
..YYYYYYYYYYYYg..
..ggggggggggggg..
""", "flame": """
.......Y.......
......YY.......
.....YYY.......
.....YYYY...Y..
....YYYYYY.YY..
...YYYYYYYYYY..
..YYYYYYYYYYY..
..YYYYWYYYYYYY.
.YYYYWWYYYYYYY.
.YYYYWWWYYYYYYg
.YYYWWWWWYYYYYg
.YYYWWWWWWYYYgg
..YYWWWWWWYYYg.
..gYYWWWWYYYgg.
...ggYYYYYggg..
.....gggggg....
""", "tower": """
YYY.YYYYY.ggg
YYY.YYYYY.ggg
YYYYYYYYYYggg
YYYYYYYYYYggg
.gggggggggggg
..YYYYYYYggg.
..YYYggYYggg.
..YYYggYYggg.
..YYYggYYggg.
..YYYYYYYggg.
..YYYYYYYggg.
..YYYYYYYggg.
..YYYggYYggg.
..YYggggYggg.
..YYggggYggg.
.YYYggggYYggg
YYYYggggYYggg
""", "feather": """
............YYY.
..........YYYYYY
........YYYYYgYY
......YYYYYYgYYY
.....YYYYYYgYYY.
....YYYYYYgYYYY.
....YYYYYgYYYY..
...YYYYYgYYYYY..
...YYYYgYYYY....
...YYYgYYYYYY...
...YYgYYYYY.....
...YgYYYYY......
...gYYYY........
..gY............
.gg.............
gg..............
"""}


FLOWERS = ["""
.R...
RYR..
.R.W.
.kWYW
..kW.
""", """
..W..
.WYW.
..WR.
..RYR
.k.R.
""", """
.L...
LYL..
.L.R.
.kRYR
..kR.
"""]

# The shop signs over the village's doors: a round board, and what's sold.
SIGNS = {
    "inn": """
KKKKK..
KWWWKKK
KGgGK.K
KGgGK.K
KGgGKKK
KKKKK..
""", "smith": """
KKKKKKK
.KDDDK.
..KDK..
..KDK..
.KDDDK.
KKKKKKK
""", "shop": """
..KKK..
.KGGGK.
KGYKGgK
KGYKGgK
.KGGgK.
..KKK..
""", "alchemist": """
..KKK..
..KWK..
..KEK..
.KeEEK.
KeEEEEK
.KKKKK.
""", "hall": """
...K...
.KKwKK.
KKKKKKK
.KwKwK.
.KwKwK.
KKKKKKK
""", "home": """
.KK.KK.
KRrKRRK
KRRRRRK
.KRRRK.
..KRK..
...K...
"""}


def sign(what: str) -> Image.Image:
    """A shop's board: a round of pale wood, and `what` on it."""
    art = Image.new("RGBA", (13, 13), (0, 0, 0, 0))
    pen = ImageDraw.Draw(art)
    pen.ellipse([0, 0, 12, 12], fill=INKS["W"], outline=INKS["K"])
    pen.arc([1, 1, 11, 11], 20, 160, fill=INKS["w"])
    art.alpha_composite(drawn(SIGNS[what]), (3, 3))
    return art


def dyed(rows: str, cloth: str) -> Image.Image:
    """`rows` drawn with the crown's cloth of that colour."""
    lit, own, shade = (tone + (255,) for tone in CLOTHS[cloth])
    return drawn(rows, {"L": lit, "M": own, "D": shade, "r": shade, "R": own})


def standard(cloth: str, device: str) -> Image.Image:
    art = dyed(STANDARD, cloth)
    art.alpha_composite(drawn(DEVICES.get(device, LETTER)), (3, 6))
    return art


def flag(cloth: str) -> Image.Image:
    """The country's flag as the cartouche shows it, bare: its cloth in three
    soft folds, cut in two at the foot, on a gilt bar."""
    wide, tall = 33, 46
    lit, own, shade = (tone + (255,) for tone in CLOTHS[cloth])
    art = Image.new("RGBA", (wide, tall), (0, 0, 0, 0))
    pen = ImageDraw.Draw(art)
    for x in range(3, wide - 3):
        # The foot: two points, the notch between them; the hem dips with the folds.
        foot = tall - 2 - round(9 * max(0.0, 1.0 - abs(x - 16) / 8.0))
        tone = lit if x in (4, 5, 6, 14, 23) else shade if x in (3, 10, 11, 19, 20, 28, 29) else own
        pen.line([x, 6, x, foot], fill=tone)
        pen.point([x, foot], fill=INKS["g"])
        pen.point([x, foot + 1], fill=INKS["K"])
        pen.point([x, 6], fill=shade)
    pen.line([2, 6, 2, tall - 2], fill=INKS["K"])
    pen.line([wide - 3, 6, wide - 3, tall - 2], fill=INKS["K"])
    pen.rectangle([0, 2, wide - 1, 5], fill=INKS["Y"], outline=INKS["K"])
    pen.line([2, 4, wide - 3, 4], fill=INKS["g"])
    pen.rectangle([15, 0, 17, 5], fill=INKS["Y"], outline=INKS["K"])
    return art


def arms(device: str) -> Image.Image:
    """What the flag bears, in the middle of a stamp as large for all four."""
    art = Image.new("RGBA", (17, 18), (0, 0, 0, 0))
    big = drawn(ARMS[device])
    art.alpha_composite(big, ((17 - big.width) // 2, (18 - big.height) // 2))
    return art


def scroll(part: str) -> Image.Image:
    """The ribbon a name is lettered on: its left end, its middle, which runs
    on, or its right end."""
    wide, band, drop = 22, 27, 6
    art = Image.new("RGBA", (wide, band + drop), (0, 0, 0, 0))
    pen = ImageDraw.Draw(art)
    from_x = 0
    if part != "middle":
        from_x = 11
        pen.polygon([(0, drop), (from_x + 5, drop), (from_x + 5, band + drop - 1), (0, band + drop - 1), (6, drop + band // 2)], fill=INKS["w"], outline=INKS["K"])
        pen.polygon([(from_x, band - 1), (from_x + 5, band - 1), (from_x + 5, band + drop - 1)], fill=INKS["t"], outline=INKS["K"])
    pen.rectangle([from_x, 0, wide, band - 1], fill=INKS["W"])
    pen.line([from_x, band - 2, wide, band - 2], fill=INKS["w"])
    pen.line([from_x, 0, wide, 0], fill=INKS["K"])
    pen.line([from_x, band - 1, wide, band - 1], fill=INKS["K"])
    if part != "middle":
        pen.line([from_x, 0, from_x, band - 1], fill=INKS["K"])
        pen.line([from_x + 1, 1, from_x + 1, band - 2], fill=INKS["w"])
    return art.transpose(Image.FLIP_LEFT_RIGHT) if part == "right" else art


def tower(pen: ImageDraw.ImageDraw, x: int, top: int, wide: int, foot: int, roof: int) -> None:
    """A round tower, `roof` px of slate cone on it, or battlements for 0."""
    right = x + wide - 1
    pen.rectangle([x, top, right, foot], fill=INKS["l"], outline=INKS["K"])
    pen.line([x + 1, top + 1, x + 1, foot - 1], fill=INKS["h"])
    shade = max(2, wide * 2 // 5)
    pen.rectangle([right - shade, top + 1, right - 1, foot - 1], fill=INKS["m"])
    pen.line([right - 1, top + 1, right - 1, foot - 1], fill=INKS["d"])
    mid = x + wide // 2
    pen.line([mid, top + 4, mid, top + 6], fill=INKS["K"])
    if roof == 0:
        pen.rectangle([x - 1, top, right + 1, top + 2], fill=INKS["l"], outline=INKS["K"])
        for i in range(x - 1, right + 2, 2):
            pen.point((i, top - 1), fill=INKS["K"])
        return
    for y in range(roof + 1):
        half = round((wide / 2 + 1) * y / roof)
        west, east = mid - half, mid + half - (1 - wide % 2)
        for i in range(west, east + 1):
            tone = "K" if i in (west, east) or y == roof else "U" if i < mid - half // 3 else "u" if i <= mid + half // 3 else "c"
            pen.point((i, top - roof + y), fill=INKS[tone])


def pennant(pen: ImageDraw.ImageDraw, x: int, y: int) -> None:
    pen.line([x, y, x, y + 6], fill=INKS["K"])
    pen.line([x + 1, y, x + 5, y + 1], fill=INKS["K"])
    pen.line([x + 1, y + 1, x + 4, y + 1], fill=INKS["r"])
    pen.line([x + 1, y + 2, x + 5, y + 2], fill=INKS["R"])
    pen.line([x + 1, y + 3, x + 3, y + 3], fill=INKS["K"])


def keep() -> Image.Image:
    """Greyhold: a keep between two slate-roofed towers."""
    art = Image.new("RGBA", (41, 38), (0, 0, 0, 0))
    pen = ImageDraw.Draw(art)
    pen.rectangle([6, 36, 40, 37], fill=INKS["s"])
    tower(pen, 14, 12, 13, 34, 0)
    pennant(pen, 20, 4)
    pen.rectangle([7, 22, 33, 36], fill=INKS["l"], outline=INKS["K"])
    pen.rectangle([24, 23, 32, 35], fill=INKS["m"])
    for i in range(7, 34, 4):
        pen.rectangle([i, 20, i + 1, 22], fill=INKS["l"], outline=INKS["K"])
    for y, x in ((26, 10), (29, 13), (32, 10), (26, 27), (30, 29)):
        pen.line([x, y, x + 1, y], fill=INKS["d"])
    pen.rectangle([17, 28, 23, 36], fill=INKS["K"])
    pen.rectangle([18, 27, 22, 27], fill=INKS["K"])
    for i in (18, 20, 22):
        pen.line([i, 29, i, 35], fill=INKS["t"])
    tower(pen, 1, 17, 9, 36, 11)
    tower(pen, 31, 17, 9, 36, 11)
    return art


def dome() -> Image.Image:
    """Liane's observatory: a round tower, its dome open to the glass."""
    art = Image.new("RGBA", (27, 27), (0, 0, 0, 0))
    pen = ImageDraw.Draw(art)
    pen.rectangle([6, 25, 25, 26], fill=INKS["s"])
    pen.line([15, 8, 24, 2], fill=INKS["K"], width=4)
    pen.line([15, 8, 23, 3], fill=INKS["G"], width=2)
    pen.line([23, 1, 25, 4], fill=INKS["K"])
    pen.pieslice([3, 4, 21, 22], 180, 360, fill=INKS["u"], outline=INKS["K"])
    pen.arc([4, 5, 20, 21], 185, 250, fill=INKS["U"])
    pen.arc([5, 6, 19, 20], 185, 240, fill=INKS["U"])
    pen.arc([4, 5, 20, 21], 300, 355, fill=INKS["c"])
    pen.arc([5, 6, 19, 20], 310, 355, fill=INKS["c"])
    pen.rectangle([4, 13, 20, 25], fill=INKS["l"], outline=INKS["K"])
    pen.line([5, 14, 5, 24], fill=INKS["h"])
    pen.rectangle([15, 14, 19, 24], fill=INKS["m"])
    pen.line([5, 15, 19, 15], fill=INKS["d"])
    pen.rectangle([10, 19, 13, 25], fill=INKS["K"])
    pen.point([(7, 18), (16, 18)], fill=INKS["K"])
    return art


MINES = ["""
.....KKKKKK......
...KKhhllmmKK....
..KhhhllllmmmK...
.KtttttttttttttK.
.KKKKKKKKKKKKKKK.
.KhKtKKKKKKKtKmK.
.KlKtKKKKKKKtKdK.
KhlKtKKKKKKKtKdDK
KllKtKKKKKKKtKdDK
KlmKtKkKKKkKtKDDK
KmmKtKtttttKtKDDK
.kkKKkKkkkKkKKkks
....kttttttttk...
....K..kkk..K....
"""]


def smoke(pen: ImageDraw.ImageDraw, puffs: list) -> None:
    """Puffs [x, y, r], one cloud: inked round, shaded under."""
    for x, y, r in puffs:
        pen.ellipse([x - r - 1, y - r - 1, x + r + 1, y + r + 1], fill=INKS["K"])
    for x, y, r in puffs:
        pen.ellipse([x - r, y - r, x + r, y + r], fill=INKS["p"])
    for x, y, r in puffs:
        pen.ellipse([x - r, y - r, x + r - 2, y + r - 2], fill=INKS["P"])


DRAGON = """
...........K...................
..........KRK......KK..........
.........KRrRK...KKRRK.........
........KRrrRRK.KRrRRRK........
...K...KRrrRRRRKRrrRRRRK.......
..KRK..KRrRRKRRKRrRRKKRRK......
.KRRKKKRRRRRRRRRRRRK..KKK......
KRYRRRRRRRRRRRRRRRRRKK.........
.KRRRKKKRRRRRRRRRRRRRRKK....KK.
..KKK...KKrrrrRRRRKKRRRRKKKKRRK
..........KKKKKKKK..KKRRRRRRRK.
............K.K.......KKKKKKK..
............KK.KK..............
"""


def ashen() -> Image.Image:
    """The Ashen Mountain: the highest of all, broken open at the head, fire
    in it, and over it what sleeps there."""
    wide, tall, sky = 67, 46, 30
    art = Image.new("RGBA", (wide, tall + sky), (0, 0, 0, 0))
    rock = peak(wide, tall + 9, 107)
    tones = {INKS["h"]: "A", INKS["l"]: "A", INKS["m"]: "a", INKS["d"]: "B", INKS["D"]: "b"}
    pixels = rock.load()
    for y in range(rock.height):
        for x in range(wide):
            tone = tones.get(pixels[x, y])
            if tone:
                pixels[x, y] = INKS[tone]
    # Its head gone: a broken rim, the fire behind it.
    rim = [round(9 + 2.2 * noise(5, x * 0.55)) for x in range(wide)]
    head = [x for x in range(wide) if any(pixels[x, y][3] > 200 for y in range(rim[x] + 1))]
    for x in head:
        for y in range(rim[x]):
            pixels[x, y] = (0, 0, 0, 0)
        pixels[x, rim[x]] = INKS["K"]
        if head[0] + 1 < x < head[-1] - 1:
            pixels[x, rim[x] - 1] = INKS["O" if x % 3 else "Y"]
            pixels[x, rim[x] - 2] = INKS["K"]
    pen = ImageDraw.Draw(rock)
    # The fire runs down two creases.
    for start, lean, run in ((head[len(head) // 3], -0.42, 15), (head[len(head) * 2 // 3], 0.55, 19)):
        for i in range(run):
            x = round(start + lean * i + 1.3 * noise(9 + start, i * 0.4))
            y = rim[start] + 1 + i
            if pixels[x, y][3] > 200:
                pixels[x, y] = INKS["Y" if i < 4 else "O"]
                if i < run * 0.6:
                    pixels[x + 1, y] = INKS["O" if i < 5 else "R"]
    cloud = Image.new("RGBA", art.size, (0, 0, 0, 0))
    mid = (head[0] + head[-1]) // 2
    smoke(ImageDraw.Draw(cloud), [(mid + 1, sky - 1, 3), (mid + 5, sky - 6, 4), (mid + 11, sky - 9, 4), (mid + 17, sky - 11, 5), (mid + 25, sky - 12, 4)])
    art.alpha_composite(cloud)
    art.alpha_composite(rock, (0, sky - 9))
    art.alpha_composite(drawn(DRAGON), (0, 9))
    return art.crop((0, 6, wide, tall + sky))


PIN = """
.....KKKKKKK.....
...KKWWWWWWWKK...
..KWWWWWWWWWWWK..
.KWWWWRRRRRWWWWK.
.KWWWRRRRRRRWWwK.
KWWWRRrrRRRRRWWwK
KWWWRRrRRRRRRWWwK
KWWWRRRRRRRRRWWwK
KWWWRRRRRRRRRWWwK
KWWWRRRRRRRRRWWwK
.KWWWRRRRRRRWWwK.
.KWWWWRRRRRWWWwK.
..KWWWWWWWWWWwK..
...KWWWWWWWWwK...
....KWWWWWWwK....
.....KWWWWwK.....
.....KWWWwwK.....
......KWWwK......
......KWWwK......
.......KwK.......
...sss.KwK.sss...
..sssssssssssss..
...sssss.sssss...
"""


def chalk(size: tuple) -> tuple:
    art = Image.new("RGBA", size, (0, 0, 0, 0))
    return art, ImageDraw.Draw(art)


def hulk() -> Image.Image:
    """What's left of a boat, on her side: her bow whole, her ribs bare."""
    art, pen = chalk((66, 30))
    pen.ellipse([4, 24, 63, 29], fill=INKS["s"])
    hull = [(1, 5), (9, 8), (22, 10), (38, 10), (41, 14), (37, 16), (42, 20), (38, 22), (40, 26), (14, 26), (7, 20)]
    pen.polygon(hull, fill=INKS["t"], outline=INKS["K"])
    for dy, tone in ((3, "T"), (7, "K"), (11, "K")):
        pen.line([(4 + dy // 2, 6 + dy), (10 + dy // 3, 8 + dy), (22, 10 + dy), (36 - dy // 4, 10 + dy)], fill=INKS[tone])
    pen.line([(3, 6), (9, 9), (22, 11), (37, 11)], fill=INKS["T"])
    pen.line([(1, 5), (0, 1)], fill=INKS["K"], width=2)
    pen.line([(14, 26), (64, 27)], fill=INKS["K"], width=2)
    for x, tall in ((46, 15), (52, 12), (58, 8), (63, 4)):
        rib = [(x - 2, 26), (x + 1, 26 - tall // 2), (x, 26 - tall)]
        pen.line([(a + 1, b) for a, b in rib], fill=INKS["T"])
        pen.line(rib, fill=INKS["K"])
    return art


def font() -> Image.Image:
    """The Tidecaller's: a basin full to the lip, a candle each side."""
    art, pen = chalk((58, 30))
    pen.ellipse([10, 23, 51, 29], fill=INKS["s"])
    pen.polygon([(20, 17), (37, 17), (35, 23), (40, 27), (17, 27), (22, 23)], fill=INKS["m"], outline=INKS["K"])
    pen.line([(33, 18), (32, 23), (37, 26)], fill=INKS["d"])
    pen.ellipse([11, 6, 46, 20], fill=INKS["l"], outline=INKS["K"])
    pen.arc([12, 7, 45, 19], 120, 260, fill=INKS["h"])
    pen.ellipse([15, 8, 42, 16], fill=INKS["S"], outline=INKS["K"])
    pen.line([20, 11, 27, 11], fill=INKS["i"])
    pen.line([30, 13, 36, 13], fill=INKS["i"])
    for x, top in ((4, 14), (52, 12)):
        pen.rectangle([x - 2, top, x + 1, 27], fill=INKS["h"], outline=INKS["K"])
        pen.line([x, top + 1, x, 26], fill=INKS["w"])
        pen.line([x - 1, top - 4, x - 1, top - 2], fill=INKS["O"])
        pen.line([x, top - 3, x, top - 2], fill=INKS["Y"])
        pen.point((x - 1, top - 1), fill=INKS["K"])
    return art


def ore() -> Image.Image:
    """The heart of black ore on its bed of embers."""
    art, pen = chalk((50, 47))
    pen.ellipse([1, 37, 48, 46], fill=INKS["s"])
    for rock, lit in (
        ([(10, 40), (7, 26), (13, 12), (21, 3), (31, 5), (39, 17), (43, 30), (39, 40)], [(13, 13), (21, 4), (25, 14), (17, 25), (9, 27)]),
        ([(3, 42), (4, 32), (11, 28), (17, 34), (17, 42)], [(5, 33), (11, 29), (12, 35), (6, 38)]),
        ([(33, 42), (32, 34), (38, 28), (45, 32), (47, 42)], [(34, 34), (38, 29), (40, 35), (35, 38)]),
    ):
        pen.polygon(rock, fill=INKS["b"], outline=INKS["K"])
        pen.polygon(lit, fill=INKS["B"])
    pen.line([(25, 14), (32, 19), (34, 31)], fill=INKS["K"])
    pen.line([(25, 14), (17, 25), (19, 36)], fill=INKS["K"])
    pen.line([(21, 31), (24, 25), (27, 31), (29, 27)], fill=INKS["O"])
    for x, y, tone in ((18, 42, "O"), (21, 41, "Y"), (24, 43, "O"), (27, 42, "Y"), (30, 43, "O"), (13, 44, "O"), (36, 44, "O"), (24, 38, "O"), (28, 39, "Y")):
        pen.line([x, y, x + 1, y], fill=INKS[tone])
    return art


def table() -> Image.Image:
    """The garrison's long table, laid, and the Captain's chair at its end."""
    art, pen = chalk((222, 32))
    pen.rectangle([4, 27, 206, 30], fill=INKS["s"])
    pen.rectangle([2, 5, 204, 24], fill=INKS["T"], outline=INKS["K"])
    pen.rectangle([2, 24, 204, 27], fill=INKS["t"], outline=INKS["K"])
    for y, x0 in ((11, 3), (18, 3)):
        pen.line([x0, y, 203, y], fill=INKS["t"])
    for i, x in enumerate(range(14, 200, 21)):
        pen.ellipse([x, 7, x + 7, 11], fill=INKS["h"], outline=INKS["K"])
        pen.ellipse([x + 9, 18, x + 16, 22], fill=INKS["h"], outline=INKS["K"])
        if i % 3 == 1:
            pen.rectangle([x + 11, 8, x + 13, 13], fill=INKS["d"], outline=INKS["K"])
    pen.rectangle([209, 7, 220, 29], fill=INKS["t"], outline=INKS["K"])
    pen.rectangle([211, 9, 218, 19], fill=INKS["R"])
    pen.line([210, 21, 219, 21], fill=INKS["K"])
    for x in (209, 220):
        pen.point((x, 6), fill=INKS["K"])
    return art


def compass(half: int) -> Image.Image:
    """The rose: eight points about a ring, each lit on one side, and N."""
    big = 4
    wide = (half * 2 + 1)
    art = Image.new("RGBA", (wide * big, (wide + 9) * big), (0, 0, 0, 0))
    pen = ImageDraw.Draw(art)
    mid = (half * big + big / 2, (half + 9) * big + big / 2)

    def at(turn: float, reach: float):
        return (mid[0] + math.sin(turn) * reach * big, mid[1] - math.cos(turn) * reach * big)

    def ring(reach: float, thick: int):
        pen.ellipse([mid[0] - reach * big, mid[1] - reach * big, mid[0] + reach * big, mid[1] + reach * big], outline=INKS["K"], width=thick * big)
    ring(half * 0.66, 1)
    ring(half * 0.58, 1)
    for i in range(32):
        turn = math.pi * i / 16
        pen.line([at(turn, half * 0.58), at(turn, half * 0.66)], fill=INKS["K"], width=big)
    for length, base, shift in ((half * 0.62, 0.17, math.pi / 4), (half, 0.2, 0.0)):
        for i in range(4):
            turn = shift + math.pi / 2 * i
            for side, fill in ((-1, INKS["W"]), (1, INKS["K"])):
                elbow = at(turn + side * math.pi / 4, half * base)
                pen.polygon([mid, at(turn, length), elbow], fill=fill)
                pen.line([at(turn, length), elbow, mid, at(turn, length)], fill=INKS["K"], width=big // 2 + 1)
    small = art.resize((wide, wide + 9), Image.BOX)
    pixels = small.load()
    for y in range(small.height):
        for x in range(small.width):
            r, g, b, a = pixels[x, y]
            pixels[x, y] = (r, g, b, 255 if a > 150 else 150 if a > 70 else 0)
    for y, row in enumerate(["K...K", "KK..K", "K.K.K", "K..KK", "K...K", "K...K"]):
        for x, letter in enumerate(row):
            if letter == "K":
                pixels[half - 2 + x, y + 1] = INKS["K"]
    return small


ROWS = [
    ("crag", [peak(13, 9, 11 + i) for i in range(6)]),
    ("peak", [peak(21, 15, 31 + i) for i in range(6)]),
    ("mount", [peak(31, 23, 51 + i) for i in range(6)]),
    ("giant", [peak(45, 34, 71 + i) for i in range(4)]),
    ("titan", [massif(91, [(44, 40, 0), (30, 24, 54), (22, 15, 32)]), massif(95, [(40, 34, 44), (32, 25, 0), (20, 13, 27)]), massif(102, [(36, 42, 47), (40, 28, 2)])]),
    ("tree", [drawn(rows) for rows in TREES]),
    ("pine", [drawn(rows) for rows in PINES]),
    ("snag", [drawn(rows) for rows in SNAGS]),
    ("reed", [drawn(rows) for rows in REEDS]),
    ("tuft", [drawn(rows) for rows in TUFTS]),
    ("rock", [drawn(rows) for rows in ROCKS]),
    ("mouth", [drawn(rows) for rows in MOUTHS]),
    ("shrine", [drawn(rows) for rows in SHRINES]),
    ("well", [drawn(rows) for rows in WELLS]),
    ("lamp", [drawn(rows) for rows in LAMPS]),
    ("crate", [drawn(rows) for rows in CRATES]),
    ("stairs", [drawn(rows) for rows in STAIRS]),
    ("statue", [drawn(rows) for rows in STATUES]),
    ("box", [drawn(rows) for rows in BOXES]),
    ("barrel", [drawn(rows) for rows in BARRELS]),
    ("flight", [drawn(rows) for rows in FLIGHTS]),
    ("figure", [drawn(rows) for rows in FIGURES]),
    ("torch", [drawn(rows) for rows in TORCHES]),
    ("boulder", [drawn(rows) for rows in BOULDERS]),
    ("ship", [drawn(rows) for rows in SHIPS]),
    ("serpent", [drawn(rows) for rows in SERPENTS]),
    ("wave", [drawn(rows) for rows in WAVES]),
    ("flower", [drawn(rows) for rows in FLOWERS]),
    ("mine", [drawn(rows) for rows in MINES]),
    ("dome", [dome()]),
    ("keep", [keep()]),
    ("ashen", [ashen()]),
    ("sign", [sign(what) for what in SIGNS]),
    ("pin", [drawn(PIN)]),
    ("mark", [drawn(rows) for rows in MARKS]),
    ("compass", [compass(30)]),
    ("camp", [dyed(CAMP, cloth) for cloth in CLOTHS]),
    ("standard", [standard(cloth, device) for cloth in CLOTHS for device in DEVICES] + [standard("red", "letter")]),
    ("flag", [flag(cloth) for cloth in CLOTHS]),
    ("arms", [arms(device) for device in DEVICES]),
    ("scroll", [scroll(part) for part in ("left", "middle", "right")]),
    # The set pieces, as large as the cells they block on a page of 16 px a cell.
    ("hulk", [hulk()]),
    ("font", [font()]),
    ("ore", [ore()]),
    ("table", [table()]),
]


def sheet() -> Image.Image:
    tall = sum(arts[0].height + 1 for _, arts in ROWS)
    out = Image.new("RGBA", (WIDE, tall), (0, 0, 0, 0))
    y = 0
    for name, arts in ROWS:
        for i, art in enumerate(arts):
            assert art.size == arts[0].size, "%s %d is %s, not %s" % (name, i, art.size, arts[0].size)
            out.paste(art, (i * (art.width + 1), y))
        print('\t"%s": [%d, %d, %d, %d],' % (name, y, arts[0].width, arts[0].height, len(arts)))
        y += arts[0].height + 1
    return out


if __name__ == "__main__":
    made = sheet()
    if "--preview" in sys.argv:
        page = Image.new("RGBA", made.size, (222, 202, 156, 255))
        page.alpha_composite(made)
        page.resize((made.width * 5, made.height * 5), Image.NEAREST).save(sys.argv[sys.argv.index("--preview") + 1])
    else:
        made.save(OUT)

"""The postcards one sends of a place (scripts/postcard.gd): five frames, the stamp, the postmark's ring, the viewfinder's
corners, the cork board and the two cuts of the lettering, into assets/ui/postcard/ with postcard.json, that says where each letter lies.
A card is 450 by 300 of its own pixels, four of the saved picture's each; the picture stands in WINDOW. `greetings` is the
title's own painting in two inks, behind the great letters.

Run from godot/: python3 -B tools/postcard/draw.py (needs Pillow and numpy)."""
import importlib.util, json, math, os, random, sys
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); GODOT = f'{HERE}/../..'
sys.path[:0] = [HERE]
sys.dont_write_bytecode = True
import letters
sys.path += [f'{HERE}/../hand', f'{HERE}/..']
import splash
_spec = importlib.util.spec_from_file_location('paintbox', f'{HERE}/../hand/kit.py')    # by its path: the portraits' kit has its name
_kit = importlib.util.module_from_spec(_spec); _spec.loader.exec_module(_kit)
PAINTBOX = _kit.PAINTBOX
OUT = f'{GODOT}/assets/ui/postcard/'
W, H = 450, 300
WINDOW = (15, 15, 420, 258)                                  # near, 280 by 172 of the world's pixels, six of the file's each; far, 420 by 258, four


def hx(c, a=255): return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) + (a,)
def ramp(name): return [hx(c) for c in PAINTBOX[name]]


PAPER = [hx(c) for c in 'fffaea fbf1d6 f3e4bd e4cd9a cbad74 a8854e'.split()]
RED, AMBER, BLUE = ramp('red'), ramp('amber'), [hx(c) for c in '101633 172046 1f2c5c 2c3d78 44599a 8ea2d0'.split()]


def rect(im, x, y, w, h, c): ImageDraw.Draw(im).rectangle([x, y, x + w - 1, y + h - 1], fill=c)
def ring(im, x, y, w, h, c): ImageDraw.Draw(im).rectangle([x, y, x + w - 1, y + h - 1], outline=c)
def window(im): im.paste((0, 0, 0, 0), (WINDOW[0], WINDOW[1], WINDOW[0] + WINDOW[2], WINDOW[1] + WINDOW[3]))
def around(k): return WINDOW[0] - k, WINDOW[1] - k, WINDOW[2] + 2 * k, WINDOW[3] + 2 * k


def blot(seed, scale):
    """Soft noise over the card, 0 to 1: only ever cut into two flat tones."""
    rnd = random.Random(seed); small = Image.new('L', (W // scale + 2, H // scale + 2)); small.putdata([rnd.randrange(256) for _ in range(small.width * small.height)])
    return small.resize(((W // scale + 2) * scale, (H // scale + 2) * scale), Image.BICUBIC).crop((0, 0, W, H))


def card(tones, seed):
    """The board: its light edge above and to the left, its thickness below and to the right, a tone where hands have held it."""
    im = Image.new('RGBA', (W, H), tones[1]); a, b = blot(seed, 26).load(), blot(seed + 1, 7).load(); px = im.load()
    for y in range(H):
        for x in range(W):
            edge = min(x, y, W - 1 - x, H - 1 - y); corner = min(math.hypot(x - cx, y - cy) for cx in (0, W - 1) for cy in (0, H - 1))
            if a[x, y] + b[x, y] // 6 > 208 + edge * 9 or corner < 7 + b[x, y] / 26: px[x, y] = tones[2]
            if corner < 3 + b[x, y] / 40: px[x, y] = tones[3]
    rect(im, 0, 0, W, 1, tones[0]); rect(im, 0, 0, 1, H, tones[0]); rect(im, 0, H - 1, W, 1, tones[4]); rect(im, W - 1, 1, 1, H - 1, tones[3])
    return im


def creases(im, tones):
    """Worn corners: a corner bent back once and pressed flat again, a nick, the paper's white core where the print has gone."""
    d = ImageDraw.Draw(im)
    for (x0, y0), (x1, y1) in (((0, 13), (11, 0)), ((W - 1, H - 20), (W - 18, H - 1)), ((W - 8, 0), (W - 1, 6))):
        d.line([x0, y0, x1, y1], fill=tones[4]); d.line([x0 + (1 if x0 < 9 else -1), y0, x1, y1 + (1 if y1 == 0 else -1)], fill=tones[0])
    for x, y, w in ((0, H - 5, 3), (0, H - 4, 5), (0, H - 3, 4), (0, H - 2, 7), (0, H - 1, 9), (W - 6, H - 3, 6), (W - 9, H - 2, 9), (W - 12, H - 1, 12), (0, 0, 6), (0, 1, 3), (0, 2, 2), (W - 5, 0, 5), (W - 3, 1, 3), (W - 2, 2, 2)):
        rect(im, x, y, w, 1, tones[3] if (x + y) % 2 else tones[4])


def plain():
    im = card(PAPER, 5); creases(im, PAPER)
    ring(im, *around(3), PAPER[4]); ring(im, *around(1), PAPER[5]); rect(im, WINDOW[0] - 1, WINDOW[1] + WINDOW[3], WINDOW[2] + 2, 1, PAPER[0])
    window(im); return im


STAR = ['....#....', '....#....', '...###...', '#########', '.#######.', '..#####..', '..#####..', '.###.###.', '.#.....#.']
SMALL = ['..#..', '#####', '.###.', '.#.#.']


def stamp_map(im, rows, x, y, c):
    for j, row in enumerate(rows):
        for i, k in enumerate(row):
            if k != '.': im.putpixel((x + i, y + j), c[k] if isinstance(c, dict) else c)


def night():
    im = Image.new('RGBA', (W, H), BLUE[1]); px = im.load(); a = blot(11, 40).load()
    for y in range(H):
        for x in range(W):
            if a[x, y] > 150 - y / 9: px[x, y] = BLUE[2]             # the sky, a shade lighter toward the ground
            if a[x, y] < 74 - y / 6: px[x, y] = BLUE[0]
    ring(im, 0, 0, W, H, BLUE[0]); ring(im, 3, 3, W - 6, H - 6, AMBER[2]); ring(im, *around(3), AMBER[2]); ring(im, *around(1), AMBER[3]); ring(im, *around(2), BLUE[0])
    rnd = random.Random(29); taken = []
    def free(x, y, r): return all(math.hypot(x - a, y - b) > r + c for a, b, c in taken)
    big = [(6, 7), (437, 60), (5, 148), (437, 199), (3, 244), (438, 122), (326, 4), (207, 4), (438, 268)]
    for i, (x, y) in enumerate(big):
        rows = STAR if i == 4 else SMALL; stamp_map(im, rows, x, y, AMBER[4] if i % 3 else AMBER[5]); taken.append((x + 3, y + 3, 9))
    for _ in range(900):
        x, y = rnd.randrange(5, W - 5), rnd.randrange(5, H - 5)
        if WINDOW[0] - 5 < x < WINDOW[0] + WINDOW[2] + 4 and WINDOW[1] - 5 < y or not free(x, y, 6): continue   # nor where a line is written
        taken.append((x, y, 2)); im.putpixel((x, y), rnd.choice([PAPER[1], BLUE[5], BLUE[5], BLUE[4], AMBER[4]]))
    window(im); return im


CROWN = """
.......k.......
......kYk......
.k...kYFYk...k.
kYk..kYYYk..kYk
kFYk.kYYYk.kFYk
kYYYkYYYYYkYYyk
.kYYYYYYYYYYyk.
.kYYYYYYYYYYyk.
.kyyyyyyyyyyyk.
.kRFyyRFyyRFyk.
.kyyyyyyyyyyyk.
..kkkkkkkkkkk..
""".split()


def crown():
    im = Image.new('RGBA', (W, H), RED[1]); px = im.load(); a = blot(3, 34).load()
    deep = hx('7c1d40')
    for y in range(H):
        for x in range(W):
            if a[x, y] > 158: px[x, y] = hx('a93049')                    # the cloth's nap, brushed two ways
            if a[x, y] < 80: px[x, y] = deep
    ring(im, 0, 0, W, H, RED[0]); rect(im, 1, 1, W - 2, 1, RED[2])
    for k, c in ((3, AMBER[1]), (4, AMBER[4]), (5, AMBER[2])): ring(im, k, k, W - 2 * k, H - 2 * k, c)
    for k, c in ((4, RED[0]), (3, AMBER[2]), (2, AMBER[4]), (1, AMBER[1])): ring(im, *around(k), c)
    boss = ['..kkk..', '.kFYYk.', 'kFYYYyk', 'kYYRYyk', 'kYYYyyk', '.kyyyk.', '..kkk..']; tones = {'k': RED[0], 'F': AMBER[5], 'Y': AMBER[4], 'y': AMBER[3], 'R': RED[2]}
    for x, y in ((2, 2), (W - 9, 2), (2, H - 9), (W - 9, H - 9)): stamp_map(im, boss, x, y, tones)
    window(im); stamp_map(im, CROWN, W // 2 - 7, 3, tones); return im


def sepia():
    tones = [hx(c) for c in 'f6ecd0 ead9b2 dfc99b cdb27f b0905f 8d6d45'.split()]
    im = card(tones, 21); px = im.load(); a = blot(8, 12).load()
    for y in range(H):
        for x in range(W):
            edge = min(x, y, W - 1 - x, H - 1 - y)
            if a[x, y] > 206 and edge < 13: px[x, y] = tones[3]          # foxed
    for i in range(0, W, 6):                                            # the deckled edge of an old print
        for y, c in ((0, tones[4]), (H - 1, tones[4])): rect(im, i, y, 2, 1, c)
    for j in range(0, H, 6):
        for x in (0, W - 1): rect(im, x, j, 1, 2, tones[4])
    ring(im, *around(2), tones[4]); ring(im, *around(1), tones[5]); window(im)
    dark = [hx(c) for c in '5a4030 6f5240 463022'.split()]; d = ImageDraw.Draw(im); x0, y0, x1, y1 = WINDOW[0] - 5, WINDOW[1] - 5, WINDOW[0] + WINDOW[2] + 4, WINDOW[1] + WINDOW[3] + 4
    for x, y, sx, sy in ((x0, y0, 1, 1), (x1, y0, -1, 1), (x0, y1, 1, -1), (x1, y1, -1, -1)):   # the corners it is held by
        d.polygon([(x, y), (x + 23 * sx, y), (x, y + 23 * sy)], fill=dark[0]); d.line([x + 23 * sx, y, x, y + 23 * sy], fill=dark[2]); d.line([x + 21 * sx, y + sy, x + sx, y + 21 * sy], fill=dark[1])
    return im


INKS = [hx(c) for c in '16323c 1f4a52 2f6a68 5a9084 9dbb9c d6d9b0 f4ecc8'.split()]


def painting(x, y, w, h):
    """The title's painting (tools/splash.py lays its layers), without the game's name."""
    return splash.painting()[0].crop((x, y, x + w, y + h))


def greetings():
    im = card(PAPER, 17); creases(im, PAPER); ring(im, *around(3), PAPER[4]); ring(im, *around(1), INKS[0])
    x0, y0, w, h = WINDOW; art = painting(70, 40, w, h)
    for y in range(h):
        for x in range(w):
            r, g, b = art.getpixel((x, y)); im.putpixel((x0 + x, y0 + y), INKS[max(0, min(6, int((.32 * r + .56 * g + .12 * b - 44) / 27)))])
    return im


def perforated(w, h, paper, shade):
    im = Image.new('RGBA', (w, h)); rect(im, 0, 0, w, h, paper); rect(im, 0, h - 2, w, 1, shade); rect(im, w - 2, 0, 1, h, shade)
    for x in range(1, w, 4):
        for y in (0, h - 1): rect(im, x, y, 2, 1, (0, 0, 0, 0))
    for y in range(1, h, 4):
        for x in (0, w - 1): rect(im, x, y, 1, 2, (0, 0, 0, 0))
    return im


DEVICES = {
    'crown': """
........YY........
.......YFYY.......
.......YYYy.......
YY.....YYYy.....YY
FYY...YYYYyy...YYy
YYYY..YYYYyy..YYYy
YYYYYYYYYYYYYYYYYy
.YYYYYYYYYYYYYYYy.
.YYYYYYYYYYYYYYYy.
.YYYYYYYYYYYYYYyy.
..yyyyyyyyyyyyyy..
..................
..YYYYYYYYYYYYYy..
..yyyyyyyyyyyyyy..
""",
    'flame': """
.......Y........
.......YY.......
......YYY.......
......YYYY......
.....YYYYY..Y...
..Y.YYYYYYY.YY..
..YYYYYFYYYYYY..
.YYYYYFFYYYYYYY.
.YYYYFFFFYYYYYy.
YYYYYFFFFFYYYYyy
YYYYFFFFFFYYYYyy
YYYYFFFFFFFYYyyy
.YYYYFFFFFYYYyy.
.YYYYYFFFYYYyyy.
..yYYYYYYYYyyy..
....yyyyyyyy....
""",
    'tower': """
YYY..YYYY..YYy
YYY..YYYY..YYy
YYYYYYYYYYYYYy
.YYYYYYYYYYYy.
..yyyyyyyyyy..
..YYYYYYYYYy..
..YYYYYYYYYy..
..YYY.YYYYYy..
..YYY.YYYYYy..
..YYYYYYYYYy..
..YYYYYYYYYy..
..YYYYYYYYYy..
..YYYY..YYYy..
..YYY....YYy..
.YYYY....YYyy.
.yyyy....yyyy.
""",
    'feather': """
...........YYY..
.........YYYYYy.
........YYYYYFy.
.......YYYYYFYy.
......YYYYYFYy..
.....YYYYYFYYy..
.....YYYYFYYy...
....YYYYFYYy....
....YYYFYYYy....
...YYYFYYYy.....
...YYFYYYy......
...YFYYyy.......
...FYyy.........
..F.............
.F..............
F...............
"""}
CLOTHS = {'red': RED, 'blue': ramp('blue'), 'green': ramp('leaf'), 'plum': [hx(c) for c in '35204a 5a2f68 86508e b886b4 e2c4d8'.split()]}


def stamps():
    """The village's stamp, a corner of the title's painting; then the country's, a row a cloth, a column a device."""
    w, h = 46, 56; sheet = Image.new('RGBA', (w * 5, h * 4)); inner = (4, 4, w - 8, h - 8)
    one = perforated(w, h, PAPER[0], PAPER[2]); one.paste(painting(268, 146, inner[2], inner[3]), inner[:2]); ring(one, 3, 3, w - 6, h - 6, hx('8d5a34')); sheet.paste(one, (0, 0))
    for j, cloth in enumerate(CLOTHS.values()):
        for i, rows in enumerate(DEVICES.values()):
            one = perforated(w, h, PAPER[0], PAPER[2]); mid = cloth[2] if cloth is not CLOTHS['blue'] else cloth[1]; dark = cloth[1] if cloth is not CLOTHS['blue'] else cloth[0]; light = cloth[3] if cloth is not CLOTHS['blue'] else cloth[2]
            rect(one, *inner, mid)
            for x in range(inner[0], inner[0] + inner[2]):               # the cloth hangs in folds
                fold = math.sin((x - 4) / 5.2)
                for y in range(inner[1], inner[1] + inner[3]):
                    k = fold + math.sin(y / 17 + x / 9) * .35
                    if k > .82: one.putpixel((x, y), light if x < 26 else mid)
                    if k < -.72: one.putpixel((x, y), dark)
            ring(one, 3, 3, w - 6, h - 6, dark); rows = rows.split(); tall, wide = len(rows), len(rows[0]); x, y = (w - wide) // 2, (h - tall) // 2
            solid = {(x + a, y + b) for b, row in enumerate(rows) for a, k in enumerate(row) if k != '.'}
            for a, b in {(a + dx, b + dy) for a, b in solid for dx in (-1, 0, 1) for dy in (-1, 0, 1)}: one.putpixel((a, b), dark)
            stamp_map(one, rows, x, y, {'F': AMBER[5], 'Y': AMBER[4], 'y': AMBER[3]}); sheet.paste(one, (w * (i + 1), h * j))
    return sheet


def postmark():
    """The day's ring and its waves, struck a little dry; the words in it are the game's. White, so that it takes any ink."""
    im = Image.new('RGBA', (96, 48)); rnd = random.Random(4); cx, cy = 71.5, 23.5
    wear = blot(33, 9).load()
    def dab(x, y, k=60):
        if 0 <= x < 96 and 0 <= y < 48 and wear[x * 3 + 40, y * 3 + 30] > k: im.putpixel((x, y), (255, 255, 255, 235))
    for y in range(48):
        for x in range(96):
            r = math.hypot(x - cx, y - cy)
            if 21.4 <= r < 23.2 or 16.6 <= r < 17.6: dab(x, y)
    for i in range(14):                                                 # small dashes between the two rings, for a date's words nobody can read
        t = math.tau * i / 14 + .2
        for k in range(-2, 3): dab(round(cx + 19.4 * math.cos(t + k * .05)), round(cy + 19.4 * math.sin(t + k * .05)))
    for j in range(5):
        for x in range(0, 47):
            y = 9 + j * 7 + 2 * math.sin(x / 4.2 + .6); dab(x, round(y), 74); dab(x, round(y) + (1 if math.sin(x / 4.2 + .6) > 0 else 0), 90)
    return im


def struck():
    """The mark over the disc its words are read on, both white."""
    mark = postmark(); im = Image.new('RGBA', (96, 96)); im.paste(mark, (0, 0))
    for y in range(48):
        for x in range(96):
            if math.hypot(x - 71.5, y - 23.5) < 17.2: im.putpixel((x, 48 + y), (255, 255, 255, 255))
    return im


def board():
    """The cork the cards kept are pinned on, in its walnut frame, three of the canvas's pixels each."""
    w, h, rail = 372, 196, 7; rnd = random.Random(12); cork = [hx(c) for c in 'a87440 bb8850 c89760 d6a970'.split()]; wood = [hx(c) for c in '241410 3e2418 5a3622 754a2e'.split()]
    im = Image.new('RGBA', (w, h), cork[2])
    for _ in range(620):                                                # its grain: small flat chips, never two of a tone side by side
        x, y, k = rnd.randrange(rail, w - rail), rnd.randrange(rail, h - rail), rnd.choice([0, 1, 1, 3, 3]); a = rnd.choice([1, 2, 2, 3])
        rect(im, x, y, a, 1, cork[k])
        if a > 1 and k != 0: rect(im, x + rnd.choice([0, 1]), y + 1, a - 1, 1, cork[k])
    rect(im, rail, rail, w - 2 * rail, 3, cork[0]); rect(im, rail, rail, 3, h - 2 * rail, cork[0]); rect(im, rail, rail + 3, w - 2 * rail, 1, cork[1]); rect(im, rail + 3, rail, 1, h - 2 * rail, cork[1])   # the frame's shadow on it
    for k, c in enumerate((wood[0], wood[3], wood[2], wood[2], wood[1], wood[1], wood[0])): ring(im, k, k, w - 2 * k, h - 2 * k, c)
    for k in range(1, rail - 1): rect(im, k, h - k - 1, w - 2 * k, 1, wood[1] if k < 4 else wood[2]); rect(im, w - k - 1, k, 1, h - 2 * k, wood[1] if k < 4 else wood[2])
    for x, y in ((2, 2), (w - 5, 2), (2, h - 5), (w - 5, h - 5)): rect(im, x, y, 3, 3, AMBER[1]); rect(im, x, y, 2, 2, AMBER[3]); rect(im, x, y, 1, 1, AMBER[5])
    return im


def pin():
    """A brass drawing pin, its shadow down and to the right."""
    im = Image.new('RGBA', (9, 9)); stamp_map(im, ['.kkk.....', 'kFYYk....', 'kYYyk....', 'kYyyk....', '.kkks....', '...sss...', '....ss...', '.........', '.........'], 0, 0, {'k': hx('3b2412'), 'F': AMBER[5], 'Y': AMBER[4], 'y': AMBER[3], 's': (28, 18, 10, 110)}); return im


def pack(cuts, across=2):
    """`cuts`: {name: [(letter, [pictures], wide, the top of a capital in them)]} on one sheet, each letter's pictures side by side, and where they lie."""
    boxes = {}; x = y = tall = 0; placed = []; WIDE = 1600
    for name, got in cuts.items():
        for c, pics, wide, top, high in got:
            box = [min(b[0] for b in (p.getbbox() for p in pics)), min(p.getbbox()[1] for p in pics), max(p.getbbox()[2] for p in pics), max(p.getbbox()[3] for p in pics)]; w, h = box[2] - box[0], box[3] - box[1]
            if x + (w + 1) * across > WIDE: x, y, tall = 0, y + tall + 1, 0
            placed.append((pics, box, x, y)); boxes.setdefault(name, {'tall': high, 'letters': {}})['letters'][c] = [x, y, w, h, box[0] - letters.MARGIN, box[1] - top, round(wide, 1)]
            x += (w + 1) * across; tall = max(tall, h)
    sheet = Image.new('RGBA', (WIDE, y + tall))
    for pics, box, x, y in placed:
        for i, p in enumerate(pics): sheet.paste(p.crop(box), (x + i * (box[2] - box[0] + 1), y))
    return sheet, boxes


def lettering():
    gilt = {}
    for size, k in (('big', 1.0), ('small', .74)):
        for part, grow in letters.GILT.items():
            gilt[f'{size}_{part}'] = [(c, [u, o], w, letters.MARGIN + 10 * k * grow, round(letters.TALL * k * grow)) for c in letters.CHARS for u, o, w in [letters.gilt(c, k * grow)]]
    great = {}
    for tall in letters.GREAT:
        got = []
        for c in letters.CHARS:
            m, w = letters.great(c, tall); solid = {(x, y) for y in range(m.height) for x in range(m.width) if m.getpixel((x, y))}; deep = max(3, round(tall / 17))
            under = Image.new('RGBA', m.size)
            rim = {(x + a, y + b) for x, y in solid for a in range(-2, 3) for b in range(-2, 3) if abs(a) + abs(b) < 4}
            block = {(x + j, y + j) for x, y in rim for j in range(deep + 1)}; edge = {(x + a, y + b) for x, y in block for a, b in ((1, 0), (0, 1), (-1, 0), (0, -1))}
            for group, tone in ((edge, hx('3a1624')), (block, hx('9c3327')), (rim, PAPER[0])):
                for p in group:
                    if 0 <= p[0] < m.width and 0 <= p[1] < m.height: under.putpixel(p, tone)
            over = Image.new('RGBA', m.size); over.paste((255, 255, 255, 255), (0, 0), m); got.append((c, [under, over], w, letters.MARGIN + 10 * tall / letters.TALL, tall))
        great[str(tall)] = got
    return gilt, great


def finder():
    """A corner of the viewfinder, the upper left one: a thin brass angle."""
    im = Image.new('RGBA', (16, 16)); rect(im, 0, 0, 16, 4, hx('3b2412')); rect(im, 0, 0, 4, 16, hx('3b2412')); rect(im, 1, 1, 14, 2, hx('d9a441')); rect(im, 1, 1, 2, 14, hx('d9a441')); rect(im, 1, 1, 14, 1, hx('f6dc8a')); rect(im, 1, 1, 1, 14, hx('f6dc8a'))
    return im


def small(im, tones=255): return im if im.mode != 'RGBA' else im.quantize(tones, method=Image.Quantize.FASTOCTREE, dither=Image.Dither.NONE) if len(im.getcolors(1 << 20) or []) <= tones else im


def main():
    os.makedirs(OUT, exist_ok=True)
    for name, draw in {'plain': plain, 'night': night, 'crown': crown, 'sepia': sepia, 'greetings': greetings, 'stamps': stamps, 'postmark': struck, 'finder': finder, 'board': board, 'pin': pin, 'painting': lambda: painting(70, 40, *WINDOW[2:])}.items(): draw().save(f'{OUT}{name}.png', optimize=True)
    gilt, great = lettering(); doc = {'window': list(WINDOW)}
    for name, cuts in (('gilt', gilt), ('great', great)):
        sheet, boxes = pack(cuts); sheet.save(f'{OUT}{name}.png', optimize=True); doc[name] = boxes
    with open(f'{OUT}postcard.json', 'w') as out: out.write(json.dumps(doc, ensure_ascii=False, separators=(',', ':')) + '\n')


if __name__ == '__main__':
    main()

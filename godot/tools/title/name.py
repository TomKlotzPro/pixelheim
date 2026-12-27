"""PIXELHEIM, drawn: our own capitals, cut on a slant like gilded wood, the tall P and M holding the word between them.
`python3 godot/tools/title/name.py [OUT.png]` writes assets/title/name.png, four pictures one under the other, each EDGE round the word: the block the letters stand out of, their gold face, the face white hot, and the fire's glow round it (TitleScreen.lettering). Needs Pillow."""
import math, os, sys
from PIL import Image, ImageDraw, ImageFilter
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.append(f'{HERE}/../portraits')
from kit import curve
W, H, S = 240, 48, 8        # the picture, in the painting's pixels, and how finely a shape is cut
TOP, FOOT, TALL = 13, 41, 3 # the small capitals' head and foot, and the head of P and M
GOLD = 'fffbe0 ffeaa4 fcd063 eeb044 cf8730 a8622a'.split()  # a facet by how it faces the light
SIDE = '84451f 5a2915 341428'.split()                       # the block's side, going down, and its rim
HOT, EMBER = 'fff4d8 ff8a2a'.split(), 'ff6b1a'               # as the forge leaves it: the face, its rim, the glow round it
EDGE = 7


def ink(c): return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) + (255,)


def flare(x, top, foot, w, f=2.6, cup=5):
    """A stem that widens to its head and its foot, as a flat brush leaves it."""
    m = (top + foot) / 2
    return curve([(x - f, top, 1), (x + w + f, top, 1), (x + w + .3, top + cup), (x + w - .2, m), (x + w + .3, foot - cup), (x + w + f, foot, 1), (x - f, foot, 1), (x - .3, foot - cup), (x + .2, m), (x - .3, top + cup)])


def arm(x, y, long, thick, up=0., down=0.):
    """A bar from a stem, its free end spread and cut on the slant."""
    lean = 1.2 if up > down else -1.2 if down > up else 0
    return curve([(x, y, 1), (x + long * .7, y + .2), (x + long + lean * .4, y - up, 1), (x + long, y + thick / 2), (x + long - lean * .4, y + thick + down, 1), (x + long * .7, y + thick - .2), (x, y + thick, 1)])


def slant(x0, y0, x1, y1, w, f=2.2):
    """A stroke down from one to the other, `w` across, its ends level and spread."""
    c = 4.5 / (y1 - y0); m = ((x0 + x1) / 2, (y0 + y1) / 2); p, q = (x0 + (x1 - x0) * c, y0 + 4.5), (x1 - (x1 - x0) * c, y1 - 4.5)
    return curve([(x0 - w / 2 - f, y0, 1), (x0 + w / 2 + f, y0, 1), (p[0] + w / 2, p[1]), (m[0] + w / 2, m[1]), (q[0] + w / 2, q[1]), (x1 + w / 2 + f, y1, 1), (x1 - w / 2 - f, y1, 1), (q[0] - w / 2, q[1]), (m[0] - w / 2, m[1]), (p[0] - w / 2, p[1])])


def strokes():
    """The word's strokes, those laid later over those before; each its shapes, laid (True) or cut out (False)."""
    T, F, L = TOP, FOOT, TALL; mid = (T + F) / 2
    x = 7
    yield [(True, flare(x, L, F, 7, 3)), (True, curve([(x + 2, L, 1), (x + 12, L), (x + 21.5, L + 4), (x + 24.2, L + 11.2), (x + 21, L + 18.8), (x + 12, L + 22.4), (x + 2, L + 22.6, 1)])),
           (False, curve([(x + 7, L + 3.6, 1), (x + 11.5, L + 3.8), (x + 16, L + 6.4), (x + 17.2, L + 11.2), (x + 15.6, L + 16), (x + 11.5, L + 18.6), (x + 7, L + 18.8, 1)]))]
    yield [(True, flare(38.4, T, F, 6))]
    yield [(True, slant(70.4, T, 54.4, F, 3.8))]
    yield [(True, slant(54.8, T, 71.6, F, 7))]
    def e(x): return [(True, flare(x, T, F, 6)), (True, arm(x + 4, T, 13, 3.8, 0, 3.4)), (True, arm(x + 4, mid - 1.9, 9.5, 3.6, 2, 2)), (True, arm(x + 4, F - 3.8, 14.5, 3.8, 4, 0))]
    yield e(83)
    yield [(True, flare(108.6, T, F, 6)), (True, arm(112.6, F - 3.8, 14, 3.8, 5, 0))]
    yield [(True, flare(132.4, T, F, 6)), (True, flare(147.4, T, F, 6)), (True, [(136, mid - 2), (150, mid - 2), (150, mid + 2), (136, mid + 2)])]
    yield e(162.6)
    yield [(True, flare(188.2, T, F, 6))]
    x = 202.6
    yield [(True, flare(x, L, F, 4, 2.4)), (True, flare(x + 18.4, L, F, 7, 3))]
    yield [(True, curve([(x + 17, L, 1), (x + 23, L, 1), (x + 20.4, L + 6), (x + 12.8, L + 27, 1), (x + 9.4, L + 24, 1)]))]
    yield [(True, curve([(x - 2.4, L, 1), (x + 5.6, L, 1), (x + 9, L + 7), (x + 13.6, L + 25.5, 1), (x + 10, L + 28, 1), (x + 3, L + 9), (x + .4, L + 4)]))]


def facets(shapes):
    """A stroke's pixels, each with how squarely it faces the light: up from the nearest edge to a ridge along its middle."""
    im = Image.new('L', (W * S, H * S)); d = ImageDraw.Draw(im)
    for laid, pts in shapes: d.polygon([(x * S, y * S) for x, y in pts], fill=255 if laid else 0)
    small = im.resize((W, H), Image.BOX); on = {(x, y) for y in range(H) for x in range(W) if small.getpixel((x, y)) > 127}
    up = im.filter(ImageFilter.GaussianBlur(S * 1.25))
    out = {}
    for x, y in on:
        c, r, k = x * S + S // 2, y * S + S // 2, S
        gx, gy = up.getpixel((c + k, r)) - up.getpixel((c - k, r)), up.getpixel((c, r + k)) - up.getpixel((c, r - k))
        out[x, y] = (gx * .6 + gy * .8) / (math.hypot(gx, gy) or 1)
    return out


def name():
    face = {}
    for shapes in strokes():
        lit = facets(shapes)
        for (x, y), l in lit.items():
            rim = l > .5 and not {(x - 1, y), (x, y - 1)} <= set(lit)
            low = l < .5 and y > (TOP + FOOT) / 2 + 2       # the ground's shade in the gold
            face[x, y] = 0 if rim else max(1, min(5, round(2.4 - l * 1.8 + .8 * low)))
    for p, t in list(face.items()):                          # no speck on a ridge
        round_it = [face[q] for q in ((p[0] + 1, p[1]), (p[0] - 1, p[1]), (p[0], p[1] + 1), (p[0], p[1] - 1)) if q in face]
        if len(round_it) == 4 and t not in round_it: face[p] = sorted(round_it)[1]
    deep = {(x, y + k): k for k in (3, 2, 1) for x, y in face}
    rim = {(x + dx, y + dy) for x, y in list(deep) + list(face) for dx in (-1, 0, 1) for dy in (-1, 0, 1)}
    x0, y0 = min(x for x, _ in rim) - EDGE, min(y for _, y in rim) - EDGE; w, h = max(x for x, _ in rim) + EDGE + 1 - x0, max(y for _, y in rim) + EDGE + 1 - y0
    sheet = Image.new('RGBA', (w, h * 4))
    def put(row, p, c): sheet.putpixel((p[0] - x0, p[1] - y0 + row * h), c)
    for p in rim: put(0, p, ink(SIDE[2]))
    for p, k in deep.items(): put(0, p, ink(SIDE[k > 1]))
    for p, t in face.items():
        put(1, p, ink(GOLD[t]))
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            if (p[0] + dx, p[1] + dy) not in face: put(2, (p[0] + dx, p[1] + dy), ink(HOT[1]))
    for p in face: put(2, p, ink(HOT[0]))
    for x in range(x0, x0 + w):
        for y in range(y0, y0 + h):
            far = min(((x - a) ** 2 + (y - b) ** 2 for a in range(x - EDGE, x + EDGE + 1) for b in range(y - EDGE, y + EDGE + 1) if (a, b) in face), default=99) ** .5
            if far <= EDGE: put(3, (x, y), ink(EMBER)[:3] + ((150, 110, 74, 44, 22)[min(4, int(far / 1.5))],))
    return sheet


if __name__ == '__main__':
    name().save(sys.argv[1] if len(sys.argv) > 1 else f'{HERE}/../../assets/title/name.png', optimize=True)

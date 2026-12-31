"""The postcard's lettering: the whole alphabet in the title's hand (tools/title/name.py cut PIXELHEIM alone), in two cuts.
`gilt`: the title's gold standing out of its block, small capitals after a taller first, for a place's name laid over the picture.
`great`: broad letters a picture shows through, for the card that says « Greetings from » in them, in the heights of GREAT.
postcard/draw.py packs them. A letter is drawn in a box 28 tall, its foot at 28, by the width of its thick strokes (a) and its thin ones (b). Needs Pillow."""
import math, os, sys
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [f'{HERE}/../title', f'{HERE}/../portraits']
sys.dont_write_bytecode = True
import name as title
from name import flare, arm, ink, GOLD, SIDE
from kit import curve
TALL = 28
GILT = {'first': 1.34, 'small': 1.0}                         # a word's first letter and the rest, times TALL
GREAT = (124, 104, 88, 78, 68, 58, 48, 40)                       # how tall the great letters come
MARGIN = 14                                                  # round a letter as it is cut


def oval(cx, cy, rx, ry, n=48): return [(cx + rx * math.cos(math.tau * i / n), cy + ry * math.sin(math.tau * i / n)) for i in range(n)]


def brush(path, wide):
    """A stroke along `path`, `wide` across at each of its points."""
    mid = curve(path, False, 10); n = len(mid); out = ([], [])
    for i, (x, y) in enumerate(mid):
        p, q = mid[max(0, i - 1)], mid[min(n - 1, i + 1)]; l = math.hypot(q[0] - p[0], q[1] - p[1]) or 1
        at = i / (n - 1) * (len(wide) - 1); k = min(int(at), len(wide) - 2); w = (wide[k] + (wide[k + 1] - wide[k]) * (at - k)) / 2
        nx, ny = -(q[1] - p[1]) / l * w, (q[0] - p[0]) / l * w
        out[0].append((x + nx, y + ny)); out[1].append((x - nx, y - ny))
    return out[0] + out[1][::-1]


def lean(x0, y0, x1, y1, w, top=2.2, foot=2.2):
    """A slanted stroke, `w` across, level at both ends, spread there by `top` and `foot` (0 where it meets another)."""
    c = 4.5 / (y1 - y0); p, q = (x0 + (x1 - x0) * c, y0 + 4.5), (x1 - (x1 - x0) * c, y1 - 4.5); h = w / 2
    return curve([(x0 - h - top, y0, 1), (x0 + h + top, y0, 1), (p[0] + h, p[1]), (q[0] + h, q[1]), (x1 + h + foot, y1, 1), (x1 - h - foot, y1, 1), (q[0] - h, q[1]), (p[0] - h, p[1])])


def letter(c, a, b):
    """The strokes of `c`, those laid later over those before (its shapes, laid or cut out), and how wide it is."""
    x, F, M = 3, TALL, TALL / 2
    r = x + a                                                # the stem's right side
    stem = [(True, flare(x, 0, F, a))]
    low = F - b
    if c == 'A':
        w = 25 + a - 6; top = w / 2 - .6
        return [[(True, lean(top - .6, 0, 3.4, F, b + .4, .6, 2.4))], [(True, [(7, 17.4), (w - 6, 17.4), (w - 6, 17.4 + b - .4), (6, 17.4 + b - .4)])], [(True, lean(top + 1, 0, w - 3.4 - (a - 6) / 2, F, a + .6, .8, 2.4))]], w
    if c == 'B':
        w = 22 + (a - 6) * 1.2; u, l = w - 3.4, w - .6
        return [stem + [(True, curve([(x + 2, 0, 1), (w * .56, 0), (u - 1, 2.4), (u, 7), (u - 1.6, 11.8), (w * .56, 14.4), (x + 2, 14.4, 1)])), (True, curve([(x + 2, 13, 1), (w * .6, 13), (l - 1.6, 15.6), (l, 20.4), (l - 2, 25.8), (w * .6, F), (x + 2, F, 1)])),
                        (False, curve([(r, b - .4, 1), (w * .54, b - .2), (u - a + .2, 4.6), (u - a + .8, 7), (u - a, 9.6), (w * .54, 14.4 - b + .6), (r, 14.4 - b + .6, 1)])),
                        (False, curve([(r, 13 + b - .6, 1), (w * .56, 13 + b - .4), (l - a - .2, 17.8), (l - a + .5, 20.6), (l - a - .4, 23.4), (w * .56, low + .2), (r, low + .2, 1)]))]], w
    if c in 'CGOQ':
        rx = 13.4 + (a - 6) * .8; cx, w = rx + 1, rx * 2 + 2
        out = [(True, oval(cx, M, rx, M + .5)), (False, oval(cx, M, rx - a, M + .4 - b))]
        if c == 'O': return [out], w
        if c == 'Q': return [out, [(True, curve([(cx - 1, 19.4, 1), (cx + 5, 18.6), (cx + 10, 24), (cx + rx + 3.6, 30.4, 1), (cx + rx, 33, 1), (cx + 7, 30.6), (cx + 3, 25)]))]], w + 2
        out.append((False, [(cx + 1, 9.6), (cx + rx + 4, 6.4), (cx + rx + 4, 21.8 if c == 'C' else 15.6), (cx + 1, 18.4 if c == 'C' else 15.6)]))
        cap = (True, curve([(cx + rx - 5.4, 2.2, 1), (cx + rx - 1, .2, 1), (cx + rx - .4, 9.8, 1), (cx + rx - 3, 7.2)]))
        if c == 'C': return [out + [cap, (True, curve([(cx + rx - 3.4, 20.4), (cx + rx + .4, 18.8, 1), (cx + rx - 2, 25.4, 1), (cx + rx - 6.4, 25)]))]], w - .6
        return [out + [cap], [(True, flare(cx + rx - a - 1.4, 14.6, F, a, 2.2, 3.4))]], w + .6
    if c == 'D':
        w = 27 + (a - 6) * 1.2
        return [stem + [(True, curve([(x + 2, 0, 1), (w * .46, 0), (w - 3.6, 4.4), (w - .6, M), (w - 3.6, F - 4.4), (w * .46, F), (x + 2, F, 1)])), (False, curve([(r, b, 1), (w * .44, b + .2), (w - a - 2.6, 7), (w - a - .8, M), (w - a - 2.6, F - 7), (w * .44, low - .2), (r, low, 1)]))]], w
    if c == 'E': return [stem + [(True, arm(r - 2, 0, 13, b, 0, 3.4)), (True, arm(r - 2, M - b / 2, 9.5, b - .2, 2, 2)), (True, arm(r - 2, low, 14.5, b, 4, 0))]], r + 13.6
    if c == 'F': return [stem + [(True, arm(r - 2, 0, 13.4, b, 0, 3.8)), (True, arm(r - 2, M - b / 2 + .4, 9.8, b - .2, 2, 2))]], r + 11.8
    if c == 'H':
        w = 24 + (a - 6) * 2
        return [stem, [(True, flare(w - 3 - a, 0, F, a))], [(True, [(r - 1, M - b / 2), (w - a - 2, M - b / 2), (w - a - 2, M + b / 2), (r - 1, M + b / 2)])]], w
    if c == 'I': return [stem], a + 6
    if c == 'J': return [[(True, brush([(9 + a / 2, 1), (9 + a / 2, 18), (7.4 + a / 2, 25.4), (1.4, 29.6)], [a, a, a - .6, b - 1])), (True, curve([(6.4, 0, 1), (11.6 + a, 0, 1), (9 + a, 5), (9, 5)]))]], a + 12
    if c == 'K':
        w = 25 + (a - 6) * 1.6
        return [stem, [(True, lean(w - 4.4, 0, r + 1.6, 16.6, b + .2, 2.4, 0))], [(True, curve([(r + 2.4, 13.6, 1), (r + 5.2, 9.6, 1), (w - 4.6, 21.4), (w + 1, F, 1), (w - a - 3.4, F, 1), (w - a - 5, 22.4)]))]], w
    if c == 'L': return [stem + [(True, arm(r - 2, low, 14, b, 5, 0))]], r + 12.6
    if c == 'M':
        w = 32 + (a - 6) * 2.4; v = w / 2 - .4
        return [[(True, flare(3, 0, F, b, 2.2))], [(True, flare(w - 3 - a, 0, F, a, 2.4))], [(True, lean(w - a - 1.6, 0, v + .8, 23.6, b, .4, 0))], [(True, lean(3 + b / 2 + .8, 0, v, 23.6, a - .2, 1.6, 0))]], w
    if c == 'N':
        w = 27 + (a - 6) * 1.4
        return [[(True, flare(3, 0, F, b, 2.2))], [(True, flare(w - 3 - b, 0, F, b, 2.2))], [(True, lean(4.6 + a / 4, 0, w - 4.4 - a / 4, F, a + .4, 1.4, 0))]], w
    if c in 'PR':
        w = 22.6 + (a - 6) * 1.2; u = w - 1
        out = stem + [(True, curve([(x + 2, 0, 1), (w * .56, 0), (u - 1.8, 3), (u, 8.4), (u - 2, 14), (w * .56, 16.8), (x + 2, 17, 1)])), (False, curve([(r, b - .2, 1), (w * .54, b), (u - a - .4, 5.4), (u - a + .5, 8.4), (u - a - .4, 11.4), (w * .54, 17 - b), (r, 17.2 - b, 1)]))]
        if c == 'P': return [out], w
        return [out, [(True, curve([(r + 1, 15.4, 1), (r + 6.6, 14.6, 1), (w - 3.4, 21.6), (w + 2, F, 1), (w - a - 1.8, F, 1), (r + 4.4, 21.4)]))]], w + 1
    if c == 'S':
        w = 20 + (a - 6) * 1.1; e = w - 3.4
        return [[(True, brush([(e, 6.6), (e - 2.6, 2.9), (w * .5, 1.8), (5, 3.6), (a / 2 + .8, 8), (6.4, 12), (w * .52, 14.2), (w - 5, 16.6), (w - a / 2 - .8, 20.6), (w - 5, 24.8), (w * .48, 26.3), (5, 25), (2.6, 20.8)],
                              [b - 1, b, b, a - 1, a, a + .6, a + 1, a + .6, a, a - 1, b, b, b - 1])), (True, curve([(e - 1.6, 1.2, 1), (e + 1.6, 0, 1), (e + 2, 9.4, 1), (e - 1, 6.8)])), (True, curve([(3.8, 21.2), (.8, 18.6, 1), (.8, F + .2, 1), (4, 26.6, 1)]))]], w
    if c == 'T':
        w = 25 + (a - 6); m = w / 2
        return [[(True, flare(m - a / 2, 0, F, a)), (True, arm(m, 0, m - .4, b, 0, 4.4)), (True, [(w - p[0], p[1]) for p in arm(m, 0, m - .4, b, 0, 4.4)])]], w
    if c == 'U':
        w = 26 + (a - 6) * 1.4; l, e = 3 + a / 2, w - 3 - b / 2
        return [[(True, brush([(l, 1), (l, 16), (l + 2, 22.6), (w * .52, 26.4), (e - 1.8, 22.6), (e, 16), (e, 1)], [a, a, a, a - 1.4, b, b, b])), (True, curve([(.4, 0, 1), (5.6 + a, 0, 1), (3 + a, 5), (3, 5)])), (True, curve([(e - b / 2 - 2.6, 0, 1), (e + b / 2 + 2.6, 0, 1), (e + b / 2, 5), (e - b / 2, 5)]))]], w
    if c == 'V':
        w = 25 + (a - 6)
        return [[(True, lean(w - 3.4, 0, w / 2 + .8, F, b, 2.4, .2))], [(True, lean(2.6 + a / 2, 0, w / 2 + .2, F + .4, a + .4, 2.4, 0))]], w
    if c == 'W':
        w = 37 + (a - 6) * 2; q = w / 4
        return [[(True, lean(w - 3.2, 0, 3 * q + .8, F, b, 2.4, .2))], [(True, lean(w / 2 + .6, 2, q + 1.4, F, b, .4, .2))], [(True, lean(2.6 + a / 2, 0, q + 1.2, F + .4, a, 2.4, 0))], [(True, lean(w / 2 + .4, 0, 3 * q + .6, F + .4, a, 1.8, 0))]], w
    if c == 'X':
        w = 23 + (a - 6) * 1.4
        return [[(True, lean(w - 4.2, 0, 4.2, F, b))], [(True, lean(4.4 + (a - 6) / 3, 0, w - 4.6 - (a - 6) / 3, F, a + .8))]], w
    if c == 'Y':
        w = 24 + (a - 6); m = w / 2
        return [[(True, lean(w - 3.4, 0, m + .8, 15.6, b, 2.4, 0))], [(True, curve([(m - a / 2, 13, 1), (m + a / 2, 13, 1), (m + a / 2, 23), (m + a / 2 + 2.6, F, 1), (m - a / 2 - 2.6, F, 1), (m - a / 2, 23)]))], [(True, lean(2.8 + a / 2, 0, m, 16, a, 2.4, 0))]], w
    if c == 'Z':
        w = 23 + (a - 6)
        return [[(True, [(w - p[0], p[1]) for p in arm(1, 0, w - 2.4, b, 0, 3.8)]), (True, arm(1, low, w - 1.8, b, 4.4, 0))], [(True, [(w - 2.4 - a, .4), (w - 2, .4), (a + 2, F - .4), (1.2, F - .4)])]], w
    if c == "'": return [[(True, curve([(1.6, 0, 1), (6.4 + (a - 6) / 2, 0, 1), (5 + (a - 6) / 2, 5), (2.6, 9.4, 1), (3, 5)]))]], 7 + (a - 6) / 2
    if c == '-': return [[(True, curve([(1.6, 13.2, 1), (6, 13.8), (11, 13.2, 1), (10.6, 13.6 + b, 1), (6, 13.2 + b), (1.2, 13.6 + b, 1)]))]], 12.4
    raise KeyError(c)


# What stands over or under a letter, from its middle: laid after it.
HATS = {
    'É': ('E', 'acute'), 'È': ('E', 'grave'), 'Ê': ('E', 'roof'), 'À': ('A', 'grave'), 'Â': ('A', 'roof'), 'Î': ('I', 'roof'), 'Ô': ('O', 'roof'), 'Û': ('U', 'roof'), 'Ç': ('C', 'tail')}


def strokes(c, a, b):
    if c not in HATS: return letter(c, a, b)
    under, hat = HATS[c]; out, w = letter(under, a, b); m = w / 2 + (1.4 if under == 'E' else 0)
    acute = curve([(m - 2.6, -2.6, 1), (m + 1.6, -8.4, 1), (m + 6.4, -8.4, 1), (m + .8, -2.6, 1)])
    out = out + [[(True, {'acute': acute, 'grave': [(2 * m - x, y) for x, y in acute], 'roof': [(m - 7, -2.4), (m - 1.8, -8), (m + 1.8, -8), (m + 7, -2.4), (m + 3, -2.4), (m, -5), (m - 3, -2.4)],
                           'tail': brush([(m, 27), (m - .6, 30), (m + 3, 32), (m - 2, 35)], [3.2, 2.6, 3, 1.6])}[hat])]]
    return out, w


CHARS = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' + ''.join(HATS) + "'-"


def placed(c, a, b, k, narrow=1.0):
    """The strokes of `c`, `k` times their size and `narrow` of that across, a margin round them: and how wide that is."""
    out, w = strokes(c, a, b)
    return [[(laid, [(MARGIN + x * k * narrow, MARGIN + 10 * k + y * k) for x, y in pts]) for laid, pts in shapes] for shapes in out], w * k * narrow


def gilt(c, k):
    """`c` as the title has its own: the block it stands out of, its gold face, and how wide it is."""
    shapes, wide = placed(c, 6 + .6 * (k > 1.1), 3.8, k)
    title.W, title.H = math.ceil(wide) + MARGIN * 2, math.ceil(TALL * k + 20 * k) + MARGIN * 2
    foot = MARGIN + (10 + TALL) * k; face = {}
    for one in shapes:
        lit = title.facets(one)
        for (x, y), l in lit.items():
            rim = l > .5 and not {(x - 1, y), (x, y - 1)} <= set(lit)
            face[x, y] = 0 if rim else max(1, min(5, round(2.4 - l * 1.8 + .8 * (l < .5 and y > foot - TALL * k / 2 + 2))))
    for p, t in list(face.items()):
        round_it = [face[q] for q in ((p[0] + 1, p[1]), (p[0] - 1, p[1]), (p[0], p[1] + 1), (p[0], p[1] - 1)) if q in face]
        if len(round_it) == 4 and t not in round_it: face[p] = sorted(round_it)[1]
    deep = {(x, y + j): j for j in (3, 2, 1) for x, y in face}
    under, over = (Image.new('RGBA', (title.W, title.H)) for _ in range(2))
    for x, y in list(deep) + list(face):
        for dx in (-1, 0, 1):
            for dy in (-1, 0, 1): under.putpixel((x + dx, y + dy), ink(SIDE[2]))
    for p, j in deep.items(): under.putpixel(p, ink(SIDE[j > 1]))
    for p, t in face.items(): over.putpixel(p, ink(GOLD[t]))
    return under, over, wide


def great(c, tall):
    """`c`, `tall`, broad in its strokes and narrow in itself, so that nine of them fill a card: only where it is."""
    S = 8; k = tall / TALL; shapes, wide = placed(c, 12.4, 6.6, k, .6); size = (math.ceil(wide) + MARGIN * 2, math.ceil(TALL * k + 20 * k) + MARGIN * 2)
    out = Image.new('L', size)
    for one in shapes:
        im = Image.new('L', (size[0] * S, size[1] * S)); d = ImageDraw.Draw(im)
        for laid, pts in one: d.polygon([(x * S, y * S) for x, y in pts], fill=255 if laid else 0)
        im = im.resize(size, Image.BOX).point(lambda v: 255 if v > 127 else 0); out.paste(255, (0, 0), im)
    return out, wide


if __name__ == '__main__':                                   # a look at every letter: letters.py OUT.png
    rows = [CHARS[:18], CHARS[18:]]; sheet = Image.new('RGB', (1100, 520), (90, 130, 110))
    for r, row in enumerate(rows):
        x = 0
        for c in row:
            u, o, w = gilt(c, 1.0); sheet.paste(u, (x, r * 60), u); sheet.paste(o, (x, r * 60), o); x += round(w) + 3
    x = 0
    for c in 'QUICKLYJVW': u, o, w = gilt(c, 1.34); sheet.paste(u, (x, 130), u); sheet.paste(o, (x, 130), o); x += round(w) + 3
    for r, row in enumerate(rows):
        x = 0
        for c in row: m, w = great(c, 43); sheet.paste((250, 240, 210), (x, 220 + r * 80), m); x += round(w) + 2
    sheet.save(sys.argv[1])

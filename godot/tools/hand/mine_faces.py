"""A face of rock seen close (features/trade_mine/mine_screen.gd), and all that is done to it.

python -B mine_faces.py [folder]: draws it all again from nothing, in assets/world/: mine_face_<rock>.png for each rock of ROCKS (no
colour: in red and green which facet a pixel is of, in blue what it is made of and how light it is of itself), mine_facets.png (each
facet's middle and the way it looks, two rows a rock), mine_ramps.png (the tones of each matter, a row each). rock.gdshader reads them one through the other, so the
rock answers the lamp as it goes by. The ledges lie where MineScreen has them: LEDGE."""
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[0:0] = [HERE + '/../portraits', HERE + '/../opening']  # before this folder: its kit.py is another
from brushes import *
from PIL import Image

W, H = 427, 240
WORLD = os.path.normpath(HERE + '/../../assets/world')
LEDGE = (124, 40, 42, 32)                                                # the first ledge's middle, and from one to the next
TOP, FLOOR = 15, 198                                                     # under the beam, and where the ground begins
ROCK, GAP, ORE, WET, OAK, GROUND = range(6)
# Eight tones a matter, from what the dark leaves of it to the lamp right on it.
RAMPS = {
    'blackiron': ['17142a 231d36 322a42 453a4e 5f4c56 866656 b88a62 e8bd84', '0d0b18 120f20 171327 1c172d 241c33 2c2238 33273c 3b2d40', '1d1b32 2b2944 3e3b59 575374 7f7d93 b5a9a8 eed9b0 fff6dc', '141a30 1b2740 28374f 3b4b60 566670 8a8a7c c4b48c f6e2b0'],
    'old_steel': ['161a2b 20273a 2d3749 404c58 5d6663 87836c b8a878 ead6a0', '0c0e1a 111422 161a2a 1b2031 222838 2a303f 323745 3a3e4a', '26203a 3a2d48 563a4c 7d4a4a a8643f d08c4a f0bd6c ffeab4', '131b2e 1b2a3e 284050 3d5a62 5a7a74 8ea088 c8cc9c f2f0c8'],
    'ember': ['180f22 26162e 381f38 50293e 723640 a04c42 d2754a f8b66c', '2a0e1e 4a1626 7a2228 b03a28 d85c2a f0862e ffb44a ffe08a', '4a1626 8a2a28 c84a28 ee7a2c ffa93c ffd868 fff0b0 fffbe0', '1d1326 2b1b32 41263c 5e3444 82484a b06c50 dc9c64 fcd494'],
    'ice': ['14203e 1b2f54 28466e 3c668c 5c8cac 8cb6c4 c8dcd0 fdf3d8', '0b1430 101c3c 15264a 1b3158 223d66 2a4a74 335880 3c668c', '24406c 35609a 5088bc 7cb4d4 b0dce4 dcf2ea f8fbea ffffff', '182a4c 234064 346084 4e84a2 78aabc a8ccca dce6d2 fff6dc'],
    'sea': ['101c2c 182a3a 243c48 365254 506c60 7c8a6c b0aa7c e6d6a0', '081220 0d1a2a 122434 182e3e 203a48 284650 305256 3a5e5c', '1a4048 24605e 348478 54aa90 88ccaa c0e6c4 e8f6da fffdf0', '122436 1a384a 285460 407674 689a88 9cbc9c d0d8b0 f6f0cc'],
    'black_seam': ['100e20 181530 231e42 322b55 48406c 6e608a a892a6 e6cfc0', '070612 0b0919 0f0d20 141128 191530 1f1a38 262040 2d2648', '24204a 38327a 5852aa 8a84d2 bab6ee dedcfa f4f2ff ffffff', '14122c 201c44 322c62 4c4484 6e66a6 9a92c0 cec4d2 fbf0e4'],
}
WOOD = '1b1526 2a1d2e 3c2834 563638 7a4e3e a57249 d49c5e f6ce8e'
EARTH = {'blackiron': '120f20 1b172b 272036 352b41 4a3a49 6a5050 957058 c89a6c', 'old_steel': '10131f 181e2c 222a38 303a45 454f50 656656 8e8664 c0b080', 'ember': '140c1c 1f1228 2e1a31 412337 5a2d3a 7e3f3e ae5f44 e0935a',
         'ice': '0f1a34 162746 213a5c 315474 4a7490 7098a8 a4c0bc e0e2cc', 'sea': '0d1624 142230 1e313c 2d4449 42594f 62725a 8e8c68 c4b88a', 'black_seam': '0b0a18 121025 1b1834 272245 383156 52496c 7c6c84 b89ea4'}
# How each lies: how far its ledges stray from the bricks they nearly are, how wide to their height, how ragged their edges, how far each
# is turned, the slope of its courses, how many times a ledge's front is broken, how deep its edges are cut, how rough and how wet it is.
ROCKS = {
    'blackiron': dict(stray=8, flat=1.3, rag=2.2, turn=.3, slope=-.05, wave=11, shut=.34, planes=4, bevel=3, steep=.8, wet=.03),
    'old_steel': dict(stray=3, flat=1.35, rag=.9, turn=.05, slope=.0, wave=2, shut=.05, planes=2, bevel=2, steep=.7, wet=.06),
    'ember': dict(stray=6, flat=.8, rag=1.2, turn=.12, slope=.10, wave=12, shut=.1, planes=3, bevel=3, steep=.8, wet=.0),
    'ice': dict(stray=10, flat=1.1, rag=.6, turn=.5, slope=-.14, wave=9, shut=.5, planes=6, bevel=2, steep=1.3, wet=.3),
    'sea': dict(stray=6, flat=1.7, rag=3.0, turn=.1, slope=.06, wave=10, shut=.3, planes=3, bevel=4, steep=.8, wet=.25),
    'black_seam': dict(stray=8, flat=1.5, rag=1.5, turn=.35, slope=-.11, wave=8, shut=.4, planes=6, bevel=2, steep=1.3, wet=.0),
}


def sites(name):
    """The ledges' middles, over the whole picture: those one taps, and as far again all round."""
    how, k, out = ROCKS[name], list(ROCKS).index(name) * 100, {}
    x0, y0, dx, dy = LEDGE
    for r in range(-1, 7):
        for c in range(-4, 9):
            s = .55 if 0 <= c < 7 and 0 <= r < 5 else 1                    # one's own stay nearer where the hand goes
            out[c, r] = (x0 + (c + .5 * (r & 1)) * dx + (rnd(c, r, k + 1) - .5) * 2 * how['stray'] * s, y0 + r * dy + (rnd(c, r, k + 2) - .5) * 1.4 * how['stray'] * s)
    return out


def bed(name, x, y):
    """How far the courses lie off the level there: they were laid flat, and then things happened."""
    how, k = ROCKS[name], list(ROCKS).index(name) * 100
    return how['slope'] * (x - 213) + (noise(x / 74, y / 150, k + 60) - .5) * 2 * how['wave'] + (noise(x / 27, y / 60, k + 61) - .5) * .7 * how['wave']


class Face:
    """One picture in the making: for each pixel its facet, its matter and how light it is of itself; for each facet its middle and its slope."""
    def __init__(s): s.px, s.facets = {}, []
    def facet(s, m, nx, ny, matter=ROCK, own=3):
        """A plane of `m` that looks `nx`, `ny` off us."""
        if not m: return
        cx, cy = sum(x for x, _ in m) / len(m), sum(y for _, y in m) / len(m); i = len(s.facets); s.facets.append((cx, cy, nx, ny))
        for q in m: s.px[q] = [i, matter, own]
    def own(s, m, by):
        for q in m:
            if q in s.px: s.px[q][2] = max(0, min(7, s.px[q][2] + by))
    def matter(s, m, to):
        for q in m:
            if q in s.px: s.px[q][1] = to


def rock(name):
    how, k, f = ROCKS[name], list(ROCKS).index(name) * 100, Face(); at = sites(name); mid = f.mid = {}
    x0, y0, dx, dy = LEDGE; whose = {}
    lie = {q: ((rnd(q[0], q[1], k + 50) - .5) * 2 * how['turn'], (rnd(q[0], q[1], k + 51) - .5) * 7, how['flat'] * (.85 + .3 * rnd(q[0], q[1], k + 52))) for q in at}   # each turned a little its own way, and of its own size
    for y in range(H):
        for x in range(W):
            u = x + (noise(x / 13, y / 9, k + 3) - .5) * 2 * how['rag'] + (noise(x / 4, y / 3.4, k + 4) - .5) * how['rag'] * .7; v = y + (noise(x / 15, y / 8, k + 5) - .5) * 2 * how['rag'] + bed(name, x, y)
            r = round((v - y0) / dy); best = (9e9, None)
            for j in (r - 1, r, r + 1):
                c = round((u - x0) / dx - .5 * (j & 1))
                for i in (c - 1, c, c + 1):
                    if (i, j) not in at: continue
                    (p, q), (turn_, big, flat) = at[i, j], lie[i, j]; a, b = u - p, v - q; a, b = abs(a + b * turn_) / flat, abs(b - a * turn_ * .5); best = min(best, (max(a, b) + .22 * (a + b) - big, (i, j)))
            whose.setdefault(best[1], set()).add((x, y))
    for (c, r), m in sorted(whose.items()):
        s = k + c * 17 + r * 131; cx, cy = sum(x for x, _ in m) / len(m), sum(y for _, y in m) / len(m); mid[c, r] = (round(cx), round(cy))
        out = noise(cx / 60, cy / 44, k + 62) * .7 + rnd(s, 3, 6) * .3; base = 2 + (out > .36) + (out > .62)                                     # how far it stands out of the face
        lean = (noise(cx / 66, cy / 48, k + 63) - .5) * 2.6 + (rnd(s, 1, 6) - .5) * .7, (noise(cx / 66, cy / 48, k + 64) - .6) * 2.2 + (rnd(s, 2, 6) - .5) * .6   # neighbours look much the same way
        top, foot, west, east = ({q for q in m if (q[0] + a, q[1] + b) not in m} for a, b in ((0, -1), (0, 1), (-1, 0), (1, 0)))
        joint = {q for q in foot if noise(q[0] / 26, r, k + 13) > how['shut']} | {q for q in (east | west) - foot - top if noise(q[1] / 9, c, k + 14) > .56 and rnd(c + (q in east), r, k + 65) > how['shut']}          # the cracks: along the courses most of all
        deep = {q for q in foot & joint if noise(q[0] / 17, r, k + 15) > .5}; deep |= {(x, y - 1) for x, y in deep if (x, y - 1) in m}
        body = m - joint - deep; lip = set()
        for i in range(how['bevel']): lip |= {(x, y + i) for x, y in top if noise(x / 7, r, k + 16) * how['bevel'] + .8 > i}
        under_ = set()
        for i in range(how['bevel'] + 1): under_ |= {(x, y - i) for x, y in foot if noise(x / 9, r, k + 17) * (how['bevel'] + 1) + .8 > i}
        sides = [({q for i in range(2) for q in shift(e, i * w, 0)} & body) if rnd(c + n, r, k + 65) > how['shut'] else set() for n, (e, w) in enumerate(((west, 1), (east, -1)))]
        lip &= body; under_ = (under_ & body) - lip; left = body - lip - under_ - sides[0] - sides[1]
        f.facet(lip, lean[0] * .3, -1.7, ROCK, base + 1); f.facet(under_, lean[0] * .3, 1.5, ROCK, base - 1); f.facet(sides[0] - lip - under_, -1.5, lean[1] * .3, ROCK, base); f.facet(sides[1] - lip - under_ - sides[0], 1.5, lean[1] * .3, ROCK, base)
        # its front, broken in a few planes along lines that cross it
        parts = {0: left}
        for i in range(how['planes']):
            a = (rnd(s, i, 7) - .5) * 2.4 + (.3 if i % 2 else -1.2); px, py = cx + (rnd(s, i, 8) - .5) * dx * .75, cy + (rnd(s, i, 9) - .5) * dy * .6; big = max(parts, key=lambda q: len(parts[q])); one = {q for q in parts[big] if (q[0] - px) * math.sin(a) - (q[1] - py) * math.cos(a) + (noise(q[0] / 6, q[1] / 6, s) - .5) * 3 > 0}
            if 24 < len(one) < len(parts[big]) - 24: parts[big] = parts[big] - one; parts[len(parts)] = one
        for i, p in parts.items():
            wet = rnd(s, i, 19) < how['wet']; f.facet(p, lean[0] + (rnd(s, i, 10) - .5) * 1.7 * how['steep'], lean[1] + (rnd(s, i, 11) - .5) * 1.6 * how['steep'], WET if wet else ROCK, base)
        for i, p in parts.items():                                          # where two planes meet, a line of light
            e = {q for q in p if (q[0], q[1] - 1) in left and (q[0], q[1] - 1) not in p or (q[0] - 1, q[1]) in left and (q[0] - 1, q[1]) not in p}; f.own({q for q in e if noise(q[0] / 5, q[1] / 5, s) > .35}, 1)
        f.facet(joint | deep, 0, 0, GAP, 2); hair = {q for q in joint - deep if noise(q[0] / 11, q[1] / 7, k + 18) > .55}; f.matter(hair, ROCK); f.own(hair, -1)
        f.own({q for q in lip if q in top}, 1)
    strokes(f, name, k); ground(f, name, k); timber(f, k)
    return f


def strokes(f, name, k):
    """What the years did to it: veins of a hair along its courses, pits with a lit lip, a streak of damp."""
    how = ROCKS[name]
    for i in range(34):
        x, y, n = rnd(i, 1, k + 20) * W, TOP + 6 + rnd(i, 2, k + 20) * (FLOOR - TOP - 12), 7 + rnd(i, 3, k + 20) * 20; m = stroke([(x, y), (x + n * .5, y + (rnd(i, 4, k + 20) - .5) * 5 - how['slope'] * n * .5), (x + n, y - how['slope'] * n)])
        m = {q for q in m if q in f.px and f.px[q][1] == ROCK}; f.own(m, -1); f.own({q for q in shift(m, 0, 1) if q not in m and q in f.px and f.px[q][1] == ROCK}, 1)
    for i in range(how.get('breaks', 7)):
        x, y = 20 + rnd(i, 8, k + 22) * (W - 40), TOP + 10 + rnd(i, 9, k + 22) * 90; n, a = 34 + rnd(i, 10, k + 22) * 60, (rnd(i, 11, k + 22) - .5) * 2.2 + 1.57
        m = stroke([(x + math.cos(a) * n * t + (rnd(i, j, k + 23) - .5) * 15, y + math.sin(a) * n * t) for j, t in enumerate((0, .25, .5, .75, 1))]); m = {q for q in m if q in f.px and f.px[q][1] in (ROCK, WET)}; fat = {q for q in m if noise(q[0] / 9, q[1] / 9, i) > .45}
        f.matter(fat, GAP); f.own(m - fat, -2); f.own({q for q in shift(m, 1, 0) if q not in m and q in f.px and f.px[q][1] == ROCK}, 1)
    for i in range(46):
        x, y = int(rnd(i, 5, k + 21) * W), int(TOP + 4 + rnd(i, 6, k + 21) * (FLOOR - TOP - 10)); w = 2 + int(rnd(i, 7, k + 21) * 3); m = box(x, y, w, 1) | (box(x + 1, y + 1, w - 1, 1) if w > 3 else set()); m = {q for q in m if q in f.px and f.px[q][1] in (ROCK, WET)}; f.own(m, -2); f.own({(x + j, y + 1 + (w > 3)) for j in range(w)}, 1)


def ground(f, name, k):
    """What lies at its foot: chips, blocks that came down before, and the trodden floor."""
    m = {(x, y) for x in range(W) for y in range(round(FLOOR + 3 * math.sin(x / 31) + (rnd(x // 9, 1, k + 30) - .5) * 4), H)}
    for i in range(-1, 9):
        for j in range(4): p = {q for q in m if i * 56 + (j % 2) * 26 + (noise(q[1] / 5, i, k + 31) - .5) * 14 <= q[0] < (i + 1) * 56 + (j % 2) * 26 + (noise(q[1] / 5, i + 1, k + 31) - .5) * 14 and FLOOR - 4 + j * 12 <= q[1] + (noise(q[0] / 13, j, k + 32) - .5) * 6 < FLOOR + 8 + j * 12}; f.facet(p, (rnd(i, j, k + 33) - .5) * .5, -1.1 + j * .1, GROUND, 3 - (j > 1))
    lumps = sorted(((rnd(i, 1, k + 34) * W, FLOOR + 1 + rnd(i, 2, k + 34) ** 1.5 * 34, 4 + rnd(i, 3, k + 34) ** 2 * 11, i) for i in range(40)), key=lambda q: q[1])
    for x, y, r, i in lumps:
        pts = [(x + math.cos(a) * r * (.75 + .5 * rnd(i, n, k + 35)) * 1.25, y + math.sin(a) * r * (.7 + .4 * rnd(i, n, k + 36)) * .8) for n in range(7) for a in [n * math.tau / 7 + rnd(i, 9, k)]]; b = poly(*pts)
        b = {q for q in b if 0 <= q[0] < W and q[1] < H}
        if len(b) < 9: continue
        top = {q for q in b if q[1] < y - r * .12 + (q[0] - x) * .22}; f.facet(near(b) & set(f.px), 0, 0, GAP, 1); f.facet(top, -.3 + rnd(i, 5, k) * .6, -1.1, ROCK, 3); f.facet(b - top, (rnd(i, 6, k) - .5) * 1.4, .45, ROCK, 2); f.own(edge(b, 0, -1), 1)


def timber(f, k):
    """The beam it is held by, and the post at its far side: pit props, adzed, and older than whoever leans on them."""
    def log(m, nx, ny, along):
        f.facet(near(m) & set(f.px), 0, 0, GAP, 0); f.facet(m, nx, ny, OAK, 3)
        for q in m:
            n = noise(*((q[0] / 22, q[1] / 1.6) if along else (q[0] / 1.6, q[1] / 22)), k + 40); f.px[q][2] = max(1, min(6, f.px[q][2] + (n > .7) - (n < .32)))
    beam = {(x, y) for x in range(W) for y in range(0, 14 + (noise(x / 30, 1, k + 41) > .55))}
    for i in range(6): a = i * 75 - 10; log({q for q in beam if a <= q[0] < a + 75 and q[1] < 6}, 0, -.6, True); log({q for q in beam if a <= q[0] < a + 75 and q[1] >= 6}, 0, .7, True)
    f.own({q for q in beam if (q[0], q[1] + 1) not in beam}, -2); f.own({q for q in beam if q[1] == 6}, 1)
    for x in (52, 196, 330): f.facet(box(x, 3, 3, 3), 0, 0, GAP, 0); f.own(box(x, 6, 3, 1), 2)          # its pegs


def paint(name):
    """The face as the shader reads it: its picture, and its facets."""
    f = rock(name); im = Image.new('RGB', (W, H)); d = im.load()
    for (x, y), (i, m, own) in f.px.items():
        if 0 <= x < W and 0 <= y < H: d[x, y] = (i % 256, i // 256, m * 32 + own * 4)
    return im, f.facets, [list(f.mid[c, r]) for r in range(5) for c in range(7)]


def table(all_facets):
    """Two texels a facet, side by side, a block of eight rows a rock: its middle, then its slope."""
    rows = 8; im = Image.new('RGB', (512, rows * len(all_facets))); d = im.load(); b = lambda v: max(0, min(255, round(v)))
    for r, facets in enumerate(all_facets):
        if len(facets) > 256 * rows: raise SystemExit('too many facets: %d' % len(facets))
        for i, (cx, cy, nx, ny) in enumerate(facets): x, y = i % 256 * 2, r * rows + i // 256; d[x, y] = (b(cx / 2), b(cy), 0); d[x + 1, y] = (b(nx * 60 + 128), b(ny * 60 + 128), 0)
    return im


def ramps():
    im = Image.new('RGB', (8, 6 * len(ROCKS))); d = im.load()
    for r, name in enumerate(ROCKS):
        rows = RAMPS[name]; rows = [rows[0], rows[1], rows[2], rows[3], WOOD, EARTH[name]]
        for m, row in enumerate(rows):
            for t, c in enumerate(row.split()): d[t, r * 6 + m] = rgb(c)
    return im


if __name__ == '__main__':
    folder = sys.argv[1] if len(sys.argv) > 1 else WORLD; only = sys.argv[2:] or list(ROCKS); facets, mids = [], {}
    for name in ROCKS:
        if name in only: im, its, mids[name] = paint(name); im.save(os.path.join(folder, 'mine_face_%s.png' % name), optimize=True)
        else: its = []
        facets.append(its); print(name, len(its))
    with open(os.path.join(folder, 'mine_faces.json'), 'w', encoding='utf-8') as out: out.write('{\n' + ',\n'.join('  %s: %s' % (json.dumps(n), json.dumps({'ledges': mids[n]})) for n in mids) + '\n}\n')
    table(facets).save(os.path.join(folder, 'mine_facets.png'), optimize=True); ramps().save(os.path.join(folder, 'mine_ramps.png'), optimize=True)

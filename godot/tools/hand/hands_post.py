"""The post sorted with Pip (features/hands/sorting_screen.gd): the rack of pigeonholes seen from the sorting table, the sack, and
the letters as they come, each on its paper with what was spilt on it.

python -B hands_post.py [folder]: draws it all again from nothing, in assets/world/: hands_post_room.png (the rack, its holes
empty, and the table), hands_post.png and .json (Pip, the papers, the stains, the stamps, the sack, the dove, the courier's bag)."""
import math
import os
import sys

import hands_forge                                                       # (first: it finds the painters' folders)
from brushes import *
from hands_forge import H, LINE, OAK, W, WORLD, grown, pack
import sitter as S
import lanes
from PIL import Image

# The rack: its first hole, how far the next, and how big one is. SortingScreen's own numbers.
HOLE, STEP, INNER = (99, 10), (65, 69), (60, 58)
TABLE = 151                                                               # where the table begins
DARK = '3a2a3e 30223a 281c34 20172d'.split()
CLOTH = 'f0dcb4 d8b98c b48f72 8a6a62 5f4854'.split()
PAPERS = {'cream': 'fff6df f6e6c6 e9d2a8 cfae86 a98668', 'brown': 'e2bb88 cf9f6e b98459 976649 714a40', 'blue': 'e6ebec cdd7de b2bfcd 8f9db4 6a7592'}
PAPERS = {k: v.split() for k, v in PAPERS.items()}
LETTER, WIDER = (208, 84), 14                                              # (its stains are painted on one so much wider, and the quiet middle taken out)


def far(x, y):
    """How far a place lies from the window's light, high on the left: 0 in it, past 2 out of it."""
    return math.hypot((x - 120) / 230, (y + 10) / 190)


# ---- the sorting corner -----------------------------------------------------------

def plank(l, m, x0, y0, w, h, f, seed, down=False):
    """One board: its grain along it, a light edge above and a dark one under."""
    b = box(x0, y0, w, h) & m; own = (rnd(seed, 3, 7) - .5) * .7
    l.tone(b, OAK, lambda x, y: f(x, y) + own, 1.3, (2, 20) if down else (22, 2), seed); l.runs(b, 4, down)
    l.tone(edge(b, -1 if down else 0, 0 if down else -1), OAK, lambda x, y: f(x, y) + own - 1); l.tone(edge(b, 1 if down else 0, 0 if down else 1), OAK, lambda x, y: f(x, y) + own + 1.3)
    return b


def room():
    l = Layer(W, H); m = box(0, 0, W, H); l.put(m, OAK[6])
    for i in range(6): plank(l, m, i * 17 - 4, 0, 17, TABLE, lambda x, y: 3.1 + far(x, y) * 1.1 + y / 120, 60 + i, True)          # the wall behind Pip, in the quiet
    rack(l); table(l)
    return l


def rack(l):
    x0, y0 = HOLE[0] - 7, 0; w = STEP[0] * 5 + 9
    f = lambda x, y: 1.5 + far(x, y) * 1.25
    body = box(x0, y0, w, TABLE); l.ink(body, OAK[4], LINE)
    l.put(box(x0 - 5, 0, 4, TABLE), '1f1628')                            # what it throws on the wall
    for r in range(2):                                                   # the holes, deep, the light on their right side and their floor
        for c in range(5):
            hx, hy = HOLE[0] + c * STEP[0], HOLE[1] + r * STEP[1]; h = box(hx, hy, *INNER)
            l.tone(h, DARK, lambda x, y: 2.9 - (x - hx) / 34 - (y - hy) / 44 + far(x, y) * .5, .8, (14, 4), 5 + c + r * 5); l.runs(h, 5); l.tidy(h)
            l.put(box(hx, hy, INNER[0], 3) | box(hx, hy, 3, INNER[1]), '1c1428'); l.put({q for q in h if q[0] >= hx + INNER[0] - 2}, mix(DARK[0], OAK[4], .6))
    for c in range(6):                                                   # the uprights
        x = HOLE[0] - 5 + c * STEP[0]; plank(l, body, x, 6, 5, TABLE, f, 20 + c, True); l.put(box(x + 4, 6, 1, TABLE), OAK[5])
    for r in range(2):                                                   # the shelves, and a slip on each for a name
        y = HOLE[1] + INNER[1] + r * STEP[1]
        plank(l, body, x0, y, w, STEP[1] - INNER[1], lambda a, b: f(a, b) - .2 + (b - y) / 9, 30 + r); l.put(box(x0, y - 1, w, 1), OAK[0]); l.put(box(x0, y + 10, w, 1), LINE)
        for c in range(5): slip(l, HOLE[0] + c * STEP[0] + 3, y + 1, 54, 9, c + r * 5)
    plank(l, body, x0 - 3, 0, w + 6, 8, lambda a, b: f(a, b) - .5 + b / 5, 40); l.put(box(x0 - 3, 8, w + 6, 1), LINE); l.put(box(x0, 9, w, 2) - set().union(*[box(HOLE[0] - 5 + c * STEP[0], 9, 5, 2) for c in range(6)]), '1c1428')
    for c in range(6): q = HOLE[0] - 3 + c * STEP[0]; l.put(box(q, 3, 2, 2), '4a3a4a'); l.put({(q, 3)}, 'c9b9b0')                # its nails
    # mended once, by a sailor
    x = HOLE[0] - 5 + 3 * STEP[0]
    for i in range(5): l.put(box(x - 2, 33 + i * 3, 9, 2), ('c9a06a', 'ab8055')[i % 2]); l.put(box(x - 2, 35 + i * 3, 9, 1), '6a4438'); l.put({(x - 2, 33 + i * 3)}, 'e8c893')


def slip(l, x, y, w, h, i):
    """A name's paper, pasted on by somebody with other things to do."""
    a, b = (rnd(i, 1, 90) - .5) * 1.6, (rnd(i, 2, 90) - .5) * 1.6; m = poly((x, y + a), (x + w, y + b), (x + w - rnd(i, 3, 90) * 2, y + h), (x + rnd(i, 4, 90) * 2, y + h))
    l.put(shift(m, 1, 1), '4a2c36'); k = .2 + far(x + w / 2, y) * .5; l.tone(m, PAPERS['cream'], lambda p, q: k + .45 + (q - y) / h * .6, .5, (12, 2), i); l.put(edge(m, 0, -1), PAPERS['cream'][0])
    if i % 3 == 0: c = {(x + w - 1 - j, y + h - 1 - k2) for j in range(5) for k2 in range(5 - j)} & m; l.put(c, PAPERS['cream'][3])


def table(l):
    """Where everything is put down: four boards, worn pale in the middle by forty years of post."""
    top = box(0, TABLE, W, H - TABLE); l.put(top, OAK[3])
    y = TABLE
    for i, h in enumerate((13, 18, 24, 35)):
        plank(l, top, 0, y, W, h, lambda a, b: 1.75 + far(a, b) * .62 + abs(a - 200) / 420 + (b > 228) * .4, 50 + i); l.put(box(0, y, W, 1), OAK[5]); l.put(box(0, y + 1, W, 1), OAK[1] if i else OAK[0]); y += h
    l.put(box(0, TABLE - 1, W, 1), LINE); l.tint(box(HOLE[0] - 7, TABLE, W, 4) & top, LINE, .45)
    for a, b, r in ((338, 222, 1), (76, 176, 1), (262, 160, 1)): l.put(oval(a, b, 2.4, 1.3), OAK[4]); l.put(oval(a, b, 1, .6), OAK[6])   # knots
    inkwell(l, 364, 188); string(l, 403, 184)


def inkwell(l, x, y):
    """The ink, and a feather a dove has been looking for."""
    l.tint(oval(x + 7, y + 1, 17, 4.5), LINE, .4)
    q = brush([(x + 1, y - 12), (x + 12, y - 23), (x + 28, y - 31)], 1.2, 7, 1); q2 = {p for p in q if noise(p[0] / 3, p[1] / 2, 3) > .12}; l.ink(q2, 'd7dbe6', LINE); l.put({p for p in q2 if (p[0] + 2, p[1] + 1) not in q2}, '9aa0bb'); l.put(stroke([(x, y - 11), (x + 12, y - 23), (x + 28, y - 31)]), 'f7f4ee')
    g = fill([(x - 10, y - 9), (x - 11, y + 1), (x - 6, y + 4), (x + 6, y + 4), (x + 11, y + 1), (x + 10, y - 9)]); l.ink(g, '3d5a72', LINE); l.tone(g, ['a9ccd2', '6a98ac', '3f6a86', '2b4666', '1f2f4c'], lambda a, b: 1.7 + (a - x) / 7 + (b - y) / 9, .5, (4, 4), 2); l.tidy(g); l.put(box(x - 8, y - 6, 2, 6), 'e6f3ef')
    k = oval(x, y - 10, 8, 2.6); l.ink(k, '8fb4c0', LINE); l.put(oval(x, y - 10, 5.6, 1.5), '141a33')


def string(l, x, y):
    l.tint(oval(x + 4, y + 9, 15, 4), LINE, .4); m = oval(x, y, 12, 10.5); l.ink(m, 'c79c68', LINE); light = ball(x, y, 12, 10.5, (-.5, -.6, .62))
    l.tone(m, ['f4dcae', 'dcb780', 'bd8f5f', '926a4e', '694a44'], lambda a, b: 2.2 - light(a, b) * 2 + (.9 if (a * .8 + b * 1.4) % 4.4 < 1.2 else 0), .2, (3, 2), 4); l.tidy(m)
    l.put(stroke([(x - 9, y + 7), (x - 18, y + 11), (x - 23, y + 8), (x - 31, y + 13)]), 'dcb780'); l.put(shift(stroke([(x - 9, y + 7), (x - 18, y + 11), (x - 23, y + 8), (x - 31, y + 13)]), 0, 1), '694a44')


# ---- Pip, the sack, the dove, the bag ---------------------------------------------

def pip(look='calm', says='set'):
    """Himself and his goose as in his portrait, with another look on him."""
    class Now(S.Sitter):
        def eyes(s, kind='calm', *a, **k): super().eyes(look, *a, **k)
        def mouth(s, kind='calm', *a, **k): super().mouth(says, *a, **k)
    was, lanes.Sitter = lanes.Sitter, Now
    try: return lanes.child().image()
    finally: lanes.Sitter = was


def sack(full):
    """The post's sack on its side of the table, and what is still in it: 3 all of it, 0 nothing."""
    l = Layer(104, 92); g = full * 5
    m = fill([(4, 92, 1), (2, 66 - g), (10, 46 - g * 1.5), (26, 36 - g * 1.6), (52, 33 - g * 1.5), (74, 40 - g * 1.1), (88, 56 - g * .6), (92, 76), (93, 92, 1)])
    papers = [(22, 27, -24, 'cream'), (62, 25, 20, 'brown'), (42, 19, -5, 'blue'), (76, 33, 34, 'cream')][:[0, 1, 3, 4][full]]
    for x, y, deg, k in papers:
        e = poly(*turn([(-15, -10), (15, -10), (15, 12), (-15, 12)], deg, (x, y - g * .9 + 8))); l.ink(e, PAPERS[k][1], LINE); l.put(edge(e, -1, 0) | edge(e, 0, -1), PAPERS[k][0]); l.put(edge(e, 1, 0), PAPERS[k][3])
        for j in (0, 4): l.put(stroke(turn([(-10, -5 + j), (-2, -6 + j), (5 - j, -5 + j)], deg, (x, y - g * .9 + 8))) & e, PAPERS[k][4])
    l.ink(m, CLOTH[2], LINE); light = ball(42, 62, 60, 46, (-.55, -.62, .56))
    l.tone(m, CLOTH, lambda x, y: 3.1 - light(x, y) * 2.4 + max(0, math.sin((x - 44) / (4.6 + (y - 34) * .09))) * max(0, 1 - (y - 34) / 46) * 1.1, .4, (5, 16), 7 + full); l.runs(m, 3); l.tidy(m)
    lip = fill([(8, 50 - g * 1.5), (26, 36 - g * 1.6), (52, 33 - g * 1.5), (76, 42 - g * 1.1), (72, 50 - g * 1.1), (50, 43 - g * 1.5), (28, 46 - g * 1.5), (13, 57 - g * 1.4)]) & m; l.tone(lip, CLOTH, lambda x, y: .5 + (x - 10) / 50, .7, (7, 2), 9); l.put(edge(lip, 0, 1), CLOTH[4]); l.put(edge(lip, 0, -1), CLOTH[0])
    q = poly(*turn([(-15, -9), (15, -9), (15, 10), (-15, 10)], -4, (47, 68))); v = stroke(turn([(-15, -9), (0, 3, 1), (15, -9)], -4, (47, 68)))   # the post's own mark, through a stencil
    l.put({p for p in edge(q, 0, 1) | edge(q, 0, -1) | edge(q, 1, 0) | edge(q, -1, 0) | v | shift(v, 0, 1) if noise(p[0] / 3, p[1] / 3, 6) > .2}, '93404a')
    return l.image()


def dove(nod=0, wing=0):
    """Steve. One of them."""
    l = Layer(46, 40); B, N, F = ['eef0f4', 'c9cfdd', 'a1a9c2', '767c9c', '50527a'], ['9fd0b8', '6a9aa4', '7a6a9c', '4e4470'], ['dc8a78', 'a85464']
    for x in (20, 25): l.put(box(x, 33, 1, 4), F[0]); l.put(box(x - 1, 37, 4, 1), F[1])
    t = poly((4, 27), (14, 20), (18, 27), (5, 32)); l.ink(t, B[3], LINE); l.put(edge(t, 0, -1), B[2]); l.put({q for q in t if q[0] < 8}, B[4])
    b = fill([(12, 25), (18, 18), (28, 17), (34, 22), (33, 30), (25, 35), (16, 33)]); l.ink(b, B[1], LINE); light = ball(24, 25, 12, 10, (-.5, -.66, .56)); l.tone(b, B, lambda x, y: 2.5 - light(x, y) * 2.3, .3, (4, 2), 3); l.tidy(b)
    hx, hy = [(33, 10), (35, 13), (38, 24)][nod]
    n = brush([(29, 23), ((31 + hx) / 2, (18 + hy) / 2), (hx - 1, hy)], 12, 8.4, 7); l.ink(n, N[1], LINE); l.put(b & n, N[1]); l.tone(n, N, lambda x, y: 1.1 + (x - hx + 6) / 7 + (y - hy) / 16, .8, (4, 2), 4); l.tidy(n)
    h = oval(hx, hy, 4.6, 4.3); l.ink(h, B[2], LINE); l.put(n & h, B[2]); l.put({q for q in h if q[1] < hy - 1 and q[0] < hx + 1}, B[1]); l.put(edge(h, 1, 1), B[3])
    k = poly((hx + 4, hy), (hx + 8, hy + 2), (hx + 4, hy + 2.4)) if nod < 2 else poly((hx + 2, hy + 3), (hx + 5, hy + 8), (hx - 1, hy + 4)); l.ink(k, 'd8b27a', LINE); l.put({(round(hx + 1), round(hy - 1))}, '2a1a30'); l.put({(round(hx), round(hy - 1))}, 'ee9a5a')
    w = fill([(13, 22), (22, 18), (29, 22), (27, 28), (18, 30), (9, 30)]) if not wing else fill([(18, 22), (12, 8), (18, 2), (27, 12), (29, 22)]); l.ink(w, B[1], B[4]); l.tone(w, B, lambda x, y: .8 + (y - 18) / 7, .6, (5, 2), 8); l.put(poly((11, 28), (23, 25), (23, 27), (12, 30)) & w, B[4])
    return l.image()


def bag():
    """The hole with nobody in it: the courier's own bag, on its nail."""
    l = Layer(64, 64); R, L_ = ['ee7a5e', 'c8413f', '8e2f45', '5c2038'], ['e9b27a', 'c07f4c', '92583c', '683c36', '452a34']
    l.put(box(31, 5, 3, 3), 'cfc9d6'); l.put({(31, 5)}, 'ffffff')
    for a in ([(32, 8), (20, 22), (13, 40)], [(33, 8), (45, 22), (51, 40)]): s = brush(a, 4, 4.4, 4.6); l.ink(s, R[1], LINE); l.put(edge(s, -1, 0), R[0]); l.put(edge(s, 1, 0), R[2])
    b = fill([(10, 34), (12, 30), (50, 30), (54, 34), (56, 52), (52, 64, 1), (11, 64, 1), (7, 52)]); l.ink(b, L_[2], LINE); l.tone(b, L_, lambda x, y: 1.6 + (x - 8) / 26 + (y - 34) / 34, .9, (6, 3), 5); l.tidy(b)
    f = fill([(9, 33), (13, 28), (50, 28), (55, 33), (55, 45), (44, 51), (32, 53), (20, 51), (8, 45)]); l.ink(f, L_[1], LINE); l.tone(f, L_, lambda x, y: .5 + (x - 8) / 32 + (y - 28) / 24, .9, (7, 2), 6); l.tidy(f); l.put({q for q in edge(f, 0, -1)}, 'ffdca6')
    for q in sorted(near(near(near(f) & b) | near(f)) & f):
        if (q[0] + q[1]) % 4 < 2 and q[1] > 34: l.put({q}, 'f4d09a')                                                                    # its stitching
    t = box(29, 44, 7, 13); l.ink(t, L_[3], LINE); k = box(28, 50, 9, 7); l.ink(k, 'f4c65e', LINE); l.put(box(30, 52, 5, 3), L_[4]); l.put(box(28, 50, 9, 1) | box(28, 50, 1, 7), 'fff0b4')
    p = poly(*turn([(-9, -7), (9, -7), (9, 8), (-9, 8)], 8, (41, 24))); p = {q for q in p if q not in f}; l.ink(p, PAPERS['cream'][1], LINE); l.put(f & near(p), LINE); l.put(edge(p, 0, -1), PAPERS['cream'][0])
    return l.image()


# ---- a letter ----------------------------------------------------------------------

def paper(kind):
    """An envelope's face, a little worn at its corners, lying to the window."""
    w, h = LETTER; l = Layer(w, h); R = PAPERS[kind]; seed = list(PAPERS).index(kind) * 7
    m = fill([(3, 3, 1), (70, 2.2), (140, 3), (w - 4, 2.4, 1), (w - 3.4, 40), (w - 4, h - 4, 1), (130, h - 3.2), (60, h - 3.8), (3, h - 3, 1), (3.6, 40)]) - {(3, 3), (w - 5, h - 5), (w - 5, 3)}
    l.ink(m, R[1], LINE); l.tone(m, R, lambda x, y: .98 + (x / w) * .5 + (y / h) * .46, .34, (46, 9), seed); l.runs(m, 9); l.runs(m, 3, True)
    for a, b in (((4, h - 4), (88, 50)), ((w - 5, h - 4), (120, 50))): l.put({q for q in stroke([a, b]) if q in m and rnd(*q, 4) > .2 and q[1] > 60}, R[2])                  # its seams, seen through
    l.put(edge(m, 0, -1) | edge(m, -1, 0), R[0]); e = edge(m, 0, 1) | edge(m, 1, 0); l.put(e, R[3]); l.put(shift(e, 0, -1) & m - e, R[2])
    for x, y, dx, dy in ((4, 4, 1, 1), (w - 6, h - 6, -1, -1)): l.put({(x + i * dx, y + j * dy) for i in range(4) for j in range(4 - i)} & m, R[2])
    return l.image()


INKS = {'dark': '3a2b4a', 'mud': '8a5a44', 'grease': 'e0b45c'}


def mark(kind):
    """What a letter met before it was posted, over the whole of its face."""
    w, h = LETTER[0] + WIDER, LETTER[1]; l = Layer(w, h)
    if kind == 'flour':                                                     # three fingers and a thumb that had been kneading
        for x, y, a, n in ((172, 66, 24, 9), (183, 61, 10, 11), (194, 61, -4, 11), (204, 66, -18, 9), (21, 66, -52, 9)):
            o = brush(turn([(0, -n), (0, 0), (0, n * .6)], a, (x, y)), 7, 8.4, 6); l.put({q for q in o if noise(q[0] / 2.2, q[1] / 2.2, 9) > .17}, 'fffef8'); l.put(edge(o, 1, 1), 'ddd2c0')
        for i in range(26): x, y = 160 + rnd(i, 1, 5) * 52, 46 + rnd(i, 2, 5) * 32; l.put(oval(x, y, .6 + rnd(i, 3, 5), .6 + rnd(i, 3, 5) * .6), 'fffdf4')
    elif kind == 'soot':
        thumb(l, 192, 66, 8, 14, '4a3d52', '8d7a80'); thumb(l, 20, 68, 7, -30, '5d4d60', '9c8a8a')
        for i in range(9): x, y = 172 + rnd(i, 1, 6) * 40, 52 + rnd(i, 2, 6) * 24; l.put(oval(x, y, .9, .7), '6d5c6a')
    elif kind == 'ring':                                                    # a mug stood here, twice
        for cx, cy, a, c in ((176, 56, .0, '9a5f3c'), (186, 60, 2.2, 'b98a5c')):
            l.put({(x, y) for x, y in oval(cx, cy, 20, 17) - oval(cx, cy, 17.6, 14.8) if y < h - 4 and math.sin(math.atan2(y - cy, x - cx) * 1.0 + a) > -.72 and noise(x / 4, y / 4, 8) > .2}, c)
        l.put(oval(160, 74, 1.6, 1.3) | oval(206, 42, 1.2, 1), '9a5f3c')
    elif kind == 'paw':
        for x, y, a in ((164, 65, 66), (196, 56, 54), (24, 67, 20)):
            for (u, v), rx, ry in (((0, 4), 5.4, 4.2), ((-7.4, -2), 2.1, 2.7), ((-2.8, -6), 2.2, 2.9), ((2.9, -6), 2.2, 2.9), ((7.4, -2), 2.1, 2.7)): c = turn([(u, v)], a, (x, y))[0]; o = oval(*c, rx, ry); l.put(o, INKS['mud']); l.put(edge(o, 0, -1), '734538')
    elif kind == 'drops':                                                   # where rain has stood the paper has gone grey, darker at its rim
        for i, (x, y, r) in enumerate(((170, 62, 11), (190, 70, 6), (200, 54, 8), (20, 68, 8), (38, 75, 4), (148, 75, 4))):
            o = {q for q in oval(x, y, r * 1.3, r) if math.hypot((q[0] + .5 - x) / 1.3, q[1] + .5 - y) < r * (.72 + .36 * noise(math.atan2(q[1] - y, q[0] - x) * 1.6 + 9, i, 31)) and q[1] < h - 4}
            l.put(o, '5a6488'); l.put({q for q in o if near({q}) - o}, '5a6489')
    elif kind == 'cheese':                                                  # grease, and a crumb that stayed
        for x, y, rx, ry in ((172, 62, 13, 9), (194, 67, 8, 6), (22, 70, 9, 6)): o = oval(x, y, rx, ry); l.put(o, 'e9c67c'); l.put(edge(o, 1, 1), 'c99a55'); l.put(oval(x - rx * .3, y - ry * .3, rx * .4, ry * .3), 'f4dc9c')
        c = poly((199, 44), (213, 48), (211, 55), (198, 53)); l.ink(c, 'f4c65e', '8a5a34'); l.put(edge(c, 0, -1), 'fff0a8'); l.put(oval(205, 50, 1.6, 1.2), 'c98b3c')
    elif kind == 'blot':
        for x, y, r in ((186, 60, 9), (202, 70, 4), (172, 71, 3), (24, 70, 5), (199, 50, 2)):
            o = {q for q in oval(x, y, r + 1.4, r + 1) if math.hypot(q[0] + .5 - x, q[1] + .5 - y) < r * (.74 + .4 * rnd(int((math.atan2(q[1] - y, q[0] - x) + 3.2) * 2.2), int(x), 7))}; l.put(o, '2f2a5c'); l.put(oval(x - r * .3, y - r * .3, r * .25, r * .2), '6a68a4')
    elif kind == 'thread':                                                  # not gummed: sewn
        for i in range(21): x = 9 + i * 10; l.put(brush([(x, h - 9), (x + 5.6, h - 11)], 1.5, 1.5), 'b23a44'); l.put({(x + 1, h - 10)}, 'e9776a')
        l.put(stroke([(214, h - 11), (219, h - 17), (212, h - 23), (217, h - 29)]), 'b23a44')
    elif kind == 'petal':                                                   # pressed flat between two pages of a part he died in
        for x, y, a, s_ in ((178, 64, -62, 1.2), (192, 54, 8, 1.3), (203, 67, 78, 1.1)):
            o = fill(turn([(0, 7 * s_), (-4 * s_, 4 * s_), (-6.4 * s_, -2 * s_), (-4 * s_, -6.4 * s_), (-.6 * s_, -5 * s_, 1), (3.4 * s_, -7 * s_), (6.2 * s_, -2.4 * s_), (4 * s_, 4 * s_)], a, (x, y))); l.put(shift(o, 1, 1) - o, 'b89a86'); l.tone(o, ['e58a84', 'd4626a', 'b84355', '962f4c'], lambda p, q: 1 + math.hypot(p - x, q - y) / (8 * s_) * 1.5 + (q - y) / 12, .5, (3, 2), 8); l.put(edge(o, 1, 1), '7a2440')
            for t in (-2.6, 0, 2.6): l.put(stroke(turn([(0, 6 * s_), (t * .7, 0), (t * 1.3, -4 * s_)], a, (x, y))) & o, 'a83a50')
    elif kind == 'wax':                                                     # pressed with a lamp
        o = {q for q in oval(188, 60, 15, 14) if math.hypot(q[0] + .5 - 188, q[1] + .5 - 60) < 11.4 + 1.5 * math.sin(math.atan2(q[1] - 60, q[0] - 188) * 3 + 1) + .8 * math.sin(math.atan2(q[1] - 60, q[0] - 188) * 7)}; l.put(shift(o, 1, 2) - o, '9c8272'); l.ink(o, '7a5aa4', '3a2456'); l.put(edge(o, -1, 0) | edge(o, 0, -1), 'b79ad6'); l.put(edge(o, 1, 0) | edge(o, 0, 1), '56397c')
        i = oval(188, 60, 8.2, 8); l.put(i, '6c4c98'); l.put(i - shift(i, 1, 1), '45296a'); l.put(i - shift(i, -1, -1), '9a7cc4'); l.stamp(185, 55, '...a...\n..aaa..\n..aba..\n.aabaa.\n.aabaa.\n..aaa..\n...a...\n.aaaaa.', {'a': 'b79ad6', 'b': 'e2d0f2'})
    elif kind == 'feather':
        v = brush([(160, 74), (178, 64), (204, 52)], 1, 9, 1.4); v = {q for q in v if (q[0] * 2 - q[1]) % 13 > 1}; l.put(shift(v, 1, 2), 'b9a088'); l.ink(v, 'd99a52', '6a3a34'); l.put({q for q in v if (q[0], q[1] - 3) not in v}, 'f4cc86'); l.put({q for q in v if (q[0] * 2 - q[1] * 2) % 11 < 3 and (q[0], q[1] + 2) in v}, 'a8623c'); l.put(stroke([(154, 77), (178, 64), (205, 51)]), 'fff0cc')
    elif kind == 'coin':                                                    # somebody ran a pencil over it, to ask
        o = oval(188, 61, 13, 13); l.put({q for q in o if (q[0] + q[1] * 2) % 5 < 3 and noise(q[0] / 2, q[1] / 2, 4) > .2}, '948a98'); l.put(o - oval(188, 61, 11.6, 11.6), '6b6276'); l.put(oval(188, 61, 6, 6) - oval(188, 61, 4.8, 4.8), '6b6276')
    elif kind == 'folds':                                                   # seven times
        for i, x in enumerate((28, 55, 83, 111, 138, 166, 194)): l.put(box(x, 4, 1, h - 8), 'b89470' if i % 2 else 'fffdf0'); l.put(box(x + 1, 4, 1, h - 8), 'fffdf0' if i % 2 else 'd8b88c')
        l.put(box(4, 42, w - 8, 1), 'b89470'); l.put(box(4, 43, w - 8, 1), 'fffdf0')
    elif kind == 'goose':                                                   # she has read it
        for x, y, a in ((150, 71, 74), (172, 58, 62), (196, 66, 82), (213, 50, 64)):
            for t in (-34, 0, 34): l.put(brush(turn([(0, 4), (t * .11, -3), (t * .2, -8)], a, (x, y)), 2.4, 1.8, 1.4), INKS['mud'])
            l.put(fill(turn([(0, 4), (-5.4, -5), (5.4, -5)], a, (x, y))), 'b98a66'); l.put(stroke(turn([(0, 4), (0, -8)], a, (x, y))) | stroke(turn([(0, 4), (-6.4, -7)], a, (x, y))) | stroke(turn([(0, 4), (6.4, -7)], a, (x, y))), INKS['mud'])
    im = soaked(l.image()); out = Image.new('RGBA', LETTER); out.paste(im.crop((0, 0, 100, h)), (0, 0)); out.paste(im.crop((100 + WIDER, 0, w, h)), (100, 0)); return out


SOAKS = {'5a6488': 34, '5a6489': 96, 'e9c67c': 190, 'f4dc9c': 150, 'c99a55': 200, '9a5f3c': 200, 'b98a5c': 150}


def soaked(im):
    """What the paper drank shows the paper through it."""
    d = im.load(); thin = {rgb(c): a for c, a in SOAKS.items()}
    for y in range(im.height):
        for x in range(im.width):
            if d[x, y][3] and d[x, y][:3] in thin: d[x, y] = d[x, y][:3] + (thin[d[x, y][:3]],)
    return im


def thumb(l, x, y, r, a, c, pale):
    """A fingertip, its lines and all."""
    o = fill(turn([(0, -r * 1.3), (r, -r * .5), (r * .9, r * .7), (0, r * 1.2), (-r * .9, r * .7), (-r, -r * .5)], a, (x, y))); l.put(o, c)
    for k in (-.7, -.1, .5): l.put(stroke(turn([(-r * .7, r * (k + .3)), (0, r * k), (r * .7, r * (k + .3))], a, (x, y))) & o, pale)


STAMPS = {  # each place's, the same size: its ground, its border, and what is on it
    'bell': ('b4483f', 'f0c655', '....gg....\n...gaag...\n..gaaaag..\n..gaaaag..\n..gaaaag..\n..gaaaag..\n.gaaaaaag.\ngaaaaaaaag\ngggggggggg\n....gg....', {'a': 'f6d77a', 'g': 'a86a34'}),
    'fish': ('2f6c86', 'd8ecec', '....aaaa....\n..aaaaaaaa.b\n.aaaaaaaaabb\naekaaaaaabbb\naaaaaaaaaabb\n.aaaaaaaa..b\n...aaaa.....', {'a': 'dcf0ec', 'b': '9cc8cc', 'k': '1c3a55', 'e': 'ffffff'}),
    'pick': ('5d5672', 'd9cfd8', '..aaaaaaa..\n.aab.w.baa.\naa...w...aa\na....w....a\n.....w.....\n.....w.....\n.....w.....\n.....w.....\n.....w.....', {'a': 'e6e2ea', 'b': 'b4b0c4', 'w': 'd09a62'}),
    'tower': ('6f7c5e', 'eae4c8', 'a.aa.aa.a\naaaaaaaab\n.aaaaaab.\n.aaakaab.\n.aaakaab.\n.aaaaaab.\n.aaaaaab.\n.aakkkab.\n.aakkkab.\naaakkkaab', {'a': 'e6e0cc', 'b': 'b0aa98', 'k': '45503e'}),
    'flake': ('4f7db0', 'f2fbff', '....a....\n.a..a..a.\n..a.a.a..\n...aaa...\naaaaaaaaa\n...aaa...\n..a.a.a..\n.a..a..a.\n....a....', {'a': 'fbffff'}),
    'reed': ('4c6f49', 'dfe0a4', '..b....b..\n..b....b..\n..b.c..b..\n..b.c..b..\n..a.b..a..\na.a.a..a.a\n.aa.a.aa..\n..a.a.a...\n..aaaaa...\n...aaa....', {'a': 'c9d08c', 'b': '8a5a3a', 'c': '8a5a3a'}),
    'far': ('6c2f58', 'f4c65e', '.....g.....\n....ggg....\n..g.gag.g..\n.ggggaggggg\n.gaagaagaag\n.gakgakgakg\n.gaagaagaag\n.gakgkkgakg\n.gaagkkgaag\n.gggggggggg', {'g': 'f4c65e', 'a': 'ffe9a8', 'k': '4a1f40'}),
}


def stamp(kind):
    w, h = 26, 29; l = Layer(w, h)
    if kind == 'goose':                                                     # he hadn't one, so he drew one
        m = poly((2, 3), (24, 2), (23, 27), (3, 26)); l.ink(m, 'fff8e6', 'c0a07c')
        l.put(stroke([(6, 20), (9, 23), (17, 23), (20, 19), (16, 16), (12, 17), (11, 9), (8, 6), (6, 8), (8, 10)]) | stroke([(6, 20), (9, 17), (12, 17)]), '3d6fae'); l.put(stroke([(6, 8), (3, 9), (6, 10)]), 'e0782e'); l.put(stroke([(11, 23), (11, 25)]) | stroke([(15, 23), (15, 25)]), 'e0782e'); l.put({(9, 7)}, '23121f'); return l.image()
    ground, trim, rows, pal = STAMPS[kind]; m = box(2, 2, 22, 25); teeth = {(x, y) for x, y in m if (x in (2, 23) and y % 3 == 1) or (y in (2, 26) and x % 3 == 1)}
    l.put(shift(m, 1, 1), 'b89a7c'); l.put(m, 'fff8e6'); l.put(teeth, 'e2c9a0'); i = box(4, 4, 18, 21); l.put(i, trim); l.put(box(5, 5, 16, 19), ground); l.put(box(5, 5, 16, 1) | box(5, 5, 1, 19), mix(ground, '1c1228', .35)); l.put({q for q in box(6, 6, 15, 18) if (q[0] + q[1]) < 17}, mix(ground, 'ffffff', .1))
    r = rows.split('\n'); l.stamp(13 - max(map(len, r)) // 2, 14 - len(r) // 2, rows, pal); return l.image()


def postmark():
    l = Layer(44, 26); c = '5a4a6a'; keep = lambda m: {q for q in m if noise(q[0] / 2.4, q[1] / 2.4, 12) > .26}
    l.put(keep(oval(13, 13, 11, 11) - oval(13, 13, 9.8, 9.8)), c); l.put(keep(box(5, 10, 17, 1) | box(5, 16, 17, 1)), c)
    for x, h in ((7, 3), (10, 3), (13, 3), (16, 3), (19, 3)): l.put(keep(box(x, 12, 1, h)), c)                                            # a day nobody can read
    for y in (6, 11, 16, 21): l.put(keep({(x, round(y + math.sin(x / 2.6) * 1.3)) for x in range(25, 43)}), c)
    return l.image()


def small(kind):
    """The same letter once it is in its hole, leaning as the last one did."""
    out = []
    for i, deg in enumerate((-9, 6, -3)):
        l = Layer(34, 22); R = PAPERS[kind]; e = poly(*turn([(-13, -7), (13, -7), (13, 8), (-13, 8)], deg, (17, 11))); l.ink(e, R[1], LINE); l.put(edge(e, 0, -1) | edge(e, -1, 0), R[0]); l.put(edge(e, 0, 1) | edge(e, 1, 0), R[3])
        for j, k in ((-1, 9), (3, 5)): l.put(stroke(turn([(-9, j), (-9 + k, j)], deg, (17, 11))) & e, R[4])
        s = poly(*turn([(6, -5), (11, -5), (11, 0), (6, 0)], deg, (17, 11))); l.put(s, ('b4483f', '2f6c86', '4c6f49')[i]); out.append(l.image())
    return out


def chosen():
    """The hole one is thinking of: a lit frame, and a red ribbon from its corner."""
    w, h = INNER[0] + 8, INNER[1] + 8; l = Layer(w, h); inner = box(4, 4, w - 8, h - 8)
    a, b = grown(inner, 1), box(1, 1, w - 2, h - 2); l.put(b - inner, 'f4c65e'); l.put(a - inner, '8a4a34'); l.put(box(0, 0, w, h) - b, LINE); l.put({q for q in b - a if q[0] < 3 or q[1] < 3}, 'fff0b4'); l.put({q for q in b - a if q[0] > w - 4 or q[1] > h - 4}, 'c98a3c')
    return l.image()


def ready():
    """The sack as it waits by the post box, and what sticks out of it."""
    l = Layer(24, 26)
    for x, y, deg, k in ((9, 8, -20, 'cream'), (15, 7, 16, 'blue')): e = poly(*turn([(-4, -4), (4, -4), (4, 6), (-4, 6)], deg, (x, y))); l.ink(e, PAPERS[k][1], LINE); l.put(edge(e, -1, 0) | edge(e, 0, -1), PAPERS[k][0]); l.put(stroke(turn([(-2, -1), (2, -1)], deg, (x, y))) & e, PAPERS[k][4])
    m = fill([(3, 24), (2, 18), (4, 13), (7, 10), (12, 9.4), (17, 10), (20, 13), (21.6, 18), (21, 24), (12, 25)]); l.ink(m, CLOTH[2], LINE); light = ball(11, 18, 12, 10, (-.55, -.62, .56)); l.tone(m, CLOTH, lambda x, y: 2.9 - light(x, y) * 2.3 + (x % 5 == 3 and y < 16) * .9); l.tidy(m)
    l.put(box(5, 11, 14, 1) & m, '93404a'); l.put(box(6, 12, 12, 1) & m, '6f2a3e'); l.stamp(8, 16, 'aaaaaaa\na.a.a.a\na..a..a\naaaaaaa', {'a': '93404a'}); return l.image()


def pieces():
    out = {'pip': ([pip(*q) for q in (('calm', 'calm'), ('side', 'set'), ('glad', 'smile'), ('shut', 'set'), ('up', 'down'))], (0, 63)), 'sack': ([sack(i) for i in range(4)], (0, 91)),
           'dove': ([dove(0), dove(1), dove(2), dove(0, 1)], (22, 38)), 'you': ([bag()], (0, 0)), 'chosen': ([chosen()], (4, 4)), 'postmark': ([postmark()], (0, 0)), 'ready': ([ready()], (12, 25))}
    for k in PAPERS: out['paper_' + k] = ([paper(k)], (0, 0)); out['small_' + k] = (small(k), (17, 20))
    for k in 'flour soot ring paw drops cheese blot thread petal wax feather coin folds goose'.split(): out['mark_' + k] = ([mark(k)], (0, 0))
    for k in (*STAMPS, 'goose'): out['stamp_' + k] = ([stamp(k)], (0, 0))
    return out


if __name__ == '__main__':
    folder = sys.argv[1] if len(sys.argv) > 1 else WORLD
    room().image().convert('RGB').save(os.path.join(folder, 'hands_post_room.png'), optimize=True)
    pack('hands_post', pieces(), folder)

"""Picture 3b: Maren, last in the line, at twenty; and the backs of her friends. `python maren.py` paints it into 3b/."""
from paint import *
from people import C as WEAR
from rooftops import mount, leave, only
import road
K = 1.92; AT = (152, 112)
S = ['fff0cc', 'fdcf9a', 'f0a87c', 'cc7c70', '985266', '643a5c']; HAIR = ['ffc47a', 'd07e48', '9a5238', '6e3638', '4a2638', '321c32']; LIL = ['f8e0f4', 'c4a4ea', '9a7cd0', '7458aa', '523e82', '382c5c']; WOOL = ['fff8e4', 'ecdcd2', 'bca8be', '8a769e']
T = lambda *q: [(AT[0] + x * K, AT[1] + y * K, *r) for x, y, *r in q]
def b(*q, w): return brush(T(*q), *(v * K for v in w))
def bust(p, mood=1.0, lid=0.0, wind=0.0, look=0):
    """`mood` 1 smiles, 0 does not; `lid` 1 is shut; `look` moves her eyes."""
    # five bowls, tied to her pack
    pk = p.cel(fill(T((-40, 30), (-30, 25), (-14, 26), (-10, 86, 1), (-42, 86, 1))), WEAR['hide'], (1, -1), 3); p.put(b((-41, 40), (-28, 38), (-14, 40), w=(1.6, 1.6, 1.6)), WEAR['hide'][3], pk)
    for i in range(5):
        y = 25 - i * 3.6; bo = fill(T((-37 + i * .4, y - 4.4), (-17 - i * .3, y - 5.2), (-19, y + .6), (-24, y + 2), (-31, y + 2.2), (-35, y + .6))); p.cel(bo, WEAR['wood'], (1, -1), 2); p.put(edge(bo, 0, -1), WEAR['wood'][0])
    st = p.part(b((-33.4, 27), (-35, 46), (-34, 86), w=(2.6, 2.6, 2.6)), WEAR['hide'][2]); p.put(edge(st, 1, 0), WEAR['hide'][0]); k = p.part(box(*(math.floor(v) for v in T((-37, 48))[0]), 8, 7), WEAR['brass'][1]); p.put(edge(k, 0, -1) | edge(k, 1, 0), WEAR['brass'][0]); x, y = map(math.floor, T((-35.8, 49.2))[0]); p.put(box(x, y, 4, 3), WEAR['hide'][3]); p.put({(math.floor(a), math.floor(c)) for a, c in T(*((-29.4 + i * .1, 30 + i * 3.4) for i in range(16)))}, WEAR['hide'][0], pk)
    bo = p.part(oval(*T((-27, 5.8))[0], 10 * K, 2.2 * K), WEAR['wood'][1]); p.put(oval(*T((-27, 6.1))[0], 8.6 * K, 1.5 * K), WEAR['wood'][3]); p.put(edge(bo, 0, -1), WEAR['wood'][0]); p.put({k for k in oval(*T((-27, 6.1))[0], 8.6 * K, 1.5 * K) if k[0] > T((-23, 0))[0][0]}, WEAR['wood'][2])
    x, y = T((-39.4, 37))[0]; p.ink(oval(x - 4, y + 5, 5, 5) - oval(x - 4, y + 5, 2.6, 2.8), WEAR['steel'][2]); c = p.ink(fill([(x - 3, y, 1), (x + 9, y, 1), (x + 8.4, y + 12), (x + 3, y + 13.4), (x - 2.4, y + 12)]), WEAR['steel'][1]); p.put({q for q in c if q[0] < x + 1.5}, WEAR['steel'][2]); p.put(edge(c, 1, 0) | edge(c, 0, -1), WEAR['steel'][0]); p.put({(math.floor(x + 4), math.floor(y + 5)), (math.floor(x + 5), math.floor(y + 6))}, WEAR['steel'][3])
    # shawl and shoulders
    bk = p.part(fill(T((-10, 20), (-22, 25), (-31, 34), (-35, 86, 1), (30, 86, 1), (28, 42), (22, 29), (9, 21))), LIL[3])
    bl = p.part(fill(T((-6, 19), (7, 19), (9, 30), (5, 46, 1), (-3, 34))), WOOL[1]); p.put(fill(T((-6, 19), (0, 22), (1, 36), (-3, 34))), WOOL[2], bl); p.put(stroke(T((2, 24), (3, 40))), WOOL[3], bl)
    # neck
    n = p.part(fill(T((-6, 9), (5, 14), (6, 20), (8, 23), (1, 27), (-7, 21))), S[3]); p.put(fill(T((2, 14), (6, 15), (7, 22), (3, 25), (2, 20))), S[2], n); p.put(b((5.6, 16), (6.2, 20), (7.4, 23), w=(.6, 1, .6)), S[1], n); p.put(fill(T((-8, 8), (4, 15), (6, 18), (-2, 17.6), (-8, 15))), S[4], n)
    # the face: the sun has it from the right
    f = p.part(fill(T((-9, -9), (-10.6, -1), (-9.4, 6), (-5.6, 11.6), (-.6, 15.3), (3.6, 17), (6.6, 16.2), (9, 12.6), (11.2, 8), (12, 4), (10.8, .2), (11.8, -4.4), (11.2, -12), (4, -17), (-4, -15))), S[2], S[5])
    for x, y in f:
        u, v = (x + .5 - AT[0]) / K, (y + .5 - AT[1]) / K; d = (u - 1.5) * .105 - abs(v - 2) * .012 - max(0, v - 9) * .05 + (noise(x / 5, y / 3, 2) - .5) * .1; p.px[x, y] = S[1 if d > .02 else 2 if d > -.62 else 3 if d > -1.02 else 4]
    p.tidy(f); p.put(b((3, 5), (1.2, 7.6), (-1, 9.8), w=(1, 4, 1.6)), S[2], f); p.put(b((7.4, 5.4), (8.6, 5.2), (9.8, 5), w=(1, 2.2, 1)), S[0], f); p.put(b((-4, 6), (-1.6, 6.4), (.6, 6), w=(1, 2.4, 1)), 'f59880', f); p.put(b((8.4, 7), (9.4, 7), w=(1, 1.4, 1)), 'f8a688', f)
    p.put(fill(T((5, -13), (9, -12), (11, -8), (9.4, -6), (5.6, -8))), S[0], f)  # her forehead
    # eyes: violet, wide, on them
    for cx, w, far in ((-.4, 3.5, 0), (7.7, 2.3, 1)):
        y0 = 1.5 - .25 * far; p.put(fill(T((cx - w - .4, y0 - 1.8), (cx, y0 - 3.6), (cx + w, y0 - 2.2), (cx + w, y0), (cx - w, y0))), S[3], f)
        if lid < .9:
            h = 2.3 * (1 - lid); wh = fill(T((cx - w, y0 + .4), (cx - w * .4, y0 - h), (cx + w * .5, y0 - h), (cx + w, y0), (cx + w * .5, y0 + 1.7), (cx - w * .4, y0 + 1.8))); p.put(wh, 'fff6ea', f); p.put(edge(wh, 0, -1), 'd8b4c4')
            i = oval(*T((cx + .75 + look - far * .3, y0 - .35))[0], 2.05 * K - far * .7, 2.35 * K) & wh; p.put(i, '7a56b4'); p.put({q for q in i if q[1] < T((0, y0 - .6))[0][1]}, '4c327e'); p.put(oval(*T((cx + .8 + look - far * .3, y0 - .3))[0], .95 * K, 1.2 * K) & i, '1e1230'); g = T((cx + 1.7 + look - far * .4, y0 - 1.5))[0]; p.put({(math.floor(g[0]) + a, math.floor(g[1]) + c) for a in (0, 1) for c in (0, 1)}, 'fffdf4', wh); p.put({(math.floor(g[0]) - 3, math.floor(g[1]) + 5)}, 'c8a4ec', i)
        top = y0 - 2.5 * (1 - lid) + 1.6 * lid; p.put(b((cx - w - .5, y0 + .3 + lid), (cx - .2, top - .3 + lid * 1.2), (cx + w + .3, y0 - .5 + lid), w=(.9, 1.25, .8)), DARK, f)
        if not far: p.put(b((cx - w - .3, y0 + .4 + lid), (cx - w - 1.5, y0 - .7 + lid), w=(.9, .7, .4)), DARK, f)
        p.put(stroke(T((cx - w * .7, y0 + 2.5), (cx, y0 + 2.9), (cx + w * .6, y0 + 2.4))), S[3], f)
    up = .5 * mood; p.put(b((-4.6, -3.4 - up * .4), (-1, -5.9 - up), (3.6, -4.4 - up * .4), w=(.8, 1.35, .9)), HAIR[3], f); p.put(b((6, -4.4 - up * .4), (8.4, -5.5 - up), (10.6, -4 - up * .4), w=(.9, 1.2, .6)), HAIR[3], f)
    # nose
    p.put(b((4.7, -1.4), (4.9, 3), (5.4, 6.4), w=(.8, 1.3, 1.6)), S[3], f); p.put(b((6.4, .4), (7.1, 4), (7.7, 6.8), w=(1, 1.4, 2.2)), S[0], f); p.put(stroke(T((5, 8.1), (6.4, 8.9), (8.2, 8.5), (8.9, 7.4))), S[4], f); p.put(b((5.2, 8.2), (5.7, 8.4), w=(.8, .8, .8)), S[4], f)
    for x, y in ((1.6, 5), (3, 6.4), (-.4, 4.9), (8.6, 4.2), (4.2, 4.4), (.6, 7.4), (9.6, 5.8)): p.put({tuple(map(math.floor, T((x, y))[0]))}, 'd4826a', f)  # freckles
    # mouth
    m = mood; p.put(stroke(T((1.7 - m * .6, 11.9 - m * 1.1 + .4), (3.4, 12.4 + m * .35), (6, 12.2 + m * .35), (8.9, 11.7 - m * .7 + .3))), '7e2f48', f); p.put(b((3.6, 12.2 + m * .3), (6, 11.7 + m * .2), (7.8, 11.8), w=(.4, .8, .4)), 'c25a62', f); p.put(b((3.6, 13.6 + m * .3), (5.6, 13.9 + m * .3), (7.4, 13.4), w=(.4, 1.3, .4)), 'e2796e', f); p.put(stroke(T((4.6, 15), (6.4, 14.8))), S[3], f)
    if m > .5: p.put({tuple(map(math.floor, T((.7, 10.9))[0])), tuple(map(math.floor, T((.4, 10.2))[0]))}, S[3], f)
    p.put({q for q in edge(f, 1, 0) if q[1] > T((0, -10))[0][1]}, 'fff6d2')
    q = [(-7, 3, 1), (-12, -7), (-17, -17), (-19, -27), (-18.4, -33, 1), (-13.6, -26), (-10, -16), (-7.6, -6)]
    # her hair: parted over the far eye, drawn back into the braid
    hl = [(-8.8, 7), (-9.6, 1), (-8.4, -4.4), (-5, -8.8), (.6, -12), (5.6, -14.6, 1), (8.4, -12.6), (10.8, -9), (12, -4, 1)]
    h = p.part(fill(T((12, -4, 1), (13, -9), (12, -15), (8, -20.6), (1, -23.4), (-7.4, -21.8), (-13.8, -15.4), (-16.4, -6), (-15.8, 3), (-13.2, 9.6), (-10.4, 13, 1), *hl[:-1])), HAIR[2], HAIR[5]); p.put({k for k in shift(near(h), 0, 1) & f if k not in h}, S[3]); p.put(near(h) & f, HAIR[4])
    p.put(fill(T((-9, -20.6), (-13.8, -15.4), (-16.4, -6), (-15.8, 3), (-13.2, 9.6), (-10.4, 13, 1), (-10.4, 5), (-12.6, -2), (-11, -11))), HAIR[3], h)
    for q_, w, c in (([(5.6, -16.6), (-1, -14.6), (-7, -9.6), (-10.4, -1), (-10.6, 8)], (.8, 2.8, 1), 1), ([(6, -19), (-2, -18), (-9, -11.4), (-12.2, -1)], (.8, 3, .6), 1), ([(6, -20.4), (-2, -20.6), (-9, -15.6)], (.6, 1.7, .4), 0), ([(4.6, -16), (-2, -13.2), (-7.4, -7.6)], (.5, 1.2, .4), 0), ([(5.4, -17.8), (-2, -16.4), (-8.4, -10.6), (-11.6, -1), (-11.8, 8)], (.4, 1.1, .5), 3), ([(3, -21.8), (-6, -20), (-12, -12), (-14.2, 0)], (.4, 1.1, .5), 4), ([(-9, -4), (-11, 3), (-11, 10)], (.4, 1, .5), 4), ([(6.4, -18), (10, -15.4), (12, -10), (12.2, -6)], (.6, 2.4, .5), 1), ([(6.6, -16), (9.6, -13.4), (11.2, -9.6)], (.4, 1.2, .4), 0), ([(5.8, -15.2), (6, -18), (5, -21)], (.9, .7, .4), 4)): p.put(b(*q_, w=w), HAIR[c], h)
    p.put({k for k in h if (k[0] + 1, k[1]) not in h and (k[0] + 1, k[1]) not in f and k[0] > T((4, 0))[0][0]} | {k for k in edge(h, 0, -1) if k[0] > T((-1, 0))[0][0]}, 'ffe4a8')
    # the quill
    v = p.part(fill(T(*q)), 'e0ab66', INK); p.put(fill(T((-6, 2, 1), (-12, -7), (-17, -17), (-19, -27), (-18.4, -33, 1), (-15.6, -22), (-11, -11))), 'b8743c', v); p.put(edge(v, 1, 0), 'ffe2a0')
    for a_, c_ in (((-13, -9), (-11, -12)), ((-16, -17), (-14, -20)), ((-10, -9), (-9, -7)), ((-17, -23), (-18.6, -21)), ((-14, -14), (-16, -12))): p.put(stroke(T(a_, c_)), '6d3a26', v)
    p.put(stroke(T((-6, 2), (-12, -10), (-18, -31))), 'fff0c8', v)  # the one she will still be wearing at seventy
    p.part(b((-9.4, -6), (-8.2, 0), (-9.4, 6.6), w=(2, 2.6, 1)), HAIR[1], HAIR[4])  # and a lock over it
    # stray hair in the wind
    for q_ in ([(-8.8, 5), (-7.4 - wind * .6, 10), (-9.4 - wind * 1.8, 15)], [(5.6, -15), (3 - wind, -10.4), (-.6 - wind * 2.4, -8.6 + wind)], [(-1, -23), (-7 - wind, -26 + wind), (-13 - wind * 2, -25 + wind * 2)]): p.put(brush(T(*q_), 2, 1.7, 1), HAIR[1]); p.put(stroke(T(*q_)), HAIR[0])
    # the shawl, crossed, and her hand holding it shut
    l = p.part(fill(T((-8.6, 17), (-18, 22), (-28, 30), (-35, 86, 1), (6, 86, 1), (8, 44), (0, 32), (-5, 22))), LIL[2]); r_ = p.part(fill(T((7.4, 18), (16, 23), (25, 31), (31, 86, 1), (-6, 86, 1), (4, 44), (8, 32))), LIL[1])
    for q_, w, c in (([(-10, 19), (-22, 28), (-32, 56)], (1, 5, 3), 1), ([(-7, 21), (-4, 32), (4, 44)], (1, 2.4, 1), 4), ([(-16, 27), (-19, 46), (-15, 84)], (.6, 3, 3), 3), ([(-25, 34), (-28, 54), (-25, 84)], (.4, 2.4, 3), 3)): p.put(b(*q_, w=w), LIL[c], l)
    for q_, w, c in (([(9, 20), (19, 27), (27, 42)], (1, 3, 2), 0), ([(8, 24), (8, 36), (0, 50)], (.6, 2.4, 2), 3), ([(15, 28), (15, 40), (13, 48)], (.6, 2.6, 2.6), 2), ([(22, 33), (25, 50), (26, 80)], (.4, 2, 2.4), 2)): p.put(b(*q_, w=w), LIL[c], r_)
    for side, on, line, c in ((0, l, [(-8, 18), (-6, 25), (-1, 33), (5, 43)], (3, 1)), (1, r_, [(8.4, 19), (9.6, 26), (9.6, 33), (7, 40)], (2, 0))):
        way = curve(T(*line), False, 12); p.put(b(*line, w=(2.6, 2.6, 2.6)) & on, LIL[c[0]])
        for i in range(3, len(way) - 2, 5): x, y = map(math.floor, way[i]); p.put({(x, y - 1), (x - 1, y), (x + 1, y), (x, y + 1)}, LIL[c[1]], on)
    p.put({k for k in r_ - shift(r_, -1, 1) if k[0] > T((9, 0))[0][0]}, 'fff2dc')
    # the braid, over her shoulder
    line = [(-11, 9), (-15, 17), (-15.6 - wind * .6, 26), (-12.4 - wind * 1.4, 35), (-10.6 - wind * 2.2, 42)]; path = curve(T(*line), False, 30); br = brush(T(*line), 6.4 * K, 7 * K, 4 * K); p.part(br, HAIR[2], HAIR[5])
    for i in range(12):  # each turn of it a leaf, left over right
        u = (i + .5) / 12; x, y = path[int(u * (len(path) - 1))]; r = (3.1 - 1.1 * u) * K
        for s in ((-1, 1) if i % 2 else (1, -1)): lf = brush([(x + s * r * .95, y - r * .95), (x + s * r * .55, y - r * .1), (x - s * r * .2, y + r * .75)], 1, r * .92, 1) & (br | near(br)); p.put(near(lf) & br, HAIR[4]); p.put(lf, HAIR[1 if s > 0 else 2]); p.put(edge(lf, 1, -1), HAIR[0 if s > 0 else 1])
    x, y = path[-1]; tie = p.cel(oval(x, y, 3.6 * K, 2.2 * K), WEAR['red'], (1, -1), 1); p.cel(brush([(x, y + 3), (x - wind * 3, y + 12), (x - wind * 5 + 2, y + 24)], 5 * K, 5 * K, 1), HAIR[1:5], (1, -1), 2)
    hd = p.part(fill(T((-3, 40), (2, 36.4), (8, 37), (11, 41), (9.6, 46), (3, 48), (-2, 46))), S[2], S[5])
    for i, (a_, c_) in enumerate((((-1, 45.6), (6.4, 46.6)), ((-2.6, 43), (6, 43.6)), ((-2.6, 40.2), (6, 40.6)), ((-.8, 37.8), (6, 37.8)))): g = p.part(b(a_, ((a_[0] + c_[0]) / 2, (a_[1] + c_[1]) / 2 - .6), c_, w=(2.9, 3.1, 3)), S[1], S[4]); p.put(b((a_[0] + .4, a_[1] - .7), (c_[0], c_[1] - .8), w=(.4, .9, .5)), S[0], g)
    cu = p.part(fill(T((9, 36), (15, 39), (22, 48), (24, 86, 1), (3, 86, 1), (6.4, 66), (8.6, 47))), LIL[1]); p.put(b((10, 38), (17, 45), (23, 62), w=(1, 2, 1)), LIL[0], cu); p.put(b((9, 45), (12, 56), (12, 80), w=(1, 3, 3)), LIL[3], cu)
DARK = '34182e'

# ---------------------------------------------------------------- the others, already some way up
def small(p, x, y, who, t):
    """One of the four from behind, his feet at (x, y)."""
    s = math.sin(2 * math.pi * t); up = abs(math.cos(2 * math.pi * t)) > .7; W_ = WEAR; c = W_['coat'] if who != 'tam' else W_['navy']; tall = {'oskar': 46, 'liane': 41, 'morvax': 36, 'tam': 29}[who]; y0 = y; y = y - up; hip = y - tall * .36
    for q, col in ((-s, c[3]), (s, c[2])): p.ink(brush([(x, hip), (x + q * 2.6 + 1, (hip + y0) / 2), (x + q * 5, y0 - 1)], 5 if who == 'oskar' else 3.6, 4 if who == 'oskar' else 3, 3), col); p.put(box(round(x + q * 5) - 2, y0 - 2, 5, 2), W_['boot'][2])
    A = lambda *q: [(x + a, y - b, *r) for a, b, *r in q]
    if who == 'oskar':
        m = p.ink(fill(A((-8, 34), (0, 37), (8, 34), (10, 20), (11, 9, 1), (4, 7), (-4, 9), (-13 - s, 6, 1), (-11, 22))), W_['red'][1]); p.put(m - shift(m, 3, 0), W_['red'][2]); p.put(brush(A((-2, 32), (-4, 20), (-5, 9)), .6, 1.6, 2) & m, W_['red'][3]); p.ink(oval(x + 1, y - 39, 5, 4.6), W_['steel'][2]); p.ink(box(round(x) - 6, y - 39, 14, 2), W_['steel'][1]); q = p.ink(brush(A((1, 44), (-5, 47), (-11, 44 + s)), 3, 3.6, 1), W_['red'][1])
    elif who == 'liane':
        m = p.ink(fill(A((-5, 31), (0, 33), (5, 31), (5, 20), (8, 9, 1), (-8, 9, 1), (-5, 20))), W_['blue'][1]); p.put(m - shift(m, 2, 0), W_['blue'][2]); p.ink(brush(A((-4, 31), (-10, 30 + s), (-16, 27 + s * 2)), 2.6, 3, 2), W_['wool'][1]); p.ink(oval(x + 1, y - 36, 3.8, 4), W_['copper'][1]); p.ink(oval(x - 3, y - 40, 2.8, 2.6), W_['copper'][1])
        p.ink(box(round(x) + 9, y - 52, 1, 52), W_['wood'][1]); p.put(box(round(x) + 10, y - 53, 4, 1), W_['iron'][2]); L = p.ink(box(round(x) + 12, y - 51, 5, 7), 'ffd25e'); p.put(box(round(x) + 13, y - 50, 3, 5), 'fffbe0'); p.put(box(round(x) + 12, y - 51, 5, 1) | box(round(x) + 12, y - 45, 5, 1), W_['brass'][2]); p.ink(brush(A((3, 28), (9, 25)), 3.4, 3, 2.6), W_['blue'][1])
    elif who == 'morvax':
        m = p.ink(fill(A((-8, 27), (0, 29), (8, 27), (9, 16), (8, 9, 1), (-8, 9, 1), (-9, 16))), W_['coat'][1]); p.put(m - shift(m, 3, 0), W_['coat'][2]); p.put(brush(A((-6, 27), (2, 18), (7, 10)), 2, 2, 2) & m, W_['strap'][1]); p.ink(oval(x + 1, y - 32, 4.4, 4.6), W_['black'][1]); p.ink(brush(A((-2, 34), (-7, 32), (-8 - s, 27)), 2.6, 3, 1), W_['black'][2]); p.ink(brush(A((8, 22), (-6, 34)), 2, 2, 2), W_['wood'][1]); h = p.ink(poly(*turn([(-4, -6), (4, -6), (4, 6), (-4, 6)], -42, (x - 8, y - 36))), W_['iron'][1]); p.put(edge(h, 0, -1), W_['steel'][1])
    else:
        p.ink(oval(x + 3, y - 25, 6, 5.4), W_['curl'][1]); p.put({q for q in oval(x + 3, y - 25, 6, 5.4) if (q[0] + q[1] * 2) % 5 == 0}, W_['curl'][2]); m = p.ink(oval(x - 1, y - 14, 9, 8.4), W_['iron'][1]); p.put(m - shift(m, 2, -2), W_['iron'][2]); p.ink(box(round(x) - 10, y - 22, 19, 2), W_['iron'][1]); p.put(box(round(x) - 8, y - 15, 15, 1), W_['hide'][1]); k = p.ink(brush(A((8, 18), (13, 24), (14, 31 + s)), 2.6, 2.4, 2), W_['wool'][1]); p.ink(oval(x + 14.5, y - 34 - s, 2.6, 2), W_['iron'][1])
def friends(t):
    p = Pic(148, 80); [small(p, x + 5, y + 13, who, t + d) for x, y, who, d in ((14, 64, 'morvax', .1), (48, 58, 'tam', .4), (82, 52, 'oskar', .7), (116, 45, 'liane', 0))]; whole = set(p.px); e = [q for q in whole if (q[0] + 1, q[1]) not in whole]
    inner = {q for q in whole if (q[0] + 1, q[1]) in whole and (q[0] + 2, q[1]) not in whole and p.px[q] != INK}; p.put(inner, 'ffe2a4'); return p

RED = {**road.C, 'sky': '221f52 2f2664 442f78 5f3a84 7e4488 a04f8a c45e84 de7476 f29068 fcb06a ffcf82 ffe8ac'.split(), 'rock': 'ffb884 ea8874 b9627a 8a4a7a 663c74 4a3069 372a5f 2a2554'.split(), 'snow': 'ffe8c0 ffc198 f0948e bf7098 8e5c9e 6b5096 52478c'.split()}
def sky():
    p = Pic(); sx, sy = 344, 128; every = box(0, 0, W, H)
    f = lambda x, y: min(8.6, (max(0, y + 2) / 150) ** 1.2 * 8) * (1 - .22 * min(1, abs(x - sx) / 360)) + 3.6 * math.exp(-((x - sx) / 110) ** 2 - ((y - sy) / 40) ** 2) + (noise(x / 46, y / 3, 13) - .5) * 1.2
    p.tone(every, RED['sky'], f); p.runs(every, 9); road.bank(p, [(230, 66, 26, 8), (256, 58, 22, 12), (282, 52, 20, 14), (306, 59, 20, 11), (330, 66, 24, 7), (262, 68, 50, 6), (292, 46, 12, 8)], ['ffdc98', 'f8a276', 'd06c80', '8f4a8a', '62387e'], (.35, .9), 5); road.bank(p, [(20, 88, 40, 8), (54, 80, 24, 11), (0, 76, 26, 12), (84, 90, 26, 6)], ['ffc78c', 'e88a78', 'b85c84', '7e4488', '583580'], (.6, .8), 7)
    for i in range(46): x, y = int(rnd(i, 1, 5) * W), int(rnd(i, 2, 5) ** 1.6 * 56); p.put({(x, y)}, 'e8c8e0' if i % 4 == 0 else '8a78b8')
    for x, y, w in ((180, 96, 120), (360, 34, 110), (120, 30, 130), (400, 84, 90)): p.put(box(x, y, w, 1) | box(x + 12, y + 1, w - 30, 1), 'e27c78'); p.put(box(x + 26, y + 1, w - 60, 1), 'fcb06a')
    return p
def far():
    p = Pic(); a = under([(0, 150), (40, 140), (90, 148), (140, 136), (190, 146), (240, 138), (300, 150), (480, 150)], 0, W, 230); p.tone(a, RED['hill'], lambda x, y: 2.2 + (y - 138) * .03, 1.4, (18, 3), 4); p.runs(a, 6); p.put({q for q in edge(a, 0, -1) if noise(q[0] / 9, 1, 3) > .4}, RED['hill'][1])
    mount(p, 402, 44, 1.62, RED, 124, -1, 240, 110, .9, ('b8708e', .3)); b_ = under([(0, 172), (120, 168), (240, 172), (360, 166), (480, 170)]); q = {(x, y) for x, y in b_ if y > 184 or noise(x / 34, y / 2.2, 6) * 1.6 > 1.5 - (y - 164) / 14}; p.tone(q, ['e09a88', 'c07a88', '986490', '745290', '583f7c', '43326a'], lambda x, y: .3 + (y - 168) * .066, 1.4, (28, 2), 6); p.runs(b_, 9); return p
UP = [(0, 290), (90, 276), (170, 246), (230, 216), (300, 199), (380, 182), (440, 168), (480, 158)]
def slope():
    p = Pic(); P = RED['path']; ys = heights(UP); a = under(UP); p.tone(a, P, lambda x, y: (.3 if y - ys.get(x, 200) < 1.4 else 1.4 + (y - ys.get(x, 200)) * .11), 1.8, (12, 1.8), 9); p.runs(a, 4)
    for i in range(44): x = 190 + rnd(i, 1, 2) * 290; y = ys.get(int(x), 190) + 4 + rnd(i, 2, 2) * 50; w = 2 + rnd(i, 3, 2) * 5; s = oval(x, y, w, w * .55); p.put(shift(s, -2, 1), P[6], a); p.put(s, P[4]); p.put(edge(s, 0, -1) | edge(s, 1, 0), P[2])
    for i in range(34):
        x = 190 + rnd(i, 5, 2) * 290; y = ys.get(int(x), 190) + 1 + (i % 3) * 9
        for k in range(-2, 3): p.put(stroke([(x + k, y), (x + k * 1.6 - 1, y - 3 - rnd(i, k, 3) * 5)]), RED['grass'][1 if k > 0 else 3])
    for x, y, h in ((458, 172, 66), (474, 170, 50), (232, 214, 40), (246, 216, 30)): road.pine(p, x, y, h, ('ffb070', '54386a', '3a2c58'))
    return p
def close():
    """The one who came home. She does not know it yet."""
    out = HERE + '/3b/'; os.makedirs(out, exist_ok=True); base = Pic(); bust(base, 1, 0, 0); S = []
    def add(name, sh, frames, at, over, **k): save(sh, out + name + '.png'); S.append({'file': name + '.png', 'frames': frames, 'at': list(at), 'depth': D[over], 'over': over, **k})
    D = (.04, .1, .45, .85, 1)
    add('friends', sheet([friends(i / 8) for i in range(8)]), 8, (245, 128), 2, fps=5.5, path=[[245, 128, 0], [281, 119, 5.05]])
    def seen(**k): p = Pic(); bust(p, **{'mood': 1, 'lid': 0, 'wind': 0, **k}); return only(base, p, 84, 40, 130, 190)
    windy = [seen(wind=.5 - .5 * math.cos(2 * math.pi * i / 6)) for i in range(6)]
    add('wind', sheet(windy), 6, (84, 40), 3, fps=5)
    face = [seen(lid=1), seen(lid=.5, mood=.8), seen(mood=.6), seen(mood=.3), seen(mood=0, look=.4)]
    add('face', sheet(face), 5, (84, 40), 3, on=1.7, beat=[.1, .07, .5, .4, 9])
    front = Pic(); line = [(0, 248), (90, 256), (200, 258), (320, 250), (420, 236), (480, 226)]; a = under(line); front.put(a, '241a36'); road.blades(front, line, 150, 16, ('ffa468', '9a5060', '3a2646', '241a36'))
    leave('3b', [(sky(), D[0]), (far(), D[1]), (slope(), D[2]), (base, D[3]), (front, D[4])], {'camera': [[10, 10, 0], [30, 14, 5.05]], 'sheets': S, 'lights': []})
if __name__ == '__main__': close()

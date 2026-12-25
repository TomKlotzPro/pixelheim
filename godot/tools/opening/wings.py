"""Fafnyr awake, over the roofs: picture 7's. His colours are Painter 2's (fafnyr.py), with the fire under them."""
from paint import *
RED = 'ffd884 ff9e4c ea6238 bf3e36 922b38 6c2138 4c1a36 34142f 220e26'.split()
HORN = 'fff2c8 f4c98c c79468 8f6660 5d4458 3a2844'.split()
SKINW = 'ffc060 f48a3e d45a36 a83c3a 7c2c40 58213f 3e193a 2a1130'.split()
FIRE = 'fffdf0 fff0a0 ffd052 ff9c34 e85c2a a8322e 6c1e30'.split()

def tube(pts, *w):
    """A round length of something: each pixel's place along it, and its normal."""
    path = curve(pts, False, 20); n = len(path) - 1; out = {}
    for i, (x, y) in enumerate(path):
        t = i / n; k = t * (len(w) - 1); j = min(len(w) - 2, int(k)); r = (w[j] + (w[j + 1] - w[j]) * (k - j)) / 2
        for a in range(math.floor(x - r), math.ceil(x + r) + 1):
            for b in range(math.floor(y - r), math.ceil(y + r) + 1):
                d = math.hypot(a + .5 - x, b + .5 - y) / max(.5, r)
                if d <= 1 and (d < out.get((a, b), (0, 0, 0, 9))[3]): out[a, b] = (t, (a + .5 - x) / max(.5, r), (b + .5 - y) / max(.5, r), d)
    return out
def lit(v, L): return v[1] * L[0] + v[2] * L[1] + math.sqrt(max(0, 1 - v[1] ** 2 - v[2] ** 2)) * L[2]
BELOW = (-.35, .72, .6)  # the light: the town, burning
def round_(p, t, cols, L=BELOW, k=4.2, o=.6, line=INK, wave=.5, seed=0):
    m = set(t); p.put(near(m), line, set(p.px))
    for q, v in t.items(): p.put({q}, cols[max(0, min(len(cols) - 1, math.floor(o + (1 - lit(v, L)) * k + (noise(q[0] / 5, q[1] / 3, seed) - .5) * wave)))])
    p.tidy(m); return m

def wing(p, S, E, Wr, tips, root, seed=0):
    """An arm, a hand as long as a street, and the skin between its fingers with the fire behind it."""
    pts = [*tips, root]; sg = 1 if Wr[0] < S[0] else -1
    for i, (a, b) in enumerate(zip(pts, pts[1:])):
        o = Wr if i < len(pts) - 2 else Wr; mid = ((a[0] + b[0]) / 2 + (o[0] - (a[0] + b[0]) / 2) * .2, (a[1] + b[1]) / 2 + (o[1] - (a[1] + b[1]) / 2) * .26)
        shape = [(*o, 1), ((o[0] + a[0]) / 2, (o[1] + a[1]) / 2 - 2), (*a, 1), ((a[0] * 3 + b[0]) / 4 + (mid[0] - (a[0] + b[0]) / 2) * .8, (a[1] * 3 + b[1]) / 4 + (mid[1] - (a[1] + b[1]) / 2) * .8), mid, ((a[0] + b[0] * 3) / 4 + (mid[0] - (a[0] + b[0]) / 2) * .8, (a[1] + b[1] * 3) / 4 + (mid[1] - (a[1] + b[1]) / 2) * .8), (*b, 1)]
        if i == len(pts) - 2: shape += [(*S, 1), (*E, 1)]
        m = fill(shape); p.put(near(m), INK); A, B = math.atan2(a[1] - o[1], a[0] - o[0]), math.atan2(b[1] - o[1], b[0] - o[0])
        for x, y in m:
            r = math.hypot(x - o[0], y - o[1]); t = math.atan2(y - o[1], x - o[0]); da, db = abs((t - A + math.pi) % (2 * math.pi) - math.pi), abs((t - B + math.pi) % (2 * math.pi) - math.pi); u = da / max(.001, da + db)
            e = math.hypot(mid[0] - o[0], mid[1] - o[1]) * (1 + .3 * (2 * u - 1) ** 2); v = r / e; w = 6.6 - 5.2 * max(0, v) ** 2.1 - .9 * math.sin(u * math.pi) + 1.3 * (abs(u - .33) < .035 and v > .3) + (noise(x / 9, y / 6, seed + i) - .5) * 1.7
            p.put({(x, y)}, SKINW[max(0, min(7, math.floor(w)))])
        p.tidy(m)
    for i, a in enumerate(tips):  # the fingers
        c = ((Wr[0] + a[0]) / 2 - sg * 2, (Wr[1] + a[1]) / 2 - 5); b = brush([Wr, c, a], 5, 3.4, 1.4); p.put(b, RED[6]); p.put(edge(b, 0, 1), RED[3]); p.put(edge(b, 0, -1), RED[7])
    round_(p, tube([S, ((S[0] + E[0]) / 2, (S[1] + E[1]) / 2 - 3), E], 17, 15, 11), RED[1:], BELOW, 3.6, .8); round_(p, tube([E, ((E[0] + Wr[0]) / 2, (E[1] + Wr[1]) / 2 - 4), Wr], 11, 9, 7), RED[1:], BELOW, 3.6, .8)
    c = tube([(Wr[0], Wr[1] - 1), (Wr[0] - sg * 6, Wr[1] - 8), (Wr[0] - sg * 3, Wr[1] - 15)], 5, 4, 1); round_(p, c, HORN, BELOW, 3, .6, INK, 0)

def head(p, at, tilt=-6, K=1.2, jaw=-20):
    """In profile, looking left, and roaring."""
    T = lambda *q: turn([(a[0] * K, a[1] * K, *a[2:]) for a in q], tilt, at); J = lambda *q: T(*[(b[0] - 6, b[1] + 14) for b in turn([(a[0] + 6, a[1] - 14) for a in q], jaw, (0, 0))])
    o = lambda *q: T(q)[0]
    round_(p, tube(T((-4, -12), (12, -30), (34, -42), (58, -44)), 13 * K, 10 * K, 6 * K, 1.4), HORN[2:], BELOW, 3, .6)
    for a, b, c in (((12, -4), (28, -10), (42, -9)), ((14, 5), (31, 3), (47, 8)), ((12, 13), (28, 16), (42, 24)), ((6, 19), (18, 27), (28, 37))):
        f = fill(T((a[0], a[1] - 6), (b[0], b[1] - 4), (*c, 1), (b[0] - 3, b[1] + 5), (a[0], a[1] + 6))); p.part(f, RED[5]); p.put(brush(T((a[0], a[1] + 3), (b[0], b[1] + 2), c), 4, 3, 0), RED[3], f); p.put(edge(f, 0, 1), RED[1])
    # inside his mouth: a furnace with the door open
    c = o(-12, 17); mouth = fill([*T((-55, 9), (-40, 8), (-20, 10), (-2, 10, 1)), *J((-6, 22, 1), (-26, 20), (-44, 18), (-50, 16))]); p.part(mouth, FIRE[5])
    for q in mouth: d = math.hypot((q[0] - c[0]) / 1.5, q[1] - c[1]) / K; p.px[q] = FIRE[min(6, math.floor(d / 4.6 + (noise(q[0] / 3, q[1] / 2, 4) - .5)))]
    # the lower jaw
    j = fill(J((8, 10), (-8, 17), (-26, 18.6), (-42, 17), (-50, 12), (-54, 16), (-50, 22), (-34, 27), (-14, 29), (4, 27), (14, 16))); p.part(j, RED[3])
    for q in j: d = (q[1] - c[1]) / K + (c[0] - q[0]) * .06; p.px[q] = RED[max(1, min(7, math.floor(5.4 - d * .06 + (noise(q[0] / 6, q[1] / 3, 8) - .5) * 1.2)))]
    p.put({q for q in j if (q[0], q[1] - 2) in mouth or (q[0], q[1] - 1) in mouth}, RED[0]); p.put(edge(j, 0, 1), RED[1]); p.put(shift(edge(j, 0, 1), 0, -1) & j, RED[2])
    for x, h in ((-48, 7), (-42, 4), (-36, 5), (-30, 4), (-24, 4)): t = poly(*J((x - 2, 18), (x + 2.4, 19), (x - .4, 18 - h))); p.part(t, HORN[1], RED[7]); p.put(edge(t, 1, 0), HORN[0])
    # skull and muzzle
    u = fill(T((15, -8), (5, -17), (-8, -17), (-18, -10), (-30, -8), (-42, -11), (-52, -9), (-60, -1), (-61, 6), (-56, 12, 1), (-44, 9), (-32, 10), (-20, 14), (-9, 20, 1), (3, 21), (14, 15), (19, 3))); p.part(u, RED[4]); s, k = math.sin(math.radians(tilt)), math.cos(math.radians(tilt))
    for q in u: a, b = (q[0] - at[0]) / K, (q[1] - at[1]) / K; x, y = a * k + b * s, -a * s + b * k; low = 12 if x < -20 else 20; f = 5.9 - 4.4 * max(0, min(1, (y + 14) / (low + 14))) ** 2.2 + (noise(q[0] / 9, q[1] / 3, 2) - .5) * 1.1; p.px[q] = RED[max(1, min(8, math.floor(f)))]
    p.tidy(u); ck = oval(*o(4, 4), 13.6 * K, 13.6 * K) & u; p.put(near(ck) & u, RED[7])
    for q in ck: a, b = (q[0] - o(4, 4)[0]) / 14 / K, (q[1] - o(4, 4)[1]) / 14 / K; z = math.sqrt(max(0, 1 - a * a - b * b)); p.px[q] = RED[max(1, min(7, math.floor(1.4 + (1 - (a * -.5 + b * .66 + z * .56)) * 3.6 + (noise(q[0] / 5, q[1] / 3, 6) - .5))))]
    lip = brush(T((-57, 9), (-44, 7), (-32, 8), (-20, 12), (-10, 17)), 2.6, 2.6, 2.6) & u; p.put(lip, RED[1]); p.put(edge(u, 0, 1) & lip, RED[0])
    for x, y, h in ((-53, 10, 9), (-46, 8.4, 5), (-39, 8.4, 6), (-32, 9.6, 5), (-26, 11, 4), (-20, 13.6, 4)): t = poly(*T((x - 2.4, y), (x + 2.6, y + .4), (x + .4, y + h))); p.part(t, HORN[1], RED[7]); p.put(edge(t, 1, 0), HORN[0])
    n = oval(*o(-51, -3), 5.4 * K, 4.4 * K) & u; p.put(n, RED[3]); p.put(edge(n, 0, 1), RED[1]); p.put(oval(*o(-52, -2), 2.8 * K, 1.9 * K), FIRE[4]); p.put(oval(*o(-52, -1.6), 1.4 * K, 1 * K), FIRE[2])
    for x, y in ((-30, -2), (-38, -4), (-24, 3), (-34, 4), (-16, 7), (2, -2), (8, 6), (-1, 8), (4, 13)): a, b = map(math.floor, o(x, y)); p.put({(a, b), (a + 1, b + 1), (a + 2, b)}, RED[6], u)
    # the eye
    e = fill(T((-23, -3, 1), (-16, -8), (-8, -8), (-3, -3, 1), (-10, .4), (-18, .6))); p.part(e, 'ffd24a', RED[8]); p.put({q for q in e if (q[1] - o(-13, -4)[1]) > 1.6}, 'fff2a0'); p.put(brush(T((-13.4, -9), (-13, -4), (-13.6, 1)), 1.4, 3.2, 1.4) & e, '1c0c20'); a, b = map(math.floor, o(-16.6, -5.4)); p.put({(a, b), (a + 1, b)}, 'fffdf0', e)
    b = tube(T((10, -14), (-4, -17), (-16, -12), (-27, -5)), 8 * K, 11 * K, 8 * K, 3); m = set(b); p.part(m, RED[5], RED[8]); p.put({q for q, v in b.items()}, RED[5]); p.put({q for q, v in b.items() if lit(v, BELOW) > .74}, RED[3]); p.put({q for q, v in b.items() if lit(v, BELOW) < .1}, RED[6]); p.put(edge(m, 0, 1), RED[2])
    h = tube(T((5, -13), (22, -31), (46, -40), (72, -36)), 15 * K, 12 * K, 7 * K, 1.4); m = round_(p, h, HORN, BELOW, 3.4, .5, INK, 0)
    for q, v in h.items():
        if v[0] < .84 and (v[0] * 10 + .3 * (v[1] ** 2 + v[2] ** 2)) % 1 < .15: p.px[q] = HORN[min(5, HORN.index(p.px[q]) + 1)] if p.px[q] in HORN else p.px[q]
    p.put(edge(m, 0, 1), HORN[0]); return u | j | m

def dragon(t=0.0, w=W, h=200):
    """All of him, at the moment `t` (0 to 1) of a beat of his wings."""
    p = Pic(w, h); a = math.sin(2 * math.pi * t); up = 5 * a; B = lambda *q: [(x, y - up * .5, *r) for x, y, *r in q]
    def beat(S, pts, k=1): return [turn([(x - S[0], y - S[1])], (7 * a + 2.4 * math.sin(2 * math.pi * t - .9) * min(1, abs(x - S[0]) / 200)) * k, S)[0] for x, y in pts]
    S = (266, 54); E, Wr, *tips = beat(S, [(206, 34), (130, 20), (-34, 38), (0, 92), (52, 110), (108, 104), (168, 108)], 1); wing(p, S, E, Wr, tips, (258, 92), 1)
    S = (322, 54); E, Wr, *tips = beat(S, [(380, 32), (446, 18), (560, 40), (508, 94), (462, 112), (408, 106), (356, 106)], -1); wing(p, S, E, Wr, tips, (334, 92), 7)
    tail = tube(B((322, 84), (352, 112), (392, 112), (418, 86), (446, 84)), 26, 17, 10, 6, 3); round_(p, tail, RED[1:], BELOW, 3.8, .8); f = fill(B((442, 84), (452, 72), (468, 70, 1), (464, 84), (470, 96, 1), (452, 95))); p.part(f, RED[4]); p.put(edge(f, 0, 1), RED[1])
    body = tube(B((296, 40), (298, 64), (304, 92), (310, 106)), 50, 66, 52, 30); m = round_(p, body, RED[1:], BELOW, 4.2, .9)
    b = {q for q in fill(B((276, 50), (272, 72), (280, 98), (304, 110), (320, 98), (318, 70), (306, 50))) if q in m}
    for x, y in b: r = (y + up * .5 - 50 + abs(x - 297) * -.18) % 9; p.px[x, y] = FIRE[max(1, min(6, math.floor(6.2 - (y + up * .5 - 46) * .07 + (1.6 if r < 1.2 else 0) + abs(x - 297) * .04)))]
    for S_, pts in ((1, [(326, 66), (348, 82), (342, 104), (336, 112)]), (-1, [(268, 74), (256, 96), (268, 114), (276, 120)])):
        l = tube(B(*pts), 20, 15, 10, 9); round_(p, l, RED[1:], BELOW, 3.8, .7); x, y = B(pts[-1])[0]
        for d in (-7, -1, 5): c = tube([(x + d * .5, y), (x + d, y + 6), (x + d * .8 - 1, y + 13)], 5, 4, 1); round_(p, c, HORN, BELOW, 3, .4, INK, 0)
    neck = tube(B((300, 44), (290, 40), (276, 54), (264, 70)), 46, 42, 34, 28); round_(p, neck, RED[1:], BELOW, 4.4, .8)
    x, y = B((250, 74))[0]; head(p, (x, y), -8, 1.2, -21); return p
if __name__ == '__main__':
    p = dragon(float(sys.argv[2]) if len(sys.argv) > 2 else 0); im = Image.new('RGBA', (p.w, p.h), (205, 84, 44, 255)); im.alpha_composite(p.image()); im.resize((p.w * 3, p.h * 3), 0).save(sys.argv[1])

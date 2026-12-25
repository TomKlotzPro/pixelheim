"""Fafnyr by night: his colours, his skin, his head. Pictures 2, 6a and 6b, and Painter 1's wings, are all him."""
from brushes import *
RED = 'f0805c d9543f b63a38 8f2a38 6c2138 4c1a36 34142f 230f27'.split()   # light to dark
HORN = 'fff2d8 e4cfae bda48f 8c7678 5d4d66 3b3049'.split()
GOLD = 'ffe88e ffc04a f28f30 cb5c2c 93392f 5e2436'.split()               # his belly, his eye, what is lit from within
WING = '9c3440 742640 511c3c 381633 25102a'.split()
MOON, MOON2 = 'cfe2f2', '8ea6d0'                                         # what the moon gives an edge, and an edge half turned away
SKY = (-.25, -.78, .57)                                                  # where the night's light comes from

def skin(l, m, f, j=.5, seed=0, k=(9, 3), cols=RED): l.tone(m, cols, f, j, k, seed); l.tidy(m)
def round_(cx, cy, rx, ry, a, b):
    """Rows and places on a round thing, `a` by `b` pixels a scale at its middle."""
    def f(x, y):
        v = max(-1, min(1, (y - cy) / ry)); c = math.sqrt(1 - v * v) or .01; return math.asin(v) * ry / a, math.asin(max(-1, min(1, (x - cx) / rx / c))) * rx / b
    return f
def along(t, length, girth, a=6.5, b=8):
    """The same on a tube: rows go round it."""
    return lambda x, y: (t[x, y][0] * length / a, math.asin(max(-1, min(1, t[x, y][1]))) * girth / 2 / b + 20)
def plates(l, t, length, step, c, hi, light=SKY, least=.42):
    """The back of a limb: plates every `step` pixels, a dark line that curls round it and the next one's lit lip; they die where the light does."""
    for q, (s, side, n) in t.items():
        if q in l.px and .02 < s < .98 and lit(t[q], light) > least + .16 * noise(q[0] / 5, q[1] / 5, 8):
            v = (s * length + 5 * side * side) % step
            if v < 1.15: l.px[q] = c
            elif v < 2.3: l.px[q] = hi
def scales(l, m, coord, c, hi=None, seed=3, much=None):
    """Rows of rounded scales, drawn only as their lower rims; `coord` gives a pixel's (row, place along it), `much` how many are drawn there."""
    for x, y in m:
        q = coord(x, y)
        if (much(x, y) if much else q[2]) < noise(x / 11, y / 7, seed): continue
        r = math.floor(q[0]); u = q[1] + (.5 if r % 2 else 0); u -= math.floor(u); v = q[0] - r; e = 1 - (2 * u - 1) ** 2 * .75
        d = v - e
        if -.24 < d <= .0: l.px[x, y] = c
        elif hi and .0 < d <= .22: l.px[x, y] = hi

LANTERN = (.52, .66, .54)                                                # a light in front of him, from below, on our right
def shell(x, y, row, place):
    """Overlapped scales: which one a pixel is on, and how high it stands there. Their round tips point the way `row` grows."""
    i = math.floor(row); u = place + (.5 if i % 2 else 0); v = row - i; k = 2 * (u - math.floor(u)) - 1
    if v > 1 - .42 * k * k: i += 1; u = place + (.5 if i % 2 else 0); v -= 1; k = 2 * (u - math.floor(u)) - 1   # past its tip: the next one, that goes under it
    return (i, math.floor(u)), .55 * (1 - k * k) + .75 * (v + .42 * k * k)
def carve(l, m, coord, base, cols, size, light=lambda x, y: LANTERN, cold=None):
    """Scales in the round: each lit as the small shield it is, a dark seam where the next begins, a bright lip towards the light."""
    at = {}
    def get(x, y):
        if (x, y) not in at: at[x, y] = shell(x, y, *coord(x, y))
        return at[x, y]
    n = len(cols) - 1
    for x, y in m:
        me, h = get(x, y); (ra, ha), (rb, hb), (da, va), (db, vb) = get(x + 1, y), get(x - 1, y), get(x, y + 1), get(x, y - 1); s = size(x, y); lx, ly, lz = light(x, y)
        dx = ((ha if ra == me else h) - (hb if rb == me else h)) * s; dy = ((va if da == me else h) - (vb if db == me else h)) * s
        q = math.sqrt(dx * dx + dy * dy + 1); lum = (-dx * lx - dy * ly + lz) / q; t = base(x, y) - (lum - .5) * 4.4 + (.5 - h) * 1.1; c = None
        if ra != me and ha > h or da != me and va > h or rb != me and hb > h or db != me and vb > h: t = max(t, base(x, y) + 1.6, 5.2) + .8
        elif ((ra if lx > 0 else rb) != me or (da if ly > 0 else db) != me) and lum > .35: t -= 1.3
        elif cold and db != me and cold(x, y) > noise(x / 9, y / 5, 2): c = cold.c
        l.px[x, y] = c or cols[max(0, min(n, math.floor(t)))]
    l.tidy(m)

def horn(l, pts, w, cols, rings, lightdir=SKY, line=INK):
    t = tube(pts, *w); m = set(t); l.put(near(m), line)
    for q, v in t.items(): l.put({q}, cols[max(0, min(len(cols) - 1, int((1 - lit(v, lightdir)) * 3.6)))])
    for q, v in t.items():  # its rings: a dark line, bowed, and a lit lip under it
        a = v[0] * rings + .22 * v[1] * v[1]
        if v[0] < .84 and a - math.floor(a) < .13: l.put({q}, cols[min(len(cols) - 1, int((1 - lit(v, lightdir)) * 3.6) + 1)])
    l.tidy(m); return m

def fin(l, a, b, c, w=7):
    f = fill([(a[0], a[1] - w), (b[0], b[1] - w * .5), (c[0], c[1], 1), (b[0] + 3, b[1] + w * .8), (a[0], a[1] + w)]); l.ink(f, RED[5]); l.put({q for q in f if (q[0], q[1] - 2) not in f}, RED[3]); l.put(stroke([a, b, c]), RED[6], f); l.put(edge(f, 0, -1) - edge(f, 1, 0), MOON2); return f

def head(l, dx=0, dy=0):
    """Asleep, in profile, looking right, 135 px from cheek to nostril, his chin on the ground at y = 197 (+dy). The parts' own shapes come back by name."""
    P = lambda *q: [(p[0] + dx, p[1] + dy, *p[2:]) for p in q]; D = {}
    D['far horn'] = horn(l, P((332, 134), (320, 114), (315, 94), (319, 74)), (13, 10, 6, 1.5), HORN[2:], 6); l.put(edge(D['far horn'], -1, 0) | edge(D['far horn'], -1, -1), HORN[1])
    for a, b, c in (((306, 146), (282, 130), (264, 129)), ((300, 158), (274, 150), (252, 153)), ((298, 170), (272, 171), (254, 178)), ((302, 182), (284, 188), (268, 195))): fin(l, *P(a, b, c))
    # the lower jaw
    jaw = fill(P((306, 184), (330, 186), (360, 184), (392, 180), (418, 176), (422, 181), (416, 189), (396, 194), (362, 197), (326, 197), (306, 194))); l.ink(jaw, RED[5])
    skin(l, jaw, lambda x, y: 4 + (y - dy - 182) / 5, .9); D['jaw'] = jaw
    # the muzzle, the skull
    top = fill(P((292, 156), (300, 142), (316, 133), (338, 130), (354, 138), (366, 146), (384, 149), (402, 145), (416, 148), (426, 157), (428, 167), (423, 176), (410, 178), (396, 175), (380, 177), (362, 184), (346, 187), (332, 186), (318, 194), (302, 192), (291, 178))); l.ink(top, RED[3])
    def f(x, y):
        x, y = x - dx, y - dy; roof = 130 + max(0, x - 340) * .28; s = (y - roof) / (196 - roof - max(0, x - 340) * .16)  # 0 at the top of the muzzle, 1 at its lip
        return 1.1 + 4.4 * max(0, s) ** 1.05
    skin(l, top, f, .8, 1, (12, 3)); D['top'] = top
    scales(l, {q for q in top if 336 < q[0] - dx < 408}, lambda x, y: ((y - dy + (x - dx) * .12) / 5, (x - dx) / 7, 1.25 - abs(f(x, y) - 2.9) * .75), RED[5])
    lip = brush(P((424, 172), (410, 174), (396, 171), (380, 173), (362, 180), (346, 183), (337, 180)), 2, 3, 3, 3, 2) & top; l.put(lip, RED[3]); l.put(edge(lip, 0, -1), RED[2])
    # the cheek, round
    ch = oval(313 + dx, 169 + dy, 24, 24) & top; b = ball(313 + dx, 169 + dy, 27, 27, SKY); g = lambda x, y: 1.6 + (1 - b(x, y)) * 4.3; skin(l, ch, g, .7, 2)
    scales(l, ch, round_(313 + dx, 169 + dy, 26, 26, 5.5, 7), RED[6], seed=8, much=lambda x, y: 1.25 - abs(g(x, y) - 3.6) * .7)
    l.put(stroke(P((331, 150), (338, 163), (338, 176), (330, 188))), RED[6], top); l.put(stroke(P((334, 152), (341, 164), (341, 174))), RED[3], top)
    # his mouth: a long line, content, and its dimple
    mouth = stroke(P((426, 175), (410, 179), (396, 176), (380, 178), (362, 185), (346, 188), (336, 185), (330, 178))); l.put(mouth, INK); l.put(shift(mouth, 0, 1) & jaw, RED[7]); l.put(stroke(P((326, 180), (331, 176), (336, 177))), INK)
    for x, y, h in ((399, 177, 6), (417, 178, 4)): t = poly(*P((x - 2, y), (x + 3, y), (x + .5, y + h))); l.ink(t, HORN[2]); l.put(edge(t, -1, 0), HORN[0])
    # the brow, a heavy ridge
    br = tube(P((306, 146), (320, 136), (340, 133), (358, 145)), 9, 13, 12, 4); m = set(br); l.put(near(m) & top, RED[6])
    for q, v in br.items(): l.px[q] = RED[max(1, min(6, int(.6 + (1 - lit(v, SKY)) * 4.4)))]
    l.tidy(m); D['brow'] = m
    for x, y in ((322, 141), (330, 139), (339, 139), (347, 143)): l.put(stroke(P((x - 2, y - 4), (x, y - 1), (x + 1, y + 3))), RED[4], m)
    # his nostril, on its own small hill
    n = oval(411 + dx, 156 + dy, 9, 7) & top; b2 = ball(411 + dx, 157 + dy, 10, 9, SKY); skin(l, n, lambda x, y: 1 + (1 - b2(x, y)) * 4, 0); D['nostril'] = fill(P((408, 156), (413, 152), (419, 154), (417, 159), (411, 160))); l.put(near(D['nostril']), RED[5], top); l.put(D['nostril'], '1c0c20')
    for a, c, e in (((398, 149), (396, 154), (399, 160)), ((393, 151), (391, 156), (393, 161))): l.put(stroke(P(a, c, e)), RED[4], top)
    # a lid like a shell, and the line where it meets the other: he sleeps well
    lid = fill(P((330, 151), (338, 145), (350, 146), (358, 153), (353, 161), (341, 163), (332, 158))); l.put(near(lid) & top, RED[6]); b3 = ball(344 + dx, 154 + dy, 15, 11, SKY); skin(l, lid, lambda x, y: 1 + (1 - b3(x, y)) * 3.4, 0)
    low = {q for q in lid if q[1] - dy > 158 - abs(q[0] - dx - 344) * .28}; l.put(low, RED[5]); shut = brush(P((330, 153), (336, 158), (344, 160), (352, 158), (360, 151)), 1.2, 2, 2, 2, 1.2); l.put(shut, '1c0c20')
    for a, c in (((336, 160), (334, 163)), ((342, 162), (341, 165)), ((349, 161), (350, 164))): l.put(stroke(P(a, c)), '1c0c20')
    l.put(stroke(P((334, 150), (343, 148), (353, 151))), RED[4], lid); D['lid'] = lid
    D['horn'] = horn(l, P((316, 141), (296, 127), (281, 106), (274, 84), (276, 66)), (19, 16, 12, 8, 3.5), HORN[1:], 9)
    collar = {q for q in oval(316 + dx, 144 + dy, 12, 8) if q in top and (q[0] - dx) * .7 + (q[1] - dy) > 364.5}; l.put(near(collar) & (top | D['horn']), RED[6]); l.put(collar, RED[3]); l.put(edge(collar, -.0, -1), RED[1])
    # the moon is up behind him: whatever looks at it has a thin bright edge
    whole = top | jaw | m | D['horn']
    for part, c, c2 in ((top | m, MOON, RED[0]),):
        e = {q for q in edge(part, 0, -1) if q[0] - dx > 312 and (q[0], q[1] - 1) not in whole}; l.put(e, c); l.put(shift(e, 0, 1) & part, c2)
    e = (edge(D['horn'], 1, 0) | edge(D['horn'], 1, -1)) - top; l.put(e, HORN[0]); l.put(edge(D['horn'], -1, 0) - top, 'f6fbff'); D['all'] = whole | D['far horn']
    return D

if __name__ == '__main__':
    l = Layer(); D = head(l); im = Image.new('RGBA', (W, H), rgb('1a2959') + (255,)); im.alpha_composite(l.image()); im = im.crop((240, 50, 440, 205)); im.resize((im.width * 6, im.height * 6), 0).save(sys.argv[1])

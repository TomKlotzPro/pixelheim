"""Group deep: eight beasts for the courier's bestiary, after portraits/README.md. draw.py draws them."""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.append(os.path.join(HERE, '..', 'portraits'))
import kit
kit.N = 128  # a beast wants more paper than a face
from kit import *

STEEL = ['eef4f2', 'b9c6cf', '8593a6', '56617a', '333a54']
WOOD = ['e8b878', 'c08648', '935c32', '653a28', '41231f']
BONE = ['fffdf0', 'f0e6c8', 'cfba96', '9a7f6a', '5a4046']
GLOW = ['e8ffa8', '8df02a', '4aa81e', '2c5a24']

def at(q): return (math.floor(q[0]), math.floor(q[1]))
def lit(p, m, tone, dx=1, dy=1):
    """The edge of a shape that looks at the lamp (or, with -1, away from it)."""
    p.put({q for q in m if (q[0] - dx, q[1] - dy) not in m}, tone)

def bone(p, a, b, w, B=BONE, knob=1.25, line=None):
    """A long bone: two knuckles at each end, lit from the upper left."""
    dx, dy = b[0] - a[0], b[1] - a[1]; L = math.hypot(dx, dy) or 1; nx, ny = -dy / L, dx / L; r = w * knob / 2
    m = brush([a, ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2), b], w, w * .8, w)
    for c in (a, b):
        for s in (-1, 1): m |= oval(c[0] + nx * s * w * .42, c[1] + ny * s * w * .42, r, r)
    p.part(m, B[1], line or B[4]); lit(p, m, B[2], -1, -1); lit(p, m, B[0]); return m

def clean(p, meant):
    """No pixel on its own, save those that are meant: a stud, the light in an eye."""
    far = lambda a, b: sum((u - v) ** 2 for u, v in zip(rgba(a), rgba(b)))
    for (x, y), c in list(p.px.items()):
        r = {(i, j): p.px.get((x + i, y + j)) for i in (-1, 0, 1) for j in (-1, 0, 1) if i or j}
        if c not in meant and c not in r.values():
            n = [k for (i, j), k in r.items() if k and not i * j]
            if n: p.px[(x, y)] = min(n, key=lambda k: far(k, c))

def whole(p):
    clean(p, getattr(p, 'meant', ()) or ('ffffff',))
    return p.finish(p) if hasattr(p, 'finish') else p.image()

def cut(p):
    im = whole(p); return im.crop(im.getbbox())

# ---------------------------------------------------------------- Skeleton: puts his head back on, the wrong way round
def skeleton():
    p = Pic(); p.meant = ('e8ffa8', 'fffdf0'); B = BONE; HOLE = '3a2733'; RAG = ramp('7d6a4a')
    # his sword, planted; his shield, waiting
    bl = p.part(fill([(12, 55, 1), (17.4, 54.4, 1), (20.4, 79, 1), (18.6, 85, 1), (15, 80, 1)]), STEEL[1], OUT); p.put(fill([(15, 55, 1), (17.4, 54.4, 1), (20.4, 79, 1), (18.6, 85, 1), (17, 79, 1)]), STEEL[2], bl); p.put(stroke([(13, 56), (16, 78)]), STEEL[0], bl)
    p.part(brush([(13.4, 45), (14.4, 53)], 3.2, 3.2, 3.2), WOOD[2], OUT); p.part(oval(13.2, 44, 2.6, 2.4), 'd9a03c', OUT); g = p.part(brush([(8, 55.6), (14.6, 54.6), (21.4, 52.8)], 3, 3.4, 3), 'd9a03c', OUT); p.put(stroke([(8, 55), (20, 52.4)]), 'ffe39a', g)
    sh = p.part(oval(92, 71, 13.6, 14.6), STEEL[3], OUT); p.ball(sh, (92, 71), (13.6, 14.6), STEEL, (1.1, .93, .35, -.35)); p.tidy(sh); inn = oval(92, 71, 10.4, 11.4); p.put(near(inn), STEEL[4], sh); bo = p.part(oval(92, 71, 4, 4.2), STEEL[2], STEEL[4]); p.put(oval(91, 69.8, 1.8, 1.8), STEEL[0], bo)
    p.put(stroke([(84, 62), (88, 65), (87, 68), (90, 67)]), STEEL[4], sh)
    # legs, not sure of each other
    for a, k, f, s in (((49.4, 67), (45, 75.4), (46.6, 83.4), -1), ((59.6, 67), (62.6, 75.4), (60, 83.4), 1)):
        bone(p, k, f, 3); bone(p, a, k, 3.2)
        ft = p.part(fill([(f[0] - 2.4, f[1] - 1.6), (f[0] + 2, f[1] - 1.8), (f[0] + s * 7, f[1] + .8), (f[0] + s * 7.6, f[1] + 3, 1), (f[0] - s * 2.6, f[1] + 3, 1)]), B[1], B[4]); lit(p, ft, B[2], -1, -1); p.put({at((f[0] + s * 4.4, f[1] + 1.6)), at((f[0] + s * 4.4, f[1] + 2.4)), at((f[0] + s * 6.2, f[1] + 2.4))}, B[4], ft)
    # hips, and what is left of a kilt
    pe = p.part(fill([(54.5, 62), (47, 60), (43, 63), (44.6, 69), (50, 70), (54.5, 73), (59, 70), (64.4, 69), (66, 63), (62, 60)]), B[1], B[4]); lit(p, pe, B[2], -1, -1); lit(p, pe, B[0]); p.put(oval(49.6, 66, 2, 1.6) | oval(59.6, 66, 2, 1.6), HOLE, pe)
    ra = p.part(fill([(43, 63.6, 1), (66, 62.6, 1), (67.4, 69, 1), (64.4, 73, 1), (62, 70, 1), (58.6, 75, 1), (55.6, 70.6, 1), (52, 74, 1), (49.6, 70, 1), (45.6, 73, 1), (42, 68, 1)]), RAG[2], RAG[4]); p.put(brush([(45, 65), (45, 73)], 2, 3, 1), RAG[1], ra); p.put(brush([(64, 64), (64, 73)], 2, 3, 1), RAG[3], ra); p.put(stroke([(51, 66), (51.6, 73)]) | stroke([(58, 66), (58.6, 74)]), RAG[3], ra)
    be = p.part(brush([(43, 63.4), (54, 65), (66, 62.4)], 3, 3, 3), WOOD[2], RAG[4]); p.put(stroke([(43, 62.6), (54, 64)]), WOOD[1], be); bk = p.part(fill([(52.4, 62.6, 1), (57.6, 62.4, 1), (57.8, 67, 1), (52.8, 67.2, 1)]), 'd9a03c', RAG[4]); p.put({(54, 64), (55, 64), (54, 65), (55, 65)}, RAG[4], bk)
    # the spine, the ribs with nobody in
    for y in (58.4, 55.4): v = p.part(oval(54.5, y, 3.6, 1.9), B[1], B[4]); lit(p, v, B[2], -1, -1)
    p.put(fill([(44, 42), (54.5, 40), (65, 42), (68, 49), (64, 56), (54.5, 58), (45, 56), (41, 49)]), HOLE)
    for i, (w, y) in enumerate(((11.4, 43.4), (13.4, 47.2), (13.2, 51), (10.6, 54.6))):
        for s in (-1, 1):
            r = p.part(brush([(54.5 + s * 1.4, y - 1), (54.5 + s * w * .6, y - 1.4), (54.5 + s * w, y + 1.4), (54.5 + s * w * .84, y + 3.8)], 2.4, 2.9, 1.6), B[1 if s < 0 else 2], B[4]); lit(p, r, B[0 if s < 0 else 1])
    st = p.part(brush([(54.5, 41.4), (54.4, 48), (54.5, 54)], 4, 4.2, 2.6), B[1], B[4]); lit(p, st, B[2], -1, -1); lit(p, st, B[0])
    for s in (-1, 1): c = p.part(brush([(54.5 + s * 2, 41), (54.5 + s * 8, 39.4), (54.5 + s * 14, 42)], 3, 2.8, 3.4), B[1 if s < 0 else 2], B[4]); lit(p, c, B[0 if s < 0 else 1])
    for y in (39.6,): v = p.part(oval(54.4, y, 3.4, 1.8), B[1], B[4]); lit(p, v, B[2], -1, -1)
    # the head, upside down
    T = lambda pts: turn([(q[0] * .9, q[1] * .9, *q[2:]) for q in pts], 194, (54, 19.4)); o = lambda x, y: T([(x, y)])[0][:2]
    jw = p.part(fill(T([(-11, 2), (-12.4, 9), (-9.4, 17), (0, 20), (9.4, 17), (12.4, 9), (11, 2), (8, 5), (-8, 5)])), B[1], B[4]); lit(p, jw, B[2], -1, -1); lit(p, jw, B[0])
    mo = fill(T([(-9.6, 5), (9.6, 5), (9, 13.4), (0, 16.4), (-9, 13.4)])); p.put(near(mo), B[4], jw); p.put(mo, HOLE)
    cr = p.part(fill(T([(-10.4, 3), (-15.4, -2), (-16, -9), (-10.4, -15.6), (0, -18), (10.4, -15.6), (16, -9), (15.4, -2), (10.4, 3), (8, 6.4), (0, 7), (-8, 6.4)])), B[1], B[4])
    p.ball(cr, o(0, -4), (18, 17), B, (.985, .4, -.12, -.66)); p.tidy(cr)
    for x in (-6.4, -2.2, 2.2, 6.4):
        p.put(fill(T([(x - 1.8, 5.8, 1), (x + 1.6, 5.8, 1), (x + 1.4, 9.4, 1), (x - 1.6, 9.4, 1)])), B[0]); p.put(fill(T([(x - 1.8, 12.4, 1), (x + 1.6, 12.4, 1), (x + 1.6, 15 - abs(x) * .16, 1), (x - 1.8, 15 - abs(x) * .16, 1)])), B[0], mo)
    for x, y, r in ((-6.6, -2.8, 4.8), (6.6, -2.8, 5.6)):
        e = fill(T([(x - r, y), (x - r * .6, y - r * .9), (x + r * .6, y - r * .95), (x + r, y), (x + r * .5, y + r * .95), (x - r * .6, y + r * .85)])); p.put(near(e), B[3], cr); p.put(e, HOLE, cr); q = o(x, y)
        for r_, c in ((2.7, GLOW[2]), (1.8, GLOW[1])): p.put(oval(q[0] + 1, q[1] - .4, r_, r_), c, e)
        p.put({at((q[0] + .4, q[1] - 1))}, GLOW[0], e)
    p.put(fill(T([(0, .6, 1), (-2.6, 4.8), (0, 4), (2.6, 4.8)])), HOLE, cr); p.put(stroke(T([(4, -17.4), (6, -13), (3, -11), (5, -8.4)])), B[3], cr)
    # both arms up to it
    for s, sh_, el, wr in ((-1, (40.4, 42.4), (25, 46.4), (33.6, 27.4)), (1, (68.4, 42), (86, 43.4), (75.6, 24.4))):
        bone(p, sh_, el, 4); bone(p, el, wr, 3.6)
        for k in range(4):
            g = p.part(brush([(wr[0], wr[1] - k * .8), (wr[0] - s * 4.4, wr[1] + .6 - k * 3.6), (wr[0] - s * (10.4 - abs(k - 1.6) * 1.2), wr[1] + 1.4 - k * 3.7)], 2.4, 2.9, 2.6), B[1], B[4]); lit(p, g, B[2], -1, -1); lit(p, g, B[0], 0, 1)
        w = p.part(oval(wr[0], wr[1] - .6, 3, 3), B[1], B[4]); lit(p, w, B[2], -1, -1); lit(p, w, B[0])
    # bones still to come
    bone(p, (24.6, 81.6), (33.6, 84), 2.8); r = p.part(brush([(69, 85), (74, 80), (79, 83.4)], 2.4, 2.8, 1.8), B[1], B[4]); lit(p, r, B[0])
    return p

# ---------------------------------------------------------------- Bone Knight: at attention, his left arm in his right hand
def boneknight():
    p = Pic(); p.meant = ('e8ffa8', '83778f'); S = ['eceefa', 'b9bdd2', '8e92ae', '62647f', '383850']; BR = ['f0d48c', 'c49a50', '85603a']; K = ['7d8096', '53566a', '3d3f4c', '2a2a37', '191722']; B = ['fbf6f6', 'ddd6e0', 'b2a8bc', '83778f', '473c56']; C = ['8b66a0', '6a4a80', '4c3560', '352546', '231731']; HOLE = '2a2033'
    def steel(m, c, r, cuts=(1.0, .72, .12, -.45)): p.part(m, S[2], S[4]); p.ball(m, c, r, S, cuts); p.tidy(m); lit(p, m, S[1]); return m
    # the cape
    c = p.part(fill([(46, 34), (38, 50), (35, 70), (32, 84, 1), (38, 81, 1), (42, 86, 1), (49, 82, 1), (57, 86, 1), (65, 82, 1), (72, 86, 1), (78, 81, 1), (83, 84.6, 1), (81, 66), (79, 48), (72, 34)]), C[2], OUT)
    p.put(brush([(44, 46), (39, 62), (37, 80)], 2, 3, 2), C[1], c); p.put(brush([(76, 46), (79, 64), (80, 82)], 2, 5, 4), C[3], c); p.put(brush([(58, 66), (58, 86)], 4, 8, 8), C[4], c)
    # the plume, past its best
    pl = p.part(brush([(60, 9), (68, 5.4), (78, 8), (83, 22)], 3, 7.6, 1.6) - fill([(80, 5, 1), (74, 10.6, 1), (81.4, 10, 1)]), C[1], OUT); p.put(brush([(61, 8), (69, 4.6), (77, 8)], 1, 2.6, .5), C[0], pl); p.put(brush([(66, 10), (75, 12), (82, 21)], 0, 2.4, 1), C[2], pl)
    # legs like a butler's: heels together
    for x, s in ((50.4, -1), (66.6, 1)):
        ft = steel(fill([(x - 3, 79), (x + 3, 79), (x + s * 9, 83.4), (x + s * 10, 86, 1), (x - s * 4.4, 86, 1)]), (x + s * 2, 84), (10, 7)); p.put(stroke([(x + s * 4, 81), (x + s * 3.4, 86)]) | stroke([(x + s * 7, 82), (x + s * 6.6, 86)]), S[3], ft)
        steel(fill([(x - 5.6, 60, 1), (x + 5.6, 60, 1), (x + 5, 70), (x + 5, 76), (x + 3.4, 81, 1), (x - 3.4, 81, 1), (x - 5, 76), (x - 5, 70)]), (x - 1, 70), (7, 20))
        kn = steel(oval(x, 69, 5.4, 4.2), (x, 69), (5.6, 4.6)); p.put(stroke([(x - 4, 70), (x, 71), (x + 4, 70)]), S[3], kn)
    # skirt of three hoops, breastplate, gorget
    for i, (y, w) in enumerate(((63, 17), (59, 15.6), (55, 14.4))):
        h = p.part(brush([(58.5 - w, y), (58.5, y + 2.6), (58.5 + w, y)], 6, 7, 6), S[2], S[4]); p.put(brush([(58.5 - w, y - 1.6), (58.5 - 4, y)], 1.4, 2, 1), S[1], h); p.put({q for q in h if q[0] > 67}, S[3]); lit(p, h, S[1], 0, 1)
    br = steel(fill([(43, 36), (51, 32), (58.5, 33), (66, 32), (74, 36), (75.6, 44), (71, 52), (58.5, 57), (46, 52), (41.4, 44)]), (58.5, 43), (20, 16), (1.0, .8, .16, -.38))
    p.put(stroke([(58, 36), (58.6, 46), (58, 56)]), S[3], br); p.put(stroke([(57, 37), (57.6, 46), (57, 55)]), S[1], br); p.put(stroke([(45, 40), (52, 45), (57, 44)]) | stroke([(72, 40), (65, 45), (60, 44)]), S[3], br)
    go = steel(brush([(49, 33), (58.5, 35.6), (68, 33)], 4.6, 5, 4.6), (56, 33), (13, 6)); p.put({q for q in go if (q[0], q[1] + 1) not in go}, BR[1]); p.put({q for q in go if (q[0], q[1] + 1) not in go and q[0] < 56}, BR[0])
    be = p.part(brush([(44.4, 52.6), (58.5, 56.4), (72.6, 52.6)], 3.4, 3.8, 3.4), '6b4433', S[4]); lit(p, be, '9a6a48', 0, 1); bu = p.part(fill([(55, 53, 1), (62, 53, 1), (62, 59, 1), (55, 59, 1)]), BR[1], S[4]); lit(p, bu, BR[0]); p.put({(x, y) for x in (57, 58, 59) for y in (55, 56)}, S[4])
    # the shoulder with nobody in it: a strap, a knuckle
    ho = oval(76.4, 41.4, 4.2, 7.6); p.part(oval(75, 41, 5.6, 9), S[1], S[4]); p.put(oval(76, 41.6, 4.8, 8.4), S[2]); p.put(ho, HOLE); p.put({q for q in ho if (q[0] + 1, q[1]) not in ho}, S[4])
    st = p.part(brush([(78, 34.6), (82.4, 38), (83, 45.6)], 2.4, 2.6, 2.4), '7a4f3c', OUT); p.put(stroke([(78, 34), (82, 37), (82.4, 43)]), 'a8745a', st)
    # the head: visor up, chin up
    he = steel(fill([(47, 32, 1), (44.8, 20), (47, 9.6), (58.5, 4.6), (70, 9.6), (72.2, 20), (70, 32, 1), (66, 34, 1), (51, 34, 1)]), (58.5, 18), (15.6, 16))
    fa = fill([(50, 15.4, 1), (67, 15.4, 1), (68.2, 23), (66, 30), (62.6, 34.6), (54.4, 34.6), (51, 30), (48.8, 23)]); p.put(near(fa), S[4]); p.put(fa, HOLE)
    sk = p.part(fill([(51.4, 15.4, 1), (65.6, 15.4, 1), (66.6, 22), (64.6, 26.4), (63.6, 33), (58.6, 34.6), (53.6, 33), (52.4, 26.4), (50.4, 22)]), B[1], HOLE); p.put({q for q in sk if q[0] > 62}, B[2]); p.put(brush([(52, 26), (54, 32)], 1, 2, 1), B[0], sk)
    for x in (54.4, 62.8):
        e = oval(x, 20.6, 3.5, 3.9); p.put(near(e), B[3], sk); p.put(e, HOLE); g = {q for q in oval(x + .8, 21.4, 2.5, 2.5) if q[1] >= 20}; p.put(g, GLOW[2], e); p.put({q for q in oval(x + .8, 21.4, 1.7, 1.7) if q[1] >= 20}, GLOW[1], e); p.put({at((x, 20.4))}, GLOW[0])
        p.put(fill([(x - 4, 16, 1), (x + 4, 16, 1), (x + 4, 20, 1), (x - 4, 20, 1)]) & sk, B[2]); p.put(stroke([(x - 3.6, 19.6), (x + 3.6, 19.6)]), B[4], sk)
    p.put({(58, 24), (59, 24), (57, 25), (58, 25), (59, 25), (60, 25)}, HOLE); p.put(stroke([(54.6, 29.4), (58.6, 29.8), (63, 29.2)]), HOLE, sk)
    for x in (55, 57, 59, 61): p.put({(x, 28), (x, 30)}, B[3], sk)
    vi = steel(fill([(44, 15), (46.4, 8), (58.5, 5), (70.6, 8), (73, 15), (66, 17.4), (58.5, 18), (51, 17.4)]), (57, 11), (16, 9), (1.0, .7, .1, -.5))
    p.put({q for q in vi if (q[0], q[1] + 1) not in vi}, BR[1]); p.put({q for q in vi if (q[0], q[1] + 1) not in vi and q[0] < 54}, BR[0])
    for s in (-1, 1): p.put(brush([(58.5 + s * 3, 12.8), (58.5 + s * 11, 11.2)], 1.6, 2, 1.4), HOLE, vi); p.put({at((58.5 + s * 14, 14))}, S[0])
    # the arm he holds: bone, plate, elbow, and a hand still making conversation
    A = lambda pts: turn(pts, -3, (25.4, 66)); r1 = A([(0, 14), (0, -16)]); bone(p, r1[0], r1[1], 4.2, B, 1.5)
    steel(fill(A([(-4.6, -9, 1), (4.6, -9, 1), (5.4, -21, 1), (-5.4, -21, 1)])), A([(-1, -15)])[0], (7, 14)); p.put(stroke(A([(-4.4, -11), (4.4, -11)])), S[3]); 
    va = steel(fill(A([(-4.6, -26), (4.6, -26), (5.4, -34), (4.2, -44, 1), (-4.2, -44, 1), (-5.4, -34)])), A([(-1, -34)])[0], (7, 18)); p.put(stroke(A([(1, -28), (1, -43)])), S[3], va)
    co = steel(oval(*A([(0, -24)])[0], 6.6, 5), A([(0, -24)])[0], (6.6, 5.2)); p.put(oval(*A([(-.6, -24)])[0], 1.6, 1.6), S[3], co)
    for k in (3, 2, 1, 0):
        x = -3.4 - k * 3.7; g = p.part(brush(A([(x + 1, -54), (x - 1.6, -50 + abs(k - 1.4) * .5), (x - 1 - k * .5, -43 + abs(k - 1.6) * 1.6)]), 3.8, 3.8, 3), S[1], S[4]); lit(p, g, S[2], -1, 0); lit(p, g, S[0], 1, 0); p.put({q for q in g if q[1] == at(A([(x, -49.4)])[0])[1]}, S[3])
    bk = steel(fill(A([(4, -45, 1), (4.6, -51), (1, -57), (-8, -58.6), (-17, -55), (-17, -51, 1), (-8, -52.4), (-3.6, -49), (-3.4, -45, 1)])), A([(-4, -51)])[0], (13, 8)); p.put(stroke(A([(-13, -55.4), (-13, -52.6)])) | stroke(A([(-9, -56.4), (-9, -53.4)])) | stroke(A([(-5, -56), (-5.4, -52.6)])), S[3], bk)
    p.part(brush(A([(1.6, -48), (-2.6, -45.6), (-3.6, -40)]), 3.6, 3.8, 3), S[2], S[4])
    steel(fill(A([(-4.4, -42, 1), (4.4, -42, 1), (6.8, -48.4, 1), (-6.8, -48.4, 1)])), A([(-1, -45)])[0], (8, 5))
    # his own right arm, quite at ease
    steel(brush([(39, 42), (34, 50), (33, 57)], 8, 8, 7), (35, 49), (8, 13)); steel(brush([(33, 57), (31.6, 62), (29.6, 66)], 7, 7, 6.4), (31, 61), (7, 9)); steel(oval(33, 56, 5, 4.4), (33, 56), (5, 4.6))
    fi = ['...eeeeee....', '.eeabbbbcee..', 'eabbbbbcccde.', '.eeeeeeecccde', 'eabbbbbceccde', 'ebbbbbcceccde', '.eeeeeeecccde', 'eabbbbbceccde', 'ebbbbcccecde.', '.eeeeeeeccde.', '.eabbbceccde.', '..ebbcceecde.', '...eeeee.ee..']
    p.rows(19, 61, fi, dict(zip('abcde', S)))
    pa = steel(oval(41, 38.6, 9, 8), (41, 38.6), (9.2, 8.4)); p.put(stroke([(33.4, 41), (40, 44), (48, 41)]), S[4], pa); p.put(stroke([(33.4, 42), (40, 45), (48, 42)]), S[1], pa); p.put({at((41, 33.6)), at((40, 33.6)), at((39, 34.4))}, S[0]); p.put({q for q in pa if (q[0], q[1] + 1) not in pa}, BR[1]); p.put({q for q in pa if (q[0], q[1] + 1) not in pa and q[0] < 41}, BR[0])
    # the shield, off duty
    sh = p.part(fill([(74, 57, 1), (84, 56.6), (94.6, 53, 1), (97, 66), (93, 78), (86.4, 86, 1), (78, 78), (73.4, 68)]), S[2], OUT); lit(p, sh, S[0]); lit(p, sh, S[3], -1, -1)
    ins = fill([(76.4, 59.4, 1), (85, 58.8), (93, 56, 1), (94.6, 66), (91, 76.4), (86, 82.6, 1), (79.6, 76), (75.8, 68)]); p.part(ins, K[2], S[4]); p.put({q for q in ins if q[0] < 85.6 - (q[1] - 70) * -.05}, K[1]); p.put(brush([(78, 62), (78.4, 70)], 1, 2, 1), K[0], ins)
    p.put(brush([(77, 73), (85, 65.6), (94, 69)], 2.6, 3.2, 2.6), S[1], ins); p.put({q for q in brush([(77, 73), (85, 65.6), (94, 69)], 2.6, 3.2, 2.6) if q[0] > 85}, S[2], ins)
    return p

# ---------------------------------------------------------------- Ghost: caught half faded, in its sheet
BAYER = ((0, 8, 2, 10), (12, 4, 14, 6), (3, 11, 1, 9), (15, 7, 13, 5))
def fade(p, y0, y1, lines):
    """The lower part gone from the paper, the colour first and then the line."""
    im = Image.new('RGBA', (N, N)); thin = lambda q, k: (BAYER[q[1] % 4][q[0] % 4] + .5) / 16 > (q[1] - y0) / (y1 - y0) - k
    for q in near(set(p.px)):
        t = (q[1] - y0) / (y1 - y0)
        if 0 <= q[0] < N and 0 <= q[1] < N and thin(q, .62): im.putpixel(q, rgba(lines[0] if t < .1 else lines[1] if t < .55 else lines[2]))
    for q, c in p.px.items():
        if 0 <= q[0] < N and 0 <= q[1] < N and thin(q, 0): im.putpixel(q, rgba(c))
    return im

def ghost():
    p = Pic(); I = ['f8ffff', 'd2e9f0', 'a4cad6', '7298ad', '455e78']; F = ['e9ecdc', 'c6ccba', '9ca598', '707a77', '434a58']; W = ['d0f2ee', '8fd3d3', '5ca9b1', '3f7b89', '2b5166']; BL = 'dba09c'
    p.finish = lambda q: fade(q, 52, 89, (OUT, '4d6a7c', '8fb0b4'))
    # bare legs, knees together
    for a, k, f, s in (((41, 66), (47, 75), (41, 84.4), -1), ((59, 66), (52.6, 75), (60, 84.4), 1)):
        l = p.part(brush([a, k, f], 8, 5.6, 4.6), F[1 if s < 0 else 2], F[4]); lit(p, l, F[0 if s < 0 else 1]); p.part(brush([(f[0] - 1, 84), (f[0] + s * 5, 84.6)], 4, 4.6, 3), F[1], F[4])
    # hair at the back
    p.part(fill([(33, 30, 1), (24, 27, 1), (30, 22), (21, 16, 1), (31, 14), (25, 4.6, 1), (36, 8), (37, 1, 1), (45, 6), (52, 1.4, 1), (54, 8), (62, 6, 1), (61, 14), (62, 24, 1), (48, 34, 1)]), I[2], OUT)
    # the arm behind: palm out, do you mind
    arm = p.part(brush([(62, 42), (72, 51), (81, 39)], 7, 6, 4.6), F[2], F[4]); lit(p, arm, F[1])
    for a, b in (((79, 34), (73.4, 28)), ((81, 32), (78.6, 23.6)), ((84, 32), (85.4, 23.4)), ((86, 34), (91.6, 27.4)), ((86, 38), (93, 36.6))):
        g = p.part(brush([a, ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2), b], 4, 3.6, 3.2), F[1], F[4]); lit(p, g, F[0])
    pm = p.part(oval(82.6, 36, 5.6, 5.8), F[1], F[4]); p.put(near(pm) & set(p.px) - {q for q in near(pm) if q[1] > 38}, F[1]); lit(p, pm, F[2], -1, -1); p.put(stroke([(79.6, 36), (82.6, 38.6), (85, 40.4)]) | stroke([(80.6, 33.6), (85, 34.8)]), F[2], pm)
    # shoulders and neck, with frost behind
    for x, s in ((33, -1), (63.4, 1)):
        t = p.part(fill([(x - s * 6, 45, 1), (x - s * 4, 38), (x + s * 2, 36), (x + s * 7, 33.6, 1), (x + s * 5.6, 39), (x + s * 9, 41, 1), (x + s * 4, 44)]), I[1 if s < 0 else 2], OUT); lit(p, t, I[0 if s < 0 else 1]); lit(p, t, I[3], -1, -1)
    to = p.part(fill([(43, 30), (43, 36), (34, 39), (31, 47), (34, 54), (62, 54), (66, 46), (62, 39), (54, 36), (54, 30)]), F[1], F[4]); p.ball(to, (46, 46), (22, 18), F, (1.1, .5, -.1, -.7)); p.tidy(to); p.put(stroke([(39, 41), (46, 43), (48, 42)]) | stroke([(51, 42), (54, 43), (60, 41)]), F[3], to); p.put(brush([(42, 35), (48, 38.4), (55, 35)], 3, 4, 3), F[3], to)
    # the sheet
    sh = p.part(fill([(33, 49), (48, 47), (64, 48.6), (65.4, 58), (66, 73, 1), (56, 74), (48, 73), (40, 74.4), (31, 73, 1), (32, 58)]), W[1], W[4]); p.put(fill([(57, 48), (64, 48.6), (65.4, 58), (66, 73, 1), (58, 74), (58, 60)]), W[2], sh)
    for a in (((46, 52), (39, 58), (32, 61)), ((47, 54), (41, 64), (35, 70)), ((49, 56), (46, 66), (43, 74))): p.put(brush(a, 1, 2.6, 2), W[2], sh)
    p.put(brush([(44, 52), (38, 56), (33, 58)], .6, 1.8, 1), W[0], sh); fl = p.part(fill([(50, 50, 1), (58, 50, 1), (61, 62), (60, 74, 1), (51, 74, 1), (52, 62)]) & sh, W[1], W[4]); lit(p, fl, W[0], 1, 0)
    for d in (3, 6): p.put(brush([(50 + d, 51), (52.4 + d, 62), (51.4 + d, 74)], 1.3, 1.3, 1.3), 'fff8ea', fl)
    ro = p.part(brush([(33, 49.4), (48, 48), (64, 49)], 4, 4.4, 4), W[1], W[4]); lit(p, ro, W[0], 0, 1)
    kn = p.part(fill([(47, 48), (54, 45), (58, 52), (55, 60, 1), (52, 55), (50, 58, 1), (46, 53)]), W[1], W[4]); lit(p, kn, W[0]); lit(p, kn, W[3], -1, -1)
    p.put({q for q, k in p.px.items() if q[1] > 72 and k in (F[4], W[4])}, F[2])
    # the arm in front, holding on
    ar = p.part(brush([(33, 44), (28.6, 55), (46, 51.4)], 7.4, 6.6, 5), F[1], F[4]); lit(p, ar, F[0]); lit(p, ar, F[2], -1, -1); p.rows(43, 45, ['....eeeeee.', '.eeabbbbce.', 'eabbeeeeee.', 'ebbbbbbbbce', 'ebbbeeeeee.', 'ebbbbbbbce.', 'ebbceeeee..', '.ebbbbbce..', '..eeeeee...'], dict(zip('abcde', F)))
    # the face
    T, o, dot = head(-9, (47, 20), .96)
    ear(p, T, -1, F, .9)
    f = p.part(fill(T([(-12.6, -8), (-13.6, 2), (-11.4, 10), (-5, 15.4), (1, 17), (7, 15), (12, 9), (13.4, 1), (12.6, -8), (0, -14)])), F[1], F[4]); p.ball(f, o(-1, 1), (16, 20), F, (1.02, .5, -.04, -.5)); p.tidy(f)
    p.put(oval(*o(-8, 8.4), 3.4, 2.2) | oval(*o(9, 7.4), 2.6, 2.2), BL, f)
    for x, w in ((-5.6, 4.6), (6.4, 4.4)):
        e = oval(*o(x, 1), w, 5.2); p.put(near(e), F[4], f); p.put(e, WHT); q = o(x + 1.6, 1); p.put(oval(*q, 1.6, 1.8), '3f7b89', e); p.put({at(q), at((q[0], q[1] + 1))}, DRK, e); p.put({at((q[0] - 1, q[1] - 1))}, 'ffffff', e)
        p.put(brush(T([(x - 3.6, -7.4), (x, -9.4), (x + 3.6, -7.8)]), 1, 2, 1), I[3], f)
    p.put(stroke(T([(1.4, 6.6), (3, 7.6), (1.6, 8.2)])), F[3], f); m = oval(*o(2.4, 12), 2.4, 2.6); p.put(m, DRK, f); p.put({at(o(2.4, 13.4)), at(o(3.2, 13.4))}, 'b5605e', m)
    # hair in front, on end
    h = p.part(fill([(31, 24, 1), (28, 17), (30, 12), (26, 5, 1), (35, 9), (36, 1.6, 1), (43, 7), (49, 1.4, 1), (52, 7.6), (60, 4, 1), (58.6, 11), (62, 19, 1), (57, 14), (54, 16, 1), (51, 12.4), (46, 16.4, 1), (43, 13), (38, 18, 1), (36, 15), (34, 19)]), I[1], F[4])
    for a in (((33, 18), (30, 12), (27, 6)), ((40, 12), (38, 7), (36, 3)), ((47, 11), (48.6, 6), (49, 2.6)), ((54, 11), (56.4, 7.6), (59, 5))): p.put(brush(a, 2, 2, .8), I[0], h); p.put(brush([(q[0] + 2.4, q[1] + 1) for q in a], 1.6, 1.8, .4), I[2], h)
    return p

# ---------------------------------------------------------------- Shade: a hole in the page, and somebody in it
def shade():
    SHADOW = 'd8c394'; p = Pic(); p.meant = ('6b4f44', 'ffffff'); V = ['6d5074', '4a3352', '31223a', '1d1425', '100b15']; A = ['7fb0d6', '44749f', '27507a', '193a5e', '10233c']; R = ['fffbee', 'f7ebcf', 'e2cea3', 'b6976d', '6b4f44']; c = (56, 59)
    H = lambda t, k=0: (c[0] + (29 + k + 1.6 * math.sin(3 * t + 1)) * math.cos(t), c[1] + (17.4 + k * .9 + 1.2 * math.sin(5 * t)) * math.sin(t))
    # the page, burst from inside: each tongue folds out over it and rolls at the tip
    for a, b, h in ((258, 302, 6), (210, 258, 11), (302, 348, 12), (168, 210, 13), (348, 392, 15), (124, 168, 12), (32, 78, 11), (78, 124, 10)):
        a, b = math.radians(a), math.radians(b); m = (a + b) / 2 + .04; w = (b - a) * .27; e, g, f = H(m - w, h), H(m, h), H(m + w, h)
        body = fill([(*H(a, -2), 1), (*H(a + .03, 1), 1), (*e, 1), (*f, 1), (*H(b - .03, 1), 1), (*H(b, -2), 1), (*H(m, -4), 1)]); roll = brush([e, g, f], 4.8, 5.4, 4.8)
        p.put({(x + 2, y + 2) for x, y in body | roll} - set(p.px), SHADOW)
        p.part(body, R[2], R[4]); p.put(brush([H(a + .05, 1), H(m, 1.6), H(b - .05, 1)], 2, 2.6, 2), R[1], body); p.put(brush([H(a + .05, 0), H(m, .4), H(b - .05, 0)], 1, 1.2, 1), R[0], body)
        p.put({(x + 1, y + 1) for x, y in roll}, R[3], body); p.part(roll, R[1], R[4]); lit(p, roll, R[2], -1, -1); lit(p, roll, R[0]); z = f if math.cos(m) > 0 else e; p.put(oval(*z, 1.9, 1.9), R[3], roll); p.put({at(z)}, R[4])
    ho = {(x, y) for x in range(N) for y in range(N) if math.hypot(x + .5 - c[0], y + .5 - c[1]) < math.hypot(*(i - j for i, j in zip(H(math.atan2((y + .5 - c[1]) / 17.4, (x + .5 - c[0]) / 29)), c)))}
    p.part(ho, V[4], R[4])
    # what is in it
    sh = fill([(28, 82), (32, 68), (44, 62), (68, 62), (80, 68), (84, 82)]) & ho; p.put(sh, V[3]); lit(p, sh, V[2])
    hd = fill([(40, 66), (38.6, 56), (44, 47), (56, 44), (68, 47), (73.4, 56), (72, 66), (64, 73), (48, 73)]) & ho; p.part(hd, V[3], V[4]); p.put(brush([(41, 60), (44, 50), (55, 46)], 1, 3, 1), V[2], hd)
    for s in (-1, 1):
        M = lambda l: [(c[0] + s * q[0], q[1] + (.0 if s < 0 else 1.4)) for q in l]
        for l, w in (((6, 50), (11, 38), (24, 31), (38, 30), (49, 17)), (5.4, 7, 2)), (((11, 40), (11, 30), (16, 16)), (5, 4.6, 1.8)), (((22, 33), (22, 21), (29, 5)), (6, 5, 1.8)), (((35, 31), (34, 21), (42, 6)), (6, 4.8, 1.8)):
            an = p.part(brush(M(l), *w), A[2], OUT); lit(p, an, A[3], -1, -1); lit(p, an, A[1]); p.put({q for q in an if (q[0] - 1, q[1]) not in an and s < 0}, A[0] if w[0] > 5 else A[1])
        jo = brush(M(((7, 48), (12, 38), (24, 32), (36, 31))), 2, 3.4, 2.4); p.put(jo, A[2]); p.put(brush(M(((7, 46), (13, 36), (24, 30.6), (36, 29.6))), 1, 1.6, 1), A[1])
    # eyes, wide, over the edge
    for x, y, r in ((47.6, 58.4, 5.8), (64.6, 58, 6.4)):
        e = oval(x, y, r, r + .6); p.put(near(e), V[4], hd); p.put(e, 'f6f1d6'); p.put({q for q in e if q[1] > y + r * .45}, 'c9c6b8'); q = (x + 1.8, y + .6); p.put(oval(*q, 2.5, 3), V[4], e); p.put({at((q[0] - 1, q[1] - 1.4)), at((q[0], q[1] - 1.4))}, 'ffffff', e)
    p.put(brush([(40.6, 52), (46, 49.4), (51, 51.4)], 1, 2.4, 1), V[1], hd); p.put(brush([(60, 50.4), (66, 48), (71.4, 51.4)], 1, 2.4, 1), V[1], hd)
    # its fingers on the paper
    for x, s in ((40, -1), (72, 1)):
        for k in (0, 2, 1): u = x + (k - 1) * 5; g = p.part(brush([(u - s * .6, 72), (u, 74.6), (u + s * .4, 79 + (k == 1) * 1.4)], 4, 4.4, 3.4), V[2], OUT); lit(p, g, V[0]); lit(p, g, V[3], -1, -1)
    paper = {q for q in p.px if p.px[q] in R}; shadow = {q for q, c_ in p.px.items() if c_ == SHADOW}; p.finish = lambda q: page(q, paper, shadow)
    return p

# ---------------------------------------------------------------- Golem: all there, but for one
def golem():
    p = Pic(); p.meant = ('ffffff',); Q = ['d3c19d', 'a8916f', '806a52', '58473c', '342a2c']; G = ['f4f2e6', 'cfcfc4', 'a2a29d', '727278', '47444f']
    def rock(pts, C=Q, k=(-.42, .4), a=(.75, 1), line=None):
        m = p.part(fill([(x, y, 1) for x, y in pts]), C[2], line or C[4]); xs, ys = [q[0] for q in m], [q[1] for q in m]; cx, cy, w, h = (min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2, (max(xs) - min(xs)) / 2 + 1, (max(ys) - min(ys)) / 2 + 1
        t = lambda q: (q[0] - cx) / w * a[0] + (q[1] - cy) / h * a[1]
        p.put({q for q in m if t(q) < k[0]}, C[1]); p.put({q for q in m if t(q) > k[1]}, C[3]); lit(p, {q for q in m}, C[1]); p.put({q for q in m if (q[0] - 1, q[1] - 1) not in m and t(q) < k[0]}, C[0]); return m
    heart = lambda x, y, k=1, d=0: fill(turn([(0, -4 * k, 1), (4 * k, -8 * k, 1), (9 * k, -6.4 * k, 1), (10 * k, -1 * k, 1), (5.4 * k, 5.4 * k, 1), (0, 10 * k, 1), (-6 * k, 5 * k, 1), (-10 * k, -1 * k, 1), (-8.6 * k, -6.6 * k, 1), (-4 * k, -8 * k, 1)], d, (x, y)))
    # behind: the plates on his shoulders, the hump
    rock([(26, 32), (17, 25), (11, 14), (11, 3), (20, 9), (29, 17), (34, 28)], G); rock([(68, 24), (74, 14), (79, 5), (84, 13), (85, 23), (78, 31)], G, (-.6, .1))
    for x, s in ((40, -1), (65, 1)):
        rock([(x - 9, 68), (x + 9, 68), (x + 10, 78), (x + 8 + s * 2, 87), (x - 8 + s * 2, 87), (x - 10, 78)])
        for k in (-1, 0, 1): rock([(x + s * 2 + k * 6 - 3, 83), (x + s * 2 + k * 6, 80.4), (x + s * 2 + k * 6 + 3, 83), (x + s * 2 + k * 6 + 2.6, 87), (x + s * 2 + k * 6 - 2.6, 87)])
    bo = rock([(17, 42), (23, 25), (35, 13), (51, 8), (66, 12), (78, 24), (84, 42), (82, 60), (71, 75), (34, 75), (22, 62)], k=(-.5, .46))
    for l in (((76, 48), (78, 56), (74, 61)), ((31, 58), (36, 63), (34, 70)), ((72, 66), (67, 69), (68, 74)), ((30, 22), (34, 27), (31, 33))): p.put(stroke(l), Q[4], bo)
    he = heart(53, 62, 1, -7); p.put(near(he), Q[4], bo); p.put({(x + 1, y + 1) for x, y in near(he)} - he, Q[1], bo); p.put(he, '1f1620'); p.put({q for q in he if (q[0] - 2, q[1] - 2) not in he}, Q[4]); p.put({q for q in he if (q[0] + 1, q[1] + 1) not in he}, Q[3])
    # head, low between them
    D = lambda l: [(x - 1, y + 7) for x, y in l]
    hd = rock(D([(41, 38), (39, 28), (43, 17), (51, 11), (62, 11), (70, 17), (74, 28), (72, 38), (64, 43), (48, 43)]), k=(.2, .8)); p.put(stroke(D([(48, 13), (50, 18), (47, 21)])) | stroke(D([(66, 40), (64, 36)])), Q[3], hd)
    for x, y in D(((50, 29.4), (63, 28.6))):
        e = fill([(x - 5, y - 4), (x + 5, y - 4), (x + 5, y + 3), (x, y + 4.4), (x - 5, y + 3)]); p.put(e, Q[4], hd); w = oval(x + .4, y, 3.7, 3.4); p.put(w, WHT, hd); p.put(oval(x + 2, y - 1.2, 1.7, 1.7), DRK, w); p.put({at((x + 1.4, y - 2))}, 'ffffff', w)
    rock(D([(43, 27.4), (44, 23.4), (55, 23), (56.6, 26.6), (50, 27.6)])); rock(D([(57.6, 21), (58, 17), (69, 14.4), (72.4, 18), (66, 21)]))
    p.put(stroke(D([(51, 37), (55, 36), (60, 37.4), (64, 35)])), Q[4], hd); p.put(stroke(D([(56, 39.4), (59, 39.6)])), Q[3], hd)
    # the arm he leans on: the lower half is still arriving
    rock([(8, 32), (18, 25), (30, 28), (34, 40), (26, 49), (11, 46)]); rock([(6, 50), (15, 47.6), (25, 51), (25, 59), (15, 62), (6, 58)])
    for k in (0, 2, 1): rock([(1.6 + k * 9.4, 81), (5 + k * 9.4, 77.4), (9.4 + k * 9.4, 80), (10 + k * 9.4, 87), (2 + k * 9.4, 87)])
    rock([(3, 71), (8, 65.4), (22, 65.4), (29, 71), (29, 78), (20, 82), (6, 81)])
    # and the one with what is left over
    rock([(70, 36), (79, 30), (88, 33), (91, 43), (84, 50), (73, 47)]); rock([(86, 52), (94, 47), (102, 51), (103, 61), (95, 66), (87, 61)]); rock([(92, 46), (93, 37), (101, 35), (107, 40), (105, 48), (98, 50)])
    Z = ['f6cba8', 'dc9a78', 'b26a55', '7c443e']; st = heart(95.4, 14.6, 1, 9); p.part(st, Z[2], OUT); p.put({q for q in st if q[0] * .5 + q[1] < 60}, Z[1]); p.put({q for q in st if q[0] * .8 + q[1] > 95}, Z[3]); lit(p, st, Z[0]); p.put(stroke([(99, 8), (97, 13), (100, 17)]), Z[3], st)
    rock([(85, 31), (91, 27), (102, 28), (107, 33), (101, 39), (89, 38)])
    for x, y in ((84.6, 23), (88.6, 26)): rock([(x - 2, y + 7), (x - 2.6, y), (x + .6, y - 2.6), (x + 3, y), (x + 3.4, y + 7)])
    rock([(103, 30), (102.6, 22), (105.4, 20), (108.4, 23), (108, 32)])
    for x, y in ((40, 14), (57, 12), (27, 38), (24, 47), (71, 40), (77, 66), (40, 70), (18, 30), (12, 40), (28, 33), (12, 54), (20, 57), (11, 70), (22, 76), (80, 36), (86, 44), (93, 54), (100, 60), (98, 40), (36, 74), (70, 78)):
        if p.px.get((x, y)) in Q[1:4]: k = Q.index(p.px[(x, y)]); p.put({(x, y), (x + 1, y)}, Q[k + 1]); p.put({(x, y + 1), (x + 1, y + 1)}, Q[k - 1])
    # small change, on its way
    for x, y, r in ((91, 74, 3), (99, 81, 3.4), (88, 84, 2.4), (107, 73, 2.2)): rock([(x - r, y), (x - r * .4, y - r), (x + r * .8, y - r * .7), (x + r, y + r * .5), (x, y + r)])
    return p

# ---------------------------------------------------------------- Mimic: laid its own table
def mimic():
    p = Pic(); p.meant = ('ffeaa0', 'ffe6fb', 'f6ecd8'); W = ['b9a0b2', '8f7489', '6b5367', '4a384a', '2b1f2e']; L = ['a39a70', '787150', '555038', '39352a', '221e1c']; O = ['ffeaa0', 'e6b545', 'b27c30', '774a2c', '452a28']; HOLE = '241026'; T_ = ['f6a0b0', 'dd6a8c', 'b0446f', '7c2f58', '4a1c3c']
    def leg(pts, back):
        a, k, f = pts; C = L[1:] + L[-1:] if back else L
        for u, v, w in ((a, k, (5, 4.6, 4)), (k, f, (4.4, 3.6, 1.4))): m = p.part(brush([u, ((u[0] + v[0]) / 2, (u[1] + v[1]) / 2 - 1), v], *w), C[2], OUT if not back else C[4]); lit(p, m, C[1]); lit(p, m, C[3], -1, -1)
        j = p.part(oval(*k, 3.2, 3), C[1], C[4]); lit(p, j, C[2], -1, -1); p.put({at((k[0] - 1, k[1] - 1))}, C[0])
    for l in (((34, 56), (21, 40), (4, 74)), ((80, 56), (93, 44), (108, 70)), ((46, 60), (40, 66), (36, 82)), ((68, 60), (73, 66), (78, 81))): leg(l, True)
    for l in (((34, 60), (20, 52), (9, 85)), ((38, 62), (27, 60), (20, 86)), ((79, 60), (93, 55), (103, 84)), ((76, 62), (87, 61), (92, 86)), ((52, 63), (48, 70), (46, 87)), ((62, 63), (66, 70), (66, 87))): leg(l, False)
    # the lid, thrown back
    li = p.part(fill([(26, 26, 1), (27, 14), (35, 6), (56, 2.4), (77, 6), (85, 14), (86, 26, 1)]), W[2], OUT)
    pl = {q: sum(q[1] - ((q[0] + .5 - 56) / 30) ** 2 * 4.4 >= y for y in (7.4, 13, 19)) for q in li}
    for q, k in pl.items(): p.px[q] = W[3] if pl.get((q[0], q[1] + 1), k) != k else W[(1, 1, 2, 2)[k]]
    p.put({q for q in li if q[0] > 76 and p.px[q] == W[2]}, W[3]); p.put({q for q in li if q[0] > 76 and p.px[q] == W[1]}, W[2]); p.put(brush([(38, 8.6), (50, 5), (60, 4.6)], 1, 2, 1), W[0], li)
    for x in (34, 78): b = p.part(brush([(x + (56 - x) * .16, 5), (x, 14), (x - (56 - x) * .06, 26)], 5, 5, 5) & li, O[2], W[4]); lit(p, b, O[1]); p.put({(at((x, 11))), at((x - .6, 20))}, O[0])
    ri = p.part(brush([(26, 25.4), (56, 23.4), (86, 25.4)], 4.6, 4.6, 4.6), O[2], W[4]); lit(p, ri, O[1], 0, 1); lit(p, ri, O[3], 0, -1); p.put({(x, 24 if 40 < x < 72 else 25) for x in (30, 44, 56, 68, 82)}, O[0])
    # the dark, and who looks out of it
    mo = p.part(fill([(28, 27, 1), (56, 25.6), (84, 27, 1), (85, 44, 1), (27, 44, 1)]), HOLE, OUT)
    for x, y, r in ((44.6, 36, 5.8), (62.4, 36.2, 5.8), (33, 36.4, 2.7), (76, 35.6, 2.9)):
        e = oval(x, y, r, r * .96); p.put(near(e), '5b2560', mo); p.put(e, 'f08ae6', mo); p.put({q for q in e if q[1] > y + r * .36}, 'b45ac0', mo); u = (x + r * .34, y - .4); p.put(oval(*u, max(1, r * .28), r * .62), HOLE, e); p.put({at((x - r * .36, y - r * .46)), at((x - r * .36 + 1, y - r * .46))}, 'ffe6fb', e)
    for x in range(31, 85, 7): p.put(near(z := fill([(x - 2.8, 26, 1), (x + 2.8, 26, 1), (x + .2, 30.4 + (x % 3) * .5, 1)])), HOLE, mo); p.put(z & mo, WHT); p.put({q for q in z & mo if q[0] > x + .4}, 'cbb7a6')
    # the box
    bx = p.part(fill([(27, 43, 1), (85, 43, 1), (82, 64, 1), (30, 64, 1)]), W[2], OUT)
    for y in (49.6, 56.6): p.put({q for q in bx if q[1] == int(y)}, W[4]); p.put({q for q in bx if q[1] == int(y) + 1}, W[1])
    p.put({q for q in bx if q[0] > 75}, W[3]); p.put(stroke([(40, 46), (48, 47)]) | stroke([(66, 60), (74, 60)]) | stroke([(36, 53), (42, 53)]), W[3], bx)
    for x in (33.4, 78.6): b = p.part(fill([(x - 3, 43, 1), (x + 3, 43, 1), (x + 2.8, 64, 1), (x - 2.4, 64, 1)]) & bx, O[2], W[4]); lit(p, b, O[1], 1, 0); p.put({at((x, 47)), at((x, 60))}, O[0])
    for x in range(34, 82, 7): p.put(near(z := fill([(x - 2.8, 45, 1), (x + 2.8, 45, 1), (x - .2, 40.8 - (x % 3) * .4, 1)])), HOLE, mo); p.put(z, WHT); p.put({q for q in z if q[0] > x + .4}, 'cbb7a6')
    ru = p.part(brush([(27, 44.6), (56, 45.4), (85, 44.6)], 4.4, 4.4, 4.4), O[2], W[4]); lit(p, ru, O[1], 0, 1); lit(p, ru, O[3], 0, -1)
    # napkin, tied behind
    N_ = ['fffaf0', 'efe3dc', 'c8b3bd', '8d7690']
    for a in ([(28, 47, 1), (20, 42), (12, 30, 1), (20, 29, 1), (24, 27, 1), (27, 38)], [(28, 45, 1), (18, 43), (8, 41, 1), (9, 47, 1), (7, 53, 1), (19, 51)]):
        k = p.part(fill(a), N_[1], OUT); p.put({q for q in k if (q[0] + q[1]) % 10 < 3 or (q[0] - q[1]) % 10 < 3}, 'e8938c'); lit(p, k, N_[0]); lit(p, k, N_[2], -1, -1)
    na = p.part(fill([(30, 46, 1), (56, 48), (82, 46, 1), (76, 54), (66, 63), (56, 70, 1), (46, 63), (36, 54)]), N_[1], W[4])
    p.put({q for q in na if (q[0] + q[1]) % 10 < 3 or (q[0] - q[1]) % 10 < 3}, 'e8938c'); p.put({q for q in na if (q[0] + q[1]) % 10 < 3 and (q[0] - q[1]) % 10 < 3}, 'c4504f');
    p.put({q for q in na if (q[0] + 1, q[1] + 1) not in na}, N_[3]); p.put(brush([(31, 47), (56, 49.4), (81, 47)], 2, 2.6, 2), N_[0], na); kn = p.part(oval(28.6, 46.6, 3, 3), N_[1], OUT); lit(p, kn, N_[0])
    # the tongue, and what is on it
    to = p.part(brush([(62, 43), (78, 46), (94, 43), (103, 33)], 9, 10, 6), T_[1], T_[4]); lit(p, to, T_[2], -1, -1); lit(p, to, T_[2], 0, -1); p.put(brush([(62, 40.6), (78, 43), (92, 40.4), (101, 33)], 1, 2, 1), T_[0], to); p.put(stroke([(64, 44), (78, 46.6), (92, 44), (99, 38)]), T_[3], to)
    co = p.part(oval(90.4, 32.4, 7, 7.4), O[1], OUT); p.put({q for q in co if (q[0] + 1, q[1] + 1) not in co or (q[0] + 2, q[1] + 1) not in co}, O[2]); p.put(near(oval(90, 32, 4.4, 4.8)), O[2], co); lit(p, co, O[0]); p.put(oval(90, 32, 1.7, 2.6), O[3], co); p.put({(88, 28), (87, 29)}, O[0])
    return p

# ---------------------------------------------------------------- Imp: holds its nose and goes
EMBER = ['ffa184', 'ea6450', 'bd3e2c', '801d1c', '430f1c']
HORN = ['fffdf0', 'f6e8c4', 'd3b88c', '98775c', '56403e']
def horn(p, pts, w, rings=3):
    m = p.part(brush(pts, *w), HORN[1], OUT); lit(p, m, HORN[0]); lit(p, m, HORN[2], -1, -1); path = curve(pts, False, 24)
    for k in range(rings): a = path[int(len(path) * (.12 + k * .16))]; p.put({q for q in m if abs((q[0] + .5 - a[0]) * (path[-1][0] - pts[0][0]) + (q[1] + .5 - a[1]) * (path[-1][1] - pts[0][1])) < 9}, HORN[2], m)
    return m

def imp():
    p = Pic(); R = EMBER; Y = ['fff0b8', 'ffbd5e', 'e4873a', 'a04d2a', '552626']; M = ['d9694a', 'a63c34', '762532', '4c1a2b', '2b101f']; K = ['93939c', '6c6c77', '4b4b56', '34343f', '1f1e28']
    p.part(oval(58, 84.6, 23, 2.7), '6a4a5c', OUT); p.put(oval(58, 84.6, 15, 1.4), '4c3047')
    # wings, up: he is on his way down
    for near_ in (False, True):
        X = (lambda l: [(40 - q[0] * .82, q[1] + 6, *q[2:]) for q in l]) if near_ else (lambda l: l)
        w = p.part(fill(X([(0, 44, 1), (8, 24), (20, 11), (36, 5, 1), (43, 20), (45, 38, 1), (37, 33), (32, 44, 1), (25, 39), (18, 50, 1), (10, 46)] if near_ else [(58, 44, 1), (62, 26), (71, 11), (86, 3, 1), (95, 11), (99, 24, 1), (91, 20), (86, 28, 1), (79, 24), (72, 38, 1), (66, 38)])), M[1 if near_ else 2], OUT)
        for l in (((29, 13), (37, 22), (41, 34)), ((21, 18), (28, 28), (31, 40)), ((13, 26), (18, 36), (17, 46))) if near_ else (((82, 9), (90, 13), (95, 20)), ((74, 14), (81, 18), (85, 25)), ((66, 24), (71, 28), (71, 35))): p.put(brush(X(l), 1, 5, 3), M[2 if near_ else 3], w)
        for l in (((36, 6), (42, 20), (44.6, 37)), ((34, 7), (33, 25), (32, 42)), ((32, 9), (23, 28), (18, 48))) if near_ else (((86, 4), (94, 12), (98, 23)), ((84, 5), (87, 14), (86, 26)), ((82, 6), (75, 19), (72, 36))): p.put(brush(X(l), 2.2, 1.8, 1), M[3 if near_ else 4], w)
        b = p.part(brush(X([(1, 44), (8, 24), (20, 11), (35, 6)] if near_ else [(59, 43), (62.6, 26), (71.4, 11.6), (85, 4)]), 4.4, 4, 2.6), R[2 if near_ else 3], M[4]); lit(p, b, R[1 if near_ else 2])
    # tail
    p.part(brush([(38, 70), (24, 77), (13, 71), (14, 61)], 4.4, 4, 2.6), R[2], OUT); p.put(brush([(37, 69), (24, 75.4), (13.4, 70), (13.6, 62)], 1, 1.6, 1), R[1]); t = p.part(fill([(15.4, 50, 1), (20.6, 62, 1), (14.6, 60), (7.6, 61.4, 1)]), R[2], OUT); lit(p, t, R[1])
    # the far foot and arm
    for l, w in (([(74, 60), (80, 64), (80, 69)], (8, 7, 5)), ([(79, 69), (85, 71.6), (91, 69.6)], (5, 6, 4.6))): m = p.part(brush(l, *w), R[3], OUT); lit(p, m, R[2])
    a = p.part(brush([(72, 56), (84, 54), (86, 42)], 7, 6.6, 5), R[2], OUT); lit(p, a, R[1]); lit(p, a, R[3], -1, -1)
    # back, belly, trunks
    bo = p.part(fill([(42, 40), (34, 50), (32, 62), (40, 72), (54, 73), (64, 64), (66, 50), (60, 42)]), R[2], OUT); p.put(brush([(37, 48), (34.6, 58), (38, 68)], 2, 3.4, 1), R[1], bo)
    tr = p.part(fill([(31.6, 60, 1), (40, 61), (52, 55, 1), (64, 58), (62, 68), (54, 75.6), (42, 76), (33.6, 70)]), K[2], OUT); lit(p, tr, K[1]); lit(p, tr, K[3], -1, -1); p.put(brush([(33.4, 62), (36.6, 69), (42, 73.6)], 1, 2, 1), K[1], tr)
    # the near leg: thigh, shin, foot
    th = p.part(brush([(50, 66), (60, 59), (71, 51.4)], 13, 12, 10), R[2], OUT); p.ball(th, (61, 58), (17, 14), R, (1.3, .74, .0, -.6)); p.tidy(th); cu = brush([(48, 67), (59, 60)], 15, 15, 14) & th; p.put(cu, K[2]); p.put({q for q in cu if (q[0] - 1, q[1] - 1) not in th or (q[0] - 2, q[1] - 1) not in th}, K[1]); p.put({q for q in near(cu) if q in th}, K[4])
    sh = p.part(brush([(72, 51.6), (72, 61), (66, 71)], 9, 7, 5), R[2], OUT); lit(p, sh, R[1]); lit(p, sh, R[3], -1, -1)
    ft = p.part(brush([(63.6, 70), (67, 74), (74, 73.6)], 5, 6.4, 6), R[2], OUT); lit(p, ft, R[3], -1, -1); lit(p, ft, R[1])
    for x, y in ((74.4, 76), (77, 73.8), (77.6, 70.8)): to = p.part(oval(x, y, 2.4, 1.9), R[2], R[4]); lit(p, to, R[1])
    # the near arm, round the shins
    a = p.part(brush([(41, 47), (43, 61), (54, 64), (70, 60)], 7.4, 6.8, 5), R[1], OUT); lit(p, a, R[0]); lit(p, a, R[2], -1, -1); p.rows(68, 54, ['..eeeeee.', '.eaabbbbe', 'eabbeeeee', 'ebbbbbbbe', 'ebbbeeeee', 'ebbbbbbbe', 'ebbceeeee', '.ebbbbbe.', '..eeeee..'], dict(zip('abcde', R)))
    # head: ears, crest, two cheeks full of air
    T, o, dot = head(-3, (47, 30), 1)
    cr = p.part(fill(T([(-10, -6, 1), (-14, -12), (-15, -17), (-16.4, -22, 1), (-10.6, -20), (-8, -17), (-7, -22), (-10, -28.4, 1), (-1, -25), (2, -17), (6, -20), (6, -26, 1), (12, -20), (11, -14), (12, -7, 1)])), Y[2], OUT); p.put(fill(T([(-9, -8, 1), (-12.6, -14), (-13.6, -18.4, 1), (-9, -16), (-7, -13), (-4, -17), (-6, -24.6, 1), (0, -20), (2, -12), (7, -16), (8, -21, 1), (10, -16), (9, -8, 1)])), Y[1], cr); p.put(fill(T([(-7, -9, 1), (-9, -13.6, 1), (-5, -11), (-2, -14), (-2.4, -18.6, 1), (1, -13), (3, -9, 1)])), Y[0], cr)
    e = p.part(fill(T([(-12, 0, 1), (-20, -4), (-27, -10, 1), (-24, 2), (-15, 9, 1)])), R[1], OUT); p.put(fill(T([(-14, 1.6, 1), (-20, -1.4), (-24.4, -6.4, 1), (-22, 1), (-15.6, 6, 1)])), R[3], e)
    f = p.part(fill(T([(0, -13.6), (-9, -11.6), (-14, -4), (-16.6, 3), (-17, 9), (-13, 15), (-4, 16.6), (5, 17), (13, 15), (17.4, 10), (16.6, 4), (13.6, -4), (9, -11.6)])), R[1], R[4]); p.ball(f, o(-1, 2), (19, 20), R, (1.05, .42, -.2, -.75)); p.tidy(f)
    for x, r in ((-8, 6.6), (14, 5)): ck = oval(*o(x, 9), r, 5.8) & f; p.put(ck, R[1]); p.put({q for q in ck if (q[0] - 1, q[1] - 2) not in ck}, R[0]); p.put({q for q in ck if (q[0] + 1, q[1] + 1) not in ck}, R[2]); p.put({at(o(x - 2.4, 6)), at(o(x - 1.4, 6)), at(o(x - 2.4, 7))}, 'ffe0c8', f)
    horn(p, T([(-9, -9), (-14, -13), (-17, -19), (-14, -26)]), (6, 5, 1.4)); horn(p, T([(11, -9), (16, -12), (20, -18), (18, -25)]), (5.4, 4.6, 1.4))
    for x, k in ((-4, -1), (9, 1)): p.put(brush(T([(x + k * 4, -6), (x, -3.4), (x - k * 2.6, -2.6)]), 1.4, 2, 1.6), DRK, f); p.put(brush(T([(x + k * 4, .6), (x, -1.2), (x - k * 2.6, -2.6)]), 1, 1.8, 1.4), DRK, f); p.put(brush(T([(x + k * 4.6, -8), (x + k * 1, -10), (x - k * 2.6, -9)]), 1.4, 2.4, 1.6), Y[1], f)
    # a good handle of a nose, and the hand that shuts it
    p.put(stroke(T([(5, 14), (8, 13.2), (11, 13.8)])), DRK, f)
    n = p.part(fill(T([(4.6, 2.6), (3.6, 5.6), (7, 8.4), (13, 8.2), (19, 9), (23.4, 7), (23.4, 3), (19, 1.4), (13, 2.4), (8, 1.6)])), R[2], R[4]); lit(p, n, R[1]); p.put({q for q in n if (q[0], q[1] + 2) not in n}, R[3]); p.put({at(o(19.6, 3)), at(o(20.6, 3)), at(o(20.6, 4))}, 'ffe0c8', n)
    G = ['ffc4a4', 'f88a6c', R[1]]
    for l in (((84, 34), (82.6, 26), (85, 18.6)), ((86, 36), (90, 29.6), (95, 24)), ((87, 39), (93, 36), (99, 34.6))): g = p.part(brush(l, 4.4, 4, 3.2), G[1], OUT); lit(p, g, G[0]); lit(p, g, G[2], -1, -1)
    ha = p.part(fill([(78, 34), (85, 32), (90, 37), (89, 44), (82, 46), (77, 42)]), G[1], OUT); lit(p, ha, G[2], -1, -1); p.put(stroke([(82, 38), (85, 40), (84, 43)]), G[2], ha)
    for l in (((82, 43), (75, 45), (68, 40.4)), ((83, 34), (75, 27.6), (67, 30.4))): g = p.part(brush(l, 4.6, 4.8, 4), G[1], OUT); lit(p, g, G[0]); lit(p, g, G[2], -1, -1)
    return p

# ---------------------------------------------------------------- Iron Demon: its own stove
def iron_demon():
    p = Pic(); p.meant = ('f6ecd8', 'f6e8c4'); R = EMBER; I = ['c6c8d0', '8f919c', '63646f', '42424d', '252430']; H = ['fff8c4', 'ffd45a', 'ff9433', 'dc4b22', '7e1f1e']; SN = ['ffffff', 'dfeaf6', 'adc0dc', '7788ac']; K = ['83838d', '63636d', '47474f', '32323a', '1f1e26']
    # the far arm, forward and back
    a = p.part(brush([(78, 42), (92, 62), (99, 56)], 10, 9, 7), R[3], OUT); lit(p, a, R[2])
    # legs, short and together
    for x, s in ((60, 1), (40, -1)):
        l = p.part(brush([(x, 64), (x + 1, 72), (x + s, 79)], 15, 13, 11), R[2], OUT if s < 0 else R[4]); p.ball(l, (x, 72), (9, 14), R, (1.1, .5, -.15, -.7)); p.tidy(l)
        for k in (0, 1, 2): t = p.part(oval(x - 5 + k * 5.4, 84, 3.6, 3), R[1 if k < 2 else 2], R[4]); lit(p, t, R[0 if k < 2 else 1]); p.put({at((x - 5 + k * 5.4, 85)), at((x - 4 + k * 5.4, 85))}, HORN[1])
        an = p.part(brush([(x - 6, 78.4), (x, 79.6), (x + 7, 78)], 4, 4.6, 4), I[2], I[4]); lit(p, an, I[1], 0, 1)
    lo = p.part(fill([(40, 60, 1), (74, 58, 1), (70, 68), (64, 77, 1), (58, 72, 1), (54, 79, 1), (48, 72, 1), (44, 75, 1)]), K[1], K[4]); p.put(brush([(64, 60), (62, 72)], 4, 5, 2), K[2], lo); p.put(brush([(48, 62), (48, 71)], 2, 2, 1), K[0], lo)
    # a back like an oven
    bo = p.part(fill([(26, 52), (22, 38), (28, 24), (42, 15), (60, 14), (76, 22), (85, 36), (84, 52), (77, 64), (58, 71), (36, 67)]), I[2], OUT); p.ball(bo, (52, 40), (34, 28), I, (1.02, .74, .2, -.36)); p.tidy(bo)
    # what is lit inside
    fi = fill([(66, 38, 1), (72, 34, 1), (80, 35, 1), (85, 41, 1), (84, 51, 1), (77, 56, 1), (69, 54, 1), (63, 47, 1)]); p.put(near(fi), H[4], bo); p.put(fi, H[2], bo)
    p.put(fill([(69, 40, 1), (76, 37, 1), (82, 42, 1), (82, 49, 1), (76, 53, 1), (70, 51, 1), (66, 46, 1)]), H[1], bo); p.put(fill([(73, 42, 1), (79, 41, 1), (80, 47, 1), (75, 50, 1), (71, 47, 1)]), H[0], bo)
    for l in (((64, 45), (56, 42), (50, 46), (42, 42)), ((66, 39), (60, 32), (54, 33), (48, 26)), ((68, 54), (62, 58), (56, 56), (48, 61)), ((50, 46), (46, 52), (38, 53)), ((60, 32), (61, 25))): k = brush(l, 3, 2.4, 1); p.put(near(k), I[4], bo - fi); p.put(k, H[2], bo - fi); p.put(brush(l, 1.4, 1, .4), H[1], bo - fi)
    for x, y in ((25, 33), (37, 66), (66, 67)): p.put({(x, y), (x + 1, y)}, I[0], bo); p.put({(x, y + 1), (x + 1, y + 1)}, I[3], bo)
    # snow on the back
    sn = p.part(fill([(27, 27, 1), (33, 19), (44, 12), (58, 11), (64, 14, 1), (62, 18), (57, 16.6), (52, 20), (47, 18), (42, 23), (37, 21), (33, 27), (30, 26)]), SN[1], I[4]); lit(p, sn, SN[0]); lit(p, sn, SN[2], -1, -1)
    # head on his chest
    T, o, dot = head(9, (76, 24), .96)
    horn(p, T([(8, -9), (13, -13), (17, -18), (15, -23.4)]), (6, 5, 1.4)); 
    ea = p.part(fill(T([(-11, 0, 1), (-18, -5), (-24, -7, 1), (-21, 3), (-13, 8, 1)])), R[1], OUT); p.put(fill(T([(-13, 1, 1), (-18, -2.6), (-22, -4.6, 1), (-19, 2), (-14, 5, 1)])), R[3], ea)
    f = p.part(fill(T([(0, -14), (-9, -12), (-14, -4), (-14.6, 5), (-12, 13), (-6, 17.4), (1, 18), (8, 16), (13, 10), (14, 1), (13, -6), (9, -12)])), R[1], R[4]); p.ball(f, o(0, 0), (17, 19), R, (1.05, .4, -.2, -.72)); p.tidy(f)
    p.put({q for q in f if q[0] * -.12 + q[1] > 25.6 and (q[0] - 1, q[1] + 2) not in f}, H[1]); p.put({q for q in f if q[0] * -.12 + q[1] > 24 and (q[0], q[1] + 4) not in f and (q[0] - 1, q[1] + 2) in f}, H[2])
    ca = p.part(fill(T([(-15.6, 0, 1), (-15, -9), (-8, -15.6), (0, -17), (8, -15.6), (14.6, -9), (15, -3, 1), (9, -5.6), (3, -4, 1), (0, -7), (-4, -3.4, 1), (-9, -4)])), I[2], I[4]); p.ball(ca, o(0, -4), (17, 14), I, (1.0, .66, .1, -.4)); p.tidy(ca); lit(p, ca, I[1])
    horn(p, T([(-7, -11), (-13, -12.6), (-18.4, -14.6), (-20.6, -19.6)]), (7, 5.6, 1.4))
    for x in (-5.6, 6): p.put(brush(T([(x - 3.8, 3.2), (x, .6), (x + 3.8, 3)]), 1.4, 2.2, 1.4), DRK, f); p.put(stroke(T([(x - 3.4, 5.2), (x, 4), (x + 3.4, 5)])), R[3], f)
    p.put(oval(*o(-9, 8), 3, 2) | oval(*o(10.4, 7), 2.4, 2), 'ffa184', f); no = p.part(oval(*o(1.4, 6.6), 2.8, 2.2), R[2], R[4]); p.put({at(o(.4, 5.8)), at(o(1.4, 5.8))}, R[0])
    p.put(brush(T([(-5.4, 11), (1, 14), (7.4, 10.4)]), 1, 2.4, 1), DRK, f); p.put({at(o(-3.4, 12.6)), at(o(-3.4, 13.4))}, WHT); p.put({at(o(5.4, 12)), at(o(5.4, 12.8))}, WHT)
    s2 = p.part(fill(T([(-8, -16, 1), (-4, -19.4), (3, -20), (8, -17, 1), (6, -13.4), (2, -15), (-2, -12.6), (-5, -14.4)])), SN[1], I[4]); lit(p, s2, SN[0]); lit(p, s2, SN[2], -1, -1)
    # hands held up to it
    def hand(x, y, C, far):
        for k in (3, 2, 1, 0): g = p.part(brush([(x + 1 + k * 1.6, y + 2 - k * .6), (x + .4 + k * 3, y - 5 - (k in (1, 2)) * 1.4), (x - 1 + k * 4, y - 10 - (k in (1, 2)) * 1.6)], 4.4, 4, 3.4), C[1], R[4]); p.put({q for q in g if (q[0] - 1, q[1]) not in g}, H[1] if not far else H[2]); lit(p, g, C[2], -1, 0)
        m = p.part(oval(x + 3, y + 3, 6.6, 6), C[1], OUT); p.put({q for q in near(m) if q[1] < y + 3 and q in p.px}, C[1]); p.put({q for q in m if (q[0] - 1, q[1]) not in m or (q[0] - 2, q[1]) not in m}, H[1] if not far else H[2]); lit(p, m, C[2], -1, -1)
        t = p.part(brush([(x - 1, y + 4), (x - 4.6, y + 1), (x - 6, y - 3.4)], 4, 3.8, 3), C[1], R[4]); p.put({q for q in t if (q[0] - 1, q[1]) not in t}, H[1] if not far else H[2])
    hand(98, 46, [R[1], R[2], R[3]], True)
    a = p.part(brush([(43, 36), (43, 52), (58, 61), (84, 59.4)], 13, 11, 8.4), R[2], OUT); p.ball(a, (56, 46), (30, 20), R, (1.1, .46, -.3, -.8)); p.tidy(a); lit(p, a, R[1]); p.put({q for q in a if q[0] > 62 and (q[0], q[1] - 1) not in a}, H[1]); p.put({q for q in a if q[0] > 62 and (q[0], q[1] - 1) in a and (q[0], q[1] - 2) not in a}, H[2])
    cu = p.part(brush([(74, 56), (76, 60), (75.6, 65)], 5, 5, 5), I[2], I[4]); lit(p, cu, I[1], 1, 0)
    hand(88, 53, [R[0], R[1], R[2]], False)
    for l in (((25, 40), (30, 46), (27, 53), (33, 59)), ((30, 46), (35, 47)), ((44, 69), (50, 66), (57, 69.6))): k = brush(l, 2.6, 2.2, 1) & bo; p.put({q for q in near(k) if p.px.get(q) in I}, I[4]); k = {q for q in k if p.px.get(q) in I}; p.put(k, H[2]); p.put(brush(l, 1.2, 1, .4) & k, H[1])
    pa = p.part(fill([(32, 36), (34, 25), (44, 20), (55, 24), (58, 35), (52, 42), (40, 43)]), I[2], I[4]); p.ball(pa, (44, 32), (14, 12), I, (.99, .7, .14, -.4)); p.tidy(pa); lit(p, pa, I[1]); p.put(stroke([(34, 38), (45, 40), (56, 36)]), I[4], pa)
    for l in (((57, 34), (51, 32), (47, 35), (41, 33)), ((51, 32), (50, 28))): k = brush(l, 2.6, 2.2, 1) & pa; p.put(near(k), I[4], pa); p.put(k, H[2]); p.put(brush(l, 1.2, 1, .4), H[1], k)
    s3 = p.part(fill([(35, 26, 1), (39, 20), (46, 17), (54, 21, 1), (52, 25), (48, 23.6), (45, 28), (41, 25), (38, 28)]), SN[1], I[4]); lit(p, s3, SN[0]); lit(p, s3, SN[2], -1, -1)
    return p

def page(p, paper, shadow):
    """Paper keeps a soft line, being of the page; its shadow none; whoever comes out of it the usual one."""
    im = p.image()
    for q in near(set(p.px)):
        n = {r for r in near({q}) if r in p.px}
        if 0 <= q[0] < N and 0 <= q[1] < N and not n - paper - shadow: im.putpixel(q, rgba('8a6a50') if n & paper else (0, 0, 0, 0))
    return im

CAST = {f.__name__: f for f in (skeleton, boneknight, ghost, shade, golem, mimic, imp, iron_demon)}

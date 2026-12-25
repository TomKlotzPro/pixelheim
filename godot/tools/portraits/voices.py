"""The Hollow King and his men, Fafnyr, and the people met by the road. draw.py draws them."""
from kit import *

# ---------------------------------------------------------------- Fafnyr: too big for the picture, and so careful with the post
FAF = ['ffb45e', 'ee6f3a', 'c43c2c', '87212f', '4c1230']
HRN = ['fff8e2', 'efdfba', 'cbb08e', '957462', '5a3c46']
GLO = ['fff2a8', 'ffcb4a', 'f7932c']

def scales(p, m, at, r, glow, seam):
    """Big round scales over a shape, a lantern behind them: `glow` its panes from `at` outwards (None keeps the skin), `seam` their edges near and far."""
    arc = (0, 2, 3, 4, 4, 3, 2, 0)
    for x, y in m:
        d = min((y - 5 * k - arc[(x + 4 * k) % 8]) % 10 for k in (0, 1)); k = math.hypot((x - at[0]) / 1.35, y - at[1]) / r
        if d == 0: p.px[(x, y)] = seam[k > .62]
        else:
            c = glow[min(len(glow) - 1, int(k * len(glow) + (d < 2) * .6))]
            if c: p.px[(x, y)] = c

def fafnyr():
    p = Pic()
    # the smoke he holds his breath not to make
    sm = brush([(55.4, 27), (59, 20), (54.6, 14), (57.6, 8), (53, 4.6), (50.4, 8), (53, 9.4)], 2, 3.4, 1.4); p.put(sm, 'e9e3e6')
    p.put({q for q in sm if (q[0] + 1, q[1]) not in sm or (q[0], q[1] + 1) not in sm}, 'c2b8cf')
    # the far horn
    h = p.part(brush([(31, 15), (24, 8.6), (20.4, 2)], 6, 5, 1), HRN[2], HRN[4]); p.put(brush([(33, 15), (27, 9), (22, 3)], 3, 2, 0), HRN[3], h)
    # the neck, a lantern in it
    neck = p.part(fill([(14, 20), (8, 32), (5, 46), (3, 68, 1), (46, 68, 1), (45, 56), (38, 48), (30, 36)]), FAF[3], FAF[4])
    p.put(brush([(12, 26), (8, 42), (5, 66)], 4, 4, 5), FAF[2], neck)
    scales(p, {q for q in neck if q[1] > 42}, (28, 66), 20, [GLO[0], GLO[1], GLO[1], GLO[2], FAF[1], FAF[2], None], [FAF[2], FAF[4]])
    # the ear, a fin
    fin = p.part(fill([(18, 20, 1), (9, 21), (1.2, 17.4, 1), (4.6, 23.4), (4.4, 26.4), (1, 29.4, 1), (5.4, 32), (6.4, 35), (4, 40, 1), (10, 39.4), (18, 38, 1)]), FAF[3], FAF[4])
    for c in ([(16, 23), (9, 22.6), (2, 18)], [(16, 28), (9, 28), (2, 29.6)], [(16, 32), (10, 34.6), (5, 39.4)]):
        p.put(brush([(c[0][0], c[0][1] + 1.4), (c[1][0], c[1][1] + 1.4), c[2]], 2, 2, 0), FAF[2], fin); p.put(stroke(c), FAF[1], fin)
    # the lower jaw
    j = p.part(fill([(18, 42), (28, 40), (36, 39), (46, 40), (54, 40), (57, 42.6), (55, 46), (48, 47.6), (40, 49.6), (32, 53), (24, 54), (16, 51), (12, 44)]), FAF[2], FAF[4])
    p.put(fill([(12, 48), (24, 50.6), (34, 49), (46, 45), (58, 43), (58, 50), (24, 58), (12, 54)]), FAF[3], j)
    p.put({q for q in j if (q[0], q[1] + 1) not in j and 17 < q[0] < 42}, FAF[1])  # the lantern from below
    # the skull and the snout
    f = p.part(fill([(9.5, 30), (10.4, 23), (14.5, 16.4), (20, 12.6), (27, 11.4), (33, 13), (37, 17.4), (42, 20.8), (48, 22.4), (53, 21.4), (57.4, 22.4), (60.4, 26.6), (61, 32), (59.4, 37), (55, 40), (48.6, 41.2), (42, 40.6), (36.4, 38.8), (31.6, 36, 1), (29, 40.4), (24, 44.6), (16.6, 45), (11, 39.6)]), FAF[2], FAF[4])
    p.put(brush([(12, 32), (13, 21), (22, 14), (33, 15.4), (42, 23), (52, 24), (59, 28)], 6, 5, 2), FAF[1], f)
    p.put(brush([(15, 18.6), (24, 13), (32, 14)], 0, 2, 0), FAF[0], f); p.put(brush([(40, 21.4), (47, 23.4), (54, 22.6)], 0, 1.6, 0), FAF[0], f)
    p.put(brush([(34, 37), (41, 38.6), (49, 39), (59, 36)], 1, 3, 2), FAF[3], f); p.put(stroke([(31.6, 37), (31, 35), (29.4, 33.6)]), FAF[4], f)
    lip = [q for q in near(f) if 31 < q[0] < 42 and q[1] > 36 and (q[0], q[1] - 1) in f]; p.put({q for q in lip if q[0] > 33}, GLO[2]); p.put({q for q in lip if 35 < q[0] < 39}, GLO[1])  # and the fire he keeps behind his teeth
    # the cheek
    p.put(brush([(13, 32), (15.6, 38.6), (21, 42)], 3, 4.4, 0), FAF[1], f); p.put(brush([(28.6, 38), (24, 43), (18, 44.4)], 0, 2, 0), FAF[3], f)
    for x, y in ((41, 29), (46, 32), (37, 33), (20, 31), (24, 36), (19, 37)): p.put(stroke([(x - 1, y), (x, y + 1), (x + 1, y)]), 'a43227', f)
    # the horn
    h = p.part(brush([(22, 17), (12, 12.4), (4.6, 3)], 8, 7, 1), HRN[1], HRN[4]); p.put(brush([(22, 20), (12, 15), (5, 5)], 3, 2.6, 0), HRN[2], h); p.put(brush([(22, 14.6), (13, 10), (6, 3)], 0, 1.6, 0), HRN[0], h)
    for a, b in (((18, 12), (15.6, 18)), ((13, 9.6), (10.6, 14.6)), ((9, 6.6), (7, 10))): p.put(stroke([a, ((a[0] + b[0]) / 2 - .6, (a[1] + b[1]) / 2), b]), HRN[3], h)
    # the eye, under a heavy lid and an old brow
    p.put(fill([(22, 27), (27, 22), (37, 21), (39, 25), (36, 30), (27, 31)]), FAF[3], f)
    p.rows(24, 22, ['...llllllll...', '..llllllllll..', '.lllkkkkkkkll.', 'llkkkooookkkkl', '.kkooooowkkkak', '..aaaaaakkkkaa', '..aaaaaakkkkay', '...yyyyyykkyy.', '....mmmmmmmm..', '......mmmm....'],
           {'k': DRK, 'w': 'fffdf4', 'o': GLO[2], 'a': GLO[1], 'y': GLO[0], 'l': FAF[2], 'm': FAF[1]})
    b = p.part(brush([(20.6, 24), (27, 19), (38, 18.4)], 2, 4, 3), FAF[1], FAF[4]); p.put(brush([(22, 22), (28, 18), (36, 17.4)], 0, 1.6, 0), FAF[0], b)
    # the nostril
    p.rows(55, 26, ['.kk', 'kgk', 'kk.'], {'k': FAF[4], 'g': GLO[2]})
    # the letter
    env = p.part(fill([(42.6, 42, 1), (60, 44.4, 1), (58.4, 57.4, 1), (40.8, 55, 1)]), 'f7e7c4', OUT)
    p.put(fill([(41, 53, 1), (59, 55, 1), (58.8, 58, 1), (40.8, 55.4, 1)]), 'dcc08c', env)
    p.put(stroke([(42.6, 42.6), (50.4, 49.6), (59.6, 45)]), 'b08a56', env)
    p.put({(57, 56), (56, 56), (57, 55), (57, 54)}, '8a5a34', env); p.put({(56, 55), (57, 53)}, 'c79558', env)  # a little scorched, all the same
    w = p.part(oval(50.4, 50, 2.9, 2.8), 'c8362f', 'dcc08c'); p.put({(48, 48), (49, 48), (48, 49)}, 'f07a5a', w); p.put({(52, 51), (51, 52), (52, 50), (50, 52)}, '8a1f2a', w)
    # his teeth on it
    for x in (45, 54): p.rows(x, 40, ['www', 'wws', '.w.', '.w.'], {'w': HRN[0], 's': HRN[2]})
    return p

# ---------------------------------------------------------------- Rimefang: a hundred years of ice on its chin, and a light that has begun to melt it
def rimefang():
    p = Pic(); T = lambda pts: turn(pts, 14, (28, 27))
    I = ['f0f8ff', 'cce0f0', 'a3bfde', '7689bd', '363d70']; H = ['f3ead6', 'd3c5ae', 'a39488', '736470', '42344c']
    C = ['ffffff', 'dcf6ff', 'a2def5', '5fa9d8', '2f629e']; W = ['fff2b8', 'ffc766', 'f09a58', 'edcdb8']
    # the far horn, broken off long ago
    h = p.part(brush([(37, 18), (33, 10), (28.6, 5)], 11, 9, 7), H[2], H[4]); p.put(brush([(40, 17), (36, 9.6), (31, 4.6)], 5, 4, 2), H[3], h); p.put(stroke([(29, 13), (33, 11), (37, 8.4)]), H[4], h)
    p.rows(24, 1, ['....ww..', '..wwwww.', '.wwddwww', 'wwdddww.', 'wwddww..', '.wwww...', '..w.....'], {'w': H[0], 'd': H[3]})
    # the far brow, over the bridge of its nose
    p.part(fill(T([(6, -10, 1), (8, -17, 1), (11, -14.4), (14.6, -17, 1), (15, -14), (19, -14.6, 1), (17, -9, 1)])), C[2], C[4])
    # the neck, bowed, and the ice along its back
    n = p.part(fill([(18, 14), (11, 24), (8, 38), (5, 68, 1), (42, 68, 1), (37, 57), (33, 48), (30, 34)]), I[2], I[4]); p.put(fill([(22, 40, 1), (24, 52), (24, 68, 1), (44, 68, 1), (38, 56), (33, 46), (32, 38, 1)]), I[3], n); p.put(brush([(11, 36), (9, 50), (8, 66)], 2, 4, 5), I[1], n)
    for x, y in ((15, 44), (19, 50), (14, 56), (20, 61), (27, 56), (31, 62)): p.put(stroke([(x - 2, y), (x, y + 1.6), (x + 2, y)]), I[4] if x > 23 else I[3], n)
    for x, y in ((2.6, 36), (1.4, 46), (2.6, 56.6)): c = p.part(fill([(11, y - 1, 1), (6, y - .8), (x, y - 3, 1), (4.4, y + 2), (9.4, y + 6, 1)]), C[1], C[4]); p.put(fill([(11, y + 1.4, 1), (5, y + .8), (x, y - 3, 1), (4.4, y + 2), (9.4, y + 6, 1)]), C[2], c)
    # the lower jaw
    j = p.part(fill(T([(-10, 9), (4, 9), (16, 9), (27, 10), (29.6, 15), (27, 19.6), (18, 20), (8, 21), (-2, 24), (-11, 21)])), I[2], I[4]); p.put(fill(T([(-12, 18), (0, 19.6), (14, 17), (30, 16), (30, 24), (-12, 27)])), I[3], j)
    # the ice on its chin, begun to thaw
    c = brush([(25, 52.6), (36, 51.6), (52, 51)], 2, 3, 3)
    for x, w, L in ((30, 5, 56.4), (36, 5.4, 61), (42.4, 5, 57), (49, 7, 57.6)): c |= fill([(x - w / 2, 51, 1), (x + w / 2, 51, 1), (x + .8, L, 1), (x - .6, L, 1)])
    p.part(c, C[1], C[4]); p.put({q for q in c if (q[0] - 1, q[1]) not in c}, C[0], c); p.put({q for q in c if (q[0] + 1, q[1]) not in c}, C[3], c); p.put({q for q in c if (q[0] + 1, q[1]) in c and (q[0] + 2, q[1]) not in c and q[1] > 53}, C[2], c)
    g = {q for q in c if (q[0] + 1, q[1]) not in c and q[0] > 43}; p.put(g, W[2], c); p.put({q for q in g if q[1] > 53}, W[1], c)
    # the skull, and a snout like the bow of a ship
    f = p.part(fill(T([(-17, 0), (-15, -9), (-8, -14), (0, -14.6), (6, -12), (11, -12.6), (18, -12), (25, -8.6), (30, -6), (32.4, 0), (31.6, 8), (28, 12.4), (20, 12), (12, 12.6), (4, 11, 1), (1, 16), (-5, 19.6), (-12, 18), (-16.6, 10)])), I[1], I[4])
    p.put(fill(T([(34, 2, 1), (34, 14, 1), (0, 22, 1), (-14, 20, 1), (-10, 14), (-2, 9), (10, 5), (22, 5), (31, 2)])), I[2], f); p.put(brush(T([(3, 13), (12, 11), (22, 10.6), (31, 9)]), 1, 3, 3), I[3], f)
    p.put(brush(T([(9, -10), (17, -10), (25, -6)]), 1, 2.4, 1), I[0], f); p.put(brush(T([(-13, 4), (-10, 11), (-4, 15)]), 1, 4, 1), I[0], f)
    p.put(fill(T([(34, 1, 1), (30, 2.6), (27.6, 7), (18, 10), (12, 14, 1), (34, 15, 1)])), W[3], f); p.put({q for q in f if ((q[0] + 1, q[1]) not in f or (q[0], q[1] + 1) not in f) and q[0] > 46 and q[1] > 37}, W[1], f)
    p.rows(55, 30, ['.kk', 'kkk', 'kk.'], {'k': I[4]}); p.put(brush(T([(23, -3), (26, -6.4), (30, -4.6)]), 0, 1.8, 0), I[0], f)
    # the spears it remembers
    for a, w in (([(9, -13), (14, -6), (21, 5)], 1.9), ([(18.4, -13), (21, -8.4), (22.4, -4)], 1.5)): p.put(brush(T([(x + 1.3, y - .3) for x, y in a]), .8, w, 0), I[0], f); p.put(brush(T(a), .8, w, .6), I[3], f)
    p.put(stroke(T([(.6, 7.6), (2.4, 9.6), (1.4, 12)])), I[3], f)
    for x, y in ((33, 36), (39, 37), (22, 39), (53, 34)): p.put(stroke([(x - 1, y), (x, y + 1), (x + 1, y)]), I[2] if x > 50 else I[3], f)
    # the near horn, right round
    h = p.part(brush([(24, 16), (15, 6.6), (6.4, 13), (6.6, 25), (13.6, 31), (18.6, 27)], 11, 8, 2), H[1], H[4]); p.put(brush([(23, 13), (14, 4), (4.6, 13), (4.6, 24)], 1, 3, 1), H[0], h); p.put(brush([(22, 20), (14, 11), (10, 15), (10, 24), (14, 28)], 3, 3, 1), H[2], h)
    for a, b in (((23, 8), (17, 14.4)), ((7.6, 8.6), (11.6, 12.4)), ((1, 16), (10, 17)), ((2, 23.6), (10, 22)), ((5.6, 31), (11.4, 25.6))): p.put(stroke([a, ((a[0] + b[0]) / 2 + .6, (a[1] + b[1]) / 2), b]), H[3], h)
    s = fill([(1, 11.4, 1), (4, 2, 1), (14, -2), (24, 1, 1), (26, 8.6, 1), (21, 6.4), (18, 8.6), (15, 5.4), (12, 6), (10, 9.6), (7.6, 8.6)]) & h; p.put({(x, y + 1) for x, y in s} - s, H[3], h); p.put(s, C[1]); p.put(brush([(8, 6), (14, 2.6), (20, 4)], 1, 2, 1), C[0], s)
    # the eye on the light, under a lid it can hardly hold up
    p.rows(23, 20, ['...........mmm..', '......mmmmmdddm.', '..mmmmddddddddd.', '.mdddddddddddkk.', '.ddddddddkkkkkk.', '.dddkkkkkciikkkm', '..kkkccciiikkkgm', '..msscccciikkwg.', '...msssccciikg..', '..m..msssssmmm..', '...mm.......mm..', '.....mmmmmmm....'],
           {'m': I[3], 'd': I[2], 'k': DRK, 'i': C[3], 'c': C[2], 's': I[0], 'g': W[1], 'w': W[0]})
    # an old man's eyebrow, all rime
    b = p.part(brush([(41, 15.4), (31, 16), (20, 23)], 3.4, 5, 1.4) | fill([(37, 16, 1), (34, 22, 1), (31, 17, 1)]) | fill([(30, 18, 1), (26, 24, 1), (24, 20, 1)]) | fill([(25, 19, 1), (17.6, 27, 1), (19, 22, 1)]), C[1], C[4]); p.put(brush([(40, 14.6), (31, 15), (22, 20)], 1, 2.4, 1), C[0], b)
    # one fang left to be called after
    t = p.part(fill([(40, 42, 1), (44.6, 43, 1), (44, 47), (41.6, 52.4, 1), (41, 47)]), H[0], H[4]); p.put({q for q in t if (q[0] + 1, q[1]) not in t}, H[2], t)
    # the light it can't look away from
    m = j - f - near(f) - t - near(t); p.put(fill(T([(24, 12, 1), (32, 12, 1), (32, 24, 1), (20, 24, 1)])) & m, W[3]); p.put({q for q in m if (q[0] + 1, q[1]) not in j and q[0] > 48}, W[1])
    p.rows(48, 59, ['.c', 'wc', 'cy', 'cy'], {'w': C[0], 'c': C[2], 'y': W[1]})
    return p

# ---------------------------------------------------------------- the Hollow King: a hundred years under a crown he has to hold up
BON = ['f2ead2', 'd6caac', 'aa9a86', '7b6a6c', '463850']
ICE = ['ffffff', 'dff2fa', 'b2d8ec', '7fa8d0', '4c6a9e']
GLD = ['fff0a0', 'f8ca4a', 'd8932c', '9a5a24', '5a2c28']
ROB = ['d65a48', 'a92c36', '7d2034', '55182f', '340f28']
LIT = ['f2feff', 'a4ecff', '58b4ea', '3a6cb0', '231a3a']  # the light where the eyes were, and the dark round it

def hollow_king():
    p = Pic(); T = lambda pts: turn(pts, 7, (26, 32)); o = lambda x, y: T([(x, y)])[0][:2]; dot = lambda x, y: tuple(map(math.floor, o(x, y)))
    C = lambda pts: turn([(q[0] + 2.4, q[1] - 1.6, *q[2:]) for q in pts], 11, (26, 31)); cot = lambda x, y: tuple(map(math.floor, C([(x, y)])[0][:2]))
    # the inside of the crown, behind him
    p.part(fill(C([(-16, -13), (0, -18), (16, -13), (15, -8), (-15, -8)])), GLD[3], GLD[4])
    # the robe and its ermine
    body = p.part(fill([(18, 44), (8, 48), (3.6, 55), (1.6, 68, 1), (62, 68, 1), (56, 54), (40, 46)]), ROB[1], ROB[4])
    p.put(brush([(10, 50), (6, 57), (4, 68)], 3, 4, 4), ROB[0], body); p.put(fill([(16, 52), (12, 60), (12, 68, 1), (42, 68, 1), (42, 50)]), ROB[2], body)
    for pts in ([(15, 43), (7.4, 48), (6.4, 53), (10, 56), (16, 61), (21, 68, 1), (27, 68, 1), (22, 54)], [(38, 44), (46, 48), (47, 54), (40, 60), (33, 68, 1), (28, 68, 1), (34, 54)]):
        fur = p.part(fill(pts), 'f3ece2', ROB[4]); s = pts[0][0] < 20
        p.put({q for q in fur if (q[0] + (1 if s else -1), q[1]) not in fur or (q[0] + (2 if s else -1), q[1]) not in fur}, 'cdbfcf', fur)
    for x, y in ((10, 50), (14, 55), (18, 60), (43, 49), (40, 55)): p.put({(x, y), (x, y + 1), (x + 1, y + 1)}, GLD[4], set(p.px))
    # hair, what is left of it
    hr = p.part(fill(T([(-10, -6), (-13.6, 0), (-15, 10), (-19, 19, 1), (-15, 18), (-16, 24, 1), (-9, 14), (9, 14), (13, 18, 1), (13, 8), (12, -4)])), ICE[2], ICE[4])
    p.put(brush(T([(-12.4, -4), (-13.4, 6), (-17, 17)]), 1, 1.6, 0), ICE[1], hr); p.put(brush(T([(-11, 4), (-12.6, 13), (-15, 21)]), 1, 2, 0), ICE[3], hr)
    # the face
    f = p.part(fill(T([(-10.6, -9), (-11.6, 0), (-12, 5), (-9, 10), (-7, 16), (0, 20), (7, 16), (9, 10), (12, 5), (11.6, 0), (10.6, -9)])), BON[1], BON[4])
    p.ball(f, o(-1, 1), (14, 20), BON, (.96, .42, -.05, -.5)); p.tidy(f)
    p.put(fill(T([(-12, -9, 1), (13, -9, 1), (13, -3), (4, -4.4), (-6, -5), (-12, -4)])), BON[3], f)  # the crown's shade
    # the sockets, and a light in each
    for ex, s in ((-5.8, -1), (5.8, 1)):
        so = p.part(fill(T([(ex - s * 3.2, -.4), (ex, -.8), (ex + s * 4, 2.6), (ex + s * 3.8, 6), (ex, 6), (ex - s * 3.4, 4)])), LIT[4], BON[3])
        q = dot(ex + .4 - s * .6, 2.2); p.put({(q[0] + i, q[1] + j) for i in (-1, 0, 1, 2) for j in (-1, 0, 1, 2)} - {(q[0] - 1, q[1] - 1), (q[0] + 2, q[1] - 1), (q[0] - 1, q[1] + 2), (q[0] + 2, q[1] + 2)}, LIT[2], so)
        p.put({(q[0] + i, q[1] + j) for i in (0, 1) for j in (0, 1)}, LIT[0], so)
        p.put(stroke(T([(ex - s * 2.4, 6.8), (ex + s, 7.4), (ex + s * 3.6, 6.8)])), LIT[1] if s < 0 else ICE[2], f)  # what falls of it on the cheek
    q = dot(-9.6, 7); p.part({(q[0], q[1]), (q[0], q[1] + 1), (q[0], q[1] + 2), (q[0] + 1, q[1] + 1), (q[0] + 1, q[1] + 2), (q[0], q[1] + 3), (q[0] + 1, q[1] + 3)}, ICE[1], BON[3]); p.put({(q[0], q[1] + 2), (q[0], q[1] + 1)}, ICE[0])  # it froze on its way down, a hundred years ago
    # brows of frost, up in the middle
    for pts in ([(-12, 1.6), (-7.6, -2.6), (-1.8, -4.6)], [(1.6, -4.6), (7, -2.8), (12.4, 2)]):
        b = p.part(brush(T(pts), 2, 3.2, 2.6), ICE[1], BON[4]); p.put(brush(T([(x, y - .8) for x, y in pts]), 0, 1.4, 0), ICE[0], b)
    # the beard of frost
    bd = p.part(fill(T([(-12, 9, 1), (-8.4, 12.4), (-5, 13), (0, 12.6), (5, 13), (8.4, 12.4), (12, 9, 1), (12, 16), (10, 21), (8.6, 27, 1), (6, 22), (4, 29, 1), (1, 24), (-1.4, 32, 1), (-4, 25), (-7, 30, 1), (-8.4, 22), (-12, 25, 1), (-11.6, 15)])), ICE[1], ICE[4])
    p.put(fill(T([(4, 14), (9, 11), (13, 5, 1), (13, 15), (10, 24), (8.6, 28, 1), (6, 23), (4, 30, 1), (3, 22)])), ICE[2], bd)
    for c in ([(-9, 14), (-8.6, 20), (-7, 28)], [(-4, 17), (-3.4, 22), (-1.6, 30)], [(3, 17), (3, 22), (3.8, 27)], [(8, 14), (8.4, 20), (8.4, 25)]): p.put(brush(T(c), 0, 1.4, 0), ICE[3], bd)
    for c in ([(-11, 11), (-10.6, 16), (-10.6, 22)], [(-6, 17), (-6, 21), (-5.6, 25)], [(0, 18), (-.4, 22), (-.6, 26)]): p.put(brush(T(c), 0, 1.8, 0), ICE[0], bd)
    # the moustache, and no smile under it
    p.put(brush(T([(-3, 17), (0, 15.6), (3, 17)]), 1, 1.6, 1), LIT[4], bd)
    for s in (-1, 1): p.part(fill(T([(0, 11), (s * 4, 11), (s * 8, 14.6), (s * 10, 21, 1), (s * 5, 17.6), (s * .6, 14.6)])), ICE[0 if s < 0 else 1], ICE[3])
    # the nose, over it
    n = p.part(fill(T([(-1.2, 0), (-1.8, 5), (-3.2, 9), (-1.8, 11.6), (1.6, 11.8), (3.2, 9.2), (1.8, 5), (1.2, 0)])), BON[1], BON[3]); p.put(brush(T([(1.2, 1), (2, 6), (2, 10)]), 1, 2, 2.6), BON[2], n); p.put(brush(T([(-.8, 2), (-1, 7)]), 1, 1.4, 0), BON[0], n); p.put({dot(-1.4, 11), dot(1.4, 11)}, BON[4], n)
    # the crown
    cr = p.part(fill(C([(-17, -5, 1), (-19.4, -18, 1), (-13, -12, 1), (-10, -23, 1), (-5, -12.6, 1), (0, -25.6, 1), (5, -12.6, 1), (10, -23, 1), (13, -12, 1), (19.4, -18, 1), (17, -5, 1), (9, -2.4), (0, -1.6), (-9, -2.4)])), GLD[1], GLD[4])
    p.put(fill(C([(5, -12.6, 1), (5, -1, 1), (22, -4, 1), (22, -24, 1), (10, -24, 1)])), GLD[2], cr); p.put(fill(C([(14, -14, 1), (13, -2, 1), (22, -4, 1), (22, -24, 1), (18, -18)])), GLD[3], cr); p.put(brush(C([(1, -24), (3, -18), (4.6, -12)]), 0, 1.6, 0), GLD[2], cr)
    for a, b_ in (((-19, -17), (-16.6, -10)), ((-10, -22), (-13, -12)), ((0, -24), (-4.6, -12)), ((10, -22), (6, -13))): p.put(brush(C([a, ((a[0] + b_[0]) / 2, (a[1] + b_[1]) / 2), b_]), .6, 1.8, 0), GLD[0 if a[0] < 5 else 1], cr)
    for x, y in ((-19.4, -18.6), (-10, -23.6), (0, -26.4), (10, -23.6), (19.4, -18.6)):
        q = cot(x, y); k = {(q[0] + i, q[1] + j) for i in (-1, 0, 1, 2) for j in (-2, -1, 0, 1)} - {(q[0] - 1, q[1] - 2), (q[0] + 2, q[1] - 2), (q[0] - 1, q[1] + 1), (q[0] + 2, q[1] + 1)}
        p.part(k, GLD[1], GLD[4]); p.put({(q[0], q[1] - 1), (q[0] - 1, q[1] - 1), (q[0], q[1] - 2)}, GLD[0]); p.put({(q[0] + 2, q[1]), (q[0] + 1, q[1] + 1)}, GLD[2])
    p.put(stroke(C([(-17.4, -10), (-9, -7.8), (0, -7), (9, -7.8), (17.4, -10)])), GLD[3], cr); p.put(stroke(C([(-17, -9), (-9, -6.8), (0, -6), (6, -6.4)])), GLD[0], cr)
    p.put(stroke(C([(-6, -13), (-8, -10.4), (-6.6, -8.6), (-8, -5), (-7, -2)])), GLD[4], cr)  # cracked
    q = C([(0, -4.4)])[0]; r = p.part(oval(q[0], q[1], 2.6, 2.2), 'c8262f', GLD[4]); p.put({(math.floor(q[0]) - 1, math.floor(q[1]) - 1)}, 'ff9a86', r)
    q = C([(-12, -6)])[0]; p.put(oval(q[0], q[1], 1.6, 1.3), 'c8262f', cr)
    # the hand that holds it up
    sl = p.part(fill([(48, 40), (43, 52), (42, 68, 1), (62, 68, 1), (61.6, 54), (58, 41)]), ROB[1], ROB[4]); p.put(fill([(55, 42), (53, 54), (55, 68, 1), (62.6, 68, 1), (62, 54), (58, 41)]), ROB[2], sl); p.put(brush([(48, 44), (45, 54), (45, 66)], 1, 3, 2), ROB[0], sl)
    p.put(brush([(52, 47), (50, 55), (50, 66)], 0, 1.6, 1), ROB[3], sl); p.put(brush([(57, 46), (57.4, 55), (58, 66)], 0, 1.4, 1), ROB[3], sl)
    p.rows(40, 20, ['....ee........', '..eeabee......', '.eabeabeabe...', '.eabeabeabeee.', '.ebbeabeabeabe', '.eabeccebbeabe', '.eabeabeabebbe', '.eccebbeccebbe', '.eabeabebbecce', '.eabeabeabeabe', '..eeabbabbeabe',
                    '..eabbabbabbde', '...ebccbccbcde', '...eabbbbbccde', '....eabbbccde.', '....eabbbccde.', '.....eabbcde..', '.....eabbcde..', '.....eabbcde..', '.....eabbcde..', '.....eabbcde..'], dict(zip('abcde', BON)))
    cf = p.part(smooth(fill([(45, 40.6), (51, 39), (58.6, 40), (59.6, 44), (52, 46.4), (45, 45)])), 'f3ece2', ROB[4]); p.put(brush([(46, 45), (53, 45), (59, 43)], 1, 1.8, 1), 'cdbfcf', cf); p.put({(49, 42), (49, 43), (55, 41), (55, 42)}, GLD[4], cf)
    return p

# ---------------------------------------------------------------- the Hollow Captain: at his post for fifty years, and not a finger out of line
STL = ['f0f6fa', 'b9c8dc', '8296b6', '55668a', '30385c']
CRS = ['d0707a', 'a34654', '743048', '4a1f3a']
BRS = ['f4d48a', 'c89a52', '8a6038', '4e3436']
SPR = ['f0fafc', 'c4dfea', '94b6d0', '6483ac', '3a4878']

def hollow_captain():
    p = Pic()
    # the crest, front to back over the helm and down behind it
    cr = p.part(fill([(43, 13), (42, 5), (33, 1.4), (20, 1.6), (9, 8), (3.6, 19), (3, 31), (6, 38, 1), (9, 33), (12, 24), (20, 14), (32, 11)]), CRS[1], CRS[3])
    p.put(fill([(12, 26), (20, 14), (32, 10), (44, 14), (43, 9), (32, 7), (18, 9), (9, 19), (6, 36, 1), (9, 34)]), CRS[2], cr)
    p.put(brush([(5.6, 24), (10, 11), (20, 4)], 0, 2.4, 0), CRS[0], cr); p.put(brush([(26, 3.4), (34, 3.6), (40, 7)], 0, 1.8, 0), CRS[0], cr)
    for c in ([(8, 30), (4, 28)], [(9, 22), (5, 18)], [(13, 16), (9, 10)], [(19, 11), (17, 4)], [(27, 9), (27, 3)], [(35, 9), (37, 4)]): p.put(stroke([c[0], ((c[0][0] + c[1][0]) / 2 - .4, (c[0][1] + c[1][1]) / 2), c[1]]), CRS[3], cr)
    # shoulders, level
    for pts, t in (([(16, 44), (6, 46), (1.8, 52), (1.6, 68, 1), (22, 68, 1)], 1), ([(46, 44), (57, 46), (61.6, 52), (62, 68, 1), (44, 68, 1)], 2)):
        sh = p.part(fill(pts), STL[t], STL[4])
        if t == 1: p.put(brush([(12, 47), (5, 52), (4, 66)], 1, 2.4, 1), STL[0], sh); p.put(brush([(16, 50), (9, 57), (8, 68)], 2, 2, 2), STL[2], sh)
        else: p.put(fill([(56, 45), (62, 51), (62, 68, 1), (57, 68, 1), (57, 53)]), STL[3], sh)
    # nobody has dusted him since
    for x, y, r, h in ((52.4, 41, 2.6, 5), (58, 38, 4, 8)):
        st = p.part(fill([(x - 1, y), (x + 1.2, y), (x + 1.4, y + h), (x - 1.2, y + h)]), 'f1e6d2', 'a88a86'); p.put({q for q in st if q[0] >= x}, 'cdb8b4', st)
        cp = p.part(fill([(x - r, y + .6, 1), (x - r * .7, y - r * .8), (x, y - r * 1.1), (x + r * .7, y - r * .8), (x + r, y + .6, 1)]), 'e2a868', '7a4a44'); p.put(brush([(x - r * .8, y - .4), (x - r * .4, y - r * .8), (x + r * .2, y - r)], 1, 1.4, 0), 'f8dca6', cp); p.put({q for q in cp if q[0] > x + r * .4 or q[1] >= y - .4 and q[0] > x - r * .5}, 'b87850', cp)
    # the scarf
    sc = p.part(fill([(18, 40), (16, 47), (24, 52), (38, 52), (48, 47), (46, 40)]), CRS[2], CRS[3]); p.put(brush([(18, 43), (24, 48), (32, 50)], 1, 2, 0), CRS[1], sc)
    # the face: a jaw that hasn't moved since, and the helm's shade over the eyes
    f = p.part(fill([(21, 17), (21, 32), (24, 40), (29, 46), (37, 47.4), (43.6, 43.6), (46.4, 36), (46.4, 17)]), SPR[1], SPR[4])
    p.ball(f, (32, 30), (16, 21), SPR, (.97, .44, -.06, -.6)); p.tidy(f); p.put(fill([(20, 16, 1), (48, 16, 1), (48, 24), (34, 25), (20, 24)]), SPR[3], f)
    for pts in ([(23, 26.4), (28, 24.4), (33, 23.4)], [(38.6, 23.4), (42, 24), (46, 26)]):  # a level light, under a brow that is less sure
        p.put(brush(pts, 1.6, 2.6, 2), SPR[0], f); p.put(brush([(x, y + 1.6) for x, y in pts], 1, 1, 1), SPR[4], f)
    for pts, lx in (([(23.6, 28), (28, 26.6), (33, 27), (33, 31), (28.6, 32.6), (24.4, 31.6)], 28), ([(38.6, 27), (42, 26.6), (45.4, 28), (45, 31.4), (41.6, 32.6), (38.6, 31)], 41)):
        so = p.part(fill(pts), LIT[4], SPR[3]); p.rows(lx, 28, ['LLLl', 'LLLl', '.ll.'], {'L': LIT[0], 'l': LIT[2]}); p.put({(lx + i, 33) for i in range(-1, 3)}, LIT[1], f)
    n = p.part(fill([(34, 24, 1), (38, 24, 1), (39.6, 33), (40, 36), (38, 38), (34.6, 37.8), (33, 36), (33.6, 32)]), SPR[1], SPR[3]); p.put(fill([(37, 24, 1), (40, 24, 1), (41, 37), (35.6, 38.8), (37, 34)]), SPR[2], n); p.put({(34, 35), (35, 35), (34, 34)}, SPR[0], n); p.put({(34, 37), (38, 37)}, SPR[4], n)
    p.put(stroke([(32, 37), (29.4, 39.6), (28.6, 42.4)]) | stroke([(41.4, 37), (43, 39.4)]), SPR[3], f); p.put(brush([(24.6, 35), (25.6, 38.6), (28.6, 43)], 0, 1.8, 0), SPR[3], f)
    p.put(stroke([(31, 42), (33, 41.2), (36, 41.4), (40, 40.8), (41.4, 41.6)]), DRK, f); p.put({(34, 39), (37, 39)}, SPR[3], f); p.put(brush([(33.6, 43.4), (36.4, 43.8), (39, 43.2)], 0, 1.4, 0), SPR[3], f); p.put({(36, 45), (36, 46)}, SPR[3], f)
    # the helm, open
    hm = p.part(fill([(12.6, 22), (13.4, 13), (20, 7.4), (30, 5.6), (40, 7.4), (47, 13), (48.8, 22), (49, 38), (46.6, 42), (45.4, 34), (45.6, 21, 1), (22, 21, 1), (23, 32), (22.6, 40), (18.6, 43.6), (13.6, 38)]), STL[2], STL[4])
    p.put(brush([(16.4, 22), (17.6, 14), (28, 8.4)], 5, 6, 2), STL[1], hm); p.put(brush([(16.4, 18), (18, 13), (24, 9.6)], 0, 2, 0), STL[0], hm)
    p.put(fill([(40, 7), (43, 14), (44, 27), (44, 45), (50, 45), (50, 14)]), STL[3], hm); p.put(brush([(16.4, 25), (16.6, 33), (19, 40)], 3, 3, 1), STL[1], hm); p.put(stroke([(20.6, 24), (21, 33), (19.8, 40)]), STL[3], hm)
    p.put(stroke([(33, 8), (30, 10.6), (32, 12.4), (29.6, 15)]), STL[3], hm); p.put({(38, 10), (39, 10), (39, 11), (27, 12)}, STL[3], hm)  # what fifty years do to a helm
    bd = p.part(fill([(11, 17, 1), (30, 18.4), (49.4, 17, 1), (49.8, 21, 1), (30, 22.6), (11, 21, 1)]), BRS[1], BRS[3]); p.put({q for q in bd if q[0] < 34 and (q[0], q[1] - 1) not in bd}, BRS[0]); p.put({q for q in bd if q[0] > 42}, BRS[2])
    for x in range(15, 48, 5): p.put({(x, 20)}, BRS[3], bd)
    ng = p.part(fill([(34, 21, 1), (38, 21, 1), (38, 28), (36, 31), (34, 28)]), BRS[1], BRS[3]); p.put({q for q in ng if q[0] < 35}, BRS[0])
    # Oskar's shield, held at his chin
    sd = p.part(fill([(16, 46.6), (26, 48), (38, 46.6), (50, 48), (60, 46.6), (60, 68, 1), (16, 68, 1)]), BRS[1], OUT); p.put({q for q in sd if q[0] < 46 and (q[0], q[1] - 1) not in sd} | {(16, y) for y in range(47, 64)}, BRS[0]); p.put({q for q in sd if q[0] > 56}, BRS[2])
    fl = p.part(fill([(19, 50), (27, 51), (38, 49.6), (49, 51), (57, 50), (57, 68, 1), (19, 68, 1)]), 'b04450', BRS[3]); p.put(fill([(48, 48), (46, 68, 1), (58, 68, 1), (58, 48)]), '8c3248', fl); p.put(brush([(21, 52), (21, 60), (21, 68)], 2, 2, 2), 'c9606a', fl)
    tw = p.part(fill([(31, 53, 1), (34, 53, 1), (34, 55, 1), (36.6, 55, 1), (36.6, 53, 1), (39.6, 53, 1), (39.6, 55, 1), (42, 55, 1), (42, 53, 1), (45, 53, 1), (45, 59, 1), (43, 60, 1), (43, 68, 1), (33, 68, 1), (33, 60, 1), (31, 59, 1)]), 'e6edf4', CRS[2])
    p.put({q for q in tw if q[0] > 40}, 'b3bfd6', tw); p.put({(37, 61), (38, 61), (37, 62), (38, 62), (37, 63), (38, 63)}, CRS[3], tw)
    # his hand on the edge of it
    p.rows(12, 48, ['.....eeeeee..', '...eeaabdbce.', '..eaabbcdcce.', '.eaabccceeee.', 'eaabceeabbdee', 'eabbeaabbbdbe', 'eabcebbcccdce', 'eabcceeeeeee.', 'eabbeaabdbbe.', 'eabceabbdcce.', '.ebcceeeeeee.', '.ebbceabbdbe.', '..ecccbccdce.', '...eeeeeeee..'], dict(zip('abcde', STL)))
    return p

# ---------------------------------------------------------------- a Hollow Guard: dead, nineteen, and it is only four o'clock; he has manners though
GHO = ['f6fffc', 'd2eff0', 'a2cfdc', '7099ba', '3c5486']
CYN = ['a4ece4', '5cc2be', '3a919e', '2b607e', '22365a']
WOD = ['d8b48c', 'a97f5e', '7c5a50', '4c3444']

def hollow_guard():
    p = Pic(); T = lambda pts: turn(pts, -7, (33, 30)); o = lambda x, y: T([(x, y)])[0][:2]; dot = lambda x, y: tuple(map(math.floor, o(x, y)))
    H = lambda pts: turn(pts, 9, (33, 22))
    # the spear he is there to hold
    sh = p.part(fill([(7, 10, 1), (10, 10, 1), (12, 68, 1), (9, 68, 1)]), WOD[1], OUT); p.put({q for q in sh if (q[0] + 1, q[1]) not in sh}, WOD[2])
    sp = p.part(fill([(8, 1, 1), (12, 9), (10.6, 14, 1), (6, 14, 1), (4.4, 9)]), STL[1], STL[4]); p.put(fill([(8, 1, 1), (13, 9), (11, 15, 1), (8.4, 15, 1)]), STL[2], sp); p.put(stroke([(7, 5), (6, 9)]), STL[0], sp)
    # the old cloak, and what you can see through it
    body = p.part(fill([(24, 45), (14, 50), (6, 57), (3, 68, 1), (62, 68, 1), (60, 58), (52, 50), (42, 45)]), CYN[1], CYN[4])
    p.put(brush([(18, 49), (9, 56), (6, 67)], 2, 4, 4), CYN[0], body); p.put(fill([(40, 48), (50, 50), (60, 57), (63, 68, 1), (44, 68, 1)]), CYN[2], body)
    p.put({(x, y) for x, y in sh if y > 48}, '8ab8a8', body); p.put({(x, y) for x, y in sh if y > 48 and (x + 1, y) not in sh}, '6a9a98', body); p.put({(x - 1, y) for x, y in sh if y > 48 and (x - 1, y) not in sh}, CYN[2], body)
    for c in ([(18, 55), (16, 60), (16, 67)], [(23, 57), (22, 61), (22, 67)]): p.put(brush(c, 0, 1.8, 1), CYN[2], body)
    neck = p.part(fill([(27, 40), (27, 50), (33, 55), (39, 50), (39, 40)]), GHO[3], CYN[4])
    ear = p.part(fill(T([(-10, 1), (-15, -1), (-18.6, 2), (-17, 7), (-13, 9.6), (-10, 8)])), GHO[1], GHO[4]); p.put(fill(T([(-11, 3), (-16, 2.4), (-15, 6), (-12, 7)])), GHO[3], ear)
    # the face, rounder than a soldier's, long with a yawn
    f = p.part(fill(T([(-11, -9), (-12.4, 0), (-12, 6), (-9.6, 13), (-5.4, 19), (0, 21), (5.4, 19), (9.6, 13), (12, 6), (12.4, 0), (11, -9)])), GHO[1], GHO[4])
    p.ball(f, o(-1, 2), (15, 22), GHO, (.96, .36, -.12, -.6)); p.tidy(f)
    p.put(fill([(18, 20, 1), (48, 20, 1), (48, 32), (40, 29.4), (28, 28), (18, 27)]), GHO[3], f)  # the helmet's shade
    # one eye on you, the other gone to bed
    p.rows(22, 32, ['..kkkkkkk..', '.kkkllLLkk.', 'kkkkllLLlk.', '...kklllk..', '....dddd...'], {'k': LIT[4], 'l': LIT[2], 'L': LIT[0], 'd': GHO[3]})
    p.rows(37, 31, ['k.......', '.k.....k', '..kkkkk.', '........', '..ddd...'], {'k': LIT[4], 'd': GHO[3]})
    p.rows(19, 34, ['.w.', 'www', 'lww', '.l.'], {'w': LIT[1], 'l': LIT[2]}); p.put({(20, 35)}, 'ffffff')  # yawning makes the eyes water, even his
    for x, y in ((25, 39), (28, 38), (26, 41), (42, 38), (43, 40)): p.put({(x, y)}, GHO[3], f)
    # the mouth, and the hand in front of it
    m = p.part(fill([(30, 44), (31.4, 39.8), (35, 38), (39, 39.6), (40.8, 44), (39.6, 50), (31, 50)]), DRK, GHO[3]); p.put(brush([(32.4, 41), (35.4, 39.8), (38.6, 40.8)], 1, 2, 1), WHT, m); p.put(oval(35.4, 49, 4, 3), GHO[3], m)
    n = p.part(fill([(33.4, 32.6), (31.8, 35.4), (33, 37.2), (36.2, 37), (37.4, 35), (35.8, 32.6)]), GHO[1], GHO[3]); p.put({(33, 34), (34, 34), (33, 35)}, GHO[0], n); p.put({(36, 35), (36, 34), (35, 36)}, GHO[2], n)
    sl = p.part(fill([(45, 50), (51, 51), (60, 57), (62, 68, 1), (44, 68, 1), (42, 60)]), CYN[2], CYN[4]); p.put(brush([(53, 54), (56, 60), (57, 68)], 1, 3, 4), CYN[3], sl)
    cf = p.part(fill([(44, 49.4), (48.6, 50.4), (47.4, 56), (45, 61.6), (40.6, 60)]), CYN[1], CYN[4]); p.put(brush([(45.4, 51), (44, 56), (42.4, 60)], 1, 1.6, 1), CYN[0], cf)
    p.rows(28, 47, ['....eeeeee........', '..eeaaaabbee......', '.eaaaaabbbbbe.....', '..eeeeeebbbbbe....', '.eaaaaabbbbbbbe...', 'eaaaaabbbbbbbbce..', '.eeeeeeebbbbbbcce.', '.eaaaaabbbbbbbcce.', '.ebbbbbbbbbbbbcce.', '..eeeeeebbbbbccce.', '..eaaabbbbbbbccde.', '...ebbbbbbbbccce..', '....eeeeeeeeeee...'], dict(zip('abcde', GHO)))
    h = p.part(fill([(18, 22, 1), (17, 27), (18.4, 31), (17.6, 34, 1), (21.4, 32), (22.6, 28.6), (24, 31.4, 1), (26.4, 28.6), (28.6, 30.6, 1), (31, 27.4), (33, 29, 1), (35, 26, 1), (34, 22, 1)]), '5d86b0', GHO[4])
    for c in ([(19, 25), (19.4, 29), (19, 32)], [(23, 25), (24.4, 28), (24.2, 30)], [(27, 26), (28.4, 28), (28.6, 29.6)]): p.put(brush(c, 1, 1.5, 0), '8db4d2', h)
    # the helmet, somebody else's
    hm = p.part(fill(H([(-17.4, 1), (-18.6, -7), (-14.6, -15.6), (-6, -20.6), (4, -20.6), (13, -15.6), (17.8, -7), (17.4, 1)])), STL[2], STL[4])
    p.put(brush(H([(-15, 0), (-14, -10), (-3, -17.4)]), 5, 7, 2), STL[1], hm); p.put(brush(H([(-14, -7), (-10, -13), (-4, -16.6)]), 0, 2.4, 0), STL[0], hm); p.put(fill(H([(8, -20, 1), (12, -10), (12, 3, 1), (20, 3, 1), (20, -10)])), STL[3], hm)
    p.put(stroke(H([(1, -14), (5, -12), (8, -13)])) | stroke(H([(4, -11.6), (5, -9)])), STL[3], hm)
    rm = p.part(fill(H([(-19, -1.6), (-8, .6), (2, 1), (12, .4), (19.4, -1.8), (20, 2), (11, 5), (0, 5.8), (-11, 4.8), (-19.6, 2)])), STL[1], STL[4]); p.put(fill(H([(5, 0, 1), (5, 7, 1), (21, 5, 1), (21, -3, 1)])), STL[2], rm); p.put(stroke(H([(-18, -.4), (-8, 1.8), (3, 2.2)])), STL[0], rm)
    for x, y in ((-14, 2.8), (-6, 4), (2, 4.4), (10, 3.8), (16.6, 2)): p.put({tuple(map(math.floor, H([(x, y - .6)])[0][:2]))}, STL[4], rm)
    return p

# ---------------------------------------------------------------- Dunstan: the wheel came off, and he went to see where it was going
PLN = SKIN['plain']
AUB = ['d8824e', 'ac5230', '843524', '5c2220', '3a1622']
OLV = ['bdb95e', '96923f', '74702f', '4e4a2c', '302a28']
MUD = ['c8a070', '95704c', '704f3a', '4e352c', '2c1c24']
WHE = ['f2cc8e', 'd09c5c', 'a06e42', '6a4636']
IRN = ['a7a3ae', '757080', '4c4858']

def dunstan():
    p = Pic(); K = 1.07; T = lambda pts: turn([(q[0] * K, q[1] * K, *q[2:]) for q in pts], -5, (31.4, 31)); o = lambda x, y: T([(x, y)])[0][:2]; dot = lambda x, y: tuple(map(math.floor, o(x, y)))
    cx, cy = 32, 32.5; at = lambda a, r: (cx + math.cos(math.radians(a)) * r, cy + math.sin(math.radians(a)) * r)
    # what can be seen of him under the wheel
    body = p.part(fill([(20, 44), (11, 50), (6, 57), (5, 68, 1), (59, 68, 1), (58, 57), (53, 50), (42, 44)]), OLV[1], OLV[4]); p.put(brush([(15, 49), (9, 57), (8, 66)], 3, 4, 4), OLV[0], body); p.put(fill([(26, 50), (24, 58), (28, 68, 1), (40, 68, 1), (40, 48)]), OLV[2], body); p.put(fill([(40, 48), (50, 50), (58, 57), (60, 68, 1), (39, 68, 1)]), MUD[2], body)
    # the wheel, a bite out of it
    for a in range(12, 360, 36):
        w = brush([at(a, 8), at(a, 17), at(a, 22.4 if a == 300 else 27)], 3.6, 3.4, 3.6); p.part(w, WHE[1], OUT if a > 180 else WHE[3])
        p.put({z for z in w if (z[0] + (1 if a < 90 or a > 270 else -1), z[1] + 1) not in w}, WHE[2])
    rim = {(x, y) for x in range(N) for y in range(N) if 24.8 <= math.hypot(x + .5 - cx, y + .5 - cy) <= 30} - fill([(43, 2, 1), (47, 9, 1), (46, 12, 1), (50, 12, 1), (55, 16, 1), (58, 10, 1), (50, 0, 1)])
    p.part(rim, WHE[1], OUT)
    for x, y in rim:
        r = math.hypot(x + .5 - cx, y + .5 - cy); a = math.degrees(math.atan2(y + .5 - cy, x + .5 - cx)); lit = -190 < a < -60 or a > 150
        p.px[(x, y)] = (IRN[1] if lit else IRN[2]) if r > 28.2 else WHE[0] if r > 27 and lit else WHE[2] if not lit or r < 25.8 else WHE[1]
    for a in range(30, 360, 36): p.put(stroke([at(a, 25), at(a, 28)]), WHE[3], rim)
    for c in (((50, 51), (55, 45), (58, 38)), ((55, 23), (58, 28), (59, 33)), ((38, 60), (45, 57), (50, 52))): p.put(brush(c, 2, 5.4, 1), MUD[2], rim); p.put(brush([(x - .8, y - .8) for x, y in c], 0, 2, 0), MUD[1], rim)
    # the head: broad at the bottom, thin on top
    for s in (-1, 1):
        e = p.part(fill(T([(s * 13, 0), (s * 17, -2.4), (s * 19.2, 1.4), (s * 18, 7), (s * 14, 9)])), PAL[1] if s < 0 else MUD[1], PAL[4]); p.put(fill(T([(s * 14, 2), (s * 17, 1), (s * 16.6, 5), (s * 14, 6.6)])), PAL[3] if s < 0 else MUD[3], e)
    f = p.part(fill(T([(-10, -13), (-13.6, -7), (-14.4, 1), (-15, 8), (-13.4, 14.4), (-8, 18.6), (0, 19.6), (8, 18.6), (13.4, 14.4), (15, 8), (14.4, 1), (13.6, -7), (10, -13), (0, -17)])), PAL[1], PAL[4])
    p.ball(f, o(-1, 1), (19, 24), PAL, (.965, .4, -.1, -.6)); p.tidy(f)
    for c in ([(-7, -9.6), (-2, -10.4), (4, -9.6)], [(-6, -7.4), (-2, -8), (2, -7.4)]): p.put(stroke(T(c)), PAL[2], f)
    # the ditch, on the side he fell
    mud = fill(T([(3, -5.6), (6, -7.6), (9.6, -6.4), (13, -9), (17, -8), (17, 14), (9, 21), (2.6, 22), (.6, 18.4), (2.6, 15.6), (-.6, 12.6), (2, 8), (1, 3), (3.4, -1)])) & f; p.put(near(mud) & f, PAL[3]); p.put(mud, MUD[1])
    p.put(fill(T([(13, -7), (18, -8), (18, 5), (16, 15), (8, 21), (2, 21), (8, 17.6), (12.4, 12), (13.6, 3)])), MUD[2], mud)
    for c in ([(5, -5.4), (8, -5.6), (11, -5)], [(9, 8), (11, 9), (12.4, 7.6)], [(4, 17), (6.4, 17.4), (8.6, 16)]): p.put(brush(T(c), 0, 1.8, 0), MUD[0], mud)
    # whiskers: what the top lost, the sides kept
    w = p.part(fill(T([(-10.8, -6), (-13, -6), (-13.6, 0), (-14.6, 3.6), (-18.8, 4.6, 1), (-17.4, 7.4), (-20, 10.6, 1), (-16.4, 11.6), (-17, 16, 1), (-12.6, 14.6), (-10.4, 17.4, 1), (-9, 13), (-10.2, 8.4), (-11.4, 4), (-11.6, -1)])), AUB[1], PAL[4])
    for c, k, t in (([(-12.4, -4), (-12.8, 2), (-14.4, 5.4), (-17.6, 5.6)], 1.8, 0), ([(-12, 5), (-13.6, 8.4), (-18, 10)], 1.6, 0), ([(-11, 8), (-12, 11.4), (-15.6, 14.4)], 1.6, 0), ([(-12.6, 4), (-14.6, 7), (-17.4, 7.8)], 1.3, 2), ([(-11.4, 7), (-12.8, 10.4), (-16, 12)], 1.3, 2), ([(-10, 10), (-10.6, 13), (-10.6, 16)], 1.6, 2)): p.put(brush(T(c), 0, k, 0), AUB[t], w)
    w = p.part(fill(T([(11, -5), (13, -5), (13.8, 0), (14.8, 4), (18.6, 5.4, 1), (17, 8), (19.4, 11.6, 1), (15.8, 12.2), (16, 16.4, 1), (12, 14.6), (10, 17, 1), (9, 12.6), (10.4, 8), (11.4, 4), (11.6, -1)])), MUD[2], MUD[3])
    for c in ([(12.4, -3), (13, 2), (15, 5.6), (17.4, 6.2)], [(12, 6), (13.4, 9), (17.4, 11)], [(11, 9), (11.6, 12), (14.4, 14.8)]): p.put(brush(T(c), 0, 1.6, 0), MUD[1], w)
    for c in ([(-10.6, -11.4), (-5, -16.6), (4, -16), (9, -12.6)], [(-11, -9.6), (-4, -14.2), (3, -13.4), (6, -11)]): p.put(stroke(T(c)), AUB[2])
    # and a bit of the ditch he has kept
    for c, k in (([(42, 17), (43, 12), (47, 9)], '8cb03e'), ([(43, 17), (46, 13.4), (50, 14)], '5f8a34')): p.part(brush(c, 2, 1.8, .6), k, OUT)
    # the eyes: one has seen ditches before, one is new here
    q = dot(-10, .2); p.rows(q[0], q[1], ['...222....', '.kkkkkkk..', 'kwwikkwwk.', '.wwikkww..', '..33333...'], {'k': DRK, 'w': WHT, 'i': '7a6a2c', '2': PAL[2], '3': PAL[3]})
    c = o(7, 2); w = p.part(oval(*c, 4.1, 3.8), WHT, MUD[3]); q = (math.floor(c[0]), math.floor(c[1])); p.put({(q[0] + i, q[1] + j) for i in (0, 1) for j in (-1, 0, 1)}, DRK, w); p.put({(q[0], q[1] - 1)}, 'ffffff', w)
    brow(p, T, f, [(-11.2, -3.6), (-7.2, -6.6), (-2.6, -4.4)], AUB, True); b = p.part(brush(T([(3, -4.4), (7.4, -6.4), (12, -4.4)]), 2, 3, 2.2), MUD[2], MUD[3]); p.put(brush(T([(3.6, -5.2), (7, -7), (10, -5.8)]), 0, 1.4, 0), MUD[1], b)
    # the nose, and the mouth making the best of it
    p.put(stroke(T([(-8.4, 11.4), (-6.2, 14), (-1, 15.4), (4, 14.8), (7.4, 12.4)])), DRK, f); p.put(brush(T([(-4, 17.4), (-1, 17.8)]), 0, 1.6, 0), PAL[3], f); p.put(brush(T([(-9, 6.4), (-7.2, 7.2)]), 2, 3, 2), 'ef9a80', f)
    n = p.part(fill(T([(-2, 0), (-3.6, 4), (-5.8, 7.6), (-4.4, 11), (.6, 12), (5, 11), (6.2, 7.6), (4, 4), (2, 0)])), PAL[1], PAL[3]); p.put(fill(T([(1.4, 0), (4, 4), (7, 8), (5, 12.4), (.6, 13), (2.4, 8)])), MUD[1], n); p.put(brush(T([(-3, 8), (-1, 9.2)]), 2, 3, 2), 'ef9a80', n); p.put(brush(T([(-2.4, 5), (-3.2, 7)]), 1, 1.8, 1), PAL[0], n); p.put({dot(-2.4, 11)}, PAL[4], n); p.put({dot(3, 11), dot(3, 12.2), dot(3, 13.2)}, MUD[2])
    return p

# ---------------------------------------------------------------- Grizzle: genuine maps, drawn by a real goblin with a real stick, of a real goblin
GOB = ['dcf07a', 'a2d044', '64a236', '387038', '1f3f36']
SHR = ['e8674c', 'b72f32', '80203a', '4a1530']
MAP = ['fff4d4', 'f0dba6', 'd3b27a', 'a17e56', '64463e']

def goblin_pedlar():
    p = Pic(); T = lambda pts: turn(pts, 6, (37, 28)); o = lambda x, y: T([(x, y)])[0][:2]; dot = lambda x, y: tuple(map(math.floor, o(x, y)))
    # the stock, on his back: Doris the duck, who isn't for sale, and forty of the other sort
    d = p.part(fill([(35, 18, 1), (37.4, 2.6, 1), (43, 3.4), (49.4, 2, 1), (47.4, 20, 1)]), MAP[1], OUT); p.put({q for q in d if (q[0] - 1, q[1]) not in d or (q[0], q[1] - 1) not in d}, MAP[0]); p.put({q for q in d if (q[0] + 1, q[1]) not in d or (q[0] + 2, q[1]) not in d}, MAP[2])
    p.rows(39, 5, ['...yy..', '...ykoo', 'y..yy..', 'yyyyyy.', '.yyyyy.', '..yyy..', '..o.o..'], {'y': 'f2bc2e', 'k': DRK, 'o': 'd9662c'})
    b = p.part(fill([(5.4, 11, 1), (13, 8), (24, 5), (36, 7, 1), (36, 44, 1), (24, 50, 1), (18.6, 46, 1)]), MAP[1], MAP[4])
    for x0, x1 in ((9.6, 21.4), (15.8, 25), (22.2, 29), (28.6, 33)): p.put(stroke([(x0, 14), (x1, 48)]), MAP[4], b); p.put(stroke([(x0 - 1, 14), (x1 - 1, 48)]), MAP[2], b); p.put(stroke([(x0 - 3.6, 14), (x1 - 2.6, 48)]), MAP[0], b)
    for x, y in ((9.4, 9), (15.6, 6.6), (22, 4.8), (28.6, 4.4), (34.4, 6.4), (6.6, 14.4), (12.6, 12), (19, 10), (25.6, 9), (31.6, 9.6)):
        x, y = math.floor(x), math.floor(y); p.part({(x + i, y + j) for i in range(-2, 4) for j in range(-2, 3)} - {(x - 2, y - 2), (x + 3, y - 2), (x - 2, y + 2), (x + 3, y + 2)}, MAP[1], MAP[4])
        p.put({(x + i, y + j) for i, j in ((-1, -2), (0, -2), (1, -2), (-2, -1), (-2, 0))}, MAP[0]); p.put({(x + i, y + j) for i, j in ((0, -1), (1, -1), (2, 0), (1, 1), (0, 1), (-1, 0))}, MAP[3]); p.put({(x + 1, y)}, MAP[4])
    p.put({q for q in b if q[1] > 28}, MAP[1]); p.put(stroke([(17, 28), (21, 47)]), MAP[4], b); p.put(stroke([(16, 28), (20, 47)]), MAP[2], b); p.put({q for q in b if q[1] > 28 and (q[0] - 1, q[1]) not in b}, MAP[0])
    p.put(brush([(14, 37), (19, 38.6), (26, 37)], 2, 2.4, 2), SHR[1], b); p.put(stroke([(14, 38.4), (19, 40), (26, 38.4)]), SHR[2], b)
    # shoulders
    body = p.part(fill([(28, 42), (17, 46), (9, 53), (6, 68, 1), (62, 68, 1), (61, 54), (55, 46), (44, 42)]), SHR[1], SHR[3]); p.put(brush([(20, 47), (12, 54), (9, 66)], 2, 4, 4), SHR[0], body); p.put(fill([(48, 44), (58, 50), (63, 68, 1), (52, 68, 1)]), SHR[2], body)
    p.put(stroke([(25, 43), (17, 50), (14, 63)]) | stroke([(26, 43), (18, 50), (15, 63)]), '7c5a50', body)
    # ears, and in one of them the gold he has made so far
    for s, pts in ((-1, [(-11, -4), (-19, -8), (-32, -7, 1), (-28, -1.6), (-24, -.6), (-23, 2.8, 1), (-18, 4), (-11, 5)]), (1, [(12, -5), (18, -9), (24.6, -13, 1), (23, -5), (18, 1), (12, 5)])):
        e = p.part(fill(T(pts)), GOB[1 if s < 0 else 2], GOB[4]); p.put(fill(T([(s * 11, -1.6), (s * 18, -5), (s * 26 if s < 0 else 22, -6 if s < 0 else -9), (s * 19, -1), (s * 13, 2)])), GOB[3], e)
        if s < 0: p.put(brush(T([(-13, -4), (-20, -7), (-29, -6.4)]), 0, 1.4, 0), GOB[0], e)
    q = dot(-21.6, 3.4); p.rows(q[0] - 1, q[1], ['.gg.', 'g..h', 'g..h', '.hh.'], {'g': GLD[1], 'h': GLD[2]})
    # the face
    f = p.part(fill(T([(-13, -9), (-15.4, -2), (-14.4, 5), (-10.4, 12), (-4.6, 17.4), (1, 18.6), (6, 17), (11, 11.4), (14.6, 5), (15.4, -2), (13, -9), (6, -13.6), (-6, -13.6)])), GOB[1], GOB[4])
    p.ball(f, o(-1, 1), (18, 20), GOB, (.965, .44, -.06, -.55)); p.tidy(f)
    for c in ([(-7, -9), (-1, -10), (5, -9)], [(-5, -6.6), (0, -7.4), (4, -6.8)]): p.put(stroke(T(c)), GOB[2], f)
    # a seller's eyes: one weighs you, one is your friend
    p.put(fill(T([(-12, 0), (-8, -4), (-2.6, -2.6), (-2, 3), (-7, 5), (-11.4, 3.6)])), GOB[2], f); p.put(fill(T([(2.6, -2.6), (8, -4), (12.6, -1), (12, 3), (7, 4), (2.8, 3)])), GOB[3], f)
    w = fill(T([(-11, 1.6), (-9, -1), (-5, -1.8), (-2.6, .6), (-3.6, 3.4), (-7, 4.2), (-10, 3.4)])); p.put(w, 'fbf3b0', f); q = dot(-5.4, 1); p.put({(q[0] + i, q[1] + j) for i in (0, 1) for j in (-1, 0, 1)}, DRK, w); p.put({(q[0], q[1] - 1)}, 'ffffff')
    p.put(stroke(T([(-12, 1), (-9, -1.8), (-5, -2.6), (-1.8, -.4)])), GOB[4], f)
    p.put(stroke(T([(3.4, 1.6), (6.4, -.4), (9.4, .2), (12, 2)])), DRK, f); p.put(stroke(T([(4.4, 3.4), (8, 3), (11, 4)])), GOB[4], f); p.put(stroke(T([(12, .4), (13.6, -.8)])), GOB[4], f)
    p.put(brush(T([(-13, -3.6), (-8.6, -7), (-3, -5)]), 1, 2.2, 1.6), GOB[4], f); p.put(brush(T([(2.4, -4), (7, -4.4), (12.6, -2)]), 1.6, 2.2, 1), GOB[4], f)
    # the grin, teeth where there are any
    m = p.part(fill(T([(-11, 7.4), (-6, 11), (0, 12), (6, 11), (11.6, 6.4), (10.4, 11), (5, 15), (-2, 15.8), (-8, 13)])), DRK, GOB[3])
    for x, y, t in ((-7.6, 9.8, ['ww', 'ww', '.w']), (-3.4, 11.4, ['www', 'ww.']), (4.6, 10.6, ['ww', 'ww', 'w.']), (8.6, 8, ['ww', '.w'])): q = dot(x, y); p.rows(q[0], q[1], t, {'w': 'f7ecb8'})
    p.put(oval(*o(-1, 16), 5.4, 2.4), 'b4485e', m); p.put(stroke(T([(-12.4, 6), (-11, 8.6)])) | stroke(T([(11.4, 5), (12.8, 7.4)])), GOB[4], f)
    # the nose, long enough to be in most of the maps
    n = p.part(fill(T([(-2, -3), (-3.4, 2), (-3.4, 6), (-1, 9), (4, 12), (8.6, 13.6), (7.8, 9.6), (5, 5.4), (2.6, 1), (1.8, -3)])), GOB[1], GOB[3]); p.put(brush(T([(1.6, -2), (3, 3), (7.6, 11)]), 1, 2, 2), GOB[2], n); p.put(brush(T([(-1.6, 1), (-1, 5), (2.4, 8.4)]), 1, 2, 1), GOB[0], n); p.put({dot(-1.6, 7.6), dot(-.8, 8)}, GOB[4], n); p.put({dot(.4, 2.4)}, GOB[3], n)
    # the map, held open: here he is
    mp = p.part(fill([(18, 48, 1), (24, 46.4), (36, 47.6), (48, 45.4), (60, 46, 1), (61.6, 68, 1), (19, 68, 1)]), MAP[1], OUT)
    p.put({q for q in mp if (q[0], q[1] - 1) not in mp} | {q for q in mp if (q[0] - 1, q[1]) not in mp}, MAP[0]); p.put(fill([(56, 40, 1), (57, 56), (55, 68, 1), (64, 68, 1), (64, 40, 1)]), MAP[2], mp); p.put({q for q in mp if q[0] == 32 and q[1] % 5}, MAP[2])
    p.rows(35, 50, ['......GGGGGGGGG......', 'GG..GGgggggggggGG..GG', 'GgGGggggggggggggGGGgG', '.GggGggkkggkkgggGggG.', '..GGGggkkggkkgggGGG..', '....GgggggGgggggG....', '....GgkgggGGggkgG....', '.....GgkkkkkkkgG.....', '......GggwwgggG......', '.......GGGGGGG.......'], {'G': GOB[3], 'g': GOB[1], 'k': DRK, 'w': 'ffffff'})
    p.rows(26, 56, ['r...r', '.r.r.', '..r..', '.r.r.', 'r...r'], {'r': SHR[1]}); p.put({(32, 56), (33, 54), (30, 62), (31, 61), (33, 62), (35, 61), (36, 62), (38, 62), (39, 61), (41, 62)}, MAP[4], mp)
    p.rows(12, 48, ['.....eeeeee..', '...eeabbbnne.', '..eabbbbccne.', '.eabbccceeee.', 'eabbceeabbbee', 'ebbceabbbbnne', 'ebbccebbcccne', 'ebbcceeeeeee.', 'ebbceabbbnne.', 'ebbccebbccne.', '.ebcceeeeee..', '.ebbceabnne..', '..ecccebcne..', '...eeeeeee...'],
           {'a': GOB[0], 'b': GOB[1], 'c': GOB[2], 'e': GOB[4], 'n': 'f7ecb8'})  # his hand, and two fingers of the other at the far corner
    for x, y, h in ((53, 44, 5), (57, 43, 7)):
        g = p.part(fill([(x, y, 1), (x + 2.8, y, 1), (x + 2.6, y + h), (x + 1.2, y + h + 1.4), (x, y + h)]), GOB[2], GOB[4]); p.put({q for q in g if (q[0] - 1, q[1]) not in g}, GOB[1]); p.put({(x + i, y + h - j) for i in (0, 1, 2) for j in (0, 1)}, 'f7ecb8', g)
    return p

# ---------------------------------------------------------------- Fenna: what rhymes with courier
PAL = SKIN['pale']
GIN = ['f4a85e', 'e07c3c', 'bf5a2c', '8c3a26', '5a2028']
YEL = ['fff09a', 'f2cf50', 'd2a336', '9a6c2e', '5e3c2c']
JAY = ['b8f0e4', '58c0bc', '2f8890', '245a72']

def paper(p, x, y, r=3.4):
    """A verse that didn't work."""
    m = p.part(fill([(x - r, y - .6, 1), (x - r * .5, y - r, 1), (x + r * .5, y - r * .9, 1), (x + r, y - .2, 1), (x + r * .7, y + r * .8, 1), (x - r * .2, y + r, 1), (x - r * .9, y + r * .6, 1)]), 'fbf6ea', '8a7c9c')
    p.put(fill([(x + r * .2, y - r * .4, 1), (x + r, y - .4, 1), (x + r * .7, y + r, 1), (x - r * .3, y + r + .4, 1)]), 'cfc6d8', m); p.put(stroke([(x - r * .6, y - .2), (x + .2, y + r * .2), (x + r * .4, y - r * .5)]), 'a497b4', m)

def fenna():
    p = Pic(); T = lambda pts: turn(pts, -5, (31, 38)); o = lambda x, y: T([(x, y)])[0][:2]; dot = lambda x, y: tuple(map(math.floor, o(x, y)))
    def coil(at, r, deg):
        """One turn of the tower her hair was this morning."""
        c = lambda pts: turn([(x * r[0], y * r[1]) for x, y in pts], deg, at)
        for q in ([(-.7, .3), (-1.1, .1), (-1.32, .75)], [(.8, -.3), (1.12, -.7), (1.34, -.3)]): p.part(brush(c(q), 3, 2.2, .7), GIN[2 if q[0][0] < 0 else 3], GIN[4])
        m = p.part(fill(c([(-1, .2), (-.8, -.7), (-.1, -1), (.7, -.85), (1, -.1), (.85, .7), (0, 1), (-.8, .85)])), GIN[2], GIN[4])
        p.put(fill(c([(.35, -1.2), (.62, 0), (.3, 1.2), (1.3, 1.2), (1.3, -1.2)])), GIN[3], m)
        for q, w, t in (([(-.96, .3), (-.6, -.3), (.1, -.5)], .5, 1), ([(-.7, .6), (-.2, .1), (.5, 0)], .34, 1), ([(-.8, 0), (-.5, -.5), (0, -.66)], .24, 0), ([(-.9, .55), (-.35, 0), (.45, -.16)], .2, 3), ([(-.6, .9), (0, .42), (.8, .3)], .2, 3), ([(-.3, -.86), (.3, -.6), (.9, -.2)], .2, 3), ([(.1, .8), (.6, .5), (.9, .4)], .2, 4), ([(.4, -.3), (.7, -.2), (.95, .1)], .2, 4)): p.put(brush(c(q), 0, max(1.2, w * r[1]), 0), GIN[t], m)
        return m
    # the loose end by her ear
    m = p.part(brush([(18, 38), (12.6, 44), (15, 50), (11, 57)], 4, 3, .6), GIN[2], GIN[4]); p.put(brush([(17, 39), (12.4, 44), (14, 49)], 0, 1.4, 0), GIN[1], m)
    # her shoulders, and the strap of a lute that has nothing to do yet
    body = p.part(fill([(23, 53), (13, 56), (7, 61), (5, 68, 1), (58, 68, 1), (56, 61), (49, 56), (39, 53)]), YEL[1], YEL[4]); p.put(brush([(17, 57), (11, 61), (9, 67)], 2, 3.4, 3.4), YEL[0], body); p.put(fill([(42, 54), (52, 58), (59, 68, 1), (46, 68, 1)]), YEL[2], body)
    neck = p.part(fill([(26, 48), (25.6, 56), (31, 61), (37, 56), (36.6, 48)]), PAL[3], YEL[4]); p.put(brush([(27, 54), (29, 58)], 1, 2, 1), PAL[2], neck)
    st = p.part(fill([(15, 56.6, 1), (19.4, 55, 1), (32, 68, 1), (26, 68, 1)]), '8a4a3a', YEL[4]); p.put(stroke([(17, 56), (28.6, 67)]), 'b86a4c', st)
    # the tower, leaning
    m = p.part(brush([(27, 8), (21, 3.4), (14.6, 4), (15.6, 7.4)], 6, 4, 1), GIN[2], GIN[4]); p.put(brush([(24, 5), (19, 3.4), (15.6, 4.6)], 0, 1.6, 0), GIN[1], m)
    coil((26.4, 9), (10.6, 5.4), -9); coil((30, 16.4), (14.6, 6.6), -6)
    # ears: she'd put a pen behind them if she weren't eating it
    for s in (-1, 1): ear(p, T, s, PAL, .8, 2)
    # the face
    f = p.part(fill(T([(-11, -12), (-12, -2), (-11.4, 4), (-9, 10.6), (-4.8, 16), (0, 18), (4.8, 16), (9, 10.6), (11.4, 4), (12, -2), (11, -12), (0, -16)])), PAL[1], PAL[4])
    p.ball(f, o(-1, 1), (15, 21), PAL, (.95, .3, -.1, -.6)); p.tidy(f)
    for x, y in ((-7.6, 6.4), (-5.6, 7.6), (-9, 8), (6.6, 6.8), (8.4, 7.4), (4.8, 8)): p.put({dot(x, y)}, PAL[3], f)
    p.put(brush(T([(-9.4, 5.6), (-7, 6.4)]), 1, 2.4, 1), 'f0a994', f)
    # the first turn, round her brow
    for c, k in (([(17, 30), (11, 29), (8.6, 33.6)], 2), ([(45, 24), (51, 24), (54, 28.4)], 3), ([(46, 32), (50.4, 34), (50.6, 38)], 3)): p.part(brush(c, 3.4, 2.4, .7), GIN[k], GIN[4])
    fr = p.part(fill([(18.4, 41, 1), (14.8, 32), (15.6, 25), (21, 20), (31, 18), (40, 19), (46.6, 24), (47.8, 31), (45.4, 39, 1), (43.8, 31), (40, 25.4), (32, 22.8), (25, 24.8), (20.8, 31)]), GIN[2], PAL[4])
    p.put(fill([(40, 17), (43, 24), (45.4, 40, 1), (50, 34), (49, 22)]), GIN[3], fr); p.put(brush([(17.4, 34), (18.6, 26), (30, 20.6)], 1, 3.6, 0), GIN[1], fr); p.put(brush([(18, 30), (21, 24), (28, 21)], 0, 1.8, 0), GIN[0], fr)
    for c in ([(20, 32), (24, 24.6), (34, 20)], [(27, 23.6), (33, 21), (41, 21)], [(17, 38), (17.4, 32), (20, 27)], [(36, 23.6), (41, 23.6), (45, 28)]): p.put(brush(c, 0, 1.4, 0), GIN[3 if c[0][0] < 30 else 4], fr)
    for x, y, r in ((14, 14.6, 4.2), (36, 6.6, 3.8), (45.6, 18.4, 4), (26, 15, 3)): paper(p, x, y, r)
    # eyes up: it must be written on the sky somewhere
    p.rows(20, 34, ['...kkkk..', '.kkwggkk.', 'kwwwggkwk', '.wwwggww.', '.wwwwwww.', '..wwwww..', '...sss...'], {'k': DRK, 'g': '4c8a4a', 'w': WHT, 's': PAL[3]}); p.rows(33, 33, ['..kkkk...', '.kkwggkk.', 'kwwwggkwk', '.wwwggww.', '.wwwwwww.', '..wwwww..', '...sss...'], {'k': DRK, 'g': '4c8a4a', 'w': WHT, 's': PAL[3]})
    p.put({(24, 35), (37, 34)}, 'ffffff')
    p.put(brush([(19.6, 33.4), (22.6, 30.6), (28.4, 28.4)], 1.2, 2.2, 1.8), GIN[3], f); p.put(brush([(33.6, 27.8), (38.6, 28.8), (42.6, 31.6)], 1.8, 2.2, 1.2), GIN[3], f); p.put(stroke([(30, 29), (30.4, 31.6)]) | stroke([(32.4, 29), (32, 31)]), PAL[3], f)
    # nose
    n = p.part(fill(T([(-.8, 2), (-2.4, 5.4), (-1.6, 7.4), (1, 7.8), (2.8, 6.4), (1.8, 4)])), PAL[1], PAL[3]); p.put({dot(-1, 5.2), dot(0, 5.2), dot(-1, 6)}, PAL[0], n); p.put({dot(1.8, 6.2), dot(1.4, 7)}, PAL[2], n)
    # the quill, gnawed
    m = p.part(fill(T([(-6.6, 12.6), (-3, 10.2), (0, 9.8), (3, 10), (6.8, 11.8), (3, 14.6), (-2.6, 15)])), DRK, PAL[3]); p.put(stroke(T([(-8, 13.6), (-6.6, 12)])) | stroke(T([(7, 11.4), (8.6, 12.8)])), PAL[4], f); p.put(brush(T([(-2.6, 16.4), (.4, 16.6), (3, 16)]), 0, 1.4, 0), PAL[3], f)
    p.put(brush([(12, 53.4), (27, 50.6), (46, 46.6)], 2, 2.2, 2), '8a5a3c'); p.put(stroke([(12, 52.4), (27, 50), (45, 46)]), 'fff0c8')
    q = dot(-2.8, 10.6); p.rows(q[0], q[1], ['wwwdwww', 'wwwdwww', 'wwwdwww', 'ww.d.ww'], {'w': WHT, 'd': 'b9a59c'})
    v = p.part(fill([(45, 47.6), (48, 41.6), (53.6, 36.6), (61.6, 31.6, 1), (61, 37), (59, 38.4), (58, 42.4), (55, 43.6), (53, 47), (49, 49)]), JAY[1], '3a2230'); p.put(fill([(45, 48), (53, 42.4), (61.8, 31.6, 1), (61, 40), (54, 48), (48, 50)]), JAY[2], v); p.put(stroke([(45, 47), (53, 42), (61, 33)]), JAY[0], v)
    for a, b in (((51, 47), (50, 44)), ((56, 43), (55, 41)), ((48, 42), (50, 43.4)), ((53, 38), (55, 40))): p.put(stroke([a, b]), JAY[3], v)
    p.part({(8, 54), (9, 54), (10, 54), (11, 53), (12, 53), (9, 55), (10, 55), (11, 54)}, '3a2230', OUT)
    return p

# ---------------------------------------------------------------- Rowan: "Halt, FOUL beast. Hm. Halt, foul BEAST."
STE = ['f6f3ec', 'c6c4c8', '9593a0', '646273', '393548']
PLM = ['d8606a', 'a02c42', '6c1e38', '43162c']

def rowan():
    p = Pic(); T = lambda pts: turn(pts, 4, (27, 33)); o = lambda x, y: T([(x, y)])[0][:2]; dot = lambda x, y: tuple(map(math.floor, o(x, y)))
    # a plume bigger than anything he has done
    pl = p.part(fill([(21, 18), (17.6, 11), (18, 5, 1), (21.6, 6), (23, 2, 1), (27, 3.4), (31, 1, 1), (34, 3), (39, 1.6, 1), (41, 4.4), (46.4, 4, 1), (47, 7.6), (51.4, 9, 1), (50, 12), (52.6, 15.6, 1), (48.4, 16), (47, 19, 1), (43.6, 14.6), (38, 11.4), (31, 11.4), (27, 18)]), PLM[1], PLM[3])
    p.put(fill([(24, 18), (28, 11), (38, 9.4), (46, 12), (52, 15), (52, 20), (44, 18), (36, 13), (30, 14)]), PLM[2], pl)
    for c in ([(21, 13), (22, 8), (24, 4)], [(26, 9), (28, 6), (31, 3)], [(33, 7), (36, 5), (39, 3.4)], [(40, 8), (43, 6.6), (46, 5.6)]): p.put(brush(c, 0, 2, 0), PLM[0], pl)
    for c in ([(24, 14), (25, 9), (27, 5)], [(30, 10), (32, 7), (35, 4.4)], [(37, 9.6), (40, 7.4), (42, 5.4)], [(43, 11), (46, 10), (50, 10)]): p.put(stroke(c), PLM[3], pl)
    # shoulders of mail
    body = p.part(fill([(19, 48), (10, 51), (4, 57), (2, 68, 1), (58, 68, 1), (53, 56), (46, 51), (36, 48)]), STE[2], STE[4]); p.put(fill([(38, 50), (48, 52), (58, 68, 1), (42, 68, 1)]), STE[3], body)
    p.put({q for q in body if q[1] % 3 == 0 and (q[0] + q[1] // 3) % 3 == 0}, STE[4], body)
    sh = p.part(fill([(15, 49), (7, 51.4), (2.4, 58), (1.6, 68, 1), (12, 68, 1), (15, 59), (19, 53)]), STE[1], STE[4]); p.put(brush([(14, 51), (6, 56), (4, 66)], 1, 2.4, 2), STE[0], sh); p.put(stroke([(5, 62), (11, 59), (16, 55)]), STE[3], sh)
    # the gorget
    g = p.part(fill([(16, 46), (16.6, 52), (27, 57.4), (37, 53), (39, 46)]), STE[1], STE[4]); p.put(brush([(18, 51), (26, 55), (35, 52)], 1, 1.6, 0), STE[0], g); p.put(fill([(14, 44, 1), (40, 44, 1), (39, 50), (28, 54), (17, 49)]), STE[3], g)
    # the face
    f = p.part(fill(T([(-12, -8), (-12.6, 0), (-11.8, 7), (-9.4, 13), (-5, 18.4), (0, 20), (5, 18.4), (9.6, 12.6), (12, 5), (12.6, -2), (12, -8)])), PLN[1], PLN[4])
    p.ball(f, o(-1, 3), (15, 21), PLN, (.965, .44, -.04, -.5)); p.tidy(f)
    # one eye for the enemy
    p.rows(31, 31, ['.....kkkk', '..kkkkkkk', 'kkkwwbkww', '.wwwwbbww', '..wwwwww.', '...sss...'], {'k': DRK, 'w': WHT, 'b': '4a6a9c', 's': PLN[3]}); p.put({(37, 33), (36, 32)}, DRK)
    p.put(brush([(28.6, 33), (33, 29.6), (41, 26.6)], 3, 2.6, 1.4), '7c4628', f); p.put(stroke([(27.4, 30), (28, 33), (27.6, 35)]), PLN[3], f)
    # a mouth in the middle of "foul", and what he calls a moustache
    p.put(oval(28, 47.4, 4, 3.4), 'c06a4a', f); p.put(oval(28, 47.6, 2.6, 2.2), DRK, f); p.put(brush([(26, 45.4), (28, 45)], 0, 1, 0), 'e08a68', f); p.put(brush([(26, 51.4), (29, 51.4)], 0, 1.4, 0), PLN[3], f)
    p.put({(22, 43), (23, 43), (24, 42), (31, 43), (32, 43), (33, 44)}, 'a5683a', f)
    n = p.part(fill(T([(.6, -1), (-.8, 3), (-2.4, 6.6), (-1, 9), (2.4, 9.4), (5, 8), (4.4, 4.6), (3, 1), (2.6, -1)])), PLN[1], PLN[3]); p.put(fill(T([(2.6, -1), (3.4, 3), (6, 8), (2, 10), (3, 5)])), PLN[2], n); p.put({dot(.4, 5.6), dot(1.2, 5.6), dot(.4, 6.6)}, PLN[0], n); p.put({dot(0, 9), dot(3.6, 8.8)}, PLN[4], n)
    # the helm
    hm = p.part(fill(T([(-16, 2), (-16.6, -6), (-13, -14), (-5, -19), (4, -19), (12, -14.4), (16.4, -6), (16.4, 2), (15, 11), (12.8, 14, 1), (12.6, 4), (11.8, -5), (4, -8), (-6, -8), (-12, -3), (-12.6, 4), (-12.8, 15, 1), (-15.4, 12)])), STE[2], STE[4])
    p.put(brush(T([(-13.6, -5), (-9, -13), (0, -16.6)]), 2, 5, 2), STE[1], hm); p.put(brush(T([(-10, -12), (-5, -16)]), 0, 2, 0), STE[0], hm); p.put(fill(T([(9, -17, 1), (13, -6), (13, 14, 1), (18, 12, 1), (18, -8)])), STE[3], hm)
    # the visor: the pin on this side never was any good
    v = p.part(fill([(9.4, 30), (11, 25), (26, 18.4), (42, 14.6), (46, 18), (46, 22.4), (36, 25.4), (28, 29.4), (22, 36.4), (15, 39.4), (10.4, 37)]), STE[1], STE[4])
    p.put(fill([(10, 34), (20, 31), (32, 25), (46, 20), (47, 24), (34, 28), (24, 37), (14, 41)]), STE[2], v); p.put(brush([(13, 26.4), (26, 20.4), (40, 16.6)], 0, 2, 0), STE[0], v)
    p.put(brush([(14, 31.4), (22, 28)], 2.4, 2.4, 2.4), DRK, v); p.put({(17, 30), (18, 29), (18, 30), (20, 29)}, WHT, v); p.put({(19, 29), (19, 30)}, '4a6a9c', v); p.put(brush([(27, 25.4), (32, 23.4)], 2, 2, 2), DRK, v)
    for x, y in ((15, 36), (18, 35), (21, 33), (24, 31)): p.put({(x, y)}, STE[4], v)
    q = p.part(oval(44, 19, 2.4, 2.4), GLD[1], STE[4]); p.put({(43, 18)}, GLD[0], q)
    # the enemy
    m = p.part(oval(50.4, 47, 10.8, 10.8), GLD[1], OUT); p.put({z for z in m if z[0] + z[1] > 100}, GLD[2]); p.put({z for z in m if z[0] + z[1] < 90}, GLD[0], m)
    gl = p.part(oval(50.4, 47, 8.4, 8.4), 'd6ecf4', GLD[3]); p.put({z for z in gl if z[0] - z[1] in (-3, -2, 0)}, 'ffffff')
    p.rows(44, 41, ['....rrr......', '...ggggrr....', '..gggggggg...', '..gGGpbbbGg..', '..GGppbkkGG..', '..gppwkpkkG..', '..gpppnppkG..', '...ppppppp...', '...pphhpp....', '....phhp.....', '.....pp......', '..ggggggg....', '.ggggggggg...'],
           {'r': PLM[1], 'g': STE[1], 'G': STE[2], 'p': PLN[1], 'b': '7c4628', 'k': DRK, 'w': WHT, 'n': PLN[3], 'h': '9c4636'})
    hd = p.part(fill([(48, 57, 1), (53, 57, 1), (53, 68, 1), (48, 68, 1)]), GLD[2], OUT)
    for x, y, w in ((44.6, 58.6, 10.4), (45.4, 61.6, 10)):  # his glove round the handle
        g = p.part(fill([(x, y + .4), (x + 3, y - .4), (x + w - 2, y - .2), (x + w, y + 1.2), (x + w - 2, y + 2.8), (x, y + 2.6)]), STE[1], STE[4]); p.put({z for z in g if z[1] > y + 1.2 or z[0] > x + w - 3}, STE[2], g); p.put({(round(x) + 4, round(y)), (round(x) + 4, round(y) + 1)}, STE[4], g)
    return p

# ---------------------------------------------------------------- a guard of Greyhold's old watch: nobody gets past him, he'd have dreamt it
WHT5 = HAIR['white']
def guard():
    p = Pic(); T = lambda pts: turn(pts, 13, (30.6, 32)); o = lambda x, y: T([(x, y)])[0][:2]; dot = lambda x, y: tuple(map(math.floor, o(x, y)))
    # the halberd that holds him up
    hb = p.part(fill([(53, 8), (58, 5.6), (61.6, 3, 1), (61.6, 20, 1), (58, 17.6), (53, 16)]), STE[2], STE[4]); p.put(fill([(58.4, 4, 1), (62.6, 2, 1), (62.6, 21, 1), (58.4, 18, 1)]), STE[0], hb); p.put({(60, 9), (61, 9), (61, 10), (60, 15)}, STE[2], hb)
    sp = p.part(fill([(51.6, 1, 1), (54, 8), (53, 18, 1), (50, 18, 1), (49.4, 8)]), STE[1], STE[4]); p.put({q for q in sp if q[0] > 51}, STE[2])
    sh = p.part(fill([(50, 17, 1), (53.4, 17, 1), (54, 68, 1), (50.6, 68, 1)]), WOD[1], WOD[3]); p.put({q for q in sh if (q[0] + 1, q[1]) not in sh}, WOD[2]); p.put({q for q in sh if (q[0] - 1, q[1]) not in sh}, WOD[0])
    # the cloak, up to where his neck should be
    body = p.part(fill([(20, 45), (10, 47), (3.6, 53), (1.6, 68, 1), (62, 68, 1), (59, 57), (50, 50), (40, 46)]), CYN[1], CYN[4])
    p.put(brush([(14, 49), (6, 55), (4, 67)], 2, 4, 4), CYN[0], body); p.put(fill([(36, 50), (50, 50), (59, 57), (62, 68, 1), (40, 68, 1)]), CYN[2], body)
    for c in ([(17, 53), (13, 59), (12, 67)], [(26, 55), (24, 60), (24, 67)]): p.put(brush(c, 0, 1.8, 1), CYN[2], body)
    p.put(brush([(38, 55), (40, 60), (40, 67)], 0, 1.8, 1), CYN[3], body)
    # the helm
    hm = p.part(fill(T([(-16, -6), (-14, -15), (-7, -20.6), (1, -22), (8, -20.6), (14, -15), (16, -6), (16.4, 6), (15, 16), (8, 20), (0, 21), (-8, 20), (-15, 16), (-16.4, 6)])), STE[2], STE[4])
    p.put(brush(T([(-12.4, 4), (-12.6, -9), (-3, -18)]), 5, 7, 2), STE[1], hm); p.put(brush(T([(-11.6, -8), (-8, -14), (-3, -17.6)]), 0, 2, 0), STE[0], hm); p.put(fill(T([(8, -21, 1), (11, -8), (11, 20, 1), (18, 16, 1), (18, -8)])), STE[3], hm)
    p.put(stroke(T([(2, -21), (3, -14), (3, -8)])), STE[3], hm); p.put(stroke(T([(1, -21), (2, -14), (2, -8)])), STE[1], hm)
    for x, y in ((-5, -13), (-6, -12), (7, -16)): p.put({dot(x, y), dot(x + 1, y)}, 'a8765c', hm)  # rust, from sleeping in the rain
    # what shows of him in it
    f = p.part(fill(T([(-13, -3, 1), (-6, -4.4), (0, -4), (6, -4.4), (13, -3, 1), (12.6, 7), (6, 8), (6, 18), (-6, 18), (-6, 8), (-12.6, 7)])), PLN[1], STE[4])
    p.put(fill(T([(-14, -5, 1), (14, -5, 1), (14, 9, 1), (9, 9), (9.4, -.6), (0, -1.6), (-10, -.6), (-14, 1)])), PLN[2], f); p.put(fill(T([(-7, 10, 1), (7, 10, 1), (7, 19, 1), (-7, 19, 1)])), PLN[3], f); p.put(brush(T([(-2, 16.4), (1, 17), (4, 16.4)]), 1, 1.8, 1), DRK, f)
    # one eye asleep, the other going to be polite about it
    p.put(fill(T([(-11, 2), (-7.6, -.4), (-4, 1.6), (-4.4, 4), (-10.6, 4.4)])), PLN[1], f); p.put(brush(T([(-10, 1.6), (-7.6, .8), (-5.4, 1.6)]), 0, 1.4, 0), PLN[0], f)
    p.put(stroke(T([(-11.4, 3), (-7.6, 5), (-4, 3.4)])), DRK, f); p.put({dot(-10.6, 5), dot(-8, 6)}, PLN[3], f)
    e = fill(T([(3.6, 3), (5.6, .2), (9, -.4), (12, 1.8), (11, 4.8), (7.6, 5.6), (4.6, 5)])); p.put(e, WHT, f); q = dot(8.4, 2.8); p.put({(q[0] + i, q[1] + j) for i in (0, 1) for j in (-1, 0, 1)}, DRK, e); p.put({(q[0], q[1] - 1)}, 'ffffff', e)
    p.put(stroke(T([(3, 2.8), (5.6, -.4), (9, -1), (12.4, 1.4)])), DRK, f); p.put(stroke(T([(5, 6.4), (8, 6.8), (11, 6)])), PLN[3], f)
    # his own brows, which have come out to look
    for pts, t in (([(-14, 1), (-9, -2.6), (-3, -1.4)], 1), ([(2.4, -3), (8, -7.6), (15, -5.4)], 1)):
        b = p.part(brush(T(pts), 2.4, 4, 2), WHT5[t], WHT5[4]); p.put(brush(T([(x, y - .9) for x, y in pts]), 0, 1.6, 0), WHT5[0], b)
    # the moustache
    for s, pts in ((-1, [(0, 8.4), (-7, 8), (-14, 10), (-19, 7.6), (-21, 2), (-23.4, -2.6, 1), (-25, 4), (-23, 11), (-17, 16), (-9, 16.4), (-3, 14.4), (0, 12)]), (1, [(0, 8.4), (7, 8), (14, 9), (17, 6), (18, 1), (20, -4, 1), (22, 3), (20.6, 10), (16, 15), (9, 16.4), (3, 14.4), (0, 12)])):
        m = p.part(fill(T(pts)), WHT5[1 if s < 0 else 2], WHT5[4])
        if s < 0:
            p.put(brush(T([(-3, 9.6), (-12, 11.6), (-20, 8), (-23, 1)]), 1, 2.8, 0), WHT5[0], m)
            for c in ([(-2, 12.4), (-9, 14.6), (-17, 13.4), (-22, 8)], [(-6, 10.4), (-13, 12.6), (-19, 10)]): p.put(stroke(T(c)), WHT5[2], m)
        else:
            p.put(brush(T([(3, 9.6), (11, 10.6), (17, 8), (19.4, 1)]), 1, 2.2, 0), WHT5[1], m)
            for c in ([(2, 12.4), (9, 14.6), (15, 13), (19.6, 7)], [(5, 10.6), (12, 12), (17, 9)]): p.put(stroke(T(c)), WHT5[3], m)
    # the nose, warm
    n = p.part(fill(T([(-1.8, -1), (-4, 3), (-5, 6.6), (-3, 9.8), (.4, 10.6), (3.8, 9.6), (5.2, 6.4), (3.8, 3), (1.8, -1)])), 'e98a62', PLN[4]); p.put(fill(T([(1.4, -1), (3, 4), (2.6, 8), (-1, 11), (4, 10.6), (6, 6), (4, 2)])), 'c9634a', n); p.put(brush(T([(-2.4, 4), (-2.8, 6.4)]), 1.4, 2.4, 1), 'ffc09a', n); p.put({dot(-1.8, 9.6), dot(2, 9.6)}, PLN[4], n)
    # his glove, which knows its work without him
    p.rows(46, 50, ['...eeeeeee...', '..eaabbbbce..', '.eaabbbbbcce.', '.eeeeeeeeece.', '.eaaabbbbcce.', 'eaabbbbbbccde', '.eeeeeeeeecde', '.eaaabbbbccde', 'eaabbbbbbccde', '.eeeeeeeeecde', '..eaabbbcccde', '..ebbbbbccde.', '...eeeeeeee..', '....ebbbcde..'], dict(zip('abcde', ['d39a68', 'ad7450', '8a5640', '6a3f38', '432830'])))
    return p

CAST = {'fafnyr': fafnyr, 'rimefang': rimefang, 'hollow_king': hollow_king, 'hollow_captain': hollow_captain, 'hollow_guard': hollow_guard, 'dunstan': dunstan, 'goblin_pedlar': goblin_pedlar, 'fenna': fenna, 'rowan': rowan, 'guard': guard}

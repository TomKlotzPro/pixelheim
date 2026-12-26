"""The courier's bestiary, group wood: slime, king_slime, goblin, goblin_spear, goblin_digger, wolf, orc, troll.
A function a beast; draw.py draws them."""
import os, sys
sys.path.append(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../portraits'))
import kit; kit.N = 116  # the kit's own shapes, on a bigger sheet
from kit import *

def mix(a, b, k): return '%02x%02x%02x' % tuple(round(int(a[i:i + 2], 16) * (1 - k) + int(b[i:i + 2], 16) * k) for i in (0, 2, 4))
def core(m, k):
    """The shape without its k outer pixels."""
    for _ in range(k): m = {(x, y) for x, y in m if {(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)} <= m}
    return m
def mv(pts, dx, dy): return [(q[0] + dx, q[1] + dy, *q[2:]) for q in pts]
def plug(p):
    """A hole of a few pixels is a mistake, not daylight."""
    free = {(x, y) for x in range(N) for y in range(N)} - set(p.px)
    while free:
        hole, todo = set(), {next(iter(free))}
        while todo: hole |= todo; todo = near(todo) & free - hole
        free -= hole
        if len(hole) < 16: p.put(hole, OUT)
    return p
def limb(p, pts, a, b, c, R, hi=.2):
    m = form(p, brush(pts, a, b, c), R, max(1, round(b * .2)), max(2, round(b * .3)))
    if hi: p.put(brush([(x - b * .17, y - b * .22) for x, y in pts], 0, b * hi, 0), R[0], m)
    return m
def side(m, dx, dy): return {(x, y) for x, y in m if (x + dx, y + dy) not in m}  # the part of a shape that looks that way
def form(p, m, R, l=2, s=3):
    """A part with its light side and its shade side."""
    p.part(m, R[2], R[4]); p.put(side(m, s, s), R[3]); p.put(side(m, -l, -l), R[1]); return m

# ---------------------------------------------------------------- jelly: the light goes in at the top left and gathers at the bottom right
def jelly(p, m, R, deep, glow=(8, 6)):
    p.put(m, R[3]); a = core(m, 2); p.put(a, R[2]); p.put(deep, R[3], a)
    b = core(m, 3); foot = max(y for x, y in m); wave = lambda x, h: foot - h + 1.4 * math.sin(x / 5.2) + .9 * math.sin(x / 2.3 + 1)
    p.put({(x, y) for x, y in side(a, *glow) if y < foot - glow[1] - 3 or (x + glow[0], y) not in a} | {(x, y) for x, y in a if y > wave(x, glow[1])}, R[1])
    p.put({(x, y) for x, y in side(b, glow[0] // 3, 0) if y > 60} | {(x, y) for x, y in b if y > wave(x + 9, 4.4)}, R[0], b)

def bubble(p, x, y, r, R): b = p.part(oval(x + .5, y + .5, r, r), R[2], R[4]); p.put({(x - int(r) + 1, y - int(r) + 1), (x - int(r) + 2, y - int(r) + 1)} & b, R[0], b)

def slime():
    p = Pic(); R = ['e2f79a', 'a6e650', '5cc433', '2b9334', '125f35', '0a3826']
    big = fill([(5, 79), (6, 63), (13, 45), (27, 33), (42, 30), (56, 35.6), (65, 48), (70, 62), (73.4, 74), (71, 82), (64, 86), (40, 86), (14, 86), (7, 83)])
    m = {q for q in big | brush([(66, 76), (72, 77), (78, 80.4), (84, 77), (90, 75)], 12, 2.4, 12) | brush([(63, 55), (69, 61.6), (75, 65)], 9, 4, .8) | brush([(94, 65), (87, 66), (81, 68)], 9, 4.4, .8) | fill([(85, 81), (82.6, 70), (88, 60.6), (97, 58.4), (106, 64), (110, 75), (108, 82), (102, 86), (90, 86), (86, 83)]) if q[1] < 84}
    jelly(p, m, R, fill([(13, 66), (18, 50), (32, 39), (46, 38), (57, 47), (62, 60), (60, 74), (40, 80), (20, 78)]))
    # the letter it swallowed, stamp up
    T, o, dot = head(-13, (42, 70), .96); L = [mix(c, R[1], k) for c, k in (('fffaf0', .18), ('f1e3c4', .3), ('c9ad84', .4), ('6b4a3a', .3))]
    e = p.part(fill(T([(-15, -9.4, 1), (15, -9.4, 1), (15, 9.4, 1), (-15, 9.4, 1)])), L[0], R[4]); p.put(side(e, 2, 2), L[1])
    for y, a, b in ((-1, -11, 2), (2.6, -11, -1), (6, -11, 1)): p.put(stroke(T([(a, y), ((a + b) / 2, y + .5), (b, y)])), L[3], e)
    st = p.part(fill(T([(5, -7.4, 1), (13, -7.4, 1), (13, 2, 1), (5, 2, 1)])), L[1], L[2]); p.put(fill(T([(6.4, -6, 1), (11.8, -6, 1), (11.8, .8, 1), (6.4, .8, 1)])), 'cf5a35', st); p.put({dot(9, -3.4), dot(8, -2.4), dot(10, -2)}, 'f0b45a', st)
    # bubbles, and the window of the sky on its shoulder
    for x, y, r in ((17, 71, 3.4), (22, 63, 1.5), (61, 60, 2.5), (64, 70, 1.5), (13, 62, 1.5)): bubble(p, x, y, r, R)
    p.put(brush([(13, 57), (18, 46), (27, 38.6)], 2, 5, 3), R[0], m); p.put(brush([(32, 36), (36, 34.8)], 2.4, 2.6, 1.6), R[0], m); p.put(brush([(86, 72), (88, 66.6), (92.6, 63)], 1.4, 3, 1.6), R[0], m)
    # it looks at the half of itself that has just been born
    E = {'k': DRK, 'w': 'f7fbe4', 'h': 'ffffff', 'g': R[4]}
    p.rows(26, 42, ['....kkkkk...', '..kkwwwwwkk.', '.kwwwwkkkkwk', '.wwwwkkhhkkw', '.wwwwkkhkkkw', '..wwwkkkkkkw', '...wwwkkkkw.', '....gggggg..'], E)
    p.rows(46, 43, ['...kkkkk...', '.kkwwwwkkk.', 'kwwwkkkkkwk', 'wwwkkhhkkkw', 'wwwkkhkkkkw', '.wwkkkkkkw.', '..wwkkkkw..', '...ggggg...'], E)
    p.put(stroke([(34, 52.4), (39, 55.8), (45, 55.6), (50, 52.8)]), DRK)
    p.rows(87, 67, ['..kkkk..', '.kwwwwk.', 'kkhkwwwk', 'khhkkwww', 'kkkkkwww', '.kkkwww.', '..gggg..'], E); p.rows(98, 66, ['..kkkk..', '.kwwwwk.', 'kkhkwwwk', 'khhkkwww', 'kkkkkwww', '.kkkwww.', '..gggg..'], E)
    p.rows(94, 76, ['.kk.', 'krrk', 'krrk', '.kk.'], {'k': DRK, 'r': 'a5432f'})
    return p

def king_slime():
    p = Pic(); R = ['c9f8ec', '86ded2', '4cbcb9', '3398a3', '1f717e', '123c4e']
    m = fill([(3.4, 80), (2.4, 71), (7, 62), (14.6, 56, 1), (14, 45), (20, 32), (33, 23), (48, 19.4), (54, 13), (60, 19), (76, 22), (90, 31), (97, 44), (97, 56, 1), (104, 62), (109, 71), (108.4, 80), (104, 86), (84, 88), (56, 88), (28, 88), (7, 86)]); m = smooth({q for q in m if q[1] < 86})
    jelly(p, m, R, fill([(20, 60), (22, 42), (36, 30), (56, 27), (76, 30), (88, 42), (90, 58), (96, 70), (80, 80), (50, 83), (20, 80), (14, 70)]), (12, 8))
    p.put(brush([(14.4, 56), (20, 59.6), (24, 61)], 1.6, 1.8, 0), R[4], m); p.put(brush([(97, 56), (91, 60), (85, 61)], 1.6, 1.8, 0), R[4], m)
    W = [mix(c, R[2], .34) for c in ('e2b27a', 'c08a54', '94613c', '6b4028')]
    # a whole signpost
    po = p.part(fill([(30.6, 33, 1), (33, 30.4, 1), (35.6, 33, 1), (31, 81, 1), (25.4, 81, 1)]), W[1], R[4]); p.put(side(po, 2, 0), W[2]); p.put(side(po, -1, 0), W[0])
    for a, lines in (([(22, 38.6, 1), (43, 36.6, 1), (49.6, 41.6, 1), (43.6, 47.6, 1), (22.6, 48, 1)], ([(26, 42), (32, 41.2)], [(35, 41), (41, 40.6)], [(27, 45), (37, 44.4)])), ([(41, 53, 1), (20, 54.4, 1), (12.6, 59.6, 1), (20, 65, 1), (41.6, 63, 1)], ([(20, 58), (27, 57.4)], [(30, 57), (37, 56.8)], [(22, 61.4), (35, 60.4)]))):
        b = p.part(fill(a), W[1], R[5]); p.put(side(b, 0, 2), W[2]); p.put(side(b, 0, -1), W[0])
        for l in lines: p.put(stroke(l), W[3], b)
    # somebody's boot
    T, o, dot = head(13, (83, 71), .94); B = [mix(c, R[2], .3) for c in ('d99a60', 'a5643c', '7a4230', '4a2430')]
    b = p.part(fill(T([(-9, -12, 1), (2, -12, 1), (2.4, -2), (8, 1.6), (13.4, 5), (13.6, 10, 1), (-9.6, 10, 1), (-8.4, 0)])), B[1], R[5]); p.put(side(b, 3, 2), B[2]); p.put(brush(T([(-6.6, -9), (-6.4, -2), (-7, 5)]), 1, 2, 1), B[0], b)
    p.put(fill(T([(-9.6, 7.4, 1), (13.8, 7.4, 1), (13.8, 11, 1), (-9.6, 11, 1)])), B[3], b); p.part(fill(T([(-9.6, -12), (-3.6, -14), (2.6, -12), (-3.6, -10)])), B[3], R[5])
    for y in (-7, -3.6, -.4): p.put(stroke(T([(-1.6, y), (3, y - 1.4 + (y > -3) * 2)])), W[0], b)
    for x, y, r in ((64, 63, 2.5), (60, 73, 3.4), (53, 65, 1.5), (47, 74, 2.5), (100, 71, 2.5), (10, 71, 2.5), (69, 69, 1.5)): bubble(p, x, y, r, R)
    # the light on top of it all
    p.put(brush([(18.6, 48), (21, 38), (29, 29.6)], 2, 5, 3), R[0], m); p.put(brush([(35, 26.4), (41, 24.4)], 2.4, 2.8, 1.8), R[0], m); p.put(brush([(6, 74), (8, 67), (13, 62)], 1, 3, 1), R[0], m)
    # a king: his lids are too good for you
    E = {'k': DRK, 'w': 'f1fbf4', 'h': 'ffffff', 'l': R[3], 'd': R[4], 'c': R[1]}
    p.rows(47, 31, ['.....cccccccc......', '...cccllllllccc....', '..cclllllllllllc...', '.ccllllllllllllll..', 'kkkkkkkkkkkkkkkkkkk', '.kwwwwkkhhkkwwwwkk.', '..wwwwkkhhkkwwwww..', '...wwwkkkkkkwwww...', '....wwwkkkkwwww....', '.....ddddddddd.....'], E)
    p.rows(76, 33, ['....ccccccc.....', '..cccllllllcc...', '.ccllllllllllc..', 'cclllllllllllll.', 'kkkkkkkkkkkkkkkk', '.kwwwkkhhkkwwwk.', '..wwwkkhhkkwww..', '...wwkkkkkkww...', '....wwkkkkww....', '.....dddddd.....'], E)
    p.put(brush([(61, 49.6), (66, 46.4), (70, 48.6), (74.6, 46.2), (80, 49.6)], 1, 1.8, 1), DRK); p.put(brush([(65.6, 51.4), (70, 52.6), (75, 51)], 1.4, 3, 1.4), R[1]); p.put(stroke([(64, 56), (70.4, 58), (77.6, 55.6)]), R[4])
    # a crown like a cherry
    T, o, dot = head(9, (55, 10)); G = ['fff4ac', 'ffd952', 'eaa032', 'a8641f', '5e3018']
    c = p.part(fill(T([(-8, 6, 1), (-9.6, -4, 1), (-4.4, .6, 1), (0, -7.6, 1), (4.4, .6, 1), (9.6, -4, 1), (8, 6, 1), (0, 7.4)])), G[1], G[4]); p.put(side(c, 4, 1), G[2]); p.put(brush(T([(-7, 4.6), (0, 6), (7, 4.6)]), 1.4, 1.6, 1.4), G[2], c); p.put(brush(T([(-6.6, 2.4), (0, 3.6), (6.6, 2.4)]), .8, 1, .8), G[3], c)
    p.put(brush(T([(-7, 0), (-6.4, 3)]), 1, 1.4, .8), G[0], c); p.put(brush(T([(-1, -4), (-1, 1)]), .8, 1.4, .8), G[0], c); g = p.part(oval(*o(0, 1), 1.8, 1.8), 'd8403a', G[3]); p.put({dot(-1, 0)}, 'ffb0a0', g)
    for a in ((-9.6, -5), (0, -8), (9.6, -5)): x, y = dot(*a); q = p.part({(x + i, y + j) for i in (-1, 0, 1) for j in (-1, 0, 1)}, G[1], G[3]); p.put({(x - 1, y - 1), (x, y - 1), (x - 1, y)}, G[0], q); p.put({(x + 1, y + 1)}, G[2], q)
    return p

def goblin():
    p = Pic(); S = ['e6f27c', 'a6d23c', '6aac2c', '3a7c2e', '1b4a2a']; D = ['c8403a', 'a32226', '7c121c', '560c1a', '320a16']; C = ['ff8a6a', 'e8402c', 'c01f22', '8a121e', '4e0a18']; B = ramp('6e4a28'); L = ramp('b0683c'); G = ['fff4ac', 'ffd952', 'eaa032', 'a8641f', '5e3018']
    # the far arm, pumping
    limb(p, [(70, 47), (82, 52), (90, 45)], 6, 5.4, 5, S)
    h = p.part(fill([(87, 46), (86, 39), (90, 35), (97, 35), (99, 40), (97, 46), (92, 48)]), S[2], S[4]); p.put(side(h, 2, 2), S[3]); p.put(side(h, -2, -2), S[1])
    for y in (38, 41): p.put(stroke([(92, y), (97.6, y + .6)]), S[4], h)
    # legs that have practised
    limb(p, [(60, 62), (56, 74), (43, 77)], 8, 6, 5, S)
    s = form(p, fill([(45, 72, 1), (46, 81), (38, 82), (30, 78), (22, 68), (23, 63.4, 1), (29, 66), (36, 72)]), B)
    limb(p, [(68, 60), (85, 58), (92, 69)], 9, 7, 5, S)
    s = form(p, fill([(87, 68, 1), (96, 66, 1), (99, 70), (106, 67), (110, 60, 1), (110.6, 70), (106, 77), (97, 79), (89, 77)]), B); p.put(brush([(90, 71), (97, 72)], 1.4, 1.4, 1.2), B[1], s)
    # a tunic, once somebody's curtain
    t = p.part(fill([(50, 42), (64, 38), (72, 46), (77, 56), (80, 66, 1), (74, 64, 1), (71, 70, 1), (65, 65, 1), (59, 70, 1), (55, 64, 1), (48.6, 66, 1), (51, 54)]), D[2], D[4]); p.put(side(t, 5, 3), D[3]); p.put(brush([(54, 46), (56, 54), (54, 61)], 3, 4, 2), D[1], t); p.put(brush([(53, 46), (54, 52)], 0, 1.8, 0), D[0], t)
    r = p.part(brush([(50, 59), (62, 61), (76, 57)], 3, 3, 3), B[1], D[4]); p.put(side(r, 0, 1), B[2])
    # your purse, and the hole in it
    for x, y in ((17, 84), (24.6, 80)): c = p.part(oval(x, y, 2.9, 2.6), G[1], G[4]); p.put(side(c, 1, 1), G[2]); p.put({(int(x - 1), int(y - 1))}, G[0], c)
    b = p.part(fill([(16, 53), (9, 58), (5, 66), (8, 74), (16, 77), (25, 75), (28.6, 67), (26, 58), (21, 53)]), L[2], L[4]); p.ball(b, (15, 63), (15, 15), L, (.97, .62, .05, -.5)); p.tidy(b)
    c = p.part(oval(19, 76, 3, 2.6), G[1], G[4]); p.put(side(c, 1, 1), G[2]); p.put({(17, 75), (18, 74)}, G[0], c)
    n = p.part(fill([(12, 54, 1), (10, 47, 1), (14, 49, 1), (17, 45.6, 1), (20.6, 48.6, 1), (25, 46, 1), (24, 54, 1), (18, 56)]), L[1], L[4]); p.put(side(n, 3, 1), L[2]); p.put(brush([(12, 54), (18, 55.4), (24, 53.6)], 2, 2, 2), 'e8cf94', n); p.put(brush([(12, 55), (18, 56.2), (24, 54.6)], .6, .8, .6), 'a5823f', n)
    # the near arm behind him, the purse at the end of it
    limb(p, [(55, 48), (42, 55), (28, 50)], 7, 6, 5, S)
    h = p.part(fill([(29, 45), (24, 44), (18, 47), (17, 51), (20, 55), (26, 55.4), (30, 53)]), S[1], S[4]); p.put(side(h, 2, 3), S[2])
    for a in ([(19, 49), (24, 49.6)], [(19.6, 52), (25, 52.4)]): p.put(stroke(a), S[4], h)
    # the scarf, still catching up
    q = p.part(fill([(50, 38), (40, 40), (32, 36), (24, 38, 1), (29, 41, 1), (25, 45, 1), (36, 45), (46, 46), (53, 45)]), C[2], C[4]); p.put(side(q, 0, 2), C[3]); p.put(brush([(48, 40.6), (40, 42), (32, 38.6)], 1, 2, 1), C[1], q)
    q = p.part(brush([(48, 41), (58, 45), (70, 41)], 7, 7.6, 6), C[2], C[4]); p.put(side(q, 2, 2), C[3]); p.put(brush([(50, 40), (58, 43), (66, 41)], 1, 2.4, 1), C[1], q)
    # the head, turned back to see your face
    T, o, dot = head(7, (58, 25))
    for s, pts in ((1, [(12, -9), (24, -12), (40, -21, 1), (35, -8), (25, 2), (13, 3)]), (-1, [(-12, -8), (-23, -9), (-40, -13, 1), (-34, -3), (-24, 5), (-13, 4)])):
        e = p.part(fill(T(pts)), S[1 if s < 0 else 2], S[4]); p.put(side(e, 1, 3), S[3 if s > 0 else 2]); p.put(fill(T([(s * 15, -5), (s * 25, -7), (s * 34, -13 + (s < 0) * 4), (s * 27, -2), (s * 16, 1)])), 'b8674a' if s < 0 else '8a4a3a', e); p.put(brush(T([(s * 16, 1), (s * 26, -1), (s * 34, -10)]), 1, 1.4, 0), S[3 if s < 0 else 4], e)
    f = p.part(fill(T([(-16, -4), (-13, -13), (-4, -17.6), (5, -17.4), (13, -13), (16, -4), (14.6, 5), (9, 13), (1, 17), (-8, 14.6), (-14, 6)])), S[1], S[4]); p.ball(f, o(-1, -1), (18, 19), S, (.955, .5, -.12, -.72)); p.tidy(f)
    p.put(brush(T([(-8, -13), (-3, -15), (2, -15)]), 1, 2, 0), S[0], f)
    # the grin, a coin in it
    g = fill(T([(-13, 2, 1), (-6, 5.6), (3, 6), (13.4, .6, 1), (12, 7), (5, 13), (-3, 13.6), (-10, 9)])); p.put(near(g), S[4], f); p.put(g, DRK)
    u = {q for q in g if (q[0], q[1] - 4) not in g}; lo = {q for q in g if (q[0], q[1] + 2) not in g}; p.put({q for q in lo if q[0] % 5 < 3}, WHT)
    p.rows(50, 30, ['', '..oyyyyyo..', '.oyhhyyyao.', '.oyhyaayao.', '.oyyaayyao.', '.oyyaayyao.', '.oyyyaayao.', '..oyyyyao..', '...ooooo...'], dict(zip('hyao', (G[0], G[1], G[2], G[4]))))
    p.put(u, WHT); p.put({q for q in u if q[0] in (47, 51, 55, 60, 65, 69)}, 'b9a98c')
    # a snub nose, turned up at the law
    n = p.part(fill(T([(-2, -3), (-7, -3.6), (-11.6, -5.4), (-13, -2), (-10.6, 2), (-6, 3.6), (-1, 3), (1, 0)])), S[1], S[3]); p.put(side(n, 1, 2), S[2]); p.put(brush(T([(-4, -1.6), (-8, -2), (-11, -3)]), 1, 2.2, 1.4), S[0], n); p.put({dot(-9.4, 1), dot(-5.6, 2)}, S[4])
    p.put(stroke(T([(-13.6, 0), (-14.6, 3)])) | stroke(T([(14.4, -2), (15, 2)])), S[3], f)
    E = {'k': DRK, 'w': 'fbf6c0', 'h': 'ffffff', 'd': S[3]}
    p.rows(42, 14, ['...kkkkk..', '.kkwwwwwk.', 'kwkkkwwwwk', 'wwkhkwwww.', '.wkkkwww..', '..dddddd..'], E); p.rows(61, 16, ['..kkkkkk..', '.kwwwwwwkk', 'kkkkwwwww.', 'wkhkwwwww.', '.kkkwwww..', '..ddddd...'], E)
    p.put(brush(T([(-13, -9), (-9, -12.6), (-4, -11)]), 1.4, 2.4, 1.4), S[4], f); p.put(brush(T([(4, -10.4), (9, -12.4), (13, -8.6)]), 1.4, 2.4, 1), S[4], f)
    return p

# the two in helmets: a minty skin, a red crest
K1 = ['6d6a78', '4a4754', '322f3c', '211f2a', '14121a']; MINT = ['dcf7a8', '9ee172', '68b858', '3f8450', '1c4a3a']; CREST = ['f08a72', 'd04a42', 'a83034', '741f2e', '420f20']; SHAFT = ['f2cc94', 'd6a262', 'a9743c', '7a4f2c', '452720']

def goblin_spear():
    p = Pic(); S, C, B = MINT, CREST, SHAFT; H = ['e4f7d2', 'a5d6ae', '66a58c', '41746e', '20404a']; I = ['ffffff', 'dfe4ec', 'a9b1c2', '6c738a', '3a3c52']; Y = ['fff0a8', 'e8bb4e', 'b98230', '7c5324', '472c1c']
    # far leg kicked up behind, and the shield bouncing on his back
    R = S[1:] + S[4:]; limb(p, [(94, 63), (100, 72), (106, 71)], 9, 7, 5, R)
    f = form(p, fill([(104.4, 72), (105, 66), (108.6, 64.6), (111, 68), (111.6, 76), (110.6, 82), (107, 83.6), (103.4, 82), (104.6, 77)]), R); p.put(stroke([(105.6, 80), (105.6, 83)]) | stroke([(108.4, 80), (108.4, 83)]), S[4], f)
    d = p.part(oval(89, 43, 15, 14), B[2], B[4]); p.put(side(d, 4, 4), B[3]); p.put(side(d, -2, -2), I[2]); p.put(side(d, 1, 1), I[3])
    for a in ([(81, 30), (83, 56)], [(90, 29), (92, 57)], [(98, 32), (99.6, 54)]): p.put(stroke(a), B[4], core(d, 2))
    p.put(brush([(79, 36), (85, 33)], 1, 1.6, 1), B[1], core(d, 2)); b = p.part(oval(90, 43, 4.4, 4.2), I[2], B[4]); p.put(side(b, 2, 2), I[3]); p.put(oval(88.8, 41.8, 1.4, 1.3), I[0], b)
    # far arm, holding on
    limb(p, [(62, 51), (52, 59), (42, 55)], 6, 5, 4.6, S[1:] + S[4:])
    # a body along for the ride
    t = p.part(brush([(68, 50), (80, 54), (92, 61)], 15, 18, 14), S[2], S[4]); p.put(side(t, 3, 5), S[3]); p.put(brush([(66, 45), (78, 48), (90, 53.6)], 2, 4, 2), S[1], t); p.put(stroke([(72, 61), (78, 63), (83, 63)]), S[3], t)
    q = p.part(fill([(86, 50, 1), (94, 52, 1), (102, 55), (108, 50, 1), (107, 56, 1), (112, 56, 1), (105, 63), (99, 64), (95, 70, 1), (85, 68, 1)]), C[2], C[4]); p.put(side(q, 2, 3), C[3]); p.put(brush([(88, 52), (97, 55), (105, 56)], 1, 2, 1), C[1], q); p.put(stroke([(94, 54), (92, 61), (92, 67)]), C[4], q)
    limb(p, [(92, 65), (86, 77), (75, 79)], 10, 7.6, 5.4, S)
    f = form(p, fill([(77, 76), (79.6, 81), (76, 86.4), (68, 87), (60, 84.6), (56.4, 79), (57, 74.6), (60.4, 74.4), (65, 78.4), (71, 77.6)]), S); p.put(stroke([(57, 78.6), (60.4, 77.4)]) | stroke([(58.6, 81.6), (62, 79.8)]), S[4], f)
    # the spear knows the way
    sh = p.part(brush([(22, 52), (62, 57), (108, 62)], 4, 4, 4), B[1], B[4]); p.put(side(sh, 0, 2), B[2]); p.put(side(sh, 0, -1), B[0])
    q = p.part(fill([(21, 54), (27, 59), (25, 64, 1), (30, 63, 1), (34, 68, 1), (35, 61), (29, 54)]), C[1], C[4]); p.put(side(q, 2, 1), C[2])
    h = p.part(fill([(2, 48.6, 1), (9, 43.4), (17, 43.6), (22.4, 48.6, 1), (21.6, 55.4, 1), (15, 57), (8, 54)]), I[1], I[4]); p.put(fill([(2, 48.6, 1), (22, 51.6, 1), (21.4, 56, 1), (14, 58), (7, 55)]), I[2], h); p.put(side(h, 1, 1), I[3]); p.put(stroke([(6, 47.4), (10, 45), (16, 45)]), I[0], h); p.put(stroke([(5, 49.4), (20, 51.8)]), I[3], h)
    w = p.part(fill([(21, 48, 1), (25.6, 48.6, 1), (25, 56, 1), (20.4, 55.4, 1)]), C[1], C[4]); p.put(side(w, 1, 2), C[3])
    # hands: one in front, one under the arm
    for x, y, k in ((37, 49.6, 1), (59, 53, 0)):
        if not k: limb(p, [(74, 51), (76, 65), (65, 61)], 8, 6.4, 5.4, S)
        a = p.part(fill([(x, y + 2), (x + 4, y), (x + 10, y + 1), (x + 11.6, y + 6), (x + 9, y + 11), (x + 3, y + 11), (x - .4, y + 8)]), S[1 + k], S[4]); p.put(side(a, 2, 2), S[2 + k])
        for u in (3, 6, 9): p.put(stroke([(x + u, y + 1.6), (x + u - .4, y + 8)]), S[4 if u < 9 else 3], a)
    # his face, what there is of it
    T, o, dot = head(-7, (59, 35)); e = p.part(fill(T([(13, 2), (22, -4), (36, -4), (47, -9, 1), (42, 1), (32, 8), (20, 11), (13, 10)])), S[1], S[4]); p.put(side(e, 0, 3), S[2]); p.put(fill(T([(18, 3), (27, -.6), (38, -2.6), (32, 3), (22, 7)])), 'c07a5a', e); p.put(brush(T([(18, 6.6), (27, 4), (37, -1.4)]), 1, 1.6, 0), S[3], e)
    f = p.part(fill(T([(-17, -4), (-18, 5), (-15, 13), (-8, 19), (2, 19.4), (11, 14), (16, 6), (16, -4)])), S[1], S[4]); p.put(side(f, 5, 4), S[2]); p.put(side(f, 2, 2), S[3])
    m = p.part(fill(T([(-14, 8), (-7, 7.4), (3, 4), (8, 1.4, 1), (7.6, 9), (2, 15), (-7, 16.4), (-13, 13)])), DRK, S[3]); p.put(fill(T([(-9, 14), (-4, 10.4), (3, 10), (3, 14.6), (-5, 17)])), 'c8505a', m); p.put({q for q in m if (q[0], q[1] - 3) not in m and q[0] % 5 != 1}, WHT); p.put({q for q in m if (q[0], q[1] + 2) not in m and q[0] in (50, 51, 59, 60)}, WHT)
    n = p.part(fill(T([(-10, -4), (-19, -2), (-28, 3), (-32, 8), (-28, 11), (-20, 9.6), (-12, 8), (-8, 2)])), S[1], S[4]); p.put(side(n, 1, 3), S[2]); p.put(brush(T([(-14, -.6), (-21, 1.4), (-28, 6)]), 1, 2.4, 1.4), S[0], n); p.put({dot(-25.4, 9.4), dot(-24.4, 9.4)}, S[4])
    p.put(brush(T([(9, 3), (11, 7)]), 1, 1.6, 0), S[3], f)
    p.put({(x, y) for x in range(37, 50) for y in range(46, 52)} - set(p.px), S[4])
    # the helmet: somebody larger's
    c = p.part(fill(T([(-10, -27), (-2, -33), (10, -33), (22, -29), (34, -20), (43, -16, 1), (35, -14), (41, -8, 1), (28, -11), (18, -16), (8, -21), (-4, -22)])), C[2], C[4]); p.put(side(c, 1, 3), C[3]); p.put(brush(T([(-6, -27), (6, -30.6), (22, -25)]), 1, 3, 1), C[1], c)
    for a in ([(2, -23), (6, -28), (5, -32)], [(12, -20), (17, -25), (17, -30)], [(22, -16), (27, -20), (29, -23)]): p.put(brush(T(a), 1, 1.4, 0), C[3], c)
    d = p.part(fill(T([(-22, -2, 1), (-22, -11), (-15, -21), (-2, -26), (11, -23), (20, -13), (22, -2, 1)])), H[2], H[4]); p.ball(d, o(-3, -4), (24, 24), H, (.95, .52, -.05, -.6)); p.tidy(d)
    k = p.part(brush(T([(-14, -21), (-1, -25.6), (13, -21)]), 3, 4, 3), H[1], H[4]); p.put(side(k, 0, 1), H[2])
    b = p.part(fill(T([(-26, -5, 1), (-10, -7), (8, -6.6), (25, -3, 1), (25, 2.6, 1), (8, -.6), (-10, -.4), (-26, 1.6, 1)])), Y[1], Y[4]); p.put(side(b, 0, 2), Y[2]); p.put(side(b, 5, 0), Y[2]); p.put(brush(T([(-22, -3.6), (-8, -5)]), 1, 1.2, .6), Y[0], b)
    for x in (-20, -9, 3, 14, 22): q = dot(x, -2.6 + abs(x) / 24); p.put({q}, Y[4], b)
    p.put(stroke(T([(8, -18), (11, -14), (10, -11)])), H[4], d); p.put(brush(T([(9, -18), (12, -13)]), .6, 1.4, .6), H[3], d)
    return p

def goblin_digger():
    p = Pic(); S, C, B = MINT, CREST, SHAFT; I = ['ffffff', 'e3e4ea', 'b9bccb', '8386a0', '4a4a62']; E = ['d9ae7c', 'b07f50', '855836', '5c3a28', '361f1e']; V = ['fffaf0', 'f3e4c0', 'd9be8c', 'a5835a', '5c3f30']; G = ['c6e05a', '7fb23c', '4c7f34', '2c5530']
    # the far rim of the hole
    m = p.part(fill([(20, 77), (28, 69), (38, 67), (48, 63), (62, 64), (76, 62), (88, 66), (99, 69), (106, 77), (92, 81), (34, 81)]), E[3], E[4]); p.put(side(m, -1, -2), E[2]); p.put(fill([(28, 75), (40, 69.6), (62, 68), (85, 69.6), (98, 75), (85, 83), (40, 83)]), '2a1526')
    # the spade, and what came up with it
    sh = p.part(brush([(97, 80), (98.4, 56), (99.4, 36)], 3.6, 3.6, 3.6), B[1], B[4]); p.put(side(sh, 1, 0), B[2]); p.put(side(sh, -1, 0), B[0])
    d = p.part(fill([(91.6, 34, 1), (94, 38, 1), (105, 38.6, 1), (108, 35, 1), (108.4, 21), (104, 14), (100, 11), (95, 14), (91, 21)]), I[2], I[4]); p.put(side(d, 4, 2), I[3]); p.put(side(d, -2, -1), I[1]); p.put(brush([(99.6, 37), (100, 27)], 3, 2, 1), I[3], d); p.put(brush([(94.4, 19), (94, 27)], .8, 1.4, .8), I[0], d)
    c = p.part(fill([(92, 21), (93, 13), (97, 12), (100, 9), (106, 11), (110, 16), (109, 23), (105, 21), (100.6, 25), (96, 22)]), E[2], E[4]); p.put(side(c, 2, 3), E[3]); p.put(side(c, -2, -2), E[1]); p.put({(101, 15), (102, 15), (96, 17)}, E[0], c); p.put({(105, 18), (98, 20)}, E[4], c)
    # out as far as the belt
    t = p.part(fill([(48, 54), (60, 50), (76, 52), (84, 58), (84, 70), (81, 80), (62, 82), (45, 80), (43, 68)]), S[2], S[4]); p.put(side(t, 7, 4), S[3])
    for v, k in ((fill([(50, 53, 1), (57, 52, 1), (60, 66), (60, 82, 1), (46, 81, 1), (47, 67)]), 1), (fill([(72, 52, 1), (79, 54, 1), (84, 65), (82, 80, 1), (70, 82, 1), (71, 65)]), 0)): v = p.part(v, B[2], S[4]); p.put(side(v, 3, 0), B[3]); p.put(side(v, -2 * k, 0), B[1])
    p.put(stroke([(62, 74), (65, 76), (69, 74)]), S[4], t); p.put({(65, 70)}, S[4], t)
    # the arm that digs
    limb(p, [(80, 57), (90, 67), (97, 60)], 8, 6.4, 5.4, S[1:] + S[4:])
    a = form(p, fill(mv([(88, 47), (93, 45), (98.6, 48), (99, 54), (95, 58.6), (89, 58), (86.6, 53)], 6, 5)), S)
    for y in (54, 57, 60): p.put(stroke([(98.6, y), (104, y + .4)]), S[4], a)
    # the near rim, grass and all
    m = p.part(fill([(6, 84), (9, 78), (18, 74), (28, 73.6), (36, 78), (50, 81), (66, 80.4), (82, 80), (94, 75), (102, 72.6), (108, 77), (111, 84), (98, 86.6), (56, 87), (20, 86.6)]), E[2], E[4]); p.put(side(m, 3, 4), E[3]); p.put(side(m, -1, -3), E[1]); p.put(side(m, 0, -1), E[0], {q for q in m if q[0] < 60})
    for x, y in ((31, 82), (44, 84), (70, 84), (88, 81), (102, 81)): q = p.part(oval(x, y, 2.6, 1.8), E[1], E[4]); p.put(side(q, 1, 1), E[2])
    for x, y in ((14, 78), (106, 76), (96, 76)): p.part(fill([(x - 4, y + 1, 1), (x - 4.6, y - 5, 1), (x - 1.6, y - 2, 1), (x, y - 8, 1), (x + 1.6, y - 2, 1), (x + 5, y - 5.6, 1), (x + 4, y + 1, 1)]), G[1], G[3]); p.put(stroke([(x, y - 5), (x, y)]), G[0]); p.put(stroke([(x + 3, y - 2), (x + 2, y)]), G[2])
    # a map, the right way up for bats
    T, o, dot = head(-8, (21, 50)); m = p.part(fill(T([(-18, -17, 1), (-9, -18), (0, -16.4), (9, -18), (19, -17, 1), (18, -5), (19.4, 6), (18.4, 17, 1), (9, 16), (0, 18), (-9, 16.4), (-18.6, 17.6, 1), (-17.4, 6), (-18.6, -5)])), V[1], V[4]); p.put(side(m, 2, 2), V[2]); p.put(side(m, -1, -1), V[0])
    for x in (-6, 7): p.put(stroke(T([(x, -16), (x + .4, 0), (x, 16)])), V[2], m)
    # a mountain, a house, a tree and an X, turned over with it
    X = {'k': V[4], 'w': V[0], 'g': I[3], 'd': I[4], 'r': C[1], 's': C[2], 'c': E[1], 'b': '7fb8d8', 't': G[1], 'u': G[2], 'v': G[3]}; over = lambda rows: [r[::-1] for r in rows[::-1]]
    p.rows(4, 38, over(['......k......', '.....kwk.....', '....kwwwk....', '....kwwwwk...', '...kgwgwdwk..', '..kgggggdddk.', '..kggggddddk.', '.kgggggdddddk', 'kkkkkkkkkkkkk']), X)
    p.rows(5, 51, over(['..kkk..k.....', '..kck.krk....', '..kckkrrsk...', '..kckrrrssk..', '..kkrrrrrssk.', '.krrrrrrrsssk', 'kkkkkkkkkkkkk', '.kwwwwwwwwwk.', '.kwkkkwbbbwk.', '.kwkckwbbbwk.', '.kwkckwwwwwk.', '.kkkkkkkkkkk.']), X)
    p.rows(21, 37, over(['...vvvv...', '.vvttttvv.', 'vtttttttuv', 'vttttttuuv', '.vttttuuv.', '..vvuuvv..', '....kk....', '....kk....', '...kkkk...']), X)
    p.rows(25, 54, ['r...r', '.r.r.', '..r..', '.r.r.', 'r...r'], X)
    for x, y in [(17, 48), (20, 49), (23, 51)]: p.put({(x, y), (x + 1, y)}, C[1], m)
    # his thumb on it
    limb(p, [(51, 60), (49, 71), (42, 67)], 8, 6.4, 5.4, S)
    a = form(p, fill(mv([(33, 50), (39, 49), (43, 53), (43, 60), (38, 63), (33, 61)], 4, 6)), S); q = p.part(brush(mv([(38, 53), (33, 50.6), (29.6, 50.6)], 4, 6), 4, 3.8, 3), S[1], S[4]); p.put(side(q, 0, 1), S[2])
    for y in (62, 65): p.put(stroke([(37, y), (42, y + .6)]), S[4], a)
    # the head: it is thinking, give it time
    T, o, dot = head(-6, (64, 40))
    for g, pts in ((1, [(14, -2), (24, -5), (33, -12, 1), (31, -2), (24, 5), (14, 6)]), (-1, [(-14, -2), (-22, -5), (-31, -12, 1), (-29, -2), (-23, 4), (-14, 6)])):
        e = p.part(fill(T(pts)), S[1 if g < 0 else 2], S[4]); p.put(side(e, 1, 3), S[2 if g < 0 else 3]); p.put(fill(T([(g * 17, 0), (g * 24, -1.6), (g * 29, -8), (g * 25, 1), (g * 17, 3.6)])), 'c07a5a' if g < 0 else B[3], e)
    f = p.part(fill(T([(-16, -6), (-16.4, 3), (-13, 10), (-9, 16), (0, 18.6), (9, 16), (13, 10), (16.4, 3), (16, -6)])), S[1], S[4]); p.ball(f, o(-1, 0), (18, 20), S, (.96, .5, -.12, -.72)); p.tidy(f)
    n = p.part(fill(T([(-3, -4), (-6, 3), (-8, 7), (-4, 10), (2, 9.6), (4, 6), (2, 0), (2, -4)])), S[1], S[3]); p.put(side(n, 2, 2), S[2]); p.put(brush(T([(-2.6, -1), (-4, 3), (-5, 6)]), 1, 2, 1), S[0], n); p.put({dot(-4, 9), dot(0, 9)}, S[4])
    X = {'k': DRK, 'w': 'fbf6d0', 'h': 'ffffff', 'd': S[3]}
    p.rows(49, 38, ['..kkkkkkk.', '.kwwwwwwwk', 'kwwwwwwww.', 'kkkwwwwww.', 'khkwwwww..', '.kkwwww...', '..ddddd...'], X); p.rows(66, 36, ['.kkkkkkk..', 'kwwwwwwwk.', '.wwwwwwwwk', '.kkkwwwww.', '.khkwwwww.', '..kkwwww..', '...dddd...'], X)
    p.put(stroke(T([(-8, 13.6), (-3, 12.6), (3, 13.6), (8, 11.4)])), DRK, f); p.put({dot(6, 11), dot(6, 10), dot(7, 11)}, WHT); p.put({dot(-6, 12), dot(-6, 11), dot(-5, 12)}, WHT); p.put(stroke(T([(-3, 16), (3, 16)])), S[3], f)
    # helmet, crest and a candle in its own wax
    c = p.part(fill(T([(2, -20), (6, -28), (13, -31), (21, -28), (27, -20, 1), (21, -20), (23, -14, 1), (17, -15), (12, -14)])), C[2], C[4]); p.put(side(c, 1, 3), C[3]); p.put(brush(T([(7, -24), (12, -27.6), (19, -25.6)]), 1, 2.8, 1), C[1], c)
    for a in ([(9, -18), (11, -24), (11, -29)], [(15, -17), (17, -21), (18, -26)]): p.put(brush(T(a), 1, 1.4, 0), C[3], c)
    d = p.part(fill(T([(-19, -5, 1), (-19, -12), (-12, -20), (0, -23.6), (12, -20), (19, -12), (19, -5, 1)])), I[2], I[4]); p.ball(d, o(-2, -5), (21, 20), I, (.95, .5, -.1, -.65)); p.tidy(d)
    b = p.part(fill(T([(-22, -8, 1), (-8, -10), (8, -10), (22, -8, 1), (22, -1.6, 1), (8, -4), (-8, -4), (-22, -1.6, 1)])), I[1], I[4]); p.put(side(b, 0, 2), I[2]); p.put(side(b, 7, 0), I[3])
    for x in (-18, -9, 0, 9, 18): p.put({dot(x, -6.6 + abs(x) / 14)}, I[4], b)
    w = p.part(fill([(50, 20), (58, 17), (66, 18), (66.6, 24), (64, 23), (63, 27), (60, 23), (57, 26), (55, 23), (51.6, 25)]), V[1], I[4]); p.put(side(w, 1, 1), V[2]); p.put(side(w, -1, -1), V[0])
    k = p.part(fill([(55, 11.4, 1), (62, 11, 1), (62.6, 19, 1), (54.8, 19.4, 1)]), V[1], V[3]); p.put(side(k, 2, 0), V[2]); p.put({(55, y) for y in range(11, 19)}, V[0], k)
    fl = p.part(fill([(58.6, 12), (55.4, 10), (55, 6.4), (57, 4), (57.6, .8, 1), (61, 4), (62.4, 7.4), (61, 11)]), 'ffc23c', C[3]); p.put(side(fl, 1, 0), 'f58a2a'); p.put(oval(58.6, 8.4, 1.8, 2.6), 'fff6c0', fl)
    return p

def wolf():
    p = Pic(); F = ['cfcdd6', '9a98a6', '6b6978', '474655', '282734']; K = ['7a7888', '565464', '3d3b4a', '2a2936', '17161f']; R = ['e09a5e', 'b8643a', '8a432c', '5c2b25']; J = ['b4cdf2', '7ba3dd', '4f79bd', '35528c', '1f2d58']
    def spikes(pts, w, h, lean):
        """The rough edge of a coat along a line: tufts w wide and h long, leaning."""
        path = curve(pts, False, 24); out, last = [], None
        for x, y in path:
            if last is None or math.hypot(x - last[0], y - last[1]) >= w:
                if last: dx, dy = x - last[0], y - last[1]; n = math.hypot(dx, dy); k = h * (.7 + .5 * (len(out) % 3) / 2); out += [(*last, 1), (last[0] + dx * lean + dy / n * k, last[1] + dy * lean - dx / n * k, 1)]
                last = (x, y)
        return out + [(*last, 1)]
    # the tail says it is a game
    t = p.part(fill([(88, 36, 1), (97, 27), (99, 19), (94, 14, 1), (97.6, 13.6, 1), (91, 9, 1), (96, 9, 1), (91, 3.6, 1), (99, 5), (103, 2.6, 1), (105, 6.6), (110, 9, 1), (109, 14, 1), (113, 18, 1), (110, 21, 1), (112.6, 28, 1), (108, 28.6, 1), (108, 36, 1), (103, 35, 1), (99, 42, 1)]), F[2], F[4]); p.put(side(t, 3, 2), F[3]); p.put(brush([(99, 32), (103, 21), (99, 9)], 1, 3, 1), F[1], t); p.put(fill([(90, 8.6, 1), (96, 9, 1), (90, 3, 1), (99, 5), (103, 2, 1), (106, 8, 1), (102, 7.6, 1), (101, 13, 1), (98, 10, 1), (96, 13, 1)]), F[0], t)
    # the far legs
    limb(p, [(76, 48), (68, 62), (78, 72), (73, 82)], 12, 7, 6, K, 0)
    a = form(p, fill([(64, 84), (68, 79), (76, 78.6), (80, 81), (79, 86, 1), (64, 86.4, 1)]), K)
    # up at the back, down at the front
    b = p.part(fill(spikes([(44, 56), (52, 47), (63, 39), (73, 29), (84, 24)], 5.4, 3.4, .1) + [(94, 26), (101, 35), (102, 46), (96, 56), (86, 60), (76, 63, 1), (73, 69, 1), (70, 67, 1), (66, 74, 1), (62.6, 72.6, 1), (57, 80, 1), (54, 77, 1), (44, 82), (36, 76), (35, 66)]), F[2], F[4])
    p.put(fill([(36, 74), (50, 74), (64, 64), (76, 56), (90, 57), (102, 44), (103, 50), (92, 62), (78, 65), (72, 72), (58, 82), (38, 82)]), F[3], b)
    p.put(brush([(50, 53), (63, 43), (75, 32), (87, 28)], 2, 5, 2), F[1], b); p.put(brush([(71, 35), (78, 30), (86, 27)], 0, 2, 0), F[0], b)
    for w in ([(59, 52), (65, 50), (69, 44)], [(70, 46), (76, 43), (78, 38)], [(56, 60), (63, 58), (68, 52)], [(82, 40), (88, 39), (92, 35)], [(66, 59), (73, 56), (77, 50)], [(50, 69), (57, 68), (62, 62)], [(63, 43), (69, 41), (72, 36)], [(44, 74), (50, 74), (54, 70)]): p.put(brush(w, 0, 1.9, 0), F[4 if w[0][1] > 65 else 3], b); p.put(brush(mv(w, -1.4, -1.8), 0, 1.5, 0), F[1 if w[0][1] < 65 else 2], b)
    # near hind leg: a thigh like a ham, a stocking
    g = p.part(fill([(82, 36), (92, 34), (100, 41), (102, 48, 1), (100, 50, 1), (101, 57, 1), (97, 57, 1), (96, 64, 1), (92.6, 62), (92, 66), (99, 72), (96, 80), (90, 82), (86, 80), (88, 73), (83, 67, 1), (83.6, 63, 1), (78, 61, 1), (79.6, 56, 1), (75.6, 52, 1), (78, 46)]), F[2], F[4]); p.put(side(g, 4, 2), F[3]); p.put(brush([(84, 40), (82, 50), (86, 60)], 2, 5, 2), F[1], g); p.put(brush([(84, 40), (82.6, 48)], 0, 1.8, 0), F[0], g)
    for w in ([(88, 60), (93, 56), (95, 49)], [(86, 52), (90, 48), (92, 42)], [(83, 60), (86, 58), (88, 54)]): p.put(brush(w, 0, 1.9, 0), F[3], g); p.put(brush(mv(w, -1.6, -1.2), 0, 1.4, 0), F[1], g)
    p.put({q for q in g if q[1] > 66 + (q[0] * 7) % 4}, K[1], g); p.put({q for q in side(g, 3, 1) if q[1] > 66}, K[2], g)
    a = form(p, fill([(77, 85), (80, 80), (88, 78.6), (96, 79), (98, 83), (96, 87, 1), (78, 87.4, 1)]), K); p.put(stroke([(82, 82), (81.6, 86)]) | stroke([(87, 82), (87, 86)]), K[4], a)
    # forelegs flat on the ground
    limb(p, [(50, 66), (40, 78), (30, 81)], 13, 9, 8, K, 0)
    # the head
    T, o, dot = head(-6, (35, 44), 1.04)
    for pts, inn, c in (([(-11, -8, 1), (-15, -26, 1), (-1, -14, 1)], [(-10, -11, 1), (-13, -21, 1), (-5, -14, 1)], 1), ([(3, -13, 1), (14, -30, 1), (19, -7, 1)], [(7, -13, 1), (13.4, -24, 1), (15.6, -9, 1)], 2)):
        e = p.part(fill(T(pts)), F[c], F[4]); p.put(side(e, 2, 0), F[3]); i = fill(T(inn)); p.put(i, R[1], e); p.put(side(i, 2, 1), R[2], e)
    h = p.part(fill(T([(-8, -13), (-3, -14, 1), (-3, -17.6, 1), (1, -14.6, 1), (3, -18.6, 1), (5, -14, 1), (9, -16, 1), (9, -12), (16, -7), (21, -1), (30, 0, 1), (23, 5, 1), (31, 10, 1), (22, 11, 1), (28, 19, 1), (18, 16, 1), (19, 25, 1), (12, 18, 1), (8, 25, 1), (4, 18), (-6, 18), (-14, 11), (-15, -1)])), F[2], F[4])
    p.put(fill(T([(10, -11), (22, -2), (30, 0, 1), (23, 5, 1), (31, 10, 1), (22, 11, 1), (28, 19, 1), (18, 16, 1), (19, 25, 1), (12, 18, 1), (8, 25, 1), (8, 16), (16, 6)])), F[3], h); p.put(brush(T([(-9, -9), (-3, -11.6), (4, -11)]), 1, 3, 1), F[1], h)
    p.put(fill(T([(4, 5), (13, 3, 1), (13, 6, 1), (20, 6, 1), (17, 9, 1), (22, 14, 1), (15, 13, 1), (16, 20, 1), (10, 16, 1), (7, 19, 1), (2, 16)])), F[1], h); p.put(brush(T([(7, 7), (12, 7), (14, 10)]), 1, 2.4, 1), F[0], h)
    # the evidence
    c = p.part(fill(T([(-25, 11, 1), (-9, 13, 1), (-6, 20), (-7, 28, 1), (-10.4, 25, 1), (-13, 30.6, 1), (-17.6, 26.6, 1), (-23, 31, 1), (-26, 28, 1), (-31, 31, 1), (-31.4, 23), (-28.6, 16)])), J[2], J[4]); p.put(side(c, 4, 1), J[3]); p.put(side(c, -2, -1), J[1])
    q = p.part(fill(T([(-26, 15.6, 1), (-12.6, 16.6, 1), (-13, 22.6, 1), (-19, 25.6, 1), (-25.6, 22, 1)])), J[1], J[4]); p.put(side(q, 2, 1), J[2]); p.put(fill(T([(-26, 15.6, 1), (-12.6, 16.6, 1), (-12.8, 19, 1), (-26, 18, 1)])), J[0], q); p.put({dot(-19.4, 19.4), dot(-18.4, 19.4), dot(-19.4, 20.4), dot(-18.4, 20.4)}, 'f2b83e', q); p.put({k for k in stroke(T([(-28, 16), (-28.6, 22), (-28, 27)])) | stroke(T([(-10, 16), (-9, 21), (-9.4, 25)])) if k[1] % 3}, 'f2b83e', c)
    # the muzzle, the teeth, the nose for post
    m = p.part(fill(T([(-3, -1), (-13, 1), (-24, 4.6), (-28, 8), (-27, 12.6), (-20, 15), (-10, 16.4), (-1, 15), (4, 9), (3, 2)])), F[1], F[3]); p.put(brush(T([(-4, 2), (-13, 3.6), (-22, 6.4)]), 1, 2.6, 1.4), F[0], m); p.put(side(m, 1, 3), F[2])
    for x, y in ((-17, 8.6), (-13, 9.6), (-15, 11), (-10, 8)): p.put({dot(x, y)}, F[2], m)
    p.put(stroke(T([(-26, 12), (-19, 12.4), (-9, 13.6), (-1, 12), (3.4, 6.6)])), DRK, m)
    for x in (-21, -11): p.put(fill(T([(x - 1.8, 12, 1), (x + 2, 12.4, 1), (x + .2, 17.4, 1)])), 'fbf4e4')
    n = p.part(oval(*o(-26, 5.6), 4, 3.2), K[3], F[4]); p.put({dot(-28, 4), dot(-27, 4), dot(-27, 3)}, F[1], n)
    # eyes that would like you to run
    X = {'k': DRK, 'y': 'ffd83c', 'o': 'd98a1e', 'h': 'ffffff', 'l': F[0]}
    p.rows(36, 40, ['.lll......', 'kk..lll...', '.kkkk..l..', '.yykkkkk..', '.yyhkyykk.', '..ookoyy..', '...ooo....'], X); p.rows(22, 42, ['....ll.', '..ll.kk', '..kkkk.', '.kyhky.', '..yko..', '..oo...'], X)
    # and both paws, so nobody can say he moved
    for x, y in ((10, 78), (22, 80)):
        a = form(p, fill([(x - 1, y + 5), (x + 2, y), (x + 9, y - 1.4), (x + 16, y + .6), (x + 18, y + 4), (x + 17, y + 7, 1), (x, y + 7.4, 1)]), K)
        for d in (4.4, 9): p.put(stroke([(x + d, y + 2), (x + d - .4, y + 6)]), K[4], a)
        for d in (0, 4.6, 9): p.put({(int(x + d), y + 6), (int(x + d) - 1, y + 6)}, F[0], a)
    return p

def orc():
    p = Pic(); S = ['cbe566', '8cc432', '5a982c', '33692e', '16402a']; H = ['e6e1da', 'b0aaa3', '807c78', '535156', '27262e']; A = ['93908e', '66646a', '48474f', '302f38', '17161e']; B = ramp('6e4a28'); M = ['f29a90', 'd45a62', '96303f', '3c0f1e']; R = ['fffaf0', 'eadfc6', 'bda98c']
    # legs like gateposts
    for x, k in ((37, 1), (64, 0)):
        l = p.part(fill([(x - 8, 70, 1), (x + 8, 70, 1), (x + 8, 82, 1), (x - 8, 82, 1)]), A[2 + (not k)], A[4]); p.put(side(l, 3, 0), A[3])
        b = form(p, fill([(x - 9 - 4 * k, 87, 1), (x - 11 - 2 * k, 82), (x - 7, 78, 1), (x + 8, 78, 1), (x + 11 + 2 * (not k), 82), (x + 10 + 4 * (not k), 87, 1)]), B); p.put(brush([(x - 8, 80), (x + 8, 80)], 1.6, 1.6, 1.6), H[2], b)
    # a chest full of roar
    b = p.part(fill([(26, 58), (38, 54), (62, 54), (75, 58), (78, 68), (72, 80), (50, 83), (29, 80), (23, 68)]), A[2], A[4]); p.put(side(b, 6, 3), A[3]); p.put(brush([(30, 62), (29, 70), (33, 76)], 2, 5, 2), A[1], b)
    q = p.part(brush([(27, 76), (50, 79.6), (74, 76)], 4, 4.6, 4), B[2], A[4]); p.put(side(q, 0, 2), B[3]); q = p.part(fill([(45, 75.6, 1), (55.4, 75.6, 1), (55.4, 83, 1), (45, 83, 1)]), H[1], A[4]); p.put(core(q, 2), B[3]); p.put(side(q, 1, 1), H[2])
    # arms up, both of them
    for k, pts, f in ((1, [(24, 62), (8, 69), (10, 55)], (10, 45)), (0, [(77, 62), (97, 67), (96, 50)], (97, 40))):
        limb(p, pts, 13, 12, 10, S if k else S[1:] + S[4:], .24 * k)
        y = f[1] + 12; w = p.part(brush([(pts[2][0] - 6, y), (pts[2][0], y + 1.4), (pts[2][0] + 6, y)], 5, 5, 5), B[2], S[4]); p.put(side(w, 1, 2), B[3]); p.put({(pts[2][0] + d, y) for d in (-4, 0, 4)}, H[1], w)
        x, y = f; h = form(p, fill([(x - 8, y + 5), (x - 9, y - 3), (x - 5, y - 8), (x + 4, y - 8), (x + 9, y - 3), (x + 8, y + 5), (x, y + 8)]), S)
        for d in (-4, 0, 4): p.put(stroke([(x + d, y - 8), (x + d, y - 2)]), S[4], h)
        q = p.part(brush([(x - 6 * (2 * k - 1), y + 3), (x + 4 * (2 * k - 1), y + 1)], 4, 4.4, 4), S[1 if k else 2], S[4]); p.put(side(q, 0, 1), S[2 if k else 3])
    for x, k in ((25, 1), (76, 0)):
        s = p.part(oval(x, 61, 12, 10), H[2], A[4]); p.ball(s, (x - 1, 62), (13, 12), H, (.95, .5, -.1, -.7)); p.tidy(s); q = p.part(brush([(x - 10, 66), (x, 70), (x + 10, 66)], 2.4, 3, 2.4), H[1 + (not k)], H[4]); p.put(side(q, 0, 1), H[3])
        q = p.part(fill([(x - 3, 53.6, 1), (x + (-4 if k else 4), 45, 1), (x + 3, 53.6, 1), (x, 56)]), R[1], H[4]); p.put(side(q, 1, 0), R[2])
    # the head is mostly mouth
    body, p = p, Pic(); p.part(fill([(39, 36, 1), (35.6, 27.4, 1), (41.6, 30, 1), (42.6, 24.8, 1), (47, 29.4, 1), (50.6, 23.8, 1), (53.6, 29.4, 1), (58.2, 24.4, 1), (59, 30, 1), (65, 27, 1), (62, 36, 1)]), K1[2], K1[4])
    for a in ([(38, 29), (40, 32)], [(43.6, 27), (45, 31)], [(50.4, 26), (50.4, 30)], [(57.4, 27), (56.4, 31)]): p.put(stroke(a), K1[1])
    for g, pts in ((-1, [(-16, -8), (-22, -13), (-29.4, -17, 1), (-26.6, -6), (-20, 0)]), (1, [(16, -8), (24, -13), (33, -16, 1), (28, -6), (20, 0)])):
        e = p.part(fill(mv(pts, 50, 47)), S[1 if g < 0 else 2], S[4]); p.put(side(e, 0, 3), S[3]); p.put(fill(mv([(g * 19, -7), (g * 23, -10.4), (g * 27.4, -13.4), (g * 24.4, -5)], 50, 47)), 'b0603f', e)
    f = p.part(fill([(33, 38), (38, 31.6), (50, 29), (62, 31.6), (67, 38), (71, 48), (74, 58), (69, 68), (58, 74), (42, 74), (31, 68), (26, 58), (29, 48)]), S[1], S[4]); p.ball(f, (48, 48), (27, 29), S, (.97, .5, -.15, -.75)); p.tidy(f)
    m = p.part(fill([(33, 49), (40, 45.6), (50, 47), (60, 45.6), (67, 49), (68, 58), (63, 68), (50, 71), (37, 68), (32, 58)]), M[3], S[4]); p.put(side(m, 0, -1), S[3])
    t = p.part(fill([(37, 66), (40, 58.6), (47, 57), (50, 59), (54, 57), (61, 59), (63, 66), (56, 71), (43, 71)]) & m, M[1], M[2]); p.put(side(t, -2, -2), M[0]); p.put(stroke([(50, 60), (50.6, 68)]), M[2], t)
    u = p.part(fill([(47.6, 47), (52.6, 47), (52, 51), (50, 54.4), (48.2, 51)]) & m, M[1], M[2])
    for x, h in ((36, 4), (41, 5), (56, 5), (61, 4)): q = p.part({(x + i, y) for i in range(4) for y in range(46, 46 + h)} & m, R[0], M[2]); p.put({(x + 3, y) for y in range(46, 46 + h)}, R[1], q)
    for g in (-1, 1):
        q = p.part(fill([(50 + g * 11.4, 69, 1), (50 + g * 18.6, 65.6, 1), (50 + g * 18.8, 58), (50 + g * 21, 50, 1), (50 + g * 15, 55), (50 + g * 12.4, 61)]), R[0], S[4]); p.put(side(q, 2, 1), R[2]); p.put(side(q, 1, 0), R[1])
    # a snout blown flat, eyes shut against the noise
    n = p.part(fill([(43, 44), (44, 38.6), (50, 37), (56, 38.6), (57.4, 44), (50, 46)]), S[1], S[3]); p.put(side(n, 2, 2), S[2]); p.put(brush([(46, 40), (50, 39)], 1, 1.8, 1), S[0], n)
    for x in (45, 53): p.put({(x, 42), (x + 1, 42), (x, 43), (x + 1, 43), (x + 2, 43)}, S[4], n)
    X = {'k': DRK, 'd': S[4], 's': S[3]}
    p.rows(33, 33, ['dd........', '.dddd.....', '..ddddd...', 'k...ddddd.', '.kkk..dddd', '...kkk.ddd', '.....kkk..', '...kkk....', '.kkk..ss..', '....ss....'], X); p.rows(57, 33, ['........dd', '.....dddd.', '...ddddd..', '.ddddd...k', 'dddd..kkk.', 'ddd.kkk...', '..kkk.....', '....kkk...', '..ss..kkk.', '....ss....'], X)
    m = {(x, y + 3) for x, y in p.px}; body.put(near(m), S[4], set(body.px)); body.px.update({(x, y + 3): c for (x, y), c in p.px.items()}); p = body
    # and there goes the helmet
    T, o, dot = head(-15, (50, 13.8), .85)
    for a in ([(-18, 7), (-23, 11), (-28, 6), (-35, 6)], [(18, 7), (24, 13), (30, 12), (35, 18)]): q = p.part(brush(T(a), 2.4, 2.4, 2.4), B[1], B[4])
    p.part(fill(T([(-20, 6), (-10, 10.6), (0, 12), (10, 10.6), (20, 6), (10, 3), (-10, 3)])), A[4], A[4]); p.put(brush(T([(-14, 8.6), (0, 10.8), (14, 8.6)]), .8, 1.4, .8), B[2])
    d = p.part(fill(T([(-21, 6, 1), (-20, -2), (-13, -9.4), (0, -12), (13, -9.4), (20, -2), (21, 6, 1), (10, 8), (0, 8.8), (-10, 8)])), H[2], H[4]); p.ball(d, o(-2, 4), (23, 18), A, (.93, .5, -.1, -.7)); p.tidy(d)
    c = p.part(brush(T([(0, -12), (0, -4), (0, 3)]), 6, 6.4, 6.4), H[1], H[4]); p.put(side(c, 2, 0), H[2]); p.put(brush(T([(-1.4, -9), (-1.4, 0)]), 1, 1.2, 1), H[0], c)
    b = p.part(fill(T([(-23, 2, 1), (-10, 4.4), (0, 5), (10, 4.4), (23, 2, 1), (23, 7, 1), (10, 9.4), (0, 10), (-10, 9.4), (-23, 7, 1)])), H[1], H[4]); p.put(side(b, 0, 2), H[2]); p.put(side(b, 8, 0), H[2]); p.put(brush(T([(-20, 4), (-8, 6)]), 1, 1.4, .6), H[0], b)
    for x in (-18, -9, 0, 9, 18): p.put({dot(x, 7.6 - abs(x) / 9)}, H[4], b)
    return p

def troll():
    p = Pic(); S = ['f8ecae', 'e6c676', 'c4934c', '91603a', '4f2f2b']; D = S[1:2] + S[1:]; C = ['f39a80', 'd6504a', 'a93036', '71202e', '3e0f20']; I = ['ffffff', 'd9dde8', '8e93a8', '4d5068']; W = ['fff3b4', 'e8c860', 'b08a34']; H = ['a8784e', '7c5238', '5a3a2e', '3e2626', '26161c']; TH = 'e8382e'
    # sat down in the leaves, legs out like a child
    limb(p, [(38, 74), (20, 80)], 20, 17, 14, S, .16); limb(p, [(68, 74), (88, 80)], 20, 17, 14, S[1:] + S[4:], .16)
    # the belly, and what he wears under it
    b = p.part(fill([(32, 46), (44, 40), (62, 40), (76, 46), (84, 57), (86, 70), (79, 80), (64, 84), (42, 84), (29, 79), (23, 68), (25, 55)]), S[2], S[4]); p.ball(b, (52, 60), (35, 29), S, (.98, .56, -.08, -.72)); p.tidy(b)
    q = p.part(fill([(27, 75, 1), (40, 80), (54, 81.4), (68, 80), (81, 74, 1), (83, 80, 1), (74, 87, 1), (68, 84, 1), (61, 87.4, 1), (55, 85, 1), (48, 87.4, 1), (41, 84.4, 1), (34, 86.6, 1), (25, 81, 1)]), C[2], S[4]); p.put(side(q, 2, 3), C[3]); p.put(brush([(30, 78.6), (42, 82.4), (54, 83.4)], 1, 1.8, 1), C[1], q)
    # feet you smell before you see
    for g, x, R in ((-1, 15, S), (1, 95, D)):
        T, o, dot = head(g * 12, (x, 74)); f = form(p, fill(T([(-9, 10), (-10, 0), (-8, -8), (0, -11), (8, -8), (10, 0), (9, 10), (0, 13)])), R, 2, 4)
        p.put(fill(T([(-6, 3), (0, 0), (6, 3), (5.4, 9), (0, 11), (-5.4, 9)])), R[1], f); p.put(brush(T([(-6, -5), (0, -7), (6, -5)]), 3, 4, 3), R[1], f); p.put(stroke(T([(-4, 7), (0, 8.4), (4, 7)])), S[3], f); p.put(stroke(T([(-5, -1.4), (0, -2.6), (5, -1.4)])), S[3], f)
        for d, y, w in ((g * 8.6, -9, 3), (g * 4, -12.4, 3.5), (g * -1.8, -13.6, 4), (g * -8, -12, 5)):
            c = o(d, y); q = p.part(oval(*c, w, w), R[1], S[4]); p.put(side(q, 2, 2), R[2]); p.put(brush([(c[0] - 1.6, c[1] - w + 1), (c[0] + 1.6, c[1] - w + 1)], 1.6, 2, 1.6), W[1], q); p.put(brush([(c[0] - 1.6, c[1] - w + 2.4), (c[0] + 1.6, c[1] - w + 2.4)], .8, .9, .8), S[3], q)
    # today's tear: straw where it is open, thread where it isn't
    p.part(fill([(63, 65), (69, 61.6), (77, 59), (83, 59, 1), (80, 64), (73, 68), (67, 68.4)]), C[4], S[4])
    for a, c in (([(70, 66), (66, 73.6)], 2), ([(78, 62), (85, 66)], 2), ([(74, 65), (72.6, 75)], 1), ([(76, 64), (80, 72)], 1), ([(72, 64), (77, 56.6)], 1), ([(75, 63), (82, 55.6)], 0), ([(72, 65), (69, 71)], 0), ([(75, 65), (76, 73)], 0)): q = brush(a, 1.5, 1.4, 1); p.put(near(q), S[4], b); p.put(q, W[c])
    p.put(brush([(40, 59), (48, 63.6), (56, 66), (64, 66)], 1.4, 1.5, 1.4), S[4], b)
    for x, y, t in ((46.4, 62.4, 1.6), (52, 64.6, 1.2), (57.6, 66, .6), (62.8, 65.6, -.6)): p.put(brush([(x + t, y - 3.6), (x - t, y + 3.6)], 1.7, 1.7, 1.7), TH, b)
    # one hand holds him shut
    limb(p, [(35, 50), (21, 58), (31, 67)], 14, 12, 9, S)
    h = form(p, fill([(27, 62), (33, 58), (39, 58), (43, 62), (42, 69), (36, 73), (29, 72)]), S)
    for y in (63, 67): p.put(stroke([(36, y), (42.4, y + .6)]), S[4], h)
    q = p.part(brush([(34, 61), (38, 56.6), (43, 56.6)], 5, 4.6, 4), S[1], S[4]); p.put(side(q, 1, 1), S[2])
    # the other pulls the stitch tight
    limb(p, [(76, 50), (95, 53), (95, 36)], 14, 12, 9, D)
    th = brush([(63, 64), (77, 49), (91, 31)], 1.7, 1.7, 1.7); p.put(near(th), S[4], set(p.px)); p.put(th, TH)
    # the head, bent over it: more nose than anything
    T, o, dot = head(7, (50, 31)); hb = p.part(fill(T([(-14, -16), (0, -20), (14, -16), (22, -4), (23, 8, 1), (18, 4, 1), (20, 15, 1), (14, 8), (-14, 8), (-19, 16, 1), (-18, 5, 1), (-24, 10, 1), (-22, -4)])), H[2], H[4])
    for g, pts in ((-1, [(-16, -3), (-26, -5), (-37, -1, 1), (-31, 5), (-25, 9), (-16, 7)]), (1, [(16, -3), (25, -6), (36, -4, 1), (30, 4), (24, 8), (16, 7)])):
        e = p.part(fill(T(pts)), S[1 if g < 0 else 2], S[4]); p.put(side(e, 0, 3), S[3]); p.put(fill(T([(g * 19, 0), (g * 26, -2), (g * 32, -1), (g * 26, 5), (g * 19, 4)])), 'b8674a', e)
    for x, y in ((-31, 3), (-27.6, 6), (-23.6, 8)): p.put(stroke(T([(x - 1, y - 2.6), (x + 1, y + 1.6)])), TH)
    f = p.part(fill(T([(-15, -9), (-8, -14), (0, -15), (8, -14), (15, -9), (17, 2), (17, 11), (11, 18), (0, 20.6), (-11, 18), (-17, 11), (-17, 2)])), S[1], S[4]); p.ball(f, o(-2, 0), (21, 23), S, (.965, .5, -.1, -.7)); p.tidy(f)
    for g, a in ((-1, [(-9, -14), (-17, -16), (-22, -21), (-21, -27)]), (1, [(9, -14), (18, -16), (22, -20), (21, -26)])):
        h = p.part(brush(T(a), 8, 6.6, 1.4), C[1 if g < 0 else 2], S[4]); p.put(side(h, 2, 1), C[3]); p.put(brush(T(mv(a, -1, -.8)), 0, 1.8, 0), C[0 if g < 0 else 1], h)
        for q in (a[1], ((a[1][0] + a[2][0]) / 2, (a[1][1] + a[2][1]) / 2)): p.put(stroke(T([(q[0] - g * -3, q[1] - 3), (q[0] + g * -1, q[1] + 3)])), C[3], h)
    # brow, eyes on the work
    X = {'k': DRK, 'w': 'fff8e0', 'h': 'ffffff', 'i': '7a4a1e', 'd': S[3]}
    p.rows(35, 26, ['..kkkkk..', '.kwwwwwkk', 'kwwwwwwwk', 'wwwwwwwww', '.wwwkhkw.', '.wwwkkkw.', '..wwkkw..', '...ddd...'], X); p.rows(56, 31, ['.kkkkkkk', 'kwwkhiwk', '..wkkw..', 'd.....d.', '.dddddd.'], X)
    # a mop, combed with a branch
    q = p.part(fill(T([(-19, 6, 1), (-20, -6), (-14, -16), (0, -21), (13, -17), (20, -7), (20, 5, 1), (16.4, -1, 1), (15, 4, 1), (12, -6, 1), (7, -3, 1), (5, -9, 1), (-1, -4, 1), (-2, -9.4, 1), (-8, -5, 1), (-10, -9, 1), (-14.4, 1, 1), (-15.4, -3, 1)])) - set().union(*[brush(T(a), 8, 6.6, 1.4) for a in ([(-9, -14), (-17, -16), (-22, -21), (-21, -27)], [(9, -14), (18, -16), (22, -20), (21, -26)])]), H[1], H[4]); p.put(side(q, 3, 2), H[2]); p.put(brush(T([(-15, -8), (-8, -14), (0, -17)]), 1, 2.4, 1), H[0], q)
    for a in ([(-3, -8), (-5, -13), (-2, -19)], [(5, -8), (4, -13), (3, -19)], [(12, -5), (12, -10), (9, -14)], [(-11, -8), (-11, -11), (-8, -15)]): p.put(brush(T(a), 1, 1.4, 0), H[3], q)
    n = p.part(fill(T([(-3, -3), (-6, 3), (-9.4, 9), (-7, 14.4), (-1, 16), (6, 14.6), (8.6, 10), (5, 4), (3.4, -3)])), S[1], S[3]); p.put(side(n, 3, 3), S[2]); p.put(brush(T([(-2.6, 0), (-4, 4), (-6, 8.6)]), 1, 2.8, 2), S[0], n); p.put({dot(-4, 14), dot(-3, 14), dot(3, 14), dot(4, 14)}, S[4]); p.rows(52, 36, ['.kk.', 'kaab', 'kabb', '.bb.'], {'k': S[2], 'a': S[0], 'b': S[3]}); p.put({(55, 34), (54, 35)}, S[4])
    # the tongue is in charge
    p.put(stroke(T([(-13, 13.6), (-8, 16.6), (0, 18), (8, 16.6), (13.6, 12.6)])), DRK, f)
    p.rows(35, 38, ['.d...', '.wd..', 'dwd..', 'dwwd.', 'dwwd.', 'dwwyd', '.dwyd', '.dwyd'], {'w': 'fff8e0', 'y': 'd9c49a', 'd': S[3]}); p.rows(43, 43, ['.d..', 'dwd.', 'dwyd', 'dwyd', '.wy.'], {'w': 'fff8e0', 'y': 'd9c49a', 'd': S[3]})
    q = p.part(fill(T([(6.6, 16.6, 1), (13.4, 13.4, 1), (16.4, 18), (14.6, 23), (10, 22)])), 'ec7484', 'a03a4e'); p.put(side(q, 2, 1), 'cc5068'); p.put(stroke(T([(10.6, 16), (12.4, 20)])), 'a03a4e', q)
    # needle and hand
    nd = brush([(84, 2.6), (89, 14), (95, 26)], 1.1, 2, 2.8); p.put(near(nd), S[4], set(p.px)); p.put(nd, I[1]); p.put(side(nd, 0, 1), I[2])
    h = form(p, fill([(90, 24), (96, 21), (103, 24), (105, 32), (101, 39), (93, 39), (89, 33)]), D)
    for y in (27.6, 31.4, 35): p.put(stroke([(91, y + 1), (98, y)]), S[4], h)
    q = p.part(brush([(99, 30), (95, 23), (90, 20.6)], 5, 4.6, 4), S[1], S[4]); p.put(side(q, 1, 1), S[2])
    return p

def cut(p): im = plug(p).image(); return im.crop(im.getbbox())

CAST = {f.__name__: f for f in (slime, king_slime, goblin, goblin_spear, goblin_digger, wolf, orc, troll)}

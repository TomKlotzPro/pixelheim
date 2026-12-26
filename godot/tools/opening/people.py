"""The five who climbed, fifty years ago: Maren, Morvax, Tam, Oskar, Liane. Each a walk of `N` steps towards the light, on 120 x 140, their feet on row 134, in the middle.
`python people.py` leaves them, and their colours, in people/."""
import json, sys
from paint import *
N = 8; PW, PH, FOOT = 120, 140, 134

SKIN = {'pale': ['ffeccf', 'fbcf9f', 'e39a78', 'b0686a', '74405a'], 'rosy': ['ffe6bc', 'f8bd86', 'd98562', 'a4565a', '6a3450'], 'tan': ['f8c484', 'd08a52', 'a86842', '783f3a', '4a2632']}
C = {  # light, own, shade, dark: a low sun in front of them, a violet evening behind
    'red': ['ff9a5e', 'dc402e', 'a02a3c', '641f40'], 'steel': ['fff0cc', 'bcbccb', '8080a4', '4f4c78'], 'blond': ['fff0a4', 'eab04a', 'b4703c', '74423c'], 'blue': ['b8b0d2', '4a63a8', '34437f', '25295a'],
    'copper': ['ffbe70', 'dc6a38', '9c4038', '5e2a3c'], 'brass': ['fff4b4', 'eeb446', 'a8702f', '664034'], 'wool': ['fff6de', 'e8dccf', 'b2a4bc', '776b94'], 'navy': ['8c98cc', '3f5aa0', '2f3f7a', '232a5a'],
    'canvas': ['ffe6b4', 'd2ae7e', '9a7868', '644e5c'], 'curl': ['f0a462', 'a85a38', '74383c', '46263a'], 'iron': ['d8c4b8', '5e5c78', '3f3b58', '29243f'], 'coat': ['b89a94', '584c60', '3c334a', '272039'],
    'strap': ['ffb45c', 'c46a30', '84422f', '52283a'], 'black': ['8c7c98', '40384e', '2c253c', '1e182e'], 'hide': ['e8a868', '8e5a3c', '603b3a', '3e2736'], 'lilac': ['f2dcf6', 'ac90dc', '7f66b6', '54428a'],
    'plum': ['b888b0', '6c4a8c', '4c346e', '33244f'], 'chestnut': ['f4aa64', '9e5a38', '6c3938', '432437'], 'boot': ['d89a60', '7c4c38', '51303a', '341f31'], 'wood': ['f8cc88', 'b47c4c', '7c4f40', '50323c'], 'olive': ['d8c078', '7e7a4c', '555344', '383640']}
K = {'k': INK, 'w': 'fff8ea', 'v': '5a3f8c', 'b': '3c6aa0', 'g': '4a7a52', 'n': '5a3428', 'r': 'c23a40', 'R': '8a2338', 't': 'fff8ea'}

class Body(Pic):
    def __init__(s, bob=0): super().__init__(PW, PH); s.up = bob
    def P(s, *pts): return [(60 + q[0], FOOT + q[1] - s.up, *q[2:]) for q in pts]
def bob(t): return round(1.4 * abs(math.sin(2 * math.pi * t)))
def sway(t, k=0): return math.sin(2 * math.pi * (t * 2 - k))
def down(r): return r[1:] + r[-1:]

def leg(p, hx, hy, t, w, cloth, boot, stride=.8, size=1.0):
    """A leg at the step `t` of its walk: half of it on the ground, going back; half in the air, coming forward."""
    t %= 1; L = -hy - 4 * size; s = L * stride / 2; hy -= 0
    if t < .5: ax, ay, tip = hx + s - 4 * s * t, 0, -14 * max(0, 1 - t * 14)
    else: u = (t - .5) * 2; ax, ay, tip = hx - s + 2 * s * (u * u * (3 - 2 * u)), -math.sin(u * math.pi) * L * .2, 40 * (1 - u) ** 2 - 14 * u * u
    r = math.radians(tip); ay = -max(-ay, (max(8.6 * math.sin(r), -4.4 * math.sin(r)) + 4.4 * (math.cos(r) - 1)) * size)  # neither toe nor heel goes into the ground
    a = (60 + ax, FOOT + ay - 4 * size); h = (60 + hx, FOOT + hy - p.up); l = L * .53; d = min(math.hypot(a[0] - h[0], a[1] - h[1]), 2 * l * .999)
    ang = math.atan2(a[1] - h[1], a[0] - h[0]) - math.acos(d / 2 / l); k = (h[0] + l * math.cos(ang), h[1] + l * math.sin(ang))
    p.cel(brush([h, k, a], w, w * .92, w * .7), cloth, (1, -.4), 2)
    m = (a[0] * .62 + k[0] * .38, a[1] * .62 + k[1] * .38); b = brush([m, a], w * .8, w * .8, w * .8) | fill(turn([(-3.6 * size, -3), (3 * size, -3.4), (8 * size, 0), (9 * size, 3), (8.6 * size, 4.4, 1), (-3.8 * size, 4.4, 1), (-4.4 * size, 0)], tip, a))
    p.cel(b, boot, (1, -1), 2); top = brush(turn([(-w * .45, 0), (w * .45, 0)], math.degrees(math.atan2(a[1] - k[1], a[0] - k[0])) - 90, m), 2.4, 2.4, 2.4); p.cel(top, boot, (0, -1), 1)

def face(p, c, d, skin, r=(11, 13), jaw=1.0):
    """A head three quarters on, looking `d` (1 right, 1 left is -1): the skin, the light on it, an ear."""
    F = lambda *pts: [(c[0] + d * q[0] * r[0] / 11, c[1] + q[1] * r[1] / 13, *q[2:]) for q in pts]
    m = fill(F((-9, -8), (0, -13), (8, -10), (10.6, -3), (10.4, 3), (9 * jaw, 9), (5 * jaw, 13), (0, 13.4), (-6, 10), (-9, 4)))
    p.swell(m, skin, (.7, -.42, .58), (.93, .48, -.02, -.5), skin[4], (c[0] - 1, c[1]), (r[0] + 2, r[1] + 2)); return F, m
FIST = '''
..bbbb..
.babbcb.
bacbacbd
bccbccbd
.cccccdd
..cdddd.
'''
GRIP = '''
...bbbaa.....
..bbbbbaaaaa.
.cbbbbbbaaaab
.cbbbbbdcdddd
cbbbbbbdaaaab
cbbbbbbbbbbbb
ccbbbbbdcdddd
ccbbbbbbaaab.
.ccbbbbbbbbc.
.cccbbbddddd.
..ccccbbaab..
...ccccbbbc..
'''
def fist(p, x, y, skin, flip=False):
    a = FIST.strip('\n').split('\n'); a = [r[::-1] for r in a] if flip else a; m = {(x + i, y + j) for j, r in enumerate(a) for i, ch in enumerate(r) if ch != '.'}
    p.put(near(m), skin[4], set(p.px)); p.stamp(x, y, '\n'.join(a), dict(zip('abcde', skin)))

# ---------------------------------------------------------------- Maren: the youngest, a quill behind her ear, the bowls on her back
def maren(t=0, step=0):
    p = Body(bob(t)); P = p.P; S = SKIN['pale']; w = sway(t)
    pack = p.cel(fill(P((-22, -50), (-14, -53), (-6, -52), (-5, -30), (-10, -27), (-21, -28), (-24, -38))), C['hide'], (1, -1), 2); p.put(brush(P((-23, -42), (-14, -41), (-6, -43)), 2, 2, 2), C['hide'][3], pack); p.put(edge(pack, 0, -1), C['hide'][0])
    for i in range(5):  # five bowls, one in the other
        b = fill(P((-24 + i * .3, -53 - i * 2.4), (-10 - i * .2, -54 - i * 2.4), (-11, -57 - i * 2.4), (-23, -56 - i * 2.4))); p.cel(b, C['wood'], (1, -1), 1)
    p.cel(brush(P((6, -54), (13, -46), (17, -40)), 6, 6, 5), down(C['lilac']), (1, -1), 1)
    leg(p, 1, -30, t + .5, 7, down(C['plum']), down(C['boot']), step or .8); leg(p, -1, -30, t, 7, C['plum'], C['boot'], step or .8)
    sk = p.cel(fill(P((-9, -36), (9, -36), (13 + w, -22), (17 + w * 1.6, -11, 1), (8 + w, -9.4), (0, -10.4), (-9 + w, -9.4), (-17 + w * 1.6, -12, 1), (-13, -24))), C['plum'], (1, -.4), 3)
    for x in (-7, 0, 6): p.put(brush(P((x * .7, -34), (x + w, -22), (x * 1.5 + w * 1.6, -11)), 0, 1.4, 2), C['plum'][3 if x < 5 else 2], sk)
    p.put({q for q in sk if (q[0], q[1] + 2) not in sk and (q[0], q[1] + 1) in sk}, C['lilac'][2])
    bl = p.cel(fill(P((-8, -57), (6, -58), (11, -50), (9, -35), (-9, -35))), C['wool'], (1, -1), 2); p.put(brush(P((-9, -36), (0, -34.6), (9, -36)), 2.6, 2.6, 2.6), C['hide'][1], set(p.px))
    p.part(brush(P((0, -62), (1, -57)), 7, 7, 7), S[2], S[4])
    sh = p.cel(fill(P((-9, -59), (0, -56.6), (7, -59), (12, -53), (11, -46), (7, -42.6), (3, -39, 1), (-2, -44), (-12, -41, 1), (-13, -51))), C['lilac'], (1, -1), 2)
    p.put(brush(P((-8, -57), (0, -52), (4, -41)), 1, 1.6, 1), C['lilac'][3], sh); p.put(brush(P((8, -56), (5, -50), (4, -44)), 1, 1.4, 1), C['lilac'][2], sh)
    # the head, up: she wants to see it all
    c = P((3, -72))[0]; F, f = face(p, c, 1, S, (10.4, 12.4), .9)
    p.stamp(math.floor(c[0]) + 1, math.floor(c[1]) - 3, 'kkkk..kkk\nkwvv..wvk\n.wvv..wv.\n.wvv..wv.', K); p.stamp(math.floor(c[0]) + 1, math.floor(c[1]) - 7, '.nnn..nn.\nn.......n', {'n': C['chestnut'][2]})
    p.stamp(math.floor(c[0]) + 5, math.floor(c[1]) + 2, '.a.\n.ab\nccc', dict(zip('abc', (S[0], S[1], S[3])))); p.stamp(math.floor(c[0]) + 1, math.floor(c[1]) + 5, 'k......k\n.kwwwwk.\n..kkkk..\n...cc...', {'k': '7a2c40', 'c': S[2], 'w': 'fff8ea'}); p.put({(math.floor(c[0]) + i, math.floor(c[1]) + 3 + j) for i in (-1, 0, 1) for j in (0, 1)}, 'f59a86', f)
    H_ = C['chestnut']; br = [(-8, -70), (-17 - w, -68 + w), (-26, -61 - w * 1.4), (-33 - w, -52 + w * 2)]
    b = p.cel(brush(P(*br), 8, 7, 4), H_, (1, -1), 2)
    for k in range(1, 7):  # plaited
        u = k / 7; i = min(2, int(u * 3)); v = u * 3 - i; x, y = (br[i][e] + (br[i + 1][e] - br[i][e]) * v for e in (0, 1)); p.put(stroke(P((x - 2.4, y - 3.4), (x + .6, y), (x - 1.6, y + 3.4))), H_[3], b)
    e = br[3]; p.cel(brush(P((e[0] + 1, e[1] - 1), (e[0] - 5, e[1] + 6 + w)), 4, 5, 1), H_, (1, -1), 1); p.cel(brush(P((e[0] + 2, e[1] - 4), (e[0] - 2, e[1] + 1)), 3, 3, 3), C['red'], (1, -1), 1)
    h = p.cel(fill(P((3, -87), (12, -83), (14.4, -76, 1), (10, -78), (4, -80.6), (-1, -77), (-2, -70), (-4, -64), (-8, -64), (-10.6, -72), (-9, -81), (-4, -86))), H_, (1, -1), 2)
    p.put(brush(P((9, -83), (1, -84), (-6, -77)), 0, 2.4, 0), H_[0], h); p.put(brush(P((3, -81), (-3, -79), (-6, -70)), 0, 1.6, 0), H_[2], h); p.put(brush(P((-1, -85), (-7, -80), (-8, -70)), 0, 1.4, 0), H_[2], h)
    p.stamp(*map(math.floor, P((-3, -73))[0]), '.bb\nbcb\n.cc', dict(zip('abc', S)))
    q = p.cel(fill(P((-4, -73, 1), (-9, -80), (-13, -87), (-13, -92, 1), (-8.6, -87), (-5, -80))), ['ffe2a0', 'e0ab66', 'b8743c', '6d3a26'], (1, -1), 1); p.put(stroke(P((-3, -72), (-8, -81), (-12, -90))), 'fff0c8', q)
    # a hand on the strap
    p.put(brush(P((-9, -58), (-3, -50), (-6, -38)), 2.4, 2.4, 2.4), C['hide'][2], set(p.px)); a = p.cel(brush(P((-9, -55), (-11, -44), (-1, -43)), 7, 7, 5), C['lilac'], (1, -1), 2); fist(p, *map(math.floor, P((-2, -48))[0]), S)
    return p

# ---------------------------------------------------------------- Morvax: a smith, who said it was a bad idea and brought the hammer
def morvax(t=0, step=0):
    p = Body(bob(t)); P = p.P; S = SKIN['tan']; w = sway(t)
    leg(p, 2, -36, t + .5, 10, down(C['coat']), down(C['boot']), step or .7, 1.15); leg(p, -2, -36, t, 10, C['coat'], C['boot'], step or .7, 1.15)
    p.cel(brush(P((9, -64), (17, -54), (13, -44)), 9, 9, 8), down(C['coat']), (1, -1), 2)
    b = p.cel(fill(P((-13, -68), (0, -71), (12, -68), (17, -58), (14, -42), (15, -26), (6, -22), (-6, -22), (-16, -25), (-14, -42), (-17, -58))), C['coat'], (1, -.6), 4)
    ap = p.cel(fill(P((-3, -62, 1), (12, -62, 1), (13, -44), (14, -23), (6, -18, 1), (-6, -20), (-6, -42))), C['hide'], (1, -.6), 2, C['coat'][3]); p.put(brush(P((-7, -42), (3, -40.6), (15, -43)), 3, 3, 3), C['strap'][2], b | ap); p.put({q for q in map(lambda k: (math.floor(k[0]), math.floor(k[1])), P((4, -42), (5, -42), (4, -41), (5, -41)))}, C['brass'][0])
    p.put(brush(P((-1, -36), (0, -28), (-1, -20)), 0, 1.6, 1), C['hide'][3], ap); p.put(brush(P((8, -58), (9, -50), (8, -45)), 0, 1.4, 0), C['hide'][0], ap)
    p.cel(brush(P((13, -68), (0, -55), (-13, -40)), 4, 4, 4), C['strap'], (1, -1), 1, C['coat'][3], b | ap)
    p.part(brush(P((2, -72), (3, -67)), 10, 11, 12), S[2], S[4])
    p.cel(fill(P((-11, -70), (-5, -72.4), (3, -65), (9, -72), (12, -69), (8, -63), (0, -61), (-9, -64))), C['coat'], (1, -1), 2)
    # the head: his hair drawn back to its band, a straight nose, a beard he trims himself, the mouth of a man who came all the same
    H_ = ['8e6c72', '3c2c3a', '2c1f2e', '1d1526']; p.cel(brush(P((-7, -96), (-13, -101 + w), (-19, -99 + w * 2), (-22, -93 + w * 3)), 4, 6, 1), H_, (1, -1), 1); p.cel(brush(P((-6, -99), (-9, -93)), 4, 4, 4), C['strap'], (1, -1), 1)
    c = P((4, -84))[0]; F, f = face(p, c, 1, S, (11.2, 13.2), 1.04); x, y = map(math.floor, c)
    p.stamp(x + 1, y - 3, 'kkkk..kkk\nkwnn..wnk\n.wnn..wn.\n.wnn..wn.', K); p.stamp(x + 1, y - 7, '.nnn..nn.\nn.......n', {'n': H_[2]})
    p.stamp(x + 5, y - 3, 'sa....\nsa....\nsa....\nsaa...\nsaab..\nsaaab.\nsaaaab\nsbaaab\n.dddd.', {'a': S[0], 'b': S[1], 's': S[2], 'd': S[3]}); p.put(oval(x + 1, y + 4, 2.4, 1.5), 'c8744e', f)
    bd = p.part(fill(F((-8.4, -1), (-6, 5), (-2.4, 9.4), (2, 11), (5, 10.6), (8, 9.8), (10.6, 7.6, 1), (11, 11), (8, 15.4), (1, 15.4), (-6, 11.6), (-9.8, 5))), H_[1], S[2]); p.put({q for q in bd if (q[0] - 1, q[1] + 1) not in bd or (q[0], q[1] + 1) not in bd}, H_[2]); p.put({q for q in edge(bd, 1, 0) if q[0] > x + 4} | brush(F((2, 12.6), (5, 12.8), (8.6, 11.6)), 0, 1.4, 1), H_[0], bd)
    p.stamp(x + 2, y + 7, 'k......\n.kkkkkk\n..sss..', {'k': S[4], 's': S[0]})
    h = p.cel(fill(P((4, -99.6), (10, -97), (13, -92.6, 1), (8, -93.6), (3, -92), (0, -87.6), (-2, -80, 1), (-6, -78), (-9.6, -84), (-9, -94), (-3, -99))), H_, (1, -1), 1)
    for a in ([(10, -95.4), (3, -97), (-7, -95)], [(3, -92.6), (-2, -94), (-8, -93)], [(-1, -87), (-4, -90), (-8, -90.6)]): p.put(brush(P(*a), 0, 1.3, 0), H_[0], h)
    p.stamp(x - 8, y - 1, '.aab.\nabbcb\nabdcb\n.bbc.\n..b..', dict(zip('abcd', S)))
    # the hammer, on his shoulder
    p.cel(brush(P((17, -50), (-6, -70), (-20, -83)), 3.4, 3.4, 3.4), C['wood'], (0, -1), 1); at = P((-22, -85))[0]
    hd = p.cel(poly(*turn([(-7, -13), (7, -13), (7, 13), (-7, 13)], -50, at)), C['iron'], (1, -1), 3); p.put(poly(*turn([(-7, -13), (7, -13), (7, -10), (-7, -10)], -50, at)) | poly(*turn([(-7, 10), (7, 10), (7, 13), (-7, 13)], -50, at)), C['steel'][2], hd); p.put(edge(hd, 0, -1) | edge(hd, 1, 0), C['steel'][0])
    p.cel(brush(P((-13, -64), (-14, -50), (6, -52)), 11, 11, 8), C['coat'], (1, -1), 3); fist(p, *map(math.floor, P((5, -58))[0]), S); p.stamp(*map(math.floor, P((6, -59))[0]), '.www.\nwwswk', {'w': 'fff6de', 's': 'b2a4bc', 'k': S[4]})  # Pell's canary
    return p

# ---------------------------------------------------------------- Tam: stew for five on his back, and a joke for whoever is behind
def tam(t=0, step=0):
    p = Body(bob(t)); P = p.P; S = SKIN['rosy']; w = sway(t)
    leg(p, 3, -28, t + .5, 9, down(C['navy']), down(C['boot']), step or .8, 1.05)
    p.cel(brush(P((8, -50), (18, -54), (20, -66)), 8, 8, 6), down(C['wool']), (1, -1), 2)
    leg(p, -1, -28, t, 9, C['navy'], C['boot'], step or .8, 1.05)
    b = p.cel(fill(P((-10, -55), (0, -58), (9, -55), (15, -44), (17, -33), (12, -24), (0, -21), (-11, -24), (-14, -36))), C['wool'], (1, -.6), 4)
    for k in range(6): p.put({q for q in brush(P((-16, -52 + k * 6), (2, -50 + k * 6), (19, -53 + k * 6)), 2, 2, 2) & b}, C['navy'][1]); p.put({q for q in brush(P((-16, -52 + k * 6), (2, -50 + k * 6), (19, -53 + k * 6)), 2, 2, 2) & b if p.px[q] and q[0] < P((-3, 0))[0][0]}, C['navy'][2])
    ap = p.cel(fill(P((2, -40, 1), (15, -42), (18, -33), (14, -22), (10, -15, 1), (-2, -15, 1), (-4, -26))), C['canvas'], (1, -.6), 3, C['navy'][3]); p.put(brush(P((3, -38), (1, -27), (2, -16)), .6, 2, 2.4), C['canvas'][2], ap); p.put(brush(P((10, -40), (10.6, -28), (7, -16)), .4, 1.7, 1.6), C['canvas'][2], ap); p.put(brush(P((14, -40), (15.6, -31), (12, -20)), .5, 1.8, 1), C['canvas'][0], ap); p.put({q for q in ap if (q[0], q[1] + 2) not in ap and (q[0], q[1] + 1) in ap}, C['canvas'][2]); pk = p.part(box(*map(math.floor, P((3, -34))[0]), 8, 7), C['canvas'][1], C['canvas'][3]); p.put(edge(pk, 0, -1), C['canvas'][0]); p.stamp(math.floor(P((5, 0))[0][0]), math.floor(P((0, -38))[0][1]), 'g.g\n.go\noo.\n.o.', {'g': '7f9a54', 'o': 'f08c3c'}); p.put(brush(P((-13, -37), (2, -39.6), (16, -42)), 2.4, 2.4, 2.4), C['hide'][2], b | ap); p.put({(math.floor(q[0]) + i, math.floor(q[1]) + j) for q in P((7, -28), (10, -23)) for i in (0, 1) for j in (0, 1)}, C['strap'][2], ap)
    # the pot
    at = P((-20, -42))[0]; pot = p.swell(oval(at[0], at[1], 16, 16.5) - box(0, 0, PW, int(at[1] - 12)), C['iron'], (.62, -.5, .6), (.93, .5, .05), INK)
    p.cel(brush(P((-37, -55), (-20, -53.6), (-4, -56)), 4, 4, 4), C['iron'], (0, -1), 1); lid = p.cel(fill(P((-34, -56), (-29, -61 - w * .6), (-20, -63 - w * .6), (-11, -61.4 - w * .6), (-6, -57))), C['iron'], (1, -1), 2); p.cel(brush(P((-20, -65 - w * .6), (-20, -63 - w * .6)), 4, 4, 4), C['brass'], (1, -1), 1)
    p.stamp(*map(math.floor, P((-13, -56))[0]), 'aa.\nbbc\n.bc\n.b.', {'a': 'ffd08a', 'b': 'e88a4a', 'c': 'b4603c'})  # it has already boiled over once
    p.cel(brush(P((-8, -57), (-14, -44), (-10, -29)), 3, 3, 3), C['hide'], (1, -1), 1); p.cel(brush(P((-33, -47), (-20, -44), (-6, -46)), 2.4, 2.4, 2.4), C['hide'], (1, -1), 1, None, pot)
    p.part(brush(P((0, -61), (1, -56)), 10, 10, 10), S[3], S[4]); nk = p.cel(fill(P((-8, -59), (2, -56), (11, -59), (12, -55), (4, -51), (2, -47, 1), (-1, -51), (-9, -55))), C['red'], (1, -1), 2)
    # he looks back over it, laughing at his own joke
    c = P((-1, -70))[0]; F, f = face(p, c, -1, S, (12.4, 12.6), 1.2); x, y = map(math.floor, c); p.put({q for q in f if p.px[q] == S[4]}, S[3])
    p.stamp(x - 11, y - 3, '.kk..kkk.\nk..kk...k', {'k': INK}); p.stamp(x - 11, y - 7, '.nn...nnn\nn....n...', {'n': C['curl'][2]})
    p.swell(oval(x - 7.5, y + 2.5, 3.6, 3), ['ffc09a', 'ee7a62', 'c44f50', '8e3448'], line=S[3]); p.stamp(x - 11, y + 5, 'kk.....kk\n.kwwwkwk.\n.krrrrrk.\n..kttrk..\n...kkk...', {'k': '5a2038', 'w': 'fff8ea', 'r': '8a2338', 't': 'e0686a'}); p.put(oval(x + 1.5, y + 3, 2.4, 1.6), 'e8806a', f)
    H_ = C['curl']; spots = [(-10, -80, 4), (-5, -84, 5), (2, -86, 5.4), (9, -82, 5), (12, -75, 4.6), (12, -68, 4), (4, -80, 5), (9, -76, 5), (-11, -76, 2.6), (8, -70, 3.4)]
    m = set().union(*(oval(*P((a, b))[0], r, r) for a, b, r in spots)); p.part(m, H_[1])
    for a, b, r in spots: o = oval(*P((a, b))[0], r, r); p.put(edge(o, -1, 1) & o, H_[2]); p.put(brush(P((a - r * .3, b - r * .55), (a + r * .4, b - r * .4)), 1, 2, 1), H_[0])
    p.put(edge(m, 1, 0), H_[0]); p.stamp(x + 3, y - 2, '.bbb\nbccb\nbcdb\n.bb.', dict(zip('abcd', S)))
    # and the ladle has the last word
    a = P((21, -70))[0]; p.cel(brush(P((20, -62), (23, -78), (25, -90)), 2, 2, 2), C['iron'], (1, -1), 1); L = p.cel(fill(P((20, -95, 1), (31, -93, 1), (30, -88), (25.6, -86), (21, -89))), C['iron'], (1, -1), 2); p.put(edge(L, 0, -1), 'f0a04c'); p.put(brush(P((21, -70), (22, -75)), 3, 3, 3), C['wool'][1]); fist(p, *map(math.floor, P((17, -71))[0]), S)
    return p

# ---------------------------------------------------------------- Oskar: too big for the cells of Greyhold, with a bow that is not
def oskar(t=0, step=0):
    p = Body(bob(t)); P = p.P; S = SKIN['rosy']; w = sway(t)
    ck = p.cel(fill(P((-14, -88), (6, -90), (8, -40), (2, -14), (-8 - w, -11, 1), (-16 - w, -15), (-24 - w * 2, -10, 1), (-31 - w * 2, -17), (-40 - w * 3, -13, 1), (-34 - w, -40), (-24, -68))), C['red'], (1, -.5), 3)
    for a in ([(-16, -80), (-22, -50), (-24 - w * 2, -12)], [(-20, -72), (-30, -44), (-38 - w * 3, -15)], [(-10, -70), (-13, -40), (-9 - w, -12)]): p.put(brush(P(*a), 0, 3, 3.4), C['red'][3], ck); p.put(brush(P(*[(x + 3, y) for x, y in a]), 0, 1.6, 1), C['red'][1], ck)
    p.put({q for q in ck if (q[0], q[1] + 3) not in ck and (q[0], q[1] + 1) in ck}, C['brass'][2])
    for k, x in enumerate((-17, -13, -9)): p.cel(brush(P((x + 8, -80), (x - 2, -104 + k)), 1.6, 1.6, 1.6), C['wood'], (1, -1), 1); p.cel(poly(*P((x + 1, -98 + k * 2), (x - 1, -109 + k * 2), (x - 5, -112 + k * 2), (x - 3, -100 + k * 2))), C['wool'] if k != 1 else C['red'], (1, 0), 1)
    p.cel(poly(*P((-14, -90), (-3, -94), (4, -78), (-7, -74))), C['hide'], (1, -1), 2)
    leg(p, 4, -46, t + .5, 13, down(C['coat']), down(C['boot']), step or .66, 1.4); leg(p, -3, -46, t, 13, C['coat'], C['boot'], step or .66, 1.4)
    p.cel(brush(P((13, -82), (24, -70), (26, -62)), 13, 12, 9), down(C['red']), (1, -1), 2)
    sk = p.cel(fill(P((-17, -54), (18, -54), (21, -38), (18, -31, 1), (9, -33), (1, -30, 1), (-8, -33), (-18, -30, 1), (-19, -40))), C['red'], (1, -.5), 3)
    for x in (-10, 0, 9): p.put(brush(P((x * .8, -52), (x, -42), (x * 1.1, -32)), 0, 2, 2), C['red'][3], sk)
    b = p.swell(fill(P((-17, -88), (0, -92), (15, -88), (21, -76), (20, -60), (15, -52), (-14, -52), (-20, -62), (-20, -77))), C['steel'], (.72, -.42, .55), (.93, .5, .02), INK)
    p.put(stroke(P((4, -90), (8, -72), (5, -53))), C['steel'][3], b); p.put(stroke(P((5, -90), (9, -72), (6, -53))), C['steel'][0], b); p.cel(brush(P((-17, -53), (2, -50), (18, -54)), 5, 5, 5), C['hide'], (0, -1), 1); p.cel(box(*map(math.floor, P((3, -54))[0]), 6, 6) - box(math.floor(P((5, 0))[0][0]), math.floor(P((0, -52))[0][1]), 2, 2), C['brass'], (1, -1), 1)
    # the head: a moustache with a man behind it
    p.part(brush(P((3, -94), (3, -88)), 14, 15, 16), S[2], S[4]); c = P((5, -101))[0]; F, f = face(p, c, 1, S, (12.6, 14), 1.25); x, y = map(math.floor, c)
    p.stamp(x + 1, y - 2, 'kkkk..kkk\n.bb....bk\n.bb....b.', K); p.stamp(x, y - 5, '.nnnn..nnn\nnn......nn', {'n': C['blond'][1]}); p.swell(oval(x + 9.6, y + 3, 3.4, 3), [S[0], 'f0a078', 'd0705c', S[3]], line=S[3]); p.put(oval(x + .5, y + 4, 2.6, 1.8), 'f0907a', f)
    B = C['blond']; bd = p.cel(fill(F((-9, 1), (-6, 8), (0, 8), (9, 8), (11.4, 6), (11, 14), (6, 20), (0, 20.6), (-7, 16))), B, (1, -1), 3, S[3]); p.put(brush(F((-5, 6), (-3, 13), (0, 19)), 0, 2, 0), B[3], bd); p.put(brush(F((5, 12), (5, 16), (3, 19)), 0, 1.6, 0), B[3], bd)
    ms = p.cel(fill(F((8, 4.6), (13, 7), (16, 12, 1), (10.4, 10.6), (7, 9), (2, 11), (-4, 14, 1), (-1, 8), (4, 5))), B, (1, -1), 1, B[3]); p.put(edge(ms, 0, -1), B[0])
    hm = p.swell(fill(F((-11.5, -3, 1), (-11, -12), (-3, -18), (4, -18), (10, -12), (11.6, -4, 1), (0, -6))), C['steel'], (.62, -.6, .5), (.9, .5, .05), INK, F((0, -5))[0], (13, 14)); rm = p.cel(fill(F((-15, -3), (0, -7.4), (15.6, -5), (16, -2.6), (0, -3.6), (-14, 0))), C['steel'], (0, -1), 1)
    p.cel(fill(F((0, -17), (-4, -25), (-14, -27 + w), (-22, -21 + w * 2, 1), (-14, -20), (-6, -16))), C['red'], (1, -1), 2)
    # the bow, held like a flower
    sl = p.cel(brush(P((-15, -80), (-15, -63), (10, -62)), 16, 15, 11), C['red'], (1, -1), 4); p.put(brush(P((-9, -84), (-11, -70), (-14, -60)), 0, 2.4, 0), C['red'][3], sl); p.cel(brush(P((-19, -87), (-13, -92), (-6, -88)), 9, 10, 8), C['steel'], (1, -1), 3); p.cel(brush(P((9, -64), (13, -62)), 11, 11, 11), C['hide'], (1, -1), 2)
    st = stroke(P((25, -84), (21, -64), (25, -42))); p.put(near(st), INK, set(p.px)); p.put(st, 'fff6de'); p.cel(brush(P((25, -85), (33, -77), (32, -63), (33, -49), (25, -41)), 2.2, 3.6, 2.2), C['wood'], (1, -1), 1); X, Y = map(math.floor, P((20, -69))[0]); f_ = GRIP.strip('\n').split('\n'); m = {(X + i, Y + j) for j, r in enumerate(f_) for i, ch in enumerate(r) if ch != '.'}; p.put(near(m), S[4], set(p.px)); p.stamp(X, Y, '\n'.join(f_), dict(zip('abcd', S)))
    return p

# ---------------------------------------------------------------- Liane: reads the stars, carries the lantern, is already on time
def liane(t=0, step=0):
    p = Body(bob(t)); P = p.P; S = SKIN['pale']; w = sway(t); B = C['blue']
    p.cel(brush(P((6, -76), (15, -68), (22, -62)), 7, 6, 5), down(B), (1, -1), 1)
    was = set(p.px)
    leg(p, 2, -44, t + .5, 7, down(C['coat']), down(C['boot']), step or .7); leg(p, -1, -44, t, 7, C['coat'], C['boot'], step or .7)
    ct = p.cel(fill(P((-8, -80), (6, -80), (9, -68), (7, -56), (11, -36), (14 + w, -17, 1), (4 + w, -15), (-4, -16, 1), (-12 - w, -13), (-22 - w * 2, -17, 1), (-13, -38), (-8, -56), (-11, -70))), B, (1, -.5), 3)
    for q in set(p.px) - was - ct - near(ct): q[1] < FOOT - 16 and p.px.pop(q)  # her knee stays in her skirt
    for a in ([(-6, -54), (-11, -34), (-15 - w * 2, -16)], [(1, -54), (1, -34), (2 + w, -16)]): p.put(brush(P(*a), 0, 2.4, 2.6), B[3], ct)
    p.put(stroke(P((4, -78), (5, -56), (8 + w, -17))), B[0], ct)
    for a, b in ((-12, -24), (-5, -21), (4, -23), (-8, -30), (9, -28)): x, y = map(math.floor, P((a - w * (b > -26), b))[0]); p.put({(x, y), (x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)}, C['brass'][1], ct); p.put({(x, y)}, C['brass'][0], ct)
    p.cel(brush(P((-9, -57), (0, -55.4), (8, -57)), 3, 3, 3), C['hide'], (0, -1), 1)
    # a bag of sums
    p.put(brush(P((7, -76), (-2, -66), (-12, -50)), 2, 2, 2), C['hide'][2], ct); [p.cel(poly(*P((x, -53, 1), (x + 6, -55, 1), (x + 7, -44, 1), (x + 1, -43, 1))), C['wool'], (1, -1), 1) for x in (-18, -13)]; g = p.cel(fill(P((-20, -49, 1), (-6, -49, 1), (-5, -37), (-9, -34), (-18, -34), (-21, -38))), C['hide'], (1, -1), 2); p.put(stroke(P((-20, -44), (-13, -41), (-6, -44))), C['hide'][3], g)
    p.part(brush(P((0, -85), (0, -78)), 6, 6, 7), S[2], S[4]); sc = p.cel(fill(P((-8, -82), (0, -79.6), (7, -82), (9, -77), (3, -73), (-7, -75), (-10, -78))), C['wool'], (1, -1), 2); p.cel(brush(P((-8, -78), (-18, -76 + w), (-28 - w, -70 + w * 2)), 5, 6, 5), C['wool'], (1, -1), 2)
    st = P((3, -69))[0]; p.stamp(math.floor(st[0]) - 2, math.floor(st[1]) - 2, '..a..\n..a..\naabbb\n..b..\n..c..', dict(zip('abc', C['brass'])))
    # the head, held high
    H_ = C['copper']; p.cel(oval(*P((-9, -103))[0], 7, 6.6), H_, (1, -1), 2); p.cel(brush(P((-17, -109), (-1, -99)), 1.8, 1.8, 1.8), C['wood'], (0, -1), 1)
    c = P((3, -94))[0]; F, f = face(p, c, 1, S, (9.4, 12.4), .82); x, y = map(math.floor, c)
    p.stamp(x - 2, y - 7, '..nnnn..nnn\n.n.........', {'n': H_[2]})
    n = p.part(fill(F((5, -1), (7.6, -1), (13.4, 4.6, 1), (8, 5.6), (5, 4))), S[1], S[3]); p.put(edge(n, 0, -1), S[0]); p.stamp(x + 3, y + 7, 'kkkkk\n....k', {'k': '7a2c40'}); p.put({(x + 5, y + 9), (x + 6, y + 9)}, S[2], f)
    h = p.cel(fill(P((3, -109), (10, -106), (13, -100, 1), (6, -102), (1, -101), (-2, -96), (-3, -88), (-7, -88), (-9, -96), (-6, -105))), H_, (1, -1), 2); p.put(brush(P((8, -106), (0, -106), (-5, -98)), 0, 2, 0), H_[0], h); p.put(brush(P((3, -103), (-3, -101), (-5, -91)), 0, 1.4, 0), H_[2], h)
    p.stamp(x - 2, y - 4, '.gggg...ggg.\ngwwwwg.gwwwg\ngwwvkgggwvkg\ngwwvkg.gwvkg\n.gggg...ggg.', {'g': C['brass'][2], 'w': 'fffaf0', 'v': '3f8a5c', 'k': INK}); p.put({(x - 3, y - 2), (x - 4, y - 3)}, C['brass'][2]); p.stamp(x - 7, y - 1, '.bb\nbcb\nbcc\n.b.', dict(zip('abc', S)))
    # the pole, and Liane's lantern
    X, Y = map(math.floor, P((21, -127))[0]); po = box(X, Y, 3, 123); p.part(po, C['wood'][1]); p.put(box(X + 2, Y, 1, 123), C['wood'][0]); p.put(box(X, Y, 1, 123), C['wood'][2]); p.put(box(X, Y + 119, 3, 4), C['iron'][1]); p.cel(brush(P((22, -126), (28, -129), (33, -126)), 2, 2, 2), C['iron'], (0, -1), 1); lantern(p, *P((33 + sway(t, .1) * .8, -124))[0])
    p.cel(brush(P((-8, -75), (-5, -60), (14, -62)), 9, 9, 6), B, (1, -1), 2); p.cel(brush(P((13, -62), (16, -62)), 7, 7, 7), C['wool'], (1, -1), 1); fist(p, *map(math.floor, P((17, -65))[0]), S)
    return p
def lantern(p, x, y, lit=True):
    """Brass, five panes, a star etched in the glass; it hangs from (x, y)."""
    x, y = round(x), round(y); B = C['brass']; m = box(x - 5, y + 5, 11, 13); p.put({(x, y), (x, y + 1)}, B[2])
    p.cel(box(x - 4, y + 2, 9, 3) | box(x - 2, y + 1, 5, 1), B, (1, -1), 1); p.part(m, B[2]); p.put(box(x - 4, y + 6, 9, 10), 'ffd25e' if lit else '3f3b58'); p.cel(box(x - 6, y + 17, 13, 3), B, (1, -1), 1)
    if lit: p.put(oval(x + .5, y + 11, 3.4, 4.6), 'ffeea0'); p.put(oval(x + .5, y + 12, 1.8, 3), 'fffdf0'); p.put({(x - 4, y + 15), (x + 4, y + 15), (x - 4, y + 6), (x + 4, y + 6)}, 'f59a3c')

def finished(who, wide):
    def at(t=0, step=0, shade='6a425a'):
        p = who(t, step); whole = set(p.px); p.put({q for q in edge(whole, 1, 0) if (q[0] - 1, q[1]) in whole}, None); e = [q for q, c in p.px.items() if c is None]; src = who(t, step).px
        for q in e: p.px[q] = mix(src[q], 'ffeeb4', .55)
        p.outline(); s = {q for q in poly((60 + wide * .6, FOOT), (60 + wide * .4, FOOT + 3), (60 - wide * 1.6, FOOT + 5), (60 - wide * 2.6, FOOT + 5), (60 - wide * .7, FOOT)) if q not in p.px}; p.put(s, shade); return p
    return at
FIVE = {'maren': finished(maren, 17), 'morvax': finished(morvax, 19), 'tam': finished(tam, 18), 'oskar': finished(oskar, 22), 'liane': finished(liane, 17)}
if __name__ == '__main__':
    out = os.path.join(HERE, 'people'); os.makedirs(out, exist_ok=True)
    for n in sys.argv[1:] or FIVE: save(FIVE[n](0), f'{out}/{n}.png')
    json.dump({'about': 'light, own, shade, dark; the skins light to dark in five', 'skin': {'maren': SKIN['pale'], 'morvax': SKIN['tan'], 'tam': SKIN['rosy'], 'oskar': SKIN['rosy'], 'liane': SKIN['pale']},
               'maren': {'braid': C['chestnut'], 'shawl': C['lilac'], 'skirt': C['plum'], 'blouse': C['wool'], 'ribbon': C['red'], 'bowls': C['wood'], 'pack': C['hide']}, 'morvax': {'hair': C['black'], 'coat': C['coat'], 'strap': C['strap'], 'apron': C['hide'], 'hammer': C['iron'], 'haft': C['wood'], 'bandaged thumb': C['wool']},
               'tam': {'curls': C['curl'], 'jersey': C['wool'], 'stripes': C['navy'], 'neckerchief': C['red'], 'apron': C['canvas'], 'pot and ladle': C['iron']}, 'oskar': {'beard': C['blond'], 'cloak and sleeves': C['red'], 'steel': C['steel'], 'cuffs': C['hide'], 'bow': C['wood']},
               'liane': {'hair': C['copper'], 'coat': C['blue'], 'stars, spectacles': C['brass'], 'scarf, cuffs': C['wool'], 'bag': C['hide'], 'pole': C['wood']}}, open(f'{out}/colours.json', 'w'), indent=1)

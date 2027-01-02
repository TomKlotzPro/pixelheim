"""The isle that won't hold still (features/isle_turtle): a turtle so old that a wood has grown on her. Her shell is one picture, her garden lies on
it and never turns; her head, her flippers and her tail are clay, drawn for sixteen ways (clockwise from the right, as the boat's) and hung round it.

`python isle_turtle.py` writes assets/world/isle_turtle/: shell.png (her ground, its rim to the water), head.png (a column a way; a row each: eye shut,
half open, open, shut with the chain on), fin.png (rows: front left, front right, back left, back right, each down, level, up), things.png and turtle.json
(each thing's box and its foot); `python isle_turtle.py OUT.png`: all of it, large, as it lies."""
import sys

import numpy as np

from clay import Clay, Joint, Skin, scales, grit
from kit import *
from kit import write as write_json
from trees import broad, small_oaks, oaks
from nature import rock, ROCKS, low

RX, RY, SKIRT = 176, 112, 17  # her ground's half-axes, and how high its rim stands over the water
W0, H0 = 2 * RX + 20, 2 * RY + SKIRT + 22
CX, CY = W0 // 2, RY + 10
ABOVE = .68
HEAD, HFOOT = (160, 128), (80, 82)
FIN, FFOOT = (184, 132), (92, 66)
WAYS = 16
SKIN = Skin('tide', 1, (-.2, .2, .55, .9), grain=scales(7, 5, .22), group='skin')
POND = (22, 34, 37, 17)  # its middle from hers, its half-axes


def over_sea(clay, cel, deep=0.):
    """Cut where the water stands: what of her is under it isn't there."""
    p = np.stack([clay.x - clay.foot[0], clay.foot[1] - clay.y, np.where(clay.part >= 0, clay.z, 0)], -1) @ clay.view
    wet = (p[..., 1] < deep) & (clay.part >= 0)
    cel.c[wet] = -1
    kept = (clay.part >= 0) & ~wet
    cel.c[(cel.c == INK) & ~grow(kept)] = -1
    lip = cel.a & (move(wet, 0, -1) | move(wet, 0, -2))
    cel.fill(lip, 'pool', 1)
    return cel


def mossy(ramp, much):
    """What grows on whatever of her looks at the sky."""
    def over(clay, cel, m, v):
        up = clay.n @ clay.view[:, 1]
        patch = noise(clay.h, clay.w, 9, 5) * .5 + up * .62
        cel.fill(m & (patch > much), ramp, 2 + (v > .45) + (v > .8))
    return over


def eye(lid, ramp='tide'):
    """`lid`: how far down it hangs, 1 shut. Gold, a dark middle, and the light in it: never round and staring."""
    def over(clay, cel, m, v):
        p, n = clay.own(m)
        f, u = p[..., 0], p[..., 1]
        cel.fill(m, ramp, 2 + (v > .35))
        if lid >= 1:
            cel.fill(m & (np.abs(u + 3.5 - .035 * f * f) < .9), ramp, 0)
            cel.fill(m & (np.abs(u - 1.4 - .03 * f * f) < .6), ramp, 4)
            return
        seen = m & (u < 11 - 15 * lid) & (u > -10 + .035 * f * f) & (np.abs(f) < 15)
        r = np.hypot(f - .5, u + .4)
        cel.fill(seen, 'gilt', 2 + (r > 7) * (r < 10))
        cel.fill(seen & (r > 11), 'gilt', 1)
        cel.fill(seen & (r < 5.4), 'ink', 0)
        cel.fill(seen & (np.hypot(f + 2.4, u - 2.4) < 1.9), 'plaster', 5)
        cel.fill(m & ~seen & (move(seen, 0, -1) | move(seen, 0, 1)), 'tide', 0)
    return over


def head(way, lid, chained=False, asleep=False):
    """`asleep`: awash, and so long still that she is a few rocks with grass on them."""
    skin = Skin('boulder', 1, (-.1, .25, .6, .9), over=mossy('moss', .5), group='skin') if asleep else SKIN
    c = Clay(*HEAD, HFOOT, way * TAU16, ABOVE)
    c.deep = .1
    j = Joint()
    c.limb([(-84, -6, 0), (-52, 2, 0), (-16, 12, 0)], [21, 19, 20], skin)
    c.ball(j.to(4, 17, 0), (36, 23, 31), skin if asleep else Skin(**{**SKIN.__dict__, 'over': mossy('moss', .86)}))
    c.ball(j.to(32, 9, 0, pitch=-.22), (25, 15, 20), skin)
    c.ball(j.to(40, 3, 0), (19, 7, 17), skin if asleep else Skin('ivory', 0, (-.1, .3, .8), group='beak'))
    c.ball(j.to(48, 9, 0, pitch=-.5), (12, 9, 10), skin if asleep else Skin('ivory', 1, (-.1, .3, .8), group='beak'))
    for s in (-1, 1):
        c.ball(j.to(19, 16, s * 21, yaw=s * -.35), (17, 15, 14), Skin('tide', 1, (-.1, .3, .7), over=eye(lid, 'moss' if asleep else 'tide')))
        c.rock(j.to(13, 35, s * 15, yaw=s * .25), (20, 6, 10), Skin('boulder', 1, (-.1, .25, .6, .9), over=mossy('grass', .78)), 7 + s)
        c.ball(j.to(51, 17, s * 4), (1.9, .9, .9), Skin('ivory', 0, (2,)))
    c.rock(j.to(-14, 36, 2), (14, 8, 12), Skin('boulder', 1, (-.1, .25, .6, .9), over=mossy('grass', .7)), 21)
    for f, u, s, r in ((-26, 29, 14, 4), (-34, 24, 4, 3.4), (-4, 31, -25, 3.6), (-44, 20, -9, 3)):  # barnacles
        c.ball(j.to(f, u, s), (r, r * .8, r), Skin('ivory', 1, (0, .5, .85)))
    if chained:
        iron = Skin('rust', 0, (-.2, .2, .6), group='iron')
        for k in range(15):
            a = np.pi * (k / 14 - .5) * 1.15
            c.ball(j.to(-36 + 2 * np.cos(k * 3), 7 + 24 * np.cos(a), 25 * np.sin(a), yaw=(k % 2) * 1.2), (5.2, 3, 3), iron)
    return over_sea(c, c.paint(), 13. if asleep else 0.)


TAU16 = np.pi / 8


def fin(way, side, size, lift):
    """A paddle thrown out from her to the `way` it points, swept back: `side` 1 her right."""
    c = Clay(*FIN, FFOOT, way * TAU16, ABOVE)
    c.deep = .05
    j = Joint((0, 0, 0))
    k = size
    n = 15
    for i in range(n):
        t = i / (n - 1)
        f, back = -24 * k + 84 * k * t, side * 20 * k * t ** 2
        wide = k * (13 + 9 * np.sin(np.pi * min(1, t * 1.15)) - 14 * t ** 4)
        c.ball(j.to(f, 3 + lift * 20 * k * t ** 1.5, back), (9 * k, 4.5 * k * (1 - .5 * t), max(3, wide)), Skin('tide', 1, (-.1, .35, .72, .92), grain=scales(8, 6, .25), group='fin'))
    return over_sea(c, c.paint(), -3.)


def tail(way):
    c = Clay(*FIN, FFOOT, way * TAU16, ABOVE)
    c.limb([(-30, 2, 0), (0, 5, 0), (34, 1, 0)], [17, 11, 3], SKIN)
    return over_sea(c, c.paint(), -2.)


def shell():
    """Her ground: grass over plates whose seams the goats have worn into paths, a rim of bare plates, and its side down to the water."""
    c = Cel(W0, H0)
    y, x = np.mgrid[0:H0, 0:W0]
    dx, dy = x - CX, y - CY
    ang = np.arctan2(dy / RY, dx / RX)
    wob = 1 + .012 * np.sin(ang * 26) + .008 * np.sin(ang * 11 + 1)
    r = np.hypot(dx / RX, dy / RY) / wob
    ground = r <= 1
    side = np.zeros_like(ground)
    for k in range(1, SKIRT + 1):
        side |= move(ground, 0, k)
    side &= ~ground
    plate = np.floor((ang / (2 * np.pi) + .5) * 26).astype(int)
    edge = np.mod((ang / (2 * np.pi) + .5) * 26, 1)
    drop = np.zeros((H0, W0), int)
    for k in range(SKIRT, 0, -1):
        drop = np.where(move(ground, 0, k) & side, k, drop)
    lit = np.clip(-np.cos(ang) * .5 + .2, -1, 1)
    c.fill(side, 'boulder', 2 - (drop > 8) - (drop > 14) + (lit > .5) * (drop < 9))
    c.fill(side & (edge < .06), 'boulder', 0)
    c.fill(side & (drop > SKIRT - 4), 'pool', 1)
    c.fill(side & (drop > SKIRT - 7) & (drop <= SKIRT - 4) & (noise(H0, W0, 6, 8) > .45), 'moss', 2)
    # the rim: bare plates, each with its light side and its seam
    sun = -dx / RX * .55 - dy / RY * .8
    rim = ground & (r > .905)
    worn = noise(H0, W0, 11, 4) * .5
    c.fill(rim, 'boulder', 2 + (sun + worn > .25) + (sun + worn > .95))
    c.fill(rim & (edge < .07), 'boulder', 1)
    c.fill(rim & (edge > .07) & (edge < .14), 'boulder', 4)
    c.fill(rim & (r > .982) & (sun > -.2), 'boulder', 5)
    c.fill(rim & (np.abs(r - .955) < .006) & (noise(H0, W0, 8, 2) > .4), 'boulder', 2)
    # the grass, and the seams of the plates under it
    lawn = ground & (r + .03 * (noise(H0, W0, 7, 31) - .5) + .035 * (noise(H0, W0, 19, 12) - .5) <= .905)
    big_, small_ = noise(H0, W0, 46, 3, 30), noise(H0, W0, 9, 6, 6)
    hill = big_ * .75 + small_ * .25 + sun * .16
    c.fill(lawn, 'grass', 1 + (hill > .30) + (hill > .56) + (hill > .78))
    seeds = [(0, 0), (-82, 2), (82, -2), (-42, -58), (42, -60), (-44, 58), (46, 56), (-126, -44), (126, -46), (-124, 50), (124, 46), (0, -108), (0, 108), (-166, 0), (168, 0), (-82, -98), (84, -98), (-84, 98), (84, 98)]
    jx, jy = (noise(H0, W0, 15, 41) - .5) * 15, (noise(H0, W0, 15, 42) - .5) * 11
    d = np.sort(np.stack([np.hypot(dx + jx - a, (dy + jy - b) * 1.35) for a, b in seeds]), 0)
    gap = d[1] - d[0]
    c.fill(lawn & (gap < 11), 'grass', 3)
    path = lawn & (gap < 7.5 + 2 * noise(H0, W0, 5, 9))
    c.fill(path, 'earth', 4)
    c.fill(path & (gap < 3.5) & (small_ > .4), 'earth', 5)
    c.fill(path & ~move(path, 0, 1), 'earth', 3)
    c.fill(lawn & ~path & move(path, 0, -1), 'grass', 1)
    c.fill(lawn & move(~lawn & ground, 0, 1), 'grass', 1)
    c.fill(rim & ~lawn & move(lawn, 0, 1), 'boulder', 1)
    # the pond, its shore and the sky in it
    px, py, a, b = POND
    q = np.hypot((dx - px) / a, (dy - py) / b) * (1 + .07 * np.sin(np.arctan2(dy - py, dx - px) * 3 + 1))
    c.fill(q < 1.16, 'earth', 3); c.fill((q < 1.16) & (dy < py - 2), 'earth', 2)
    c.fill(q < 1, 'water', 2); c.fill((q < 1) & (dy > py - 9), 'water', 3)
    c.fill((q < .94) & (dy < py - 12), 'water', 1)
    c.fill((q < .8) & (np.abs(dy - py - 5 - .0 * dx) < 1) & (np.abs(dx - px + 8) < 9), 'water', 5)
    c.fill((q < .8) & (np.abs(dy - py - 9) < .6) & (np.abs(dx - px - 6) < 6), 'water', 4)
    c.c = np.where(c.a, tidy(c.c, c.a, 1), -1)
    g = rng(17)
    blade = {'g': C('grass', 4), 'd': C('grass', 1), 'w': C('plaster', 5), 'y': C('amber', 4), 'r': C('petal', 2), 'b': C('ivory', 3), 'B': C('ivory', 4), 'k': C('ivory', 0), 's': C('ivory', 1)}
    def free(x0, y0, what):
        return what[max(0, y0 - 1):y0 + 4, max(0, x0 - 1):x0 + 6].all()
    bare = lawn & ~path & (q > 1.25)
    for _ in range(360):
        x0, y0 = int(g.integers(8, W0 - 8)), int(g.integers(8, H0 - 8))
        if free(x0, y0, bare):
            c.map(x0, y0, [['g.g', 'dgd'], ['.g.g', 'gdgd'], ['g', 'd'], ['.w.', 'wyw', '.d.'], ['r.', 'dr']][int(g.choice(5, p=[.38, .28, .2, .08, .06]))], blade)
    for a0 in np.linspace(.3, 6.2, 19):  # barnacles along her rim
        rr = .945 + .02 * np.sin(a0 * 9)
        x0, y0 = int(CX + RX * rr * np.cos(a0)), int(CY + RY * rr * np.sin(a0))
        c.map(x0 - 3, y0 - 3, ['.bBb..', 'bkkb..', 'bkksbb', 'sbbsbk', '.ss.ss'] if int(a0 * 10) % 2 else ['.bb.', 'bkkb', 'sbbs', '.ss.'], blade)
    c.outline()
    return c


def foam(beat):
    """Where the sea meets her, one of three pictures."""
    c = Cel(W0 + 20, H0 + 14)
    y, x = np.mgrid[0:c.h, 0:c.w]
    ang = np.arctan2((y - CY - 8 - SKIRT) / RY, (x - CX - 10) / RX)
    r = np.hypot((x - CX - 10) / (RX + 1), (y - CY - 8 - SKIRT + 1) / (RY + 1))
    out = 1.012 + .010 * np.sin(ang * 17 + beat * 2.1) + .008 * np.sin(ang * 7 - beat * 2.1)
    band = (r > .97) & (r < out)
    lace = (np.abs(r - out - .025) < .006) & (np.sin(ang * 31 + beat * 2.1) > -.1)
    c.fill(band, 'ice', 5); c.fill(lace, 'water', 5)
    return c


def hut():
    """Half a boat, its keel to the sky, on walls of what else came ashore; a stove-pipe with opinions."""
    c = Cel(62, 64)
    for x in range(9, 52):
        t = 3 - (x % 6 == 2) * 2 + (x % 6 == 3) - (x > 44)
        c.rect(x, 36, x, 59, C('drift', t))
    for x0, y0, n in ((11, 42, 5), (40, 51, 6), (15, 54, 4), (42, 40, 4)):
        c.rect(x0, y0, x0 + n, y0, C('drift', 2))
    y, x = np.mgrid[0:64, 0:62]
    t = np.clip(np.abs(x - 30.5) / 27, 0, 1)
    top = 15 + 19 * t ** 2.4
    low_ = 37 + 2.5 * (1 - t ** 2)
    hull = (y >= top) & (y <= low_) & (t <= 1)
    k = (y - top) / np.maximum(1, low_ - top)
    lap = np.floor(k * 5)
    c.fill(hull, 'woad', 2 - (x > 42) - (lap > 3) + (k < .25) * (x < 36))
    c.fill(hull & (np.mod(k * 5, 1) < .24) & (lap > 0), 'woad', 0)
    c.fill(hull & (y > low_ - 3), 'plaster', 3 - (x > 42))
    c.fill(hull & (y < top + 2), 'timber', 4 - (x > 36) * 2)
    c.fill(hull & (np.abs(x - 41) < 5) & (np.abs(y - 27) < 4), 'timber', 3); c.fill(hull & (np.abs(x - 41) < 5) & (np.abs(y - 31) < 1), 'timber', 1)
    c.rect(9, 40, 51, 40, C('drift', 1))
    for x0 in range(25, 37):  # the door, ajar for goats
        c.rect(x0, 42, x0, 59, C('madder', 2 if x0 % 4 else 1))
    c.rect(24, 41, 37, 41, C('timber', 4)); c.rect(24, 42, 24, 59, C('timber', 3)); c.rect(37, 42, 37, 59, C('timber', 1))
    c.rect(34, 51, 34, 52, C('amber', 4))
    pane = (C('blue', 1), C('flame', 2))
    for y0 in range(45, 52):
        for x0 in range(13, 20):
            if np.hypot(x0 - 16, y0 - 48) < 3.4:
                c.dot(x0, y0, C('blue', 1 + (x0 + y0 < 63))); c.glow[y0, x0] = C('flame', 3 if x0 + y0 < 65 else 2)
            if 3.4 <= np.hypot(x0 - 16, y0 - 48) < 4.6:
                c.dot(x0, y0, C('amber', 2))
    c.rect(16, 45, 16, 51, C('timber', 2))
    c.rect(45, 7, 48, 26, C('blackiron', 3)); c.rect(45, 7, 45, 26, C('blackiron', 4)); c.rect(48, 7, 48, 26, C('blackiron', 1))
    c.rect(43, 4, 50, 5, C('blackiron', 4)); c.rect(44, 6, 49, 6, C('blackiron', 1)); c.rect(45, 14, 48, 14, C('rust', 2)); c.rect(44, 25, 49, 27, C('blackiron', 2))
    c.rect(8, 60, 52, 61, C('boulder', 2)); c.rect(23, 60, 38, 61, C('boulder', 4))
    for x0 in (9, 13, 41, 46, 50):
        c.map(x0, 57, ['.g.', 'gGg', 'dGd', 'dgd'], {'g': C('leaf', 3), 'G': C('leaf', 4), 'd': C('leaf', 2)})
    c.outline()
    return c


def desk():
    """Where eleven hundred maps of one sea were drawn; the basket has most of them."""
    c = Cel(42, 32)
    for x in (6, 24):
        c.line(x, 15, x - 2, 28, C('timber', 2)); c.line(x + 1, 15, x + 4, 28, C('timber', 3))
    c.fill(poly(32, 42, [(3, 8), (27, 8), (30, 15), (1, 15)]), 'timber', 4); c.rect(1, 16, 30, 17, C('timber', 2))
    c.fill(poly(32, 42, [(7, 7), (23, 7), (25, 13), (6, 13)]), 'plaster', 4); c.rect(6, 13, 25, 13, C('plaster', 2))
    c.map(10, 8, ['..bbb....', '.b...b.rr', '.bb.bb.rr', '...b.....'], {'b': C('blue', 1), 'r': C('red', 2)})
    c.map(26, 4, ['..p.', '.p..', 'pkk.', 'kKk.', 'kkk.'], {'p': C('plaster', 5), 'k': C('blackiron', 1), 'K': C('blackiron', 3)})
    c.map(30, 15, ['..w..w...', '.wWwwWw..', 'wWwWwwWw.', 'hhhhhhhh.', 'hHhHhHhH.', '.HhHhHh..', '.hHhHhH..', '.HhHhHh..', '.hHhHhH..', '..hhhh...'], {'w': C('plaster', 5), 'W': C('plaster', 3), 'h': C('thatch', 2), 'H': C('thatch', 3)})
    c.outline()
    return c


def capstan(beat):
    """Six pictures of a quarter turn: four bars through an old drum, the chain round it."""
    c = Cel(64, 52)
    cx, cy = 31.5, 25
    a0 = beat * np.pi / 12
    bars = [(a0 + k * np.pi / 2) for k in range(4)]
    def bar(a):
        x1, y1 = cx + 27 * np.cos(a), cy + 27 * .63 * np.sin(a)
        for d, t in ((0, 4), (1, 3), (2, 1)):
            c.line(round(cx), cy + d, round(x1), round(y1) + d, C('timber', t))
        c.rect(round(x1) - 1, round(y1), round(x1) + 1, round(y1) + 2, C('timber', 5))
    for a in bars:
        if np.sin(a) < 0:
            bar(a)
    y, x = np.mgrid[0:52, 0:64]
    for top, high, rx, ramp, tone in ((40, 6, 13, 'drift', 3), (24, 16, 8, 'timber', 3), (22, 5, 11, 'timber', 4)):
        m = np.zeros((52, 64), bool)
        for k in range(high):
            m |= ellipse(52, 64, cx, top + k, rx, rx * .5)
        c.fill(m, ramp, tone - (x > cx + rx * .35) - (x > cx + rx * .75) + (x < cx - rx * .7) - 1)
        c.fill(ellipse(52, 64, cx, top, rx, rx * .5), ramp, tone + 1)
    for k in range(3):
        for x0 in range(-8, 9):
            c.dot(cx + x0, 31 + k * 3 + round(3 * np.sqrt(max(0, 1 - (x0 / 8.5) ** 2))), C('rust', 3 if (x0 + k + beat) % 4 < 2 else 1))
    c.fill(ellipse(52, 64, cx, 21, 5, 2.4), 'rust', 3)
    for a in bars:
        if np.sin(a) >= 0:
            bar(a)
    c.outline()
    return c


GOAT = {'w': C('plaster', 4), 'W': C('plaster', 5), 's': C('plaster', 2), 'd': C('plaster', 1), 'h': C('straw', 1), 'H': C('straw', 2), 'k': INK, 'p': C('petal', 1), 'l': C('cocoa', 2)}
GOATS = {  # beside (to the right), from the front, from behind, grazing, lying
    'side': '''.............H..
..........H..h..
..........hH.h..
..........sWWwW.
.........dWWkWWw
.d.......dwWWWWp
dWwwwwwwwwWWwsW.
.WWWWWWWWWWWd.w.
.wWWWWWWWWWws.w.
.wwWWWWWWwwsd...
.swwwwwwwwwsd...
.sssdsssssds....
.ws.ds..ws.ds...
.ws.ds..ws.ds...
.ll.ll..ll.ll...''',
    'front': '''.H......H.
.hH....Hh.
..hWWWWh..
.sWWWWWWs.
ddWkWWkWdd
..wWWWWw..
..wWWWWw..
..swppws..
.wWswwsWw.
.WWWssWWw.
.wWWwsWWw.
.wwwwwwws.
.ssdssdss.
.ws....ws.
.ws....ws.
.ll....ll.''',
    'back': '''.H......H.
.h......h.
.hhWWWWhh.
ddwWWWWwdd
..wWWWWw..
..swwwws..
.wWWWWWWw.
.WWWWWWWw.
.WWWssWWw.
.wWWwsWWw.
.wWwwsdWw.
.wwwssdws.
.sswwwwss.
.ws....ws.
.ws....ws.
.ll....ll.''',
    'graze': '''................
................
................
................
................
.d..............
dWwwwwwwwwws....
.WWWWWWWWWWWs...
.wWWWWWWWWWwWs..
.wwWWWWWWwwdWWH.
.swwwwwwwwwdWWHh
.sssdsssssddWkWh
.ws.ds..ws.dWWW.
.ws.ds..ws.ds.wp
.ll.ll..ll.ll...''',
    'lie': '''.............H..
..........H..h..
..........hH.h..
..........sWWwW.
.........dWWkWWw
.........dwWWWWp
..wwwwwwwwWWwsW.
.wWWWWWWWWWWd.w.
dWWWWWWWWWWws.w.
dwWWWWWWWWwsd...
.swwwwwwwwwss...
.sssllsssllls...'''}


def goat(rows, coat):
    rows = rows.split('\n')
    c = Cel(max(map(len, rows)) + 2, len(rows) + 2)
    key = dict(GOAT)
    if coat == 1:
        key.update({'w': C('chestnut', 2), 'W': C('chestnut', 3), 's': C('chestnut', 1), 'd': C('chestnut', 0)})
    if coat == 2:
        key.update({'w': C('pelt', 2), 'W': C('pelt', 3), 's': C('pelt', 1), 'd': C('pelt', 0)})
    c.map(1, 1, rows, key)
    c.outline()
    return c


def things():
    """Every small thing on one sheet, and where each stands on it."""
    out = {'hut': hut(), 'desk': desk()}
    trees = {**oaks(), **small_oaks()}
    for name, of in (('oak_a', 'oak_2'), ('oak_b', 'oak_4'), ('oak_c', 'oak_1'), ('young_a', 'oak_small_1'), ('young_b', 'oak_small_2')):
        out[name] = trees[of]
    bushes = low()
    for name, of in (('bush_a', 'bush_1'), ('bush_b', 'bush_3')):
        out[name] = bushes[of]
    for k in range(6):
        out['capstan_%d' % k] = capstan(k)
    for coat in range(3):
        for pose, rows in GOATS.items():
            out['goat_%d_%s' % (coat, pose)] = goat(rows, coat)
    c = Cel(9, 30)  # an oar, blade down
    c.rect(4, 1, 5, 20, C('timber', 4)); c.rect(5, 1, 5, 20, C('timber', 2)); c.rect(3, 1, 6, 2, C('timber', 5))
    c.fill(poly(30, 9, [(2, 20), (6, 20), (7, 27), (1, 27)]), 'timber', 4); c.rect(6, 21, 6, 26, C('timber', 2)); c.rect(2, 25, 6, 26, C('red', 2))
    c.outline()
    out['oar'] = c
    c = Cel(20, 28)  # the anchor
    c.rect(9, 5, 10, 23, C('rust', 2)); c.rect(9, 5, 9, 23, C('rust', 4)); c.rect(5, 8, 14, 9, C('rust', 3))
    for k in range(9):
        y0 = 24 - round(k * k / 11)
        c.rect(9 - k, y0 - 2, 9 - k, y0, C('rust', 3)); c.rect(10 + k, y0 - 2, 10 + k, y0, C('rust', 1))
    c.map(7, 0, ['.33333', '3....1', '3....1', '.3111.'], {'3': C('rust', 3), '1': C('rust', 1)})
    c.outline()
    out['anchor'] = c
    c = Cel(32, 27)  # number eleven hundred and one, framed: an oval of wood and grass, a head at one end of it, four dotted oars
    c.rect(1, 1, 30, 25, C('oak', 3)); c.rect(1, 1, 30, 1, C('oak', 5)); c.rect(1, 1, 1, 25, C('oak', 4)); c.rect(30, 2, 30, 25, C('oak', 1)); c.rect(2, 25, 30, 25, C('oak', 1))
    c.rect(3, 3, 28, 23, C('plaster', 4)); c.rect(3, 3, 28, 3, C('plaster', 2)); c.rect(3, 3, 3, 23, C('plaster', 2))
    c.fill(ellipse(27, 32, 17, 13, 8, 5.6), 'timber', 2); c.fill(ellipse(27, 32, 17, 13, 7, 4.6), 'grass', 3)
    c.map(13, 9, ['...ll..', '..lLLl.', '...ll..', '.w.....', 'wWw....', '.......'], {'l': C('leaf', 2), 'L': C('leaf', 4), 'w': C('water', 3), 'W': C('water', 4)})
    c.map(5, 14, ['.ttt.', 'tttt.', 'tktt.', '.tt..'], {'t': C('tide', 3), 'k': C('gilt', 3)})
    for x0, y0 in ((11, 20), (10, 21), (23, 19), (24, 20), (11, 6), (10, 5), (23, 6), (24, 5)):
        c.dot(x0, y0, C('tide', 3))
    c.map(24, 20, ['r.r', '.r.', 'r.r'], {'r': C('red', 2)})
    c.outline()
    out['framed'] = c
    c = Cel(20, 20)  # the same with no frame yet, pinned up by its corners in a small house
    c.rect(1, 1, 18, 18, C('plaster', 4)); c.rect(1, 18, 18, 18, C('plaster', 2)); c.rect(18, 1, 18, 18, C('plaster', 3))
    c.fill(ellipse(20, 20, 11, 10, 5.6, 4.6), 'timber', 2); c.fill(ellipse(20, 20, 11, 10, 4.6, 3.6), 'grass', 3)
    c.map(9, 7, ['.ll.', 'lLLl', '.ll.'], {'l': C('leaf', 2), 'L': C('leaf', 4)}); c.map(3, 9, ['.tt', 'tkt', '.tt'], {'t': C('tide', 3), 'k': C('gilt', 3)})
    for x0, y0 in ((7, 4), (14, 4), (7, 16), (14, 16)):
        c.dot(x0, y0, C('tide', 3))
    for x0, y0 in ((2, 2), (17, 2)):
        c.dot(x0, y0, C('red', 2))
    c.outline()
    out['pinned'] = c
    return out


def packed(all_):
    wide, x, y, high, boxes = 512, 0, 0, 0, {}
    for name, c in sorted(all_.items(), key=lambda it: -it[1].h):
        if x + c.w > wide:
            x, y, high = 0, y + high + 1, 0
        boxes[name] = [x, y, c.w, c.h]
        x, high = x + c.w + 1, max(high, c.h)
    sheet = Cel(wide, y + high)
    for name, c in all_.items():
        sheet.put(c, *boxes[name][:2])
    return sheet, dict(sorted(boxes.items()))


def heads(path):
    im = Image.new('RGBA', (HEAD[0] * 8, HEAD[1] * 4), (31, 80, 120, 255))
    for i in range(32):
        im.alpha_composite(head(i % 16, .1 if i % 2 else 1).image(), (i % 8 * HEAD[0], i // 8 * HEAD[1]))
    big(im, 2).convert('RGB').save(path)


def main():
    os.makedirs(WORLD + '/isle_turtle', exist_ok=True)
    to = WORLD + '/isle_turtle/'
    save(shell(), to + 'shell')
    f = [foam(b) for b in range(3)]
    grid(to + 'foam', [[k] for k in f])
    grid(to + 'head', [[head(w, lid, ch) for w in range(WAYS)] for lid, ch in ((1, False), (.55, False), (.1, False))] + [[head(w, 1, True, True) for w in range(WAYS)]])
    rows = [[fin(w, side, size, lift) for w in range(WAYS)] for size in (1.3, .8) for side in (-1, 1) for lift in (-.25, .15, .7)]
    grid(to + 'fin', rows + [[tail(w) for w in range(WAYS)]])
    sheet, boxes = packed(things())
    save(sheet, to + 'things')
    with open(to + 'turtle.json', 'w') as out:
        json.dump({'things': boxes, 'shell': [CX, CY], 'head': [*HEAD, *HFOOT], 'fin': [*FIN, *FFOOT], 'foam': [CX + 10, CY + 8]}, out, indent=1)
        out.write('\n')


def whole(path, way=6, lid=1, ch=True):
    """All of her at rest, as the game hangs it."""
    im = Image.new('RGBA', (620, 420), (31, 80, 120, 255))
    x0, y0 = 310, 190
    def put(c, fx, fy, x, y):
        i = c.image(); im.alpha_composite(i, (round(x0 + x - fx), round(y0 + y - fy)))
    a = way * TAU16
    for off, side, size in () if ch else ((.95, 1, 1.3), (-.95, -1, 1.3), (2.3, 1, .8), (-2.3, -1, .8)):
        b = a + off
        w = int(round(b / TAU16)) % 16
        put(fin(w, side, size, .15), *FFOOT, np.cos(b) * RX * .98, np.sin(b) * RY * .98 + SKIRT)
    ch or put(tail(int(way + 8) % 16), *FFOOT, -np.cos(a) * RX, -np.sin(a) * RY + SKIRT)
    put(head(way, lid, ch, ch), *HFOOT, np.cos(a) * (RX + 52), np.sin(a) * (RY + 46) + SKIRT + 10 * ch)
    put(foam(0), CX + 10, CY + 8, 0, 0)
    put(shell(), CX, CY, 0, 0)
    t = things()
    for n, x, y in (('oak_a', 3, -4), ('oak_b', 6, -3), ('young_a', 1, -5), ('hut', -5, -3), ('oak_c', 8, -1), ('young_b', 5, -1), ('desk', -2, -1), ('bush_b', 9, 2), ('goat_0_side', 4, 5), ('goat_1_graze', -1, 5), ('goat_2_front', 6, 1), ('capstan_1', -6, 2), ('bush_a', -3, 6)):
        put(t[n], t[n].w // 2, t[n].h - 2, x * 16 + 8, y * 16 + 16)
    big(im, 2).convert('RGB').save(path)


if __name__ == '__main__':
    whole(sys.argv[1], *(json.loads(a) for a in sys.argv[2:])) if len(sys.argv) > 1 else main()

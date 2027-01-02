"""The top of the Ashen Mountain (maps-src/summit.txt), a texel a pixel of the map: the rock, the old kings' floor with its five rays, the pit that
glows; what the kings left standing on it, and the links of the chain. Run it to paint assets/summit/ground.png (and its _lit) and pack
assets/world/summit.png. What lies beyond is the title's painter's (tools/title/summit.py)."""
from things_village import *

WIDE, HIGH = 640, 480
FLOOR = (314, 304, 158, 97)   # the kings' floor: its middle, how wide, how deep
PIT = (566, 284, 58, 34)      # the crater
TOP = [(92, 268), (100, 240), (122, 220), (158, 207), (208, 199), (266, 194), (330, 192), (392, 194), (448, 198), (496, 206), (528, 214), (572, 216), (612, 232), (630, 262), (632, 300), (616, 338),
       (588, 364), (556, 386), (516, 402), (466, 415), (410, 424), (364, 430), (360, 480), (280, 480), (276, 430), (224, 424), (170, 411), (130, 390), (104, 358), (91, 318)]


def rough(pts, by, seed):
    """An edge the weather has been at: points between the points, each pushed about."""
    g, out = rng(seed), []
    for (x0, y0), (x1, y1) in zip(pts, pts[1:] + pts[:1]):
        n = max(1, int(np.hypot(x1 - x0, y1 - y0) // 9))
        for i in range(n):
            k = 0 if x0 in (360, 280) or y0 == 480 else by
            out.append((x0 + (x1 - x0) * i / n + (g.random() - .5) * k, y0 + (y1 - y0) * i / n + (g.random() - .5) * k))
    return out


def edge(m, dx, dy, deep=1):
    """What of `m` has nothing beside it that way."""
    return m & ~move(m, -dx * deep, -dy * deep)


def ground():
    h, w = HIGH, WIDE
    c = Cel(w, h)
    yy, xx = np.mgrid[0:h, 0:w]
    top = poly(h, w, rough(TOP, 7, 4))
    n1, n2, n3 = noise(h, w, 54, 11, 24), noise(h, w, 21, 12, 9), noise(h, w, 7, 13, 4)
    # its flanks, straight down into the cloud: pleats of rock, each with a side to the moon
    foot = np.where(top.any(axis=0), h - 1 - np.argmax(top[::-1], axis=0), -1)[None, :]
    down = yy - foot
    flank = (foot > 0) & (down > 0) & (down < 74) & (yy > 250)
    fold = np.sin(xx / 7.5 + 3.4 * noise(h, w, 40, 15, 60) + 2 * n2) + .7 * np.sin(xx / 3.4 + 5 * n1)
    c.fill(flank, 'basalt', np.clip(1.9 - (fold > .5) * 1. + (fold < -.55) * 1.1 - down * .018 + (n2 - .5) * 1.1, 0, 3))
    c.fill(flank & (down < 3), 'basalt', 1)
    # the rock itself, in broad worn steps
    v = n1 * .62 + n2 * .28 + n3 * .1 + (300 - yy) * .0004 - (xx - 300) * .0003
    step = np.where(v > .6, 4, np.where(v > .47, 3, 2))
    c.fill(top, 'basalt', step)
    for lo in (.6, .47):  # a step's edge: light along it, a line of shade under
        m = top & (v > lo)
        c.shade(edge(m, 0, 1) & (n3 > .36), 1)
        c.fill(move(edge(m, 0, 1), 0, 1) & top & ~m & (n3 > .3), 'basalt', 1)
    # the brink: a pale lip where the light strikes, a dark one where the ground ends
    c.fill(top & (edge(top, 0, -1) | edge(top, -1, 0)), 'basalt', 5)
    c.fill(top & edge(top, 0, 1), 'basalt', 4)
    c.fill(top & edge(top, 1, 0) & (xx > 400), 'basalt', 1)
    # snow in what shelter there is, to the left and along the brink
    drift = n2 * .5 + noise(h, w, 47, 17, 25) * .5 + np.clip((262 - xx) / 420, -.3, .26) + np.clip((226 - yy) / 210, -.16, .09)
    hot = np.hypot((xx - PIT[0]) / 1.5, yy - PIT[1])
    m = top & (drift > .6) & (hot > 128)
    c.fill(m, 'snow', np.where(drift > .74, 4, 3))
    c.fill(m & (edge(m, 0, -1) | edge(m, -1, 0)), 'snow', 5)
    c.fill(m & edge(m, 0, 1), 'snow', 2)
    c.fill(move(edge(m, 0, 1), 0, 1) & top & ~m, 'basalt', 1)
    floor(c, top, xx, yy, n1, n2, n3)
    stair(c, xx, yy, n3)
    pit(c, top, xx, yy, n1, n2, n3)
    return c


def floor(c, top, xx, yy, n1, n2, n3):
    """What the old kings laid: a round floor of grey slabs, a ring let into it that was gold, five rays (one for each of the Five,
    though nobody has told them). A third of it has gone back to the mountain."""
    cx, cy, rx, ry = FLOOR
    u, v = (xx - cx) / rx, (yy - cy) / ry
    q, a = np.hypot(u, v), np.degrees(np.arctan2(v, u)) % 360
    gone = n1 * .5 + n2 * .5 + .22 * np.clip((xx - 380) / 120, 0, 1) + .3 * np.clip(q - .82, 0, 1) - .5 * np.clip(.5 - q, 0, .5)
    whole = top & (q < 1) & (gone < .69)
    c.fill(move(whole, 1, 2) & ~whole & top, 'basalt', 1)
    belts = [(0, .2, 30), (.2, .42, 24), (.42, .6, 18), (.66, .82, 12), (.82, 1.01, 9)]
    g = rng(21)
    joint = np.zeros(whole.shape, bool)
    for i, (r0, r1, wide) in enumerate(belts):
        belt = whole & (q >= r0) & (q < r1)
        turn = i * 7 % wide
        slab = ((a + turn) // wide).astype(int) % int(360 / wide)
        tone = g.choice([2, 3, 3, 3, 4], 400)[slab + i * 40]
        c.fill(belt, 'keep', tone)
        along = (a + turn) % wide
        thin = np.degrees(1.1 / np.maximum(4, q * np.hypot(rx * np.sin(np.radians(a)), ry * np.cos(np.radians(a)))))
        joint |= belt & (along < thin)
        joint |= belt & (np.abs(q - r0) < .0075) & (r0 > 0)
        # a slab's own worn edge, towards the light
        c.shade(belt & ~joint & (along > wide - thin * 1.6) & (n3 > .45), 1)
    # the ring that was gold
    ring = whole & (q >= .6) & (q < .66)
    c.fill(ring, 'keep', 1)
    left = ring & (np.abs(q - .63) < .018) & (n2 > .34)
    c.fill(left, 'oldgold', np.where(n3 > .6, 4, np.where(yy < cy, 3, 2)))
    # five rays, darker, edged with the same
    for k in range(5):
        off = (a - (270 + 72 * k) + 180) % 360 - 180
        half = 15 * np.clip((.6 - q) / .44, 0, 1)
        ray = whole & (q > .2) & (q < .585) & (np.abs(off) < half)
        rim = ray & ~(move(ray, 1, 0) & move(ray, -1, 0) & move(ray, 0, 1) & move(ray, 0, -1))
        c.fill(ray, 'regal', np.where(off * (1 if 90 < a.mean() else -1) < 0, 2, 3))
        c.fill(rim, 'oldgold', np.where(n2 > .5, 3, 2))
    boss = whole & (q < .2)
    c.fill(boss, 'keep', np.where(u + v < -.06, 5, 4))
    c.fill(joint, 'keep', 1)
    c.fill(boss & (q > .17), 'oldgold', np.where(u + v < 0, 3, 2))
    # cracks across it, and the kerb
    kerb = whole & (q > .955)
    c.fill(kerb & (u + v * 1.2 < 0), 'keep', 5)
    c.fill(kerb & (u + v * 1.2 >= 0), 'keep', 2)
    c.fill(edge(whole, 0, 1), 'keep', 1)
    c.shade(whole & (n1 * .6 + n2 * .4 > .6), -1)
    for pts in (((236, 232), (262, 262), (258, 290), (286, 322), (282, 352)), ((420, 250), (398, 276), (404, 300), (376, 330), (384, 366)), ((196, 330), (222, 338), (240, 360), (268, 368))):
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            n = int(max(abs(x1 - x0), abs(y1 - y0)))
            for i in range(n):
                x, y = round(x0 + (x1 - x0) * i / n + 2 * np.sin(i / 2.4 + x0)), round(y0 + (y1 - y0) * i / n)
                if whole[y, x]:
                    c.dot(x, y, C('basalt', 0)); c.dot(x + 1, y, C('keep', 4) if whole[y, x + 1] else c.c[y, x + 1])


def stair(c, xx, yy, n3):
    """The way up: broad steps, worn in the middle by everybody who ever came to ask for something."""
    for i, y in enumerate(range(418, 480, 8)):
        half = 34 + i // 2
        for x in range(320 - half, 320 + half):
            dip = round(1.6 * max(0, 1 - ((x - 320) / (half * .8)) ** 2))
            chip = n3[y, x] > .8 and abs(x - 320) > half - 12
            for k in range(8):
                if y + k + dip < 480:
                    c.dot(x, y + k + dip, C('keep', (5 if k == 0 else 4 if k < 4 else 1 if k == 7 else 2) - chip))
        for s in (-1, 1):
            x = 320 + s * half - (s > 0)
            for k in range(8):
                if y + k < 480:
                    c.dot(x, y + k, C('keep', 1))


def pit(c, top, xx, yy, n1, n2, n3):
    """The crater: a lip of broken rock, the far wall lit from below, and what the mountain keeps down there."""
    px, py, rx, ry = PIT
    wob = .1 * np.sin(5 * np.arctan2((yy - py) / ry, (xx - px) / rx) + 1) + .22 * (n2 - .5)
    q = np.hypot((xx - px) / rx, (yy - py) / ry) + wob
    lip, hole = top & (q < 1.34) & (q >= 1), (q < 1)
    # the ground round it has been too hot for too long
    c.fill(top & (q < 1.9 + n1 * .5) & (q >= 1.34), 'cinder', np.clip(1.4 + (q - 1.3) * 1.3 + (n2 - .5) * 1.4, 1, 3))
    c.fill(lip, 'cinder', np.clip(2.1 + (n2 - .5) * 2.4 + (yy < py) * .5 - (xx > px) * .5, 1, 4))
    c.fill(lip & edge(lip, 0, -1), 'cinder', 4)
    c.fill(hole, 'ember', 0)
    wall = hole & (yy < py + 8)
    deep = (yy - (py - ry)) / ry
    c.fill(wall, 'ember', np.clip(deep * 2.5 + .3 + np.sin(xx / 4.2 + 4 * n2) * .7, 0, 4))
    lake = ellipse(c.h, c.w, px, py + 11, rx * .8, ry * .56) & hole
    crust = noise(c.h, c.w, 13, 31, 6)
    c.fill(lake, 'flame', np.where(crust > .6, 1, np.where(crust > .36, 2, 3)))
    c.fill(lake & (crust > .68), 'ember', 2)
    c.fill(lake & (np.abs(crust - .5) < .022), 'flame', 4)
    near = hole & ~lake & (yy >= py + 8)
    c.fill(near, 'ember', np.clip(3 - (yy - py - 8) * .16, 0, 3))
    c.fill(hole & edge(hole, 0, 1), 'cinder', 1)
    c.fill(lip & (move(hole, 0, -1) | move(hole, 1, 0) | move(hole, -1, 0)) & (yy < py), 'ember', 4)
    shine = lake | (wall & (deep > .45))
    # the cracks that run from it across the top, alight at their root
    g = rng(44)
    for way, long in ((178, 128), (160, 92), (203, 150), (226, 96), (143, 64), (122, 52)):
        x, y, t = px + rx * 1.16 * np.cos(np.radians(way)), py + ry * 1.16 * np.sin(np.radians(way)), np.radians(way)
        for i in range(long):
            t += (g.random() - .5) * .5 + (np.radians(way) - t) * .1
            x, y = x + np.cos(t), y + np.sin(t) * .7
            a, b, fade = int(x), int(y), i / long
            if not (0 < a < c.w - 1 and 0 < b < c.h - 1 and top[b, a]):
                break
            if fade < .72:
                for dx, dy in ((0, 0), (0, 1)) if fade < .34 else ((0, 0),):
                    c.dot(a + dx, b + dy, C('flame' if fade < .5 else 'ember', (2 if fade < .25 else 1) if fade < .5 else 3)); shine[b + dy, a + dx] = True
                c.dot(a, b - 1, C('basalt', 0))
            else:
                c.dot(a, b, C('basalt', 0))
    c.glow = np.where(shine, c.c, -1)


K, G = 'keep', 'oldgold'


def face(c, pts, ramp, tone):
    m = poly(c.h, c.w, pts)
    c.fill(m, ramp, tone)
    return m


def hoop(c, cx, cy, r, thick=1.6, squash=1., open_=False):
    """An iron ring, standing."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    d = np.hypot(xx - cx, (yy - cy) / squash)
    m = np.abs(d - r) < thick
    if open_:
        m &= ~((xx > cx + r * .2) & (yy < cy - r * .1))
    c.fill(m, 'iron', np.select([(xx - cx) + (yy - cy) < -r * .5, (xx - cx) + (yy - cy) < r * .5], [4, 2], 1))
    c.fill((d <= r - thick) & ~m, K, 1)
    c.fill(grow(m) & ~m & c.a, 'ink', 0)


def throne(broken=False):
    """Too big for any of them. It has its back to whoever comes: they sat here to look at what was theirs, and one day it was
    only the looking that was left. What is bolted to its foot is of the same age."""
    c, yy, xx = canvas(72, 96)
    # two steps
    for x0, y0, x1, y1 in ((3, 82, 67, 92), (8, 73, 62, 82)):
        c.rect(x0, y0, x1, y1, C(K, 2)); c.rect(x0, y0, x1, y0 + 2, C(K, 4)); c.rect(x0, y0, x1, y0, C(K, 5)); c.rect(x1 - 5, y0 + 3, x1, y1, C(K, 1)); c.rect(x0, y1, x1, y1, C(K, 1))
    for x, y0, y1 in ((20, 85, 91), (47, 85, 91), (33, 76, 81)):
        c.rect(x, y0, x, y1, C(K, 1)); c.rect(x + 1, y0, x + 1, y1, C(K, 3))
    # its arms, seen past it, and the back with one horn of its crown gone
    face(c, [(9, 73), (9, 47), (12, 44), (18, 44), (18, 73)], K, 2); c.rect(9, 46, 11, 72, C(K, 4)); c.rect(9, 44, 17, 45, C(K, 5))
    face(c, [(52, 73), (52, 48), (60, 48), (60, 73)], K, 1); c.rect(52, 47, 60, 48, C(K, 3))
    back = face(c, [(15, 73), (15, 24), (17, 14), (21, 3), (26, 12), (29, 19), (35, 15), (38, 22), (42, 20), (44, 31), (48, 34), (51, 44), (54, 47), (54, 73)], K, 3)
    c.fill(back & ~move(back, 2, 1), K, 5); c.fill(back & ~move(back, -3, 0), K, 1); c.fill(back & ~move(back, -3, 0) & (yy < 50) & (xx > 34), K, 2)
    c.fill(back & (yy > 69), K, 2)
    panel = poly(c.h, c.w, [(21, 67), (21, 30), (24, 24), (32, 24), (39, 31), (46, 42), (47, 67)])
    c.fill(panel, K, 2); c.fill(panel & ~move(panel, 1, 1), K, 1); c.fill(panel & ~move(panel, -1, -1), K, 4)
    # the same ring as the floor's, or what the frost has left of it
    d = np.hypot(xx - 33, yy - 50)
    c.fill((d > 7.4) & (d < 10.4) & panel & (np.abs(xx - yy + 26) > 2), G, np.where(xx + yy < 80, 4, np.where(xx + yy < 88, 3, 2)))
    for pts in ([(40, 23), (38, 30), (41, 36), (39, 43)], [(28, 20), (27, 26), (30, 30)], [(50, 46), (47, 52), (50, 60), (48, 68)]):
        for p, q in zip(pts, pts[1:]):
            c.line(*p, *q, C(K, 0))
    snowy(c, [(23, 29, 14, 2), (9, 17, 43, 3), (3, 15, 81, 3), (8, 15, 72, 2)])
    # the plate at its foot, and the ring
    c.rect(36, 74, 52, 84, C('iron', 1)); c.rect(36, 74, 52, 75, C('iron', 3)); c.rect(36, 84, 52, 84, C('iron', 0))
    for x, y in ((38, 77), (50, 77), (38, 82), (50, 82)):
        c.dot(x, y, C('rust', 4)); c.dot(x, y + 1, C('rust', 1))
    hoop(c, 44, 84, 7, 1.7, open_=broken)
    ink(c)
    return done(c, 35, ring=[44, 88])


def snowy(c, caps):
    """Snow on a ledge: [from, to, the ledge's row, how deep]."""
    for x0, x1, y, deep in caps:
        for x in range(x0, x1 + 1):
            u = (2 * (x - x0) / max(1, x1 - x0) - 1)
            up = round(deep * max(0, 1 - abs(u) ** 3)); drip = (x * 7 // 3) % 3 == 0
            for y_ in range(y - up, y + 1 + drip):
                c.dot(x, y_, C('snow', 5 if y_ <= y - up + 1 and u < .5 else 4 if u < .6 else 3))


def winch(broken=False):
    """The windlass: it let the chain out, a link a year, and nobody ever wound it in."""
    c, yy, xx = canvas(92, 74)
    c.rect(5, 60, 84, 70, C(K, 2)); c.rect(5, 60, 84, 62, C(K, 4)); c.rect(5, 60, 84, 60, C(K, 5)); c.rect(5, 70, 84, 70, C(K, 1)); c.rect(78, 63, 84, 70, C(K, 1))
    for x in (26, 52, 68):
        c.rect(x, 63, x, 69, C(K, 1)); c.rect(x + 1, 63, x + 1, 69, C(K, 3))
    def frame(n, x):
        for dx in (-11, 11):
            leg = poly(n.h, n.w, [(x - 2, 17), (x + 3, 17), (x + dx + 4, 62), (x + dx - 3, 62)])
            n.fill(leg, 'oak', 3); n.fill(leg & ~move(leg, 1, 0), 'oak', 4); n.fill(leg & ~move(leg, -2, 0), 'oak', 1)
        n.rect(x - 9, 46, x + 10, 49, C('oak', 2)); n.rect(x - 9, 46, x + 10, 46, C('oak', 4))
        n.rect(x - 4, 14, x + 5, 22, C('iron', 1)); n.rect(x - 4, 14, x + 5, 15, C('iron', 3)); n.dot(x - 2, 18, C('rust', 4)); n.dot(x + 3, 18, C('rust', 4))
    lay(c, frame, 69)
    def barrel(n):
        r = 9 if broken else 13
        y0 = 31
        body = (np.abs(yy - y0) <= r) & (xx >= 22) & (xx <= 68)
        if broken:
            n.fill(body, 'oak', np.select([yy - y0 < -5, yy - y0 < 1, yy - y0 < 5], [4, 3, 2], 1))
            for y in range(y0 - 7, y0 + 9, 4):
                n.rect(22, y, 68, y, C('oak', 1))
        else:  # the chain on it, turn beside turn
            light = np.select([yy - y0 < -8, yy - y0 < -2, yy - y0 < 5], [4, 3, 2], 1)
            turn = (xx + (yy - y0) // 5) % 8
            link = ((yy - y0 + r) // 1 + (xx + (yy - y0) // 5) // 8 * 3) % 9
            n.fill(body, 'iron', np.maximum(0, light - (turn >= 6) * 3 - ((turn > 1) & (turn < 4) & (link > 2) & (link < 7)) * 2))
            n.fill(body & (turn == 0), 'iron', light)
    lay(c, barrel)
    def wheel(n):  # the ratchet, its teeth one way
        q, a = np.hypot(xx - 19, yy - 31), np.degrees(np.arctan2(yy - 31, xx - 19)) % 30
        m = q < 14.4 + 3 * (a / 30)
        n.fill(m, 'iron', np.where((xx - 19) + (yy - 31) < -8, 4, np.where((xx - 19) + (yy - 31) < 9, 2, 1)))
        n.fill((q < 11) & (q > 5), 'rust', np.where((xx - 19) + (yy - 31) < 0, 2, 1)); n.fill(np.abs(q - 5) < .9, 'iron', 3); n.fill(q < 2.2, 'iron', 0)
        for k in range(5):
            t = np.radians(72 * k + 20)
            for i in range(5, 12):
                n.dot(19 + i * np.cos(t), 31 + i * np.sin(t), C('iron', 3)); n.dot(20 + i * np.cos(t), 31 + i * np.sin(t), C('iron', 1))
    lay(c, frame, 24); lay(c, wheel)
    rod(c, [(69, 20), (80, 20), (80, 34)], 1.5, 'iron', 2)
    snowy(c, [(21, 28, 13, 2), (5, 14, 59, 2)])
    # where the chain goes out, low before it
    hoop(c, 44, 60, 6.4, 1.7, open_=broken)
    ink(c)
    return done(c, 45, ring=[44, 64])


def ringstone(broken=False):
    """The third: a block of the mountain itself, squared on three sides, the ring let into the top of it."""
    c, yy, xx = canvas(64, 62)
    top = poly(c.h, c.w, [(8, 30), (15, 20), (28, 16), (43, 17), (53, 23), (57, 31), (40, 36), (20, 35)])
    front = poly(c.h, c.w, [(8, 30), (20, 35), (40, 36), (57, 31), (58, 52), (50, 57), (14, 57), (6, 51)])
    n = noise(c.h, c.w, 9, 6, 5)
    c.fill(front, K, np.where(xx < 20, 3, np.where(xx < 44, 2, 1))); c.fill(top, K, 4); c.fill(top & (n > .62), K, 3); c.fill(top & ~move(top, 1, 1), K, 5)
    c.fill(front & (move(top, 0, 1)) & ~top, K, 4); c.fill(front & (yy > 53), K, 1)
    for x in (20, 41):
        c.line(x, 36, x + 1, 56, C(K, 1))
    band = front & (np.abs(yy - 44 - np.clip(7 - np.abs(xx - 31) * .42, 0, 4)) < 1.6)
    c.fill(band, G, np.where(xx < 20, 4, np.where(xx < 42, 3, 1))); c.fill(move(band, 0, 1) & front & ~band, K, 0)
    c.fill(ellipse(c.h, c.w, 32, 24, 9, 4), 'iron', 1); c.fill(ellipse(c.h, c.w, 32, 23, 9, 4), 'iron', np.where(xx < 30, 3, 2))
    for x, y in ((26, 23), (38, 23)):
        c.dot(x, y, C('rust', 4)); c.dot(x, y + 1, C('rust', 1))
    if broken:  # it gave, not the chain
        split = poly(c.h, c.w, [(30, 14), (36, 14), (33, 24), (37, 32), (33, 43), (37, 58), (30, 58), (28, 44), (31, 32), (27, 23)])
        c.c = np.where(split, -1, c.c); edge_ = grow(split) & c.a; c.fill(edge_, K, 5); c.fill(edge_ & (xx < 32), K, 0)
    snowy(c, [(9, 19, 24, 3)])
    hoop(c, 32, 15, 7.4, 1.8, open_=broken)
    ink(c)
    return done(c, 32, ring=[32, 9])


def pillar(high, seed, top=True):
    """One of twelve."""
    c, yy, xx = canvas(34, high + 22)
    foot = high + 16
    c.rect(4, foot - 6, 29, foot, C(K, 2)); c.rect(4, foot - 6, 29, foot - 5, C(K, 4)); c.rect(25, foot - 4, 29, foot, C(K, 1)); c.rect(4, foot, 29, foot, C(K, 1))
    g = rng(seed)
    for x in range(8, 26):
        f = (x - 8) / 17
        cut = foot - high + int(6 * abs(np.sin(x * .8 + seed))) + int((x - 8) * .5)
        t = 4 if f < .18 else 3 if f < .5 else 2 if f < .8 else 1
        for y in range(cut, foot - 6):
            c.dot(x, y, C(K, 5 if y < cut + 1 else t - (x % 4 == 3) - (0 if (y - foot) % 19 else 1)))
    for _ in range(high // 22):
        x, y = int(g.integers(10, 20)), int(g.integers(foot - high + 9, foot - 12))
        c.line(x, y, x + 3, y + 5, C(K, 1)); c.line(x + 3, y + 5, x + 1, y + 9, C(K, 1))
    c.rect(8, foot - 9, 25, foot - 7, C(G, 2)); c.rect(8, foot - 9, 15, foot - 9, C(G, 4))
    snowy(c, [(8, 16, foot - high + 4, 3), (4, 9, foot - 6, 2)])
    ink(c)
    return done(c, 17)


def drum_():
    """A length of another, where it rolled to."""
    c, yy, xx = canvas(48, 30)
    body = poly(c.h, c.w, [(10, 6), (38, 9), (38, 25), (10, 23)])
    c.fill(body, K, np.select([yy < 10, yy < 15, yy < 20], [4, 3, 2], 1))
    for y in (11, 15, 19):
        c.line(12, y - 1, 38, y + 1, C(K, 1))
    end = ellipse(c.h, c.w, 10.5, 14.5, 5.6, 8.6)
    c.fill(end, K, np.where(xx + yy < 22, 4, 3)); c.fill(ellipse(c.h, c.w, 10.5, 14.5, 2, 3), K, 1); c.fill(end & ~move(end, -1, 0), K, 2)
    snowy(c, [(15, 31, 8, 3)])
    ink(c)
    return done(c, 24)


def bowl_():
    """A fire bowl. They kept one burning for each of them; then they were too few to carry the wood up."""
    c, yy, xx = canvas(30, 36)
    c.rect(8, 28, 21, 31, C(K, 2)); c.rect(8, 28, 21, 28, C(K, 4)); c.rect(12, 17, 17, 28, C(K, 2)); c.rect(12, 17, 13, 28, C(K, 4)); c.rect(17, 17, 17, 28, C(K, 1))
    cup = poly(c.h, c.w, [(3, 7), (26, 7), (23, 14), (18, 18), (11, 18), (6, 14)])
    c.fill(cup, K, np.where(xx < 9, 4, np.where(xx < 19, 3, 1))); c.fill(ellipse(c.h, c.w, 14.5, 7, 12, 3), K, 5); c.fill(ellipse(c.h, c.w, 14.5, 7.4, 10, 2), K, 0)
    c.rect(6, 12, 22, 12, C(G, 3)); c.rect(16, 12, 22, 12, C(G, 1))
    ink(c)
    return done(c, 15, fire=[14, 7])


def crag(w, h, seed, white=True):
    """The last of the mountain, standing up past the brink: one broken mass, each of its peaks with a side to the moon."""
    c, yy, xx = canvas(w + 8, h + 8)
    g, foot = rng(seed), h + 4
    n = max(2, w // 17)
    peaks = [(5 + (i + .5) * w / n + g.integers(-3, 4), h * (1 - .62 * abs((i + .5) / n - .42 + (g.random() - .5) * .3) * 2)) for i in range(n)]
    line = [(4, foot)]
    for i, (x, tall) in enumerate(peaks):
        if i:
            px, pt = peaks[i - 1]
            line.append(((px + x) / 2 + g.integers(-2, 3), foot - min(pt, tall) * (.52 + .2 * g.random())))
        line += [(x - w / n * .22, foot - tall * .8), (x - 1, foot - tall), (x + 1.5, foot - tall * .97), (x + w / n * .18, foot - tall * .7)]
    m = poly(c.h, c.w, rough(line + [(w + 4, foot)], 2.4, seed)[:-1] + [(w + 4, foot), (4, foot)]) & (yy <= foot)
    n2 = noise(c.h, c.w, 7, seed + 1, 9)
    tone, best = np.full(m.shape, 2.), np.full(m.shape, 99.)
    for i, (x, tall) in enumerate(peaks):
        ridge = x + (foot - tall - yy) * (-.16 + .1 * i) + 3 * np.sin(yy / 6. + i * 2) * np.clip((yy - foot + tall) / 14, 0, 1)
        d = xx - ridge
        here = np.abs(d) < best
        best = np.where(here, np.abs(d), best)
        tone = np.where(here, np.select([d < -6, d < 0, d < 5], [3, 4, 1], 2), tone)
    tone = tone - (np.abs(n2 - .5) < .05) + (n2 > .74) - ((yy > foot - 5) * 1)
    c.fill(m, 'basalt', np.clip(tone, 0, 4))
    c.fill(m & ~move(m, 1, 1), 'basalt', 5)
    if white:
        up = (m & ~move(m, 2, 5)) | (m & (tone >= 3) & (n2 > .6) & (yy < foot - h * .3))
        c.fill(up & (yy < foot - h * .2), 'snow', np.where(tone >= 3, 5, 3))
    ink(c)
    return done(c, (w + 8) // 2)


def links():
    """The chain's own: a link seen flat, then one seen on its edge, every sixteenth of a half turn. Each leads on to the next."""
    out = []
    for flat in (True, False):
        for i in range(16):
            c, yy, xx = canvas(17, 17)
            t = np.pi * i / 16
            u, v = (xx - 8) * np.cos(t) + (yy - 8) * np.sin(t), -(xx - 8) * np.sin(t) + (yy - 8) * np.cos(t)
            if flat:
                d = np.hypot(np.maximum(0, np.abs(u) - 2.6), v)
                m = np.abs(d - 2.9) < 1.15
            else:
                m = (np.abs(u) < 5.4) & (np.abs(v) < 1.35)
            side = (xx - 8) * .5 + (yy - 8)
            c.fill(m, 'iron', np.select([side < -1.6, side < 1.8], [4, 3], 1))
            if not flat:
                c.fill(m & (np.abs(u) < 1.4), 'rust', 2)
            ink(c)
            out.append(c)
    return out, {'foot': [8, 16]}


def family():
    return {'throne': throne(), 'throne_off': throne(True), 'winch': winch(), 'winch_off': winch(True), 'ringstone': ringstone(), 'ringstone_off': ringstone(True),
            'pillar_1': pillar(66, 1), 'pillar_2': pillar(40, 5), 'pillar_3': pillar(22, 9), 'drum': drum_(), 'bowl': bowl_(),
            'crag_1': crag(56, 62, 3), 'crag_2': crag(44, 40, 8), 'crag_3': crag(30, 26, 21), 'link': links()}


def collars():
    """Where the chain hangs from his collar in every frame he has (bosses.py), from the middle of his feet: a row a facing."""
    import bosses
    said, rows = [], []
    bosses.chain = lambda clay, at, *a, **k: said.append(clay.see(at))
    for away in (0, 1):
        rows.append([])
        for anim, n, _ in bosses.COLUMNS:
            for i in range(n):
                _, pose, (w, h), foot, yaws, _, _ = bosses.KINDS['fafnyr']
                clay = bosses.Clay(w, h, (foot[0] - 1, foot[1] - 2), yaws[away])
                bosses.dragon(clay, away, **pose(anim, i, away))
                x, y, _ = said.pop()
                rows[-1].append([round(float(x)) - foot[0], round(float(y)) - foot[1]])
    return rows


if __name__ == '__main__':
    import json
    out = os.path.normpath(os.path.join(WORLD, '..', 'summit'))
    os.makedirs(out, exist_ok=True)
    save(ground(), os.path.join(out, 'ground'))
    pack('summit', family())
    with open(os.path.join(out, 'collar.json'), 'w', encoding='utf-8') as told:
        told.write(json.dumps(collars(), separators=(',', ':')) + '\n')

"""What one stops for between two places: Blackiron's pump, the Frostgate's own gate, a mill that burnt, the fen's lantern tree, a spring."""
import trees
from places_matter import *
from places_snow_road import drift
from places_walls import planks, stones
from places_ways import arch, crust, tuft

SPIRAL = ['..aaaa..', '.a....a.', 'a..aa..a', 'a.a..a.a', 'a.a.aa.a', 'a..a..a.', '.a....a.', '..aaaa..']
DAW = ['.jj....', 'yJjj...', '.jjjj..', '.ijjjj.', '..iijjj', '..k.k..']


def tapered(c, cx, half0, half1, y0, y1, lean=0.):
    """A tower's side: `half1` wide at its foot, `half0` at its head."""
    yy, xx = M.grid_of(c)
    f = np.clip((yy - y0) / (y1 - y0), 0, 1)
    return (np.abs(xx - cx - lean * (1 - f)) <= np.round(half0 + (half1 - half0) * f)) & (yy >= y0) & (yy <= y1)


def rounded(c, m):
    """What turns away from the light, on a round wall."""
    for y in np.nonzero(m.any(1))[0]:
        xs = np.nonzero(m[y])[0]
        x0, wide = xs[0], max(1, xs[-1] - xs[0])
        for x in xs:
            f = (x - x0) / wide
            by = 1 if f < .14 else 0 if f < .56 else -1 if f < .84 else -2
            c.c[y, x] = shift(c.c[y, x], by)


def pump(beat):
    """An engine house on its flooded pit. It has not stopped in thirty years, and nobody dares to ask it to."""
    c, yy, xx = canvas(126, 134)
    g, tilt = 110, 11 * np.sin(beat / 8 * 2 * np.pi)
    m = tapered(c, 25, 4.6, 8.4, 14, g)                                          # its stack: stone, then brick where the money ran out
    stones(c, 12, 14, 38, g, 5, [5] * 20, 2, .4, (4, 8), m)
    brick = m & (yy < 52)
    c.fill(brick, 'rust', np.where(yy % 4 == 0, 1, np.where((xx + (yy // 4 % 2) * 3) % 6 == 0, 1, 2 + ((xx * 7 + yy // 4 * 13) % 11 == 0))))
    rounded(c, m)
    for y, w, t in ((12, 6, 3), (13, 6, 2), (17, 5, 3), (51, 6, 3), (52, 6, 1)):
        c.rect(25 - w, y, 25 + w, y, C(S, t)); c.rect(25 + w - 2, y, 25 + w, y, C(S, max(0, t - 2)))
    c.fill((yy < 24) & c.a & (noise(c.h, c.w, 3, 4) > .5), 'char', 1)
    ink(c)
    house = Cel(c.w, c.h)
    x0, x1, top, cx = 26, 66, 58, 46
    wall = ((xx >= x0) & (xx <= x1) & (yy >= top) & (yy <= g)) | poly(c.h, c.w, [(x0, top), (cx, top - 20), (x1, top)])
    stones(house, x0, top - 20, x1, g, 23, [7, 6, 7, 6, 7, 6, 7, 6, 7, 6, 7, 6, 7], 3, .4, (7, 13), wall)
    house.shade(wall & (xx > x1 - 5), -1); house.shade(wall & (yy > g - 4), -1); house.shade(wall & (yy < top) & (yy > 0) & (xx > cx), -1)
    for x in (x0, x1 - 3):                                                            # quoins
        for k, y in enumerate(range(top + 2, g - 3, 8)):
            house.rect(x, y, x + 3 + (k % 2) * 2 * (1 if x == x0 else 0), y + 4, C(S, 4 if x == x0 else 3)); house.rect(x, y + 5, x + 3, y + 5, C(S, 1))
    for cy0, cy1, half, lit in ((top - 11, top - 3, 3, False), (top + 7, top + 20, 5, True)):
        hole = arch(house, cx, half, cy0, cy0 + half + 1, cy1)
        house.fill(grow(grow(hole)) & ~hole, S, np.where((xx < cx) | (yy < cy0 + 2), 5, 2)); house.fill(hole, 'ink', 0)
        if lit:                                                                       # the fire under the boiler, seen through its panes
            for y, x in zip(*np.nonzero(hole)):
                if (x - cx) % 5 != 0 and (y - cy0) % 6 != 5:
                    t = 3 if y > cy1 - 7 else 2 if y > cy1 - 13 else 1
                    house.map(x, y, ['q'], {'q': (C('flame', max(0, t - 1)), C('flame', t))})
        house.rect(cx - half - 2, cy1 + 1, cx + half + 2, cy1 + 1, C(S, 5)); house.rect(cx - half - 1, cy1 + 2, cx + half + 2, cy1 + 2, C(S, 1))
    door = arch(house, cx, 7.6, g - 25, g - 17, g)
    house.fill(grow(grow(door)) & ~door & (yy <= g), S, np.where(xx < cx, 5, 2)); planks(house, door, cx, 4, 1)
    for y in (g - 17, g - 6):
        house.rect(cx - 7, y, cx + 7, y, C('blackiron', 3)); house.rect(cx - 7, y + 1, cx + 7, y + 1, C('blackiron', 1))
    house.dot(cx + 4, g - 11, C(S, 5))
    for s in (-1, 1):                                                                 # slates, a few gone
        for i in range(25):
            x, y = cx + s * i, top - 24 + i
            if not (s > 0 and i in (13, 14, 19)):
                house.rect(x - (s < 0), y, x + (s > 0), y + 3, C('slate', (4 if s < 0 else 2) - (i % 4 == 3)))
                house.dot(x, y + 4, C('slate', 0))
    house.rect(cx - 2, top - 26, cx + 2, top - 24, C('slate', 4)); house.rect(cx + 1, top - 26, cx + 2, top - 24, C('slate', 2))
    M.leafy(house, [(29, 86, 3, 13), (27, 93, 3, 13), (29, 100, 3.4, 15), (33, 105, 3, 12)], 6, (2, 3, 4), ramp='moss')
    recode(house, S, 'ash')
    house.rect(x1 - 7, top - 1, x1 + 1, top + 12, INK)                                 # the slot the beam rocks in
    house.rect(x1 - 9, top - 2, x1 - 8, top + 13, C('oak', 4)); house.rect(x1 - 9, top - 4, x1 + 2, top - 2, C('oak', 3)); house.rect(x1 - 9, top + 13, x1 + 2, top + 15, C('oak', 3))
    ink(house); c.put(house, 0, 0)
    # The bob: an iron beam on the front wall, its far end in the dark, its near one down the shaft.
    px, py, a = x1 - 1, top + 6, np.radians(tilt)
    ex, ey = px + 34 * np.cos(a), py + 34 * np.sin(a)
    collar = Cel(c.w, c.h)
    for x in (84, 112):                                                               # the timber over the shaft
        post(collar, x, g - 46, g, (4, 3, 1), 'oak')
    plank(collar, 81, g - 48, 118, g - 45, 3, 'oak')
    collar.line(87, g - 34, 96, g - 45, C('oak', 2)); collar.line(111, g - 34, 103, g - 45, C('oak', 2))
    ink(collar); c.put(collar, 0, 0)
    lay(c, lambda n: iron(n, (np.abs(xx - ex) <= 1) & (yy >= ey) & (yy < g - 8), 3, 3, .72))
    def bob(n):
        u, v = (xx - px) * np.cos(a) + (yy - py) * np.sin(a), (yy - py) * np.cos(a) - (xx - px) * np.sin(a)
        beam = (u > -5) & (u < 33) & (np.abs(v) <= 4.8 - np.abs(u) * .06)
        iron(n, beam | ((np.hypot(u - 31, v) < 6.2) & (u > 29)), 8, 2, .74)
        n.shade(beam & (np.abs(v) < 1.3) & (u > 3) & (u < 28), 1)
        n.fill(np.hypot(xx - px, yy - py) < 3.2, 'blackiron', 3); n.fill(np.hypot(xx - px + .6, yy - py + .6) < 1.5, 'silver', 3)
    lay(c, bob)
    pit = Cel(c.w, c.h)                                                               # the shaft's collar, and the launder the water leaves by
    for k, y in enumerate((g - 11, g - 7, g - 3)):
        plank(pit, 80, y, 116, y + 3, 3 - (k == 2), 'oak')
    for x in (82, 97, 112):
        post(pit, x, g - 13, g, (4, 3, 1), 'oak')
    ink(pit); c.put(pit, 0, 0)
    ink(c)
    return c


def frost_gate(side):
    """What the pass is named after. Older than the kings, and it still has not said who it was meant to keep out."""
    c, yy, xx = canvas(150, 122)
    g, stone = 92, 'slate'

    def pillar(n, cx, seed, top, lean):
        m = tapered(n, cx, 13, 16, top, g, lean)
        stones(n, cx - 18, top, cx + 18, g, seed, [17, 15, 19, 16, 18], 3, .35, (15, 26), m)
        recode(n, S, stone)
        n.shade(m & ~move(m, 2, 0), 1); n.shade(m & ~move(m, -4, 0), -1); n.shade(m & ~move(m, -2, 0), -1); n.shade(m & (yy > g - 6), -1)
        return m
    left, right = Cel(c.w, c.h), Cel(c.w, c.h)
    a, b = pillar(left, 30, 3, 34, 1), pillar(right, 110, 12, 36, -2)
    for n, x, y in ((left, 27, 58), (right, 105, 62)):                                # the sign the standing stones have
        n.map(x + 1, y + 1, SPIRAL, {'a': C(stone, 1)}); n.map(x, y, SPIRAL, {'a': (C('ice', 3), C('blue', 3))})
    for n, m, seed in ((left, a, 5), (right, b, 9)):                                  # frost in the lee
        k = noise(c.h, c.w, 6, seed)
        n.fill(m & (k > .68) & (yy > 44) & (np.hypot(xx - (31 if n is left else 109), yy - (62 if n is left else 66)) > 9), 'ice', np.where(k > .76, 4, 3))
    ink(left); ink(right)
    top = Cel(c.w, c.h)                                                               # the lintel, broken in two and leaning on itself
    for pts, seed in (([(8, 16), (74, 18), (80, 27), (72, 38), (10, 36)], 21), ([(78, 19), (132, 14), (135, 33), (76, 39), (83, 28)], 34)):
        q = Cel(c.w, c.h)
        m = poly(c.h, c.w, pts)
        stones(q, 6, 12, 136, 40, seed, [27], 3, .3, (60, 90), m)
        recode(q, S, stone)
        q.shade(m & ~move(m, 0, 2), 1); q.shade(m & ~move(m, 0, -4), -1); q.shade(m & ~move(m, 0, -2), -1)
        band = m & (np.abs(yy - 27 + (xx > 76) * (xx - 76) * .06) < 3.4)
        d = np.abs(xx % 12 - 5.5) + np.abs(yy - 27 + np.round((xx > 76) * (xx - 76) * .06))
        q.fill(band & (d < 4.4), stone, 1); q.fill(band & (d < 2.6), stone, 4)
        ink(q); top.put(q, 0, 0)
    for x in range(12, 132):                                                          # its teeth, long where the sun gets at the snow
        ys = np.nonzero(top.a[:, x])[0]
        k = int(round(max(0, 9 * np.sin(x * .9) * np.sin(x * .23 + 1) + 3 * np.sin(x * 2.1))))
        if 46 < x < 94 and len(ys) and k > 1 and x % 3:
            for j in range(k):
                top.dot(x, ys.max() + j, C('ice', 5 if j < 2 else 4 if j < k - 1 else 3))
    deep = np.round(4 + 3.4 * noise(c.h, c.w, 11, 6, 90)[0]).astype(int)
    for x in np.nonzero(top.a.any(0))[0]:
        y = int(np.nonzero(top.a[:, x])[0].min())
        if not 72 < x < 80:
            top.rect(x, y - deep[x] + 1, x, y + 1, C('snow', 5)); top.rect(x, y + 1, x, y + 2, C('snow', 3)); top.dot(x, y - 1, C('snow', 4 if x % 5 else 5))
    ink(top)
    # What those who came through have tied there: a rag each, on one rope.
    rags = Cel(c.w, c.h)
    line = slack(43, 50, 97, 53, 8)
    rope(rags, line, 1, 3)
    for k, (i, ramp, long, t) in enumerate(((4, 'wine', 9, 3), (11, 'canvas', 7, 4), (17, 'slate', 10, 3), (24, 'amber', 8, 3), (30, 'canvas', 11, 4), (36, 'wine', 7, 3), (42, 'moss', 9, 3), (48, 'canvas', 7, 4))):
        x, y = line[i]
        wide = 3 + k % 2
        for j in range(long):                                                         # torn across, not hemmed
            for i in range(wide):
                if j < long - 1 - (i * (1 + k % 2) + k) % 3:
                    rags.dot(x + i + j // 6, y + 1 + j, C(ramp, t - (i == wide - 1) - (j == 0)))
    ink(rags)
    if side == 'left':
        c.put(left, 0, 0); c.put(rags, 0, 0); c.put(top, 0, 0)
        drift(c, 4, 34, g, 9); drift(c, 26, 50, g, 5)
        return stand(c, 30, [2, 1], soil='snow', flame=[31, 62], sway=[[43, 48, 54, 24]])
    c.put(right, 0, 0)
    drift(c, 90, 114, g, 6); drift(c, 106, 136, g, 11)
    return stand(c, 110, [2, 1], soil='snow', flame=[109, 66])


def burnt_mill(gust):
    """The Reach's last mill. It has no floor, no miller and one good sail, and it still tries at every wind."""
    c, yy, xx = canvas(132, 136)
    g, cx = 112, 66
    m = tapered(c, cx, 14, 20, 56, g)
    bite = poly(c.h, c.w, [(72, 50), (73, 62), (77, 66), (76, 74), (82, 80), (92, 78), (92, 50)])
    inside = m & bite
    m &= ~bite
    c.fill(inside & (yy > 60), 'ink', 0)
    stones(c, 44, 56, 90, g, 31, [6, 5, 6, 5, 6, 6, 5, 6, 6, 5, 6, 6, 6], 3, .5, (6, 11), m)
    rounded(c, m)
    for x0, y0, x1, y1 in ((70, 66, 80, 70), (72, 76, 82, 73)):                       # its floors, what is left of them
        c.line(x0, y0, x1, y1, C('char', 2)); c.line(x0, y0 + 1, x1, y1 + 1, C('char', 1))
    for wx, wy in ((73, 80),):                                               # a window each floor, and the fire's breath over it
        c.shade((np.abs(xx - wx) < 5) & (yy < wy) & (yy > wy - 15) & (noise(c.h, c.w, 4, wx) + (wy - yy) * -.03 > .3) & m, -1)
        hole = arch(c, wx, 2.6, wy, wy + 3, wy + 9)
        c.fill(grow(hole) & ~hole, S, np.where(xx < wx, 4, 2)); c.fill(hole, 'ink', 0); c.rect(wx - 4, wy + 10, wx + 4, wy + 10, C(S, 4))
    door = arch(c, 60, 6.6, g - 26, g - 19, g)
    c.fill(grow(door) & ~door & (yy <= g), S, np.where(xx < 60, 5, 2)); c.fill(door, 'ink', 0)
    for y, x0, x1 in ((g - 18, 51, 69), (g - 10, 52, 68)):                             # somebody has nailed it shut, for the children
        plank(c, x0, y, x1, y + 2, 3, GREY)
    c.line(62, g - 1, 59, g - 11, C('char', 2))
    c.fill(m & (yy > g - 34) & (xx > 74) & (noise(c.h, c.w, 5, 3) > .5), 'moss', 2)
    M.leafy(c, [(82, 105, 4, 20), (84, 97, 3.4, 15), (81, 90, 2.8, 11), (84, 84, 2.2, 8)], 7, (3, 4, 5))
    ink(c)
    cap = Cel(c.w, c.h)                                                               # the cap: ribs, and the shingles that held
    for x, y in ((50, 56), (56, 57), (63, 57), (71, 56), (77, 54)):
        rod(cap, [(x, y), (cx + (x - cx) * .8, 46), (64 + (x - cx) * .2, 37)], .8, 'char', 2)
    skin = poly(c.h, c.w, [(48, 57), (50, 48), (56, 41), (64, 36), (66, 44), (62, 50), (60, 57)])
    cap.fill(skin, 'char', np.where((yy + (xx // 4) % 2) % 4 == 0, 1, np.where(xx < 56, 4, 3))); rod(cap, [(47, 57), (80, 54)], 1.4, 'char', 3)
    ink(cap); c.put(cap, 0, 0)
    a0, hx, hy = np.radians(34 + gust), 61, 53

    def sail(n, turn, long, kind):
        a = a0 + turn * np.pi / 2
        dx, dy = np.cos(a), np.sin(a)
        nx, ny = -dy, dx                                                              # the side its lattice is on
        rod(n, [(hx, hy), (hx + dx * long, hy + dy * long)], 1.2, 'char', 3)
        if kind == 'spar':
            return
        for w in (4, 8):
            s = 12 if kind == 'torn' and w == 8 else 9
            e = long - (13 if kind == 'torn' and w == 8 else 1)
            n.line(hx + dx * s + nx * w, hy + dy * s + ny * w, hx + dx * e + nx * w, hy + dy * e + ny * w, C('umber', 3 if w == 8 else 2))
        for k, r in enumerate(np.arange(9, long, 4.6)):
            w = 8 if kind != 'torn' or r < long - 14 else 4
            if not (kind == 'torn' and k == 4):
                n.line(hx + dx * r, hy + dy * r, hx + dx * r + nx * w, hy + dy * r + ny * w, C('umber', 4 if k % 2 else 3))
        if kind == 'cloth':                                                           # one still has its canvas, most of it
            u, v = (xx - hx) * dx + (yy - hy) * dy, (xx - hx) * nx + (yy - hy) * ny
            q = (u > 11) & (u < long - 3 - 5 * (noise(c.h, c.w, 4, 8) > .5)) & (v > 1) & (v < 8.4 - 3 * (np.sin(u * .7) > .55))
            n.fill(q, 'canvas', np.where(v < 3, 4, np.where((u % 9) < 1.5, 2, 3)))
    for turn, long, kind in ((1, 47, 'torn'), (2, 46, 'cloth'), (0, 24, 'spar'), (3, 48, 'whole')):
        lay(c, sail, turn, long, kind)
    ball(c, hx, hy, 3.4, 3.4, 'blackiron', (4, 3, 2, 1)); ink(c)
    bird = lined(DAW, {'j': C('jet', 2), 'J': C('jet', 4), 'i': C('jet', 1), 'y': C(S, 4), 'k': INK})
    c.put(bird, int(hx + 30 * np.cos(a0 + 1.5 * np.pi)) - 5, int(hy + 30 * np.sin(a0 + 1.5 * np.pi)) - 8)
    for x, s_ in ((44, 3), (66, 5), (80, 8), (87, 4)):
        tuft(c, x, g, s_, n=5, t=4)
    ink(c)
    return c


def lantern_tree():
    """The fen's oldest. Whoever comes home over the boards hangs one more, and nobody has ever counted them aloud."""
    w, h, y = 150, 112, 108
    c = Cel(w, h)
    for k, pts in enumerate(([(66, 86, 5), (50, 91, 3.6), (40, 100, 2.6), (30, y, 1.3)], [(68, 87, 4.6), (56, 96, 3), (52, 103, 2.2), (47, y, 1.1)], [(80, 86, 5), (95, 91, 3.6), (104, 99, 2.6), (115, y, 1.3)],
                             [(78, 87, 4.6), (90, 96, 3), (92, 103, 2.2), (98, y, 1.1)], [(73, 87, 4.4), (71, 97, 3), (74, 104, 2.2), (70, y, 1.1)],
                             [(70, 62, 4.6), (50, 52, 3.6), (32, 52, 2.4), (18, 58, 1.2)], [(76, 60, 4.6), (96, 48, 3.8), (116, 50, 2.4), (132, 57, 1.2)], [(72, 58, 4), (62, 38, 3), (48, 26, 1.6)], [(75, 58, 4), (86, 36, 3), (100, 24, 1.6)],
                             [(73, 90, 9), (71, 79, 8), (75, 68, 7), (73, 56, 6)])):
        trees.limb(c, pts, tones=(3, 2, 1, 0), bark=41 + k if max(p[2] for p in pts) > 2.4 else None)
    lumps = [(30, 44, 26, 13, -.15), (120, 43, 25, 13, -.2), (75, 32, 36, 18, -.2), (46, 26, 25, 14, .05), (104, 25, 25, 14, -.05), (76, 15, 27, 12, .2), (18, 50, 13, 8, 0), (134, 50, 12, 8, -.1), (60, 44, 17, 9, .1), (94, 44, 16, 8, .05)]
    c = trees.wear(c, trees.crown(w, h, lumps, 77, 'mire', bright=5, calm=.02))
    r = trees.ROOM
    veils = ((8, 13), (13, 20), (19, 11), (26, 24), (31, 14), (40, 9), (47, 18), (55, 10), (90, 12), (98, 20), (106, 10), (113, 25), (119, 15), (127, 21), (133, 12), (139, 17))
    for x, n in veils:
        x += r
        ys = np.nonzero(c.a[: 74 + r, x])[0]
        for j in range(-1, n):
            lean, y0 = round(np.sin(j / 5 + x) * .7), ys.max() + 1 if len(ys) else 60
            c.dot(x + lean, y0 + j, C('mire', (3, 4)[j > n * .5] if j < n - 1 else 5))
            if j < n * .6:
                c.dot(x + 1 + lean, y0 + j, C('mire', 2))
    ink(c)
    hung = ((22, 64), (36, 73), (50, 62), (59, 76), (87, 66), (101, 77), (112, 63), (124, 74), (134, 66))
    for k, (x, y0) in enumerate(hung):
        ys = np.nonzero(c.a[:y0 + r, x + r + 3])[0]
        for yy_ in range(int(ys.max()) if len(ys) else y0 - 8, y0 + r):
            c.dot(x + r + 3, yy_, C('blackstraw', 3))
        q = Cel(c.w, c.h); lantern(q, x + r, y0 + r, k % 4); ink(q); c.put(q, 0, 0)
    for x, t in ((30, 3), (47, 2), (70, 3), (98, 2), (115, 3)):                       # moss where its roots go down
        for u, tall in ((-3, 2), (-1, 3), (1, 2), (3, 3), (5, 1)):
            c.rect(x + r + u, y + r - tall + 1, x + r + u, y + r, C('mire', t + u % 2))
    return stand(c, 73 + r, [3, 1], flame=[76 + r, 82 + r], lamps=[[x + r + 3, y0 + r + 6] for x, y0 in hung])


def spring(drop):
    """The last water before the smithy. There is a cup on a chain, and the cup has outlived two chains."""
    c, yy, xx = canvas(112, 96)
    g = 84
    lump(c, [(16, g - 6), (12, 56), (18, 40), (30, 34), (40, 24), (52, 20), (56, 34), (54, g - 6)], (36, 48), 'ash', 2.9)
    lump(c, [(54, g - 6), (54, 34), (60, 18), (72, 22), (82, 36), (94, 42), (98, 60), (94, g - 6)], (76, 50), 'ash', 2.7, seed=1)
    lump(c, [(44, 34), (46, 20), (56, 13), (66, 18), (64, 32), (56, 36)], (54, 24), 'ash', 3.4, seed=1)
    for x, y, w, h, s_ in ((8, g - 1, 22, 20, 4), (84, g - 1, 22, 22, 8), (28, g - 4, 15, 13, 11), (72, g - 4, 14, 12, 3)):
        q = Cel(c.w, c.h); rock(q, x, y, w, h, s_, 'ash', 3); ink(q); c.put(q, 0, 0)
    m = c.a.copy()
    fall = (np.abs(xx - 57 - np.round(np.sin(yy / 9.) * 1.2)) <= np.round(3 + (yy - 30) * .045)) & (yy >= 30) & (yy <= g - 12)
    c.fill(grow(grow(fall)) & ~fall & m, 'ash', 1)
    n = noise(c.h * 3, c.w, 2.2, 9, 9)[(np.mgrid[0:c.h, 0:c.w][0] - drop * 4) % 48 + 60, np.mgrid[0:c.h, 0:c.w][1]]
    c.fill(fall, 'water', np.where(n > .6, 5, np.where(n > .34, 4, 3))); c.fill(fall & (xx > 58), 'water', np.where(n > .7, 4, np.where(n > .4, 3, 2)))
    pool = ellipse(c.h, c.w, 57, g - 8, 28, 7.4)

    def laid(around):                                                                 # the basin, a stone at a time
        for k, a in enumerate(around):
            w = 11 + k * 5 % 4
            q = Cel(c.w, c.h); rock(q, 57 + 30 * np.cos(np.radians(a)) - w / 2, g - 4 + 8 * np.sin(np.radians(a)), w, 7 + k * 3 % 4, k + int(a), 'ash', 3 + k % 2 * .5); ink(q); c.put(q, 0, 0)
    laid((200, 226, 314, 340))
    c.fill(pool, 'water', 2); c.fill(pool & ~move(pool, 0, 2), 'water', 1)
    q = np.hypot((xx - 57) / 1.9, (yy - g + 12) / .62) - drop * 1.7
    c.fill(pool & (q % 10 < 1.7) & (np.hypot((xx - 57) / 27, (yy - g + 8) / 7.4) < .92), 'water', 4)
    foam = np.hypot((xx - 57) / (8 + drop % 2), (yy - g + 12) / 2.6) < 1
    c.fill(foam, 'water', 5); c.fill(foam & (noise(c.h, c.w, 2.4, drop + 3) > .62), 'water', 4)
    laid((168, 12, 142, 38, 118, 96, 60))
    over = (np.abs(xx - 72) <= 2) & (yy >= g - 4) & (yy <= g + 2)
    c.fill(over, 'water', np.where((yy + drop) % 4 < 2, 5, 4))
    for a, x0, x1, deep, s_ in ((m, 17, 42, 6, 3), (m, 44, 66, 6, 5), (m, 70, 96, 5, 9)):
        crust(c, a & ~fall, x0, x1, deep, s_, 'moss', (4, 4, 3, 2))
    M.leafy(c, [(41, 50, 3, 12), (43, 57, 3, 12), (71, 46, 3, 12), (69, 53, 2.6, 10), (88, 62, 3, 12)], 6, (2, 3, 4), ramp='pine')
    for x, y, s_ in ((38, g - 14, 1), (74, g - 15, 2), (20, g - 18, 5)):              # ferns, where it splashes
        for d in (-1, 1):
            for i in range(8):
                c.dot(x + d * i, y - int(round(4 * np.sin(i / 8 * 2.6))), C('pine', 5 - i // 3)); c.dot(x + d * i, y - int(round(4 * np.sin(i / 8 * 2.6))) + 1, C('pine', 3 - (d > 0)))
    pole = Cel(c.w, c.h)                                                              # the cup
    post(pole, 88, g - 27, g - 4, (5, 3, 1), 'oak'); pole.rect(87, g - 28, 91, g - 27, C('oak', 5))
    pole.rect(84, g - 25, 95, g - 25, C('blackiron', 3)); lantern(pole, 92, g - 24, drop % 4)
    for j in range(5):
        pole.dot(84, g - 24 + j, C(S, 5 if j % 2 else 2))
    pole.map(82, g - 19, ['IiiiJ', 'IiijJ', '.iij.', '.ijj.'], {'I': C('silver', 4), 'i': C('silver', 3), 'j': C('silver', 2), 'J': C('silver', 1)})
    ink(pole); c.put(pole, 0, 0)
    for x, s_ in ((12, 1), (30, 2), (96, 3), (70, 6)):
        tuft(c, x, g + 1, s_, 'pine', t=4)
    ink(c)
    return c


def pieces():
    return {
        'pump': stand([pump(i) for i in range(8)], 70, [6, 1], soil='slag', chimneys=[[25, 11]], flame=[46, 72]),
        'frost_gate': frost_gate('left'), 'frost_gate_right': frost_gate('right'),
        'burnt_mill': stand([burnt_mill(a) for a in (0, 2, 5, 8, 9, 7, 3, 1)], 66, [3, 1], soil='slag'),
        'lantern_tree': lantern_tree(),
        'spring': stand([spring(i) for i in range(6)], 57, [4, 1], soil='slag', flame=[95, 66]),
    }


if __name__ == '__main__':
    from kit import big
    import sys
    want = pieces()
    for name in sys.argv[2:] or want:
        cel = want[name][0]
        for i, one in enumerate(cel if isinstance(cel, list) else [cel]):
            if i in (0, 2):
                im = one.image()
                back = Image.new('RGBA', im.size, (134, 122, 118, 255) if name in ('pump', 'burnt_mill', 'spring') else (206, 222, 238, 255) if 'gate' in name else (96, 104, 74, 255))
                back.alpha_composite(im)
                big(back, 4).save('%s/%s_%d.png' % (sys.argv[1], name, i))
                print(name, i, one.w, one.h, want[name][1])

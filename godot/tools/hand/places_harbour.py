"""The harbour's big things: the packet ship, the bell buoy, an anchor nobody can lift, a gun that has found quieter work."""
from places_matter import *


def afloat(paint, w, h, line, foot, cells, **facts):
    """What floats, two frames: the second a pixel lower. `line`: the row where the water begins; "water" says where that is."""
    cels = []
    for dip in (0, 1):
        c, g = Cel(w, h), rng(7)
        paint(c)
        ink(c)
        c.c, c.glow = move(c.c, 0, dip, -1), move(c.glow, 0, dip, -1)
        c.c[line:] = c.glow[line:] = -1
        on = np.nonzero(c.a[line - 1])[0]
        x = int(on.min()) - 2 - dip
        while x < on.max() + 2:                               # it breaks white where it meets the hull, here and there
            n = int(g.integers(2, 8))
            c.rect(x, line, min(x + n, int(on.max()) + 2), line, C('water', 5 if n > 5 else 4))
            if n > 4:
                c.rect(x + 2, line + 1, x + n - 1 - dip, line + 1, C('water', 3))
            x += n + int(g.integers(2, 5))
        cels.append(c)
    return stand(cels, foot, cells, water=[foot, line], **facts)


SEAL = ['..aaa..', '.aarrr.', 'aarrrrd', 'arrrrrd', 'arrrrdd', '.rrrdd.', '..rdd..']
WASHING = (['aaaaab', 'aaaaab', '.aaab.', '.aaab.', '.aabb.'], ['aaaab', 'aaaab', 'aabab', 'ab.ab', 'ab.ab', 'ab.b.'], ['aaab', 'aaab', 'aabb', 'aabb'], ['ab', 'ab', 'aab'])


def square(c, x0, x1, y0, y1, belly, seed, new=None):
    """A square sail full of wind: its seams bend with it, it creases from its corners, its reef points hang. `new`: the breadth (two
    places across) that has been sewn in below the reef."""
    yy, xx = M.grid_of(c)
    mid, half = (x0 + x1) / 2, (x1 - x0) / 2
    v = np.clip((yy - y0) / (y1 - y0), 0, 1)
    u = (xx - mid) / half / (1 - .10 * np.sin(v * np.pi) + .05 * v)
    foot = y1 + belly * (.6 - u ** 2)
    m = (np.abs(u) <= 1) & (yy >= y0) & (yy <= foot)
    t = np.select([u < -.86, u < .34, u < .78], [2, 3, 2], 1) + ((u > -.72) & (u < -.14) & (v > .12) & (v < .64)) - ((v > .8) & (u > -.62))
    t = creased(creased(t, c, x0 + 1, y0, ((38, 15), (66, 11))), c, x1 - 1, y0, ((139, 13),))
    t = tidy(np.clip(t, 1, 4), m, 2)
    c.fill(m, 'ivory', t)
    if new:                                                   # a breadth sewn in after a storm, from another bolt
        c.fill(m & (u > new[0]) & (u < new[1]) & (v > .36), 'ash', np.clip(t + 1, 2, 5))
    for k in (-.5, 0, .5):
        c.shade(m & (np.abs(u - k) * half < .5) & (t > 2), -1)
    c.shade(m & (yy < y0 + 1), -1)
    reef = np.round(y0 + (y1 - y0) * .3 + 1.6 * (1 - u ** 2))
    c.shade(m & (yy == reef), -1)
    c.shade(m & (np.abs(u) < .9) & (yy > reef) & (yy < reef + 3) & ((xx - x0) % 6 == 4), -1)
    c.fill(m & ~move(m, 0, -1), HEMP, 3)                      # the rope sewn in its foot
    plank(c, x0 - 3, y0 - 2, x1 + 3, y0, 3, 'cocoa')
    for x in range(x0, x1 + 1, 6):                            # and what ties it to its yard
        c.rect(x, y0 - 2, x, y0, C(HEMP, 4 if x < mid else 3))


def ship():
    """The packet boat: it carries the post, it is late, and it has washing out."""
    line = 108

    def paint(c):
        yy, xx = M.grid_of(c)
        for x, y in ((45, 12), (83, 22)):
            post(c, x, y, 84, (4, 3, 2, 1) if x == 45 else (4, 2, 1), 'cocoa')
        for i in range(4):
            c.line(100, 80 + i, 122, 66 + i // 2, C('cocoa', (4, 3, 2, 1)[i]))
        # hull: x runs from the stern, on our left, to the bow
        bend = 3 * ((xx - 60) / 45) ** 2
        top = np.where(xx < 36, 72, np.where(xx < 40, 72 + (xx - 36) * 3, np.where(xx < 82, 84, np.where(xx < 86, 84 - (xx - 82) * 1.5, 78)))) - bend
        stern, bow = 13 + (yy - 70) * .16, 107 - 13 * np.clip((yy - 74) / 36, 0, 1) ** 2
        side = (xx >= stern) & (xx <= bow) & (yy >= top) & (yy < 116)
        sheer, g, rub = np.round(yy + bend).astype(int), rng(5), noise(c.h, c.w, 7, 3, 3)
        turn = (xx < 27) * 1 - (xx > 82) * 1 - (xx > 97) * 1
        k = (sheer - 60) // 4                                 # its strakes, no two as old, butted and nailed
        age = g.choice([0, 0, 0, -1], (c.h, 24))
        cut = (xx + k * 17) // 29
        c.fill(side, 'cocoa', np.clip(2 + turn + age[k, cut] + (sheer < 80), 0, 4))
        joint = side & ((xx + k * 17) % 29 == 0)
        c.shade(side & ((sheer - 60) % 4 == 3), -1); c.shade(side & ((sheer - 60) % 4 == 0) & (rub > .5), 1)
        c.shade(joint, -1)
        c.fill(side & (sheer >= 98), 'char', np.clip(1 + (turn > 0) + ((sheer - 60) % 4 == 0) * (rub > .4) - (turn < 0), 0, 3))
        painted = side & (sheer >= 90) & (sheer < 96)         # one strake was painted blue, the year it was launched
        c.fill(painted, 'slate', np.clip(2 + turn + (sheer < 92) - (sheer == 95), 0, 4))
        c.fill(painted & (rub > .7), GREY, np.clip(2 + turn, 1, 3))
        for y in (88, 96):                                    # two wales, proud of the rest, rubbed grey by quays
            c.fill(side & (sheer == y), GREY, np.clip(4 + turn, 2, 5)); c.fill(side & (sheer == y + 1), GREY, np.clip(1 + turn, 0, 2))
        for x in (24, 43, 58, 70, 88):                        # nails that weep
            c.fill(side & (xx == x) & (sheer > 80 + x % 3) & (sheer < 84 + x % 3), 'rust', 2)
        weed = line - 2 - (noise(c.h, c.w, 4, 8, 90)[0] * 3).astype(int)
        c.fill(side & (yy >= weed[None, :]), 'moss', 1)
        c.fill(side & (yy < top + 2), GREY, np.where(yy < top + 1, 5, 3) - (xx > 82)); c.shade(side & (yy >= top + 2) & (yy < top + 3), -1)
        for x in (49, 61, 73):                                # its ports, their lids up: somebody is cooking
            y = int(round(89 - 3 * ((x - 58) / 45) ** 2))
            c.rect(x, y, x + 5, y + 1, C('slate', 3)); c.rect(x, y + 1, x + 5, y + 1, C('slate', 1)); c.rect(x + 1, y + 2, x + 4, y + 5, INK); c.rect(x + 5, y + 2, x + 5, y + 5, C(GREY, 3)); c.rect(x + 1, y + 6, x + 5, y + 6, C(GREY, 3))
            c.glow[y + 2:y + 6, x + 1:x + 5] = C('flame', 2)
        for x in (17, 26):                                    # the captain's windows
            M.window(c, x, 75, M.SLIT[3:])
        c.rect(12, 68, 37, 69, C(GREY, 4)); c.rect(12, 70, 37, 70, C(GREY, 1)); c.rect(12, 68, 24, 68, C(GREY, 5))
        for x in range(13, 38, 4):
            c.rect(x, 70, x + 1, 72, C(GREY, 3))
        # sails, far ones first
        jib = poly(c.h, c.w, [(87, 30), (118, 66), (98, 72)])
        c.fill(jib, 'ivory', np.where(xx - (yy - 30) * .33 < 90, 3, 2)); c.shade(jib & ((xx + yy * 2) % 19 == 0), -1); c.shade(jib & ~move(jib, 0, -1), -1)
        for x0, x1, y0, y1, b, seed, new in ((70, 100, 47, 66, 6, 1, (0, .5)), (73, 97, 29, 42, 5, 2, None), (28, 66, 40, 64, 7, 3, (-1, -.5)), (33, 61, 19, 34, 6, 4, None)):
            q = Cel(c.w, c.h); square(q, x0, x1, y0, y1, b, seed, new); ink(q); c.put(q, 0, 0)
        for x0, y0, x1, y1 in ((38, 46, 56, 46), (38, 58, 56, 58), (38, 46, 38, 58), (56, 46, 56, 58), (38, 46, 46, 53), (56, 46, 48, 53)):  # what it carries, stitched on
            c.line(x0, y0, x1, y1, C('hide', 2 if x0 < 50 else 1))
        c.map(44, 49, SEAL, {'a': C('wine', 4), 'r': C('wine', 3), 'd': C('wine', 2)})
        patch(c, 51, 25, 5, 5, 'ash', 4, .2)
        c.map(48, 7, ['rrrrrr....', 'RRRRrrrr..', 'rrrrrrr...', 'rrrr..r...'], {'r': C('wine', 2), 'R': C('wine', 3)}); c.map(86, 18, ['bbbb..', 'BBbbb.', 'bb.b..'], {'b': C('slate', 1), 'B': C('slate', 2)})
        c.map(104, 80, ['.yy..', 'yYYy.', '.yYyy', '..yYy', '.yyY.', 'yYy..', '.y...'], {'y': C('gilt', 1), 'Y': C('gilt', 2)})  # who sees the harbour first
        c.put(lined(['ii.', '.i.', 'iIj', 'GYJ', 'GYJ', 'iij'], {'i': C('blackiron', 3), 'I': C('blackiron', 4), 'j': C('blackiron', 1), 'J': C('blackiron', 0), 'G': (C(P, 5), C('flame', 4)), 'Y': (C('flame', 3), C('flame', 4))}), 7, 61)

    (cels, facts) = afloat(paint, 132, 124, line, 60, [6, 2], sway=[[28, 17, 72, 56]], flame=[10, 66])
    for k, c in enumerate(cels):                              # its rigging, tarred, behind it all, and the washing on a line of it
        ox, oy = facts['foot'][0] - 61, facts['water'][1] - line + k

        def tarred(pts, t=1):
            for x, y in pts:
                x, y = x + ox, y + oy
                if 0 < x < c.w - 1 and 0 < y < c.h - 1 and c.c[y, x] < 0:
                    c.dot(x, y, C('cocoa', t))
        tarred(slack(47, 12, 14, 68, 3)); tarred(slack(84, 22, 120, 66, 2)); tarred(slack(49, 13, 82, 24, 2))
        line_ = slack(50, 72, 82, 72, 2)
        for x, y in line_:
            c.dot(x + ox, y + oy, C(HEMP, 4))
        for x, rows, ramp, t in zip((52, 60, 67, 73), WASHING, ('ivory', 'slate', 'ash', 'hide'), (3, 3, 4, 4)):
            c.map(x + ox, dict(line_)[x + 1] + 1 + oy, rows, {'a': C(ramp, t), 'b': C(ramp, t - 1)})
    return cels, facts


BELL = ['..jj....', '..yyo...', '.yYyoo..', '.yYyoO..', '.yYyoO..', 'yYyyooO.', 'ooooOOOO', '...kk...']


def buoy():
    """Riveted iron, painted red once. The sea rings it."""
    def paint(c):
        yy, xx = M.grid_of(c)
        cx, deck = 20, 33
        for x0, x1 in ((17, 19), (24, 22)):                   # the far bars of its cage
            c.line(x0, deck - 2, x1, 9, C('blackiron', 1))
        half = 12.5 - np.clip(yy - 40, 0, 9) * .6
        body = (yy >= deck) & (yy < 46) & (np.abs(xx - cx) <= half)
        light = round_(xx, cx, 13)
        iron(c, body, 6, 2, .54, light)
        lid = ellipse(c.h, c.w, cx, deck, 12.5, 3)
        c.fill(lid, 'blackiron', np.where(xx + yy * 2 < cx + deck * 2 - 6, 4, 3)); c.fill(lid & (noise(c.h, c.w, 5, 31, 3) > .6), 'rust', 3); c.shade(lid & ~move(lid, 0, -1), -2)
        c.fill(body & ~lid & (yy > deck + 3) & (yy < deck + 8) & (noise(c.h, c.w, 5, 14, 3) < .62), 'wine', np.clip(2 + light, 1, 4))
        for x in (10, 15, 20, 25, 29):                        # rivets, and what they weep
            c.dot(x, deck + 4, C('blackiron', 4 if x < 22 else 2))
        for x, n in ((11, 5), (24, 7), (25, 4)):
            c.rect(x, deck + 5, x, deck + 4 + n, C('rust', 3 if x < 15 else 2))
        c.fill(body & (yy > 40 - (noise(c.h, c.w, 3, 3, 90)[0] * 2).astype(int)[None, :]), 'moss', np.where(xx < cx, 2, 1))
        q = Cel(c.w, c.h); q.rect(20, 11, 20, 14, C('blackiron', 2)); q.map(17, 14, BELL, key(gilt='Ooy') | {'Y': C('gilt', 3), 'j': C('blackiron', 2), 'k': C('blackiron', 1)}); ink(q); c.put(q, 0, 0)
        for x0, x1, t in ((10, 17, 3), (31, 23, 1)):          # the near ones
            for i in (0, 1):
                c.line(x0 + i, deck, x1 + i, 10, C('blackiron', max(0, t - 2 * i)))
        c.rect(15, 9, 26, 10, C('blackiron', 2)); c.rect(15, 9, 21, 9, C('blackiron', 4)); c.rect(17, 10, 19, 10, C('rust', 3))
        ball(c, 20.5, 6, 2.4, 2.4, 'blackiron', (4, 3, 2, 1))
    cels, facts = afloat(paint, 42, 52, 42, 20.5, [1, 1])
    lean = cels[1]                                            # the second frame leans over
    for y in range(lean.h):
        k = int(round((facts['water'][1] - y) / 13))
        if k > 0:
            for a in (lean.c, lean.glow):
                a[y] = np.concatenate([np.full(k, -1), a[y][:-k]])
    lean.c[:, -1] = lean.glow[:, -1] = -1
    return cels, facts


def anchor():
    """From a ship much bigger than this harbour. It has settled."""
    c, yy, xx = canvas(48, 46)
    g = 38
    ring = ellipse(c.h, c.w, 29.5, 8, 4.4, 4.4) & ~ellipse(c.h, c.w, 29.5, 8, 2.6, 2.6)
    iron(c, ring, 3, 2)
    d, p = np.array([-.447, .894]), np.array([.894, .447])
    crown = np.array([17., 35.])
    arms = [tuple(crown + p * s - d * (s * s / 25)) for s in np.linspace(-13, 13, 15)]
    q = Cel(c.w, c.h)
    iron(q, rod(q, arms, 1.9), 4, 2, .5)
    for tip, back, s in ((arms[0], arms[2], 1), (arms[-1], arms[-3], -1)):  # its two palms
        a = np.array(tip) - np.array(back); a = a / np.hypot(*a); n_ = np.array([-a[1], a[0]])
        palm = poly(c.h, c.w, [tuple(np.array(tip) + a * 3.5), tuple(np.array(tip) - a * 3 + n_ * 4.2), tuple(np.array(tip) - a * 3 - n_ * 4.2)])
        iron(q, palm, 5 + s, 3 if s > 0 else 2, .6)
    ink(q); c.put(q, 0, 0)
    lay(c, lambda n: iron(n, rod(n, [tuple(crown + d * 1.5), tuple(crown - d * 25)], 2.1), 9, 2, .5))
    beam = crown - d * 20
    def stock(n):                                             # of oak, and it has gone before the iron has
        rod(n, [tuple(beam - p * 12), tuple(beam + p * 11)], 1.9, GREY, 3)
        a = (xx - beam[0]) * p[0] + (yy - beam[1]) * p[1]
        n.shade(n.a & (np.floor(yy - (xx - beam[0]) * .5) == int(beam[1])) & (np.abs(a) > 3) & (np.floor(a) % 9 < 6), -1)
        for k in (-7, 6):
            iron(n, n.a & (np.abs(a - k) < 1.2), 2, 2, .5)
    lay(c, stock)
    lay(c, lambda n: rope(n, slack(33, 9, 38, 27, 1) + slack(38, 28, 36, 34) + slack(37, 35, 44, 36), 2, 4))
    ink(c)
    for x, y, n in ((9, 27, 6), (12, 30, 5), (13, 29, 3)):    # weed from the last tide
        for j in range(n):
            c.dot(x + (j > 2), y + j, C('moss', 3 - j // 2))
    c.c[g + 1:] = -1
    return stand(c, 20, [2, 1], soil='shingle')


def bollard():
    """A gun from the old war, buried muzzle up with its last ball in its mouth. The big ones tie up to it."""
    c, yy, xx = canvas(40, 42)
    cx, g = 13, 35
    half = np.select([yy < 11, yy < 13, yy < 25, yy < 27], [6, 5.4, 4.4 + (yy - 13) * .05, 6.4], 5.8)
    m = (yy >= 9) & (yy <= g) & (np.abs(xx - cx) <= half)
    iron(c, m, 11, 2, .6, round_(xx, cx, half))
    lip = ellipse(c.h, c.w, cx, 9, 6, 2)
    c.fill(lip, 'blackiron', np.where(xx < cx + 2, 4, 3)); c.fill(ellipse(c.h, c.w, cx, 9, 4, 1.2), 'ink', 0)
    ball(c, cx, 7.4, 3.2, 3.2, 'blackiron', (4, 3, 2, 1), yy < 10)
    for y in (12, 24, 27):
        c.fill(m & (yy == y), 'blackiron', np.clip(round_(xx, cx, half), 0, 1))
    q = Cel(c.w, c.h)
    turns(q, cx - 5, cx + 5, 16, 3)
    rope(q, slack(cx + 6, 20, 24, 32, 2), 2, 4)
    loop = [(26 + 7 * np.cos(a), 33 + 2 * np.sin(a)) for a in np.linspace(-2.4, 3.6, 40)]  # and lies where it was let fall
    rope(q, [p for i, p in enumerate([(round(x), round(y)) for x, y in loop]) if not i or p != (round(loop[i - 1][0]), round(loop[i - 1][1]))], 2, 4)
    ink(q); c.put(q, 0, 0)
    ink(c)
    return stand(c, cx + 3, [1, 1], soil='shingle')

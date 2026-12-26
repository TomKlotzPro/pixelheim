"""The pass and the old road: what winter leaves standing, and what people leave behind."""
from places_matter import *
from places_ways import crust
import trees
import places_walls as walls


# ------------------------------------------------------------------ the pass

def drift(c, x0, x1, y, tall):
    """Snow against something's foot."""
    yy, xx = M.grid_of(c)
    m = ellipse(c.h, c.w, (x0 + x1) / 2, y + 1, (x1 - x0) / 2, tall) & (yy <= y)
    c.fill(m, 'snow', np.where(yy <= y - tall * .45, 5, np.where(yy < y, 4, 3)) - (xx > x0 + (x1 - x0) * .75))


def capped(c, m, deep, seed, gaps=.4):
    """Snow on whatever of `m` looks up, thicker here, blown off there."""
    n = noise(c.h, c.w, 5, seed, 90)[0]
    for x in np.nonzero(m.any(0))[0]:
        y = int(np.nonzero(m[:, x])[0].min())
        k = int(round((n[x] - gaps) * deep / (1 - gaps) + .4))
        if k > 0:
            c.rect(x, y - 1, x, y + k - 1, C('snow', 5)); c.dot(x, y + k - 1, C('snow', 4 if k > 1 else 5)); c.dot(x, y + k, C('snow', 2))


SACK = ['...aab....', '...hhH....', '..aaabb...', '.aaaabbb..', 'aaaaabbbc.', 'aaaabbbbcc', 'aaaabbbbcc', 'aaarrbbbcc', 'aaarRbbbcc', '.aabbbbcc.', '..bbbccc..']


def sledge():
    """The post goes up the pass on it, when nothing else does."""
    c, yy, xx = canvas(62, 48)
    g = 41

    def runner(n, dx, dy, t):
        pts = [(5 + dx, g - 3 + dy), (8 + dx, g - 1 + dy), (39 + dx, g - 1 + dy)]
        if t > 1:                                             # its nose, bent over steam by somebody who knew how
            pts += [(39 + 9 * np.sin(a), g - 1 - 9 * (1 - np.cos(a))) for a in np.linspace(.15, 2.5, 14)]
        m = rod(n, pts, 1.1, 'cocoa', t)
        n.fill(m & ~move(m, 0, -1) & (yy > g - 3) & (xx < 43 + dx), 'blackiron', t)
        for x in (11, 22, 33):
            post(n, x + dx, g - 9 + dy, g - 3 + dy, (t, t - 2), 'cocoa')
    lay(c, runner, 3, -3, 1); lay(c, runner, 0, 0, 3)
    lay(c, lambda n: (plank(n, 4, g - 11, 40, g - 9, 3, 'cocoa'), [n.rect(x, g - 11, x, g - 9, C('cocoa', 1)) for x in (12, 21, 32)]))

    def load(n):                                              # under a sheet, lashed, and snowed on since the last halt
        top = np.round(np.interp(xx, (5, 7, 13, 20, 27, 32, 36, 38), (g - 13, g - 21, g - 25, g - 26, g - 22, g - 22, g - 17, g - 12)))
        m = (xx >= 5) & (xx <= 38) & (yy >= top) & (yy <= g - 11)
        v = np.clip((yy - top) / np.maximum(1, g - 11 - top), 0, 1)
        t = 3 + ((xx < 25) & (v < .5)) - (xx > 30) - ((v > .8) & (xx > 10))
        t = creased(creased(t, n, 13, g - 25, ((66, 14), (112, 13))), n, 28, g - 23, ((70, 12), (108, 12)))
        n.fill(m, 'silt', tidy(np.clip(t, 1, 5), m, 2))
        n.shade(m & (((xx > 14) & (xx < 17)) | ((xx > 29) & (xx < 32))), -1)
        for x in (12, 27):
            rope(n, slack(x, int(top[0, x]), x + 1, g - 11), 2, 4)
        capped(n, m, 4, 6)
    lay(c, load)
    lay(c, lambda n: n.map(31, g - 22, SACK, key(hide='..cba') | {'h': C(HEMP, 4), 'H': C(HEMP, 2), 'R': C('wine', 2), 'r': C('wine', 3)}))
    c.c[g + 1:] = -1
    return stand(c, 23, [2, 1], soil='snow')


POT = ['...jjjj....', '.jjJJJJj...', '.jJIIJJjj..', '.jJIJJJjji.', '..jJJJjjji.', '.JJJJJjjjii', '...iiiiiiii']


def snowman():
    """The first snow made it, or somebody's children did. It has seen two thaws since."""
    c, yy, xx = canvas(56, 58)
    g = 51

    def mass(cx, cy, rx, ry, seed, tones=(5, 4, 3, 2)):
        n = (noise(c.h, c.w, 5, seed) - .5) * .3
        m = np.hypot((xx - cx) / rx, (yy - cy) / ry) + n <= 1
        q = np.hypot((xx - cx) / rx + .42, (yy - cy) / ry + .5) + n
        c.fill(m, 'snow', np.select([q < .55, q < 1, q < 1.32], tones[:3], tones[3]))
        return m
    for pts in (((19, 33), (7, 28)), ((11, 30), (6, 33)), ((9, 29), (6, 24))):
        c.line(*pts[0], *pts[1], C('cocoa', 2))
    mass(24, g - 5, 14, 8.5, 1); mass(34, g - 1, 9, 4, 2); mass(16, g - 1, 8, 3.4, 9)
    mass(25.5, g - 17, 8.4, 7.6, 3)
    c.c[g - 21:g - 14, 33:] = np.where(np.hypot((xx - 35) / 3.4, (yy - g + 18) / 4)[g - 21:g - 14, 33:] < 1, -1, c.c[g - 21:g - 14, 33:])
    c.shade((np.hypot((xx - 27) / 7, (yy - g + 23) / 2.4) < 1) & c.a, -1)
    mass(28.5, g - 28, 6, 5.6, 4)
    for x, y in ((25, g - 31), (31, g - 30), (24, g - 17), (25, g - 11)):   # coal, what is left of it
        c.rect(x, y, x + 1, y + 1, INK); c.dot(x, y, C('blackiron', 3))
    c.map(28, g - 28, ['oo...', 'xoOo.', '..xoO', '...xx'], {'O': C('hair', 3), 'o': C('hair', 2), 'x': C('hair', 1)})
    q = Cel(c.w, c.h)                                         # a scarf that was blue
    q.map(20, g - 24, ['.BBBb.........', 'BBbbbbbbbbb...', '.bbbbbbbbbbbb.', '..dd.dbbbbbdd.'], key(slate='..dbB'))
    for j in range(13):
        x = 20 + (j > 4) + (j > 9)
        q.rect(x, g - 22 + j, x + 3, g - 22 + j, C('slate', 3 if j % 5 else 2)); q.dot(x + 3, g - 22 + j, C('slate', 2)); q.dot(x, g - 22 + j, C('slate', 4 if j % 5 else 3))
    q.dot(22, g - 9, C('slate', 3)); q.dot(25, g - 9, C('slate', 2))
    ink(q); c.put(q, 0, 0)
    lay(c, lambda n: (n.map(23, g - 39, POT, key(blackiron='.ijJI')), n.line(33, g - 34, 38, g - 31, C('cocoa', 2))))
    c.line(38, g - 1, 48, g - 3, C('cocoa', 2)); c.line(44, g - 2, 47, g - 5, C('cocoa', 2))
    c.c[g + 1:] = -1
    ink(c)
    return stand(c, 25, [1, 1], soil='snow')


def ice_block():
    """Cut from the lake for the summer's fish. Something had fallen in the water before it froze."""
    c, yy, xx = canvas(56, 48)
    g = 40

    def block(n, x0, x1, top, foot, dx, dy, seed):
        k = noise(c.h, c.w, 9, seed, 16)
        front = (xx >= x0) & (xx <= x1) & (yy >= top) & (yy <= foot)
        up = poly(c.h, c.w, [(x0, top), (x0 + dx, top - dy), (x1 + dx, top - dy), (x1, top)]) & ~front
        flank = poly(c.h, c.w, [(x1, top), (x1 + dx, top - dy), (x1 + dx, foot - dy), (x1, foot)]) & ~front & ~up
        n.fill(flank, 'ice', np.where(k > .6, 2, 1)); n.fill(up, 'ice', np.where(k + (xx - x0) * .012 < .62, 5, 4)); n.fill(front, 'ice', np.where(k + (yy - top) * .012 < .56, 3, 2))
        n.fill(front & ((xx + yy > x0 + top + 14) & (xx + yy < x0 + top + 18)), 'ice', 3)
        n.fill(front & ((yy == top) | (xx == x0)), 'ice', 5); n.fill(front & (yy >= foot - 1), 'ice', 1); n.fill(front & (xx == x1), 'ice', 4)
        n.dot(x0, top, C('ice', 3)); n.dot(x1, foot - 4, C('ice', 2)); n.dot(x1, foot - 5, C('ice', 2))
    lay(c, block, 8, 28, 18, g, 6, 6, 3)
    letter = poly(c.h, c.w, [(12, 28), (20, 26), (21, 31), (13, 33)])
    c.fill(letter, 'ice', 4); c.shade(letter & ~move(letter, 0, -1), -2); c.line(12, 28, 17, 30, C('ice', 2)); c.line(17, 30, 20, 26, C('ice', 2))
    for pts in (((25, 18), (24, 22)), ((24, 22), (26, 26)), ((26, 26), (25, 33))):   # a crack, and the air it let in
        c.line(*pts[0], *pts[1], C('ice', 5))
    for x, y in ((11, 24), (11, 27), (12, 35), (18, 36)):
        c.rect(x, y, x, y + 1, C('ice', 4))
    lay(c, lambda n: (rod(n, [(41, 6), (35, g - 1)], .9, 'umber', 3), iron(n, rod(n, [(40, 9), (41, 5), (45, 5), (46, 8)], .9), 2, 3, .7)))
    lay(c, block, 31, 43, g - 10, g, 4, 4, 8)
    for x, y, dx, dy in ((10, 16, 5, -2), (16, 14, 4, 1), (5, g, 6, -2), (26, g, 7, -1), (32, g - 12, 4, 1), (22, g + 1, 5, -2), (44, g, 5, -1)):  # straw
        c.line(x, y, x + dx, y + dy, C('straw', 2)); c.dot(x + dx, y + dy, C('straw', 3))
    c.c[g + 1:] = -1
    return stand(c, 25, [2, 1], soil='snow')


def cairn():
    """Everybody who gets this far puts a stone on it. The rag says which way the wind was."""
    c, yy, xx = canvas(48, 62)
    g = 54
    lay(c, lambda n: rod(n, [(24, g - 24), (26, g - 45)], 1.1, GREY, 3))
    for k, (x, y, w, h, ramp) in enumerate(((5, g, 12, 7, S), (25, g, 13, 8, 'ash'), (14, g + 1, 14, 8, S), (9, g - 7, 13, 6, 'ash'), (21, g - 7, 11, 6, S), (12, g - 12, 16, 5, S), (15, g - 16, 9, 6, 'ash'), (21, g - 16, 7, 4, S), (14, g - 21, 13, 4, S), (18, g - 24, 7, 5, 'ash'))):
        q = Cel(c.w, c.h)
        rock(q, x, y, w, h, k * 3 + 1, ramp, 3)
        if k in (0, 3, 5, 8, 9):
            capped(q, q.a, 3, k, .45)
        ink(q); c.put(q, 0, 0)
    c.c[g + 1:] = -1
    rag = Cel(c.w, c.h)
    rag.map(26, g - 43, ['aab.............', 'aaabb....bb.....', '.abbbaaabbbbb...', '..abbbaaabbbbb..', '...cbbbccc..bbb.', '.....cc.......c.', '.ab.............', '..abb...bb......', '...abbbabbbb....', '.....cccc..bb...'], key(wine='.cba'))
    ink(rag); c.put(rag, 0, 0)
    return stand(c, 21, [1, 1], soil='snow', sway=[[26, g - 44, 17, 12]])


def ski_rack():
    """Three pairs and a half. There is a story about the half."""
    c, yy, xx = canvas(60, 62)
    g = 54
    for x in (5, 49):
        lay(c, lambda n: (post(n, x, 24, g, (4, 3, 1), GREY), n.rect(x, 23, x + 1, 23, C(GREY, 5))))
    lay(c, lambda n: plank(n, 3, 31, 54, 33, 3, 'cocoa'))

    def pair(n, x, top, lean, ramp, t, tip=None):
        """Strapped sole to sole and seen from their edge: they bow apart at the waist, and their tips part."""
        for y in range(top, g + 1):
            a, v = x + round(lean * (g - y) / (g - top)), (y - top) / (g - top)
            out = int(round(3.2 * np.clip(1 - v / .22, 0, 1) ** 1.8)) + (.34 < v < .8)
            for s, x0 in ((-1, a - 1 - out), (1, a + 1 + out)):
                r, tone = (tip, 3) if tip and v < .24 else (ramp, t)
                n.dot(x0, y, C(r, tone + 1 if r == ramp else tone)); n.dot(x0 + 1, y, C(r, tone - 1))
                if y == top:                                  # pointed
                    n.c[y, x0 + (s < 0)] = -1
        for v in (.26, .86):                                  # its two straps
            y = round(top + v * (g - top)); a = x + round(lean * (1 - v))
            n.rect(a - 1, y, a + 2, y + 1, C('cocoa', 1)); n.rect(a - 1, y, a, y, C('cocoa', 3))
        y = round(top + .58 * (g - top)); a = x + round(lean * .42)
        for x0 in (a - 4, a + 4):                             # bindings
            n.rect(x0, y - 1, x0 + 1, y + 2, C('cocoa', 3)); n.rect(x0, y + 2, x0 + 1, y + 2, C('cocoa', 1))

    def faced(n, foot, tip, top, ramp, t):
        """One board from the front, leaning: its point turned up, a loop of leather for the toe."""
        for y in range(top, g + 1):
            k, a = y - top, tip + round((foot - tip) * (y - top) / (g - top))
            tones = (None, t, None) if k == 0 else (t + 1, t, None) if k == 1 else (t + 1, t + 1, t) if k < 7 else (t - 1, t - 1, t - 2) if k == 7 else (t + 1, t, t - 1)
            for x, tone in enumerate(tones):
                if tone is not None:
                    n.dot(a + x, y, C(ramp, min(5, tone)))
            if k in (28, 29, 34):
                n.rect(a, y, a + 2, y, C('cocoa', {28: 3, 29: 1, 34: 1}[k]))

    def half(n):                                              # and the one that came home without its end
        for y in range(29, g + 1):
            n.dot(44, y, C('hide', 4)); n.dot(45, y, C('hide', 2))
        n.dot(45, 29, -1); n.c[29, 45] = -1; n.dot(44, 28, C('hide', 5)); n.rect(46, 38, 47, 41, C('cocoa', 3)); n.rect(46, 41, 47, 41, C('cocoa', 1))
    lay(c, half)
    lay(c, pair, 12, 14, 1, 'umber', 3, 'wine'); lay(c, pair, 40, 12, -1, GREY, 3)
    for x0, x1 in ((21, 19), (32, 35)):                       # a pair of poles, a hoop of withy near the foot of each
        lay(c, lambda n: (n.line(x0, 17, x1, g, C('umber', 4)), n.rect(x0, 17, x0, 20, C('cocoa', 2)), n.rect(x1 - 2, g - 5, x1 + 2, g - 5, C('hide', 4)), n.rect(x1 - 1, g - 4, x1 + 1, g - 4, C('hide', 2))))
    lay(c, faced, 31, 20, 7, 'hide', 3); lay(c, faced, 22, 33, 4, 'hide', 4)
    for x0, x1, y in ((3, 10, 24), (47, 54, 24), (41, 47, 31)):
        n = Cel(c.w, c.h); drift(n, x0, x1, y, 2.4); c.put(n, 0, 0)
    ink(c)
    return stand(c, 29, [3, 1], soil='snow')


def fur_rack():
    """An elk's hide, laced and scraped, and a wolf thrown over the rail beside it: a winter's work, and all of it still smells."""
    c, yy, xx = canvas(64, 58)
    g = 50
    for x in (6, 40):
        lay(c, lambda n: (post(n, x, 8, g, (4, 3, 1), GREY), n.rect(x, 7, x + 1, 7, C(GREY, 5))))
    lay(c, lambda n: rod(n, [(4, 43), (45, 41)], 1.2, GREY, 3))
    hide = [(21, 15), (26, 14), (29, 18), (36, 16), (38, 19), (34, 23), (33, 29), (35, 34), (38, 37), (35, 39), (30, 36), (25, 38), (20, 36), (14, 40), (12, 37), (16, 32), (15, 25), (11, 21), (13, 17), (19, 19)]
    skin = poly(c.h, c.w, hide)
    for (x0, y0), (x1, y1) in (((21, 15), (18, 12)), ((26, 14), (27, 12)), ((36, 16), (39, 14)), ((38, 19), (40, 21)), ((34, 24), (40, 27)), ((33, 30), (40, 32)), ((38, 37), (40, 38)), ((35, 39), (36, 41)), ((30, 36), (31, 41)),
                               ((25, 38), (24, 42)), ((20, 36), (19, 42)), ((14, 40), (13, 42)), ((12, 37), (9, 39)), ((16, 31), (9, 33)), ((15, 25), (9, 27)), ((11, 21), (9, 20)), ((13, 17), (9, 14))):
        c.line(x0, y0, x1, y1, C(HEMP, 5))                    # laced to its frame, tight here, slack there
    def elk(n):
        k, rim = noise(c.h, c.w, 7, 5, 6), skin & ~move(skin, 1, 1) | skin & ~move(skin, -1, -1) | skin & ~move(skin, 1, -1) | skin & ~move(skin, -1, 1)
        n.fill(skin, 'hide', np.where(np.hypot((xx - 22) / 9, (yy - 24) / 8) < .7 + k * .5, 5, np.where(xx + yy * .5 < 41 + k * 6, 4, 3)))
        n.fill(rim, 'cocoa', np.where(xx + yy < 52, 3, 2))    # the hair shows round its edge
        for x0, y0, x1, y1 in ((23, 19, 24, 26), (24, 26, 23, 32), (18, 21, 20, 23), (30, 21, 28, 24), (18, 34, 20, 31), (31, 33, 29, 31)):
            n.line(x0, y0, x1, y1, C('hide', 3))
        n.line(26, 26, 29, 31, C('cocoa', 1))                    # where the arrow went in, sewn up
        for x0, y0 in ((25, 28), (28, 27), (27, 30), (30, 30)):
            n.dot(x0, y0, C(P, 5))
    lay(c, elk)
    lay(c, lambda n: rod(n, [(3, 11), (58, 13)], 1.3, GREY, 3))
    lay(c, lambda n: post(n, 54, 10, g, (4, 3, 1), GREY))

    def wolf(n):                                              # doubled over the rail: dark along the back, pale down its sides, the hind legs and the tail hanging
        back, hair = np.abs(xx - 48), (yy + xx * 2) % 5
        m = (back <= 5 + (hair == 0)) & (yy >= 9 + (back == 5)) & (yy <= 21 + np.array([4, 2, 3, 0, 1, 3, 2, 0, 4, 2, 3, 4])[np.clip(xx - 43, 0, 11)])
        legs = (back >= 3) & (back <= 5) & (yy > 18) & (yy <= 33 - (xx > 48) * 3 - (back == 5))
        wide = 3.3 * np.sin(np.clip((yy - 19) / 27, 0, 1) ** 1.3 * np.pi) ** .7
        tail = (np.abs(xx - 48 - (yy > 36)) <= wide + (hair == 1) * .7 - .3) & (yy > 21) & (yy < 45)
        n.fill(m | legs, 'pelt', np.where(back <= 1 + (hair < 2), 1, np.where(xx < 48, 4, 3)) + (yy < 11)); n.fill(legs & (yy > 28 - (xx > 48) * 3), 'pelt', 5)
        n.fill(m & (yy == 15), 'pelt', np.where(back <= 2, 0, 2))
        n.fill(grow(tail) & ~tail & (yy > 24) & (m | legs), 'ink', 0)
        n.fill(tail, 'pelt', np.where(yy > 38 - (hair < 2), 1, np.where(xx < 48 + (hair < 2), 4, 2)))
    lay(c, wolf)
    for x in (6, 40):
        lay(c, lambda n: (n.rect(x - 1, 9, x + 3, 9, C(HEMP, 5)), n.rect(x - 1, 10, x + 3, 10, C(HEMP, 2)), n.rect(x - 1, 11, x + 3, 11, C(HEMP, 4)), n.rect(x - 1, 12, x + 3, 12, C(HEMP, 1))))
    n = Cel(c.w, c.h); drift(n, 13, 24, 9, 2.4); drift(n, 29, 35, 10, 2); c.put(n, 0, 0)
    ink(c)
    return stand(c, 30, [3, 1], soil='snow')


# ------------------------------------------------------------------ the old road

def logs_seat():
    """Half an oak, flat side up, and a hundred years of people waiting for the coach."""
    c, yy, xx = canvas(58, 36)
    g = 29
    lay(c, rock, 8, g, 10, 6, 4, S); lay(c, rock, 33, g, 11, 6, 9, S)

    def half(n):
        low = 24 - np.round(2.2 * np.clip(np.abs(xx - 25) / 21, 0, 1) ** 6)
        bark = (xx >= 5) & (xx <= 45) & (yy >= 14) & (yy <= low)
        k = noise(c.h, c.w, 9, 4, 3)
        n.fill(bark, 'cocoa', np.where(yy < 18, 3, np.where(yy < 22, 2, 1)) - (k > .64) + (k < .24))
        for x, y, long in ((8, 18, 9), (20, 20, 12), (33, 17, 8), (12, 22, 8), (27, 23, 9)):   # its furrows
            n.rect(x, y, x + long, y, C('cocoa', 0)); n.rect(x + 1, y + 1, x + long - 2, y + 1, C('cocoa', 3 if y < 20 else 2))
        seat = poly(c.h, c.w, [(5, 13), (8, 9), (48, 9), (45, 13)])
        n.fill(seat, 'hide', np.where(xx < 32, 4, 3)); n.fill(seat & (yy == 13), 'hide', 2)
        n.fill(seat & (np.hypot((xx - 26) / 14, (yy - 11) / 2.2) < 1), 'hide', 5)              # where one sits
        for x0, x1, y in ((9, 16, 11), (38, 45, 10), (34, 41, 12)):
            n.rect(x0, y, x1, y, C('hide', 3 if x0 < 20 else 2))
        end = poly(c.h, c.w, [(45, 13), (48, 9), (49, 14), (48, 19), (45, 23)])
        n.fill(end, 'hide', 3); n.fill(end & (xx == 48), 'hide', 2); n.line(46, 13, 47, 18, C('hide', 1)); n.line(47, 12, 46, 20, C('hide', 2))
    lay(c, half)
    c.map(17, 15, ['a.a.b..', 'aaa.b..', 'a.a....', 'a.a..b.'], {'a': C('cocoa', 0), 'b': C('cocoa', 1)})                         # one of two initials
    for x, y, n in ((6, 13, 5), (6, 14, 4), (7, 15, 3), (40, 22, 5), (41, 23, 3)):                  # moss on the side nobody sits
        c.rect(x, y, x + n - 1, y, C('moss', 4 if y < 14 else 3 if y < 20 else 2))
    for x, y in ((33, 19), (36, 21)):                          # and what grows on old oak
        lay(c, lambda n: (n.rect(x, y, x + 4, y, C('hide', 5)), n.rect(x + 1, y + 1, x + 4, y + 1, C('hide', 3))))
    ink(c)
    return stand(c, 26, [3, 1])


def kite_tree():
    """It has been up there since the spring before last."""
    tree = trees.small_oaks()['oak_small_2']
    c = Cel(tree.w + 16, tree.h + 14)
    c.put(tree, 6, 13)
    yy, xx = M.grid_of(c)
    A, B, D, E = (25, 3), (33, 14), (18, 28), (14, 10)        # its corners: it hangs askew

    def kite(n):                                              # one flat cloth on two sticks, a corner of it gone
        m = poly(c.h, c.w, [A, B, D, E]) & ~poly(c.h, c.w, [(34, 13), (28, 14), (26, 17), (27, 19), (23, 22), (26, 28)])
        low = (yy - E[1]) * (B[0] - E[0]) - (xx - E[0]) * (B[1] - E[1]) > 0
        n.fill(m, 'wine', np.where(low, 2, 3)); n.fill(m & ~low & (xx + yy < 34), 'wine', 4)
        n.fill(m & low & ~move(low, 0, 1), 'wine', 1)         # the stick's shadow on it
        n.line(*E, *B, C(GREY, 5)); n.line(*A, *D, C(GREY, 4))
        n.line(17, 13, 17, 15, C('hide', 4)); n.line(18, 12, 18, 14, C('hide', 5)); n.dot(16, 14, C('hide', 4))   # a patch: it has been mended before
    lay(c, kite)
    tail = slack(18, 29, 24, 36, 0) + slack(24, 37, 21, 46, 0)
    for x, y in tail:
        c.dot(x, y, C('ivory', 3)); c.dot(x, y + 1, C('leaf', 1)) if 0 < y + 1 < c.h and c.c[y + 1, x] >= 0 else None
    for (x, y), ramp, t in (((19, 31), 'slate', 3), ((23, 38), 'hide', 5), ((20, 44), 'wine', 3)):   # what is left of its rags
        lay(c, lambda n: (n.rect(x, y, x + 1, y, C(ramp, t)), n.rect(x + 1, y + 1, x + 2, y + 1, C(ramp, t - 1)), n.dot(x + 3, y, C(ramp, t))))
    return stand(c, tree.foot[0] + 6, [1, 1], sway=[[8, 13, tree.w - 3, 28]])


HAT = ['......aaab.......', '.....aaaabb......', '.....aaaabbb.....', '.....ccccccc.....', '.aaaaabbbbbbbb...', 'aaabbbbbbbbbbbbb.', '...ccc....ccccbbb']


def scarecrow_reach():
    """It never scared anybody, so it was given a better job: it shows the way."""
    c, yy, xx = canvas(54, 54)
    g = 46
    lay(c, lambda n: post(n, 23, 16, g, (4, 3, 1), GREY))
    lay(c, lambda n: rod(n, [(7, 23), (45, 19)], 1.1, GREY, 3))
    for x, y, s in ((8, 23, -1), (43, 19, 1)):                 # straw out of its cuffs: one hand hangs, one points
        for dx, dy in (((-4, 3), (-3, 5), (-1, 6), (-5, 1)) if s < 0 else ((6, -1), (7, 1), (5, 2), (6, -3))):
            c.line(x, y, x + dx, y + dy, C('straw', 2)); c.dot(x + dx, y + dy, C('straw', 3)); c.dot(x + s, y + 1, C('straw', 1))
    def coat(n):
        top = 23 - (xx - 7) * .105
        arm = (xx >= 9) & (xx <= 42) & (yy >= np.round(top - 2.4)) & (yy <= np.round(top + 2.4 + (np.abs(xx - 25) < 10) * 2 + (np.abs(xx - 13) < 4) * 1.4))
        hem = 40 - np.array([0, 1, 3, 0, 1, 5, 2, 0, 0, 2, 1, 4, 0, 1])[xx % 14] * .8
        body = (yy >= 20) & (yy <= hem) & (xx >= 17 - (yy - 20) * .1) & (xx <= 32 + (yy - 20) * .12)
        u, v = np.clip((xx - 15) / 20, 0, 1), np.clip((yy - 20) / 20, 0, 1)
        n.fill(arm, 'soot', np.where(yy < top - .6, 3, np.where(yy < top + 1.6, 2, 1)) - (xx > 34)); 
        for x in (12, 16, 36, 39):                            # the sleeve hangs from its stick in creases
            n.shade(arm & (np.abs(xx - x - (yy - top) * .5) < .6), -1)
        hang(n, body, u, v, ((-.05, -.08), (.2, .16), (.42, .4), (.55, .58), (.74, .78), (1.05, 1.1)), 'soot', 2)
        n.fill(body & (np.abs(xx - 25 + (yy - 20) * .06) < .6), 'soot', 0)
        for y in (27, 32):
            n.dot(27, y, C('hide', 4))
    lay(c, coat)
    patch(c, 18, 31, 5, 5, 'hide', 3, .1); patch(c, 29, 34, 4, 4, 'slate', 2)
    def head(n):                                              # a flour sack, tied; it has slipped to one side
        m = poly(c.h, c.w, [(20, 18), (19, 12), (21, 8), (27, 7), (31, 10), (31, 15), (28, 18)])
        n.fill(m, 'hide', np.where(xx + yy * .6 < 30, 5, np.where(xx + yy * .4 < 34, 4, 3))); n.shade(m & ~move(m, 0, -1), -1)
        for x0, y0, x1, y1 in ((22, 17, 21, 14), (25, 17, 25, 15), (28, 17, 29, 13)):
            n.line(x0, y0, x1, y1, C('hide', 2))
        n.rect(21, 18, 28, 19, C(HEMP, 4)); n.rect(21, 19, 28, 19, C(HEMP, 2))
        n.map(20, 20, ['a.abb.bc', '.abab.bc', '..a..b..'], key(hide='..cba'))
    lay(c, head)
    lay(c, lambda n: n.map(17, 4, HAT, {'a': C('cocoa', 3), 'b': C('cocoa', 2), 'c': C('cocoa', 1)}))
    lay(c, lambda n: n.map(19, 20, ['rrrr....', '.rRrrd..', '..rrd...', '..rrd...', '...rd...', '...rrd..', '....d...'], {'r': C('wine', 2), 'R': C('wine', 3), 'd': C('wine', 1)}))
    ink(c)
    c.put(lined(walls.JACKDAW, {'n': C('lilac', 0), 'N': C('ink', 1), 'k': INK}), 9, 13)
    return stand(c, 24.5, [1, 1], sway=[[14, 20, 20, 21]])


def wreck_cart():
    """It lost a wheel, then an axle, then its owner. Bindweed has the lease."""
    c, yy, xx = canvas(76, 58)
    g = 49
    hoops = ((12, 8), (25, 9), (38, 13), (49, 18))
    for x, y in hoops:
        lay(c, lambda n: rod(n, [(x - 2, 35), (x - 2, y + 6), (x, y + 1), (x + 2, y)], 1, GREY, 2))
    ragged = np.array([0, 1, 1, -1, -3, -2, 0, 1, 2, 2, 0, -2, -5, -3, -1, 0, 1])[xx % 17]

    def cover(n):
        """Canvas on its hoops: it peaks at each, sags between them, and has let go of its hem."""
        top = np.interp(xx, (8, 11, 18, 24, 31, 37, 42), (12, 7, 10, 8, 12, 12, 16))
        low = 28 + ragged + (xx > 30) * -3
        m = (xx >= 8) & (xx <= 41) & (yy >= np.round(top)) & (yy <= low)
        n.fill(m & (yy > top + 3), 'ink', 0)                  # through its tears one sees the dark
        m &= ~poly(c.h, c.w, [(28, 14), (33, 15), (36, 20), (33, 23), (35, 28), (29, 28), (30, 22)]) & ~poly(c.h, c.w, [(14, 30), (16, 21), (18, 30)]) & ~((xx > 38) & (yy > 20 + (xx % 3) * 2))
        t = 4 - (xx > 14) * (xx < 24) * (yy < top + 5) * 1 - (xx > 26) - (xx > 38)
        t = creased(t, n, 11, 8, ((82, 17), (58, 15)))
        t = creased(t, n, 24, 9, ((112, 17), (84, 19), (62, 9)))
        t = creased(t, n, 37, 13, ((105, 14),))
        n.fill(m, 'silt', tidy(np.clip(t - (yy > low - 2), 1, 5), m, 2))
        n.fill(m & (yy > 23) & (noise(c.h, c.w, 5, 7) > .62), 'moss', 3)
        patch(n, 17, 15, 6, 5, 'slate', 3, .2)
        for x, y0, y1 in ((32, 15, 21), (33, 21, 25)):        # a strip of it still hangs
            n.rect(x, y0, x + 1, y1, C('silt', 3)); n.rect(x + 1, y0, x + 1, y1, C('silt', 2))
    lay(c, cover)

    def bed(n):
        d = yy - np.round(27 + (xx - 7) * .2)
        m = (xx >= 6) & (xx <= 53) & (d >= 0) & (d < 11)
        n.fill(m, GREY, np.select([d < 1, d < 4, d < 5, d < 9, d < 10], [4, 3, 1, 2, 0], 1) - (xx > 42)); n.shade(m & (noise(c.h, c.w, 7, 12, 2) > .7) & (d > 0) & (d < 9), -1)
        n.fill(m & (d > 4) & (d < 9) & (xx > 30 + d % 3) & (xx < 38 + d % 2), 'ink', 0)      # a board is gone
        for x in (8, 23, 39, 51):
            n.fill(m & (xx >= x) & (xx <= x + 1), GREY, np.where(xx == x, 4, 1))
        n.fill(m & (d < 2) & (noise(c.h, c.w, 5, 22, 90)[0][None, :] > .6), 'moss', np.where(d < 1, 4, 3))
    lay(c, lambda n: rod(n, [(50, 41), (58, g - 1), (62, g)], 1.1, GREY, 2))
    lay(c, bed)
    lay(c, lambda n: rod(n, [(52, 38), (60, 43), (67, g - 1)], 1.2, GREY, 3))

    def wheel(n, cx, cy, r, squash, missing=(), broken=None):
        rx = r * squash
        a = np.degrees(np.arctan2((cy - yy) / r, (xx - cx) / rx)) % 360
        rim = ellipse(c.h, c.w, cx, cy, rx, r) & ~ellipse(c.h, c.w, cx, cy, rx - 2.4, r - 2.4)
        if broken:
            rim &= ~((a > broken[0]) & (a < broken[1]))
        n.fill(rim, 'cocoa', np.where(xx + yy < cx + cy, 4, 3)); n.fill(rim & ~ellipse(c.h, c.w, cx, cy, rx - 1, r - 1), 'blackiron', np.where(xx + yy < cx + cy - 3, 3, 2))
        for k in range(8):
            if k not in missing:
                b = np.radians(k * 45 + 10)
                n.line(cx, cy, round(cx + (rx - 2) * np.cos(b)), round(cy - (r - 2) * np.sin(b)), C('cocoa', 3))
        n.rect(cx - 1, cy - 1, cx + 1, cy + 1, C('cocoa', 3)); n.rect(cx - 1, cy - 1, cx, cy - 1, C('cocoa', 4)); n.dot(cx, cy, C('blackiron', 3)); n.dot(cx + 1, cy + 1, C('cocoa', 1))
    lay(c, wheel, 17, g - 9, 10, 1, (5,))
    lay(c, wheel, 45, g - 7, 9, .72, (1, 2, 3, 0), (40, 128))
    c.c[g + 1:] = -1
    for k, (x, y) in enumerate(((49, 38), (50, 34), (48, 31), (49, 27), (47, 24), (49, 21), (50, 17), (46, 28), (52, 24), (51, 30), (8, 40), (6, 43), (8, 46), (27, 47), (29, 44))):  # bindweed
        c.map(x, y, (['ab.', 'bbc', '.c.'], ['.ab', 'abb', '.cc'], ['pa.', 'abc', '.b.'])[k % 3], {'a': C(LEAF, 4), 'b': C(LEAF, 3), 'c': C(LEAF, 2), 'p': C('ivory', 4)})
    ink(c)
    return stand(c, 32, [3, 1])


def stairs_rock():
    """Steps cut in the rock by people who came back every evening."""
    c, yy, xx = canvas(48, 54)
    g = 44
    c.rect(9, 8, 38, g, C(S, 1))
    for k, y in enumerate(range(8, g, 6)):
        n = noise(c.h, c.w, 6, k + 3, 90)[0][None, :]
        dip = np.round(1.7 * np.sin(np.clip((xx - 10) / 27, 0, 1) * np.pi) + (n - .5) * 1.8)      # feet have worn it down
        d = yy - y - dip
        m = (xx >= 9) & (xx <= 38) & (d >= 0) & (d < 8) & (yy <= g)
        t = np.select([d < 1, d < 4, d < 5], [5, 4, 2], 1) - ((xx > 30) & (d < 4))
        c.fill(m, S, t); c.fill(m & (d > 0) & (d < 3) & (np.abs(xx - 23 - k % 3) < 7 + n * 3), S, 5)
        x = (14, 31, 19, 28, 13, 33)[k % 6]
        c.fill(m & (np.abs(xx - x - (yy - y) // 3) < .6) & (d > 0), S, 2)
        c.fill(m & (d < 2) & ((xx < 12 + n * 4) | (xx > 37 - n * 5)), 'moss', np.where(d < 1, 4, 3))
    for q, (pts, heart) in enumerate((([(6, 24), (6, 10), (9, 5), (14, 9), (13, 24)], (9, 13)), ([(35, 22), (34, 8), (39, 4), (42, 10), (42, 22)], (38, 11)),
                                      ([(5, g), (4, 28), (8, 21), (13, 25), (14, 37), (13, g)], (8, 30)), ([(35, g), (35, 27), (39, 19), (43, 27), (44, g)], (38, 29)))):
        m = lump(c, pts, heart, seed=1)
        crust(c, m, min(x for x, _ in pts), max(x for x, _ in pts), 3, q + 2, 'moss', (4, 3, 2, 1))
    ink(c)
    return stand(c, 23.5, [2, 2], flat=True)

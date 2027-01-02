"""The five houses of Pixelheim that matter: the inn, the town hall, the forge, the store, the still-house; the last one
burnt, and the forge going up again (the other ruins and frames are in ruins.py).
Run it: it packs them as `houses_town`."""
from masonry import *
from ruins import BOUGH, HOOP, back_wall, close, corners, done, ember, fallen, heap, hearth, ladder, pale, planks, puddle, raised, ruin, shelf

DRAGON = '''
...........aa..
..........ab...
.........ab....
.....aaaabb....
...aaabbbbbb...
.aabbkbbbbbbc..
abbbbbbbbccbbc.
abbbccccb.cbbbc
.w.w......abbbc
.rrrrr...aabcbc
.w..ww..aabbbcc
bbbbbbbbbabcbbc
.cccccccc.bbbbc
.........aabcbc
........aabbbcc'''.split()
LOFT = '''
.....TTTTT.....
...TTkkkkkRR...
..TkkgGtgGkkR..
.TkgGhgtghGgdR.
TkgGhggtgGggdkR
TkGhggGtGggGdkR
TkttttttttttttR
TkhGggGthGggdkR
TkGggGgtGggGdkR
TkggGggtggGgdkR
TkgGgcdtgGcddkR
TkggcCdtgcCddkR'''.split()
CAT = '''
.o...o......
.oo.oo......
.ooooo......
.oqoqo......
.ooooo...oo.
..ooo.....oo
.ooqoo....oO
.oooooo...oO
oooqoooo.ooO
oooooooOooO.
oowoowoOOO..
.OO.OOOO....'''.split()


def barrel(c, x, y, w=13, h=16):
    """Standing: `x` its left side, `y` its last row."""
    mid = x + (w - 1) / 2
    for j in range(h):
        r = w / 2 - .9 + .9 * np.sin(np.pi * j / (h - 1))
        for i in range(int(round(mid - r)), int(round(mid + r)) + 1):
            f = (i - mid) / r
            t = (4 if f < -.45 else 3 if f < .25 else 2 if f < .7 else 1) - (i % 4 == 0)
            c.dot(i, y - h + 1 + j, C('stone', max(0, t - 1)) if j in (4, h - 4) else C('timber', t))
    c.fill(ellipse(c.h, c.w, mid, y - h + 1, w / 2 - 1, 1.9), 'timber', 4); c.fill(ellipse(c.h, c.w, mid, y - h + 1, w / 2 - 2.4, 1), 'timber', 3)


def stood(c, x, y, draw, w=40, h=40):
    """Something that stands before the house, with its own plum line round it: `draw(cel)` paints it on a small canvas laid
    at `x`, `y`, one row up, so that its line is on the ground and not under it."""
    one = Cel(w, h)
    draw(one)
    one.outline()
    c.put(one, x, y - 1)


LOG = '''
.aaa..
aaabb.
aabcab
aabbab
.babb.
..bb..'''.split()
BIG_LOG = '''
..aaaa..
.aaaaab.
aaabbaab
aabccbab
aabcabab
aaabbabb
.abaabb.
..bbbb..'''.split()


def logs(c, x0, y0, x1, y1, seed):
    """A winter's wood, cut ends towards us, no two the same age."""
    g = rng(seed)
    pile = Cel(x1 - x0 + 1, y1 - y0 + 1)
    pile.rect(0, 0, pile.w, pile.h, C('timber', 0))
    def end(x, y, rows, t):
        pile.map(x, y, rows, {'a': C('timber', t), 'b': C('timber', t - 1), 'c': C('timber', t - 2)}, flip=g.random() < .3)
    for k, y in enumerate(range(pile.h - 6, -6, -5)):
        for x in range(-3 * (k % 2), pile.w, 6):
            end(x, y, LOG, int(g.choice([3, 4, 4, 5])))
    end(2, pile.h - 9, BIG_LOG, 4); end(12, pile.h - 19, BIG_LOG, 5)
    c.put(pile, x0, y0)


def open_door(c, cx, y, w=20, h=30, ramp='water'):
    """The inn's: its leaf folded back on the wall, a fire deep inside, a step hollowed by feet. Returns its opening."""
    yy, xx = grid_of(c)
    x0, x1, y1 = cx - w // 2, cx - w // 2 + w - 1, y - 3
    y0 = y1 - h + 1
    way = (xx >= x0) & (xx <= x1) & (yy >= y0) & (yy <= y1) & ~((yy == y0) & ((xx < x0 + 3) | (xx > x1 - 3))) & ~((yy == y0 + 1) & ((xx < x0 + 1) | (xx > x1 - 1)))
    frame = grow(grow(way)) & (yy <= y1)
    c.fill(frame, 'timber', 2); c.fill(frame & ((xx < x0) | (yy < y0 - 1)), 'timber', 4); c.fill(grow(way) & (yy <= y1), 'timber', 0)
    warm = np.hypot((xx - x1 + 4) / 13, (yy - y1 + 7) / 13) + (noise(c.h, c.w, 4, 111) - .5) * .5
    c.fill(way, 'ink', 0); c.fill(way & (warm < 1.25), 'timber', 0); c.fill(way & (warm < .8), 'timber', 1)
    c.glow = np.where(way, np.where(warm < 1.0, C('flame', 3), np.where(warm < 1.75, C('flame', 2), C('flame', 1))), c.glow)
    for x, up, n, t in ((7, 3, 8, 0), (6, 4, 6, 1), (6, 5, 6, 2), (5, 6, 4, 2), (5, 7, 3, 1), (3, 8, 1, 1), (5, 9, 1, 0)):
        c.rect(x1 - x, y1 + 1 - up, x1 - x + n - 1, y1 + 1 - up, C('flame', t))
        c.glow[y1 + 1 - up, x1 - x:x1 - x + n] = C('flame', min(4, t + 2))
    a = x0 - 10
    for i, t in enumerate((4, 3, 2, 1, 2, 2, 1, 0)):
        c.rect(a + i, y0, a + i, y1, C(ramp, t))
    c.rect(a, y0, a + 7, y0, C(ramp, 4))
    for k in (y0 + 4, y1 - 6):
        c.rect(a + 1, k, a + 7, k + 1, C('stone', 1)); c.rect(a + 1, k, a + 5, k, C('stone', 3))
    c.dot(a + 2, y0 + 15, C('flame', 3)); c.dot(a + 2, y0 + 16, C('flame', 1))
    c.rect(x0 - 7, y - 2, x1 + 7, y, C('stone', 2)); c.rect(x0 - 6, y - 2, x1 + 6, y - 1, C('stone', 4)); c.rect(x0 + 1, y - 2, x1 - 1, y - 2, C('stone', 5)); c.rect(cx, y - 1, cx, y, C('stone', 2))
    return [x0, y0, x1, y1]


def inn():
    """Sela's, 13 x 8, the door in column 6: a long house, a bay that comes to meet you, a wood store at its side."""
    c, p = plot(13, 8)
    cx = p.door(6)
    yy, xx = grid_of(c)
    dx = np.abs(xx - cx)
    # ---- the wood store, lower, on the left: a winter's logs and the axe in its block
    c.rect(12, 136, 52, p.y, C('timber', 0))
    logs(c, 14, 143, 35, p.y, 7)
    c.shade((xx < 53) & (yy < 146) & (yy > 135), -1)
    for x in (12, 35):
        beam(c, x, 136, x, p.y)
    c.rect(41, 160, 48, p.y, C('timber', 2)); c.rect(41, 160, 42, p.y, C('timber', 3)); c.rect(41, 159, 48, 160, C('timber', 4)); c.rect(47, 161, 48, p.y, C('timber', 1))
    c.line(46, 158, 42, 149, C('timber', 4)); c.line(47, 158, 43, 149, C('timber', 2)); c.map(44, 155, ['.ii', 'iIi', 'iii', '.i.'], {'i': C('stone', 3), 'I': C('stone', 5)})
    slope(c, 7, 62, 66, 135, 5)
    # ---- the long house
    wall(c, 52, 128, p.x1, 160, 11, 11)
    for x in (52, 154, 217):
        beam(c, x, 128, x, p.y - 7)
    beam(c, 55, 153, 78, 153); beam(c, 157, 153, 216, 153)
    rubble(c, 52, 158, p.x1, p.y, 4)
    window(c, 59, 138); shutter(c, 55, 138, 12, 4); shutter(c, 75, 138, 12, 4, False)
    window(c, 181, 137, OPEN); shutter(c, 175, 137, 12, 6); shutter(c, 202, 137, 12, 6, False)
    c.rect(179, 148, 203, 149, C('timber', 5)); c.rect(179, 150, 203, 150, C('timber', 2))
    c.map(185, 141, LOAF, LOAF_KEY)
    c.shade((yy >= 151) & (yy < 153) & (xx > 179) & (xx < 206), -1)
    m, rr, cc, tone = slope(c, 48, 224, 46, 130, 73)
    verge = m & ~move(m, 1, 0) & (yy > 66)
    c.fill(verge, 'tile', 1); c.fill(move(verge, 1, 0) & m, 'tile', 5); c.shade((move(verge, -1, 0) | move(verge, -2, 0)) & ~m, -1)
    # where the dragon's went they ran out of clay: a few slates, a few tiles still pale
    slate = m & (np.hypot((xx - 206) / 15, (yy - 107) / 9) + (rng(5).random((60, 160))[rr, cc] - .5) * .5 < 1)
    c.fill(slate, 'stone', tone - 1)
    c.shade(m & np.isin(rr * 100 + cc, [1120, 1124, 619, 620, 721, 1317, 1318]), 1)
    # what the bay's roof and the chimney keep from the sun
    c.shade(m & (xx > cx) & (yy - 62 - (xx - cx) * .62 > 0) & (xx - cx < 60 + (yy - 90) * .25), -1)
    c.shade(m & (xx > 76) & (yy > 50 + (xx - 76) * .9) & (yy < 68 + (xx - 76) * .9) & (xx < 96), -1)
    for x, y, n in ((198, 94, 7), (207, 100, 5), (191, 112, 4), (212, 124, 9), (200, 124, 5), (58, 124, 6), (54, 106, 4), (82, 72, 6), (163, 124, 5), (30, 128, 6), (14, 116, 4)):
        moss(c, x, y, n)
    smoke = chimney(c, 62, 10, 66, 21, 16)
    # ---- a traveller's room under the tiles
    gx = 189
    front = gable(c, gx, 70, 16, 18, 141)
    small = (yy > front + 2) & (np.abs(xx - gx) <= 11) & (yy <= 96)
    c.fill(small, 'plaster', np.where(yy - front < 5, 2, 4)); c.rect(gx - 11, 93, gx + 11, 96, C('timber', 3)); c.rect(gx - 11, 93, gx + 11, 93, C('timber', 4)); c.rect(gx - 11, 96, gx + 11, 96, C('timber', 0))
    barge(c, gx, 70, 16)
    window(c, gx - 5, 83, ATTIC)
    c.shade(m & (xx > gx + 11) & (xx < gx + 17) & (yy > 84) & (yy < 100), -1)
    # ---- the bay's roof, and its front
    front = gable(c, cx, 82, 46, 28, 91)
    under = yy - front
    face = (under > 2) & (dx <= 37) & (yy <= 160)
    n = .6 * noise(c.h, c.w, 12, 101, 7) + .4 * noise(c.h, c.w, 4, 102, 3)
    t = np.where(n > .62, 5, np.where(n < .3, 3, 4))
    t = np.where(under < np.where(xx < cx, 9, 6), 2, t); t = np.where(under < 5, 1, t)
    t = np.where((yy > 126) & (yy < 130), np.minimum(t, 3), t)
    c.fill(face, 'plaster', tidy(t, face, 2))
    c.shade((xx > 153) & (xx < 162 + (yy - 130) * .12) & (yy > 130) & (yy <= p.y), -1)  # the bay's shade on the long house
    beam(c, 79, 126, 79, 158); beam(c, 151, 126, 151, 158, burnt=True)
    rubble(c, 78, 157, 154, p.y, 31, 3, 4)
    beam(c, 79, 123, 153, 123)
    c.shade((yy >= 123) & (yy <= 125) & (xx > 136) & (xx < 154), -2)  # charred in the fire, kept
    beam(c, 91, 122, 97, 115, 2); beam(c, 141, 122, 135, 115, 2)
    window(c, cx - 7, 99, LOFT)
    flower_box(c, cx - 10, 112, 21, 5)
    barge(c, cx, 82, 46)
    d = open_door(c, cx, p.y)
    lamp = lantern(c, cx + 14, 138)
    sign = bracket(c, 154, 137)
    # the loaf is just out: its steam climbs over the frame
    for x, y, n, t in ((191, 140, 2, 5), (190, 139, 2, 5), (190, 138, 2, 5), (191, 137, 1, 5), (192, 136, 1, 5), (192, 135, 2, 5), (192, 134, 2, 4), (191, 133, 2, 4), (191, 132, 1, 4)):
        c.rect(x, y, x + n - 1, y, C('plaster', t))
    # the rose that came back
    leafy(c, [(80, 158, 4, 22), (78, 150, 3, 12), (81, 142, 3, 12), (79, 134, 4, 16), (84, 128, 4, 14), (75, 129, 3, 9), (88, 121, 3, 8)], 7,
          flowers=[(78, 133), (83, 127), (80, 142), (76, 129), (81, 154), (78, 147), (88, 119)])
    # a bench in the sun, and one boot that found a use
    def bench(o):
        o.rect(1, 6, 22, 8, C('timber', 3)); o.rect(1, 6, 22, 6, C('timber', 5)); o.rect(1, 8, 22, 8, C('timber', 1))
        for x in (3, 18):
            o.rect(x, 9, x + 2, 13, C('timber', 2)); o.rect(x, 9, x, 13, C('timber', 4))
        o.map(8, 0, ['..rR.', '.RrgR', '..g..', '.bbb.', '.bBb.', '.bbbb'], {'r': C('red', 3), 'R': C('red', 4), 'g': C('leaf', 4), 'b': C('timber', 2), 'B': C('timber', 3)})
    stood(c, 53, p.y - 13, bench, 24, 15)
    # what the still-house sends over, and who watches the loaf
    stood(c, 201, p.y - 18, lambda o: barrel(o, 1, 18), 15, 20)
    stood(c, 213, p.y - 17, lambda o: barrel(o, 1, 17), 15, 19)
    stood(c, 206, p.y - 28, lambda o: o.map(1, 1, CAT, {'o': C('hair', 2), 'O': C('hair', 1), 'q': C('hair', 0), 'w': C('plaster', 4)}), 14, 14)
    for x, flip in ((42, False), (211, True)):
        c.map(x, 29, DRAGON, {'a': C('timber', 5 - flip), 'b': C('timber', 4 - flip), 'c': C('timber', 2 - flip), 'k': INK, 'w': C('timber', 5), 'r': C('timber', 0)}, flip=flip)
    c.outline(); rooted(c, p.y, int(c.a.sum()), d)
    return c, p.facts(d, [smoke], lamp, sign)


CLOCK = '''
....ggggg....
..ggwwkwwgg..
.gwwwwwwwwwg.
.gwwwwwwwwwg.
gwwwwwwwwwwwg
gwwwwwwwwwwwg
gkwwwwwwwwwkg
gwwwwwwwwwwwg
gwwwwwwwwwwWg
.gwwwwwwwwWg.
.gwwwwwwwWWg.
..ggWWkWWgg..
....ggggg....'''.split()
BELL = '''
....y....
...yYo...
..yYYoo..
..yYYoo..
..yYYooO.
.yYYYoooO
yYYYooooO
....k....'''.split()
BUCKET = '''
.kkkk.
k....k
444332
433332
.3332.
.3321.'''.split()
PENNANT = '''
TTTTTTTT
.RrrrrX.
.RrrrrX.
.RyyyrX.
.RywyrX.
.RyyyrX.
.RrrrrX.
.RrrrrX.
.RrrrrX.
.RrrrrX.
.RrrrrX.
.RrrrrX.
.Rr..rX.
.R....X.'''.split()


def hall():
    """The town hall, 11 x 6, the door in column 5: the only house the fire left standing. It licked one corner."""
    c, p = plot(11, 6)
    cx = p.door(5)
    yy, xx = grid_of(c)
    dx = np.abs(xx - cx)
    # ---- dressed stone, and the windows of people with ledgers
    ashlar(c, p.x0, 98, p.x1, p.y, 7, 4)
    c.rect(p.x0, 129, p.x1, p.y, C('stone', 2)); c.rect(p.x0, 129, p.x1, 129, C('stone', 5)); c.rect(p.x0, 130, p.x1, 130, C('stone', 3))
    for x in range(p.x0 + 9, p.x1, 17):
        c.rect(x, 131, x, p.y, C('stone', 1))
    for x, whole in ((21, True), (45, True), (141, True), (165, False)):
        window(c, x, 109, lit=whole)
        shutter(c, x - 4, 109, 12, 4, ramp='woad'); shutter(c, x + 15, 109, 12, 4, False, 'woad')
    c.line(165, 118, 180, 112, C('timber', 4)); c.line(165, 119, 180, 113, C('timber', 3)); c.line(165, 120, 180, 114, C('timber', 1))  # boarded since that night
    m, rr, cc, _ = slope(c, 6, 193, 54, 100, 31, 'stone', hip=26, lip=SLATE, sag=1.5)
    # ---- the corner the fire reached: tongues of soot, slates gone, the battens showing
    lick = 16 * noise(c.h, c.w, 5, 34, 9) + 6 * noise(c.h, c.w, 2, 35, 5)
    for more, by in ((0, -1), (9, -1), (20, -1)):  # from the eave's corner: down the wall, up the slates
        c.shade((yy > 100) & (yy - 100 < (xx - 158) * 1.15 + lick - 8 - more), by)
        c.shade((yy <= 100) & (100 - yy < (xx - 146) * .9 + lick - 8 - more), by)
    holes = m & np.isin(rr * 100 + cc, [521, 522, 622, 623, 624, 723])
    c.fill(holes, 'timber', np.where((yy - 54) % 4 == 0, 2, 0))
    # ---- the front: plaster and old oak, a balcony to speak from
    front = gable(c, cx, 58, 35, 14, 41, 'stone', SLATE)
    under = yy - front
    side = (dx <= 35) & (xx < cx - 1) & (under <= 0)
    c.shade(side & (under > -14), 1); c.shade(side & (under <= -14) & (under > -16), -2)  # its sunny slates, and the valley where they meet the great roof
    c.shade((xx >= cx - 37) & (xx < cx - 35) & (under <= 3) & (under > -16), -1)
    face = (under > 2) & (dx <= 28) & (yy <= p.y)
    n = .6 * noise(c.h, c.w, 12, 43, 7) + .4 * noise(c.h, c.w, 4, 44, 3)
    t = np.where(n > .62, 5, np.where(n < .3, 3, 4)); t = np.where(under < np.where(xx < cx, 8, 6), 2, t); t = np.where(under < 5, 1, t)
    c.fill(face, 'plaster', tidy(t, face, 2))
    c.shade((xx > cx + 28) & (xx < cx + 36) & (yy > 100) & (yy < 129), -1)
    ashlar(c, cx - 28, 104, cx + 28, p.y, 9, 4)
    c.rect(cx - 28, 129, cx + 28, p.y, C('stone', 3)); c.rect(cx - 28, 129, cx + 28, 129, C('stone', 5)); c.rect(cx - 28, 104, cx - 28, p.y, C('stone', 5))
    c.rect(cx + 27, 104, cx + 27, p.y, C('stone', 2)); c.rect(cx + 28, 104, cx + 28, p.y, C('stone', 0))
    for x in (cx - 28, cx + 26):
        beam(c, x, 88, x, 101)
    window(c, cx - 7, 82, LOFT)
    c.rect(cx - 8, 94, cx + 8, 97, C('ink', 0))
    # the balcony: a slab on two corbels, a rail, turned balusters
    c.shade((dx <= 27) & (yy >= 104) & (yy <= 107), -2)
    c.rect(cx - 27, 100, cx + 27, 103, C('stone', 3)); c.rect(cx - 27, 100, cx + 27, 100, C('stone', 5)); c.rect(cx - 27, 103, cx + 27, 103, C('stone', 1))
    for x in range(cx - 25, cx + 26, 5):
        c.rect(x, 92, x + 1, 99, C('timber', 4)); c.rect(x + 1, 92, x + 1, 99, C('timber', 2)); c.dot(x - 1, 96, C('timber', 4)); c.dot(x + 2, 96, C('timber', 1))
    c.rect(cx - 27, 90, cx + 27, 92, C('timber', 3)); c.rect(cx - 27, 90, cx + 27, 90, C('timber', 5)); c.rect(cx - 27, 92, cx + 27, 92, C('timber', 1))
    for s_ in (-1, 1):
        for i in range(4):
            c.rect(cx + s_ * 22 - 2 + i // 2, 104 + i, cx + s_ * 22 + 2 - i // 2, 104 + i, C('stone', 4 - i // 2))
    barge(c, cx, 58, 35)
    # ---- the belfry on the ridge: a clock that glows, a bell, and who moved in under it
    c.rect(cx - 10, 37, cx + 10, 60, C('plaster', 4)); c.rect(cx + 7, 37, cx + 10, 60, C('plaster', 3)); c.rect(cx - 10, 37, cx + 10, 39, C('plaster', 2))
    beam(c, cx - 11, 37, cx - 11, 61); beam(c, cx + 9, 37, cx + 9, 61); beam(c, cx - 11, 59, cx + 11, 59)
    c.map(cx - 6, 41, CLOCK, {'g': C('timber', 2), 'w': (C('plaster', 5), C('flame', 4)), 'W': (C('plaster', 3), C('flame', 3)), 'k': INK})
    c.rect(cx - 9, 24, cx + 9, 36, INK)
    for x in (cx - 10, cx + 8):
        beam(c, x, 24, x, 35)
    c.map(cx - 4, 24, BELL, {'y': C('flame', 3), 'Y': C('flame', 2), 'o': C('flame', 1), 'O': C('flame', 0), 'k': C('stone', 2)})
    c.map(cx - 9, 30, ['.WW...', 'yWkW..', '.WWWWw', '..WWww', '..WWw.'], {'W': C('plaster', 5), 'w': C('plaster', 2), 'k': INK, 'y': C('flame', 1)})  # she moved in under the bell
    c.rect(cx - 12, 35, cx + 12, 36, C('timber', 3)); c.rect(cx - 12, 35, cx + 12, 35, C('timber', 5)); c.rect(cx - 12, 37, cx + 12, 37, C('timber', 0))
    cap = (yy >= 9) & (yy <= 23) & (dx <= (yy - 8) * .93)
    tiled(c, cap, yy - 5, xx - 60, np.where(xx < cx - 1, 3.6, 1.7), 47, 'stone', .5, SLATE)
    c.fill(cap & (dx <= 0), 'stone', 5); c.fill((yy == 24) & (dx <= 13), 'ink', 0)
    c.rect(cx, 2, cx, 8, C('stone', 2)); c.map(cx - 4, 3, ['..w..ww', 'wwwwwww', '..w..ww'], {'w': C('flame', 2)})
    # ---- the door, two leaves, and the buckets of that night still on their hooks
    d = door(c, cx, p.y, 'madder', stone=True)
    c.rect(cx - 1, d[1], cx, d[3], C('madder', 0)); c.dot(cx - 3, d[1] + 14, C('flame', 3)); c.dot(cx + 2, d[1] + 14, C('flame', 3)); c.dot(d[2] - 2, d[1] + 14, C('madder', 1)); c.dot(d[2] - 2, d[1] + 15, C('madder', 1))
    lamp = lantern(c, cx + 14, 109)
    for x in (cx - 24, cx - 17):
        c.map(x, 110, BUCKET, {'k': C('stone', 1), '4': C('hair', 1), '3': C('timber', 3), '2': C('timber', 2), '1': C('timber', 1)})
    sway = []
    for x in (64, 129):
        c.map(x, 104, PENNANT, {'T': C('timber', 2), 'R': C('red', 3), 'r': C('red', 2), 'X': C('red', 1), 'y': C('flame', 2), 'w': C('flame', 3)})
        sway.append([x, 105, 8, 13])
    c.outline(); rooted(c, p.y, int(c.a.sum()), d)
    return c, p.facts(d, [], lamp, sway=sway, clock=[cx, 47])  # its hands turn in the game (clock_hands.gd)


ANVIL = '''
.iiiiiiiiii.
IIIIIIIIIIIj
.iiiiiiiijj.
...iiijj....
...iiijj....
..iiiiijj...
.bbbbbbbbbb.
.BbbbbbbbbC.
.BbbbbbbbbC.
.BbbbbbbbbC.
.BbbbbbbbbC.'''.split()
HILTS = '''
..y.....g..
.yyy.y.ggg.
..b.yyy.b..
..b..b..b..
.iI..b.iI..
.iI.iI.iI..
.iI.iI.iI..
.iI.iI.iI..'''.split()
VANE = '''
.IIII..........
Iiiiij.......bb
iiiiijbbbbbbbbb
iiiiijBBBBBBBBB
iiiiij.......BB
.jjjj..........'''.split()
SHOE = '''
.ii..
i..ii
i...i
i...i
i...i
.i.i.'''.split()


def wheel(c, x, y, r=6.6):
    """A cart's, shod with iron; `x`, `y`: its hub."""
    yy, xx = grid_of(c)
    dx, dy = xx - x, yy - y
    d, lit = np.hypot(dx, dy), dx + dy < 0
    c.fill(d <= r, 'timber', 0)
    c.fill((d < r - 1) & ((np.abs(dx) < .6) | (np.abs(dy) < .6) | (np.abs(np.abs(dx) - np.abs(dy)) < .6)), 'timber', np.where(lit, 4, 3))
    c.fill((d <= r - 1) & (d > r - 2.4), 'timber', np.where(lit, 4, 2)); c.fill((d <= r) & (d > r - 1), 'stone', np.where(lit, 4, 1))
    c.fill(d < 1.6, 'timber', np.where(lit, 5, 3))


def fire(c):
    """Hilda's, on its hearth's edge (row 119), white in its heart at night."""
    yy, xx = grid_of(c)
    for x, h, t in ((133, 2, 0), (135, 3, 1), (137, 5, 1), (139, 4, 2), (141, 6, 2), (143, 7, 3), (145, 5, 2), (147, 7, 2), (149, 5, 2), (151, 6, 1), (153, 3, 1), (155, 2, 0), (157, 1, 0)):
        c.rect(x, 119 - h, x + 1, 118, C('flame', t)); c.glow[119 - h:119, x:x + 2] = C('flame', min(4, t + 1))
    c.rect(133, 118, 157, 118, C('flame', 2)); c.glow[118, 133:158] = C('flame', 4)
    c.shade((yy >= 122) & (yy < 126) & (xx > 134) & (xx < 156), 1)


def stack(c, foot=80):
    """Her great stack: its shoulders, two iron bands, its mouth red at night. `foot`: where the roof (or its hearth) hides it. Returns where it smokes."""
    yy, xx = grid_of(c)
    rubble(c, 131, 44, 158, foot, 24, 3, 6, (6, 11)); c.shade((xx > 152) & (xx <= 158) & (yy >= 44) & (yy <= foot), -1); c.shade((xx >= 131) & (xx <= 132) & (yy >= 44) & (yy <= foot), 1)
    c.rect(130, foot - 1, 159, foot + 1, C('stone', 1)); c.rect(130, foot - 1, 159, foot - 1, C('stone', 3))
    for i in range(4):
        c.rect(131 + i, 43 - i, 158 - i, 43 - i, C('stone', 4 if i > 1 else 3)); c.dot(158 - i, 43 - i, C('stone', 1))
    smoke = chimney(c, 135, 4, 40, 23, 20)
    for y in (17, 30):
        c.rect(135, y, 154, y + 1, C('stone', 1)); c.rect(135, y, 150, y, C('stone', 3)); c.dot(138, y, C('stone', 5)); c.dot(147, y, C('stone', 5))
    # at night the mouth glows, and the joints near the top with it
    c.glow[4:6, 136:154] = C('flame', 1); c.glow[4, 140:150] = C('flame', 2)
    joints = (c.c == C('stone', 1)) & (yy > 10) & (yy < 30) & (xx > 135) & (xx < 153) & (noise(c.h, c.w, 4, 26) > (yy - 6) / 34 + .22)
    c.glow = np.where(joints, np.where(yy < 17, C('flame', 1), C('flame', 0)), c.glow)
    return smoke


def smith():
    """Hilda's forge, 10 x 6, the door in column 4: stone, slate, and a side open on the fire."""
    c, p = plot(10, 6)
    cx = p.door(4)
    yy, xx = grid_of(c)
    rubble(c, p.x0, 98, 111, p.y, 9, 4)
    c.shade((yy > 130) & (xx < 112), -1)
    window(c, 17, 108); c.rect(16, 121, 33, 122, C('stone', 4)); c.rect(16, 122, 33, 122, C('stone', 1))
    # ---- the open side: what the fire shows of it, near to far
    room = (xx >= 112) & (xx <= p.x1) & (yy >= 100) & (yy <= p.y)
    far = np.hypot((xx - 145) / 1.15, yy - 115) + 5 * (noise(c.h, c.w, 5, 12) - .5)
    c.fill(room, 'timber', np.where(far < 17, 1, 0))
    c.fill(room & (yy >= 134), 'timber', 1)
    c.glow = np.where(room, np.where(far < 14, C('tile', 3), np.where(far < 21, C('tile', 2), np.where(far < 29, C('tile', 1), -1))), c.glow)
    # the hearth and its hood
    def dim(x0, y0, x1, y1, seed):  # stone that the fire lights
        rubble(c, x0, y0, x1, y1, seed, 2, 5, (5, 9))
    dim(130, 120, 160, p.y, 15)
    c.rect(129, 119, 161, 120, C('stone', 4)); c.rect(129, 121, 161, 121, C('stone', 0))
    hood = (yy >= 101) & (yy <= 109) & (np.abs(xx - 145) <= 9 + (yy - 101) * .9)
    r = Cel(c.w, c.h); rubble(r, 125, 100, 165, 110, 16, 2, 5, (5, 9)); c.c = np.where(hood, r.c, c.c); c.glow = np.where(hood, -1, c.glow)
    c.rect(127, 109, 163, 110, C('timber', 3)); c.rect(127, 109, 163, 109, C('timber', 4)); c.rect(127, 111, 163, 111, C('timber', 0))
    fire(c)
    # tools on their rail, the anvil, the trough where hot things hiss
    c.rect(114, 106, 126, 106, C('stone', 2))
    for x, n in ((115, 7), (118, 5), (121, 8), (124, 6)):
        c.rect(x, 107, x, 106 + n, C('stone', 3)); c.dot(x - 1, 106 + n, C('stone', 2)); c.dot(x + 1, 106 + n, C('stone', 2))
    stood(c, 113, p.y - 11, lambda o: o.map(1, 1, ANVIL, {'i': C('stone', 2), 'I': (C('stone', 4), C('flame', 2)), 'j': C('stone', 1), 'b': C('timber', 2), 'B': C('timber', 3), 'C': C('timber', 1)}), 14, 13)
    c.rect(161, 125, 168, p.y, C('timber', 2)); c.rect(161, 125, 161, p.y, C('timber', 3)); c.rect(161, 125, 168, 125, C('timber', 4)); c.rect(162, 126, 167, 126, C('water', 3)); c.rect(161, 130, 168, 130, C('stone', 1))
    c.line(165, 125, 167, 118, C('stone', 4))
    for x, burnt in ((111, False), (169, True)):
        beam(c, x, 100, x, p.y, burnt=burnt)
    beam(c, 111, 101, 171, 101); beam(c, 114, 109, 119, 104, 2); beam(c, 168, 109, 163, 104, 2)
    # ---- slates, a mended patch of iron, the great stack
    m, *_ = slope(c, 6, 177, 56, 100, 51, 'stone', hip=10, lip=SLATE, sun=-.75)
    for x, y, w, h in ((102, 78, 17, 12), (113, 86, 14, 9)):
        c.rect(x, y, x + w, y + h, C('rust', 2)); c.rect(x, y, x + w, y, C('rust', 4)); c.rect(x, y + h, x + w, y + h, C('rust', 0)); c.rect(x + w, y, x + w, y + h, C('rust', 1))
        for k in range(x + 4, x + w - 1, 4):
            c.rect(k, y + 1, k, y + h - 1, C('rust', 1)); c.rect(k + 1, y + 1, k + 1, y + h - 1, C('rust', 3))
        for q in ((x + 2, y + 2), (x + w - 2, y + 2), (x + 2, y + h - 2), (x + w - 2, y + h - 2)):
            c.dot(*q, C('stone', 4))
    c.rect(29, 42, 29, 55, C('stone', 1)); c.map(22, 36, VANE, {'i': C('stone', 2), 'I': C('stone', 4), 'j': C('stone', 1), 'b': C('timber', 3), 'B': C('timber', 2)})
    smoke = stack(c)
    c.shade(m & (xx > 159) & (yy > 58 + (xx - 159) * .5) & (yy < 82 + (xx - 159) * .5), -1)
    # ---- the door, its luck nailed on, and an umbrella stand of sorts
    d = door(c, cx, p.y, 'timber')
    c.map(cx - 3, 113, SHOE, {'i': C('stone', 4)})
    lamp = lantern(c, cx + 14, 107)
    sign = bracket(c, 68, 104, left=True)
    def stand(o):
        barrel(o, 1, 21, 13, 13)
        o.map(2, 1, HILTS, {'y': C('flame', 2), 'g': C('stone', 4), 'b': C('timber', 2), 'i': C('stone', 3), 'I': C('stone', 5)})
    stood(c, 32, p.y - 21, stand, 15, 24)
    stood(c, 51, p.y - 14, lambda o: wheel(o, 8, 7), 17, 16)
    c.outline(); rooted(c, p.y, int(c.a.sum()), d)
    return c, p.facts(d, [smoke], lamp, sign, roof=[98, 88])  # the slates, where Fafnyr warms his belly


def awning(c, x0, x1, y, h=11, ramp='madder'):
    """Striped canvas on two rods, its scalloped edge towards us."""
    for x in range(x0, x1 + 1):
        k = (x - x0) // 6
        lean = (x - (x0 + x1) / 2) / (x1 - x0)
        for j in range(h + (0, 1, 2, 2, 1, 0)[(x - x0) % 6]):
            t = 0 if j < 2 else -1 if j >= h - 2 else 0
            c.dot(x, y + j, C('plaster', 5 + t - (lean > .2)) if k % 2 else C(ramp, 3 + t - (lean > .2)))
    c.rect(x0, y + h - 3, x1, y + h - 3, C(ramp, 1)); c.rect(x0, y, x1, y, C('timber', 4))


GOODS = '''
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT
TooooooooooooooooooooooooooooooooooooooooooooooT
TooooobbooooooooooooooooooooooooooooooohhhoooooT
ToogoobBbooovvooopppooooooooooooooooooohHhoooooT
TogGgobBbooVvvVoopPpoooyyyyyooooolloooohhhhhoooT
TogGgobbboovvvvoopppooyYYYYYyoooolLoohhHHHHHhooT
TssssssssssssssssssssssssssssssssssssssssssssssT
TSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSST
TooooooooooooooooooooooooooooooooooooooooooooooT
TorrrooeeeeoooocccccccoooooooooooonnnnoooqqqoooT
TorRrooeEEeooocCCCCCCcoomoooottoonNnnnnoqQQQqooT
TorrrooeeeeoooccwccwcCommmoooTttonnnnNnoqqQqqooT
TorRrooeEEeooocccccccommemooottooonnnnoooqqqoooT
TssssssssssssssssssssssssssssssssssssssssssssssT
SSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSS
xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx'''.split()


SACK = '''
....w......t...........
..wwwwww..tT...........
.wwwwwwwwtTww..........
wwwwwwwwwwwwwx.........
aaaaaaaaaaaaaab........
abaaabaaaabaabc........
.abbbbbbbbbbbc.........
..bccccccccccd.........
.aabbbbkbbbbbcc........
aabbbkbkbkbbbbcc..mm...
aabbbbkkkbbbbbccmm.mm..
aabbbkbkbkbbbbccmmmmmm.
aabbbbkkkbbbbbcdmmmmemw
aabbbbbkbbbbbccmmMmmmmw
.abbbbbkbbbbccdMMMmMMm.
..cccccccccccdqqqMqqM..'''.split()


def crate(o, ramp, tones):
    """Nine round fruits in a slatted box, 24 x 15 with its line: for `stood`."""
    for i in range(9):
        x, y = 2 + (i % 5) * 4 + (i > 4) * 2, 3 - (i > 4) * 2
        for a, b_, t in ((0, 1, 1), (1, 0, 0), (2, 0, 0), (0, 2, 1), (1, 1, 0), (2, 1, 1), (3, 1, 2), (1, 2, 1), (2, 2, 1), (3, 2, 2), (0, 1, 0)):
            o.dot(x + a, y + b_, C(ramp, tones[t]))
    o.rect(1, 6, 22, 13, C('timber', 3)); o.rect(1, 6, 22, 6, C('timber', 5)); o.rect(1, 9, 22, 9, C('timber', 1)); o.rect(1, 13, 22, 13, C('timber', 1))
    for x in (1, 21):
        o.rect(x, 6, x + 1, 13, C('timber', 4 if x < 9 else 2))


def shop():
    """Odo's store, 9 x 6, the door in column 4: an awning, and everything one could want in the window."""
    c, p = plot(9, 6)
    cx = p.door(4)
    yy, xx = grid_of(c)
    wall(c, p.x0, 98, p.x1, 129, 13, 8)
    rubble(c, p.x0, 128, p.x1, p.y, 14)
    for x in (p.x0, 66, 99, p.x1 - 2):
        beam(c, x, 98, x, 127)
    window(c, 23, 108); shutter(c, 18, 108, 12, 5, ramp='leaf'); shutter(c, 38, 108, 12, 5, False, 'leaf')
    flower_box(c, 21, 120, 19, 8)
    # ---- the window everybody stops at: jars, a hat, cloth, a cheese, and a customer nobody has seen
    n3 = C('flame', 3)
    key = {'T': C('timber', 4), 'S': C('timber', 5), 'x': C('timber', 1), 's': C('timber', 2), 'o': (C('ink', 0), n3)}
    for a, ramp, t in (('g', 'leaf', 4), ('b', 'blue', 2), ('v', 'lilac', 2), ('p', 'petal', 2), ('y', 'thatch', 4), ('l', 'water', 3), ('h', 'red', 2), ('r', 'red', 3), ('e', 'plaster', 4), ('c', 'hair', 3), ('m', 'stone', 3), ('t', 'timber', 3), ('n', 'hair', 2), ('q', 'leaf', 3)):
        key[a] = (C(ramp, t), C(ramp, t)); key[a.upper()] = key.get(a.upper()) if a.upper() in key else (C(ramp, t + 1), C(ramp, t + 1))
    key['C'] = (C('hair', 4), C('hair', 4)); key['w'] = (C('hair', 1), C('hair', 1)); key['E'] = (C('blue', 2), C('blue', 2)); key['e'] = (C('plaster', 4), C('plaster', 4))
    c.map(105, 112, GOODS, key)
    awning(c, 102, 160, 101)
    c.shade((yy > 113) & (yy < 116) & (xx > 105) & (xx < 153), -1)
    # ---- the roof, and the loft where the crates go up
    m, rr, cc, _ = slope(c, 6, 161, 54, 100, 61)
    c.shade(m & np.isin(rr * 100 + cc, [310, 311, 412, 517, 518, 603, 605]), 1)
    front = gable(c, cx, 60, 23, 14, 63)
    face = (yy > front + 2) & (np.abs(xx - cx) <= 17) & (yy <= 97)
    b = Cel(c.w, c.h); boards(b, cx - 17, 60, cx + 17, 97, 64, base=3, wide=5)
    c.c = np.where(face, b.c, c.c)
    c.shade(face & (yy - front < 7), -1)
    c.rect(cx - 9, 80, cx + 8, 95, C('timber', 0)); boards(c, cx - 8, 81, cx - 1, 95, 65, base=4, wide=4); boards(c, cx, 81, cx + 7, 95, 66, base=3, wide=4)
    for x in (cx - 8, cx):
        c.line(x, 95, x + 7, 82, C('timber', 5 if x < cx else 4))
    c.rect(cx - 17, 96, cx + 17, 98, C('timber', 2)); c.rect(cx - 17, 96, cx + 17, 96, C('timber', 4))
    barge(c, cx, 60, 23)
    c.shade(m & (xx > cx + 17) & (xx < cx + 27) & (yy > 80) & (yy < 100), -1)
    c.rect(cx - 1, 70, cx + 1, 73, C('timber', 5)); c.rect(cx - 1, 73, cx + 1, 73, C('timber', 1)); c.rect(cx - 1, 74, cx + 1, 76, C('stone', 3)); c.dot(cx, 75, INK)  # the beam's end and its pulley
    c.rect(cx + 1, 77, cx + 1, 86, C('thatch', 4)); c.dot(cx, 86, C('stone', 2)); c.dot(cx, 87, C('stone', 2)); c.dot(cx + 1, 87, C('stone', 2))
    for x, y, n in ((20, 95, 6), (146, 88, 7), (139, 94, 5), (52, 76, 4), (124, 70, 4), (150, 100, 4)):
        moss(c, x, y, n)
    smoke = chimney(c, 28, 18, 68, 25)
    # ---- the door with a bell on a spring, brooms, and this morning's apples
    d = door(c, cx, p.y, 'water')
    c.rect(d[0] + 4, d[1] + 5, d[2] - 4, d[1] + 13, C('timber', 4)); g = [(C('blue', 1), C('flame', 3)), (C('blue', 2), C('flame', 3)), (C('blue', 3), C('flame', 4))]
    c.map(d[0] + 5, d[1] + 6, ['cbat.cba', 'baat.baa', 'aaat.aab', 'tttttttt', 'cbat.cba', 'baat.baa', 'aaat.aaa'], {'a': g[0], 'b': g[1], 'c': g[2], 't': C('timber', 3)})
    c.rect(d[0] + 9, d[1] + 6, d[0] + 9, d[1] + 12, C('timber', 3))
    lamp = lantern(c, cx + 13, 107)
    sign = bracket(c, 66, 104, left=True)
    stood(c, 108, p.y - 13, lambda o: crate(o, 'red', (3, 2, 1)), 25, 15)
    stood(c, 132, p.y - 13, lambda o: crate(o, 'leaf', (5, 4, 3)), 25, 15)
    stood(c, 46, p.y - 16, lambda o: o.map(1, 1, SACK, {'w': C('plaster', 5), 'x': C('plaster', 3), 'a': C('earth', 5), 'b': C('earth', 4), 'c': C('earth', 3), 'd': C('earth', 2), 'k': C('timber', 3),
                                                      't': C('timber', 4), 'T': C('timber', 3), 'm': C('stone', 3), 'M': C('stone', 2), 'e': INK, 'q': C('petal', 2)}), 25, 18)
    c.outline(); rooted(c, p.y, int(c.a.sum()), d)
    return c, p.facts(d, [smoke], lamp, sign)


HEN = '''
..r.......
.rr.....L.
.lll...LL.
yleLLLLLL.
.llLLLLLL.
.lLLLLLm..
..LLLmmm..
...mmm....'''.split()
CAP = '''
..aab..
.awabb.
aaabwbb
abbbbbc
..ss...
..ss...'''.split()
FLASK = '''
.cc.
.gg.
.gg.
gGgg
Ghgf
gggf
.ff.'''.split()
COWL = '''
.....5.....
....542....
...54321...
..5443221..
.544332211.
55443322111
.0k0k0k0k0.
.4k3k3k2k1.
.4k3k3k2k1.'''.split()


def pipe(c, pts, r=2.2):
    """A copper tube through `pts`, bright along its lit side."""
    yy, xx = grid_of(c)
    best, side = np.full((c.h, c.w), 99.), np.zeros((c.h, c.w))
    for (ax, ay), (bx, by) in zip(pts, pts[1:]):
        for s in np.linspace(0, 1, int(np.hypot(bx - ax, by - ay) * 2) + 2):
            dx, dy = xx - ax - (bx - ax) * s, yy - ay - (by - ay) * s
            d = np.hypot(dx, dy)
            side, best = np.where(d < best, -(dx * .75 + dy * .66) / r, side), np.minimum(d, best)
    c.fill(best <= r, 'copper', np.where(side > .7, 4, np.where(side > .2, 5, np.where(side > -.25, 3, np.where(side > -.7, 2, 1)))))


def still(c, x, y):
    """The copper pot on its hearth, its swan's neck bowing into the tub. `x`: the pot's middle, `y`: the ground."""
    rubble(c, x - 13, y - 8, x + 13, y, 51, 3, 4, (5, 8))
    c.rect(x - 13, y - 8, x + 13, y - 8, C('stone', 4))
    c.rect(x - 5, y - 5, x + 5, y, INK)
    for i, n, t in ((-4, 2, 0), (-3, 3, 1), (-2, 4, 1), (-1, 4, 2), (0, 5, 2), (1, 4, 2), (2, 4, 1), (3, 3, 1), (4, 1, 0)):
        c.rect(x + i, y - n + 1, x + i, y, C('flame', t)); c.glow[y - n + 1:y + 1, x + i] = C('flame', min(4, t + 2))
    for j, r in enumerate((3, 5, 6, 6, 6, 5, 3, 3, 4, 7, 10, 12, 13, 14, 14, 14, 14, 14, 13, 12, 10)):
        for i in range(-r, r + 1):
            f = i / r
            t = 3 if f < -.8 else 4 if f < -.55 else 5 if f < -.3 else 4 if f < -.05 else 3 if f < .4 else 2 if f < .75 else 1 if f < .93 else 2
            c.dot(x + i, y - 29 + j, C('copper', t - (j in (6, 13)) * 2 - (j == 20)))
    for i in range(-12, 13, 4):
        c.dot(x + i, y - 15, C('copper', 5 if i < 4 else 3))
    for i, n in ((6, 3), (7, 5), (10, 4), (-9, 2)):  # green where it weeps
        c.rect(x + i, y - 15, x + i, y - 16 + n, C('water', 4 if i < 7 else 3))


def leaded(c, x, y, panes):
    """Small panes in lead, and a bottle's end let in wherever one broke: a letter a pane, a word a row."""
    hue = {'a': ('blue', 1, 'flame', 2), 'g': ('leaf', 3, 'leaf', 4), 'v': ('lilac', 1, 'lilac', 2), 'p': ('petal', 1, 'petal', 2), 'w': ('water', 2, 'water', 3)}
    w, h = len(panes[0]) * 5 + 2, len(panes) * 4 + 2
    c.rect(x, y, x + w, y + h, C('timber', 1)); c.rect(x, y, x + w - 1, y, C('timber', 4)); c.rect(x, y, x, y + h, C('timber', 4))
    c.rect(x + 1, y + 1, x + w - 1, y + h - 1, C('timber', 0))
    for j, row in enumerate(panes):
        for i, k in enumerate(row):
            ramp, t, night, n = hue[k]
            u, v = x + 2 + i * 5, y + 2 + j * 4
            c.rect(u, v, u + 3, v + 2, C(ramp, t)); c.rect(u, v, u + 1, v, C(ramp, t + 2)); c.dot(u, v + 1, C(ramp, t + 1)); c.dot(u + 3, v + 2, C(ramp, t - 1))
            c.glow[v:v + 3, u:u + 4] = C(night, n); c.glow[v, u:u + 2] = C(night, n + 1)
    c.rect(x - 1, y + h, x + w + 1, y + h, C('timber', 5)); c.rect(x - 1, y + h + 1, x + w + 1, y + h + 1, C('timber', 1))


def cask(c, x, y, r=7):
    """Lying on its side, a tap in its head: `x` its middle, `y` its last row."""
    yy, xx = grid_of(c)
    d, lean = np.hypot(xx - x, yy - y + r), xx - x + yy - y + r
    c.fill(d <= r + .3, 'stone', np.where(lean < -3, 4, np.where(lean > 4, 1, 2)))
    c.fill(d <= r - 1, 'timber', np.where(d > r - 2, 1, np.where((xx - x) % 4 == 2, 2, np.where(lean < 1, 4, 3))))
    c.rect(x - 1, y - 5, x, y - 3, C('flame', 2)); c.rect(x - 2, y - 5, x + 1, y - 5, C('flame', 1)); c.dot(x, y - 3, C('flame', 1))


def alchemist():
    """Vex's still-house and brewery, 9 x 6, the door in column 4: copper under straw."""
    c, p = plot(9, 6)
    cx = p.door(4)
    yy, xx = grid_of(c)
    wall(c, p.x0, 84, p.x1, 129, 17, 8)
    rubble(c, p.x0, 128, p.x1, p.y, 18)
    for x in (p.x0, 65, 104, p.x1 - 2):
        beam(c, x, 84, x, 127)
    beam(c, 107, 109, 153, 109); c.shade((yy > 111) & (yy < 114) & (xx > 106) & (xx < 153), -1)
    leaded(c, 18, 102, ['avaga', 'gapaw', 'awaav'])
    # ---- the thatch: its brow lifts for the still, an eye looks out of it
    m, *_ = straw(c, 5, 162, 52, 101, 71, brows=[(130, 24, 11)])
    ex, ey = 79, 86
    hood = ellipse(c.h, c.w, ex, ey, 16, 17) & (yy <= ey)
    reeds = noise(c.h, c.w, 1.4, 72, 13)
    c.shade(m & ellipse(c.h, c.w, ex + 5, ey + 2, 18, 17) & (yy <= ey + 5), -1)
    c.fill(hood, 'thatch', np.where(xx < ex - 5, 5, np.where(xx < ex + 7, 4, 3)) - (reeds > .62))
    hole = ellipse(c.h, c.w, ex, ey, 10, 11) & (yy <= ey)
    c.fill(grow(grow(hole)) & hood, 'thatch', 1); c.fill(hole, 'plaster', np.where(yy < ey - 7, 1, 3))
    lilac = {'g': (C('lilac', 1), C('lilac', 2)), 'G': (C('lilac', 2), C('lilac', 3)), 'h': (C('lilac', 3), C('lilac', 4)), 'd': (C('lilac', 0), C('lilac', 2))}
    window(c, ex - 5, ey - 8, ATTIC, key={**GLASS, **lilac})
    c.rect(ex - 15, ey + 1, ex + 15, ey + 1, C('thatch', 1))
    smoke = chimney(c, 27, 17, 64, 27)
    # ---- the still's flue: green has run down the straw below it, and things grow there
    for x, y, n in ((131, 72, 11), (133, 74, 17), (135, 73, 8), (138, 72, 14), (140, 73, 6)):
        c.rect(x, y, x, y + n, C('water', 3)); c.rect(x + 1, y, x + 1, y + n - 4, C('water', 2))
    c.fill(ellipse(c.h, c.w, 136, 70, 9, 3.4), 'water', np.where(xx < 134, 4, 3)); c.fill(ellipse(c.h, c.w, 136, 69, 6, 1.8), 'water', 1)
    flue = Cel(c.w, c.h)
    pipe(flue, [(136, 69), (136, 56), (135, 52), (131, 48), (130, 44), (130, 27)], 2.6)
    for x, y in ((136, 60), (130, 40)):
        flue.rect(x - 3, y, x + 3, y + 1, C('copper', 2)); flue.rect(x - 3, y, x, y, C('copper', 5)); flue.dot(x + 3, y + 1, C('copper', 1))
    flue.map(125, 17, COWL, {**{str(i): C('copper', i) for i in range(6)}, 'k': INK})
    flue.outline(); c.put(flue, 0, 0)
    c.rect(133, 70, 139, 72, C('water', 3)); c.rect(133, 69, 139, 69, C('water', 1))
    for x, y, flip, a, b in ((108, 76, False, 'petal', 'red'), (117, 82, True, 'lilac', 'lilac'), (101, 84, False, 'lilac', 'lilac')):
        stood(c, x, y, lambda o: o.map(1, 1, CAP, {'a': (C(a, 2), C('water', 4)), 'b': (C(b, 1), C('water', 3)), 'c': C(b, 0), 'w': (C('plaster', 5), C('water', 5)), 's': C('plaster', 3)}, flip=flip), 9, 8)
    stood(c, 53, 45, lambda o: o.map(1, 1, HEN, {'l': C('lilac', 3), 'L': C('lilac', 2), 'm': C('lilac', 1), 'r': C('red', 2), 'y': C('flame', 2), 'e': INK}), 12, 10)
    # ---- hops up the corner, casks for the inn
    leafy(c, [(13, 131, 3, 12), (15, 123, 3, 12), (12, 115, 3, 12), (13, 107, 4, 14), (17, 100, 4, 13), (25, 99, 3, 8), (34, 100, 2, 5)], 19)
    for x, y in ((11, 120), (15, 111), (20, 103), (27, 101), (13, 127), (34, 101)):
        c.map(x, y, ['.a.', 'aba', 'bab', '.b.'], {'a': C('leaf', 6), 'b': C('leaf', 5)})
    for x in (26, 42):
        stood(c, x - 9, p.y - 16, lambda o: cask(o, 9, 16), 19, 19)
    # ---- the door, a bottle's end for a spyhole, the still at work beside it
    d = door(c, cx, p.y, 'leaf')
    eye = ellipse(c.h, c.w, cx, d[1] + 10, 3.4, 3.4)
    c.fill(grow(eye), 'timber', 4); c.fill(eye, 'water', np.where(xx + yy < cx + d[1] + 9, 4, 2)); c.glow = np.where(eye, np.where(xx + yy < cx + d[1] + 9, C('water', 5), C('water', 4)), c.glow)
    lamp = lantern(c, cx + 13, 107)
    sign = bracket(c, 66, 106, left=True)
    pot = Cel(c.w, c.h)
    barrel(pot, 145, p.y - 1, 14, 17)
    pipe(pot, [(124, 107), (124, 102), (126, 98), (130, 96), (135, 97), (139, 100), (147, 113), (151, 119)])
    still(pot, 124, p.y - 1)
    pot.rect(141, 127, 145, 128, C('flame', 2)); pot.dot(141, 129, C('flame', 1))
    pot.outline(); c.put(pot, 0, 0)
    stood(c, 138, p.y - 7, lambda o: o.map(1, 0, FLASK, {'c': C('timber', 3), 'g': (C('leaf', 4), C('leaf', 5)), 'G': (C('leaf', 5), C('leaf', 6)), 'h': (C('plaster', 5), C('plaster', 5)), 'f': (C('leaf', 3), C('leaf', 4))}), 6, 8)
    c.outline(); rooted(c, p.y, int(c.a.sum()), d)
    return c, p.facts(d, [smoke, [130, 17]], lamp, sign)


def raised_10x6():
    """The forge going up again, round a stack that never fell and a fire she lit before there was a wall."""
    c, p, mid, eave, ridge = raised(10, 6, 4, 601)
    yy, xx = grid_of(c)
    for z in range(ridge + 6, eave, 6):
        pale(c, p.x0 - 2, z, 78, z, 2)
    first = (xx >= p.x0 - 4) & (xx < 76 - ((eave - yy) // 6) * 8) & (yy > eave - 29) & (yy <= eave)
    tiled(c, first, yy - eave + 120, xx, 2.7 - (xx - 10) / 90, 603, 'stone', .8, SLATE)
    smoke = stack(c, 119)
    pale(c, 124, eave, 166, eave, 4)
    hearth_ = Cel(c.w, c.h)
    rubble(hearth_, 130, 120, 160, p.y - 1, 15, 3, 5, (5, 9)); hearth_.rect(129, 119, 161, 120, C('stone', 4)); hearth_.rect(129, 121, 161, 121, C('stone', 0))
    fire(hearth_); hearth_.outline(); c.put(hearth_, 0, 0)
    c.map(84, ridge - 17, BOUGH, {'a': C('pine', 4), 'b': C('pine', 3), 'c': C('pine', 1), 'r': C('red', 2), 'R': C('flame', 2), 't': C('timber', 3)})
    ladder(c, 50, p.y, eave - 28)
    stood(c, 111, p.y - 11, lambda o: o.map(1, 1, ANVIL, {'i': C('stone', 3), 'I': C('stone', 5), 'j': C('stone', 1), 'b': C('timber', 2), 'B': C('timber', 3), 'C': C('timber', 1)}), 14, 13)
    planks(c, 14, p.y, 32, 5)
    close(c, p)
    return c, p.facts([mid - 9, eave + 4, mid + 8, p.y], [smoke], sway=[[84, ridge - 17, 11, 15]])


def alchemist_burnt():
    """The still-house after the dragon: copper does not burn. The panes ran and set in the ash, and the hen has found the warmest seat."""
    c, p, mid = ruin(9, 6, 4, 541, gaps=[(True, 90, 106)])
    yy, xx = grid_of(c)
    foot = p.top + 15
    back_wall(c, p, [(12, 22), (24, 30), (52, 26), (66, 16), (78, 11), (100, 14), (116, 30), (140, 38), (155, 30)], 542, holes=[(58, foot - 13, 9, 9)])
    shelf(c, 108, foot - 14, 40, 548)
    smoke = hearth(c, 22, foot, 7, 543, 28, 13, kettle=False)
    # the still, black down one side, its neck gone; and its flue where it came down
    pot = Cel(c.w, c.h)
    still(pot, 126, foot + 28)
    pot.rect(121, foot + 23, 131, foot + 28, INK)
    for x, y in ((122, 27), (125, 28), (126, 27), (129, 28)):
        ember(pot, x, foot + y, x == 125)
    pot.shade(pot.a & (xx + 6 * noise(c.h, c.w, 5, 544, 9) > 131) & (yy < foot + 20), -1); pot.shade(pot.a & (xx + 6 * noise(c.h, c.w, 5, 544, 9) > 137) & (yy < foot + 20), -1)
    pot.outline(); c.put(pot, 0, 0)
    flue = Cel(c.w, c.h)
    pipe(flue, [(30, 95), (49, 99)], 2.2); pipe(flue, [(56, 103), (62, 107), (64, 113), (64, 119)], 2.2)
    for x, y in ((38, 97), (48, 99)):
        flue.rect(x, y - 3, x + 1, y + 3, C('copper', 2)); flue.rect(x, y - 3, x, y, C('copper', 5))
    flue.rect(50, 98, 51, 101, INK); flue.rect(54, 101, 55, 104, INK)
    for i, r in enumerate((1, 2, 4, 5, 5)):  # its hat, on its side
        flue.rect(22 + i, 94 - r, 22 + i, 94 + r, C('copper', 3)); flue.rect(22 + i, 94 - r, 22 + i, 94 - r // 2, C('copper', 5 - (i > 2))); flue.rect(22 + i, 94 + r // 2 + 1, 22 + i, 94 + r, C('copper', 1))
    flue.shade(flue.a & (noise(c.h, c.w, 6, 545, 6) > .6), -1)
    flue.outline(); c.put(flue, 0, 0)
    # glass that ran, still warm at night
    for x, y, ramp in ((70, 84, 'lilac'), (77, 87, 'leaf'), (98, 76, 'flame'), (104, 112, 'petal'), (112, 109, 'water'), (62, 78, 'water'), (136, 104, 'leaf')):
        c.map(x, y, ['.aa..', 'abba.', '.bbbb'], {'a': (C(ramp, 3), C(ramp, 3)), 'b': (C(ramp, 2), C(ramp, 2))})
    # a cask gone but for its hoops, and one that never leaked a drop
    for x, y, k in ((86, 62, 0), (95, 66, 1)):
        c.map(x, y, HOOP[k], {'a': C('stone', 3), 'b': C('stone', 1)})
    stood(c, 134, foot + 38, lambda o: cask(o, 9, 16), 19, 19)
    heap(c, 12, 118, 18, 3, 546); heap(c, 54, foot + 4, 14, 2, 547)
    fallen(c, 66, foot + 6, 92, foot + 46, 549, 6)
    d = done(c, p, mid, 541, [(12, 11), (28, 8), (44, 10), (74, 6), (94, 9), (112, 5), (134, 8), (155, 13)])
    corners(c, p, 550, (0, 42), (22, 28))
    for x, y, flip in ((99, 118, False), (108, 122, True)):  # the first to come back
        stood(c, x, y, lambda o: o.map(1, 1, CAP, {'a': (C('lilac', 2), C('water', 4)), 'b': (C('lilac', 1), C('water', 3)), 'c': C('lilac', 0), 'w': (C('plaster', 5), C('water', 5)), 's': C('plaster', 3)}, flip=flip), 9, 8)
    stood(c, 120, foot - 9, lambda o: o.map(1, 1, HEN, {'l': C('lilac', 3), 'L': C('lilac', 2), 'm': C('lilac', 1), 'r': C('red', 2), 'y': C('flame', 2), 'e': INK}), 12, 10)
    close(c, p)
    return c, p.facts(d, [], None, back=foot + 1, pool=puddle(c, p), front=p.y - 17, smoke=[smoke, [96, 100]], fire=[[152, 23, 'post'], [60, foot - 12, 'tongue'], [84, 100, 'blaze'], [112, 116, 'lick']])


HOUSES = [inn, hall, smith, shop, alchemist, alchemist_burnt, raised_10x6]

if __name__ == '__main__':
    pack('houses_town', {f.__name__: f() for f in HOUSES})

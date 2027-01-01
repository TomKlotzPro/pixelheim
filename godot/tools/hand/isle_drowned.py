"""Undertow, the village under the tide: `python isle_drowned.py` draws it again.

Two things: `isle_drowned_ground.png`, its streets and its sea bed in one flat picture a map's isle wide, with `_deep.png` beside it
(red: how high each pixel lies, in pixels over the lowest water, plus SINK; green: how much of it is seen through the sea at its
edges); and the sheet of what stands there. All of it is painted dry: the sea over it is shaders/undertow.gdshader's.
"""
import sys
from masonry import *
from folk_looks import WHO
from houses_hubs import cone, done, drum, slates, stuck, BELL

SINK = 64
CELL = 16
GW, GH = 34 * CELL, 26 * CELL
# In the isle's own cells, both ends in: the canal, the streets, the way up to the belfry, the gardens (undertow.gd has the same).
CANAL = (12, 4, 13, 17)
STREETS = (4, 4, 21, 17)
CAUSEWAY = (20, 9, 24, 10)
GARDENS = ((4, 12, 4, 15), (10, 4, 10, 7), (20, 4, 21, 7), (10, 13, 10, 15), (20, 13, 21, 15))


def cells(box, yy, xx, by=0):
    x0, y0, x1, y1 = box
    return (xx >= x0 * CELL - by) & (xx < (x1 + 1) * CELL + by) & (yy >= y0 * CELL - by) & (yy < (y1 + 1) * CELL + by)


def outside(box, yy, xx):
    x0, y0, x1, y1 = box
    dx = np.maximum(np.maximum(x0 * CELL - xx, xx - (x1 + 1) * CELL + 1), 0)
    dy = np.maximum(np.maximum(y0 * CELL - yy, yy - (y1 + 1) * CELL + 1), 0)
    return np.hypot(dx, dy)


def high(yy, xx):
    """How high the ground lies: the west street lowest, the causeway highest, the canal at the bottom of it all."""
    e = 7 + 9 * np.clip((xx / CELL - 13) / 5, 0, 1) + 10 * np.clip((xx / CELL - 18.5) / 3.5, 0, 1)
    e = e + np.where(cells(CANAL, yy, xx), 0, 0) + (noise(GH, GW, 26, 7) - .5) * 5
    far = np.minimum(outside(STREETS, yy, xx), outside(CAUSEWAY, yy, xx))
    e = e - np.clip(far - 4, 0, None) * .55
    return np.where(cells(CANAL, yy, xx), 1 + (noise(GH, GW, 14, 8) > .6), e)


def cobbles(c, mask, seed):
    """Setts laid by hand in rows that waver, some sunk, some gone to silt."""
    g = rng(seed)
    wave = np.round((noise(GH, GW, 40, seed) - .5) * 7).astype(int)
    for y in range(0, GH, 5):
        x = int(g.integers(-6, 0))
        while x < GW:
            w = int(g.integers(5, 9))
            t = int(g.choice([2, 3, 3, 3, 3, 4]))
            yy0 = y + wave[min(y, GH - 1), min(max(x, 0), GW - 1)]
            for j in range(4):
                for i in range(w - 1):
                    px, py = x + i, yy0 + j
                    if 0 <= px < GW and 0 <= py < GH and mask[py, px] and not (i in (0, w - 2) and j in (0, 3)):
                        c.c[py, px] = C('silt' if t == 4 else 'tar', t + (j == 0 and i < w * .6) - (j == 3))
            x += w


STAR = ('...a...', '...ab..', 'aaaabbb', '.aaabb.', '..abb..', '.aa.bb.', '.a...b.')
SHELL = ('.aab.', 'aabab', 'babab', '.bbb.')


def ground():
    c = Cel(GW, GH)
    yy, xx = np.mgrid[0:GH, 0:GW]
    n, far = noise(GH, GW, 22, 3), np.minimum(outside(STREETS, yy, xx), outside(CAUSEWAY, yy, xx))
    c.fill(np.ones((GH, GW), bool), 'silt', 2 + (n > .56))
    ripples = (np.sin((yy + 5 * np.sin(xx * .05) + n * 14) * .55) > .93) & (far > 10) & (noise(GH, GW, 30, 15) > .5)
    c.shade(ripples, -1)
    street = (far + (noise(GH, GW, 13, 5) - .5) * 30 < 4) & ~cells(CANAL, yy, xx, 3)
    c.fill(street, 'tar', 1)
    worn = street & (noise(GH, GW, 17, 11) < .74)
    cobbles(c, worn, 21)
    drifted = street & (noise(GH, GW, 24, 12) > .69)
    c.fill(drifted, 'silt', 3 + (noise(GH, GW, 24, 12) > .78))
    # the canal: dressed edges, steps down to it at the main street, mud and a little water that stayed
    x0, y0, x1, y1 = CANAL[0] * CELL, CANAL[1] * CELL, (CANAL[2] + 1) * CELL - 1, (CANAL[3] + 1) * CELL - 1
    c.rect(x0 - 5, y0, x1 + 5, y1, C('stone', 3))
    for y in range(y0, y1, 13):
        c.rect(x0 - 5, y, x0 - 1, y, C('stone', 1)); c.rect(x1 + 1, y + 6, x1 + 5, y + 6, C('stone', 1))
    c.rect(x0 - 5, y0, x0 - 5, y1, C('stone', 5)); c.rect(x1 + 1, y0, x1 + 1, y1, C('stone', 5))
    mud = cells(CANAL, yy, xx)
    c.fill(mud, 'bog', 1 + (noise(GH, GW, 13, 31, 20) > .45) + (noise(GH, GW, 13, 31, 20) > .72))
    c.rect(x0, y0, x0 + 4, y1, C('reef', 0)); c.rect(x0 + 5, y0, x0 + 6, y1, C('reef', 1))
    for k in range(4):  # steps, both sides, the width of the street
        for a, b in ((x0 + k * 3, x0 + k * 3 + 2), (x1 - k * 3 - 2, x1 - k * 3)):
            c.rect(a, 8 * CELL + 2, b, 12 * CELL - 3, C('stone', 4 - k))
    # what the sea has planted: gardens of it, still inside their kerbs
    for i, box in enumerate(GARDENS):
        bx0, by0, bx1, by1 = box[0] * CELL + 2, box[1] * CELL + 2, (box[2] + 1) * CELL - 3, (box[3] + 1) * CELL - 3
        c.rect(bx0, by0, bx1, by1, C('stone', 2)); c.rect(bx0, by0, bx1, by0, C('stone', 4)); c.rect(bx0, by0, bx0, by1, C('stone', 4))
        c.rect(bx0 + 2, by0 + 2, bx1 - 2, by1 - 2, C('silt', 1))
        g = rng(60 + i)
        for y in range(by0 + 9, by1, 5):
            for x in range(bx0 + 4 + int(g.integers(0, 3)), bx1 - 4, 6):
                ramp = ('tide', 'weed', 'coral')[int(g.choice([0, 0, 1, 2]))]
                for h in range(int(g.integers(5, 9))):
                    lean = round(np.sin(h * .7 + x) * 1.2)
                    c.dot(x + lean, y - h, C(ramp, 2 + (h > 3))); c.dot(x + lean + 1, y - h, C(ramp, 1 + (h > 3)))
                    if h % 3 == 2:
                        c.dot(x + lean - 1, y - h, C(ramp, 4)); c.dot(x + lean + 2, y - h - 1, C(ramp, 2))
    # pools that keep the sky
    pools = np.zeros((GH, GW), bool)
    for cx, cy, rx, ry in ((95, 158, 19, 6), (160, 140, 13, 5), (262, 160, 20, 7), (322, 140, 11, 4), (88, 266, 14, 5), (246, 272, 18, 6), (312, 266, 10, 4)):
        edge = ellipse(GH, GW, cx, cy, rx + 1.5, ry + 1.5) & (noise(GH, GW, 6, cx) > .22)
        pool = ellipse(GH, GW, cx, cy, rx, ry) & (noise(GH, GW, 6, cx) > .22)
        pools |= pool
        c.fill(edge, 'tar', 1); c.fill(pool, 'blue', 2); c.fill(pool & (yy > cy), 'blue', 3)
        c.fill(pool & (abs(yy - cy - ry // 2) < 1) & (xx > cx - rx * .6) & (xx < cx + rx * .2), 'blue', 4)
    g = rng(77)
    for i in range(34):
        x, y = int(g.integers(4 * CELL, 22 * CELL)), int(g.integers(5 * CELL, 19 * CELL))
        if mud[y, x]:
            continue
        if i % 3 == 0:
            c.map(x, y, STAR, {'a': C('copper', 3), 'b': C('copper', 2)})
        else:
            c.map(x, y, SHELL, {'a': C('sand', 4), 'b': C('sand', 2)})
    e = high(yy, xx)
    seen = np.clip(1.25 - (far + (noise(GH, GW, 20, 41) - .5) * 30) / 46, 0, 1)
    # the belfry's green is the land's own: nothing of this lies on it, nor ends on a ruled line before it
    green = np.hypot((xx - 26.5 * CELL) / 92, (yy - 11 * CELL) / 92) + (noise(GH, GW, 20, 43) - .5) * .3
    seen = np.minimum(seen, np.clip((green - .86) * 5, 0, 1))
    seen = np.where(xx > 23.4 * CELL + 5 * np.sin(yy * .4), 0, seen)
    seen = np.floor(seen * 5) / 5
    # whole wherever the map is sand under it, and a ragged bit past that
    ragged = 5 + 9 * noise(GH, GW, 9, 44)
    seen = np.where(outside(STREETS, yy, xx) < ragged, 1, seen)
    way = (outside(CAUSEWAY, yy, xx) < ragged * .8) & (xx < 23.2 * CELL + 7 * (noise(GH, GW, 7, 45) - .5))
    seen = np.where(way, 1, seen)
    deep = np.dstack([np.clip(e + SINK, 0, 255), seen * 255, pools * 255]).astype(np.uint8)
    return c, Image.fromarray(deep)


# ---- what stands: a hundred years of it under the sea

MUSSEL = {'m': C('midnight', 2), 'n': C('midnight', 0), 'l': C('midnight', 4)}


def drowned(c, p, seed, door=None):
    """What the sea has done to a house: its foot dark and green, mussels by the door, weed hung from every ledge."""
    yy, xx = grid_of(c)
    g = rng(seed)
    line = p.y - 15 - 9 * noise(c.h, c.w, 9, seed)
    foot = c.a & (yy > line) & (c.c // 8 != RAMP['ink'])
    c.c = np.where(foot, RAMP['reef'] * 8 + np.clip(c.c % 8 - 1, 0, 3), c.c)
    for _ in range(26):
        x, y = int(g.integers(p.x0 + 5, p.x1 - 5)), int(p.y - g.integers(2, 15))
        if 0 <= y < c.h and foot[y, x]:
            c.map(x, y, ('lm', 'mn'), MUSSEL)
    roof = (c.c // 8 == RAMP['slate']) & (yy < p.y - 30)
    green = roof & (noise(c.h, c.w, 12, seed + 3) > .63)
    c.c = np.where(green, RAMP['tide'] * 8 + np.clip(c.c % 8, 0, 5), c.c)
    eaves = (c.c == INK) & move(roof, 0, 1) | (c.c == INK) & move(roof, 0, 2)
    ys, xs = np.nonzero(eaves)
    for i in range(0, len(xs), 5):
        if g.random() < .6:
            for h in range(int(g.integers(3, 9))):
                c.dot(xs[i] + (h % 4 == 3), ys[i] + h, C('tide', 3 - (h > 3)))


def gone(c, x, y):
    """A window open on the dark of a room, its two shutters folded back: nobody closed them."""
    c.rect(x, y, x + 15, y + 14, C('timber', 1)); c.rect(x + 1, y + 1, x + 14, y + 12, INK); c.rect(x + 2, y + 8, x + 14, y + 12, C('ink', 2))
    c.rect(x - 1, y + 13, x + 16, y + 13, C('stone', 5)); c.rect(x - 1, y + 14, x + 16, y + 14, C('stone', 2))
    for a, lit in ((x - 8, True), (x + 17, False)):
        shutter(c, a, y, 13, 7, lit, 'tide')


def shut():
    """The same shutters, closed by somebody who will be back."""
    c = Cel(36, 19)
    shutter(c, 10, 2, 13, 8, True, 'tide'); shutter(c, 18, 2, 13, 8, False, 'tide')
    c.rect(16, 8, 19, 9, C('flame', 2)); c.rect(16, 8, 19, 8, C('flame', 4))
    c.outline()
    return c, {'foot': [18, 17]}


LOAF_TIN = ('..aaaaaa..', '.abbbbbbc.', 'sssssssssk', 'sttttttttk', '.ttttttkk.')
SHOE = ('aab....', 'abb....', 'abbbbb.', 'kkkkkkk')
OARS = ('a.........b', '.a.......b.', '..a.....b..', '...aaabb...', '..b.....a..', '.bb.....aa.', 'bb.......aa')
CUPS = ('.www...www.', 'wwwww.wwwww', 'wuuwwwwuuw.', '.www...www.')
SILLS = {
    'baker': (LOAF_TIN, {'a': C('hair', 3), 'b': C('hair', 2), 'c': C('hair', 1), 's': C('silver', 3), 't': C('silver', 2), 'k': C('silver', 1)}),
    'cobbler': (SHOE, {'a': C('tan', 3), 'b': C('tan', 2), 'k': C('boot', 1)}),
    'ferryman': (OARS, {'a': C('drift', 5), 'b': C('drift', 3)}),
    'widow': (CUPS, {'w': C('plaster', 5), 'u': C('blue', 2)}),
}
SIGNS = {  # the shop's board, 18 x 14: a loaf, a shoe, a boat, a heart-shaped leaf of ivy
    'baker': ('....aaaaa...', '..aabaabab..', '.abaabaabab.', 'aabaabaababb', 'bbbbbbbbbbbb', '.bbbbbbbbbb.'),
    'cobbler': ('.aaaa.......', '.abbb.......', '.abbb.......', '.abbbbbbbb..', '.abbbbbbbbb.', '.kkk.kkkkkk.'),
    'ferryman': ('.....ab.....', '.....aabb...', '.....aabbb..', 'a....a.....b', '.aaaabbbbbb.', '..aabbbbbb..'),
}


def board(c, x, y, who):
    c.rect(x + 2, y - 3, x + 2, y, INK); c.rect(x + 15, y - 3, x + 15, y, INK)
    one = Cel(20, 16)
    one.rect(1, 1, 18, 14, C('drift', 3)); one.rect(1, 1, 18, 1, C('drift', 5)); one.rect(1, 14, 18, 14, C('drift', 1)); one.rect(18, 1, 18, 14, C('drift', 1))
    one.map(4, 4, SIGNS[who], {'a': C('amber', 5), 'b': C('amber', 3), 'k': C('amber', 1)})
    one.outline()
    c.put(one, x - 1, y - 1)


def sign_post():
    """And where it hangs: a post at the head of Saltmere's jetty."""
    c = Cel(30, 44)
    c.rect(4, 3, 7, 41, C('drift', 3)); c.rect(4, 3, 4, 41, C('drift', 5)); c.rect(7, 3, 7, 41, C('drift', 1)); c.rect(3, 2, 8, 3, C('drift', 5))
    c.rect(8, 7, 26, 8, C('drift', 4)); c.rect(8, 8, 26, 8, C('drift', 1))
    board(c, 9, 12, 'baker')
    c.outline()
    return c, {'foot': [6, 42]}


def house(who, w, seed, col, win, plaster=True, chimney_at=None):
    """One of the four: lime wall or tarred boards, slates, an open window with what was left on its sill, an open door."""
    c, p = plot(w, 3, 46)
    y, x0, x1 = p.y, p.x0 + 3, p.x1 - 3
    if plaster:
        rubble(c, x0, y - 10, x1, y, seed, 3)
        wall(c, x0, 46, x1, y - 11, seed, 6, 'plaster', 3)
    else:
        boards(c, x0, 46, x1, y, seed, 'drift', 2, 5, False)
    for x in (x0, x1 - 3):
        beam(c, x, 46, x, y, 4)
    gone(c, win, y - 31)
    rows, key = SILLS[who]
    c.map(win + 8 - len(rows[0]) // 2, y - 18 - len(rows), rows, key)
    if who in ('baker', 'widow'):
        window(c, x1 - 22 if win < 60 else x0 + 5, y - 30)
    slates(c, p.x0 - 3, p.x1 + 3, 12, 46, seed + 2, 2, 7)
    if chimney_at:
        chimney(c, chimney_at, 4, 22, seed + 3, 12)
    cx = p.door(col)
    door(c, cx, y, 'woad', 16, 28, True, True)
    c.rect(cx - 8, y - 30, cx + 7, y - 3, INK); c.rect(cx - 8, y - 12, cx + 7, y - 3, C('ink', 2))  # it stands open
    if w > 4:
        c.rect(cx + 8, y - 30, cx + 12, y - 2, C('woad', 2)); c.rect(cx + 8, y - 30, cx + 8, y - 2, C('woad', 3)); c.rect(cx + 12, y - 30, cx + 12, y - 2, C('woad', 0))
    drowned(c, p, seed)
    if who in SIGNS:
        bx = cx + (14 if w > 4 else 10)
        bracket(c, bx, y - 36); board(c, bx + 2, y - 32, who)
    cel, facts = done(c, p)
    return cel, dict(facts, window=[win + 8, y - 17])


def lost(w, seed, late):
    """Two that the sea took sooner: rafters, half their slates, a shoal's front door."""
    c, p = plot(w, 3, 40)
    y, x0, x1 = p.y, p.x0 + 3, p.x1 - 3
    rubble(c, x0, 44, x1, y, seed, 2)
    window(c, x1 - 22, y - 27)
    slates(c, p.x0 - 3, p.x1 + 3, 12, 44, seed + 2, 3, 7)
    yy, xx = grid_of(c)
    hole = ellipse(c.h, c.w, 46 if late else 58, 27, 15, 9) & (noise(c.h, c.w, 7, seed) > .3)
    c.fill(grow(hole), 'slate', 0); c.fill(hole, 'ink', 0)
    for k in range(4):
        x = (36 if late else 48) + k * 7
        for yr in range(18, 37):
            if hole[yr, x]:
                c.dot(x, yr, C('drift', 3)); c.dot(x + 1, yr, C('drift', 1))
    door(c, p.door(1), y, 'drift', 16, 26, True, False)
    drowned(c, p, seed)
    return done(c, p)


def belfry():
    """Undertow's belfry, the one thing the sea never reached the top of: a square tower that leans a hair, a room of arches for the
    bell, a clock that is right twice a day and knows when, a cap of slates, and weed to its knees."""
    w, h = 96, 196
    c = Cel(w, h)
    yy, xx = grid_of(c)
    y, a, b = h - 3, 25, 69
    ashlar(c, a - 3, y - 26, b + 3, y, 201, 3, 7, 13)
    c.rect(a - 3, y - 27, b + 3, y - 26, C('stone', 5)); c.rect(a - 3, y - 25, b + 3, y - 25, C('stone', 1))
    ashlar(c, a, y - 108, b, y - 28, 202, 3, 7, 13)
    c.shade((xx > b - 9) & (xx <= b) & (yy < y - 27), -1); c.shade((xx >= a) & (xx < a + 3) & (yy < y - 27) & (yy > y - 108), 1)
    # the gallery one sits on, and its rail
    c.rect(a - 7, y - 114, b + 7, y - 109, C('stone', 3)); c.rect(a - 7, y - 114, b + 7, y - 113, C('stone', 5)); c.rect(a - 7, y - 109, b + 7, y - 109, C('stone', 1))
    c.shade((yy > y - 109) & (yy < y - 103) & (xx >= a) & (xx <= b), -1)
    # the bell's room: four piers, the sky behind
    c.rect(a + 2, y - 150, b - 2, y - 115, C('ink', 2)); c.rect(a + 2, y - 150, b - 2, y - 144, INK)
    for x in (a, a + 20, b - 6):
        ashlar(c, x, y - 152, x + 6, y - 115, 203 + x, 3, 7, 9)
    c.rect(a - 1, y - 155, b + 1, y - 151, C('stone', 4)); c.rect(a - 1, y - 151, b + 1, y - 151, C('stone', 1))
    c.rect(a + 7, y - 144, b - 7, y - 143, C('drift', 2))
    stuck(c, a + 28, y - 143, BELL, {'a': C('copper', 4), 'b': C('tide', 4), 'c': C('tide', 2), 'k': C('slate', 1)})
    stuck(c, a + 8, y - 143, BELL, {'a': C('copper', 3), 'b': C('tide', 3), 'c': C('tide', 1), 'k': C('slate', 1)})
    cone(c, (a + b) // 2, 8, y - 155, 28, 204)
    green = (c.c // 8 == RAMP['slate']) & (noise(h, w, 11, 9) > .62)
    c.c = np.where(green, RAMP['tide'] * 8 + np.clip(c.c % 8, 0, 5), c.c)
    # the clock
    cx, cy = (a + b) // 2, y - 86
    face = ellipse(h, w, cx, cy, 13, 13)
    c.fill(face, 'stone', 1); c.fill(ellipse(h, w, cx, cy, 11.4, 11.4), 'plaster', 4); c.fill(ellipse(h, w, cx, cy, 11.4, 11.4) & (xx - cx + yy - cy > 8), 'plaster', 3)
    for k in range(12):
        an = k * np.pi / 6
        c.dot(round(cx + 9 * np.sin(an)), round(cy - 9 * np.cos(an)), C('timber', 1))
    c.line(cx, cy, cx - 4, cy - 4, INK); c.line(cx, cy, cx + 2, cy - 7, INK); c.rect(cx, cy, cx, cy, C('flame', 2))
    # two slits up its stair, then the door, three steps over the grass
    for sy in (y - 62, y - 44):
        window(c, cx - 16 if sy == y - 62 else cx + 8, sy, SLIT)
    door(c, cx, y, 'madder', 18, 28, True, True)
    line = y - 12 - 12 * noise(h, w, 8, 77)
    foot = c.a & (yy > line) & (c.c // 8 == RAMP['stone'])
    c.c = np.where(foot, RAMP['reef'] * 8 + np.clip(c.c % 8 - 1, 0, 3), c.c)
    c.outline()
    return c, {'foot': [(a + b) // 2, h - 2], 'seat': [b - 4, y - 114], 'bell': [(a + b) // 2, y - 136], 'door': [cx, y]}


def ferry(up):
    """The ferryman's boat, sunk across the canal with a plank out of her; `up`: afloat again, from quay to quay."""
    c = Cel(54, 26)
    yy, xx = grid_of(c)
    t = np.clip(np.abs((xx - 26.5) / 24.5), 0, 1)
    wide = 9.5 * (1 - t ** 2.6)
    off = yy - 12
    hull_ = (np.abs(off) <= wide) & (t < 1)
    c.fill(hull_, 'drift', 2); c.fill(hull_ & (off < 0), 'drift', 4)
    c.fill((np.abs(off) <= wide - 2) & (t < .93), 'drift', 1 - (off < -3))
    for x in range(9, 46, 6):  # her ribs
        for y in range(3, 22):
            if abs(y - 12) <= wide[y, x] - 2:
                c.dot(x, y, C('drift', 2))
    for x in (14, 26, 38):  # her thwarts
        k = int(wide[12, x]) - 2
        c.rect(x, 12 - k, x + 3, 12 + k, C('drift', 4)); c.rect(x + 3, 12 - k, x + 3, 12 + k, C('drift', 1)); c.rect(x, 12 - k, x + 3, 12 - k, C('drift', 5))
    if up:  # two planks somebody laid from quay to quay
        for y in (8, 13):
            c.rect(3, y, 50, y + 3, C('oak', 4)); c.rect(3, y, 50, y, C('oak', 5)); c.rect(3, y + 3, 50, y + 3, C('oak', 1))
            for x in (16, 33):
                c.rect(x, y, x, y + 3, C('oak', 2))
    else:
        c.fill(ellipse(26, 54, 30, 14, 11, 4) & (np.abs(off) <= wide - 2), 'silt', 3); c.map(32, 9, STAR, {'a': C('copper', 3), 'b': C('copper', 2)})
    c.outline()
    return c, {'foot': [26, 22]}


def bench():
    """Marin's: two kegs and a plank, a lamp on its end."""
    c = Cel(42, 26)
    for x in (5, 25):
        c.rect(x, 14, x + 9, 23, C('drift', 2)); c.rect(x, 14, x + 2, 23, C('drift', 4)); c.rect(x + 8, 14, x + 9, 23, C('drift', 1)); c.rect(x, 17, x + 9, 17, C('slate', 2)); c.rect(x, 21, x + 9, 21, C('slate', 1))
    c.rect(2, 11, 38, 13, C('drift', 4)); c.rect(2, 11, 38, 11, C('drift', 5)); c.rect(2, 13, 38, 13, C('drift', 1))
    c.map(31, 2, LANTERN, LANTERN_KEY)
    c.outline()
    return c, {'foot': [20, 24], 'lamp': [34, 6]}


CREWS = (('crowd_elder', 'crowd_shawl'), ('crowd_baker', 'crowd_kid'), ('crowd_fisher', 'crowd_grocer'), ('crowd_reader', 'crowd_grey'), ('crowd_draper', 'pit_old'), ('crowd_carrier', 'pit_tall'), ('crowd_player', 'pit_lass'))


def skiff(crew):
    """One of the boats they left in, and come back in: two of them sitting, a lantern on a stick between them, their bundles for'ard."""
    from folk import draw, poses
    c = Cel(56, 46)
    for who, x, flip in zip(CREWS[crew], (1, 21), (False, True)):
        one = draw(WHO[who], 0, poses(WHO[who])[0][0])
        ys = np.nonzero(one.a.any(axis=1))[0]
        sat = Cel(one.w, one.h)
        sat.c[:ys[0] + 19], sat.glow[:ys[0] + 19] = one.c[:ys[0] + 19], one.glow[:ys[0] + 19]
        if flip:
            sat.c, sat.glow = sat.c[:, ::-1].copy(), sat.glow[:, ::-1].copy()
        c.put(sat, x - 8, 31 - (ys[0] + 19))
    c.rect(28, 6, 28, 30, C('drift', 2)); c.rect(29, 6, 29, 30, C('drift', 0))
    c.map(25, 7, LANTERN, LANTERN_KEY)
    hull_ = Cel(56, 46)
    for k in range(12):  # lapped boards, high at both ends
        a, b = 4 + k * k // 16 + k // 3, 51 - k * k // 16 - k // 3
        for x in range(a, b + 1):
            lift = round(4 * abs((x - 27.5) / 24) ** 2.2) if k < 9 else 0
            hull_.dot(x, 29 + k - lift, C('drift', (5, 3, 3, 1, 3, 3, 1, 2, 2, 0, 1, 1)[k]))
    hull_.outline()
    c.put(hull_, 0, 0)
    c.c = np.where(grow(c.a) & ~c.a, INK, c.c)
    return c, {'foot': [28, 41], 'lamp': [28, 11]}


def pieces():
    return {
        'baker': house('baker', 5, 301, 2, 22, chimney_at=72), 'cobbler': house('cobbler', 4, 311, 2, 23, False),
        'ferryman': house('ferryman', 4, 321, 2, 23, False, 58), 'widow': house('widow', 5, 331, 2, 22, chimney_at=24),
        'lost_a': lost(4, 341, True), 'lost_b': lost(4, 351, False),
        'belfry': belfry(), 'ferry_sunk': ferry(False), 'ferry_up': ferry(True), 'shut': shut(), 'bench': bench(), 'sign_post': sign_post(), **{'skiff_%d' % i: skiff(i) for i in range(len(CREWS))},
    }


if __name__ == '__main__':
    out = sys.argv[1] if len(sys.argv) > 1 else WORLD
    made, deep = ground()
    made.image().save(os.path.join(out, 'isle_drowned_ground.png')); deep.save(os.path.join(out, 'isle_drowned_deep.png'))
    pack('isle_drowned', pieces(), out)

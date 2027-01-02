"""The three shops with the wing their owner has paid for (Holdings.expand_property): the house as it was, every stone of it, its door, its sign
and its lantern where they were, and against its east wall a wing by the same carpenter, lower than the roof it leans on.
Run it: it packs them as `houses_grown`."""
from houses_town import *

EAST = 157  # the first column past the east wall of a house 9 cells wide


def grown(house, cells, wing, front):
    """`house` with its `wing`, `cells` wide in all. `wing(c, p)` paints it, the old house is laid over it; it gives where the wing smokes.
    `front(c, p)`: what the money has brought to the old front."""
    main, was = house()
    c, p = plot(cells, was['cells'][1])
    smoke = wing(c, p)
    c.outline(); rooted(c, p.y, int(c.a.sum()))
    c.put(main, 0, 0)
    front(c, p)
    return c, p.facts(was['door'], was['chimneys'] + smoke, was['lamp'], was['sign'])


HAT = '''
...ab....
..aabbb..
..rrrqq..
aaaabbbcc'''.split()
CAT_VANE = '''
.bb..........b.b.
bb...........bbb.
b...........hbbbb
bb...hhhhhh.bbbbb
.bb.hbbbbbbbbbbb.
..bbbbbbbbbbbbb..
...bbbbbbbbbbb...
...bbb....bbb....
...b.b....b.b....
...b.b....b.b....
IIIIIIIIIIIIIIIII
........i........
........i........
........i........'''.split()
TALL_HAT = '''
....aab....
...aaabb...
...aabbb...
...rrrqq...
aaaaabbbbcc
.ccccccccd.'''.split()


def straw_hat(band, lit=True):
    """The colours of a hat, by day and behind a lit window."""
    def both(ramp, t):
        return (C(ramp, t), C(ramp, t)) if lit else C(ramp, t)
    return {'a': both('thatch', 5), 'b': both('thatch', 4), 'c': both('thatch', 3), 'd': both('thatch', 1), 'r': both(band, 3), 'q': both(band, 2)}


def hats(o, x, y, n, sway=()):
    """`n` straw hats, one on the other, from row `y` up; `x`: their left side. `sway`: how far each strays."""
    for k in range(n - 1):
        i, top = x + (sway[k] if k < len(sway) else 0), y - 2 - k * 3
        o.rect(i + 2, top - 1, i + 8, top - 1, C('thatch', 3)); o.rect(i + 2, top - 1, i + 4, top - 1, C('thatch', 4))
        o.rect(i, top, i + 10, top, C('thatch', 4)); o.rect(i, top, i + 4, top, C('thatch', 5)); o.rect(i + 9, top, i + 10, top, C('thatch', 3))
        o.rect(i + 1, top + 1, i + 9, top + 1, C('thatch', 1)); o.rect(i + 3, top + 1, i + 5, top + 1, C('thatch', 2))
    k = n - 1
    o.map(x + (sway[k] if k < len(sway) else 0), y - k * 3 - 5, TALL_HAT, straw_hat('madder', False))


def store(c, p):
    """Odo's: a store with a loft, a second awning, and the hats. He had asked for twelve."""
    yy, xx = grid_of(c)
    x1, cx = p.x1, 181
    wall(c, EAST, 98, x1, 129, 23, 8)
    rubble(c, EAST, 128, x1, p.y, 24)
    beam(c, x1 - 2, 98, x1 - 2, 127)
    c.rect(160, 128, 201, p.y, C('timber', 1)); c.rect(160, 131, 201, 131, C('timber', 0))
    # ---- the stall: one shelf of hats, and under it another
    c.rect(160, 111, 200, 127, C('timber', 4)); c.rect(200, 111, 200, 127, C('timber', 2)); c.rect(161, 112, 199, 125, INK); c.glow[112:126, 161:200] = C('flame', 3)
    for y in (118, 125):
        c.rect(161, y, 199, y, C('timber', 3)); c.rect(161, y + 1, 199, y + 1, C('timber', 1))
    c.rect(159, 126, 201, 126, C('timber', 5)); c.rect(159, 127, 201, 127, C('timber', 1))
    for x, y, band in ((161, 114, 'madder'), (171, 114, 'madder'), (181, 114, 'madder'), (190, 114, 'madder'), (162, 121, 'madder'), (172, 121, 'woad'), (182, 121, 'madder'), (191, 121, 'madder')):
        c.map(x, y, HAT, straw_hat(band))
    awning(c, 158, 205, 101, ramp='water')
    c.shade((yy > 112) & (yy < 115) & (xx > 160) & (xx < 200), -1)
    # ---- the loft, its door open, and one more crate on its way up
    front = gable(c, cx, 74, 27, 14, 73)
    face = (yy > front + 2) & (np.abs(xx - cx) <= 21) & (yy <= 97) & (xx >= EAST)
    b = Cel(c.w, c.h); boards(b, cx - 21, 74, cx + 21, 97, 74, base=3, wide=5)
    c.c = np.where(face, b.c, c.c)
    c.shade(face & (yy - front < 7), -1)
    c.rect(cx - 8, 84, cx + 7, 95, C('timber', 0)); c.rect(cx - 9, 83, cx + 8, 83, C('timber', 4)); c.rect(cx - 9, 83, cx - 9, 95, C('timber', 4)); c.rect(cx + 8, 84, cx + 8, 95, C('timber', 1))
    for x, tones in ((cx - 14, (4, 3, 3, 2)), (cx + 9, (3, 2, 2, 1))):  # its two leaves, folded back
        for i, t in enumerate(tones):
            c.rect(x + i, 84 + (i if x < cx else 3 - i) // 2, x + i, 95, C('timber', t))
    c.rect(cx - 21, 96, cx + 21, 98, C('timber', 2)); c.rect(cx - 21, 96, cx + 21, 96, C('timber', 4))
    barge(c, cx, 74, 27)
    c.map(cx - 8, 47, CAT_VANE, {'b': C('ink', 1), 'h': C('stone', 1), 'I': C('flame', 1), 'i': C('stone', 2)})
    c.rect(cx - 1, 78, cx + 1, 81, C('timber', 5)); c.rect(cx - 1, 81, cx + 1, 81, C('timber', 1)); c.rect(cx - 1, 82, cx + 1, 84, C('stone', 3)); c.dot(cx, 83, INK)
    c.rect(cx, 85, cx, 88, C('thatch', 4)); c.line(cx, 88, cx - 5, 91, C('thatch', 4)); c.line(cx, 88, cx + 5, 91, C('thatch', 3))
    def load(o):
        for x in (1, 5):
            o.map(x, 1, HAT, straw_hat('madder', False))
        o.rect(1, 5, 12, 9, C('timber', 4)); o.rect(1, 5, 12, 5, C('timber', 5)); o.rect(1, 7, 12, 7, C('timber', 2)); o.rect(1, 9, 12, 9, C('timber', 1)); o.rect(12, 5, 12, 9, C('timber', 2))
    stood(c, cx - 7, 89, load, 15, 12)
    for x, y, n in ((162, 92, 5), (203, 97, 4)):
        moss(c, x, y, n)
    # ---- before it, what wouldn't go in
    stood(c, 157, p.y - 13, lambda o: crate(o, 'amber', (4, 3, 2)), 25, 15)
    stood(c, 179, p.y - 13, lambda o: hats(o, 1, 13, 3, (0, 1, 0)), 14, 15)
    stood(c, 191, p.y - 23, lambda o: hats(o, 2, 23, 6, (0, 0, 1, 0, -1, 0)), 15, 25)
    c.shade((xx < 164) & (yy > 100) & (yy < 128), -1)  # the old roof's shade
    return []


def store_front(c, p):
    """The new awning's little sister over the window, and a hat on the door for whoever still hadn't understood."""
    awning(c, 15, 44, 101, 7, 'water')
    c.glow[101:111, 15:45] = -1
    c.map(74, 119, TALL_HAT, straw_hat('madder', False))


ROUND_SHIELD = '''
....jjjj....
..jjrrrrjj..
.jrRRRrrrqj.
.jRRRiirrqj.
jrRriIIjrrqj
jrRriIijrrqj
jrrrrijrrrqj
.jrrrrrrqqj.
.jqrrrrqqqj.
..jjqqqqjj..
....jjjj....'''.split()
WORK = '''
...b......b..
...b......b..
...b......y..
...b.....yyy.
.iibii...iIj.
iiibiii..iIj.
iIibiij..iIj.
iIibiij..iIj.
.IibijD..iIj.
...b.....iIj.
...b.....iIj.
..........i..'''.split()


def forge(c, p):
    """Hilda's second fire, its side open on it: an anvil that is only hers on Sundays, what is finished hung up where customers can want it."""
    yy, xx = grid_of(c)
    x0, x1 = 172, p.x1
    room = (xx >= x0) & (xx <= x1) & (yy >= 102) & (yy <= p.y)
    far = np.hypot((xx - 203) / 1.1, yy - 115) + 5 * (noise(c.h, c.w, 5, 31) - .5)
    c.fill(room, 'timber', np.where(far < 15, 1, 0)); c.fill(room & (yy >= 134), 'timber', 1)
    c.glow = np.where(room & (far < 27), np.where(far < 11, C('tile', 3), np.where(far < 18, C('tile', 2), C('tile', 1))), c.glow)
    # ---- the hearth, its hood, its fire
    rubble(c, 191, 120, 215, p.y, 32, 2, 5, (5, 9))
    c.rect(190, 119, 216, 120, C('stone', 4)); c.rect(190, 121, 216, 121, C('stone', 0))
    hood = (yy >= 103) & (yy <= 109) & (np.abs(xx - 203) <= 7 + (yy - 103) * .8)
    r = Cel(c.w, c.h); rubble(r, 188, 102, 218, 110, 33, 2, 5, (5, 9)); c.c = np.where(hood, r.c, c.c); c.glow = np.where(hood, -1, c.glow)
    c.rect(189, 109, 217, 110, C('timber', 3)); c.rect(189, 109, 217, 109, C('timber', 4)); c.rect(189, 111, 217, 111, C('timber', 0))
    for x, h, t in ((194, 1, 0), (196, 3, 1), (198, 5, 2), (200, 4, 2), (202, 7, 3), (204, 6, 3), (206, 4, 2), (208, 5, 1), (210, 2, 0)):
        c.rect(x, 119 - h, x + 1, 118, C('flame', t)); c.glow[119 - h:119, x:x + 2] = C('flame', min(4, t + 1))
    c.rect(194, 118, 211, 118, C('flame', 2)); c.glow[118, 194:212] = C('flame', 4)
    c.shade((yy >= 122) & (yy < 126) & (xx > 195) & (xx < 211), 1)
    # ---- her week's work on its rail, the anvil under it with the next one cooling
    c.rect(173, 106, 189, 106, C('timber', 3)); c.rect(173, 107, 189, 107, C('timber', 1))
    steel = {'b': C('timber', 3), 'y': C('flame', 2), 'i': C('stone', 3), 'I': (C('stone', 5), C('flame', 1)), 'j': C('stone', 2)}
    c.map(176, 107, WORK, {**steel, 'D': -1})
    stood(c, 174, p.y - 11, lambda o: o.map(1, 1, ANVIL, {'i': C('stone', 2), 'I': (C('stone', 4), C('flame', 2)), 'j': C('stone', 1), 'b': C('timber', 2), 'B': C('timber', 3), 'C': C('timber', 1)}), 14, 13)
    c.rect(177, 125, 183, 125, C('flame', 2)); c.rect(178, 125, 181, 125, C('flame', 3)); c.glow[125, 177:184] = C('flame', 3)
    for x in (x0, x1 - 2):
        beam(c, x, 102, x, p.y)
    beam(c, x0, 102, x1, 102); beam(c, x1 - 3, 110, x1 - 8, 105, 2)
    # ---- lower slates, one hole stopped with what was at hand, a second chimney
    slope(c, 164, 225, 74, 101, 34, 'stone', hip=8, lip=SLATE, sun=-.55)
    paint = {'j': C('stone', 3), 'r': C('red', 2), 'R': C('red', 3), 'q': C('red', 1), 'i': C('stone', 4), 'I': C('stone', 5)}
    c.map(181, 84, ROUND_SHIELD, {**paint, 'r': C('woad', 2), 'R': C('woad', 3), 'q': C('woad', 1)})
    smoke = chimney(c, 198, 40, 84, 35, 12)
    c.glow[41, 200:208] = C('flame', 1)
    stood(c, 206, p.y - 11, lambda o: o.map(1, 1, ROUND_SHIELD, paint), 14, 13)
    return [smoke]


def forge_front(c, p):
    """The best of the three, by the door."""
    gold = {'j': C('amber', 1), 'r': C('amber', 3), 'R': C('amber', 4), 'q': C('amber', 2), 'i': C('stone', 4), 'I': C('stone', 5)}
    stood(c, 96, p.y - 11, lambda o: o.map(1, 1, ROUND_SHIELD, gold), 14, 13)


def glasshouse(c, p):
    """Vex's: old panes in a painted frame, and what grows behind them wanting out. One pane went; a plank took its place."""
    yy, xx = grid_of(c)
    x0, x1, top, eave = EAST - 1, p.x1, 80, 102
    rubble(c, x0, 127, x1, p.y, 41)
    c.rect(x0, 126, x1, 127, C('plaster', 4)); c.rect(x0, 127, x1, 127, C('plaster', 2))
    hip = np.clip((eave - yy) / (eave - top), 0, 1) * 7
    roof = (yy >= top) & (yy < eave) & (xx <= x1 + 3 - hip) & (xx >= x0 - 4)
    front = (yy >= eave) & (yy <= 125) & (xx >= x0) & (xx <= x1)
    pane = roof | front
    # glass: sky on the slope, the dim green room through the front; then leaves, the near ones flat against it
    sheen = ((xx + yy) % 23 < 4) | ((xx + yy) % 23 == 6)
    c.fill(roof, 'water', np.where(sheen, 5, 4)); c.fill(front, 'water', np.where(sheen, 3, 1))
    # at night one lamp hangs in there, the near leaves dark against it
    far = np.hypot(xx - 167, (yy - 114) * 1.1)
    c.glow = np.where(pane, np.where(far < 5, C('flame', 5), np.where(far < 10, C('flame', 4), np.where(far < 15, C('flame', 3), np.where(far < 21, C('leaf', 4), np.where(front, C('leaf', 3), C('leaf', 1)))))), c.glow)
    was = c.glow.copy()
    leafy(c, [(162, 121, 6, 30), (171, 117, 6, 26), (181, 121, 6, 32), (186, 112, 4, 14), (160, 109, 4, 12), (175, 108, 4, 10)], 42, (2, 3, 4))
    leafy(c, [(163, 96, 5, 16), (178, 97, 5, 16), (171, 90, 3, 7)], 43, (3, 4))
    grown_ = (c.glow != was) | (np.isin(c.c, [C('leaf', t) for t in range(1, 6)]) & pane)
    c.glow = np.where(grown_ & pane, -1, c.glow)
    out = ~pane & (yy < 126) & (xx >= x0 - 4) & (np.isin(c.c, [C('leaf', t) for t in range(1, 6)]))
    c.c = np.where(out, -1, c.c)
    # the frame: upright bars, a rail across each, the eave between
    for x in range(x0 + 1, x1 + 1, 8):
        bar = (xx == x) & pane
        c.fill(bar, 'plaster', np.where(yy < eave, 5, 4)); c.fill((xx == x + 1) & pane, 'plaster', 2)
    for y, a in ((90, 5), (113, 4)):
        c.fill((yy == y) & pane, 'plaster', a); c.fill((yy == y + 1) & pane, 'plaster', 2)
    c.rect(x0, eave - 1, x1 + 3, eave - 1, C('plaster', 5)); c.rect(x0, eave, x1 + 3, eave, C('plaster', 4)); c.rect(x0, eave + 1, x1 + 3, eave + 1, C('plaster', 1))
    c.fill((yy >= top) & (yy < top + 2) & (xx >= x0) & (xx <= x1 - 4), 'plaster', np.where(yy == top, 5, 3))
    edge = roof & (xx > x1 + 1 - hip)
    c.fill(edge, 'plaster', 3)
    c.rect(x1 - 1, eave, x1, 126, C('plaster', 3)); c.rect(x1, eave + 1, x1, 126, C('plaster', 2))
    c.glow = np.where(np.isin(c.c, [C('plaster', t) for t in range(6)]), -1, c.glow)
    # the plank, and one leaf that found the way round it
    c.rect(174, 104, 180, 112, C('timber', 3)); c.rect(174, 104, 180, 104, C('timber', 5)); c.rect(177, 105, 177, 112, C('timber', 1)); c.rect(174, 112, 180, 112, C('timber', 1))
    for q in ((175, 106), (179, 106), (175, 110), (179, 110)):
        c.dot(*q, C('stone', 4))
    c.glow[104:113, 174:181] = -1
    for x, y, t in ((181, 110, 4), (182, 111, 5), (182, 112, 4), (183, 111, 3)):
        c.dot(x, y, C('leaf', t))
    c.shade((xx < x0 + 6) & (yy > 100) & (yy < 126), -1)
    return []


POTTED = '''
....v......
...vyv..l..
.l..v..lLl.
lLl.l.l.Ll.
.LLlLlLlL..
.ldLLLLLdLl
..lLLdLLLl.
..ldLLLdl..
..kkkkkkk..
..KKkkkjj..
...Kkkkj...
...Kkkkj...
...kkkjj...'''.split()


def glass_front(c, p):
    """Two that had no room in there, either side of the door."""
    pot = {'l': C('leaf', 4), 'L': C('leaf', 3), 'd': C('leaf', 1), 'k': C('madder', 3), 'K': C('madder', 4), 'j': C('madder', 1), 'y': C('flame', 3)}
    for x, petal in ((57, 'petal'), (95, 'lilac')):
        stood(c, x, p.y - 13, lambda o: o.map(1, 1, POTTED, {**pot, 'v': C(petal, 3)}), 13, 15)


def shop_grown():
    return grown(shop, 12, store, store_front)


def smith_grown():
    return grown(smith, 13, forge, forge_front)


def alchemist_grown():
    return grown(alchemist, 11, glasshouse, glass_front)


if __name__ == '__main__':
    pack('houses_grown', {f.__name__: f() for f in (shop_grown, smith_grown, alchemist_grown)})

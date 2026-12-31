"""Inside the houses by the fields (assets/data/homes_fields.json): each room's shell and what only that room has.

python -B indoors_fields.py: draws them all again from nothing: indoors_fields.png, _lit.png and .json."""
import rooms
from furniture import *
from kit import grow, move, noise, poly, rng
from rooms import GLASS_IN, grid_of

LINEN = {q: C('plaster', int(q)) for q in '12345'}


def coloured(ramp, by=0):
    return {q: C(ramp, max(0, int(q) + by)) for q in '012345'}


def glass(c, x0, y0, x1, y1, seed, lead=(4, 4)):
    """Small leaded panes, no two of one tint; a streak of sky across them."""
    g = rng(seed)
    for y in range(y0, y1 + 1, lead[1]):
        for x in range(x0, x1 + 1, lead[0]):
            q = 'aabbcd'[min(5, max(0, (y - y0) * 5 // max(1, y1 - y0) + int(g.integers(-1, 2))))]
            c.map(x, y, [q * (min(x + lead[0] - 1, x1) - x + 1)] * (min(y + lead[1] - 1, y1) - y + 1), GLASS_IN)
    for x in range(x0 + lead[0] - 1, x1, lead[0]):
        c.rect(x, y0, x, y1, C('soot', 2))
    for y in range(y0 + lead[1] - 1, y1, lead[1]):
        c.rect(x0, y, x1, y, C('soot', 2))


# ---- Ana's, where a kite is being mended

SWALLOW = ['b...b', '.b.b.', '..b..']


def kite_wall(c):
    """Limewash with a little yellow in it, over boards painted the blue of the sky the last kite went into. The swallows were stencilled by
    somebody tall as far as the stencil lasted; the last three are by hand, and by somebody shorter."""
    rooms.lime(c, 5, 19, 37, 4, .7, 0)
    for i, x in enumerate(range(9, c.w - 60, 21)):
        c.map(x, 7 + (0, 1, 0, 2)[i % 4], SWALLOW, {'b': C('woad', 1)})
    for x, y, rows in ((c.w - 52, 11, ['b.....b', '.bb.bb.', '...b...']), (c.w - 35, 9, ['.b..b', '..bb.', '.b...']), (c.w - 18, 13, ['b...b', 'bb.bb', '..b..', '..b..'])):
        c.map(x, y, rows, {'b': C('madder', 2)})
    rooms.dado(c, 22, 29, 6, 'woad', 1, (9, 14)); rooms.rail(c, 19, 'ivory', 3); rooms.skirting(c, 'ivory', 2); rooms.plate(c, 27, 'timber', 3)


def kite_floor(c, worn):
    """Boards scrubbed pale with sand, and a hopscotch chalked across them, for when it rains."""
    rooms.boards(c, 53, [('ivory', 2), ('ivory', 2), ('coral', 3), ('drift', 4)], (7, 10), (46, 104), worn, .12)
    g = rng(5)
    chalk = lambda x0, y0, x1, y1: [c.dot(x, y, C('plaster', 5)) for x in range(x0, x1 + 1) for y in range(y0, y1 + 1) if (x in (x0, x1) or y in (y0, y1)) and g.random() > .12]
    for x, y in ((33, 116), (33, 104), (27, 92), (39, 92), (33, 80), (27, 68), (39, 68), (33, 56)):
        chalk(x, y - 3, x + 12, y + 9)
    c.map(38, 97, ['.33.', '3221', '.11.'], coloured('slate'))


def window_kite():
    """The bay: three lights, what is left of a yellow bedspread drawn back from them, and the roses, which have started looking in."""
    c = Cel(50, 34)
    c.rect(2, 5, 47, 24, C('ivory', 3)); c.rect(2, 5, 47, 5, C('ivory', 4)); c.rect(2, 5, 2, 24, C('ivory', 4)); c.rect(47, 6, 47, 24, C('ivory', 1))
    c.rect(4, 7, 45, 22, C('soot', 0))
    for i, x in enumerate((5, 19, 33)):
        glass(c, x, 8, x + 11, 21, 61 + i)
        c.rect(x + 12, 7, x + 13, 22, C('ivory', 3)); c.rect(x + 13, 7, x + 13, 22, C('ivory', 1))
    c.rect(45, 7, 46, 22, C('ivory', 3))
    out = {'m': (C('leaf', 3), C('leaf', 0)), 'M': (C('leaf', 4), C('leaf', 1)), 'r': (C('red', 3), C('wine', 1)), 'R': (C('petal', 3), C('wine', 2)), 'd': (C('red', 2), C('wine', 0))}
    c.map(13, 14, ['......mM..........', '...Rr.mm....Mm....', '..Rrrd.mmM.mm.....', '...rd.mRrmmm.MRr..', 'M.mmm.Rrrdm.mRrrdm', 'mmMmmm.rd.mMmmrdmm', '.mm.mmmm.mmmm.mmm.', 'mm.mm..mmm.mm.m.mm'], out)
    for x in (17, 18, 31, 32):
        c.rect(x, 7, x, 22, C('ivory', 3 if x % 2 else 1))
    c.rect(1, 23, 48, 25, C('ivory', 3)); c.rect(1, 23, 48, 23, C('ivory', 4)); c.rect(1, 25, 48, 25, C('ivory', 1)); c.rect(3, 26, 46, 26, C('woad', 0))
    cloth = {'4': C('gilt', 4), '3': C('gilt', 3), '2': C('gilt', 2), '1': C('gilt', 1), 'w': C('madder', 3), 'v': C('madder', 2)}
    fall = ['43343323', '43243323', '43243232', '4324322.', '432432..', '43232...', '4322....', '4322....', 'wwwv....', '4332....', '43322...', '433223..', '432232..', '432.323.', '432.322.', '.21..21.']
    c.map(3, 6, fall, cloth); c.map(39, 6, fall, cloth, True)
    c.rect(1, 4, 48, 4, C('timber', 4)); c.rect(1, 5, 48, 5, C('timber', 1)); c.dot(1, 5, C('timber', 3)); c.dot(48, 4, C('timber', 5))
    lay(c, lambda n: n.map(29, 18, ['.55.', '4554', '4554', '.33.'], coloured('ice')), line=('woad', 0))
    c, said = hang(c, 3)
    return c, dict(said, panes=[7, 8, 40, 14])


def door_kite():
    """The back door, blue as the boards. Up its white jamb, a notch for every birthday; under the last but one, two books to stand on."""
    c = Cel(34, 34)
    c.rect(3, 3, 30, 31, C('ivory', 3)); c.rect(3, 3, 30, 3, C('ivory', 4)); c.rect(3, 3, 3, 31, C('ivory', 4)); c.rect(30, 4, 30, 31, C('ivory', 1)); c.rect(7, 6, 22, 31, INK)
    for i, (x, w) in enumerate(((8, 4), (12, 3), (15, 4), (19, 3))):
        t = (3, 2, 3, 2)[i]
        c.rect(x, 7, x + w - 1, 31, C('woad', t)); c.rect(x + w - 1, 7, x + w - 1, 31, C('woad', 0)); c.rect(x, 7, x + w - 1, 8, C('woad', 1)); c.rect(x, 29, x + w - 2, 31, C('timber', 2)); c.rect(x + i % 2, 26, x + i % 2, 28, C('timber', 3))
    for y in (11, 24):
        c.rect(8, y, 21, y + 1, C('woad', 3)); c.rect(8, y + 2, 21, y + 2, C('woad', 0)); c.rect(8, y, 13, y, C('blackiron', 3)); c.rect(8, y + 1, 12, y + 1, C('blackiron', 1))
    c.map(18, 17, ['.4.', '4.3', '.3.'], coloured('blackiron')); c.rect(17, 20, 20, 21, C('timber', 3)); c.rect(17, 20, 20, 20, C('timber', 5))
    for y, ramp, t in ((24, 'woad', 1), (21, 'leaf', 2), (18, 'woad', 1), (15, 'madder', 2)):
        c.rect(24, y, 28, y, C(ramp, t)); c.dot(23, y, C('timber', 1))
    c.rect(24, 10, 29, 10, C('red', 2)); c.rect(24, 11, 27, 11, C('red', 1)); c.dot(23, 10, C('timber', 0))
    lay(c, lambda n: (n.rect(23, 29, 31, 31, C('madder', 2)), n.rect(23, 29, 31, 29, C('madder', 3)), n.rect(30, 30, 31, 30, C('ivory', 4)), n.rect(24, 26, 31, 28, C('moss', 2)), n.rect(24, 26, 31, 26, C('moss', 3)), n.rect(30, 27, 31, 27, C('ivory', 4))))
    return hang(c, 2)


def hearth_kite(frame):
    """Brick under forty coats of whitewash, and round the mouth a tile for each house they ever lodged in: no two of them match."""
    c, yy, xx = canvas(46, 58)
    foot, mid = 55, 22.5
    breast = (xx >= 9 - (yy > 22)) & (xx <= 36 + (yy > 22)) & (yy >= 4) & (yy <= 27)
    c.fill(breast, 'plaster', 4); c.fill(breast & (xx > 33), 'plaster', 2); c.fill(breast & (xx < 11), 'plaster', 5)
    for y in range(7, 27, 5):
        c.fill(breast & (yy == y) & (noise(58, 46, 5, y) > .42), 'ivory', 2)
        for x in range(12 + (y % 2) * 4, 36, 9):
            c.rect(x, y + 1, x, y + 3, C('ivory', 2))
    c.fill(breast & (np.abs(xx - mid + (noise(58, 46, 4, 3) - .5) * 8) < (yy - 12) * .5) & (yy > 14), 'ivory', 2)
    c.rect(8, 1, 37, 4, C('ivory', 3)); c.rect(8, 1, 37, 1, C('plaster', 5)); c.rect(8, 4, 37, 4, C('ivory', 1)); c.rect(12, 2, 33, 2, C('soot', 1))
    c.rect(3, 33, 42, foot, C('plaster', 3)); c.rect(3, 33, 3, foot, C('plaster', 5)); c.rect(41, 33, 42, foot, C('plaster', 1))
    mouth = (xx >= 13) & (xx <= 32) & (yy <= foot - 2) & (yy > 34) & ~((yy < 37) & (np.abs(xx - mid) > 7 + (yy - 35)))
    for j, y in enumerate(range(34, 54, 5)):                                   # the tiles
        for i, x in enumerate((4, 8, 33, 37)):
            ramp, t = (('woad', 2), ('plaster', 5), ('gilt', 3), ('madder', 3), ('leaf', 3), ('plaster', 5), ('woad', 3), ('gilt', 2))[(j * 3 + i * 5 + j * i) % 8]
            c.rect(x + 1, y + 1, x + 3 + (i % 2 == 0) * 0, y + 4, C(ramp, t)); c.rect(x + 1, y + 1, x + 3, y + 1, C(ramp, min(t + 1, 5))); c.rect(x, y, x, y + 4, C('ivory', 1)); c.rect(x, y, x + 3, y, C('ivory', 1))
            c.map(x + 1, y + 2, [('.k.', 'k.k', '.k.')[(i + j) % 3], ('k.k', '.k.', 'k.k')[(i + j) % 3]], {'k': C('woad', 1) if ramp == 'plaster' else C(ramp, max(0, t - 1))})
    c.fill(grow(mouth) & ~mouth & (yy > 33), 'ivory', 1); c.fill(mouth, 'ink', 0)
    q = np.hypot((xx - mid) / 13, (yy - 53) / 17) + (noise(c.h, c.w, 4, 7) - .5) * .22
    for r, t in ((1.0, 0), (.76, 1), (.5, 2)):
        m = mouth & (q < r)
        c.fill(m, 'ember', t); c.glow = np.where(m, C('ember', t), c.glow)
    brick = mouth & (q < .92) & ((yy % 4 == 1) | ((xx + yy // 4 * 4) % 8 == 0))
    c.c = np.where(brick, shift(c.c, -1), c.c)
    coals(c, 15, 30, 50, foot - 2, frame, 5)
    fire(c, 22, 51, frame, .95, HEARTH)
    lay(c, lambda n: (rod(n, [(15, 50), (29, 52)], 1.1, OAK, 2), rod(n, [(18, 52.5), (28, 49.5)], 1.0, OAK, 1)), line=(OAK, 0))
    c.rect(16, 51, 24, 51, C('ember', 4))
    c.rect(2, foot - 1, 43, foot, C('stone', 3)); c.rect(2, foot - 1, 43, foot - 1, C('stone', 5)); c.rect(2, foot, 43, foot, C('stone', 1)); worn(c, 2, 43, foot - 1, 8)
    c.rect(2, 27, 43, 32, C('timber', 3)); c.rect(2, 27, 43, 27, C('timber', 5)); c.rect(2, 28, 43, 28, C('timber', 4)); c.rect(2, 32, 43, 32, C('timber', 0))   # the mantel, its scallops cut with a borrowed saw
    for x in range(3, 43, 5):
        c.rect(x, 31, x + 1, 31, C('timber', 1)); c.dot(x + 3, 31, C('timber', 4))
    c.map(4, 13, ['...g...r.', '.y.g..rrr', 'yyy.g..r.', '.y.gg.g..', '..gg.gg..', '...ggg...', '..5554...', '..5bb4...', '..5554...', '..bbb3...', '..5553...', '...553...', '..5443...', '..4433...'],
          {**LINEN, 'g': C('leaf', 3), 'y': C('gilt', 3), 'r': C('red', 3), 'b': C('woad', 2)})                       # what grew by the road this week
    lay(c, lambda n: n.map(33, 20, ['..32...', '.4332..', '433k32.', '5543322', '.443321', '..4321.', '...1...'], {**coloured('tan'), 'k': C('timber', 1)}), line=('ivory', 1))   # a wooden bird she was carved once
    f = candle(c, 26, 26, 4, frame); c.rect(24, 26, 28, 26, C('gilt', 2)); c.rect(24, 26, 25, 26, C('gilt', 4))
    return c, f


def shelf_mug():
    """One mug on one nail, with the tower of Greyhold on it. The wall round it is a shade cleaner than the wall; over it, whatever is in flower."""
    c = Cel(18, 34)
    c.rect(2, 9, 15, 19, C('plaster', 5))
    c.rect(2, 9, 15, 10, C('timber', 3)); c.rect(2, 9, 15, 9, C('timber', 5)); c.rect(2, 11, 15, 11, C('timber', 0)); c.dot(3, 12, C('timber', 2)); c.dot(14, 12, C('timber', 2))
    c.map(9, 3, ['.pq...', 'pqqp..', '.pg.p.', '.gg.g.', '.4554.', '..44..'], {'p': C('petal', 3), 'q': C('petal', 2), 'g': C('leaf', 3), '5': C('ice', 4), '4': C('ice', 3)})
    c.dot(6, 12, C('blackiron', 3)); c.dot(6, 13, C('blackiron', 1))
    lay(c, lambda n: n.map(3, 13, ['..33.....', '.3..3....', '45555554.', '4s5s5s53.', '4sssss53.', '45sss543.', '45sks543.', '45sks543.', '4sssss43.', '34444433.', '.333332..'], {**LINEN, 's': C('slate', 2), 'k': C('slate', 0)}), line=('timber', 1))
    return hang(c, 1)


def drawings():
    """Pegged on a string: the house, the dog, the kite as it was; and a tower, with somebody at the foot of it, waving."""
    c = Cel(50, 34)
    for x in range(2, 48):
        c.dot(x, 6 + int(round(2.6 * np.sin((x - 2) / 45 * np.pi))), C('hide', 4))
    pages = (
        (3, 8, ['4555555554', '4555rr5554', '455rrrr554', '45rrrrrr54', '455bbbb554', '455bkkb554', '455bkkb554', '4gggggggg4', '4444444443']),
        (15, 9, ['4555555554', '4555555554', '45h55555h4', '4khhhhhh54', '4hhhhhhh54', '455h5h5h54', '455h5h5h54', '4gggggggg4', '4444444443']),
        (27, 9, ['4555555r54', '455555rrb4', '45555rrbb4', '455555bb54', '4555y5b554', '455y555554', '45y5y55554', '4gggggggg4', '4444444443']),
        (38, 8, ['4555555554', '4sss555554', '4sss555554', '4sks555r54', '4sss555pr4', '4sks555r54', '4sss555b54', '4gggggggg4', '4444444443']))
    for x, y, rows in pages:
        lay(c, lambda n: n.map(x, y, rows, {'5': C('plaster', 5), '4': C('plaster', 4), '3': C('ivory', 2), 'r': C('madder', 3), 'b': C('woad', 2), 'k': C('soot', 1), 'g': C('leaf', 3), 'h': C('umber', 2), 'y': C('gilt', 2), 's': C('slate', 2), 'p': C('tan', 3)}), line=('ivory', 1))
        c.rect(x + 4, y - 1, x + 4, y, C('timber', 3)); c.dot(x + 4, y - 1, C('timber', 5))
    return hang(c, 3)


QUILT = [('madder', 2), ('ivory', 3), ('woad', 2), ('gilt', 2), ('leaf', 3), ('petal', 2), ('woad', 1), ('plaster', 4), ('madder', 3)]


def bed_nell():
    """A small bed in a loud quilt: every shirt, curtain and flag this family has worn out. What sticks out from under it is a stick, for later."""
    c, y1, x1 = bed_frame(7, 0, 'woad')
    c.map(8, 1, ['.p..p.', 'pqppqp', '.pqqp.'], {'p': C('gilt', 3), 'q': C('gilt', 2)})
    pillow(c, 4, 9, x1 - 2, 14)
    c.rect(3, 15, x1 - 1, 17, C('plaster', 4)); c.rect(3, 17, x1 - 1, 17, C('ivory', 1))
    g = rng(12)
    for j, y in enumerate(range(18, y1 - 5, 4)):
        for i, x in enumerate(range(3, x1, 4)):
            ramp, t = QUILT[(j * 4 + i * 5 + int(g.integers(0, 2))) % 9]
            c.rect(x, y, min(x + 3, x1 - 1), min(y + 3, y1 - 6), C(ramp, t)); c.rect(x, y, min(x + 3, x1 - 1), y, C(ramp, t + 1 if t < 4 else t)); c.rect(min(x + 3, x1 - 1), y, min(x + 3, x1 - 1), min(y + 3, y1 - 6), C(ramp, max(0, t - 1)))
            if (i + j) % 3 == 0:
                c.dot(x + 1, y + 2, C(ramp, max(0, t - 1)))
    footboard(c, y1, x1, 'woad')
    return stand(c, 1, 2)


def bed_ana():
    """White paint, a rose carved at its head by a sister who meant it for a wedding, a red cover; and at its foot the shawl, still in its folds."""
    c, y1, x1 = bed_frame(9, 0, 'ivory')
    c.map(6, 4, ['..mRrm..', '.mRrrdm.', 'm.mrdm.m', '.m.mm.m.'], {'m': C('leaf', 2), 'R': C('red', 3), 'r': C('madder', 3), 'd': C('madder', 1)})
    pillow(c, 4, 11, x1 - 2, 16)
    c.rect(3, 17, x1 - 1, 19, C('plaster', 4)); c.rect(3, 19, x1 - 1, 19, C('ivory', 1)); c.rect(5, 18, x1 - 3, 18, C('woad', 3))
    blanket(c, 3, 20, x1 - 1, y1 - 6, 'madder', 2, 11, 3, ('gilt', 2))
    c.rect(3, y1 - 13, x1 - 1, y1 - 9, C('leaf', 2)); c.rect(3, y1 - 13, x1 - 1, y1 - 13, C('leaf', 3)); c.rect(3, y1 - 9, x1 - 1, y1 - 9, C('leaf', 1))
    for x in range(4, x1 - 1, 3):
        c.dot(x, y1 - 11, C('gilt', 3)); c.dot(x, y1 - 8, C('leaf', 2))
    footboard(c, y1, x1, 'ivory')
    return stand(c, 1, 2)


def table_kite(frame):
    """Two doors' worth of table, and the kite laid across all of it: a new spar, a square of the flowered curtain where the tree went through;
    its tail goes over the edge and down to the floor, because that is as far as the ribbon has got."""
    c, yy, xx, cx, y1 = piece(4, 2, 14)
    c.rect(7, 36, 58, 39, C('timber', 0)); c.rect(8, y1 - 5, 57, y1 - 4, C('timber', 1)); c.rect(8, y1 - 5, 57, y1 - 5, C('timber', 3))
    for x in (4, 57):
        leg(c, x, 34, y1, 4, 'timber', 2)
    top(c, 2, 13, 63, 33, 87, 3, 'timber', 3, (18, 23, 28))
    nose, tail, up, low, heart = (59, 19), (11, 27), (39, 9), (47, 32), (43, 21)
    shadow = poly(c.h, c.w, [(59, 21), (11, 29), (40, 14), (48, 34)]) & (yy <= 33)
    c.shade(shadow, -1)

    def kite(n):
        for pts, ramp, t in (((nose, up, heart), 'red', 3), ((up, tail, heart), 'plaster', 5), ((tail, low, heart), 'red', 2), ((low, nose, heart), 'blue', 2)):
            n.fill(poly(c.h, c.w, list(pts)), ramp, t)
        m = poly(c.h, c.w, [nose, up, tail, low])
        n.shade(m & ~move(m, 0, 1) & (xx < 40), 0)
        n.line(*tail, *nose, C('timber', 4)); n.line(*up, *low, C('timber', 3))
        for (x, y), (a, b) in ((nose, up), (up, tail), (tail, low), (low, nose)):
            n.line(x, y, a, b, C('gilt', 4 if y > b else 2))
        patch = (xx >= 27) & (xx <= 34) & (yy >= 17) & (yy <= 21)
        n.fill(patch, 'gilt', 3)
        for x, y in ((28, 18), (32, 18), (30, 20), (34, 20)):
            n.dot(x, y, C('red', 2)); n.dot(x + 1, y, C('leaf', 2))
        for x in range(27, 35, 2):
            n.dot(x, 16, C('soot', 1)); n.dot(x, 22, C('soot', 1))
        n.rect(42, 20, 44, 22, C('hide', 3)); n.dot(43, 21, C('hide', 1))
    lay(c, kite)
    way = [(11, 27), (7, 29), (4, 32), (4, 36), (8, 39), (6, 42), (12, 44)]   # the tail, over the edge and along the floor
    for a, b in zip(way, way[1:]):
        c.line(*a, *b, C('ivory', 4))
    for (x, y), ramp in zip(way[1:], ('red', 'gilt', 'blue', 'red', 'gilt', 'blue')):
        t = 3 if ramp != 'blue' else 2
        lay(c, lambda n: n.map(x - 2, y - 1, ['4..4.', '43343', '3..3.'], {'4': C(ramp, t), '3': C(ramp, t - 1)}))
    lay(c, lambda n: n.map(4, 13, ['..t....', '..t....', '..ut...', '34443..', '3wwwu3.', '4443321', '4443321', '.33321.'], {**coloured('umber'), 't': C('timber', 5), 'u': C('timber', 3), 'w': C('ivory', 4)}), line=('timber', 0))   # the glue, and its brush
    lay(c, lambda n: n.map(16, 13, ['.434.', '43243', '34342', '.232.'], coloured('ivory')), line=('timber', 0)); c.line(21, 16, 27, 14, C('ivory', 4))                    # string
    lay(c, lambda n: n.map(52, 27, ['4..4..', '.44...', '..3...', 'r3.rr.', 'rr.r.r', '...rr.'], {'4': C('silver', 4), '3': C('silver', 3), 'r': C('madder', 2)}), line=('timber', 0))    # and the good scissors
    c.rect(54, 13, 59, 14, C('gilt', 1)); c.rect(54, 13, 58, 13, C('gilt', 3)); f = candle(c, 56, 12, 5, frame)
    return c, f


def rug_kite():
    """Braided out of everything the quilt had no room for, from the middle outwards, over two winters; a mauve year, then a blue one."""
    w, h = 124, 76
    c = Cel(w + 2, h + 2)
    yy, xx = grid_of(c)
    r = np.hypot((xx - w / 2 - .5) / (w / 2), (yy - h / 2 - .5) / (h / 2))
    a = np.arctan2((yy - h / 2) / h, (xx - w / 2) / w)
    ring = np.clip((r * 13).astype(int), 0, 12)
    rings = [('gilt', 2), ('madder', 2), ('madder', 2), ('madder', 1), ('ivory', 2), ('woad', 1), ('woad', 1), ('woad', 2), ('woad', 1), ('ivory', 2), ('madder', 1), ('madder', 2), ('woad', 1)]
    m = r <= 1
    for i, (ramp, t) in enumerate(rings):
        on = m & (ring == i)
        c.fill(on, ramp, t)
        turn = ((a + np.pi) * (i + 2) * 3.2 + r * 40) % 2
        c.shade(on & (turn < .55), -1)
    c.fill(m & ~move(m, 0, -1), 'woad', 0); c.shade(m & ~move(m, 0, -2) & move(m, 0, -1), -1)
    return c, {'foot': [c.w // 2, c.h - 1], 'cells': [7, 4], 'flat': True}


def shelf_kite():
    """What Ana is learning to teach from: copybooks, a slate, a jar of chalks, and a globe that ends at the Mire."""
    c, rows = carcass(2, 5, 'woad')
    a, b, d = rows
    x = 4
    for ramp, t, w, up in (('madder', 2, 3, 6), ('gilt', 2, 2, 7), ('leaf', 2, 3, 6), ('ivory', 3, 2, 5), ('madder', 3, 2, 6), ('slate', 2, 3, 7)):
        c.rect(x, a - up, x + w - 1, a, C(ramp, t)); c.rect(x, a - up, x, a, C(ramp, t + 1)); c.rect(x, a - up + 2, x + w - 1, a - up + 2, C(ramp, t - 1)); x += w
    lay(c, lambda n: n.map(20, a - 7, ['.544.', '54ll3', '4lll2', '4l433', '.332.', '..1..', '.111.'], {**coloured('ice', -1), 'l': C('leaf', 3), '1': C('timber', 3)}), line=('woad', 0))
    lay(c, lambda n: n.map(5, b - 6, ['tttttttt', 'tkkwkkkt', 'tkwkwkkt', 'twkkkwkt', 'tkkkkkkt', 'tttttttt'], {'t': C('timber', 4), 'k': C('slate', 1), 'w': C('plaster', 5)}), line=('woad', 0))
    for i in range(3):
        c.rect(16 + i % 2, b - i * 2 - 1, 26 - i, b - i * 2, C(('ivory', 'gilt', 'madder')[i], 3 - (i > 0))); c.rect(16 + i % 2, b - i * 2, 26 - i, b - i * 2, C('ivory', 1))
    lay(c, lambda n: n.map(5, d - 6, ['w.r.b.', 'w.rwb.', '44444.', '4333r.', '43332.', '43322.', '.222..'], {**coloured('ice'), 'w': C('plaster', 5), 'r': C('petal', 2), 'b': C('blue', 3)}), line=('woad', 0))
    lay(c, lambda n: n.map(14, d - 5, ['.44444444444.', '4333333333332', '4232323232322', '3323232323231', '3232323232321', '.22222222221.'], coloured('straw', -1)), line=('woad', 0))
    return stand(c, 2, 1)


def scraps():
    """The basket the quilt came out of, not much lower for it; the spars for three more kites stand in the corner of it."""
    c, yy, xx, cx, y1 = piece(1, 1, 20)
    for i, (a, b) in enumerate(((11, 2), (13, 5), (9, 7))):
        c.line(a, y1 - 8, a + (4, 6, -3)[i], b, C('timber', (4, 3, 5)[i])); c.line(a + 1, y1 - 8, a + 1 + (4, 6, -3)[i], b, C('timber', 1))
    body = (xx >= 2) & (xx <= 15) & (yy >= y1 - 9) & (yy <= y1) & ~((yy > y1 - 2) & ((xx < 3) | (xx > 14)))
    c.fill(body, 'straw', 1); c.fill(body & ((xx // 2 + yy // 2) % 2 == 0), 'straw', 2); c.fill(body & (xx > 12), 'straw', 0); c.fill(body & (yy == y1), 'straw', 0); c.rect(1, y1 - 10, 16, y1 - 9, C('straw', 3)); c.rect(1, y1 - 9, 16, y1 - 9, C('straw', 1))
    lay(c, lambda n: n.map(2, y1 - 15, ['...rrr.......', '..rrrrr.yyy..', '.brrrrwyyyyy.', 'bbbrrwwwyyyyg', 'bbbbwwwwwyygg'], {'r': C('madder', 3), 'b': C('woad', 2), 'w': C('plaster', 4), 'y': C('gilt', 3), 'g': C('leaf', 3)}))
    c.map(3, y1 - 10, ['bb', 'bB', '.B'], {'b': C('woad', 2), 'B': C('woad', 1)}); c.map(11, y1 - 10, ['yy.', 'yYy', '.Y.', '.y.'], {'y': C('gilt', 3), 'Y': C('gilt', 2)})
    return stand(c, 1, 1)


def trunk_kite():
    """A soldier's trunk, Greyhold's blue under the dust, strapped the way he strapped it. It is where one sits to put on a boot; nobody opens it."""
    c, yy, xx, cx, y1 = piece(1, 1, 0)
    c.rect(1, y1 - 11, 16, y1, C('slate', 1)); c.rect(1, y1 - 11, 16, y1 - 6, C('slate', 2)); c.rect(1, y1 - 11, 16, y1 - 11, C('slate', 3)); c.rect(1, y1 - 5, 16, y1 - 5, C('slate', 0)); c.rect(16, y1 - 10, 16, y1, C('slate', 0)); c.rect(1, y1, 16, y1, C('slate', 0))
    for x in (4, 12):
        c.rect(x, y1 - 11, x + 1, y1, C('hide', 3)); c.rect(x + 1, y1 - 10, x + 1, y1, C('hide', 1)); c.dot(x, y1 - 4, C('gilt', 3)); c.dot(x + 1, y1 - 4, C('gilt', 1))
    c.map(7, y1 - 4, ['4.4', '444', '.4.', '444'], {'4': C('slate', 3)})
    c.rect(7, y1 - 6, 10, y1 - 5, C('blackiron', 3)); c.dot(8, y1 - 5, C('blackiron', 0))
    return stand(c, 1, 1)


def boots_kite():
    """One pair for the road, resoled; one pair to grow into. The small ones have been left where somebody will fall over them."""
    c, yy, xx, cx, y1 = piece(1, 1, 0)
    lay(c, lambda n: (n.map(1, y1 - 11, ['..444', '..443', '..443', '..432', '..432', '.4432', '44432', '43321', '11111'], coloured('hide')), n.map(7, y1 - 11, ['444', '443', '443', '432', '432', '443', '4432', '43321', '11111'], coloured('hide'))))
    lay(c, lambda n: (n.map(10, y1 - 4, ['.43..', '.32..', '.3221', '11111'], coloured('madder', -1)), n.map(5, y1 - 1, ['34433', '11111'], coloured('madder', -1))))
    return stand(c, 1, 1)


LOOKS = {
    'kite': (kite_wall, kite_floor, 'timber'),
}
SHELLS = {  # look, the room's cells, its fires (px from the inner wall's left end), the cells feet go to
    'kite': ('kite', 20, 12, [146], [(7, 3), (12, 7), (4, 5)]),
}


def everything():
    rooms.LOOKS.update(LOOKS)
    rooms.SHELLS.update(SHELLS)
    fires = lambda draw, w, d, n, **more: (lambda all_: stand([c for c, _ in all_], w, d, flame=all_[0][1], **more))([draw(i) for i in range(n)])
    lit = [hearth_kite(i) for i in range(6)]
    return {**{name: rooms.shell(name) for name in SHELLS},
            'hearth_kite': stand([c for c, _ in lit], 2, 1, flame=[22, 47], candles=[lit[0][1]], smoke=[22, 5]),
            'table_kite': fires(table_kite, 4, 2, 4),
            'covers_nell': bedclothes(bed_nell, 5, 16, 17, 33, ('plaster', 4)), 'covers_ana': bedclothes(bed_ana, 5, 16, 19, 35, ('plaster', 4)),
            **{f.__name__: f() for f in (window_kite, door_kite, shelf_mug, drawings, bed_nell, bed_ana, rug_kite, shelf_kite, scraps, trunk_kite, boots_kite)}}


if __name__ == '__main__':
    pack('indoors_fields', everything())

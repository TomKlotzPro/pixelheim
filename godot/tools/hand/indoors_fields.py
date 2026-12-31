"""Inside the houses by the fields (assets/data/homes_fields.json): each room's shell and what only that room has.

python -B indoors_fields.py: draws them all again from nothing: indoors_fields.png, _lit.png and .json."""
import rooms
from furniture import *
from kit import grow, move, noise, poly, rng
from rooms import GLASS_IN, grid_of

RAMP_JET = C('jet', 0) // 8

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
            c.map(x + 1, y + 2, (['..k', '.k.'], ['kk.', '.kk'], ['.kk', 'kk.'])[(i + j) % 3], {'k': C('woad', 1) if ramp == 'plaster' else C(ramp, max(0, t - 1))})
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


# ---- Fenn's, where there are two of everything. The left one of each pair is used; the right one has a price on it

TAG = {'r': C('red', 2), '5': C('plaster', 5), '4': C('ivory', 3), 'k': C('madder', 2)}


def tag(c, x, y, way=1):
    """City prices: a card on a red thread."""
    lay(c, lambda n: n.map(x, y, ['r....', '.r...', '.r555', '.5kk5', '.5555', '.5k54'], TAG, way < 0), line=('ivory', 1))


def pairs_wall(c):
    """Panels painted the green of the inside of a pea pod, their mouldings white, one gilt line at the height of a chair. Everything is measured
    from the middle, twice."""
    yy, xx = grid_of(c)
    c.fill(yy >= 0, 'linen', 4)
    c.rect(0, 0, c.w - 1, 4, C('plaster', 4)); c.rect(0, 0, c.w - 1, 0, C('plaster', 5)); c.rect(0, 2, c.w - 1, 2, C('ivory', 2)); c.rect(0, 4, c.w - 1, 4, C('ivory', 1)); c.rect(0, 5, c.w - 1, 5, C('linen', 3))
    for x in range(1, c.w, 4):
        c.rect(x, 3, x + 1, 3, C('ivory', 2))
    wide = c.w // 8
    for i in range(8):
        x0, x1 = i * wide + 3, (i + 1) * wide - 4
        for y0, y1 in ((8, 17), (23, 28)):
            c.rect(x0, y0, x1, y1, C('plaster', 5)); c.rect(x0, y0, x1, y0, C('linen', 3)); c.rect(x0, y0, x0, y1, C('linen', 3)); c.rect(x0 + 1, y0 + 1, x1 - 1, y1 - 1, C('linen', 5)); c.rect(x0 + 1, y0 + 1, x1 - 1, y0 + 1, C('linen', 4))
        for x in (x0 + 2, x1 - 2):
            c.dot(x, 10, C('gilt', 3)); c.dot(x, 15, C('gilt', 2))
    c.rect(0, 19, c.w - 1, 19, C('plaster', 5)); c.rect(0, 20, c.w - 1, 20, C('gilt', 2)); c.rect(0, 21, c.w - 1, 21, C('linen', 3))
    c.rect(0, 30, c.w - 1, 30, C('plaster', 4)); c.rect(0, 31, c.w - 1, 31, C('ivory', 1))


def pairs_floor(c, worn):
    """Pale oak laid in lozenges out from the middle. On the left it has been walked on for a year; on the right one could still shave in it."""
    yy, xx = grid_of(c)
    mid = c.w // 2
    x = xx - mid
    s, t = x + 2 * yy + 64, x - 2 * yy + 6400
    one = ((s // 32) + (t // 32)) % 2 == 0
    c.fill(yy >= 0, 'drift', 4); c.fill(one, 'coral', 3)
    strokes(c, 2, 2, c.w - 3, c.h - 3, 71, 260, (5, 14), .45)
    c.fill((s % 32 < 2) | (t % 32 < 2), 'drift', 3)
    c.shade(((t % 32 == 2) | (s % 32 == 2)) & (yy % 2 == 0), 1)
    e = np.minimum(np.minimum(xx, c.w - 1 - xx), np.minimum(yy, c.h - 1 - yy))
    c.fill(e < 12, 'drift', 4); c.fill(e == 11, 'umber', 1); c.fill((e >= 6) & (e <= 8), 'umber', 2); c.fill(e == 7, 'gilt', 2); c.fill((e < 12) & ((xx - mid) % 48 == 0) & (e > 8), 'umber', 1); c.fill((e < 6) & ((xx - mid) % 48 == 24), 'drift', 3)
    if worn is not None:
        c.shade((xx < mid) & (e > 12) & (worn + (noise(c.h, c.w, 23, 72, 1.6) - .5) * .9 > .8), -1)
        gloss = (xx > mid) & (e > 12) & ~((s % 32 < 2) | (t % 32 < 2))
        c.shade(gloss & (((xx - yy * 1.6) % 118 < 13) | (np.abs((xx - yy * 1.6) % 118 - 19) < 2)), 1)


def window_pairs(new):
    """A tall window in sea-green silk, tied back; the left pair by whoever was passing, the right one with a level."""
    c = Cel(50, 34)
    c.rect(5, 5, 44, 28, C('plaster', 4)); c.rect(5, 5, 5, 28, C('plaster', 5)); c.rect(44, 6, 44, 28, C('ivory', 1)); c.rect(7, 7, 42, 26, C('soot', 0))
    glass(c, 8, 8, 23, 25, 81, (8, 6)); glass(c, 26, 8, 41, 25, 82, (8, 6))
    c.rect(24, 7, 25, 26, C('plaster', 4)); c.rect(25, 7, 25, 26, C('ivory', 2))
    c.rect(4, 27, 45, 29, C('plaster', 4)); c.rect(4, 27, 45, 27, C('plaster', 5)); c.rect(4, 29, 45, 29, C('ivory', 1))
    silk = {**coloured('water'), 'g': C('gilt', 3), 'h': C('gilt', 2)}
    left = ['332332332', '32233232.', '3223323..', '322332...', '32232....', '3223.....', '323......', 'ghg......', '232......', '2322.....', '23322....', '23232....', '233232...', '232232...', '232232...', '232232...', '232232...', '232232...', '232232...', '1.11.1...']
    loose = ['332332332', '3223323..', '322332...', '32233....', '3223.....', '3232.....', '3222.....', '222gh....', '2322.....', '23322....', '233222...', '2323222..', '23232322.', '232232.22', '232232...', '23.232...', '232232...', '232.32...', '222232...', '.1.11.1..']
    c.map(4, 8, left if new else loose, silk); c.map(37, 8, left, silk, True)
    c.rect(2, 3, 47, 7, C('water', 2)); c.rect(2, 3, 47, 3, C('gilt', 3)); c.rect(2, 4, 47, 4, C('gilt', 1)); c.rect(2, 7, 47, 7, C('water', 1))
    for x in range(2, 48, 6):
        c.rect(x, 5, x, 7, C('water', 1)); c.rect(x + 2, 5, x + 3, 6, C('water', 3)); c.dot(x + 3, 8, C('gilt', 2))
    if new:
        tag(c, 41, 14, -1)
    c, said = hang(c, 3)
    return c, dict(said, panes=[10, 8, 34, 18])


def scallop(c, cx, y, r, high, ramp='plaster', t=5):
    """The house's shell, carved: ribs from its foot out to a scalloped edge."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    ang = np.arctan2(y - yy, xx - cx)
    d = np.hypot((xx - cx) / r, (yy - y) / high)
    rib = np.cos((ang - np.pi / 2) * 8)
    m = (d <= .95 + .06 * rib) & (yy <= y)
    c.fill(grow(m) & ~m, 'gilt', 2); c.fill(m, ramp, t - 1); c.fill(m & (rib > .35), ramp, t); c.fill(m & (rib < -.55), 'ivory', 2); c.fill(m & (d < .25), 'ivory', 3)
    c.rect(int(cx - 3), y, int(cx + 3), y + 1, C('gilt', 3)); c.rect(int(cx - 3), y + 1, int(cx + 3), y + 1, C('gilt', 1))


def hearth_pairs(frame):
    """White marble from the city, a shell over it. Two urns, two candlesticks; and in the very middle, where a clock should be, a child's clay bird."""
    c, yy, xx = canvas(58, 66)
    foot, mid = 63, 28.5
    c.rect(9, 1, 48, 35, C('plaster', 4)); c.rect(9, 1, 9, 35, C('plaster', 5)); c.rect(47, 2, 48, 35, C('ivory', 2)); c.rect(7, 0 + 1, 50, 3, C('plaster', 5)); c.rect(7, 4, 50, 4, C('ivory', 1)); c.rect(12, 6, 45, 34, C('linen', 3)); c.rect(13, 7, 45, 34, C('plaster', 5)); c.rect(13, 7, 44, 34, C('linen', 5))
    scallop(c, mid, 20, 14, 12)
    c.rect(4, 39, 53, foot, C('plaster', 4)); c.rect(4, 39, 4, foot, C('plaster', 5)); c.rect(52, 39, 53, foot, C('ivory', 1))
    for x in (6, 46):                                                          # fluted sides
        c.rect(x, 41, x + 5, foot - 4, C('plaster', 5))
        for k in (1, 3):
            c.rect(x + k, 43, x + k, foot - 6, C('ivory', 2))
        c.rect(x - 1, foot - 4, x + 6, foot - 3, C('plaster', 5)); c.rect(x - 1, foot - 3, x + 6, foot - 3, C('ivory', 1))
    for a, b in (((14, 41), (19, 44)), ((40, 40), (44, 46)), ((9, 60), (13, 57))):
        c.line(*a, *b, C('ivory', 2))
    mouth = (xx >= 16) & (xx <= 41) & (yy <= foot - 2) & (yy > 44) & ~((yy == 45) & ((xx < 18) | (xx > 39)))
    c.fill(grow(mouth) & ~mouth & (yy > 43), 'gilt', 2); c.fill(mouth, 'ink', 0)
    q = np.hypot((xx - mid) / 16, (yy - 61) / 16) + (noise(66, 58, 5, 27) - .5) * .2
    for r, t in ((1.0, 0), (.76, 1), (.5, 2)):
        m = mouth & (q < r)
        c.fill(m, 'ember', t); c.glow = np.where(m, C('ember', t), c.glow)
    brick = mouth & (q < .95) & ((yy % 4 == 1) | ((xx + yy // 4 * 4) % 8 == 0))
    c.c = np.where(brick, shift(c.c, -1), c.c)
    coals(c, 19, 38, foot - 5, foot - 3, frame, 41)
    for x, k in ((-4, 1), (4, 4)):
        fire(c, mid + x, foot - 6, frame + k, .72, HEARTH)
    lay(c, lambda n: (rod(n, [(20, foot - 6), (37, foot - 4)], 1.2, OAK, 2), rod(n, [(24, foot - 4), (38, foot - 7)], 1.1, OAK, 1)), line=(OAK, 0))
    for x in (18, 39):
        c.rect(x, foot - 10, x, foot - 3, C('gilt', 2)); c.map(x - 1, foot - 12, ['.4.', '432', '.2.'], coloured('gilt'))
    c.rect(2, 36, 55, 39, C('plaster', 5)); c.rect(2, 38, 55, 38, C('ivory', 3)); c.rect(2, 39, 55, 39, C('ivory', 1)); c.rect(4, 40, 53, 40, C('ivory', 1)); c.line(30, 36, 35, 38, C('ivory', 2)); c.line(12, 37, 15, 38, C('ivory', 2))
    urn = ['.434.', '..3..', '43332', '43332', '43322', '.332.', '..2..', '.332.', '33322']
    for x in (13, 40):
        lay(c, lambda n: n.map(x, 27, urn, coloured('water')), line=('linen', 2)); c.rect(x, 29, x + 4, 29, C('gilt', 3))
    lay(c, lambda n: n.map(24, 28, ['.....tt..', '....tttk.', '.tt.tttto', '.tttttts.', '..ttttss.', '...tsss..', '....ss...', '..uuuuu..'], {'t': C('rust', 3), 's': C('rust', 2), 'k': C('soot', 0), 'o': C('gilt', 2), 'u': C('ivory', 2)}), line=('linen', 2))
    c.dot(26, 30, C('plaster', 4))                                             # its chip
    for x in (7, 50):
        c.rect(x - 2, 35, x + 2, 35, C('gilt', 2)); c.rect(x - 1, 34, x + 1, 34, C('gilt', 3)); c.rect(x, 31, x, 34, C('gilt', 3))
    f = candle(c, 7, 30, 3, frame)
    c.rect(50, 24, 50, 30, C('plaster', 5)); c.dot(50, 23, C('soot', 1))
    tag(c, 50, 32)
    c.rect(1, foot - 2, 56, foot, C('plaster', 3)); c.rect(1, foot - 2, 56, foot - 2, C('plaster', 5)); c.rect(1, foot, 56, foot, C('ivory', 1))
    return c, f


def console(new):
    """A half-moon table on two gilt legs, a glass over it, a vase. In the left one, what was in flower on the way home."""
    c, yy, xx, cx, y1 = piece(2, 1, 32)
    glass_ = np.hypot((xx - 16.5) / 9, (yy - 13.5) / 10.5) <= 1
    c.fill(grow(grow(glass_)), 'gilt', 2); c.fill(grow(grow(glass_)) & ~move(grow(grow(glass_)), 1, 1), 'gilt', 4); c.fill(grow(glass_) & ~glass_, 'gilt', 1)
    c.fill(glass_, 'mist', 3); c.fill(glass_ & (yy > 15), 'mist', 2); c.fill(glass_ & (np.abs((xx - 14) + (yy - 12) * .9) < 2.2), 'mist', 5); c.fill(glass_ & (np.abs((xx - 19) + (yy - 12) * .9) < .8), 'mist', 4)
    c.map(13, 1, ['..434..', '.43332.', '4323232'], coloured('gilt'))
    c.rect(5, 31, 28, 36, C('water', 1)); c.rect(6, 33, 27, 35, C('water', 2)); c.rect(5, 36, 28, 36, C('gilt', 2))
    for x in (6, 26):
        c.map(x, 37, ['43', '43', '32', '32', '32', '21', '32', '43', '32', '21'][:y1 - 37] , coloured('gilt')); c.rect(x - 1, y1 - 1, x + 2, y1, C('gilt', 2)); c.rect(x - 1, y1 - 1, x, y1 - 1, C('gilt', 4))
    c.rect(8, y1 - 4, 25, y1 - 4, C('gilt', 1))
    c.rect(3, 27, 30, 30, C('plaster', 5)); c.rect(3, 29, 30, 30, C('ivory', 2)); c.rect(3, 30, 30, 30, C('ivory', 1)); c.line(8, 27, 13, 28, C('ivory', 2)); c.line(21, 28, 26, 27, C('ivory', 2))
    pot = {**coloured('water'), 'g': C('gilt', 3), 'm': C('leaf', 3), 'M': C('leaf', 2), 'p': C('petal', 3), 'q': C('petal', 2), 'w': C('plaster', 5)}
    if not new:
        lay(c, lambda n: n.map(11, 10, ['...pp......', '..pqqp..w..', '..mqq..www.', 'pp.m.pp.wm.', 'qqpm.qqp.m.', '.qmmm.qmmM.', '...mMmmM...', '....MmM....'], pot), line=('linen', 1))
        c.map(23, 26, ['pq'], pot); c.map(6, 26, ['q'], pot)
    lay(c, lambda n: n.map(13, 17, ['.44332.', '..433..', '.43332.', '4433322', '4333322', 'ggggggg', '4333322', '.33322.', '..322..', '.33322.'], pot), line=('linen', 1))
    if new:
        tag(c, 19, 20)
    return stand(c, 2, 1)


def armchair_pairs(new):
    """Two from one frame and one bolt of velvet. The left has a book over its arm and has taken somebody's shape; nobody has ever sat in the right."""
    c, yy, xx, cx, y1 = piece(1, 1, 19, 7)
    w, V = c.w, 'water'
    at = lambda x: w - 1 - x if new else x                                     # typed as the left one, which looks right
    m = lambda *pts: poly(c.h, w, [(at(x), y) for x, y in pts])
    for x in (8, 26):
        a = min(at(x), at(x + 1))
        c.rect(a, 27, a + 1, y1, C('gilt', 2)); c.rect(a, 27, a, y1 - 1, C('gilt', 4)); c.rect(a - 1, y1 - 1, a + 2, y1, C('gilt', 1)); c.rect(a - 1, y1 - 1, a, y1 - 1, C('gilt', 3))
    back = m((4, 6), (6, 2), (10, 1), (14, 2), (15, 21), (6, 24), (4, 20))
    c.fill(back, 'gilt', 3); c.fill(back & ~move(back, 1, 1), 'gilt', 4); c.fill(back & ~move(back, -1, 0), 'gilt', 1)
    cloth = m((6, 6), (8, 4), (12, 4), (13, 20), (7, 22), (6, 19))
    c.fill(cloth, V, 2); c.fill(cloth & ~move(cloth, 1, 1), V, 3); c.fill(cloth & ~move(cloth, -1, 0), V, 1)
    for x, y in ((8, 8), (11, 8), (9, 12), (11, 16), (8, 16)):
        c.dot(at(x), y, C(V, 0)); c.dot(at(x) - 1, y - 1, C(V, 4))
    seat = m((9, 18), (25, 17), (28, 20), (28, 23), (9, 25), (8, 21))
    c.fill(seat, V, 3); c.fill(seat & (yy > 21), V, 1); c.fill(seat & (yy == 21), V, 2); c.fill(seat & ~move(seat, 0, 1), V, 4)
    if not new:                                                                # hollowed
        c.fill(seat & (np.hypot((xx - 19) / 6.5, (yy - 19.5) / 1.7) <= 1), V, 2); c.fill(seat & (np.hypot((xx - 18) / 4, (yy - 19) / 1) <= 1), V, 1)
    rail_ = m((7, 25), (28, 23), (29, 26), (7, 28))
    c.fill(rail_, 'gilt', 2); c.fill(rail_ & ~move(rail_, 0, 1), 'gilt', 4); c.fill(rail_ & ~move(rail_, 0, -1), 'gilt', 1)
    a = min(at(21), at(22))
    c.rect(a, 14, a + 1, 21, C('gilt', 3)); c.rect(a + 1, 14, a + 1, 21, C('gilt', 1))
    arm = m((8, 13), (22, 12), (24, 13), (23, 15), (8, 16))
    lay(c, lambda n: (n.fill(arm, V, 3), n.fill(arm & ~move(arm, 0, 1), V, 4), n.fill(arm & ~move(arm, 0, -1), V, 1), n.rect(min(at(22), at(24)), 13, max(at(22), at(24)), 14, C('gilt', 3)), n.dot(min(at(22), at(24)), 13, C('gilt', 4))), line=(V, 0))
    if new:
        tag(c, at(20), 14, -1)
    else:                                                                      # a book, face down, as one leaves it to come back
        lay(c, lambda n: n.map(11, 8, ['...43...', '..4432..', '.444322.', '44443222', '5......5'], {**coloured('madder'), '5': C('ivory', 3)}), line=(V, 0))
        c.map(at(9), 3, ['4.4', '.4.'], coloured(V))
    return stand(c, 1, 1)


def table_chess():
    """The only table, as a game needs one between two. White has moved."""
    c, yy, xx, cx, y1 = piece(1, 1, 16, 4)
    mid = c.w // 2
    c.rect(mid - 1, 20, mid, y1 - 3, C('gilt', 2)); c.rect(mid - 1, 20, mid - 1, y1 - 3, C('gilt', 4))
    c.map(mid - 6, y1 - 4, ['....4332....', '..443..322..', '.43......32.', '33........22'], coloured('gilt'))
    top_ = ellipse(c.h, c.w, mid - .5, 14, 11.5, 6.5)
    c.fill(move(top_, 0, 2), 'gilt', 1); c.fill(top_, 'cocoa', 3); c.fill(top_ & ~move(top_, 1, 1), 'cocoa', 4)
    for j in range(5):
        for i in range(8):
            c.rect(mid - 8 + i * 2, 11 + j + (j > 4), mid - 7 + i * 2, 11 + j, C('ivory', 3) if (i + j) % 2 else C('umber', 1))
    for x, y, ramp, t in ((-8, 8, 'plaster', 5), (-9, 10, 'plaster', 5), (-9, 13, 'plaster', 5), (-3, 11, 'plaster', 5), (7, 8, 'soot', 1), (7, 10, 'soot', 1), (7, 13, 'soot', 1)):
        lay(c, lambda n: n.map(mid + x, y, ['4.', '43', '43'], {'4': C(ramp, t), '3': C(ramp, max(0, t - 2))}), line=('cocoa', 0))
    return stand(c, 1, 1)


def torchere(frame, new):
    """A tall gilt stand, three candles. On the right they have never been lit."""
    c, yy, xx, cx, y1 = piece(1, 1, 28, 1)
    x = c.w // 2 - 1
    c.rect(x, 14, x + 1, y1 - 3, C('gilt', 3)); c.rect(x + 1, 14, x + 1, y1 - 3, C('gilt', 1))
    for y in (18, 27, 34):
        c.map(x - 1, y, ['4332', '3221'], coloured('gilt'))
    c.map(x - 4, y1 - 3, ['....42....', '..443221..', '.43....21.', '43......21'], coloured('gilt'))
    c.map(x - 6, 10, ['43..........21', '43....43....21', '.43...43...21.', '..443.43.221..', '....443221....'], coloured('gilt'))
    points = ((x - 5, 9, 3 if not new else 6), (x, 9, 5 if not new else 6), (x + 6, 9, 4 if not new else 6))
    f = None
    for k, (a, b, high) in enumerate(points):
        if new:
            c.rect(a, b - high, a, b, C('plaster', 5)); c.rect(a + 1, b - high, a + 1, b, C('ivory', 2)); c.dot(a, b - high - 1, C('soot', 1))
        else:
            p = candle(c, a, b, high, frame + k); f = p if k == 1 else f
            c.dot(a + 1, b + 1, C('ivory', 3))
    if new:
        tag(c, x + 1, 20)
    return c, f


def box_tree(new):
    """Box, clipped with a ruler. The left one has been thinking for itself since the spring."""
    c, yy, xx, cx, y1 = piece(1, 1, 24, 2)
    mid = c.w / 2 - .5
    c.rect(int(mid), 20, int(mid) + 1, y1 - 9, C('timber', 3)); c.rect(int(mid) + 1, 20, int(mid) + 1, y1 - 9, C('timber', 1))
    tub = (np.abs(xx - mid) <= 6) & (yy >= y1 - 10) & (yy <= y1)
    c.fill(tub, 'plaster', 4); c.fill(tub & (xx < mid - 4), 'plaster', 5); c.fill(tub & (xx > mid + 3), 'ivory', 2); c.fill(tub & (yy >= y1 - 1), 'ivory', 1); c.fill(tub & (yy == y1 - 10), 'gilt', 3); c.fill(tub & (yy == y1 - 3), 'gilt', 2)
    for cy, r in ((25, 8.2), (15, 6.2), (7, 4.2)):
        m = np.hypot(xx - mid, (yy - cy) * 1.25) <= r
        c.fill(grow(m) & (yy > cy), 'leaf', 0)
        light = (mid - xx) * .6 + (cy - yy) * 1.1 + (noise(c.h, c.w, 2, 5 + cy) - .5) * 3.4
        c.fill(m, 'leaf', np.select([light > r * .62, light > -r * .1, light > -r * .7], [4, 3, 2], 1))
    if not new:
        lay(c, lambda n: n.map(int(mid) + 5, 6, ['..4.', '.44.', '43..', '.3..', '3...'], coloured('leaf')), line=('leaf', 0)); lay(c, lambda n: n.map(int(mid) - 9, 17, ['4..', '43.', '.43', '..3'], coloured('leaf')), line=('leaf', 0))
    else:
        tag(c, int(mid) + 3, y1 - 13)
    return stand(c, 1, 1)


def desk_pairs(frame, new):
    """A writing table each: on the left the ink has run dry twice; on the right the paper is still in its ribbon."""
    c, yy, xx, cx, y1 = piece(2, 1, 12)
    for x in (4, 28):
        c.rect(x, 18, x + 1, y1, C('timber', 4)); c.rect(x + 1, 18, x + 1, y1, C('timber', 2)); c.rect(x, y1 - 1, x + 1, y1, C('gilt', 2))
    c.rect(3, 17, 30, 21, C('timber', 3)); c.rect(3, 21, 30, 21, C('timber', 1)); c.rect(5, 18, 15, 20, C('timber', 4)); c.rect(18, 18, 28, 20, C('timber', 4)); c.rect(5, 20, 15, 20, C('timber', 2)); c.rect(18, 20, 28, 20, C('timber', 2)); c.dot(10, 19, C('gilt', 3)); c.dot(23, 19, C('gilt', 3))
    c.rect(2, 9, 31, 15, C('timber', 4)); c.rect(4, 10, 29, 14, C('water', 1)); c.rect(4, 10, 29, 10, C('water', 0)); c.rect(2, 15, 31, 16, C('timber', 5)); c.rect(2, 16, 31, 16, C('timber', 2))
    if new:
        lay(c, lambda n: (n.rect(9, 10, 16, 13, C('plaster', 5)), n.rect(12, 10, 13, 13, C('water', 3))), line=('water', 0))
        c.rect(24, 4, 24, 10, C('plaster', 5)); c.rect(25, 4, 25, 10, C('ivory', 2)); c.dot(24, 3, C('soot', 1))
    else:
        for x, y in ((7, 11), (13, 10)):
            lay(c, lambda n: n.map(x, y, ['55555', '5kkk5', '55555', '5kk54'], TAG | {'k': C('ivory', 1)}), line=('water', 0))
        c.map(18, 13, ['55', '54'], TAG)
    lay(c, lambda n: n.map(20, 8, ['...5' if not new else '....', '..5.' if not new else '....', '.44.', '4333', '3322'], {'5': C('plaster', 5), '4': C('ice', 3), '3': C('ice', 1), '2': C('ice', 0)}), line=('water', 0))
    c.rect(23, 11, 27, 12, C('gilt', 2)); c.rect(23, 11, 25, 11, C('gilt', 4))
    f = None if new else candle(c, 24, 10, 3, frame)
    if new:
        tag(c, 28, 16)
    return c, f


def bed_pair(new):
    """Twin beds, a shell on each head. One is slept in. The other has a price on the pillow."""
    c, y1, x1 = bed_frame(12, 0, 'plaster')
    c.rect(4, 5, x1 - 2, 14, C('linen', 4)); c.rect(4, 5, x1 - 2, 5, C('linen', 3))
    scallop(c, c.w // 2 - .5, 12, 6, 6)
    pillow(c, 4, 14, x1 - 2, 19, 5)
    c.rect(3, 20, x1 - 1, 22, C('plaster', 5)); c.rect(3, 22, x1 - 1, 22, C('ivory', 1)); c.rect(3, 21, x1 - 1, 21, C('water', 3))
    if new:
        c.rect(3, 23, x1 - 1, y1 - 6, C('water', 2)); c.rect(3, 23, 3, y1 - 6, C('water', 3)); c.rect(x1 - 1, 23, x1 - 1, y1 - 6, C('water', 1)); c.rect(3, y1 - 11, x1 - 1, y1 - 11, C('water', 3)); c.rect(3, y1 - 10, x1 - 1, y1 - 6, C('water', 1))
    else:
        blanket(c, 3, 23, x1 - 1, y1 - 6, 'water', 2, 11, 4)
    c.rect(3, 26, x1 - 1, 26, C('gilt', 2))
    footboard(c, y1, x1, 'plaster')
    c.rect(4, y1 - 3, x1 - 2, y1 - 3, C('gilt', 2))
    if new:
        tag(c, 9, 14)
    return stand(c, 1, 2)


def bed_pairs():
    return bed_pair(False)


def rug_pairs():
    """Woven in the city, and folded down its exact middle to be carried here: two shells, one border. The left half has been lived on."""
    w, h = 144, 64
    c = Cel(w + 2, h + 2)
    yy, xx = grid_of(c)
    e = np.minimum(np.minimum(xx - 1, w - xx), np.minimum(yy - 1, h - yy))
    m = e >= 0
    c.fill(m, 'water', 1)
    for a, b, ramp, t in ((0, 0, 'gilt', 1), (1, 7, 'plaster', 3), (8, 8, 'gilt', 2), (9, 9, 'water', 0)):
        c.fill(m & (e >= a) & (e <= b), ramp, t)
    x_ = np.minimum(xx - 1, w - xx)                                            # everything from the edges in, so that the halves match
    for x in range(12, w // 2 + 4, 12):
        for y in (4, h - 5):
            for a in (x, w - x - 1):
                c.map(a - 1, y - 1, ['.3.', '323', '.3.'] if x % 24 else ['.m.', 'm.m', '.m.'], {'3': C('madder', 3), '2': C('gilt', 3), 'm': C('leaf', 2)})
    for y in range(16, h - 12, 11):
        for a in (3, w - 6):
            c.map(a, y, ['.3.', '323', '.3.'], {'3': C('madder', 3), '2': C('gilt', 3)})
    for cx in (38.5, w - 37.5):
        yy_, d = yy - 41, np.hypot((xx - cx) / 19, (yy - 41) / 22)
        ang = np.arctan2(41 - yy, xx - cx)
        rib = np.cos((ang - np.pi / 2) * 8)
        shell_ = (d <= .95 + .06 * rib) & (yy <= 41)
        c.fill(grow(shell_), 'gilt', 2); c.fill(shell_, 'water', 3); c.fill(shell_ & (rib > .3), 'plaster', 3); c.fill(shell_ & (rib < -.6), 'water', 2)
        c.rect(int(cx) - 5, 42, int(cx) + 6, 44, C('gilt', 2)); c.rect(int(cx) - 5, 42, int(cx) + 6, 42, C('gilt', 3))
    c.fill(m & ((yy == 1) | (yy == h)) & (xx % 2 == 0), 'plaster', 2)
    c.shade(m & (e > 0) & (xx < w // 2) & (np.hypot((xx - 52) / 34, (yy - 36) / 17) + (noise(c.h, c.w, 9, 3, 3) - .5) * .8 < .7) & ((yy + xx // 5) % 4 == 0), 1)
    return c, {'foot': [c.w // 2, c.h - 1], 'cells': [9, 4], 'flat': True}


# ---- the crimson house, which is the cat's

DAMASK = ['....33....', '...3333..3', '.33333333.', '...3333..3', '....33....']   # a leaf, till one looks: it swims


def crimson_wall(c):
    """Crimson silk in broad stripes over black lacquer, every line of it gilt. The small figure in the silk is a fish."""
    yy, xx = grid_of(c)
    c.fill(yy >= 0, 'wine', 1); c.fill(xx % 40 >= 20, 'wine', 2)
    for i, x in enumerate(range(5, c.w - 8, 20)):
        for y in (7, 14) if i % 2 else (11,):
            c.map(x, y, DAMASK, {'3': C('wine', 3 if i % 2 else 2)}, i % 4 == 1)
    c.rect(0, 0, c.w - 1, 3, C('jet', 1)); c.rect(0, 0, c.w - 1, 0, C('gilt', 3)); c.rect(0, 3, c.w - 1, 3, C('gilt', 2)); c.rect(0, 4, c.w - 1, 4, C('gilt', 0)); c.rect(0, 5, c.w - 1, 5, C('wine', 0))
    for x in range(2, c.w, 6):
        c.rect(x, 1, x + 2, 1, C('gilt', 1))
    c.rect(0, 20, c.w - 1, 20, C('gilt', 3)); c.rect(0, 21, c.w - 1, 21, C('gilt', 1)); c.rect(0, 22, c.w - 1, 31, C('jet', 1)); c.rect(0, 22, c.w - 1, 22, C('jet', 0))
    for x in range(4, c.w - 10, 40):
        c.rect(x, 24, x + 31, 28, C('gilt', 1)); c.rect(x + 1, 25, x + 30, 27, C('jet', 1)); c.rect(x, 24, x + 11, 24, C('gilt', 3)); c.rect(x + 2, 25, x + 8, 25, C('jet', 3))
    c.rect(0, 30, c.w - 1, 30, C('jet', 3)); c.rect(0, 31, c.w - 1, 31, C('jet', 0))


def crimson_floor(c, worn):
    """Pale marble in great squares, a crimson stone let in at every corner, polished each morning by somebody who then walks round it."""
    yy, xx = grid_of(c)
    w, h = 40, 28
    x, y = xx + 20, yy + 12
    c.fill(yy >= 0, 'stone', 4); c.fill((x // w + y // h) % 2 == 0, 'ash', 4)
    g = rng(88)
    for _ in range(26):                                                        # veins
        a, b = int(g.integers(4, c.w - 30)), int(g.integers(4, c.h - 12))
        n, up = int(g.integers(9, 24)), int(g.choice([-1, 1]))
        c.line(a, b, a + n, max(1, b + up * n // 3), C('stone', 3) if g.random() < .6 else C('ash', 3)); c.line(a + n, max(1, b + up * n // 3), a + n + 5, max(1, b + up * n // 3 + 1), C('ash', 3))
    c.fill((x % w == 0) | (y % h == 0), 'stone', 3)
    c.fill(((x % w == 1) | (y % h == 1)) & (x % w != 0) & (y % h != 0), 'stone', 5)
    dx, dy = np.minimum(x % w, w - x % w), np.minimum(y % h, h - y % h)
    c.fill(dx + 1.35 * dy <= 6.8, 'stone', 3); c.fill(dx + 1.35 * dy <= 5.6, 'wine', 1); c.fill((dx + 1.35 * dy <= 5.6) & (y % h > h / 2), 'wine', 2)
    shine = ((xx + yy * 1.5) % 176 < 15) | (np.abs((xx + yy * 1.5) % 176 - 22) < 2)
    c.shade(shine & (dx + 1.35 * dy > 6.8) & (x % w != 0) & (y % h != 0), 1)


VELVET = {**coloured('red', -1), 'g': C('gilt', 3), 'h': C('gilt', 2), 'i': C('gilt', 1)}


def window_crimson(balcony):
    """Crimson velvet, lined, corded and fringed. In the one that gives on the balcony, iron lace; and a curtain that has met the owner."""
    c = Cel(50, 34)
    low = 29 if balcony else 24
    c.rect(6, 5, 43, low + 1, C('jet', 1)); c.rect(6, 5, 6, low + 1, C('gilt', 2)); c.rect(43, 5, 43, low + 1, C('gilt', 1))
    glass(c, 8, 7, 23, low - 1, 91, (8, 7)); glass(c, 26, 7, 41, low - 1, 92, (8, 7))
    c.rect(24, 6, 25, low, C('jet', 2)); c.rect(24, 6, 24, low, C('gilt', 2))
    if balcony:                                                                # the lace, black on the sky
        for x in range(8, 42, 6):
            c.map(x, 20, ['kkkkkk', 'k.kk.k', '.k..k.', 'k.kk.k', 'k.kk.k', '.k..k.', 'kkkkkk'], {'k': (C('blackiron', 1), C('ink', 0))})
        c.rect(24, 6, 25, low, C('jet', 2)); c.rect(24, 6, 24, low, C('gilt', 2)); c.dot(23, 18, C('gilt', 3)); c.dot(26, 18, C('gilt', 3))
    else:
        c.rect(4, 25, 45, 27, C('jet', 2)); c.rect(4, 25, 45, 25, C('gilt', 3)); c.rect(4, 27, 45, 27, C('jet', 0))
    fall = ['3323323323', '3233233232', '3233232322', '323323232.', '323232322.', '32332322..', '32323222..', '3233232...', '323232....', '32323.....', '3232......', '3232......', 'ghgh......', 'hihi......', '3322......', '32322.....', '32332.....', '323232....', '323232....', '323232....', '323232....', '323232....', 'ghghgh....']
    torn = fall[:16] + ['3233.2....', '323.32....', '32.23.....', '3.2.3.....', '3.2..2....', '2..2......', '....2.....']
    c.map(3, 7, fall, VELVET); c.map(37, 7, torn if balcony else fall, VELVET, True)
    c.rect(2, 2, 47, 6, C('red', 1)); c.rect(2, 2, 47, 2, C('gilt', 4)); c.rect(2, 3, 47, 3, C('gilt', 2)); c.rect(2, 6, 47, 6, C('red', 0))
    for x in range(4, 46, 14):                                                 # the swag
        for i in range(13):
            y = 6 + int(round(4 * np.sin(np.pi * (i + .5) / 13)))
            c.rect(x + i, 5, x + i, y, C('red', 2 if 1 < i < 5 else 1)); c.dot(x + i, y + 1, C('gilt', 3 if i < 7 else 2))
    c, said = hang(c, 3)
    return c, dict(said, panes=[10, 8, 34, low - 7])


CATS = {  # in profile, as one is painted for the family: an ear for the wind, a ruff, a sash, pearls
    'ruff': ['...4..3...', '..444433..', '.44444433.', '.444k4433.', '444444333.', '.44443332.', '..443332..', '.wWwWwWw..', 'WwWwWwWwW.', '.44443333.', '444433333.', '4444333332'],
    'sash': ['..3...3...', '..44.443..', '.44444443.', '44k4444433', '.444444433', '..44444433', '...4444433', '..44444333', '.4r4443333', '.44rr43332', '444o4r3332', '44444rr322'],
    'pearls': ['...3..4...', '..334444..', '.33444444.', '.3344k444.', '.334444444', '..3344444.', '...33444..', '..wWwWw...', '..3w4W4w..', '.3344w444.', '3334444444', '3334444444'],
    'plain': ['.4....4...', '.44..444..', '.44444444.', '444k44444.', '444444443.', '.44444433.', '..444433..', '...4443...', '..44443...', '.4444433..', '.4444433..', '444444333.']}


def sitter(c, x0, y0, x1, y1, name, ramp, by=0, oval=False, flip=False):
    """An ancestor in oils: a gilt frame, dark varnish, and a look."""
    yy, xx = grid_of(c)
    if oval:
        r = np.hypot((xx - (x0 + x1) / 2) / ((x1 - x0 + 1) / 2), (yy - (y0 + y1) / 2) / ((y1 - y0 + 1) / 2))
        out, inner = r <= 1, r <= .74
    else:
        out = (xx >= x0) & (xx <= x1) & (yy >= y0) & (yy <= y1); inner = (xx >= x0 + 3) & (xx <= x1 - 3) & (yy >= y0 + 3) & (yy <= y1 - 3)
    c.fill(out, 'gilt', 2); c.fill(out & ~move(out, 1, 1), 'gilt', 4); c.fill(out & ~move(out, -1, -1), 'gilt', 1)
    c.fill(grow(inner) & ~inner, 'gilt', 1); c.fill(inner, 'cocoa', 0); c.fill(inner & (yy < (y0 + y1) / 2 + 2) & (np.abs(xx - (x0 + x1) / 2) < 5), 'umber', 0)
    rows = CATS[name]
    x, y = (x0 + x1 + 1) // 2 - 5, y1 - 2 - len(rows)
    n = Cel(c.w, c.h)
    n.map(x, y, rows, {**coloured(ramp, by), 'k': C('gilt', 4), 'w': C('ivory', 2), 'W': C('plaster', 4), 'r': C('red', 2), 'o': C('gilt', 3)}, flip)
    c.c = np.where(n.a & inner, n.c, c.c)
    if not oval:
        c.map((x0 + x1) // 2 - 1, y0 - 1, ['.44.', '4332'], coloured('gilt'))


def gallery():
    """Four generations. The founder in the middle, in her sash; her son in a ruff; the aunt who married well; and the present one, unfinished: they left."""
    c = Cel(98, 34)
    sitter(c, 3, 9, 20, 26, 'ruff', 'chestnut')
    sitter(c, 25, 5, 46, 27, 'sash', 'soot', -1)
    sitter(c, 51, 6, 70, 27, 'pearls', 'silver', -1, True)
    sitter(c, 75, 9, 92, 26, 'plain', 'amber', -1, False, True)
    return hang(c, 6)


def mouse_door():
    """In the skirting, a door for somebody four inches high: panelled, painted, a brass knob, a bell-pull, a step to wipe one's feet on. A card."""
    c = Cel(18, 34)
    c.map(3, 20, ['..ghhi..', '.gjjjji.', 'gjrrrrji', 'gjr1r1ji', 'gjr1r1ji', 'gjrrrrji', 'gjr1rgji', 'gjr1r1ji', 'gjr1r1ji', 'gjrrrrji', '55555554', '44444444'],
          {'g': C('gilt', 4), 'h': C('gilt', 3), 'i': C('gilt', 1), 'j': C('jet', 0), 'r': C('red', 1), '1': C('red', 0), '5': C('stone', 5), '4': C('stone', 3)})
    c.map(12, 21, ['.555', '5kk5', '55k5', '5555'], {'5': C('plaster', 5), 'k': C('ivory', 1)}); c.map(13, 26, ['g', 'g', 'h', 'r', 'r'], VELVET | {'r': C('red', 2)})
    return hang(c, 1)


def hearth_crimson(frame):
    """Black marble and gilt, and a glass over it so that whoever is on the cushion may watch the door without turning round."""
    c, yy, xx = canvas(58, 68)
    foot, mid = 65, 28.5
    frame_ = (np.abs(xx - mid) <= 18) & (yy >= 8) & (yy <= 36) | (np.hypot((xx - mid) / 18.4, (yy - 11) / 9.5) <= 1) & (yy <= 11)
    pane = move(frame_, 3, 0) & move(frame_, -3, 0) & move(frame_, 0, 3)
    c.fill(frame_, 'gilt', 2); c.fill(frame_ & ~move(frame_, 1, 1), 'gilt', 4); c.fill(frame_ & ~move(frame_, -1, 0), 'gilt', 1); c.fill(grow(pane) & ~pane & (yy < 36), 'gilt', 1)
    c.fill(pane, 'slate', 2); c.fill(pane & (yy > 20), 'wine', 1); c.fill(pane & (yy > 29), 'wine', 0)
    c.fill(pane & (np.abs((xx - 22) + (yy - 14) * .9) < 3), 'mist', 3); c.fill(pane & (np.abs((xx - 29) + (yy - 14) * .9) < 1.1), 'mist', 2)
    c.map(22, 0 + 1, ['.....44.....', '..4.4334.3..', '.43443323322', '4334433223221', '.33323322221.'], coloured('gilt'))
    c.rect(4, 41, 53, foot, C('jet', 1)); c.rect(4, 41, 4, foot, C('jet', 3)); c.rect(52, 41, 53, foot, C('jet', 0))
    for a, b, n in ((6, 58, 7), (45, 46, 6), (22, 43, 9), (8, 47, 4)):
        c.line(a, b, a + n, b - 2, C('jet', 3)); c.dot(a + n + 1, b - 2, C('ash', 2))
    for x in (7, 45):                                                          # gilt sheaves down its sides
        c.map(x, 44, ['.43..32.', '4332.322', '.33232..', '..332...', '..32....', '..32....', '..22....', '..32....', '..32....', '..21....', '.4322...', '.3221...'], coloured('gilt'), x > 30)
    mouth = (xx >= 16) & (xx <= 41) & (yy <= foot - 2) & (yy > 45) & ~((yy < 49) & (np.abs(xx - mid) > 8 + (yy - 45) * 1.4))
    c.fill(grow(grow(mouth)) & ~mouth & (yy > 43), 'gilt', 2); c.fill(grow(grow(mouth)) & ~grow(mouth) & (yy > 43) & (xx < mid), 'gilt', 4); c.fill(mouth, 'ink', 0)
    q = np.hypot((xx - mid) / 16, (yy - 63) / 17) + (noise(68, 58, 5, 27) - .5) * .2
    for r, t in ((1.0, 0), (.76, 1), (.5, 2)):
        m = mouth & (q < r)
        c.fill(m, 'ember', t); c.glow = np.where(m, C('ember', t), c.glow)
    brick = mouth & (q < .95) & ((yy % 4 == 1) | ((xx + yy // 4 * 4) % 8 == 0))
    c.c = np.where(brick, shift(c.c, -1), c.c)
    coals(c, 19, 38, foot - 5, foot - 3, frame, 43)
    for x, k in ((-4, 1), (5, 4)):
        fire(c, mid + x, foot - 6, frame + k, .8, HEARTH)
    lay(c, lambda n: (rod(n, [(20, foot - 6), (37, foot - 4)], 1.2, OAK, 2), rod(n, [(24, foot - 4), (38, foot - 7)], 1.1, OAK, 1)), line=(OAK, 0))
    for x in (18, 39):                                                         # the firedogs sit very straight
        c.map(x - 1, foot - 13, ['4.3', '443', '432', '.32', '432', '432', '432', '432', '4321', '3221'], coloured('gilt'), x > 30)
    c.rect(2, 37, 55, 41, C('jet', 2)); c.rect(2, 37, 55, 37, C('jet', 4)); c.rect(2, 40, 55, 40, C('gilt', 2)); c.rect(2, 41, 55, 41, C('jet', 0)); c.rect(2, 38, 2, 40, C('jet', 3)); c.line(24, 38, 33, 39, C('ash', 2))
    vase = ['.43.', '..3.', '3221', '3221', '2211', '.21.', '.32.']
    for x in (5, 48):
        lay(c, lambda n: n.map(x, 30, vase, coloured('red')), line=('jet', 0)); c.rect(x, 32, x + 3, 32, C('gilt', 3))
    f, g = candle(c, 13, 36, 6, frame), candle(c, 43, 36, 4, frame + 2)
    lay(c, lambda n: n.map(24, 31, ['..4444..', '.455553.', '4555k552', '4555k552', '455kk552', '.355552.', '33333332'], coloured('gilt') | {'5': C('plaster', 5), 'k': C('jet', 1)}), line=('jet', 0))   # it strikes at mealtimes only
    c.rect(1, foot - 2, 56, foot, C('jet', 2)); c.rect(1, foot - 2, 56, foot - 2, C('jet', 4)); c.rect(1, foot, 56, foot, C('jet', 0))
    return c, f, g


def dais_cushion():
    """The only seat in the house. Goose down, crimson velvet, gold cord, four tassels, a step to be looked at from; and one ginger hair."""
    c, yy, xx, cx, y1 = piece(3, 2, 2)
    mid = c.w / 2 - .5
    for ry, dy, t in ((11, 0, 3), (11, -4, 5)):                                 # the step, round, in white marble
        m = ellipse(c.h, c.w, mid, y1 - 11 + dy, 23.4, ry)
        c.fill(m, 'plaster', t); c.fill(m & (xx > mid + 14), 'ivory', 2 if dy == 0 else 3)
        if dy:
            c.fill(m & ~move(m, 0, -1), 'gilt', 2); c.fill(m & move(m, 0, -1) & ~move(m, 0, 1) & (xx < mid), 'plaster', 5)
    c.fill(ellipse(c.h, c.w, mid, y1 - 15, 19.5, 7.6), 'ivory', 2); c.fill(ellipse(c.h, c.w, mid, y1 - 15, 18.6, 7), 'plaster', 4)
    for x in (12, c.w - 15):                                                   # the stand's feet
        c.map(x, y1 - 16, ['43', '43', '32', '21'], coloured('gilt'))
    c.rect(11, y1 - 18, c.w - 12, y1 - 16, C('gilt', 2)); c.rect(11, y1 - 18, c.w - 12, y1 - 18, C('gilt', 4)); c.rect(11, y1 - 16, c.w - 12, y1 - 16, C('gilt', 1))
    puff = np.abs((xx - mid) / 17.5) ** 3 + np.abs((yy - (y1 - 23)) / 7.4) ** 3 <= 1

    def down(n):
        n.fill(puff, 'red', 1); n.fill(puff & (yy < y1 - 21), 'red', 2); n.fill(puff & ~move(puff, 1, 1) & (yy < y1 - 22), 'red', 3); n.fill(puff & (yy > y1 - 18), 'red', 0)
        n.fill(np.hypot((xx - mid) / 10.5, (yy - (y1 - 24.5)) / 3.3) <= 1, 'red', 1); n.fill(np.hypot((xx - mid + 1) / 7, (yy - (y1 - 25.2)) / 1.8) <= 1, 'wine', 1)
        n.fill(puff & (np.abs(yy - (y1 - 20) - ((xx - mid) / 12) ** 2 * -1.2) < .7), 'gilt', 3)
        n.line(int(mid) + 5, y1 - 25, int(mid) + 8, y1 - 26, C('amber', 3))
    lay(c, down)
    for x, way in ((4, False), (c.w - 8, True)):
        for y in (y1 - 28, y1 - 19):
            lay(c, lambda n: n.map(x, y, ['.44.', '4332', '.33.', '4332', '4.32'], coloured('gilt'), way), line=('wine', 0))
    return stand(c, 3, 2)


def chair_cover(kind):
    """A chair under its cover. One knows it is gilt by its feet, and crimson because one cover has slipped, and nobody has been told."""
    c, yy, xx, cx, y1 = piece(1, 1, 21, 4)
    w = c.w
    if kind == 'back':                                                         # seen from behind, tied in a bow
        body = poly(c.h, w, [(6, 5), (9, 2), (16, 2), (19, 5), (20, 20), (22, y1 - 2), (3, y1 - 2), (5, 20)])
        c.fill(body, 'plaster', 4); c.fill(body & (xx < 7), 'plaster', 5); c.fill(body & (xx > 17), 'plaster', 3); c.fill(body & ~move(body, 0, 1), 'plaster', 5)
        for x, a in ((8, 23), (12, 25), (16, 22), (5, 27), (19, 26)):
            c.line(x, a, x + (x > 12) - (x < 9), y1 - 3, C('ivory', 2)); c.line(x + 1, a + 2, x + 1, y1 - 3, C('plaster', 5))
        c.fill(body & (yy >= y1 - 3), 'ivory', 2)
        c.rect(5, 19, 20, 19, C('ivory', 2))
        lay(c, lambda n: n.map(7, 16, ['.43....43.', '4333..3332', '4322443322', '.32.32.32.', '...43.3...', '..43..32..', '..32...32.', '.32....32.'], coloured('red', -1)), line=('ivory', 1))
        feet = (5, 19)
    else:
        at = lambda x: w - 1 - x if kind == 'left' else x                      # typed looking right
        m = lambda *pts: poly(c.h, w, [(at(x), y) for x, y in pts])
        back = m((4, 5), (6, 2), (10, 1), (12, 4), (13, 22), (13, y1 - 2), (3, y1 - 2), (3, 20))
        skirt = m((9, 19), (21, 18), (23, 21), (24, y1 - 2), (8, y1 - 2), (9, 24))
        seat = m((11, 18), (21, 17), (23, 21), (11, 22))
        c.fill(back, 'plaster', 4); c.fill(back & ~move(back, 1, 1), 'plaster', 5); c.fill(back & ~move(back, -1, 0), 'plaster', 3)
        c.fill(skirt, 'plaster', 3 if kind == 'left' else 4); c.fill(skirt & (yy > 23) & (((xx + 1) // 2) % 3 == 0), 'ivory', 2); c.fill(skirt & (yy > 24) & (((xx + 1) // 2) % 3 == 1), 'plaster', 5)
        c.fill(seat, 'plaster', 5); c.fill(seat & ~move(seat, 0, -1), 'ivory', 2)
        c.fill((back | skirt) & (yy >= y1 - 3), 'ivory', 2)
        if kind == 'slipped':
            bare = m((4, 5), (6, 2), (10, 1), (12, 4), (12, 12), (3, 16))
            c.fill(bare, 'gilt', 3); c.fill(bare & ~move(bare, 1, 1), 'gilt', 4); c.fill(bare & ~move(bare, -1, 0), 'gilt', 1)
            c.fill(m((6, 6), (8, 4), (10, 5), (10, 12), (6, 14)), 'red', 1); c.fill(m((6, 6), (8, 4), (8, 12), (6, 13)), 'red', 2)
            c.line(3, 16, 12, 12, C('plaster', 5)); c.line(3, 17, 12, 13, C('ivory', 2))
        else:
            lay(c, lambda n: n.map(min(at(3), at(8)) - 1, 18, ['43..43.', '4333322', '.32.32.', '.3...3.'], coloured('red', -1)), line=('ivory', 1))
        feet = sorted((at(5), at(22)))
    for x in feet:
        c.rect(x, y1 - 1, x + 1, y1, C('gilt', 2)); c.dot(x, y1 - 1, C('gilt', 4))
    return stand(c, 1, 1)


def table_laid(frame):
    """Laid for one, and low: a cover, a crystal bowl of cream, a napkin folded into something with ears. The fork has its own cushion."""
    c, yy, xx, cx, y1 = piece(2, 1, 14)
    cloth = poly(c.h, c.w, [(3, 14), (30, 14), (31, y1 - 3), (2, y1 - 3)])
    c.fill(cloth, 'plaster', 4); c.fill(cloth & (yy < 21), 'plaster', 5); c.rect(3, 20, 30, 20, C('plaster', 4)); c.rect(3, 21, 30, 21, C('ivory', 2))
    for x in (6, 11, 17, 22, 27):
        c.line(x, 22, x - 1 + (x > 16), y1 - 3, C('ivory', 2)); c.line(x + 1, 23, x + 1 + (x > 16), y1 - 3, C('plaster', 5))
    c.rect(12, 14, 21, y1 - 5, C('red', 1)); c.rect(12, 14, 12, y1 - 5, C('red', 2)); c.rect(21, 14, 21, y1 - 5, C('red', 0)); c.rect(12, 20, 21, 20, C('red', 2)); c.rect(12, 21, 21, 21, C('red', 0)); c.rect(12, y1 - 5, 21, y1 - 5, C('gilt', 3))
    for x in (4, 28):
        c.rect(x, y1 - 2, x + 1, y1, C('jet', 2)); c.dot(x, y1, C('gilt', 3))
    lay(c, lambda n: n.map(9, 7, ['......44......', '......32......', '....444432....', '...44554332...', '..4455433321..', '..4454333321..', '.445433332221.', '44444444444332', '.223333333221.'], coloured('silver') | {'5': C('plaster', 5)}), line=('jet', 1))
    lay(c, lambda n: n.map(24, 11, ['5.55.5', '455554', '.4554.', '..33..', '.4433.'], coloured('ice')), line=('ivory', 1))
    lay(c, lambda n: n.map(3, 10, ['4..4..', '44.54.', '45554.', '455543', '444433'], coloured('plaster', 0)), line=('ivory', 1))
    c.rect(7, 17, 7, 19, C('silver', 3)); c.map(6, 15, ['3.3', '333'], coloured('silver')); c.rect(24, 17, 24, 19, C('silver', 3)); c.rect(25, 16, 25, 19, C('silver', 4))
    c.rect(27, 18, 30, 19, C('gilt', 2)); c.rect(27, 18, 28, 18, C('gilt', 4)); f = candle(c, 28, 17, 4, frame)
    return c, f


def vitrine():
    """The family jewels, under glass, on velvet: three balls of wool, in order of succession, and the feather they are governed with."""
    c, yy, xx, cx, y1 = piece(2, 1, 17)
    for x in (4, 28):
        c.rect(x, 24, x + 1, y1, C('gilt', 3)); c.rect(x + 1, 24, x + 1, y1, C('gilt', 1)); c.rect(x - 1, y1 - 1, x + 2, y1, C('gilt', 2))
    c.rect(4, y1 - 4, 28, y1 - 4, C('gilt', 1))
    c.rect(2, 3, 31, 25, C('gilt', 2)); c.rect(2, 3, 31, 3, C('gilt', 4)); c.rect(2, 3, 2, 25, C('gilt', 3)); c.rect(31, 4, 31, 25, C('gilt', 1)); c.rect(2, 25, 31, 25, C('gilt', 0))
    c.rect(4, 5, 29, 21, C('jet', 1)); c.rect(4, 16, 29, 21, C('wine', 1)); c.rect(4, 16, 29, 16, C('wine', 2)); c.rect(4, 22, 29, 22, C('gilt', 1)); c.rect(12, 23, 21, 24, C('gilt', 4))
    for cx_, cy, r, ramp, t in ((9.5, 14.5, 4.4, 'red', 2), (17.5, 15.6, 3.4, 'woad', 2), (24, 16.6, 2.5, 'gilt', 3)):
        ball_ = np.hypot(xx - cx_, yy - cy) <= r
        c.fill(grow(ball_) & ~ball_, 'jet', 0); c.fill(ball_, ramp, t); c.fill(ball_ & (xx + yy < cx_ + cy - r * .5), ramp, min(4, t + 1)); c.fill(ball_ & (xx + yy > cx_ + cy + r * .8), ramp, t - 1)
        c.fill(ball_ & (np.abs((xx - cx_) - (yy - cy) * .8 - 1) < .6), ramp, t - 1); c.fill(ball_ & (np.abs((xx - cx_) * .8 + (yy - cy) + 1) < .6), ramp, t - 1)
    c.map(14, 5, ['......43', '....4433', '..443332', '.433322.', '5.332...', '........'], coloured('leaf') | {'5': C('gilt', 3)}); c.line(6, 10, 14, 9, C('gilt', 3))
    for a in range(9):
        for x in (6 + a // 2, 20 + a // 2):
            if a < 8 and c.c[14 - a, x + a // 3] // 8 == RAMP_JET:
                c.dot(x + a // 3, 14 - a, C('jet', 3))
    return stand(c, 2, 1)


def screen_crimson():
    """Two leaves of black lacquer: reeds, a heron who has seen something, a carp. Behind it is where the household keeps its valet."""
    c, yy, xx, cx, y1 = piece(1, 1, 26, 2)
    for k, x0 in enumerate((1, 11)):
        for i in range(10):
            by = round((i if k else 9 - i) * .35)
            t = 1 - k
            c.rect(x0 + i, 2 + by, x0 + i, y1 - 4 + by, C('jet', 1 + (t and i == 0))); c.dot(x0 + i, 2 + by, C('gilt', 3 - k)); c.dot(x0 + i, 3 + by, C('gilt', 1)); c.dot(x0 + i, y1 - 4 + by, C('gilt', 1)); c.dot(x0 + i, y1 - 9 + by, C('gilt', 2 - k))
        c.rect(x0, 3 + (3 if not k else 0), x0, y1 - 2 + (3 if not k else 0) - 2, C('gilt', 2 - k))
    c.map(3, 9, ['..44..', '.4433.', '.4..32', '4.....', '44....', '4433..', '44333.', '.4333.', '..333.', '..3.3.', '..3.3.', '..3.3.'], coloured('gilt'))
    for x, h in ((13, 12), (15, 17), (18, 9)):
        c.rect(x, 26 - h, x, 27, C('gilt', 1)); c.rect(x, 24 - h, x, 26 - h, C('gilt', 3))
    c.map(13, 25, ['.443.2', '444332', '.332.1'], coloured('red'))
    return stand(c, 1, 1)


def bed_valet():
    """Iron, narrow, made so tight that one could bounce a coin on it. He has, to check."""
    c, y1, x1 = bed_frame(7, 0, 'blackiron')
    c.rect(4, 3, x1 - 2, 8, C('jet', 0))
    for x in range(5, x1 - 1, 3):
        c.rect(x, 3, x, 8, C('blackiron', 3))
    pillow(c, 4, 9, x1 - 2, 13, 5)
    c.rect(3, 14, x1 - 1, 17, C('plaster', 5)); c.rect(3, 17, x1 - 1, 17, C('ivory', 1))
    c.rect(3, 18, x1 - 1, y1 - 6, C('slate', 1)); c.rect(3, 18, 3, y1 - 6, C('slate', 2)); c.rect(x1 - 1, 18, x1 - 1, y1 - 6, C('slate', 0)); c.rect(7, 18, 8, y1 - 6, C('red', 1)); c.rect(x1 - 6, 18, x1 - 5, y1 - 6, C('red', 1)); c.rect(3, y1 - 9, x1 - 1, y1 - 6, C('slate', 0)); c.rect(3, y1 - 10, x1 - 1, y1 - 10, C('slate', 2))
    footboard(c, y1, x1, 'blackiron')
    return stand(c, 1, 2)


def lamp_lace(frame):
    """Iron lace from the balcony's own smith, as high as a footman, with crimson candles in it."""
    c, yy, xx, cx, y1 = piece(1, 1, 28, 2)
    x = c.w // 2 - 1
    c.rect(x, 12, x + 1, y1 - 3, C('blackiron', 3)); c.rect(x + 1, 12, x + 1, y1 - 3, C('blackiron', 1))
    for y in (17, 27):
        c.map(x - 3, y, ['.32..32.', '3..22..2', '3.2332.2', '.3.22.2.', '..2..2..'], coloured('blackiron')); c.dot(x, y + 2, C('gilt', 3))
    c.map(x - 4, y1 - 3, ['....32....', '..332211..', '.33.32.21.', '33......21'], coloured('blackiron'))
    c.map(x - 7, 9, ['43............32', '33....43.....322', '.33...33....322.', '..333.33..3322..', '....33333322....'], coloured('blackiron'))
    f = None
    for k, (a, b, high) in enumerate(((x - 6, 8, 4), (x, 9, 6), (x + 7, 8, 3))):
        p = candle(c, a, b, high, frame + k)
        c.rect(a, b - high + 1, a, b, C('red', 2)); c.rect(a + 1, b - high + 1, a + 1, b, C('red', 0))
        c.rect(a - 1, b + 1, a + 2, b + 1, C('gilt', 2)); f = p if k == 1 else f
    return c, f


def rug_crimson():
    """Crimson, gold and black, a yard thicker than it need be. The bones in its corners are heraldic."""
    w, h = 160, 80
    c = Cel(w + 2, h + 2)
    yy, xx = grid_of(c)
    e = np.minimum(np.minimum(xx - 1, w - xx), np.minimum(yy - 1, h - yy))
    m = e >= 0
    c.fill(m, 'wine', 1)
    for a, b, ramp, t in ((0, 0, 'gilt', 1), (1, 6, 'jet', 1), (7, 7, 'gilt', 2), (8, 9, 'wine', 2), (10, 10, 'gilt', 1)):
        c.fill(m & (e >= a) & (e <= b), ramp, t)
    for x in range(14, w - 10, 12):
        for y in (4, h - 5):
            c.map(x - 2, y - 1, ['.3.', '3.3', '.3.'] if x % 24 == 2 else ['.2.', '...', '.2.'], coloured('gilt'))
    for y in range(16, h - 12, 12):
        for x in (3, w - 6):
            c.map(x, y, ['.3.', '3.3', '.3.'], coloured('gilt'))
    bone = ['......3.3.3....', '33...33.3.33...', '.33.333333333.3', '..3333333333333', '.33.333333333.3', '33...33.3.33...', '......3.3.3....']
    for x, y, flip in ((18, 16, False), (w - 32, 16, True), (18, h - 22, False), (w - 32, h - 22, True)):
        c.map(x, y, bone, {'3': C('gilt', 2)}, flip)
    r = np.hypot((xx - w / 2 - .5) / 50, (yy - h / 2 - .5) / 26)
    c.fill(m & (r <= 1), 'gilt', 1); c.fill(m & (r <= .975), 'wine', 2); c.fill(m & (r <= .9), 'gilt', 1); c.fill(m & (r <= .885), 'wine', 1)
    return c, {'foot': [c.w // 2, c.h - 1], 'cells': [10, 5], 'flat': True}


def mat_wages():
    """The doormat, and on it this morning's wages, tail to the left, as always."""
    c = Cel(32, 14)
    c.rect(1, 1, 30, 12, C('wine', 0)); c.rect(2, 2, 29, 11, C('red', 1)); c.rect(2, 2, 29, 2, C('red', 2)); c.rect(4, 4, 27, 9, C('gilt', 2)); c.rect(5, 5, 26, 8, C('wine', 1))
    c.map(18, 5, ['...443.', '..44443', '2243333', '2.3.3..'], {'4': C('stone', 3), '3': C('stone', 2), '2': C('petal', 1)})
    return c, {'foot': [16, 13], 'cells': [2, 1], 'flat': True}


LOOKS = {
    'crimson': (crimson_wall, crimson_floor, 'cocoa'),
    'pairs': (pairs_wall, pairs_floor, 'cocoa'),
    'kite': (kite_wall, kite_floor, 'timber'),
}
SHELLS = {  # look, the room's cells, its fires (px from the inner wall's left end), the cells feet go to
    'kite': ('kite', 20, 12, [146], [(7, 3), (12, 7), (4, 5)]),
    'pairs': ('pairs', 23, 12, [152], [(8, 6), (4, 6), (3, 5)], 11),
    'crimson': ('crimson', 24, 13, [232], [(15, 8)]),
}


def everything():
    rooms.LOOKS.update(LOOKS)
    rooms.SHELLS.update(SHELLS)
    fires = lambda draw, w, d, n, **more: (lambda all_: stand([c for c, _ in all_], w, d, flame=all_[0][1], **more))([draw(i) for i in range(n)])
    lit, white, black = ([draw(i) for i in range(6)] for draw in (hearth_kite, hearth_pairs, hearth_crimson))
    return {**{name: rooms.shell(name) for name in SHELLS},
            'hearth_kite': stand([c for c, _ in lit], 2, 1, flame=[22, 47], candles=[lit[0][1]], smoke=[22, 5]),
            'table_kite': fires(table_kite, 4, 2, 4),
            'covers_nell': bedclothes(bed_nell, 5, 16, 17, 33, ('plaster', 4)), 'covers_ana': bedclothes(bed_ana, 5, 16, 19, 35, ('plaster', 4)),
            'hearth_pairs': stand([c for c, _ in white], 3, 1, flame=[28, 55], candles=[white[0][1]], smoke=[28, 5]),
            'torchere': fires(lambda i: torchere(i, False), 1, 1, 4, reach=70), 'torchere_new': stand(torchere(0, True)[0], 1, 1),
            'desk_pairs': fires(lambda i: desk_pairs(i, False), 2, 1, 4), 'desk_new': stand(desk_pairs(0, True)[0], 2, 1),
            **{name + end: draw(new) for name, draw in (('window_pairs', window_pairs), ('console', console), ('armchair_pairs', armchair_pairs), ('box_tree', box_tree)) for end, new in (('', False), ('_new', True))},
            'bed_new': bed_pair(True), 'covers_pairs': bedclothes(bed_pairs, 5, 16, 22, 38, ('plaster', 5)),
            **{f.__name__: f() for f in (table_chess, bed_pairs, rug_pairs)},
            'hearth_crimson': stand([c for c, *_ in black], 3, 1, flame=[28, 57], candles=[black[0][1], black[0][2]], smoke=[28, 5]),
            'window_crimson': window_crimson(False), 'window_balcony': window_crimson(True), 'covers_valet': bedclothes(bed_valet, 5, 16, 17, 33, ('plaster', 5)),
            'table_laid': fires(table_laid, 2, 1, 4), 'lamp_lace': fires(lamp_lace, 1, 1, 4, reach=70),
            **{'cover_' + kind: chair_cover(kind) for kind in ('right', 'left', 'back', 'slipped')},
            **{f.__name__: f() for f in (gallery, mouse_door, dais_cushion, vitrine, screen_crimson, bed_valet, rug_crimson, mat_wages)},
            **{f.__name__: f() for f in (window_kite, door_kite, shelf_mug, drawings, bed_nell, bed_ana, rug_kite, shelf_kite, scraps, trunk_kite, boots_kite)}}


if __name__ == '__main__':
    pack('indoors_fields', everything())

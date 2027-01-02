"""What the castle's hall has of its own since it grew: pillars with the castle's cloth and a candle on them, tall windows, the great
fire, the guard's stand by the door, benches for whoever waits their turn, a game of chess played by post.

Drawn with the rest of the furniture (furniture.py)."""
from things_shapes import *
from masonry import grid_of
from rooms import strokes
from furniture_royal import LETTER, LETTER_KEY, S, IRON, OAK

STEEL = key(tar='.fghij')
DAY = {'sky': ('blue', 4), 'high': ('blue', 3), 'sun': ('gilt', 4), 'glow': ('flame', 3), 'far': ('slate', 2), 'snow': ('mist', 5), 'hill': ('leaf', 3), 'near': ('leaf', 2), 'road': ('gilt', 3), 'base': ('red', 2), 'gem': ('flame', 2)}
NIGHT = {'sky': ('blue', 1), 'high': ('blue', 0), 'sun': ('gilt', 0), 'glow': ('blue', 2), 'far': ('ink', 2), 'snow': ('blue', 2), 'hill': ('jet', 1), 'near': ('jet', 1), 'road': ('blue', 0), 'base': ('ink', 0)}


def pillar_cloth(frame, side, nest=False):
    """A drum of pale stone with the castle's cloth hung down it, and an iron arm that holds a candle over the nave. `side`: 1 its candle on the right."""
    from furniture import candle
    up = 10 if nest else 0
    c, yy, xx = canvas(44, 68 + up)                                            # no taller and no wider: whoever walks behind one is still seen (test_hero_seen)
    y1, cx, top = c.h - 3, 21.5, 14 + up
    shaft = (np.abs(xx - cx) <= 6.6) & (yy >= top) & (yy <= y1 - 6)
    turn = np.clip((xx - cx) / 6.6, -1, 1)
    c.fill(shaft, S, np.select([turn < -.75, turn < -.2, turn < .35, turn < .75], [3, 4, 3, 2], 1))
    for y in range(top + 11, y1 - 8, 12):
        c.fill(shaft & (yy == y), S, np.where(turn < .3, 2, 0))
    for y, half, h, t in ((y1 - 5, 9, 3, 3), (y1 - 2, 11, 3, 2), (top - 4, 8, 4, 3), (top - 9, 11, 5, 3)):   # its foot and its head
        a, b = int(cx - half + .5), int(cx + half)
        c.rect(a, y, b, y + h - 1, C(S, t)); c.rect(a, y, b - 2, y, C(S, 5)); c.rect(b - 2, y + 1, b, y + h - 1, C(S, t - 2)); c.rect(a, y + h - 1, b, y + h - 1, C(S, 1))
    m = (np.abs(xx - cx) <= 5) & (yy >= top + 2) & (yy <= top + 30 - np.abs(np.abs(xx - cx) - 2.5) * 1.2)     # the cloth, two points at its foot
    c.fill(m, 'wine', np.array([2, 3, 2, 1, 2, 2, 3, 2, 2, 1, 1])[np.clip((xx - cx + 5).astype(int), 0, 10)])
    c.fill(m & ((xx == int(cx - 4)) | (xx == int(cx + 5))), 'gilt', 1); c.fill(m & ~move(m, 0, -1), 'gilt', 2); c.fill(m & (yy == top + 3), 'wine', 0)
    c.map(int(cx - 4), top + 10, LETTER, LETTER_KEY)
    c.rect(int(cx - 6), top + 1, int(cx + 7), top + 2, C('gilt', 1)); c.rect(int(cx - 6), top + 1, int(cx + 2), top + 1, C('gilt', 3))
    a = int(cx + 8) if side > 0 else int(cx - 7)                              # the arm, out over the nave, and the cup on its end
    lay(c, lambda n: (n.rect(min(a, a + side * 8), top + 13, max(a, a + side * 8), top + 14, C(IRON, 2)), n.rect(min(a, a + side * 8), top + 13, max(a, a + side * 8), top + 13, C(IRON, 4)),
                      n.line(a, top + 20, a + side * 5, top + 15, C(IRON, 2)), n.rect(a - (side < 0), top + 11, a + (side > 0), top + 21, C(IRON, 3)),
                      n.rect(a + side * 8 - 3, top + 10, a + side * 8 + 3, top + 12, C(IRON, 3)), n.rect(a + side * 8 - 3, top + 10, a + side * 8 + 2, top + 10, C(IRON, 5))))
    flame = candle(c, a + side * 8 - 1, top + 9, 7, frame)
    if nest:                                                                  # the pigeon, asleep, its head under its wing
        lay(c, lambda n: n.map(15, 7, ['...3443.....', '..344443....', '.344544433..', '.3445554433.', '.33444433322', '..333332211.', '...o..o.....'], {**{q: C('ash', t) for q, t in zip('12345', (1, 2, 3, 4, 5))}, 'o': C('rust', 3)}))
    return c, flame


def window_tall(turned=False, clear=False):
    """Two lights under one arch, as high as the wall lets them be: the sun, the mountain and the road that goes there; `clear`, only old
    glass in its leads, and a gold sun no bigger than a coin."""
    c = Cel(36, 34)
    yy, xx = grid_of(c)
    cx = 17.5
    arch = lambda half, high, foot: (np.abs(xx - cx) <= half) & (yy >= 13) & (yy <= foot) | (np.hypot((xx - cx) / half, (yy - 13.5) / high) <= 1) & (yy < 14)
    frame, glass = arch(15.5, 12.6, 30), arch(11.5, 9.2, 26)
    c.fill(frame, S, 3); c.fill(frame & ~move(frame, 1, 0), S, 5); c.fill(frame & ~move(frame, -1, 0), S, 1); c.fill(frame & ~move(frame, 0, 1), S, 5)
    c.fill(grow(glass), 'ink', 1)
    x = 35 - xx if turned else xx
    night = np.full(glass.shape, C('jet', 0))                                 # the same with nothing behind it but the moon
    if clear:
        c.fill(glass, 'mist', np.select([yy < 9, yy < 16, yy < 22], [5, 4, 3], 2))
        c.fill(glass & ((x // 5 + yy // 4) % 4 == 0), 'ice', 3)
        c.fill(glass & (((xx + yy) % 8 == 0) | ((xx - yy) % 8 == 3)), 'soot', 2)
        sun = np.hypot(xx - cx, yy - 10)
        c.fill(glass & (sun < 3.4), 'flame', 3); c.fill(glass & (sun < 2.3), 'gilt', 4)
        lead = ((xx + yy) % 8 == 0) | ((xx - yy) % 8 == 3)
        night[~lead] = np.where(yy < 9, C('blue', 1), C('blue', 0))[~lead]; night[sun < 2.3] = C('gilt', 0)
    else:
        peak = np.abs(x - 21) * 1.15 + 8
        way = 14 + 5 * np.sin((yy - 15) * .42)
        sun = np.hypot(x - 11, yy - 10)
        left = glass.copy()
        for name, where in (('base', yy > 24), ('road', (yy > 15) & (np.abs(x - way) < .8 + (yy - 15) * .2)), ('near', yy > 20 + (x < 12)), ('hill', yy > 17 + (x > 20)), ('snow', (yy >= peak) & (yy < 13)),
                            ('far', yy >= peak), ('sun', sun < 2.6), ('glow', sun < 4.4), ('high', yy < 8), ('sky', yy > 0)):
            ramp, t = DAY[name]
            here = left & where
            c.fill(here, ramp, t); c.fill(here & ((x // 5 + yy // 4) % 3 == 0), ramp, max(0, t - 1))              # no two panes of one glass
            night[here] = C(*NIGHT[name])
            left &= ~where
        bars = glass & ((yy == 17) | (yy == 23) | (yy == 11))
        c.fill(bars, 'soot', 1); night[bars] = C('jet', 0)
    c.glow = np.where(glass, night, c.glow)
    c.rect(17, 5, 18, 27, C(S, 3)); c.rect(17, 5, 17, 27, C(S, 5)); c.rect(18, 6, 18, 27, C(S, 1))            # the stone between the two
    c.rect(1, 28, 34, 29, C(S, 4)); c.rect(1, 28, 34, 28, C(S, 5)); c.rect(1, 30, 34, 30, C(S, 0))
    return c, {'foot': [18, 33], 'cells': [2, 0], 'hung': True, 'panes': [6, 5, 24, 22], **({} if clear else {'stained': True})}


def guard_stand(turned=False):
    """Two halberds, polished on Fridays; the castle's shield between them; and whoever stood here last has left his boots."""
    from furniture import piece, stand, leg
    c, yy, xx, cx, y1 = piece(2, 1, 32)
    for x in (4, 27):
        leg(c, x, 21, y1, 3, OAK, 2)
    for y in (24, y1 - 5):
        c.rect(3, y, 30, y + 2, C(OAK, 2)); c.rect(3, y, 30, y, C(OAK, 4)); c.rect(3, y + 2, 30, y + 2, C(OAK, 0))
    c.rect(1, y1 - 1, 32, y1, C(OAK, 1)); c.rect(1, y1 - 2, 32, y1 - 2, C(OAK, 3))
    for x, side in ((8, 1), (25, -1)):                                        # shaft, socket, blade outwards, a spike at the top
        def one(n):
            n.rect(x, 9, x + 1, y1 - 3, C('hide', 2)); n.rect(x, 9, x, y1 - 3, C('hide', 4))
            n.rect(x, 1, x + 1, 12, C('tar', 4)); n.rect(x, 1, x, 12, C('tar', 5)); n.dot(x + 1, 1, -1)
            for i, wide in enumerate((3, 5, 6, 6, 5, 3)):
                n.rect(min(x - side, x - side * wide), 4 + i, max(x - side, x - side * wide), 4 + i, C('tar', 5 if i < 2 else 4 if i < 4 else 3))
            n.rect(min(x + side * 2, x + side * 4), 6, max(x + side * 2, x + side * 4), 7, C('tar', 3)); n.rect(x, 13, x + 1, 14, C('gilt', 2))
        lay(c, one)
    shield = (np.abs(xx - 16.5) <= 8) & (yy >= 17) & (yy <= 27) | ellipse(c.h, c.w, 16.5, 27, 8, 11) & (yy >= 27)
    lay(c, lambda n: (n.fill(grow(shield), 'gilt', 1), n.fill(grow(shield) & ~move(grow(shield), 1, 1), 'gilt', 3), n.fill(shield, 'wine', 2), n.fill(shield & (xx > 20), 'wine', 1), n.fill(shield & (yy == 17), 'wine', 0),
                      n.map(12, 21, LETTER, LETTER_KEY)))
    if turned:
        pair = ['.344.', '.332.', '.332.', '.3321', '34321', '33221', '11.11'][:6]
        for x, by in ((21, 1), (15, 0)):
            lay(c, lambda n: n.map(x, y1 - 7 - by, pair, {q: C('boot', max(0, int(q) - by)) for q in '01234'}))
    return stand(c, 2, 1)


def bench_waiting(kind=0):
    """Oak, a red cushion the length of it, worn in three places: people wait here for their turn, and bring lunch."""
    from furniture import piece, stand, leg, top, worn
    c, yy, xx, cx, y1 = piece(3, 1, 6)
    for x in (3, 44):
        leg(c, x, 12, y1, 3, OAK, 2)
    leg(c, 23, 13, y1 - 1, 3, OAK, 1)
    c.rect(4, y1 - 4, 45, y1 - 3, C(OAK, 1)); c.rect(4, y1 - 4, 45, y1 - 4, C(OAK, 2))
    top(c, 2, 9, 48, 13, 7 + kind, 3, OAK, 3)
    m = (xx >= 3) & (xx <= 47) & (yy >= 5) & (yy <= 11)
    c.fill(m, 'wine', 2); c.fill(m & (yy <= 6), 'wine', 3); c.fill(m & (yy >= 10), 'wine', 1); c.fill(m & (yy == 11), 'gilt', 1); c.fill(m & (xx == 3), 'wine', 3); c.fill(m & (xx == 47), 'wine', 0)
    for x in (18, 33):                                                        # three cushions, the middle one flattest
        c.rect(x, 5, x, 10, C('wine', 0)); c.rect(x + 1, 6, x + 1, 9, C('wine', 3))
    c.rect(21, 5, 30, 5, C('wine', 2))
    if kind:                                                                  # a parcel tied with string, a hat put down to keep a place
        lay(c, lambda n: (n.rect(6, 2, 14, 8, C('hide', 3)), n.rect(6, 2, 14, 3, C('hide', 4)), n.rect(14, 3, 14, 8, C('hide', 1)), n.rect(8, 2, 8, 8, C('ivory', 3)), n.rect(12, 2, 12, 8, C('ivory', 3))))
    else:
        lay(c, lambda n: n.map(31, 1, ['....3443....', '...344432...', '...333321...', '..rrrrrrrr..', '.4433333221.', '443333322211', '.1111111111.'], {**{q: C('moss', int(q)) for q in '1234'}, 'r': C('gilt', 1)}))
    return stand(c, 3, 1)


def armchair_turned():
    """The one by the fire (furniture_lived.py), for the other side of it."""
    from furniture_lived import armchair
    c, about = armchair()
    n = Cel(c.w, c.h)
    n.c, n.glow = c.c[:, ::-1].copy(), c.glow[:, ::-1].copy()
    return n, {**about, 'foot': [c.w - about['foot'][0], about['foot'][1]]}


def table_chess():
    """A game with somebody at the Frostgate, a move a month, by post. His last letter leans on the board."""
    from furniture import piece, stand, leg, top
    c, yy, xx, cx, y1 = piece(2, 1, 12)
    for x in (5, 26):
        leg(c, x, 18, y1, 3, OAK, 2)
    c.rect(6, y1 - 5, 28, y1 - 4, C(OAK, 1))
    top(c, 2, 6, 31, 18, 19, 3, OAK, 3)
    c.rect(8, 6, 25, 17, C(OAK, 1))
    for j in range(5):                                                        # the board, eight across, as one sees it from here
        for i in range(8):
            c.rect(9 + i * 2, 7 + j * 2, 10 + i * 2, 8 + j * 2, C('ivory', 3) if (i + j) % 2 else C('cocoa', 1))
    for x, y, ramp in ((10, 5, 'ivory'), (14, 6, 'ivory'), (18, 8, 'ivory'), (12, 12, 'wine'), (20, 11, 'wine'), (23, 13, 'wine')):   # who is left
        lay(c, lambda n: (n.rect(x, y, x + 1, y + 2, C(ramp, 3)), n.dot(x + 1, y + 2, C(ramp, 1)), n.dot(x, y - 1, C(ramp, 4))))
    lay(c, lambda n: (n.rect(26, 10, 31, 15, C('ivory', 4)), n.line(26, 10, 28, 12, C('ivory', 2)), n.line(31, 10, 29, 12, C('ivory', 2)), n.rect(28, 13, 29, 14, C('red', 2))))
    return stand(c, 2, 1)


FOOD = {**key(rust='.UVWXY', gilt='56789=', wine='FGHIJ', moss='KLMNO', tar='uvwxyz', ivory='abcde'), **{q: C(*tone) for q, tone in zip('rstu', (('rust', 1), ('timber', 3), ('timber', 4), ('gilt', 3)))}}


def table_feast(kind=0):
    """Three cells of the evening's table: linen, a red runner, and more than anybody can eat. `kind` 0 the roast, 1 the pies."""
    from furniture import piece, stand, leg
    c, yy, xx, cx, y1 = piece(3, 1, 12)
    for x in (4, 43):
        leg(c, x, 20, y1, 3, OAK, 2)
    c.rect(2, 10, 48, 19, C('ivory', 4)); c.rect(2, 10, 2, 19, C('ivory', 4)); c.rect(3, 19, 47, 19, C('ivory', 4))   # the top, then what hangs of it
    c.rect(2, 20, 48, 25, C('ivory', 3)); c.rect(2, 20, 48, 20, C('ivory', 2))
    for x, w in ((7, 1), (15, 2), (24, 1), (32, 2), (41, 1)):
        c.rect(x, 21, x + w, 25, C('ivory', 2))
    for x in range(2, 49):                                                    # its hem, a point a palm
        n = 26 + (abs((x - 2) % 8 - 4) < 2)
        c.rect(x, 26, x, n, C('ivory', 2)); c.dot(x, 25, C('wine', 2))
    c.rect(2, 13, 48, 16, C('wine', 2)); c.rect(2, 13, 48, 13, C('wine', 3)); c.rect(2, 16, 48, 16, C('gilt', 2))
    plate = ['.zyyyyx.', 'zyxxxxyx', '.xwwwwx.']
    if kind == 0:
        lay(c, lambda n: n.map(17, 5, ['......VWW.......', '...VWXXXXWV.ee..', '..VWXYYXXXWVede.', '.UVWXYXXXWWVUc..', '.UVVWWWWWVVUU...', 'zyyyyyyyyyyyyyx.', '.xxxxxxxxxxxxw..'], FOOD))   # the roast on its dish
        lay(c, lambda n: n.map(4, 11, ['..tuut...', '.tuttuts.', 'sttstttsr', '.rrrrrrr.'], FOOD))                                                                                          # a loaf, cut
        lay(c, lambda n: n.map(35, 4, ['.zyx.', '.yxw.', 'zyxxwx', 'yyxwwx', 'yyxxwx', 'yxxwx.', '.wwv..'], FOOD))                                                                          # the pewter jug
        lay(c, lambda n: n.map(41, 11, ['..NO..', '.IJOJ.', 'IJIHJI', 'zyyyyx', '.xxxx.'], FOOD))                                                                                          # apples
        lay(c, lambda n: (n.map(13, 9, ['=98', '876', '.7.', '887'], FOOD), n.map(33, 15, ['=98', '876', '.7.', '887'], FOOD)))
    else:
        lay(c, lambda n: n.map(6, 7, ['....tuut....', '..tutsttut..', '.tusttstsut.', 'sttsttsttstr', '.zyyyyyyyyx.', '..xxxxxxxx..'], FOOD))                                               # one pie whole
        lay(c, lambda n: n.map(21, 9, ['....tuut..', '..tutstt..', '.tustt.HI.', 'sttst.HGHr', 'zyyyyyyyyx', '.xxxxxxxx.'], FOOD))                                                           # one begun
        lay(c, lambda n: n.map(34, 6, ['....==9...', '..==9988..', '=998.8887.', '9888888776', '8877777766', '.zyyyyyx..'], FOOD))                                                         # a cheese that will not see tomorrow
        lay(c, lambda n: (n.map(18, 14, ['=98', '876', '.7.', '887'], FOOD), n.map(44, 12, ['=98', '876', '.7.', '887'], FOOD), n.map(3, 14, ['=98', '876', '.7.', '887'], FOOD)))
    return stand(c, 3, 1)


def gift_boat():
    """Saltmere's: one of their own boats, a hand and a half long, on two cradles. It floats. They tried it in the soup."""
    from furniture import piece, stand, leg, top
    c, yy, xx, cx, y1 = piece(1, 1, 26, 5)
    for x in (7, 18):
        leg(c, x, y1 - 11, y1, 3, OAK, 2)
    c.rect(9, y1 - 4, 18, y1 - 3, C(OAK, 1))
    top(c, 5, y1 - 17, 22, y1 - 12, 23, 3, OAK, 3)
    cradle = ['5..5', '4335', '4224']
    lay(c, lambda n: (n.map(7, y1 - 18, cradle, key(timber='012345')), n.map(17, y1 - 18, cradle, key(timber='012345'))))
    hull = np.zeros((c.h, c.w), bool)
    for i, (a, b) in enumerate(((1, 26), (2, 25), (4, 24), (6, 22), (8, 20))):
        hull[y1 - 23 + i, a:b + 1] = True
    def boat(n):
        n.rect(12, 3, 13, y1 - 23, C('hide', 3)); n.rect(13, 3, 13, y1 - 23, C('hide', 1))
        for i in range(13):                                                   # the big sail to starboard, the small one before the mast
            n.rect(14, 5 + i, 15 + int(i * .62), 5 + i, C('ivory', 4)); n.rect(14 + int(i * .62), 5 + i, 15 + int(i * .62), 5 + i, C('ivory', 2))
            if i > 3:
                n.rect(11 - int((i - 3) * .7), 5 + i, 11, 5 + i, C('ivory', 3)); n.dot(11 - int((i - 3) * .7), 5 + i, C('ivory', 4))
        n.rect(14, 11, 18, 12, C('red', 3)); n.rect(14, 15, 20, 15, C('red', 2))
        n.map(14, 1, ['rrs.', 'rss.'], {'r': C('red', 3), 's': C('red', 2)})
    lay(c, boat)
    lay(c, lambda n: (n.fill(hull, 'blue', 2), n.fill(hull & (yy == y1 - 23), 'timber', 5), n.fill(hull & (yy == y1 - 22), 'blue', 3), n.fill(hull & (yy >= y1 - 20), 'red', 2), n.fill(hull & (xx > 19) & (yy > y1 - 23), 'blue', 1), n.fill(hull & (xx > 17) & (yy >= y1 - 20), 'red', 1)))
    return stand(c, 1, 1)


def gift_ore():
    """Blackiron's: a lump of the deep seam, on a block of the same mountain. It glows. They have stopped asking."""
    from furniture import piece, stand
    c, yy, xx, cx, y1 = piece(1, 1, 20, 1)
    c.rect(3, y1 - 12, 16, y1, C(S, 2)); c.rect(3, y1 - 12, 4, y1, C(S, 3)); c.rect(15, y1 - 12, 16, y1, C(S, 1)); c.rect(3, y1 - 7, 16, y1 - 7, C(S, 1))
    c.rect(2, y1 - 15, 17, y1 - 12, C(S, 4)); c.rect(2, y1 - 15, 17, y1 - 15, C(S, 5)); c.rect(16, y1 - 14, 17, y1 - 12, C(S, 2)); c.rect(2, y1 - 1, 17, y1, C(S, 1)); c.rect(2, y1 - 1, 12, y1 - 1, C(S, 3))
    rock = ['......abb.....', '....abbcba....', '...bbc*bcbb...', '..bcb*+bbcba..', '..bb*++*bbbba.', '.bcb*+-bb*bba.', '.bbcb-bb*+*ba.', 'bbbb*bbb*+-baa', 'bcb*+*bbb-bbaa', 'abb*+-bbbbbbaa', '.aabbbbbaaaaa.']
    lay(c, lambda n: n.map(3, y1 - 25, rock, {**{q: C('soot', t) for q, t in zip('abc', (0, 1, 3))}, **{q: (C('flame', t), C('flame', t)) for q, t in zip('-+*', (1, 3, 4))}}))
    return stand(c, 1, 1, flame=[10, y1 - 19], reach=44)


def gift_ice():
    """The Frostgate's: a lantern cut out of one piece of ice, hung on an iron crook. It doesn't melt. It came all the way in a hat."""
    from furniture import piece, stand
    c, yy, xx, cx, y1 = piece(1, 1, 27, 3)
    c.rect(5, 6, 6, y1 - 2, C(IRON, 3)); c.rect(5, 6, 5, y1 - 2, C(IRON, 5))
    c.map(6, 2, ['..45543....', '.44...32...', '43.....32..', '4.......2..', '........2..'], {q: C(IRON, int(q)) for q in '2345'})
    for x, w in ((1, 4), (7, 4)):
        c.rect(x, y1 - 1, x + w, y1, C(IRON, 2)); c.rect(x, y1 - 1, x + w, y1 - 1, C(IRON, 4))
    c.rect(4, y1 - 3, 7, y1 - 2, C(IRON, 3))
    ice = ['....ii....', '...eedd...', '..eeddcc..', '.eeeddccc.', 'eedddddccb', '.dc----cb.', '.ec-++-cb.', '.ec+**+cb.', '.ec+**+cb.', '.ec+**+cb.', '.ec-++-cb.', '.dc----cb.', 'eedddddccb', '.e.dc.cb..', '.e.d..c...', '...d......']
    lay(c, lambda n: n.map(10, 7, ice, {**{q: (C('ice', t), C('ice', t)) for q, t in zip('bcde', (1, 2, 3, 4))}, 'i': C(IRON, 3), '-': (C('mist', 4),) * 2, '+': (C('mist', 5),) * 2, '*': (C('ivory', 4),) * 2}))
    return stand(c, 1, 1, flame=[15, 16], reach=44)


def gift_shield():
    """Greyhold's: grey, with their tower on it. The dent is Fenwick's. He was asleep on it."""
    from furniture import hang
    c = Cel(18, 32)
    yy, xx = grid_of(c)
    m = (np.abs(xx - 8.5) <= 7) & (yy >= 5) & (yy <= 14) | ellipse(c.h, c.w, 8.5, 14, 7, 11) & (yy >= 14)
    c.fill(m, IRON, 3); c.fill(m & ~move(m, 1, 1), IRON, 5); c.fill(m & ~move(m, -1, -1), IRON, 1)
    field = m & move(m, 2, 0) & move(m, -2, 0) & move(m, 0, 2) & move(m, 0, -2)
    c.fill(field, 'slate', 3); c.fill(field & (xx > 11), 'slate', 2); c.fill(field & (yy == 7), 'slate', 4)
    c.map(5, 9, ['w.ww.w.', 'wwwwwv.', '.wwwv..', '.wkwv..', '.wwwv..', '.wwwv..', 'wwwwvv.'], {'w': C('mist', 5), 'v': C('mist', 3), 'k': C('ink', 1)})
    c.map(11, 15, ['.kj', 'kjl', 'jl.'], {'k': C('slate', 0), 'j': C('slate', 1), 'l': C('slate', 5)})                # the dent
    return hang(c, 1)


def hall():
    from furniture import stand
    from furniture_pets import hearth_great
    out = {'window_tall': window_tall(), 'window_tall_2': window_tall(True), 'window_leaded': window_tall(clear=True), 'guard_stand': guard_stand(), 'guard_stand_2': guard_stand(True),
           'bench_waiting': bench_waiting(), 'bench_waiting_2': bench_waiting(1), 'table_chess': table_chess(),
           'armchair_2': armchair_turned(), 'table_feast': table_feast(), 'table_feast_2': table_feast(1),
           'gift_boat': gift_boat(), 'gift_ore': gift_ore(), 'gift_ice': gift_ice(), 'gift_shield': gift_shield()}
    for name, side, nest in (('pillar_cloth', 1, False), ('pillar_cloth_2', -1, False), ('pillar_cloth_nest', -1, True)):
        lit = [pillar_cloth(i, side, nest) for i in range(4)]
        out[name] = stand([c for c, _ in lit], 1, 1, flame=lit[0][1], reach=58)
    fires = [hearth_great(i, True) for i in range(6)]
    out['hearth_hall'] = stand([c for c, _, _ in fires], 5, 1, flame=[48, 52], candles=[fires[0][1], fires[0][2]], reach=58, smoke=[48, 5])
    return out

"""What tells who lives in a room: the courier's map and boots, a bench somebody works at, a chair by the fire, a larder on its hooks,
what a shop hangs from its beam, an alchemist's table, and the post that carries a wide room's ceiling.
furniture.py packs them with its own (`lived`)."""
from furniture import *

PALE = {q: C('pale', int(q)) for q in '01234'}
WOOL = key(wine='FGHIJ', tar='uvwxyz', moss='KLMNO', slate='abcdef', ivory='pqrst', gilt='6789=', hide='012345')


def post_lamp(frame, left=False):
    """An oak that carries the ceiling of a wide room, on a stone so its foot stays dry; a lantern on it, and three notches: a child grew here.
    Its fellow has its lantern on the other side, and the shoe of the horse that hauled them both."""
    c, yy, xx, cx, y1 = piece(1, 1, 44, 7)
    for k in range(12):                                                       # the braces, bent in the tree
        y = 9 + round((11 - k) * (1 + .5 * (1 - k / 11)))
        for side in (-1, 1):
            for i, by in enumerate((1, 0, 0, -2)):
                c.dot(cx + side * (4 + k) - (side > 0), y - 4 + i, C(T, 3 + by - (side > 0 and by > -2)))
    c.rect(2, 2, c.w - 3, 6, C(T, 3)); c.rect(2, 2, c.w - 3, 2, C(T, 4)); c.rect(2, 5, c.w - 3, 6, C(T, 2)); c.rect(2, 6, c.w - 3, 6, C(T, 1)); strokes(c, 3, 3, c.w - 4, 4, 5, 20, (4, 9), .2)
    for x in (2, 3, c.w - 4, c.w - 3):
        c.rect(x, 6 - (x in (2, c.w - 3)), x, 6, -1)
    for i, t in enumerate((4, 3, 3, 3, 2, 2, 1, 0)):
        c.rect(cx - 4 + i, 7, cx - 4 + i, y1 - 4, C(T, t))
    c.rect(cx - 4, 7, cx + 3, 8, C(T, 1))
    for x, a, b, t in ((-1, 15, 20, 2), (-2, 44, 54, 2), (0, 41, 49, 2), (1, 22, 27, 1), (1, 50, 55, 1)) if left else ((-2, 12, 21, 2), (0, 25, 38, 2), (-3, 34, 43, 2), (1, 14, 19, 1), (-1, 45, 51, 2), (1, 40, 47, 1)):
        c.rect(cx + x, a, cx + x, b, C(T, t))
    c.rect(cx - 4, 36, cx - 4, 45, C(T, 5))                                   # where every shoulder has passed
    if left:
        c.map(cx - 3, 30, ['54..32', '4....2', '4....1', '43..21', '.3221.'], {q: C(IRON, int(q)) for q in '12345'})
    for y in () if left else (39, 43, 46):
        c.rect(cx - 4, y, cx - 2, y, C(T, 1))
    for y in (11, 14):
        c.dot(cx - 1, y, C(T, 0)); c.dot(cx, y, C(T, 4))
    c.rect(cx - 6, y1 - 4, cx + 5, y1, C(S, 2)); c.rect(cx - 6, y1 - 4, cx + 5, y1 - 4, C(S, 4)); c.rect(cx - 6, y1 - 3, cx - 5, y1 - 1, C(S, 3)); c.rect(cx + 4, y1 - 3, cx + 5, y1, C(S, 1)); c.rect(cx - 6, y1, cx + 5, y1, C(S, 0)); c.rect(cx - 4, y1 - 4, cx + 3, y1 - 4, C(S, 1)); c.dot(cx - 6, y1, -1); c.dot(cx + 5, y1, -1)
    if left:
        c.rect(cx - 10, 20, cx - 5, 20, C(IRON, 4)); c.rect(cx - 9, 21, cx - 5, 21, C(IRON, 1)); c.dot(cx - 6, 22, C(IRON, 2)); c.dot(cx - 5, 23, C(IRON, 2))
        lay(c, lambda n: lantern(n, cx - 13, 21, frame))
        return c, [cx - 10, 27]
    c.rect(cx + 4, 20, cx + 9, 20, C(IRON, 4)); c.rect(cx + 4, 21, cx + 8, 21, C(IRON, 1)); c.dot(cx + 5, 22, C(IRON, 2)); c.dot(cx + 4, 23, C(IRON, 2))
    lay(c, lambda n: lantern(n, cx + 6, 21, frame))
    return c, [cx + 9, 27]


def bench_top(w):
    """A bench somebody works at: tools on the board behind it, a strap being mended, a plane and what came off it, the vice worn pale."""
    c, yy, xx, cx, y1 = piece(w, 1, 24)
    x1 = w * 16 - 1
    c.rect(5, 3, x1 - 3, 17, C(OAK, 2)); c.rect(5, 3, x1 - 3, 3, C(OAK, 4)); c.rect(5, 10, x1 - 3, 10, C(OAK, 1)); c.rect(5, 11, x1 - 3, 11, C(OAK, 3)); c.rect(5, 4, 5, 17, C(OAK, 3)); c.rect(x1 - 3, 4, x1 - 3, 17, C(OAK, 1)); strokes(c, 6, 4, x1 - 4, 16, 31 + w, 40, (6, 14), .2)
    lay(c, lambda n: n.map(7, 5, ['dddcc', 'dcccb', '..3..', '..3..', '..2..', '..2..', '..2..', '..1..'], K), line=(OAK, 0))
    lay(c, lambda n: n.map(14, 5, ['.d.', 'd.b', 'dcb', '.b.', 'd.b', 'd.b', 'c.b', 'b.a'], K), line=(OAK, 0))
    if w > 2:                                                                 # a saw, and the chisels in their loop of leather
        lay(c, lambda n: n.map(20, 5, ['.332.........', '3..2iiiihhhhh', '3..2hhhhhhhhg', '.332hggggggf.', '....f.f.f.f..'], STEEL), line=(OAK, 0))
        for i, x in enumerate((36, 39, 42)):
            lay(c, lambda n: n.map(x, 5 + i % 2, ['4', '3', '2', 'h', 'h', 'g', 'h'], STEEL), line=(OAK, 0))
        c.rect(35, 8, 43, 8, C('boot', 2))
    c.rect(5, 25, x1 - 3, y1 - 1, C(OAK, 0))
    for x in (3, x1 - 5):
        leg(c, x, 23, y1, 4, T, 2)
    c.rect(4, y1 - 5, x1 - 2, y1 - 4, C(T, 2)); c.rect(4, y1 - 5, x1 - 2, y1 - 5, C(T, 3)); c.rect(4, y1 - 3, x1 - 2, y1 - 3, C(T, 0))
    lay(c, lambda n: (n.rect(x1 - 17, y1 - 9, x1 - 8, y1 - 6, C('hide', 2)), n.rect(x1 - 17, y1 - 9, x1 - 8, y1 - 9, C('hide', 4)), n.rect(x1 - 13, y1 - 8, x1 - 12, y1 - 6, C('hide', 1))), line=(OAK, 0))   # offcuts, a box of nails
    c.rect(8, y1 - 7, x1 - 20, y1 - 6, C('hide', 3)); c.rect(8, y1 - 7, x1 - 20, y1 - 7, C('hide', 4)); c.rect(10, y1 - 8, x1 - 22, y1 - 8, C('hide', 3))
    top(c, 2, 16, x1, 21, 77 + w, 3, T, 4)
    lay(c, lambda n: n.map(7, 19, ['5444443', '4333332', '4333332', '3222221', '..db...', '..db...', 'dddccbb', '..db...'], K), line=(T, 0))   # the vice
    lay(c, lambda n: n.map(16, 14, ['..22..h..', '.2332hg..', '433333332', '322222221'], STEEL), line=(T, 1))
    for x, y, curl in ((26, 17, ['.34', '3.2', '.3.']), (12, y1 - 1, ['43.', '.23']), (17, y1, ['342']), (23, y1 - 1, ['.4.', '3.2'])):
        c.map(x, y, curl, PALE)
    if w > 2:                                                                 # a harness strap, its buckle, the awl still in it
        lay(c, lambda n: (n.map(31, 16, ['.3333333333.', '332222222233', '32........23', '.2.........8'], {**K, '3': C('boot', 3), '2': C('boot', 2), '8': C('gilt', 3)}), n.map(37, 12, ['3.', '32', '.h', '.g'], STEEL)), line=(T, 1))
    return stand(c, w, 1)


def armchair():
    """The chair by the fire, turned to it: a wing against the draught, horsehair that has given way on one side, a blanket for whoever falls asleep."""
    c, yy, xx, cx, y1 = piece(1, 1, 15, 5)
    for x in (6, 21):
        leg(c, x, y1 - 3, y1, 2, T, 2)
    inside = poly(c.h, c.w, [(9, 6), (12, 3), (16, 4), (16, 18), (10, 18)])     # the far wing, lit by the fire it looks at
    c.fill(inside, 'wine', 2); c.fill(inside & ~move(inside, 1, 1), 'wine', 3); c.fill(inside & (xx > 12), 'wine', 1)
    seat = poly(c.h, c.w, [(3, 17), (5, 15), (13, 15), (14, 19), (3, 19)])
    c.fill(seat, 'wine', 2); c.fill(seat & ~move(seat, 0, 1), 'wine', 3)
    side = poly(c.h, c.w, [(14, 4), (17, 1), (22, 1), (24, 4), (24, 26), (4, 26), (3, 20), (5, 18), (13, 18), (15, 13), (13, 8)])
    c.fill(side, 'wine', 1); c.fill(side & (xx > 22), 'wine', 0); c.fill(side & ~move(side, 1, 0) & ~move(side, 1, 1), 'wine', 2); c.fill(side & ~move(side, 0, 1), 'wine', 3)
    c.rect(4, 20, 21, 20, C('wine', 0)); c.rect(5, 19, 15, 19, C('wine', 2)); c.map(3, 18, ['.33.', '3223', '3112', '.21.'], {q: C('wine', int(q)) for q in '01234'})
    c.rect(16, 5, 21, 5, C('wine', 2)); c.rect(5, 26, 23, 26, C('wine', 0))
    for x in range(6, 23, 4):
        c.dot(x, 25, C('gilt', 2))
    throw = (xx >= 10) & (xx <= 17) & (yy >= 17) & (yy <= 24 - (xx == 17) + (xx == 12))
    lay(c, lambda n: (n.fill(throw, 'ivory', np.where(yy < 19, 3, np.where((xx == 13) | (xx == 16), 1, 2))), n.fill(throw & np.isin(yy, (20, 23)), 'tar', 2), n.fill(throw & (yy == 21), 'rust', 2)), line=('wine', 0))
    return stand(c, 1, 1)


def boots():
    """The courier's, in from the road: resoled twice, one buckle not the other's."""
    c, yy, xx, cx, y1 = piece(1, 1, 0)
    pair = ['...3443.', '...1001.', '...3332.', '...4332.', '...3321.', '...4332.', '..34332.', '.344321.', '3443321.', '4333221.', '2222111.', '1111.11.']
    for x, by, buckle in ((8, 1, 2), (2, 0, 3)):
        lay(c, lambda n: (n.map(x, y1 - 11 - by, pair, {q: C('boot', max(0, int(q) - by)) for q in '01234'}), n.dot(x + 5, y1 - 6 - by, C('gilt', buckle)), n.dot(x + 4, y1 - 6 - by, C('boot', 0))))
    return stand(c, 1, 1)


def wall_map(small=False):
    """The valley as the post walks it: a road inked each time it opened, a pin in every door, and the letters nobody has claimed.
    The `small` one is as far as anybody had walked when the cottage was all there was."""
    w, r = (34, 31) if small else (50, 40)
    c = Cel(w, 34)
    yy, xx = np.mgrid[0:34, 0:w]
    m = (xx >= 3) & (xx <= r) & (yy >= 6) & (yy <= 28) & ~((xx < 6) & (yy > 32 - xx)) & ~((xx > r - 2) & (yy < 8))
    edge = np.minimum(np.minimum(xx - 3, r - xx), np.minimum(yy - 6, 28 - yy))
    c.fill(m, 'ivory', 2); c.fill(m & (edge + noise(34, w, 9, 7) * 5 > 5.2), 'ivory', 3)
    sea = m & (xx + yy * .55 < 14 + 2.2 * np.sin(yy * .55))
    c.fill(sea, 'tar', 4); c.fill(sea & ~move(sea, -1, 0), 'tar', 3); c.map(5, 10, ['x.x', '.x.'], K); c.map(5, 17, ['x.x', '.x.'], K)
    for x, y in ((21, 8), (25, 11)) if small else ((27, 8), (32, 9), (35, 13)):  # hills, as a child draws them and a surveyor too
        c.map(x, y, ['..3..', '.332.', '33221'], {q: C('hide', int(q)) for q in '1234'})
    for x, y in ((19, 24), (23, 24), (8, 21)):
        c.map(x, y, ['.m.', 'mmn', '.n.'], {'m': C('moss', 2), 'n': C('moss', 1)})
    brook = [(22, 11), (20, 14), (16, 17), (11, 18)] if small else [(27, 11), (24, 13), (20, 14), (16, 17), (11, 18)]
    for a, b in zip(brook, brook[1:]):
        c.line(*a, *b, C('tar', 3))
    for a, b in (((13, 23), (18, 20)), ((18, 20), (25, 19))) + (() if small else (((25, 19), (35, 22)), ((25, 19), (30, 15)))):
        c.line(*a, *b, C('wine', 2))
    for x, y in ((13, 23), (25, 19)) + (() if small else ((35, 22), (30, 15))):
        c.rect(x, y - 1, x + 1, y, C('gilt', 3)); c.dot(x + 1, y, C('gilt', 1))
    c.fill(m & ((yy == 28) | (xx == r)), 'ivory', 1); c.fill(m & ((yy == 6) | (xx == 3)), 'ivory', 4); c.shade(m & (xx == (3 + r) // 2), -1)  # where it was folded in a satchel
    for x, y in ((4, 6), (r - 3, 6), (r - 1, 27)):
        c.dot(x, y + 1, C(IRON, 1)); c.dot(x, y, C(IRON, 4))
    for x, y, t in () if small else ((42, 7, 3), (41, 15, 2), (43, 22, 3)):   # letters, their seals still whole
        lay(c, lambda q: (q.rect(x, y, x + 5, y + 4, C('ivory', t)), q.rect(x, y, x + 5, y, C('ivory', t + 1)), q.rect(x, y + 4, x + 5, y + 4, C('ivory', t - 1)), q.map(x + 2, y + 1, ['ww', 'wv'], {'w': C('wine', 2), 'v': C('wine', 1)})))
    return hang(c, 2 if small else 3)


def shelf_plates():
    """Plates stood on their rims, a jug, a pot of thyme; the cups have a hook each."""
    c = Cel(34, 34)
    for x in (5, 26):
        c.map(x, 20, ['432', '.32', '.32', '..2'], {q: C(OAK, int(q)) for q in '1234'})
    for x, r in ((9, 'rust'), (15, 'ash'), (21, 'rust')):
        c.dot(x + 1, 20, C(IRON, 3)); lay(c, lambda n: n.map(x, 21, ['4333.', '3222.', '32223', '322.2', '2221.'], {q: C(r, int(q)) for q in '1234'}))
    c.rect(2, 17, 31, 19, C(OAK, 3)); c.rect(2, 17, 31, 17, C(OAK, 4)); c.rect(2, 19, 31, 19, C(OAK, 0)); worn(c, 2, 31, 17, 12)
    lay(c, lambda n: n.map(3, 9, JUG, K))
    for x in (11, 17):
        lay(c, lambda n: n.map(x, 9, PLATE, K), line=('ash', 0))
    lay(c, lambda n: n.map(25, 9, ['.m.M.', 'mMmmM', '.mMm.', '.rrr.', 'rrqqp', '.qqp.', '.qqp.', '.qpp.'], {'m': C('moss', 2), 'M': C('moss', 3), 'r': C('tan', 3), 'q': C('tan', 2), 'p': C('tan', 1)}))
    return hang(c, 2)


def larder():
    """On the beam's hooks: a ham, last winter's sausages, a plait of onions. The gap is Sunday's."""
    c = Cel(34, 34)
    c.rect(2, 7, 31, 8, C(IRON, 2)); c.rect(2, 7, 31, 7, C(IRON, 4)); c.rect(2, 9, 31, 9, C(IRON, 0))
    for x in (7, 15, 28):
        c.map(x, 8, ['c.', 'cb'], K)
    meat = {**{q: C('rust', int(q)) for q in '12345'}, 'w': C('ivory', 3), 'v': C('ivory', 2), 'o': C('hide', 2)}
    lay(c, lambda n: n.map(3, 10, ['...ov...', '...43...', '..443...', '..4432..', '.44432..', '.45332..', '454332..', '4543322.', '4443322.', '3433221.', '3332221.', '.vwwv...', '..vv....'], meat))
    lay(c, lambda n: n.map(12, 10, ['..o..o..', '.44..43.', '.43..32.', '.32..32.', '.o....o.', '43....43', '43....32', '32....32', '.o....o.', '.44..43.', '..4433..', '..3322..'], {**meat, '4': C('rust', 3), '3': C('rust', 2), '2': C('rust', 1)}))
    onion = {'5': C('pale', 4), '4': C('pale', 3), '3': C('pale', 2), '2': C('pale', 1), '1': C('pale', 0), 's': C('thatch', 3), 't': C('thatch', 2)}
    lay(c, lambda n: n.map(24, 10, ['..st..', '..st..', '.45s..', '4432t.', '3321.45', '.21s443', '.45s332', '4432t21', '3321.45', '.21.443', '..s.332', '...t.2.'], onion))
    return hang(c, 2)


def wares():
    """What Odo hangs where one can reach it: rope by the fathom, a lantern lit to show that it works, a kettle; the hatchet is for whoever asks."""
    c = Cel(34, 34)
    rack(c, 2, 31, 6)
    lay(c, lambda n: n.map(3, 9, ['..4444..', '.443343.', '443..344', '43....33', '43....32', '43....32', '43....32', '343..332', '.334332.', '..2222..', '...3....', '...32...'], {q: C('hide', int(q)) for q in '1234'}))
    lay(c, lambda n: lantern(n, 12, 9))
    lay(c, lambda n: n.map(20, 9, ['..c..', '..c..', '.bbb.', 'b...b', '.343.', '34432', '45432', '33321', '.221.'], {**{q: C('copper', int(q)) for q in '12345'}, 'b': C(IRON, 3), 'c': C(IRON, 2)}))
    lay(c, lambda n: n.map(27, 9, ['.hhc.', 'ihgcg', 'ihgcg', '.hhc.', '..2..', '..3..', '..2..', '..2..', '..2..', '..1..'], STEEL), line=(OAK, 0))
    return hang(c, 2, flame=[15, 15])


def counter_cloth():
    """Cloth by the ell: what the dyer sent up from the coast, a yardstick nobody argues with, shears, and a candle to choose a colour by."""
    c = bar(63, OAK)
    def bolt(n, x, y, ramp, t):
        n.map(x, y, ['.4443.', '433332', '432232', '432332', '332222', '.2221.'], {q: C(ramp, max(0, t - 3 + int(q))) for q in '1234'})
    for x, y, ramp, t in ((4, 11, 'wine', 2), (10, 11, 'tar', 3), (16, 11, 'khaki', 2), (7, 6, 'moss', 2), (13, 6, 'hide', 4)):
        lay(c, lambda n: bolt(n, x, y, ramp, t), line=(OAK, 0))
    for i, (ramp, t) in enumerate((('rust', 2), ('ivory', 2), ('tar', 2), ('wine', 1))):                                                    # folded, and one length pulled out to be seen
        y = 16 - i * 2
        c.rect(25 + i % 2, y, 35, y + 1, C(ramp, t)); c.rect(25 + i % 2, y, 35, y, C(ramp, t + 1)); c.rect(35, y, 35, y + 1, C(ramp, t - 1))
    c.rect(26, 18, 33, 27, C('rust', 2)); c.rect(26, 18, 26, 27, C('rust', 3)); c.rect(30, 19, 30, 27, C('rust', 1)); c.rect(33, 18, 33, 27, C('rust', 1)); c.rect(26, 27, 33, 27, C('rust', 0)); c.rect(26, 25, 33, 25, C('ivory', 2))
    c.map(37, 15, ['cc..ih', 'c.cihg', '.cchg.', 'c.chhg', 'cc..hh'], STEEL)
    c.rect(43, 16, 46, 17, C('gilt', 1)); c.rect(43, 16, 45, 16, C('gilt', 3)); f = candle(c, 44, 15, 4)
    c.rect(4, 18, 23, 18, C('hide', 4))
    for x in range(6, 23, 4):
        c.dot(x, 18, C('hide', 1))
    return stand(c, 3, 1, flame=f)


def herbs_line():
    """Everything Vex cut this month, head down on a string; the dark one is not for touching."""
    c = Cel(50, 34)
    sag = lambda x: 6 + int(round(2.4 * np.sin((x - 3) / 43 * np.pi)))
    for x in range(3, 47):
        c.dot(x, sag(x), C('hide', 3))
    for x in (3, 46):
        c.dot(x, 5, C(IRON, 4)); c.dot(x, 6, C(IRON, 1))
    for x, ramp, t, h, wide in ((7, 'moss', 2, 15, 3), (14, 'khaki', 2, 11, 2), (20, 'gloom', 2, 17, 2), (27, 'moss', 1, 14, 3), (34, 'thatch', 2, 12, 2), (41, 'moss', 2, 18, 3)):
        lay(c, lambda n: sheaf(n, x, sag(x), ramp, t, h, wide), line=(OAK, 1))
    return hang(c, 3)


def sheaf(c, x, y, ramp, t, h, wide):
    """A bunch tied at the stalks: they fan out to their dry tips, no two as long."""
    g = rng(x)
    for lean in sorted(range(-wide, wide + 1), key=lambda k: -abs(k)):
        n = h - abs(lean) - int(g.integers(0, 3))
        k = t - (lean > 0) + (lean == -1)
        c.line(x, y + 4, x + lean, y + n, C(ramp, max(0, k)))
        for j in range(6 + abs(lean) % 2, n, 3):                              # its leaves, folded back along the stalk
            a = x + round(lean * (j - 4) / max(1, n - 4)); c.dot(a - 1, y + j, C(ramp, min(4, k + 1))); c.dot(a + 1, y + j + 1, C(ramp, max(0, k - 1)))
    c.rect(x, y, x, y + 3, C('khaki', 2)); c.rect(x + 1, y + 1, x + 1, y + 3, C('khaki', 1)); c.rect(x - 1, y + 4, x + 1, y + 4, C('hide', 4))


def table_brew(frame):
    """Glass on a trivet over a small flame, what dripped from it, three colours that are still arguing; the page is the one about burns."""
    c, yy, xx, cx, y1 = piece(3, 2, 14)
    c.rect(7, 33, 42, 36, C(OAK, 0)); c.rect(7, y1 - 5, 42, y1 - 4, C(OAK, 1)); c.rect(7, y1 - 5, 42, y1 - 5, C(OAK, 3))
    for x in (4, 41):
        leg(c, x, 32, y1, 4, OAK, 2)
    top(c, 2, 14, 47, 30, 87, 3, OAK, 3, (19, 25))
    c.shade(ellipse(c.h, c.w, 26, 27, 5, 2.4), -1); c.shade(ellipse(c.h, c.w, 25, 27, 2, 1), -1)                                              # a burn from another day
    lay(c, lambda n: n.map(5, 17, ['.ssssssss.', 'srqrsrqqrs', 'ssrrssrrss', 'srqqsrqrqs', 'srrrsrrrrs', 'ssssssssss', '.qqqqqqqq.'], K), line=(OAK, 1))
    c.map(7, 18, ['mM', 'm.', '.m'], {'m': C('moss', 2), 'M': C('gloom', 3)})
    # the trivet, its flame, the round flask over it and the long neck that leads what boils into the bottle
    c.line(18, 24, 20, 18, C(IRON, 3)); c.line(28, 24, 26, 18, C(IRON, 1)); c.rect(18, 18, 28, 18, C(IRON, 4)); fire(c, 23, 24, frame, .34)
    flask = ellipse(c.h, c.w, 23, 12.5, 5, 4.6)
    glass = Cel(c.w, c.h)
    glass.fill(flask, 'tar', 4); glass.fill(flask & (yy > 11), 'moss', 3); glass.fill(flask & (yy > 14), 'moss', 2); glass.fill(flask & (yy == 12), 'moss', 4)
    glass.rect(22, 4, 24, 8, C('tar', 4)); glass.rect(24, 4, 24, 8, C('tar', 3)); glass.line(24, 3, 34, 8, C('tar', 4)); glass.line(24, 4, 34, 9, C('tar', 3)); glass.rect(34, 8, 35, 13, C('tar', 3)); glass.map(20, 10, ['z.', 'zz', 'z.'], K); glass.rect(21, 3, 24, 3, C('hide', 3))
    brew = flask & (yy > 11)
    glass.glow = np.where(brew, C('moss', 3), glass.glow); glass.glow = np.where(brew & (yy == 12), C('moss', 4), glass.glow)
    c.put(glass_line(glass), 0, 0)
    for x, y, ramp, t in ((32, 21, 'amber', 3), (38, 18, 'gloom', 3), (42, 23, 'wine', 3)):                                                    # bottles, each with its light
        lay(c, lambda n: (n.map(x, y - 7, ['.o.', '.y.', 'yyw', 'yLL', 'yLl', 'LLl', '.l.'], {**K, 'o': C('hide', 3), 'L': (C(ramp, t), C(ramp, t)), 'l': (C(ramp, t - 1), C(ramp, t - 1))})), line=(OAK, 1))
    c.map(34, 25, ['j....j', 'hihhhg', 'hhhhgg', '.hggf.', '.gggf.'], {**K, 'j': C('hide', 4)})
    c.rect(11, 27, 16, 28, C('gilt', 1)); c.rect(11, 27, 15, 27, C('gilt', 3)); f = candle(c, 13, 26, 5, frame)
    return c, f


def glass_line(cel):
    ink(cel)
    return cel


def books_pile(frame):
    """Read, read again, never put back; a candle on top, which is how the last ones were lost."""
    c, yy, xx, cx, y1 = piece(1, 1, 12)
    g = [('wine', 2, 3, 14), ('tar', 2, 2, 13), ('khaki', 2, 4, 15), ('rust', 2, 3, 12), ('moss', 2, 5, 13)]
    y = y1
    for ramp, t, a, b in g:
        c.rect(a, y - 2, b, y, C(ramp, t)); c.rect(a, y - 2, b, y - 2, C(ramp, t + 1)); c.rect(a, y, b, y, C(ramp, t - 1)); c.rect(b - 1, y - 1, b, y - 1, C('ivory', 2)); c.rect(a + 2, y - 1, a + 2, y, C('gilt', 1)); y -= 3
    c.rect(6, y, 11, y, C('gilt', 2)); f = candle(c, 8, y - 1, 4, frame)
    return c, f


def tapestry():
    """The mountain on a clear day, wool on linen, three winters' work; somebody has unpicked the dragon."""
    c = Cel(66, 34)
    yy, xx = np.mgrid[0:34, 0:66]
    c.rect(2, 5, 63, 6, C(OAK, 3)); c.rect(2, 5, 63, 5, C(OAK, 4)); c.rect(2, 7, 63, 7, C(OAK, 0)); c.map(2, 4, ['98', '98', '87'], K); c.map(62, 4, ['98', '98', '87'], K)
    m = (xx >= 5) & (xx <= 60) & (yy >= 8) & (yy <= 28)
    c.fill(m, 'tar', 3); c.fill(m & (yy < 13 + np.sin(xx / 5.)), 'tar', 2); c.fill(m & (yy > 17), 'tar', 4)
    ridge = lambda pts: np.interp(np.arange(66) // 2 * 2, *zip(*pts))[None, :]
    far = m & (yy >= ridge([(5, 20), (14, 15), (20, 18), (28, 14), (34, 19), (60, 17)]))
    c.fill(far, 'slate', 3)
    peak = m & (yy >= ridge([(5, 26), (26, 22), (34, 13), (40, 9), (46, 14), (54, 21), (60, 23)]))
    c.fill(peak, 'slate', 2); c.fill(peak & (xx > 41 - (yy - 9) * .2), 'slate', 1); c.fill(peak & (yy < 15) & (xx <= 42) & ((yy + xx // 2) % 4 != 3), 'ivory', 3); c.fill(peak & (yy < 14) & (xx > 42), 'ivory', 1)
    hill = m & (yy >= ridge([(5, 21), (16, 20), (30, 24), (42, 25), (60, 22)]))
    c.fill(hill, 'moss', 2); c.fill(hill & ~move(hill, 0, 1), 'moss', 3); c.fill(hill & (yy > 25), 'moss', 1)
    for x, y in ((12, 27), (15, 26), (18, 25), (21, 25), (24, 26), (27, 26), (30, 25)):
        c.rect(x, y, x + 2, y, C('ivory', 2))
    c.map(52, 10, ['.99.', '9889', '9889', '.99.'], K)
    for x, y in ((10, 22), (52, 24), (47, 25)):                               # a roof, two trees
        c.map(x, y, ['.F.', 'FGF', 'qqq'] if x == 10 else ['.L.', 'LML', '.L.'], WOOL)
    edge = np.minimum(np.minimum(xx - 5, 60 - xx), np.minimum(yy - 8, 28 - yy))
    c.fill(m & (edge < 2), 'wine', 1); c.fill(m & (edge == 1) & ((xx + yy) % 4 < 2), 'gilt', 1); c.fill(m & (edge == 0) & ((xx < 6) | (yy < 9)), 'wine', 2)
    c.shade(m & (np.abs((xx + 3) % 19 - 9) < 1), -1)                          # how it hangs
    for x in range(6, 60, 2):
        c.rect(x, 29, x, 29 + (x % 6 == 0), C('hide', 3 + (x < 30)))
    return hang(c, 4)


def lived():
    posts, fellows = [post_lamp(i) for i in range(4)], [post_lamp(i, True) for i in range(4)]
    tables, piles = [table_brew(i) for i in range(4)], [books_pile(i) for i in range(4)]
    return {'post_lamp': stand([c for c, _ in posts], 1, 1, flame=posts[0][1]), 'post_lamp_2': stand([c for c, _ in fellows], 1, 1, flame=fellows[0][1]),
            'table_brew': stand([c for c, _ in tables], 3, 2, flame=tables[0][1]),
            'books_pile': stand([c for c, _ in piles], 1, 1, flame=piles[0][1]), 'counter_bench': bench_top(3), 'counter_bench_2': bench_top(2),
            'wall_map_small': wall_map(True),
            **{f.__name__: f() for f in (armchair, boots, wall_map, shelf_plates, larder, wares, counter_cloth, herbs_line, tapestry)}}

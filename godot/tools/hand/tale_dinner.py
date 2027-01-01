"""What the evening Snikt comes to dinner needs: his chair, its back an old cart wheel; forty spoons, as he empties them out and as Sela
hangs them; his sack, his hat on a peg, what he may bring, what one may do with a napkin, and the sign of a small camp that is sorry.
`python tale_dinner.py` packs them as their own family, assets/world/tale_dinner.png."""
import sys
from furniture import *

LIN = 'plaster'
PEWTER = key(stone='012345', gilt='.6789')
CLOTH = key(plaster='012345')


def wheel_on(c, cx, cy, r=8):
    """A cart's wheel: six spokes, its iron tyre, its hub."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    for i in range(3):
        a = i * np.pi / 3 + .26
        dx, dy = np.cos(a) * (r - 1), np.sin(a) * (r - 1)
        c.line(round(cx - dx), round(cy - dy), round(cx + dx), round(cy + dy), C(T, 4 if i == 0 else 3))
    far = np.hypot(xx - cx, yy - cy)
    rim = (far <= r + .3) & (far > r - 1.9)
    c.fill(rim, T, 2); c.fill(rim & (xx + yy < cx + cy - 3), T, 4); c.fill(rim & (xx + yy > cx + cy + 6), T, 1)
    c.fill((far <= r + .3) & (far > r - .7), IRON, 2); c.fill((far <= r + .3) & (far > r - .7) & (xx + yy < cx + cy - 5), IRON, 4)
    hub = far <= 2.3
    c.fill(hub, T, 3); c.dot(cx, cy, C(IRON, 1)); c.dot(cx - 1, cy - 1, C(T, 5))


def chair_wheel():
    """His: Hilda's legs, Sela's cushion, and the wheel, for style."""
    c, yy, xx, cx, y1 = piece(1, 1, 16, 2)
    wheel_on(c, cx, 10, 9)
    for x in (cx - 7, cx + 5):
        leg(c, x, 14, y1, 2, T, 3)
    c.rect(cx - 7, 18, cx + 6, 22, C('wine', 2)); c.rect(cx - 7, 18, cx + 5, 18, C('wine', 3)); c.rect(cx - 7, 18, cx - 7, 21, C('wine', 3)); c.rect(cx + 6, 19, cx + 6, 22, C('wine', 1))
    c.rect(cx - 8, 23, cx + 7, 24, C(T, 2)); c.rect(cx - 8, 23, cx + 7, 23, C(T, 4)); c.rect(cx - 8, 24, cx + 7, 24, C(T, 1))
    c.rect(cx - 5, 28, cx + 4, 28, C(T, 1))
    return stand(c, 1, 1)


SPOON = ['454', '453', '.3.', '.4.', '.3.', '.3.', '.2.']
HERS = ['898', '897', '.7.', '.8.', '.7.', '.7.', '.6.']


def spoon_rack():
    """Forty of them on three rails, each on its own nail, and one that is older than the inn. The last rail is a nail short: one is always in the soup."""
    c, yy, xx = canvas(50, 32)
    c.rect(1, 1, 48, 28, C(OAK, 2)); c.rect(1, 1, 48, 1, C(OAK, 4)); c.rect(1, 1, 1, 28, C(OAK, 3)); c.rect(48, 2, 48, 28, C(OAK, 1)); c.rect(1, 28, 48, 28, C(OAK, 0))
    strokes(c, 3, 3, 46, 27, 9, 24, (6, 16), .2)
    for row, n in enumerate((14, 13, 13)):
        y = 2 + row * 9
        c.rect(2, y, 47, y, C(T, 3)); c.rect(2, y + 1, 47, y + 1, C(OAK, 0))
        for i in range(n):
            x = 4 + i * 3 + (row > 0) * (1 + (i > 6))
            hers = row == 0 and i == 6
            c.map(x - 1, y + 1 + (i * 7 + row) % 5 // 4, [r[::1] for r in (HERS if hers else SPOON)][::-1], PEWTER)
    return hang(c, 3)


def spoon_up():
    """The one she picks up: old silver gone yellow, a flower on its handle."""
    c, yy, xx = canvas(9, 15)
    c.map(2, 1, ['.898.', '89987', '89877', '88776', '.876.', '..7..', '..8..', '..7..', '..8..', '.878.', '..7..'], PEWTER)
    c, facts = stand(c, 1, 0)
    return c, facts


def spoons(much):
    """What came out of the sack, so much of it: a heap, bowls and handles every way."""
    c, yy, xx = canvas(56, 22)
    g = rng(40)
    wide = (6, 11, 15, 19)[much]
    many = (6, 14, 26, 40)[much]
    spots = sorted(((g.normal(0, .4), g.random()) for _ in range(many)), key=lambda s: -s[1])
    for i, (at, up) in enumerate(spots):
        at = max(-1, min(1, at))
        x, y = round(26 + at * wide), round(15 - up * (1 - abs(at)) * (2 + much * 2.6))
        way = int(g.integers(4))
        shape = [['.....455', '34333344', '......3.'], ['554.....', '44333343', '.3......'], ['..455', '..443', '.3...', '3....', '4....'], ['.55..', '.443.', '...3.', '....4', '....4']][way]
        lay(c, lambda n: n.map(x - 2, y - 1, shape, PEWTER), line=('stone', 1))
    for x, y in ((20, 12), (29, 9 if much > 2 else 13), (36, 13))[:much]:
        c.dot(x, y, C('stone', 5))
    return stand(c, 1, 0)


def sack(full):
    """Sacking tied with a bootlace; then the same, with nothing left in it."""
    c, yy, xx = canvas(24, 24)
    if full:
        solid(c, ellipse(24, 24, 11.5, 15, 8.5, 7), 'hide', 3); solid(c, ellipse(24, 24, 11.5, 9, 4, 4), 'hide', 3)
        c.map(7, 3, ['33.43.32', '34343322', '.333322.'], key(hide='012345')); c.rect(8, 7, 15, 7, C('wine', 2)); c.dot(16, 8, C('wine', 2)); c.dot(16, 9, C('wine', 1))
        for a, b in (((6, 13), (7, 18)), ((15, 12), (17, 17)), ((11, 15), (11, 19))):
            c.line(*a, *b, C('hide', 2))
        c.map(16, 10, ['45', '43', '3.'], PEWTER)                          # one of them has got out already
    else:
        solid(c, ellipse(24, 24, 11.5, 18, 9, 3.6), 'hide', 2); c.map(4, 15, ['..3344432...', '.334433322..', '33443332221.'], key(hide='012345')); c.rect(6, 19, 15, 19, C('hide', 1))
    return stand(c, 1, 0)


def hat_hung():
    """The digger's: leather, its brass lamp out for the evening."""
    c, yy, xx = canvas(18, 12)
    c.map(1, 1, ['....TtYtuu....', '...TttWtttuU..', '..TttttttttuU.', '...KKKwKKKKK..', '.TTTttttttttuU'], {**key(timber='.Uut.T'), 'T': C(T, 4), 't': C(T, 3), 'u': C(T, 2), 'U': C(T, 1), 'K': C(IRON, 1), 'w': C('flame', 2), 'Y': C('flame', 3), 'W': C('flame', 3)})
    return stand(c, 1, 0)


def napkin_hat():
    """Linen, folded as a paper boat is, its two ends turned up: what a guest wears, as far as he knows."""
    c, yy, xx = canvas(21, 13)
    c.map(1, 1, ['.........55........', '........5544.......', '.......554443......', '5.....55544433....4', '55...5555444333..43', '.55.555554444333433', '.5555555544443334..', '..55555554444333...', '..4444444433333....'], CLOTH)
    return stand(c, 1, 0)


def napkin():
    c, yy, xx = canvas(15, 8)
    c.map(1, 1, ['..5555554..', '.55554444..', '55554444333', '.4443333332', '..33222222.'], CLOTH)
    return stand(c, 1, 0)


def napkin_tucked():
    """Under a chin, and a good deal of tablecloth after it."""
    c, yy, xx = canvas(17, 15)
    c.map(1, 1, ['....5555544....', '...555554443...', '...555544443...', '..5555444433...', '..55554444333..', '..55544443333..', '.555544433332..', '55554444333322.', '555444433333222'], CLOTH)
    return stand(c, 1, 0)


def flowers():
    """A window box, whole: geraniums, earth, the bracket, and some of the wall."""
    c, yy, xx = canvas(38, 26)
    M = key(moss='KLMNO', red='.RST')
    c.rect(4, 14, 33, 21, C('madder', 2)); c.rect(4, 14, 33, 14, C('madder', 4)); c.rect(4, 18, 33, 18, C('madder', 1)); c.rect(4, 15, 4, 21, C('madder', 3)); c.rect(33, 15, 33, 21, C('madder', 1)); c.rect(4, 21, 33, 21, C('madder', 0))
    for x, y, r in ((8, 11, 4.4), (15, 9, 5), (22, 10, 4.6), (29, 11, 4.2)):
        solid(c, ellipse(c.h, c.w, x, y, r, r * .8), 'moss', 2)
    for x, y in ((5, 8), (10, 6), (14, 9), (18, 4), (22, 8), (27, 6), (31, 9)):
        lay(c, lambda n: n.map(x - 1, y - 1, ['.TS', 'TSS', 'SSR'], M), line=('moss', 0))
    c.map(33, 18, ['.33', '332', '221', '.11'], key(stone='0123'))
    return stand(c, 1, 0)


def earth():
    """The inside of a hole."""
    c, yy, xx = canvas(38, 20)
    heap = (yy <= 16) & (yy >= 16 - 11 * np.clip(1 - ((xx - 18) / 16.0) ** 2, 0, 1) + (noise(20, 38, 4, 7) - .5) * 4) & (np.abs(xx - 18) < 16)
    solid(c, heap, 'cocoa', 2)
    for x, y in ((12, 10), (22, 8), (17, 13), (27, 13), (8, 14)):
        c.map(x, y, ['43', '32'], key(stone='01234'))
    c.map(18, 4, ['..r', '.rr', 'r..'], {'r': C('wine', 3)})              # somebody lived in it
    return stand(c, 1, 0)


def wheel():
    """Off his bed. The best part."""
    c, yy, xx = canvas(24, 24)
    wheel_on(c, 11, 11, 10)
    return stand(c, 1, 0)


def biscuit():
    c, yy, xx = canvas(12, 9)
    c.map(1, 1, ['..444..', '.443344', '4343333', '433324.', '.3322..'], {'4': C('thatch', 4), '3': C('thatch', 3), '2': C('thatch', 1)})
    return stand(c, 1, 0)


def bowl():
    c, yy, xx = canvas(14, 9)
    c.map(1, 1, ['..rRrRRr..', '.rRRoRRRr.', '4rRRRRoRr2', '4443333322', '.44333322.', '..333222..'], {**PEWTER, 'r': C('rust', 2), 'R': C('rust', 3), 'o': C('flame', 2)})
    return stand(c, 1, 0)


def sign_spoons():
    """Two boards off a barrel on a crooked post, and what they are sorry about, scratched with a nail: three of them, one crossed by a second try."""
    c, yy, xx, cx, y1 = piece(1, 1, 18, 7)
    c.line(cx - 1, 12, cx - 2, y1, C(T, 3)); c.line(cx, 12, cx - 1, y1, C(T, 2)); c.line(cx + 1, 12, cx, y1, C(T, 1))
    board = poly(c.h, c.w, [(1, 4), (27, 1), (28, 9), (26, 17), (3, 18), (2, 11)])
    c.fill(board, 'oak', 2); c.fill(board & ~move(board, 1, 1), 'oak', 4); c.fill(board & ~move(board, -1, -1), 'oak', 1)
    c.line(2, 11, 27, 9, C('oak', 0)); c.line(2, 12, 27, 10, C('oak', 3))
    for x, y in ((6, 6), (13, 5), (20, 4)):
        c.map(x, y, ['.55.', '5554', '5554', '.54.', '.5..', '.5..', '.5..', '.4..'], CLOTH)
    c.dot(4, 7, C(IRON, 3)); c.dot(25, 14, C(IRON, 3))
    return stand(c, 1, 1)


def slate():
    """What he writes his manners on: a roof's, in a frame he made, a stub of chalk on a string. The page draws his words on it."""
    c, yy, xx = canvas(104, 108)
    c.rect(2, 2, 101, 105, C(T, 2)); c.rect(2, 2, 101, 3, C(T, 4)); c.rect(2, 2, 3, 105, C(T, 3)); c.rect(100, 4, 101, 105, C(T, 1)); c.rect(2, 104, 101, 105, C(T, 1))
    strokes(c, 4, 4, 99, 7, 3, 12, (8, 20), .3); strokes(c, 4, 100, 99, 103, 5, 12, (8, 20), .3)
    c.rect(7, 8, 96, 99, C('soot', 1)); c.rect(7, 8, 96, 8, C('soot', 0)); c.rect(7, 8, 7, 99, C('soot', 0)); c.rect(8, 99, 96, 99, C('soot', 2))
    c.fill((noise(c.h, c.w, 26, 31, 7) > .78) & (yy > 10) & (yy < 98) & (xx > 9) & (xx < 95), 'soot', 2)   # wiped with a sleeve
    for x, y in ((4, 5), (98, 5), (4, 101), (98, 101)):
        c.rect(x, y, x + 1, y + 1, C(IRON, 3))
    c.map(84, 101, ['55554', '44443'], CLOTH)
    return stand(c, 1, 0)


def table_dinner():
    """Three tables pushed end to end, none of one wood nor quite of one height: the inn's, the wash house's, and somebody's door. A runner over the
    joints, a bowl each of no two sets, three candles; and for the eight of them, one spoon."""
    c, yy, xx = canvas(156, 37)
    for x0, x1, up, ramp, t, seed in ((2, 53, 1, T, 3, 3), (54, 101, 0, 'oak', 3, 8), (102, 153, 2, 'cocoa', 3, 12)):
        for x in (x0 + 3, x1 - 6):
            leg(c, x, 20, 34, 4, ramp if ramp != 'cocoa' else OAK, 2)
        c.rect(x0 + 7, 29, x1 - 7, 30, C(ramp, 1)); c.rect(x0 + 7, 29, x1 - 7, 29, C(ramp, 2))
        top(c, x0, 3 + up, x1, 16 + up, seed, 3, ramp, t, (8 + up, 12 + up))
        c.rect(x0 + 2, 20 + up, x1 - 2, 22 + up, C('ink', 1))
    for x in (53, 101):
        c.rect(x, 5, x, 18, C('ink', 1))
    run = (xx >= 8) & (xx <= 147) & (yy >= 9) & (yy <= 13)                  # the runner: her good one, darned
    c.fill(run, LIN, 4); c.fill(run & (yy == 13), LIN, 3); c.fill(run & (yy == 9), LIN, 5); c.fill(run & ((xx == 8) | (xx == 147)), LIN, 2)
    for x in range(12, 146, 9):
        c.dot(x, 11, C('wine', 2)); c.dot(x + 1, 11, C('wine', 3))
    for x in (53, 101):
        c.rect(x, 9, x, 13, C(LIN, 3))
    ramps = ('stone', 'rust', 'timber', 'pale', 'stone', 'madder', 'rust')
    for i, x in enumerate((14, 35, 56, 77, 98, 119, 140)):
        r = ramps[i]; n = len(PAINTBOX[r]) - 1
        lay(c, lambda n_: n_.map(x - 4, 4 + i % 2, ['.44444.', '4111114', '4311134', '3333322', '.32222.'], {q: C(r, min(n, int(q))) for q in '1234'}), line=(OAK, 0))
    lay(c, lambda n: n.map(18, 4, ['45', '43', '3.', '3.', '2.'], PEWTER), line=(OAK, 0))   # it is at Hilda's place tonight
    flames = []
    for x, tall in ((45, 6), (109, 5)):
        c.rect(x - 2, 11, x + 2, 12, C('gilt', 1)); c.rect(x - 2, 11, x + 1, 11, C('gilt', 3))
        flames.append(candle(c, x, 10, tall, x % 4))
    lay(c, lambda n: n.map(63, 8, ['.44333.', '4433332', '3332221'], {q: C('thatch', int(q)) for q in '1234'}), line=(OAK, 0))
    lay(c, lambda n: n.map(127, 9, ['.4.4.', '43332', '.221.'], {q: C('thatch', int(q)) for q in '1234'}), line=(OAK, 0))
    return stand(c, 9, 1, far=8, flame=flames[0], flame2=flames[1])


def pieces():
    out = {'table_dinner': table_dinner(), 'chair_wheel': chair_wheel(), 'spoon_rack': spoon_rack(), 'spoon_up': spoon_up(), 'sack_full': sack(True), 'sack_empty': sack(False), 'hat_hung': hat_hung(),
           'napkin': napkin(), 'napkin_hat': napkin_hat(), 'napkin_tucked': napkin_tucked(), 'bring_flowers': flowers(), 'bring_hole': earth(), 'bring_wheel': wheel(),
           'biscuit': biscuit(), 'bowl': bowl(), 'sign_spoons': sign_spoons(), 'slate': slate()}
    out.update({'spoons_%d' % i: spoons(i) for i in range(4)})
    return out


if __name__ == '__main__':
    pack('tale_dinner', pieces(), sys.argv[1] if len(sys.argv) > 1 else WORLD)

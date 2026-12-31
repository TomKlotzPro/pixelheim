"""What the kings took from the four other places (FourGifts), small and large (icons.py packs them): a cup, a pick, a banner, a bell."""
from things_shapes import *
from icons_shields import by_hand

YY, XX = np.mgrid[0:28, 0:28]


def round_metal(c, rows, y0, ramp, tones=(2, 4, 3, 2, 1)):
    """Turned metal: each row from its left to its right end, the light on its left shoulder."""
    for j, (l, r) in enumerate(rows):
        for x in range(l, r + 1):
            at = (x - l + .5) / (r - l + 1)
            c.dot(x, y0 + j, C(ramp, tones[0] if at < .1 else tones[1] if at < .34 else tones[2] if at < .58 else tones[3] if at < .84 else tones[4]))


SMALL = {
    'heir_cup': by_hand('''
..23333322....
.2kkkkkkkk1...
.3443322211ab.
.344332221.1ab
.344332221..ab
.34k332221..ab
.34k332221.abb
.234332211ab..
..2333221.a...
...23221......
.....21.......
.....31.......
...234221.....
..23332211....''', silver='01234', tar='.k', gilt='..ba'),
    'heir_pick': by_hand('''
...3443.......
..344332221...
.......322211.
.........3221.
........44r221
.......443.221
......443...21
.....rrr....21
....rrr.....11
...443.......1
..443.........
.443..........
.32...........''', gilt='01234', wine='..r'),
    'heir_banner': by_hand('''
.3333333333332
.3222222222221
.322w.ww.w2221
.322wwwvvv2221
.3222wwvv22221
.3222wkkv22221
.3222wkkv22221
.3222wwvv22..1
.322wwwvvv22.1
.3222222222221
.1111111111110
.3222222222221
.2222.222222.1
.1.11..11.1..1''', woad='01234', stone='...vw', tar='.k'),
    'heir_bell': by_hand('''
....hiiih.....
....h...h.....
....hh.hh.....
.....3421.....
...23443221...
..2344332211..
.234k3k3k2211.
.2344kkk32211.
.23433k332211.
.2344kkk32211.
.234k3k3k2111.
..2333332211..
...22kkk111...
.....1111.....''', silver='01234', tar='.k', hide='..hi'),
}


def heir_cup(c):
    """Black with age wherever a thumb couldn't reach. The handle is a fish, and the dent is a dragon's."""
    round_metal(c, [(4, 19)] * 2 + [(3, 20)] * 3 + [(4, 19)] * 3 + [(5, 18)] * 2 + [(6, 17), (7, 16), (9, 14)], 5, 'silver')
    c.fill(ellipse(28, 28, 11.5, 4.5, 8.4, 2.6), 'silver', np.where(XX + YY < 15, 4, 2))
    c.fill(ellipse(28, 28, 11.5, 4.5, 6.6, 1.6), 'tar', np.where(XX < 10, 1, 2))
    round_metal(c, [(10, 13)] * 4, 18, 'silver', (2, 4, 3, 1, 1))
    round_metal(c, [(9, 14), (7, 16), (5, 18), (4, 19)], 21, 'silver')
    c.rect(4, 25, 19, 25, C('silver', 0))
    for y in (8, 14):                                                        # two bands, the black still in them
        c.fill((YY == y) & c.a & (XX > 3) & (XX < 20), 'tar', 2)
    c.fill(ellipse(28, 28, 13.5, 11, 2.6, 2.2), 'silver', np.where(XX + YY < 24, 1, 3))   # the dent
    fish = ['..34....', '.3443...', '34k443..', '3444432.', '.344432.', '...3432.', '...2332.', '...232..', '..2321..', '.2321...', '22.11...', '2...1...']
    c.map(19, 7, fish, {**{q: C('gilt', int(q) - 1) for q in '1234'}, 'k': C('ink', 0)})


def heir_pick(c):
    """All gold, says the outside of it: at the point, where it struck something once, it is grey."""
    for i in range(20):                                                      # the haft, bound in red at the grip
        x, y = 3 + i, 24 - i
        red = 3 <= i <= 8 and i % 3 != 2
        for k, t in ((0, 4), (1, 3), (2, 1)):
            c.dot(x + k, y, C('wine', t - 1) if red else C('gilt', t))
    head = ellipse(28, 28, 8.5, 18.5, 18.4, 18.4) & ~ellipse(28, 28, 7.2, 19.8, 15.6, 15.6) & (XX - YY > -9 + 9) & (YY < 21) & (XX > 7)
    c.fill(head, 'gilt', 3)
    c.fill(head & ~move(head, 1, 1), 'gilt', 4); c.fill(head & ~move(head, -1, -1), 'gilt', 1)
    c.fill(head & (YY > 17), 'tar', np.where(XX > 24, 3, 4))                  # the gold worn through
    boss = (np.abs(XX - 20.5) <= 3) & (np.abs(YY - 6.5) <= 3)
    c.fill(boss, 'gilt', 2); c.fill(boss & ~move(boss, 1, 1), 'gilt', 4); c.fill(boss & ~move(boss, -1, -1), 'gilt', 1)
    c.map(19, 5, ['k..k', '.kk.', '.kk.', 'k..k'], {'k': C('rust', 1)})


def heir_banner(c):
    """Folded small. The moth is still in it."""
    c.rect(2, 2, 25, 18, C('woad', 2)); c.rect(2, 2, 25, 3, C('woad', 3)); c.rect(2, 2, 3, 18, C('woad', 3)); c.rect(24, 4, 25, 18, C('woad', 1))
    c.rect(2, 18, 25, 19, C('woad', 0)); c.rect(2, 20, 25, 24, C('woad', 2)); c.rect(2, 20, 25, 20, C('woad', 3)); c.rect(24, 21, 25, 24, C('woad', 1))
    c.map(8, 5, ['44..44..33', '44..44..33', '4444433332', '.44443332.', '..444333..', '..444333..', '..44kk33..', '..44kk33..', '..44kk33..', '.44444333.', '4444433332'], {**{q: C('stone', int(q)) for q in '234'}, 'k': C('woad', 0)})
    for x in range(2, 26):                                                   # a fringe, most of it
        if x % 5 != 3:
            c.dot(x, 25, C('gilt', 3 if x < 14 else 2))
    for x, y in ((21, 14), (22, 14), (21, 15), (22, 15), (22, 13), (6, 22), (7, 22), (7, 23), (19, 23), (20, 23)):   # what the moth had
        c.dot(x, y, C('woad', 0))


def heir_bell(c):
    """One snowflake cut right through the silver; the strap has rotted where a mammoth pulled."""
    strap = ellipse(28, 28, 13.5, 6, 6.2, 5) & ~ellipse(28, 28, 13.5, 6.4, 3.6, 2.8)
    c.fill(strap, 'hide', 2); c.fill(strap & ~move(strap, 1, 1), 'hide', 3); c.fill(strap & ~move(strap, -1, -1), 'hide', 1)
    ball = ellipse(28, 28, 13.5, 16.5, 10, 9.4)
    d = (XX - 13.5) + (YY - 16.5)
    c.fill(ball, 'silver', np.select([d < -9, d < -2, d < 6], [4, 3, 2], 1))
    c.fill(ball & ~move(ball, -1, -1), 'silver', 1)
    c.fill(ball & (YY == 22), 'silver', 0)
    c.map(8, 10, ['.....k.....', '...k.k.k...', '....kkk....', '.k...k...k.', '..kk.k.kk..', '....kkk....', '..kk.k.kk..', '.k...k...k.', '....kkk....', '...k.k.k...', '.....k.....'], {'k': C('tar', 1)})
    c.fill(ball & (YY > 23) & (np.abs(XX - 13.5) < 3), 'tar', 1)


LARGE = {'heir_cup': heir_cup, 'heir_pick': heir_pick, 'heir_banner': heir_banner, 'heir_bell': heir_bell}

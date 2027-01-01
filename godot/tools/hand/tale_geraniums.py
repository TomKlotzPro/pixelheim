"""Four hundred and one geraniums, less the twelve who leave home: `python tale_geraniums.py` draws them and packs them as
`tale_geraniums`. Each in its own pot and its own flower, and five ways of being: standing, leaning one way and the other as
somebody runs with them, let down, and in flower at last. The glass bell each has in winter, and the handcart they travel on."""
import sys

from things_village import *

CLAY = {'russet': '1234', 'tan': '1234'}
# Who they are: the pot's ramp, its shape, the flower's ramp and darkest tone, how high they hold themselves, and what is their own.
WHO = {
    'ernest': ('russet', 'plain', 'red', 1, 1, ''),
    'mathilde': ('tan', 'small', 'petal', 1, 0, ''),
    'colonel': ('russet', 'plain', 'madder', 2, 3, 'stake'),
    'rosalind': ('woad', 'plain', 'plaster', 2, 1, 'shawl'),
    'hyacinthe': ('gilt', 'tall', 'wine', 2, 2, ''),
    'beatrix': ('boulder', 'small', 'lilac', 2, 2, ''),
    'bertha': ('russet', 'broad', 'red', 1, 0, 'chip'),
    'leopold': ('pine', 'broad', 'ember', 1, 2, ''),
    'sidonie': ('petal', 'tall', 'red', 2, 2, ''),
    'prosper': ('gilt', 'small', 'amber', 2, 1, ''),
    'greta': ('boulder', 'tall', 'plaster', 2, 3, 'stake'),
    'felix': ('woad', 'small', 'petal', 2, 0, ''),
}
POTS = {
    'plain': ['4333322', '2222211', '.33322.', '.33322.', '.33221.', '..221..'],
    'small': ['433322', '222211', '.3322.', '.3321.', '..22..'],
    'tall': ['4333322', '2222211', '.33322.', '.33322.', '.33322.', '.33221.', '.33221.', '.33221.'],
    'broad': ['433333322', '222222211', '.3333322.', '.3333221.', '..33221..'],
}
LEAVES = ['...bb.bb...', '.bbcabbaab.', 'bccabbcabba', 'bcabbccabaa', '.abacbabba.', '..aabaaab..']
LOW = ['..bbabbba..', '.bcaabbaab.', 'bbab...abba', 'bca.....baa', 'ba.......ab', 'a.........a']
HEADS = (['.cd.', 'bccb', '.ab.'], ['.cc.', 'cdcb', 'bcba', '.ba.'], ['cd', 'bb'])
FULL = ['..cdc..', '.cddcb.', 'cdcbccb', 'bccdcba', '.bcbba.', '..aba..']
W, H, FOOT = 23, 32, 28
STATES = ('stands', 'left', 'right', 'droops', 'flowers')


def geranium(who, state):
    pot, shape, flower, dark, up, own = WHO[who]
    rows = POTS[shape]
    c = Cel(W, H)
    x, y = W // 2, FOOT - len(rows) + 1
    sway = {'left': -1, 'right': 1}.get(state, 0)
    green = {'a': C('pine', 1), 'b': C('pine', 2), 'c': C('grass', 2)}
    if state == 'droops':
        green = {'a': C('pine', 0), 'b': C('pine', 1), 'c': C('pine', 2)}
    bloom = {q: C(flower, dark + i) for i, q in enumerate('abcd')}

    def plant(n):
        if state == 'droops':
            n.map(x - 5, y - 3, LOW, green)
            for hx, hy, k in ((-7, 2, 2), (4, 3, 2), (-2, -4, 2)):
                n.map(x + hx, y + hy, HEADS[k], {q: C(flower, max(0, dark + i - 1)) for i, q in enumerate('abcd')})
            return
        lift = up + (state == 'flowers')
        for j in range(lift):  # the stalks of those who hold themselves high
            n.rect(x - 2, y - 1 - j, x - 2, y - 1 - j, green['b']); n.rect(x + 1, y - 1 - j, x + 1, y - 1 - j, green['a'])
        top = y - 6 - lift
        for j, row in enumerate(LEAVES):
            n.map(x - 5 + (sway if j < 4 else 0), top + j, [row], green)
        if own == 'stake':
            n.rect(x + 3 + sway, top - 4, x + 3 + sway, y, C('hide', 4)); n.dot(x + 3 + sway, top - 5, C('hide', 5))
        heads = ((-5, -2, 0), (0, -3, 1), (3, -1, 2)) if who in ('ernest', 'bertha', 'leopold', 'sidonie') else ((-4, -1, 2), (0, -3, 0), (4, 0, 2))
        if state == 'flowers':
            n.map(x - 6, top - 1, HEADS[1], bloom); n.map(x + 3, top, HEADS[1], bloom); n.map(x - 3, top - 5, FULL, bloom)
        else:
            for hx, hy, k in heads:
                n.map(x + hx + sway * 2, top + hy, HEADS[k], bloom)
    lay(c, plant, line=('pine', 0))

    def vessel(n):
        wide = len(rows[0])
        n.map(x - wide // 2, y, rows, {q: C(pot, int(q)) for q in '1234'})
        if own == 'chip':
            n.dot(x - 3, y, -1); n.dot(x - 2, y, -1); n.line(x - 1, y + 2, x, y + 4, C(pot, 0))
        if own == 'shawl':
            n.rect(x - 4, y + 1, x + 4, y + 2, C('wine', 3)); n.rect(x - 4, y + 2, x + 4, y + 2, C('wine', 2)); n.rect(x + 2, y + 3, x + 3, y + 5, C('wine', 3)); n.dot(x + 3, y + 5, C('wine', 1))
    lay(c, vessel, line=('cocoa', 0))
    return c


def bell():
    """What they get in the snow. They didn't ask."""
    c = Cel(23, 34)
    yy, xx = np.mgrid[0:34, 0:23]
    m = (np.abs(xx - 11) < 9) & (yy >= 14) & (yy <= 31) | (np.hypot((xx - 11) / 9, (yy - 14) / 10) < 1) & (yy <= 14)
    rim = m & ~(move(m, 1, 0) & move(m, -1, 0) & move(m, 0, 1))
    c.fill(rim, 'mist', 3); c.fill(rim & (xx < 8), 'mist', 5)
    c.rect(5, 14, 5, 21, C('mist', 5)); c.rect(6, 11, 6, 13, C('mist', 5)); c.rect(3, 31, 19, 31, C('mist', 4)); c.rect(10, 2, 12, 3, C('mist', 4)); c.dot(10, 2, C('mist', 5))
    return c, dict(foot=[11, 31])


def handcart():
    """Gudrun's, with a shelf put in so that nobody has to sit on anybody."""
    c, yy, xx = canvas(54, 40)
    g = 36
    level(c, 5, 24, 41, 28, 4, 3)
    for x in (5, 39):
        upright(c, x, 20, x + 2, 30, 4)
    level(c, 5, 20, 41, 21, 3, 5)
    for i, t in enumerate((4, 2)):
        c.line(41, 26 + i, 50, 22 + i, C(O, t))
    c.rect(49, 21, 51, 21, C(O, 5)); c.rect(40, 29, 41, g, C(O, 2)); c.rect(40, 29, 40, g, C(O, 4))
    wheel(c, 19, 30, 6.2, 4)
    ink(c)
    return done(c, 23)


if __name__ == '__main__':
    pieces = {who: ([geranium(who, state) for state in STATES], dict(foot=[W // 2, FOOT + 1], frames=len(STATES))) for who in WHO}
    pieces['bell'] = bell()
    pieces['handcart'] = handcart()
    pack('tale_geraniums', pieces, sys.argv[1] if len(sys.argv) > 1 else WORLD)

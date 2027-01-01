"""The great play of the courier's life (features/tale_play): the curtain that closes, what its actors wear over their own clothes, what
is shaken, thrown and carried about the stage, the goose, and the bill on the front. python -B tale_play.py [folder] packs
assets/world/tale_play.png, _lit.png and .json."""
import sys
from things_court import GOOSE, HONK, FEATHERS
from things_village import *

CLOTH = 'wine'


def facts(x, y, **more):
    return dict({'foot': [x, y], 'cells': [1, 1]}, **more)


def curtain():
    """One half of the cloth, from its leading edge (right) back: the same dye, folds and painted stars as what is tied at the side."""
    w, h = 104, 92
    c = Cel(w + 2, h + 2)
    for x in range(w):
        u = w - 1 - x
        fold = (u + 3 * np.sin(u / 17)) / 13 % 1
        t = (2, 3, 3, 2, 1, 1, 0)[int(fold * 6.99)]
        for y in range(h):
            c.dot(x + 1, y + 1, C(CLOTH, max(0, t - (y < 7) - (y > h - 9 and fold > .5))))
        hem = h - 1 - (fold > .55)
        for y, tone in ((hem - 4, 1), (hem - 3, 3), (hem - 2, 2)):
            c.dot(x + 1, y + 1, C('gilt', max(0, tone - (fold > .7))))
        c.dot(x + 1, hem + 1, C('gilt', 3 if x % 3 else 1))
    c.rect(w - 1, 1, w, h - 1, C('gilt', 3)); c.rect(w, 1, w, h - 1, C('gilt', 1))
    for x, y in ((90, 20), (70, 41), (84, 64), (51, 16), (40, 55), (60, 74), (22, 32), (14, 68), (31, 80)):
        c.map(x, y, ['.2.', '243', '.2.'], {q: C('gilt', int(q)) for q in '234'})
    return c, facts(w, h)


def fire(i):
    """The great fire: a red cloth, two sticks, and a great deal of conviction."""
    c = Cel(50, 30)
    tops = []
    for x in range(3, 47):
        wave = np.sin(x / 4.2 + i * np.pi / 2) * 2.4 + np.sin(x / 2.3 - i * np.pi / 2) * 1.2
        peak = 7 + abs((x - 3) % 11 - 5) * 1.5 + wave * .6
        foot = 25 + np.sin(x / 5 + i * np.pi / 2) * 1.2
        tops.append(peak)
        for y in range(int(peak), int(foot) + 1):
            deep = (y - peak) / (foot - peak)
            ramp, tone = ('amber', 3) if deep < .16 else ('ember', 4) if deep < .36 else ('red', 3) if deep < .7 else ('red', 2)
            if np.cos(x / 4.2 + i * np.pi / 2) < -.35:
                tone -= 1
            c.dot(x, y, C(ramp, tone))
    for x in (2, 47):
        c.rect(x, 6, x, 27, C('oak', 3)); c.dot(x, 5, C('oak', 5))
    c.outline()
    return c


def goose(step, honk=False, bow=False):
    """No costume, no lines, no doubts."""
    c = Cel(24, 26)
    rows = list(GOOSE)
    head, body, legs = rows[3:10], rows[10:16], [['......q.q........', '......q.q........', '......qqqq.......'],
                                              ['.....q...q.......', '....q....q.......', '....qq...qq......'],
                                              ['......q.q........', '.....q..q........', '.....qq.qq.......'],
                                              ['......qq.........', '......q.q........', '......qq.qq......']][step]
    # bare-headed: the crown of the head where its guard's helmet was
    head = ['........WWWw.....', '.......WWWWWw....'] + (HONK[:4] if honk else head[1:4]) + head[4:]
    bob = -(step in (1, 3))
    if bow:
        c.map(3, 13, body, FEATHERS)
        c.map(7, 15, ['....WWw..', 'WWWWWkWw.', '.wwwWWWOO', '......qq.'], FEATHERS)
    else:
        c.map(3, 13 + bob - len(head), head, FEATHERS)
        c.map(3, 13 + bob, body, FEATHERS)
    c.map(3, 19, legs, FEATHERS)
    c.outline()
    return c


def scarf():
    """The courier's: the red scarf, the strap and the bag. Auberon measured the bag."""
    c = Cel(22, 16)
    c.map(3, 1, ['.3444444333.',
                 '323333333322',
                 '.1222222221.',
                 '...a....133.',
                 '....a...123.',
                 '.....a...2..'], {'1': C('red', 1), '2': C('red', 2), '3': C('red', 3), '4': C('red', 4), 'a': C('hide', 1)})
    c.map(9, 6, ['hHHHHHHh',
                 'HwwwwwwH',
                 'hWWrrWWh',
                 'hWWrrWWh',
                 '.hhhhhh.'], {'h': C('hide', 2), 'H': C('hide', 4), 'w': C('ivory', 4), 'W': C('ivory', 3), 'r': C('red', 2)})
    c.outline()
    return c, facts(9, 1)


def wig():
    """Maren's hair, which is Mira's wool, and a hood over it; the face looks out where it can."""
    c = Cel(28, 24)
    c.map(3, 2, ['.......hhhhhhhh.......',
                 '.....hhHHHHHHHHhh.....',
                 '....hHHHHHHHHHHHHh....',
                 '...hHHWWWWWWWWWWHHh...',
                 '...hHWWWWWWWWWWWWHh...',
                 '...hHWWw......wWWHh...',
                 '...hHWw........wWHh...',
                 '...hHWw........wWHh...',
                 '...hHWw........wWHh...',
                 '...hHWWw......wWWHh...',
                 '...hhWWWw....wWWWhh...',
                 '..hhHHWWhhhhhhWWHHhh..',
                 '..hHHHHHHHHgGHHHHHHh..',
                 '..hHHHHhHHHhhHHhHHHh..',
                 '...hhhh.hhhhhh.hhhh...'], {'h': C('marble', 3), 'H': C('marble', 5), 'W': C('silver', 4), 'w': C('silver', 2), 'g': C('gilt', 2), 'G': C('gilt', 4)})
    c.outline()
    return c, facts(14, 9)


def dragon_head():
    """Paste, paper, two horns from the butcher, and the lower jaw on a string."""
    c = Cel(36, 26)
    c.map(3, 2, ['....b..............b....',
                 '....bB............Bb....',
                 '.....BB..........BB.....',
                 '.....bBB..gggg..BBb.....',
                 '......bBggGGGGggBb......',
                 '.....ggGGGGGGGGGGgg.....',
                 '....gGGLLGGGGGGLLGGg....',
                 '....gGLyygGGGGgyyLGg....',
                 '....gGGyyGGGGGGyyGGg....',
                 '...ggGGGGGLLLLGGGGGgg...',
                 '...gGGGGLLLLLLLLGGGGg...',
                 '...gGGGGLdLLLLdLGGGGg...',
                 '....gGGGGGGGGGGGGGGg....',
                 '....rwrwrrwrrwrrwrwr....',
                 '.....g............g.....',
                 '.....gg..........gg.....'], {'b': C('hide', 3), 'B': C('hide', 5), 'g': C('moss', 1), 'G': C('moss', 3), 'L': C('moss', 4), 'y': C('amber', 3), 'd': C('moss', 0), 'r': C('wine', 1), 'w': C('ivory', 4)})
    c.outline()
    return c, facts(15, 17)


def dragon_tail():
    """Two bed covers and a washing line: what follows the head about."""
    c = Cel(56, 26)
    yy, xx = np.mgrid[:c.h, :c.w]
    top = 6 + 9 * np.clip((40 - xx) / 38, 0, 1) ** 1.3
    body = (xx > 2) & (xx < 49) & (yy >= top) & (yy < 20)
    c.fill(body, 'moss', 2)
    c.fill(body & (yy < top + 3), 'moss', 3)
    c.fill(body & (yy > 16), 'moss', 1)
    for x, ramp in ((12, 'madder'), (24, 'woad'), (36, 'straw')):             # where it was mended
        c.fill(body & (xx >= x) & (xx < x + 7) & (yy > 10) & (yy < 16), ramp, 2)
        for d in range(0, 8, 2):
            c.dot(x + d, 10, C('ivory', 3)); c.dot(x + d, 16, C('ivory', 3))
    for x in range(8, 46, 8):                                                   # a row of paper spines
        y = int(top[0, x])
        c.map(x - 2, y - 3, ['..3..', '.343.', '34443'], {'3': C('straw', 2), '4': C('straw', 3)})
    c.outline()
    c.c = c.c[:, ::-1]                                                          # it comes on from the right, and the tail comes last
    return c, facts(8, 20)


def goblin_hood():
    """A green sock with ears. They were promised a hat."""
    c = Cel(28, 18)
    c.map(3, 2, ['........gggg........',
                 '......ggGGLLg.......',
                 '.....gGGGLLLLg......',
                 '.....gGGGGLLLg......',
                 'gg..gGGGGGLLLGg...gg',
                 'gGGggGGGGGGLLGGg.gGg',
                 '.gpGGGGGGGGGGGGGgpg.',
                 '..gpgGGGGGGGGGGggg..',
                 '...gggg......gggg...'], {'g': C('leaf', 1), 'G': C('leaf', 3), 'L': C('leaf', 4), 'p': C('madder', 3)})
    c.outline()
    return c, facts(13, 9)


SIGNS = {
    'fire': ['....r.....', '...rr..r..', '..rrRr.rr.', '.rrRRrrRr.', '.rRyyRrRrr', 'rrRyyyRRyr', 'rRyyyyyyRr', '.rRyyyyRr.', '..rrrrrr..'],
    'sea': ['..........', '..w....w..', '.wbw..wbw.', 'wbbbwwbbbw', 'bbbbbbbbbb', '..w....w..', 'wwbwwwwbww', 'bbbbbbbbbb', '..........'],
    'dragon': ['g......g..', 'gg....gg..', '.gGGGGg...', '.GyGGyG...', '.GGGGGGGG.', '.GGGGGGwGw', '..GGGrrrr.', '..GGGGGG..', '...GGGG...'],
    'bed': ['..........', 'o.........', 'o..mm.....', 'oWWmm.....', 'oWWWbbbbbo', 'obbbbbbbbo', 'obbbbbbbbo', 'oooooooooo', 'o........o'],
}


def sign(what):
    """Which act it is, for those at the back and those who can't read, which is the same bench."""
    c = Cel(22, 34)
    c.rect(10, 16, 11, 31, C('oak', 3)); c.rect(11, 16, 11, 31, C('oak', 1))
    c.rect(3, 2, 18, 16, C('oak', 2)); c.rect(4, 3, 17, 15, C('ivory', 3)); c.rect(4, 3, 17, 3, C('ivory', 4))
    c.map(6, 5, SIGNS[what], {'r': C('ember', 3), 'R': C('ember', 4), 'y': C('amber', 3), 'w': C('woad', 3), 'b': C('woad', 2), 'g': C('moss', 1), 'G': C('moss', 2),
                              'o': C('oak', 1), 'm': C('straw', 3), 'W': C('silver', 3)})
    c.outline()
    return c, facts(10, 31)


def mountain():
    """The mountain. It is canvas on a lath, and has been walked into twice."""
    c = Cel(46, 48)
    yy, xx = np.mgrid[:c.h, :c.w]
    rock = poly(c.h, c.w, [(3, 44), (9, 27), (13, 24), (19, 8), (24, 4), (29, 14), (33, 18), (38, 31), (42, 44)])
    c.fill(rock, 'slate', 2)
    c.fill(rock & poly(c.h, c.w, [(23, 4), (43, 44), (27, 44), (30, 30), (25, 20)]), 'slate', 1)
    c.fill(rock & poly(c.h, c.w, [(5, 38), (14, 25), (17, 27), (11, 44), (4, 44)]), 'slate', 3)
    c.map(16, 4, ['.......WWw......', '......WWWww.....', '.....WWWWww.....', '....WWWWWwww....', '...WWWWWWwww....', '...WW.WWWw.ww...', '..WW...WW...w...', '.......W........'], {'W': C('silver', 4), 'w': C('silver', 2)})
    c.rect(4, 43, 41, 44, C('oak', 3)); c.rect(4, 44, 41, 44, C('oak', 1))
    c.outline()
    return c, facts(23, 44)


def small(rows, key):
    c = Cel(len(rows[0]) + 4, len(rows) + 4)
    c.map(2, 2, rows, key)
    c.outline()
    return c, facts(c.w // 2, c.h - 2)


def bill():
    """What stays: pasted on the front, the goose above everybody, the actors under it, very small, where the names are."""
    c = Cel(26, 42)
    for x in (4, 20):
        c.rect(x, 30, x + 1, 38, C('oak', 3)); c.rect(x + 1, 30, x + 1, 38, C('oak', 1))
    c.rect(2, 2, 23, 31, C('ivory', 3)); c.rect(2, 2, 23, 2, C('ivory', 4)); c.rect(2, 31, 23, 31, C('ivory', 1))
    c.rect(4, 4, 21, 19, C('wine', 2)); c.rect(4, 4, 21, 4, C('wine', 1)); c.rect(4, 17, 21, 19, C('oak', 3)); c.rect(4, 17, 21, 17, C('oak', 4))
    for x in (4, 5, 20, 21):
        c.rect(x, 4, x, 16, C('wine', 1 if x in (5, 20) else 3))
    c.map(6, 6, ['......WW....', '.....WkWOO..', '......Ww....', '......Ww....', 'W....WWw....', 'WWWWWWWw....', '.WWWWWw.....', '..wwww......', '...q.q......', '...qqqq.....'], FEATHERS)
    for x in range(6, 21, 3):
        c.map(x, 18, ['f'], {'f': (C('amber', 4), C('amber', 4))})
    for y, runs in ((22, ((5, 20),)), (25, ((6, 11), (13, 19))), (27, ((7, 9), (11, 18))), (29, ((9, 16),))):    # the names, smaller and smaller
        for a, b in runs:
            c.rect(a, y, b, y, C('soot', 1 if y == 22 else 3))
    c.map(18, 24, ['rr', 'rr'], {'r': C('red', 2)})
    c.outline()
    return c, facts(13, 39)


def pieces():
    flock = [goose(0), goose(1), goose(2), goose(3), goose(0, honk=True), goose(0, bow=True)]
    out = dict(curtain=curtain(), fire=([fire(i) for i in range(4)], facts(25, 27, fps=7)), goose=(flock, facts(12, 23)), scarf=scarf(), wig=wig(), dragon_head=dragon_head(),
               dragon_tail=dragon_tail(), goblin_hood=goblin_hood(), mountain=mountain(), bill=bill(),
               rose=small(['.rR..', 'rRRr.', '.rrg.', '...g.', '..gg.'], {'r': C('red', 2), 'R': C('red', 4), 'g': C('leaf', 2)}),
               bun=small(['.ttt.', 'tTTTt', 'ooooo'], {'t': C('tan', 3), 'T': C('tan', 4), 'o': C('tan', 1)}))
    for what in SIGNS:
        out['sign_' + what] = sign(what)
    return {name: framed(*piece) for name, piece in out.items()}


def framed(cels, said):
    """With an empty pixel all round, its foot moved with it."""
    out = []
    for one in cels if isinstance(cels, list) else [cels]:
        c = Cel(one.w + 2, one.h + 2)
        c.put(one, 1, 1)
        out.append(c)
    return out if isinstance(cels, list) else out[0], dict(said, foot=[said['foot'][0] + 1, said['foot'][1] + 1])


if __name__ == '__main__':
    pack('tale_play', pieces(), sys.argv[1] if len(sys.argv) > 1 else WORLD)

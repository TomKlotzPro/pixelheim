"""The last night, with everybody the hero brought together (features/last_night): the banner each place plants on the square and what it came
with (`last_night`), and Fafnyr as they hold him, his neck down and his collar in reach (`last_night_fafnyr`): what the square asks of him that
his own sheet (bosses.py) hasn't. `python last_night.py [pieces] [fafnyr]`, both without a word."""
import math
import sys

from things_crown import BORNE, O, S, T, STEEL
from things_village import *

FRAMES = 4
W, H = 34, 62
# a place's cloth, from its edge in the light to its fold in the shade, and what it bears there
PLACES = {
    'recruits': (('amber', 3), ('amber', 2), ('copper', 1)), 'saltmere': (('water', 3), ('water', 2), ('water', 1)),
    'blackiron': (('copper', 3), ('copper', 2), ('copper', 1)), 'mirefen': (('moss', 3), ('moss', 2), ('moss', 1)),
    'greyhold': (('slate', 3), ('slate', 2), ('slate', 1)), 'frostgate': (('ice', 2), ('ice', 1), ('ice', 0))}
DEVICE = {
    'recruits': ['..ooooo..', '.o.....o.', 'o.......o', 'wwwwwwwww', 'wbbbbbbbw', '.wwwwwww.', '.WwwwwwW.', '.WWWWWWW.', '..WwwwW..', '..WWWWW..'],
    'saltmere': ['.........', 'w...www..', 'ww.wwwww.', '.wwwwwkww', '.wwwwwwww', 'ww.wwwwW.', 'W...WWW..', '.........', 'w..w..w..', '.ww.ww.ww'],
    'blackiron': ['..www....', '.wW.Ww...', '.w...w...', '.wW.www..', '..wwW.Ww.', '...Ww..w.', '..wwW.Ww.', '.wW.wwW..', '.w...w...', '.Ww.Ww...', '..WWW....'],
    'mirefen': ['....t....', '.t.trr...', '.t.rrr.t.', 'trrrrr.t.', 'rrr.r.trr', 'rrr.y.rrr', '.r..y.rrr', '.y..y..y.', '.y.yy..y.', '..yyy.yy.', 'ww.www.ww'],
    'greyhold': [row.replace('g', 'W').replace('y', 'w') for row in BORNE['tower']],
    'frostgate': ['....w....', '.w..w..w.', '..w.w.w..', '...www...', 'wwwwwwwww', '...www...', '..w.w.w..', '.w..w..w.', '....w....']}
MARK = {'w': C('plaster', 5), 'W': C('plaster', 3), 'o': C('plaster', 3), 'b': C('blue', 3), 'k': INK, 'y': C('straw', 3), 'r': C('straw', 1), 't': C('straw', 4), 'd': C('slate', 1)}


def banner(place, frame):
    """A cloth hung from a rod, as the crown's is (things_crown.standard), its foot swinging in the night's wind."""
    c, yy, xx = canvas(W, H)
    x, g, y0 = 16, 56, 11
    for i, t in enumerate((4, 3, 1)):
        c.rect(x - 1 + i, 7, x - 1 + i, g - 1, C(O, t))
    c.map(x - 2, 2, SPEAR_HEAD, STEEL)
    plank(c, x - 8, y0 - 2, x + 8, y0 - 1, 3, O)
    hung = Cel(W, H)
    ramp = PLACES[place]
    for i in range(15):
        fold = (1, 0, 0, 1, 1, 2, 1, 0, 0, 1, 1, 1, 2, 1, 2)[i]
        long = 26 - (2 if i in (3, 4, 10, 11) else 0) - (i % 2)  # wind has been at its hem
        hung.rect(x - 7 + i, y0, x - 7 + i, y0 + long, C(*ramp[fold]))
        hung.dot(x - 7 + i, y0 + long - 2, C(*ramp[max(0, fold - 1)]))
    hung.map(x - 4, y0 + 7, DEVICE[place], MARK)
    swung = Cel(W, H)
    for y in range(y0, y0 + 28):
        by = round(1.6 * (y - y0) / 27 * math.sin(math.tau * frame / FRAMES - (y - y0) / 8))
        row = np.roll(hung.c[y], by)
        swung.c[y] = row
    lay(c, lambda n: n.put(swung, 0, 0))
    footing(c, x, g)
    ink(c)
    return c, dict(foot=[x, g])


SPEAR_HEAD = ['..5..', '.454.', '.343.', '..3..', '..2..']


def net(wide, tall, sag, seed):
    """A herring net: its rope round it, its lines crossed, its leads at the foot. What is behind it shows through."""
    c = Cel(wide, tall)
    r = rng(seed)
    top = [round(3 + sag * (1 - math.sin(math.pi * x / (wide - 1)))) for x in range(wide)]
    low = [round(tall - 5 - sag * .7 * (1 - math.sin(math.pi * x / (wide - 1)))) + (x // 7 % 2) for x in range(wide)]
    for x in range(2, wide - 2):
        for y in range(top[x], low[x] + 1):
            if (x + y) % 6 == 0 or (x - y) % 6 == 0:
                c.dot(x, y, C('straw', 2 if x + y < wide * .8 else 1))
        for y, t in ((top[x], 3), (top[x] + 1, 1), (low[x], 2), (low[x] + 1, 0)):
            c.dot(x, y, C('straw', t))
    for y in range(top[2], low[2] + 1):
        c.dot(2, y, C('straw', 3))
    for y in range(top[-3], low[-3] + 1):
        c.dot(wide - 3, y, C('straw', 1))
    for x in range(5, wide - 4, 7):
        c.rect(x, low[x] + 1, x + 1, low[x] + 2, C('slate', 3)); c.dot(x + 1, low[x] + 2, C('slate', 1))
    for x in range(8, wide - 6, 15):
        c.rect(x, top[x] - 1, x + 2, top[x], C('red', 2)); c.dot(x, top[x] - 1, C('red', 3))  # its floats
    return c, dict(foot=[wide // 2, tall - 3])


def bundle(turn):
    """The same net in the air, not open yet."""
    c, yy, xx = canvas(26, 26)
    m = ellipse(26, 26, 13, 12, 9 - turn, 6 + turn)
    c.fill(m, 'straw', np.where((xx + yy * (1 if turn else -1)) % 5 < 2, 3, np.where(xx + yy > 26, 1, 2)))
    for x, y in ((4, 15), (9, 18), (15, 18), (20, 14)):
        c.rect(x, y, x + 1, y + 1, C('slate', 3))
    ink(c)
    return c


def tower_shield():
    """Greyhold's: oak as tall as a door, its iron worn bright where shoulders have been."""
    c, yy, xx = canvas(19, 31)
    for i, t in enumerate((4, 3, 3, 2, 3, 3, 2, 3, 2, 2, 2, 1, 1)):
        c.rect(3 + i, 4 - (2 < i < 10), 3 + i, 26 + (2 < i < 10), C('slate', t))
    for y in (7, 23):
        c.rect(3, y, 15, y, C('blackiron', 3)); c.rect(3, y, 7, y, C('silver', 3))
    for x, t in ((3, 3), (15, 1)):
        c.rect(x, 4, x, 26, C('silver', t))
    c.map(5, 10, DEVICE['greyhold'], MARK)
    ink(c)
    return c, dict(foot=[9, 28])


def sledge(loaded):
    """The Frostgate's, brought two days without losing a flake; or empty."""
    c, yy, xx = canvas(52, 34)
    for x0, t in ((7, 1), (5, 3)):
        c.rect(x0, 28, 42, 28, C(O, t)); c.line(42, 28, 47, 23, C(O, t)); c.rect(47, 20, 47, 23, C(O, t))
    for x in (11, 24, 37):
        c.rect(x, 23, x + 1, 27, C(O, 2))
    level(c, 5, 20, 43, 23, 3, 4)
    if loaded:
        top = [round(20 - 13 * math.sin(math.pi * (x - 5) / 38) ** .6 - 1.4 * math.sin(x * .9)) for x in range(5, 44)]
        def heap(n):
            for i, y in enumerate(top):
                n.rect(5 + i, y, 5 + i, 20, C('snow', 4 if i < 20 else 3))
                n.dot(5 + i, y, C('snow', 5)); n.rect(5 + i, 18, 5 + i, 20, C('snow', 3 if i < 20 else 2))
            n.map(13, 11, ['.3333..', '33..333', '......3'], {'3': C('snow', 3)})
        lay(c, heap)
    else:
        c.rect(9, 19, 17, 19, C('snow', 4)); c.rect(29, 19, 33, 19, C('snow', 3))
    ink(c)
    return c, dict(foot=[24, 29])


def heap(n):
    """Snow where there was fire."""
    wide = (26, 36, 20)[n]
    c, yy, xx = canvas(wide, 15)
    for x in range(3, wide - 3):
        k = math.sin(math.pi * (x - 3) / (wide - 7))
        top = round(11 - 7 * max(0, k) ** .7 - (1.2 * math.sin(x * 1.1 + n)))
        c.rect(x, top, x, 11, C('snow', 4 if x < wide * .6 else 3)); c.dot(x, top, C('snow', 5)); c.dot(x, 11, C('snow', 2))
        if x > wide * .55 and top < 8:
            c.dot(x, 9, C('snow', 2))
    return c, dict(foot=[wide // 2, 11], flat=True)


def smoke_pot(lit):
    """The Mirefen's: peat, green reeds and something Hennie won't name, in a pot with holes."""
    c, yy, xx = canvas(21, 22)
    ball(c, 10, 12, 7, 6.4, 'earth', (4, 3, 2, 1))
    c.rect(6, 4, 14, 6, C('earth', 3)); c.rect(6, 4, 14, 4, C('earth', 4)); c.rect(12, 5, 14, 6, C('earth', 1))
    c.map(6, 2, ['.g.g.g.g.', 'gGgGgGgGg'], {'g': C('moss', 3), 'G': C('moss', 1)})
    for x, y in ((6, 12), (10, 14), (14, 12), (8, 9), (12, 9)):
        c.rect(x, y, x + 1, y, INK)
        if lit:
            c.dot(x, y, C('flame', 2)); c.glow[y, x] = C('flame', 3); c.glow[y, x + 1] = C('flame', 2)
    ink(c)
    return c, dict(foot=[10, 18])


def winch():
    """Blackiron's, off its headframe and on to the biggest cart they had."""
    c, yy, xx = canvas(62, 50)
    g = 43
    level(c, 6, 30, 52, 34, 3, 3)
    c.rect(52, 31, 58, 32, C(O, 2)); c.line(56, 32, 59, 36, C(O, 2))                          # the shaft
    for x in (14, 40):
        for i, t in enumerate((4, 3, 2, 1)):
            c.rect(x + i, 12, x + i, 30, C(O, t))
    lay(c, level, 11, 10, 46, 13, 3, 7)
    def drum(n):
        n.rect(18, 17, 39, 28, C('blackiron', 2))
        for x in range(18, 40):                                                              # the chain, turn upon turn
            for y in range(17, 29):
                k = (x + y // 3) % 4
                n.dot(x, y, C('blackiron', (4, 3, 1, 2)[k] - (y > 25) - (y > 22) + (y < 19)))
    lay(c, drum)
    for x in (16, 40):
        lay(c, lambda n: ball(n, x, 22.5, 3.4, 8, 'timber', (4, 3, 2, 1)))
        c.rect(x, 21, x + 1, 23, C('silver', 2))
    c.line(44, 22, 49, 22, C('blackiron', 4)); c.line(49, 22, 49, 15, C('blackiron', 3)); c.rect(48, 13, 51, 14, C(O, 4))   # its crank
    for x in (15, 42):
        def wheel(n):
            ball(n, x, 36, 7, 7, O, (4, 3, 2, 1)); n.c[ellipse(n.h, n.w, x, 36, 4.8, 4.8)] = -1
            for a in range(6):
                n.line(x, 36, x + 5.4 * math.cos(a * math.pi / 3 + .3), 36 + 5.4 * math.sin(a * math.pi / 3 + .3), C(O, 3 - a % 2))
            ball(n, x, 36, 1.8, 1.8, 'blackiron', (4, 3, 2, 1))
        lay(c, wheel)
    ink(c)
    return c, dict(foot=[28, g], chain=[20, 24])


def rivet(frame):
    """One of five, off his collar: as long as a thumb, and older than the village."""
    c = Cel(9, 9)
    c.map(2, 2, (['.55.', '5543', '4332', '.32.'], ['..5.', '.543', '432.', '32..'], ['.43.', '5543', '.32.', '.32.'], ['5...', '543.', '.432', '..32'])[frame], STEEL)
    ink(c)
    return c, dict(foot=[4, 4])


def bowl():
    """Sela's soup, in whatever there was."""
    c = Cel(15, 10)
    c.map(2, 2, ['.ooooooooo.', 'oyyYyyYyyyo', 'wooooooooow', '.Wwwwwwwkk.', '..Wwwwkkk..', '...kkkkk...'], {'o': C('earth', 4), 'y': C('amber', 3), 'Y': C('amber', 5), 'w': C('earth', 3), 'W': C('earth', 4), 'k': C('earth', 1)})
    ink(c)
    return c, dict(foot=[7, 7])


def pieces():
    out = {}
    for place in PLACES:
        drawn = [banner(place, i) for i in range(FRAMES)]
        out['banner_' + place] = ([c for c, _ in drawn], drawn[0][1])
    rivets = [rivet(i) for i in range(4)]
    out.update(net_open=net(78, 52, 9, 3), net_thrown=([bundle(0), bundle(3)], dict(foot=[13, 12])), tower_shield=tower_shield(), sledge=sledge(True), sledge_empty=sledge(False),
               heap_1=heap(0), heap_2=heap(1), heap_3=heap(2), smoke_pot=smoke_pot(True), winch=winch(), rivet=([c for c, _ in rivets], rivets[0][1]), bowl=bowl())
    return out


# ---- Fafnyr, held -----------------------------------------------------------------------------------------------------------------------------
def poses():
    """Towards us alone: he is held where the hero can come to his neck. {name: a pose a frame}."""
    from bosses import BACK, DRAPED, FOLDED, FORE, HALF, between
    down = ((9, 2, 0), (25, 6, -3), (36, 8, -9), (45, 5, -15))
    held = lambda b, eye: dict(low=-10 + b, pitch=-.16, fwd=-2, puff=1 + b * .5, nod=.16 - .05 * b, look=-.45, eye=eye, flat=.35, sway=.4 * b, feet=((7, 0), (5, 0), (1, 0), (1, 0)),
                               neck=tuple((f, u + b * n * .7, s) for n, (f, u, s) in enumerate(down)), wings=(between(FOLDED, HALF, .25 + .12 * b), between(FOLDED, DRAPED, .6 - .1 * b)), tail=((3, 0), (5 + 2 * b, 1)))
    opens = lambda k, low: dict(low=low, pitch=.1, fwd=-3, neck=((8, 7, 0), (17, 23, 0), (23, 37, 0), (32, 42, 0)), nod=.05, look=-.3, jaw=.15, eye='wide', puff=1.5, wings=(between(HALF, BACK, k), between(HALF, FORE, k)),
                                tail=((-4, 0), (-8, 10)), sway=.8 * (k - .5), feet=((0, 1), (0, 1), (0, 0), (0, 0)))
    return {
        'held': [held(0, 'half'), held(.5, 'open'), held(1, 'open'), held(.4, 'half')],
        'opens': [opens(.55, -3), opens(1.12, 3), opens(.85, 1)],
        'sneezes': [dict(low=1, pitch=.14, fwd=-5, neck=((8, 8, 0), (14, 26, 0), (15, 41, 0), (23, 47, 0)), nod=-.5, look=-.3, jaw=.35, eye='shut', puff=2.6, wings=(between(FOLDED, BACK, .5), between(FOLDED, FORE, .5)), tail=((-4, 0), (-8, 12)), sway=.6),
                    dict(low=-9, pitch=-.16, fwd=3, neck=((9, 3, 0), (26, 8, -4), (37, 9, -10), (45, 3, -15)), nod=.55, look=-.5, jaw=.6, eye='ouch', wings=(between(HALF, BACK, .6), between(HALF, FORE, .6)), tail=((0, 2), (0, 22)), sway=-1.4, feet=((2, 0), (0, 0), (-1, 3), (-1, 3)))],
    }


def fafnyr():
    import bosses
    from bosses import KINDS, Clay, mix
    _, _, (w, h), foot, yaws, _, _ = KINDS['fafnyr']
    out = {}
    for name, frames in poses().items():
        cels, collar = [], []
        for pose in frames:
            clay = Clay(w, h, (foot[0] - 1, foot[1] - 2), yaws[0])
            bosses.dragon(clay, 0, **pose)
            cel = clay.paint()
            if cel.a[0].any() or cel.a[-1].any() or cel.a[:, 0].any() or cel.a[:, -1].any():
                print(name, len(cels), 'touches its border')
            cels.append(cel)
            # where his collar is, and its five rivets round the side one sees: what the game strikes off
            trunk = bosses.Joint((pose['fwd'], 33 + pose['low'], 0)).to(0, 0, 0, pitch=pose['pitch'])
            chest = trunk.to(9, 1, 0)
            a, b = chest(*pose['neck'][0]), chest.at + np.array(pose['neck'][1], float)
            up = (b - a) / np.linalg.norm(b - a)
            fore = np.cross(up, (0, 0, 1))
            ring = [clay.see(mix(a, b, .72) + (fore * np.cos(t) + np.array((0, 0, 1)) * np.sin(t)) * 12.5) for t in np.linspace(1.1, 3.3, 5)]
            collar.append([[round(x), round(y)] for x, y, _ in ring])
        out[name] = (cels, dict(foot=list(foot), rivets=collar))
    return out


if __name__ == '__main__':
    asked = sys.argv[1:] or ['pieces', 'fafnyr']
    if 'pieces' in asked:
        pack('last_night', pieces())
    if 'fafnyr' in asked:
        pack('last_night_fafnyr', fafnyr())

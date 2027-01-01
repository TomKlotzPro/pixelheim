"""What stands about a village: lamps and boards here, and the sheet of all the things_*.py: market, yard, harbour, village, finds, court, crown, promised, egg.

python -B things.py [folder]: draws them all again from nothing: things.png, things_lit.png, things.json."""
import sys
from functools import partial
import things_court as court
import things_crown as crown
import things_egg as egg
import things_finds as finds
import things_gardens as gardens
import things_harbour as harbour
import things_market as market
import things_promised as promised
import things_village as village
import things_yard as yard
import named
from things_shapes import *

# ------------------------------------------------------------------ light

CARVING = '''
.2........
.32.......
..3332....
.33333332.
3332222332
.222222221
...1111.i.'''.split()
WORN = {**key(timber='.123'), 'i': C(S, 2)}


def crook(c, x, top, frame, lit, flip=False):
    """A shepherd's crook. Its end was a dragon once, two hundred winters ago; the lantern's ring hangs in its closed jaw. `x`: the post's left column."""
    s, mid = (-1 if flip else 1), x + 1
    rod(c, arc(mid + s * 4.4, top + 6.4, 4.6, 0 if flip else 180, 118 if flip else 62), 1.5)
    c.map(mid - 13 if flip else mid + 4, top, CARVING, WORN, flip=flip)
    lx = mid - 14 if flip else mid + 8
    c.dot(lx + 3, top + 7, C(S, 2))
    lantern(c, lx, top + 8, frame, lit)
    return [lx + 3, top + 14]


def swan(c, x, top, frame, lit, flip=False):
    """The smith's: an iron neck out of the post's side, a curl under it, the lantern at its end."""
    s, mid = (-1 if flip else 1), x + 1
    c.rect(x - 1, top + 1, x + 3, top + 2, C(T, 4)); c.rect(x - 1, top + 3, x + 3, top + 3, C(T, 2)); c.rect(x, top, x + 2, top, C(T, 5))
    rod(c, [(mid + s * 2, top + 15), (mid + s * 4, top + 14), (mid + s * 6, top + 12), (mid + s * 7, top + 9)], .6, S, 2)
    rod(c, [(mid + s * 2, top + 8), (mid + s * 3, top + 5), (mid + s * 5, top + 3), (mid + s * 8, top + 3), (mid + s * 10, top + 4), (mid + s * 11, top + 6)], .9, S, 2)
    lantern(c, mid + s * 11 - 3, top + 7, frame, lit)
    return [mid + s * 11, top + 13]


def beam(c, x, top, frame, lit, flip=False):
    """The carpenter's: a beam and its brace, and a little roof of shingles, for he hates a wet wick."""
    s, mid = (-1 if flip else 1), x + 1
    rod(c, [(mid + s * 2, top + 13), (mid + s * 6, top + 8)], 1, T, 2)
    a, b = sorted((mid - s, mid + s * 13))
    plank(c, a, top + 4, b, top + 6, 2)
    cx = mid + s * 6
    for j, half in enumerate((1, 4, 7, 10)):
        y = top + j
        c.rect(cx - half, y, cx, y, C(T, 4 if j % 2 == 0 else 3)); c.rect(cx + 1, y, cx + half, y, C(T, 2 if j % 2 == 0 else 1))
        for k in range(cx - half + 2 + j % 2, cx + half, 4):
            c.dot(k, y, C(T, 2 if k <= cx else 0))
        c.dot(cx - half, y, C(T, 5)); c.dot(cx + half, y, C(T, 3))
    c.dot(mid + s * 11, top + 7, C(S, 3))
    lantern(c, mid + s * 11 - 3, top + 8, frame, lit)
    return [mid + s * 11, top + 14]


def cobble_foot(c, cx, y):
    """Three round stones that hold a post up. `y`: their last row."""
    ball(c, cx - 4, y - 1.5, 3.2, 2.1, S, (4, 3, 2, 1))
    ball(c, cx + 4, y - 1.2, 3.2, 1.9, S, (3, 2, 2, 1))
    ball(c, cx + .5, y - .8, 3.2, 1.7, S, (4, 3, 2, 1))


def lamp_post(frame=0, lit=True, left=False, arm=crook):
    c, yy, xx = canvas(44, 50)
    x, top, g = 30 if left else 10, 5, 43
    post(c, x, top + (3 if arm is swan else 6), g - 1)
    flame = arm(c, x, top, frame, lit, left)
    cobble_foot(c, x + 1, g)
    ink(c)
    return c, x + 1, flame


def lamp_double(frame=0, lit=True):
    c, yy, xx = canvas(56, 50)
    x, top, g = 26, 5, 43
    post(c, x, top + 5, g - 1)
    a = crook(c, x, top, (frame + 2) % 4, lit, flip=True)
    b = crook(c, x, top, frame, lit)
    ball(c, x + 1, top + 3, 1.6, 1.6, T, (4, 3, 2, 1))
    cobble_foot(c, x + 1, g)
    ink(c)
    return c, x + 1, a, b


def lamp_wall(frame=0, lit=True, left=False):
    """On a wall: the same worn carving, bolted to its plate."""
    c, yy, xx = canvas(24, 30)
    plate, heart = (16, 8) if left else (2, 11)
    c.map(6 if left else 4, 4, CARVING, WORN, flip=left)
    post(c, plate, 4, 11, (4, 2) if left else (5, 3)); c.dot(plate, 6, C(S, 5)); c.dot(plate, 10, C(S, 5))
    c.dot(heart, 11, C(S, 2))
    lantern(c, heart - 3, 12, frame, lit)
    ink(c)
    return c, heart, [heart, 18]


CAGE = '''
......5......
.....54......
.....53......
...5555443...
..555444332..
.55.......32.
55.........32
5...........2
5...........2
4...........2
4...........1
44.........21
.444.....221.
..444433321..
...4333221...
.....421.....'''.split()
COAL = ['..yyo..', '.yYYoo.', 'yYYYoor', 'yYYooor', 'oYoooxr', '.ooorx.', '..xrx..']


def ember(frame, lit):
    """The dragon's ember beats like a heart: one frame of its light, and the sooty air round it."""
    beat = (0, 1, 0, -1)[frame]
    k = {'Y': (C('flame', 3), C('flame', min(4, 4 + beat))), 'y': (C('flame', 2), C('flame', 3 + (beat > 0))), 'o': (C('flame', 1), C('flame', 2 + (beat > 0))), 'r': (C('red', 2), C('flame', 1)), 'x': (C('red', 1), C('flame', 0 + (beat > 0)))}
    return k if lit else {'Y': C(S, 2), 'y': C(S, 2), 'o': C(S, 1), 'r': C(S, 0), 'x': C('red', 0)}


def lamp_ember(frame=0, lit=True):
    """The lamps of the road: a brass cage, and in it an ember of the dragon."""
    c, yy, xx = canvas(30, 50)
    x, g = 13, 43
    post(c, x, 19, g - 1)
    c.rect(x, 24, x + 2, 24, C('thatch', 5)); c.rect(x, 25, x + 2, 25, C('thatch', 2))
    air = ellipse(50, 30, 14, 11.5, 5.8, 5.6)
    c.fill(air, 'ink', 1)
    if lit:
        c.glow = np.where(air, C('flame', 0), c.glow)
    c.map(11, 8, COAL, ember(frame, lit))
    for y in range(7, 17):                                    # two bars in front, bent as a cage's are
        bend = (abs(y - 11.5) > 3) + (abs(y - 11.5) > 4)
        c.dot(11 + bend, y, C('thatch', 4)); c.dot(17 - bend, y, C('thatch', 2))
    c.map(8, 3, CAGE, key(thatch='012345'))
    cobble_foot(c, x + 1, g)
    ink(c)
    return c, x + 1, [14, 11]


# The five on the square, one for each who climbed: knee-high glass on a short post, and each its own ribbon.
HOUSING = '''
....iii....
....i.i....
....iii....
....iIj....
...iIIij...
..iIIIiij..
.iIIIiiijj.
.J.......j.
.J.......j.
.J.......j.
.J.......j.
.J.......j.
.J.......j.
.J.......j.
.J.......j.
.iiijjjjjj.
..ijjjjjj..'''.split()
WICKS = (['...Y...', '...Y...', '..YWY..', '..YWY..', '..YWY..'], ['.......', '...Y...', '..YY...', '..YWY..', '..YWY..'],
         ['...Y...', '..YY...', '..YWY..', '..YWY..', '...W...'], ['.......', '...Y...', '...YY..', '..YWY..', '..YWY..'])
RIBBONS = ('lilac', 'red', 'water', 'leaf', 'flame')


def lantern_ring(frame=0, lit=True, ribbon='red'):
    c, yy, xx = canvas(30, 44)
    x, g = 13, 37
    post(c, x, 21, g - 1)
    plank(c, 10, 20, 18, 21, 3)
    air = (xx >= 11) & (xx <= 17) & (yy >= 10) & (yy <= 17)
    if lit:                                                   # the glass full of light, brightest about the wick
        near = np.hypot(xx - 14, (yy - 14.5) * .8) + (0, .5, -.3, .3)[frame]
        for tone, reach in ((2, 9), (3, 3.4), (4, 1.9)):
            m = air & (near < reach)
            c.fill(m, 'flame', max(1, tone - 1))
            c.glow = np.where(m, C('flame', tone), c.glow)
        c.map(11, 12, WICKS[frame], {'Y': (C('flame', 4), C('flame', 4)), 'W': (C('plaster', 5), C('plaster', 5))})
    else:                                                     # and cold, the sky in it
        c.fill(air, S, 1)
        c.fill(air & (xx + yy > 23) & (xx + yy < 27), S, 3)
        c.fill(air & (xx + yy == 28), S, 2)
        c.dot(14, 16, C(P, 3)); c.dot(14, 17, C(P, 2))
    c.map(9, 3, HOUSING, key(stone='Jji.I'))
    cobble_foot(c, x + 1, g)
    c.map(9, 23, ['.aa..ab..', 'aabaabab.', '.aabAba..', '..abaab..', '.ab...ab.', '.a....ab.', '......b..'], {'a': C(ribbon, 3), 'A': C(ribbon, 4), 'b': C(ribbon, 2)})
    ink(c)
    return c, x + 1, [14, 14]


# ------------------------------------------------------------------ boards

PAPER = {'w': C(P, 4), 'v': C(P, 3), 'u': C(P, 2), 'o': C('pale', 4), 'O': C('pale', 3), 'i': C(T, 1), 'j': C(T, 3), 'n': C(S, 1)}
HOUSE = '''
wwwwwwnwwwwwww
wwwwwwiwwwwjww
wwwwwijiwwwiww
wwwwiwwwiwiiww
wwwijwwwjiwiww
wwiiiiiiiiiwww
wwwiwwwwwiwwww
wwwiwiiwjiwjww
wwwiwiiwwiwjww
wwwiiiiiiiwjww
wwwwwwwwwwwwww
wjjjjjjjwwjjwv
wwwwwwwwwwwwvu'''.split()
FACE = '''
oooooonoooooo
oiioiiioioiio
ooooooooooooo
ooooojjjooooo
ooojiiiiijooo
oojiijojiijoo
oojijooojijoo
oojioiojoijoo
ooojoooooojoo
oooojiiijoooo
oojjojojojjoo
ojooojjjooojo
ooooooooooooo
oojjjjojjjooO
oooooooooooO.'''.split()


def board(sheets, ramp=None, odd=None):
    """Two posts, some planks, and a small roof of tiles; or, without `ramp`, only a plank nailed across. `sheets`: (x, y, rows), pinned in this order."""
    c, yy, xx = canvas(44, 44)
    g = 38
    post(c, 6, 12 if ramp else 5, g, (5, 3, 1)); post(c, 33, 12 if ramp else 7, g, (4, 2, 1))
    plank(c, 7, 12, 34, 29, 3)
    for y in (18, 24):
        c.rect(9, y, 32, y, C(T, 1))
    for x, y, rows in sheets:
        lay(c, lambda n: n.map(x, y, rows, PAPER), line=(T, 0))
    if ramp:
        roof = poly(44, 44, [(8, 5), (33, 5), (38, 12), (3, 12)])
        tiles(c, roof, 3, 13, 6, ramp, 9, {(0, 2): (odd, 3)}, lambda x, y: 4 if x < 18 else 3)
        solid(c, (yy > 3) & (yy < 7) & (xx > 6) & (xx < 35), ramp, 4, 2)
    else:                                                     # one end of it has slipped
        solid(c, poly(44, 44, [(4, 8), (37, 10), (37, 13), (4, 11)]), T, 4, 2); c.dot(8, 10, C(S, 4)); c.dot(34, 11, C(S, 4))
    ink(c)
    return done(c, 20.5)


def notice_board():
    """Work, a lost cat, and one page that is tired of hanging there."""
    return board([(10, 14, ['wwwnwww', 'wiiiwww', 'wwwwwww', 'wjjjjjw', 'wwwwwww', 'wjjjjww', 'wwwwwww', 'wjjjwwv', 'wwwwwvu']),
                  (19, 14, ['oooonoooo', 'oiooioooo', 'oiiiiooio', 'oijijooio', 'oojiiiiio', 'ooiiiiioo', 'ooiooioio', 'ooooooooo']),
                  (18, 23, ['vvnvvv', 'vjjjjv', 'vvvvvv', 'vjjjvv', 'vvvvvv', 'vjjvvu']),
                  (27, 22, ['n.....', 'www...', 'wjjww.', '.wwjjw', '.wwwww', '..wjjw', '..wwww', '...wwu'])], 'tile', 'water')


def board_projects():
    """What the village means to build: a sketch, a plan of it, and what it will take."""
    return board([(9, 14, HOUSE),
                  (25, 14, ['wwwnwwww', 'wiiiwwww', 'wwwwwwww', 'wjjjjwjw', 'wwwwwwww', 'wjjwwwjw', 'wwwwwwww', 'wwwwwwwv']),
                  (24, 23, ['vvvvnvvvv', 'viiiiiiiv', 'vivvivviv', 'vivvvvviv', 'viiiviiiv', 'vvvvvvvvu'])], 'water', 'tile')


def board_wanted():
    """The same face every spring. He says the nose is wrong."""
    return board([(8, 15, ['wwnwww', 'wiiiww', 'wwwwww', 'wjjjjw', 'wwwwww', 'wjjjjw', 'wwwwww', 'wjjwv.', 'wwwv..']),
                  (28, 16, ['vvnvv', 'vjvjv', 'vijiv', 'vjiiv', 'vvivv', 'vvvvv', 'vjjjv', 'vvvvu']),
                  (14, 14, FACE)])


# ------------------------------------------------------------------ all of them

def lamp(draw):
    """A lamp's four frames, and the same lamp out."""
    first = draw(0)
    lit = done([draw(f)[0] for f in range(4)], first[1], flame=first[2], **({'flame2': first[3]} if len(first) > 3 else {}))
    out = draw(0, False)
    return lit, done(out[0], out[1], flame=out[2])


def pieces():
    p = {}
    for name, draw in (('lamp_post', lamp_post), ('lamp_post_left', partial(lamp_post, left=True)), ('lamp_double', lamp_double),
                       ('lamp_swan', partial(lamp_post, arm=swan)), ('lamp_swan_left', partial(lamp_post, arm=swan, left=True)),
                       ('lamp_beam', partial(lamp_post, arm=beam)), ('lamp_beam_left', partial(lamp_post, arm=beam, left=True)),
                       ('lamp_wall', lamp_wall), ('lamp_wall_left', partial(lamp_wall, left=True)), ('lamp_ember', lamp_ember)):
        p[name], p[name + '_off'] = lamp(draw)
    for i, ribbon in enumerate(RIBBONS):
        p[f'lantern_{i + 1}'], p[f'lantern_{i + 1}_off'] = lamp(partial(lantern_ring, ribbon=ribbon))
    p.update(notice_board=notice_board(), board_projects=board_projects(), board_wanted=board_wanted())
    return p


# what stands in the snow country too, and how far the snow comes down over its top (-1: it only lies on it)
LAMPS = ('lamp_post', 'lamp_post_left', 'lamp_swan', 'lamp_swan_left', 'lamp_beam', 'lamp_beam_left', 'lamp_double', 'lamp_ember')
WINTER = dict({name + out: -1 for name in LAMPS for out in ('', '_off')}, signpost=0, well=2, well_small=1, barrel=2, crate=2, crates_stack=1, sack=1, sacks=1,
              stall_greens=2, stall_fish=2, stall_bread=2, stall_cloth=2, stall_empty=2, cart=1, handcart=1, bench=-1, bench_wide=-1, notice_board=2, post_box=1, chopping_block=1, kennel=1, hen_house=2,
              dovecote=1, chest=2, grave_1=1, grave_2=1, grave_3=0, shrine=1, statue=0)


if __name__ == '__main__':
    folder = sys.argv[1] if len(sys.argv) > 1 else WORLD
    p = {**pieces(), **market.pieces(), **yard.pieces(), **harbour.pieces(), **village.pieces(), **finds.pieces(), **court.pieces(), **crown.pieces(), **promised.pieces(), **gardens.pieces(), **egg.pieces(), **named.given()}
    p.update({name + '_snow': snowed(p[name], sink) for name, sink in WINTER.items()})
    pack('things', p, folder)
    print(len(p), 'pieces')

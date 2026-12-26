"""Mossback: the oldest troll of the Deepwood, so old that the wood has grown on him: a mantle of moss, two standing stones, a thorn that the wind bent.
He tears a stone from the glade and lifts it over his head; beaten, he lies down, shuts his eyes, and is a hill again."""
from clay import fur, turned
from bosses_foundry import *

LAMPS = lambda a, b: (C('flame', a), C('flame', b))
KEY = {'H': C('oldhide', 4), 'h': C('oldhide', 3), 'i': C('oldhide', 2), 'j': C('oldhide', 1), 'J': C('oldhide', 0), 'k': INK, 'y': LAMPS(2, 3), 'Y': LAMPS(3, 4), 't': C('ivory', 3), 'T': C('ivory', 2), 'q': C('ivory', 1),
       'm': C('moss', 3), 'M': C('moss', 4), 'n': C('moss', 2), 'N': C('moss', 1), 'r': C('wine', 1), 'R': C('wine', 0)}
BROW = ['...nmMMMmmmn......', '.nmMMmmmmMmmmnn...', '.mmnmnmmnmnmmnmn..', '.nHHHhnhhHHnhiin..', '.hHhhhhhHHhhhiij..']
NOSE = ['..jjjihHhijjj.....', '..hhjhHHhijhh.....', '.t.hihHHhhih.t....', '.Tt.ijHHHhj.tT....', '.TtjjjHHhjjjtT....']
BEARD = ['..qTnkjhjknTq.....', '..nmnnkkknnmn.....', '..NmmnmnmnmmN.....', '...nmnmmnmnn......', '...NnmnNmnN.......', '....NnN.NnN.......', '.....N...N........']
ROAR = ['.qTkkkkkkkkkTq....', '..kkqkkkkkqkk.....', '..kRRrrrrrRRk.....', '..nkRRRRRRRkn.....', '..NnkqkkkqknN.....', '...NmnmnmnmN......', '....NnN.NnN.......']
FACE = {'open': BROW + ['.jJkkkjhHikkkjj...', '.jkkYkjhHikYkkj...', '..jkkkjhHijkkJ....'] + NOSE + BEARD,
        'shut': BROW + ['.jhhhhjhHhhhhij...', '.jjJJJjhHiJJJjj...', '..iiiijhHijiij....'] + NOSE + BEARD,
        'angry': BROW + ['.jJJkkjhHikkJJj...', '.jkYYkjhHikYYkj...', '..jkkkjhHijkkJ....'] + NOSE + ROAR,
        'ouch': BROW + ['.jjJJJjhHiJJJjj...', '.jJkkkjhHikkkJj...', '..jjJJjhHijJJj....'] + NOSE + ROAR}

HIDE = Skin('oldhide', 0, (-.34, .02, .46, .88), group='hide')
LIMB = Skin('oldhide', 0, (-.3, .08, .5, .9))
TURF = Skin('moss', 0, (-.3, .06, .46, .86), rag=(2.4, 4.4), grain=fur(3, 8, .34), group='turf')
WALL = Skin('stone', 0, (-.3, .1, .5, .88), over=stained('moss', .2, 6, chipped))
BARK = Skin('cocoa', 0, (-.2, .3, .75))


def paw(clay, at, aim):
    """A hand of three thick fingers, bent towards `aim`, and their nails."""
    aim = unit(aim)
    out = unit(np.cross(aim, (.55, .2, .8)))
    clay.rock(Joint(at, along(at, at + aim).r), (6.4, 6, 6.4), LIMB, 9, .84)
    for k in (-1, 0, 1):
        root = at + aim * 3 + out * k * 3.8
        clay.limb([root, root + aim * 4.4 + out * k, root + aim * 7], (2.8, 2.8, 2.3), LIMB)
        clay.limb([root + aim * 7, root + aim * 10], (1.6, .5), Skin('ivory', 0, (.1, .7)))


def thorn(clay, foot, sway):
    """An old hawthorn, bare, that leans where the wind has pushed it."""
    a, b, c = foot, foot + (-2, 13, 2 + sway * .3), foot + (-9, 23, 1 + sway)
    clay.limb([a, b, c], (3, 2.2, 1.3), BARK)
    for p, q, r, w in ((b, (3, 9, -5), (1, 15, -10), 1.5), (b, (-8, 5, 6), (-15, 11, 8), 1.4), (c, (-8, 2, -3), (-15, 6, -7), 1.1), (c, (-3, 7, 3), (-9, 12, 3), 1), (mix(a, b, .6), (5, 4, 7), (7, 10, 11), 1.1)):
        clay.limb([p, p + np.array(q) + (0, 0, sway * .3), p + np.array(r) + (0, 0, sway * .7)], (w, w * .8, .4), BARK)
        clay.limb([p + np.array(q), p + np.array(q) + (np.array(q) * (-.3, .5, .9))], (w * .7, .4), BARK)


def mossback(clay, away, anim, i, face='open', aims=((.2, -1, 0), (.2, -1, 0)), stone=None, sway=0, chips=(), leaves=0, **p):
    g = giant(M, **p)
    clay.ball(g.hips.to(1, 1, 0), (12, 10.5, 14), HIDE)
    clay.ball(g.chest.to(1, 1, 0), (13.5, 12, 18.5), HIDE)
    back = g.chest.to(-7, 7, 0, pitch=.15)
    clay.ball(back, (15.5, 14, 21), TURF)
    clay.ball(back.to(-3, 5, 3), (12, 12, 14), TURF)
    for n, s in enumerate((-15, -7, 1, 9, 16)):  # the mantle hangs in locks behind him
        hang = back(-9 - 3 * np.cos(s / 9), -2, s)
        clay.limb([hang, hang + (-3, -9, s * .1 + sway * .2), hang + (-1, -17 - 5 * (n % 2), s * .14 + sway * .5)], (6, 4.6, .8), TURF.like(rag=None))
    clay.rock(back.to(-2, 13, -11, roll=.25, pitch=.1), (5, 9.5, 5.4), WALL, 12, .84)
    clay.rock(back.to(5, 9, 14, roll=-.3), (4.6, 5.6, 4.6), WALL, 15, .8)
    thorn(clay, back(-4, 12, 2), sway)
    for n, k in ((0, 1), (1, -1)):
        leg, arm = g.legs[n], g.arms[n]
        clay.limb([leg.top, leg.knee, leg.foot.at], (7.4, 7, 5.6), LIMB)
        clay.rock(leg.foot.to(3, -.8, 0), (8.8, 4, 6.4), LIMB, 21 + n, .86)
        for t in (-1, 0, 1):
            clay.ball(leg.foot.to(10.4, -1.6, t * 3.7), (2.8, 2.3, 2.1), LIMB)
        clay.limb([arm.at, arm.elbow, arm.hand], (8, 6.6, 6), LIMB)
        clay.ball(Joint(arm.elbow), (6.4, 6, 6.4), LIMB.like(group='bone%d' % n))
        clay.ball(Joint(arm.at + g.chest.r @ np.array((-1, 3, 1.5 * k))), (8.4, 6.4, 7.6), TURF.like(group='pad%d' % n))
        root = mix(arm.at, arm.elbow, .35) - (2, 2, 0)
        for d in (-3, 3):
            clay.limb([root + (d, 0, 0), root + (d * 1.4 - 1, -12, sway * .4 + k)], (3.4, .7), TURF.like(rag=None, group='pad%d' % n))
        paw(clay, arm.hand, g.root.r @ np.array(aims[n], float))
    head = g.head
    for k in (1, -1):  # the ears, torn
        clay.limb([head(-1, 1, 7.6 * k), head(-4, 2, 13 * k), head(-8, 0, 17 * k)], (3.2, 2.6, .6), LIMB)
    clay.ball(head, (9, 8.4, 9.4), HIDE.like(group='head'))
    clay.ball(head.to(3.4, -6, 0), (7.4, 5.4, 8), HIDE.like(group='head'))
    clay.ball(head.to(-2.4, 5, 0), (8.4, 5, 9.8), TURF.like(group='hair'))
    if not away:
        clay.face(head(9, -1, 0), FACE[face], KEY, near=9, mid=(8, 8))
    if stone:
        clay.rock(Joint(stone[0], turned(yaw=.1, pitch=stone[1])), (13.5, 9.6, 17), WALL, 8, .87)
        clay.ball(Joint(np.array(stone[0]) + (-1, 8.6, 5)), (8, 2.6, 7), TURF.like(group=None))
    for f, u, s, r in chips:
        clay.rock(Joint((f, u, s)), (r, r, r), WALL.like(over=None), int(f * 7 + u + 50), .76)
    g2 = rng(11)
    for _ in range(leaves):
        f, u, s = g2.uniform(-22, 14), g2.uniform(36, 70), g2.uniform(-30, 30)
        clay.face((f, u, s), [['mn', '.N'], ['nm', 'N.'], ['.n', 'nN']][int(g2.integers(3))], KEY, near=40)
    return clay.paint()


M = dict(hip=17, hips=8, spine=17, neck=(15, -1, 0), shoulder=(2, 6, 19), stance=11, ankle=4.6, leg=(8.5, 8), arm=(18, 18))


def mossback_pose(anim, i):
    if anim == 'idle':
        u = (0, -.8, -1.4, -.6)[i]
        return dict(hip=(0, u, 0), lean=.12, hands=((13, 9, 28), (14, 9, -28)), sway=(0, 1, 0, -1)[i], face=('open', 'open', 'shut', 'open')[i])
    if anim == 'walk':
        w = step(i, 8, 6)
        return dict(hip=(0, (0, -2.4, .8)[w.beat], 2 * w.side), lean=(.16, .24, .18)[w.beat], roll=.08 * w.side, twist=-w.c * .2, feet=w.feet,
                    hands=((13 - 10 * w.c, 11 + abs(w.c) * 2, 28), (14 + 10 * w.c, 11 + abs(w.c) * 2, -28)), sway=-2.4 * w.side)
    if anim == 'windup':
        palms = ((.1, .6, -1), (.1, .6, 1))
        return [dict(hip=(2, -6, 0), lean=.5, hands=((26, 9, 17), (26, 9, -17)), aims=((.3, -.2, -1), (.3, -.2, 1)), stone=((27, 9, 0), 0), face='angry', sway=-2),
                dict(hip=(-2, 1, 0), lean=-.12, hands=((3, 66, 19), (3, 66, -19)), poles=((-.4, -.2, 1), (-.4, -.2, -1)), aims=palms, stone=((3, 74, 0), .1), face='angry', nod=.05, sway=3, leaves=5),
                dict(hip=(-3, 2, 0), lean=-.2, hands=((-1, 68, 19), (-1, 68, -19)), poles=((-.4, -.2, 1), (-.4, -.2, -1)), aims=palms, stone=((-2, 76, 0), .2), face='angry', nod=.1, sway=4, leaves=7)][i]
    if anim == 'attack':
        fly = [(40, 12, 14, 2.6), (45, 18, -2, 2.4), (38, 22, 26, 2.8), (32, 8, 36, 2), (46, 8, 8, 2.2), (36, 14, -20, 2.4)]
        hit = dict(hip=(5, -5, 0), lean=.42, hands=((31, 17, 17), (31, 17, -17)), aims=((.4, -.3, -1), (.4, -.3, 1)), feet=((-4, 0), (6, 0)), stone=((33, 10, 0), -.15), face='angry', sway=-5)
        return [dict(hip=(3, 1, 0), lean=.15, hands=((20, 56, 18), (20, 56, -18)), aims=((.3, .3, -1), (.3, .3, 1)), stone=((25, 62, 0), -.2), face='angry', sway=5),
                dict(hit, chips=fly, leaves=8),
                dict(hit, chips=[(f * .9, u * .6, s, r * .85) for f, u, s, r in fly]),
                dict(hip=(3, -3, 0), lean=.3, hands=((22, 12, 24), (22, 12, -24)), feet=((-2, 0), (3, 0)), stone=((36, 9, 0), -.15), sway=-2)][i]
    if anim == 'hurt':
        return dict(hip=(-4, -1, 0), lean=-.2, roll=.07, hands=((2, 24, 32), (4, 26, -31)), aims=((.4, 1, .4), (.4, 1, -.4)), face='ouch', sway=-4, leaves=5)
    if anim == 'roar':
        up = ((-.4, -1, .5), (-.4, -1, -.5))
        return [dict(hip=(1, -5, 0), lean=.3, hands=((16, 11, 22), (16, 11, -22)), face='shut', sway=-2),
                dict(hip=(-2, 2, 0), lean=-.2, hands=((4, 46, 40), (5, 46, -39)), poles=up, aims=((.3, 1, .3), (.3, 1, -.3)), face='angry', nod=.1, sway=4, leaves=9),
                dict(hip=(-3, 3, 0), lean=-.26, hands=((2, 50, 39), (3, 50, -38)), poles=up, aims=((.3, 1, .3), (.3, 1, -.3)), face='angry', nod=.14, sway=-4, leaves=12)][i]
    lie = dict(feet=((-6, 0, 3), (-6, 0, 3)), poles=((-.4, .2, 1), (-.4, .2, -1)))
    return [dict(hip=(-4, -2, 0), lean=-.16, roll=.12, hands=((2, 22, 32), (4, 26, -31)), aims=((.4, 1, .4), (.4, 1, -.4)), face='ouch', sway=-5, leaves=6),
            dict(hip=(-3, -7, 0), lean=.35, hands=((18, 8, 21), (18, 8, -21)), face='ouch', sway=3, leaves=3),
            dict(lie, hip=(-4, -10, 0), lean=.46, hands=((18, 8, 16), (18, 8, -16)), face='shut', sway=-2),
            dict(lie, hip=(-4, -13, 0), lean=.6, hands=((24, 5, 13), (24, 5, -13)), aims=((.2, -.3, -1), (.2, -.3, 1)), face='shut', nod=-.05, sway=1),
            dict(lie, hip=(-4, -14, 0), lean=.62, hands=((25, 5, 12), (25, 5, -12)), aims=((.2, -.3, -1), (.2, -.3, 1)), face='shut', nod=-.05, sway=0),
            dict(lie, hip=(-4, -14, 0), lean=.62, hands=((25, 5, 12), (25, 5, -12)), aims=((.2, -.3, -1), (.2, -.3, 1)), face='shut', nod=-.05, sway=0)][i]


if __name__ == '__main__':
    sheet('mossback', mossback, mossback_pose, head=28)

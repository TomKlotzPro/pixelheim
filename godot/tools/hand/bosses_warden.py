"""The Seam Warden: what the miners of the Black Seam woke. A slope of coal that stands up, held by the iron and the pit props they left in it;
it has no face, only their last lamp, hung under a brow of rock. A pick for an arm. It takes fire from within before it strikes; when it falls it is coal, and a lamp that goes out."""
from bosses_foundry import *

# On its back, in chalk: the miners' tally of the days.
CHALK = ['.w..w..w..w.w....w..w..', '.w..w..w..ww.....w..w..', '.w..w..w.ww......w..w..', '.w..w..ww.w......w..w..', '.w..www.w.w......w..w..', '.ww.w..w..w.........w..', 'ww..w..w..w............']


def embers(heat):
    """Coal with fire in its cracks: `heat` 0 cold, 1 it glimmers, 3 it is about to strike."""
    def over(clay, cel, m, v):
        chipped(clay, cel, m, v)
        if not heat:
            return
        crack = np.zeros(m.shape, bool)
        for dx, dy in ((1, 0), (0, 1)):
            crack |= (move(clay.facet, dx, dy, 0) != clay.facet) & (move(clay.part, dx, dy, -1) == clay.part)
        crack &= m & (v < (0, .1, .36, .6)[heat])
        cel.fill(crack, 'flame', np.clip((0, 0, 1, 2)[heat] - (v > .22) + (np.roll(crack, 1, 1) & np.roll(crack, 1, 0)), 0, 4))
    return over


COAL = Skin('jet', 0, (-.3, .16, .56, .9), over=chipped)
BAND = Skin('umber', 0, (-.4, .1, .7), over=rivets(.52, 0))
PLATE = Skin('cinder', 0, (-.4, 0, .5, .84, .98), over=stained('rust', .22, 4, chipped))
CAP = Skin('cinder', 0, (-.35, .3, 2), over=stained('rust', .34, 5, rivets(1.05, -3.6)))  # a boiler's end on its shoulder, dark as the coal: nothing of it is as bright as its lamp
PROP = Skin('cocoa', 0, (-.2, .25, .7))
EDGE = Skin('cinder', 1, (-.3, .1, .45, .78))


def lamp(clay, j, i, size=4):
    """The miners' lamp: foot, cage, hood, hook. The flame stays upright however the lamp hangs."""
    clay.turn(j, [(-4, 0), (-4, 6.8), (-2.6, 8.4), (0, 8.4), (1.4, 7), (1.4, 0)], BAND.like(over=None))
    clay.turn(j, [(1, 6.2), (16, 6.2)], Skin('jet', 0, (.4, .8)))
    clay.turn(j, [(15.6, 6.4), (15.6, 9.2), (17, 9.6), (19, 8), (22, 5), (23.4, 4), (25.6, 3.8), (26.6, 0)], PLATE.like(over=None))
    clay.limb([j(0, 26, -3.4), j(0, 30, -3), j(0, 32, 0), j(0, 30, 3), j(0, 26, 3.4)], (1.1,) * 5, BAND.like(over=None))
    rows = [list('J' * 13) for _ in range(14)]
    if size:
        fire = flame(i, size, min(13, round(4 + size * 2.4)))
        y0, x0 = 14 - len(fire), 6 - len(fire[0]) // 2
        for y in range(14):
            for x in range(13):
                deep = fire[y - y0][x - x0] if y >= y0 and 0 <= x - x0 < len(fire[0]) else '.'
                rows[y][x] = deep if deep != '.' else 'x' if np.hypot((x - 6) / (size * .9 + 2.4), (y - 10) / (size + 3.4)) < 1 else 'J'
    for x in (0, 3, 9, 12):  # the wires of its cage
        for y in range(14):
            rows[y][x] = 'K' if rows[y][x] in '12345' else 'j'
    clay.face(j(0, 8.4, 0), [''.join(r) for r in rows], FIRE, near=13)


def pick(clay, at, aim, sharp=25, blunt=16, way=None):
    """The pick's head on the end of its haft: a point, a chisel, and the iron eye that holds them."""
    aim = unit(aim)
    way = unit(np.cross(aim, (0, 0, 1)) if way is None else way)
    at = np.asarray(at, float)
    clay.limb([at, at + way * sharp * .55 - aim * 1.2, at + way * sharp - aim * 8], (4, 3.2, .8), EDGE)
    clay.limb([at, at - way * blunt * .55 - aim * 1, at - way * blunt - aim * 5], (4, 3.4, 2.8), EDGE)
    clay.rock(Joint(at, along(at - aim, at + aim).r), (5, 5, 5), BAND.like(over=chipped), 5, .9)


HEAP = {'belly': ((-10, 6, 8), .3), 'chest': ((-13, 11, -5), -.4), 'brow': ((-16, 20, 2), .5), 'footR': ((-20, 4, 22), .4), 'footL': ((2, 4, -27), -.3), 'kneeR': ((4, 5, 17), 1), 'kneeL': ((7, 5, -17), -1),
        'armR': ((-12, 8, 20), 1), 'armL': ((-8, 9, -22), -1), 'foreL': ((-2, 6, -31), .8), 'fist': ((-14, 7, -33), 1.2), 'padR': ((-24, 9, 14), 1.3), 'padL': ((-24, 9, -22), -1.3)}


def warden(clay, away, anim, i, seam=1, heap=0, sharp=25, chips=(), lamp_at=None, size=4, trail=None, **p):
    g = giant(M, **p)
    if trail:
        clay.swoosh(g.arms[0].at, trail[0], g.arms[0].at, trail[1], trail[2], 'flame', (0, 3), 3)
    coal = COAL.like(over=embers(seam))

    def fall(name, j):
        if not heap:
            return j
        to, spin = HEAP[name]
        k = min(1, heap * (1 if name in ('chest', 'brow', 'padR', 'padL') else 1.3)) ** 2
        return Joint(mix(j.at, to, k), j.r @ Joint().to(0, 0, 0, roll=spin * k, pitch=-spin * .4 * k).r)
    clay.rock(fall('belly', g.waist.to(0, -2, 0)), (12, 9.5, 14), coal, 11, .78)
    if heap < .5:
        clay.turn(g.waist.to(0, -3, 0), [(-2.4, .96), (-2.4, 1), (2.4, 1), (2.4, .9)], BAND, squash=(12.8, 14.8))
    clay.rock(fall('chest', g.chest.to(-4, 5, 0)), (17, 16, 25), coal, 5, .8)
    clay.rock(fall('brow', g.chest.to(8, 20, 0, pitch=-.2)), (18, 6.6, 16), coal, 23, .82)
    if away and not heap and p.get('twist', 0) < .3:  # wound up, it turns its back from us
        clay.face(g.chest(-21, 6, 1), CHALK, {'w': C('plaster', 1)}, near=9)
    for n, k in ((0, 1), (1, -1)):
        leg, arm, name = g.legs[n], g.arms[n], 'RL'[n]
        clay.rock(fall('knee' + name, Joint(mix(leg.knee, leg.top, .3), g.root.r)), (8, 9, 8), coal, 41 + n, .78)
        clay.rock(fall('foot' + name, leg.foot.to(1.5, 0, 0)), (11, 5, 8.6), COAL, 31 + n, .86)
        clay.rock(fall('arm' + name, Joint(mix(arm.at, arm.elbow, .55), g.chest.r)), (8, 10.5, 8), coal, 61 + n, .76)
        pad = fall('pad' + name, g.chest.to(*(np.array(M['shoulder']) * (1, 1, k)), roll=.38 * k, yaw=.26).to(0, 2, 0))
        if n:  # on this side the gallery's props are still in it
            for f, s, long in ((-5, 3, 15), (2, -2, 9)):
                clay.limb([pad(f, 4, s), pad(f - long * .25, 4 + long, s - long * .2)], (2.8, 2.6), PROP)
            clay.rock(pad, (14, 10, 13), coal, 87, .8)
        else:
            clay.turn(pad, [(-6, 12), (-6, 14), (-1.5, 14), (-1.5, 12.8), (4, 11.6), (4, 7), (7, 6.4), (7, 0)], CAP, sides=6)
    right, left = g.arms
    aim = unit(right.hand - right.elbow)
    if heap < .5:
        clay.limb([right.elbow - aim * 4, right.hand + aim * 3], (3.2, 3.2), PROP)
        clay.turn(along(right.elbow, right.hand), [(-5, 0), (-5, 6.4), (3, 6), (5.5, 4.6), (5.5, 0)], BAND.like(over=rivets(.8, 0)), sides=8)
        pick(clay, right.hand, aim, sharp)
    else:
        clay.limb([(8, 2.5, 34), (-22, 2.5, 30)], (3, 3), PROP)
        pick(clay, (10, 4, 34), (.98, .1, .12), 20, 14, way=(-.2, .16, -1))
    clay.rock(fall('foreL', Joint(mix(left.elbow, left.hand, .4), along(left.elbow, left.hand).r)), (8.6, 11, 8.6), coal, 71, .78)
    if heap < .5:
        clay.turn(along(mix(left.elbow, left.hand, .62), left.hand), [(-2.6, 8), (-2.6, 9.6), (2.6, 9.6), (2.6, 8)], BAND)
    clay.rock(fall('fist', Joint(left.hand, along(left.elbow, left.hand).r)), (11, 10.5, 11), coal, 77, .82)
    lamp(clay, g.head.to(7, -11, 0) if lamp_at is None else Joint(lamp_at, Joint().to(0, 0, 0, roll=p.get('tilt', 0)).r), i, size)
    for f, u, s, r in chips:
        clay.rock(Joint((f, u, s)), (r, r, r), coal, int(f * 7 + u + 50), .76)
    return clay.paint()


M = dict(hip=22, hips=8, spine=23, neck=(14, 1, 0), shoulder=(-1, 8, 26), stance=14, ankle=4.8, leg=(11, 10.5), arm=(22, 22))


PACE = 13  # how far before its hips a foot is set down, and behind them it is lifted


def planted(i):
    """A foot at `i` of the walk's six: it goes back as fast as the Warden goes on, then swings through."""
    i = i % 6
    return (PACE - i * PACE / 1.5, 0) if i <= 3 else ((i - 4.5) * PACE / 1.5, np.sin(np.pi * (i - 3) / 3) * 7)


def warden_pose(anim, i):
    if anim == 'idle':
        u = (0, -1, -1.6, -.6)[i]
        return dict(hip=(0, u, 0), lean=.1, hands=((9, 16, 33), (11, 10, -30)), tilt=(0, .05, 0, -.05)[i])
    if anim == 'walk':
        w = step(i, 8, 6)
        return dict(hip=(0, (0, -2.4, .8)[w.beat], 1.8 * w.side), lean=(.14, .24, .16)[w.beat], roll=.07 * w.side, twist=-w.c * .2, feet=(planted(i), planted(i + 3)),
                    hands=((9 - 9 * w.c, 17 + abs(w.c) * 2, 33), (11 + 9 * w.c, 10 + (0, 0, 4)[w.beat], -30)), tilt=-.14 * w.side)
    if anim == 'windup':
        return [dict(hip=(-1, -4, 2), lean=.3, twist=.4, hands=((-16, 24, 34), (18, 14, -26)), seam=1),
                dict(hip=(-2, 1, 2), lean=-.12, twist=.42, hands=((-9, 78, 22), (24, 30, -24)), poles=((-.4, .3, 1), (-1, -.2, -.8)), seam=2, nod=.06, size=5),
                dict(hip=(-3, 2, 2), lean=-.22, twist=.46, hands=((-13, 82, 18), (26, 36, -24)), poles=((-.4, .3, 1), (-1, -.2, -.8)), seam=3, nod=.08, size=5)][i]
    if anim == 'attack':
        far = ((52, 16, -10, 2.8), (56, 24, 2, 2.4), (45, 21, 14, 2.6), (36, 10, 22, 2), (58, 9, -4, 2.2))
        hit = dict(hip=(7, -6, 1), lean=.5, twist=-.55, hands=((48, 13, 2), (-14, 26, -34)), feet=((-9, 0), (13, 0)), sharp=20, size=5)
        return [dict(hip=(3, 1, 0), lean=.12, twist=.1, hands=((20, 72, 20), (4, 26, -30)), seam=3, size=5, trail=((-.5, 1, .1), (.5, .85, 0), 43)),
                dict(hit, seam=3, chips=far, trail=((.35, 1, 0), (.95, -.55, 0), 49)),
                dict(hit, seam=2, chips=[(f * 1.1, u * .5, s * 1.15, r * .85) for f, u, s, r in far]),
                dict(hip=(3, -4, 0), lean=.3, twist=-.05, hands=((25, 20, 26), (6, 12, -29)), feet=((-3, 0), (4, 0)), seam=1)][i]
    if anim == 'hurt':
        return dict(hip=(-4, -1, 0), lean=-.24, twist=-.2, roll=.08, hands=((0, 26, 36), (2, 24, -35)), nod=.1, tilt=.25, seam=1, size=3)
    if anim == 'roar':
        return [dict(hip=(1, -6, 0), lean=.4, hands=((12, 16, 26), (14, 10, -24)), seam=1, size=3),
                dict(hip=(-2, 1, 0), lean=-.22, hands=((2, 48, 48), (6, 46, -44)), poles=((-.6, -1, .3), (-.6, -1, -.3)), seam=3, nod=.1, size=5),
                dict(hip=(-3, 2, 0), lean=-.27, hands=((0, 52, 47), (4, 50, -43)), poles=((-.6, -1, .3), (-.6, -1, -.3)), seam=3, nod=.14, size=5)][i]
    down = dict(hip=(0, -9, 0), lean=.5, hands=((18, 14, 26), (18, 8, -24)), seam=0)
    return [dict(hip=(-4, -2, 0), lean=-.2, twist=-.2, roll=.12, hands=((0, 24, 36), (4, 26, -35)), nod=.1, tilt=.3, seam=1, size=3),
            dict(down, lean=.42, feet=((-4, 0), (3, 0)), tilt=-.15, size=2.6),
            dict(down, heap=.45, lamp_at=(22, 22, 1), tilt=.4, size=2.6),
            dict(down, heap=.8, lamp_at=(28, 6, 4), tilt=-.18, size=2.6),
            dict(down, heap=1, lamp_at=(28, 4, 4), size=5),
            dict(down, heap=1, lamp_at=(28, 4, 4), size=0)][i]


if __name__ == '__main__':
    sheet('seam_warden', warden, warden_pose, foot=(59, 110), stride=PACE * 2 * np.cos(YAWS[0]) / 3)  # a step back from its middle, so that who fights it stands before its lamp

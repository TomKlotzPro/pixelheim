"""Ironheart: the boiler of the Kings' Armoury, that would not go out when the armoury did. Riveted plate gone brown, black iron limbs, a grate in its chest and all its fire behind it.
It lifts one foot and one stack roars; the floor pays for it. Beaten, it sits down, and is a cold stove again."""
from bosses_foundry import *

EYES = {'open': ['kkkkkkkkkkkk', 'k34kkkkk43kk', 'kkkkkkkkkkkk'], 'angry': ['kkkkkkkkkkkk', 'k455kkk554kk', 'kk34kkk43kkk'], 'shut': ['kkkkkkkkkkkk', 'k11kkkkk11kk', 'kkkkkkkkkkkk'], 'off': ['kkkkkkkkkkkk'] * 3}
EYES['ouch'] = ['kkkkkkkkkkkk', 'k2kkkkkkk2kk', 'kkkkkkkkkkkk']

BOILER = Skin('umber', 0, (-.38, .06, .56, .93), over=stained('tar', .2, 6, rivets(.4, -4, 11, 24)))
CAP = Skin('umber', 0, (-.38, .06, .56, .93), over=stained('tar', .16, 11, rivets(.6, 1)))
IRON = Skin('blackiron', 0, (-.4, 0, .5, .88))
BLOCK = Skin('blackiron', 0, (-.5, -.1, .4, .8), over=chipped)


def grate(heat):
    """The door in its chest, as rows: an arch of iron, three bars, and the coals. `heat`: 0 cold, 2 it breathes, 5 white."""
    rows = []
    for y in range(15):
        row = ''
        for x in range(13):
            out = np.hypot((x - 6) / 6.6, min(0, y - 6) / 6.6)
            if out > 1 or y == 14 and x in (0, 12):
                row += '.'
            elif out > .82 or y > 12 or x in (0, 12):
                row += 'I' if (x < 6 and y < 9) or y == 0 else 'i'
            elif x in (3, 6, 9) and heat < 4.5:
                row += 'K'
            else:
                tone = int(np.clip(heat * 1.25 - (12 - y) * (.62 - heat * .09) + (.5 if (x * 5 + y * 3) % 7 < 2 else 0), 0, 5))
                if heat > 4.5:  # wide open: one fire, white at its heart
                    tone = 5 - int(np.digitize(out + max(0, 8 - y) * .06, (.3, .5, .72)))
                row += 'K12345'[tone]
        rows.append(row)
    return rows


def ironheart(clay, away, anim, i, door=2, eyes='open', swell=1, jets=0, fell=0, **p):
    g = giant(M, **p)
    body = Joint(g.waist.at, g.chest.r)
    fat = (.95 * swell, 1.06 * swell)
    clay.turn(body, [(-9, 0), (-9, 10), (-7, 14.6), (-3, 18), (4, 19.6), (13, 19.2), (20, 17), (26, 13), (28, 12), (28, 0)], BOILER, squash=fat)
    clay.turn(body, [(-5.8, 16), (-5.8, 18), (-2.4, 19.4), (-2.4, 16)], IRON.like(over=rivets(.35, -4)), squash=fat)
    clay.turn(body, [(19, 14), (19, 18.6), (22.6, 17), (22.6, 14)], IRON.like(over=rivets(.4, 21)), squash=fat)
    for a in (-1.25, 1.45, 2.8):  # the straps that hold the plates
        out = np.array((np.cos(a) * fat[0], 0, np.sin(a) * fat[1]))
        clay.limb([body(*(out * 19.4 + (0, -3, 0))), body(*(out * 20.4 + (0, 6, 0))), body(*(out * 19 + (0, 15, 0))), body(*(out * 16.6 + (0, 21, 0)))], (1.6,) * 4, IRON)
    if not away:
        a = .3
        clay.face(body(19 * np.cos(a) * swell, 6, 20 * np.sin(a) * swell), grate(door), dict(FIRE, I=C('blackiron', 4), i=C('blackiron', 2)), near=9)
    else:
        clay.turn(body.to(-19 * swell, 8, 3, pitch=np.pi / 2), [(-2, 7), (0, 7), (1.6, 6), (1.6, 0)], IRON.like(over=rivets(.8, 1)))
    for k, high in ((1, 27), (-1, 17)):  # one stack whole, one broken short
        pipe = body.to(-10, 23, 9.5 * k, roll=.08 * k, pitch=.12)
        if fell and k > 0:  # it has come off, and lies where it rolled
            clay.turn(pipe, [(0, 5.2), (4, 4.8), (4, 3.4)], IRON)
            pipe = Joint((-14, 5.6, 40)) if fell > 1 else body.to(-20, 24, 24)
            pipe = along(pipe.at, pipe.at + np.array((-.2, .02, -.6) if away else (.95, .02, -.1)) if fell > 1 else pipe(-.6, .5, .6))
        clay.turn(pipe, [(0, 5.2), (high - 5, 4.6), (high - 5, 6.2), (high, 6.4), (high, 4.8)] if k > 0 else [(0, 5.2), (high, 4.7), (high, 3.6)], IRON)
        clay.turn(pipe, [(7, 4.8), (7, 5.9), (10, 5.8), (10, 4.8)], CAP.like(over=None))
        clay.turn(pipe, [(high - .6, 4.8), (high - .6, 0)], Skin('jet', 0, (2,)) if door < 3 else Lit('flame', 1, (.6,)))
        if jets:
            fire = flame(i + (k > 0) * 2, 4 + jets * .7, 9 + 5 * jets)
            clay.face(pipe(0, high - 1, 0), fire, FIRE, near=9, mid=(len(fire[0]) // 2, len(fire) - 1))
    head = Joint(g.chest(*M['neck']), g.head.r)
    clay.turn(head, [(-5, 0), (-5, 9), (-2, 10.4), (2.4, 10.2), (6, 8.4), (9, 4), (9.8, 0)], IRON.like(steps=(-.4, 0, .45, .8)), sides=10)
    clay.limb([head(4, 3.4, 10), head(11.6, 3.6, 0), head(4, 3.4, -10)], (1.3, 1.7, 1.3), CAP.like(over=None))
    if not away:
        clay.face(head(9, .2, 0), EYES[eyes], FIRE, near=9, mid=(6, 1))
    for n, k in ((0, 1), (1, -1)):
        leg, arm = g.legs[n], g.arms[n]
        clay.limb([leg.top, leg.knee], (7, 6.4), IRON)
        clay.turn(along(leg.knee - (0, 5, 0), leg.knee + (0, 4, 0)), [(0, 5), (2, 7.2), (6, 6.8), (9, 4)], CAP, sides=8)
        clay.turn(along(leg.foot.at + (0, 1, 0), leg.knee), [(-1, 7), (7, 6)], IRON, sides=8)
        clay.rock(leg.foot.to(2.5, -.4, 0), (10.4, 4.6, 8), BLOCK, 31 + n, .9)
        clay.pauldron(shoulder(g, n, k), 10.8, CAP, IRON, 2, sides=8)
        clay.limb([arm.at, arm.elbow], (5, 5), IRON)
        clay.ball(Joint(arm.elbow), (5.4, 5.4, 5.4), IRON)
        fore = along(arm.elbow, arm.hand)
        clay.turn(fore, [(1, 0), (1, 6), (4, 8), (12, 9), (15, 9), (15, 0)], CAP.like(over=stained('tar', .16, 15, rivets(.5, 13))), sides=10)
        fist = fore.to(0, np.linalg.norm(arm.hand - arm.elbow) + 1.5, 0)
        clay.rock(fist, (9.6, 7.8, 9.6), BLOCK, 77 + n, .93)
        clay.turn(fist, [(-2, 9.6), (-2, 11), (1.4, 11), (1.4, 9.6)], CAP.like(over=None), sides=4)
    return clay.paint()


M = dict(hip=17, hips=9, spine=20, neck=(6, 13, 0), shoulder=(2, 6, 22), stance=13, ankle=4.6, leg=(8.5, 8), arm=(17, 18))


def ironheart_pose(anim, i):
    rest = ((8, 15, 32), (8, 15, -32))
    if anim == 'idle':
        u = (0, -.8, -1, -.4)[i]
        return dict(hip=(0, u, 0), hands=[(f, h + u, s) for f, h, s in rest], swell=(1, 1.02, 1.04, 1.01)[i], door=(2, 2, 2.6, 2)[i])
    if anim == 'walk':
        w = step(i, 8, 7)
        return dict(hip=(0, (0, -2.4, 1)[w.beat], 2.4 * w.side), lean=(.05, .14, .06)[w.beat], roll=.12 * w.side, twist=-w.c * .2, feet=w.feet,
                    hands=((8 - 9 * w.c, 16 + abs(w.c) * 2, 32), (8 + 9 * w.c, 16 + abs(w.c) * 2, -32)))
    if anim == 'windup':
        up = ((-.4, .2, 1), (-.4, .2, -1))
        return [dict(hip=(0, -5, -2), lean=.2, hands=((14, 16, 26), (14, 16, -26)), door=2, eyes='angry'),
                dict(hip=(0, 0, -8), lean=-.06, roll=-.3, feet=((9, 20, 9), (0, 0, 1)), knees=((1, .2, 1.2), (1, 0, -.4)), hands=((2, 52, 38), (2, 34, -44)), poles=up, door=3.4, eyes='angry', swell=1.05, jets=1),
                dict(hip=(0, 1, -9), lean=-.1, roll=-.36, feet=((9, 25, 11), (0, 0, 1)), knees=((1, .2, 1.2), (1, 0, -.4)), hands=((0, 58, 38), (0, 38, -46)), poles=up, door=3.4, eyes='angry', swell=1.08, jets=2)][i]
    if anim == 'attack':
        return [dict(hip=(1, 1, -4), lean=.1, roll=-.15, feet=((13, 13, 9), (0, 0, 1)), hands=((8, 48, 38), (6, 34, -42)), door=5, eyes='angry', jets=2),
                dict(hip=(3, -7, 2), lean=.3, feet=((12, 0, 6), (-2, 0, 3)), hands=((22, 12, 32), (20, 13, -30)), door=5, eyes='angry'),
                dict(hip=(3, -7, 2), lean=.3, feet=((12, 0, 6), (-2, 0, 3)), hands=((22, 12, 32), (20, 13, -30)), door=5, eyes='angry'),
                dict(hip=(1, -3, 1), lean=.15, feet=((8, 0, 3), (0, 0, 1)), hands=((14, 14, 32), (13, 14, -31)), door=3.4, eyes='open')][i]
    if anim == 'hurt':
        return dict(hip=(-4, -1, 0), lean=-.25, roll=.06, hands=((2, 24, 36), (4, 26, -34)), door=1, eyes='ouch')
    if anim == 'roar':
        return [dict(hip=(1, -5, 0), lean=.3, hands=((16, 16, 24), (16, 16, -24)), door=1, eyes='angry', swell=.97),
                dict(hip=(-2, 1, 0), lean=-.22, hands=((4, 44, 46), (6, 44, -44)), poles=((-.4, -1, .5), (-.4, -1, -.5)), door=5, eyes='angry', swell=1.08, jets=2),
                dict(hip=(-2, 2, 0), lean=-.26, hands=((2, 48, 45), (4, 48, -43)), poles=((-.4, -1, .5), (-.4, -1, -.5)), door=5, eyes='angry', swell=1.1, jets=3)][i]
    sat = dict(hip=(-8, -10, 0), feet=((15, 1, 3, .5), (15, 1, 3, .5)), knees=((.3, 1, .5), (.3, 1, -.5)))
    return [dict(hip=(-4, -1, 0), lean=-.25, roll=.12, hands=((2, 26, 36), (4, 30, -34)), door=1, eyes='ouch'),
            dict(hip=(0, -6, 0), lean=.3, hands=((14, 12, 28), (16, 14, -26)), feet=((4, 0), (-3, 0)), door=1, eyes='ouch'),
            dict(sat, lean=-.2, roll=-.06, hands=((6, 20, 36), (8, 22, -34)), door=1, eyes='ouch', fell=1),
            dict(sat, lean=.1, roll=-.12, hands=((8, 9, 29), (10, 8, -31)), door=1, eyes='shut', fell=2),
            dict(sat, lean=.2, roll=-.15, hands=((8, 9, 28), (10, 7, -32)), door=0, eyes='shut', nod=-.2, fell=2),
            dict(sat, lean=.24, roll=-.17, hands=((8, 9, 28), (10, 7, -32)), door=0, eyes='off', nod=-.34, tilt=-.12, fell=2)][i]


if __name__ == '__main__':
    sheet('ironheart', ironheart, ironheart_pose)

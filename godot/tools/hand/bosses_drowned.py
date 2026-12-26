"""The Drowned Knight: the bog has kept him a hundred years. His helm is still full of it, and it runs out by the slit under two green lights;
rust and moss have eaten the plates, the weeds hang from him like a mantle, and one lily has budded on his shoulder. The bog follows his sword."""
from bosses_foundry import *

G = lambda a: (C('fel', a), C('fel', a))
KEY = {'s': C('tar', 4), 'm': C('tar', 3), 'd': C('tar', 2), 'D': C('tar', 1), 'r': C('rust', 2), 'q': C('rust', 1), 'k': INK, 'e': G(2), 'E': G(3), 'f': G(1),
       'b': C('peat', 1), 'c': C('peat', 3), 'C': C('peat', 5), 'p': C('petal', 3), 'P': C('petal', 4), 'g': C('moss', 3), 'h': C('moss', 2)}
FRONT = ['.mssssssrmmmd.', 'kkkkkkkksmkkkk', '%s', 'kkkkkkkksmkkkk', '.mdDDDDDsmDDd.', '.mmmmmmmsrmmd.', '.mkmkmkmsrmkd.', '.mmmmmmmsrmmd.', '..mkmkmmsmkd..', '..mmmmmmsqmd..', '...mkmkmsmkd..', '....mmmmsmd...']
EYES = {'open': 'kkkeekkksmkeek', 'wide': 'kkeEEekksmeEEk', 'dim': 'kkkffkkksmkffk', 'dark': 'kkkkkkkksmkkkk'}
SHELLS = ['..bc...', '.bcCb..', 'bcCbbc.', '.bbbcCb', '..bbbb.']
BUD = ['..P..', '.pPp.', '.PpP.', '..p..', '.ghg.']

IRON = Skin('tar', 0, (-.34, .04, .46, .82, .97), over=stained('rust', .24, 3))
PLATE = IRON.like(over=stained('moss', .2, 12, stained('rust', .22, 8)))
TRIM = Skin('rust', 0, (-.2, .3, .8))
LINEN = Skin('peat', 1, (-.3, .2, .62), over=lambda clay, cel, m, v: cel.fill(m & (clay.ly > .62 + .1 * np.sin(clay.lx * 17)), 'moss', 1 + (v > .3)))
MAIL = Skin('soot', 0, (-.2, .35, .85), over=lambda clay, cel, m, v: cel.shade(m & (np.mod(clay.ly, 3) < 1.1), -1))
WEED = Skin('moss', 0, (-.2, .25, .62, .92), group='weed')
SWORD = Skin('tar', 2, (.2, .7), over=stained('rust', .34, 21))


def pour(cel, x, y, long, i, wide=1):
    """Water running out: its lights go down it, and it breaks where it lands."""
    for k in range(int(long)):
        for w in range(wide):
            t = (k + w * 2 - i * 3) % 7
            if k > long * .75 and t in (1, 2):
                continue
            cel.dot(x + w, y + k, C('water', 5 if t == 0 or (w == 0 and t < 4) else 4 if w < wide - 1 or t < 3 else 3))
    for dx, dy in ((-3, -1), (wide + 1, -2), (-1, 0), (wide, 0)) if i % 2 else ((-2, -2), (wide, -1), (0, 0), (wide + 2, -1)):
        cel.dot(x + dx, y + int(long) + dy, C('water', 5))


def tabard(g, sway, out):
    """The strip of linen that hangs from his belt, its hem in rags and green."""
    a, b = g.hips(11, 1, 6), g.hips(11, 1, -6)

    def f(x, t):
        p = a + (b - a) * x[..., None] + np.stack([(2 + out) * np.sin(t * 1.5) + np.sin(x * 9 + sway) * .9 * t, -17 * t, sway * t * t], -1)
        return p, t < 1 - .16 * np.abs(np.sin(x * 8 + .6))
    return f


def knight(clay, away, anim, i, face='open', aim=(0, -1, 0), edge=(0, 0, 1), wet=1, wave=0, trail=None, drip=0, point=0, out=0, **p):
    g = giant(M, **p)
    for n, k in ((0, 1), (1, -1)):
        leg = g.legs[n]
        clay.limb([leg.top, leg.knee], (6.2, 5.4), MAIL)
        clay.turn(along(leg.foot.at, leg.knee), [(0, 4.6), (4, 4.8), (9, 6), (11, 5.4)], IRON, sides=8)
        clay.turn(along(leg.knee - (0, 4, 0), leg.knee + (0, 4, 0)), [(0, 4.4), (2, 6.4), (6, 6), (9, 3.6)], PLATE, sides=6)
        clay.rock(leg.foot.to(2.6, -1, 0), (8.4, 3.8, 5.2), IRON, 31 + n, .86)
    clay.turn(g.hips, [(-12, 0), (-12, 13.6), (-4, 12), (3, 10)], MAIL, squash=(.9, 1))
    for a in (-1.2, 1.2):
        clay.turn(g.hips.to(9 * np.cos(a), -1, 11 * np.sin(a), pitch=-.1), [(-10, 2), (-8, 5.6), (2, 5), (2, 0)], PLATE, squash=(.6, 1), sides=6)
    if not away:
        clay.cloth(tabard(g, np.sin(wave * 1.57) * 1.2, out), LINEN)
    clay.turn(g.waist, [(-3, 9.8), (3, 11.6), (9, 15), (14, 16.4), (19, 14), (23, 8), (23, 0)], IRON, squash=(.84, 1), sides=10)
    clay.turn(g.waist, [(-4, 9), (-4, 11.4), (-1, 11.4), (-1, 9)], TRIM, squash=(.88, 1))
    for n, k in ((0, 1), (1, -1)):
        arm = g.arms[n]
        clay.limb([arm.at, arm.elbow], (5.6, 5), MAIL)
        clay.turn(along(arm.elbow, arm.hand), [(-4, 3), (-1, 6.2), (3, 6), (10, 4.6), (15, 4.4), (15, 0)], IRON, sides=8)
        clay.rock(Joint(arm.hand), (4.8, 5, 4.8), IRON, 51 + n, .84)
        if n and point:
            way = unit(arm.hand - arm.elbow)
            clay.limb([arm.hand, arm.hand + way * 9], (2, 1.4), IRON.like(over=None))
        pad = shoulder(g, n, k)
        clay.pauldron(pad, 11.4, PLATE, lames=3)
        if n:
            clay.face(pad(3, 2, 9 * k), SHELLS, KEY, near=9)
            clay.face(pad(0, 9.5, 0), BUD, KEY, near=20)
    if away and anim == 'walk':  # it drags straight behind him
        aim = (-.93, -.2, -.25)
    hand, aim = g.arms[0].hand, g.root.r @ unit(aim)
    way = unit(np.cross(np.cross(aim, g.root.r @ np.array(edge, float)), aim))
    if trail:
        clay.swoosh(trail[0], trail[1], hand, aim, 48, 'water', (2, 5))
    clay.blade(hand + aim * 4, hand + aim * 48, way, 3.8, SWORD, blunt=2, ground=True)
    clay.limb([hand - way * 8.5 + aim * 2, hand + aim * 3, hand + way * 8.5 + aim * 2], (1.8, 1.9, 1.8), TRIM)
    clay.limb([hand - aim * 8, hand], (1.7, 1.7), Skin('cocoa', 0, (.3, 2)))
    clay.ball(Joint(hand - aim * 9), (2.6, 2.6, 2.6), TRIM)
    head = g.head
    clay.turn(head, [(-7, 7), (-6, 8.2), (0, 8.6), (6, 8.9), (7.4, 8.4), (12, 7.2), (14.6, 4.6), (15.2, 0)], IRON, squash=(1.05, 1), sides=12)
    if not away:
        clay.face(head(8.6, 1.4, 0), [EYES[face] if r == '%s' else r for r in FRONT], KEY, near=8, mid=(7, 5))
    for n, (s, long, far) in enumerate(((-9, 27, 3), (-5, 36, 7), (-1, 31, 9), (3, 38, 8), (7, 29, 5), (11, 33, 1))):
        sway = np.sin(wave * 1.57 + n * 1.3) * 2
        clay.limb([head(-1, 14, s * .5), head(-8, 12.5, s * .9) + (0, 0, sway * .2), head(-11 - far * .3, 2, s * 1.4) + (0, 0, sway * .6), head(-11 - far * .5, 12 - long * .75, s * 1.7) + (0, 0, sway), head(-10 - far * .6, 12 - long, s * 1.8) + (0, 0, sway * 1.4)],
                  (1.6, 2.6, 2.7, 2.1, .6), WEED)
    lock = np.sin(wave * 1.57 + 1)
    clay.limb([head(1, 14.6, 4), head(4, 8, 9), head(4, -3, 10.4) + (0, 0, lock * .6), head(3, -15, 11) + (0, 0, lock * 1.4)], (1.2, 1.8, 1.6, .6), WEED)
    cel = clay.paint()
    if wet and not away:
        x, y, _ = clay.see(head(8.6, 1.4, 0))
        x, y = round(x), round(y)
        for dx, long, wide in ((-4, 9, 1), (3, 7, 1)) if wet == 1 else ((-6, 24, 2), (-2, 30, 3), (3, 25, 2), (5, 14, 1)):
            pour(cel, x + dx, y - 1, long, i, wide)
    if drip:
        for k in (14, 24, 33, 42, 47):
            x, y, _ = clay.see(hand + aim * k)
            if (k + i) % 3:
                pour(cel, round(x), round(y) + 2, 3 + (k * 7 + i * 5) % 8, i)
    return cel


M = dict(hip=22, hips=7, spine=21, neck=(6, 11, 0), shoulder=(-1, 6, 19.5), stance=10.5, ankle=4.6, leg=(10.5, 10), arm=(16, 16))


def knight_pose(anim, i):
    if anim == 'idle':
        u = (0, -1, -1.4, -.5)[i]
        return dict(hip=(0, u, .6), lean=.12, roll=.05, hands=((9, 36, 34), (12, 20 + u, -24)), poles=((-1, -.4, .5), (-1, -.2, -.8)), aim=(.02, -1, .04), wave=i)
    if anim == 'walk':
        w = step(i, 8, 5)
        return dict(hip=(0, (0, -2.4, .8)[w.beat], 1.8 * w.side), lean=(.16, .28, .18)[w.beat], roll=.09 * w.side, twist=.2 - w.c * .1, feet=w.feet, hands=((-8, 21, 26), (12 + 7 * w.c, 22, -22)),
                    aim=(-.9, -.34, .2), wave=i * .67, out=2 * abs(w.c))
    if anim == 'windup':
        up = ((-.5, .3, 1), (-1, -.2, -.8))
        return [dict(hip=(-1, -4, 2), lean=.2, twist=.4, hands=((-10, 34, 28), (18, 36, -16)), aim=(-.8, .35, .25), wave=1, face='wide'),
                dict(hip=(-2, -1, 2), lean=-.1, twist=.5, hands=((-8, 66, 24), (27, 46, -18)), poles=up, aim=(-.5, .75, .5), edge=(1, 0, 0), feet=((-6, 0), (7, 0)), wave=2, face='wide', drip=1, point=1, wet=2),
                dict(hip=(-3, -1, 2), lean=-.16, twist=.55, hands=((-11, 68, 25), (28, 47, -18)), poles=up, aim=(-.62, .68, .5), edge=(1, 0, 0), feet=((-6, 0), (7, 0)), wave=3, face='wide', drip=1, point=1, wet=2)][i]
    if anim == 'attack':
        first = ((8, 48, 24), (.41, .5, .7))
        return [dict(hip=(2, -3, 1), lean=.15, twist=.15, hands=((8, 48, 24), (18, 34, -20)), aim=first[1], edge=(1, 0, 0), feet=((-5, 0), (10, 0)), wave=1, face='wide', drip=1, trail=((-8, 66, 25), (-.55, .75, .3))),
                dict(hip=(6, -7, -1), lean=.32, twist=-.25, hands=((30, 25, 4), (0, 30, -24)), aim=(.9, -.22, -.15), edge=(0, 1, 0), feet=((-7, 0), (13, 0)), wave=2, face='wide', drip=1, trail=first, out=4),
                dict(hip=(6, -7, -2), lean=.32, twist=-.45, hands=((24, 22, -12), (-6, 28, -24)), aim=(.1, -.1, -.9), edge=(0, 1, 0), feet=((-7, 0), (13, 0)), wave=3, face='wide', drip=1, out=2),
                dict(hip=(3, -4, 0), lean=.2, twist=-.1, hands=((15, 28, 14), (12, 26, -20)), aim=(.35, -.55, -.1), edge=(0, 1, 0), feet=((-3, 0), (6, 0)), wave=4)][i]
    if anim == 'hurt':
        return dict(hip=(-3, -2, 0), lean=-.2, twist=-.2, roll=.08, hands=((-4, 24, 30), (8, 34, -24)), aim=(.2, -.8, .3), wave=2, face='dim', wet=2)
    if anim == 'roar':
        return [dict(hip=(0, -5, 0), lean=.35, hands=((12, 24, 22), (14, 26, -20)), aim=(.3, -.7, .4), wave=1, face='dim'),
                dict(hip=(-1, 0, 0), lean=-.2, hands=((2, 58, 34), (6, 42, -36)), poles=((-.5, -.6, .8), (-.5, -.6, -.8)), aim=(-.1, .9, .45), edge=(1, 0, 0), wave=2, face='wide', wet=2, drip=1, nod=.15),
                dict(hip=(-2, .6, 0), lean=-.24, hands=((1, 60, 34), (4, 45, -36)), poles=((-.5, -.6, .8), (-.5, -.6, -.8)), aim=(-.15, .9, .48), edge=(1, 0, 0), wave=3, face='wide', wet=2, drip=1, nod=.2)][i]
    kneel = dict(feet=((-12, 0, 0, -.9), (9, 0)), knees=((.6, -1, .1), (1, .2, -.2)), wave=3)
    return [dict(hip=(-3, -2, 0), lean=-.2, twist=-.1, roll=.12, hands=((-4, 24, 30), (8, 36, -24)), aim=(.2, -.8, .3), wave=2, face='dim', wet=2),
            dict(kneel, hip=(0, -11, 0), lean=.2, hands=((24, 33, 0), (24, 36, -5)), face='open', wet=2),
            dict(kneel, hip=(1, -12, 0), lean=.3, hands=((24, 30, 0), (24, 33, -5)), face='dim', wet=1, nod=-.15),
            dict(kneel, hip=(1, -12, 0), lean=.36, hands=((24, 28, 0), (24, 31, -5)), face='dim', wet=1, nod=-.25),
            dict(kneel, hip=(1, -12, 0), lean=.4, hands=((24, 27, 0), (24, 30, -5)), face='dark', wet=0, nod=-.3),
            dict(kneel, hip=(1, -12, 0), lean=.4, hands=((24, 27, 0), (24, 30, -5)), face='dark', wet=0, nod=-.3)][i]


if __name__ == '__main__':
    sheet('drowned_knight', knight, knight_pose)

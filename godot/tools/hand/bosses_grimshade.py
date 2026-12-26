"""Grimshade: the dark of the deep vault, in the cloak of the one who kept it. The kings taxed the miners in lamps; it has put out every one, and wears them on its chain.
It is a stooped cloak with two cold points in the hood, and arms too long. It opens, and there is nobody inside, only the light it has eaten; beaten, the cloak falls empty, and the lamps burn again."""
from bosses_foundry import *

E = lambda a: (C('umbra', a), C('umbra', a))
F = lambda a: (C('flame', a), C('flame', a))
KEY = {'k': INK, 'e': E(1), 'E': E(3), 'W': E(4), 'g': C('gilt', 2), 'G': C('gilt', 1), 'o': C('gilt', 0), '1': C('jet', 0), '2': C('jet', 1), '3': C('jet', 3)}
ALIGHT = dict(KEY, **{'g': C('gilt', 3), 'G': C('gilt', 2), 'o': C('gilt', 1), '1': F(1), '2': F(2), '3': F(4)})
LAMP = ['....g....', '...gkok..', '...gkok..', '..kgGok..', '.kgGGook.', 'kgGGGoook', '.k11o11k.', '.k13o21k.', '.k13o21k.', '.k12o11k.', 'kgGGGoook', '.kGGoook.', '..kkkkk..']
EYES = {'watch': ['WE.....', 'eWE..Ee', '.ee..E.'], 'fierce': ['WW....E', 'EWWE.WE', '.EWE.W.', '..e....'], 'dim': ['.......', 'eEe..ee'], 'wide': ['EWE..WE', 'WWW..WW', 'EWE..WE']}

CLOAK = Skin('jet', 0, (-.42, .0, .42, .84), group='cloak')
HOOD = CLOAK.like(group='hood', over=lambda clay, cel, m, v: cel.fill(m & (np.abs(clay.lx - .5) > .475), 'gilt', np.where(v > .1, 1, 0)))  # a worn gold thread along its edge
WITHIN = Skin('jet', 0, (9,))
ROBE = Skin('gloom', 0, (-.1, .5), group='robe')
SHADE = Skin('gloom', 1, (-.1, .45, .85))
NAIL = Lit('umbra', 1, (0, .6))
CORE = Lit('umbra', 1, (9,), over=lambda clay, cel, m, v: cel.fill(m, 'umbra', 4.6 - np.abs(clay.lx) / 1.9))
CHAIN = Skin('gilt', 0, (9,), over=lambda clay, cel, m, v: cel.shade(m & (np.mod(clay.ly, 3.4) < 1.7), 1))


def tri(x):
    """Pleats: straight up and down between -1 and 1."""
    return 4 * np.abs(np.mod(x, 1) - .5) - 1


def torn(a, seed):
    """How far down a hem goes, 0..1, at `a` along it: short tears, and a few long ones."""
    return 1 - .07 * (1 + tri(a * 23 + seed)) - .22 * np.abs(np.sin(a * 11.3 + seed * 2)) ** 4


def ring(centre, r, u, flat, phase, pleats, deep, seed, slit=None):
    """Cloth that goes all round: where its middle is, how wide and how high it is at each `t`. `slit`: half of what is open in front, at each `t`."""
    def f(a, t):
        b = (2 * a - 1) * (np.pi - (slit(t) if slit else 0))
        wide = r(t) * (1 + deep * t * tri(pleats * (a + .05 * np.sin(a * 9)) + phase))
        c = centre(t)
        return c + np.stack([-np.cos(b) * wide * flat, u(a, t), np.sin(b) * wide], -1), t < torn(a, seed)
    return f


def drape(g, long, phase, blow, flare, trail):
    """The cloak: it hangs from the wrists, the elbows and the shoulders; what is too long for its height trails behind on the ground."""
    ka, right, left = np.array([0, .15, .33, .45, .55, .67, .85, 1]), g.arms[0], g.arms[1]
    pts = np.array([mix(left.elbow, left.hand, .8), left.elbow, left.at + g.chest.r @ (0, 4, 0), g.chest.at + (-13, 9, -4), g.chest.at + (-13, 9, 4), right.at + g.chest.r @ (0, 4, 0), right.elbow, mix(right.elbow, right.hand, .8)])
    down = np.array([.42, .68, .95, 1, 1, .95, .68, .42]) * long

    def f(a, t):
        top = np.stack([np.interp(a, ka, pts[:, k]) for k in range(3)], -1)
        d = np.interp(a, ka, down) * t
        u = top[..., 1] - d
        over = np.maximum(0, 1.2 - u)
        fold = tri(a * 7 + .3 * np.sin(a * 13) + phase) * 2.6 * np.minimum(1, t * 1.6)
        return np.stack([top[..., 0] - 14 * t - blow * t ** 1.6 - trail * .7 * t ** 2 - over * .8 + fold, np.maximum(u, 1.2 + fold * .3), top[..., 2] + fold * .5 * np.sign(.5 - a) + flare * (2 * a - 1) * t], -1), t < torn(a, 1)
    return f


def sleeve(clay, arm, n):
    """The upper arm is bone under cloth; from the elbow the cloth hangs open, and lower the longer it gets."""
    clay.limb([arm.at, arm.elbow], (6.4, 4), CLOAK.like(group='sleeve%d' % n))
    j = along(arm.elbow, arm.hand)

    def f(a, t):
        b, r = (2 * a - 1) * np.pi, np.interp(t, [0, .3, 1], [3.6, 4.6, 7.4]) * (1 + .1 * t * tri(a * 6 + n * .4))
        out = np.stack([np.cos(b) * r, 0 * r, np.sin(b) * r], -1) @ j.r.T
        out[..., 1] = out[..., 1] - 1.3 * t ** 2 * np.maximum(0, -out[..., 1]) - 2 * t ** 2
        return arm.elbow + (arm.hand - arm.elbow) * (t * .74 - .08)[..., None] + out, t < torn(a, 4 + n)
    clay.cloth(f, CLOAK.like(group='sleeve%d' % n), 110)


def lining(clay, at, light):
    """The cloak's inside, and how far what is in there lights it."""
    x, y, _ = clay.see(at)

    def over(clay, cel, m, v):
        far = np.hypot(clay.x - x, (clay.y - y) * .8) - 8 * v
        for tone, r in enumerate((1, .7, .42)):
            cel.fill(m & (far < light * r), 'umbra', tone)
    return Skin('gloom', 0, (0, .6), over=over)


def hood(clay, head, eyes, away, sway=0, tail=((-10, 15, 0), (-15, 6, 0), (-15.6, -6, 0))):
    slit = lambda t: np.interp(t, [0, .1, .28, .6, 1], [0, 0, .7, .95, .75])

    def f(a, t):
        b = (2 * a - 1) * (np.pi - slit(t))
        r = np.interp(t, [0, .08, .2, .42, .7, 1], [.3, 3, 6.4, 9, 9.6, 8.6])
        jut = 4 * np.clip((np.abs(2 * a - 1) - .6) / .4, 0, 1) ** 1.5 * np.interp(t, [0, .3, 1], [.2, 1, .5])
        p = np.stack([-np.cos(b) * r * 1.05 + jut + np.interp(t, [0, .2, .5, 1], [-5, -1.5, 0, -1]), np.interp(t, [0, .2, .42, .7, 1], [17, 12.6, 6, -2, -10]), np.sin(b) * r], -1)
        return head.at + p @ head.r.T, t <= 1
    clay.cloth(f, HOOD, 130, lining=WITHIN)
    clay.ball(head.to(-1.5, -4, 0), (7.4, 9, 7.6), WITHIN)
    clay.limb([head(-4, 16.4, 0)] + [head(*p) + (0, 0, sway * k) for p, k in zip(tail, (.3, .7, 1))], (1.8, 2.4, 1.9, .5), CLOAK.like(group='hood'))
    if not away:
        clay.face(head(6, .6, -2.4), EYES[eyes], KEY, near=2)


def hand(clay, at, aim, across, spread=.5, curl=.3, nails=False):
    """Four fingers and a thumb, each longer than it should be. `across`: from the thumb's side to the little finger's."""
    aim, across = unit(aim), unit(across)
    palm = np.cross(across, aim)
    clay.ball(Joint(at + aim * 1.5), (3.3, 3.3, 3.3), SHADE)
    for x, long in ((-1.6, 8), (-.85, 12), (-.1, 14), (.65, 13), (1.4, 10)):
        way = unit(aim + across * x * spread)
        base = at + aim * (2.6 if x > -1 else 0) + across * x * 2.3
        knuckle = base + way * long * .5
        tip = knuckle + unit(way + palm * curl) * long * .6
        clay.limb([base, knuckle, tip], (1.5, 1.4, .8), SHADE)
        if nails:
            clay.limb([mix(knuckle, tip, .45), tip + unit(tip - knuckle) * 1.6], (1.25, .5), NAIL)


def heap(clay, away, high, lamps):
    """The cloak, with nobody in it any more, and the lamps that were on its chain."""
    def f(a, t):
        b, r = (2 * a - 1) * np.pi, 33 * t ** .8 * (1 + .12 * t * tri(9 * a + .2 * np.sin(9 * a)))
        fold = np.maximum(0, tri(6 * a + t * .8)) * 5 * t * (1 - t) * 2.4
        return np.stack([-np.cos(b) * r * .8 - 4 * t, 1 + high * (1 - t ** 1.2) + fold, np.sin(b) * r], -1), t < torn(a, 3)
    clay.cloth(f, CLOAK, 220)
    hood(clay, Joint((10, high * .5 + 5, 2)).to(0, 0, 0, pitch=.35, roll=1.15), 'dim', True, 0, ((-9, 15, 0), (-14, 9, 0), (-15, 0, 0)))
    if lamps is not None:
        for n, (f0, side) in enumerate(((8, -29), (22, 15), (26, -3))):  # the first to burn is the one that is seen from both sides
            clay.face((f0, 0, side * (-1 if away else 1)), LAMP, ALIGHT if n < lamps else KEY, near=16, mid=(4, 11))


def grimshade(clay, away, anim, i, eyes='watch', phase=0, blow=0, flare=0, trail=0, sway=0, light=0, slit=0, long=66, lift=0, nails=False, spread=.6, curl=.3, hands=None, poles=((-1, -.1, .7), (-1, -.1, -.7)),
              aims=((.3, -1, .1), (.3, -1, -.1)), across=((.6, 0, .8), (.6, 0, -.8)), rake=None, floor=(0, 0), low=0, left=None, high=11, **p):
    if left is not None:
        heap(clay, away, high, left)
        return clay.paint()
    if away:  # seen from behind, its arms change places, so that what they do stays as clear
        hands, poles, aims, across = ([np.array(v[k]) * (1, 1, -1) for k in (1, 0)] for v in (hands, poles, aims, across))
    g = giant(M, hands=hands, poles=poles, **p)
    neck, floor = g.chest(-2, 4, 0), np.array((floor[0], 0, floor[1]), float)
    clay.cloth(drape(g, long, phase, blow, flare, trail), CLOAK, 260, lining=lining(clay, g.chest(0, -8, 0), light))
    centre = lambda t: neck * (1, 0, 1) * (1 - t[..., None]) + floor * t[..., None] + np.stack([-trail * t ** 2, 0 * t, sway * t ** 2], -1)
    if slit:
        clay.limb([neck, mix(neck, floor, .4), floor + (0, 14, 0)], (4, 7, 2), CORE)
    clay.cloth(ring(centre, lambda t: np.interp(t, [0, .2, .55, .8, 1], [8, 12, 13, 15.5, 20]), lambda a, t: neck[1] * (1 - t) + low + .8, .84, phase, 9, .13, 2,
                    (lambda t: slit * np.interp(t, [0, .06, .3, .8, 1], [0, 0, 1, .55, .3])) if slit else None), ROBE, 230, lining=ROBE)
    for n in (0, 1):
        arm = g.arms[n]
        clay.limb([arm.elbow, arm.hand], (2.6, 2.1), SHADE)
        sleeve(clay, arm, n)
        hand(clay, arm.hand, aims[n], across[n], spread, curl, nails)
    if rake:  # the marks of three claws, about the shoulder that threw them
        arm = g.arms[1 if away else 0]
        begun = unit(np.array(rake) * (1, 1, -1 if away else 1) - arm.at)
        for far in (42, 47, 52):
            clay.swoosh(arm.at, begun, arm.at, unit(arm.hand - arm.at) + unit(aims[1 if away else 0]) * .25, far, 'umbra', (1, 3), 2.4, .5)

    def cape(a, t):
        b = (2 * a - 1) * np.pi
        r = np.interp(t, [0, .12, .4, 1], [5, 11, 17.5, 21]) * (1 + .1 * t * tri(a * 9 + .4 * np.sin(a * 9)))
        blade = np.abs(np.sin(b)) ** 3  # two shoulder blades under it
        u = np.interp(t, [0, .12, .4, 1], [9, 9.5, 4, -13]) + (2.5 + lift * 6) * blade * np.interp(t, [0, .3, 1], [0, 1, .7])
        return g.chest.at + np.stack([-np.cos(b) * r * .78 - 2, u, np.sin(b) * r], -1) @ g.chest.r.T, t < torn(a, 5)
    clay.cloth(cape, CLOAK.like(group='cape'), 190)
    chain = [g.chest(8, 6, 13)] + [g.chest.at + p for p in ((17, -13, 13), (21, -20, 1), (19, -13, -12))] + [g.chest(8, 6, -13)]
    clay.limb(chain, (1, 1, 1, 1, 1), CHAIN)
    for n, k in ((1, 1), (3, 1), (2, 1)):
        clay.face(chain[n] + (0, -.5, sway * .25), LAMP, KEY, near=4 + n % 2, mid=(4, 0))
    hood(clay, g.head, eyes, away, sway)
    return clay.paint()


M = dict(hip=27, hips=5, spine=27, neck=(12, 5, 0), shoulder=(0, 5, 15), stance=8, ankle=4, leg=(12, 12), arm=(20, 21))


def grimshade_pose(anim, i):
    if anim == 'idle':
        u = (0, -.8, -1.3, -.6)[i]
        return dict(hip=(-6, u, 0), lean=.55, nod=-.04, hands=((13, 21 + u * .6, 21), (20, 22 + u * .6, -19)), phase=(0, .04, .07, .04)[i], sway=(0, 1, 0, -1)[i], curl=(.3, .36, .42, .36)[i])
    if anim == 'walk':  # it does not step, it draws itself along: one hand reaches, the other lets go
        q = np.sin(i / 6 * 2 * np.pi)
        return dict(hip=(-3, 1.2 * abs(q), 0), lean=.7, nod=.04, twist=q * .16, hands=((16 + 12 * q, 20 + 6 * max(0, q), 20), (18 - 12 * q, 20 + 6 * max(0, -q), -18)), aims=((.4 + .5 * q, -1, 0), (.4 - .5 * q, -1, 0)),
                    phase=i / 6, trail=10, blow=9, sway=2 * q, curl=.4)
    if anim == 'windup':  # its arms go up, the cloak with them, and there is nobody inside
        up = dict(poles=((-.8, -.5, .6), (-.4, -.5, -.9)), across=((.5, 0, .8), (.75, 0, -.6)), nails=True, eyes='fierce')
        return [dict(hip=(-3, -8, 0), lean=.8, nod=-.2, hands=((19, 18, 10), (21, 16, -10)), phase=.1, eyes='dim', curl=.9, sway=-1),
                dict(up, hip=(-4, 2, 0), lean=.12, hands=((-14, 80, 32), (24, 80, -28)), aims=((-.1, .9, .3), (.4, .9, -.2)), curl=.6, spread=.7, phase=.2, blow=5, flare=6, light=34, slit=.7, lift=.8, nod=-.12),
                dict(up, hip=(-5, 5, 0), lean=.02, hands=((-15, 87, 33), (25, 87, -30)), aims=((0, .9, .4), (.55, .9, -.2)), curl=.9, spread=.8, phase=.3, blow=9, flare=10, light=42, slit=1, lift=1, nod=-.2, long=74)][i]
    if anim == 'attack':
        down = dict(nails=True, spread=.7, eyes='fierce', across=((.1, 0, 1), (.1, 0, -1)))
        return [dict(down, hip=(0, 1, 0), lean=.4, hands=((16, 80, 22), (26, 66, -26)), aims=((.8, .6, 0), (.9, .3, 0)), curl=.8, blow=14, flare=8, light=32, slit=.7, lift=.7, phase=.4, trail=4, long=72),
                dict(down, hip=(5, -7, 0), lean=1, nod=.25, hands=((37, 11, 4), (34, 13, -20)), aims=((.8, -.8, -.2), (.8, -.7, 0)), curl=.7, blow=22, flare=4, light=18, lift=.2, phase=.6, trail=12, rake=(4, 88, 32)),
                dict(down, hip=(5, -8, 0), lean=1, nod=.2, hands=((33, 9, 5), (32, 11, -19)), aims=((.5, -.8, -.1), (.5, -.8, 0)), curl=1, blow=14, phase=.7, trail=10),
                dict(hip=(-1, -3, 0), lean=.7, hands=((21, 15, 17), (23, 16, -17)), blow=5, phase=.85, trail=4)][i]
    if anim == 'hurt':
        return dict(hip=(-7, 0, 0), lean=0, roll=.1, nod=.3, hands=((-14, 34, 36), (22, 44, -32)), aims=((-.4, -.6, .6), (.6, .2, -.6)), spread=.8, eyes='wide', slit=.5, light=16, phase=.3, sway=-4, blow=-4)
    if anim == 'roar':  # it swells to fill the room
        wide = dict(poles=((-1, .3, .2), (-.3, .3, -1)), across=((0, 1, .1), (0, 1, -.1)), nails=True, spread=.8, curl=.5, eyes='fierce')
        return [dict(hip=(-3, -10, 0), lean=.9, nod=-.25, hands=((17, 20, 6), (18, 17, -7)), eyes='dim', curl=1),
                dict(wide, hip=(-4, 5, 0), lean=.06, nod=.12, hands=((-22, 66, 40), (34, 66, -36)), aims=((-.5, .3, .8), (.9, .3, -.7)), light=44, slit=.95, lift=.7, phase=.2, blow=8, flare=14, long=76),
                dict(wide, hip=(-4, 9, 0), lean=0, nod=.2, hands=((-22, 71, 40), (33, 71, -37)), aims=((-.5, .5, .8), (.9, .5, -.7)), light=50, slit=1.15, lift=1, phase=.4, blow=11, flare=17, long=80)][i]
    return [dict(hip=(-7, 0, 0), lean=0, roll=.12, nod=.35, hands=((-14, 42, 36), (22, 50, -33)), aims=((-.4, .2, .6), (.6, .5, -.6)), spread=.8, eyes='wide', slit=.8, light=26, phase=.3, sway=-4, blow=-3),
            dict(hip=(-4, -8, 0), lean=.7, nod=-.1, hands=((21, 28, 6), (22, 25, -7)), aims=((.2, .6, -.8), (.2, .6, .8)), eyes='wide', slit=.5, light=12, curl=.9, phase=.4),
            dict(hip=(-2, -17, 0), lean=1, nod=-.35, hands=((24, 10, 10), (25, 8, -10)), eyes='dim', curl=1, phase=.5, long=52),
            dict(left=0, high=18), dict(left=1), dict(left=3)][i]


if __name__ == '__main__':
    # The lamps on its chain light again as the cloak falls: one light for the three of them.
    sheet('grimshade', grimshade, grimshade_pose, lamp=({25: [88, 110, 'warm'], 26: [88, 110, 'warm']}, {25: [95, 106, 'warm'], 26: [95, 106, 'warm']}))

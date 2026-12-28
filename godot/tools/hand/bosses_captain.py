"""The Hollow Captain: Hale of Greyhold, dead at his post and still on his feet. There is nobody in the armour any more: two cold points in the dark of his helm, and his beard.
His cape is in rags; the keep on his shield can still be read. The watch bell hangs at his belt. He never falls: he kneels, and the wind takes him."""
from bosses_foundry import *

E = lambda a: (C('ice', a), C('ice', a))
KEY = {'k': INK, 's': C('slate', 4), 'm': C('slate', 3), 'd': C('slate', 2), 'e': E(2), 'E': E(4), 'w': C('mist', 3), 'W': C('mist', 2), 'v': C('mist', 1), 'V': C('mist', 0),
       'g': C('gilt', 3), 'G': C('gilt', 2), 'o': C('gilt', 1), 'O': C('gilt', 0)}
# A barbute: a slit each side of the nose guard, falling towards it, and the cheek plates nearly shut below; his beard comes out between them.
BROW, CHEEKS = ['.ssmmmmsmmd.', '.kkmmmmsmmkk', '.kkkkmmsmkkk'], ['.mmkkkksdkkm', '.mmmdkksdkdd', '.dmmmkkkkmmd', '..dmmkVvkmd.', '...dmVWvvd..', '....vWwWv...', '....vWwvV...', '....VwWvV...', '.....vWv....', '.....VwV....', '......vV....', '......V.....']
EMPTY = ['.mmkkkksdkkm', '.mmmkkksdkdd', '.dmmkkkkkkmd', '..dmkkkkkmd.', '...dkkkkkd..']
EYES = {'watch': ('.kkkEkkskEkk',), 'fierce': ('.keEEkksEEek',), 'dim': ('.kkkekkskekk',), 'none': ('.kkkkkkskkkk',)}
SHIELD = ['.ggggggggggggggggggo.', 'gGRRRRRRRRRRRRrrrrrOo', 'gRRRRRRRRRRRRRrrrrrxo', 'gRRRRwwRwwwRwwWrrrrxo', 'gRRRRwwRwwwRwwWrrrrxo', 'gRRRRwwwwwwwwwWrrrrxo', 'gRRRRRwwwwwwwWrrrrrxo', 'gRRRRRwwwkwwwWrrrrrxo', 'gRRRRRwwwkwwwWrrrrrxo',
          'gRRRRRwwwwwwwWrrrrrxo', 'gRRRRRwwwwwwwWrrrrrxo', '.gRRRRwwwwwwwWrrrrxo.', '.gRRRRwwkkkwwWrrrrxo.', '.gRRRRwwkkkwwWrrrrxo.', '.gRRRRwwkkkwwWrrrrxo.', '..gRRwwwwwwwwwWrrxo..', '..gRRwwwwwwwwwWrrxo..', '...gRRRRRRRRrrrrxo...',
          '...gRRRRRRRrrrrrxo...', '....gRRRRRRrrrrxo....', '.....gRRRRrrrrxo.....', '......gRRRrrrxo......', '.......gRRrrxo.......', '........gRrxo........', '.........gxo.........', '..........o..........']
INSIDE = ['.gggggggggggggggggoo.', 'g55354443444344433Oo', 'g543444344434443332o', 'g543444344434443332o', 'g54344LLLLLLLLL3332o', 'g54344LllllllLL3332o', 'g543444344434443332o', 'g543444344434443332o', 'g543444344434443332o', 'g54344LLLLLLLLL3332o',
          'g54344LllllllLL3332o', '.g4344434443444332o.', '.g4344434443444332o.', '.g4344434443444332o.', '.g4344434443444332o.', '..g34443444344433o..', '..g34443444344433o..', '...g444344434433o...', '...g444344434433o...', '....g4434443443o....',
          '.....g43444343o.....', '......g444343o......', '.......g4344o.......', '........g34o........', '.........go.........', '..........o.........']
SHIELD_KEY = {'g': C('slate', 4), 'G': C('slate', 3), 'o': C('slate', 2), 'O': C('slate', 1), 'R': C('wine', 2), 'r': C('wine', 1), 'x': C('wine', 0), 'w': C('plaster', 2), 'W': C('plaster', 1), 'k': C('wine', 0),
              '5': C('umber', 2), '4': C('cocoa', 2), '3': C('cocoa', 1), '2': C('cocoa', 0), 'L': C('cocoa', 0), 'l': C('jet', 0)}
BELL = ['..o..', '.gGo.', '.GGo.', '.GoO.', 'GGooO', 'OOOOO']


STEEL = Skin('slate', 0, (-.32, .06, .48, .84, .97), over=stained('soot', .2, 5))
PLATE = STEEL.like(over=stained('soot', .16, 9))
MAIL = Skin('soot', 0, (-.2, .3, .8), over=lambda clay, cel, m, v: cel.shade(m & (np.mod(clay.ly, 3) < 1.1), -1))
TRIM = Skin('gilt', 0, (-.1, .4, .86))
LEATHER = Skin('cocoa', 0, (-.2, .3, .8))
CLOTH = Skin('wine', 0, (-.05, .42, .86))
EDGE = Skin('slate', 2, (.2, .7, .95))


def cape(g, sway, flare, long, phase):
    a0, b0 = g.chest(-5, 9, 11), g.chest(-5, 9, -11)

    def f(a, t):
        top = a0 + (b0 - a0) * a[..., None]
        fold = np.sin(a * np.pi * 5 + phase) * 2.2 * t + np.sin(a * np.pi * 2.3 + phase * .5) * 1.5 * t
        down = np.stack([-(3 * np.sin(t * 1.6) + flare * t ** 1.5) + fold, -long * t, (.5 - a) * (12 * t) + sway * t ** 1.6], -1)
        hem = 1 - .16 * np.abs(np.sin(a * 17)) - .2 * np.abs(np.sin(a * 6.1 + 1)) ** 3
        return top + down, t < hem
    return f


def helm(clay, head, eyes, away, sway=0):
    """A war helm with a comb, and the horse's tail that hung from it; `eyes`: what is left behind the slot."""
    clay.turn(head, [(-9, 8.6), (-4, 7)], MAIL)
    clay.turn(head, [(-6, 6.4), (-5, 7.4), (0, 7.4), (4, 7.5), (8, 6.2), (11, 3.4), (12, 0)], PLATE, squash=(1.14, .98))
    clay.limb([head(8, 5, 0), head(5, 10.6, 0), head(-1, 13, 0), head(-7, 9.6, 0), head(-8.4, 4, 0)], (.8, 1.3, 1.5, 1.2, .8), PLATE.like(base=1, over=None))
    for n, (s, long) in enumerate(((-2.4, 20), (0, 26), (2.4, 17))):
        d = np.array((0, 0, sway + np.sin(n * 2.1) * .8))
        clay.limb([head(-3, 13, s * .3), head(-9, 14.5, s * .6), head(-14, 8, s) + d * .4, head(-14.5, 12 - long * .6, s * 1.3) + d, head(-12, 13 - long, s * 1.5) + d * 1.8], (1.3, 2.3, 2.5, 1.9, .6), CLOTH.like(group='tail'))
    if eyes and not away:
        clay.face(head(7, 1, 0), BROW + list(EYES[eyes]) + (EMPTY if eyes == 'none' else CHEEKS), KEY, near=8, mid=(6, 5))


def grave(clay, away, high=0, motes=0):
    """What is left of the watch: his sword in the ground, his helm on it, the shield leaning there, and the bell."""
    hand, aim = np.array((6, 36, 0), float), np.array((.03, -1, 0))
    clay.blade(hand + aim * 3, hand + aim * 47, (0, 0, 1), 2.8, EDGE, ground=True)
    clay.limb([hand - (0, 0, 7.5), hand + (0, 0, 7.5)], (1.6, 1.6), PLATE)
    clay.limb([hand, hand - aim * 7], (1.5, 1.5), LEATHER)
    helm(clay, Joint(hand + (-1, 8 + high, 0)).to(0, 0, 0, pitch=-.12), 'none', away)
    clay.face((14, 12, -9 if not away else 9), SHIELD, SHIELD_KEY, near=7)
    clay.face((12, 3, 10 if not away else -10), BELL, KEY, near=9)
    dust(clay, motes)


def dust(clay, motes):
    """It goes up and away with the wind, a few grains together."""
    g = rng(7)
    for _ in range(motes):
        f, u, s = g.uniform(-12, 18), g.uniform(4, 62), g.uniform(-26, 10)
        clay.face((f - u * .1, u, s - u * .45), [['vv', '.V'], ['v', 'V'], ['vvV', '.V.'], ['Vv']][int(g.integers(4))], KEY, near=40)


def captain(clay, away, anim, i, eyes='watch', aim=(0, 1, .3), edge=(1, 0, 0), sway=0, flare=3, long=50, phase=0, bell=0, trail=None, shield=(0, 0, 0), gone=0, motes=0, left=None, **p):
    if left is not None:
        grave(clay, away, left, motes)
        return clay.paint()
    g = giant(M, **p)
    clay.cloth(cape(g, sway, flare, long, phase), CLOTH)
    for n, k in ((0, 1), (1, -1)):
        leg = g.legs[n]
        clay.limb([leg.top, leg.knee], (4.8, 4), MAIL)
        clay.turn(along(leg.foot.at, leg.knee), [(0, 3.4), (3, 3.4), (10, 4.7), (13, 4.2)], STEEL, sides=8)
        clay.turn(along(leg.knee - (0, 3, 0), leg.knee + (0, 4, 0)), [(0, 3.4), (2, 5), (5, 4.8), (7, 3)], PLATE, sides=6)
        clay.rock(leg.foot.to(2.6, -1.2, 0), (7.4, 3.3, 3.9), STEEL, 31 + n, .86)
    clay.turn(g.hips, [(-13, 0), (-13, 10.6), (-6, 9.4), (3, 7.6)], MAIL, squash=(.85, 1))
    for a in (-.8, .8):  # the tassets
        clay.turn(g.hips.to(7 * np.cos(a), -1, 8.6 * np.sin(a), pitch=-.2), [(-9, 1), (-8, 4.6), (2, 4.2), (2, 0)], PLATE, squash=(.6, 1), sides=6)
    clay.turn(g.waist, [(-2, 7.4), (3, 8), (9, 11), (13, 12), (18, 10), (21, 6), (21, 0)], STEEL, squash=(.84, 1.04), sides=10)
    clay.turn(g.waist, [(-4.4, 7.4), (-4.4, 8.4), (-1.8, 8.4), (-1.8, 7)], LEATHER, squash=(.88, 1.02))
    clay.face(g.hips(-1, -5 + abs(bell) * -.3, 11 + bell), BELL, KEY, near=10)
    for n, k in ((0, 1), (1, -1)):
        arm = g.arms[n]
        clay.limb([arm.at, arm.elbow], (4.2, 3.8), MAIL)
        clay.turn(along(arm.elbow, arm.hand), [(-3, 2.6), (-1, 4.8), (3, 4.6), (8, 3.6), (13, 3.4), (13, 0)], STEEL, sides=8)
        clay.rock(Joint(arm.hand), (3.8, 4, 3.8), STEEL, 51 + n, .84)
        clay.pauldron(shoulder(g, n, k), 9.2, PLATE, lames=3)
    if gone:
        clay.crumble(gone, 5)
        dust(clay, motes)
    hand, aim = g.arms[0].hand, g.root.r @ unit(aim)
    way = unit(np.cross(np.cross(aim, g.root.r @ np.array(edge, float)), aim))
    if trail:
        clay.swoosh(trail[0], trail[1], hand, aim, 46)
    clay.blade(hand + aim * 3, hand + aim * 47, way, 2.8, EDGE, ground=True)
    clay.limb([hand - way * 6.6, hand + way * 6.6], (1.5, 1.5), PLATE)
    clay.limb([hand - aim * 7, hand], (1.4, 1.4), LEATHER)
    clay.ball(Joint(hand - aim * 8), (2, 2, 2), TRIM)
    clay.face(g.arms[1].hand + (3, 0, 0) + np.array(shield), INSIDE if away else SHIELD, SHIELD_KEY, near=-7 if away else 8)
    helm(clay, g.head, eyes, away, sway)
    return clay.paint()


M = dict(hip=31, hips=5, spine=20, neck=(2, 13, 0), shoulder=(0, 6, 14.5), stance=7.5, ankle=4.4, leg=(14, 13.5), arm=(14, 14))
PACE = 13


def captain_pose(anim, i):
    if anim == 'idle':  # at his post, the sword planted before him
        u = (0, -.7, -1, -.4)[i]
        return dict(hip=(0, u, 0), hands=((13, 41 + u * .5, 12), (10, 24 + u, -21)), aim=(0, -1, .02), phase=i * 1.57, sway=(0, 1.2, 0, -1.2)[i], nod=(0, -.03, -.05, -.02)[i])
    if anim == 'walk':
        w = step(i, 8, 5)
        return dict(hip=(0, (0, -1.6, .6)[w.beat], 1 * w.side), lean=.08, twist=-w.c * .12, feet=planted(i, PACE, 6), hands=((5 - 2 * w.c, 35, 20), (13 + 2 * w.c, 34, -16)), aim=(.05, 1, .32 + .04 * w.side), phase=i * 1.05, flare=9, sway=1.5 * w.side, bell=1.5 * w.side)
    if anim == 'windup':
        up = ((-.6, .2, 1), (-1, -.2, -.8))
        return [dict(hip=(-1, -4, 1), lean=.2, twist=.3, hands=((-6, 40, 26), (18, 36, -14)), aim=(-.8, .55, .3), feet=((-5, 0), (6, 0)), flare=5, phase=1),
                dict(hip=(-2, -1, 1), lean=-.12, twist=.4, hands=((-7, 70, 17), (22, 40, -14)), poles=up, aim=(-.35, .9, .25), feet=((-7, 0), (8, 0)), flare=10, phase=2, eyes='fierce', sway=2),
                dict(hip=(-3, -1, 1), lean=-.2, twist=.45, hands=((-10, 72, 18), (24, 42, -14)), poles=up, aim=(-.6, .8, .3), feet=((-7, 0), (8, 0)), flare=13, phase=3, eyes='fierce', sway=3)][i]
    if anim == 'attack':
        return [dict(hip=(2, -2, 0), lean=.15, hands=((16, 62, 10), (14, 34, -20)), aim=(.6, .8, 0), feet=((-6, 0), (10, 0)), flare=12, phase=4, eyes='fierce', trail=((-8, 72, 18), (-.5, .9, .3))),
                dict(hip=(7, -6, -1), lean=.5, twist=-.4, hands=((30, 24, 4), (4, 30, -22)), aim=(.9, -.3, -.1), edge=(0, 1, 0), feet=((-8, 0), (14, 0)), flare=16, phase=5, eyes='fierce', trail=((18, 62, 9), (.55, .85, .1))),
                dict(hip=(7, -6, -1), lean=.5, twist=-.45, hands=((29, 20, 0), (4, 30, -22)), aim=(.8, -.55, -.35), edge=(0, 1, 0), feet=((-8, 0), (14, 0)), flare=9, phase=5.6, eyes='watch'),
                dict(hip=(3, -3, 0), lean=.2, twist=-.1, hands=((18, 28, 14), (12, 34, -17)), aim=(.6, .7, .3), feet=((-3, 0), (6, 0)), flare=5, phase=6)][i]
    if anim == 'hurt':
        return dict(hip=(-3, -2, 0), lean=-.2, twist=-.15, roll=.08, hands=((-2, 28, 24), (12, 38, -18)), aim=(.2, -.8, .3), feet=((-5, 0), (3, 0)), flare=2, phase=2, sway=-3, eyes='fierce', bell=-3)
    if anim == 'roar':  # "Hold the line!", and Oskar's shield goes up
        return [dict(hip=(0, -4, 0), lean=.2, hands=((8, 28, 20), (14, 28, -14)), aim=(.4, .9, .3), phase=1, eyes='dim'),
                dict(hip=(0, 0, 0), lean=-.14, hands=((0, 66, 24), (12, 66, -20)), poles=((-.5, .1, 1), (-.5, .1, -1)), aim=(.1, 1, .4), flare=8, phase=2.4, eyes='fierce', nod=.1, shield=(0, 4, 0)),
                dict(hip=(0, .6, 0), lean=-.16, hands=((0, 68, 24), (12, 68, -20)), poles=((-.5, .1, 1), (-.5, .1, -1)), aim=(.1, 1, .45), flare=11, phase=3.4, eyes='fierce', nod=.14, shield=(0, 5, 0), sway=1.5)][i]
    kneel = dict(feet=((-13, 0, 0, -.9), (9, 0)), knees=((.6, -1, .1), (1, .2, -.2)), aim=(.05, -1, 0))
    return [dict(hip=(-3, -2, 0), lean=-.15, roll=.1, hands=((-2, 28, 24), (12, 36, -18)), aim=(.2, -.8, .3), phase=2, eyes='fierce'),
            dict(kneel, hip=(-2, -14, 0), lean=.25, hands=((18, 36, 6), (12, 22, -15)), long=32, phase=3, nod=-.15, eyes='watch'),
            dict(kneel, hip=(-2, -15, 0), lean=.35, hands=((18, 34, 6), (13, 16, -13)), long=31, phase=3.5, nod=-.45, eyes='dim'),
            dict(kneel, hip=(-2, -15, 0), lean=.35, hands=((18, 34, 6), (13, 16, -13)), long=31, phase=3.5, nod=-.45, eyes='dim', gone=.5, motes=16),
            dict(left=6, motes=22),
            dict(left=0)][i]


if __name__ == '__main__':
    sheet('hollow_captain', captain, captain_pose, foot=(63, 110), pace=PACE)  # who fights him stands before his shield

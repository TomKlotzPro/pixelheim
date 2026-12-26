"""Cinderjaw: the last of Fafnyr's brood, hatched in a cold nest. It swallowed the nest's embers to live, and they have burnt it black from the inside;
the fire shows through its hide and between its teeth. It rears until its chest glows, then spits three ways; beaten, it curls up as it lay in the egg, and the fire goes out."""
from bosses_foundry import *

KEY = {'k': INK, 'y': (C('flame', 2), C('flame', 3)), 'Y': (C('flame', 3), C('flame', 4)), 'o': (C('flame', 1), C('flame', 2)), 'h': C('scorched', 1)}
EYE = {'open': ['.kkkk.', 'kkYyok', '.kkkk.'], 'wide': ['kkkkk.', 'kYYyok', 'kkYokk', '.kkkk.'], 'shut': ['......', 'hkkkkh', '......']}


def burnt(much, seed, heat=1):
    """Charred over `much` of it, and the edge of the burn still alight: `heat` 0 out, 1 it smoulders, 3 it is about to spit."""
    def over(clay, cel, m, v):
        held = clay.held[clay.part[m][0]]
        cx, cy = held[1:3] if held else (int((clay.x - clay.lx)[m][0]), int((clay.y - clay.ly)[m][0]))
        deep = np.roll(noise(clay.h, clay.w, 11, seed, 9) * .8 + noise(clay.h, clay.w, 4, seed + 1, 4) * .2, (cy, cx), (0, 1)) - (1 - much)
        cel.fill(m & (deep > 0), 'cinder', np.clip(cel.c % 8, 0, 4))
        edge = m & (deep > 0) & (deep < (0, .03, .045, .06)[heat])
        cel.fill(edge, 'flame', (0, 0, 1, 1)[heat] + (deep < (0, 0, .015, .03)[heat]) * (heat - 1))
    return over


def ribs(clay, cel, m, v):
    cel.shade(m & (np.mod(clay.ly + 40, 5) < 1.1), -1)


HIDE = Skin('scorched', 0, (-.28, .2, .72), group='hide', over=burnt(.68, 5))
LEAN = HIDE.like(over=burnt(.74, 14))
SAIL = Skin('wine', 0, (.02, .5), grain=lambda clay, lx, ly: .42 - .84 * lx, group='sail')
BONE = Skin('scorched', 0, (-.1, .5))
HORN = Skin('ivory', 0, (-.2, .45, .9))


def wing(clay, j, k, flap, wide, size=1):
    """`flap`: how high its arm goes, in radians; `wide`: 0 shut like a fan, 1 as open as it can."""
    def out(p, a, back, n):
        return p + j.r @ unit((-back, np.sin(a), k * np.cos(a))) * n * size
    s = j.at
    e = out(s, flap - .55, .4, 12)
    w = out(e, flap + .6, .2, 14)
    tips = [out(w, flap + .45 - wide * t * 2.4, .2 + (1 - wide) * 1.5, n) for t, n in ((0, 26), (.33, 27), (.66, 24), (1, 18))]
    end = j(-5, -10, 2 * k)
    for a, b in zip(tips, tips[1:]):
        clay.sheet([w, a, mix(mix(a, b, .5), w, .3), b], SAIL, fan=True)
    clay.sheet([w, tips[-1], mix(mix(tips[-1], end, .5), w, .2), end, s, e], SAIL, fan=True)
    clay.limb([s, e, w], (3.6, 2.8, 2.2), HIDE.like(group=None), smooth=False)
    for t in tips:
        clay.limb([w, mix(w, t, .5), t], (1.5, 1.1, .6), BONE)
    clay.limb([w, w + (1, 5, 0)], (1.6, .4), HORN)


TAIL = ((-24, -8, 3), (-36, -15, -2), (-47, -12, -9))


def head_of(clay, head, away, heat, jaw, eyes, hide, lean):
    """Long horns laid back, a snout, two eyes under their brows, and the heavy jaw that gave it its name."""
    skin = hide.like(group='head')
    for k in (1, -1):
        clay.limb([head(-4, 4.6, 4.4 * k), head(-11, 8, 7 * k), head(-19, 8, 9 * k), head(-27, 12.6, 9 * k)], (2.9, 2.4, 1.7, .4), HORN)
        for f, u, long in ((-3, -2.4, 9), (-1.6, -5, 7)):
            clay.limb([head(f, u, 6 * k), head(f - long, u - 1.4, 9.6 * k)], (2, .4), HORN)
    clay.ball(head, (8.8, 7.6, 8), skin)
    clay.limb([head(2, .6, 0), head(9, 0, 0), head(17, -1.6, 0)], (6.6, 5.2, 4), skin)
    low = head.to(-1, -4, 0, pitch=-jaw)
    inner = head.to(0, -4, 0, pitch=-jaw * .5)
    if heat:
        clay.limb([inner(3, 0, 0), inner(9, 0, 0), inner(15, .4, 0)], (3.6 + jaw * 2, 3.4 + jaw * 2.4, 2.4), Lit('flame', max(0, heat - 2), (.1, .75)))
    clay.limb([low(0, 0, 0), low(8, -3, 0), low(16.6, -1.8, 0)], (5.8, 5.4, 4), lean.like(group='jaw'))
    for k in (1, -1):
        clay.limb([head(-2, 5.8, 4.8 * k), head(4, 5.6, 5.8 * k), head(8.6, 3, 4.8 * k)], (1.5, 2, .7), skin.like(base=1, over=None))
        clay.ball(head.to(17.8, .9, 2.2 * k), (1.8, 1.4, 1.4), skin)
        for n, (f, long) in enumerate(((18, 4), (14, 5.4), (10.5, 3.2), (7, 4))):
            wide = (2.4, 3.6, 4.4, 4.8)[n] * k
            clay.limb([head(f, -3.6, wide), head(f + .4, -3.6 - long, wide)], (1.3, .3), HORN.like(base=1))
            clay.limb([low(f - 1.8, 1, wide), low(f - 1.4, 1.4 + long * .9, wide)], (1.3, .3), HORN.like(base=1))
        if not away:
            clay.face(head(4.6, 2.2, 6.8 * k), EYE[eyes], KEY, near=2.5, flip=k < 0)


def cinderjaw(clay, away, anim, i, up=0, fwd=0, pitch=0, roll=0, twist=0, swell=1, neck=(14, 18, 0), nod=0, look=0, jaw=.1, eyes='open', flap=.35, wide=.8, feet=((0, 0), (0, 0)), tail=TAIL,
              heat=1, fire=0, lie=0, **_):
    hide, lean = HIDE.like(over=burnt(.68, 5, heat)), LEAN.like(over=burnt(.74, 14, heat))
    glow = Lit('flame', heat - 2, (-.1, .35, .8), over=ribs) if heat > 1 else Skin('scorched', 1, (-.1, .4, .85), over=ribs)
    body = Joint((fwd, 31 + up, 0)).to(0, 0, 0, pitch=pitch, roll=roll, yaw=twist)
    chest = body.to(9, 6, 0)
    clay.ball(body.to(-4, -2, 0), (14, 11.5, 11.5), hide)
    clay.ball(chest, (11 * swell, 12.4 * swell, 11.6 * swell), hide)
    clay.ball(body.to(10, 2, 0), (12 * swell, 13 * swell, 7.6 * swell), glow)
    pts = [body(-12, -3, 0)] + [body.at + np.array(p, float) for p in tail]
    clay.limb(pts, (8, 5.6, 3.6, 1.6), lean)
    tip = unit(pts[-1] - pts[-2])
    side = unit(np.cross(tip, clay.view.T @ (0, 0, 1)))
    clay.sheet([pts[-1] - tip, pts[-1] - tip * 2 + side * 5, pts[-1] + tip * 10, pts[-1] - tip * 2 - side * 5], SAIL.like(grain=None, group=None, base=1))
    for k in np.linspace(.06, .85, 7):
        n = min(2, int(k * 3))
        at = mix(pts[n], pts[n + 1], k * 3 - n) + (0, (7.4, 5, 3.2)[n], 0)
        clay.limb([at, at + (-4, 5 - k * 2, 0)], (2 - k, .4), HORN)
    for n, k in ((0, 1), (1, -1)):
        top = body(-3, -4, 8.6 * k)
        foot = Joint((fwd + 1 + feet[n][0], 3.2 + feet[n][1], (11.5 + lie * 3) * k), Joint().to(0, 0, 0, yaw=.2 * k).r)
        knee, _ = bend(top, foot(-2, 2, 0), 12.5, 12, (1, .3, .5 * k))
        clay.ball(Joint(mix(top, knee, .4)), (7.6, 9, 5.8), hide.like(group='leg%d' % n))
        clay.limb([top, knee, foot(-3, 5, 0), foot(-1, 1, 0)], (7, 5.2, 3.4, 3.6), lean.like(group='leg%d' % n))
        for t in (-1, 0, 1):
            clay.limb([foot(0, 0, 0), foot(6, -.4, 3.8 * t), foot(9.6, -1.2, 5.4 * t)], (3.4, 2.4, 1.9), lean.like(group='foot%d' % n))
            clay.limb([foot(9.6, -1, 5.4 * t), foot(14, -2.8, 6.6 * t)], (1.7, .4), HORN)
    head = chest.to(*neck, pitch=nod, yaw=look)
    mid = mix(chest(3, 8, 0), head(-3, -2, 0), .5) + chest.r @ (-2.4, 1, 0)
    clay.limb([chest(-1, 5, 0), mid, head(-3, -1, 0)], (8.6, 6.6, 6), hide.like(group='neck'))
    for k in np.linspace(.1, .9, 4):
        at = mix(mix(chest(-4, 10, 0), mid + chest.r @ (-6, 2.4, 0), k), mix(mid + chest.r @ (-6, 2.4, 0), head(-8, 3, 0), k), k)
        clay.limb([at, at + chest.r @ (-4.4, 3, 0)], (1.9, .4), HORN)
    for k in (1, -1):
        wing(clay, chest.to(-8, 6, 6.4 * k, yaw=-.5 if away else .5), k, flap, wide, 1 + .16 * (heat > 1))
    head_of(clay, head, away, heat, jaw, eyes, HIDE.like(over=burnt(.68, 5, min(heat, 1))), lean)
    for n in range(3 if fire else 0):
        s = (0, -1, 1)[n]
        a = head(16, -6, 2 * s)
        b = a + head.r @ unit((1, -.12, 1.15 * s)) * (34 if s else 32) * fire
        for w, tone in ((1, 1), (.68, 2), (.36, 4)):  # each a tongue of fire, licking up at its end
            far = [mix(a, b, k * (.55 + .45 * w)) + (0, 1.2 * lift * fire + 2 * (1 - w), 0) + clay.view.T @ (0, 0, 9 * tone) for k, lift in ((0, 0), (.35, -1), (.7, 0), (1, 4))]
            clay.limb(far, [r * w * fire for r in (2.4, 4.6, 3.2, .4)], Lit('flame', tone, (2,)))
    return clay.paint()


def cinderjaw_pose(anim, i):
    if anim == 'idle':
        u = (0, -.8, -1.4, -.6)[i]
        return dict(up=u, neck=(19, 13 - u * .4, (0, .6, 0, -.6)[i]), nod=-.1, pitch=-.06, swell=(1, 1.02, 1.05, 1.02)[i], flap=(.26, .2, .12, .2)[i], wide=.78, jaw=(.08, .1, .15, .1)[i], tail=((-24, -8, 3), (-36, -15, (-2, -1, 0, -1)[i]), (-47, -12, (-9, -6, -3, -6)[i])))
    if anim == 'walk':  # it stalks, head low, wings half shut
        w = step(i, 9, 7)
        return dict(up=(0, -2.4, 1)[w.beat], roll=.07 * w.side, twist=-w.c * .12, neck=(19, 11 + w.c * .5, -1.5 * w.side), nod=(-.02, -.1, .02)[w.beat], feet=w.feet, flap=(.3, .1, .45)[w.beat], wide=(.7, .66, .76)[w.beat],
                    tail=((-24, -5, 4 * w.c), (-36, -8, 6 * w.c), (-47, -3, 2 * w.c)), jaw=(.1, .06, .16)[w.beat])
    if anim == 'windup':  # it breathes in until it glows
        return [dict(up=-6, fwd=-2, pitch=-.12, neck=(20, 6, 0), nod=-.1, jaw=.36, flap=-.2, wide=.7, heat=1),
                dict(up=2, fwd=-5, pitch=.24, swell=1.12, neck=(6, 21, 0), nod=.08, jaw=.06, eyes='wide', flap=.75, wide=.9, heat=2, feet=((-2, 0), (-2, 0))),
                dict(up=4, fwd=-7, pitch=.34, swell=1.22, neck=(2, 22, 0), nod=.02, jaw=.12, eyes='wide', flap=.98, wide=1, heat=3, feet=((-3, 0), (-3, 0)))][i]
    if anim == 'attack':
        spit = dict(up=-4, fwd=3, pitch=-.1, neck=(20, 7, 0), nod=-.04, eyes='wide', heat=3, feet=((3, 0), (-4, 0)), flap=.1, wide=.95, tail=((-24, -1, 0), (-37, 1, -2), (-48, 7, -4)))
        return [dict(spit, jaw=.6, fire=.6),
                dict(spit, jaw=.8, fire=1, up=-5, fwd=4),
                dict(spit, jaw=.66, fire=.5, flap=-.05, heat=2),
                dict(up=-2, fwd=2, neck=(17, 12, 0), nod=-.08, jaw=.3, heat=1, flap=.1, wide=.75)][i]
    if anim == 'hurt':
        return dict(up=-1, fwd=-5, pitch=.16, roll=.08, neck=(8, 17, 3), nod=.2, look=.15, jaw=.4, eyes='shut', flap=.7, wide=.75, heat=2, feet=((-3, 2), (0, 0)))
    if anim == 'roar':
        loud = dict(eyes='wide', heat=3, tail=((-24, -4, 6), (-36, -6, 8), (-47, 2, 2)))
        return [dict(up=-5, neck=(17, 8, 0), nod=-.2, jaw=.1, eyes='shut', flap=-.2, wide=.7),
                dict(loud, up=1, pitch=.1, neck=(14, 19, 0), nod=.26, jaw=.66, flap=.7, wide=.92),
                dict(loud, up=2, pitch=.14, neck=(13, 20, 0), nod=.34, jaw=.8, flap=.95, wide=1)][i]
    curl = dict(lie=1, tail=((-20, -4, 13), (-8, -8, 22), (8, -10, 22)), flap=-.6, wide=.55, feet=((6, 0), (6, 0)), eyes='shut')
    return [dict(up=-1, fwd=-5, pitch=.18, roll=.1, neck=(8, 17, 3), nod=.25, jaw=.5, eyes='wide', flap=.8, wide=.8, heat=2, feet=((-3, 2), (0, 0))),
            dict(up=-10, fwd=-3, pitch=.1, neck=(13, 13, 0), nod=0, jaw=.3, flap=-.1, wide=.65, heat=2, feet=((8, 0), (8, 0)), lie=1),
            dict(up=-15, fwd=-3, neck=(17, 5, 0), nod=-.1, jaw=.12, flap=-.5, wide=.6, heat=1, feet=((10, 0), (10, 0)), lie=1),
            dict(curl, up=-18, fwd=-3, pitch=-.08, neck=(15, -3, 4), nod=-.16, look=-.3, jaw=.05, heat=1),
            dict(curl, up=-18.5, fwd=-3, pitch=-.1, neck=(14, -5, 6), nod=-.16, look=-.5, jaw=.03, heat=1),
            dict(curl, up=-19, fwd=-3, pitch=-.1, neck=(14, -5.6, 6), nod=-.16, look=-.5, jaw=.03, heat=0)][i]


if __name__ == '__main__':
    sheet('cinderjaw', cinderjaw, cinderjaw_pose)

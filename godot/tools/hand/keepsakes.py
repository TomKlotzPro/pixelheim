"""What the four of the five left behind, put up for good about the village (Keepsakes): Tam's ladle on Sela's pot, the last ingot in Hilda's fire, Oskar's shield over the gate, Liane's lantern on the shrine."""
import sys
from things_shapes import *
from furniture import coals, fire, forge_hearth, stand
from houses_town import smith

IRON, OAK = 'blackiron', 'oak'
BLUE = [('flame', 'soul'), ('ember', 'glacier'), ('tile', 'glacier')]


def blue(codes):
    """A fire's own colours, burning blue and white: tone for tone, a shade up where it was white in its heart."""
    out = codes.copy()
    for ramp, cold in BLUE:
        for t in range(8):
            out[codes == RAMP[ramp] * 8 + t] = C(cold, min(4, t + 1) if ramp == 'flame' else t)
    return out


def pot(frame, lit=True):
    """Black iron under three ash poles, wide enough for the street; by day its lid is on and the fire has been raked."""
    c, yy, xx = canvas(46, 52)
    g, mid = 47, 23
    ember = lit
    for x0, x1, t in ((mid + 1, mid + 3, 1),):                                   # the far pole, behind it all
        c.line(x0, 6, x1, g - 6, C(OAK, t)); c.line(x0 + 1, 6, x1 + 1, g - 6, C(OAK, 0))
    for k, (x, w) in enumerate(((9, 6), (15, 5), (27, 5), (32, 6))):              # what keeps the fire off the grass
        ball(c, x + w / 2, g - 1.4, w / 2 + .5, 2.6, S, (4, 3, 2, 1))
    if ember:
        coals(c, 12, 34, g - 4, g - 1, frame, 31, 1.1); fire(c, mid, g - 2, frame, .62)
    else:
        for x0, y0, x1, y1 in ((13, g - 1, 30, g - 4), (17, g - 4, 34, g - 1)):
            c.line(x0, y0, x1, y1, C('char', 2)); c.line(x0, y0 + 1, x1, y1 + 1, C('char', 0))
        c.rect(18, g, 28, g, C('ash', 3)); c.rect(21, g - 1, 26, g - 1, C('ash', 4))

    def iron(n):
        m = ball(n, mid, 30.5, 11, 9.5, IRON, (4, 3, 2, 1), within=yy > 24)
        n.fill(m & (yy > 37), IRON, np.where(xx < mid - 3, 2, 1) if not ember else 1)
        n.rect(mid - 7, 28, mid - 7, 32, C(IRON, 4))
        n.rect(mid - 12, 23, mid + 12, 25, C(IRON, 3)); n.rect(mid - 11, 23, mid + 11, 23, C(IRON, 4)); n.rect(mid - 11, 25, mid + 12, 25, C(IRON, 1))
        if not lit:
            lid = ellipse(n.h, n.w, mid, 23, 10.4, 4.6) & (yy < 23)
            n.fill(lid, IRON, 2); n.fill(lid & (xx < mid - 2), IRON, 3); n.fill(lid & ~move(lid, 1, 1) & (xx < mid + 3), IRON, 4); n.fill(lid & (xx > mid + 6), IRON, 1)
            n.rect(mid - 1, 16, mid + 1, 17, C(OAK, 3)); n.rect(mid - 1, 16, mid, 16, C(OAK, 5))
    lay(c, iron)
    if lit:                                                                      # what is in it, and never the same twice
        stew = ellipse(c.h, c.w, mid, 23.4, 9.6, 2)
        c.fill(stew & (yy <= 24), 'umber', 2); c.fill(stew & (yy == 22), 'umber', 1); c.fill(stew & (yy == 24), 'umber', 3)
        for k, (x, ramp, t) in enumerate(((-6, 'hair', 2), (3, 'leaf', 4), (6, 'hair', 3), (-2, 'leaf', 3))):
            c.rect(mid + x + (frame + k) % 2, 23, mid + x + 1 + (frame + k) % 2, 23, C(ramp, t))
        b = (-3, 1, 5, -5)[frame % 4]
        c.map(mid + b, 21, ['.4.', '434'], {q: C('umber', int(q)) for q in '34'})
    c.line(mid - 11, 23, mid, 12, C(IRON, 3)); c.line(mid + 11, 23, mid, 12, C(IRON, 1))        # its bail, and the chain
    for y in range(7, 13):
        c.dot(mid, y, C(IRON, 4 if y % 2 else 2))
    def pole(n, x1, tones):
        for i, t in enumerate(tones):
            n.line(mid + (x1 > mid) + i - 1, 3, x1 + i, g, C(OAK, t))
        n.rect(x1, g, x1 + 1, g, C(OAK, 1))
    lay(c, pole, 5, (5, 3)); lay(c, pole, 40, (4, 2))
    c.rect(mid - 2, 6, mid + 2, 8, C('canvas', 3)); c.rect(mid - 2, 6, mid + 1, 6, C('canvas', 5)); c.rect(mid - 2, 8, mid + 2, 8, C('canvas', 1))    # the lashing
    c.rect(11, 27, 13, 27, C(IRON, 4)); c.dot(10, 26, C(IRON, 4))                # a nail in the near pole, for the ladle
    ink(c)
    return c, [mid, 23]


def ladle():
    """Tam's, as long as an arm: the sailcloth on its handle is his own whipping. Hung by its hook (its foot is the nail)."""
    c, yy, xx = canvas(16, 30)
    c.map(3, 2, '''
...dd....
..d..c...
..d..c...
.....c...
....vwu..
....wvu..
....vwu..
....wvu..
....vwu..
....wvu..
....vwu..
.....dc..
.....dc..
.....dc..
.....dc..
.eddddc..
edddccb..
dddccbb..
.dccbb...
..bbb....'''.split(), key(blackiron='.bcde', canvas='..u.vw'))
    ink(c)
    out, facts = done(c, 6)
    return out, dict(facts, foot=[4, 3])


def marks():
    """Five marks in a plate of the same iron, one a friend, the fire still in them."""
    c, yy, xx = canvas(22, 12)
    c.rect(2, 2, 18, 8, C(IRON, 1)); c.rect(2, 2, 18, 2, C(IRON, 4)); c.rect(2, 2, 2, 8, C(IRON, 3)); c.rect(2, 8, 18, 8, C(IRON, 0))
    for k, (y0, y1) in enumerate(((4, 6), (3, 6), (4, 7), (3, 6), (4, 6))):
        for y in range(y0, y1 + 1):
            c.map(4 + 3 * k, y, ['o'], {'o': (C('ember', 5), C('soul', 3))})
    ink(c)
    return done(c, 10)


def shield():
    """Oskar's, dented by everything that ever wanted past him, and polished that morning. Hung by its strap over an arch."""
    c, yy, xx = canvas(27, 27)
    cx = cy = 13
    rim, face = ellipse(c.h, c.w, cx, cy, 9.4, 9.4), ellipse(c.h, c.w, cx, cy, 7.3, 7.3)
    q = (xx - cx) + (yy - cy)
    c.fill(rim, 'copper', np.select([q < -8, q < 0, q < 8], [5, 4, 3], 2))
    c.fill(rim & ~move(rim, -1, -1), 'copper', 1)
    c.fill(face, 'iron', np.select([q < -7, q < -1, q < 6], [5, 4, 3], 2))
    c.fill(face & ~move(face, 1, 1), 'iron', 1)                                   # the rim's shade on the face
    boss = ellipse(c.h, c.w, cx, cy, 3.1, 3.1)
    c.fill(grow(boss) & ~boss, 'iron', np.where(q > 0, 1, 3)); c.fill(boss, 'copper', np.select([q < -2, q < 2], [5, 4], 2))
    for x, y in ((13, 5), (21, 13), (13, 21), (5, 13)):                           # its rivets
        c.dot(x, y, C('copper', 1))
    c.line(8, 17, 11, 19, C('iron', 1)); c.line(9, 17, 12, 19, C('iron', 5)); c.line(17, 6, 19, 9, C('iron', 1)); c.line(16, 6, 18, 9, C('iron', 5))     # two of the dents
    c.glow = np.where(rim & (q < -9) & ~face, C('copper', 3), c.glow); c.glow = np.where(boss & (q < -2), C('copper', 4), c.glow)     # the gate's lamps on it
    ink(c)
    out, facts = done(c, cx)
    return out, dict(facts, foot=[out.w // 2, out.h // 2])


def lantern_high(frame):
    """Liane's storm-lantern on an iron staff, three stars etched in its glass: brass, and a light the wind has never found."""
    c, yy, xx = canvas(21, 34)
    x, glass = 10, slice(None)
    c.map(4, 2, '''
.....a.....
....dcb....
...d...b...
...d...b...
....dcb....
...edccb...
..eddccbb..
.eeddccbbb.
..gGhGhgg..
..GhwwhGg..
..hwWWwhG..
..GhwwhGh..
..gGhGhgg..
.eeddccbbb.
..ddccbbb..
...ccbbb...'''.split(), {**key(gold='abcde.'), 'g': (C('blue', 1), C('soul', 1)), 'G': (C('blue', 2), C('soul', 2)), 'h': (C('blue', 4), C('soul', 3)),
                          'w': (C('blue', 3), C('soul', 4 if frame % 2 else 3)), 'W': (C('soul', 4), C('soul', 4))})
    c.rect(x - 1, 18, x, 29, C(IRON, 3)); c.rect(x - 1, 18, x - 1, 29, C(IRON, 4)); c.rect(x + 1, 18, x + 1, 29, C(IRON, 1))
    c.rect(x - 3, 22, x + 3, 22, C(IRON, 3)); c.rect(x - 3, 23, x + 3, 23, C(IRON, 1))
    ink(c)
    return c, [x, 12]


def bowl():
    """A wooden bowl of Sela's, full."""
    c, yy, xx = canvas(13, 9)
    c.map(2, 2, ['.vUUvUv.', 'eeeeeeed', 'dccccccb', '.dcccbb.', '..cbbb..'], key(oak='.bcde', umber='..uvU'))
    ink(c)
    return done(c, 6)


def forge():
    """What burns on Hilda's hearth, blue and white over its coals, and what it lights of the open side at night; laid over her house, from the house's own foot."""
    house, about = smith()
    foot, out = about['foot'], []
    yy, xx = np.mgrid[0:house.h, 0:house.w]
    side = (xx >= 112) & (yy > 90)
    for f in range(6):
        c = Cel(house.w, house.h)
        old = side & (yy < 119) & (house.c // 8 == RAMP['flame']) & (xx > 128)
        c.c = np.where(old, C(T, 1), -1)                                          # the red fire is out: what stood behind it
        lights = side & (house.glow >= 0)
        c.c = np.where(lights & ~old, house.c, c.c)
        c.glow = np.where(lights, np.where(house.glow // 8 == RAMP['tile'], C('glacier', 0) + np.clip(house.glow % 8 - 1, 0, 2), blue(house.glow)), -1)
        for x, size, k in ((138, .5, 1), (152, .5, 3), (145, .82, 0)):
            fire(c, x, 118, (f + k) % 6, size)
        flames = np.isin(c.c // 8, [RAMP['flame'], RAMP['ember']]) & (yy < 119) & (xx > 128)
        c.c, c.glow = np.where(flames, blue(c.c), c.c), np.where(flames, blue(c.c), c.glow)
        for x in range(132, 159):                                                 # the coals keep their own colour, or it is no fire
            t = (2, 1, 2, 3, 1, 2)[(x // 2 + f) % 6]
            if (x + f // 2) % 5:
                c.c[118, x] = c.glow[118, x] = C('flame', t)
        out.append(c)
    ys, xs = np.nonzero(np.any([c.a for c in out], axis=0))
    cut, facts = done(out, foot[0])
    return cut, dict(facts, foot=[int(foot[0] + 1 - xs.min()), int(foot[1] + 1 - ys.min())], over=True)


def hearth():
    """The same fire in her own room, over the forge's hearth there (furniture.forge_hearth), its bed still red."""
    out = []
    for f in range(4):
        c = forge_hearth(f)
        yy, _ = np.mgrid[0:c.h, 0:c.w]
        high = yy < 32
        c.c, c.glow = np.where(high, blue(c.c), c.c), np.where(high, blue(c.glow), c.glow)
        out.append(c)
    return stand(out, 3, 1, flame=[24, 31], smoke=[24, 4])


def basket(frame):
    """An iron basket on three legs, for a smith whose roof is still on the ground: the same coals, the same blue."""
    c, yy, xx = canvas(28, 40)
    g, mid = 36, 13
    for x0, x1, t in ((8, 5, 3), (18, 21, 1), (13, 13, 2)):
        c.line(x0, 27, x1, g, C(IRON, t)); c.line(x0 + 1, 27, x1 + 1, g, C(IRON, max(0, t - 2)))
    fire(c, mid, 21, frame, 1.0)
    fire(c, mid - 4, 21, frame + 2, .6); fire(c, mid + 4, 21, frame + 4, .6)
    c.c, c.glow = blue(c.c), blue(c.glow)
    coals(c, 6, 20, 19, 23, frame, 77, 1.2)
    def iron(n):
        for y, half, t in ((22, 9, 3), (25, 8, 2), (28, 6, 2)):
            n.rect(mid - half, y, mid + half, y, C(IRON, t)); n.rect(mid - half, y, mid - 2, y, C(IRON, t + 1))
        for k, x in enumerate((-9, -5, 0, 5, 9)):
            n.line(mid + x, 20, mid + round(x * .7), 28, C(IRON, (4, 4, 3, 2, 1)[k]))
    lay(c, iron, line=(IRON, 0))
    ink(c)
    return c


def pieces():
    lit, cold, high = [pot(f) for f in range(4)], pot(0, False), [lantern_high(f) for f in range(4)]
    hot = [c for c, _ in lit]
    return {'pot': done(hot, 23, steams=lit[0][1]), 'pot_cold': done(cold[0], 23), 'ladle': ladle(), 'bowl': bowl(), 'marks': marks(), 'shield': shield(),
            'lantern': done([c for c, _ in high], 10, flame=high[0][1]), 'forge_blue': forge(), 'hearth_blue': hearth(), 'basket': done([basket(f) for f in range(6)], 13, flame=[13, 14])}


if __name__ == '__main__':
    pack('keepsakes', pieces(), sys.argv[1] if len(sys.argv) > 1 else WORLD)

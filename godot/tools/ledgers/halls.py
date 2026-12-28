"""Pixelheim from the hill at each of its five ages: ashes, hamlet, village, town, city. The title's own valley (tools/title)
seen from nearer by, from the night after the fire to the night when every window is lit; on the hill always the same cat,
and beside it a sprout that grows with the place. `python halls.py [0 1 2 3 4]` paints hall_N into art/."""
import math, os, sys
import numpy as np
sys.path.append(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
import ink
from first_scene import DAWN, DUSK, GOLDEN, NIGHT, _by_fire, cast, far, fore, paint, sky, valley
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../assets/ui/book/ledger')
HOUR = (NIGHT, DAWN, GOLDEN, DUSK, NIGHT)
AT, CLOUDS = (186, 128), (262, 76)                   # what of the title's valley and its clouds the view's corner shows
WIDE, TALL, SKY = 188, 104, 34                       # the view, and the foot of its sky
rnd, noise, oval, box = paint.rnd, paint.noise, paint.oval, paint.box
# A window's two pixels, by the hour; a chimney's smoke, its lit side and its shade.
LIT = {DUSK: ('fff0b4', 'ffc060'), NIGHT: ('ffeaa0', 'ffb347')}
PUFF = {DAWN: ('fff6ea', 'd9c6d6'), GOLDEN: ('fff3d8', 'd8c0b0'), DUSK: ('f0b0ac', 'a06a98'), NIGHT: ('6d83ae', '465a88')}


def lay(p, layer, hour, at, on=None):
    """What a layer of the title shows of itself in the view."""
    for (x, y), c in layer.px.items(): p.put({(x - at[0], y - at[1])}, paint.PAL[c][hour], on)


def air(p, age, hour):
    """All of the sky's colours in the little there is of it."""
    top = box(0, 0, WIDE, SKY); s = sky.sky()
    for x, y in top:
        c = s.px[x + AT[0], paint.SEA - (SKY - 1 - y) * 4]; p.px[x, y] = paint.PAL['sky11' if c[:3] == 'sun' else 'sky8' if c[:4] == 'moon' else c][hour]
    if age in (1, 2, 3): lay(p, sky.clouds_far(), hour, CLOUDS, top)
    if not age % 4:
        for i in range(26): p.put({(int(rnd(i, 1, 4) * WIDE), int(rnd(i, 2, 4) ** 1.4 * 26))}, 'dfe8f0' if i % 4 == 0 else '7f9ac0')
    if age == 4:
        p.veil(oval(56, 13, 7.4, 7.4), '8fb0d4', .26)
        p.put(oval(56, 13, 5, 5), 'dfe6de'); p.put(oval(55.4, 12.4, 4.4, 4.4), 'fdfbee'); p.put(oval(54.4, 11.6, 1.4, 1.1) | oval(57.4, 13.6, 1.2, 1), 'dfe6de')


def mount(p, hour):
    """The mountain it all began on, half as big as on the title: further off. And the hills at its foot."""
    far_off = far.range_().px
    for x in range(74, WIDE):
        for y in range(SKY):
            four = [c for c in (far_off.get((144 + 2 * x + i, 54 + 2 * y + j)) for i in (0, 1) for j in (0, 1)) if c]
            if len(four) > 1: p.px[x, y] = paint.PAL[max(four, key=four.count)][hour]
    q = paint.Layer(WIDE, TALL); m = paint.under([(74, 34), (88, 31), (104, 32.4), (120, 30), (138, 31.6), (156, 29), (174, 31), (190, 28)], 74, WIDE, SKY + 2)
    q.tone(m, paint.FARH, lambda x, y: 1.6 + (noise(x / 5, y / 2, 3) - .5) * 1.6); lay(p, q, hour, (0, 0))


def puffs(p, x, y, hour, on):
    """A chimney's: a thread that sways, thickens and breaks up as the evening's wind takes it."""
    for i in range(15):
        u = i / 15; cx = x - 6 * u ** 1.6 + math.sin(u * 8 + x) * (.3 + 1.5 * u); w = .4 + 1.1 * math.sin(math.pi * min(1, .08 + u * .9))
        if u > .55 and noise(i / 1.7, x, 9) < (u - .55) * 1.5: continue
        for a in range(round(cx - w), round(cx + w) + 1): p.put({(a, y - i)}, PUFF[hour][0 if a < cx - w * .1 else 1], on)


def reek(p, x, y, n):
    """What still smoulders: a thread, lit at its foot, that the night takes."""
    for i in range(30):
        u = i / 30; cx = x - 7 * u ** 1.8 + math.sin(u * 7 + n) * (.3 + 2.2 * u); w = .4 + 1.3 * math.sin(math.pi * min(1, .05 + u * .95))
        if u > .45 and noise(i / 2, n, 9) < (u - .45) * 1.5: continue
        p.put({(a, y - i) for a in range(round(cx - w), round(cx + w) + 1)}, ('8a4c56', '5f4668', '4c4c76', '43527e', '3d4d78')[int(u * 5)])


def lamps(seen): return [(x - AT[0], y - AT[1], kind) for x, y, kind in valley.LAMPS if (x - AT[0], y - AT[1]) in seen]


def by_fire(p, warm, seen):
    """What the one fire shows of the night: `warm`, the same view at dusk, through violet and never through grey."""
    a, b, _ = next(q for q in lamps(seen) if q[2] == 'f'); tone = lambda c: np.array([int(c[i:i + 2], 16) for i in (0, 2, 4)], float)
    for x, y in seen:
        c = tone(p.px[x, y]); k = 1.15 * (1 - (math.hypot(x - a, (y - b) * 1.5) / 38) ** 2)
        if c[0] > c[2] or k <= 0: continue  # painted lit already, or too far
        k = math.floor((k + (noise(x / 6, y / 2, 5) - .5) * .12) * 7) / 7
        if k > 0: p.px[x, y] = ''.join('%02x' % round(v) for v in _by_fire(c, tone(warm.px[x, y]), min(1, k)))


def shine(p, hour, seen):
    """Every window and lamp itself."""
    if hour not in LIT: return
    a, b = LIT[hour]
    for x, y, kind in lamps(seen):
        if kind == 'w': p.veil(oval(x + .5, y + 1, 2.4, 2.4) & seen, 'ff9a48', .2); p.put({(x, y)}, a); p.put({(x, y + 1)}, b)
        if kind == 'l':
            for r, k in ((4.6, .16), (2.6, .24)): p.veil(oval(x + .5, y + .5, r, r) & seen, 'ffac58', k)
            p.put({(x - 1, y), (x + 1, y)}, b); p.put({(x, y)}, 'fff6cc')


def knoll(age):
    """The hill we look from, whoever sits on it, and what was planted there the week after the fire."""
    q = paint.Layer(WIDE, TALL); top = [(-4, 79), (18, 78), (38, 82), (58, 90), (80, 104)]; m = paint.under(top, -4, 80, TALL); ys = paint.heights(top)
    q.tone(m, paint.HILL, lambda x, y: (.9 if age else 2.6) + max(0, y - ys.get(x, 104)) * .13 + (noise(x / 14, y / 4, 7) - .5) * 1.7); q.runs(m, 4); q.put({(x, y) for x, y in m if (x, y - 1) not in m}, paint.HILL[0 if age else 1])
    for i, (x, y) in enumerate(((7, 88), (20, 93), (46, 90), (30, 99), (57, 97), (12, 99), (42, 100))): fore.clump(q, x, y, min(2, i % 3), q.px.get((x, y), paint.HILL[3]), rnd(i, 5), m)
    for x, y, c in ((50, 94, 0), (15, 95, 1), (37, 95, 0), (24, 98, 3), (60, 99, 0), (44, 97, 1), (8, 93, 3), (54, 99, 3), (33, 91, 0), (47, 101, 2))[:(0, 0, 3, 6, 10)[age]]: fore.flower(q, x, y, 2 + x % 2, c)
    plant(q, age); c = cast.cat_frame(0)
    for (x, y), name in c.px.items(): q.px[x + 21, y + 61] = name
    return q


def plant(q, age):
    x, foot = 12, 81
    if not age:
        q.put(box(x, foot - 5, 1, 6), paint.HILL[3]); q.put({(x - 1, foot - 6), (x - 2, foot - 6), (x - 3, foot - 7), (x - 2, foot - 7), (x + 1, foot - 7), (x + 2, foot - 7), (x + 3, foot - 8), (x + 2, foot - 8)}, paint.HILL[1]); q.put({(x - 3, foot - 7), (x + 3, foot - 8)}, paint.HILL[0]); return
    high, r, w = ((9, 4.4, 1), (16, 8.4, 2), (25, 13, 3), (34, 17, 4))[age - 1]
    trunk = paint.poly((x - w * .7, foot + 1), (x - w * .4, foot - high), (x + w * .5, foot - high), (x + w * .8 + 1, foot + 1)); q.put(trunk, paint.WOOD[3]); q.put({(a, b) for a, b in trunk if (a - 1, b) not in trunk}, paint.WOOD[2])
    if age == 1: valley.crown(q, x + .5, foot - high + 3, r, 1, 4); return
    for i, (a, b, k, t) in enumerate(((.5, -.1, .5, 3), (-.55, -.05, .52, 2), (0, .22, .5, 3), (.42, -.55, .5, 2), (-.4, -.6, .54, 1), (.02, -.3, .56, 2), (-.04, -.9, .5, 1), (.62, .24, .36, 3), (-.72, .26, .36, 2))): valley.crown(q, x + a * r, foot - high + (b + .55) * r, k * r, t, i + 3)


def ground(age, hour):
    """All but the hill we stand on, and where the chimneys are."""
    p = ink.Plate(WIDE, TALL); air(p, age, hour); q = far.lands(); q.px = {(x, y): c for (x, y), c in q.px.items() if y > 146 or x < 200}  # the lighthouse would stand cut at the brim
    lay(p, q, hour, AT); mount(p, hour); lay(p, valley.valley(age), hour, AT); return p


def view(age):
    hour = HOUR[age]; p = ground(age, hour); t = p.torn(50, 11); near = knoll(age); seen = p.px.keys() - near.px.keys()
    if age == 4: valley.LAMPS.extend((x, y, 'l') for x, y in ((326, 183), (338, 182), (349, 179), (358, 175), (368, 171)))  # the avenue, on to the mountain's gate
    if not age: by_fire(p, ground(age, DUSK), seen)
    shine(p, hour, seen)
    for i, (x, y) in enumerate(valley.SMOKE):
        if age: puffs(p, x - AT[0], y - AT[1], hour, seen)
        elif i % 2 == 0: reek(p, x - AT[0], y - AT[1], i)
    lay(p, near, hour, (0, 0)); p.px = {q: c for q, c in p.px.items() if q in t}
    p.dry(t, '9ab0d8') if hour == NIGHT else p.fringe(t); return p


if __name__ == '__main__':
    for a in map(int, sys.argv[1:] or '01234'): view(a).image().save(os.path.join(OUT, 'hall_%d.png' % a))

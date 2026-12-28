"""The seven crystals of the west gallery (scripts/features/singing_crystals): each dark, then alight from within. Big ones sing low.
Packed with dungeon_more.py's own."""
from dungeon_things import *

# Each: how wide and tall its drawing is, its ramp, and its shards (foot's x, tip's x, tall, half its width), the farthest first.
SINGERS = {
    'singer_1': (74, 84, 'soul', [(20, 8, 40, 4.4), (56, 69, 44, 4.6), (28, 19, 60, 6), (49, 55, 64, 6.4), (38, 37, 78, 8.6), (24, 13, 26, 4), (54, 61, 24, 4.2), (43, 47, 34, 5), (32, 29, 22, 4)]),
    'singer_2': (46, 60, 'umbra', [(14, 5, 34, 4), (32, 41, 30, 4), (23, 25, 54, 7), (15, 11, 22, 3.6), (30, 35, 24, 4), (22, 20, 17, 3.4)]),
    'singer_3': (46, 56, 'water', [(31, 39, 38, 4.4), (14, 7, 28, 3.8), (22, 19, 50, 6.8), (31, 36, 20, 3.6), (17, 13, 20, 3.8), (25, 27, 14, 3)]),
    'singer_4': (38, 46, 'petal', [(11, 4, 24, 3.4), (26, 34, 28, 3.6), (18, 20, 41, 5.8), (12, 9, 14, 3), (25, 28, 17, 3.2)]),
    'singer_5': (38, 44, 'gel', [(26, 33, 22, 3.4), (12, 6, 27, 3.6), (19, 17, 39, 5.6), (25, 29, 13, 3), (14, 11, 14, 3)]),
    'singer_6': (30, 32, 'crown', [(20, 26, 17, 2.8), (10, 5, 15, 2.8), (15, 16, 27, 4.4), (19, 22, 10, 2.4)]),
    'singer_7': (28, 30, 'scorched', [(9, 4, 16, 2.8), (18, 23, 14, 2.6), (14, 13, 25, 4.2), (10, 8, 9, 2.2)]),
}


def shard(c, x, tip, tall, half, ramp, y, seed):
    """One crystal from its foot (x, y) to its tip: a side in the light, a face, a side in the shade, cut to a point off its middle."""
    yy, xx = np.mgrid[0:c.h, 0:c.w].astype(float)
    axis = np.array([tip - x, -tall], float); long = np.hypot(*axis); axis /= long
    dx, dy = xx - x, yy - y
    s, t = dx * axis[0] + dy * axis[1], dx * -axis[1] + dy * axis[0]
    neck = long - half * 2.1
    past = np.clip((s - neck) / (long - neck), 0, 1)
    left, right = -half + past * half * .8, half - past * half * 1.2
    m = (s > -half * .5) & (s <= long) & (t >= left) & (t <= right)
    a, b = left + (right - left) * .27, left + (right - left) * .66
    up = np.clip(s / long, 0, 1)
    side = np.where(t < a, 0, np.where(t < b, 1, 2))
    tone = np.choose(side, (3.7, 2.7, 1.3)) + (up - .45) * 1.5 + (past > 0) * np.choose(side, (.9, .5, .1))
    g = rng(seed)
    for _ in range(max(2, int(long / 13))):  # where it stopped growing for a while
        at = g.uniform(.12, .8) * long
        tone -= (np.abs(s - at + t * g.uniform(-.5, .5)) < .55) * np.choose(side, (.8, 1.1, .5))
    for _ in range(max(1, int(long / 22))):  # and a flaw that holds the light
        at, wide = g.uniform(.2, .75) * long, g.uniform(3, 7)
        tone += (np.abs(s - at - t * 1.6) < wide / 2) * (side == 1) * .9
    top = 5 if len(PAINTBOX[ramp]) > 5 else 4
    tone = np.clip(np.round((tone - (.75 if ramp == 'soul' else 0)) * (top / 5.)), 0, top).astype(int)
    c.fill(grow(m) & ~m, ramp, 0)
    c.fill(m, ramp, tone)
    edge = m & (side == 0) & (move(side, -1, 0) == 1)
    c.fill(edge & (up > .2), ramp, top)
    c.fill(m & (side == 2) & ~move(m, -1, 0), ramp, 0)


def singer(name):
    w, h, ramp, shards = SINGERS[name]
    c = Cel(w, h)
    y = h - 7
    for i, (x, tip, tall, half) in enumerate(shards):
        shard(c, x, tip, tall, half, ramp, y - (2 if i < len(shards) // 3 else 0) + (i > len(shards) // 2) * 1, 40 + i)
    out = []
    for lit in (False, True):
        one = Cel(w, h); one.c = c.c.copy()
        if not lit:  # stone but for a line of its colour where the light would run
            tones, ramps = one.c % 8, one.c // 8
            one.c = np.where(one.c < 0, one.c, np.where(tones >= 4, ramps * 8 + tones - 2, np.where(tones >= 2, C('jet', 1) + np.maximum(tones - 2, 0), C('jet', 0))))
        rubble(one, y, ramp if lit else None, w)
        out.append(framed(one))
    return out, {'foot': [w // 2, h - 3], 'cells': [0, 0], 'lies': 'stand'}


def rubble(c, y, glow, seed):
    """The rock it broke out of, in stones about its foot; `glow`: the ramp of the light on them, None for none."""
    g = rng(seed)
    row = [(x, y + 2.6 + g.uniform(-1.2, .8), g.uniform(2.6, 4.8)) for x in np.arange(6, c.w - 5, 4.6)]
    for x, at, r in sorted(row, key=lambda one: one[1] - one[2] * .3):
        mid = 1 - abs(x - c.w / 2) / (c.w / 2)  # higher about the middle
        m = poly(c.h, c.w, [(x - r, at + 1.4), (x - r * .75, at - r * .35), (x - r * .1, at - r * (.55 + .4 * mid)), (x + r * .7, at - r * .3), (x + r, at + 1.2), (x + r * .3, at + 2.4), (x - r * .5, at + 2.4)])
        c.fill(grow(m) & ~m, 'pit', 0)
        c.fill(m, 'pit', 1)
        top = m & ~move(m, 0, 1)
        c.fill(top | (m & ~move(m, 1, 0)), 'pit', 2)
        if glow:
            c.fill(top, glow, 2 if mid < .45 else 3)


def singers():
    return {name: singer(name) for name in SINGERS}


if __name__ == '__main__':  # python singers.py OUT.png: a look at them, dark over alight
    import sys
    from PIL import Image
    out = Image.new('RGBA', (330, 180), (64, 40, 40, 255))
    x = 4
    for name, (cels, about) in singers().items():
        for row, cel in enumerate(cels):
            im = cel.image()
            out.alpha_composite(im, (x, 88 + row * 88 - im.height))
        x += im.width + 3
    out.resize((out.width * 5, out.height * 5), Image.NEAREST).save(sys.argv[1])

"""What one sees from Vesna's bench (features/isle_smoke, GlassBench): her wall, the mountain's mouth at arm's length, the jars of
grain, and by the window what hangs in it. A whole screen, 427 x 240, and its window again by day. `python isle_smoke_bench.py` draws
assets/world/isle_smoke_bench.png and isle_smoke_window.png."""
from isle_smoke import *


# The window's glass on the screen: what GlassBenchScreen lays over it by day.
PANE = (277, 29, 368, 119)


def bench_view(day=False):
    c, yy, xx = canvas(427, 240)
    h, w = c.h, c.w
    n, fine = noise(h, w, 40, 2, 22), noise(h, w, 11, 3, 6)
    far = np.hypot((xx - 64) / 250., (yy - 112) / 170.) + (n - .5) * .22
    c.rect(0, 0, w, h, C('cinder', 0))
    # the wall, rough-hewn blocks: each takes the fire on the side that faces it
    g = rng(12)
    for j, y in enumerate(range(0, 190, 24)):
        x = -int(g.integers(0, 30))
        while x < w:
            long = int(g.integers(28, 52))
            m = (xx >= x + 1) & (xx < x + long) & (yy >= y + 1) & (yy < y + 24) & (fine + .6 * (np.minimum(xx - x, x + long - xx) > 2) > .42)
            c.fill(m, 'rust', np.where(far < .5, 2, np.where(far < .8, 1, 0)))
            c.fill(m & (far >= .8), 'cinder', 1)
            c.fill(m & ((xx < x + 3) | (yy < y + 3)) & (far < .95), 'rust', np.where(far < .5, 3, 1))
            x += long
    # the window, and the evening in it, or the day
    wx, wy = 322, 74
    arch = lambda a, b: ((np.abs(xx - wx) <= a) & (yy >= wy) & (yy < wy + b)) | (ellipse(h, w, wx, wy, a, a) & (yy < wy))
    c.fill(arch(53, 51), 'basalt', 1); c.fill(arch(50, 49), 'basalt', 2); c.fill(arch(50, 49) & (xx < wx - 30), 'basalt', 3)
    sky = arch(44, 44)
    swell = sky & (yy > 92) & (noise(h, w, 14, 8, 2) > .62)
    if day:
        heaped = noise(h, w, 34, 11, 9) - np.abs(yy - 66) / 90.
        c.fill(sky, 'blue', np.clip((yy - 30) // 22 + 2, 2, 3)); c.fill(sky & (heaped > .44), 'ice', np.where(heaped > .5, 5, 4))
        c.fill(sky & (yy > 92), 'water', 2); c.fill(swell, 'water', 3)
    else:
        c.fill(sky, 'midnight', np.clip((yy - 30) // 24, 0, 3))
        c.fill(sky & (yy > 92), 'midnight', 1); c.fill(swell, 'midnight', 2)
    for _ in range(26):
        x, y = int(g.integers(wx - 42, wx + 42)), int(g.integers(34, 84))
        if sky[y, x]:
            star = C('midnight', 5 if g.random() < .4 else 4)
            if not day:
                c.dot(x, y, star)
    isle = sky & (yy > 92 - 9 * np.exp(-((xx - wx + 16) / 11.) ** 2) - 3 * (np.abs(xx - wx + 14) < 22)) & (yy < 93)
    c.fill(isle, *(('slate', 2) if day else ('midnight', 0)))
    level(c, wx - 54, wy + 45, wx + 54, wy + 51, 3, 4)
    for x, r, cord, ramp in ((wx - 27, 7, 15, 'gold'), (wx - 5, 5, 27, 'umbra'), (wx + 14, 8, 11, 'soul'), (wx + 33, 5, 24, 'jelly')):
        globe(c, x, wy - 42 + cord + r + abs(x - wx) * .5, r, ramp, cord + int(abs(x - wx) * .2))
    # the mouth: brick, then the mountain
    ring = lambda r: ellipse(h, w, 52, 112, r, r * 1.06)
    c.fill(ring(83), 'cinder', 0)
    ang = np.degrees(np.arctan2(112 - yy, xx - 52)) % 360
    brick = (ang // 14).astype(int)
    c.fill(ring(80), 'rust', 2 + (brick % 3 == 0) + ((xx > 92) & (yy < 112)))
    c.fill(ring(80) & (ang % 14 < 1.4), 'rust', 0); c.fill(ring(65), 'rust', 0); c.fill(ring(67) & ~ring(64), 'flame', 1)
    wob = (noise(h, w, 26, 20, 16) - .5) * 20
    q = np.hypot(xx - 42, (yy - 126) * .95) + wob
    for r, t in ((99, 0), (50, 1), (34, 2), (20, 3), (9, 4)):
        c.fill(ring(62) & (q < r), 'flame', t)
    for x, r in ((4, 11), (20, 9), (38, 12), (58, 9), (74, 8), (88, 7)):
        ball(c, x, 169 - abs(x - 46) * .28, r, r * .7, 'ember', (5, 4, 3, 1))
    # the bench, a slab burnt by forty years of elbows, and on it the jars
    m = yy >= 186
    c.fill(m, 'timber', np.where(far < .55, 3, np.where(far < .95, 2, 1)))
    c.fill(m & (yy < 190), 'timber', np.where(far < .7, 5, np.where(far < 1.1, 4, 3)))
    c.fill(m & ((yy == 203) | (yy == 221) | (yy == 222)), 'timber', 0)
    for _ in range(38):
        x, y, long = int(g.integers(0, w)), int(g.integers(193, 238)), int(g.integers(8, 34))
        c.shade((yy == y) & (xx >= x) & (xx < x + long), -1)
    for x, y, rx in ((212, 198, 13), (300, 212, 9), (96, 205, 10)):
        burn = ellipse(h, w, x, y, rx, 3); c.shade(burn, -1)
    for i, ramp in enumerate(GLASS):
        x = 130 + i * 21
        jar = (xx >= x) & (xx < x + 17) & (yy >= 171) & (yy < 190) & ~((yy > 187) & ((xx < x + 1) | (xx > x + 15)))
        c.fill(jar, 'slate', 3); c.fill(jar & (xx < x + 2), 'slate', 5); c.fill(jar & (xx > x + 14), 'slate', 2)
        full = (xx >= x + 2) & (xx < x + 15) & (yy >= 177 + (i * 3 % 4)) & (yy < 188)
        c.fill(full, ramp, np.where(fine > .55, 3, 2)); c.fill(full & (xx > x + 11), ramp, 1)
        c.rect(x - 1, 169, x + 17, 171, C('copper', 3)); c.rect(x - 1, 171, x + 17, 171, C('copper', 1)); c.rect(x + 1, 169, x + 6, 169, C('copper', 4))
        c.rect(x + 3, 174, x + 3, 183, C('plaster', 5))
    # the two posts the pipe lies on
    for x in (262, 372):
        post(c, x, 128, 188, (4, 3, 1)); c.rect(x - 4, 124, x - 2, 130, C('soot', 3)); c.rect(x + 5, 124, x + 7, 130, C('soot', 2)); c.rect(x - 4, 129, x + 7, 132, C('soot', 2))
    return c


if __name__ == '__main__':
    bench_view().image().save(os.path.join(WORLD, 'isle_smoke_bench.png'))
    bench_view(day=True).image().crop(PANE).save(os.path.join(WORLD, 'isle_smoke_window.png'))

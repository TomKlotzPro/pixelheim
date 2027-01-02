"""The stars over Pixelheim, the evening every lamp in it is out (features/sit/sit_sky.gd): the whole river of them, and under it the roofs of the square as
somebody stood on it sees them, with nothing lit. `python3 godot/tools/hand/sit_sky.py` paints assets/sit/sky.png (640 x 520: the sky first, the roofs low)
and roofs.png, what stands before it; stars.json: the stars that breathe."""
import json
import os

import numpy as np
from PIL import Image

from kit import noise, rng

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'assets', 'sit')
W, H = 640, 520
NIGHT = '080918 0b0c20 0f112a 141836 1a2044 212a53 2a3662 354472 435481'.split()  # from overhead down to the roofs
RIVER = '1d2149 2a2c5e 3c3a74 544c89 7466a0 9c8bb9 c9b6cf'.split()
RIFT = '0c0c1e 12122a'.split()
STARS = '7892ba a0b4cd cfd8e0 f4f0dc ffe9b8 bcd4ff'.split()
ROOF = '05060f 080a17 0c1020 121a30 1b2742'.split()


def ink(code):
    return np.array([int(code[i:i + 2], 16) for i in (0, 2, 4)], np.uint8)


def flat(tones, v):
    """`v` (0..len) in whole tones."""
    return np.array([ink(t) for t in tones])[np.clip(v.astype(int), 0, len(tones) - 1)]


def sky():
    y, x = np.mgrid[0:H, 0:W].astype(float)
    wave = noise(H, W, 90, 4, 16) - .5
    px = flat(NIGHT, (y / 440) ** 1.35 * 7.9 + wave * .9)
    # the river: up from the mountain's shoulder to the far corner, wide and broken, with its own dark bank down the middle
    a = np.array((.62, -.785))
    u, v = (x - 210) * a[0] + (y - 400) * a[1], (x - 210) * a[1] - (y - 400) * a[0]
    bend = 26 * np.sin(u / 130.)
    off = v + bend
    clouds = .42 * noise(H, W, 44, 11, 30) + .3 * noise(H, W, 17, 12, 13) + .18 * noise(H, W, 7, 13) + .1 * noise(H, W, 3.2, 14)
    wide = 66 + 16 * np.sin(u / 90. + 1)
    thick = np.exp(-(off / wide) ** 2) * (.3 + 1.25 * clouds) * np.clip((500 - y) / 170, 0, 1)
    dust = np.exp(-((off - 6 - 15 * np.sin(u / 47.)) / (10 + 13 * noise(H, W, 30, 21))) ** 2) * (.2 + 1.5 * noise(H, W, 15, 22) ** 1.3)
    dust += .5 * np.exp(-((off + 30 - 9 * np.sin(u / 30.)) / (4 + 9 * noise(H, W, 22, 23))) ** 2) * noise(H, W, 11, 24)
    light = np.clip(thick - .62 * dust, 0, 1.3)
    steps = (.2, .31, .42, .53, .65, .79, .95)
    grey = lambda c: c[..., 0] * .3 + c[..., 1] * .6 + c[..., 2] * .1
    for n, at in enumerate(steps):  # it only ever adds light
        m = (light > at) & (grey(px.astype(float)) < grey(ink(RIVER[n]).astype(float)))
        px[m] = ink(RIVER[n])
    # every star there is
    g = rng(77)
    alive = []
    for n in range(11000):
        sx, sy = int(g.integers(0, W)), int(470 * g.random() ** 1.1)
        near = np.exp(-(off[sy, sx] / 96) ** 2)
        if g.random() > .1 + .62 * near - .3 * min(1, dust[sy, sx]):
            continue
        big = g.random()
        tone = STARS[0 if big < .6 else 1 if big < .86 else 2 if big < .96 else int(g.integers(3, 6))]
        px[sy, sx] = ink(tone)
        if big > .93:
            alive.append([sx, sy, STARS.index(tone)])
    for n in range(34):  # those that have names
        sx, sy = int(g.integers(6, W - 6)), int(8 + 400 * g.random())
        tone = ink(STARS[3 + n % 3])
        px[sy:sy + 2, sx:sx + 2] = tone
        alive.append([sx, sy, 3 + n % 3, 2])
    return px, alive


def shape(d, pts):
    return [(round(a), round(b)) for a, b in pts]


def roofs():
    """What the square's own roofs cut out of it: the hall and its bell, the inn, thatch and slates, the big oak, and the mountain behind them."""
    from PIL import ImageDraw
    far = Image.new('RGBA', (W, H)); d = ImageDraw.Draw(far)
    top = [(0, 470), (60, 452), (110, 440), (150, 418), (176, 392), (196, 366), (210, 352), (222, 356), (236, 350), (250, 366), (268, 392), (300, 420), (352, 440), (430, 452), (520, 446), (640, 462)]
    d.polygon(top + [(W, H), (0, H)], fill='#131a38')
    for k in range(len(top) - 1):  # its lit side: the river's own light
        (ax, ay), (bx, by) = top[k], top[k + 1]
        if by < ay:
            d.line([(ax, ay), (bx, by)], fill='#26315a')
    near = Image.new('RGBA', (W, H)); d = ImageDraw.Draw(near)
    def house(x, w, eave, ridge, tone, hip=10, chimney=None, rim='#1b2742'):
        d.polygon([(x - 6, eave), (x + hip, ridge), (x + w - hip, ridge), (x + w + 6, eave)], fill=tone)
        d.rectangle([x, eave, x + w, H], fill=tone)
        d.line([(x + hip, ridge), (x + w - hip, ridge)], fill=rim); d.line([(x - 6, eave), (x + hip, ridge)], fill=rim)
        if chimney:
            cx, cw, ch = chimney
            d.rectangle([x + cx, ridge - ch, x + cx + cw, ridge + 8], fill=tone); d.rectangle([x + cx - 1, ridge - ch, x + cx + cw + 1, ridge - ch + 2], fill=tone)
            d.line([(x + cx - 1, ridge - ch), (x + cx + cw + 1, ridge - ch)], fill=rim); d.line([(x + cx, ridge - ch), (x + cx, ridge)], fill=rim)
    a, b, c = '#0c1022', '#090c1a', '#060813'
    house(300, 84, 462, 432, a, 20, (56, 8, 14)); house(6, 76, 466, 440, a, 16, (14, 8, 12)); house(560, 90, 462, 430, a, 14, (30, 8, 12))
    house(96, 104, 476, 444, b, 16, (74, 10, 18)); house(402, 128, 474, 434, b, 18, (18, 10, 18)); d.polygon([(470, 452), (492, 424), (514, 452)], fill=b); d.line([(470, 452), (492, 424)], fill='#1b2742')
    # the hall, and the bell tower with no clapper in its bell
    house(216, 148, 484, 446, c, 22)
    d.rectangle([276, 396, 304, 486], fill=c); d.polygon([(270, 398), (290, 366), (310, 398)], fill=c); d.line([(270, 398), (290, 366)], fill='#22305a')
    d.rectangle([281, 402, 299, 418], fill='#22305a'); d.polygon([(286, 404), (294, 404), (297, 415), (283, 415)], fill=c)  # the sky through it, and the bell
    d.line([(290, 352), (290, 366)], fill=c); d.polygon([(284, 356), (297, 353), (297, 359)], fill=c)
    # the oak
    g = rng(5)
    for n in range(46):
        t = g.random() * 2 * np.pi; r = 34 * g.random() ** .5
        cx, cy, k = 590 + r * 1.3 * np.cos(t), 436 + r * np.sin(t) * .9, 9 + 8 * g.random()
        d.ellipse([cx - k, cy - k * .8, cx + k, cy + k * .8], fill=c)
    d.rectangle([584, 460, 596, H], fill=c)
    d.rectangle([0, 492, W, H], fill='#05060f')
    far.alpha_composite(near)
    return far


if __name__ == '__main__':
    px, alive = sky()
    Image.fromarray(px).save(os.path.join(OUT, 'sky.png'), optimize=True)
    roofs().save(os.path.join(OUT, 'roofs.png'), optimize=True)
    with open(os.path.join(OUT, 'stars.json'), 'w') as out:
        out.write('{"stars": [%s]}\n' % ', '.join(json.dumps(one) for one in alive[::3][:160]))

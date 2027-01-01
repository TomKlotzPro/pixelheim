"""The morning on the cliff (features/isle_gulls, PufflingDawn): four skies and four seas from the last of the night to broad day, which
the game fades one into the next as each young one goes; the cliff with its turf, in the dark and in the sun; the young one falling, and
flying. `python isle_gulls_dawn.py [LOOK.png]` draws assets/world/isle_gulls_dawn/."""
import sys
from PIL import Image
from isle_gulls import *

W, H, LINE = 440, 248, 146                      # the screen's 427 x 240 and a little; the horizon
OUT = os.path.join(WORLD, 'isle_gulls_dawn')
rgb = lambda s: [tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) for h in s.split()]
SUN = (318, LINE)
SKIES = [rgb('121838 18214a 213060 2f4376 455a8a 6a6f9a 9a8299 c89a92 e2ad8c'), rgb('212c5c 2f4176 48598e 6f739f a083a2 d2939a f0aa8a fcc586 ffdc92'),
         rgb('3c5c98 5179aa 7398b6 a0b2b6 d0c5aa f0d198 fddc8a ffe896 fff4b8'), rgb('4d93c6 62a5cf 7bb7d6 98c8da b5d8dc d0e4d8 e6ecd2 f6f2cf fffadf')]
CLOUDS = [rgb('1a2148 2a325f 5a5682 a77f8c'), rgb('54497c 8d5f88 d97f84 ffb487'), rgb('9a7890 d8927c ffc27a ffeaa4'), rgb('a9c3d6 cfdfe4 f0f2ea fffdf2')]
SEAS = [rgb('8a7890 55608c 394a78 27375f 1b294e 142040'), rgb('e0a08c 9a7c98 636a94 42507f 2f3c69 232e56'),
        rgb('ffdc98 d5b69c 8f9aa8 5a7f9a 3b6586 2a4d70'), rgb('d8ece0 8fcbd0 5bb0c0 3f95ae 307d9b 246584')]


def wash(shape, tones, where, seed, sy, soft):
    """Flat tones from the first to the last as `where` goes from 0 to 1, their edges drawn long and uneven."""
    h, w = shape
    t = where * len(tones) + (noise(h, w, 60, seed, sy) - .5) * soft
    return np.array(tones, np.uint8)[np.clip(t, 0, len(tones) - 1).astype(int)]


def sky(k):
    yy, xx = np.mgrid[0:LINE + 2, 0:W]
    away = np.hypot((xx - SUN[0]) / 300., 0)
    where = (yy / LINE) ** 1.15 - .22 * away * (yy / LINE)
    im = wash((LINE + 2, W), SKIES[k], where, 3, 5, .9)
    # long bars of cloud, their undersides to the sun; the same ones all morning
    dense = .62 * noise(LINE + 2, W, 92, 11, 11) + .38 * noise(LINE + 2, W, 30, 12, 4)
    band = .09 * np.exp(-((yy - 52) / 18.) ** 2) + .07 * np.exp(-((yy - 104) / 13.) ** 2) - .07 * np.exp(-((yy - 138) / 9.) ** 2) - .05 * (yy < 18)
    m = tidyup(dense + band > .635)
    deep = np.zeros_like(yy)
    for d in range(1, 12):                       # how much cloud lies under each pixel of it
        deep += np.logical_and.reduce([move(m, 0, -q) for q in range(1, d + 1)]) if d < 7 else 0
    near = np.clip(1.15 - away * 1.3, 0, 1)
    tone = np.where(deep < 1 + 2 * near, 3, np.where(deep < 3 + 2 * near, 2, np.where(deep < 6, 1, 0)))
    tone = np.where(near < .35, np.minimum(tone, 2), tone)
    c = np.array(CLOUDS[k], np.uint8)[tone]
    im = np.where(m[..., None], c, im)
    if k == 0:                                   # the last stars
        g = rng(8)
        for _ in range(46):
            x, y = int(g.integers(0, W)), int(g.integers(0, 70))
            if not m[y, x]:
                im[y, x] = (200, 206, 226) if g.random() < .4 else (104, 118, 160)
    return Image.fromarray(im)


def tidyup(m):
    for _ in range(2):
        n = sum(move(m, dx, dy).astype(int) for dx in (-1, 0, 1) for dy in (-1, 0, 1))
        m = n >= 5
    return m


def sea(k):
    h = H - LINE
    yy, xx = np.mgrid[0:h, 0:W]
    im = wash((h, W), SEAS[k], (yy / h) ** .62, 21, 3, .8)
    g = rng(5)
    for _ in range(330):                         # its strokes, longer as they come near
        y = int(h * g.random() ** 1.5); x = int(g.integers(0, W)); n = int(3 + y * .22 * (1 + g.random()))
        i = int(np.clip((y / h) ** .62 * 6, 0, 5)) + (1 if g.random() < .5 else -1)
        im[min(h - 1, y), x:x + n] = SEAS[k][max(0, min(5, i))]
    im[0] = SEAS[k][0]
    return Image.fromarray(im)


TOP, EDGE = 104, 150                             # the grass one stands on, and where it ends


def rock(k):
    """The Stacks' own columns, going out of the sun to the left; by day the sun is on the faces that look at it."""
    c, yy, xx = canvas(W, H)
    g = rng(14)
    x = EDGE - 2
    while x > 2:
        n = min(x, int(g.integers(7, 14)))
        out = EDGE - x
        foot = 226 + int(g.integers(-5, 6)) + (out > 60) * 6
        base = (1 if k == 0 else 2) - (out > 70) - (g.random() < .3)
        cuts = [TOP + 3] + sorted(int(v) for v in g.integers(TOP + 22, foot - 14, 3)) + [foot]
        for a, b in zip(cuts, cuts[1:]):
            t = max(0, base + int(g.integers(0, 2)) * (k > 0))
            c.rect(x - n, a, x, b, C(ROCK, t))
            c.rect(x - n, a, x - n + 1, b, C(ROCK, max(0, t - 1)))
            face = ('gold', 2) if k and out < 26 else ('copper', 2) if k and out < 44 else (ROCK, t + 1)
            c.rect(x - 1, a, x, b, C(*face))
            if k and out < 40:
                c.rect(x - 3, a, x - 2, b, C('copper', 1))
            if a > TOP + 4:
                c.rect(x - n, a, x + (out > 4), a + 2, C(ROCK, 3 if k == 0 else 4)); c.rect(x - n, a + 3, x, a + 3, C(ROCK, 0))
                for q in range(x - n + 1, x, 2):
                    for s in range(int(g.integers(0, 12))):
                        c.dot(q, a + 1 + s, C('plaster', (2 if s < 4 else 1) if k == 0 else (5 if s < 4 else 3)))
                if g.random() < .5:
                    perched(c, x - n + 1, a + 1, int(g.integers(3)), True)
        x -= n
    for x0, top, n in ((EDGE - 3, 196, 9), (EDGE + 7, 212, 8), (EDGE + 15, 221, 7), (EDGE + 36, 224, 9)):  # its broken feet
        c.rect(x0, top, x0 + n, 230, C(ROCK, 1 if k == 0 else 2)); c.rect(x0 + n - 1, top, x0 + n, 230, C(ROCK, 2) if k == 0 else C('gold', 2)); c.rect(x0, top, x0 + n, top + 1, C(ROCK, 3 if k == 0 else 4))
    turf = (xx <= EDGE + 2) & (yy >= TOP - 3 - 2 * noise(H, W, 20, 2)) & (yy < TOP + 7 + 5 * noise(H, W, 4, 6))
    back = (xx < 96) & (yy >= TOP - 3 - ((96 - xx) / 96.) ** 1.5 * 26) & (yy < TOP + 4)
    grass = 'deep' if k == 0 else 'grass'
    c.fill(back, grass, np.where(yy < TOP - 12 - ((96 - xx) / 96.) ** 1.5 * 8, 3, 2) - (k == 0))
    c.fill(turf, grass, np.where(yy < TOP + 1, 3 + (k > 0), np.where(yy < TOP + 4, 2, 1)) - (k == 0))
    for q in range(0, EDGE + 2):
        if g.random() < .5:
            y0 = int(np.flatnonzero(c.a[:, q])[0])
            for s in range(int(g.integers(2, 6))):
                c.dot(q, y0 - s, C(grass, (3 if s < 2 else 5) - (k == 0)))
        if g.random() < .45 and q > 4:
            for s in range(int(g.integers(2, 9))):
                c.dot(q, TOP + 9 + s, C(grass, 1))
        if g.random() < .07:
            c.dot(q, TOP - 4, C('petal', 2 - (k == 0))); c.dot(q + 1, TOP - 4, C('petal', 3 - 2 * (k == 0))); c.dot(q, TOP - 5, C('petal', 2 - (k == 0)))
    return c.image()


def stack(k):
    """The far one, where somebody very old sits."""
    c, yy, xx = canvas(74, 70)
    g = rng(3)
    for i, x in enumerate(range(10, 62, 6)):
        top = [22, 14, 9, 8, 8, 10, 13, 21, 30][i]
        t = (0 if k == 0 else 2) + int(g.integers(0, 2))
        c.rect(x, top, x + 5, 62 + int(g.integers(-2, 3)), C(ROCK, t)); c.rect(x + 5, top, x + 5, 60, C(ROCK, max(0, t - 1))); c.rect(x, top, x + 1, 60, C('copper' if k else ROCK, 2 if k else t + 1))
        c.rect(x, top - 2, x + 5, top + 2, C('deep' if k == 0 else 'grass', 1 if k == 0 else 3)); c.rect(x, top - 2, x + 5, top - 2, C('deep' if k == 0 else 'grass', 2 if k == 0 else 4))
        for s in range(int(g.integers(3, 12))):
            c.dot(x + 3, 26 + i % 3 * 9 + s, C('plaster', 1 if k == 0 else 4))
    c.map(28, 1, ['.kk.', 'kwwo', 'kwv.', 'kww.', 'kwv.'], PUFFIN, True)
    return c.image()


GLIDES = ['''
......ss........
.....sSS........
....sSS.........
...sSS..SSSS....
nnsSSSSSSggeg...
.nnSSSSwwggggbB.
....wwwwwww.b...
................
................''', '''
................
................
................
........SSSS....
nnsssSSSSggeg...
.nnSSSSwwggggbB.
....sSSwwww.b...
.....sSS........
......ss........''', '''
................
................
................
........SSSS....
nnSSSSSSSggeg...
.sssssssssggggbB
SSSSSSSSwwww.b..
.nn.wwww........
................''']


def young():
    """Falling, head over heels; then not."""
    rows = [list(r) for r in CHICK['stand'].split()]
    m = np.array(rows)
    m = np.vstack([m, np.full((m.shape[1] - m.shape[0], m.shape[1]), '.')]) if m.shape[0] < m.shape[1] else np.hstack([m, np.full((m.shape[0], m.shape[0] - m.shape[1]), '.')])
    cels = []
    for k in range(4):
        c = Cel(20, 16); c.map(5, 3, [''.join(r) for r in np.rot90(m, -k)], CHICK_KEY); c.outline(); cels.append(c)
    for g in GLIDES:
        c = Cel(20, 16); c.map(2, 3, g.split(), CHICK_KEY); c.outline(); cels.append(c)
    sheet = Cel(20 * len(cels), 16)
    for i, c in enumerate(cels):
        sheet.put(c, i * 20, 0)
    return sheet.image()


def main():
    os.makedirs(OUT, exist_ok=True)
    for k in range(4):
        sky(k).save('%s/sky_%d.png' % (OUT, k)); sea(k).save('%s/sea_%d.png' % (OUT, k))
    for k in range(2):
        rock(k).save('%s/rock_%d.png' % (OUT, k)); stack(k).save('%s/stack_%d.png' % (OUT, k))
    young().save(OUT + '/young.png')
    if len(sys.argv) > 1:
        look = Image.new('RGB', (W * 2, H * 2))
        for k in range(4):
            one = Image.new('RGBA', (W, H)); one.paste(sky(k), (0, 0)); 
            d = ImageDraw.Draw(one); r = 17; cy = LINE + 12 - k * 14; d.ellipse([SUN[0] - r, cy - r, SUN[0] + r, cy + r], fill=(255, 246, 200))
            one.paste(sea(k), (0, LINE))
            s = stack(min(1, k // 2)); one.alpha_composite(s, (366, LINE - 50)); one.alpha_composite(rock(min(1, k // 2)))
            look.paste(one.convert('RGB'), (k % 2 * W, k // 2 * H))
        look.resize((W * 4, H * 4), Image.NEAREST).save(sys.argv[1])


if __name__ == '__main__':
    main()

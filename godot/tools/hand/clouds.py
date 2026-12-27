"""The clouds whose shadows cross the land (shaders/cloud_shape.gdshaderinc): masses wider than tall, heaped of round
heads, great ones in their heart and small ones towards their edge, no two alike.

`python clouds.py` writes assets/world/cloud_shapes.png, a sheet that repeats without a seam: how far each texel lies
from the nearest cloud's edge, STEP pixels of the world a texel, half grey on the edge itself, darker inside, a whole
REACH either way. The shader cuts it into whole art pixels, so an edge stays a drawn line however few texels hold it.
`python clouds.py OUT.png` draws it as it falls, a pixel for two of the world, to be judged."""
import sys
import numpy as np
from PIL import Image

SIZE, STEP, REACH = 320, 4, 64
WORLD = SIZE * STEP
SEED = 7
MASS = (230, 125)     # how wide and how tall a mass is, about, in pixels
FROM = 1.05           # how far over the sky's mean a mass begins
HEADS = (18, 60)      # a head's half width at a mass's edge and in its heart
BENT = ((90, 7), (34, 3))  # what bends them, so none is a circle: how far apart, and by how many pixels


def soft(dice, wide, tall):
    """Soft shapes of that size, seamless: noise through a round window of its waves."""
    waves = np.fft.fftfreq(SIZE, STEP)
    x, y = np.meshgrid(waves, waves)
    window = np.exp(-((x * wide) ** 2 + (y * tall) ** 2) * 2.2)
    out = np.fft.ifft2(np.fft.fft2(dice.standard_normal((SIZE, SIZE))) * window).real
    return (out - out.mean()) / out.std()


def apart(a, b):
    """How far `a` is from `b` along one side of the sheet, over its seam."""
    return np.abs((a - b + WORLD / 2) % WORLD - WORLD / 2)


def heads(dice):
    """The round heads the masses are heaped of: [(x, y, half width)]."""
    mass, out = soft(dice, *MASS), []
    for x, y in dice.uniform(0, WORLD, (6000, 2)):
        deep = mass[int(y / STEP), int(x / STEP)] - FROM
        if deep <= 0:
            continue
        r = np.interp(deep, (0, 1.1), HEADS) * dice.uniform(0.55, 1.3)
        if all(np.hypot(apart(x, a), apart(y, b)) > 0.7 * max(r, c) for a, b, c in out):
            out.append((x, y, r))
    # Their hearts whole: no light through a cloud.
    grid = np.arange(0, WORLD, HEADS[0])
    return out + [(x, y, HEADS[0]) for x in grid for y in grid if mass[int(y / STEP), int(x / STEP)] > FROM + 0.3]


def sheet():
    """How far every texel lies from the nearest head, in pixels."""
    dice = np.random.default_rng(SEED)
    heaped = heads(dice)
    y, x = (np.indices((SIZE, SIZE)) + 0.5) * STEP
    for wide, by in BENT:
        x, y = x + soft(dice, wide, wide) * by, y + soft(dice, wide, wide) * by
    out = np.full((SIZE, SIZE), 1e9)
    for a, b, r in heaped:
        out = np.minimum(out, np.hypot(apart(x, a), apart(y, b)) - r)
    return out


if __name__ == '__main__':
    told = sheet()
    if len(sys.argv) > 1:
        shown = np.asarray(Image.fromarray(told).resize((SIZE * 2, SIZE * 2), Image.BILINEAR))
        Image.fromarray(np.where(shown < -5, 120, np.where(shown < 0, 185, 255)).astype(np.uint8)).save(sys.argv[1])
    else:
        Image.fromarray(np.clip(np.round((0.5 + told / (2 * REACH)) * 255), 0, 255).astype(np.uint8)).save('../../assets/world/cloud_shapes.png')
    print('%d%% of the sky' % (100 * (told < 0).mean()))

"""The clouds whose shadows cross the land (shaders/cloud_shape.gdshaderinc): broad masses, half the screen wide and
more, heaped of round heads that melt into one another, great ones in their heart and lesser ones towards their edge, no
two alike. None is small: a lone head, or the gap between two, read as a see-through disc laid on a roof.

`python clouds.py` writes assets/world/cloud_shapes.png, a sheet that repeats without a seam: how far each texel lies
from the nearest cloud's edge, STEP pixels of the world a texel, half grey on the edge itself, darker inside, a whole
REACH either way. The shader cuts it into whole art pixels, so an edge stays a drawn line however few texels hold it.
`python clouds.py OUT.png` draws it as it falls, a pixel for two of the world, to be judged."""
import sys
import numpy as np
from PIL import Image

SIZE, STEP, REACH = 320, 4, 64
WORLD = SIZE * STEP
SEED = 4              # chosen by eye: a sky with no small cloud in it
MASS = (320, 165)     # how wide and how tall a mass is, about, in pixels
FROM = 1.1            # how far over the sky's mean a mass begins
HEADS = (30, 80)      # a head's half width at a mass's edge and in its heart
MELT = 9              # how far, in pixels, two heads melt into one
BENT = ((110, 10), (34, 3))  # what bends them, so none is a circle: how far apart, and by how many pixels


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
    """How far every texel lies from the heads' one edge, in pixels."""
    dice = np.random.default_rng(SEED)
    heaped = heads(dice)
    y, x = (np.indices((SIZE, SIZE)) + 0.5) * STEP
    for wide, by in BENT:
        x, y = x + soft(dice, wide, wide) * by, y + soft(dice, wide, wide) * by
    near = np.full((SIZE, SIZE), 1e-12)
    for a, b, r in heaped:
        near += np.exp(np.clip((r - np.hypot(apart(x, a), apart(y, b))) / MELT, -40, 40))
    return -MELT * np.log(near)


if __name__ == '__main__':
    told = sheet()
    if len(sys.argv) > 1:
        shown = np.asarray(Image.fromarray(told).resize((SIZE * 2, SIZE * 2), Image.BILINEAR))
        Image.fromarray(np.where(shown < -5, 120, np.where(shown < 0, 185, 255)).astype(np.uint8)).save(sys.argv[1])
    else:
        Image.fromarray(np.clip(np.round((0.5 + told / (2 * REACH)) * 255), 0, 255).astype(np.uint8)).save('../../assets/world/cloud_shapes.png')
    print('%d%% of the sky, %d%% by night' % (100 * (told < 0).mean(), 100 * (told < 45).mean()))

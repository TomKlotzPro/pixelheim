"""What lies behind the hero on the book's first page: the village the night it
burnt, and the morning after it. The title's own painting (tools/title: its
sky, its mountain, its town and fields, each colour with its four hours), seen
from nearer by, with the fire laid over it.

`scene(night)` gives its layers, the page's size: the sky, which the moon or
the sun climbs, and the land before them. `flames()` the fire's frames.
"""
import importlib
import math
import os
import sys

import numpy as np
from PIL import Image


def _title() -> list:
    """The title's painters. Other tools have modules of the same names
    (`paint`, `sky`): these are taken apart, and theirs left in place."""
    names = ("paint", "sky", "far", "valley", "fore", "cast")
    kept = {name: sys.modules.pop(name) for name in names if name in sys.modules}
    sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "title"))
    found = [importlib.import_module(name) for name in names]
    sys.path.pop(0)
    for name in names:
        del sys.modules[name]
    sys.modules.update(kept)
    return found


paint, sky, far, valley, fore, cast = _title()

PAGE = (427, 240)
# The title's pixel at the page's corner: its bell tower stands left of the hero.
AT = (250, 50)
# The mountain comes nearer, behind the tree.
RANGE_AT = (246, 14)
SUN = (27, 98)                                  # where the low sun stands, on the page
GOLDEN, DUSK, NIGHT, DAWN = range(4)            # the title's hours
# The fire's heart, on the page, and how far its light reaches there.
HEART = (54, 146)
REACH = 122
# What burns: the foot of its flames in the title's painting, how wide and how
# high they are.
BURNING = ((264, 183, 8, 9), (279, 184, 8, 12), (303, 183, 9, 15), (306, 192, 11, 13), (308, 202, 12, 18), (319, 194, 8, 11), (330, 194, 8, 13), (381, 177, 6, 8))
FIRE = ("fff3b0", "ffd257", "fb9a32", "e2582a", "9c2f2c")
# The smoke, from what the fire lights to what the night has: five tones each.
SMOKE = (("ffb35c", "ec7a3c", "b94a3a", "7c3444", "56294a"),
         ("d8643a", "a8443f", "743348", "4f294c", "3a2247"),
         ("8e3f4c", "643252", "482a54", "35244f", "2a2047"),
         ("5a3a66", "46305e", "362a57", "2a244d", "231f45"),
         ("4b4478", "3b3869", "2f2e5b", "262650", "202148"))
WISP = ("e9dde2", "cfc0d3", "ab9fc0")           # what still smokes in the morning
# A burnt roof: its beams, what the fire left of the boards, and the dark
# between them.
CHAR = {NIGHT: ("b0563c", "4a2836", "1c1428"), DAWN: ("8d7f92", "5d5270", "39324d")}


def _rgb(c):
    return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4))


_FOUND = {}


def _grain(wide, tall, seed):
    """Clumps, not a hiss: a value that a brush's dab holds."""
    key = (wide, tall, seed)
    if key not in _FOUND:
        _FOUND[key] = np.array([[paint.noise(x / wide, y / tall, seed) for x in range(PAGE[0])] for y in range(PAGE[1])])
    return _FOUND[key]


def _cut(layer, hour, at):
    """The page's part of one of the title's layers at an hour."""
    img = layer.image(hour)
    return np.asarray(img.crop((at[0], at[1], at[0] + PAGE[0], at[1] + PAGE[1]))).astype(float)


def _over(under, top):
    a = top[..., 3:] / 255
    out = under.copy()
    out[..., :3] = under[..., :3] * (1 - a) + top[..., :3] * a
    out[..., 3] = np.maximum(under[..., 3], top[..., 3])
    return out


def _glow(steps=7):
    """How much of the fire's light falls on each pixel, in steps whose edges
    break up as a brush leaves them."""
    ys, xs = np.mgrid[0:PAGE[1], 0:PAGE[0]] + 0.5
    away = np.hypot((xs - HEART[0]) / 1.3, ys - HEART[1]) / REACH
    k = np.clip(1 - away, 0, 1) ** 1.3 + (_grain(15, 2.6, 5) - 0.5) * 0.2 * (away < 1)
    return np.clip(np.floor(np.clip(k, 0, 1) * (steps + 0.6)) / steps, 0, 1)[..., None]


def _by_fire(night, dusk, k):
    """The night's colour, through violet, to a red evening's: never through
    the grey that lies between blue and orange."""
    violet = np.clip(night * (1.28, 0.62, 0.84) + (10, 0, 6), 0, 255)
    lit = np.clip(dusk * (1.03, 0.72, 0.56) + (6, 0, 0), 0, 255)
    low = np.clip(k * 2, 0, 1)
    high = np.clip(k * 2 - 1, 0, 1)
    return (night * (1 - low) + violet * low) * (1 - high) + lit * high


def _plume(img, path, wide, tones, light, seed, fade=1.0):
    """Smoke along `path`, from the fire up: one mass whose edges billow,
    lit from under by what burns, its own dark within."""
    h, w = img.shape[:2]
    ys, xs = np.mgrid[0:h, 0:w] + 0.5
    whole = np.zeros((h, w), bool)
    form = np.zeros((h, w))
    along = np.zeros((h, w))
    n = len(path) * 9
    rolls = []
    for i in range(n):
        u = i / (n - 1)
        spot = u * (len(path) - 1)
        a, b = path[int(spot)], path[min(len(path) - 1, int(spot) + 1)]
        t = spot - int(spot)
        x, y = a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t
        half = wide[0] + (wide[1] - wide[0]) * u ** 0.85
        for side in (0, -1, 1):
            r = half * (0.36 + 0.4 * paint.rnd(i, side, seed)) * (1.0 if side else 1.15)
            away = side * (half - r * 0.6) * (0.75 + 0.4 * paint.rnd(i, side, seed + 2))
            rolls.append((paint.rnd(i, side, seed + 4), u, x + away, y + (paint.rnd(i, side, seed + 6) - 0.5) * half * 0.7, r * 1.12, r))
    for _, u, x, y, rx, ry in sorted(rolls):
        dx, dy = (xs - x) / rx, (ys - y) / ry
        d = dx * dx + dy * dy
        m = d <= 1
        lit = dx * light[0] + dy * light[1] + np.sqrt(np.clip(1 - d, 0, 1)) * 0.25
        form[m] = lit[m]
        along[m] = u
        whole |= m
    # How deep each pixel lies behind the edge that looks at the fire.
    deep = np.full((h, w), 16.0)
    for i in range(15, 0, -1):
        gone = np.zeros_like(whole)
        sx, sy = round(light[0] * i), round(light[1] * i)
        moved = np.roll(whole, (-sy, -sx), (0, 1))
        gone = whole & ~moved
        deep[gone] = i
    k = form + (_grain(5, 2.2, seed) - 0.5) * 0.5
    tone = np.where((deep < 2) & (k > 0.0), 0, np.where(deep < 3.5 + 3 * k, 1, np.where(deep < 7 + 8 * k, 2, np.where(k > 0.1, 3, 4))))
    tone = np.where((tone == 3) & (k > 0.62), 2, tone)
    row = np.clip((along * fade * len(tones) + (_grain(17, 5, seed + 1) - 0.5) * 1.2).astype(int), 0, len(tones) - 1)
    table = np.array([[_rgb(c) for c in r] for r in tones], float)
    img[whole, :3] = table[row, np.clip(tone, 0, 4)][whole]
    img[whole, 3] = 255


def _wisp(img, x, y, tall, seed):
    """What still smokes in the morning: a thread that sways, thicker and
    paler as it climbs, and breaks up at its end."""
    for row in range(tall):
        u = row / tall
        mid = x + math.sin(u * 5.2 + seed * 2) * (0.6 + 3.2 * u) + 7 * u * u
        half = 0.7 + 1.9 * math.sin(math.pi * min(1, u * 1.15)) ** 0.8
        if u > 0.55 and paint.noise(row / 2.6, seed, 9) < (u - 0.55) * 1.7:
            continue
        for px in range(round(mid - half), round(mid + half) + 1):
            if 0 <= px < PAGE[0] and 0 <= y - row < PAGE[1]:
                img[y - row, px] = (*_rgb(WISP[0 if px < mid - half * 0.2 else 1 if px < mid + half * 0.6 else 2]), 255)


def _burnt(town):
    """The roofs that burnt: beams, a few boards, the dark between. The names
    of the colours are changed, so that every hour has them."""
    for n, (x, y, wide, tall) in enumerate(BURNING):
        for (px, py), name in list(town.px.items()):
            if name[:2] not in ("rf", "sl") or not (x - wide * 0.9 <= px <= x + wide * 0.9 and y - 11 <= py <= y + 3):
                continue
            hole = paint.noise(px / 3.2, py / 2.6, 70 + n)
            beam = (px * 2 + py + n) % 7 < 2 or (px, py - 1) not in town.px or town.px[px, py - 1][:2] not in ("rf", "sl", "ch")
            town.px[px, py] = "char0" if beam and hole > 0.3 else "char2" if hole > 0.42 else "char1"


def scene(hour):
    """The sky and the land before it, each an array of the page's size: the
    first night, the morning after it, or a golden evening, the village whole."""
    sky.SUN = (SUN[0] + AT[0], SUN[1] + AT[1])
    sky.MOON = (-90, -90)                       # the page has its own
    for i in range(3):
        paint.PAL["char%d" % i] = tuple(CHAR.get(h, CHAR[DAWN])[i] for h in range(4))
    air, clouds, hills, lands, town = sky.sky(), sky.clouds_far(), far.range_(), far.lands(), valley.valley()
    for spot, name in air.px.items():
        if name[:3] == "sun":
            air.px[spot] = "sky11"
    if hour != GOLDEN:
        _burnt(town)
    glow = _glow()

    def shown(layer, at, warm=1.0):
        out = _cut(layer, hour, at)
        if hour == NIGHT:
            out[..., :3] = _by_fire(out[..., :3], _cut(layer, DUSK, at)[..., :3], glow * warm)
        return out

    back = shown(air, AT)
    back = _over(back, shown(clouds, (AT[0] + 60, AT[1] + 6)))
    back = _over(back, shown(hills, RANGE_AT, 0.8))
    front = np.zeros((PAGE[1], PAGE[0], 4))
    front = _over(front, shown(lands, AT))
    front = _over(front, shown(town, AT))
    if hour == NIGHT:
        _plume(front, [(57, 140), (63, 122), (76, 98), (100, 72), (134, 50), (176, 30)], (6, 27), SMOKE, (-0.3, 0.95), 3)
    elif hour == DAWN:
        for i, (x, y, tall) in enumerate(((31, 128, 26), (55, 130, 44), (71, 138, 34))):
            _wisp(front, x, y, tall, i)
    return back, front


def _tongue(out, x, y, wide, tall, sway, tone):
    """One flame: broad at its foot, a leaning point; `y` the row under it."""
    for row in range(max(1, round(tall))):
        u = row / max(tall, 1)
        half = wide / 2 * (1 - u) ** 0.75 * (0.82 + 0.5 * math.sin(math.pi * min(1, u * 1.6)))
        cx = x + sway * u ** 1.6
        for px in range(math.floor(cx - half + 0.5), math.floor(cx + half + 0.5)):
            if 0 <= px < PAGE[0] and 0 <= y - 1 - row < PAGE[1]:
                out[y - 1 - row, px] = (*_rgb(tone), 255)


def flames(frames=6):
    """The roofs alight and what flies up from them: images of the page's size."""
    out = []
    for f in range(frames):
        img = np.zeros((PAGE[1], PAGE[0], 4), np.uint8)
        turn = 2 * math.pi * f / frames
        for i, (x, y, wide, tall) in enumerate(BURNING):
            x, y = x - AT[0], y - AT[1]
            for k, tone in ((1.0, FIRE[4]), (0.84, FIRE[3]), (0.64, FIRE[2]), (0.42, FIRE[1]), (0.22, FIRE[0])):
                for j, (off, size) in enumerate(((0.0, 1.0), (-0.36, 0.62), (0.38, 0.7))):
                    a = turn + i * 1.7 + j * 2.1
                    _tongue(img, x + off * wide, y, wide * 0.62 * size * k + 0.6, tall * size * k * (0.86 + 0.16 * math.sin(a)), (1.2 + tall * 0.1) * math.sin(a + 1.2), tone)
        for i in range(30):
            u = (paint.rnd(i, 1, 9) + f / frames) % 1
            x0, y0, wide, tall = BURNING[i % (len(BURNING) - 1)]
            px = round(x0 - AT[0] + (paint.rnd(i, 2, 9) - 0.5) * wide + 16 * u ** 1.4 + math.sin(u * 7 + i) * 2)
            py = round(y0 - AT[1] - tall * 0.7 - u * (26 + 34 * paint.rnd(i, 3, 9)))
            if 0 <= px < PAGE[0] and 0 <= py < PAGE[1]:
                img[py, px] = (*_rgb(FIRE[1] if u < 0.35 else FIRE[2] if u < 0.7 else FIRE[3]), 255)
        out.append(Image.fromarray(img, "RGBA"))
    return out


def around(spot, r=16):
    return (spot[0] - r, spot[1] - r, spot[0] + r, spot[1] + r)


def _disc(img, middle, r, tone):
    for y in range(PAGE[1]):
        for x in range(PAGE[0]):
            if math.hypot(x + 0.5 - middle[0], y + 0.5 - middle[1]) <= r:
                img.putpixel((x, y), tone)


def moon(at=(31, 61)):
    """The title's moon and the ring of its light."""
    img = Image.new("RGBA", PAGE)
    pale, mid, dim = (_rgb(c) for c in ("fdfbee", "dfe6de", "c0cfd8"))
    _disc(img, at, 15.4, (118, 146, 190, 60))
    _disc(img, at, 12.6, (150, 176, 210, 96))
    _disc(img, at, 9.9, (*mid, 255))
    _disc(img, (at[0] - 1, at[1] - 1), 9, (*pale, 255))
    for dx, dy, rx in ((-3.6, -3, 2.6), (2.4, -4.2, 1.7), (3.2, 1, 2.3), (-1.4, 4, 2.1), (5.4, 5, 1.4)):
        _disc(img, (at[0] + dx, at[1] + dy), rx, (*dim, 255))
        _disc(img, (at[0] + dx + 0.8, at[1] + dy + 0.8), rx - 0.9, (*mid, 255))
    return img


def sun():
    """A low sun: a disc without rays, its light is the sky's."""
    img = Image.new("RGBA", PAGE)
    _disc(img, SUN, 13.4, (255, 236, 178, 110))
    _disc(img, SUN, 10.4, (*_rgb("ffe08f"), 255))
    _disc(img, SUN, 9, (*_rgb("fff1ba"), 255))
    _disc(img, (SUN[0] - 0.6, SUN[1] - 0.6), 7, (*_rgb("fffbe2"), 255))
    return img


if __name__ == "__main__":
    for name, hour in (("night", NIGHT), ("day", DAWN), ("gold", GOLDEN)):
        back, front = scene(hour)
        whole = _over(back, front)
        img = Image.fromarray(whole.astype(np.uint8), "RGBA")
        if hour == NIGHT:
            img.alpha_composite(flames()[1])
        img.crop((10, 36, 214, 204)).resize((204 * 4, 168 * 4), 0).convert("RGB").save(sys.argv[1] + "_%s.png" % name)

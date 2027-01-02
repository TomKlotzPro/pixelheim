"""Fafnyr's collar from as near as one's own hands (features/sit/sit_rivets.gd): bosses.py's dragon lying asleep, seven times as large, by the moon and by one
lamp. `python3 godot/tools/hand/sit_collar.py` paints into assets/sit/: neck.png, him by the moon alone; neck_lamp.png, what the lamp adds to it;
collar.png and collar_lamp.png, the iron band, alone; rivets.png, each of the five as it comes out (and its light); eye.png; collar.json, where each of them is."""
import json
import os
import sys

import numpy as np
from PIL import Image

import bosses
from bosses import C, INK, Joint, Skin, mix, surface
from clay import FAR, Clay, scales
from fafnyr_sit import LAIN, wings
from kit import DAY

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'assets', 'sit')
W, H, SIZE = 640, 360, 7.
YAW = np.pi - .3  # he looks left, and a little towards us
MOON = np.array([.22, .86, .30]); MOON = MOON / np.linalg.norm(MOON)
LAMP = np.array([-.62, -.30, .72]); LAMP = LAMP / np.linalg.norm(LAMP)
LAMP_AT = (70, 330)  # where it stands on the picture
NIGHT, WARM = np.array((.40, .47, .80)), np.array((1.02, .80, .54))
LEVELS = (.10, .26, .44, .64, .86)  # how much of the lamp falls, in whole steps
RIVETS = (-62, -31, 0, 31, 62)  # round the band, in degrees from where it is nearest


class Near(Clay):
    """Clay seen from so near that a pixel of it is `SIZE`."""

    def __init__(self, at, middle, yaw, above=.30, size=(W, H)):
        super().__init__(size[0], size[1], (0, 0), yaw, above)
        self.view = self.view * SIZE
        x, y, _ = self.see(at)
        self.foot = (middle[0] - x, middle[1] - y)
        self.deep, self.by = 0, MOON

    def limb(self, pts, radii, skin, smooth=True):
        v = np.array([self.see(p) for p in pts])
        n = max(4, int(np.linalg.norm(v[1:] - v[:-1], axis=1).sum() / 2.5))
        t = np.linspace(0, len(pts) - 1, n)
        i = np.minimum(t.astype(int), len(pts) - 2)
        f = (t - i)[:, None]
        p1, p2 = v[i], v[i + 1]
        p0, p3 = np.where(i[:, None] > 0, v[np.maximum(i - 1, 0)], 2 * p1 - p2), np.where(i[:, None] < len(pts) - 2, v[np.minimum(i + 2, len(pts) - 1)], 2 * p2 - p1)
        c = .5 * (2 * p1 + (p2 - p0) * f + (2 * p0 - 5 * p1 + 4 * p2 - p3) * f ** 2 + (3 * p1 - p0 - 3 * p2 + p3) * f ** 3)
        r = np.interp(t, np.arange(len(pts)), np.array(radii, float) * SIZE)
        run = np.concatenate([[0], np.cumsum(np.hypot(*(c[1:, :2] - c[:-1, :2]).T))])
        way = np.gradient(c[:, :2], axis=0)
        way = way / np.maximum(1e-6, np.hypot(way[:, 0], way[:, 1]))[:, None]
        z, norm = np.full((self.h, self.w), FAR, float), np.zeros((self.h, self.w, 3))
        lx, ly = np.zeros((self.h, self.w)), np.zeros((self.h, self.w))
        for k in range(n):
            dx, dy = self.x - c[k, 0], c[k, 1] - self.y
            deep = r[k] ** 2 - dx * dx - dy * dy
            zz = np.where(deep >= 0, c[k, 2] + np.sqrt(np.maximum(0, deep)), FAR)
            m = zz > z
            z[m] = zz[m]
            nz = np.sqrt(np.maximum(0, deep))
            norm[m] = (np.stack([dx, dy, nz], -1) / r[k])[m]
            lx[m] = (way[k, 0] * dy + way[k, 1] * dx)[m]
            ly[m] = np.broadcast_to(run[k] + way[k, 0] * dx - way[k, 1] * dy, m.shape)[m]
        self.lay(z > FAR, z, norm, lx, ly, skin)

    def face(self, *_, **__):
        pass

    def melted(self):
        """Its slopes, each part run into the others of its group: so near, one sees where clay was put to clay."""
        n, groups = self.n.copy(), {}
        for i, s in enumerate(self.skins):
            groups.setdefault(s.group or i, []).append(i)
        for name, ids in groups.items():
            m = np.isin(self.part, ids)
            if not m.any():
                continue
            a, w = n * m[..., None], m.astype(float)
            for _ in range(46 if name in ('hide', 'head') else 5):
                a = (a * 2 + np.roll(a, 1, 0) + np.roll(a, -1, 0) + np.roll(a, 1, 1) + np.roll(a, -1, 1)) / 6
                w = (w * 2 + np.roll(w, 1, 0) + np.roll(w, -1, 0) + np.roll(w, 1, 1) + np.roll(w, -1, 1)) / 6
                a, w = a * m[..., None], w * m
            n[m] = (a / np.maximum(1e-6, w)[..., None])[m]
        return n

    def light(self):
        if not hasattr(self, 'smooth'):
            self.smooth = self.melted()
        n = self.smooth
        v = n @ self.by / np.maximum(1e-6, np.linalg.norm(n, axis=-1))
        if self.by is LAMP:  # it is small, and it is on his left
            far = np.hypot(self.x - LAMP_AT[0], (self.y - LAMP_AT[1]) * 1.2)
            v = v * np.clip(1.25 - far / 620, .1, 1.2)
        for k in (4, 9, 16):  # what stands between it and the light
            dx, dy = -round(self.by[0] * k * 1.4), round(self.by[1] * k * 1.4)
            over = np.roll(np.roll(self.z, dx, 1), dy, 0)
            v = np.where((over > self.z + 1.3 * k + 6) & (self.part >= 0), v - .22, v)
        return v


def horn(clay, cel, m, v):
    cel.shade(m & (np.mod(clay.ly, 23) < 2.4) & (v < .8), -1)


def head_of(clay, h, st, jaw=0., eye='open', breath=0.):
    """His head again, for one who looks at it from there: a lid over the eye, and his horns grown out of him."""
    hide = st['hide'].like(group='head')
    clay.ball(h.to(-1, 0, 0), (10, 8.4, 8.6), hide)
    clay.limb([h(2, .5, 0), h(14, -.6, 0), h(26, -2.6, 0)], (7.8, 6.1, 4.9), hide)
    clay.ball(h.to(26.5, -.6, 0), (4.6, 4.2, 5.4), hide)
    clay.ball(h.to(-3, -4, 0), (8, 7, 9), hide)
    j = h.to(-1, -6, 0)
    clay.limb([j(0, 0, 0), j(11, -2.4, 0), j(23, -1.8, 0)], (5.2, 4.4, 3), st['hide'].like(group='jaw'))
    for side in (1, -1):
        clay.limb([h(-5, 4, 6 * side), h(1, 7.4, 6.2 * side), h(7, 7, 5.8 * side), h(14, 3.4, 4.2 * side)], (3, 2.6, 2.2, 1.2), hide)
        clay.ball(h.to(4.5, 2.2, 6.4 * side), (4, 3, 1.7), hide)
        clay.limb([h(-2, 6, 4.4 * side), h(-12, 12, 8 * side), h(-23, 18, 10.5 * side), h(-29, 28, 10 * side), h(-27, 36, 9 * side)], (3.8, 3.7, 3, 1.8, .6), st['horn'].like(group='horn%d' % side))
        clay.limb([h(-1.4, 5.2, 4.6 * side), h(-5, 8, 5.6 * side)], (4.9, 4.5), hide)
        for f, u in ((-19, 1), (-18, -7), (-13, -13)):
            clay.limb([h(-5, u * .5 - 1, 6.6 * side), h(-9, u * .7 - 1, 8.4 * side), h(f, u, 11 * side)], (2.8, 2, .4), st['spike'])
        clay.limb([h(22, -4.6, 4.2 * side), h(22.3, -9, 4.5 * side)], (1.1, .3), st['claw'])
    for f in (4, 9, 14):
        clay.limb([j(f, -3.6, 0), j(f - 3.5, -9.6, 0)], (1.7, .4), st['claw'])
    clay.eye = h(6.2, 2.4, 8.2 * -1)
    clay.eye_way = h(16, 1.4, 6 * -1)
    clay.nose = h(29, .8, -4.2)
    return h(29, -7, 0)


def skins():
    bosses.dragon_head = head_of
    hide = Skin('oxblood', 0, (-.3, .06, .36, .66, .9), grain=scales(19, 16, .2), group='hide')
    bosses.WYRM['near'] = dict(bosses.WYRM['fafnyr'], hide=hide, limb=hide.like(group=None), plate=Skin('slag', 0, (-.3, .1, .5, .85), over=bosses.plated(30), group='plate'),
                               horn=Skin('slag', 1, (-.3, .15, .6, .92), over=horn), bone=hide.like(grain=scales(13, 11, .12), group=None))
    bosses.wing = lambda *a, **k: None
    bosses.chain = lambda *a, **k: None


def neck_of(pose):
    chest = Joint((0, 33 + pose['low'], pose['side'])).to(0, 0, 0, pitch=pose['pitch']).to(9, 1, 0)
    a, b = chest(*pose['neck'][0]), chest.at + np.array(pose['neck'][1], float)
    up = (b - a) / np.linalg.norm(b - a)
    return a + (b - a) * .66, up


def round_the(up, view):
    """The two ways across the neck: `near`, towards whoever looks, and `side`."""
    eye = view[2] / np.linalg.norm(view[2])
    near = eye - up * (eye @ up)
    near = near / np.linalg.norm(near)
    return near, np.cross(up, near)


def band(clay, c, up, skin, r=12.2, half=4.3):
    near, side = round_the(up, clay.view)
    t, a = np.linspace(-1, 1, 260)[:, None], np.linspace(-np.pi * .62, np.pi * .62, 900)[None]
    out = r + 1.5 * (1 - np.abs(t) ** 9) + .55 * (np.abs(t) > .74) * (1 - np.abs(t) ** 30) + .16 * np.sin(a * 9 + t * 2) * (np.abs(t) < .7)
    p = c + up * half * t[..., None] + (near * np.cos(a)[..., None] + side * np.sin(a)[..., None]) * out[..., None]
    surface(clay, p, skin, np.broadcast_to(a * r * SIZE, out.shape), np.broadcast_to(t * half * SIZE, out.shape))


def worn(clay, lx, ly):
    """A hundred years of iron: long scratches round it, and pits."""
    a, b = np.floor((ly + 60) / 2), np.floor((lx + 400) / 26)
    scratch = np.mod(np.sin(a * 91.7 + b * 47.3) * 43758.5, 1)
    pit = np.mod(np.sin(np.floor(lx / 4) * 12.99 + np.floor(ly / 3) * 78.23) * 43758.5, 1)
    return np.where(scratch > .88, .26, 0) - np.where(pit > .94, .4, 0)


IRON = Skin('iron', 0, (-.32, .02, .34, .62, .9), grain=worn, group='collar')


def lit(clay, by):
    clay.by = by
    return clay.paint()


def colours(clay):
    """The clay by the moon, and the lamp's share of it: a picture each."""
    moon, lamp = lit(clay, MOON), lit(clay, LAMP)
    clay.by = LAMP
    v = clay.light()
    cold = DAY[np.clip(moon.c, 0, None)] / 255. * NIGHT * .74
    warm = np.clip(DAY[np.clip(lamp.c, 0, None)] / 255. * WARM * 1.12, 0, 1)
    k = np.zeros(v.shape)
    for step, at in zip(LEVELS, (-.06, .1, .27, .46, .66)):
        k[v > at] = step / .86
    solid = moon.a
    one = np.dstack([cold, solid]) * 255
    two = np.dstack([warm, k * solid]) * 255
    return Image.fromarray(one.round().astype(np.uint8)).copy(), Image.fromarray(two.round().astype(np.uint8)).copy()


def rivet(c, up, angle, out, middle):
    """One of the five, `out` px up from the iron: a head hammered flat on its shank."""
    clay = Near(c, middle, YAW)
    near, side = round_the(up, clay.view)
    way = near * np.cos(angle) + side * np.sin(angle)
    at = c + way * (13.9 + out)
    skin = Skin('iron', 1, (-.2, .2, .5, .8), group='rivet')
    f = Joint(at, np.stack([way, up, np.cross(way, up)], 1))
    clay.ball(f, (1.15, 2.1, 2.1), skin)
    if out:
        clay.limb([c + way * 12.4, at], (.95, .95), Skin('iron', 0, (-.1, .3, .7)))
    return clay, clay.see(c + way * 13.7)


EYE_AT, EYE_TILT, EYE = (172, 264), -.16, (72, 48)
OPENINGS = (1., .72, .42, .16, 0.)  # his eye as it closes


def lamp_lit(ramp, tone, k=1.):
    """A tone of the paintbox as the lamp shows it here."""
    return tuple(int(v) for v in np.clip(DAY[C(ramp, tone)] * (NIGHT * .74 * (1 - k) + WARM * 1.12 * k), 0, 255)) + (255,)


def eye(o):
    """His eye, `o` open: old amber, a slit in it, and the lamp."""
    w, h = EYE
    y, x = np.mgrid[0:h, 0:w].astype(float)
    x, y = x - w / 2 + .5, y - h / 2 + .5
    c, s = np.cos(EYE_TILT), np.sin(EYE_TILT)
    u, v = x * c - y * s, x * s + y * c  # along his head, and down from it
    arch = np.clip(1 - (u / 23) ** 2, 0, 1)
    low = 7.5 * arch ** .8 - u * .05
    top = low - (20 * o * arch ** .62)
    px = np.zeros((h, w, 4), np.uint8)
    near = (np.abs(u) < 23)
    lids = near & (v > top - 6.5 * arch ** .5 - 1) & (v < low + 5 * arch ** .5 + 1)
    px[lids] = lamp_lit('oxblood', 2, .8)
    px[lids & (v < top - 3.2 * arch ** .5)] = lamp_lit('oxblood', 3, .9)
    px[lids & (v > low + 2.6)] = lamp_lit('oxblood', 1, .7)
    inside = near & (v > top) & (v < low)
    r = np.hypot(u + 2.5, (v + 1.5) * 1.02)
    for ramp, tone, m in (('flame', 0, r > 13.5), ('flame', 1, r <= 13.5), ('flame', 2, r <= 11), ('flame', 3, (r <= 8.5) & (u < 2))):
        px[inside & m] = lamp_lit(ramp, tone, .86)
    slit = np.abs(u + 2.5) < 2.9 * np.clip(1 - ((v + 1.5) / 11.5) ** 2, 0, 1) ** .7
    px[inside & slit] = (16, 10, 22, 255)
    px[inside & (v < top + 2.4)] = lamp_lit('oxblood', 0, .5)  # the shade of his lid
    glint = (np.abs(u + 8) < 1.6) & (np.abs(v + 4) < 1.6) | (np.abs(u - 3.6) < .8) & (np.abs(v - 1) < .8)
    if o > .3:
        px[inside & glint & (v > top + 1)] = (255, 244, 208, 255)
    line = near & ((np.abs(v - top) < 1.) | (np.abs(v - low) < .8))
    px[line] = (22, 10, 26, 255)
    px[near & (np.abs(v - (top - 7.2 * arch ** .5)) < .7) & (arch > .25)] = lamp_lit('oxblood', 0, .6)
    return Image.fromarray(px)


MARKS = [  # what each of the five put his name with, punched into the iron beside his own
    ['..#####..', '..#...#..', '..#.#.#..', '..#...#..', '...#.#...', '....#....'],  # Oskar's shield
    ['...###...', '..#...#..', '..#####..', '..#.#.#..', '..#.#.#..', '..#####..'],  # Liane's lantern
    ['#........', '.#.......', '..#......', '...#.##..', '....#..#.', '.....##..'],  # Tam's ladle
    ['.#####...', '.#####...', '...#.....', '...#.....', '...#.....', '...#.....'],  # Morvax's hammer
    ['....#....', '.##.#.##.', '...#.#...', '.##.#.##.', '....#....', '....#....']]  # Maren's: a sprig


def behind():
    """What is behind him: the night over the edge, and the old kings' floor, where the lamp is."""
    from kit import noise
    y, x = np.mgrid[0:H, 0:W].astype(float)
    px = np.zeros((H, W, 3), np.uint8)
    hexed = lambda codes: np.array([[int(c[i:i + 2], 16) for i in (0, 2, 4)] for c in codes.split()], np.uint8)
    night = hexed('0a0c20 0e1129 131733 1a2042 232b52')
    px[:] = night[np.clip((y / 196) ** 1.4 * 5 + (noise(H, W, 70, 3, 9) - .5), 0, 4).astype(int)]
    g = np.random.default_rng(4)
    for _ in range(150):
        sx, sy = int(g.integers(0, W)), int(190 * g.random())
        px[sy, sx] = ((120, 146, 186), (160, 180, 205), (244, 240, 220))[min(2, int(3.4 * g.random() ** 1.5))]
    edge = 204 + 5 * np.sin(x / 37.) + 6 * (noise(H, W, 16, 9) - .5)
    floor = y > edge
    stone = hexed('11132a 171a36 1e2344 272d53')
    slab = (np.mod(x + 46 * np.floor((y - 200) / 27) + (y - 200) * .6, 92) < 1.6) | (np.mod(y - 200, 27) < 1.2)
    px[floor] = stone[np.clip(1.6 + 1.6 * (noise(H, W, 30, 6, 12) - .5) - slab * 1.4, 0, 3).astype(int)][floor]
    px[floor & (y < edge + 1.6)] = stone[3]
    far = np.hypot(x - LAMP_AT[0], (y - LAMP_AT[1]) * 2.1)
    warm = hexed('3a2b34 5b3f38 85593c b07a45')
    for n, at in enumerate((330, 230, 140, 70)):
        m = floor & (far + 26 * (noise(H, W, 24, 15, 9) - .5) < at)
        px[m] = warm[n]
        px[m & slab] = warm[max(0, n - 1)] if n else stone[1]
    return Image.fromarray(px).convert('RGBA')


def pressed(im, at, rows, tilt):
    """A mark punched into the iron: its bottom dark, its lower lip lit."""
    px = im.load()
    for j, row in enumerate(rows):
        for i, ch in enumerate(row):
            if ch == '#':
                for dx, dy, tone in ((0, 1, lamp_lit('iron', 3, .5)), (0, 0, lamp_lit('iron', 0, .1))):
                    x, y = at[0] + i - 4 + dx, at[1] + j - 3 + dy + round((i - 4) * tilt)
                    if 0 <= x < W and 0 <= y < H and px[x, y][3]:
                        px[x, y] = tone


if __name__ == '__main__':
    skins()
    pose = dict(LAIN, free=True, wings=wings(-1))
    c, up = neck_of(pose)
    middle = (424, 176)
    clay = Near(c, middle, YAW)
    bosses.dragon(clay, False, 'near', **pose)
    cold, warm = colours(clay)
    nose = clay.see(clay.nose)
    for im, tone in ((cold, (20, 10, 30, 255)), (warm, (34, 12, 24, 255))):  # his nostril
        px = im.load()
        for j, row in enumerate(('..####..', '.######.', '#######.', '.####...')):
            for i, ch in enumerate(row):
                if ch == '#':
                    px[int(nose[0]) - 2 + i, int(nose[1]) - 6 + j] = tone
    iron = Near(c, middle, YAW)
    band(iron, c, up, IRON)
    near_ = iron.z > clay.z
    irons = []
    for im in colours(iron):
        px = np.array(im); px[~near_] = 0
        irons.append(Image.fromarray(px).copy())
    near, side = round_the(up, iron.view)
    cells, spots = [], []
    size = 44
    for n, a in enumerate(RIVETS):
        t = np.radians(a)
        way = near * np.cos(t) + side * np.sin(t)
        x, y, _ = iron.see(c + way * 13.7 + up * 3.1)
        pressed(irons[0], (round(x), round(y)), MARKS[n], 0)
        x, y, _ = iron.see(c + way * 13.9)
        spots.append([round(x), round(y)])
        for out in (0, .9, 2., 3.4):
            r, _ = rivet(c, up, t, out, middle)
            one, two = colours(r)
            one.alpha_composite(two)
            cells.append(one.crop((round(x) - size // 2, round(y) - size // 2, round(x) + size // 2, round(y) + size // 2)))
        x, y = round(x), round(y)
        for im in irons:  # the hole it leaves, under its head until then
            px = im.load()
            for dx, dy in ((i, j) for i in range(-5, 6) for j in range(-5, 6) if i * i + j * j <= 22):
                if px[x + dx, y + dy][3]:
                    px[x + dx, y + dy] = (14, 10, 24, 255) if im is irons[0] else (40, 26, 30, 120 if dx - dy < 0 else 0)
    # where it lay for a hundred years he is pale, and worn smooth
    worn_ = Near(c, middle, YAW)
    band(worn_, c, up, IRON, r=11.4, half=3.5)
    under = (worn_.part >= 0) & np.isin(clay.part, [k for k, skin in enumerate(clay.skins) if skin.group == 'hide'])
    both = cold.copy()
    both.alpha_composite(warm)
    bare = np.array(both).astype(float)
    light_ = bare[..., :3].max(-1, keepdims=True) / 255
    bare[..., :3] = bare[..., :3] * .58 + np.array((226, 176, 158)) * light_ * .46
    bare[~under] = 0
    bare = bare.round().astype(np.uint8)
    Image.fromarray(bare).save(os.path.join(OUT, 'bare.png'), optimize=True)
    back = behind()
    back.alpha_composite(cold)
    back.convert('RGB').save(os.path.join(OUT, 'neck.png'), optimize=True)
    warm.save(os.path.join(OUT, 'neck_lamp.png'), optimize=True)
    box = irons[0].getbbox()
    irons[0].crop(box).save(os.path.join(OUT, 'collar.png'), optimize=True)
    irons[1].crop(box).save(os.path.join(OUT, 'collar_lamp.png'), optimize=True)
    sheet = Image.new('RGBA', (size * 4, size * 5))
    for n, cell in enumerate(cells):
        sheet.paste(cell, (n % 4 * size, n // 4 * size))
    sheet.save(os.path.join(OUT, 'rivets.png'), optimize=True)
    lids = Image.new('RGBA', (EYE[0] * len(OPENINGS), EYE[1]))
    for n, o in enumerate(OPENINGS):
        lids.paste(eye(o), (n * EYE[0], 0))
    lids.save(os.path.join(OUT, 'eye.png'), optimize=True)
    with open(os.path.join(OUT, 'collar.json'), 'w') as f:
        json.dump({'collar': list(box[:2]), 'rivets': spots, 'rivet': size, 'eye': [EYE_AT[0] - EYE[0] // 2, EYE_AT[1] - EYE[1] // 2], 'lids': list(EYE), 'lamp': list(LAMP_AT)}, f)
    if len(sys.argv) > 1:
        look = back.copy()
        look.alpha_composite(warm)
        look.alpha_composite(lids.crop((0, 0, *EYE)), (EYE_AT[0] - EYE[0] // 2, EYE_AT[1] - EYE[1] // 2))
        if 'bare' in sys.argv:
            look.alpha_composite(Image.fromarray(bare))
            irons, spots = [], []
        for im in irons:
            look.alpha_composite(im)
        for n, (x, y) in enumerate(spots):
            look.alpha_composite(cells[n * 4 + (0, 1, 2, 3, 0)[n]], (x - size // 2, y - size // 2))
        look.resize((W * 2, H * 2), 0).save(sys.argv[1])

"""The Kings' Vault, a king a floor, going down in time: each had his own stone, his own light, and something he was afraid of.
`noon`: the last of them had shafts cut through the mountain, so that the day would fall on him.
Cut in bands that close on themselves, as the other places are (dungeon_rock.py); what all five have in common is the Vault's own (dungeon_things.py), in each one's stone."""
from kit import *
from dungeon_rock import *
from dungeon_deep import TALL, WIDE, Section, beds, bent, block, broken_line, by, cloud, near, swell
from dungeon_things import *
from dungeon_rock import KING, drift, rubble, stone
import dungeon_caught as CAUGHT
import dungeon_more as MORE

LAMP = {'foot': [9, 33], 'cells': [0, 0], 'lies': 'face'}


def dyed(piece, **to):
    """A piece of the Vault's in another king's matters, tone for tone: a ramp's name and the one it turns to."""
    cel, facts = piece
    for c in cel if isinstance(cel, list) else [cel]:
        for a in (c.c, c.glow):
            was = a.copy()
            for ramp, other in to.items():
                m = (was >= 0) & (was // 8 == RAMP[ramp])
                a[m] = RAMP[other] * 8 + np.minimum(was[m] % 8, SIZE[RAMP[other]] - 1)
    return cel, facts


def common(stone_, gold, wood='soil'):
    """What every floor of it has, in its king's stone and his metal."""
    had = vault_things()
    kept = ('stair_down', 'stair_up', 'gate_shut', 'gate_open', 'chest', 'chest_open', 'barrel', 'crate', 'boulder', 'armour', 'armour_gone', 'urn', 'pilaster', 'dust_1', 'dust_2', 'crack_1', 'crack_2', 'crack_3', 'broken_1', 'broken_2')
    had = {k: had[k] for k in kept}
    had.update({'%s' % name: made(R, 3, (G, 2)) for name, made in (('stair_in', MORE.stair_in), ('stair_out', MORE.stair_out), ('stair_under', MORE.stair_under))})
    for k, fallen in enumerate((((9, 23, 13, 11, 2, 2), (21, 24, 11, 6, 3, 0), (14, 13, 7, 4, 3, -1), (27, 24, 4, 3, 2, 0)), ((7, 23, 9, 6, 2, 1), (17, 24, 13, 9, 3, -1), (26, 23, 6, 5, 1, 1), (12, 15, 8, 5, 3, 1)))):
        had['boulder_%d' % (k + 2)] = rubble_heap(R, fallen)
    had.update({'pillar': MORE.pillar_vault(), 'king': MORE.king(), 'bars_gilt': MORE.bars(G, G, False)})
    return {k: dyed(v, regal=stone_, oldgold=gold, soil=wood, fen=stone_) for k, v in had.items()}


def held(*paints, **to):
    """What a floor's rock holds (dungeon_caught.py), in its own rock's tones; the great thing first, None where there is none."""
    return {'caught' + ('_%d' % i if i else ''): (dyed((CAUGHT.framed(paint()), {}), **to)[0], CAUGHT.FOOT) for i, paint in enumerate(paints) if paint}


def rugs(cloth, gold):
    had = vault_things()
    return {k: dyed(had[k], wine=cloth, oldgold=gold, soil=cloth) for k in had if k.startswith('carpet')}


def ends_of(ramp, tones=(None, 4, 3, 3, 1, 4, 3, 1, 3, 2, 0), ledges=()):
    """A built wall's two ends: half a pilaster turned to the room. `ledges`: (row, tone) that run round it."""
    out = {}
    for right in (False, True):
        c = Cel(16, HIGH + 2)
        for i, t in enumerate(tones if not right else [None if t is None else max(0, t - 1) for t in tones[::-1]]):
            c.rect(1 + i + 4 * right, 1, 1 + i + 4 * right, HIGH, INK if t is None else C(ramp, t))
        for y, t in ledges:
            c.rect(6 if right else 2, y + 1, 14 if right else 11, y + 1, C(ramp, max(0, t - right)))
        out['end_right' if right else 'end_left'] = (framed(c), dict(TILE))
    return out


def bays(b, at, every=32):
    """The middles of a band's bays, and its margins' with them."""
    return [(i, px) for i, x in enumerate(range(at, W, every)) for ((px, _),) in b.each((x, 0))]


def ledge(b, y, tones, ramp):
    for i, t in enumerate(tones):
        b.rect(0, y + i, b.w - 1, y + i, C(ramp, t))


def shaft_of(b, x, y0, y1, ramp, tones):
    """An upright moulding, a tone a column, from `x` on."""
    for ((px, _),) in b.each((x, 0)):
        for i, t in enumerate(tones):
            b.rect(int(px) + i, y0, int(px) + i, y1, C(ramp, t))


# ---- the last king: he loved to be looked at, he was afraid to be forgotten, and he took the day

N, Y = 'noon', 'gilt'


def noon_rock():
    """Limestone, and pale: an arcade with the sky painted in it, for the sky had stopped coming. Over it a sun a bay, and every one of them is him."""
    b = Band(HIGH)
    b.fill(b.yy >= 0, N, 3)
    worn_, worn2 = b.whole(ring(HIGH, 7, 15, 901)), b.whole(ring(HIGH, 9, 17, 902))
    # below, the arches: sky in them, and where the sky has come off, the stone
    for i, px in bays(b, 24):
        r = np.hypot((b.xx - px) / 11., (b.yy - 42) / 11.)
        arch = (r < 1) & (b.yy <= 42) | (np.abs(b.xx - px) < 11) & (b.yy > 42) & (b.yy < 51)
        ring_ = ((np.hypot((b.xx - px) / 13.6, (b.yy - 42) / 13.6) < 1) & (b.yy <= 42) | (np.abs(b.xx - px) < 13.6) & (b.yy > 42) & (b.yy < 51)) & ~arch
        b.fill(ring_, N, np.where(b.xx - px + (b.yy - 42) * .6 < 0, 5, 4)); b.fill(ring_ & grow(arch), N, 2)
        b.fill(arch, 'woad', np.where(b.yy < 37, 2, 3))
        b.fill(arch & (worn_ > .62) & (b.yy > 38), N, 3); b.fill(arch & (worn_ > .62) & (b.yy > 38) & ~move(arch & (worn_ > .62) & (b.yy > 38), 0, 1), N, 2)
        b.fill(arch & ~move(arch, 2, 2), 'woad', 1)
        for dx, y in ((-6, 40), (4, 38), (0, 34), (7, 43), (-3, 44)):  # its stars, what is left of them
            if (dx * 3 + i * 5 + y) % 4:
                b.dot(px + dx, y, C(Y, 3))
    # the half columns between them
    for x in range(8, W, 32):
        shaft_of(b, x - 4, 36, 50, N, (1, 5, 4, 5, 4, 3, 2, 1)); shaft_of(b, x - 4, 11, 22, N, (1, 5, 4, 5, 4, 3, 2, 1))
        for ((px, _),) in b.each((x, 0)):
            for y0 in (31, 6):
                for k, (wide, t) in enumerate(((6, 5), (6, 4), (5, 2), (5, 4), (4, 3))):
                    b.rect(int(px) - wide, y0 + k, int(px) + wide - 1, y0 + k, C(N, t)); b.rect(int(px) + 2, y0 + k, int(px) + wide - 1, y0 + k, C(N, max(1, t - 1)))
                b.rect(int(px) - 5, y0 + 1, int(px) + 3, y0 + 1, C(Y, 3)); b.rect(int(px) + 1, y0 + 1, int(px) + 4, y0 + 1, C(Y, 2))
            b.rect(int(px) - 6, 49, int(px) + 5, 50, C(N, 4)); b.rect(int(px) - 6, 49, int(px) + 3, 49, C(N, 5))
    # above, a sun in every bay, its rays by turns of stone and of gold
    for i, px in bays(b, 24):
        far, a = np.hypot(b.xx - px, (b.yy - 23.5) * 1.02), np.arctan2(23.5 - b.yy, b.xx - px)
        here = (np.abs(b.xx - px) < 12) & (b.yy >= 6) & (b.yy < 23)
        b.fill(here, 'woad', 2); b.fill(here & (b.yy < 8), 'woad', 1)
        k = np.floor((a + .0001) / (np.pi / 11)).astype(int)
        ray = here & (far < np.where(k % 2, 13.6, 17.4)) & (far > 6.6)
        b.fill(ray, N, np.where(k > 5, 5, 4)); b.fill(ray & (k % 2 == 1), Y, np.where(k > 5, 3, 2))
        edge_ = here & (np.abs((a / (np.pi / 11)) % 1 - .02) < .9 / np.maximum(far, 1)) & (far > 6.6) & (far < 17)
        b.fill(edge_, N, 2)
        b.fill(here & (far < 5.6), Y, np.where(b.xx + b.yy * .6 < px + 11, 4, 3)); b.fill(here & (far < 5.6) & (far > 4.4) & (b.xx > px), Y, 2)
        b.fill(here & (far >= 5.6) & (far < 6.6), N, 1)
        if i == 2:  # somebody has been at this one with a ladder and a knife
            gone = here & (worn2 > .5) & (k % 2 == 1)
            b.fill(gone, N, 3); b.fill(gone & (far < 9), N, 2)
    for y0, tones in ((0, (5, 4, 4, 2, 1, 1)), (UP - 1, (1, 5, 4, 4, 2, 1))):
        ledge(b, y0, tones, N)
        b.fill((b.yy == y0 + 2) & (b.whole(ring(HIGH, 1, 21, 903 + y0)) > .3), Y, np.where(worn_ > .5, 3, 2))
    ledge(b, 51, (5, 4, 3, 4, 2), N)
    for x, y0, y1 in ((16, 0, 3), (52, 0, 3), (90, 0, 3), (117, 0, 3), (30, 24, 27), (71, 24, 27), (104, 24, 27), (20, 52, 54), (43, 52, 54), (77, 52, 54), (109, 52, 54)):
        for ((px, _),) in b.each((x, 0)):
            b.rect(int(px), y0, int(px), y1, C(N, 1))
    for q, t in (([(12, 12), (14, 17), (13, 22)], 4), ([(77, 28), (74, 34), (76, 40), (73, 46)], 4), ([(101, 52), (103, 44), (100, 38)], 4)):
        cleft(b, q, N, t)
    for x, y, n in ((36, 51, 8), (98, 51, 6), (3, 24, 6), (66, 0, 7), (69, 24, 5), (118, 0, 6)):  # where the day comes in, so does this
        moss(b, x, y, n)
    out = {**walls(b, C('chalk', 0)), **rim(coping(N, 4, 905, trim=(Y, 1))), **ends_of(N, (None, 5, 4, 4, 2, 5, 4, 2, 4, 3, 1), ((0, 5), (1, 4), (2, 3), (24, 5), (25, 4), (26, 2), (50, 5), (51, 4), (55, 1)))}

    f = Band(24)
    f.fill((f.yy >= 8) & (f.yy < 9), N, 1)
    for x0, x1, high, low, k in ((4, 38, 1.2, 1.8, 906), (60, 96, 1.6, 2.4, 907)):
        drift(f, x0, x1, high, low, N, (4, 3, 2), k)
    rubble(f, ((70, 11, 6, 5, 4), (77, 12, 8, 6, 4), (84, 11, 4, 3, 3), (30, 11, 4, 3, 4)), N, 908)
    for x, n, t in ((8, 5, 2), (14, 4, 3), (19, 6, 2), (88, 6, 2), (93, 4, 3), (99, 5, 2), (116, 5, 3), (121, 4, 2)):  # grass: nobody has asked it to leave
        for ((px, _),) in f.each((x, 0)):
            for j in range(n):
                f.dot(px + (j > 2) * (1 if x % 2 else -1), 11 - j, C('leaf', min(5, t + 1 + (j > 2))))
            f.dot(px + 1, 11, C('leaf', 2)); f.dot(px + 1, 10, C('leaf', 3)); f.dot(px - 1, 11, C('leaf', 2))
    out['foot'] = strip(f)

    # its floor: great pale flags with their corners cut, a small blue one let in where four meet
    b, g = Band(W), rng(909)
    b.fill(b.yy >= 0, N, 2)
    levels = (0, 21, 43, 64, 85, 107, 128)
    for row, (y0, y1) in enumerate(zip(levels, levels[1:])):
        for col in range(4):
            x0, x1, cut, t = col * 32, col * 32 + 32, 6, 3
            stone(b, [(x0 + cut, y0 + .8), (x1 - cut, y0 + .8), (x1 - .8, y0 + cut * .7), (x1 - .8, y1 - cut * .7), (x1 - cut, y1 - .8), (x0 + cut, y1 - .8), (x0 + .8, y1 - cut * .7), (x0 + .8, y0 + cut * .7)], N, t, 910 + row * 4 + col, calm=True, chip=0)
            m = None
            for q in b.each((x0 - 4, y0), (x0, y0 - 3), (x0 + 4, y0), (x0, y0 + 3)):
                m = poly(b.h, b.w, q)
                b.fill(m, 'woad', 1 if (row * 3 + col) % 7 == 2 else 2); b.fill(m & ~move(m, 0, 1), 'woad', 3)
    for q in ([(8, 30), (16, 34), (21, 42), (19, 47)], [(74, 8), (80, 13), (78, 19)], [(100, 92), (108, 97), (112, 105), (121, 109)], [(40, 112), (46, 106), (54, 108)]):
        cleft(b, q, N, 3)
    out.update(floors(b))
    out.update(ways(N, (4, 2, 2), 911))
    return out


def sun_lamp(frame):
    """A dish of gold that hands on what day there is: one shaft lights it, it lights the next."""
    c, yy, xx = canvas(18, 34)
    c.map(7, 21, ['yz', 'yz', 'yz', 'Yg', '.z'], GOLD)
    c.fill(ellipse(34, 18, 8.5, 14, 7.4, 7.4), Y, 1); c.fill(ellipse(34, 18, 8.2, 13.7, 6.6, 6.6), Y, 3); c.fill(ellipse(34, 18, 8.8, 14.4, 5.4, 5.4), Y, 2)
    c.outline()
    beat = (0, .3, .7, 1, .7, .3)[frame]
    for r, t in ((4.4 + beat * .5, 1), (3.3 + beat * .4, 2), (2.1, 3), (1.2, 4)):
        m = ellipse(34, 18, 8.3, 13.8, r, r)
        c.fill(m, 'flame', t); c.glow = np.where(m, c.c, c.glow)
    return framed(c)


GIVEN = {  # what he holds, to be thanked for it
    'bridge': ['.yYYYYg.', 'yYkkkkYg', 'Yk....kg'],
    'sheaf': ['Y.Y.Y.g', 'yYyYyYg', '.yYYYg.', '..yYg..', '.yY.yg.'],
    'weather': ['..yYYg...', '.YYYYYyg.', 'yYYYYYYyg', '..u..u...', '.u..u....'],
    'fish': ['..yYYg..g', '.YkYYYyyg', 'yYYYYYyg.', '..yYg..yg']}


def him(given):
    """Every statue on the floor is of him."""
    c = Cel(18, 34)
    key = {'a': C(N, 5), 'b': C(N, 4), 'c': C(N, 3), 'd': C(N, 2), 'k': C(N, 1), 'Y': C(Y, 4), 'y': C(Y, 3), 'g': C(Y, 1), 'u': C(Y, 4), 'W': C(N, 4), 'w': C(N, 3)}
    c.map(2, 10, [row.replace('W', 'b').replace('w', 'c').replace('k', 'b' if 9 < i < 20 else 'k') for i, row in enumerate(KING[:-1])], key)
    c.outline(C('woad', 1))
    c.c[:10] = -1; c.map(2, 9, KING[:1], {'a': C(Y, 4)}); c.map(2, 10, KING[:1], {'a': C(Y, 3)})
    c.rect(2, 31, 15, 31, C(N, 5)); c.rect(2, 32, 15, 32, C(N, 2))
    rows = GIVEN[given]
    wide = max(map(len, rows))
    c.map(9 - (wide + 1) // 2, 20, rows, key)  # held before him in both hands
    return hung(c, line=False)


def mirror():
    """He had one put up wherever there was no statue."""
    c, yy, xx = canvas(18, 34)
    glass = ellipse(34, 18, 8.5, 12, 5.6, 7) | (np.abs(xx - 8.5) < 5.6) & (yy >= 12) & (yy <= 28)
    frame_ = grow(grow(glass))
    c.fill(frame_, Y, np.where(xx < 8, 3, 2)); c.fill(frame_ & ~move(frame_, 1, 1), Y, 4); c.fill(frame_ & ~move(frame_, -1, -1), Y, 0); c.fill(grow(glass) & ~glass, Y, 1)
    c.fill(glass, 'woad', 2); c.fill(glass & (xx * 1. + yy < 21), 'woad', 3)
    for k, t in ((26, 4), (27, 4), (28, 4), (31, 4), (38, 3), (39, 3)):
        c.fill(glass & (xx + yy == k), 'woad', t)
    c.map(6, 1, ['.Y.Y.Y', '.yYyYg', '.gyyyg'], GOLD)
    c.line(5, 27, 9, 22, C('woad', 1)); c.line(9, 22, 8, 19, C('woad', 1))  # it has cracked: seven years, and then some
    c.outline(C(N, 1))
    return framed(c), {'foot': [9, 33], 'cells': [0, 0], 'lies': 'face'}


def sheet_of(w, h):
    c = Cel(w, h)
    return (c, *np.mgrid[0:h, 0:w])


def solid(c, ramp, *faces):
    """Flat planes, each (tone, its corners...)."""
    for t, *pts in faces:
        c.fill(poly(c.h, c.w, pts), ramp, t)


def colossus():
    """The last king, out of the living rock, a good deal larger than any of them was. There was everything of him but the face when the money ran out.
    In his right hand the leash, and at the end of it, no bigger than a lapdog, the dragon."""
    c, yy, xx = sheet_of(118, 150)
    cx = 58
    # the recess: an arch in three steps, each further back
    for r, t in ((55, 4), (51, 1), (49, 3), (46, 1), (44, 2)):
        m = (np.hypot(xx - cx, (yy - 57)) < r) & (yy <= 57) | (np.abs(xx - cx) < r) & (yy > 57) & (yy < 146)
        c.fill(m, N, np.where(xx < cx, t, max(t - 1, 1)) if t > 2 else t)
    back = (np.hypot(xx - cx, (yy - 57)) < 44) & (yy <= 57) | (np.abs(xx - cx) < 44) & (yy > 57) & (yy < 146)
    c.fill(back, 'woad', np.where(xx < cx - 20 - yy * .1, 0, 1))
    far, a = np.hypot(xx - cx, yy - 40), np.arctan2(40 - yy, xx - cx)
    k = np.floor((a + np.pi) / (np.pi / 12)).astype(int)
    rays = back & (far < np.where(k % 2, 42, 34)) & (far > 15) & (yy < 76) & (((a + np.pi) / (np.pi / 12)) % 1 < .55)
    c.fill(rays, Y, np.where((k % 2 == 1) & (xx < cx + 8), 2, 1)); c.fill(back & (far < 24) & (far > 21), Y, 2); c.fill(back & (far <= 21), 'woad', 2)
    for q in range(7):  # the stones of the arch
        w = np.pi * (q + .5) / 7
        for r in range(51, 56):
            c.dot(round(cx + np.cos(w) * r), round(57 - np.sin(w) * r), C(N, 2))
    # his chair
    solid(c, N, (3, (36, 44), (80, 44), (82, 132), (34, 132)), (4, (36, 44), (40, 44), (39, 132), (34, 132)), (2, (74, 44), (80, 44), (82, 132), (76, 132)), (5, (34, 41), (82, 41), (82, 45), (34, 45)), (2, (35, 46), (81, 46), (81, 48), (35, 48)))
    for x in (34, 78):
        c.fill(ellipse(c.h, c.w, x + 2, 37, 4.4, 4.4), Y, 2); c.fill(ellipse(c.h, c.w, x + 1, 36, 2.8, 2.8), Y, 3); c.dot(x, 35, C(Y, 4))
    for x0, lit_ in ((24, 1), (76, 0)):  # its arms, a lion's width each
        solid(c, N, (3 + lit_, (x0, 92), (x0 + 16, 92), (x0 + 16, 134), (x0, 134)), (2 + lit_, (x0 + 11, 94), (x0 + 16, 94), (x0 + 16, 134), (x0 + 11, 134)), (5, (x0 - 1, 88), (x0 + 17, 88), (x0 + 17, 92), (x0 - 1, 92)))
        c.rect(x0, 93, x0 + 16, 93, C(N, 2)); c.rect(x0 + 3, 100, x0 + 8, 126, C(N, 2)); c.rect(x0 + 4, 101, x0 + 8, 126, C(N, 3 + lit_)); c.rect(x0 + 3, 100, x0 + 8, 100, C(N, 1))
    # his robe: shoulders, chest, the fall of it over his knees
    solid(c, N, (4, (47, 58), (69, 58), (80, 66), (84, 86), (76, 92), (72, 98), (44, 98), (40, 92), (32, 86), (36, 66)), (5, (47, 58), (58, 58), (54, 78), (44, 96), (40, 92), (32, 86), (36, 66)),
          (3, (70, 59), (80, 66), (84, 86), (76, 92), (70, 88), (72, 70)), (2, (78, 68), (80, 66), (84, 86), (79, 90)),
          (5, (40, 94), (76, 94), (80, 104), (36, 104)), (4, (58, 94), (76, 94), (80, 104), (58, 104)),                         # his lap
          (4, (36, 104), (57, 104), (55, 134), (38, 134)), (3, (50, 104), (57, 104), (55, 134), (51, 134)), (5, (36, 104), (42, 104), (43, 134), (38, 134)),
          (4, (59, 104), (80, 104), (78, 134), (61, 134)), (2, (73, 104), (80, 104), (78, 134), (74, 134)), (5, (59, 104), (64, 104), (65, 134), (61, 134)))
    c.rect(57, 104, 58, 134, C(N, 1))
    for x0, y0, x1, y1, t in ((46, 106, 47, 133, 2), (53, 106, 52, 133, 2), (69, 106, 70, 133, 2), (62, 62, 60, 90, 2), (67, 62, 68, 92, 2), (50, 62, 46, 84, 3), (38, 72, 42, 88, 3), (76, 74, 74, 88, 1)):  # its folds
        c.line(x0, y0, x1, y1, C(N, t)); c.line(x0 + 1, y0, x1 + 1, y1, C(N, min(5, t + 2)))
    c.fill(poly(c.h, c.w, [(50, 58), (66, 58), (62, 70), (58, 86), (54, 70)]), Y, 2); c.fill(poly(c.h, c.w, [(50, 58), (57, 58), (56, 72), (54, 70)]), Y, 3); c.rect(56, 84, 60, 88, C(Y, 3)); c.rect(57, 85, 58, 86, C(Y, 4))  # his collar of office
    solid(c, N, (5, (26, 84), (38, 80), (40, 86), (28, 91)), (3, (28, 90), (40, 86), (40, 89), (30, 93)), (4, (78, 80), (90, 84), (88, 91), (76, 86)), (2, (76, 86), (88, 91), (86, 93), (76, 89)))  # his hands on them
    # his head: a block with the corners taken off, a line down it in chalk, and the crown, which was finished first
    solid(c, N, (4, (49, 32), (67, 32), (68, 54), (63, 59), (53, 59), (48, 54)), (5, (49, 32), (54, 32), (53, 58), (48, 54)), (3, (63, 32), (67, 32), (68, 54), (63, 59)), (2, (53, 59), (63, 59), (65, 62), (51, 62)))
    c.line(58, 35, 58, 56, C('woad', 3))
    for x, y in ((55, 38), (61, 41), (54, 50), (63, 52), (60, 36)):
        c.line(x, y, x + 2, y + 2, C(N, 3))
    for i, x in enumerate((47, 51, 55, 59, 63, 67)):
        h = (7, 9, 12, 12, 9, 7)[i]
        solid(c, Y, (3 - (i > 3), (x - 1, 32), (x + 3, 32), (x + 1, 32 - h)))
        c.line(x - 1, 31, x + 1, 32 - h, C(Y, 4 if i < 4 else 3))
    c.rect(46, 30, 70, 34, C(Y, 3)); c.rect(46, 30, 62, 30, C(Y, 4)); c.rect(46, 34, 70, 34, C(Y, 1)); c.rect(64, 31, 70, 33, C(Y, 2))
    # what he sits on, and his feet
    solid(c, N, (4, (40, 130), (52, 130), (53, 138), (38, 138)), (4, (63, 130), (75, 130), (78, 138), (63, 138)), (5, (40, 130), (46, 130), (45, 137), (38, 137)), (5, (63, 130), (68, 130), (68, 137), (63, 137)))
    for y, t in zip(range(136, 149), (5, 4, 4, 3, 3, 3, 2, 5, 4, 3, 3, 2, 1)):
        c.rect(14 if y < 143 else 5, y, 102 if y < 143 else 111, y, C(N, t)); c.rect(84 if y < 143 else 92, y, 102 if y < 143 else 111, y, C(N, max(1, t - 1)))
    for i in range(22):  # his titles
        if i % 5 != 4:
            c.rect(20 + i * 3, 139, 20 + i * 3 + i % 2, 140, C(Y, 2 if i < 14 else 1))
    # the dragon, as the king would have it remembered
    small = ['...a......a.Y.....', '...ba....ab.YYb...', '.a.bba..aab.abbbb.', 'aa..bbaabbb.bbbkbb', '.ab..bbbbbb.abcbb.', '.abb..cbbcbyyyg...', '..abbbbcbbbbabc...', '...abbbbbbbbbbc...', '...abcbbbbbbbcc...', '..aabccbbbcbbc....', '..abbbcbbccabc....', '...bbbccdd.bbc....']
    c.map(84, 125, small, {'a': C(N, 5), 'b': C(N, 4), 'c': C(N, 3), 'd': C(N, 2), 'k': C(N, 1), 'Y': C(N, 5), 'y': C(Y, 3), 'g': C(Y, 1)})
    for i, (x, y) in enumerate(spline_((88, 90), (93, 104), (97, 118), (96, 129), n=34)):  # the leash, in gold: they were proud of it
        c.dot(round(x), round(y), C(Y, 4 if i % 3 == 0 else 2))
    for x, y, n in ((24, 136, 8), (70, 143, 9), (18, 92, 0), (36, 41, 6), (96, 143, 5)):  # and what has grown on him since
        if n:
            moss(c, x, y, n)
    gone = c.a & ~((np.hypot(xx - cx, yy - 57) < 55) | (yy > 57))
    c.c[gone] = -1
    c.outline()
    return framed(c), {'foot': [cx, 149]}


def spline_(*pts, n=60):
    from dungeon_caught import spline
    return spline(*pts, n=n)


def noon_line():
    """Brass let into the floor: the line the sun crosses at noon, and round it the long loop it makes of a year."""
    c, yy, xx = sheet_of(66, 112)
    for t in np.linspace(0, 2 * np.pi, 700):
        x, y = 32 + 15 * np.sin(2 * t) * (1 + .35 * np.sin(t)), 54 - 42 * np.sin(t)
        for dx in (0, 1):
            c.dot(round(x) + dx, round(y), C(Y, 3 if x < 32 else 2))
    c.rect(32, 3, 33, 107, C(Y, 3)); c.rect(33, 3, 33, 107, C(Y, 1))
    for i, y in enumerate(range(10, 104, 11)):  # its months
        w = 7 if i % 3 == 0 else 4
        c.rect(32 - w, y, 33 + w, y, C(Y, 2)); c.rect(32 - w, y + 1, 33 + w, y + 1, C(N, 1))
    for y in (12, 54, 96):
        c.fill(ellipse(c.h, c.w, 32.5, y, 3.4, 2.6), 'woad', 1); c.fill(ellipse(c.h, c.w, 32.5, y, 2.2, 1.6), Y, 4)
    worn_ = noise(112, 66, 9, 77)
    c.c = np.where((worn_ > .74) & c.a, C(N, 2), c.c)  # many feet have crossed it since
    return laid(c)


def tree_bed():
    """One of his columns, where the light fell, and what has split it: earth, grass, and nobody to pull it up."""
    c, yy, xx = sheet_of(44, 40)
    whole = MORE.pillar_vault()[0]
    dyed((whole, {}), regal=N, oldgold=Y)
    stump = Cel(whole.w, 24)
    stump.c = whole.c[-24:].copy()
    top = np.array([5, 4, 4, 3, 5, 6, 6, 4, 2, 2, 1, 3, 4, 6, 7, 7, 6, 8, 9, 9, 8, 10, 10, 11, 11, 11, 11, 11, 11, 11, 11, 11])[:whole.w]
    sy = np.mgrid[0:24, 0:whole.w][0]
    stump.c[sy < top[None, :]] = -1
    stump.c = np.where((sy == top[None, :]) & stump.a, C(N, 5), stump.c)
    c.put(stump, -2, 14)
    c.fill(ellipse(40, 44, 29, 36, 12.6, 5.4) & (yy < 39), 'soil', 1); c.fill(ellipse(40, 44, 28, 35, 11, 4.4) & (yy < 38), 'soil', 2)
    solid(c, N, (4, (26, 30), (33, 27), (41, 30), (34, 33)), (3, (26, 30), (34, 33), (34, 38), (27, 36)), (2, (34, 33), (41, 30), (41, 35), (34, 38)))
    g = rng(960)
    for x in range(14, 42, 2):
        n, y = int(g.integers(3, 8)), 38 - int(g.integers(0, 3))
        for j in range(n):
            c.dot(x + (j > n * .5) * (1 if x % 4 else -1), y - j, C('leaf', 2 + (j > 1) + (j > n * .6)))
        c.dot(x + 1, y, C('leaf', 2)); c.dot(x + 1, y - 1, C('leaf', 3))
    for x, y in ((17, 31), (24, 33), (36, 32), (40, 34)):
        c.map(x, y, ['.w.', 'wyw', '.w.'], {'w': C('snow', 5), 'y': C('straw', 2)})
    return stand(c, cells=(2, 1), foot=22)


def lawn():
    """Where the day falls it has grown, and where it stops falling it stops."""
    c, yy, xx = sheet_of(100, 58)
    n = noise(58, 100, 13, 963)
    far = np.hypot((xx - 50) / 45., (yy - 29) / 25.) + (n - .5) * .9
    c.fill(far < .78, 'moss', 2); c.fill(far < .6, 'moss', 3); c.fill((far < .78) & ~(move(far < .78, 0, -1)), 'moss', 1)
    joint = ((yy % 21) < 1) | ((xx + (yy // 21) * 7) % 32 < 1)
    c.c[(far > .5) & ~joint & (noise(58, 100, 7, 964) > .5)] = -1  # it came up by the joints
    g = rng(965)
    for _ in range(120):
        a, r = g.uniform(0, 6.28), g.random() ** .7
        x, y = int(50 + np.cos(a) * r * 42), int(30 + np.sin(a) * r * 23)
        if far[y, x] > .8:
            continue
        h = int(g.integers(2, 5))
        for j in range(h):
            c.dot(x + (j == h - 1) * int(g.choice((-1, 1))), y - j, C('leaf', 3 + (j > 0) * (r < .7)))
        if g.random() < .16:
            c.map(x - 1, y - h - 1, ['.w.', 'wyw', '.w.'] if g.random() < .5 else ['b.b', '.b.', 'b.b'], {'w': C('snow', 5), 'y': C('straw', 2), 'b': C('lilac', 2)})
    return laid(c)


def noon_things():
    out = {**common(N, Y, 'drift'), **rugs('woad', Y), 'colossus': colossus(), 'noon_line': noon_line(), 'tree_bed': tree_bed(), 'lawn': lawn(),
           **held(None, CAUGHT.ammonite, CAUGHT.fern, CAUGHT.fish, abyss='chalk', reef='chalk', lode='chalk', pit='chalk', silt='chalk', water='chalk')}
    out['lamp'] = ([sun_lamp(k) for k in range(6)], dict(LAMP, flame=[8, 14]))
    out.update({'him_' + k: him(k) for k in GIVEN}); out['mirror'] = mirror()
    return out


def noon_deep():
    """The mountain near its skin: limestone laid down flat, bed on bed, with what grows let down through it. The day gets in by its cracks."""
    s, g = Section('chalk'), rng(920)
    highs = np.cumsum([0] + [int(g.choice((11, 17, 24, 32, 41, 20))) for _ in range(20)])
    highs = [h for h in highs if h < TALL - 12]
    k, down = beds(s, [bent(h + 6, 921 + i, (1, 7), (2, 5), (5, 1.4)) for i, h in enumerate(highs)])
    tone = np.array([(2, 3, 2, 1, 2, 3, 3, 2)[i % 8] for i in range(len(highs))])[k]
    s.lay(s.yy >= 0, tone)
    s.lay(down < 1, 0); s.lay((down >= 1) & (down < 2), np.minimum(tone + 1, 4))
    soft_ = cloud(24, 5, 940)
    s.by((down > 7) & (soft_ > .6), -1); s.by((down > 4) & (soft_ < .3), 1)
    for i in range(70):  # where each bed has parted, upright
        x, n = g.uniform(0, WIDE), int(g.integers(0, len(highs)))
        m = (k == n) & (np.abs(near(s.xx - x - 2 * np.sin(s.yy / 5. + i), WIDE)) < .6)
        s.lay(m, 0); s.lay(by(m, 1, 0) & ~m & (k == n), np.minimum(tone + 1, 4))
    s.tidy(1)
    light = np.zeros(s.c.shape, bool)
    for q, seed in (([(60, -10), (74, 50), (52, 110), (80, 180), (66, 240)], 941), ([(300, 120), (322, 190), (306, 250), (340, 330), (330, 394)], 942), ([(440, 20), (452, 80), (430, 130)], 943)):  # a crack the sky has found
        run = broken_line(q, seed, .2, 9)
        wide = s.trace(run, (3, 1))
        s.lay(swell(wide, 2) & ~wide, 4); s.lay(wide, 5); light |= swell(wide, 2)
    s.under = np.where(light, .5, 1)
    for i, (x, y, long) in enumerate(((30, 20, 120), (200, 90, 150), (410, 200, 130), (130, 260, 110), (270, 330, 90), (480, 300, 120))):
        rooty(s, x, y, np.pi / 2 + g.uniform(-.3, .3), long, 3, 950 + i)
    return s


def rooty(s, x, y, way, long, wide, seed, ramp='leaf'):
    """What grows down through the rock, and its leaves where there is day for them."""
    g, pts, d = rng(seed), [(x, y)], way
    for _ in range(int(long / 6)):
        d += .5 * (way - d) + g.uniform(-.45, .45)
        x, y = x + np.cos(d) * 6, y + np.sin(d) * 6
        pts.append((x, y))
    m = s.trace(pts, (wide, 1))
    s.lay(swell(m) & ~m, 0); s.fill(m, 'soil', 2); s.fill(m & ~by(m, 1, 0), 'soil', 3)
    for (px, py) in pts[2::2]:
        for dx, dy in ((-3, 0), (2, 1), (-1, 3)):
            if g.random() < .6:
                leaf = s.shape((px + dx, py + dy), (px + dx + 3, py + dy - 1), (px + dx + 4, py + dy + 2), (px + dx + 1, py + dy + 3))
                s.fill(leaf, ramp, 2); s.fill(leaf & ~by(leaf, 0, 1), ramp, 4)


# ---- the king before him: he loved to count, he was afraid of thieves, and he took a tenth of everything

M, B = 'malachite', 'tarnish'
GILT = {'x': C(Y, 0), 'z': C(Y, 0), 'g': C(Y, 1), 'y': C(Y, 2), 'Y': C(Y, 3), 'W': C(Y, 4), 'k': INK}


def grown(yy, xx, spots, widths, wander=0, w=10 ** 6, h=10 ** 6):
    """Malachite: it grows in rings, round as many middles as it began from (x, y, how much sooner than the rest). Which middle, which ring, how far from the next one's."""
    d = np.array([np.hypot(near(xx - x, w), near(yy - y, h)) - soon for x, y, soon in spots])
    two = np.partition(d, 1, 0) if len(spots) > 1 else np.array([d[0], d[0] + 99])
    return np.argmin(d, 0), np.searchsorted(np.cumsum(widths), two[0] + wander), two[1] - two[0]


def drawer(b, x, y, state, seed=0):
    """One house's: shut, pulled out, or gone altogether."""
    b.rect(x - 1, y - 1, x + 7, y + 5, C(B, 0))
    if state == 'gone':
        b.rect(x, y + 4, x + 6, y + 4, C(B, 1)); b.dot(x + 6, y + 1, C(B, 1))
        return
    if state == 'out':
        b.rect(x, y, x + 6, y + 2, INK); b.rect(x, y + 3, x + 6, y + 3, C(B, 2))
        if seed % 2:
            b.rect(x + 2, y + 2, x + 4, y + 2, C(Y, 3)); b.dot(x + 3, y + 1, C(Y, 4))
        x, y = x - 1, y + 4
        b.rect(x, y + 6, x + 8, y + 7, C(B, 0))
        b.rect(x, y, x + 8, y + 5, C(B, 3)); b.rect(x, y, x + 8, y, C(B, 5)); b.rect(x, y, x, y + 5, C(B, 4)); b.rect(x + 8, y + 1, x + 8, y + 5, C(B, 1)); b.rect(x, y + 5, x + 8, y + 5, C(B, 2))
        b.rect(x + 3, y + 2, x + 5, y + 2, C(Y, 4)); b.rect(x + 3, y + 3, x + 5, y + 3, C(Y, 1))
        return
    b.rect(x, y, x + 6, y + 4, C(B, 3)); b.rect(x, y, x + 5, y, C(B, 4)); b.rect(x, y, x, y + 3, C(B, 4)); b.rect(x + 6, y + 1, x + 6, y + 4, C(B, 2)); b.rect(x + 1, y + 4, x + 6, y + 4, C(B, 2))
    b.dot(x + 3, y + 2, C(Y, 4)); b.dot(x + 3, y + 3, C(B, 1))


def coin_rock():
    """Green stone cut across so that its rings show, and between the pilasters drawers, one for every house that owed him. Over them his coin, a bay; and out of each the tenth that was his."""
    b, g = Band(HIGH), rng(1001)
    b.fill(b.yy >= 0, M, 1)
    for i, px in bays(b, 24):
        px = int(px)
        # above, a slab, and the coin on it
        here = (np.abs(b.xx - px) < 12) & (b.yy >= 6) & (b.yy < 23)
        k, n, _ = grown(b.yy, b.xx, [(px + (-9, 7, -4, 10)[i % 4], (9, 21, 22, 7)[i % 4], 0)], (3, 2, 2, 3, 1, 3, 2, 2, 3, 2, 1, 3))
        b.fill(here, M, np.array([3, 2, 3, 2, 1, 2, 3, 2, 2, 3, 1, 2, 3])[n])
        far, a = np.hypot(b.xx - px, b.yy - 14.4), np.degrees(np.arctan2(14.4 - b.yy, b.xx - px)) % 360
        tenth = (a > 20) & (a < 62)
        b.fill(here & (far < 9), M, 0)
        disc = here & (far < 7.9) & ~tenth
        b.fill(disc, Y, np.where((b.xx - px) + (b.yy - 14.4) < -5, 4, np.where((b.xx - px) + (b.yy - 14.4) < 5, 3, 2)))
        b.fill(disc & (far < 6.5), Y, 1); b.fill(disc & (far < 5.8), Y, 2)
        b.map(px - 4, 12, ['Y.W.Y', 'YYWYY', 'yYYYg', 'ggggg'], GILT)
        b.fill(here & tenth & (far > 7.4) & (far < 11), M, 0)
        cut = here & (np.hypot(b.xx - px - 2.4, b.yy - 12.4) < 7.9) & tenth & (np.hypot(b.xx - px - 2.4, b.yy - 12.4) > 2)
        b.fill(cut, Y, 3); b.fill(cut & ~move(cut, 0, 1), Y, 4); b.fill(cut & ~move(cut, -1, 0), Y, 1)
        # below, the drawers
        b.rect(px - 12, 29, px + 11, 48, C(B, 0))
        for row in range(3):
            for col in range(3):
                n = i * 9 + row * 3 + col
                drawer(b, px - 12 + col * 8, 30 + row * 6, 'gone' if n in (8, 19, 30) else 'shut')
        for n, seed in ((4, 1), (12, 0), (27, 1)):
            if n // 9 == i % 4:
                drawer(b, px - 12 + n % 3 * 8, 30 + n % 9 // 3 * 6, 'out', seed)
    for x in range(8, W, 32):  # green pilasters, in gold shoes
        for ((px, _),) in b.each((x, 0)):
            px = int(px)
            for y0, y1, soon in ((6, 22, 0), (30, 50, 5)):
                here = (b.xx >= px - 4) & (b.xx < px + 4) & (b.yy >= y0) & (b.yy <= y1)
                k, n, _ = grown(b.yy, b.xx * 1., [(px - 3, y0 + 7 + (x // 32 * 5) % 9, 0)], (2, 1, 2, 2, 1, 2, 2, 1, 2, 2))
                b.fill(here, M, np.array([4, 3, 4, 3, 2, 3, 4, 3, 3, 4, 3])[n])
                b.rect(px - 4, y0, px - 4, y1, C(M, 1)); b.rect(px - 3, y0, px - 3, y1, C(M, 5)); b.rect(px + 2, y0, px + 2, y1, C(M, 2)); b.rect(px + 3, y0, px + 3, y1, C(M, 0))
                for y, wide, tones in ((y0, 5, (4, 3, 2)), (y0 + 1, 5, (2, 1, 1)), (y0 + 2, 4, (3, 3, 1)), (y1 - 2, 4, (3, 3, 1)), (y1 - 1, 5, (4, 3, 2)), (y1, 5, (2, 1, 0))):
                    b.rect(px - wide, y, px + wide - 1, y, C(Y, tones[1])); b.rect(px - wide, y, px - wide + 2, y, C(Y, tones[0])); b.rect(px + wide - 3, y, px + wide - 1, y, C(Y, tones[2]))
    for y0 in (0, UP):
        ledge(b, y0, (5, 4, 3, 2, 1, 0), M)
        b.rect(0, y0 + 2, b.w - 1, y0 + 2, C(Y, 2)); b.rect(0, y0 + 3, b.w - 1, y0 + 3, C(Y, 1))
        b.fill((b.yy == y0 + 2) & (b.xx % 7 < 3), Y, 3)
    ledge(b, 49, (4, 3, 2, 3, 3, 2, 1), M)
    b.rect(0, 50, b.w - 1, 50, C(Y, 1)); b.fill((b.yy == 50) & (b.xx % 11 < 5), Y, 2)
    for x, y0, y1 in ((20, 0, 1), (58, 0, 1), (91, 0, 1), (120, 0, 1), (33, 24, 25), (74, 24, 25), (109, 24, 25), (14, 51, 55), (46, 51, 55), (78, 51, 55), (110, 51, 55)):
        for ((px, _),) in b.each((x, 0)):
            b.rect(int(px), y0, int(px), y1, C(M, 1))
    out = {**walls(b, C('serpent', 0)), **rim(coping(M, 4, 1005, trim=(Y, 2))), **ends_of(M, (None, 5, 4, 3, 1, 4, 4, 2, 3, 2, 0), ((0, 5), (1, 4), (24, 5), (25, 4), (49, 4), (50, 3)))}
    for end in ('end_left', 'end_right'):
        c = out[end][0]
        for y in (3, 27, 51):
            m = c.a & (np.mgrid[0:c.h, 0:c.w][0] == y + 1) & (c.c != INK)
            c.fill(m, Y, 2)

    f = Band(24)
    f.fill((f.yy >= 8) & (f.yy < 9), M, 0)
    for cx, half, high, n in ((66, 17, 7, 74), (12, 8, 3, 16), (112, 5, 2, 7)):  # what would not go in the drawers
        m = (f.yy >= 9 - high * np.clip(1 - np.abs(f.xx - 40 - cx) / half, 0, 1) ** .8) & (f.yy < 11) & (np.abs(f.xx - 40 - cx) < half)
        f.fill(m, Y, 1); f.fill(m & ~move(m, 0, 1), Y, 2)
        spots = sorted(((9 - high + high * 1.9 * g.random() ** .8, cx + g.normal(0, half * .5)) for _ in range(n)))
        for y, x in spots:
            if abs(x - cx) < half + 3 and y > 8 - high * (1 - min(1, abs(x - cx) / half)):
                coin_(f, x + 39, y, g)
    for x, y in ((31, 12), (40, 13), (90, 12), (95, 14)):
        coin_(f, x + 39, y, g)
    out['foot'] = strip(f)

    # its floor: green slabs and black ones by turns, polished, strips of brass between them and a coin where four meet
    b = Band(W)
    ax, ay = (b.xx - b.my) % W, (b.yy - b.my) % W
    b.fill(b.yy >= 0, M, 1)
    levels = (0, 21, 43, 64, 85, 107, 128)
    for row, (y0, y1) in enumerate(zip(levels, levels[1:])):
        for col in range(4):
            x0, x1 = col * 32, col * 32 + 32
            here = (ax >= x0 + 1) & (ax < x1) & (ay >= y0 + 1) & (ay < y1)
            g2 = rng(1100 + row * 4 + col)
            spot = [(x0 + g2.uniform(-4, 36), y0 + g2.choice((-3, 24)) + g2.uniform(-3, 3), 0), (x0 + g2.uniform(4, 28), y0 + g2.uniform(2, 19), -9)]
            k, n, apart = grown(ay * 1.3, ax, [(x, y * 1.3, s) for x, y, s in spot], g2.choice((2, 3, 4, 5, 6), 14), 0)
            if (row + col) % 2:
                tone = np.array([2, 3, 2, 2, 3, 2, 3, 3, 2, 2, 3, 2, 3, 2, 2])[n]
                b.fill(here, M, tone)
            else:
                b.fill(here, 'serpent', np.array([1, 1, 1, 2, 1, 1, 1, 1, 2, 1, 1, 1, 1, 2, 1])[n])
            b.fill(here & (ay < y0 + 2), M, 3 if (row + col) % 2 else 2)
    brass = (ax % 32 < 1) | np.isin(ay, levels)
    b.fill(brass, B, 2)
    b.fill(brass & (b.whole(ring(W, 7, 9, 1101)) > .6), B, 3)
    for y in levels[:-1]:
        for x in range(0, W, 32):
            for ((px, py),) in b.each((x, y)):
                b.map(int(px) - 2, int(py) - 1, ['.YY..', 'YWyg.', 'yyyg.', '.gg..'], GILT)
    for q in ([(40, 26), (46, 31), (52, 30), (60, 36)], [(100, 70), (106, 76), (114, 78)], [(8, 90), (14, 96), (13, 103)]):
        cleft(b, q, M, 3)
    out.update(floors(b))
    out.update(ways(M, (3, 2, 2), 1103))
    return out


def coin_(c, x, y, g):
    """One, on its back."""
    x, y = int(x), int(y)
    c.map(x, y, ['.YY.', 'yWYg', '.gg.'] if g.random() < .6 else ['YYg', 'ygx'], GILT)


def coin_lamp(frame):
    """A flame, and a dish of gold behind it: he would have the light twice."""
    c, yy, xx = canvas(18, 34)
    c.fill(ellipse(34, 18, 8.5, 10, 8.2, 8.2), Y, 1); c.fill(ellipse(34, 18, 8.1, 9.6, 7.4, 7.4), Y, 2)
    a = np.degrees(np.arctan2(10 - yy, xx - 8.5)) % 45
    c.fill(ellipse(34, 18, 8.5, 10, 7.2, 7.2) & (a < 20), Y, 3)
    c.fill(ellipse(34, 18, 8.2, 9.7, 8.2, 8.2) & ~ellipse(34, 18, 9, 10.6, 7.8, 7.8), Y, 4)
    c.map(4, 18, ['.YYYYyyg..', 'YWYyyyggx.', '.yyyyggx..', '...yYg....', '...yYg....', '..yYYyg...', '...ygx....'], GILT)
    c.outline()
    beat = (0, .5, 1, .5, 0, .3)[frame]
    halo_ = ellipse(34, 18, 8.5, 11, 5 + beat, 6 + beat)
    c.fill(halo_, Y, 2); c.fill(halo_ & ~ellipse(34, 18, 8.5, 11, 4 + beat, 5 + beat), Y, 3); c.fill(ellipse(34, 18, 8.5, 12, 3.4, 4.4), Y, 1); c.glow = np.where(halo_, c.c, c.glow)
    fire(c, 8.5, 18, frame, 10, 3)
    return framed(c)


def round_part(c, d, lit_, r0, r1, ramp, tones):
    """A ring of a round thing, lit from the upper left: (lit, flat, in the shade)."""
    m = (d >= r0) & (d < r1)
    c.fill(m, ramp, np.where(lit_ > .45, tones[0], np.where(lit_ > -.4, tones[1], tones[2])))
    return m


def great_door():
    """An arm thick, gold over iron, and four keyholes: four people had to turn them at once."""
    c, yy, xx = sheet_of(128, 124)
    cx, cy = 60., 61.5
    d, a = np.hypot(xx - cx, yy - cy), np.degrees(np.arctan2(yy - cy, xx - cx)) % 360
    lit_ = (-(xx - cx) * .6 - (yy - cy) * .8) / np.maximum(d, 1)
    for y0 in (28, 78):  # its hinges, a yoke of oxen each
        solid(c, B, (3, (106, y0), (125, y0), (125, y0 + 17), (106, y0 + 17)), (4, (106, y0), (125, y0), (125, y0 + 3), (106, y0 + 3)), (1, (106, y0 + 14), (125, y0 + 14), (125, y0 + 17), (106, y0 + 17)))
        c.rect(117, y0 - 3, 122, y0 + 20, C(Y, 2)); c.rect(118, y0 - 3, 119, y0 + 20, C(Y, 4)); c.rect(122, y0 - 2, 122, y0 + 20, C(Y, 0))
        for x in (109, 113):
            c.rect(x, y0 + 7, x + 1, y0 + 8, C(Y, 3)); c.dot(x + 1, y0 + 9, C(B, 0))
    round_part(c, d, lit_, 0, 61, M, (4, 3, 2)); round_part(c, d, lit_, 59.4, 61, M, (5, 4, 2)); round_part(c, d, lit_, 53.5, 55.5, M, (2, 1, 1))
    c.fill((d > 54) & (d < 61) & (a % 20 < 1.1), M, 1)
    c.fill(d < 53.5, 'serpent', 0)
    round_part(c, d, lit_, 44, 51.5, B, (4, 3, 2)); round_part(c, d, lit_, 50, 51.5, B, (5, 4, 2)); round_part(c, d, lit_, 43.4, 45, B, (1, 1, 3))
    field = d < 43.4
    k, n, _ = grown(yy, xx * 1., [(34, 40, 0), (88, 92, 2), (78, 30, -8)], (4, 2, 3, 2, 4, 1, 3, 3, 2, 4, 2, 3, 1, 4, 3, 2, 3, 3, 3, 3))
    c.fill(field, M, np.array([3, 2, 3, 2, 2, 1, 2, 3, 2, 3, 2, 2, 1, 2, 3, 2, 3, 2, 2, 3, 2])[n])
    c.fill((d > 41.5) & field, M, 0)
    for q in range(8):  # the bolts, home
        w = np.radians(22.5 + q * 45)
        along, off = (xx - cx) * np.cos(w) + (yy - cy) * np.sin(w), -(xx - cx) * np.sin(w) + (yy - cy) * np.cos(w)
        up = 1 if np.cos(w) > 0 else -1  # which of its sides the light is on
        for r0, r1, wide in ((30, 50.5, 3.4), (39, 43.5, 5)):
            m = (along > r0) & (along < r1) & (np.abs(off) < wide)
            c.fill(m, Y, np.where(off * up < -wide * .35, 4, np.where(off * up < wide * .4, 3, 1)))
            c.fill(grow(m) & ~m & (d < 41.5) & (off * up > 0), M, 0)
    for x, y in ((cx, cy - 36), (cx + 36, cy), (cx, cy + 36), (cx - 36, cy)):  # north, east, south and west
        m = np.hypot(xx - x, yy - y)
        c.fill(m < 6.6, M, 0); c.fill(m < 5.7, Y, np.where((xx - x) + (yy - y) < -2, 4, np.where((xx - x) + (yy - y) < 4, 3, 1)))
        x, y = int(round(x)), int(round(y))
        c.rect(x - 1, y - 2, x + 1, y, INK); c.rect(x, y + 1, x, y + 3, INK)
    for q in range(24):
        w = np.radians(q * 15 + 7.5)
        x, y = int(round(cx + 48 * np.cos(w))), int(round(cy + 48 * np.sin(w)))
        if 2 < q * 15 % 45 or True:
            c.rect(x, y, x + 1, y + 1, C(Y, 3)); c.dot(x, y, C(Y, 4)); c.dot(x + 1, y + 2, C(B, 1))
    round_part(c, d, lit_, 0, 30, Y, (4, 3, 1)); round_part(c, d, lit_, 27.5, 30, Y, (3, 2, 0)); round_part(c, d, lit_, 0, 25.5, B, (1, 2, 3)); round_part(c, d, lit_, 0, 24, B, (3, 2, 2))
    for q in range(3):  # the wheel
        w = np.radians(q * 120 - 90)
        along, off = (xx - cx) * np.cos(w) + (yy - cy) * np.sin(w), -(xx - cx) * np.sin(w) + (yy - cy) * np.cos(w)
        m = (along > 3) & (along < 25) & (np.abs(off) < 1.7)
        c.fill(move(m, 2, 2) & (d < 24), B, 1)
        c.fill(m, Y, np.where(off * (1 if np.cos(w) >= 0 else -1) < .2, 4, 2))
        knob = np.hypot(xx - cx - 24 * np.cos(w), yy - cy - 24 * np.sin(w))
        c.fill(knob < 3.6, B, 0); c.fill(knob < 2.9, Y, 3); c.dot(round(cx + 24 * np.cos(w)) - 1, round(cy + 24 * np.sin(w)) - 1, C(Y, 4))
    c.fill(move((d > 14) & (d < 17.5), 1, 2) & (d < 24) & ~((d > 14) & (d < 17.5)) & (c.c // 8 == RAMP[B]), B, 1)
    round_part(c, d, lit_, 14, 17.5, Y, (4, 3, 1)); round_part(c, d, lit_, 0, 6.5, Y, (4, 3, 1)); round_part(c, d, lit_, 0, 4, Y, (4, 4, 2)); round_part(c, d, lit_, 0, 2, Y, (2, 1, 1))
    for x, y in ((31, 70), (33, 75), (29, 77), (35, 66)):  # somebody has tried
        c.line(x, y, x + 4, y - 3, C(M, 4)); c.line(x, y + 1, x + 4, y - 2, C(M, 0))
    c.c[123:] = -1
    c.outline()
    for x, y in ((38, 20), (22, 42), (54, 46), (46, 30), (118, 30)):
        c.glow[y, x] = C(Y, 4)
    return framed(c), {'foot': [61, 122], 'glints': [[40, 22], [20, 44], [52, 47], [95, 26], [25, 62], [119, 34], [84, 97]]}


def balance():
    """The king's own scales. Nothing in the one, nothing in the other."""
    c, yy, xx = sheet_of(128, 138)
    cx = 63
    # the recess they stand in: one slab, cut where its rings were widest
    box = (np.abs(xx - cx) < 58) & (yy > 3) & (yy < 128) & (np.abs(xx - cx) + np.maximum(0, 22 - yy) < 62)
    c.fill(box, M, 3); c.fill(box & ~move(box, 1, 1), M, 5); c.fill(box & (xx > cx + 50), M, 2)
    inner = (np.abs(xx - cx) < 52) & (yy > 9) & (yy < 124) & (np.abs(xx - cx) + np.maximum(0, 26 - yy) < 56)
    c.fill(grow(grow(inner)) & ~inner, Y, np.where(xx + yy < 100, 3, 2)); c.fill(grow(inner) & ~inner, Y, 1)
    k, n, apart = grown(yy * 1., xx * 1., [(54, 44, 6), (96, 92, 0), (22, 104, -6)], (6, 3, 2, 4, 2, 5, 3, 2, 3, 4, 2, 2, 5, 3, 3, 2, 4, 3, 4, 4, 4, 4))
    c.fill(inner, M, np.array([2, 1, 2, 1, 2, 1, 1, 2, 1, 2, 1, 2, 1, 1, 2, 1, 2, 1, 1, 2, 1, 2, 1])[n]); c.fill(inner & (apart < 1.6), M, 0)
    c.fill(inner & ((~move(inner, 4, 0)) | (~move(inner, 0, 4))), M, 0)
    # the foot
    for y, half, t in ((130, 40, 4), (131, 40, 3), (132, 40, 3), (133, 40, 2), (134, 42, 4), (135, 42, 3), (136, 42, 1), (124, 27, 5), (125, 27, 4), (126, 27, 3), (127, 27, 3), (128, 27, 2), (129, 27, 1)):
        c.rect(cx - half, y, cx + half, y, C(M, t)); c.rect(cx + half // 2, y, cx + half, y, C(M, max(0, t - 1)))
    for y, half in ((129, 30), (123, 18), (122, 15), (121, 11), (120, 8)):
        c.rect(cx - half, y, cx + half, y, C(Y, 2)); c.rect(cx - half, y, cx - half // 3, y, C(Y, 4 if y < 124 else 3)); c.rect(cx + half // 2, y, cx + half, y, C(Y, 1))
    # the stem, and its rings
    for i, t in enumerate((1, 3, 4, 3, 3, 2, 1, 0)):
        c.rect(cx - 3 + i, 40, cx - 3 + i, 120, C(Y, t))
    for y, half in ((52, 6), (70, 5), (88, 5), (106, 6)):
        for dy, t in ((0, 4), (1, 3), (2, 2), (3, 0)):
            c.rect(cx - half, y + dy, cx + half + 1, y + dy, C(Y, t)); c.rect(cx + 3, y + dy, cx + half + 1, y + dy, C(Y, max(0, t - 2)))
    # the beam, down on his side
    ends_ = ((25, 52), (102, 28))
    for i, x in enumerate(range(25, 103)):
        y = 52 - 24 * (x - 25) / 77.
        half = 1.2 + 2.6 * (1 - abs(x - 63.5) / 39.) ** 1.3
        for j in range(int(round(y - half)), int(round(y + half)) + 1):
            c.dot(x, j, C(Y, 4 if j == int(round(y - half)) else (1 if j == int(round(y + half)) else 3)))
    for x, y in ends_:
        c.fill(np.hypot(xx - x, yy - y) < 3.4, Y, 2); c.fill(np.hypot(xx - x + .6, yy - y + .6) < 2.3, Y, 4); c.dot(x, y, C(Y, 0))
    c.fill(np.hypot(xx - 63.5, yy - 40) < 6.4, Y, 2); c.fill(np.hypot(xx - 63, yy - 39.4) < 5.2, Y, 4); c.fill(np.hypot(xx - 64, yy - 40.4) < 4.4, Y, 3); c.fill(np.hypot(xx - 63.5, yy - 40) < 2, M, 4)
    c.line(63, 46, 60, 60, C(Y, 4)); c.line(64, 46, 61, 60, C(Y, 1))  # its tongue
    c.map(cx - 7, 17, ['.W...W...W..', '.Y...Y...Y..', 'WY..WYY..Yy.', 'YYyYYYYyYYyg', '.YYYYYYYYyg.', '.WWYYYYyygg.', '..gggggggx..', '...yYYyg....', '....Yyg.....', '....Yyg.....', '....Yyg.....', '....Yyg.....', '....Yyg.....', '....Yyg.....', '....Yyg.....', '....Yyg.....'], GILT)
    # chains, and the two pans
    for (x, y), low in zip(ends_, (106, 78)):
        for dx in (-15, 0, 15):
            m = np.linspace(0, 1, 2 * (low - y))
            for j, t in enumerate(m):
                c.dot(round(x + dx * t), round(y + (low - y) * t), C(Y, 3 if j % 4 < 2 else 1))
        bowl_ = (np.abs(xx - x) < 17) & (yy >= low) & (((xx - x) / 17.) ** 2 + ((yy - low) / 9.5) ** 2 < 1)
        c.fill(bowl_, Y, np.where(xx - x < -6, 3, np.where(xx - x < 7, 2, 1))); c.fill(bowl_ & (yy > low + 4), Y, 1); c.fill(bowl_ & (yy > low + 6), Y, 0)
        c.rect(x - 17, low - 1, x + 17, low - 1, C(Y, 4)); c.rect(x + 6, low - 1, x + 17, low - 1, C(Y, 3)); c.rect(x - 17, low, x + 17, low, C(Y, 1))
        c.rect(x - 11, low + 2, x - 5, low + 2, C(Y, 4))
    c.outline()
    for x, y in ((62, 38), (20, 51), (97, 29)):
        c.glow[y, x] = C(Y, 4)
    return framed(c), {'foot': [64, 137], 'glints': [[64, 21], [26, 53], [103, 29], [16, 106], [93, 78], [63, 54], [62, 90]]}


def ingots():
    """Every one the same weight, and one of them missing."""
    c, yy, xx = sheet_of(142, 60)
    c.rect(1, 1, 140, 58, C(M, 3))
    for y, t in enumerate((5, 4, 3, 2, 1, 0)):
        c.rect(1, 1 + y, 140, 1 + y, C(M, t)); c.rect(1, 53 + y, 140, 53 + y, C(M, max(0, (5, 4, 3, 3, 2, 1)[y])))
    c.rect(1, 3, 140, 3, C(Y, 3)); c.rect(1, 4, 140, 4, C(Y, 1)); c.rect(1, 54, 140, 54, C(Y, 2))
    for i in range(5):
        x0 = 8 + i * 26
        c.rect(x0, 7, x0 + 23, 52, C('serpent', 0))
        for row in range(7):
            for col in range(-1, 3):
                x, y = x0 + col * 10 + (row % 2) * 5 + 1, 47 - row * 6
                bar = (yy >= y) & (yy < y + 5) & (xx >= x - (yy - y) * .5 + 1.5) & (xx < x + 9 + (yy - y) * .5 - 1) & (xx >= x0) & (xx <= x0 + 23)
                if (i, row, col) == (2, 4, 1):
                    continue
                if row == 6 and (i * 3 + col) % 4 == 1:
                    continue
                c.fill(bar, Y, np.where(xx < x + 6, 3, 2)); c.fill(bar & (yy == y), Y, 4); c.fill(bar & (yy == y + 4), Y, 0); c.fill(bar & ~move(bar, -1, 0), Y, 1)
                if (i + row * 2 + col) % 5 == 0:
                    c.rect(x + 3, y + 2, x + 5, y + 2, C(Y, 1))
    for i in range(6):
        x = 3 + i * 26
        for j, t in enumerate((1, 5, 4, 3, 1)):
            c.rect(x + j, 7, x + j, 52, C(M, t))
        for y in (7, 8, 50, 51):
            c.rect(x - 1, y, x + 5, y, C(Y, 4 if y in (7, 50) else 1))
    c.outline()
    return framed(c), {'foot': [71, 59], 'glints': [[14, 12], [38, 30], [66, 43], [92, 18], [118, 36], [129, 48], [52, 24]]}


def tithe():
    """Let into the floor where one comes in: a round of ten parts. Nine are stone."""
    c, yy, xx = sheet_of(80, 56)
    d, a = np.hypot((xx - 40) / 38., (yy - 28) / 26.), np.degrees(np.arctan2((28 - yy) / 26., (xx - 40) / 38.)) % 360
    c.fill(d < 1, B, 2); c.fill((d < 1) & (d > .955) & (xx + yy < 70), B, 4); c.fill(d < .93, M, 1)
    for q in range(10):
        m = (d < .9) & (d > .3) & (np.abs((a - q * 36 - 18 + 180) % 360 - 180) < 16.6)
        if q == 1:
            c.fill(m, Y, 2); c.fill(m & ~move(m, 0, 1), Y, 4); c.fill(m & (d > .8), Y, 3); c.fill(m & ~move(m, -1, 0), Y, 1); c.fill(m & (np.abs(d - .62) < .03), Y, 3)
        else:
            c.fill(m, M, 2 + q % 2); c.fill(m & (np.abs(d - .74) < .025), M, 2 + (q + 1) % 2); c.fill(m & (np.abs(d - .5) < .025), M, 2 + (q + 1) % 2)
    c.fill(d < .26, B, 3); c.fill(d < .21, M, 1)
    c.map(37, 26, ['W..W..W', 'Y.YYY.Y', 'YYYYYYy', 'yyyyygg'], GILT)
    worn_ = noise(56, 80, 8, 1130)
    c.c = np.where((worn_ > .78) & c.a & (c.c // 8 != RAMP[Y]), C(M, 2), c.c)
    return laid(c)


def abacus():
    c, yy, xx = canvas(18, 34)
    c.rect(1, 7, 16, 29, C(B, 3)); c.rect(1, 7, 15, 7, C(B, 5)); c.rect(1, 7, 1, 28, C(B, 4)); c.rect(16, 8, 16, 29, C(B, 1)); c.rect(1, 29, 16, 29, C(B, 1)); c.rect(3, 9, 14, 27, C(M, 0))
    for row, (left, ramp) in enumerate(((3, Y), (1, 'madder'), (2, Y), (0, M), (3, Y))):
        y = 11 + row * 3 + row // 2
        c.rect(3, y, 14, y, C(B, 2))
        for i in range(4):
            x = 3 + i * 2 if i < left else 15 - (4 - i) * 2
            c.rect(x, y - 1, x + 1, y + 1, C(ramp, 2)); c.dot(x, y - 1, C(ramp, 4)); c.dot(x, y, C(ramp, 3)); c.dot(x + 1, y + 1, C(ramp, 1))
    return hung(c)


def keys():
    """One for each drawer, and a hook with nothing on it."""
    c, yy, xx = canvas(18, 34)
    c.rect(1, 6, 16, 30, C(M, 2)); c.rect(1, 6, 16, 6, C(Y, 3)); c.rect(1, 30, 16, 30, C(Y, 1)); c.rect(1, 7, 1, 29, C(Y, 2)); c.rect(16, 7, 16, 29, C(Y, 1))
    key = ['.YY.', 'Y..g', '.Yg.', '.Y..', '.Yg.', '.Y..', '.Yyg']
    for i, (x, y) in enumerate(((3, 9), (8, 9), (12, 9), (3, 20), (8, 20), (12, 20))):
        c.dot(x + 1, y - 1, C(B, 5))
        if i != 4:
            c.map(x, y, key[:5 + (i * 2) % 3] if i % 2 else key, GILT)
    return hung(c)


def ledgers():
    """What everybody owed, and, at the end of the shelf, what he did."""
    c, yy, xx = canvas(18, 34)
    for i, (x, w, h, ramp) in enumerate(((1, 4, 17, M), (5, 4, 19, 'madder'), (9, 4, 16, M), (13, 1, 11, 'linen'))):
        c.rect(x, 27 - h, x + w - 1, 26, C(ramp, 2)); c.rect(x, 27 - h, x, 26, C(ramp, 4)); c.rect(x + w - 1, 27 - h, x + w - 1, 26, C(ramp, 1 if w > 1 else 4))
        if w > 1:
            for y in (30 - h, 22):
                c.rect(x, y, x + w - 1, y, C(Y, 3)); c.rect(x, y + 1, x + w - 1, y + 1, C(Y, 1))
    c.rect(0, 27, 16, 27, C(B, 5)); c.rect(0, 28, 16, 29, C(B, 3)); c.rect(0, 30, 16, 30, C(B, 1)); c.rect(2, 31, 3, 32, C(B, 2)); c.rect(13, 31, 14, 32, C(B, 2))
    return hung(c)


def stacks(tall):
    """Counted, and counted again."""
    c, yy, xx = canvas(32, 34)
    for x, foot, n in tall:
        for i in range(n):
            y = foot - i * 2 + (0 if i else 0)
            dx = (i * 7 + x) % 5 // 4
            c.rect(x + dx, y - 1, x + dx + 8, y, C(Y, 2)); c.rect(x + dx, y - 1, x + dx + 5, y - 1, C(Y, 3)); c.rect(x + dx + 6, y, x + dx + 8, y, C(Y, 1)); c.rect(x + dx, y, x + dx + 1, y, C(Y, 1)); c.dot(x + dx + 1, y - 1, C(Y, 4))
        y = foot - n * 2
        c.fill(ellipse(34, 32, x + 4.5, y, 4.6, 1.7), Y, 3); c.fill(ellipse(34, 32, x + 4, y - .3, 3, .9), Y, 4)
        c.rect(x + 9, foot - n * 2 + 2, x + 9, foot, C(Y, 0))
    return stand(c)


def sacks():
    c, yy, xx = canvas(30, 28)
    for x, y, rx, ry in ((9, 19, 7.4, 7), (20, 20, 7, 6.2)):
        m = ellipse(28, 30, x, y, rx, ry) & (yy < 26)
        c.fill(grow(m), 'drift', 0)
        c.fill(m, 'drift', np.where((xx - x) * .7 + (yy - y) < -2.4, 4, np.where((xx - x) * .7 + (yy - y) < 3.4, 3, 2)))
        c.map(x - 3, int(y - ry - 5), ['ab.ab.', '.abbc.', '..rR..', '.abbc.'], {'a': C('drift', 4), 'b': C('drift', 3), 'c': C('drift', 2), 'r': C('madder', 3), 'R': C('madder', 2)})
    g = rng(1140)
    for x, y in ((12, 23), (15, 24), (24, 24), (4, 24)):
        coin_(c, x, y, g)
    return stand(c)


def coin_things():
    out = {**common(M, Y), 'great_door': great_door(), 'balance': balance(), 'ingots': ingots(), 'tithe': tithe(), 'abacus': abacus(), 'keys': keys(), 'ledgers': ledgers(),
           'stacks_1': stacks(((2, 30, 11), (12, 31, 8), (21, 30, 5))), 'stacks_2': stacks(((1, 31, 4), (10, 30, 12), (20, 31, 9))), 'sacks': sacks(), 'strongbox': dyed(MORE.strongbox(), oldgold=Y),
           'coins_1': gold_dust(11, [(3, 6), (8, 10), (12, 5)]), 'coins_2': gold_dust(13, [(6, 8)]),
           **held(CAUGHT.king, CAUGHT.hoard, CAUGHT.geode, CAUGHT.crown, marble='serpent', regal='serpent', lode='serpent', pit='serpent', oldgold=Y)}
    for k in ('coins_1', 'coins_2'):
        dyed(out[k], oldgold=Y)
    out['lamp'] = ([coin_lamp(k) for k in range(6)], dict(LAMP, flame=[9, 13]))
    return out


def coin_deep():
    """The green mountain, as it grew: ring round ring, some of them wider than a hall, and gold where they never quite met."""
    s, g = Section('serpent'), rng(1020)
    spots = [(((i + .5 * (j % 2)) + g.uniform(-.34, .34)) * WIDE / 5, (j + g.uniform(-.3, .3)) * TALL / 4, g.uniform(-22, 26)) for j in range(4) for i in range(5)]
    wander = (cloud(7, 9, 1021) - .5) * 13
    widths = g.choice((3, 4, 5, 7, 9, 12), 40, p=(.2, .22, .2, .18, .12, .08))
    k, n, apart = grown(s.yy * 1., s.xx * 1., [(x, y, m) for x, y, m in spots], widths, wander + 24, WIDE, TALL)
    of = np.array([1, 2, 1, 2, 3, 2, 1, 2, 2, 3, 1, 2, 1, 1, 2, 3, 2, 1, 2, 1, 2, 2, 3, 2, 1, 2, 1, 2, 3, 2, 1, 1, 2, 1, 2, 3, 2, 1, 2, 1, 2])
    tone = of[np.minimum(n, 40)]
    # each a boss that stands out a little: its upper left side lit, its lower right in its own shade
    cx, cy = np.array([p[0] for p in spots])[k], np.array([p[1] for p in spots])[k]
    dx, dy = near(s.xx - cx, WIDE), near(s.yy - cy, TALL)
    lit_ = (-dx * .6 - dy * .8) / np.maximum(np.hypot(dx, dy), 1)
    s.lay(s.yy >= 0, np.clip(tone + (lit_ > .55).astype(int) - (lit_ < -.35), 0, 4))
    edge = (n != by(n, 1, 0)) | (n != by(n, 0, 1))
    s.by(edge & (lit_ > .1) & (cloud(19, 25, 1022) > .55), 1)
    s.tidy(1)
    gap = apart < 1.2 + 5.5 * np.maximum(0, cloud(9, 11, 1023) - .5)
    s.lay(swell(gap, 2), 0)
    gold = gap & (cloud(6, 8, 1024) > .46)
    s.fill(gold, Y, 1); s.fill(gold & ~by(gold, 0, -1), Y, 0); s.fill(gold & ~by(gold, 0, 1), Y, 3); s.fill(gold & by(gold, 0, 1) & by(gold, 0, -1) & by(gold, 1, 0), Y, 2)
    s.under = np.where(gold, .5, 1)
    return s


# ---- the king before that: he loved one person, he was afraid to die, and he took the wax

V, L, K = 'mourning', 'silver', 'ivory'


def taper(c, x, y, tall, lights, wide=3, seed=0):
    """A candle standing on row `y`: what it has run down itself, and where its flame is."""
    c.rect(x, y - tall + 1, x + wide - 1, y, C(K, 3)); c.rect(x, y - tall + 1, x, y, C(K, 4)); c.rect(x + wide - 1, y - tall + 2, x + wide - 1, y, C(K, 1))
    if wide > 3:
        c.rect(x + wide - 2, y - tall + 2, x + wide - 2, y, C(K, 2))
    k = (x * 7 + seed) % 3
    c.rect(x - 1, y - tall + 2 + k, x - 1, min(y, y - tall + 4 + k * 2), C(K, 3)); c.dot(x + wide, y, C(K, 1)); c.dot(x - 1, y, C(K, 3))
    lights.append([x + wide // 2, y - tall])


def runs(c, x0, x1, y, seed, longest=7, least=1):
    """Wax that has gone over an edge, for a few hundred years."""
    g = rng(seed)
    x = x0
    while x <= x1:
        w, n = int(g.choice((1, 2, 2, 3))), int(g.integers(least, longest + 1))
        for i in range(min(w, x1 - x + 1)):
            m = n - (1 if w > 1 and i in (0, w - 1) else 0)
            c.rect(x + i, y, x + i, y + m, C(K, 4 if i == 0 else (3 if i < w - 1 or w == 1 else 2)))
            c.dot(x + i, y + m, C(K, 2))
        x += w
    c.rect(x0, y, x1, y, C(K, 4))


def wax_rock():
    """A house for the dead, dug while he was alive: pointed stones above, and below a place for everybody he would like to have with him."""
    b, g = Band(HIGH), rng(1201)
    b.fill(b.yy >= 0, V, 2)
    worn_ = b.whole(ring(HIGH, 7, 13, 1202))
    for x in range(8, W + 8, 16):  # a row of blind windows
        for ((px, _),) in b.each((x - 8, 0)):
            px = int(px)
            dx = b.xx - px
            half = np.where(b.yy < 15, 6.4 * np.sqrt(np.clip((b.yy - 6.4) / 8.6, 0, 1)), 6.4)
            arch = (np.abs(dx) < half) & (b.yy < 23) & (b.yy > 6)
            b.fill((np.abs(dx) < half + 1.5) & (b.yy > 5) & (b.yy < 23) & ~arch, V, np.where(dx < 0, 4, 3))
            b.fill(arch, V, 1); b.fill(arch & ~move(arch, 2, 2), V, 0)
            b.rect(px, 13, px, 22, C(V, 3)); b.rect(px + 1, 14, px + 1, 22, C(V, 0))
            b.fill((np.hypot(dx, b.yy - 11.5) < 2.6) & arch, V, 3); b.fill(np.hypot(dx, b.yy - 11.5) < 1.3, V, 0)
            b.rect(px + 8, 6, px + 8, 22, C(V, 1))
    for i, px in bays(b, 24):  # below, the beds: a wide low arch each
        px = int(px)
        dx = b.xx - px
        half = np.where(b.yy < 38, 11 * np.sqrt(np.clip((b.yy - 31.4) / 6.6, 0, 1)), 11)
        arch = (np.abs(dx) < half) & (b.yy > 31) & (b.yy < 48)
        b.fill((np.abs(dx) < half + 1.6) & (b.yy > 30) & (b.yy < 48) & ~arch, V, np.where(dx + (b.yy - 38) < 0, 4, 3))
        b.fill(arch, V, 0)
        if i % 4 == 0:  # somebody, wound in linen
            m = poly(b.h, b.w, [(px - 10, 47), (px - 10, 43), (px - 6, 41), (px - 2, 42), (px + 6, 42), (px + 10, 44), (px + 10, 47)])
            b.fill(m, 'linen', 2); b.fill(m & ~move(m, 0, 1), 'linen', 4); b.fill(m & ((b.xx - px + b.yy) % 4 == 0), 'linen', 1)
        elif i % 4 == 1:  # a stone shut on them, and a lily
            m = (np.abs(dx) < 10) & (b.yy > 36) & (b.yy < 48) & arch
            b.fill(m, V, 2); b.fill(m & ~move(m, 1, 1), V, 4); b.fill(m & ~move(m, -1, -1), V, 1)
            b.map(px - 3, 38, ['..a..', '.aba.', 'a.b.a', '..b..', '.cb..', '..bc.', '..b..'], {'a': C(V, 5), 'b': C(V, 4), 'c': C(V, 3)})
        elif i % 4 == 2:  # what was brought, once
            b.map(px - 9, 39, ['..a.b....', '.aab.ab..', 'ab..c.bb.', '..c.c.c..', '...ccc...', '..yYYgg..', '..xyyg...', '..xyyg...', '...yg....'], {'a': C('petal', 1), 'b': C('petal', 0), 'c': C('soil', 2), 'Y': C(L, 3), 'y': C(L, 2), 'g': C(L, 1), 'x': C(L, 2)})
            b.rect(px + 3, 44, px + 9, 47, C('soil', 2)); b.rect(px + 3, 44, px + 9, 44, C('soil', 4)); b.rect(px + 6, 45, px + 6, 46, C(L, 3))
        b.rect(px - 12, 48, px + 11, 48, C(V, 5)); b.rect(px - 12, 49, px + 11, 49, C(V, 3)); b.rect(px - 12, 50, px + 11, 50, C(V, 1))
    for x in range(8, W, 32):  # three thin shafts together
        for ((px, _),) in b.each((x, 0)):
            px = int(px)
            for j, t in enumerate((1, 4, 3, 1, 5, 3, 1, 4, 2, 0)):
                b.rect(px - 5 + j, 32, px - 5 + j, 50, C(V, t))
            b.rect(px - 6, 30, px + 5, 31, C(V, 4)); b.rect(px - 5, 32, px + 4, 32, C(V, 2)); b.rect(px - 6, 49, px + 5, 50, C(V, 4)); b.rect(px - 4, 51, px + 5, 51, C(V, 1))
    for y0 in (0, UP):
        ledge(b, y0, (5, 4, 3, 1, 1, 0), V)
        b.fill((b.yy == y0 + 2) & (worn_ > .44), L, np.where(worn_ > .62, 2, 1))
    ledge(b, 51, (4, 3, 2, 2, 1), V)
    for x0, x1, y, seed in ((15, 29, 24, 1203), (60, 70, 24, 1204), (92, 112, 24, 1205), (80, 97, 48, 1206), (18, 30, 48, 1207), (40, 47, 0, 1208), (100, 109, 0, 1209)):  # somebody has stood candles along here
        for ((px, _),) in b.each((x0, 0)):
            if 0 <= px and px + x1 - x0 < b.w:
                runs(b, int(px), int(px) + x1 - x0, y, seed, 6)
    out = {**walls(b, C('grave', 0)), **rim(coping(V, 4, 1210, trim=(L, 1))), **ends_of(V, (None, 4, 3, 1, 5, 4, 2, 1, 4, 2, 0), ((0, 5), (1, 4), (24, 5), (25, 4), (51, 4), (52, 3)))}

    f = Band(24)
    f.fill((f.yy >= 8) & (f.yy < 9), V, 0)
    for x0, x1, high, low, k in ((16, 27, 1.2, 2.2, 1211), (92, 108, 1.4, 2.6, 1212)):  # and it has run down here
        drift(f, x0, x1, high, low, K, (4, 3, 1), k)
    out['foot'] = strip(f)

    # its floor: one long stone each, and what was cut in them nearly walked away
    b = Band(W)
    b.fill(b.yy >= 0, V, 1)
    levels = (0, 43, 85, 128)
    for row, (y0, y1) in enumerate(zip(levels, levels[1:])):
        for col in range(4):
            x0 = col * 32 + (row % 2) * 16
            stone(b, [(x0 + .8, y0 + .8), (x0 + 31.2, y0 + .8), (x0 + 31.2, y1 - .8), (x0 + .8, y1 - .8)], V, 2 + ((row + col) % 3 == 1), 1220 + row * 4 + col, calm=True, chip=.1)
            for ((px, py),) in b.each((x0, y0)):
                px, py = int(px), int(py)
                t = 2 + ((row + col) % 3 == 1)
                high = y1 - y0
                for a, z, h in ((4, 27, 4), (4, 27, high - 5)):
                    b.rect(px + a, py + h, px + z, py + h, C(V, t - 1))
                for x in (4, 27):
                    b.rect(px + x, py + 4, px + x, py + high - 5, C(V, t - 1))
                n = (row * 5 + col * 3) % 5
                if n == 0:
                    b.map(px + 11, py + 11, ['....a....', '...aba...', '..a.b.a..', '..abbba..', '....b....', '....b.a..', '.a..bb...', '..bbb....', '....b....', '....b....', '....b....', '....b....'], {'a': C(V, t + 1), 'b': C(V, t - 1)})
                elif n == 2:
                    for r in (7, 5):
                        for k in np.linspace(0, 6.28, 60):
                            b.dot(px + 16 + np.cos(k) * r, py + 20 + np.sin(k) * r * .8, C(V, t - 1))
    for q in ([(10, 20), (18, 28), (16, 38), (26, 42)], [(90, 60), (98, 66), (104, 78)], [(60, 100), (66, 108), (78, 110)]):
        cleft(b, q, V, 3)
    out.update(floors(b))
    out.update(ways(V, (3, 2, 2), 1230))
    return out


def small_flame(frame):
    c = Cel(7, 11)
    rows = (['..a..', '..a..', '.bb..', '.bcb.', 'bcdcb', '.cdc.', '..d..'], ['.....', '..a..', '..bb.', '.bcb.', '.bdcb', '.cdc.', '..d..'], ['...a.', '..a..', '..bb.', '.bcb.', 'bcdcb', '.cdc.', '..d..'], ['.....', '..a..', '.bb..', '.bcb.', 'bcdb.', '.cdc.', '..d..'])[frame]
    c.map(1, 2, rows, {'a': C('flame', 1), 'b': C('flame', 2), 'c': C('flame', 3), 'd': C('flame', 4)})
    return framed(c)


def wax_lamp(frame):
    """Silver, and three on it where there had been one."""
    c, yy, xx = canvas(18, 34)
    c.map(1, 17, ['W..............W', 'WY............Yg', '.Yy....WY....yg.', '..YyyyyYYyyyyg..', '....gggYygggg...', '.......Yg.......', '......yYyg......', '.......Yg.......', '.......yg.......'], {'W': C(L, 4), 'Y': C(L, 3), 'y': C(L, 2), 'g': C(L, 1)})
    had = []
    for x, y, tall in ((1, 16, 5), (7, 18, 9), (14, 16, 4)):
        taper(c, x, y, tall, had, 3)
    c.outline()
    for i, (x, y) in enumerate(had):
        fire(c, x, y, (frame + i * 2) % 6, 5, 1.7)
    return framed(c)


def shelf(seed, n):
    """Put there by hand, one by one, and lit again each time."""
    c, g, had = Cel(18, 34), rng(seed), []
    y = 25
    c.rect(1, y, 16, y, C(V, 5)); c.rect(1, y + 1, 16, y + 2, C(V, 3)); c.rect(1, y + 3, 16, y + 3, C(V, 1)); c.rect(3, y + 4, 4, y + 6, C(V, 2)); c.rect(13, y + 4, 14, y + 6, C(V, 2))
    x = 2
    for i in range(n):
        wide = int(g.choice((3, 3, 4)))
        if x + wide > 16:
            break
        taper(c, x, y - 1, int(g.integers(3, 12)), had, wide, seed)
        x += wide + int(g.integers(0, 2))
    c.outline(C(V, 0))
    runs(c, 2, 15, y, seed + 1, 8)
    return framed(c), {'foot': [9, 33], 'cells': [0, 0], 'lies': 'face', 'flames': had}


def cluster(spots):
    """They have run into one another."""
    c, yy, xx = canvas(34, 32)
    had = []
    m = ellipse(32, 34, 16, 28, 13.4, 3.4) | ellipse(32, 34, 13, 26, 8, 4) | ellipse(32, 34, 21, 27, 7, 3)
    c.fill(m, K, 2); c.fill(m & ~move(m, 0, 2), K, 3); c.fill(m & ~move(m, 0, 1), K, 4); c.fill(m & ~move(m, 0, -1), K, 1)
    for x, y, tall, wide in spots:
        taper(c, x, y, tall, had, wide)
    out, facts = stand(c)
    ys, xs = np.nonzero(c.a)
    return out, dict(facts, flames=[[x + 2 - int(xs.min()), y + 2 - int(ys.min())] for x, y in had])


def tall_candle():
    """Silver, as tall as she was."""
    c, yy, xx = canvas(24, 52)
    had = []
    for i, t in enumerate((3, 4, 2, 1)):
        c.rect(10 + i, 16, 10 + i, 46, C(L, t - 1 if t > 1 else 0))
    for y, half in ((16, 6), (28, 3), (38, 3), (45, 4), (47, 6), (49, 8)):
        c.rect(12 - half, y, 11 + half, y + 1, C(L, 2)); c.rect(12 - half, y, 11 + half - 2, y, C(L, 4)); c.rect(11, y + 1, 11 + half, y + 1, C(L, 1))
    taper(c, 10, 15, 10, had, 4)
    runs(c, 7, 16, 17, 1250, 7)
    out, facts = stand(c)
    ys, xs = np.nonzero(c.a)
    return out, dict(facts, flames=[[x + 2 - int(xs.min()), y + 2 - int(ys.min())] for x, y in had])


def rose():
    """She had asked for a window. It is a good one; what is behind it is candles."""
    c, yy, xx = sheet_of(118, 128)
    cx, cy = 58.5, 56.5
    d, a = np.hypot(xx - cx, yy - cy), np.degrees(np.arctan2(yy - cy, xx - cx)) % 360
    lit_ = (-(xx - cx) * .6 - (yy - cy) * .8) / np.maximum(d, 1)
    round_part(c, d, lit_, 0, 55.4, V, (4, 3, 2)); round_part(c, d, lit_, 53.8, 55.4, V, (5, 4, 2)); round_part(c, d, lit_, 47.4, 49, V, (1, 2, 4))
    c.fill((d > 49) & (d < 55) & (a % 15 < 1.3), V, 1)
    for q in range(12):  # a bead where the stones meet
        w = np.radians(q * 30 + 15)
        x, y = int(round(cx + 51.5 * np.cos(w))), int(round(cy + 51.5 * np.sin(w)))
        c.rect(x, y, x + 1, y + 1, C(L, 3)); c.dot(x, y, C(L, 4))
    pane = np.zeros(c.a.shape, bool)
    near_ = np.hypot(xx - cx, (yy - 88) * .8)  # most of them are burning at the bottom
    bright = np.where(near_ < 22, 2, np.where(near_ < 46, 1, 0))

    def glass(m, ramp, low):
        c.fill(m, ramp, np.minimum(low + bright, SIZE[RAMP[ramp]] - 1))
        return m

    pane |= glass(d < 47.4, 'midnight', 2)
    lead = np.zeros(c.a.shape, bool)
    for q in range(12):
        w = np.radians(q * 30)
        ux, uy = np.cos(w), np.sin(w)
        along, off = (xx - cx) * ux + (yy - cy) * uy, -(xx - cx) * uy + (yy - cy) * ux
        petal = (along > 13) & (along < 33) & (np.abs(off) < 6.2 * np.sin(np.clip((along - 9) / 25., 0, 1) * np.pi) ** .7)
        lead |= grow(petal) & ~petal
        glass(petal, ('wine', 'votive')[q % 2], 1)
        glass(petal & (along > 17) & (along < 28) & (np.abs(off) < 2.2), ('tile', 'petal')[q % 2], 2)
        r = np.hypot(xx - cx - 39.4 * ux, yy - cy - 39.4 * uy)
        lead |= (r < 7.6) & (r >= 6.4)
        glass(r < 6.4, ('amber', 'blue')[q % 2], 2 if q % 2 else 2)
        glass(r < 2.8, ('flame', 'snow')[q % 2], 2)
    lead |= (d < 13.6) & (d > 12.2) | (d > 46.2) & (d < 47.4)
    glass(d < 12.2, 'blue', 1)
    for q in range(6):
        w = np.radians(q * 60 + 30)
        r = np.hypot(xx - cx - 6.6 * np.cos(w), yy - cy - 6.6 * np.sin(w))
        glass(r < 3.3, 'petal', 2)
    glass(d < 3.4, 'flame', 2)
    c.fill(lead, V, np.where(lit_ > 0, 4, 3)); c.fill(move(lead, 1, 1) & ~lead & (d < 46), V, 0)
    pane &= ~lead & ~(move(lead, 1, 1) & (d < 46))
    c.glow = np.where(pane, c.c, c.glow)
    # the sill, and what stands along it now
    for y, half, t in zip(range(114, 127), (44, 44, 44, 44, 41, 41, 41, 41, 41, 41, 46, 46, 46), (5, 4, 3, 1, 3, 3, 3, 2, 2, 1, 4, 3, 1)):
        c.rect(58 - half, y, 58 + half, y, C(V, t))
    for x in range(22, 96, 9):
        c.rect(x, 119, x, 122, C(V, 1))
    c.outline()
    had = []
    for x, tall, wide in ((20, 7, 4), (26, 11, 3), (31, 5, 4), (37, 8, 3), (43, 4, 4), (52, 6, 3), (58, 4, 4), (66, 9, 3), (71, 6, 4), (78, 12, 3), (83, 8, 4), (90, 5, 3)):
        taper(c, x, 113, tall, had, wide, 3)
    runs(c, 18, 48, 114, 1260, 9); runs(c, 56, 62, 114, 1261, 5); runs(c, 64, 97, 114, 1262, 9)
    return framed(c), {'foot': [59, 127], 'flames': had, 'throws': [12, 10, 94, 94]}


def pipes(c, x0, x1, top, low, seed):
    """Wax come down off a ledge in folds, each as long as it had time for."""
    g = rng(seed)
    x = x0
    while x < x1:
        w = min(int(g.choice((3, 4, 5, 6))), x1 - x)
        u = abs((x + w / 2. - x0) / float(x1 - x0) * 2 - 1)
        end = int(low - (low - top) * .5 * u ** 2 - g.integers(0, 14))
        for i in range(w):
            round_ = (1 if i in (0, w - 1) else 0) + (w > 4 and i in (0, w - 1))
            t = 4 if i == 0 else (1 if i == w - 1 and w > 3 else (2 if i >= w * .6 else 3))
            c.rect(x + i, top + round_, x + i, end - round_ * 2, C(K, t))
            c.rect(x + i, end - round_ * 2 - 3, x + i, end - round_ * 2, C(K, max(0, t - 1)))
        if w > 3:  # the drop at its end never fell
            c.rect(x + 1, end - 1, x + w - 2, end + 1, C(K, 3)); c.dot(x + 1, end - 1, C(K, 4))
        if g.random() < .4:
            y = int(g.uniform(top + 6, max(top + 7, end - 6)))
            c.rect(x + 1, y, x + 1, y + 3, C(K, 4))
        x += w
    c.rect(x0 + 1, top, x1 - 2, top, C(K, 4))


def wax_fall():
    """Nobody has ever cleared it away. It has come down from ledge to ledge like water, and it is a good deal taller than he was."""
    c, yy, xx = sheet_of(132, 140)
    cx = 66
    half = np.where(yy < 62, 58 * np.sqrt(np.clip((yy - 2) / 60., 0, 1)), 58)
    arch = (np.abs(xx - cx) < half) & (yy > 2) & (yy < 136)
    c.fill(arch, V, np.where(xx < cx, 4, 3)); c.fill(arch & ~move(arch, 1, 1), V, 5)
    for y in range(66, 136, 14):
        c.fill(arch & (yy == y), V, 2)
    c.fill(arch & (yy < 62) & ((np.degrees(np.arctan2(66 - yy, xx - cx)) % 14) < 1), V, 2)
    inner = move(arch, 0, 7) & move(arch, 7, 4) & move(arch, -7, 4)
    c.fill(grow(inner) & ~inner, V, 1); c.fill(inner, V, 0); c.fill(inner & (np.hypot((xx - cx) / 42., (yy - 70) / 66.) < 1), V, 1)
    for x in (32, 50, 82, 100):  # the ribs of what is behind it
        c.fill(inner & (np.abs(xx - x - (yy - 70) * (x - cx) * .0016) < 1.3), V, 2)
    had, g = [], rng(1270)
    for x0, x1, top, low, seed in ((52, 92, 34, 88, 1), (88, 117, 60, 112, 2), (17, 56, 54, 110, 3), (46, 94, 84, 134, 4), (12, 48, 100, 138, 5), (90, 121, 106, 138, 6)):
        m = (xx >= x0 - 2) & (xx < x1 + 2) & (yy > top - 2) & (yy < low)
        c.fill(m & (c.c // 8 == RAMP[V]) & inner, V, 0)  # its own shade behind it
        pipes(c, x0, x1, top, low, 1280 + seed)
        c.rect(x0 - 1, top - 1, x1, top + 1, C(K, 3)); c.rect(x0, top - 2, x1 - 1, top - 2, C(K, 4)); c.rect(x0 + (x1 - x0) * 2 // 3, top, x1, top + 1, C(K, 2))
        x = x0 + int(g.integers(0, 4))
        while x < x1 - 4:
            wide = int(g.choice((3, 4, 4, 5)))
            if g.random() < .72 and not (seed == 1 and False):
                taper(c, x, top - 2, int(g.integers(4, 15)), had, wide, seed)
            x += wide + int(g.integers(1, 5))
    foot = np.hypot((xx - cx) / 62., (yy - 135) / 5.) < 1
    c.fill(foot & (yy < 139) & (c.c != C(K, 4)), K, 3); c.fill(foot & ~move(foot, 0, 1), K, 4); c.fill(foot & (yy > 136), K, 2)
    c.outline()
    return framed(c), {'foot': [66, 139], 'flames': had}


def hearse():
    """A harrow for candles: one for each year she had."""
    c, yy, xx = sheet_of(84, 64)
    had = []
    solid(c, L, (2, (41, 16), (4, 48), (79, 48))); c.fill(poly(64, 84, [(41, 21), (12, 46), (71, 46)]), V, 1)
    c.line(41, 15, 4, 47, C(L, 4)); c.line(42, 15, 80, 47, C(L, 3)); c.line(41, 20, 11, 46, C(L, 1)); c.line(42, 20, 72, 46, C(L, 1))
    c.rect(3, 47, 80, 49, C(L, 2)); c.rect(3, 47, 80, 47, C(L, 4)); c.rect(3, 49, 80, 49, C(L, 0))
    for x in range(17, 68, 8):  # its bars
        y = 20 + int(abs(x + .5 - 41.5) * .88)
        c.rect(x, y, x, 46, C(L, 3)); c.rect(x + 1, y + 1, x + 1, 46, C(L, 0))
    for i, t in enumerate((3, 4, 2, 1)):
        c.rect(40 + i, 50, 40 + i, 58, C(L, t))
    for y, half, t in ((53, 4, 3), (57, 7, 4), (58, 7, 2), (59, 14, 4), (60, 14, 3), (61, 14, 1)):
        c.rect(42 - half, y, 41 + half, y, C(L, t))
    c.outline()
    for i, x in enumerate((4, 9, 14, 19, 24, 29, 34)):
        y = 47 - int((x - 4) * .86) - 1
        taper(c, x - 1, y, (6, 8, 5, 9, 7, 6, 8)[i], had, 3, i); taper(c, 82 - x - 1, y, (8, 5, 7, 6, 9, 5, 7)[i], had, 3, i)
    taper(c, 40, 15, 10, had, 4)
    runs(c, 4, 36, 48, 1290, 8); runs(c, 48, 79, 48, 1292, 8)
    return framed(c), {'foot': [42, 63], 'flames': had}


TWO = """
.....WYWYW..............................
.....YYyYg..............aaaa............
.....bbbbc.............abbbbbc..........
....abbbbcc...........abbbbbbcc.........
....abbbbcc...........abbbbbbccc........
....abbbbcc...........abccccbccc........
.....bbbcc............abcccccbccc.......
......bbc.............abbcccbbccc.......
...aabbbbccc.........aabbbbbbbcccc......
..aabbbbbbcccc......aabbabbbbbbcccc.....
.aabbbabbbbcccc.....abbbaabbbbcccccc....
.abbbbabbbbcccc.....abbbbabbbcbbcccc....
aabbbbabbbbbccccd..aabbbbabbbcbbbcccd...
abbbbbabbbbbcdcccdaabbbbbabbbcbbbbccd...
abbabbabbbbbcdccccaabbabbabbcbbbbbccdd..
abbabbaabbbbcddcccbbbbabbabbcbbbbbcccd..
abbaabbabbbbccddcWWWbbabbabbcbbbbbcccd..
abbaabbabbbbccddd.Wc.babbabbcbbbbbcccd..
aabaabbabbbbcccddd...babbaabcbbabbcccd..
.ababbbabbbbcccddd...aabbaabcbbabbbccd..
.ababbbaabbbcccddd...aabbbabcbbaabbcccd.
.ababbbaabbbcccddd...aabbbabcbbaabbcccd.
.ababbbbabbbbccddd...aabbbabccbbabbbccd.
.ababbbbabbbbccddd..aaabbbabbcbbabbbccdd
.ababbbbabbbbcccdd..aabbbbabbcbbabbbcccd
aabaabbbabbbbcccdd..aabbbbabbcbbaabbcccd
aabbabbbaabbbcccddd.aabbbbaabccbbabbcccd
abbbabbbbabbbbccddd.aabbabbabbcbbabbbccd
abbbabbbbabbbbcccddaaabbabbabbcbbabbbccdd
abbbabbbbabbbbcccddaabbbabbabbcbbaabbcccd
abbbaabbbaabbbcccddaabbbabbabbccbbabbcccd
aabbbabbbbabbbccccdabbbbabbaabbcbbabbbccdd
aabbbabbbbabbbccccdabbbbaabbabbcbbabbbcccd
.bbbbbbbbbbbbbbcccdbbbbbbbbbbbbbbbbbbbbcccd
"""


def two():
    """The pair of them, and he would not have it any other way: hand in hand. At their feet, where others have a dog, the dragon, asleep."""
    c, yy, xx = sheet_of(140, 78)
    cx = 69
    half = np.where(yy < 30, 64 * np.sqrt(np.clip((yy - 1) / 29., 0, 1)), 64)
    arch = (np.abs(xx - cx) < half) & (yy > 1) & (yy < 77)
    c.fill(arch, V, np.where(xx < cx, 4, 3)); c.fill(arch & ~move(arch, 1, 1), V, 5); c.fill(arch & ((np.degrees(np.arctan2(40 - yy, xx - cx)) % 12) < 1), V, 2)
    inner = move(arch, 0, 6) & move(arch, 7, 3) & move(arch, -7, 3) & (yy < 66)
    c.fill(grow(inner) & ~inner, V, 1); c.fill(inner, V, 0); c.fill(inner & (np.hypot((xx - cx) / 36., (yy - 44) / 34.) < 1), V, 1)
    for k in range(-5, 6):  # a shell over them
        m = inner & (yy < 40) & (np.abs(np.degrees(np.arctan2(xx - cx, 46 - yy)) - k * 15) < 1.1) & (np.hypot(xx - cx, yy - 46) > 22)
        c.fill(m, V, 2)
    key = {'a': C(V, 5), 'b': C(V, 4), 'c': C(V, 3), 'd': C(V, 2), 'W': C(L, 4), 'Y': C(L, 3), 'y': C(L, 2), 'g': C(L, 1)}
    who = Cel(140, 78)
    who.map(48, 32, [r for r in TWO.strip('\n').split('\n')], key)
    c.fill(grow(who.a) & ~who.a & inner, V, 0)
    c.put(who, 0, 0)
    for y, t in zip(range(66, 77), (5, 4, 3, 1, 3, 3, 2, 2, 4, 3, 1)):
        c.rect(5, y, 133, y, C(V, t))
    c.map(91, 54, ['.........a..............', '........aba....aabb.....', '.......abbb..aabbbbcc...', '......abbbbaabbbbbbbcc..', '..ab..abbbbabbbbbbbbbcc.', '.aabbabbbccabbbbbbbbbbcc', 'abbkbbbbcc.cbbbbbbbbbbcc', 'abbbbbyyc..cccbbbbbbccbc', '.ccccccgcaabbbcccbbcbbcc', '........abbbbbbbbccbbcc.', '........ccccccccccccccc.', '.........ddddddddddddd..'], {'a': C(V, 5), 'b': C(V, 4), 'c': C(V, 3), 'd': C(V, 2), 'k': C(V, 2), 'y': C(L, 4), 'g': C(L, 2)})
    c.outline()
    had = []
    for x, tall, wide in ((11, 6, 4), (17, 11, 3), (22, 8, 4), (28, 4, 3), (33, 7, 4), (40, 5, 3), (119, 11, 3), (124, 7, 4)):
        taper(c, x, 65, tall, had, wide, 4)
    runs(c, 9, 45, 66, 1300, 9); runs(c, 117, 129, 66, 1301, 9)
    return framed(c), {'foot': [70, 77], 'flames': had}


def king_of_wax():
    """One of those before him, in stone, with a hand held out. There is nothing in it."""
    c, yy, xx = canvas(34, 56)
    c.map(8, 2, ['....W.W.W.W......', '....YYYYYYg......', '....yYYYYgg......', '....abbbbcc......', '....abbbbcc......', '....abbbbcd......', '.....bbbcc.......', '...aabbbbccc.....', '..aabbabbbccc....', '.aabbbabbbbccc...', '.abbbbabbbbcccd..', 'aabbbbaabbbbccd..', 'abbabbbabbbbcccd.'], {'a': C(V, 5), 'b': C(V, 4), 'c': C(V, 3), 'd': C(V, 2), 'W': C(L, 4), 'Y': C(L, 3), 'y': C(L, 2), 'g': C(L, 1)})
    for y in range(15, 46):  # his robe, in folds
        w = 7.5 + (y - 15) * .1
        for x in range(int(16 - w), int(17 + w)):
            u = (x - 16) / w
            fold = np.sin(u * 7.5 + y * .02)
            c.dot(x, y, C(V, 5 if u < -.84 else 4 if fold > .3 and u < .5 else 2 if u > .72 or fold < -.72 else 3))
    solid(c, V, (4, (12, 16), (4, 24), (5, 28), (14, 24)), (2, (5, 28), (14, 24), (14, 26), (6, 30)))  # the arm, and the hand
    c.map(1, 23, ['..ab..', 'abbbb.', '.abbcc', '..ccd.'], {'a': C(V, 5), 'b': C(V, 4), 'c': C(V, 3), 'd': C(V, 2)})
    for y, half, t in ((46, 11, 5), (47, 11, 4), (48, 11, 3), (49, 11, 3), (50, 11, 1), (51, 13, 4), (52, 13, 3), (53, 13, 1)):
        c.rect(16 - half, y, 16 + half, y, C(V, t)); c.rect(16 + half // 2, y, 16 + half, y, C(V, max(0, t - 1)))
    had = []
    taper(c, 24, 45, 7, had, 3)
    runs(c, 23, 27, 46, 1311, 4)
    out, facts = stand(c)
    ys, xs = np.nonzero(c.a)
    return out, dict(facts, flames=[[x + 2 - int(xs.min()), y + 2 - int(ys.min())] for x, y in had])


def spilt(seed, w, h):
    c, yy, xx = canvas(18, 18)
    n = noise(18, 18, 5, seed)
    m = np.hypot((xx - 8.5) / w, (yy - 9) / h) + (n - .5) * .8 < .8
    c.fill(m, K, 2); c.fill(m & ~move(m, 0, 1), K, 3); c.fill(m & ~move(m, 0, -1), K, 1)
    return laid(c)


def wax_things():
    out = {**common(V, L, 'drift'), 'rose': rose(), 'wax_fall': wax_fall(), 'hearse': hearse(), 'two': two(), 'king': king_of_wax(), 'tall_candle': tall_candle(),
           'candles_1': cluster(((4, 27, 9, 5), (10, 26, 15, 5), (16, 28, 11, 4), (21, 27, 6, 5), (27, 28, 8, 4))), 'candles_2': cluster(((5, 28, 6, 4), (10, 27, 10, 5), (17, 26, 17, 4), (22, 28, 8, 5))),
           'candles_3': cluster(((6, 27, 12, 4), (12, 28, 5, 5), (18, 27, 8, 4), (23, 28, 13, 4))),
           'spilt_1': spilt(1320, 6, 4), 'spilt_2': spilt(1321, 7, 3), 'flame': ([small_flame(k) for k in range(4)], {'foot': [3, 9], 'cells': [0, 0], 'lies': 'face'}),
           **held(None, CAUGHT.urn, CAUGHT.bones, CAUGHT.crown, mould='grave', stone='grave', marble='grave', oldgold=L)}
    out['lamp'] = ([wax_lamp(k) for k in range(6)], dict(LAMP, flame=[9, 8]))
    out.update({'shelf_%d' % (k + 1): shelf(1330 + k * 7, n) for k, n in enumerate((6, 5, 6, 4))})
    return out


def wax_deep():
    """All the places he had cut, row under row, for everybody who was to go with him. Most of them went home. In a few there is a light."""
    s, g = Section('grave'), rng(1400)
    soft_ = cloud(13, 17, 1401)
    s.lay(s.yy >= 0, np.where(soft_ > .62, 2, 1)); s.lay(cloud(31, 41, 1402) > .74, 2)
    k, down = beds(s, [bent(h, 1410 + i, (1, 3), (3, 1.6)) for i, h in enumerate(range(8, TALL, 32))])
    s.lay(down < 1.2, 0); s.lay((down >= 1.2) & (down < 2.4), 3)
    for row in range(TALL // 32):
        x = float(g.uniform(0, 20))
        n = 0
        while x < WIDE - 22:
            w = float(g.choice((25, 29, 34)))
            y = 8 + row * 32 + 2.0 * np.sin((x + row * 90) / 60.)
            kind = int(g.integers(0, 10))
            top, low = y + 7, y + 25
            if (row * 7 + n * 3) % 11 == 5:  # never begun
                x += w + 12; n += 1
                continue
            hole = s.shape((x, low), (x, top + 5), (x + 4, top + 1), (x + w / 2, top - 1), (x + w - 4, top + 1), (x + w, top + 5), (x + w, low))
            s.lay(swell(hole, 2) & ~hole, 2); s.lay(swell(hole) & ~hole, 3); s.lay(hole, 0)
            s.lay(s.shape((x - 2, low + 1), (x + w + 2, low + 1), (x + w + 2, low + 3), (x - 2, low + 3)), 3); s.lay(s.shape((x - 2, low + 1), (x + w + 2, low + 1)), 4)
            if kind < 3:  # shut
                slab = s.shape((x + 2, low - 1), (x + 2, top + 6), (x + w - 2, top + 6), (x + w - 2, low - 1))
                s.lay(slab & hole, 2); s.lay(slab & ~by(slab, 1, 1), 3); s.lay(slab & ~by(slab, -1, -1), 1)
                s.lay(s.shape((x + w / 2 - 3, top + 11), (x + w / 2 + 3, top + 11)), 1)
            elif kind < 6:  # somebody did come
                m = s.shape((x + 3, low - 1), (x + 3, low - 4), (x + 8, low - 6), (x + w - 9, low - 5), (x + w - 3, low - 3), (x + w - 3, low - 1))
                s.lay(m, 3); s.lay(m & ~by(m, 0, 1), 4)
            elif kind == 6 or kind == 7 and row % 2:  # and somebody comes still
                cx = int(x + w / 2)
                glow_ = np.hypot(near(s.xx - cx, WIDE), near(s.yy - low + 8, TALL))
                s.fill(hole & (glow_ < 12), 'mourning', 1); s.fill(hole & (glow_ < 8.5), 'mourning', 2); s.fill(hole & (glow_ < 5), 'umber', 2)
                s.under[glow_ < 12] = .45
                for dx, tall in ((-6, 3), (-1, 7), (4, 4)):
                    stub_ = s.shape((cx + dx, low - 1), (cx + dx, low - tall), (cx + dx + 1, low - tall), (cx + dx + 1, low - 1))
                    s.fill(stub_, K, 2); s.fill(s.shape((cx + dx, low - 1), (cx + dx, low - tall)), K, 3); s.under[stub_] = .3
                    for dy, wide, t in ((1, 1, 3), (2, 1, 4), (3, 1, 3), (4, 0, 2)):
                        f = s.shape((cx + dx, low - tall - dy), (cx + dx + wide, low - tall - dy))
                        s.fill(f, 'flame', t); s.under[f] = .3
            x += w + float(g.choice((9, 12, 16))); n += 1
    s.tidy(1)
    return s


# ---- the king before that: he loved nobody in particular, he was afraid of swords, and he took everybody's

P, I, U, St = 'porphyry', 'blackiron', 'undertow', 'iron'


def sword(c, dx, dy, way, long, wide=3.2, tones=(4, 3, 2), steel=St, hilt=Y, grip='soil', line=INK, guard=None):
    """A blade, (`dx`, `dy`) how far each pixel lies from where it is held, pointing along `way`. `tones`: its lit side, its back, its dark side."""
    ux, uy = np.cos(way), np.sin(way)
    along, off = dx * ux + dy * uy, -dx * uy + dy * ux
    up = 1 if ux >= 0 else -1  # which side of it the light is on
    half = wide / 2. * np.clip((long - along) / (wide * 1.7), 0, 1)
    m = (along > 0) & (along < long) & (np.abs(off) < np.maximum(half, .5))
    g = wide * 1.5 if guard is None else guard
    held_ = (along <= 0) & (along > -g * 1.5) & (np.abs(off) < max(.8, wide * .26))
    bar = (np.abs(along) < max(.9, wide * .28)) & (np.abs(off) < g)
    knob = np.hypot(along + g * 1.5 + .6, off) < max(1.2, wide * .42)
    if line is not None:
        c.c = np.where(grow(m | held_ | bar | knob), line, c.c)
    c.fill(m, steel, np.where(off * up < -.35, tones[0], np.where(off * up < .55, tones[1], tones[2])))
    c.fill(held_, grip, max(1, tones[1] - 1))
    top = SIZE[RAMP[hilt]] - 1
    c.fill(bar | knob, hilt, np.where(off * up < 0, min(top, tones[0] - 1), min(top, max(0, tones[1] - 2))))
    return m


def blade_rock():
    """Red stone from a long way off, clamped in iron. Above, where each sword had hung, the stone is paler; below, the water has been up, and gone down, and will be up again."""
    b, g = Band(HIGH), rng(1501)
    b.fill(b.yy >= 0, P, 1)
    for y0, y1, cuts, seed in ((6, 23, (0, 35, 66, 99), 1502), (29, 39, (14, 44, 78, 108), 1503), (39, 50, (0, 30, 64, 94), 1504)):
        for i, x in enumerate(cuts):
            x1 = cuts[(i + 1) % len(cuts)] + (W if i == len(cuts) - 1 else 0)
            stone(b, [(x + .6, y0 + .6), (x1 - .4, y0 + .6), (x1 - .4, y1 - .6), (x + .6, y1 - .6)], P, 2 + ((i * 3 + y0) % 4 == 1), seed * 10 + i, turn=.4, chip=.3)
    ghost = ['.........d.........', '.........d.........', '........ddd........', '........ddd........', '........ddd........', '........ddd........', '........ddd........', '........ddd........', '........ddd........', '....ddddddddddd....', '.........d.........', '.........d.........', '........ddd........']
    for i, px in bays(b, 24):  # two to a bay, leaning on one another, and the pegs they hung from
        px = int(px)
        for side in ((-1, 1) if i % 4 != 2 else (-1,)):
            way = np.radians(90 - side * 34)
            dx, dy = b.xx - px - side * 6.5, b.yy - 9.5
            along, off = dx * np.cos(way) * 1. + dy * np.sin(way), -dx * np.sin(way) + dy * np.cos(way)
            m = ((along > -5) & (along < 14) & (np.abs(off) < 1.3) | (np.abs(along) < 1) & (np.abs(off) < 3.6)) & (b.yy > 5) & (b.yy < 23)
            b.fill(m, P, 4); b.fill(m & ~move(m, 1, 1), P, 3)
            for ((qx, qy),) in b.each((i * 32 + 24 + side * 6.5 - 40 + 40, 9)):
                pass
            b.rect(px + int(side * 6.5) - 1, 9, px + int(side * 6.5), 10, C(I, 3)); b.rect(px + int(side * 6.5) - 1, 11, px + int(side * 6.5), 11, C(I, 0))
            n = 3 + (i * 5 + side) % 6
            b.rect(px + int(side * 6.5), 12, px + int(side * 6.5), 12 + n, C('rust', 2))
    for i, px in bays(b, 24, 64):  # a grating, and what stands behind it is water
        px = int(px)
        here = (np.abs(b.xx - px) < 9.6) & (b.yy >= 31) & (b.yy < 46)
        b.fill(grow(here), P, 0); b.fill((np.abs(b.xx - px) < 11.6) & (b.yy >= 29) & (b.yy < 48) & ~grow(here), P, np.where((b.xx - px) + (b.yy - 38) < 0, 4, 3))
        b.fill(here, 'water', np.where(b.yy < 35, 0, 1)); b.fill(here & (b.yy >= 41), 'water', 2)
        b.fill(here & ((b.yy == 38) & (np.abs(b.xx - px + 2) < 4) | (b.yy == 43) & (np.abs(b.xx - px - 3) < 4)), 'water', 3)
        for x in range(-8, 10, 4):
            b.rect(px + x, 31, px + x, 45, C(I, 3)); b.rect(px + x + 1, 31, px + x + 1, 45, C(I, 1))
        b.rect(px - 9, 35, px + 9, 35, C(I, 3)); b.rect(px - 9, 36, px + 9, 36, C(I, 0)); b.rect(px - 9, 42, px + 9, 42, C(I, 3))
        n = 5
        b.rect(px - 2, 46, px - 1, 46 + n, C('water', 3)); b.rect(px + 5, 46, px + 5, 49, C('water', 3))  # it gets by
    for x in range(8, W, 32):  # iron, a hand thick, and every nail of it
        for ((px, _),) in b.each((x, 0)):
            px = int(px)
            for y0, y1 in ((6, 22), (30, 50)):
                for j, t in enumerate((0, 4, 3, 2, 2, 2, 1, 0)):
                    b.rect(px - 4 + j, y0, px - 4 + j, y1, C(I, t))
                for y in range(y0 + 2, y1, 6):
                    b.rect(px - 1, y, px, y + 1, C(I, 4)); b.dot(px + 1, y + 2, C(I, 0)); b.dot(px, y + 1, C('rust', 3))
                b.rect(px - 2, y1 - 6, px - 1, y1, C('rust', 2)); b.rect(px + 1, y1 - 3, px + 1, y1, C('rust', 1))
    for y0 in (0, UP):
        ledge(b, y0, (5, 4, 3, 2, 1, 0), P)
        b.rect(0, y0 + 2, b.w - 1, y0 + 3, C(I, 2)); b.rect(0, y0 + 2, b.w - 1, y0 + 2, C(I, 4)); b.rect(0, y0 + 4, b.w - 1, y0 + 4, C(I, 0))
        for x in range(0, W, 8):
            for ((px, _),) in b.each((x + 4, 0)):
                b.dot(int(px), y0 + 3, C('rust', 3))
    ledge(b, 50, (4, 3, 3, 2, 2, 1), P)
    line_ = 46.5 + 1.6 * np.sin(b.xx * 2 * np.pi / 64.) + 1.2 * np.sin(b.xx * 2 * np.pi / 25.6 + 1)  # how high it has stood
    wet = b.yy > line_
    b.c = np.where(wet, shift(b.c, -1), b.c)
    b.fill((b.yy == np.round(line_)) & (b.whole(ring(HIGH, 1, 27, 1505)) > .3), 'reef', 3)
    slime = b.whole(ring(HIGH, 9, 23, 1506))
    b.fill(wet & (slime > .58), 'reef', 2); b.fill(wet & (slime > .58) & ~move(wet & (slime > .58), 0, 1), 'reef', 4)
    out = {**walls(b, C(U, 0)), **rim(coping(P, 4, 1510, trim=(I, 3))), **ends_of(P, (None, 4, 3, 3, 1, 4, 3, 1, 3, 2, 0), ((0, 5), (1, 4), (24, 5), (25, 4), (50, 4)))}
    for end in ('end_left', 'end_right'):
        c = out[end][0]
        rows_ = np.mgrid[0:c.h, 0:c.w][0]
        c.fill(c.a & (rows_ > 47) & (c.c != INK), 'reef', np.where(rows_ > 52, 1, 2))

    f = Band(24)
    f.fill((f.yy >= 8) & (f.yy < 9), P, 0)
    f.fill((f.yy >= 9) & (f.yy < 11 + 2 * f.whole(ring(24, 1, 19, 1507))), 'reef', 1); f.fill((f.yy == 9) & (f.whole(ring(24, 1, 31, 1508)) > .5), 'reef', 3)
    rubble(f, ((30, 12, 5, 4, 3), (36, 13, 7, 5, 4), (102, 12, 6, 4, 4)), P, 1509)
    out['foot'] = strip(f)

    # its floor: red flags, large, sunk one against the other since the water has been at them
    b = Band(W)
    b.fill(b.yy >= 0, P, 0)
    levels = (0, 21, 43, 64, 85, 107, 128)
    for row, (y0, y1) in enumerate(zip(levels, levels[1:])):
        x, k = (row * 13) % 32, 0
        for w in ((34, 40, 26, 28), (28, 30, 38, 32), (44, 26, 30, 28))[row % 3]:
            stone(b, [(x + .7, y0 + .7), (x + w - .7, y0 + .7), (x + w - .7, y1 - .7), (x + .7, y1 - .7)], P, 2 if (row * 5 + k * 3) % 7 else 3, 1520 + row * 5 + k, turn=.35, chip=.3, calm=(row + k) % 2 == 0)
            x += w; k += 1
    for q in ([(12, 24), (20, 30), (19, 38), (28, 44)], [(84, 66), (92, 74), (90, 84)], [(50, 90), (60, 96), (64, 106), (76, 110)], [(104, 8), (112, 14), (110, 20)]):
        cleft(b, q, P, 3)
    for x, y, flat in ((31, 21, 1), (66, 43, 1), (98, 64, 1), (14, 85, 1), (53, 107, 1), (88, 0, 1), (118, 107, 1)):  # the cramps that hold them
        for ((px, py),) in b.each((x, y)):
            b.map(int(px) - 4, int(py) - 1, ['ab....ab', 'bbbbbbbb', 'cb....cb'], {'a': C(I, 4), 'b': C(I, 3), 'c': C('rust', 2)})
    out.update(floors(b))
    out.update(ways(P, (4, 2, 2), 1531))
    return out


def ember_lamp(frame):
    """An iron basket, and coals in it: the only fire he would have near him was one behind bars."""
    c, yy, xx = canvas(18, 34)
    c.map(7, 22, ['ab', 'ab', 'bc', 'bc', '.c'], {'a': C(I, 4), 'b': C(I, 2), 'c': C(I, 1)})
    beat = (0, 1, 2, 1, 0, 1)[frame]
    coals = ellipse(34, 18, 8.5, 14, 5.6, 4.6)
    c.fill(coals, 'ember', 2)
    g = rng(1540)
    for i in range(16):
        x, y = int(g.integers(3, 14)), int(g.integers(10, 18))
        if coals[y, x]:
            t = (i + frame) % 3
            c.dot(x, y, C('flame', 1 + t)); c.dot(x + 1, y, C('ember', 4)); c.dot(x, y + 1, C('ember', 3))
    c.glow = np.where(coals, c.c, c.glow)
    for x in range(2, 16, 3):
        c.line(x, 9, 3 + int((x - 2) * .8), 20, C(I, 3)); c.glow[9:21, x] = -1
    for y, x0, x1 in ((9, 1, 16), (14, 2, 15), (20, 4, 13)):
        c.rect(x0, y, x1, y, C(I, 4)); c.rect(x0, y + 1, x1, y + 1, C(I, 1)); c.glow[y:y + 2] = -1
    c.outline()
    fire(c, 6, 10, frame, 5 + beat, 1.8); fire(c, 11, 10, (frame + 3) % 6, 6, 2)
    return framed(c)


def drowned(seed, w, h, n, longs=(17, 29)):
    """What was thrown in: as it fell."""
    c, yy, xx = sheet_of(w, h)
    g = rng(seed)
    for i in range(n):
        way = g.uniform(0, 6.28)
        long = g.uniform(*longs)
        x, y = w / 2. - np.cos(way) * long * .42 + g.uniform(-7, 7) * (n > 1), h / 2. - np.sin(way) * long * .42 * .8 + g.uniform(-5, 5) * (n > 1)
        sword(c, xx - x, (yy - y) * 1.2, way, long, g.uniform(2.6, 3.6), ((5, 4, 2), (4, 3, 2), (4, 3, 1))[i % 3], St if i % 4 else 'rust', (Y, 'rust', I)[i % 3] if i % 5 else 'oldcopper')
    return laid(c)


def full_barrel(seed):
    """As many as would go in."""
    cel, facts = dyed(barrel('soil'), soil='drift')
    c, yy, xx = sheet_of(40, 50)
    g = rng(seed)
    x0, y0 = 20 - cel.w // 2, 49 - cel.h
    rim_ = y0 + 6
    for i in range(6):
        u = (i * 5) % 6 - 2.5
        hx, hy = 20 + u * 5.2, rim_ - 15 + abs(u) * 1.6 + g.uniform(-2, 2)
        sword(c, xx - hx, yy - hy, np.arctan2(rim_ + 8 - hy, 20 + u * 1.5 - hx), 30, 3, (4, 3, 2), St, (Y, 'rust', Y)[i % 3])
    c.c[yy >= rim_] = -1
    keep = c.c.copy()
    c.put(cel, x0, y0)
    c.c = np.where((yy < rim_) & (keep >= 0), keep, c.c)
    return stand(c)


def shields():
    """Nobody is afraid of a shield. They came along with the rest."""
    c, yy, xx = canvas(36, 30)
    for x, y, rx, ry, ramp in ((10, 15, 9, 10.5, 'madder'), (25, 17, 8.4, 9.6, 'woad'), (17, 21, 8, 7.2, 'oldcopper')):
        m = ellipse(30, 36, x, y, rx, ry)
        c.fill(grow(m), 'ink', 0)
        lit_ = (xx - x) / rx + (yy - y) / ry
        c.fill(m, St, np.where(lit_ < -.4, 5, np.where(lit_ < .5, 3, 2)))
        inner = ellipse(30, 36, x, y, rx - 1.8, ry - 1.8)
        c.fill(inner, ramp, np.where(lit_ < -.3, 3, 2)); c.fill(inner & ((xx - x > 0) ^ (yy - y > 0)), ramp, 1)
        boss = ellipse(30, 36, x, y, 2.6, 2.8)
        c.fill(boss, St, 3); c.fill(ellipse(30, 36, x - .6, y - .7, 1.3, 1.3), St, 5)
    return stand(c)


def rack():
    """Six pegs."""
    c, yy, xx = canvas(18, 34)
    for y in (11, 21):
        c.rect(1, y, 16, y + 2, C('soil', 2)); c.rect(1, y, 16, y, C('soil', 4)); c.rect(1, y + 2, 16, y + 2, C('soil', 1))
        for x in (3, 8, 13):
            c.rect(x, y - 2, x + 1, y, C(St, 3)); c.dot(x, y - 2, C(St, 5)); c.rect(x + 2, y + 1, x + 2, y + 2, C('soil', 0))
    c.rect(2, 8, 3, 26, C('soil', 2)); c.rect(2, 8, 2, 26, C('soil', 3)); c.rect(14, 8, 15, 26, C('soil', 1))
    return hung(c)


def spout():
    """It has found its own way in."""
    c, yy, xx = canvas(18, 34)
    c.map(4, 7, ['..aabb..', '.abkkbc.', 'abkkkkbc', 'abkkkkcc', '.bkkkcc.', '..bccc..'], {'a': C('reef', 5), 'b': C('reef', 4), 'c': C('reef', 2), 'k': INK})
    for x, t in ((7, 4), (8, 3), (9, 2)):
        for y in range(11, 34):
            if (y * 3 + x * 5) % 11 > (0 if x == 8 else 2):
                c.dot(x, y, C('water', t + ((y + x * 2) % 7 == 0)))
    return hung(c, line=False)


def great_sword():
    """The one he kept, in its chains, on a cloth of its own."""
    c, yy, xx = sheet_of(138, 66)
    # the cloth, a little moth in it
    cloth = (yy > 14) & (yy < 58 + 1.6 * np.sin(xx * .32)) & (xx > 7) & (xx < 131)
    fold = np.sin(xx * .21) + .5 * np.sin(xx * .5 + 1)
    c.fill(cloth, 'madder', np.where(fold > .7, 3, np.where(fold < -.6, 1, 2))); c.fill(cloth & (yy > 54 + 1.6 * np.sin(xx * .32)), Y, np.where(xx % 3 == 0, 1, 2)); c.fill(cloth & (yy < 17), 'madder', 1)
    for x in (12, 126):
        c.fill(cloth & (np.abs(xx - x) < 1.2), Y, 2)
    c.rect(4, 11, 133, 14, C(I, 3)); c.rect(4, 11, 133, 11, C(I, 4)); c.rect(4, 14, 133, 14, C(I, 0))
    for x in (4, 131):
        c.fill(ellipse(c.h, c.w, x + 1, 12.5, 3.4, 3.4), Y, 2); c.fill(ellipse(c.h, c.w, x + .4, 12, 2, 2), Y, 4)
    # the blade
    along, off = (xx - 36) * .9985 + (yy - 36) * .054, -(xx - 36) * .054 + (yy - 36) * .9985
    half = np.where(along < 82, 9.6 - along * .022, np.clip((94 - along) / 12., 0, 1) * 7.8)
    m = (along > 0) & (along < 94) & (np.abs(off) < half)
    c.fill(move(m, 2, 4) & cloth, 'madder', 0)
    c.fill(grow(m), 'ink', 0)
    c.fill(m, St, np.where(off < -2.2, 4, np.where(off < 2.2, 2, 3))); c.fill(m & (off > half - 2), St, 2); c.fill(m & (off < -half + 1.6), St, 5); c.fill(m & (np.abs(off + 2.2) < .6), St, 5); c.fill(m & (np.abs(off - 2.2) < .6) & (along < 80), St, 1)
    for i in range(5):  # a vine cut in it
        x = 48 + i * 11
        y = 36 + round((36 - x) * -.054)
        c.map(x, y - 1, ['.a.bb', 'a.aab', 'bba..'] if i % 2 else ['bb..a', 'baa.a', '..abb'], {'a': C(St, 4), 'b': C(St, 1)})
    for x, d in ((62, -8), (91, -7), (76, 8)):  # it has been used once
        c.fill((np.hypot(along - x + 36, off - d * 1.12) < 2) & grow(m), 'ink', 0)
    # the guard, its ends turned to the point
    for s_ in (-1, 1):
        for i, (gx, gy) in enumerate(spline_((34, 36), (33, 36 + s_ * 12), (38, 36 + s_ * 21), (47, 36 + s_ * 23), n=60)):
            r = 3.1 - i * .022
            c.fill((np.hypot(xx - gx, yy - gy) < r + 1) & (c.c != C(Y, 3)) & (c.c != C(Y, 4)) & (c.c != C(Y, 1)) & (c.c != C(Y, 2)), 'ink', 0)
        for i, (gx, gy) in enumerate(spline_((34, 36), (33, 36 + s_ * 12), (38, 36 + s_ * 21), (47, 36 + s_ * 23), n=60)):
            r = 3.1 - i * .022
            d = np.hypot(xx - gx, yy - gy) < r
            c.fill(d, Y, np.where((xx - gx) + (yy - gy) < -1, 4, np.where((xx - gx) + (yy - gy) < 1.6, 3, 1)))
        c.fill(np.hypot(xx - 47, yy - 36 - s_ * 23) < 3, Y, 2); c.fill(np.hypot(xx - 46.4, yy - 35.4 - s_ * 23) < 1.6, Y, 4)
    # the grip, bound in red and wire, and a pommel like a loaf
    for x in range(14, 32):
        c.rect(x, 32, x, 39, C('wine', 2 if x % 4 < 2 else 1)); c.dot(x, 32, INK); c.dot(x, 40, INK); c.rect(x, 33, x, 33, C('wine', 3))
        if x % 4 == 0:
            c.rect(x, 33, x, 39, C(Y, 3)); c.rect(x + 1, 33, x + 1, 39, C(Y, 1))
    c.fill(ellipse(c.h, c.w, 11.5, 35.5, 6.4, 7.2), 'ink', 0); c.fill(ellipse(c.h, c.w, 11.5, 35.5, 5.4, 6.2), Y, 2); c.fill(ellipse(c.h, c.w, 10.8, 34.6, 4, 4.6), Y, 3); c.fill(ellipse(c.h, c.w, 9.8, 33.2, 1.8, 2), Y, 4); c.fill(ellipse(c.h, c.w, 11.8, 36, 1.8, 2), 'madder', 2)
    for x, to in ((22, 33), (66, 30), (108, 33)):  # three chains
        for i, y in enumerate(range(1, to, 3)):
            if i % 2:
                c.rect(x, y, x, y + 2, C(St, 3)); c.rect(x + 1, y, x + 1, y + 2, C(St, 1))
            else:
                c.rect(x - 1, y, x + 2, y + 2, INK); c.rect(x - 1, y, x + 1, y, C(St, 4)); c.dot(x - 1, y + 1, C(St, 4)); c.dot(x + 2, y + 1, C(St, 2)); c.rect(x, y + 2, x + 2, y + 2, C(St, 2))
    c.outline()
    return framed(c), {'foot': [69, 65], 'glints': [[60, 29], [92, 31], [120, 38], [34, 20], [10, 33]]}


def iron_bed():
    """Where he slept: bars on all four sides, and five locks on the inside."""
    c, yy, xx = sheet_of(132, 118)
    c.rect(12, 22, 119, 108, C(P, 0)); c.rect(16, 26, 115, 60, C(P, 1))
    for r, t in ((52, 2), (34, 3), (20, 4)):
        c.fill((np.hypot(xx - 84, (yy - 42) * 1.1) < r) & (yy > 26) & (yy < 104) & (xx > 15) & (xx < 116), P, t - 1)
    for y, x0 in ((34, 24), (46, 40), (34, 98), (46, 96), (62, 60), (62, 100)):
        c.rect(x0, y, x0 + 15, y, C(P, 0))
    c.rect(84, 26, 84, 35, C(I, 4))
    c.map(79, 35, ['....aa.....', '..aabbbc...', '.abbbbbbc..', '..afffbc...', '..fFWFfb...', '..fWWWfb...', '..fFWFfb...', '..afffbc...', '.abbbbbbc..', '...bbbc....'], {'a': C(I, 4), 'b': C(I, 3), 'c': C(I, 1), 'f': C('flame', 1), 'F': C('flame', 3), 'W': C('flame', 4)})
    lantern = (c.c // 8 == RAMP['flame'])
    c.glow = np.where(lantern, c.c, c.glow)
    # what stands by him: spoon, bottles, a handkerchief
    c.rect(94, 78, 114, 80, C('soil', 3)); c.rect(94, 78, 114, 78, C('soil', 5)); c.rect(96, 81, 97, 104, C('soil', 2)); c.rect(111, 81, 112, 104, C('soil', 1))
    for x, h, ramp in ((96, 9, 'water'), (101, 7, 'amber'), (106, 11, 'wine')):
        c.rect(x, 78 - h, x + 3, 77, C(ramp, 2)); c.rect(x, 78 - h, x, 77, C(ramp, 4)); c.rect(x + 1, 75 - h, x + 2, 77 - h, C('pale', 3)); c.rect(x + 3, 79 - h, x + 3, 77, C(ramp, 1))
    solid(c, 'linen', (5, (110, 73), (117, 74), (116, 88), (112, 84))); c.line(113, 75, 113, 84, C('linen', 3))
    # the bed
    c.rect(16, 88, 90, 92, C('linen', 3)); c.rect(16, 88, 90, 88, C('linen', 5)); c.rect(16, 93, 90, 98, C(I, 2)); c.rect(16, 93, 90, 93, C(I, 4))
    for x in (17, 87):
        c.rect(x, 99, x + 3, 106, C(I, 2)); c.rect(x, 99, x, 106, C(I, 4))
    top = np.interp(np.arange(132), (34, 40, 48, 58, 68, 78, 86, 92, 94), (88, 76, 72, 74, 76, 74, 72, 80, 92))
    body = (xx >= 34) & (xx <= 94) & (yy >= top[None, :]) & (yy < 96 + 1.4 * np.sin(xx * .6))
    c.fill(body, 'madder', 2); c.fill(body & (yy < top[None, :] + 2), 'madder', 4); c.fill(body & (yy >= top[None, :] + 2) & (yy < top[None, :] + 6), 'madder', 3); c.fill(body & (np.sin(xx * .5 + yy * .3) < -.72) & (yy > 80), 'madder', 1); c.fill(body & (yy > 93), Y, 2)
    c.fill(ellipse(c.h, c.w, 27, 83, 11, 6.4), 'linen', 4); c.fill(ellipse(c.h, c.w, 27, 85, 11, 4.4), 'linen', 3); c.fill(ellipse(c.h, c.w, 25, 80, 6, 2), 'linen', 5)
    # himself, or what he slept in: the back of a helm, a plume gone flat, one hand of iron on the blanket
    dome = ellipse(c.h, c.w, 31, 74, 9.4, 9.6) & (yy < 82)
    c.fill(grow(dome), 'ink', 0); c.fill(dome, St, np.where((xx - 31) + (yy - 74) < -6, 5, np.where((xx - 31) + (yy - 74) < 4, 3, 2))); c.rect(23, 80, 40, 81, C(St, 1)); c.line(31, 65, 34, 80, C(St, 4)); c.line(32, 65, 35, 80, C(St, 1))
    for i, (x, y) in enumerate(spline_((31, 65), (24, 62), (18, 66), (15, 74), n=30)):
        c.rect(int(x), int(y), int(x) + 2, int(y) + 2, C('red', 2 if i % 5 else 3)); c.dot(int(x) + 2, int(y) + 3, C('red', 0))
    c.map(54, 77, ['.aabb...', 'abbbbcbc', 'abbbcbcb', '.cccc.c.'], {'a': C(St, 5), 'b': C(St, 3), 'c': C(St, 1)})
    # the bars
    for x in range(20, 116, 8):
        c.rect(x, 24, x, 106, C(I, 4)); c.rect(x + 1, 24, x + 1, 106, C(I, 1))
    for y in (24, 52, 106):
        c.rect(12, y, 119, y + 2, C(I, 3)); c.rect(12, y, 119, y, C(I, 4)); c.rect(12, y + 2, 119, y + 2, C(I, 0))
    for x in range(20, 116, 8):
        c.rect(x, 51, x + 1, 55, C(I, 4)); c.dot(x + 1, 55, C(I, 1))
    c.rect(66, 26, 69, 105, C(I, 3)); c.rect(66, 26, 66, 105, C(I, 4)); c.rect(69, 26, 69, 105, C(I, 0))
    for y in (30, 41, 60, 71, 96):  # five
        c.rect(64, y, 71, y + 7, INK); c.rect(65, y + 2, 70, y + 6, C(Y, 2)); c.rect(65, y + 2, 69, y + 2, C(Y, 4)); c.rect(66, y, 69, y + 1, C(St, 4)); c.rect(67, y + 1, 68, y + 1, INK); c.rect(67, y + 4, 68, y + 5, INK)
    # its posts, its roof
    for x in (5, 116):
        for j, t in enumerate((1, 4, 3, 3, 2, 2, 1, 0)):
            c.rect(x + 1 + j, 12, x + 1 + j, 112, C(I, t))
        for y in (18, 50, 104):
            c.rect(x, y, x + 9, y + 3, C(I, 3)); c.rect(x, y, x + 9, y, C(I, 4)); c.rect(x, y + 3, x + 9, y + 3, C(I, 0))
        c.fill(ellipse(c.h, c.w, x + 4.5, 8, 4.6, 4.6), Y, 2); c.fill(ellipse(c.h, c.w, x + 3.8, 7.2, 3, 3), Y, 4); c.fill(ellipse(c.h, c.w, x + 4.6, 8.2, 2.2, 2.2), Y, 3)
        c.rect(x - 1, 112, x + 10, 115, C(I, 2)); c.rect(x - 1, 112, x + 10, 112, C(I, 4))
    c.rect(13, 16, 118, 23, C(I, 2)); c.rect(13, 16, 118, 16, C(I, 4)); c.rect(13, 23, 118, 23, C(I, 0))
    for x in range(18, 116, 8):
        solid(c, I, (3, (x, 16), (x + 3, 16), (x + 1, 9))); c.dot(x + 1, 9, C(I, 4)); c.rect(x + 1, 19, x + 2, 20, C('rust', 3))
    c.map(59, 4, ['W....W....W', 'Y.W.YY.W..Y', 'YYYYYYYYYYg', 'yYrYYYYrYyg', '.yyyyyyygg.'], dict(GILT, r=C('madder', 3)))
    # and off the post a chain, down to the floor: a ring, and nothing in the ring
    for i, (x, y) in enumerate(spline_((121, 54), (128, 76), (126, 98), (118, 113), n=22)):
        x, y = int(x), int(y)
        c.rect(x, y, x + 1, y + 2, C(St, 3 if i % 2 else 1)); c.dot(x, y, C(St, 4))
    c.outline()
    return framed(c), {'foot': [66, 117]}


def conduit(frame):
    """It was to keep the water where he wanted it."""
    c, yy, xx = sheet_of(58, 152)
    d = np.hypot(xx - 28.5, yy - 17)
    lit_ = (-(xx - 28.5) * .6 - (yy - 17) * .8) / np.maximum(d, 1)
    a = np.degrees(np.arctan2(yy - 17, xx - 28.5)) % 360
    for i, t in enumerate((1, 5, 4, 4, 3, 2, 3, 2, 4, 3, 1)):  # the water, in front of the wall and all the way down
        pass
    round_part(c, d, lit_, 0, 15.6, P, (4, 3, 2)); c.fill((d > 11.4) & (d < 15.4) & (a % 45 < 4), P, 0)
    round_part(c, d, lit_, 0, 11.6, 'reef', (5, 3, 2)); c.fill(d < 8.6, 'reef', 0); c.fill(d < 7.6, 'ink', 0)
    g = rng(1600)
    gone = (xx - 28.5 > 2) & (yy - 17 > 4) & (d > 7.4) & (d < 12)
    c.fill(gone, P, 1)
    c.outline()
    low = 142
    for x in range(20, 39):
        u = (x - 29) / 9.5
        y0 = 19 + int(abs(u) * 4)
        spread = abs(u) ** 2
        for y in range(y0, low):
            wide = 6.4 + 2.6 * min(1, (y - 19) / 40.)
            if abs(x - 29 + .5) > wide:
                continue
            k = (y - frame * 5 + (3, 17, 9, 25, 1, 13, 21, 6, 28, 11, 19, 4, 23, 15, 8, 27, 2, 12, 20)[x - 20]) % 30
            edge = abs(x - 29 + .5) > wide - 1.4
            t = 4 if k < 7 else 3 if k < 20 else 2
            if x in (26, 27) and k < 16:
                t = 5
            if edge:
                t = 4 if k % 15 < 8 else 3
                if k > 24:
                    continue
            c.dot(x, y, C('water', t))
    for i in range(15):  # where it lands
        w = i * .42 + frame * .35
        r = 7 + (i * 5 + frame * 2) % 15
        x, y = 29 + np.cos(w * 2.1) * r, low + 1 + np.sin(w * 2.1) * r * .24
        c.rect(int(x) - 1, int(y), int(x) + 1, int(y), C('water', 5 if i % 3 else 4))
        if i % 3 == 0:
            c.dot(int(x), int(y) - 2 - (i + frame) % 5, C('water', 5))
    c.fill(ellipse(c.h, c.w, 29, low + .5, 12 + frame % 3, 2.6) & (c.c // 8 != RAMP['water']), 'water', 4)
    c.fill(ellipse(c.h, c.w, 29, low, 8, 1.8), 'water', 5)
    return framed(c)


def blade_things():
    out = {**common(P, St), 'great_sword': great_sword(), 'iron_bed': iron_bed(), 'conduit': ([conduit(k) for k in range(6)], {'foot': [29, 147]}), 'shields': shields(), 'rack': rack(), 'spout': spout(), 'strongbox': MORE.strongbox(),
           'swords_1': full_barrel(1610), 'swords_2': full_barrel(1617), 'pebbles': laid(canvas(18, 18)[0]) if False else gold_dust(1620, []),
           **held(None, CAUGHT.blade, CAUGHT.anchor, CAUGHT.urn, mould=U, reef=U, stone=U, silt=U, abyss=U)}
    dyed(out['pebbles'], oldgold='rust')
    out.update({'blades_%d' % (k + 1): drowned(1630 + k * 3, 48, 40, n) for k, n in enumerate((4, 3, 5, 4, 3, 4))})
    out.update({'blade_%d' % (k + 1): drowned(1660 + k * 3, 18, 18, 1, (13, 17)) for k in range(4)})
    out['lamp'] = ([ember_lamp(k) for k in range(6)], dict(LAMP, flame=[9, 11]))
    return out


def blade_deep():
    """It is water, beyond. And standing in the mud of it, as far as the light goes, everybody's sword."""
    s, g = Section(U), rng(1700)
    s.lay(s.yy >= 0, 0)
    swell_ = cloud(29, 9, 1701)
    s.lay(swell_ > .55, 1)
    rows_ = 4
    for row in range(rows_):
        base = (row + .78) * TALL / rows_
        hill = base + 9 * np.sin(s.xx * 2 * np.pi / WIDE * 2 + row * 1.9) + 5 * np.sin(s.xx * 2 * np.pi / WIDE * 5 + row * 4.1)
        for depth, (n, long, wide, tones, steel) in enumerate(((34, (20, 34), 2.6, (2, 1, 1), U), (26, (28, 46), 3.4, (3, 2, 1), U), (15, (40, 66), 4.6, (4, 3, 2), U))):
            floor_ = hill - 9 + depth * 9
            m = (near(s.yy - floor_, TALL) >= 0) & (near(s.yy - floor_, TALL) < 34)
            s.lay(m, 1 if depth < 2 else 1); s.lay(m & (near(s.yy - floor_, TALL) < 1.4), 1 + (depth > 0)); s.lay(m & (near(s.yy - floor_, TALL) > 15 + 8 * swell_), 0)
            xs = np.sort((np.arange(n) + g.uniform(-.45, .45, n)) * WIDE / n)
            for i, x in enumerate(xs[np.argsort(g.random(n))]):
                l = g.uniform(*long)
                out_ = l * g.uniform(.45, .8)  # how much of it stands out of the mud
                lean = g.normal(0, .26)
                fy = floor_[0, int(x) % WIDE] + 3
                hx, hy = x - np.sin(lean) * out_, fy - np.cos(lean) * out_
                dx, dy = near(s.xx - hx, WIDE), near(s.yy - hy, TALL)
                here = np.abs(dx) + np.abs(dy) < l * 2
                keep = s.c.copy()
                sword(s, np.where(here, dx, 999), np.where(here, dy, 999), np.pi / 2 - lean, l, wide, tones, steel, 'oldcopper' if depth == 2 and i % 3 == 0 else U, U, line=C(U, 0), guard=wide * 1.35)
                s.c = np.where(near(s.yy - fy, TALL) > 0, keep, s.c)
                s.under = np.where((s.c != keep) & (s.c != C(U, 0)), (.8, .68, .5)[depth], s.under)
    for i in range(44):  # level light, here and there
        x, y, l = g.uniform(0, WIDE), int(g.uniform(0, TALL)), g.uniform(8, 26)
        m = (np.abs(near(s.xx - x, WIDE)) < l / 2) & (s.yy == y)
        s.by(m, 1)
    return s


# ---- the first king of all: he wanted for nothing, he was afraid of the dark, and he took everybody's lamps

O, D, Z = 'onyx', 'nightfall', 'lapis'
# A lamp of each sort there was in the country: metal (M m n k), glass (G g d), its wick's place under its ring.
SORTS = [
    (('....nnn....', '...n...n...', '...n...n...', '....Mmn....', '...Mmnnk...', '..Mmmmnnk..', '...gggdd...', '..gGggddd..', '..gGgggdd..', '..gggggdd..', '..gggggdd..', '...gggdd...', '...Mmnnk...', '..Mmmmnnk..', '..kkkkkkk..'), (5, 11)),
    (('....nn....', '...n..n...', '....nn....', '...Mmnk...', '..Mmmnnk..', '.Mmmmnnnk.', '.mggmgdnk.', '.mGgmgdnk.', '.mGgmgdnk.', '.mggmgdnk.', '.mggmgdnk.', '.mggmddnk.', '.Mmmmnnnk.', '..kkkkkk..'), (4, 11)),
    (('...nnn...', '...n.n...', '....n....', '...Mnk...', '..Mmnnk..', '.Mmmnnkk.', '.MGgdnnk.', '.mGgddnk.', '.mGgddnk.', '.mggddnk.', '.mggddnk.', '.Mmmnnkk.', '..kkkkk..'), (3, 10)),
    (('....nnn....', '....n.n....', '.....n.....', '...gggdd...', '..gGgngdd..', '.gGgngggdd.', '.gGngggndd.', '.gngggngdd.', '.ngggngddd.', '..ggngddd..', '...nnkkk...', '.....k.....'), (5, 9)),
]


def lantern(c, x, y, sort, metal, had=None, dim=0):
    """One of them, dead, its ring's middle at (`x`, `y`); `had`: where its wick is told to."""
    rows, (wx, wy) = SORTS[sort]
    top = SIZE[RAMP[metal]] - 1
    x0 = int(x) - len(rows[0]) // 2
    c.map(x0, int(y), rows, {'M': C(metal, min(top, 4 - dim)), 'm': C(metal, 3 - dim), 'n': C(metal, max(0, 2 - dim)), 'k': C(metal, max(0, 1 - dim)), 'G': C(O, 5 - dim), 'g': C(O, 2), 'd': C(O, 1)})
    if had is not None:
        had.append([x0 + wx, int(y) + wy])


def moons(b, px, py, phase, r=5.):
    """The moon as it was that night, in ivory, on its own dark."""
    yy, xx = np.mgrid[0:b.h, 0:b.w]
    dx, dy = xx - px, yy - py
    disc = np.hypot(dx, dy) < r
    b.fill(np.hypot(dx, dy) < r + 1.2, Y, np.where(dx + dy < 0, 3, 1)); b.fill(np.hypot(dx, dy) < r + .2, Z, 0)
    full = disc & (np.hypot(dx - phase, dy) >= r) if abs(phase) < 2 * r else disc
    b.fill(full, K, 3); b.fill(full & (dx + dy < -r * .7), K, 4); b.fill(full & (dx + dy > r * .8), K, 2)


def night_rock():
    """Black stone, polished until it gives back whoever goes by. Along the top he had a sky set in it, with every moon there is, so as never to be without one; along the bottom is a hook for every lamp he took."""
    b = Band(HIGH)
    b.fill(b.yy >= 0, O, 1)
    sky = (b.yy >= 4) & (b.yy < 23)
    b.fill(sky, Z, 0)
    b.fill(sky & (b.whole(ring(HIGH, 7, 5, 1801)) > .5), Z, 1)
    way = np.abs((b.yy - 13) + 4 * np.sin((b.xx - b.my) * 2 * np.pi / W * 2)) - 3.2 - 1.5 * np.sin((b.xx - b.my) * 2 * np.pi / W * 5 + 1)
    b.fill(sky & (way < 0), Z, 1); b.fill(sky & (way < -2.6), Z, 2)
    lines = (((16, 9), (22, 7), (27, 11), (25, 17), (18, 18)), ((47, 17), (52, 10), (59, 8), (62, 14)), ((81, 8), (85, 15), (92, 17), (94, 9), (88, 7)), ((112, 18), (117, 12), (124, 15), (127, 8)))
    for pts in lines:
        for q in b.each(*pts):
            for (x0, y0), (x1, y1) in zip(q, q[1:]):
                b.line(x0, y0, x1, y1, C(Y, 1))
            for j, (x, y) in enumerate(q):
                x, y = int(x), int(y)
                b.rect(x, y, x + 1, y + 1, C(Y, 3)); b.dot(x, y, C(Y, 4))
                if j % 3 == 0:
                    b.dot(x + 1, y + 1, C(Y, 1))
    for x, y in ((3, 6), (14, 15), (30, 20), (33, 7), (35, 18), (45, 7), (56, 19), (65, 20), (66, 8), (78, 18), (80, 13), (98, 19), (99, 7), (109, 8), (110, 15), (121, 20), (1, 19), (51, 6), (73, 6), (105, 20)):
        for ((px, py),) in b.each((x, y)):
            b.dot(int(px), int(py), C(Y, 3 if (x + y) % 3 else 4))
    for i, px in bays(b, 8):
        moons(b, int(px), 13, (-20, -6.4, -3.4, 4.4)[i % 4])
    for i, px in bays(b, 24):  # a slab to a bay, and the light it has kept
        px = int(px)
        slab = (np.abs(b.xx - px) < 11.6) & (b.yy >= 28) & (b.yy < 48)
        b.fill(grow(slab), O, 0); b.fill(slab, O, 2)
        lean = (b.xx - px) + (b.yy - 38) * .55
        b.fill(slab & (np.abs(lean + 5) < 2.4), O, 3); b.fill(slab & (np.abs(lean - .6) < .8), O, 3); b.fill(slab & (lean > 8.5), O, 1)
        b.fill(slab & ~move(slab, 0, 1), O, 4); b.fill(slab & ~move(slab, 1, 0), O, 3); b.fill(slab & ~move(slab, -1, -1), O, 1)
        b.map(px - 1, 29, ['.Yy', '.yg', '.y.', '.yg', 'y.g', '.g.'], GILT)
    for i, px in bays(b, 8):  # between them a shaft, no thicker than a wrist, in a gold ring at either end
        px = int(px)
        for j, t in enumerate((0, 2, 5, 3, 2, 1, 0)):
            b.rect(px - 3 + j, 26, px - 3 + j, 50, C(O, t))
        for y, w in ((26, 4), (30, 3), (46, 3), (49, 4)):
            b.rect(px - w, y, px + w, y + 1, C(Y, 2)); b.rect(px - w, y, px, y, C(Y, 4)); b.rect(px + w - 1, y, px + w, y + 1, C(Y, 1)); b.rect(px - w, y + 2, px + w, y + 2, C(O, 0))
    for y0 in (0, 23):
        ledge(b, y0, (5, 3, 1, 0) if y0 == 0 else (5, 3, 1), O)
        b.rect(0, y0 + 1, b.w - 1, y0 + 1, C(Y, 3)); b.rect(0, y0 + 2, b.w - 1, y0 + 2, C(Y, 1))
    ledge(b, 52, (4, 2, 2, 1), O)
    out = {**walls(b, C(D, 0)), **rim(coping(O, 2, 1810, trim=(Y, 2))), **ends_of(O, (None, 3, 2, 2, 0, 5, 3, 2, 1, 1, 0), ((0, 5), (1, 3), (23, 5), (24, 3), (52, 4)))}

    f = Band(24)
    f.fill((f.yy >= 8) & (f.yy < 9), O, 0); f.fill((f.yy >= 9) & (f.yy < 10), Y, 1); f.fill((f.yy >= 9) & (f.yy < 10) & (f.whole(ring(24, 1, 9, 1811)) > .35), Y, 2); f.fill((f.yy >= 10) & (f.yy < 11), O, 0)
    out['foot'] = strip(f)

    # its floor: black, in slabs as long as a door, a vein through some, and where four of them meet a little gold
    b = Band(W)
    b.fill(b.yy >= 0, O, 0)
    levels = (0, 43, 85, 128)
    for row, (y0, y1) in enumerate(zip(levels, levels[1:])):
        for col in range(2):
            x0 = col * 64 + (row % 2) * 32
            pts = [(x0 + .8, y0 + .8), (x0 + 63.2, y0 + .8), (x0 + 63.2, y1 - .8), (x0 + .8, y1 - .8)]
            t = 2 if (row + col) % 2 else 1
            for q in b.each(*pts):
                m = poly(b.h, b.w, q)
                x_, y_ = min(x for x, _ in q), min(y for _, y in q)
                b.fill(m, O, t)
                lean = (b.xx - x_) + (b.yy - y_) * .7
                for at, half in ((26 + col * 9, 6), (38 + col * 9, 1.6)):
                    b.fill(m & (np.abs(lean - at) < half), O, t + 1)
                b.fill(m & ~move(m, 0, 1), O, t + 1); b.fill(m & ~move(m, 0, -1), O, 0)
    for k, q in enumerate(([(6, 38), (14, 30), (18, 20), (28, 12), (30, 4)], [(70, 8), (80, 14), (84, 24), (97, 30), (100, 41)], [(40, 84), (46, 72), (58, 68), (62, 56), (74, 50)], [(100, 60), (110, 66), (112, 76), (122, 83)], [(10, 122), (20, 114), (23, 104), (34, 97)], [(84, 92), (92, 100), (104, 103), (108, 114), (118, 120)])):
        for line_ in b.each(*q):
            for (x0, y0), (x1, y1) in zip(line_, line_[1:]):
                b.line(x0, y0, x1, y1, C(O, 3 if k % 2 else 4))
    for row, y in enumerate(levels[:3]):
        for x in ((row % 2) * 32, 64 + (row % 2) * 32):
            for ((px, py),) in b.each((x, y)):
                px, py = int(px), int(py)
                b.map(px - 3, py - 3, ['...k...', '..kYk..', '.kYyyk.', 'kYyyygk', '.kyygk.', '..kgk..', '...k...'], dict(GILT, k=C(O, 0)))
    out.update(floors(b))
    out.update(ways(O, (3, 2, 1), 1830))
    return out


def moon_lamp(frame):
    """A new moon of gold, and what it holds: the lamps he had made for himself, before he went and took the rest."""
    c, yy, xx = canvas(18, 34)
    c.rect(8, 21, 9, 29, C(Y, 2)); c.rect(8, 21, 8, 29, C(Y, 3)); c.rect(7, 29, 10, 30, C(Y, 2)); c.rect(7, 29, 9, 29, C(Y, 4)); c.rect(8, 31, 9, 31, C(Y, 1)); c.rect(7, 24, 10, 24, C(Y, 3))
    horn = (np.hypot(xx - 8.5, yy - 13.5) < 8.2) & (np.hypot(xx - 9.6, yy - 10.6) >= 7.3)
    c.fill(horn, Y, np.where((xx - 8.5) + (yy - 13) < 1, 3, 2)); c.fill(horn & ~move(horn, 1, 1), Y, 4); c.fill(horn & ~move(horn, -1, -1), Y, 1)
    c.outline()
    globe = np.hypot(xx - 9, yy - 10.5) < 4.6
    c.fill(globe, 'flame', 1); c.fill(np.hypot(xx - 9, yy - 11) < 3.6 - .3 * (frame % 3 == 1), 'flame', 2); c.fill(np.hypot(xx - 9, yy - 11.5) < 2.5 - .3 * (frame % 2), 'flame', 3); c.fill(np.hypot(xx - 9 + (frame % 3 == 2) * .6, yy - 12) < 1.5, 'flame', 4)
    c.dot(6, 8, C('flame', 4)); c.dot(7, 7, C('flame', 4))
    c.glow = np.where(globe, c.c, c.glow)
    return framed(c)


METALS = ('tarnish', 'oldcopper', St, 'rust', 'silver', Y)


def on_hook(k):
    """One to a hook, whosever it was."""
    c, had = Cel(18, 34), []
    lantern(c, 9, 9, (0, 1, 3, 2, 1, 0)[k], METALS[(0, 1, 2, 3, 4, 1)[k]], had)
    return hung(c, flames=had)


def let_down(k):
    """One from the edge of his floor, on a chain."""
    c, had = Cel(13, 17), []
    lantern(c, 6, 1, k % 4, METALS[(1, 0, 4, 2, 0, 3)[k]], had)
    c.outline(C(D, 0))
    return framed(c), {'foot': [6, 1], 'cells': [0, 0], 'lies': 'face', 'flames': had}


def wick(frame):
    """What burns in any of them."""
    c = Cel(5, 8)
    c.map(1, 1, (['.a.', '.a.', 'aba', 'bcb', 'bcb', '.b.'], ['...', 'a..', '.ba', 'bcb', 'bcb', '.b.'], ['..a', '.a.', 'ab.', 'bcb', 'bcb', '.b.'])[frame], {'a': C('flame', 2), 'b': C('flame', 3), 'c': C('flame', 4)})
    return framed(c)


def lamps_heap(spots, w, h, cells):
    """And where there were no more hooks, on top of one another. (ring's x, y, sort, metal), from the back."""
    c, had = Cel(w, h), []
    for i, (x, y, sort, metal) in enumerate(spots):
        one, mine = Cel(w, h), []
        lantern(one, x, y, sort, METALS[metal], mine)
        one.outline()
        c.c = np.where(one.a, one.c, c.c)
        had = [at for at in had if not one.a[at[1], at[0]]] + mine
    out, facts = stand(c, cells=cells)
    ys, xs = np.nonzero(c.a)
    return out, dict(facts, flames=[[x + 2 - int(xs.min()), y + 2 - int(ys.min())] for x, y in had])


def great_heap():
    """A village to a layer."""
    g, spots = rng(1850), []
    for row, (n, half) in enumerate(((2, 6), (4, 13), (5, 18), (6, 23))):
        for i in range(n):
            x = 29 - half + 2 * half * i / (n - 1) + g.uniform(-1.4, 1.4)
            spots.append((x, 1 + row * 8.4 + abs(x - 29) * .09 + g.uniform(-1, 1), int(g.integers(0, 4)), int(g.integers(0, 6))))
    return lamps_heap(spots, 58, 46, (2, 1))


def collar():
    """The first one they made him. It hangs from three chains now, and there are lamps on it."""
    c, yy, xx = sheet_of(124, 82)
    cx, cy, rx, ry, high = 62., 45., 51., 13., 13
    far = lambda grow_=0: ((xx - cx) / (rx + grow_)) ** 2 + ((yy - cy) / (ry + grow_ * .5)) ** 2
    hoop = (far() < 1) & (far(-5) >= 1)
    a = np.degrees(np.arctan2((yy - cy) / ry, (xx - cx) / rx))
    gap = (a > 44) & (a < 66)
    # the chains behind, up to where they are made fast
    for x0, y0 in ((cx - 30, cy - 9), (cx + 34, cy - 8)):
        for i in range(int(y0)):
            x = x0 + (cx - x0) * (1 - i / y0) ** 1.0 * .62
            t = i % 4
            c.rect(int(x), i, int(x) + 1, i, C(O, (4, 3, 2, 0)[t]))
    # its far half: one sees the inside, which he had gilded
    arc = ry * np.sqrt(np.clip(1 - ((xx - cx) / rx) ** 2, 0, 1))
    inner = (np.abs(xx - cx) < rx - 1) & (yy >= cy - arc) & (yy < np.minimum(cy - arc + high, cy + arc))
    u = (xx - cx) / rx
    c.fill(inner, Y, np.select([u < -.8, u < -.5, u < .1, u < .55, u < .8], [1, 2, 3, 2, 1], 0)); c.fill(inner & (yy < cy - arc + 4), Y, np.select([u < -.5, u < .1, u < .55], [1, 2, 1], 0))
    c.fill((far() < 1) & (far(-3.4) >= 1) & (yy <= cy), St, np.where(xx < cx, 4, 3)); c.fill((far(-3.4) < 1) & (far(-4.4) >= 1) & (yy <= cy), 'ink', 0)
    # its near half, iron as thick as a door
    front = np.zeros_like(hoop)
    for i in range(high):
        front |= move((far() < 1) & (far(-3.4) >= 1) & (yy > cy) & ~gap, 0, i)
    c.fill(front, 'blackiron', np.select([xx < cx - 44, xx < cx - 20, xx < cx + 6, xx < cx + 34], [2, 3, 2, 2], 1))
    c.fill(front & (xx > cx - 40) & (xx < cx - 34), 'blackiron', 4)
    lip = (far() < 1) & (far(-3.4) >= 1) & (yy > cy) & ~gap
    c.fill(lip, St, np.where(xx < cx - 6, 5, np.where(xx < cx + 20, 4, 3)))
    low = front & ~move(front, 0, -2)
    c.fill(low, Y, np.where(xx < cx, 3, 2)); c.fill(front & ~move(front, 0, -1), Y, 1)
    for deg in (160, 140, 121, 104, 88, 73, 34, 18):  # rivets, and a crown between each and the next, in case anybody should wonder whose
        x, y = cx + rx * np.cos(np.radians(deg)), cy + ry * np.sin(np.radians(deg)) + 5
        c.rect(int(x) - 1, int(y), int(x), int(y) + 1, C(St, 5)); c.rect(int(x), int(y) + 2, int(x) + 1, int(y) + 2, C('blackiron', 0))
    for deg in (131, 96):
        x, y = int(cx + rx * np.cos(np.radians(deg))), int(cy + ry * np.sin(np.radians(deg)) + 4)
        c.map(x - 4, y, ['Y..Y..Y', 'Yy.Y.yg', 'YyyYyyg', '.yyyyg.'], GILT)
    for s_, deg in ((1, 44), (-1, 66)):  # where it opens: an eye of iron on either end, and the pin out of it
        x, y = int(cx + rx * np.cos(np.radians(deg))), int(cy + ry * np.sin(np.radians(deg)))
        c.rect(x - 2, y + 1, x + 2, y + 11, C(St, 2)); c.rect(x - 2, y + 1, x - 2, y + 11, C(St, 4)); c.rect(x + 2, y + 1, x + 2, y + 11, C(St, 1))
        for k in (3, 8):
            c.rect(x - 1, y + k, x + 1, y + k + 1, C('blackiron', 0))
    x, y = int(cx + rx * np.cos(np.radians(66))), int(cy + ry * np.sin(np.radians(66)))
    for i in range(6):
        c.rect(x + 5 + (i % 2), y + 9 + i * 2, x + 6, y + 10 + i * 2, C(St, 4 - i % 2))
    c.rect(x + 4, y + 21, x + 7, y + 28, C(St, 3)); c.rect(x + 4, y + 21, x + 4, y + 28, C(St, 5)); c.rect(x + 7, y + 22, x + 7, y + 28, C(St, 1))
    c.outline()
    # the chain in front
    x0, y0 = cx - 2, cy + ry - 2
    had = []
    for deg in (196, 222, 250, 290, 318, 344, 168, 149, 128, 108, 88, 26, 8):  # a pan, a stub, a wick: thirteen of them
        x, y = int(cx + (rx - 1.8) * np.cos(np.radians(deg))), int(cy + (ry - 1) * np.sin(np.radians(deg)))
        c.rect(x - 3, y, x + 3, y, C(Y, 3)); c.rect(x - 2, y + 1, x + 2, y + 1, C(Y, 1)); c.rect(x - 3, y, x - 1, y, C(Y, 4))
        c.rect(x - 1, y - 5, x + 1, y - 1, C(K, 3)); c.rect(x - 1, y - 5, x - 1, y - 1, C(K, 4)); c.rect(x + 1, y - 4, x + 1, y - 1, C(K, 1))
        had.append([x, y - 6])
    for i in range(int(y0) - 6):
        t = i % 4
        x = int(cx - 1)
        c.rect(x - 1, i, x + 1, i, (INK, C(St, 4), C(St, 3), C(St, 2))[t]); c.dot(x, i, (C(St, 5), C(St, 3), C('blackiron', 0), C('blackiron', 0))[t])
    return framed(c), {'foot': [62, 81], 'flames': had}


def sky_floor():
    """The sky, as it was on the night he had it made, let into the floor: lapis and gold, and a nail through every star. One nail is out."""
    c, yy, xx = sheet_of(132, 108)
    cx, cy, flat = 65.5, 53.5, 1.24
    d = np.hypot(xx - cx, (yy - cy) * flat)
    lit_ = (-(xx - cx) * .6 - (yy - cy) * .8) / np.maximum(d, 1)
    a = np.degrees(np.arctan2((yy - cy) * flat, xx - cx)) % 360
    c.fill(d < 65, O, 0)
    c.fill(d < 64, Y, np.where(lit_ > .2, 2, 3)); c.fill(d < 62, Y, 1); c.fill(d < 61, O, 1)
    c.fill((d > 55) & (d < 60) & (a % 7.5 < 1), Y, 1)
    c.fill(d < 50.5, Y, np.where(lit_ > .2, 1, 3)); c.fill(d < 49, Z, 0)
    n = ring(c.h, 5, 6, 1861, c.w)
    inside = d < 49
    band = np.abs((yy - cy) * 1.1 + (xx - cx) * .42 + 7 * np.sin((xx - cx) * .07)) + 9 * (n - .5)
    c.fill(inside & (n > .55), Z, 1); c.fill(inside & (band < 11), Z, 1); c.fill(inside & (band < 5), Z, 2)
    for r, t in ((33, 1), (17, 1)):
        c.fill((np.abs(d - r) < .6) & ((a * r).astype(int) % 120 < 80), Y, t)
    c.fill((np.abs(np.hypot(xx - cx - 9, (yy - cy + 7) * flat) - 30) < .6) & inside, Z, 3)
    for k in range(12):  # every moon of a month, round the edge
        x, y = cx + 55.5 * np.cos(np.radians(k * 30 - 90)), cy + 55.5 / flat * np.sin(np.radians(k * 30 - 90))
        moons(c, x, y, (0, 1.8, 3.6, 5, 6.4, 20, 20, -6.4, -5, -3.6, -1.8, -.9)[k] or .01, 3.6)
    nails = []
    figures = (((-37, 5), (-31, -3), (-23, -6), (-15, -3), (-9, 4), (-1, 7), (7, 3), (13, -5), (22, -9), (30, -6), (35, 0)), ((-15, -3), (-17, -17), (-8, -23), (-1, 7)), ((7, 3), (10, -17), (19, -24), (22, -9)),
               ((-22, 22), (-20, 15), (-15, 20), (-11, 13), (-7, 20), (-2, 15), (-3, 23), (-22, 22)), ((16, 13), (16, 24), (25, 24), (25, 13), (20, 8), (16, 13)))
    for pts in figures:
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            c.line(round(cx + x0), round(cy + y0), round(cx + x1), round(cy + y1), C(Y, 1))
    for f, pts in enumerate(figures):
        for i, (x, y) in enumerate(pts):
            x, y = round(cx + x), round(cy + y)
            if [x, y] in nails:
                continue
            if f == 3 and i == 2:  # this one
                c.rect(x, y, x + 1, y + 1, INK); c.dot(x + 1, y + 1, C(Z, 3))
                continue
            c.rect(x - 1, y - 1, x + 2, y + 2, C(Z, 0)); c.rect(x, y, x + 1, y + 1, C(Y, 3)); c.dot(x, y, C(Y, 4)); c.dot(x + 1, y + 1, C(Y, 2))
            nails.append([x, y])
    g = rng(1862)
    for i in range(70):
        x, y = int(g.uniform(18, 114)), int(g.uniform(12, 96))
        if np.hypot(x - cx, (y - cy) * flat) < 46 and c.c[y, x] // 8 == RAMP[Z]:
            c.dot(x, y, C(Y, 3) if i % 4 == 0 else C(K, 2) if i % 2 else C(Z, 4))
    return framed(c), {'foot': [66, 107], 'cells': [0, 0], 'lies': 'floor', 'glints': nails}


def ladder():
    """There was somebody whose work it was to light them. This is as high as the ladder went."""
    c, yy, xx = sheet_of(34, 76)
    for i in range(70):
        y = 74 - i
        u = i / 70.
        x0, x1 = 7 + u * 5, 23 - u * 3
        for x, t in ((x0, 4), (x0 + 1, 3), (x0 + 2, 1), (x1, 3), (x1 + 1, 2), (x1 + 2, 1)):
            c.dot(int(x), y, C('soil', t))
        if i % 9 == 5 and i not in (32, 59):
            c.rect(int(x0) + 3, y, int(x1) - 1, y, C('soil', 4)); c.rect(int(x0) + 3, y + 1, int(x1) - 1, y + 1, C('soil', 2))
        if i == 32:
            c.rect(int(x0) + 3, y, int(x0) + 6, y, C('soil', 4)); c.rect(int(x0) + 5, y + 1, int(x0) + 7, y + 2, C('soil', 2))
    for i in range(58):  # his pole, and the stub of wax on it
        x = 28 - i * .1
        c.dot(int(x), 74 - i, C('umber', 3)); c.dot(int(x) + 1, 74 - i, C('umber', 1))
    c.map(19, 12, ['..aa.', '.a..a', '....b', 'w..bb', 'W.bb.', 'Wbb..'], {'a': C(St, 4), 'b': C(St, 2), 'w': C('ember', 3), 'W': C(K, 3)})
    c.outline()
    return framed(c), {'foot': [16, 75]}


def shards(seed):
    c = Cel(18, 18)
    g = rng(seed)
    for i in range(5):
        x, y = int(g.integers(3, 14)), int(g.integers(5, 14))
        c.map(x, y, (['ab', '.b'], ['a.', 'bb'], ['b'], ['.a', 'ab'])[int(g.integers(0, 4))], {'a': C(O, 5), 'b': C(Z, 3)})
    c.rect(8, 12, 10, 12, C(Y, 3)); c.dot(10, 13, C(Y, 1))
    return laid(c)


def near_one(kind):
    """One that hangs close by: as large as a door, and out."""
    c, yy, xx = sheet_of(34, 62)
    for y in range(0, 16):
        c.rect(16, y, 17, y, C(D, (3, 4, 2, 1)[y % 4]))
    c.fill((np.hypot(xx - 16.5, yy - 17) < 4) & (np.hypot(xx - 16.5, yy - 17) > 2), D, 3)
    if kind == 0:
        solid(c, D, (3, (16, 20), (4, 30), (29, 30)), (4, (16, 20), (4, 30), (12, 30)), (2, (18, 20), (29, 30), (22, 30)), (3, (3, 30), (30, 30), (30, 33), (3, 33)), (1, (5, 34), (28, 34), (27, 54), (6, 54)))
        c.rect(3, 30, 20, 30, C(D, 5)); c.rect(3, 33, 30, 33, C(D, 1))
        for x in (5, 16, 27):
            c.rect(x, 34, x + 1, 54, C(D, 3)); c.rect(x, 34, x, 54, C(D, 4))
        c.rect(5, 44, 28, 44, C(D, 3)); solid(c, D, (2, (8, 35), (12, 35), (8, 42)), (2, (19, 46), (23, 46), (19, 52)))
        solid(c, D, (3, (3, 55), (30, 55), (28, 59), (5, 59))); c.rect(3, 55, 20, 55, C(D, 5)); c.rect(5, 59, 28, 59, C(D, 1))
    else:
        m = np.hypot((xx - 16.5) / 12.5, (yy - 40) / 14.) < 1
        c.fill(m, D, 1); c.fill(m & (np.hypot((xx - 11.5) / 5., (yy - 35) / 7.) < 1), D, 2); c.rect(8, 31, 9, 36, C(D, 4)); c.dot(10, 30, C(D, 4))
        for r in (12.3, 5.4):
            c.fill((np.abs(np.hypot((xx - 16.5) / (r / 12.5) / 12.5, (yy - 40) / 14.) - 1) < .09) & m, D, 3)
        c.rect(5, 39, 28, 40, C(D, 3)); c.rect(5, 39, 18, 39, C(D, 4))
        solid(c, D, (3, (12, 21), (21, 21), (24, 27), (9, 27))); c.rect(12, 21, 18, 21, C(D, 5)); c.rect(9, 27, 24, 27, C(D, 1))
        solid(c, D, (3, (9, 53), (24, 53), (22, 57), (11, 57))); c.rect(9, 53, 18, 53, C(D, 5)); c.rect(15, 58, 18, 60, C(D, 2))
    return c


def night_things():
    had = vault_things()
    out = {**common(O, Y), 'throne': had['throne'], 'gold_heap': had['gold_heap'], 'strongbox': MORE.strongbox(),
           'collar': collar(), 'sky': sky_floor(), 'ladder': ladder(), 'heap': great_heap(),
           'lamps_1': lamps_heap(((12, 6, 1, 1), (22, 5, 0, 0), (9, 14, 3, 2), (18, 15, 2, 3), (27, 14, 1, 4)), 36, 34, (1, 1)), 'lamps_2': lamps_heap(((17, 1, 0, 4), (10, 9, 2, 0), (23, 10, 3, 1), (15, 15, 1, 2), (26, 16, 0, 3)), 36, 34, (1, 1)),
           'shards_1': shards(1870), 'shards_2': shards(1874), 'wick': ([wick(k) for k in range(3)], {'foot': [2, 7], 'cells': [0, 0], 'lies': 'face'}),
           **held(None, lambda: near_one(0), lambda: near_one(1), lambda: near_one(0))}
    out['lamp'] = ([moon_lamp(k) for k in range(6)], dict(LAMP, flame=[9, 11]))
    out.update({'hung_%d' % (k + 1): on_hook(k) for k in range(6)})
    out.update({'drop_%d' % (k + 1): let_down(k) for k in range(6)})
    return out


def night_deep():
    """Nothing, and a long way down. What holds all of it up; and on every chain the country had, everybody's lamps, as far as there is anything."""
    s, g = Section(D), rng(1900)
    s.lay(s.yy >= 0, 0)
    piers = ((58, 34), (224, 42), (396, 30))
    for (x, w), (x2, w2) in zip(piers, piers[1:] + ((piers[0][0] + WIDE, piers[0][1]),)):
        half = (x2 - x - (w + w2) / 2) / 2.
        mid = x + w / 2. + half
        dx = near(s.xx - mid, WIDE)
        for y0 in (70, 262):
            dy = near(s.yy - y0, TALL)
            tall = half * .72
            over = (np.abs(dx) < half + 1) & (dy > -26) & (dy < tall) & ((dy < 0) | (np.hypot(dx / half, (dy - tall) / tall) > 1))
            s.lay(over, 1); s.lay(over & (np.hypot(dx / half, (dy - tall) / tall) < 1.06) & (dy >= 0), 2); s.lay((np.abs(dx) < half + 1) & (dy > -26) & (dy < -22), 2)
    for x, w in piers:
        off = near(s.xx - x, WIDE)
        s.lay(np.abs(off) < w / 2., 1); s.lay((off > -w / 2.) & (off < -w / 2. + 3), 2); s.lay((off > -w * .16) & (off < -w * .16 + 1.5), 0); s.lay((off > w * .2) & (off < w * .2 + 1.5), 0)
        for y0 in (70, 262):
            m = (np.abs(off) < w / 2. + 4) & (np.abs(near(s.yy - y0 - 2, TALL)) < 5)
            s.lay(m, 1); s.lay(m & (near(s.yy - y0 - 2, TALL) < -3), 2)
    s.under[:] = .8
    light = np.zeros((TALL, WIDE, 4))
    spots, tries = [], 0
    while len(spots) < 138 and tries < 9000:
        tries += 1
        n = len(spots)
        size = 2 if n < 16 else 1 if n < 52 else 0
        x, y = g.uniform(0, WIDE), g.uniform(0, TALL)
        if all(abs(float(near(np.array(x - q[0]), WIDE))) + abs(float(near(np.array(y - q[1]), TALL))) * .8 > (15, 24, 38)[max(size, q[2])] * (1 if size == q[2] else .7) for q in spots):
            spots.append((x, y, size))
    order = g.permutation(len(spots))
    for i, (x, y, size) in enumerate(spots):
        x, y = int(x), int(y)
        long = int(g.uniform(30, 60) * (size + 1.4))
        for k in range(long):  # its chain, a link and a gap, until one loses it
            t = (1, 2, 2)[size] - (k > long * .4) - (k > long * .8) * (size > 0)
            if t > 0 and (k % 4 < 3 or t == 1):
                yy_, xx_ = (y - k) % TALL, x % WIDE
                if s.c[yy_, xx_] // 8 == RAMP[D] and s.c[yy_, xx_] % 8 < 3:
                    s.c[yy_, xx_] = C(D, max(t, s.c[yy_, xx_] % 8 + 1)); s.under[yy_, xx_] = .62
        rows = ((('mn', 'gk'),), (('.n.', 'mmk', 'Ggk', 'ggk', 'mnk'),), (('..nn..', '..nn..', '.mmnk.', 'mmmnnk', '.Gggd.', '.Gggd.', '.gggd.', 'mmmnnk', '.kkkk.'),))[size][0]
        key_ = {'m': 4 - (size == 0), 'n': 3, 'k': 2, 'G': 5 if size else 3, 'g': 2, 'd': 1}
        w, h = len(rows[0]), len(rows)
        for j, line_ in enumerate(rows):
            for m, ch in enumerate(line_):
                if ch != '.':
                    yy_, xx_ = (y + j) % TALL, (x - w // 2 + m) % WIDE
                    s.c[yy_, xx_] = C(D, key_[ch]); s.under[yy_, xx_] = .5
        # and lit: what it adds to the dark
        wy = y + (1, 2.5, 5)[size]
        dd = np.hypot(near(s.xx - x + (.5 if size != 1 else 0), WIDE), near(s.yy - wy, TALL))
        add = np.zeros((TALL, WIDE, 3))
        for r, rgb in (((8, (9, 6, 1)), (5, (28, 20, 5)), (2.6, (80, 58, 18)), (1.3, (255, 210, 112))), ((13, (9, 6, 1)), (8.5, (30, 21, 6)), (4.4, (88, 64, 20)), (1.7, (255, 220, 128))), ((19, (9, 6, 1)), (12.5, (32, 23, 6)), (7, (84, 61, 20)), (2.7, (255, 226, 144))))[size]:
            add[dd < r] = rgb
        more = add.sum(2) > light[..., :3].sum(2)
        light[more, :3] = add[more]; light[more, 3] = 8 + 240 * (order[i] + 1) / len(spots)
    s.light = light.round().astype(np.uint8)
    return s


# A king's walls, his things, the rock behind them, and what his floor is strewn with.
KINGS = {'noon': (noon_rock, noon_things, noon_deep, ('broken_1', 'broken_2', 'crack_1', 'crack_2', 'crack_3')),
         'coin': (coin_rock, coin_things, coin_deep, ('crack_1', 'crack_2', 'crack_3', 'coins_2')),
         'wax': (wax_rock, wax_things, wax_deep, ('broken_1', 'crack_1', 'crack_2', 'crack_3')),
         'blade': (blade_rock, blade_things, blade_deep, ('broken_1', 'broken_2', 'crack_1', 'crack_2', 'crack_3')),
         'night': (night_rock, night_things, night_deep, ('crack_1', 'crack_2', 'crack_3'))}

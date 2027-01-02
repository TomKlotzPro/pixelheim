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


# A king's walls, his things, the rock behind them, and what his floor is strewn with.
KINGS = {'noon': (noon_rock, noon_things, noon_deep, ('broken_1', 'broken_2', 'crack_1', 'crack_2', 'crack_3'))}

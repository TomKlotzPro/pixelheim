"""Inside Maren's side of the village (assets/data/homes_maren.json): each room's shell and what only that room has.

python -B indoors_maren.py: draws them all again from nothing: indoors_maren.png, _lit.png and .json."""
import rooms
from masonry import grid_of
from rooms import GLASS_IN, boards, coping, lime, plate, skirting, stones, stud, threshold
from furniture import *

PAPER = {q: C('ivory', int(q)) for q in '01234'}


# ---- Maren's: low, crooked, and every letter the village ever had


def sheared(c, other, by):
    """Another cel laid on this one, each column (`by` an array as long as it is wide) or row (as it is high) moved."""
    ys, xs = np.nonzero(other.a)
    for y, x in zip(ys, xs):
        c.dot(x + (by[y] if len(by) == other.h else 0), y + (by[x] if len(by) == other.w else 0), other.c[y, x])


def maren_wall(c):
    """Lime over whatever was at hand, a plate gone down with the roof, posts that lean on each other; along its foot the green
    of the front door, what was left in the pot, put on by eye."""
    yy, xx = grid_of(c)
    lime(c, 4, 29, 131, 3, 1.1, 2)
    bare = Cel(c.w, c.h)
    stones(bare, 4, 31, 137, 2, 6, (7, 13))
    for x, y, rx, ry in ((9, 12, 13, 8), (77, 13, 8, 7)):     # the lime has let go: field stones, and its broken edge
        hole = np.hypot((xx - x) / rx, (yy - y) / ry) + (noise(c.h, c.w, 6, 5 + x, 4) - .5) * .8 < 1
        c.c = np.where(hole & (yy > 3), bare.c, c.c)
        c.fill(~hole & move(hole, 0, 1), 'plaster', 4); c.fill(hole & (~move(hole, 0, 1) | ~move(hole, 1, 0)) & (yy > 4), 'stone', 0)
    c.rect(0, 21, c.w - 1, 29, C('moss', 2))                                  # old boards on end, no two as wide
    c.fill((yy > 21) & (yy < 30) & (noise(c.h, c.w, 11, 143, 5) > .62), 'moss', 1)
    g, x = rng(147), 0
    while x < c.w:
        c.rect(x, 22, x, 29, C('moss', 0)); c.rect(x + 1, 22, x + 1, 29, C('moss', 3 - int(g.random() < .4)))
        if g.random() < .45:                                                  # bare wood where the broom goes
            a = x + int(g.integers(2, 4)); c.rect(a, 27, a + int(g.integers(1, 3)), 29, C('hide', 2)); c.dot(a, 26, C('hide', 2))
        x += int(g.integers(5, 9))
    c.rect(0, 20, c.w - 1, 21, C('moss', 3)); c.rect(0, 20, c.w - 1, 20, C('moss', 4)); c.rect(0, 22, c.w - 1, 22, C('moss', 0)); worn(c, 0, c.w - 1, 20, 149, 17)
    skirting(c)
    for x, lean, n in ((28, -2, 5), (150, -2, 7)):
        s = Cel(c.w, c.h)
        stud(s, x, 4, 31, 150 + n)
        sheared(c, s, np.round(np.linspace(-lean, lean, c.h) / 2).astype(int))
    s = Cel(c.w, c.h)
    plate(s, 155)
    s.c[7:] = -1
    sag = np.round(3.2 * np.sin(np.linspace(.12, 1, c.w) * np.pi)).astype(int)
    c.fill(yy < sag, 'ink', 0)
    sheared(c, s, sag)
    c.shade((yy > sag + 4) & (yy < sag + 7), -1)


def tomettes(c, seed, worn, across=12, deep=9):
    """Six-sided clay tiles laid by somebody in a hurry, waxed for fifty years; where feet go the red has worn off them."""
    yy, xx = grid_of(c)
    near, col, row = np.full(yy.shape, 9.), np.zeros(yy.shape, int), np.zeros(yy.shape, int)
    for j in range(c.h // deep + 3):
        for i in range(c.w // across + 3):
            dx, dy = np.abs(xx + 3 - i * across - j % 2 * across / 2), np.abs(yy + 4 - j * deep)
            d = np.maximum(2 * dx / across, dy * 1.5 / deep + dx / across)
            closer = d < near
            near, col, row = np.where(closer, d, near), np.where(closer, i, col), np.where(closer, j, row)
    g, tile = rng(seed), row * 64 + col
    joint = (tile != move(tile, 1, 0, -1)) | (tile != move(tile, 0, 1, -1))
    c.fill(yy >= 0, 'tread', 0)
    odd = int(tile[c.h // 2 + 9, c.w - 74])                                   # one from somebody else's kitchen
    for k in np.unique(tile):
        m = (tile == k) & ~joint
        if not m.any():
            continue
        trodden = worn[m].mean() + (g.random() - .5) * .34
        ramp, t = ('tread', 3) if trodden > .84 else ('tread', 2) if trodden > .5 else [('mould', 3), ('russet', 2), ('tread', 2), ('russet', 2), ('mould', 3)][int(g.integers(5))]
        if k == odd:
            ramp, t = 'ash', 2
        c.fill(m, ramp, t)
        if g.random() < .4:                                                   # its near edge has sunk, or it catches the light
            c.shade(m & move(joint, 1, 1) & (ramp != 'russet'), 1 if g.random() < .4 else -1)
        if g.random() < .09:                                                  # cracked across
            ys, xs = np.nonzero(m)
            x = int(xs.mean())
            for y in range(ys.min(), ys.max() + 1):
                x += int(g.choice([-1, 0, 1]))
                nudge(c, x, y, -1) if m[y, min(max(x, 0), c.w - 1)] else None


def hearth_maren(frame):
    """A small fire under a great deal of chimney, and the whole of it leans. Over it the mountain, and five going up; on the shelf the tin, with
    buttons in it. The kettle has been there since noon."""
    c, yy, xx, cx, y1 = piece(3, 1, 44)
    # the breast: limewash on stone, one shoulder, going up to the left
    left, right = 7 + (28 - yy) * .06, np.where(yy > 16, 43 - (28 - yy) * .25, 40 - (17 - yy) * .72)
    breast = (yy >= 2) & (yy <= 29) & (xx >= left) & (xx <= right)
    rock = Cel(c.w, c.h)
    rubble(rock, 2, 2, 47, y1, 171, 2, 6, (7, 12))
    c.fill(breast, P, 3); c.fill(breast & (noise(c.h, c.w, 13, 172, 8) > .6), P, 4)
    c.fill(breast & (xx > right - 5), 'ivory', 2); c.fill(breast & (xx > right - 2), 'ivory', 1); c.fill(breast & ~move(breast, 1, 0), P, 5)
    c.fill(breast & (np.hypot((xx - 27) / 15, (yy - 31) / 6) + (noise(c.h, c.w, 5, 173) - .5) * .6 < 1), 'ivory', 2)                    # smoke, over the shelf
    for x, y, rx, ry in ((38, 24, 7, 5), (13, 8, 6, 4)):
        m = breast & (np.hypot((xx - x) / rx, (yy - y) / ry) + (noise(c.h, c.w, 4, 174 + x) - .5) * .7 < 1)
        c.c = np.where(m, rock.c, c.c); c.fill(m & ~move(m, 0, 1), S, 0)
    c.rect(8, 1, 30, 5, C(S, 2)); c.rect(8, 1, 30, 1, C(S, 4)); c.rect(11, 3, 27, 5, INK); c.rect(8, 6, 31, 6, C(S, 0)); worn(c, 8, 30, 1, 4); c.rect(17, 1, 17, 2, C(S, 1)); c.rect(25, 1, 25, 2, C(S, 1))
    # the jambs, the arch, the mouth
    c.c = np.where((yy >= 33) & (yy <= y1) & (xx >= 4) & (xx <= 45), rock.c, c.c); c.shade((xx >= 43) & (yy > 32), -1)
    wash = (yy >= 33) & (yy < 50) & (xx >= 4) & (xx <= 45) & (noise(c.h, c.w, 8, 176) > .55)
    c.fill(wash, 'ivory', 2); c.fill(wash & (xx > 36), 'ivory', 1); c.fill(wash & ~move(wash, 0, -1), 'ivory', 1)
    r = np.hypot((xx - 24.5) / 10.5, (yy - 45) / 8.4)
    mouth = ((r < 1) & (yy <= 45)) | ((np.abs(xx - 24.5) <= 10) & (yy > 45) & (yy <= y1 - 3))
    arch = (np.hypot((xx - 24.5) / 14.6, (yy - 45) / 12.2) < 1) & (yy <= 45) & ~mouth | (np.abs(np.abs(xx - 24.5) - 12.2) < 2) & (yy > 45) & (yy <= y1 - 3)
    turn = np.degrees(np.arctan2(45 - yy, xx - 24.5))
    c.fill(arch, 'madder', 2); c.fill(arch & (xx < 19), 'madder', 3); c.fill(arch & (np.where(yy <= 45, np.abs((turn + 9) % 18 - 9) < 2.6, yy % 4 == 1)), 'madder', 0); c.fill(grow(mouth) & arch, 'madder', 1)
    c.fill(mouth, 'ink', 0)
    q = np.hypot((xx - 24.5) / 12, (yy - 57) / 16) + (noise(c.h, c.w, 4, 7) - .5) * .22
    for edge, t in ((1.0, 0), (.76, 1), (.5, 2)):
        m = mouth & (q < edge)
        c.fill(m, 'ember', t); c.glow = np.where(m, C('ember', t), c.glow)
    coals(c, 16, 33, 53, y1 - 3, frame, 5)
    fire(c, 24, 54, frame, .74, HEARTH)
    lay(c, lambda n: rod(n, [(17, 54), (32, 55.4)], 1.1, OAK, 1), line=(OAK, 0)); c.rect(20, 55, 27, 55, C('ember', 4)); c.rect(32, 54, 33, 55, C('hide', 4))
    c.rect(24, 37, 24, 38, C(IRON, 3)); c.rect(24, 39, 24, 40, C(IRON, 1))
    cu = {q: C('copper', int(q)) for q in '12345'}
    lay(c, lambda n: n.map(17, 39, ['....2..3.....', '...2....2....', '...2....2....', '....3543...3.', '..354443322..', '.35443332221.', '.3443333222..', '.2433322221..', '..22222211...'], cu), line=('ink', 0))
    for x in range(20, 27):
        c.c[47, x], c.glow[47, x] = C('ember', 4), C('ember', 5)
    c.rect(2, y1 - 2, 47, y1, C(S, 2)); c.rect(2, y1 - 2, 47, y1 - 2, C(S, 4)); c.rect(2, y1, 47, y1, C(S, 0)); worn(c, 2, 47, y1 - 2, 8); c.rect(16, y1 - 2, 33, y1 - 2, C('ash', 4))
    for x in (15, 34):
        c.rect(x, y1 - 1, x, y1, C(S, 1))
    # the shelf: one plank, not level
    for x in range(2, 48):
        y = 29 + (x > 17) + (x > 36)
        for i, t in enumerate((4, 3, 2, 1, 0)):
            c.dot(x, y + i, C(T, t))
    for x in (5, 41):
        c.map(x, 33 + (x > 9), ['332', '321', '21.', '1..'] if x > 9 else ['332', '321', '.21', '..1'], {q: C(T, int(q)) for q in '123'})
    # the mountain, and five of them going up it, no bigger than that
    lay(c, lambda n: (n.rect(12, 8, 30, 20, C(OAK, 2)), n.rect(12, 8, 30, 8, C(OAK, 4)), n.rect(30, 9, 30, 20, C(OAK, 1)), n.rect(12, 20, 30, 20, C(OAK, 1)),
                      n.map(14, 10, ['ssssssswssssSSS', 'sssssswwwsssssS', 'ssssswwmmssssss', 'sssswmmmnnswsss', 'sSswmmmnnnmmnss', 'sswmmmnnnmmmnns', 'ggmmmnnnmmmnnnn', 'ggggfgfgfgfgfgg', 'GGGGoGoGoGoGoGG'],
                            {'s': C('ivory', 3), 'S': C('ivory', 4), 'w': C(P, 5), 'm': C('slate', 3), 'n': C('slate', 2), 'g': C('moss', 3), 'G': C('moss', 2), 'f': C('tan', 3), 'o': C('wine', 1)})), line=('ivory', 1))
    f = candle(c, 4, 27, 5, frame); c.map(3, 28, ['9887'], K)
    lay(c, lambda n: n.map(12, 21, ['.....4332..', '....43321..', '433w3g3b32.', '3222222221.', '3343343321.', '2332332221.', '1111111111.'], {**{q: C('slate', int(q)) for q in '1234'}, 'w': C('wine', 3), 'g': C('gilt', 3), 'b': C(P, 4)}), line=('ivory', 0))
    lay(c, lambda n: n.map(33, 17, ['..o..o..', '.o.o.oo.', 'o..k.k.o', '.o.kk.o.', '...k.k..', '..tttt..', '.tTttss.', '..tttss.', '..ttts..', '..tttt..'], {'o': C('pale', 4), 'k': C('khaki', 1), 't': C('tan', 1), 'T': C('tan', 3), 's': C('tan', 0)}), line=('ivory', 0))
    return c, f


def hearthstone():
    """It has been up once. It has gone back nearly where it was."""
    c, yy, xx = canvas(50, 20)
    pit = poly(c.h, c.w, [(3, 3), (47, 3), (47, 17), (3, 17)])
    c.fill(pit, 'soil', 0); c.fill(pit & (yy < 5), 'ink', 0)
    slab = poly(c.h, c.w, [(3, 5), (44, 2), (46, 11), (5, 15)])
    c.fill(move(slab, 0, 2) & (yy < 19), S, 0); c.fill(move(slab, 0, 1), S, 1)
    c.fill(slab, 'ash', 3); c.fill(slab & (noise(c.h, c.w, 12, 181, 5) > .58), 'ash', 2)
    c.fill(slab & ~move(slab, 0, 1), 'ash', 5); c.fill(slab & ~move(slab, 1, 0), 'ash', 4); c.fill(slab & ~move(slab, 0, -1), 'ash', 2)
    c.line(30, 3, 27, 8, C('ash', 1)); c.line(27, 8, 29, 13, C('ash', 1))                                                              # it cracked as it came up
    for x, y in ((39, 11), (41, 12), (43, 11)):                               # where the iron went in
        c.line(x, y, x + 2, y + 2, C('ash', 5)); c.dot(x + 1, y + 2, C('ash', 1))
    for x, y in ((3, 17), (6, 18), (36, 17), (44, 17), (47, 16)):             # earth nobody has swept
        c.rect(x, y, x + 1, y, C('soil', 2))
    return done(c, 25, cells=[3, 1], flat=True)


# a square from every house: (ramp, tone, how it is woven)
SQUARES = {'m': ('madder', 2, ''), 'w': ('woad', 2, '|'), 'g': ('moss', 3, ''), 'p': ('pale', 3, '.'), 'v': ('wine', 1, '-'), 't': ('tar', 3, ''), 'h': ('hide', 4, '|'), 'i': ('ivory', 3, '.'),
           'r': ('rust', 3, ''), 'k': ('khaki', 3, '-'), 'l': ('lilac', 1, ''), 's': ('slate', 2, '.'), 'b': ('soot', 1, ''), 'c': ('cinder', 2, '')}
QUILT = ['mitkwr', 'gwphvi', 'sivbkm', 'hrcbti', 'tkmiwg']


def quilt(c, x0, y0, w, h, rows):
    """Those squares, `w` x `h` each, a thread of dark between them."""
    for j, row in enumerate(rows):
        for i, q in enumerate(row):
            ramp, t, how = SQUARES[q]
            x, y = x0 + i * w, y0 + j * h
            c.rect(x, y, x + w - 1, y + h - 1, C(ramp, t)); c.rect(x, y, x + w - 2, y, C(ramp, t + 1))
            if how == '|':
                c.rect(x + 1, y, x + 1, y + h - 1, C(ramp, t + 1 if t < 3 else t - 1)); c.rect(x + 3, y, x + 3, y + h - 1, C(ramp, t + 1 if t < 3 else t - 1)) if w > 4 else None
            if how == '-':
                c.rect(x, y + 1, x + w - 1, y + 1, C(ramp, t + 1)); c.rect(x, y + 3, x + w - 1, y + 3, C(ramp, t + 1)) if h > 4 else None
            if how == '.':
                c.dot(x + 1, y + 1, C(ramp, t - 1)); c.dot(x + w - 2, y + h - 2, C(ramp, t - 1))
            c.rect(x + w - 1, y, x + w - 1, y + h - 1, C(ramp, t - 1)); c.rect(x, y + h - 1, x + w - 1, y + h - 1, C(ramp, t - 1))


def bed_quilt():
    """A bed for two that one person has slept in for a long time, on her own side."""
    c, yy, xx, cx, y1 = piece(2, 2, 12)
    slats(c, 4, 5, 29, 16, 191, T, 2, (4, 6)); c.rect(3, 3, 30, 5, C(T, 3)); c.rect(3, 3, 30, 3, C(T, 4)); c.rect(3, 6, 30, 6, C(T, 0)); worn(c, 3, 30, 3, 5, 7)
    c.map(12, 8, ['..3...3..', '.343.343.', '3.4.3.4.3', '...343...', '....3....'], {'3': C(T, 3), '4': C(T, 4)})                         # a sprig, cut with a kitchen knife
    for x in (2, 29):
        leg(c, x, 4, y1, 3, T, 3); c.map(x - 1, 0, ['.54..', '5443.', '.32..'] if x == 2 else ['.....', '.543.', '.432.'], {q: C(T, int(q)) for q in '2345'})
    c.rect(4, 17, 29, 40, C(T, 0))
    for x0, x1, slept in ((4, 16, True), (18, 30, False)):                    # her pillow, and one that nobody has dented
        y0 = 13 if slept else 11
        c.rect(x0 + 1, y0, x1 - 1, 18, C(P, 4)); c.rect(x0, y0 + 1, x1, 17, C(P, 4)); c.rect(x0 + 1, 18, x1 - 1, 18, C('ivory', 1)); c.rect(x1, y0 + 2, x1, 17, C('ivory', 2)); c.rect(x0 + 1, 17, x1 - 1, 17, C(P, 3)); c.rect(x0 + 1, y0, x1 - 3, y0, C(P, 5))
        if slept:
            c.rect(x0 + 3, 14, x1 - 3, 14, C(P, 3)); c.rect(x0 + 2, 15, x1 - 2, 15, C('ivory', 2)); c.rect(x0 + 3, 16, x1 - 3, 16, C(P, 3))
        else:
            c.rect(x0 + 2, 12, x1 - 4, 13, C(P, 5)); c.rect(x1 - 2, 13, x1 - 1, 16, C(P, 3))
    c.rect(4, 19, 30, 21, C(P, 4)); c.rect(4, 21, 30, 21, C('ivory', 1)); c.rect(4, 19, 18, 19, C(P, 5))
    quilt(c, 2, 22, 5, 4, [r for r in QUILT[:4]])
    m = (xx >= 2) & (xx <= 31) & (yy >= 22) & (yy <= 37)
    c.shade(m & (xx > 29), -1); c.shade(m & (np.abs(xx - 23 + (yy - 22) * .3) < 1), -1)
    quilt(c, 2, 38, 5, 4, [QUILT[4]]); c.shade((yy > 38) & (yy < 42) & (xx >= 2) & (xx <= 31), -1); c.rect(2, 38, 31, 38, C('ivory', 3)); c.rect(2, 42, 31, 42, C('ivory', 1))
    for x in range(4, 31, 5):
        c.dot(x, 42, C('ivory', 2))
    for x in (3, 28):
        c.rect(x, 43, x + 2, y1, C(T, 1))
    return stand(c, 2, 2)


def covers_wide(bed, mid, chin, y1, half=7.5, under=(P, 4)):
    """What goes over whoever sleeps at the column `mid` of a wide `bed`, on its own canvas: the bed open, then its covers drawn up round one body, twice,
    a breath apart (furniture.bedclothes, for a narrow one)."""
    cel, facts = bed
    yy, xx = grid_of(cel)
    side = (xx - mid) / half
    lane = (np.abs(side) <= 1.15) & (yy > chin - 1) & (yy <= y1)
    thrown = Cel(cel.w, cel.h)
    thrown.fill(lane, *under); thrown.shade(lane & (np.abs(xx - mid + 2 - (yy - chin) * .3) < 2), -1); thrown.shade(lane & (side > 1), -1)
    heap = lane & (yy >= y1 - 3)
    thrown.c = np.where(heap, cel.c, thrown.c); thrown.shade(heap & (yy == y1 - 3), 1)
    out = [thrown]
    for breath in (0, 1):
        c = Cel(cel.w, cel.h)
        rise = np.round((2.4 + breath * (yy < chin + 8)) * np.clip(1 - side ** 2 * 1.02, 0, 1)).astype(int)
        top_ = chin + 3 - rise
        m = (np.abs(side) < 1.2) & (yy >= top_) & (yy <= y1)
        c.c = np.where(m, cel.c[np.clip(yy + rise, chin + 3, y1), xx], -1)
        c.fill(m & (yy < top_ + 2), *under); c.fill(m & (yy < top_ + 2) & (side > .5), under[0], under[1] - 1); c.fill(m & (yy == top_ + 2), 'ivory', 1)
        c.shade(m & (yy > top_ + 2) & (side > -.8) & (side < -.4), 1); c.shade(m & (yy > top_ + 2) & (side > .5) & (side < 1), -1); c.shade(m & (np.abs(side - .05) < .09) & (yy > chin + 8), -1)
        out.append(c)
    return out, dict(facts, chin=[mid, chin], inside=[int(mid - half), int(mid + half), y1])


def tub_chair(looks_left, t):
    """A tub of a chair by the fire: round back, a roll for each arm, turned feet. `t`: how much of its green is left."""
    c, yy, xx, cx, y1 = piece(1, 1, 16, 6)
    f = (lambda x: x) if looks_left else (lambda x: 29 - x)
    at = lambda pts: poly(c.h, c.w, [(f(x), y) for x, y in pts])
    for x in (f(6), f(23)):
        c.rect(x, y1 - 3, x + 1, y1, C(T, 2)); c.rect(x, y1 - 3, x, y1, C(T, 3)); c.dot(x, y1, C(T, 1))
    back = at([(15, 5), (17, 2), (22, 2), (26, 6), (26, 27), (14, 27)])
    solid(c, back, 'moss', t, 1)
    hollow = at([(12, 8), (15, 4), (17, 4), (17, 18), (12, 19)])
    c.fill(hollow, 'moss', t - 1); c.fill(hollow & ~move(hollow, 0, 1), 'moss', t + 1)
    seat = at([(5, 18), (13, 17), (16, 21), (5, 22)])
    c.fill(seat, 'moss', t - 1)
    front = at([(4, 21), (25, 21), (25, 28), (5, 28)])
    solid(c, front, 'moss', t - 1, 1); c.fill(front & (yy > 26), 'moss', t - 2)
    roll = at([(6, 17), (8, 15), (23, 15), (25, 17), (25, 20), (6, 20)]) | ellipse(c.h, c.w, f(7), 18, 3, 3.4)
    c.fill(roll, 'moss', t); c.fill(roll & (yy < 17), 'moss', t + 1); c.fill(roll & (yy > 19), 'moss', t - 1)
    c.fill(ellipse(c.h, c.w, f(7), 18.2, 1.6, 1.8), 'moss', t - 1); c.dot(f(7), 18, C('gilt', 2))
    c.rect(min(f(9), f(25)), 21, max(f(9), f(25)), 21, C('moss', t - 2))
    for x in range(6, 25, 3):
        c.dot(f(x), 27, C('gilt', 1))
    return c, yy, xx, y1, f


def chair_hers():
    """It has her shape. Her shawl is on its back, a sock for somebody on its arm."""
    c, yy, xx, y1, f = tub_chair(True, 3)
    c.fill(ellipse(c.h, c.w, 9, 19, 4.4, 1.6) & (xx < 13), 'moss', 1)         # fifty years of evenings
    for x, y in ((17, 23), (21, 24)):
        c.rect(x, y, x + 3, y + 2, C('hide', 3)); c.rect(x, y, x + 3, y, C('hide', 4))
    shawl = poly(c.h, c.w, [(16, 3), (18, 1), (23, 1), (27, 6), (27, 13), (25, 16), (23, 10), (19, 7), (16, 10)])
    lay(c, lambda n: (n.fill(shawl, 'shroud', 3), n.fill(shawl & (xx + yy > 34), 'shroud', 2), n.fill(shawl & ~move(shawl, 0, 1), 'shroud', 4), n.fill(shawl & (np.abs(xx - yy * .5 - 19.5) < .6) & (yy > 3), 'shroud', 2)), line=('moss', 0))
    for x, y in ((27, 14), (25, 17), (23, 11), (16, 11)):
        c.rect(x, y, x, y + 1, C('shroud', 3))
    lay(c, lambda n: (n.line(10, 12, 17, 9, C('ash', 5)), n.line(9, 10, 16, 8, C('ash', 4)), n.map(7, 10, ['.332.', '34332', '43322', '33221', '.221.'], {q: C('madder', int(q)) for q in '1234'})), line=('moss', 0))   # wool, two needles
    c.line(8, 15, 7, 22, C('madder', 3)); c.line(7, 22, 10, 26, C('madder', 2))
    return stand(c, 1, 1)


def chair_other():
    """Its fellow. The lace is straight, the cushion plump."""
    c, yy, xx, y1, f = tub_chair(False, 2)
    lace = poly(c.h, c.w, [(4, 4), (7, 2), (12, 2), (14, 4), (14, 10), (4, 10)])
    lay(c, lambda n: (n.fill(lace, P, 4), n.fill(lace & (yy == 8), 'ivory', 2), n.fill(lace & (xx > 12), P, 3), n.fill(lace & (yy == 10) & (xx % 3 == 0), 'moss', 1)), line=('moss', 0))
    lay(c, lambda n: n.map(14, 8, ['....43...', '..44333..', '.4433332.', '443333332', '4333w3332', '.33333322', '.3333322.', '..33222..', '...22....'], {**{q: C('madder', int(q)) for q in '1234'}, 'w': C('gilt', 2)}), line=('moss', 0))
    return stand(c, 1, 1)


BOXES = [(2, 'timber'), (13, 'hide'), (23, 'cocoa'), (36, 'oak'), (48, 'timber'), (62, '')]    # the cupboards it was put together from: where each begins
RIBBONS = [('wine', 2), ('woad', 2), ('moss', 2), ('gilt', 2), ('madder', 3), ('tar', 3)]


def bundle(c, x0, x1, y, high, how, ribbon, g, old):
    """A year of letters in its hole, standing on row `y`: flat ones one on the other, or filed on their edges, tied up."""
    t = 2 if old else 3
    if how == 'flat':
        for k in range(high):
            a, b = x0 + int(g.integers(0, 2)), x1 - int(g.integers(0, 2))
            c.rect(a, y - k, b, y - k, C('ivory', t - k % 2 - (g.random() < .15))); c.dot(b, y - k, C('ivory', max(0, t - 2)))
        c.rect(x0, y - high + 1, x1 - 1, y - high + 1, C('ivory', t + 1))
        x = (x0 + x1) // 2
        c.rect(x, y - high + 1, x, y, C(*ribbon)); c.dot(x, y - high + 1, C(ribbon[0], ribbon[1] + 1)); c.dot(x - 1, y - high, C(*ribbon)); c.dot(x + 1, y - high, C(ribbon[0], ribbon[1] + 1))
        return
    for x in range(x0, x1 + 1):
        h = high - int(g.choice([0, 0, 1]))
        c.rect(x, y - h + 1, x, y, C('ivory', t - (x - x0) % 2 - (x > x1 - 2))); c.dot(x, y - h + 1, C('ivory', t + 1 - (x > x1 - 2)))
    c.rect(x0, y - high // 2, x1, y - high // 2, C(*ribbon)); c.dot((x0 + x1) // 2, y - high // 2 - 1, C(ribbon[0], ribbon[1] + 1)); c.dot(x0, y - high // 2, C(ribbon[0], ribbon[1] + 1))


HOLES = [  # a row a shelf, a letter a hole: flat, filed, rolled, one letter alone, none; the last years are the fullest
    'feflf', 'ffeRf', 'eflfe', 'f1efE']


def letters_wall():
    """Fifty years of the village's post, a hole a year. The drawer is what she hasn't answered yet."""
    c, yy, xx, cx, y1 = piece(4, 1, 34)
    g = rng(201)
    c.rect(2, 4, 63, y1 - 2, C(OAK, 1))
    shelves = (12, 19, 26, 33)
    for (x0, ramp), (x1, _) in zip(BOXES, BOXES[1:]):
        c.rect(x0, 4, x1 + 1, 34, C(ramp, 2))
        for k, y in enumerate(shelves):
            up = 6 if k == 0 else 5
            c.rect(x0 + 2, y - up, x1 - 1, y - 1, C('ink', 0)); c.rect(x0 + 2, y - 2, x1 - 1, y - 1, C(ramp, 0))
            c.rect(x0 + 1, y, x1, y, C(ramp, 4 if ramp != 'cocoa' else 3)); c.rect(x0 + 1, y + 1, x1, y + 1, C(ramp, 2)) if y < 33 else None
        c.rect(x0, 4, x0, 34, C(ramp, 4)); c.rect(x0 + 1, 4, x0 + 1, 34, C(ramp, 2)); c.rect(x1 - 1, 5, x1 - 1, 33, C(ramp, 1))
    c.rect(62, 4, 62, 34, C(T, 2)); c.rect(63, 4, 63, 34, C(T, 0))
    for k, y in enumerate(shelves):
        for i, how in enumerate(HOLES[k]):
            x0, x1 = BOXES[i][0] + 3, BOXES[i + 1][0] - 2
            old, tie = i + k * 2 < 4, RIBBONS[int(g.integers(len(RIBBONS)))]
            if how == 'f':
                bundle(c, x0, x1, y - 1, 5 if k == 0 or g.random() < .7 else 4, 'flat', tie, g, old)
            elif how in 'eE':
                bundle(c, x0, x1 - (how == 'e'), y - 1, 5, 'edge', tie, g, old)
            elif how == 'l':
                bundle(c, x0, (x0 + x1) // 2 - 1, y - 1, 4, 'edge', tie, g, old); c.line(x1 - 1, y - 1, x1 - 3, y - 5, C('ivory', 3)); c.line(x1, y - 1, x1 - 2, y - 5, C('ivory', 1))
            elif how == '1':                                                  # the year of the fire: one, and its corner is brown
                c.map(x0 + 1, y - 3, ['3332.', '32221', '22210'], {**PAPER, '0': C('soot', 1), '1': C('hide', 1)})
            elif how == 'R':
                for a, b in ((x0, y - 3), (x0 + 4, y - 3), (x0 + 2, y - 5)):
                    c.map(a, b, ['.33.', '3h22', '.22.'], {**PAPER, 'h': C('hide', 1)})
    for x, y in ((57, 27), (53, 22)):                                         # those that would not go in
        lay(c, lambda n: n.map(x, y, ['44443', '4r332', '33322'], {**PAPER, 'r': C('wine', 2)}), line=(OAK, 0))
    c.rect(1, 2, 64, 4, C(OAK, 3)); c.rect(1, 2, 64, 2, C(OAK, 4)); c.rect(1, 4, 64, 4, C(OAK, 1)); worn(c, 1, 64, 2, 9, 12)
    # the drawers
    c.rect(2, 34, 63, 34, C(OAK, 3)); c.rect(2, 35, 63, y1 - 2, C(OAK, 1))
    for a, b in ((4, 21), (44, 61)):
        c.rect(a, 36, b, 45, C(OAK, 2)); c.rect(a, 36, b, 36, C(OAK, 4)); c.rect(a, 36, a, 45, C(OAK, 3)); c.rect(b, 37, b, 45, C(OAK, 0)); c.rect(a, 45, b, 45, C(OAK, 0)); strokes(c, a + 1, 38, b - 1, 43, a, 22, (5, 12), .2)
        c.map((a + b) // 2 - 2, 40, ['98887', '.7.7.'], K)
    c.rect(23, 36, 42, 46, C('ink', 0))
    heap = (yy >= 34) & (yy <= 41) & (np.abs(xx - 33) <= 9.5 - np.clip(37 - yy, 0, 9) * 1.4)
    lay(c, lambda n: n.fill(heap, 'ivory', 2), line=(OAK, 0))
    for x, y, rows in ((25, 37, ['4443.', '34332', '.3322']), (30, 35, ['.4443', '43r32', '3322.']), (35, 36, ['44443', '43332', '33322']), (39, 38, ['.443', '4332', '332.']), (33, 39, ['444443', '4333r2', '333222']), (27, 40, ['44444', '33332'])):
        lay(c, lambda n: n.map(x, y, rows, {**PAPER, 'r': C('wine', 2)}), line=('ivory', 1))
    c.rect(22, 42, 43, 49, C(OAK, 3)); c.rect(22, 42, 43, 42, C(OAK, 4)); c.rect(22, 42, 22, 49, C(OAK, 4)); c.rect(43, 43, 43, 49, C(OAK, 0)); c.rect(22, 49, 43, 49, C(OAK, 0)); strokes(c, 23, 44, 42, 48, 77, 24, (5, 12), .2)
    c.map(31, 45, ['988887', '.7..7.'], K)
    c.rect(2, y1 - 1, 21, y1, C(OAK, 0)); c.rect(44, y1 - 1, 63, y1, C(OAK, 0))
    for x in (3, 60):
        c.rect(x, y1 - 1, x + 2, y1, C(OAK, 2))
    return stand(c, 4, 1)


def table_letter(frame):
    """The page begun, the pen across it, her other spectacles; the tea has gone cold twice."""
    c, yy, xx, cx, y1 = piece(2, 1, 11)
    c.rect(5, 19, 28, 21, C(T, 0))
    for x in (4, 27):
        leg(c, x, 18, y1, 3, T, 2)
    c.rect(5, y1 - 4, 28, y1 - 3, C(T, 1))
    top(c, 2, 8, 31, 16, 211, 2, T, 3, (12,))
    page = poly(c.h, c.w, [(10, 9), (20, 8), (21, 15), (11, 16)])
    lay(c, lambda n: (n.fill(page, 'ivory', 4), n.fill(page & (xx > 18), 'ivory', 3)), line=(T, 1))
    for y, n in ((10, 5), (12, 3)):
        c.rect(12, y, 12 + n, y, C('hide', 1))
    lay(c, lambda n: n.map(22, 8, ['.ww.', 'wwvv', 'wvvu', '.vu.'], K), line=(T, 0)); c.line(24, 8, 28, 1, C('ivory', 3)); c.line(25, 7, 29, 1, C('ivory', 4)); c.dot(24, 8, INK)
    lay(c, lambda n: n.map(24, 13, ['.99..99.', '9.89.9.8', '.88..88.'], K), line=(T, 1))
    c.rect(4, 12, 8, 13, C('gilt', 1)); c.rect(4, 12, 7, 12, C('gilt', 3)); f = candle(c, 6, 11, 5, frame)
    return c, f


def window_maren():
    """Wide, low, and as crooked as the rest; one pane is an envelope. The geranium does what it likes."""
    c = Cel(34, 34)
    c.rect(2, 6, 31, 22, C(T, 3)); c.rect(2, 6, 31, 6, C(T, 4)); c.rect(2, 6, 2, 22, C(T, 4)); c.rect(31, 7, 31, 22, C(T, 1)); c.rect(4, 8, 29, 20, C(OAK, 0))
    rows = ['aaabbbabc', 'abbbbcbbc', 'gbbcbbccg', 'GggcGgggG']
    glass = {**GLASS_IN, 'g': (C('mire', 4), C('blue', 0)), 'G': (C('mire', 3), C('ink', 2))}
    for j, row in enumerate(rows):
        for i, q in enumerate(row):
            for dy in range(3):
                for dx in range(2 + (i % 3 < 2)):
                    c.map(5 + i // 3 * 9 + (i % 3) * 3 - (i % 3 > 1) * 0 + dx, 9 + j * 3 + dy, [q], glass)
    for x in (12, 13, 21, 22):
        c.rect(x, 8, x, 20, C(T, 3 if x % 9 == 3 else 1))
    for x in (5, 14, 23):
        c.rect(x, 14, x + 6 + (x > 5), 14, C('soot', 2)); c.rect(x + 3, 9, x + 3, 20, C('soot', 2))
    c.map(24, 9, ['44', '43'], PAPER)
    lay(c, lambda n: n.map(27, 9, ['444', '4w3', '433', '332', '332'], {**PAPER, 'w': C('wine', 2)}), line=('ivory', 0))
    c.rect(1, 21, 32, 22, C(T, 3)); c.rect(1, 21, 32, 21, C(T, 5)); c.rect(2, 23, 31, 23, C(T, 0)); worn(c, 1, 32, 21, 4, 6)
    bloom = {'m': C('moss', 2), 'M': C('moss', 3), 'n': C('moss', 1), 'p': C('madder', 3), 'P': C('madder', 4), 'r': C('tan', 2), 'R': C('tan', 3), 'q': C('tan', 1)}
    lay(c, lambda n: n.map(4, 9, ['..Pp.....', '.pPpp.Pp.', '..pp.Pppp', '.m.m..pp.', 'MmMmnMm..', 'mMmmMmn..', '.mnmmn...', '.RrrrrqM.', '..Rrrq.m.', '..Rrrq.n.', '..rrqq...'], bloom), line=('soot', 1))
    return (lambda cels, facts: (cels, dict(facts, panes=[7, 11, 24, 12])))(*stand(c, 2, 0, hung=True))


def slate_lights():
    """A stroke a night for every light she can see from the window. It begins with one."""
    c = Cel(18, 34)
    c.rect(2, 7, 14, 20, C(T, 3)); c.rect(2, 7, 14, 7, C(T, 4)); c.rect(14, 8, 14, 20, C(T, 1)); c.rect(2, 20, 14, 20, C(T, 1)); c.rect(4, 9, 12, 18, C('slate', 0)); c.rect(4, 9, 12, 9, C('ink', 0))
    w, v = C(P, 5), C(P, 2)
    c.rect(5, 10, 5, 11, w)
    for y, n in ((13, 3), (16, 4)):
        for i in range(n):
            c.rect(5 + i * 2, y, 5 + i * 2, y + 1, w if i % 3 else v)
    c.line(8, 5, 5, 7, C('hide', 3)); c.line(8, 5, 11, 7, C('hide', 3)); c.dot(8, 4, C(IRON, 4))
    c.line(14, 20, 15, 24, C('hide', 3)); c.rect(15, 24, 15, 26, C(P, 4))
    return hang(c, 1)


def birch_pot():
    """The one on the roof has a child. It has been brought in for the winter, whatever the season."""
    c, yy, xx, cx, y1 = piece(1, 1, 20, 4)
    for x, y, rows in ((6, 1, ['..55.', '.5444', '54443', '.4.33']), (13, 4, ['.55..', '5444.', '44433', '.3.32']), (2, 8, ['..54.', '.5443', '54433', '.4.3.']), (13, 11, ['.54.', '5443', '.433']), (5, 14, ['.54', '443', '.3.'])):
        c.map(x, y, rows, {q: C('leaf', int(q)) for q in '2345'})
    for y in range(3, 24):                                                    # a white stem that hasn't made up its mind
        x = 10 + (y > 9) + (y > 17)
        c.dot(x, y, C(P, 5)); c.dot(x + 1, y, C(P, 2)) if y > 8 else None
    for x, y, a, b in ((9, 8, 7, 6), (12, 9, 14, 7), (10, 13, 6, 11), (13, 15, 14, 13), (10, 18, 7, 16)):
        c.line(x, y, a, b, C(P, 3))
    for x, y in ((11, 11), (11, 15), (12, 20)):
        c.dot(x, y, INK)
    c.rect(6, 24, 16, y1, C('tan', 2)); c.rect(5, 23, 17, 25, C('tan', 2)); c.rect(5, 23, 17, 23, C('tan', 3)); c.rect(7, 23, 15, 23, C('soil', 1)); c.rect(6, 26, 16, 26, C('tan', 0)); c.rect(14, 27, 16, y1, C('tan', 1)); c.rect(6, 27, 6, y1, C('tan', 3))
    c.line(9, 28, 12, y1 - 3, C('tan', 0)); c.line(12, y1 - 3, 11, y1, C('tan', 0)); c.map(8, 29, ['c..', '.c.'], {'c': C(IRON, 3)})   # cracked, riveted
    c.dot(6, y1, -1); c.dot(16, y1, -1)
    return stand(c, 1, 1)


def rug_rag():
    """Everything the village ever wore out, plaited, and wound round and round from the middle."""
    c, yy, xx = canvas(80, 38)
    cx, cy, half = 39.5, 18.5, 22
    q = np.hypot(np.maximum(0, np.abs(xx - cx) - half), yy - cy) + (noise(c.h, c.w, 15, 241) - .5) * 1.1
    out = np.maximum(0, np.abs(xx - cx) - half)
    along = np.where(out == 0, xx, np.round(np.arctan2(yy - cy, out) * np.maximum(q, 1)).astype(int))
    for k, (ramp, t) in enumerate([('hide', 2), ('wine', 1), ('hide', 2), ('tar', 2), ('tar', 1), ('hide', 2), ('moss', 1), ('wine', 1)]):
        m = (q >= k * 2.2) & (q < k * 2.2 + 2.2)
        c.fill(m, ramp, t); c.fill(m & ((along + k * 2) % 6 < 2) & (q < k * 2.2 + 1.2), ramp, t + 1); c.fill(m & (q >= k * 2.2 + 1.7), ramp, max(0, t - 1))
    return done(c, 40, cells=[5, 2], flat=True)


def dresser_maren():
    """The green of the door again: there was half a pot. Plates enough for a wedding, and one bowl that is used."""
    c, yy, xx, cx, y1 = piece(2, 1, 17)
    c.rect(2, 3, 31, 18, C('moss', 2)); c.rect(4, 5, 29, 17, C('ink', 2)); c.rect(4, 5, 29, 6, C('ink', 0)); c.rect(2, 3, 2, 18, C('moss', 3)); c.rect(31, 3, 31, 18, C('moss', 0)); c.rect(3, 4, 30, 4, C('moss', 0))
    c.rect(1, 1, 32, 3, C(T, 3)); c.rect(1, 1, 32, 1, C(T, 4)); c.rect(1, 3, 32, 3, C(T, 1)); worn(c, 1, 32, 1, 3, 8)
    dish = {**{q: C('ash', int(q)) for q in '2345'}, 'w': C('woad', 2), 'v': C('woad', 1)}
    for x, y, rows in ((5, 5, ['.555.', '5www4', '5w4w4', '5www3', '.443.']), (12, 5, ['.555.', '5w5w4', '555w4', '5w4w3', '.443.']), (19, 5, ['.555.', '5www4', '5w4w4', '5www3', '.443.'])):
        c.map(x, y, rows, dish)
    c.map(25, 6, ['.33.', '3443', '4332', '.32.'], {q: C('tan', int(q)) for q in '234'})
    c.rect(4, 10, 29, 10, C(T, 4)); c.rect(4, 11, 29, 11, C(T, 1))
    for x in (6, 11):                                                         # bowls, one in the other
        c.map(x, 13, ['55554', '4w4w3', '55543', '.332.'], dish)
    c.map(17, 12, ['..54.', '.4433', '4w33.3', '4w332', '.332.'], dish); lay(c, lambda n: n.map(23, 13, ['.3443.', '344332', '433322', '222221'], CRUST), line=('ink', 0))
    top(c, 1, 17, 32, 19, 251, 1, T, 3)
    c.rect(2, 21, 31, y1, C('moss', 1))
    for a, b in ((3, 15), (18, 30)):
        c.rect(a, 22, b, y1 - 3, C('moss', 2)); c.rect(a, 22, b, 22, C('moss', 3)); c.rect(a, 22, a, y1 - 3, C('moss', 3)); c.rect(b, 23, b, y1 - 3, C('moss', 0)); c.rect(a + 2, 24, b - 2, y1 - 5, C('moss', 1)); c.rect(a + 3, 25, b - 2, y1 - 5, C('moss', 2))
    c.rect(14, 25, 14, 26, C('gilt', 2)); c.rect(19, 25, 19, 26, C('gilt', 2))
    for x, y in ((11, y1 - 4), (21, 22), (28, y1 - 3), (4, y1 - 5)):          # where knees and buckets have been
        c.rect(x, y, x + 2, y + 1, C('hide', 2))
    c.rect(2, y1 - 1, 31, y1, C('moss', 0)); c.rect(2, y1 - 1, 4, y1, C('moss', 1)); c.rect(29, y1 - 1, 31, y1, C('moss', 1))
    return stand(c, 2, 1)


def basket_squares():
    """Squares cut and hemmed for the houses that aren't built yet."""
    c, yy, xx, cx, y1 = piece(1, 1, 3)
    c.map(2, 1, ['...mmm....ww..', '..mmmMggwwwww.', '.pmmMggggwwwpp', 'pppMvvggggpppp', 'ppvvvvvggiiipp', '.vvvvvvviiiii.'], {'m': C('madder', 2), 'M': C('madder', 1), 'w': C('woad', 2), 'g': C('moss', 3), 'p': C('pale', 3), 'v': C('wine', 1), 'i': C('ivory', 3)})
    c.rect(2, 7, 15, y1, C('hide', 2))
    for j, y in enumerate(range(8, y1 + 1, 2)):
        for x in range(2, 16, 4):
            a = x + (j % 2) * 2
            c.rect(a, y, min(15, a + 2), y, C('hide', 4 - (x > 8))); c.rect(a, y + 1, min(15, a + 2), min(y1, y + 1), C('hide', 3 - (x > 8)))
    c.rect(2, 6, 15, 7, C('hide', 3)); c.rect(2, 6, 11, 6, C('hide', 4)); c.rect(2, 8, 15, 8, C('hide', 0)); c.rect(15, 8, 15, y1, C('hide', 1)); c.rect(3, y1, 14, y1, C('hide', 1)); c.dot(2, y1, -1); c.dot(15, y1, -1)
    c.map(9, 5, ['gg', 'gG', 'gG', 'g.'], {'g': C('woad', 3), 'G': C('woad', 1)})
    return stand(c, 1, 1)


# ---- Aske's: a tower with one round room, the sky painted on its wall, and a dial let into its floor


def round_room(name, w, h, half, bulge, wall, floor, ramp, ways, fires=()):
    """An empty room, round (rooms.shell, for a square one): `half` its two half widths in px, `bulge` how near a square it comes. `wall` paints a strip
    as long as the wall is, which goes round with it and narrows as it turns away; past its coping there is nothing."""
    c = Cel(w * 16, h * 16 + 16)
    yy, xx = grid_of(c)
    yy = yy - 16
    cx, cy = w * 8, h * 8
    inside = np.abs((xx + .5 - cx) / half[0]) ** bulge + np.abs((yy + .5 - cy) / half[1]) ** bulge < 1
    swept = inside.copy()
    for k in range(1, 33):
        swept |= move(inside, 0, -k)
    across = np.where(inside.any(0))[0]
    head = np.where(inside.any(0), inside.argmax(0) - 16, 999)                # where the wall's foot is, a column at a time
    along = np.zeros(c.w)
    along[across] = np.concatenate([[0], np.cumsum(np.hypot(1, np.minimum(6, np.abs(np.diff(head[across])))))])
    strip = Cel(int(along.max()) + 2, 32)
    wall(strip)
    up = yy - (head[None, :] - 32)
    face = swept & ~inside & (up >= 0) & (up < 32)
    c.c = np.where(face, strip.c[np.clip(up, 0, 31), along.astype(int)[None, :].repeat(c.h, 0)], c.c)
    c.glow = np.where(face, strip.glow[np.clip(up, 0, 31), along.astype(int)[None, :].repeat(c.h, 0)], c.glow)
    lean = np.zeros(c.w); lean[across] = np.gradient(head[across].astype(float))
    lean = np.convolve(lean, np.ones(7) / 7, 'same')
    c.shade(face & (lean[None, :] < -.42), -1); c.shade(face & (lean[None, :] < -1.3), -1); c.shade(face & (lean[None, :] > 1.5), -1)
    worn = np.zeros((c.h, c.w))
    for a, b in ways:
        x0, y0, x1, y1 = cx, cy + half[1], a * 16 + 8, b * 16 + 8
        k = np.clip(((xx - x0) * (x1 - x0) + (yy - y0) * (y1 - y0)) / ((x1 - x0) ** 2 + (y1 - y0) ** 2), 0, 1)
        worn = np.maximum(worn, 1 - np.hypot(xx - x0 - k * (x1 - x0) - 7 * np.sin(k * 3), yy - y0 - k * (y1 - y0)) / 30)
    ground = Cel(c.w, c.h)
    floor(ground, worn, cx, cy + 16)
    c.c = np.where(inside, ground.c, c.c)
    for x, y in fires:
        c.shade(inside & (np.hypot((xx - x) / 22, (yy - y) / 9) + (noise(c.h, c.w, 9, 7 + x, 5) - .5) * .8 < .92), -1)
    c.shade(inside & (yy < head[None, :] + 3 + (noise(c.h, c.w, 13, 3) > .5) * 2), -1); c.shade(inside & ~move(inside, 2, 0), -1)
    # the coping: as far out as eight px, lit on the room's edge, then swallowed by the dark
    rim = swept & ~(move(swept, 1, 0) & move(swept, -1, 0) & move(swept, 0, 1) & move(swept, 0, -1))
    ys, xs = np.nonzero(rim)
    far = np.full(c.c.shape, 99.); near = np.zeros(c.c.shape, int)
    for i in range(0, len(ys)):
        d = np.hypot(yy + 16 - ys[i], xx - xs[i])
        near = np.where(d < far, i, near); far = np.minimum(far, d)
    turn = np.arctan2(ys - (cy + 0), xs - cx)
    order = np.argsort(np.argsort(turn))
    edge = Cel(len(ys) + 1, 8)
    coping(edge, 401, ramp)
    ring = ~swept & (far <= 8.4)
    c.c = np.where(ring, edge.c[np.clip(np.ceil(far).astype(int) - 1, 0, 7), order[near]], c.c)
    c.shade(ring & (far <= 1.5) & (yy < cy), -1)
    c.fill(~swept & (c.c < 0) & (far <= 5.4 + noise(c.h, c.w, 7, 409) * 4), 'ink', 0)
    c.put(threshold('timber'), w * 8 - 17, (h - 1) * 16 - 1)
    return c, {'foot': [w * 8, h * 16 + 15], 'room': [w, h], 'look': name}


def star_room():
    return round_room('star', 17, 13, (107, 78), 2.5, star_wall, star_floor, 'stone', [(8, 5), (12, 5), (4, 7)], [(200, 60)])


def stars_wall():
    """What of its wall is seen in the dark, laid over it: a shell cannot shine, a piece can. Flat, so that it hides no window."""
    room = star_room()[0]
    c = Cel(room.w, 136)
    lit = room.glow[:136] >= 0
    c.c, c.glow = np.where(lit, room.c[:136], -1), np.where(lit, room.glow[:136], -1)
    return c, {'foot': [c.w // 2, 112], 'cells': [13, 1], 'flat': True, 'flame': [96, 44], 'burns': 'ice'}


def spark(c, x, y, day, night):
    """A px that is seen in the dark."""
    c.dot(x, y, day)
    c.glow[y, x] = night


def star_wall(c):
    """Limewash to the height of a hand, and over it the sky as it stood over the pass one night fifty years ago, star by star. They can be seen in the dark."""
    yy, xx = grid_of(c)
    c.fill(yy >= 0, 'slate', 1); c.fill((noise(c.h, c.w, 23, 301, 7) > .6) & (yy < 17), 'slate', 0); c.fill((yy < 3), 'slate', 0)
    milk = np.abs(yy - 9 - 5 * np.sin(xx / 31.)) < 2.4 + 2 * noise(c.h, c.w, 11, 303, 5)
    c.fill(milk & (yy < 17) & (noise(c.h, c.w, 5, 304) > .42), 'tar', 2)
    g = rng(307)
    for _ in range(c.w // 3):                                                 # dust
        x, y = int(g.integers(1, c.w - 1)), int(g.integers(1, 17))
        spark(c, x, y, C('slate', 3), C('slate', 3 + int(g.random() < .35)))
    x = 7
    while x < c.w - 26:                                                       # figures nobody else calls by these names
        figure = [(x, int(g.integers(4, 14)))]
        for _ in range(int(g.integers(2, 5))):
            figure.append((figure[-1][0] + int(g.integers(5, 10)), int(np.clip(figure[-1][1] + g.integers(-6, 7), 2, 15))))
        for a, b in zip(figure, figure[1:]):
            c.line(*a, *b, C('slate', 2))
        for a, b in figure:
            spark(c, a, b, C('gilt', 3), C('gilt', 4))
        x = figure[-1][0] + int(g.integers(9, 17))
    c.rect(0, 17, c.w - 1, 17, C('gilt', 2)); c.rect(0, 18, c.w - 1, 18, C('gilt', 0))
    low = yy > 18
    c.fill(low, 'stone', 4); c.fill(low & (noise(c.h, c.w, 17, 311, 6) > .62), 'stone', 3); c.fill(low & (noise(c.h, c.w, 13, 313, 6) < .3), 'ash', 5)
    c.fill(yy > 28, 'slate', 1); c.fill(yy == 28, 'slate', 2); c.fill(yy == 31, 'slate', 0)
    for x in range(5, c.w, 23):                                               # damp has come up here and there
        if g.random() < .5:
            c.fill(low & (yy < 28) & (np.hypot((xx - x) / 7, (yy - 28) / (3 + 4 * g.random())) < 1), 'stone', 3)


def star_floor(c, worn, cx, cy):
    """Slate laid in rings round a dial: thirteen moons let into its rim in brass, and a star with one point longer than the others, which is north."""
    yy, xx = grid_of(c)
    dx, dy = xx + .5 - cx, yy + .5 - cy
    r, turn = np.hypot(dx, dy), np.arctan2(dy, dx) / (2 * np.pi) + .5
    g = rng(321)
    c.fill(yy >= 0, 'slate', 0)
    edges = [0, 37, 50, 63, 77, 91, 106, 121, 137]
    for k, (a, b) in enumerate(zip(edges, edges[1:])):
        band = (r >= a) & (r < b - 1)
        if k == 0:
            continue
        n = max(6, round(2 * np.pi * (a + b) / 2 / 21))
        slot = ((turn * n + g.random()) % n).astype(int)
        for s in range(n):
            m = band & (slot == s)
            if not m.any():
                continue
            m = m & move(m, 1, 0) & move(m, 0, 1)
            w = worn[m].mean() if m.any() else 0
            ramp, t = ('tar', 4) if w > .84 else ('tar', 3) if w > .5 else [('slate', 2), ('slate', 2), ('tar', 2), ('tar', 3), ('slate', 2)][int(g.integers(5))]
            c.fill(m, ramp, t)
            if g.random() < .16:
                c.shade(m & (noise(c.h, c.w, 9, 330 + s + k * 40, 5) > .62), -1)
            c.shade(m & ~move(m, 0, 1), 1 if t < 4 and g.random() < .4 else 0)
    # the dial
    c.fill(r < 36, 'tar', 1); c.fill((r < 36) & (noise(c.h, c.w, 14, 331) > .58), 'slate', 1)
    c.fill((r < 36) & (r >= 34.6), 'gilt', 1); c.fill((r < 36) & (r >= 34.6) & (dx + dy < 0), 'gilt', 2); c.fill((r < 28) & (r >= 27), 'gilt', 1)
    for i in range(13):
        a = i / 13 * 2 * np.pi - np.pi / 2
        x, y = cx + 31.2 * np.cos(a), cy + 31.2 * np.sin(a)
        m = np.hypot(xx + .5 - x, yy + .5 - y) < 2.3
        c.fill(m, 'silver', 3)
        full = np.cos(a + np.pi / 2)                                          # full at north, new at the door
        c.fill(m & ((xx + .5 - x) * np.sign(np.sin(a + np.pi / 2) + 1e-6) > full * 2.3), 'slate', 0)
    for i in range(8):
        a = i * np.pi / 4 - np.pi / 2
        long = 25 if i == 0 else 19 if i % 2 == 0 else 11
        u, v = dx * np.cos(a) + dy * np.sin(a), -dx * np.sin(a) + dy * np.cos(a)
        m = (u > 0) & (u < long) & (np.abs(v) < 4.6 * (1 - u / long))
        c.fill(m & (v < 0), 'ash', 4 if i % 2 == 0 else 3); c.fill(m & (v >= 0), 'slate' if i % 2 == 0 else 'tar', 2)
    c.fill(r < 3.4, 'gilt', 2); c.fill(r < 1.8, 'gilt', 3)


def loft_glass():
    """A deck knocked up under the roof, a ladder to it, and on it the glass, blue and brass, longer than its owner. Beneath, the charts, rolled."""
    c, yy, xx, cx, y1 = piece(3, 1, 42, 4)
    c.rect(10, 31, 50, y1 - 2, C('ink', 2)); c.rect(10, 31, 50, 35, C('ink', 0))
    # rolled charts, end on
    c.rect(27, 36, 50, y1 - 1, C(OAK, 1))
    g = rng(341)
    for j, y in enumerate((37, 43, 49)):
        for i in range(5):
            if g.random() < .84:
                c.map(28 + i * 5 - (i > 3), y, ['.44.', '4h33', '4332', '.32.'], {**{q: C('ivory', int(q) - int(g.random() < .4)) for q in '234'}, 'h': C('hide', 0)})
    for y in (41, 47, 53):
        c.rect(27, y, 50, y, C(OAK, 3)); c.rect(27, y + 1, 50, y + 1, C(OAK, 0))
    c.rect(27, 36, 27, y1, C(OAK, 3)); c.rect(27, 36, 50, 36, C(OAK, 3))
    # posts and deck
    for x in (7, 50):
        for i, t in enumerate((4, 3, 2, 1)):
            c.rect(x + i, 29, x + i, y1, C(T, t))
        c.rect(x, y1, x + 3, y1, C(T, 1))
    for k in range(6):
        c.dot(11 + k, 37 - k, C(T, 3)); c.dot(11 + k, 38 - k, C(T, 1)); c.dot(49 - k, 37 - k, C(T, 2)); c.dot(49 - k, 38 - k, C(T, 1))
    c.rect(3, 26, 57, 31, C(T, 2)); c.rect(3, 26, 57, 27, C(T, 4)); c.rect(3, 28, 57, 28, C(T, 3)); c.rect(3, 31, 57, 31, C(T, 0)); worn(c, 3, 57, 26, 343, 8)
    for x in (14, 27, 39, 49):
        c.rect(x, 26, x, 27, C(T, 1))
    # its rail, behind
    for x in (5, 54):
        c.rect(x, 15, x + 1, 25, C(T, 3)); c.rect(x + 1, 16, x + 1, 25, C(T, 1))
    c.rect(4, 14, 56, 14, C(T, 4)); c.rect(4, 15, 56, 15, C(T, 1))
    # the ladder
    for x in (13, 21):
        c.rect(x, 18, x + 1, y1, C(T, 4)); c.rect(x + 1, 18, x + 1, y1, C(T, 2)); c.rect(x + 2, 32, x + 2, y1 - 1, INK)
    for k, y in enumerate(range(22, y1 - 2, 6)):
        c.rect(15, y, 20, y, C(T, 5 if k % 3 == 1 else 4)); c.rect(15, y + 1, 20, y + 1, C(T, 1))
    # the glass
    for a, b in ((35, 26), (43, 26), (39, 26)):
        lay(c, lambda n: rod(n, [(39, 15), (a, b - 1)], .8, 'gilt', 2), line=('ink', 0))
    lay(c, lambda n: rod(n, [(25, 20), (52, 5)], 2.6, 'woad', 2), line=('ink', 0))
    lay(c, lambda n: rod(n, [(22, 21.6), (27, 18.8)], 1.7, 'gilt', 2), line=('ink', 0))
    lay(c, lambda n: rod(n, [(47, 7.8), (54, 4)], 3.5, 'woad', 2), line=('ink', 0))
    for a, b, w in ((29, 17.8, 3), (39, 12.2, 3), (47, 7.8, 3.8), (54.6, 3.7, 4)):
        for k, t in ((0, 3), (1, 1)):
            c.line(a + k - .486 * w, b - .874 * w, a + k + .486 * w, b + .874 * w, C('gilt', t))
    c.fill(ellipse(c.h, c.w, 55.6, 3.2, 1.6, 2.6), 'ice', 3); c.dot(55, 2, C('ice', 5))
    lay(c, lambda n: ball(n, 21, 22, 1.6, 1.6, 'gilt', (1, 2, 3, 4)), line=('ink', 0))
    return stand(c, 3, 1)


def window_moon():
    """By day the pass, with snow on it; by night the same, and one lamp."""
    c = Cel(38, 34)
    yy, xx = grid_of(c)
    r = np.hypot(xx - 18.5, yy - 15.5)
    c.fill(r < 15.4, 'woad', 2); c.fill((r < 15.4) & (r > 13.8) & (xx + yy < 34), 'woad', 3); c.fill((r < 15.4) & (xx + yy > 42), 'woad', 1); c.fill((r < 12.9), 'gilt', 1); c.fill((r < 12.9) & (xx + yy > 34), 'gilt', 2)
    glass = r < 11.9
    peak = np.round(21 - np.maximum(0, 11 * (1 - np.abs(xx - 10) / 8.5)) - np.maximum(0, 9 * (1 - np.abs(xx - 28) / 8.5))).astype(int)
    side = np.where(xx < 19, xx > 10, xx > 28)                                # each peak's far side
    day = np.where(yy < 9, C('mist', 5), np.where(yy < 15, C('mist', 4), C('mist', 3)))
    night = np.where(yy < 12, C('blue', 0), C('blue', 1))
    hill, cap = yy >= peak, yy < peak + 4 - (xx % 3 == 0) * 2
    day = np.where(hill, np.where(cap, np.where(side, C('snow', 3), C('snow', 5)), np.where(side, C('slate', 2), C('slate', 3))), day)
    night = np.where(hill, np.where(cap, np.where(side, C('snow', 0), C('snow', 1)), np.where(side, C('slate', 0), C('slate', 1))), night)
    drift = yy > 24 - np.abs(xx - 19) // 5
    day = np.where(drift, C('snow', 4), day); night = np.where(drift, C('snow', 0), night)
    moon = np.hypot(xx - 18.5, yy - 9.5) < 3.3
    night = np.where(moon, np.where(np.hypot(xx - 19.6, yy - 10.6) < 1.8, C('pale', 4), C('pale', 5)), night)
    for x, y in ((10, 7), (13, 9), (25, 6), (27, 10), (8, 11)):
        night[y, x] = C('pale', 5)
    for y, t in ((20, 4), (21, 3)):                                           # one lamp, a long way off
        night[y, 18:20] = C('flame', t); day[y, 18:20] = C(OAK, 1)
    c.c = np.where(glass, day, c.c); c.glow = np.where(glass, night, c.glow)
    lead = glass & ((xx == 14) | (xx == 23))
    c.fill(lead, 'soot', 1); c.glow = np.where(lead, C('ink', 0), c.glow)
    c.rect(6, 29, 31, 30, C('stone', 4)); c.rect(6, 29, 31, 29, C('ash', 5)); c.rect(7, 31, 30, 31, C('stone', 1))
    cels, facts = stand(c, 2, 0, hung=True)
    return cels, dict(facts, panes=[12, 9, 17, 17], moon=True, reach=112)


def clock_sky(frame):
    """It keeps the stars' time: a disc of night turning under a gilt hand, the moon in a little window of her own, and a slow weight."""
    c, yy, xx, cx, y1 = piece(1, 1, 34, 2)
    w = lambda t: C('woad', t)
    c.rect(4, 20, 17, y1, w(1)); c.rect(4, 20, 4, y1, w(3)); c.rect(5, 20, 5, y1, w(2)); c.rect(17, 20, 17, y1, w(0))
    c.rect(7, 23, 14, y1 - 6, C('ink', 0)); c.rect(7, 23, 14, 23, C('gilt', 1)); c.rect(14, 23, 14, y1 - 6, C('gilt', 1)); c.rect(7, y1 - 6, 14, y1 - 6, C('gilt', 2)); c.rect(7, 23, 7, y1 - 6, C('gilt', 2))
    swing = (-1.6, -1.2, 0, 1.2, 1.6, 1.2, 0, -1.2)[frame]
    c.line(10.5, 24, round(10.5 + swing), y1 - 11, C('gilt', 2)); c.fill(np.hypot(xx - 10.5 - swing, yy - (y1 - 10)) < 2.2, 'gilt', 3); c.dot(round(10 + swing), y1 - 11, C('gilt', 4))
    c.rect(2, y1 - 2, 19, y1, w(1)); c.rect(2, y1 - 2, 19, y1 - 2, w(3)); c.rect(2, y1, 19, y1, w(0))
    r = np.hypot(xx - 10.5, yy - 11.5)
    lay(c, lambda n: (n.fill(r < 10, 'gilt', 2), n.fill((r < 10) & (xx + yy < 20), 'gilt', 3), n.fill((r < 10) & (xx + yy > 27), 'gilt', 1), n.fill(r < 8, 'slate', 0), n.fill((r < 8) & (xx + yy > 24), 'ink', 2)))
    for x, y in ((6, 8), (8, 14), (13, 7), (15, 12), (11, 17), (5, 12), (10, 5), (14, 16)):
        spark(c, x, y, C('silver', 4), C('pale', 5))
    c.line(10, 11, 15, 8, C('gilt', 3)); c.line(10, 12, 7, 17, C('gilt', 2)); c.fill(r < 1.6, 'gilt', 4)
    m = np.hypot(xx - 13, yy - 14) < 2.2
    c.fill(m, 'silver', 4); c.fill(m & (np.hypot(xx - 14.2, yy - 13) < 1.9), 'slate', 0); c.glow = np.where(m & (np.hypot(xx - 14.2, yy - 13) >= 1.9), C('pale', 5), c.glow)
    lay(c, lambda n: n.map(8, 0, ['..9...', '.989..', '..8...'], K), line=('ink', 0))
    return c


def stove_aske(frame):
    """Small, black and the warmest thing in the tower; its pipe goes the long way round, so as not to waste any."""
    c, yy, xx, cx, y1 = piece(1, 1, 38, 3)
    i = lambda t: C(IRON, t)
    for x, t in ((10, 3), (11, 4), (12, 2), (13, 1)):
        c.rect(x, 4, x, 27, i(t))
    c.rect(9, 3, 14, 8, i(2)); c.rect(9, 3, 14, 3, i(4)); c.rect(9, 8, 14, 8, i(0)); c.rect(9, 16, 14, 17, i(1)); c.rect(9, 16, 14, 16, i(3))
    c.rect(14, 3, 20, 7, i(2)); c.rect(14, 3, 20, 4, i(4)); c.rect(14, 7, 20, 7, i(0))
    body = poly(c.h, c.w, [(5, 29), (18, 29), (20, 34), (20, 46), (18, 50), (5, 50), (3, 46), (3, 34)])
    solid(c, body, IRON, 2, 1)
    c.fill(body & (xx < 6) & (yy > 32) & (yy < 47), IRON, 3); c.fill(body & (xx > 17), IRON, 1)
    c.rect(3, 27, 20, 29, i(3)); c.rect(3, 27, 20, 27, i(4)); c.rect(3, 29, 20, 29, i(0))
    c.rect(6, 34, 17, 45, i(0)); c.rect(7, 35, 16, 44, C('ember', 0))
    c.glow = np.where((xx >= 7) & (xx <= 16) & (yy >= 35) & (yy <= 44), C('ember', 1), c.glow)
    coals(c, 8, 15, 42, 44, frame, 9)
    fire(c, 12, 43, frame, .42, HEARTH)
    for x in (9, 12, 15):                                                     # the bars of its door
        c.rect(x, 34, x, 45, i(2)); c.glow[34:46, x] = -1
    c.rect(6, 34, 17, 34, i(4)); c.rect(17, 38, 18, 40, C('gilt', 3))
    c.rect(4, 48, 19, 49, i(1)); c.rect(4, 48, 19, 48, i(3))
    for x in (4, 17):
        c.rect(x, 51, x + 2, y1, i(1)); c.dot(x, 51, i(3)); c.dot(x + 2, y1, i(2))
    e = {q: C('woad', int(q)) for q in '0123'}
    lay(c, lambda n: n.map(2, 21, ['...22...', '..3112..', '.3222211', '33222110', '32222110', '.111100.'], {**e, '4': C('woad', 3)}), line=('ink', 0))
    return c


def table_cups(frame):
    """Hers and his."""
    c, yy, xx, cx, y1 = piece(1, 1, 12, 3)
    c.rect(10, 18, 12, y1 - 2, C(OAK, 2)); c.rect(10, 18, 10, y1 - 2, C(OAK, 3)); c.rect(12, 18, 12, y1 - 2, C(OAK, 0))
    c.map(5, y1 - 2, ['...33222....', '.332222111..', '33..22..1111'], {q: C(OAK, int(q)) for q in '0123'})
    c.fill(ellipse(c.h, c.w, 11.5, 15.5, 10.4, 5), OAK, 1); c.fill(ellipse(c.h, c.w, 11.5, 14, 10.4, 5), OAK, 3); c.fill(ellipse(c.h, c.w, 11.5, 14.6, 9, 4), OAK, 2); c.fill(ellipse(c.h, c.w, 10, 13.6, 6.6, 2.4), OAK, 3)
    k = {**{q: C(P, int(q)) for q in '2345'}, 'w': C('woad', 2), 't': C('hide', 1), 'v': C('woad', 1)}
    lay(c, lambda n: n.map(3, 11, ['5ttt4.', '5wwv33', '54433.', '.443..'], k), line=(OAK, 1))
    lay(c, lambda n: n.map(14, 11, ['55554.', '5wwv33', '54433.', '.443..'], k), line=(OAK, 1))
    c.rect(13, 15, 19, 15, C(P, 4)); c.rect(14, 16, 18, 16, C(P, 2))
    c.rect(9, 11, 13, 12, C('gilt', 1)); c.rect(9, 11, 12, 11, C('gilt', 3))
    return c, candle(c, 11, 10, 5, frame)


def bed_aske():
    """Made as they made them at the pass: tight enough to bounce a coin."""
    c, yy, xx, cx, y1 = piece(1, 2, 12)
    slats(c, 3, 4, 14, 15, 351, OAK, 2, (3, 5)); c.rect(2, 3, 15, 4, C(OAK, 3)); c.rect(2, 3, 15, 3, C(OAK, 4))
    c.map(6, 7, ['..g..', '.ggg.', 'ggGgg', '.ggg.', '..g..'], {'g': C('gilt', 2), 'G': C('gilt', 4)})
    for x in (1, 14):
        leg(c, x, 2, y1, 3, OAK, 3)
    c.rect(4, 11, 13, 17, C(P, 4)); c.rect(4, 11, 11, 11, C(P, 5)); c.rect(4, 17, 13, 17, C('ivory', 1)); c.rect(13, 12, 13, 17, C('ivory', 2)); c.rect(6, 13, 11, 14, C(P, 3)); c.rect(6, 15, 11, 15, C('ivory', 2))
    c.rect(3, 18, 14, 20, C(P, 4)); c.rect(3, 20, 14, 20, C('ivory', 1))
    c.rect(2, 21, 15, 37, C('woad', 2)); c.rect(2, 21, 3, 37, C('woad', 3)); c.rect(14, 21, 15, 37, C('woad', 1)); c.rect(2, 21, 15, 21, C('woad', 3))
    for y in (24, 26, 34):
        c.rect(2, y, 15, y, C('ivory', 3)); c.rect(14, y, 15, y, C('ivory', 1))
    for x, y in ((5, 29), (9, 31), (12, 29)):
        c.dot(x, y, C('ivory', 4)); c.dot(x - 1, y, C('woad', 3)); c.dot(x + 1, y, C('woad', 3)); c.dot(x, y - 1, C('woad', 3)); c.dot(x, y + 1, C('woad', 3))
    c.rect(2, 38, 15, 41, C('woad', 1)); c.rect(2, 38, 15, 38, C('woad', 2)); c.rect(2, 42, 15, 42, C('ink', 0))
    c.rect(1, 41, 16, y1 - 1, C(OAK, 1)); c.rect(1, 41, 16, 41, C(OAK, 3)); c.rect(1, y1, 3, y1, C(OAK, 1)); c.rect(14, y1, 16, y1, C(OAK, 0))
    return stand(c, 1, 2)


def desk_charts(frame):
    """The sky over the pass, copied fair every winter; each year one lamp lower down is where it was."""
    c, yy, xx, cx, y1 = piece(3, 1, 13)
    c.rect(5, 20, 44, 24, C(OAK, 0))
    for x in (4, 43):
        leg(c, x, 20, y1, 3, OAK, 2)
    c.rect(6, y1 - 4, 43, y1 - 3, C(OAK, 1))
    top(c, 2, 9, 47, 18, 361, 2, OAK, 3, (12, 15))
    sheet = poly(c.h, c.w, [(13, 9), (35, 9), (37, 19), (36, 26), (14, 26), (12, 19)])
    lay(c, lambda n: (n.fill(sheet, 'slate', 1), n.fill(sheet & (yy > 19), 'slate', 0), n.fill(sheet & ~move(sheet, 1, 0), 'slate', 2), n.fill(sheet & (yy == 9), 'ivory', 3), n.fill(sheet & (yy >= 25), 'ivory', 2)), line=(OAK, 0))
    r = np.hypot((xx - 24.5) / 1.5, yy - 14.4)
    c.fill(sheet & (np.abs(r - 4) < .42), 'slate', 3); c.fill(sheet & (np.abs(r - 2) < .4), 'slate', 2)
    for x, y in ((18, 11), (22, 13), (27, 12), (30, 16), (24, 17), (33, 12), (16, 15), (20, 22), (28, 21), (33, 23), (16, 23)):
        c.dot(x, y, C('ivory', 4))
    c.dot(24, 14, C('gilt', 4)); c.line(18, 11, 22, 13, C('slate', 3)); c.line(28, 21, 33, 23, C('slate', 2))
    lay(c, lambda n: (n.line(30, 8, 27, 15, C('gilt', 3)), n.line(31, 8, 34, 15, C('gilt', 2)), n.rect(30, 6, 31, 8, C('gilt', 4))), line=('ink', 0))      # dividers
    lay(c, lambda n: n.map(38, 11, ['.33..', '3ii2.', '3iI2.', '.22..', '...1.', '....1'], {'3': C('gilt', 3), '2': C('gilt', 2), '1': C(OAK, 1), 'i': C('ice', 3), 'I': C('ice', 5)}), line=(OAK, 1))
    lay(c, lambda n: lying(n, 39, 10, (6, 5), 363), line=('ink', 0))
    c.rect(5, 13, 9, 14, C('gilt', 1)); c.rect(5, 13, 8, 13, C('gilt', 3))
    return c, candle(c, 7, 12, 6, frame)


def sphere_brass(frame):
    """Every circle the sky goes round in. It has been oiled for fifty years and turns if anybody breathes."""
    c, yy, xx, cx, y1 = piece(1, 1, 18, 4)
    lay(c, lambda n: (rod(n, [(12, 21), (12, y1 - 3)], 1.2, OAK, 2), n.map(6, y1 - 3, ['....33222....', '..33.22.111..', '33...22...111', '3....2.....11'], {q: C(OAK, int(q)) for q in '123'})), line=('ink', 0))
    g = lambda t: C('gilt', t)
    a = np.linspace(0, 2 * np.pi, 90)
    turn = (.25, .6, .9, 1, .9, .6)[frame] * (1 if frame < 3 else -1)
    back, front = Cel(c.w, c.h), Cel(c.w, c.h)
    for t in a:                                                               # the ring that turns, the belt, the ring that doesn't
        x, y = 12 + 8 * turn * np.cos(t), 11.5 + 8 * np.sin(t)
        (front if np.cos(t) * np.sign(turn) > 0 else back).dot(round(x), round(y), g(3 if np.cos(t) * np.sign(turn) > 0 else 1))
        x, y = 12 + 8.6 * np.cos(t), 11.5 + 2.8 * np.sin(t) - 2.4 * np.cos(t)
        (front if np.sin(t) > 0 else back).dot(round(x), round(y), g(3 if np.sin(t) > 0 else 1))
    c.put(back, 0, 0)
    ball(c, 12, 11.5, 2.6, 2.6, 'woad', (1, 2, 3, 3)); c.dot(11, 11, C('moss', 3)); c.dot(12, 12, C('moss', 3))
    c.put(front, 0, 0)
    for t in a:
        x, y = 12 + 9.7 * np.cos(t), 11.5 + 9.7 * np.sin(t)
        c.dot(round(x), round(y), g(3 if x + y < 20 else 1 if x + y > 29 else 2))
    c.rect(11, 0, 13, 1, g(3))
    return c


def bench_lamps(frame):
    """What a lamplighter needs: a pole, two cans of oil, a lantern to light the way to the lanterns, and forty-one wicks."""
    c, yy, xx, cx, y1 = piece(2, 1, 26, 2)
    lay(c, lambda n: (rod(n, [(33, y1), (30, 10)], .7, T, 4)), line=('ink', 0))
    lay(c, lambda n: n.map(25, 7, ['.77777.', '7....77', '7.....7', '.7..p.7', '....t..'], {'7': C('gilt', 2), 'p': C('ivory', 4), 't': C('tan', 3)}), line=('ink', 0))
    c.rect(5, 33, 30, 36, C(T, 0))
    for x in (4, 29):
        leg(c, x, 32, y1, 3, T, 2)
    c.rect(6, y1 - 4, 29, y1 - 3, C(T, 2)); c.rect(6, y1 - 4, 29, y1 - 4, C(T, 3))
    top(c, 2, 23, 33, 31, 371, 2, T, 3, (27,))
    c.rect(15, 24, 31, 30, C(OAK, 1)); c.rect(15, 24, 31, 24, C(OAK, 3)); c.rect(15, 24, 15, 30, C(OAK, 3))
    for j, y in enumerate((25, 27, 29)):                                      # wicks, combed straight, and one kept for later
        for i in range(7):
            c.dot(17 + i * 2, y, C(P, 5)); c.dot(17 + i * 2, y + 1, C('ivory', 2))
    c.dot(29, 29, C('ivory', 1)); lay(c, lambda n: n.map(27, 30, ['5', '4', 'w'], {'5': C(P, 5), '4': C('ivory', 3), 'w': C('wine', 2)}), line=(T, 1))
    lay(c, lambda n: n.map(4, 35, ['..33...', '.3222.3', '3322223', '3222211', '3222211', '3222110', '.11110.'], {q: C('tar', int(q) + 1) for q in '0123'}), line=('ink', 0))
    lay(c, lambda n: n.map(13, 37, ['..3..', '.322.', '32221', '32211', '.111.'], {q: C('copper', int(q)) for q in '0123'}), line=('ink', 0))
    lantern(c, 7, 16, frame, True)
    return c, (10, 22)


def trunk_pass():
    """It came down from the pass on his back. The snowshoes are still on it."""
    c, yy, xx, cx, y1 = piece(1, 1, 8, 2)
    c.rect(3, 9, 18, y1 - 1, C('hide', 1)); c.rect(3, 6, 18, 10, C('hide', 2)); c.rect(4, 5, 17, 5, C('hide', 3)); c.rect(3, 10, 18, 11, C('hide', 0)); c.rect(3, 6, 3, y1 - 1, C('hide', 3))
    for x in (6, 14):
        c.rect(x, 5, x + 1, y1 - 1, C(IRON, 3)); c.rect(x + 1, 6, x + 1, y1 - 1, C(IRON, 1))
    c.rect(9, 10, 12, 13, C('gilt', 2)); c.rect(9, 10, 12, 10, C('gilt', 3)); c.dot(10, 12, INK); c.rect(4, y1, 6, y1, C('hide', 0)); c.rect(15, y1, 17, y1, C('hide', 0))
    def shoe(n, x, y):
        a = np.hypot((xx - x) / 5.4, (yy - y) / 2.9)
        n.fill(a < 1, 'hide', 0); n.fill((a < 1) & ((xx + yy) % 3 == 0), 'ivory', 2); n.fill((a < 1.02) & (a > .74), T, 4); n.fill((a < 1.02) & (a > .74) & (yy > y), T, 2)
    lay(c, lambda n: shoe(n, 8, 4)); lay(c, lambda n: shoe(n, 12.4, 6))
    return stand(c, 1, 1)


def rug_sun():
    """Hers, he says: the only sun in the house. It is before the stove, where it can keep warm."""
    c, yy, xx = canvas(52, 40)
    dx, dy = xx - 25.5, (yy - 19.5) * 1.3
    r, turn = np.hypot(dx, dy), np.arctan2(dy, dx)
    ray = np.abs(((turn / (2 * np.pi) * 16 + 16.25) % 1) - .5) * 2            # 1 along a ray, 0 between two
    c.fill(r < 24, 'wine', 1); c.fill((r < 24) & (r > 22), 'rust', 3); c.fill((r < 20.6) & (r > 19.4), 'rust', 2)
    c.fill((r < 8 + ray * 9.6) & (r < 18), 'rust', 3); c.fill((r < 8 + ray * 7) & (r < 14.6), 'straw', 2)
    c.fill(r < 8.4, 'rust', 2); c.fill(r < 7.4, 'straw', 2); c.fill((r < 7.4) & (dx + dy < -3), 'straw', 3); c.fill(r < 3, 'rust', 3)
    c.shade((r < 24) & (yy % 3 == 0) & (noise(c.h, c.w, 9, 391, 3) > .5), -1); c.shade((r < 24) & (noise(c.h, c.w, 11, 393, 6) > .72), -1)
    c.fill(move(r < 24, 0, 1) & (r >= 24), 'slate', 0)
    return done(c, 26, cells=[3, 2], flat=True)


# ---- the school: the hero's old house, scrubbed, limed the yellow of a yolk, and as far up as a child can reach painted for chalk

CHALK = {'w': C('ivory', 3), 'y': C('straw', 3), 'p': C('petal', 2), 'b': C('blue', 3), 'g': C('mire', 4), 'r': C('tan', 3)}
DOODLES = [  # where along the wall, how high, what: between the first window and the string
    (74, 20, ['....r.....', '...rrr....', '..rrrrr...', '.wwwwwww..', '.w.w.w.w..', '.w.www.w..', '.w.w.w.w..', 'gggggggggg']),
    (87, 22, ['..ww.....', '.wwww.w..', 'wwwwwwww.', '.wwww.w..', '.w..w....']),
    (99, 21, ['.b.....b', 'bbb...bb', '.bbbbbb.', 'bwbbbb..', '.bbbbbb.', 'bb...bbb']),
    (192, 20, ['.p.p.', 'ppppp', '.pyp.', 'ppppp', '.pgp.', '..g..', 'g.g.g', '.ggg.']),
]


def school_wall(c):
    yy, xx = grid_of(c)
    c.fill(yy >= 0, 'pale', 4); c.fill((noise(c.h, c.w, 29, 411, 8) > .56) | (yy < 9), 'pale', 3); c.fill((yy < 7) | (yy < 11) & (noise(c.h, c.w, 17, 413, 3) > .7), 'pale', 2)
    c.fill((noise(c.h, c.w, 21, 415, 6) < .27) & (yy > 8), 'pale', 5)
    plate(c, 417)
    low = (yy > 17) & (yy < 30)
    c.fill(low, 'deep', 0)
    for x, y, r in ((30, 41, 21), (118, 45, 26), (222, 40, 20), (281, 43, 23)):          # where it was wiped, each time in one sweep of an arm
        c.fill(low & (np.abs(np.hypot((xx - x) / 1.7, yy - y) - r) < 2.2) & (noise(c.h, c.w, 13, 419, 3) > .34), 'deep', 1)
    for x, y, rows in DOODLES:
        c.map(x, y, rows, CHALK)
    c.rect(0, 15, c.w - 1, 15, C(T, 5)); c.rect(0, 16, c.w - 1, 16, C(T, 4)); c.rect(0, 17, c.w - 1, 17, C(T, 1)); worn(c, 0, c.w - 1, 15, 423, 13)
    skirting(c, T, 3)
    for x, n in ((62, 1), (184, 2)):
        stud(c, x, 4, 31, 425 + n)


def school_floor(c, w):
    boards(c, 431, [('sand', 2), ('sand', 2), ('hide', 4)], (8, 11), (70, 160), w, .1)
    yy, xx = grid_of(c)
    for x, y, r in ((186, 76, 2.7), (229, 42, 2.4)):   # ink, once; no amount of sand has moved it
        m = np.hypot((xx - x) / 1.7, (yy - y) / .85) + (noise(c.h, c.w, 4, 433 + x) - .5) * 1.8 < r
        for a, b in ((-7, 3), (8, 1), (10, 5), (5, -5)):
            m |= np.hypot((xx - x - a * r / 4), yy - y - b * r / 4) < 1
        c.fill(m, 'slate', 1); c.fill(m & (noise(c.h, c.w, 5, 437) > .55), 'slate', 0)


def pinned(c, x, y, w, h, rows, key_, lean=0, tone=4):
    """A child's drawing pegged on the string by its top edge; `rows` are drawn two px in from its edge."""
    s = Cel(c.w, c.h)
    s.rect(x, y, x + w - 1, y + h - 1, C('ivory', tone)); s.rect(x + w - 1, y + 1, x + w - 1, y + h - 1, C('ivory', tone - 2)); s.rect(x, y + h - 1, x + w - 1, y + h - 1, C('ivory', tone - 2))
    s.map(x + 1, y + 2, rows, key_)
    out = Cel(c.w, c.h)
    sheared(out, s, np.round((np.arange(c.h) - y) * lean).astype(int))
    lay(c, lambda n: n.put(out, 0, 0), line=('hide', 0))
    a = x + w // 2 - 1
    c.rect(a, y - 2, a, y + 1, C(T, 5)); c.rect(a + 1, y - 2, a + 1, y + 1, C(T, 2))


CRAYON = {'r': C('red', 2), 'R': C('red', 1), 'b': C('blue', 2), 'B': C('blue', 1), 'g': C('grass', 3), 'G': C('grass', 1), 'y': C('straw', 3), 'Y': C('straw', 2), 'h': C('hide', 1), 'H': C('hide', 3), 't': C('tan', 3), 'n': C(OAK, 1),
          'o': C('tan', 2), 'w': C(P, 5), 'k': C('ink', 2), 'p': C('lilac', 2), 'P': C('lilac', 1), 's': C('mist', 2), 'S': C('mist', 0), 'q': C('ivory', 2)}


def wall_drawings():
    """Pegged on a string, the best in the middle: the courier, with a crown the size of a tooth and a bag the size of a cow."""
    c = Cel(82, 34)
    pinned(c, 3, 8, 14, 14, ['.....ss.....', '....skskyy..', '.....sss....', '.....ss.....', '.ssssss.....', 'sSsSsss.....', '.sssss......', '..y.y.......', 'gggggggggg..', '.g..gg..g...'], CRAYON, -.05)
    pinned(c, 19, 9, 13, 12, ['...s.......', '..s........', '...r.......', '..rrr......', '.rrrrr..g..', 'rrrrrrrggg.', '.bybyb..g..', '.bbnbb..n..'], CRAYON, .04)
    pinned(c, 34, 8, 20, 21, ['.....yy...........', '....nnnn..........', '...nnnnnn.........', '...ntktkn.........', '....tttt..HHHHHHH.', '....trrt.HhhhhhhhH', '..rrrrrrHHHHHHHHHH', '.rr.rrrrHHwwwwwHHH', 'tr..rrrrHHwrrrwHHH', '....rrrrHHwwrwwHHH', '...rrrrrHHwwwwwHHH', '...rrbbrHHHHHHHHHH', '....b..b.HHHHHHHH.', '....b..b...hhhh...', '...nn.nn..........', 'ggggggggggggggggg.'], CRAYON)
    pinned(c, 56, 9, 12, 13, ['..r.r.....', '.rrrrr....', '.rkrkr....', '.rrrrr..r.', '.rkkkrr.r.', '..rrrrrrr.', '.r.rrrrr..', '...r..r...', '...r..r...'], CRAYON, .05)
    pinned(c, 69, 8, 12, 16, ['....nn....', '...ntkt...', '.HHHHHHHH.', 'HHHHHHHHHH', 'HHwwwwwwHH', 'HHwwrrwwHH', 'HHwwwwwwHH', 'HHHHHHHHHH', 'HHHHHHHHHH', '.HHHHHHHH.', '...b..b...', '...n..n...'], CRAYON, -.04)
    out, facts = stand(c, 5, 0, hung=True)
    for x in range(2, 84):                                                    # the string: a line, not a rope
        y = 7 + round(2.2 * np.sin((x - 2) / 81 * np.pi))
        if out.c[y, x] == -1:
            out.dot(x, y, C('hide', 0)); out.dot(x, y + 1, C('pale', 1)) if out.c[y + 1, x] == -1 else None
    return out, facts


def map_reach():
    """The Reach, by the whole class, each the part they knew."""
    c = Cel(50, 34)
    yy, xx = grid_of(c)
    c.rect(2, 4, 47, 28, C('ivory', 3)); c.rect(2, 4, 47, 4, C('ivory', 4)); c.rect(47, 5, 47, 28, C('ivory', 1)); c.rect(2, 28, 47, 28, C('ivory', 1))
    q = noise(34, 50, 9, 441)
    land = (xx > 5) & (xx < 38 + q * 7) & (yy > 9 + q * 3) & (yy < 26) & ~((xx < 9) & (yy > 21))
    sea = (xx >= 34 + q * 9) & (yy > 11) & (xx < 46) & (yy < 27) & ~land
    c.fill(land, 'grass', 3); c.fill(land & ((xx + 2 * yy) % 5 == 0), 'grass', 4); c.fill(sea, 'blue', 3); c.fill(sea & ((yy + (xx // 3) % 2) % 4 == 0), 'blue', 2)
    c.map(4, 5, ['yyy..y', 'yyyy..', 'yyy.y.', '.y.y..', 'y..y..'], CRAYON)
    c.map(13, 6, ['..........P..........', '........PPPPP........', '.......PPwwwPP.......', '......PPwwwwwPP......', '.....PPPPPPPPPPP.....', '...PPPPpPPPPPpPPPP...', '..PPPPPPPPPPPPPPPPP..'], {'P': C('lilac', 1), 'p': C('lilac', 2), 'w': C(P, 5)})
    lay(c, lambda n: n.map(17, 5, ['.r.r......r..', '.rrrr...rrr..', '.rkrkrrrrrrr.', '.rrrrrrrrrrrr', '.rkrrkrrrr..r', '..kkkrrr.r...'], CRAYON), line=('red', 1))
    for x, y, r, w in ((9, 17, 'r', 'b'), (14, 19, 'B', 'y'), (10, 22, 'o', 'r')):
        c.map(x, y, ['..1..', '.111.', '11111', '.222.', '.2n2.'], {'1': CRAYON[r], '2': CRAYON[w], 'n': CRAYON['n']})
    lay(c, lambda n: n.map(21, 16, ['.HHH..', 'HHHHH.', 'HkHkHH', 'HHHHHH', 'yHHHHy', 'HyyyyH', '.HHHH.', '.k..k.'], CRAYON), line=('hide', 1))
    for x, y in ((29, 22), (31, 21), (33, 20), (32, 17), (30, 15), (28, 14), (18, 23), (26, 24), (22, 25), (19, 25)):
        c.dot(x, y, C('red', 1))
    c.map(38, 16, ['..w...', '.www..', '..n...', 'nnnnn.', '.nnn..'], CRAYON)
    for x, y in ((3, 5), (46, 5), (3, 27), (46, 27)):
        c.dot(x, y, C('red', 2)); c.dot(x, y + 1, C('red', 0))
    return stand(c, 3, 0, hung=True)


FROG = ['w...w', 'ggggg', '.ggg.', 'g...g']


def board_frogs():
    """A dozen frogs, all the same. They begin well."""
    c, yy, xx, cx, y1 = piece(2, 1, 20)
    for x0, x1 in ((7, 3), (26, 30)):
        lay(c, lambda n: rod(n, [(x0, 4), (x1, y1 - 1.4)], 1, T, 3), line=('ink', 0))
    lay(c, lambda n: (n.rect(2, 3, 31, 28, C(T, 3)), n.rect(2, 3, 31, 3, C(T, 5)), n.rect(2, 3, 2, 28, C(T, 4)), n.rect(31, 4, 31, 28, C(T, 1)), n.rect(4, 5, 29, 25, C('deep', 0)), n.rect(4, 5, 29, 5, C('ink', 2))))
    c.fill((xx > 4) & (xx < 29) & (yy > 5) & (yy < 25) & (noise(c.h, c.w, 8, 451, 5) > .6), 'deep', 1)
    k = {'g': C('mire', 4), 'w': C(P, 5), 'r': C('petal', 2)}
    for i in range(11):
        x, y = 5 + i % 4 * 6, 7 + i // 4 * 6
        if i < 6:
            c.map(x, y, FROG, k)
        elif i < 10:                                                          # its mouth has turned up, its legs have gone dancing
            c.map(x, y - i % 2, [['w...w', 'grrrg', '.ggg.', '.g..g'], ['w...w', 'rgggr', 'grrrg', 'g..g.'], ['.w.w.', 'ggggg', 'grrg.', 'g..gg']][i % 3], k)
        else:
            c.map(x, y, ['w...w', 'ggg'], k)
    c.rect(1, 26, 32, 28, C(T, 3)); c.rect(1, 26, 32, 26, C(T, 5)); c.rect(1, 28, 32, 28, C(T, 1))
    c.rect(20, 25, 23, 25, C(P, 5)); c.rect(9, 24, 13, 25, C('slate', 3)); c.rect(9, 25, 13, 25, C('slate', 2))
    return stand(c, 2, 1)


def desk_teacher(frame):
    """Everything on it has been taken from somebody. The frog is only till four o'clock."""
    c, yy, xx, cx, y1 = piece(2, 1, 13)
    c.rect(3, 19, 30, y1 - 1, C(OAK, 1)); c.rect(3, 19, 13, y1 - 1, C(OAK, 2)); c.rect(20, 19, 30, y1 - 1, C(OAK, 2)); c.rect(3, 19, 3, y1 - 1, C(OAK, 3))
    for x0, x1 in ((5, 12), (21, 28)):
        for y in (20, 25):
            c.rect(x0, y, x1, y + 3, C(OAK, 3)); c.rect(x0, y, x1, y, C(OAK, 4)); c.rect(x0, y + 3, x1, y + 3, C(OAK, 1)); c.rect((x0 + x1) // 2, y + 1, (x0 + x1) // 2 + 1, y + 1, C('gilt', 3))
    c.rect(14, 20, 19, y1, C('ink', 0)); c.rect(3, y1, 5, y1, C(OAK, 1)); c.rect(28, y1, 30, y1, C(OAK, 0))
    top(c, 1, 10, 32, 17, 461, 2, OAK, 3, (13,))
    glass = {'i': C('ice', 3), 'I': C('ice', 5), 'j': C('mist', 2), 'g': C('grass', 3), 'G': C('grass', 1), 'k': INK, 'c': C('tan', 3), 'C': C('tan', 1), 'w': C('water', 4)}
    lay(c, lambda n: n.map(4, 3, ['.cccCC.', '.jjjjj.', 'jImmmij', 'jImmmij', 'jgkgkij', 'jgggggj', 'jGgggGj', 'jwwwwwj', '.jjjjj.'], {**glass, 'm': C('mist', 4)}), line=('ink', 0))
    lay(c, lambda n: n.map(13, 11, ['o...o', 'oo.oo', '.ooo.', '..o..', '..o..'], {'o': C(T, 5)}), line=(OAK, 1)); c.line(13, 10, 17, 10, C('wine', 2))
    lay(c, lambda n: n.map(19, 12, ['..k..', 'rrrrr', 'yyyyy', '.rrr.', '..k..'], {'k': C('hide', 1), 'r': C('red', 2), 'y': C('straw', 3)}), line=(OAK, 1))
    c.rect(26, 14, 31, 15, C('gilt', 1)); c.rect(26, 14, 30, 14, C('gilt', 3))
    return c, candle(c, 28, 13, 6, frame)


def form(high, seed, slates):
    """A desk and its bench for three, seen from behind whoever sits there; `high` px off the ground."""
    c, yy, xx, cx, y1 = piece(3, 1, high)
    for x in (4, 24, 43):
        c.rect(x, 7, x + 2, y1 - 5, C(T, 1)); c.rect(x, 7, x, y1 - 5, C(T, 2))
    c.rect(5, y1 - 9 - high // 2, 44, y1 - 8 - high // 2, C(T, 1))
    top(c, 2, 1, 47, 6, seed, 2, T, 4)
    c.rect(2, 1, 47, 1, C(T, 2)); c.rect(3, 2, 46, 2, C(T, 3))                # the groove that keeps the chalk
    for i, what in enumerate(slates):
        x = 6 + i * 14
        if what == '-':
            continue
        lay(c, lambda n: (n.rect(x, 2, x + 9, 6, C('hide', 3)), n.rect(x + 1, 3, x + 8, 5, C('slate', 1))), line=(T, 1))
        c.map(x + 2, 3, {'s': ['w.w.w', '.....', 'w.w..'], 'f': ['.ww.w', 'wwww.', '.ww.w'], 'o': ['.ww..', 'w..w.', '.ww..'], 'z': ['wwww.', '.ww..', 'ww...'], '0': ['.....']}[what], {'w': C('ivory', 3)})
    for x in (15, 45):
        c.rect(x, 3, x + 1, 4, C('ink', 0)); c.dot(x, 3, C('slate', 3))       # an inkwell sunk in it
    by = y1 - 5 - high // 3
    c.rect(6, by + 3, 8, y1, C(T, 1)); c.rect(41, by + 3, 43, y1, C(T, 1)); c.rect(6, by + 3, 6, y1, C(T, 2)); c.rect(41, by + 3, 41, y1, C(T, 2))
    c.rect(3, by, 46, by + 2, C(T, 3)); c.rect(3, by, 46, by, C(T, 5)); c.rect(3, by + 3, 46, by + 3, C(T, 0)); worn(c, 3, 46, by, seed + 3, 9)
    for i in range(3):
        c.rect(8 + i * 14, by + 1, 14 + i * 14, by + 1, C(T, 4))              # sat smooth
    return stand(c, 3, 1)


def stove_tiles(frame):
    """Blue and white, from the coast, and never the same ship twice. The mittens belong to whoever they fit."""
    c, yy, xx, cx, y1 = piece(2, 1, 34)
    w = lambda t: C('ash', t)
    c.rect(18, 1, 23, 12, C(IRON, 2)); c.rect(18, 1, 18, 12, C(IRON, 4)); c.rect(23, 1, 23, 12, C(IRON, 0)); c.rect(17, 4, 24, 5, C(IRON, 3)); c.rect(17, 5, 24, 5, C(IRON, 1))
    c.rect(3, 13, 30, y1 - 2, w(4)); c.rect(3, 13, 3, y1 - 2, w(5)); c.rect(28, 13, 30, y1 - 2, w(3)); c.rect(30, 13, 30, y1 - 2, w(2))
    c.rect(1, 11, 32, 14, w(4)); c.rect(1, 11, 32, 11, w(5)); c.rect(1, 14, 32, 14, w(1)); c.rect(3, 15, 30, 15, w(2))
    b, l = C('blue', 1), C('blue', 2)
    ships = [['..b..', '.bb..', 'lllll', '.lll.'], ['.b.b.', '.bbb.', 'bbbbb', '..b..'], ['..b..', '.b.b.', '..b..', '..l..'], ['b...b', 'bb.bb', '.bbb.', '..l..'], ['..bb.', '.b...', 'lllll', '.lll.'], ['.bbb.', 'b.b.b', '.bbb.', '.b.b.']]
    k = 0
    for j, y in enumerate((17, 25, 33, 41)):
        for i, x in enumerate((4, 13, 22)):
            c.rect(x + 8, y - 1, x + 8, y + 6, w(2)); c.rect(x, y + 7 - 1, x + 7, y + 7 - 1, w(2)); c.rect(x, y - 1, x + 7, y - 1, w(5)) if j < 3 else None
            if not (i == 1 and j > 1) and not (j == 3):
                c.map(x + 1, y + 1, ships[k % 6], {'b': b, 'l': l}); k += 1
    m = (np.hypot((xx - 16.5) / 7, (yy - 39) / 6) < 1) & (yy <= 39) | (np.abs(xx - 16.5) < 7) & (yy > 39) & (yy < y1 - 3)
    c.fill(grow(m), IRON, 2); c.fill(m, 'ink', 0); q = m & (np.hypot((xx - 16.5) / 7, (yy - y1 + 3) / 11) < 1)
    c.fill(q, 'ember', 0); c.glow = np.where(q, C('ember', 1), c.glow)
    coals(c, 11, 22, y1 - 6, y1 - 4, frame, 471)
    fire(c, 16, y1 - 5, frame, .5, HEARTH)
    c.rect(1, y1 - 2, 32, y1, C('stone', 2)); c.rect(1, y1 - 2, 32, y1 - 2, C('stone', 4)); c.rect(1, y1, 32, y1, C('stone', 0)); c.rect(12, y1 - 2, 21, y1 - 2, C('ash', 3))
    c.line(2, 19, 31, 19, C('hide', 1))
    for x, r, n in ((6, 'madder', 0), (11, 'madder', 0), (23, 'woad', 1), (27, 'moss', 1)):
        lay(c, lambda s: s.map(x, 19, ['333.', '3222', '3222', '222.'], {q_: C(r, int(q_)) for q_ in '123'}), line=(('ash', 1)))
    return c


def globe_bitten():
    """The world as far as anybody has been. South of that, teeth."""
    c, yy, xx, cx, y1 = piece(1, 1, 16, 3)
    lay(c, lambda n: (rod(n, [(11, 23), (11, y1 - 3)], 1.2, T, 3), n.map(5, y1 - 3, ['....43322....', '..44.33.221..', '44...33...211', '4....3.....11'], {q: C(T, int(q)) for q in '1234'})), line=('ink', 0))
    r = np.hypot(xx - 11, yy - 11.5)
    ball(c, 11, 11.5, 8.4, 8.4, 'blue', (1, 2, 3, 3))
    land = (noise(c.h, c.w, 5, 487) > .52) & (r < 8.3)
    c.fill(land, 'grass', 3); c.fill(land & (xx + yy > 27), 'grass', 1); c.fill(land & (xx + yy < 17), 'grass', 4)
    bite = (r < 9) & ((np.hypot(xx - 18.8, yy - 13.4) < 2.5) | (np.hypot(xx - 16.4, yy - 16.6) < 2.9) | (np.hypot(xx - 12.9, yy - 18.9) < 2.5) | (xx + yy > 34))
    c.fill(grow(bite) & (r < 8.7), 'ivory', 4); c.fill(bite, 'hide', 1); c.fill(bite & (np.hypot(xx - 15.4, yy - 15.6) < 3.4), 'soil', 0); c.c = np.where(bite & (r > 7.2), -1, c.c)
    arm = (r > 9.2) & (r < 10.4) & ((yy < 12) | (xx > 11))                    # its brass arm
    c.fill(arm, 'gilt', 2); c.fill(arm & (xx + yy < 18), 'gilt', 3); c.fill(arm & (xx + yy > 28), 'gilt', 1)
    c.rect(10, 0, 12, 1, C('gilt', 3))
    return stand(c, 1, 1)


def bucket_leak(frame):
    """It came with the house."""
    c, yy, xx, cx, y1 = piece(1, 1, 40, 2)
    c.fill(ellipse(c.h, c.w, 11, y1 - 2, 9.4, 2.4) & (yy <= y1), 'sand', 0)
    b = poly(c.h, c.w, [(4, y1 - 13), (17, y1 - 13), (16, y1), (6, y1)])
    solid(c, b, T, 3, 1)
    for x in (7, 10, 13):
        c.rect(x, y1 - 11, x, y1, C(T, 1))
    for y in (y1 - 9, y1 - 3):
        c.fill(b & (yy == y), IRON, 3); c.fill(b & (yy == y + 1), IRON, 1)
    rim = ellipse(c.h, c.w, 10.5, y1 - 13, 7, 2.6)
    c.fill(rim, T, 4); water = ellipse(c.h, c.w, 10.5, y1 - 12.6, 5.6, 1.8)
    c.fill(water, 'water', 2); c.fill(water & (yy < y1 - 12), 'water', 3)
    if frame in (4, 5):
        c.fill(ellipse(c.h, c.w, 10.5, y1 - 12.6, (2.4, 4.4)[frame - 4], (1, 1.6)[frame - 4]) & ~ellipse(c.h, c.w, 10.5, y1 - 12.6, (1, 3.2)[frame - 4], (.4, 1)[frame - 4]) & water, 'water', 5)
    if frame == 4:
        c.dot(8, y1 - 17, C('water', 5)); c.dot(13, y1 - 16, C('water', 5))
    lay(c, lambda n: n.map(2, y1 - 14, ['4', '3', '3', '2'], {q: C(IRON, int(q)) for q in '234'}), line=('ink', 0))
    fell = (0, 0, 12, 27)
    if frame < 4:
        y = 2 + fell[frame]
        c.rect(10, y, 10, y + (1, 2, 4, 4)[frame], C('water', 4)); c.dot(10, y + (1, 2, 4, 4)[frame], C('water', 5))
    return c


def pegs_low():
    """A peg each, at the height of whoever it belongs to. One coat has not gone out."""
    c = Cel(34, 34)
    c.rect(2, 12, 31, 14, C(T, 3)); c.rect(2, 12, 31, 12, C(T, 5)); c.rect(2, 14, 31, 14, C(T, 1))
    for x in range(5, 31, 5):
        c.rect(x, 13, x, 15, C('gilt', 2)); c.dot(x, 13, C('gilt', 3))
    lay(c, lambda n: n.map(11, 14, ['....45....', '...5443...', '.55444433.', '5544444332', '54.4444.32', '54.44k4.32', '53.4444.32', '43.44k4.22', '...4443...', '..444432..', '..433332..'], {**{q: C('straw', int(q) - 1) for q in '2345'}, 'k': C('hide', 0)}), line=('hide', 0))
    lay(c, lambda n: n.map(24, 15, ['..3..', '.3.2.', '.3.2.', '33332', '3g222', '32222'], {'3': C('rust', 3), '2': C('rust', 2), 'g': C('gilt', 3)}), line=('hide', 0))
    lay(c, lambda n: n.map(3, 15, ['.332', '3322', '3.22', 'yy2.', '33yy', '3322', '3322', 'yy22', '33yy', '33.2', 'yy.2', '3.y.'], {'3': C('madder', 3), '2': C('madder', 2), 'y': C('straw', 2)}), line=('hide', 0))
    return stand(c, 2, 0, hung=True)


def shoes_row():
    """The indoor shoes, toes to the wall. The boots have gone out; so has one shoe."""
    c, yy, xx, cx, y1 = piece(2, 1, -2)
    c.rect(1, 6, 32, y1, C(T, 2)); c.rect(1, y1 - 1, 32, y1, C(T, 1)); c.rect(1, y1 - 3, 32, y1 - 3, C(T, 3)); c.rect(1, y1 - 2, 32, y1 - 2, C(T, 4)); c.rect(1, 6, 1, y1 - 3, C(T, 4))
    shoe = ['.33.', '3322', '3322', '3kk2', '2kk2', '.22.']
    for i, ramp in enumerate(('madder', 'woad', 'hide', 'moss')):
        x = 2 + i * 8
        for k in (0, 1):
            if (i, k) == (3, 1):
                continue
            key_ = {'3': C(ramp, 3), '2': C(ramp, 2), 'k': C('ink', 0)}
            lay(c, lambda n: n.map(x + k * 4 - (k and 1), 3 + (i == 2 and k), shoe, key_), line=('ink', 0))
    return stand(c, 2, 1)


def window_school(beans):
    """The tallest windows in the village. On the first one's sill six beans in six cups, and one is winning; on the other's what the class has found."""
    c = Cel(34, 34)
    c.rect(2, 3, 31, 24, C(T, 4)); c.rect(2, 3, 31, 3, C(T, 5)); c.rect(31, 4, 31, 24, C(T, 2)); c.rect(4, 5, 29, 22, C(OAK, 0))
    rows = ['aaabaaba', 'aababaab', 'ababbbab', 'bbbcbbcb', 'cggcccgg', 'gGgggGgG']
    glass = {**GLASS_IN, 'g': (C('grass', 4), C('blue', 0)), 'G': (C('grass', 3), C('ink', 2))}
    for j, row in enumerate(rows):
        for i, q in enumerate(row):
            for dy in range(3):
                for dx in range(3):
                    c.map(5 + i * 3 + dx + (i > 3), 5 + j * 3 + dy, [q], glass)
    for x in (16, 17):
        c.rect(x, 4, x, 22, C(T, 4 if x == 16 else 2))
    for y in (11, 17):
        c.rect(5, y, 15, y, C(T, 3)); c.rect(18, y, 28, y, C(T, 3))
    for x in (10, 23):
        c.rect(x, 5, x, 22, C(T, 3))
    c.rect(1, 23, 32, 24, C(T, 4)); c.rect(1, 23, 32, 23, C(P, 4)); c.rect(2, 25, 31, 25, C(T, 0))
    for i, h in enumerate((3, 4, 2, 9, 3, 1) if beans else ()):
        x = 4 + i * 5
        c.rect(x, 20, x + 2, 22, C('tan', 3)); c.rect(x + 2, 20, x + 2, 22, C('tan', 1)); c.rect(x + 1, 20 - h, x + 1, 19, C('grass', 2)); c.dot(x, 20 - h, C('grass', 4)); c.dot(x + 2, 20 - h + (h > 2), C('grass', 4))
        if h > 5:
            c.dot(x + 2, 14, C('grass', 4)); c.dot(x, 16, C('grass', 4)); c.dot(x + 2, 18, C('grass', 3))
    if not beans:                                                             # a paper boat, a shell, a good stone
        c.map(6, 18, ['...5...', '..554..', '..554..', '4444333', '.44333.'], {q: C('ivory', int(q) - 1) for q in '345'}); c.map(20, 20, ['.pP.', 'pPpq', '.pq.'], {'p': C('petal', 2), 'P': C('petal', 3), 'q': C('petal', 1)}); c.map(26, 20, ['.43', '4332', '.22'], {q: C('slate', int(q)) for q in '234'})
    return (lambda cels, facts: (cels, dict(facts, panes=[7, 7, 24, 18])))(*stand(c, 2, 0, hung=True))


def shelf_slates():
    """Slates by size, chalk by colour, and a clay animal which its maker says is you."""
    c, yy, xx, cx, y1 = piece(2, 1, 12)
    c.rect(2, 9, 31, y1, C(T, 2)); c.rect(4, 11, 29, y1 - 2, C('ink', 0)); c.rect(2, 9, 2, y1, C(T, 4)); c.rect(31, 9, 31, y1, C(T, 0))
    c.rect(3, 19, 30, 20, C(T, 3)); c.rect(3, 19, 30, 19, C(T, 5)); c.rect(3, 20, 30, 20, C(T, 1))
    for i in range(7):
        x = 5 + i * 2 + (i > 3)
        c.rect(x, 12 + i % 3 % 2, x, 18, C('hide', 3)); c.rect(x + 1, 13 + i % 3 % 2, x + 1, 18, C('slate', 2))
    books(c, 21, 18, (2, 3, 2), 491, 6)
    for x, r in ((5, 'red'), (11, 'blue'), (17, 'straw'), (23, 'petal')):
        c.rect(x, 24, x + 4, y1 - 3, C('hide', 3)); c.rect(x, 24, x + 4, 24, C('hide', 4)); c.rect(x + 4, 25, x + 4, y1 - 3, C('hide', 1)); c.rect(x + 1, 22, x + 1, 23, C(r, 3)); c.rect(x + 3, 21, x + 3, 23, C(r, 2))
    c.rect(1, 8, 32, 10, C(T, 3)); c.rect(1, 8, 32, 8, C(T, 5)); c.rect(1, 10, 32, 10, C(T, 1))
    lay(c, lambda n: n.map(4, 1, ['.33....3', '3333..3.', '.k33333.', '..33332.', '..32232.', '..3..2..'], {'3': C('tan', 3), '2': C('tan', 1), 'k': INK}), line=('ink', 0))
    lay(c, lambda n: (n.map(23, 3, ['5444', '4333', '4332', '4332', '.22.'], {q: C('ash', int(q)) for q in '2345'}), n.line(24, 2, 23, -1, C(T, 4)), n.line(25, 2, 27, 0, C(T, 5))), line=('ink', 0))
    c.dot(23, 0, C('red', 2)); c.dot(27, 0, C('blue', 2))
    return stand(c, 2, 1)


def cushion_cat():
    """The cat's place in class. It has a dent in it, a patch and hairs."""
    c, yy, xx = canvas(26, 17)
    r = np.hypot((xx - 12.5) / 11.4, (yy - 7) / 5.5)
    c.fill(move(r < 1, 0, 2), 'madder', 0); c.fill(move(r < 1, 0, 1), 'madder', 1); c.fill(r < 1, 'madder', 2)
    c.fill((r < 1) & ~move(r < 1, 0, 1), 'madder', 3); c.fill((r < .72) & ~move(r < .72, 0, 1), 'madder', 1); c.fill((r < .72) & ~move(r < .72, 0, -1), 'madder', 3)
    c.rect(16, 6, 20, 9, C('woad', 2)); c.rect(16, 9, 20, 9, C('woad', 1))
    for x, y in ((16, 6), (20, 6), (18, 5), (16, 9), (20, 9), (18, 10), (15, 8), (21, 8)):
        c.dot(x, y, C('ivory', 3))
    for x, y in ((9, 7), (11, 9), (13, 6), (7, 8)):
        c.dot(x, y, C('tan', 3))
    return done(c, 13, cells=[1, 1], flat=True)


def rug_story():
    """Where the story is told, last thing before the bell. A place each, and the book left open at the good part."""
    c, yy, xx = canvas(110, 64)
    q = noise(64, 110, 11, 541, 4)
    field = (xx > 13) & (xx < 96) & (yy > 9) & (yy < 53)
    c.rect(6, 5, 103, 58, C('ink', 0)); c.rect(6, 4, 103, 57, C('woad', 0)); c.fill(field, 'woad', 1)
    c.fill(field & (yy % 9 == 3), 'woad', 0)                                    # its weave, in long quiet bands
    for x0, x1, y in ((10, 99, 7), (10, 99, 55)):
        c.rect(x0, y, x1, y, C('ivory', 2))
    for x in (10, 99):
        c.rect(x, 7, x, 55, C('ivory', 2))
    for x in (17, 92):                                                        # a row of diamonds down each end
        for y in range(14, 51, 9):
            c.map(x - 2, y - 2, ['..o..', '.owo.', 'ow.wo', '.owo.', '..o..'], {'o': C('straw', 1), 'w': C('ivory', 2)})
    for y in range(5, 58, 2):
        n = 2 + (y * 7) % 3
        c.rect(6 - n, y, 5, y, C('ivory', 2 if y % 4 else 1)); c.rect(104, y, 103 + n, y, C('ivory', 2 if y % 4 else 1))
    for x, y in ((30, 21), (32, 43), (57, 47), (55, 25)):                       # sat thin, in a half ring: a few threads show
        c.fill(field & (np.hypot((xx - x) / 13, (yy - y) / 8) < 1) & (yy % 3 == 1) & (q > .42), 'woad', 2)
    for x, y, ramp, t in ((30, 20, 'straw', 1), (32, 42, 'moss', 2), (57, 46, 'ivory', 2)):
        r = np.hypot((xx - x) / 7.4, (yy - y) / 4.4)
        c.fill(move(r < 1, 0, 2), ramp, max(t - 2, 0)); c.fill(move(r < 1, 0, 1), ramp, t - 1); c.fill(r < 1, ramp, t); c.fill((r < 1) & ~move(r < 1, 0, 1), ramp, t + 1)
        c.rect(x - 1, y, x, y, C(ramp, t - 1)); c.dot(x, y + 1, C(ramp, t + 1))
    lay(c, lambda n: n.map(74, 36, ['.55555.555555.', '554444543ggg45', '54kk445.gGGg45', '544444543gyg45', '54kkk4543ggg45', '544444544bbb45', '54kk4454bbbb45', '55555545555555', 'rRRRRRkRRRRRRr'],
          {'5': C('ivory', 4), '4': C('ivory', 3), '3': C('ivory', 2), '.': C('ivory', 4), 'k': C('hide', 2), 'g': C('grass', 2), 'G': C('grass', 3), 'y': C('red', 2), 'b': C('blue', 2), 'r': C('wine', 1), 'R': C('wine', 2)}), line=('ink', 1))
    a, b = xx - 6, yy - 49                                                    # one corner folds over, whatever is put on it
    c.fill((a >= 0) & (a < 11) & (b > -2) & (b < a + 1), 'ink', 0); c.c = np.where((b > a) & (yy > 48) & (xx < 17), -1, c.c)
    c.fill((a >= 0) & (a < 10) & (b >= 0) & (b <= a), 'woad', 2); c.fill((a >= 0) & (a < 10) & (b == a), 'woad', 3); c.fill((a > 2) & (a < 10) & (b >= 0) & (b < a - 1) & (yy % 3 == 0), 'woad', 1)
    return done(c, 54, cells=[6, 4], flat=True)


def dragon_play():
    """For the play. It is three sacks, a curtain and a soap box, takes four to walk, and has been told to look fierce."""
    c, yy, xx, cx, y1 = piece(3, 1, 16)
    for i, (x, r, ramp, t) in enumerate(((42, 5, 'woad', 2), (34, 8, 'moss', 3), (23, 10, 'madder', 2))):
        hump = (np.hypot((xx - x) / (r + 1.5), (yy - y1 + 1) / (r * 1.75)) < 1) & (yy <= y1 - 1)
        body = Cel(c.w, c.h)
        body.fill(hump, ramp, t); body.fill(hump & (np.hypot((xx - x + 2) / (r + 1.5), (yy - y1 + 2) / (r * 1.75)) < .72), ramp, t + 1 if t < 3 else t); body.fill(hump & (xx > x + r * .55), ramp, t - 1)
        for a, b in ((-.4, .5), (.2, .8), (.35, .35)):                        # patches, and the stitches that hold them
            u, v = int(x + a * r), int(y1 - b * r * 1.5)
            body.fill(hump & (np.abs(xx - u) < 2.4) & (np.abs(yy - v) < 2), 'hide', 3); body.dot(u - 3, v, C('ivory', 3)); body.dot(u + 3, v, C('ivory', 3))
        lay(c, lambda n: n.put(body, 0, 0), line=('ink', 0))
        top_ = y1 - 1 - int(r * 1.75)
        lay(c, lambda n: n.map(x - 2, top_ - 2, ['..5..', '.554.', '55443'], {q: C('ivory', int(q) - 1) for q in '345'}), line=('ink', 0))
    lay(c, lambda n: (n.rect(3, 13, 18, 22, C('madder', 3)), n.rect(3, 13, 18, 13, C('madder', 4)), n.rect(17, 14, 18, 22, C('madder', 1)), n.rect(2, 26, 17, 29, C('madder', 2)), n.rect(2, 29, 17, 29, C('madder', 1)), n.rect(3, 23, 17, 25, C('ink', 0))), line=('ink', 0))
    for x in (4, 8, 12):
        c.map(x, 23, ['555', '.5.'], {'5': C(P, 5)}); c.dot(x + 2, 25, C(P, 4)); c.dot(x + 3, 25, C(P, 4))
    c.map(3, 26, ['.w.w.w.w'], {'w': C('petal', 2)})
    for x, big in ((6, 2.6), (13, 2.2)):                                      # two buttons, not from one coat
        c.fill(np.hypot(xx - x, yy - 17) < big, 'gilt' if big > 2.4 else 'ivory', 3); c.rect(x, 17, x + (big > 2.4) * 0, 17, INK)
    for x in (4, 14):
        lay(c, lambda n: n.map(x, 7, ['..4', '.43', '.43', '443', '433'] if x < 9 else ['4..', '34.', '34.', '344', '334'], {q: C('ivory', int(q)) for q in '34'}), line=('ink', 0))
    for x in (6, 13, 27, 38):                                                 # whoever was in it left their shoes
        c.rect(x, y1 - 1, x + 2, y1, C('hide', 1)); c.rect(x, y1 - 1, x + 1, y1 - 1, C('hide', 3))
    return stand(c, 3, 1)


def hopscotch_floor():
    """Chalk, and forbidden indoors. It is redrawn every morning before Ana is in."""
    c, yy, xx = canvas(26, 58)
    k = C('ivory', 3)
    def box(x, y, w, h):
        for a in range(x, x + w):
            for b in (y, y + h - 1):
                c.dot(a, b, k if (a * 7 + b * 3) % 5 else -1)
        for b in range(y, y + h):
            for a in (x, x + w - 1):
                c.dot(a, b, k if (a * 3 + b * 5) % 6 else -1)
    for x, y in ((8, 46), (8, 36), (3, 26), (13, 26), (8, 16)):
        box(x, y, 10, 10)
    arc_ = np.abs(np.hypot((xx - 12.5) / 1.1, yy - 15) - 9) < .7
    c.fill(arc_ & (yy < 16), 'ivory', 3)
    c.map(10, 9, ['.y.y.', '.....', 'y...y', '.yyy.'], {'y': C('straw', 3)})
    for n, (x, y) in enumerate(((12, 50), (11, 40), (6, 30), (16, 30), (11, 20))):
        for i in range(n + 1):
            c.dot(x + i % 3 * 2 - 1, y + i // 3 * 2, C('straw', 3))
    c.map(15, 50, ['.32', '321'], {q: C('ash', int(q)) for q in '123'})
    return done(c, 13, cells=[2, 3], flat=True)


LOOKS = {
    'maren': (maren_wall, lambda c, w: tomettes(c, 161, w), 'timber'),
    'school': (school_wall, school_floor, 'timber'),
}
SHELLS = {  # look, the room's cells, its fires (px from the inner wall's left end), the cells feet go to, the door's column
    'maren': ('maren', 18, 12, [104], [(8, 4), (12, 6), (4, 5)], 8),
    'school': ('school', 24, 13, [304], [(9, 4), (15, 5), (4, 4)], 8),
}


def burning(draw, n, w, d, **facts):
    """A piece drawn `n` times, its flame where the first has it."""
    cels = [draw(i) for i in range(n)]
    return stand([c for c, _ in cels], w, d, **{'flame': cels[0][1], **facts})


PIECES = {
    'hearth_maren': lambda: burning(hearth_maren, 6, 3, 1, flame=[24, 51], burns='hearth', candles=[hearth_maren(0)[1]], steam=[29, 41]),
    'hearthstone': hearthstone, 'bed_quilt': bed_quilt, 'covers_quilt': lambda: covers_wide(bed_quilt(), 12, 23, 39),
    'chair_hers': chair_hers, 'chair_other': chair_other, 'letters_wall': letters_wall, 'table_letter': lambda: burning(table_letter, 4, 2, 1),
    'window_maren': window_maren, 'slate_lights': slate_lights, 'birch_pot': birch_pot, 'rug_rag': rug_rag, 'dresser_maren': dresser_maren, 'basket_squares': basket_squares,
    # Aske's
    'star': star_room, 'stars_wall': stars_wall,
    'loft_glass': loft_glass, 'window_moon': window_moon, 'clock_sky': lambda: stand([clock_sky(i) for i in range(8)], 1, 1, fps=5),
    'stove_aske': lambda: stand([stove_aske(i) for i in range(6)], 1, 1, flame=[12, 41], burns='hearth', steam=[5, 19]), 'table_cups': lambda: burning(table_cups, 4, 1, 1),
    'bed_aske': bed_aske, 'covers_aske': lambda: bedclothes(bed_aske, 2, 15, 22, 39, ('plaster', 4)), 'desk_charts': lambda: burning(desk_charts, 4, 3, 1),
    'sphere_brass': lambda: stand([sphere_brass(i) for i in range(6)], 1, 1, fps=2), 'bench_lamps': lambda: burning(bench_lamps, 4, 2, 1), 'trunk_pass': trunk_pass, 'rug_sun': rug_sun,
    # the school's
    'wall_drawings': wall_drawings, 'map_reach': map_reach, 'board_frogs': board_frogs, 'desk_teacher': lambda: burning(desk_teacher, 4, 2, 1),
    'form_small': lambda: form(2, 501, 'fs0'), 'form_middle': lambda: form(6, 511, 'o-z'), 'form_tall': lambda: form(11, 521, '-s-'),
    'stove_tiles': lambda: stand([stove_tiles(i) for i in range(6)], 2, 1, flame=[16, 44], burns='hearth'), 'globe_bitten': globe_bitten,
    'bucket_leak': lambda: stand([bucket_leak(i) for i in (0, 0, 0, 1, 1, 2, 3, 4, 5, 6, 6, 6)], 1, 1, fps=9), 'pegs_low': pegs_low, 'shoes_row': shoes_row, 'window_beans': lambda: window_school(True), 'window_finds': lambda: window_school(False), 'cushion_cat': cushion_cat, 'rug_story': rug_story, 'dragon_play': dragon_play,
    'shelf_slates': shelf_slates, 'hopscotch_floor': hopscotch_floor,
}


def everything():
    rooms.LOOKS.update(LOOKS)
    rooms.SHELLS.update(SHELLS)
    return {**{name: rooms.shell(name) for name in SHELLS}, **{name: draw() for name, draw in PIECES.items()}}


if __name__ == '__main__':
    pack('indoors_maren', everything())

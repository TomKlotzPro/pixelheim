"""Inside the quarter over the river (assets/data/homes_quarter.json): the bakery and the three tall houses, each room's shell and what only
that room has.

python -B indoors_quarter.py: draws them all again from nothing: indoors_quarter.png, _lit.png and .json."""
import rooms
from furniture import *
from homes import bricks
from rooms import grid_of, plate, rail, skirting, stud

NIGHT = {5: ('blue', 1), 4: ('blue', 1), 3: ('blue', 0), 2: ('ink', 2)}       # a pane's tones by day, and what each is after dark


def limed(c, y0, y1, seed, ramp='sand', t=3):
    """Lime with a colour in it, trowelled in wide sweeps, darker under the beam and at its foot."""
    yy, xx = grid_of(c)
    m = (yy >= y0) & (yy <= y1)
    n = .7 * noise(c.h, c.w, 40, seed, 9) + .3 * noise(c.h, c.w, 10, seed + 1, 4)
    dull = (n < .3) | (yy < y0 + 2 + (noise(c.h, c.w, 25, seed + 3) - .3) * 6) | (yy > y1 - (noise(c.h, c.w, 13, seed + 2) - .4) * 5)
    c.fill(m, ramp, t); c.fill(m & (tidy((n > .63).astype(int), m, 2) > 0), ramp, t + 1); c.fill(m & (tidy(dull.astype(int), m, 2) > 0), ramp, t - 1)


def panes(c, x, y, w, h, wide, high, seed, split=0):
    """Old glass between lead: `wide` x `high` a pane, no two of one tint, a slant of light across it; at night the dark is in it.
    `split`: the column of the mullion."""
    g = rng(seed)
    lead = lambda i, j: i % (wide + 1) == wide or j % (high + 1) == high
    tint = g.choice([5, 4, 4, 4, 3, 3], (h // high + 2, w // wide + 2))
    for j in range(h):
        for i in range(w):
            if split and i in (split, split + 1):
                continue
            t = int(tint[j // (high + 1), i // (wide + 1)])
            t = min(5, t + ((i + j) % 23 in (4, 5, 6, 10)))
            day, night = (C('soot', 2), C('ink', 0)) if lead(i, j) else (C('mist', t), C(*NIGHT[t]))
            c.dot(x + i, y + j, day); c.glow[y + j, x + i] = night


def casement(x0, x1, y0, y1, cells, ramp, seed, wide=3, high=3, split=0, sill=True):
    """A window in the back wall on `cells`: its frame's box, its glass within. Returns the canvas, the panes' box."""
    c = Cel(cells * 16 + 2, 34)
    c.rect(x0, y0, x1, y1, C(ramp, 3)); c.rect(x0, y0, x1, y0, C(ramp, 4)); c.rect(x0, y0, x0, y1, C(ramp, 4)); c.rect(x1, y0 + 1, x1, y1, C(ramp, 1)); c.rect(x0 + 2, y0 + 2, x1 - 2, y1 - 1, C(ramp, 0))
    box = [x0 + 3, y0 + 3, x1 - x0 - 5, y1 - y0 - 4]
    panes(c, *box, wide, high, seed, split)
    if split:
        c.rect(box[0] + split, box[1], box[0] + split, y1 - 1, C(ramp, 4)); c.rect(box[0] + split + 1, box[1], box[0] + split + 1, y1 - 1, C(ramp, 2))
    if sill:
        c.rect(x0 - 1, y1, x1 + 1, y1 + 1, C(ramp, 4)); c.rect(x0 - 1, y1 + 1, x1 + 1, y1 + 2, C(ramp, 2)); c.rect(x0 - 1, y1 + 2, x1 + 1, y1 + 2, C(ramp, 1))
    return c, box


def window(c, cells, box, **facts):
    """Hung, with the box of its glass in the finished picture: the day comes in by it."""
    c, said = hang(c, cells)
    return c, dict(said, panes=[box[0] + 2, box[1] + 2, *box[2:]], **facts)


# ---- the bakery: honey lime over brick, clay underfoot, and the back of an oven whose mouth is in the street


def bakery_wall(c):
    """Honey lime between oak posts, brick to the height of a flour sack."""
    limed(c, 5, 20, 611)
    yy, xx = grid_of(c)
    bricks(c, (yy >= 22) & (yy <= 30), 612, 2)
    c.shade((yy == 23), -1)
    rail(c, 20, 'oak', 3); plate(c, 613, 'oak', 2); c.rect(0, 31, c.w - 1, 31, C('tile', 0))
    for n, x in enumerate((1, 197, 249)):
        stud(c, x, 5, 31, 614 + n, 0, 'oak', 3)


SOLE = ['.o.', 'ooo', 'ooo', '.o.', '...', '.oo', '.oo']
PAW = ['o.o', '...', 'ooo', '.o.']


def clay_floor(c, worn):
    """Six-sided clay tiles, no two fired quite alike, and flour trodden over them: round the table, before the trough, and out by the door."""
    yy, xx = grid_of(c)
    g = rng(621)
    best, tile = np.full((c.h, c.w), 1e9), np.zeros((c.h, c.w), int)
    for i in range(-1, c.w // 9 + 2):
        for j in range(-1, c.h // 10 + 2):
            d = (xx - i * 9) ** 2 + ((yy - j * 10 - (i % 2) * 5) * 1.04) ** 2
            tile = np.where(d < best, (i + 1) * 40 + j + 1, tile); best = np.minimum(best, d)
    many = (c.w // 9 + 5) * 40
    drift = noise(c.h, c.w, 60, 622, 34)                                      # the kiln's own weather: whole patches of one tint
    tint = np.zeros(many)
    np.maximum.at(tint, tile.ravel(), drift.ravel())
    fired = (tint + g.random(many) * .42 - .21)[tile]
    c.fill(np.ones_like(tile, bool), 'rust', 2); c.fill(fired < .43, 'tread', 1); c.fill(fired > .74, 'tread', 2)
    joint = (tile != move(tile, -1, 0, -9)) | (tile != move(tile, 0, -1, -9))
    lit = (tile != move(tile, 1, 0, -9)) | (tile != move(tile, 0, 1, -9))
    used = np.zeros(many)
    np.maximum.at(used, tile.ravel(), worn.ravel())
    c.fill(((used + g.random(many) * .3) > 1.0)[tile], 'tread', 3)
    c.shade(lit & ~joint & (g.random(many) < .3)[tile], 1); c.fill(joint, 'rust', 1)
    ones = np.ones_like(joint)
    dust = np.zeros((c.h, c.w))
    for x, y, rx, ry in ((152, 72, 58, 28), (28, 60, 36, 16), (30, 110, 34, 14)):  # round the table, before the trough, by the sacks
        dust = np.maximum(dust, 1.25 - np.hypot((xx - x) / rx, (yy - y) / ry))
    way = np.abs(yy - 66 - (xx - 50) * .1 - np.sin(xx / 13) * 3) / 9
    dust = np.maximum(dust, np.where((xx > 50) & (xx < 120), .98 - way * .4, 0))
    dust = dust + (noise(c.h, c.w, 13, 624, 7) - .5) * .8 + (noise(c.h, c.w, 5, 625, 3) - .5) * .5
    for least, ramp, t in ((.66, 'tread', 3), (.86, 'ivory', 1), (1.06, 'ivory', 2)):
        on = tidy((dust > least).astype(int), ones, 1) > 0
        c.fill(on & ~joint, ramp, t); c.shade(on & joint, 1)
    for x, y in zip(g.integers(4, c.w - 4, 900), g.integers(2, c.h - 2, 900)):   # and what is still in the air of it
        if .3 < dust[y, x] < 1.1 and not joint[y, x]:
            c.dot(int(x), int(y), C('ivory', 2 + int(dust[y, x] > .8)))
    for k in range(8):                                                        # her clogs, from the trough to the door
        c.map(int(58 + k * 5.6) + (k % 2) * 5, int(78 + k * 5.8), SOLE, {'o': C('ivory', 3 if k < 3 else 2 if k < 6 else 1)}, k % 2 > 0)


def oven_back(frame):
    """What comes through the wall of an oven whose mouth is in the street: a great limed shoulder, warm at every hour, and the little iron
    door she looks in by. Dough rises on its bench; so do her stockings, in a way."""
    c, yy, xx, cx, y1 = piece(5, 2, 40, 3)
    dx = np.abs(xx - cx)
    g = rng(631)
    breast = (dx <= 17) & (yy >= 1) & (yy <= y1 - 36)                         # the flue, up into the beam
    c.fill(breast, 'plaster', 2); c.fill(breast & (xx < cx - 12), 'plaster', 3); c.fill(breast & (xx > cx + 11), 'plaster', 1)
    c.fill(breast & (yy < 12 + (noise(c.h, c.w, 7, 632) - .5) * 7), 'plaster', 1); c.rect(cx - 17, 1, cx + 17, 5, C('tile', 2)); c.rect(cx - 17, 1, cx + 17, 1, C('tile', 4)); c.rect(cx - 17, 6, cx + 17, 6, C('plaster', 0))
    for x in range(cx - 11, cx + 17, 6):
        c.rect(x, 1, x, 5, C('tile', 1))
    c.rect(cx - 13, 3, cx + 13, 6, INK); c.rect(cx - 13, 6, cx + 13, 6, C('soot', 0))
    curve = lambda deep, half, p=3.2: np.round(deep * (dx / half) ** p)
    front = y1 - curve(9, 41)
    seat = (dx <= 41) & (yy <= front) & (yy > front - 12)                      # the bench round its foot: what it shows us, then its top
    ledge = (dx <= 41) & (yy <= front - 12) & (yy > front - 20)
    bricks(c, seat, 633, 2); c.fill(seat & (yy > front - 11) & (noise(c.h, c.w, 14, 634, 6) > .42), 'plaster', 2)
    c.shade(seat & (xx > cx + 26), -1); c.fill(seat & (yy == front), 'tile', 0)
    c.fill(ledge, 'stone', 4); c.fill(ledge & (yy == front - 12), 'stone', 5); c.fill(seat & (yy == front - 11), 'stone', 2)
    for k in (-31, -13, 9, 27):
        c.fill(ledge & (xx == cx + k), 'stone', 2)
    base = y1 - 16 - curve(8, 35)
    cy = y1 - 27
    dome = ((np.hypot(dx / 35, (yy - cy) / 27) < 1) & (yy <= cy) | (dx <= 34.6) & (yy > cy)) & (yy <= base)
    q = np.hypot((xx - cx) / 35 + .42, (yy - cy) / 30 + .5)
    c.fill(grow(dome) & ~dome & (yy < base), 'plaster', 1)
    c.fill(dome, 'plaster', np.select([q < .5, q < 1.02, q < 1.36], [4, 3, 2], 1)); c.fill(dome & (yy > base - 2), 'plaster', 1)
    for x, y, rx, ry in ((cx - 23, cy - 9, 7, 4), (cx - 28, cy + 7, 5, 4)):    # where the lime has come away
        gone = dome & (np.hypot((xx - x) / rx, (yy - y) / ry) + (noise(c.h, c.w, 5, 635 + x, 3) - .5) * .9 < 1)
        bricks(c, gone, 636 + x, 2 - (x > cx)); c.fill(dome & ~gone & move(gone, 0, 1), 'plaster', 4)
    # the door she looks in by, and the light that has got out of it
    hy = y1 - 31
    warm = dome & (np.hypot((xx - cx) / 21, (yy - hy - 1) / 17) + (noise(c.h, c.w, 9, 637) - .5) * .12 < 1)
    c.fill(warm, 'pale', 4); c.fill(warm & (np.hypot((xx - cx) / 16, (yy - hy - 2) / 13) < 1), 'pale', 3)
    mouth = (dx <= 9) & (yy >= hy) & (yy <= hy + 9) | (np.hypot(dx, (yy - hy) * 1.05) < 9.4) & (yy < hy)
    ring = grow(grow(grow(mouth))) & (yy <= hy + 9)
    turn = np.degrees(np.arctan2(hy - yy, cx - xx))
    c.fill(grow(ring) & (yy <= hy + 9), 'tile', 1); c.fill(ring, 'tile', np.where(xx < cx + 2, 4, 3) - np.where(yy < hy, (turn + 10) // 20 % 2, yy // 4 % 2).astype(int)); c.fill(mouth, 'ink', 0)
    heat = np.hypot((xx - cx) / 11, (yy - hy - 8) / 14)
    for r, t in ((1.1, 1), (.8, 2), (.5, 3)):
        m = mouth & (heat < r)
        c.fill(m, 'ember', t); c.glow = np.where(m, C('ember', t), c.glow)
    coals(c, cx - 8, cx + 8, hy + 6, hy + 9, frame, 638, 1.2)
    fire(c, cx, hy + 7, frame, .78)
    c.rect(cx - 14, hy + 10, cx + 14, hy + 12, C('stone', 3)); c.rect(cx - 14, hy + 10, cx + 14, hy + 10, C('stone', 5)); c.rect(cx - 14, hy + 12, cx + 14, hy + 12, C('stone', 1))
    lay(c, lambda n: n.map(cx - 21, hy - 7, ['.cdd..', 'cddcc.', 'ddcccb', 'dbbbbb', 'dccccb', 'dccccb', 'dcaccb', 'dccccb', 'dccccb', 'dbbbbb', 'dccccb', 'dccccb', 'dcccbb', '.ccbb.', '...b..'], K))   # its door, open to the left
    # the shelf over it
    c.rect(cx - 25, 15, cx + 25, 18, C('oak', 3)); c.rect(cx - 25, 15, cx + 25, 15, C('oak', 5)); c.rect(cx - 25, 18, cx + 25, 18, C('oak', 1)); worn_(c, cx - 25, cx + 25, 15, 639)
    c.fill(dome & (yy >= 19) & (yy < 21) & (dx < 25), 'plaster', 1)
    for x in (cx - 20, cx + 18):
        c.map(x, 19, ['332', '32.', '2..'] if x < cx else ['332', '.32', '..2'], {q: C('oak', int(q)) for q in '23'})
    lay(c, lambda n: n.map(cx - 23, 6, ['..44..', '.4443.', '233332', '.4433.', '444332', '443332', '443322', '433322', '.2222.'], {q: C('slate', int(q)) for q in '234'}))      # salt
    lay(c, lambda n: n.map(cx - 14, 9, ['.55555.', '5444443', '.4zz43.', '.4zz33.', '.44333.', '..333..'], {**{q: C('ivory', int(q) - 1) for q in '345'}, 'z': C('slate', 2)}))
    lay(c, lambda n: n.map(cx + 12, 7, ['.3333.', '333332', '.2222.', '434342', '343432', '434332', '343322', '.3222.'], {q: C('thatch', int(q)) for q in '234'}))         # yeast, in straw
    f = candle(c, cx + 3, 14, 5, frame); c.map(cx + 1, 14, ['888876'], K)
    # on the bench: four loaves rising under their cloth, and stockings on a string
    for x, y, deep in ((cx - 37, y1 - 27, 0), (cx + 25, y1 - 27, 0), (cx - 24, y1 - 22, 1), (cx + 13, y1 - 22, 1)):
        lay(c, lambda n: n.map(x, y, ['...5555...', '.55555544.', '5555555443', '5445544433', '3232323231', '2323232321', '.32323231.', '..222211..'], {**{q: C('thatch', int(q)) for q in '123'}, '5': C('plaster', 4 + deep), '4': C('plaster', 3)}))
    c.line(cx + 20, cy - 13, cx + 34, cy - 1, C('hide', 4))
    for x, y, t in ((cx + 23, cy - 9, 3), (cx + 29, cy - 4, 2)):
        lay(c, lambda n: n.map(x, y, ['444', '333', '432', '432', '4432', '.432'], {q: C('slate', max(0, int(q) - 3 + t)) for q in '234'}), line=('plaster', 1))
    return c, f


def worn_(c, x0, x1, y, seed):
    worn(c, x0, x1, y, seed, 9)


def bed_flour():
    """Her bed, with its flank against the oven: the cover is eleven flour sacks and two of Odette's aprons."""
    c, y1, x1 = bed_frame(6, 0, 'oak')
    c.map(7, 4, ['.5.5.', '54545', '.444.', '..4..'], {'5': C('gilt', 3), '4': C('gilt', 2)})
    pillow(c, 4, 8, x1 - 2, 13)
    c.rect(3, 14, x1 - 1, 17, C('plaster', 3)); c.rect(3, 17, x1 - 1, 17, C('ivory', 1)); c.rect(3, 14, 10, 14, C('plaster', 4))
    patch = [[('canvas', 4), ('slate', 3), ('canvas', 5)], [('madder', 2), ('canvas', 4), ('slate', 2)], [('canvas', 5), ('canvas', 3), ('madder', 3)]]
    for j in range(3):
        for i in range(3):
            ramp, t = patch[j][i]
            a, b = 3 + i * 4 + (j == 1), 18 + j * 4
            c.rect(a, b, min(x1 - 1, a + 4), min(y1 - 6, b + 3), C(ramp, t)); c.rect(a, b, a, min(y1 - 6, b + 3), C(ramp, t + 1)); c.rect(a, min(y1 - 6, b + 3), min(x1 - 1, a + 4), min(y1 - 6, b + 3), C(ramp, t - 1))
    c.rect(x1 - 1, 19, x1 - 1, y1 - 6, C('canvas', 1)); c.rect(3, 18, x1 - 1, 18, C('canvas', 5)); c.map(4, 19, ['r', 'r', 'r'], {'r': C('amber', 2)}); c.map(8, 27, ['.a.', 'aaa', '.a.'][:2], {'a': C('amber', 2)})
    footboard(c, y1, x1, 'oak')
    return stand(c, 1, 2)


CRUSTS = {'rye': ('cocoa', 3), 'bread': ('umber', 3), 'white': ('tan', 3), 'corn': ('chestnut', 3), 'milk': ('pale', 2)}


def upright(c, x, y, w, h, kind, lean=0):
    """A loaf stood on its end like a book, `y` the shelf it stands on: a round head, slashes across it like the bands of a spine."""
    ramp, t = CRUSTS[kind]
    for j in range(h):
        a = 1 if j == h - 1 else 0
        s = round(lean * j / h)
        for i in range(a, w - a):
            c.dot(x + i + s, y - j, C(ramp, t + (i == a or (j == h - 1 and i < w - 2)) - (i >= w - 1 - a) - (j == 0)))
    for j in range(2, h - 2, 3 if h > 8 else 2):
        s = round(lean * j / h)
        c.rect(x + 1 + s, y - j, x + w - 2 + s, y - j, C('pale', 4 if ramp != 'cocoa' else 3))


def round_loaf(c, x, y, w, kind):
    """A flat one, `y` its foot."""
    ramp, t = CRUSTS[kind]
    c.rect(x + 1, y - 3, x + w - 2, y, C(ramp, t)); c.rect(x, y - 2, x + w - 1, y - 1, C(ramp, t)); c.rect(x + 2, y - 3, x + w - 4, y - 3, C(ramp, t + 1)); c.dot(x + 1, y - 2, C(ramp, t + 1)); c.rect(x + 1, y, x + w - 2, y, C(ramp, t - 1)); c.rect(x + w - 1, y - 2, x + w - 1, y - 1, C(ramp, t - 1))
    for k in range(x + 3, x + w - 2, 3):
        c.dot(k, y - 3, C('pale', 4)); c.dot(k - 1, y - 2, C('pale', 4))


def rack_loaves():
    """Loaves on their shelves the way other people keep books: by kind, by age, the set bound. One is out on loan."""
    c, yy, xx, cx, y1 = piece(5, 1, 27)
    x0, x1, dark = 2, 79, ('ink', 0)
    c.rect(x0, 3, x1, y1, C('oak', 2)); c.rect(x0 + 3, 6, x1 - 3, y1 - 3, C('cocoa', 0)); c.rect(x0 + 3, 6, x1 - 3, 7, C(*dark))
    shelves = (17, 29, y1 - 3)
    for y in shelves:
        c.rect(x0 + 3, y, x1 - 3, y + 1, C('oak', 4)); c.rect(x0 + 3, y + 1, x1 - 3, y + 1, C('oak', 2))
        if y < y1 - 4:
            c.rect(x0 + 3, y + 2, x1 - 3, y + 2, C(*dark))
    s0, s1, s2 = (y - 1 for y in shelves)
    for k in range(9):                                                        # a set: nine alike, out of the same oven
        upright(c, 6 + k * 4, s0, 4, 10, 'bread')
    c.rect(6, s0 - 4, 41, s0 - 3, C('ivory', 3)); c.rect(6, s0 - 3, 41, s0 - 3, C('ivory', 2))
    for x, w, h, kind, lean in ((44, 5, 9, 'rye', 0), (49, 5, 8, 'rye', 0), (55, 4, 8, 'corn', 3)):
        upright(c, x, s0, w, h, kind, lean)
    for y, x, w in ((s0, 63, 13), (s0 - 4, 64, 11)):
        round_loaf(c, x, y, w, 'white')
    for y in (s1, s1 - 4):
        round_loaf(c, 6, y, 12, 'white')
    for x, w, h, kind in ((20, 6, 9, 'corn'), (26, 5, 8, 'white'), (31, 6, 9, 'corn'), (37, 4, 7, 'milk'), (41, 5, 10, 'bread'), (57, 5, 9, 'white'), (62, 6, 10, 'rye'), (68, 4, 7, 'milk'), (72, 4, 9, 'corn')):
        upright(c, x, s1, w, h, kind)
    c.map(48, s1 - 7, ['.55555', '554445', '542245', '544445', '542245', '544445', '542445', '.4444.'], {'5': C('ivory', 4), '4': C('ivory', 3), '2': C('cocoa', 2)})      # the slip in the gap: who has it
    lay(c, lambda n: n.map(6, s2 - 6, ['..44.44.44..44..', '.4433443344.443.', '4334433443344332', '3232323232323231', '2323232323232321', '.32323232323231.', '..222222222211..'], {q: C('thatch', int(q)) if q in '12' else C('tan', int(q)) if q == '3' else C('pale', 3) for q in '1234'}), line=dark)
    for x, w, h, kind in ((26, 5, 9, 'milk'), (31, 5, 9, 'milk'), (36, 6, 10, 'rye')):
        upright(c, x, s2, w, h, kind)
    lay(c, lambda n: n.map(46, s2 - 5, ['.444444444444444444444444.', '44343434343434343434343443', '43434343434343434343434332', '33232323232323232323232322', '.322222222222222222222222.'], {q: C('tan', int(q)) for q in '234'}), line=dark)       # one plaited, for a wedding
    c.rect(x0, 3, x0 + 2, y1, C('oak', 3)); c.rect(x0, 3, x0, y1, C('oak', 5)); c.rect(x1 - 2, 3, x1, y1, C('oak', 2)); c.rect(x1, 3, x1, y1, C('oak', 0))
    c.rect(x0, y1 - 1, x1, y1, C('oak', 2)); c.rect(x0, y1, x1, y1, C('oak', 0))
    c.rect(x0 - 1, 1, x1 + 1, 4, C('oak', 3)); c.rect(x0 - 1, 1, x1 + 1, 1, C('oak', 5)); c.rect(x0 - 1, 4, x1 + 1, 4, C('oak', 0)); worn_(c, x0, x1, 1, 641)
    for x, y in ((20, 17), (50, 17), (29, 29), (64, 29)):                      # what is on it, in brass
        c.rect(x, y, x + 5, y + 1, C('gilt', 1)); c.rect(x, y, x + 4, y, C('gilt', 3))
    lay(c, lambda n: lantern(n, 67, 8), line=dark); c.rect(70, 6, 70, 8, C(IRON, 3))
    return stand(c, 5, 1, flame=[70, 14])


def table_flour():
    """The table where it is all done: white from end to end, and straight across it, in no hurry, one cat."""
    c, yy, xx, cx, y1 = piece(5, 2, 8)
    x0, x1, y0, front = 2, 79, 8, y1 - 13
    for x in (6, 69):
        leg(c, x, front + 3, y1, 6, 'oak', 2); c.rect(x - 1, y1 - 2, x + 6, y1, C('oak', 1)); c.rect(x - 1, y1 - 2, x + 6, y1 - 2, C('oak', 3))
    c.rect(12, y1 - 6, 68, y1 - 4, C('oak', 2)); c.rect(12, y1 - 6, 68, y1 - 6, C('oak', 3)); c.rect(12, y1 - 4, 68, y1 - 4, C('oak', 0))
    c.rect(x0 + 6, front + 5, x1 - 6, front + 7, C('ink', 0))
    top(c, x0, y0, x1, front, 651, 4, 'hide', 4, joints=(y0 + 7, y0 + 15))
    on = (xx > x0) & (xx < x1) & (yy >= y0) & (yy < front)
    d = np.minimum(np.minimum(xx - x0, x1 - xx) / 7, np.minimum(yy - y0 + 3, front - yy + 1) / 4) + (noise(c.h, c.w, 11, 652, 5) - .5) * 1.7
    flour = tidy((d > .75).astype(int), on, 2) > 0
    c.fill(on & flour, 'ivory', 3); c.fill(on & flour & (tidy((d > 1.35).astype(int), on, 2) > 0), 'plaster', 5)
    trail = [(10, 26), (15, 24), (20, 25), (25, 22), (30, 23), (35, 20), (40, 21), (45, 18), (50, 19), (55, 15), (60, 16), (65, 12), (70, 12)]
    for k, (x, y) in enumerate(trail):
        c.map(x, y, ['o.', 'oo'] if k % 2 else ['.o', 'oo'], {'o': C('hide', 3)}); c.dot(x + 2 - (k % 2) * 3, y - 1, C('hide', 3)); c.dot(x + (k % 2), y - 2, C('hide', 3))
    lay(c, lambda n: (ball(n, 24, 14, 9, 5.4, 'ivory', (4, 4, 3, 2)), n.rect(20, 12, 22, 12, C('ivory', 2)), n.rect(25, 13, 28, 13, C('ivory', 2)), n.rect(22, 15, 25, 15, C('ivory', 2))), line=('hide', 2))     # the dough, and her knuckles in it
    for k in range(4):
        lay(c, lambda n: ball(n, 40 + k * 7, 27, 3.2, 2.6, 'ivory', (4, 4, 3, 2)), line=('hide', 2))
    lay(c, lambda n: (n.rect(50, 11, 53, 11, C('oak', 2)), n.map(36, 9, ['.555555555555.', '44444444444443', '33333333333332', '.222222222222.'], {q: C('hide', int(q)) for q in '2345'}), n.rect(33, 10, 35, 11, C('oak', 3))), line=('hide', 2))     # the pin
    lay(c, lambda n: n.map(66, 20, ['..iiiii..', '.hgggggh.', 'ihgsssghg', 'ihhsssggf', '.hhhhhgf.', '..gggff..'], {**K, 's': C('plaster', 5)}), line=('hide', 2))      # flour, in the sieve
    lay(c, lambda n: n.map(6, 11, ['jii', 'ihh', 'hhg', '332', '221'], K), line=('hide', 2))
    c.map(60, 26, ['j.', 'ih'], K)
    f = candle(c, 74, 12, 5); c.map(72, 13, ['888876', '.8776.'], K)
    return stand(c, 5, 2, flame=f)


def trough_dough():
    """The kneading trough: the lid was put on it at midnight. The dough has got it off."""
    c, yy, xx, cx, y1 = piece(3, 1, 14)
    for x, lean in ((6, -2), (40, 2)):                                        # its legs, splayed
        for i, t in enumerate((3, 2, 1)):
            c.line(x + i, y1 - 9, x + i + lean, y1, C('oak', t))
    c.rect(8, y1 - 4, 41, y1 - 3, C('oak', 2)); c.rect(8, y1 - 4, 41, y1 - 4, C('oak', 3))
    body = (yy >= y1 - 18) & (yy <= y1 - 7) & (xx >= 3 + (yy - y1 + 18) * .3) & (xx <= 46 - (yy - y1 + 18) * .3)
    c.fill(body, 'oak', 3); c.fill(body & (yy > y1 - 12), 'oak', 2); c.fill(body & (yy == y1 - 13), 'oak', 1); c.fill(body & (yy == y1 - 7), 'oak', 0); strokes(c, 6, y1 - 17, 43, y1 - 8, 661, 40, (6, 15), .3)
    for x in (10, 38):
        c.rect(x, y1 - 18, x + 1, y1 - 7, C(IRON, 2)); c.rect(x, y1 - 18, x, y1 - 7, C(IRON, 4))
    c.rect(2, y1 - 20, 47, y1 - 18, C('oak', 4)); c.rect(2, y1 - 20, 47, y1 - 20, C('oak', 5)); c.rect(2, y1 - 18, 47, y1 - 18, C('oak', 2))
    dough = (np.hypot((xx - 20) / 16, (yy - y1 + 18) / 8.4) < 1) & (yy <= y1 - 17) | (np.hypot((xx - 31) / 8, (yy - y1 + 17) / 6) < 1) & (yy <= y1 - 12) & (xx > 25) & (yy > y1 - 20) & (xx < 37)
    lay(c, lambda n: (n.fill(dough, 'ivory', 3), n.fill(dough & (np.hypot((xx - 16) / 13, (yy - y1 + 20) / 6) < 1), 'ivory', 4), n.fill(dough & (~move(dough, -1, -1)), 'ivory', 2), n.rect(14, y1 - 21, 17, y1 - 21, C('ivory', 2)), n.rect(24, y1 - 19, 26, y1 - 19, C('ivory', 2))), line=('hide', 1))
    def lid(n):
        for i, t in enumerate((5, 4, 3, 1)):
            n.line(6, y1 - 27 + i, 40, y1 - 23 + i, C('oak', t))
        n.map(21, y1 - 28, ['.33.', '3223'], {q: C(IRON, int(q)) for q in '23'})
    lay(c, lid)
    lay(c, lambda n: n.map(33, y1 - 24, ['.4444444..', '444333344.', '4zzzzzz33.', '4433333332', '.4zzzzzzz2', '..43333332', '..4333.332', '...43...2.'], {'4': C('slate', 4), '3': C('slate', 3), '2': C('slate', 2), 'z': C('plaster', 4)}))     # the cloth
    return stand(c, 3, 1)


def meal(n, x, y, w, h, tie=True, lift=0):
    """A flour sack with its foot on row `y`: fat at the hip, a red string, an ear of wheat stamped on it."""
    yy, xx = np.mgrid[0:n.h, 0:n.w]
    v = (y - yy) / h
    half = w / 2 * (1 - .10 * np.abs(v - .3) * 2 - np.clip(v - .66, 0, 1) * 1.3)
    m = (v >= 0) & (v <= .92) & (np.abs(xx - x) <= half) & ~((yy == y) & (np.abs(xx - x) > half - 1.5))
    u = (xx - x) / np.maximum(half, 1)
    n.fill(m, 'canvas', np.select([u < -.45, u < .3, u < .72], [5, 4, 3], 2) + lift); n.fill(m & (yy >= y - 1), 'canvas', 2)
    n.fill(m & (np.abs(u + .1 - (v - .5) * .3) < .06) & (v > .5), 'canvas', 3)
    if tie:
        k = int(round(y - h * .92))
        n.rect(x - 2, k, x + 1, k + 1, C('madder', 2)); n.map(x - 3, k - 3, ['4.44.3', '.4433.', '..43..'], {'4': C('canvas', 5), '3': C('canvas', 3)})
    e = int(y - h * .45)
    n.map(x - 2, e - 3, ['..a..', 'a.a.a', '.aaa.', 'a.a.a', '.aaa.', '..a..'], {'a': C('amber', 2)})


def sacks_flour():
    """This week's, from the mill: two of wheat, one of rye, one already sat on."""
    c, yy, xx, cx, y1 = piece(3, 1, 18, 1)
    lay(c, lambda n: meal(n, 17, y1 - 4, 17, 24)); lay(c, lambda n: meal(n, 35, y1 - 5, 16, 21, True, -1))
    lay(c, lambda n: meal(n, 10, y1, 16, 16)); lay(c, lambda n: meal(n, 27, y1, 19, 18, False))
    lay(c, lambda n: (n.fill(ellipse(c.h, c.w, 27, y1 - 16, 7, 2.6), 'canvas', 5), n.fill(ellipse(c.h, c.w, 27, y1 - 15.6, 5.4, 1.7), 'plaster', 5), n.map(28, y1 - 21, ['....33', '...33.', '.jih..', 'jihhg.', '.hhg..'], K)), line=('canvas', 1))    # open, the scoop in it
    lay(c, lambda n: n.map(38, y1 - 7, ['.44444443.', '4333333332', '4333a33332', '433aaa3322', '.22222221.'], {**{q: C('canvas', int(q)) for q in '1234'}, 'a': C('amber', 2)}))    # empty, folded
    return stand(c, 3, 1)


def slate_sums():
    """Her accounts: seven strokes, six strokes, and somebody's line under them."""
    c = Cel(34, 34)
    c.rect(4, 6, 29, 22, C('oak', 3)); c.rect(4, 6, 29, 6, C('oak', 5)); c.rect(4, 6, 4, 22, C('oak', 4)); c.rect(29, 7, 29, 22, C('oak', 1)); c.rect(4, 22, 29, 22, C('oak', 1)); c.rect(6, 8, 27, 20, C('tar', 1)); c.rect(6, 8, 27, 8, C('tar', 0))
    for k in range(7):
        c.rect(8 + k * 2 + (k > 4), 10, 8 + k * 2 + (k > 4), 12, C('plaster', 3 + k % 2))
    c.line(7, 12, 17, 10, C('plaster', 3))
    for k in range(6):
        c.rect(8 + k * 2 + (k > 4), 14, 8 + k * 2 + (k > 4), 16, C('plaster', 4 - k % 2))
    c.line(7, 16, 17, 14, C('plaster', 3)); c.rect(8, 18, 19, 18, C('plaster', 3)); c.map(22, 11, ['.aa.', 'a..a', 'a..a', '.aa.'], {'a': C('petal', 2)}); c.line(21, 16, 26, 10, C('petal', 2))
    c.line(16, 4, 10, 6, C('hide', 3)); c.line(17, 4, 23, 6, C('hide', 3)); c.rect(16, 3, 17, 4, C(IRON, 3)); c.rect(27, 22, 27, 26, C('hide', 4)); c.rect(26, 26, 28, 28, C('plaster', 4))
    return hang(c, 2)


def notes_sisters():
    """What the baker of the night and the baker of the morning have had to say to each other: two hands, a pin each."""
    c = Cel(34, 34)
    c.rect(3, 6, 30, 27, C('hide', 2)); c.rect(3, 6, 30, 6, C('oak', 5)); c.rect(3, 27, 30, 27, C('oak', 1)); c.rect(3, 6, 3, 27, C('oak', 4)); c.rect(30, 6, 30, 27, C('oak', 1))
    g = rng(671)
    for k in range(9):
        x, y = 5 + (k % 3) * 8 + int(g.integers(0, 2)), 8 + k // 3 * 6 + int(g.integers(0, 2))
        ramp, t = (('ivory', 4), ('petal', 3))[k % 2]
        c.rect(x, y, x + 6, y + 4, C(ramp, t)); c.rect(x, y + 4, x + 6, y + 4, C(ramp, t - 1)); c.rect(x + 1, y + 2, x + 4 - k % 2, y + 2, C('cocoa' if k % 2 == 0 else 'wine', 2)); c.dot(x + 3, y, C('wine' if k % 2 == 0 else 'slate', 2))
    return hang(c, 2)


def window_bakery():
    """Two casements over the yard, and on the sill what is cooling."""
    c, box = casement(4, 43, 5, 21, 3, 'oak', 681, 3, 3, 16)
    c.rect(1, 22, 46, 24, C('oak', 3)); c.rect(1, 22, 46, 22, C('oak', 5)); c.rect(1, 24, 46, 24, C('oak', 1))
    for x, kind in ((6, 'white'), (17, 'bread'), (31, 'corn')):
        lay(c, lambda n: round_loaf(n, x, 21, 10, kind))
    return window(c, 3, box)


def peel_long():
    """The peel: the oven's mouth is outside, and it was cold outside. Its handle goes out by the wall."""
    c, yy, xx, cx, y1 = piece(7, 1, 2, 56)
    o, end, y = cx - 56, cx + 55, y1 - 9                                      # its cells' edges, the last one the wall's; it is seen again past it
    for x in (o + 40, o + 90):                                                # the two forks it lies on
        for i, t in enumerate((4, 3, 1)):
            c.rect(x + i, y, x + i, y1, C('oak', t))
        c.rect(x - 3, y1 - 1, x + 5, y1, C('oak', 2)); c.rect(x - 3, y1 - 1, x + 5, y1 - 1, C('oak', 4))
    u = xx - o
    blade = (np.abs(yy - y) <= 6) & (u >= 2) & (u <= 12) & (np.hypot((u - 9) / 7, (yy - y) / 7) < 1.05) | (np.abs(yy - y) <= 6 - np.clip(u - 23, 0, 9) * .7) & (u >= 9) & (u <= 32)
    def wood(n):
        n.rect(o + 28, y - 1, end, y + 1, C('hide', 4)); n.rect(o + 28, y - 1, end, y - 1, C('hide', 5)); n.rect(o + 28, y + 1, end, y + 1, C('hide', 2))
        n.fill(blade, 'hide', 4); n.fill(blade & ~move(blade, 0, 1), 'hide', 5); n.fill(blade & ~move(blade, 0, -1), 'hide', 2); strokes(n, o + 6, y - 4, o + 27, y + 4, 691, 30, (5, 12), .3)
        n.rect(o + 46, y - 1, o + 51, y + 1, C('madder', 2)); n.rect(o + 46, y - 1, o + 51, y - 1, C('madder', 3))
    lay(c, wood)
    lay(c, lambda n: n.map(o + 9, y - 5, ['...4444444...', '.44443444344.', '4443444344433', '4434443444333', '3333333333322', '.22222222222.'], {'4': C('tan', 4), '3': C('tan', 3), '2': C('umber', 2)}), line=('hide', 1))
    c.rect(end, y - 4, end + 2, y + 3, INK); c.rect(end - 2, y - 5, end + 2, y - 5, C('oak', 1)); c.rect(end - 2, y + 4, end + 2, y + 4, C('oak', 4)); c.rect(end - 1, y - 4, end - 1, y - 2, C('hide', 3)); c.rect(end - 1, y + 2, end - 1, y + 3, C('hide', 3))      # the hole
    lay(c, lambda n: (n.rect(end + 26, y - 1, end + 48, y + 1, C('timber', 2)), n.rect(end + 26, y - 1, end + 48, y - 1, C('timber', 3)), n.rect(end + 26, y + 1, end + 48, y + 1, C('timber', 1)),
                      n.map(end + 43, y, ['rrr', 'qrr', 'qrr', 'qqr', 'qr.', '.q.'], {'r': C('madder', 1), 'q': C('madder', 0)})))      # its other end, in the yard, with a rag on it for the carts
    return stand(c, 7, 1)


def sack_cat():
    """An empty sack, folded in four before the warm side of the oven. Nobody sat it there for a cat. It has one."""
    c, yy, xx, cx, y1 = piece(2, 1, 0)
    m = (np.abs(xx - cx) <= 13) & (yy >= y1 - 12) & (yy <= y1 - 1) & ~((np.abs(xx - cx) > 11) & ((yy < y1 - 11) | (yy > y1 - 2)))
    c.fill(m, 'canvas', 3); c.fill(m & (np.hypot((xx - cx) / 9, (yy - y1 + 7) / 4.4) < 1), 'canvas', 2); c.fill(m & ~move(m, 1, 1), 'canvas', 4); c.fill(m & (yy > y1 - 4), 'canvas', 2)
    c.rect(cx - 12, y1 - 3, cx + 12, y1 - 3, C('canvas', 4)); c.map(cx - 12, y1 - 10, ['.a.', 'aaa', '.a.'], {'a': C('amber', 2)})
    return stand(c, 2, 1, flat=True)


def table_two():
    """Two bowls, a plate over each to keep it warm: hers for when she wakes, the other's for when she comes."""
    c, yy, xx, cx, y1 = piece(2, 1, 9)
    for x in (4, 27):
        leg(c, x, y1 - 12, y1, 3, 'oak', 2)
    c.rect(6, y1 - 5, 27, y1 - 4, C('oak', 1)); c.rect(6, y1 - 5, 27, y1 - 5, C('oak', 2))
    top(c, 2, y1 - 20, 31, y1 - 11, 701, 3, 'hide', 4)
    c.fill((np.abs(xx - 16) < 8) & (yy >= y1 - 19) & (yy <= y1 - 9), 'plaster', 4); c.fill((np.abs(xx - 16) < 8) & (yy > y1 - 13) & (yy <= y1 - 9), 'plaster', 2); c.rect(9, y1 - 18, 23, y1 - 18, C('madder', 3)); c.rect(9, y1 - 10, 23, y1 - 10, C('madder', 2))
    for x, ramp in ((3, 'tile'), (20, 'slate')):
        lay(c, lambda n: n.map(x, y1 - 23, ['...55...', '.555544.', '55544443', '.aaabbc.', '.aabbbc.', '..bbcc..'], {'5': C('ivory', 4), '4': C('ivory', 3), '3': C('ivory', 2), 'a': C(ramp, 4), 'b': C(ramp, 3), 'c': C(ramp, 2)}), line=('hide', 1))
    f = candle(c, 16, y1 - 16, 5); c.map(14, y1 - 15, ['888876', '.8776.'], K)
    return stand(c, 2, 1, flame=f)


def bakery():
    ovens = [oven_back(i) for i in range(6)]
    return {'oven_back': stand([c for c, _ in ovens], 5, 2, flame=[43, 41], candles=[ovens[0][1]], burns='hearth'), 'bed_flour': bed_flour(), 'covers_flour': bedclothes(bed_flour, 5, 16, 17, 32, ('plaster', 3)),
            **{f.__name__: f() for f in (rack_loaves, table_flour, trough_dough, sacks_flour, slate_sums, notes_sisters, window_bakery, peel_long, table_two, sack_cat)}}


# ---- the lute-maker's: green boards with white edges, pale wood underfoot, and one bass that stays


def luthier_wall(c):
    """Pine-green boards under a white rail with pegs all along it, darker and closer below."""
    yy, xx = grid_of(c)
    g = rng(711)
    x = 0
    while x < c.w:
        w = int(g.integers(9, 15)); w = c.w - x if c.w - x - w < 8 else w
        c.rect(x, 5, x + w - 1, 21, C('pine', 3 if g.random() < .8 else 2)); c.rect(x, 5, x, 21, C('deep', 3)); c.rect(x + w - 1, 5, x + w - 1, 21, C('pine', 2))
        x += w
    c.shade((yy > 5) & (yy < 22) & (yy < 9 + (noise(c.h, c.w, 25, 712) - .4) * 6), -1)
    for x in range(0, c.w, 7):
        c.rect(x, 24, x + 6, 29, C('pine', 2)); c.rect(x, 24, x, 29, C('deep', 2)); c.rect(x + 6, 24, x + 6, 29, C('pine', 1))
    rail(c, 21, 'plaster', 3); c.rect(0, 21, c.w - 1, 21, C('plaster', 4)); c.rect(0, 23, c.w - 1, 23, C('pine', 1))
    plate(c, 713, 'hide', 3); c.rect(0, 5, c.w - 1, 5, C('plaster', 3)); c.rect(0, 6, c.w - 1, 6, C('plaster', 1)); c.rect(0, 7, c.w - 1, 7, C('pine', 1))
    skirting(c, 'plaster', 2)


CURLS = [['.a.', 'a.a', '..a'], ['aa.', '..a', '.a.'], ['.aa', 'a..'], ['a..', 'a.a', '.a.'], ['aa']]


def luthier_floor(c, worn):
    """Pale boards, scrubbed with sand; what comes off the plane lies where it fell, deepest by the bench."""
    rooms.boards(c, 721, [('hide', 3), ('hide', 3), ('hide', 3), ('oak', 3)], (7, 10), (60, 130), worn, .12)
    yy, xx = grid_of(c)
    g = rng(722)
    for k in range(170):
        x, y = 186 + g.normal(0, 40), 72 + g.normal(0, 20)
        if 2 < x < c.w - 5 and 26 < y < c.h - 5:
            d = np.hypot((x - 186) / 60, (y - 72) / 26)
            if g.random() < 1.25 - d:
                t = int(g.integers(2, 5))
                c.map(int(x), int(y), CURLS[int(g.integers(len(CURLS)))], {'a': C('pale', t)}, g.random() < .5)


def lute(n, cx, y, h, ramp, t, waist=False):
    """One hung by its head, `y` its highest row, `h` rows of it: a pear of ribs, a rose, a bridge; `waist`: one that is bowed."""
    yy, xx = np.mgrid[0:n.h, 0:n.w]
    b = round(h * (.62 if h > 12 else .58)); top_ = y + h - b; r = b * (.42 if b > 9 else .46)
    v = (yy - top_) / max(1, b - 1)
    if waist:
        half = r * np.interp(v, [0, .12, .28, .44, .56, .72, .9, 1], [.3, .74, .82, .58, .62, 1, .9, .5])
    else:
        half = r * np.interp(v, [0, .1, .25, .45, .65, .85, .95, 1], [.2, .38, .62, .88, 1, .86, .6, .4])
    d = xx - cx
    body = (v >= 0) & (v <= 1) & (np.abs(d) <= half + .2)
    n.fill(body, ramp, t); n.fill(body & (d < -half * .35), ramp, t + 1); n.fill(body & (d > half * .5), ramp, t - 1); n.fill(body & (v > .93), ramp, t - 1)
    w = 0 if h < 13 else 1 if h < 22 else 1
    head = max(2, round(h * .14))
    n.rect(cx - w, y, cx + w, top_ + 1, C('cocoa', 2)); n.rect(cx - w, y + head, cx - w, top_ + 1, C('cocoa', 4))
    n.rect(cx - w - 1, y + 1, cx + w + 1, y + 1, C('cocoa', 3))
    if h > 14:
        n.rect(cx - w - 1, y + 3, cx + w + 1, y + 3, C('cocoa', 3)); n.rect(cx - w, y, cx + w, y, C('cocoa', 4))
    s = r * (.24 if waist else .3)
    if waist and h > 14:
        for side in (-1, 1):
            n.line(cx + side * round(r * .42), top_ + round(b * .42), cx + side * round(r * .42), top_ + round(b * .58), C('cocoa', 1))
    else:
        rose = np.hypot(d, yy - top_ - b * .42) < max(.8, s)
        n.fill(rose, 'cocoa', 1)
        if h > 20:
            n.fill(rose & ((d + yy) % 2 == 0), 'cocoa', 3)
    k = top_ + round(b * .76)
    n.rect(cx - max(1, round(r * .5)), k, cx + max(1, round(r * .5)), k, C('cocoa', 2))
    if h > 16:
        for q in ((-1, 1) if h < 24 else (-1, 0, 1)):
            n.rect(cx + q, y + head + 1, cx + q, k - 1, C('ivory', 4 if q <= 0 else 3))


BIRTHDAYS = [(8, 'pale', 3, 0), (10, 'copper', 3, 0), (12, 'tan', 3, 0), (15, 'amber', 3, 1), (17, 'chestnut', 3, 0), (20, 'pale', 2, 0), (22, 'copper', 3, 1), (25, 'amber', 3, 0)]


def lutes_wall():
    """One for each of her birthdays, a size up every time. There are eight."""
    c = Cel(8 * 16 + 2, 34)
    x = 15
    lay(c, lambda n: n.map(4, 17, ['h...h', 'hggge', '.gfe.', '..f..', '..f..', '.gfe.'], K))      # a sconce, for the small ones
    f = candle(c, 6, 16, 4)
    for h, ramp, t, waist in BIRTHDAYS:
        w = h * .62 * .86 + 1
        cx = round(x + w / 2)
        c.rect(cx, 4, cx, 6, C('gilt', 3)); c.dot(cx + 1, 6, C('gilt', 1))
        lay(c, lambda n: lute(n, cx, 7, h, ramp, t, waist))
        x += w + 4.6
    return hang(c, 8, flame=f)


def window_strings():
    """The workshop's window, and gut strings drying in it, from the shortest to the longest: the sun plays them, nobody hears."""
    c, box = casement(3, 62, 5, 26, 4, 'plaster', 731, 5, 5, 27)
    c.rect(3, 5, 62, 6, C('plaster', 4)); c.rect(1, 26, 64, 27, C('plaster', 4)); c.rect(1, 28, 64, 28, C('plaster', 2))
    x0, y0, w, h = box
    c.rect(x0 - 1, y0, x0 + w, y0 + 1, C('cocoa', 3)); c.rect(x0 - 1, y0, x0 + w, y0, C('cocoa', 4))
    for k in range(17):
        x, long = x0 + 2 + k * 3 + (k > 8), 3 + round(11 * (k / 16) ** 1.5)
        c.rect(x, y0 + 2, x, y0 + 1 + long, C('straw', 4)); c.glow[y0 + 2:y0 + 2 + long, x] = C('straw', 2)
        c.rect(x, y0 + 2 + long, x, y0 + 3 + long, C('gilt', 2)); c.dot(x, y0 + 2 + long, C('gilt', 3))
    lay(c, lambda n: n.map(6, 20, ['.aab.', 'aabbc', 'abbcc'], {'a': C('amber', 4), 'b': C('amber', 3), 'c': C('amber', 2)})); lay(c, lambda n: n.map(12, 22, ['ab', 'bc'], {'a': C('amber', 4), 'b': C('amber', 3), 'c': C('amber', 2)}))      # rosin
    return window(c, 4, box, reach=112, shafts=[20, 48])


BOUTS = ([0, .05, .12, .2, .3, .37, .395, .42, .5, .58, .605, .63, .72, .82, .9, .96, 1], [2, 5, 10, 13.4, 14.8, 14.6, 15.6, 12.4, 11, 12.6, 17.2, 17.6, 20, 20.6, 19, 15, 9])
SCROLL = '''
..aabb...
.abbbbb..
abbdddbb.
abdbbbdb.
abdbdbdb.
abbddbdc.
.abbbbdc.
..abbdcc.
...abbc..'''.split()


def bass_great():
    """The great bass. It was begun in this room, and measured in this room. Its scroll has a place of its own in the beam."""
    c, yy, xx, cx, y1 = piece(4, 1, 58)
    bx, foot = cx - 7, y1 - 9
    c.rect(bx - 8, 1, bx + 8, 14, C('ink', 0)); c.rect(bx - 9, 1, bx - 8, 14, C('pale', 2)); c.rect(bx + 8, 1, bx + 9, 14, C('pale', 1)); c.rect(bx - 9, 14, bx + 9, 15, C('pale', 3))     # sawn out of the beam for it
    plinth = np.hypot((xx - bx) / 24, (yy - y1 + 7) / 4.4) < 1
    c.fill(move(plinth, 0, 3) | move(plinth, 0, 2) | move(plinth, 0, 1), 'oak', 2); c.fill(move(plinth, 0, 3) & ~move(plinth, 0, 2), 'oak', 0); c.fill(plinth, 'madder', 2); c.fill(plinth & (np.hypot((xx - bx) / 21, (yy - y1 + 7) / 3.3) < 1), 'madder', 3)
    def body(n):
        h = 45
        top_ = foot - h + 1
        v = (yy - top_) / (h - 1)
        half = np.interp(v, *BOUTS)
        d = xx - bx
        m = (v >= 0) & (v <= 1) & (np.abs(d) <= half)
        edge = half - np.abs(d) + np.where(d > 0, -1.5, 0)
        depth = np.minimum(edge, np.minimum(v, 1 - v) * h * .9 + 2)
        flame = (noise(c.h, c.w, 9, 741, 2) - .5) * 2.6 + np.where(yy % 4 < 2, .9, -.6)       # the figure of the maple
        q = depth + flame * (depth > 4)
        n.fill(m, 'rust', 2); n.fill(m & (q > 2.6), 'rust', 3); n.fill(m & (q > 5), 'hair', 2); n.fill(m & (q > 9.5) & (d < 9), 'hair', 3); n.fill(m & (q > 9) & (np.hypot((d + 7) / 5, (v - .73) / .13) < 1), 'hair', 4); n.fill(m & (np.hypot((d + 7) / 4, (v - .24) / .09) < 1), 'hair', 4)
        line_ = m & (depth >= 1.6) & (depth < 2.6)
        n.fill(line_, 'cocoa', 1)
        n.fill(m & ~move(m, 1, 0) & (v < .97), 'tan', 3)
        for s in (-1, 1):                                                     # the two mouths it speaks by
            for k, dx in enumerate((1, 0, -1, -1, -1, -1, -1, 0, 1)):
                x, y = bx + s * (8 + dx), top_ + 20 + k
                n.rect(min(x, x + s), y, max(x, x + s), y, C('cocoa', 0))
        n.map(bx - 4, foot - 10, ['abbbbbbbc', '.abbbbbc.', '.abbbbbc.', '..abbbc..', '..abbbc..', '..abbbc..', '...abc...', '...abc...'], {'a': C('cocoa', 3), 'b': C('cocoa', 1), 'c': C('cocoa', 0)}); n.dot(bx, foot - 8, C('ivory', 4))
        n.rect(bx - 6, foot - 14, bx + 6, foot - 13, C('pale', 4)); n.rect(bx - 6, foot - 12, bx - 5, foot - 12, C('pale', 2)); n.rect(bx + 5, foot - 12, bx + 6, foot - 12, C('pale', 2)); n.rect(bx - 3, foot - 15, bx + 3, foot - 15, C('pale', 4))
    lay(c, body)
    def neck(n):
        n.rect(bx - 3, 17, bx + 3, foot - 24, C('cocoa', 1)); n.rect(bx - 3, 17, bx - 3, foot - 24, C('cocoa', 3)); n.rect(bx - 3, foot - 24, bx + 3, foot - 24, C('cocoa', 0))
        n.rect(bx - 3, 9, bx + 3, 17, C('rust', 3)); n.rect(bx - 3, 9, bx - 3, 17, C('hair', 3)); n.rect(bx - 1, 10, bx + 1, 16, C('cocoa', 0)); n.rect(bx - 3, 17, bx + 3, 17, C('ivory', 4))
        n.map(bx - 4, 1, SCROLL, {'a': C('hair', 4), 'b': C('hair', 2), 'c': C('rust', 2), 'd': C('rust', 1)})
        for y, s in ((11, -1), (13, 1), (15, -1), (16, 1)):
            n.rect(min(bx + s * 4, bx + s * 8), y, max(bx + s * 4, bx + s * 8), y, C('cocoa', 3)); n.rect(min(bx + s * 7, bx + s * 8), y - 1, max(bx + s * 7, bx + s * 8), y + 1, C('gilt', 3 if s < 0 else 2))
    lay(c, neck)
    for q, t in ((-2, 5), (0, 5), (2, 4)):
        for y in range(18, foot - 9):
            c.dot(bx + q, y, C('plaster', t)); c.glow[y, bx + q] = C('straw', 3)
    c.rect(bx - 1, foot + 1, bx + 1, foot + 3, C(IRON, 2))
    def steps(n):                                                             # what he goes up by, with the varnish
        a, b = cx + 14, cx + 29
        for i, (x0, x1) in enumerate(((a, a + 2), (b - 2, b))):
            for y in range(y1 - 33, y1 + 1):
                k = round((y - y1 + 33) / 33 * 3) * (-1 if i == 0 else 1)
                n.rect(x0 + k + 1, y, x1 + k - 1, y, C('oak', 4 if i == 0 else 3)); n.dot(x1 + k - (1 if i else 0), y, C('oak', 2))
        for j, y in enumerate((y1 - 34, y1 - 24, y1 - 14, y1 - 5)):
            k = j
            n.rect(a - k, y, b + k, y + 1, C('oak', 5 if j == 0 else 4)); n.rect(a - k, y + 2, b + k, y + 2, C('oak', 1))
    lay(c, steps)
    lay(c, lambda n: n.map(cx + 23, y1 - 40, ['j.....', 'ij....', '.ij...', 'RRRRR.', 'rrrrq.', 'rrrrq.'], {**K, 'R': C('hair', 3), 'r': C('rust', 3), 'q': C('rust', 2)}))      # the varnish, the brush in it
    lay(c, lambda n: n.map(cx + 13, y1 - 24, ['.44443.', '4433332', '4433332', '.443322', '.4.3322', '...332.'], {q: C('slate', int(q)) for q in '234'}))      # a rag
    f = candle(c, cx + 18, y1 - 35, 5)
    return stand(c, 4, 1, flame=f)


def stove_glue(frame):
    """An iron stove no higher than a dog, for the glue: it is lit so that the glue is warm. Everybody else is welcome to what is left."""
    c, yy, xx, cx, y1 = piece(2, 1, 32)
    sx = cx - 4
    c.rect(sx - 3, 1, sx + 2, y1 - 24, C(IRON, 2)); c.rect(sx - 3, 1, sx - 3, y1 - 24, C(IRON, 4)); c.rect(sx + 2, 1, sx + 2, y1 - 24, C(IRON, 1))      # the pipe
    for y in (6, 16):
        c.rect(sx - 4, y, sx + 3, y + 1, C(IRON, 3)); c.rect(sx - 4, y, sx + 2, y, C(IRON, 4))
    for x in (sx - 9, sx + 7):
        c.rect(x, y1 - 3, x + 1, y1, C(IRON, 2))
    c.rect(sx - 10, y1 - 19, sx + 9, y1 - 4, C(IRON, 2)); c.rect(sx - 10, y1 - 19, sx - 9, y1 - 4, C(IRON, 3)); c.rect(sx + 8, y1 - 19, sx + 9, y1 - 4, C(IRON, 1)); c.rect(sx - 10, y1 - 5, sx + 9, y1 - 4, C(IRON, 1))
    c.rect(sx - 12, y1 - 22, sx + 11, y1 - 20, C(IRON, 3)); c.rect(sx - 12, y1 - 22, sx + 11, y1 - 22, C(IRON, 4)); c.rect(sx - 12, y1 - 20, sx + 11, y1 - 20, C(IRON, 1))
    c.rect(sx - 6, y1 - 16, sx + 5, y1 - 7, C('ember', 1)); c.glow[y1 - 16:y1 - 6, sx - 6:sx + 6] = C('ember', 2)
    coals(c, sx - 5, sx + 4, y1 - 9, y1 - 7, frame, 751, 1.2); fire(c, sx, y1 - 8, frame, .46)
    for x in (sx - 3, sx, sx + 3):
        c.rect(x, y1 - 16, x, y1 - 7, C(IRON, 1))
    c.rect(sx - 7, y1 - 17, sx + 6, y1 - 17, C(IRON, 4)); c.rect(sx - 7, y1 - 17, sx - 7, y1 - 6, C(IRON, 4)); c.rect(sx + 6, y1 - 16, sx + 6, y1 - 6, C(IRON, 3))
    lay(c, lambda n: n.map(sx - 3, y1 - 31, ['.....3...', '....3....', '.3333333.', '455555542', '433333322', '433333322', '.4333322.', '.4333322.'], {'3': C('copper', 3), '4': C('copper', 4), '2': C('copper', 2), '5': C('amber', 4)}))      # the pot in its pot
    for x, y, w, ramp in ((cx + 9, y1 - 2, 7, 'umber'), (cx + 9, y1 - 5, 7, 'pale'), (cx + 10, y1 - 8, 5, 'chestnut')):      # offcuts: maple burns well, and costs him to watch
        lay(c, lambda n: (n.rect(x, y, x + w - 1, y + 2, C(ramp, 3)), n.rect(x, y, x + w - 1, y, C(ramp, 4)), n.rect(x, y + 2, x + w - 1, y + 2, C(ramp, 2))), line=('cocoa', 0))
    return c, sx


def bench_luthier():
    """The bench: a back of nine ribs on its mould, half dark, half pale; and the globe of water that makes one candle do for three."""
    c, yy, xx, cx, y1 = piece(4, 2, 14)
    x0, x1, y0, front = 2, 63, 14, y1 - 13
    for x in (5, 54):
        leg(c, x, front + 3, y1, 6, 'oak', 2)
    c.rect(11, y1 - 5, 53, y1 - 3, C('oak', 2)); c.rect(11, y1 - 5, 53, y1 - 5, C('oak', 3))
    c.rect(x0 + 3, front + 5, x1 - 3, front + 6, C('ink', 0))
    lay(c, lambda n: n.map(20, y1 - 11, ['444444444444444444', '433333333333333332', '4333a33333333a3332', '433333333333333332', '322222222222222221'], {**{q: C('hide', int(q)) for q in '1234'}, 'a': C('gilt', 3)}))      # a drawer of pegs
    top(c, x0, y0, x1, front, 761, 5, 'hide', 4, joints=(y0 + 8,))
    lay(c, lambda n: (n.rect(0 + 1, front - 5, 5, front + 6, C('oak', 3)), n.rect(1, front - 5, 1, front + 6, C('oak', 5)), n.rect(5, front - 4, 5, front + 6, C('oak', 1)), n.rect(0, front + 1, 6, front + 2, C(IRON, 3))))      # the vice
    def back(n):
        u, w = (xx - 25) / 16.5, (yy - y0 - 9) / 8.4
        half = np.interp(u, [-1, -.8, -.4, 0, .35, .7, 1], [.1, .42, .78, .97, 1, .78, .3])
        m = (np.abs(u) <= 1) & (np.abs(w) <= half)
        rib = np.floor((w / np.maximum(half, .05) + 1) / 2 * 8.99).astype(int)
        n.fill(m, 'pale', 3); n.fill(m & (rib % 2 == 1), 'chestnut', 3); n.fill(m & (rib < 3) & (rib % 2 == 0), 'pale', 4); n.fill(m & (rib > 6), 'pale', 2); n.fill(m & (rib > 6) & (rib % 2 == 1), 'chestnut', 2); n.fill(m & (rib == 1), 'chestnut', 4)
        n.rect(5, y0 + 8, 9, y0 + 10, C('hide', 3))
    lay(c, back, line=('hide', 1))
    for x in (17, 31):                                                        # tapes, while the glue thinks about it
        c.fill((np.abs(xx - x) < 1) & (np.abs(yy - y0 - 9) < 8), 'madder', 3)
    lay(c, lambda n: n.map(41, y0 + 12, ['...33....', '.444444b.', '433333332', '222222222'], {**{q: C('oak', int(q)) for q in '234'}, 'b': C(IRON, 4)}), line=('hide', 1))      # his plane
    for k, (ramp, t) in enumerate((('madder', 3), ('gilt', 2), ('madder', 3), ('slate', 3))):
        c.rect(44 + k * 3, y0 + 7, 45 + k * 3, y0 + 9, C(ramp, t)); c.dot(44 + k * 3, y0 + 7, C(ramp, min(4, t + 1))); c.rect(44 + k * 3, y0 + 3, 44 + k * 3, y0 + 6, C(IRON, 4))
    c.map(12, y0 + 18, CURLS[0], {'a': C('pale', 4)}); c.map(35, y0 + 19, CURLS[1], {'a': C('pale', 4)}); c.map(56, y0 + 15, CURLS[3], {'a': C('pale', 4)})
    def globe(n):
        n.rect(55, 13, 59, 14, C('oak', 3)); n.rect(57, 11, 57, 13, C('oak', 4)); n.rect(54, 15, 60, 15, C('oak', 2))
        m = np.hypot(xx - 57, yy - 6) < 5
        n.fill(m, 'mist', 3); n.fill(m & (np.hypot(xx - 55.5, yy - 4) < 2.6), 'mist', 5); n.fill(m & (np.hypot(xx - 55, yy - 4) > 5.4), 'mist', 2)
        n.glow = np.where(m, C('flame', 2), n.glow); n.glow = np.where(m & (np.hypot(xx - 58, yy - 7) < 3), C('flame', 3), n.glow); n.glow = np.where(m & (np.hypot(xx - 55.5, yy - 4) < 1.8), C('flame', 4), n.glow)
    lay(c, globe)
    f = candle(c, 49, 17, 6); c.map(47, 18, ['888876'], K)
    return stand(c, 4, 2, flame=f)


def planks_tone():
    """Spruce, split and not sawn, stood on end the winter his own master did. He knocks on each in passing."""
    c, yy, xx, cx, y1 = piece(2, 1, 30)
    g = rng(771)
    for k, (x, w, h, ramp, t) in enumerate(((3, 6, 40, 'tan', 3), (9, 5, 44, 'pale', 3), (14, 6, 37, 'pale', 2), (19, 6, 42, 'tan', 3), (25, 5, 33, 'pale', 3))):
        def board(n):
            n.rect(x, y1 - h, x + w - 1, y1, C(ramp, t)); n.rect(x, y1 - h, x, y1, C(ramp, t + 1)); n.rect(x + w - 1, y1 - h, x + w - 1, y1, C(ramp, t - 1)); n.rect(x, y1 - h, x + w - 1, y1 - h + 1, C(ramp, t + 1))
            for q in range(x + 2, x + w - 1, 2):
                a = y1 - h + 4 + int(g.integers(0, 8)); n.rect(q, a, q, y1 - 2 - int(g.integers(0, 9)), C(ramp, t - 1))
            n.rect(x + 1, y1 - 24 + k % 2, x + w - 2, y1 - 23 + k % 2, C('madder', 3))
        lay(c, board, line=('umber', 1))
    c.rect(2, y1 - 13, 30, y1 - 12, C('cocoa', 3)); c.rect(2, y1 - 12, 30, y1 - 12, C('cocoa', 1))
    return stand(c, 2, 1)


def papers_loras():
    """A ballad, all over the floor: what rhymed is by the bed, what did not is wherever it landed."""
    c, yy, xx, cx, y1 = piece(4, 2, 0)
    g = rng(781)
    for k, (x, y, w, h) in enumerate(((3, 3, 9, 7), (15, 1, 7, 9), (25, 5, 10, 7), (8, 13, 7, 9), (19, 15, 10, 7), (33, 16, 8, 8), (40, 3, 8, 8), (51, 12, 9, 7))):
        c.rect(x, y, x + w - 1, y + h - 1, C('ivory', 4 if k % 3 else 3)); c.rect(x, y + h - 1, x + w - 1, y + h - 1, C('ivory', 2)); c.rect(x + w - 1, y + 1, x + w - 1, y + h - 1, C('ivory', 2)); c.dot(x + w - 1, y, C('hide', 3))
        for j in range(y + 2, y + h - 2, 2):
            c.rect(x + 1, j, x + w - 3 - int(g.integers(0, 4)), j, C('slate', 2))
        if k in (2, 5):
            c.rect(x + 1, y + 2, x + w - 3, y + 2, C('madder', 3))
    for x, y in ((14, 22), (47, 14), (58, 24), (37, 28)):
        c.map(x, y, ['.44.', '4443', '3432', '.22.'], {q: C('ivory', int(q)) for q in '234'})
    return stand(c, 4, 2, flat=True)


def crate_loras():
    """His table: a crate, a candle in a bottle, an inkwell, a hat with a better past."""
    c, yy, xx, cx, y1 = piece(1, 1, 8)
    c.rect(2, y1 - 11, 15, y1, C('oak', 2)); c.rect(2, y1 - 6, 15, y1 - 6, C('oak', 0)); c.rect(2, y1 - 1, 15, y1 - 1, C('oak', 1)); c.rect(2, y1 - 11, 3, y1, C('oak', 3)); c.rect(14, y1 - 11, 15, y1, C('oak', 1))
    c.rect(1, y1 - 16, 16, y1 - 12, C('oak', 4)); c.rect(1, y1 - 16, 16, y1 - 16, C('oak', 5)); c.rect(1, y1 - 12, 16, y1 - 12, C('oak', 2))
    lay(c, lambda n: n.map(2, y1 - 20, ['..gg', '.gg.', 'gggg', 'gfff', 'gfff', 'ggff'], {'g': C('moss', 3), 'f': C('moss', 2)}))
    f = candle(c, 4, y1 - 19, 3)
    c.map(9, y1 - 15, ['..j.', '.ji.', 'ddc.', 'dcb.'], K)
    return stand(c, 1, 1, flame=f)


def drum_hers():
    """What ended the series."""
    c, yy, xx, cx, y1 = piece(1, 1, 0)
    side = (np.abs(xx - cx) <= 7) & (yy >= y1 - 9) & (yy <= y1 - np.round((np.abs(xx - cx) / 7.) ** 2 * 1.6))
    c.fill(side, 'madder', 2); c.fill(side & (xx < cx - 3), 'madder', 3); c.fill(side & (xx > cx + 4), 'madder', 1)
    for k in range(-7, 8):
        c.dot(cx + k, y1 - 3 - abs((k + 7) % 6 - 3) * 1.6, C('ivory', 4))
    c.fill(side & (yy > y1 - 2), 'gilt', 2); c.fill((np.hypot((xx - cx) / 8, (yy - y1 + 9.5) / 3) < 1), 'gilt', 2); c.fill((np.hypot((xx - cx) / 7, (yy - y1 + 9.8) / 2.2) < 1), 'ivory', 4)
    lay(c, lambda n: (n.line(cx - 6, y1 - 13, cx + 5, y1 - 9, C('hide', 5)), n.line(cx - 5, y1 - 8, cx + 6, y1 - 12, C('hide', 4)), n.rect(cx + 5, y1 - 10, cx + 6, y1 - 9, C('hide', 5)), n.rect(cx - 6, y1 - 9, cx - 5, y1 - 8, C('hide', 5))), line=('hide', 1))
    return stand(c, 1, 1)


def crate_broken():
    """The lutes Loras has brought back. He keeps what is left of them: a neck does for a neck."""
    c, yy, xx, cx, y1 = piece(2, 1, 14)
    def neck(n, x0, y0, x2, y2):
        for i, t in enumerate((4, 3, 1)):
            n.line(x0 + i, y0, x2 + i, y2, C('cocoa', t))
        n.rect(x2 - 2, y2 + 1, x2 + 4, y2 + 1, C('cocoa', 3)); n.rect(x2 - 2, y2 + 3, x2 + 4, y2 + 3, C('cocoa', 3))
    lay(c, neck, 9, y1 - 9, 4, y1 - 27); lay(c, neck, 21, y1 - 9, 27, y1 - 24)
    c.map(6, y1 - 29, ['...aa.', '.aa..a', 'a...a.', 'a.....'], {'a': C('ivory', 3)}); c.map(20, y1 - 25, ['.aaa..', 'a...a.', '..aa.a', '.....a'], {'a': C('ivory', 3)})
    lay(c, lambda n: ball(n, 23, y1 - 11, 6, 7, 'copper', (4, 3, 3, 2)))
    lay(c, lambda n: ball(n, 13, y1 - 13, 7, 8, 'amber', (4, 3, 3, 2)))
    c.map(10, y1 - 18, ['.oo...', 'ooooo.', '.oooo.', '..ooo.', '...o..'], {'o': C('cocoa', 0)}); c.line(15, y1 - 14, 18, y1 - 11, C('cocoa', 1))      # somebody's foot
    lay(c, lambda n: (n.rect(2, y1 - 10, 31, y1, C('oak', 3)), n.rect(2, y1 - 10, 31, y1 - 10, C('oak', 5)), n.rect(2, y1 - 5, 31, y1 - 5, C('oak', 1)), n.rect(2, y1 - 4, 31, y1 - 4, C('oak', 4)), n.rect(2, y1, 31, y1, C('oak', 1)), n.rect(3, y1 - 9, 4, y1, C('oak', 4)), n.rect(28, y1 - 9, 30, y1, C('oak', 2))))
    return stand(c, 2, 1)


def case_open():
    """One finished, in its case, by the door since the spring: whoever ordered it is still learning to want it."""
    c, yy, xx, cx, y1 = piece(2, 1, 11)
    y1 -= 3
    u = (xx - 2) / 30.
    half = np.interp(u, [0, .06, .38, .5, .72, .92, 1], [2.4, 3.4, 3.4, 5, 7, 5.6, 3])
    on = (u >= 0) & (u <= 1)
    for y, lift in ((y1 - 15, 0), (y1 - 7, 1)):
        m = on & (np.abs(yy - y) <= half)
        if lift:
            c.fill(move(m, 0, 3) | move(m, 0, 2) | move(m, 0, 1), 'cocoa', 1)
        c.fill(grow(m) & ~m & c.a, 'ink', 0)
        c.fill(m, 'cocoa', 3); inner = on & (u > .03) & (u < .97) & (np.abs(yy - y) <= half - 1.6)
        c.fill(inner, 'wine', 2 + lift); c.fill(inner & ~move(inner, 0, 1), 'wine', 1 + lift)
    body = np.hypot((xx - 23.4) / 6, (yy - y1 + 7) / 4.4) < 1
    c.fill(body, 'pale', 3); c.fill(body & (yy > y1 - 5), 'pale', 2); c.fill(body & (yy < y1 - 9), 'pale', 4); c.rect(7, y1 - 7, 18, y1 - 6, C('cocoa', 2)); c.rect(7, y1 - 7, 18, y1 - 7, C('cocoa', 4)); c.rect(4, y1 - 8, 6, y1 - 5, C('cocoa', 3)); c.rect(21, y1 - 8, 22, y1 - 6, C('cocoa', 1)); c.rect(26, y1 - 9, 26, y1 - 5, C('cocoa', 2))
    return stand(c, 2, 1)


def luthier():
    stoves = [stove_glue(i) for i in range(6)]
    sx = stoves[0][1]
    return {'stove_glue': stand([c for c, _ in stoves], 2, 1, flame=[sx, 38], steam=[sx + 1, 14], burns='hearth'),
            **{f.__name__: f() for f in (lutes_wall, window_strings, bass_great, bench_luthier, planks_tone, papers_loras, crate_loras, drum_hers, crate_broken, case_open)}}


# ---- the red house: the foot of a stair, and one room of the widow's, which is everybody's


def stair_wall(c):
    """Old red paint, worn through to the lime where shoulders went by, over a foot of pale stone."""
    yy, xx = grid_of(c)
    limed(c, 5, 19, 811, 'madder', 2)
    bare = tidy((noise(c.h, c.w, 17, 812, 6) + (yy - 12) * .012 > .8).astype(int), (yy >= 6) & (yy <= 19), 2) > 0
    c.fill(bare, 'pale', 3); c.fill(bare & ~move(bare, 0, 1), 'madder', 1); c.fill(bare & ~move(bare, 0, -1), 'pale', 4)
    g = rng(813)
    for j, y in enumerate((22, 27)):
        x = -int(g.integers(0, 9))
        while x < c.w:
            w = int(g.integers(13, 20))
            t = 3 if g.random() < .8 else 2
            c.rect(x, y, x + w - 1, y + (4 if j == 0 else 2), C('silt', t)); c.rect(x, y, x + w - 2, y, C('silt', t + 1)); c.rect(x + w - 1, y, x + w - 1, y + 4, C('silt', 1)); c.rect(x, y + (4 if j == 0 else 3), x + w - 1, y + (4 if j == 0 else 3), C('silt', 1))
            x += w
    rail(c, 19, 'silt', 4); plate(c, 814, 'cocoa', 2); c.rect(0, 31, c.w - 1, 31, C('silt', 0))


def stair_floor(c, worn):
    """Eight-sided flags with a small blue one at each corner, dished between the door, the stair and the soup."""
    yy, xx = grid_of(c)
    g = rng(821)
    s = 18
    i, j = (xx + 5) // s, (yy + 7) // s
    u, v = (xx + 5) % s, (yy + 7) % s
    kind = g.random((c.h // s + 3, c.w // s + 3))[j, i]
    c.fill(np.ones_like(i, bool), 'drift', 3); c.fill(kind < .16, 'hide', 3)
    c.shade((noise(c.h, c.w, 26, 822, 8) < .27), -1)
    c.shade((worn + (noise(c.h, c.w, 20, 823, 5) - .5) * .5 > .95), 1)
    joint = (u == 0) | (v == 0)
    corner = np.minimum(u, s - u) + np.minimum(v, s - v)
    c.shade(((u == 1) | (v == 1)) & (corner > 5) & (kind > .5), 1); c.fill(joint, 'drift', 2)
    c.fill(corner <= 4, 'keep', 2); c.fill(corner == 5, 'drift', 2)


NOTE = ['WWWWWW', 'WWWrWW', 'WWWWWW', 'wwwwww']


def stairs_red():
    """The stair, and what is under it: a hole the size of a lamplighter. On each step, as far as the widow's knees go, somebody's letter."""
    c, yy, xx, cx, y1 = piece(5, 1, 40)
    step = np.clip((79 - xx) // 9, 0, 8)
    top_, low = y1 - 5 - 6 * step, y1 - (78 - xx) * 6 / 9 + 6
    within = (xx >= 3) & (xx <= 78) & (yy <= y1)
    under = within & (yy > low) & (yy <= y1)
    c.fill(under, 'plaster', 2)
    for x in range(52, 78, 5):
        c.fill(under & (xx == x), 'plaster', 1)
    den = under & (xx < 47) & (xx > 4)
    c.fill(den, 'cocoa', 0); c.fill(den & (yy > y1 - 5), 'cocoa', 1); c.fill(den & (xx < 9), 'ink', 0)
    c.fill(den & (xx % 7 == 2), 'ink', 0); c.fill(den & (xx % 7 == 3), 'cocoa', 1)
    lay(c, lambda n: (n.rect(33, y1 - 13, 45, y1 - 12, C('oak', 4)), n.map(34, y1 - 17, ['.a.a..b.', 'aa.aa.bb', 'aa.aa.bb', 'aa.aa.bb'], {'a': C('ivory', 4), 'b': C('ivory', 3)})), line=('ink', 0))       # her shelf: candle ends, by size
    c.rect(47, y1 - 21, 48, y1, C('plaster', 3)); c.rect(3, y1 - 44, 4, y1, C('plaster', 3)); c.rect(3, y1 - 44, 3, y1, C('plaster', 4))
    lay(c, lambda n: n.map(8, y1 - 37, ['mmmmm.', 'lmmlmm', 'lmmlmk', 'lmmlmk', 'lmklmk', 'lmklmk', 'lmklmk', 'lmklmk', 'lmklmk', 'lmklmk', '.mk.mk'] + ['..k.mk'], {'k': C('woad', 1), 'l': C('woad', 3), 'm': C('woad', 2)}), line=('ink', 0))        # half a curtain
    string = within & (yy >= top_) & (yy <= low)
    c.fill(string, 'plaster', 3); c.fill(string & (yy > low - 2), 'plaster', 1); c.fill(string & (yy >= top_ + 2) & (yy <= top_ + 3), 'plaster', 2)
    for k in range(9):
        a, b, y = max(3, 70 - 9 * k), 78 - 9 * k, y1 - 5 - 6 * k
        if y < 1 or b < 4:
            continue
        c.rect(a - (a > 3), y, b, y + 1, C('oak', 4)); c.rect(a - (a > 3), y, b, y, C('oak', 5)); c.rect(a, y + 2, b, y + 2, C('oak', 1))
        if k < 5:
            c.map(a + 1, y - 4, NOTE, {'W': C('ivory', 4), 'w': C('ivory', 2), 'r': C(('madder', 'woad', 'moss', 'gilt', 'wine')[k], 2 if k != 3 else 3)})
    for k in range(9):                                                        # the banister: the rail is brown and shining, the rest has been painted eleven times
        x, y = 78 - 9 * k, y1 - 5 - 6 * k
        if y - 15 > 0:
            c.rect(x, y - 15, x, y - 1, C('plaster', 4)); c.rect(x + 1, y - 15, x + 1, y - 1, C('plaster', 1))
    for x in range(24, 80):
        y = y1 - 20 - round((78 - x) * 6 / 9)
        if y > 1:
            c.rect(x, y, x, y + 1, C('chestnut', 3)); c.dot(x, y, C('chestnut', 4)); c.dot(x, y + 2, C('chestnut', 1))
    c.rect(77, y1 - 23, 80, y1, C('chestnut', 2)); c.rect(77, y1 - 23, 77, y1, C('chestnut', 4)); c.rect(80, y1 - 22, 80, y1, C('chestnut', 1)); ball(c, 78.5, y1 - 26, 3, 3, 'gilt', (3, 3, 2, 1))
    return stand(c, 5, 1)


def ladder_tilly():
    """Her ladder, and the pole that was Old Tomas's. It still has a light on it: she says it's shy of the dark."""
    c, yy, xx, cx, y1 = piece(1, 1, 34)
    def ladder(n):
        for x0, x2 in ((3, 5), (11, 11)):
            for i, t in enumerate((5, 3)):
                n.line(x0 + i, y1, x2 + i, y1 - 33, C('oak', t))
        for k, y in enumerate(range(y1 - 5, y1 - 32, -6)):
            n.rect(5 + (k > 1), y, 11, y, C('oak', 5)); n.rect(5 + (k > 1), y + 1, 11, y + 1, C('oak', 2))
    lay(c, ladder)
    lay(c, lambda n: (n.line(15, y1, 14, 9, C('hide', 4)), n.line(16, y1, 15, 9, C('hide', 2)), n.rect(12, 7, 16, 8, C(IRON, 3)), n.rect(12, 7, 16, 7, C(IRON, 4))))
    c.map(13, 2, ['.+.', '-*-', '-*+', '.+.'], FIRE); c.dot(14, 6, C('gilt', 3))
    return stand(c, 1, 1, flame=[14, 4])


def bells_five():
    """Five bells for three floors; under each, so that nobody need read, what they carry home."""
    c = Cel(34, 34)
    c.rect(2, 6, 31, 25, C('oak', 3)); c.rect(2, 6, 31, 6, C('oak', 5)); c.rect(2, 6, 2, 25, C('oak', 4)); c.rect(31, 7, 31, 25, C('oak', 1)); c.rect(2, 25, 31, 25, C('oak', 1)); c.rect(4, 8, 29, 23, C('silt', 4)); c.rect(4, 8, 29, 8, C('silt', 2))
    for k, (ramp, t) in enumerate((('madder', 3), ('wine', 2), ('pine', 3), ('slate', 3), ('gilt', 3))):
        x = 5 + k * 5
        c.map(x, 9 + (k == 1), ['.6..', '677.', '7888', '7889', '.9..'], K); c.rect(x + 1, 14, x + 1, 17, C(IRON, 3)); c.rect(x, 18, x + 3, 21, C(ramp, t)); c.rect(x, 18, x + 3, 18, C(ramp, min(4, t + 1))); c.rect(x, 21, x + 3, 21, C(ramp, t - 1))
    c.rect(3, 26, 30, 26, C('madder', 1))
    return hang(c, 2)


def window_red():
    """Over the river side. The sill is for whatever has to cool, and for whoever comes to smell it."""
    c, box = casement(4, 43, 5, 22, 3, 'silt', 831, 4, 4, 16)
    c.rect(2, 23, 45, 24, C('silt', 4)); c.rect(2, 24, 45, 24, C('silt', 2))
    for x, flip in ((5, False), (36, True)):
        lay(c, lambda n: n.map(x, 7, ['WWWWWW', 'WwWwWw', 'WwWwwv', 'WwWwv.', 'Wwwv..', 'Wwv...', 'Ww....', 'Wv....', 'v.....'], {'W': C('ivory', 4), 'w': C('ivory', 3), 'v': C('ivory', 2)}, flip), line=('silt', 1))
    return window(c, 3, box)


def stove_soup(frame):
    """A stove of cream tiles as tall as a door, a niche in its middle, and in the niche the soup. It was put on for eleven people the
    winter there was one of her; nobody remembers it coming off."""
    c, yy, xx, cx, y1 = piece(3, 1, 38)
    x0, x1 = cx - 19, cx + 19
    c.rect(x0 - 2, y1 - 5, x1 + 2, y1, C('silt', 3)); c.rect(x0 - 2, y1 - 5, x1 + 2, y1 - 5, C('silt', 5)); c.rect(x0 - 2, y1, x1 + 2, y1, C('silt', 1))
    c.rect(x0, 6, x1, y1 - 6, C('ivory', 3)); c.rect(x0, 6, x0 + 1, y1 - 6, C('ivory', 4)); c.rect(x1 - 2, 6, x1, y1 - 6, C('ivory', 2)); c.rect(x1, 6, x1, y1 - 6, C('ivory', 1))
    for y in range(9, y1 - 7, 8):
        c.rect(x0, y, x1, y, C('ivory', 2))
    for x in range(x0 + 8, x1, 8):
        c.rect(x, 7, x, y1 - 7, C('ivory', 2))
    for x, y in ((x0 + 2, 10), (x1 - 5, 10), (x0 + 2, 26), (x0 + 2, 42), (x1 - 5, 42)):      # a red flower on some of them, by five different hands
        c.map(x, y, ['.a.', 'aba', '.a.', '.c.', 'cc.'], {'a': C('madder', 3), 'b': C('gilt', 3), 'c': C('woad', 2)})
    c.rect(x0 - 3, 2, x1 + 3, 6, C('ivory', 3)); c.rect(x0 - 3, 2, x1 + 3, 2, C('ivory', 4)); c.rect(x0 - 3, 5, x1 + 3, 6, C('ivory', 1)); c.rect(x0 - 1, 4, x1 + 1, 4, C('madder', 3))
    niche = (np.abs(xx - cx) <= 13) & (yy >= 20) & (yy <= y1 - 17) | (np.hypot((xx - cx) / 13.4, (yy - 21) / 9) < 1) & (yy <= 21)
    c.fill(grow(niche) & ~niche, 'madder', 2); c.fill(niche, 'cocoa', 0)
    warm = niche & (np.hypot((xx - cx) / 13, (yy - y1 + 17) / 13) < 1)
    c.fill(warm, 'ember', 1); c.glow = np.where(warm, C('ember', 2), c.glow)
    c.rect(cx - 15, y1 - 16, cx + 15, y1 - 14, C('silt', 4)); c.rect(cx - 15, y1 - 16, cx + 15, y1 - 16, C('silt', 5)); c.rect(cx - 15, y1 - 14, cx + 15, y1 - 14, C('silt', 2))
    coals(c, cx - 12, cx + 12, y1 - 19, y1 - 17, frame, 841, 1.3)
    lid = (0, 0, 1, 1, 0, 0)[frame % 6]
    def pot(n):
        ball(n, cx, y1 - 23, 10, 7, IRON, (4, 3, 2, 1)); n.rect(cx - 10, y1 - 29, cx + 10, y1 - 28, C(IRON, 3)); n.rect(cx - 10, y1 - 29, cx + 9, y1 - 29, C(IRON, 4)); n.rect(cx - 13, y1 - 27, cx - 11, y1 - 26, C(IRON, 3)); n.rect(cx + 11, y1 - 27, cx + 13, y1 - 26, C(IRON, 2))
        n.map(cx - 8, y1 - 33 - lid, ['.......66........', '....bbbbbbbbb....', '.bbbbbcccccccdd..', 'bbccccccccccccddd'], {**K, 'b': C(IRON, 4), 'c': C(IRON, 3), 'd': C(IRON, 2)})
    lay(c, pot, line=('ink', 0))
    if lid:
        c.rect(cx - 7, y1 - 30, cx + 7, y1 - 30, C('pale', 4))
    door = (np.abs(xx - cx) <= 7) & (yy >= y1 - 12) & (yy <= y1 - 6)
    c.fill(grow(door) & (yy < y1 - 5), IRON, 3); c.fill(door, 'ember', 1); c.glow = np.where(door, C('ember', 2), c.glow)
    fire(c, cx, y1 - 6, frame, .4); c.rect(cx - 3, y1 - 12, cx - 3, y1 - 6, C(IRON, 1)); c.rect(cx + 3, y1 - 12, cx + 3, y1 - 6, C(IRON, 1))
    lay(c, lambda n: (n.rect(x1 - 1, 24, x1 - 1, 27, C(IRON, 3)), n.map(x1 - 3, 27, ['..4..', '..3..', '..3..', '..3..', '4433.', '.332.'], {q: C('stone', int(q)) for q in '234'})))
    return c, cx


def pegged(n, x, y, rows, key, seed=0):
    """Something on the line, its top on row `y`, a peg at each shoulder."""
    n.map(x, y, rows, key)


def washing():
    """Everybody's, each by its colour, on one line across the room. A sheet hangs in the middle, and has something behind it."""
    c, yy, xx, cx, y1 = piece(9, 1, 30, 1)
    w = c.w
    rope = lambda x: 7 + round(5 * (1 - ((x - w / 2) / (w / 2)) ** 2))
    for i, t in enumerate((5, 3, 2)):                                         # the prop, and the hook at the wall's end
        c.rect(4 + i, 3, 4 + i, y1 - 3, C('oak', t)); c.rect(w - 7 + i, 3, w - 7 + i, y1 - 3, C('oak', t))
    for x in (5, w - 6):
        c.rect(x - 5 + (x < 9), y1 - 2, x + 5 - (x > 9), y1, C('oak', 3)); c.rect(x - 5 + (x < 9), y1 - 2, x + 5 - (x > 9), y1 - 2, C('oak', 5)); c.rect(x - 5 + (x < 9), y1, x + 5 - (x > 9), y1, C('oak', 1))
    def tones(ramp, t):
        return {'a': C(ramp, t + 1), 'b': C(ramp, t), 'c': C(ramp, t - 1), 'd': C(ramp, max(0, t - 2)), 'W': C('ivory', 4), 'w': C('ivory', 3), 'v': C('ivory', 2), 'y': C('gilt', 3), 'r': C('madder', 3), 'q': C('madder', 2)}
    def hung(x, rows, ramp, t):
        y = rope(x + len(rows[0]) // 2) + 1
        lay(c, lambda n: n.map(x, y, rows, tones(ramp, t)))
        for q in (x + 1, x + len(rows[0]) - 2):
            c.rect(q, y - 2, q, y + 1, C('hide', 5)); c.dot(q, y + 1, C('hide', 3))
    # Tilly's: they would fit a cat
    hung(10, ['bbbbbbbc', 'abbccbbc', 'abbccbbc', 'abb..bbc', 'abb..bbc', 'aab..bcc'], 'umber', 2)
    # an apron of Perrine's, with the sum still on it
    hung(21, ['WwwwwwwwwV'.replace('V', 'v'), 'WWwwwwwwwv', 'WWwqqwqwwv', 'WWwwwwwwwv', 'WWwqwqqwwv', 'WWwwwwwwvv', 'WWwwwwwwvv', 'WWwwwwwwvv', 'WWwwwwwvvv', 'WWWwwwwvvv', '.WwwwwvvV.'.replace('V', 'v'), '..rrrrrr..'], 'slate', 3)
    # Loras's shirt, which cannot hang without a gesture
    hung(35, ['...abbbbbbc...', '.abbbbbbbbbcc.', 'abbcbbbbbbcbcd', 'abc.bbbbbbc.bcd', 'abc.abbbbbc..bcd', 'ab..abbbbbc...cdd', 'bb..abbbbcc....cW', 'WW..abbbbcc......', '....abbbccc......', '....aabbccc......', '....abbccdd......', '....abccccd......'], 'wine', 2)
    # the mayor's, as far as they show
    y = rope(w // 2 + 3) + 1
    lay(c, lambda n: n.map(w // 2 - 11, y + 13, ['abbbbbbc.abbbbbbc', 'abbbbbbc.abbbbbbc', 'abbbbbcc.abbbbbcc', 'abbbbbc..abbbbbc.', 'abbbbbc..abbbbbc.', 'abbbbcc..abbbbcc.', 'yyyyyy...yyyyyy..', 'abbbbc...abbbbc..'], tones('water', 3)))
    def sheet(n):
        a, b = w // 2 - 17, w // 2 + 15
        for x in range(a, b + 1):
            top_ = rope(x) + 1
            foot = top_ + 15 + round(1.4 * np.sin((x - a) / 5.2) + (x - a) * .03)
            fold = np.sin((x - a) / 4.4) + .5 * np.sin((x - a) / 2.1 + 1)
            t = 5 if fold > .55 else 4 if fold > -.55 else 3
            n.rect(x, top_, x, foot, C('plaster', t)); n.dot(x, foot, C('plaster', 2)); n.dot(x, top_, C('plaster', 3)); n.dot(x, foot - 2, C('woad', 3))
    lay(c, sheet)
    for q in (w // 2 - 15, w // 2 - 1, w // 2 + 13):
        c.rect(q, rope(q) - 1, q, rope(q) + 2, C('hide', 5)); c.dot(q, rope(q) + 2, C('hide', 3))
    # the lute-maker's waistcoat; the lady of the blue house's, sprigged; two socks that have not met
    hung(91, ['.bb....bb.', 'abb....bbc', 'abbb..bbbc', 'abbby.bbbc', 'aabb.ybbcc', 'aabby.bbcc', 'aabb..bbcc', 'aabb..bccc', '.ab....cc.'], 'pine', 3)
    hung(105, ['....bbbb....', '...abbbbc...', '..abbbbbbc..', '..abbbbbbc..', '...ybbyyb...', '..abbbbbbc..', '.abbrbbbbcc.', '.abbbbbrbcc.', 'aabbbbbbbccc', 'aabrbbrbbbcc', 'abbbbbbbbbcc', 'abbbbrbbrbcc', '.cbbcbbbcbc.'], 'deep', 3)
    hung(120, ['abbb', 'abbb', 'yyyy', 'abbc', 'abbc', 'abbbb.', 'abbbbc', '.bbcc.'], 'woad', 2)
    hung(129, ['abbc', 'rrrr', 'abbc', 'rrrr', 'abbcc.', 'abbbcc', '.bccc.'], 'straw', 3)
    for x in range(7, w - 6):
        if c.c[rope(x), x] < 0:
            c.dot(x, rope(x), C('hide', 4)); c.dot(x, rope(x) + 1, INK) if c.c[rope(x) + 1, x] < 0 else None
    return stand(c, 9, 1)


def table_soup():
    """Five bowls for five bells, each of its own colour, and one more spoon than anybody has asked for."""
    c, yy, xx, cx, y1 = piece(4, 2, 5)
    x0, x1, y0, front = 2, 63, 7, y1 - 12
    for x in (6, 55):
        leg(c, x, front + 3, y1, 4, 'chestnut', 2)
    c.rect(10, y1 - 5, 55, y1 - 4, C('chestnut', 1))
    top(c, x0, y0, x1, front, 851, 4, 'chestnut', 3, joints=())
    cloth = (yy >= y0 + 1) & (yy <= front + 6) & (xx >= 12) & (xx <= 53)
    c.fill(cloth, 'ivory', 4); c.fill(cloth & (yy > front), 'ivory', 2); c.fill(cloth & (yy == front), 'ivory', 3)
    for x in (15, 16, 49, 50):
        c.fill(cloth & (xx == x), 'madder', 3); c.fill(cloth & (xx == x) & (yy > front), 'madder', 2)
    c.fill(cloth & (yy == front + 6), 'ivory', 1)
    for k, (x, y, ramp, t) in enumerate(((5, y0 + 9, 'madder', 3), (18, y0 + 14, 'wine', 2), (30, y0 + 15, 'pine', 3), (42, y0 + 14, 'slate', 3), (54, y0 + 9, 'gilt', 3))):
        lay(c, lambda n: n.map(x, y - 4, ['.aaaaa.', 'aoooooc', 'boOoooc', '.bbbcc.', '..bcc..'], {'a': C(ramp, min(4, t + 1)), 'b': C(ramp, t), 'c': C(ramp, t - 1), 'o': C('hair', 2), 'O': C('hair', 3)}), line=('chestnut', 1))
        c.rect(x + 8, y - 3, x + 8, y + 1, C('stone', 4)) if k < 4 else None
    lay(c, lambda n: (round_loaf(n, 26, y0 + 5, 13, 'bread')), line=('chestnut', 1))
    c.rect(20, y0 + 2, 20, y0 + 7, C('stone', 5)); c.map(19, y0 + 1, ['44', '44'], {'4': C('stone', 4)})
    f = candle(c, 43, y0 + 5, 6); c.map(41, y0 + 6, ['888876', '.8776.'], K)
    return stand(c, 4, 2, flame=f)


def shoes_five():
    """At the foot of the stair, so that nobody wakes the others: five pairs, by size, and she could put a name to each in the dark."""
    c, yy, xx, cx, y1 = piece(3, 1, 0)
    c.rect(2, 3, 47, y1 - 1, C('hide', 2)); c.rect(3, 4, 46, y1 - 2, C('hide', 3))
    for x in range(4, 46, 3):
        c.rect(x, 4, x, y1 - 2, C('hide', 2))
    for k, (x, h, ramp, t) in enumerate(((5, 5, 'umber', 2), (13, 7, 'wine', 2), (22, 7, 'pine', 3), (31, 6, 'slate', 2), (39, 8, 'cocoa', 2))):
        for i in (0, 4):
            y = 12 - (h - 5) // 2 + (i == 4 and k == 1) * 2
            lay(c, lambda n: (n.rect(x + i, y - h // 2 - 1, x + i + 2, y + h - h // 2 - 2, C(ramp, t)), n.rect(x + i, y - h // 2 - 1, x + i + 2, y - h // 2 - 1, C('cocoa', 0)), n.dot(x + i, y + h - h // 2 - 3, C(ramp, t + 1))), line=('cocoa', 0))
    return stand(c, 3, 1, flat=True)


def basket_linen():
    """What is dry, folded: she knows whose by the creases."""
    c, yy, xx, cx, y1 = piece(2, 1, 5)
    lay(c, lambda n: [n.rect(x, y, x + w, y + 3, C(ramp, t)) or n.rect(x, y, x + w, y, C(ramp, t + 1)) or n.rect(x, y + 3, x + w, y + 3, C(ramp, t - 1)) for x, y, w, ramp, t in ((7, y1 - 15, 17, 'ivory', 3), (9, y1 - 18, 13, 'woad', 3), (8, y1 - 12, 17, 'ivory', 3))])
    m = (yy >= y1 - 9) & (yy <= y1) & (np.abs(xx - cx) <= 13 - (yy - y1 + 9) * .25)
    def wicker(n):
        n.fill(m, 'thatch', 2); n.fill(m & ((xx // 3 + yy // 2) % 2 == 0), 'thatch', 3); n.fill(m & (xx > cx + 7), 'thatch', 2); n.fill(m & (yy == y1), 'thatch', 1)
        n.rect(cx - 14, y1 - 10, cx + 14, y1 - 9, C('thatch', 4)); n.rect(cx - 14, y1 - 9, cx + 14, y1 - 9, C('thatch', 1))
    lay(c, wicker)
    return stand(c, 2, 1)


def red():
    stoves = [stove_soup(i) for i in range(6)]
    sx = stoves[0][1]
    return {'stove_soup': stand([c for c, _ in stoves], 3, 1, flame=[sx, 32], steam=[sx + 1, 16], burns='hearth'),
            **{f.__name__: f() for f in (stairs_red, ladder_tilly, bells_five, window_red, washing, table_soup, shoes_five, basket_linen)}}


# ---- the blue house: one geranium, later


def blue_wall(c):
    """Blue lime, sky over slate, and a white shelf-rail the length of the house: whatever is level is for pots."""
    limed(c, 5, 20, 911, 'woad', 3)
    yy, xx = grid_of(c)
    c.fill((yy > 22) & (yy < 30), 'woad', 2); c.fill((yy > 22) & (yy < 30) & (xx % 11 == 0), 'woad', 1); c.fill((yy > 22) & (yy < 30) & (xx % 11 == 1), 'woad', 3)
    rail(c, 20, 'plaster', 3); c.rect(0, 20, c.w - 1, 20, C('plaster', 4)); c.rect(0, 23, c.w - 1, 23, C('woad', 1)); plate(c, 912, 'hide', 3); skirting(c, 'plaster', 2)


def blue_floor(c, worn):
    """Pale boards, washed by four hundred waterings a day; each pot that ever stood there has left its ring."""
    rooms.boards(c, 921, [('hide', 4), ('hide', 4), ('boulder', 4)], (7, 10), (50, 110), worn, .1)
    yy, xx = grid_of(c)
    for x, y in ((62, 34), (73, 38), (150, 42), (48, 108), (59, 112), (176, 104), (120, 112), (22, 88), (166, 110)):
        c.shade((np.abs(np.hypot(xx - x, (yy - y) * 1.5) - 4.6) < .7) & ((xx * 3 + yy) % 7 > 0), -1)


LEAVES = ['...bb.bb...', '.bbcabbaab.', 'bccabbcabba', 'bcabbccabaa', '.abacbabba.', '..aabaaab..']
HEADS = (['.cd.', 'bccb', '.ab.'], ['.cc.', 'cdcb', 'bcba', '.ba.'], ['cd', 'bb'])
SORTS = (('red', 1), ('red', 1), ('petal', 1), ('red', 1), ('plaster', 1), ('madder', 2))  # the family's red, and what it married


def pot(c, x, y, k, blooms=3):
    """One of them, its pot's foot on row `y` and its middle on column `x`: 7 wide, 15 high, no two holding their heads alike."""
    ramp, t = SORTS[k % 6]
    def one(n):
        clay = {q: C('russet' if k % 4 else 'tan', int(q)) for q in '1234'}
        n.map(x - 5, y - 11, LEAVES, {'a': C('pine', 1), 'b': C('pine', 2), 'c': C('grass', 2)}, k % 2 > 0)
        n.map(x - 3, y - 5, ['4333322', '2222211', '.33322.', '.33322.', '.33221.', '..221..'], clay)
        for i in range(blooms):
            n.map(x + ((-5, 0, 3), (-4, 2, -1), (-5, -1, 3))[k % 3][i], y - ((13, 15, 12), (14, 13, 10), (11, 14, 13))[k % 3][i], HEADS[(k + i) % 3], {q: C(ramp, t + j) for j, q in enumerate('abcd')})
    lay(c, one, line=('pine', 0))


def window_blue():
    """All the width of the breakfast table, and the better half of the view is family."""
    c, box = casement(3, 78, 5, 25, 5, 'plaster', 931, 5, 4)
    for x in (27, 53):
        c.rect(x, 6, x, 24, C('plaster', 4)); c.rect(x + 1, 6, x + 1, 24, C('plaster', 2))
    c.rect(3, 26, 78, 27, C('plaster', 4)); c.rect(3, 28, 78, 28, C('plaster', 2))
    for k, x in enumerate((10, 21, 40, 60, 71)):
        pot(c, x, 26, k + 1, 2 + k % 2)
    return window(c, 5, box)


def tree_family():
    """Everybody, from the first one down: pressed flowers on linen, and a name under each."""
    c = Cel(34, 34)
    c.rect(2, 4, 31, 27, C('hide', 2)); c.rect(2, 4, 31, 4, C('hide', 4)); c.rect(2, 27, 31, 27, C('hide', 0)); c.rect(4, 6, 29, 25, C('ivory', 3)); c.rect(4, 6, 29, 6, C('ivory', 1))
    ink_ = C('pine', 2)
    c.rect(16, 11, 16, 13, ink_); c.rect(9, 13, 24, 13, ink_)
    for x in (9, 24):
        c.rect(x, 13, x, 18, ink_); c.rect(x - 3, 18, x + 3, 18, ink_); c.rect(x - 3, 18, x - 3, 21, ink_); c.rect(x + 3, 18, x + 3, 21, ink_)
    c.map(15, 8, ['.b.', 'bcb', '.b.'], {'b': C('red', 2), 'c': C('red', 3)})
    for x, y, ramp in ((8, 15, 'red'), (23, 15, 'petal'), (5, 21, 'red'), (11, 21, 'madder'), (20, 21, 'petal'), (26, 21, 'red')):
        c.rect(x, y, x + 1, y + 1, C(ramp, 2)); c.dot(x, y, C(ramp, 3)); c.rect(x - 1, y + 3, x + 2, y + 3, C('ivory', 1))
    return hang(c, 2)


def stairs_blue():
    """Up to the other three hundred. They have one side of it, she has the other."""
    c, yy, xx, cx, y1 = piece(4, 1, 40)
    step = np.clip((xx - 2) // 9, 0, 6)
    top_, low = y1 - 5 - 6 * step, y1 - (xx - 2) * 6 / 9 + 7
    within = (xx >= 2) & (xx <= 63) & (yy <= y1)
    under = within & (yy > low)
    c.fill(under, 'woad', 1); c.fill(under & (xx % 9 == 0), 'woad', 0); c.fill(under & (xx % 9 == 1), 'woad', 2)
    string = within & (yy >= top_) & (yy <= low)
    c.fill(string, 'plaster', 3); c.fill(string & (yy > low - 2), 'plaster', 1); c.fill(string & (yy >= top_ + 2) & (yy <= top_ + 3), 'plaster', 2)
    for k in range(7):
        x, y = 2 + 9 * k, y1 - 5 - 6 * k
        c.rect(x, y, min(63, x + 9), y + 1, C('hide', 4)); c.rect(x, y, min(63, x + 9), y, C('hide', 5)); c.rect(x, y + 2, min(63, x + 8), y + 2, C('hide', 1))
    for k in (4, 3, 2, 1, 0):
        pot(c, 7 + 9 * k + (k == 0), y1 - 6 - 6 * k, k * 5 + 1, 3 - k % 2)
    c.c[0] = -1
    return stand(c, 4, 1)


def stove_blue(frame):
    """White tiles with a blue flower on each, and on the top of it the kettle: they don't care for cold water."""
    c, yy, xx, cx, y1 = piece(2, 1, 34)
    c.rect(13, 1, 20, 14, C('plaster', 2)); c.rect(13, 1, 14, 14, C('plaster', 4)); c.rect(20, 1, 20, 14, C('plaster', 1))
    c.rect(3, 16, 30, y1, C('plaster', 3)); c.rect(3, 16, 4, y1, C('plaster', 4)); c.rect(29, 16, 30, y1, C('plaster', 1)); c.rect(1, 13, 32, 16, C('plaster', 3)); c.rect(1, 13, 32, 13, C('plaster', 5)); c.rect(1, 16, 32, 16, C('plaster', 1))
    for y in (24, 32, 40):
        c.rect(3, y, 30, y, C('plaster', 2))
    for x in (12, 21):
        c.rect(x, 17, x, y1, C('plaster', 2))
    for x in (6, 15, 24):
        for y in (18, 26, 34, 42):
            c.map(x, y + 1, ['.b.', 'bab', '.b.'], {'a': C('woad', 3), 'b': C('woad', 2)})
    mouth = (np.abs(xx - 16.5) < 8) & (yy >= 29) & (yy <= y1 - 4) | (np.hypot((xx - 16.5) / 8, (yy - 29) / 6) < 1) & (yy <= 29)
    c.fill(grow(mouth) & ~mouth, IRON, 2); c.fill(mouth, 'cocoa', 0)
    hot = mouth & (yy > 30); c.fill(hot, 'ember', 1); c.glow = np.where(hot, C('ember', 1), c.glow)
    fire(c, 16, y1 - 5, frame, .75)
    c.rect(1, y1 - 3, 32, y1, C('stone', 3)); c.rect(1, y1 - 3, 32, y1 - 3, C('stone', 5)); c.rect(1, y1, 32, y1, C('stone', 1))
    lay(c, lambda n: n.map(3, 4, ['..aaa...', '.a...a..', '.accca..', 'bddcccbb', '.dcccb.b', '.ccbba..', '.cbbaa..'], {'a': C('copper', 1), 'b': C('copper', 2), 'c': C('copper', 3), 'd': C('copper', 4)}))
    return c


def rug_blue():
    """Plaited out of old petticoats, round and round, the blue ones last."""
    c = Cel(114, 50)
    yy, xx = grid_of(c)
    r = np.hypot((xx - 56.5) / 55, (yy - 24.5) / 23)
    ring = np.clip((r * 11).astype(int), 0, 11)
    on = r < 1
    for k, (ramp, t) in enumerate((('plaster', 3), ('woad', 3), ('woad', 2), ('plaster', 2), ('woad', 3), ('woad', 3), ('wine', 3), ('plaster', 3), ('woad', 2), ('woad', 2), ('woad', 1))):
        c.fill(on & (ring == k), ramp, t)
    turn = ((np.arctan2(yy - 24.5, xx - 56.5) * 40).astype(int) + ring * 3) % 6 == 0
    c.shade(on & turn, -1)
    return stand(c, 7, 3, flat=True)


def table_tea(frame):
    """Breakfast for two: one cup to drink from, one jug with a narrow spout."""
    c, yy, xx, cx, y1 = piece(2, 1, 10)
    c.rect(cx - 2, 16, cx + 1, y1 - 3, C('plaster', 2)); c.rect(cx - 2, 16, cx - 2, y1 - 3, C('plaster', 4)); c.rect(cx - 8, y1 - 2, cx + 7, y1, C('plaster', 2)); c.rect(cx - 8, y1 - 2, cx + 7, y1 - 2, C('plaster', 4)); c.rect(cx - 8, y1, cx + 7, y1, C('plaster', 0))
    cloth = ellipse(c.h, c.w, cx - .5, 10, 15.4, 7)
    fall = np.zeros_like(cloth)
    for d in range(1, 7):
        fall |= move(cloth, 0, d) & ((xx // 4 % 2 == 0) | (d < 6))
    c.fill(fall, 'ivory', 2); c.fill(fall & (xx % 8 > 5), 'ivory', 1); c.fill(cloth, 'ivory', 4); c.fill(cloth & ~move(cloth, 0, -1) | fall & move(cloth, 0, 5) & ~move(cloth, 0, 4), 'woad', 3)
    lay(c, lambda n: n.map(4, 9, ['.aaaa..', 'aooooab', '.bbbb.b', '..bbc..'], {'a': C('plaster', 5), 'b': C('woad', 3), 'c': C('woad', 2), 'o': C('hair', 2)}), line=('ivory', 1))
    lay(c, lambda n: n.map(21, 5, ['..aa...', '.a..ab.', '.ccc..b', 'dcccbb.', '.cccb..', '.ccbb..'], {'a': C('copper', 1), 'b': C('copper', 2), 'c': C('copper', 3), 'd': C('copper', 4)}), line=('ivory', 1))
    c.map(11, 12, ['.4433.', '433322', '.2222.'], {q: C('tan', int(q)) for q in '234'})
    return c, candle(c, 16, 9, 5, frame)


def chair_mother():
    """The first one. It is older than the stair, and has the cushion."""
    c, yy, xx, cx, y1 = piece(1, 1, 26, 3)
    for x in (5, 17):
        leg(c, x, y1 - 11, y1, 2, 'hide', 3)
    c.rect(4, y1 - 14, 19, y1 - 10, C('hide', 3)); c.rect(4, y1 - 14, 19, y1 - 14, C('hide', 5)); c.rect(4, y1 - 10, 19, y1 - 10, C('hide', 1))
    c.rect(5, y1 - 17, 18, y1 - 14, C('wine', 3)); c.rect(5, y1 - 17, 18, y1 - 17, C('wine', 4)); c.rect(5, y1 - 14, 18, y1 - 14, C('wine', 1))
    def plant(n):
        n.rect(7, y1 - 25, 16, y1 - 23, C('russet', 3)); n.rect(7, y1 - 25, 16, y1 - 25, C('russet', 4)); n.rect(8, y1 - 22, 15, y1 - 17, C('russet', 2)); n.rect(8, y1 - 22, 9, y1 - 18, C('russet', 3)); n.rect(14, y1 - 22, 15, y1 - 17, C('russet', 1)); n.line(12, y1 - 22, 13, y1 - 18, C('russet', 0))
        for x, y, k in ((1, 8, 0), (10, 7, 1), (5, 4, 0), (4, 10, 1), (9, 11, 0), (2, 12, 0)):
            n.map(x, y, LEAVES, {'a': C('pine', 1), 'b': C('pine', 2), 'c': C('grass', 2)}, k > 0)
        for i, (x, y) in enumerate(((2, 6), (8, 1), (14, 4), (18, 8), (6, 9), (12, 10), (1, 12))):
            n.map(x, y, HEADS[1 if i % 3 else 0], {q: C('red', j + 1) for j, q in enumerate('abcd')})
    lay(c, plant, line=('pine', 0))
    return stand(c, 1, 1)


def stand_pots():
    """The cousins, by height, turned a quarter every morning so that nobody feels passed over."""
    c, yy, xx, cx, y1 = piece(3, 1, 36)
    for x in (2, 46):
        c.rect(x, 20, x + 1, y1, C('plaster', 3)); c.rect(x, 20, x, y1, C('plaster', 5))
    for row, (y, x0, x1, xs) in enumerate(((18, 11, 38, (18, 31)), (33, 4, 45, (11, 24, 37)), (48, 2, 47, (9, 24, 40)))):
        c.rect(x0, y - 1, x1, y + 1, C('plaster', 3)); c.rect(x0, y - 1, x1, y - 1, C('plaster', 5)); c.rect(x0, y + 1, x1, y + 1, C('plaster', 1))
        for i, x in enumerate(xs):
            pot(c, x, y - 1, row * 4 + i * 3 + 2, 3 - (i == 1))
    return stand(c, 3, 1)


def bed_blue():
    """Hers: white iron and a patchwork, with the two that don't sleep well at its foot."""
    c, y1, x1 = bed_frame(8, 0, 'plaster')
    pillow(c, 4, 10, x1 - 2, 15)
    c.rect(3, 16, x1 - 1, 18, C('plaster', 4)); c.rect(3, 18, x1 - 1, 18, C('ivory', 1))
    blanket(c, 3, 19, x1 - 1, y1 - 6, 'woad', 2, 12, 3)
    for j in range(3):
        for i in range(4):
            if (i + j) % 2 == 0:
                c.rect(4 + i * 3, 21 + j * 4, 6 + i * 3, 24 + j * 4, C(('petal', 'woad', 'plaster')[(i + j * 2) % 3], (2, 3, 3)[(i + j * 2) % 3]))
    footboard(c, y1, x1, 'plaster')
    return stand(c, 1, 2)


def nursery():
    """Cuttings, in every egg cup of the house, each with a flag and a birthday."""
    c, yy, xx, cx, y1 = piece(3, 1, 4)
    for x in (4, 42):
        leg(c, x, 12, y1, 3, 'hide', 3)
    top(c, 2, 6, 47, 12, 951, 3, 'hide', 4)
    for k, x in enumerate((5, 12, 20, 27, 35, 42)):
        y = 10 + k % 2
        def cup(n):
            n.map(x - 1, y - 2, ['4443', '3332', '.32.'], {q: C(('plaster', 'woad')[k % 3 == 1], int(q)) for q in '234'})
            n.rect(x, y - 6 + k % 2, x, y - 3, C('pine', 3)); n.map(x - 1, y - 7 + k % 2, ['cb.', '.bb'], {'b': C('pine', 3), 'c': C('grass', 3)}, k % 2 > 0)
        lay(c, cup, line=('hide', 1))
        c.rect(x + 3, y - 4, x + 3, y, C('hide', 2)); c.rect(x + 3, y - 5, x + 4, y - 4, C(('red', 'petal', 'ivory')[k % 3], 3))
    return stand(c, 3, 1)


def patient():
    """Under glass, on the best stool, in a scarf."""
    c, yy, xx, cx, y1 = piece(1, 1, 18)
    for x in (3, 13):
        leg(c, x, y1 - 9, y1, 2, 'hide', 2)
    c.rect(2, y1 - 12, 15, y1 - 9, C('hide', 3)); c.rect(2, y1 - 12, 15, y1 - 12, C('hide', 5)); c.rect(2, y1 - 9, 15, y1 - 9, C('hide', 1))
    y = y1 - 12
    bell = (np.abs(xx - 8.5) < 6.6) & (yy >= y - 10) & (yy <= y) | (np.hypot((xx - 8.5) / 6.6, (yy - y + 10) / 7) < 1) & (yy <= y - 10)
    c.fill(bell, 'mist', 1); c.fill(bell & (xx > 11), 'mist', 0)
    lay(c, lambda n: (n.map(6, y - 5, ['43332', '.322.', '.322.', '.321.', '.221.'], {q: C('russet', int(q)) for q in '1234'}), n.rect(5, y - 6, 11, y - 5, C('madder', 3)), n.rect(10, y - 4, 11, y - 1, C('madder', 2)),
                      n.line(8, y - 7, 8, y - 11, C('pine', 3)), n.map(5, y - 11, ['.bb..', 'b..bb', 'b...b'], {'b': C('moss', 3)}), n.map(8, y - 13, ['.b', 'bc'], {'b': C('petal', 2), 'c': C('petal', 3)})), line=('pine', 0))
    c.fill(bell & ~grow(grow(~bell)) & (xx == 4) & (yy < y - 3), 'mist', 5); c.fill(bell & (yy == y), 'mist', 3); c.rect(8, y - 18, 9, y - 17, C('mist', 4))
    return stand(c, 1, 1)


def pots_row():
    """Those who came in for the frost, one year, and were asked to stay."""
    c, yy, xx, cx, y1 = piece(4, 1, 8)
    for k, x in enumerate((7, 20, 32, 45, 58)):
        pot(c, x, y1, k * 5 + 2, 3 - k % 2)
    return stand(c, 4, 1)


def chair_pots():
    """A chair for visitors. It has visitors."""
    c, yy, xx, cx, y1 = piece(1, 1, 17)
    for x in (3, 13):
        c.rect(x, 3, x + 1, y1, C('hide', 3)); c.rect(x, 3, x, y1, C('hide', 4))
    for y in (4, 9):
        c.rect(3, y, 14, y + 1, C('hide', 3)); c.rect(3, y, 14, y, C('hide', 5))
    c.rect(2, y1 - 11, 15, y1 - 8, C('hide', 3)); c.rect(2, y1 - 11, 15, y1 - 11, C('hide', 5)); c.rect(2, y1 - 8, 15, y1 - 8, C('hide', 1))
    pot(c, 8, y1 - 10, 2)
    return stand(c, 1, 1)


def can_water():
    """Emptied forty times before noon, and a drop of each on the floor."""
    c, yy, xx, cx, y1 = piece(1, 1, 0)
    c.map(1, 3, ['...aaaa.......', '..a....a......', '..a....a....d.', '.cccccca...db.', '.dcccbba..db..', '.dccccbbadb...', '.dccccbbbb....', '.dccccbba.....', '.dccccbba.....', '..ccbbba......'], {'a': C('copper', 1), 'b': C('copper', 2), 'c': C('copper', 3), 'd': C('copper', 4)})
    return stand(c, 1, 1)


def blue():
    stoves, tea = [stove_blue(i) for i in range(6)], [table_tea(i) for i in range(4)]
    return {'stove_blue': stand(stoves, 2, 1, flame=[16, 36], steam=[4, 6], burns='hearth'), 'table_tea': stand([c for c, _ in tea], 2, 1, flame=tea[0][1], fps=6),
            'bed_blue': bed_blue(), 'covers_blue': bedclothes(bed_blue, 5, 16, 19, 34, ('plaster', 4)),
            **{f.__name__: f() for f in (window_blue, tree_family, stairs_blue, rug_blue, chair_mother, stand_pots, nursery, patient, pots_row, chair_pots, can_water)}}


LOOKS = {'bakery': (bakery_wall, clay_floor, 'oak'), 'luthier': (luthier_wall, luthier_floor, 'timber'),
         'red': (stair_wall, stair_floor, 'cocoa'), 'blue': (blue_wall, blue_floor, 'hide')}
SHELLS = {  # look, the room's cells, its fires (px from the inner wall's left end), the cells feet go to, the door's column
    'bakery': ('bakery', 20, 12, [152], [(9, 6), (4, 6), (14, 5)]),
    'luthier': ('luthier', 22, 12, [268], [(12, 7), (15, 4), (5, 7)]),
    'red': ('red', 20, 13, [208], [(7, 4), (14, 4), (12, 8)]),
    'blue': ('blue', 17, 12, [16], [(8, 7), (4, 4), (11, 4), (11, 8)]),
}


def everything():
    rooms.LOOKS.update(LOOKS)
    rooms.SHELLS.update(SHELLS)
    return {**{name: rooms.shell(name) for name in SHELLS}, **bakery(), **luthier(), **red(), **blue()}


if __name__ == '__main__':
    pack('indoors_quarter', everything())

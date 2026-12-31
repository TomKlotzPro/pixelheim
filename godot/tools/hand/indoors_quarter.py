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


LOOKS = {'bakery': (bakery_wall, clay_floor, 'oak')}
SHELLS = {  # look, the room's cells, its fires (px from the inner wall's left end), the cells feet go to, the door's column
    'bakery': ('bakery', 20, 12, [152], [(9, 6), (4, 6), (14, 5)]),
}


def everything():
    rooms.LOOKS.update(LOOKS)
    rooms.SHELLS.update(SHELLS)
    return {**{name: rooms.shell(name) for name in SHELLS}, **bakery()}


if __name__ == '__main__':
    pack('indoors_quarter', everything())

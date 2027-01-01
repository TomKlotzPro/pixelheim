"""The tale of Old Hessa's grudges (assets/data/tale_hessa.json): the cellar under her rug and its jars (homes_cellar.json), the rug
itself, a red bucket, and what gets out of a jar.

python -B tale_hessa.py: draws them all again from nothing: tale_hessa.png, _lit.png and .json."""
import rooms
from masonry import grid_of
from rooms import flags, stones
from furniture import *

# what a grudge glows like once it has been let go: old light, low, no two alike
LIGHTS = [('amber', 2, 3), ('slate', 2, 3), ('moss', 3, 4), ('lilac', 1, 2), ('wine', 2, 3), ('copper', 2, 3), ('water', 2, 3), ('mist', 1, 2)]


def grudge_jar(c, x, y, w, h, light, full=1.0, lid='hide'):
    """Stoppered glass, its foot on row `y`; what is in it has settled, and shines a little. A slip of paper on the bigger ones."""
    ramp, t, lit = light
    c.rect(x, y - h + 1, x + w - 1, y, C('tar', 1)); c.rect(x, y - h + 1, x, y - 1, C('tar', 3)); c.rect(x + w - 1, y - h + 2, x + w - 1, y, C('tar', 0))
    deep = max(1, round((h - 2) * full))
    for j in range(deep):
        for i in range(1, w - 1):
            tone = t - (j == 0) + (j == deep - 1 and i < w - 2)
            c.dot(x + i, y - j, C(ramp, tone)); c.glow[y - j, x + i] = C(ramp, min(lit, tone + 1))
    c.rect(x, y - h, x + w - 1, y - h, C(lid, 3)); c.rect(x + 1, y - h - 1, x + w - 2, y - h - 1, C(lid, 4)); c.dot(x + w - 1, y - h, C(lid, 1))
    if w > 5 and h > 6:
        c.rect(x + 1, y - 3, x + w - 3, y - 2, C('ivory', 3)); c.rect(x + 1, y - 2, x + w - 4, y - 2, C('ivory', 1))


def row(c, x0, x1, y, high, g, gaps=.06, big=False):
    """A shelf of them, from `x0` to `x1`, feet on row `y`, none taller than `high`."""
    x = x0
    while x < x1 - 2:
        w = int(g.integers(6, 9)) if big else int(g.integers(4, 7))
        if x + w - 1 > x1:
            break
        if g.random() > gaps:
            h = high - 2 - int(g.integers(0, 3))
            grudge_jar(c, x, y, w, max(4, h), LIGHTS[int(g.integers(len(LIGHTS)))], float(g.choice([.5, .7, .9])), str(g.choice(['hide', 'hide', 'khaki', 'madder', 'tar'])))
        x += w + 1


def cellar_wall(c):
    """Field stones and three low vaults in them, each as deep as an arm, every one of them full of jars to the spring of the arch."""
    yy, xx = grid_of(c)
    stones(c, 0, 31, 611, 1, 6, (7, 15))
    c.shade(yy < 5 + (noise(c.h, c.w, 19, 612) - .5) * 6, -1)
    g = rng(613)
    for k, mid in enumerate((31, 96, 161)):
        half = 25
        hole = (np.abs(xx - mid) <= half) & (yy >= 11 - 9 * np.sqrt(np.clip(1 - ((xx - mid) / (half + .5)) ** 2, 0, 1))) & (yy <= 29)
        ring = grow(grow(grow(hole))) & ~hole & (yy < 30)
        turn = np.degrees(np.arctan2(16 - yy, xx - mid))
        c.fill(ring, 'basalt', 2); c.fill(ring & (xx < mid - 6), 'basalt', 3); c.fill(ring & (np.abs((turn + 7) % 14 - 7) < 1.6) & (yy < 13), 'basalt', 0); c.fill(ring & (yy >= 13) & (yy % 6 == 0), 'basalt', 0)
        c.fill(grow(hole) & ~hole & (yy < 30), 'ink', 0)
        c.fill(hole, 'ink', 1); c.fill(hole & (yy < 8), 'ink', 0)
        inner = Cel(c.w, c.h)
        row(inner, mid - half + 1, mid + half - 1, 18, 8, g, .03)
        inner.rect(mid - half, 19, mid + half, 19, C('timber', 3)); inner.rect(mid - half, 20, mid + half, 20, C('timber', 1))
        row(inner, mid - half + 1, mid + half - 1, 28, 8, g, .03)
        inner.rect(mid - half, 29, mid + half, 29, C('timber', 3)); inner.rect(mid - half, 30, mid + half, 30, C('timber', 0))
        keep = hole | ((yy == 30) & (np.abs(xx - mid) <= half))
        c.c = np.where(keep & (inner.c >= 0), inner.c, c.c); c.glow = np.where(keep & (inner.c >= 0), inner.glow, c.glow)
    c.rect(0, 31, c.w - 1, 31, C('ink', 0))


def cellar_floor(c, worn):
    """Flags laid straight on the hill, damp at their edges; one path through them, as wide as one old woman."""
    flags(c, 621, [('stone', 1), ('stone', 1), ('basalt', 1), ('slate', 1)], (9, 14), (12, 27), worn)
    yy, xx = grid_of(c)
    damp = (noise(c.h, c.w, 17, 622, 9) > .66) & (worn < .5)
    c.shade(tidy(damp.astype(int), np.ones_like(damp), 2) > 0, -1)


def shelf(w, seed, high=3, dusted=False, turned=False):
    """A stack of planks with jars to the ceiling. `dusted`: the only one that has been."""
    c, yy, xx, cx, y1 = piece(w, 1, 24)
    x1, g = w * 16 - 1, rng(seed)
    c.rect(2, 2, x1, y1, C(OAK, 0))
    for x in range(7 + seed % 4, x1 - 3, 7):
        c.rect(x, 4, x, y1 - 2, C('ink', 0))
    feet = (13, 25, y1 - 3)
    for k, y in enumerate(feet):
        row(c, 4, x1 - 2, y, 10 if k < 2 else y1 - 3 - 27, g, .04, k == 2 or (high < 3 and k == 1))
        c.rect(3, y + 1, x1 - 1, y + 1, C(T, 4 if dusted else 3)); c.rect(3, y + 2, x1 - 1, y + 2, C(T, 1)); worn(c, 3, x1 - 1, y + 1, seed + y, 7)
    for x, t in ((2, 3), (x1 - 1, 2)):
        c.rect(x, 2, x, y1, C(T, t)); c.rect(x + 1, 2, x + 1, y1, C(T, t - 2))
    c.rect(1, 1, x1 + 1, 2, C(T, 3)); c.rect(1, 1, x1 + 1, 1, C(T, 4)); worn(c, 1, x1 + 1, 1, seed, 8); c.rect(2, 3, x1 - 1, 3, C('ink', 0))
    if not dusted:
        for x in (4, x1 - 5):                                                 # a web nobody has the heart to move
            s = 1 if x == 4 else -1
            c.line(x, 8, x + 4 * s, 4, C('ash', 3)); c.line(x, 6, x + 2 * s, 4, C('ash', 2))
    return stand(c, w, 1)


def stool_lantern(frame):
    """Her stool, and the lantern she reads by."""
    c, yy, xx, cx, y1 = piece(1, 1, 14)
    for x, y in ((4, y1), (12, y1), (8, y1 - 2)):
        leg(c, x, 20, y, 2, T, 1 if x == 8 else 2)
    seat = ellipse(c.h, c.w, 8.5, 19.5, 6.6, 3.2)
    c.fill(move(seat, 0, 2), T, 1); c.fill(move(seat, 0, 1), T, 2); c.fill(seat, T, 3); c.fill(seat & ~move(seat, 1, 1), T, 4)
    c.map(5, 5, ['...ddc...', '..d...c..', '..ddccb..', '.dccccbb.', '.c.....b.', '.c.....b.', '.c.....b.', '.c.....b.', '.c.....b.', '.dccccbb.', 'ddccccbbb'], K)
    c.rect(7, 9, 11, 13, C('amber', 2)); c.glow[9:14, 7:12] = C('amber', 3)
    c.map(8, 9, [['.~.', '-+.', '-*+', '~+-', '.-.'], ['.-.', '.+-', '~*+', '-+~', '.-.'], ['.~.', '.+~', '-*+', '-+-', '.-.'], ['-..', '~+.', '-*+', '~+-', '.-.']][frame % 4], FIRE)
    return stand(c, 1, 1)


def broom():
    """Worn slant, by one person, always the same way."""
    c, yy, xx, cx, y1 = piece(1, 1, 16)
    c.line(12, 2, 8, 21, C('umber', 3)); c.line(13, 2, 9, 21, C('umber', 1))
    c.map(3, 20, ['...34421..', '...wwwww..', '..4433321.', '..4434221.', '.44343221.', '.4344321..', '434343....', '43.43.....'], {**{q: C('straw', int(q)) for q in '1234'}, 'w': C('madder', 2)})
    return stand(c, 1, 1)


def jar_hum(frame):
    """Nobody's. It stands by itself, and the light in it goes round."""
    c, yy, xx, cx, y1 = piece(1, 1, 5)
    grudge_jar(c, 4, y1, 10, 13, ('water', 3, 4), .95)
    a = frame * np.pi / 3
    x, y = 8.5 + 2.6 * np.cos(a), y1 - 6 + 2.8 * np.sin(a)
    m = ellipse(c.h, c.w, x, y, 1.6, 1.4)
    c.fill(m, 'water', 4); c.glow = np.where(m, C('water', 5), c.glow)
    return c


def jar_small():
    """A very small one on a crate of its own, and room beside it."""
    c, yy, xx, cx, y1 = piece(1, 1, 4)
    slats(c, 2, 11, 15, y1, 641, T, 2, (4, 5)); c.rect(1, 8, 16, 10, C(T, 3)); c.rect(1, 10, 16, 10, C(T, 4)); c.rect(2, 11, 15, 11, C(T, 0)); c.rect(2, 15, 15, 15, C(T, 1))
    grudge_jar(c, 4, 9, 4, 5, ('amber', 3, 4), .8)
    c.map(9, 7, ['444', '433'], {'4': C('ivory', 4), '3': C('ivory', 2)})
    return stand(c, 1, 1)


def desk_empty():
    """A plank on two casks: an empty jar with its lid off, slips of paper, a pen."""
    c, yy, xx, cx, y1 = piece(2, 1, 11)
    for x in (4, 21):
        c.rect(x, 17, x + 8, y1, C(T, 2)); c.rect(x, 17, x, y1, C(T, 3)); c.rect(x + 7, 17, x + 8, y1, C(T, 1)); c.rect(x + 3, 17, x + 3, y1, C(T, 1)); c.rect(x, 20, x + 8, 20, C(IRON, 2)); c.rect(x, y1 - 2, x + 8, y1 - 2, C(IRON, 2))
    top(c, 2, 10, 31, 14, 651, 2, T, 3, (12,))
    c.rect(2, 17, 31, 17, C(T, 0))
    lay(c, lambda n: n.map(6, 3, ['.2222.', '3.44.1', '34...1', '3....1', '3....1', '3....1', '322221', '.1111.'], {q: C('tar', int(q) + 1) for q in '1234'}), line=(T, 1))
    lay(c, lambda n: n.map(13, 10, ['4433', '3222'], {q: C('hide', int(q)) for q in '234'}), line=(T, 1))
    for x, y in ((18, 9), (20, 11)):
        lay(c, lambda n: n.map(x, y, ['44443', '4kk43', '33332'], {**{q: C('ivory', int(q)) for q in '234'}, 'k': C('ivory', 0)}), line=(T, 1))
    c.line(27, 11, 30, 3, C('ivory', 4)); c.line(28, 11, 30, 5, C('ivory', 2)); c.rect(26, 11, 28, 12, C('ink', 1))
    return stand(c, 2, 1)




def red_bucket(c, x, y):
    """Its foot on row `y`, eleven wide. Two hoops, a wire handle; the red has gone where a hand went."""
    for j, (x0, x1) in enumerate(((0, 11), (0, 11), (0, 11), (1, 11), (1, 10), (1, 10), (1, 10), (2, 10), (2, 9), (2, 9))):
        for i in range(x0, x1 + 1):
            k = (i - x0) / (x1 - x0)
            c.dot(x + i, y - 9 + j, C('red', 3 if k < .2 else 2 if k < .72 else 1))
    c.rect(x + 1, y - 9, x + 10, y - 9, C('ink', 0)); c.rect(x + 1, y - 10, x + 10, y - 10, C('red', 3)); c.rect(x, y - 9, x, y - 9, C('red', 3))
    for j, a, b in ((-7, 0, 11), (-2, 2, 10)):
        c.rect(x + a, y + j, x + b, y + j, C('tar', 2)); c.rect(x + a + 1, y + j, x + a + 3, y + j, C('tar', 4)); c.dot(x + b, y + j, C('tar', 1))
    c.rect(x + 4, y - 5, x + 5, y - 4, C('timber', 3)); c.dot(x + 7, y - 4, C('red', 1))


def bucket_red():
    c = Cel(18, 20)
    red_bucket(c, 3, 17)
    for px, py in ((3, 6), (4, 4), (6, 2), (8, 2), (10, 2), (12, 4), (13, 6)):
        c.dot(px, py, C('tar', 3))
    for a, b in (((3, 6), (4, 4)), ((4, 4), (7, 2)), ((7, 2), (10, 2)), ((10, 2), (12, 4)), ((12, 4), (13, 6))):
        c.line(*a, *b, C('tar', 3))
    return stand(c, 1, 1)


def bucket_grown():
    """On his doorstep. Something is growing in it, and it isn't a grudge."""
    c = Cel(20, 31)
    red_bucket(c, 4, 28)
    c.rect(5, 19, 14, 19, C('soil', 2))
    for x0, y0, x1, y1 in ((9, 19, 9, 8), (7, 19, 4, 11), (12, 19, 15, 10), (10, 19, 12, 13)):
        c.line(x0, y0, x1, y1, C('leaf', 3))
    for x, y in ((5, 15), (10, 14), (13, 15), (7, 17), (11, 17)):
        c.map(x, y, ['.54', '443', '32.'], {q: C('leaf', int(q)) for q in '2345'})
    flower = ['.44.', '4543', '3432', '.32.']
    for x, y in ((7, 4), (2, 8), (13, 7), (11, 11)):
        c.map(x, y, flower, {'5': C('amber', 4), **{q: C('petal' if q != '5' else 'amber', int(q)) for q in '234'}})
    return stand(c, 1, 1)


def cloth_hump():
    """A cloth over something, behind everything."""
    c, yy, xx, cx, y1 = piece(1, 1, 3)
    m = poly(c.h, c.w, [(2, y1), (3, 9), (5, 4), (9, 3), (13, 5), (15, 10), (16, y1)])
    c.fill(m, 'shroud', 2); c.fill(m & (xx < 7), 'shroud', 3); c.fill(m & (xx > 12), 'shroud', 1); c.fill(m & ~move(m, 0, 1), 'shroud', 4)
    for x0, y0, x1_, y1_ in ((6, 6, 4, y1), (10, 5, 11, y1), (13, 8, 14, y1)):
        c.line(x0, y0, x1_, y1_, C('shroud', 1)); c.line(x0 - 1, y0 + 2, x1_ - 1, y1_, C('shroud', 3))
    c.map(7, y1 - 1, ['rrrr', 'sssr'], {'r': C('red', 2), 's': C('red', 1)})        # where it stops short
    return stand(c, 1, 1)


def hatch():
    """The rug on the shrine's stones, folded back; the boards it lay on, up; a ladder, and light from below."""
    c = Cel(36, 30)
    yy, xx = grid_of(c)
    lid = poly(c.h, c.w, [(11, 2), (29, 1), (30, 10), (11, 10)])              # the lid, leaning back
    c.fill(lid, T, 2)
    for x in (16, 21, 26):
        c.line(x, 2, x, 10, C(T, 0))
    c.fill(lid & ~move(lid, 0, 1), T, 4); c.rect(12, 5, 29, 5, C(T, 1)); c.rect(12, 4, 29, 4, C(T, 3)); c.map(19, 7, ['ddc', 'c.b'], K)
    c.rect(10, 11, 31, 25, C('stone', 3)); c.rect(10, 11, 31, 11, C('stone', 1)); c.rect(10, 25, 31, 25, C('stone', 1)); c.rect(10, 24, 31, 24, C('stone', 4)); c.rect(10, 12, 10, 24, C('stone', 4))
    for x in (17, 25):
        c.rect(x, 24, x, 25, C('stone', 1))
    c.rect(12, 12, 29, 22, C('ink', 0))
    glow = (np.hypot((xx - 20.5) / 10, (yy - 23) / 9) < 1) & (yy >= 14) & (yy <= 22) & (xx >= 13) & (xx <= 28)
    c.fill(glow, 'amber', 1); c.glow = np.where(glow, C('amber', 2), c.glow)
    for x in (17, 24):
        c.rect(x, 9, x, 22, C(T, 4)); c.rect(x + 1, 9, x + 1, 22, C(T, 2))
    for y in (12, 16, 20):
        c.rect(18, y, 24, y, C(T, 3)); c.rect(18, y + 1, 24, y + 1, C(T, 1))
    for j in range(13):                                                       # the rug, rolled, its end towards us
        y = 12 + j
        for i, t in enumerate((1, 3, 3, 2, 2, 1)):
            band = (j // 2) % 4
            c.dot(3 + i, y, C({0: 'madder', 1: 'madder', 2: 'gilt', 3: 'woad'}[band], t))
    c.map(3, 23, ['.1331.', '132231', '123321', '.1111.'], {q: C('madder', int(q)) for q in '123'})
    return stand(c, 1, 1)


def sulk(frame):
    """A grudge out of its jar: a small cold breath that won't leave, hunched, a wisp of it always looking for somebody. No face: it only leans."""
    c = Cel(20, 20)
    yy, xx = grid_of(c)
    a = frame * np.pi / 4
    m = np.zeros((c.h, c.w), bool)
    for k, (x, y, r) in enumerate(((7, 14, 3.1), (11, 14, 3.0), (9, 11.4, 3.0), (12.6, 12, 2.0), (5.4, 12.4, 1.9))):
        m |= ellipse(c.h, c.w, x + .8 * np.sin(a + k * 1.9), y + .6 * np.cos(a + k * 1.3), r, r * .84)
    for k in range(9):                                                        # the wisp: thinner as it goes, and it sways
        y = 9.5 - k * .85
        x = 9 + 2.3 * np.sin(k * .75 + a) * k / 8
        m |= np.hypot(xx - x, yy - y) <= max(.55, 1.5 - k * .14)
    c.fill(m, 'rime', 3)
    c.fill(m & (yy > 11 + (xx - 9) * -.25), 'rime', 2); c.fill(m & (yy > 14), 'rime', 1)
    c.fill(m & ~move(m, 1, 1), 'rime', 5)
    curl = np.abs(np.hypot(xx - 9 - np.sin(a) * .6, (yy - 13) * 1.15) - 2.2) < .5
    c.fill(m & curl & (xx > 7), 'rime', 1)
    return c


def sulk_sheet():
    out = []
    for i in range(8):
        whole = Cel(24, 24)
        whole.put(sulk(i), 2, 2)
        whole.outline(C('rime', 0))
        out.append(whole)
    return out, {'foot': [11, 19], 'fps': 7}


def lantern_loop():
    cels = [stool_lantern(i) for i in range(4)]
    return [cel for cel, _ in cels], dict(cels[0][1], flame=[11, 13], fps=6)


PIECES = {
    'jars_mayor': lambda: shelf(3, 701), 'jars_ana': lambda: shelf(3, 702), 'jars_odo': lambda: shelf(2, 703), 'jars_maren': lambda: shelf(2, 704, dusted=True),
    'jars_kids': lambda: shelf(2, 705), 'jars_goose': lambda: shelf(3, 706), 'jars_last': lambda: shelf(3, 707),
    'stool_lantern': lantern_loop,
    'broom_hessa': broom, 'jar_hum': lambda: stand([jar_hum(i) for i in range(6)], 1, 1, fps=5), 'jar_small': jar_small, 'desk_empty': desk_empty,
    'bucket_red': bucket_red, 'bucket_grown': bucket_grown, 'cloth_hump': cloth_hump, 'hatch': hatch, 'sulk': sulk_sheet,
}


def everything():
    rooms.LOOKS['cellar'] = (cellar_wall, cellar_floor, 'cocoa')
    rooms.SHELLS['cellar'] = ('cellar', 16, 14, [], [(8, 3), (12, 4), (4, 4)], 8)
    return {'cellar': rooms.shell('cellar'), **{name: draw() for name, draw in PIECES.items()}}


if __name__ == '__main__':
    pack('tale_hessa', everything())

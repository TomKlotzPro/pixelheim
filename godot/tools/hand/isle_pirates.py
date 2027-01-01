"""Port Slippers (features/isle_pirates), where the terror of the southern seas has retired: its three upturned hulls, the mast
they kept for the washing, the bowls ground and all that lies on it. `python isle_pirates.py` draws assets/world/isle_pirates."""
from trees import broad, roots
from things_village import *
from things_village import SHIRT, BREECHES, hung
import houses_hubs as hubs
import masonry

FAMILY = 'isle_pirates'


def dyed_hull(c, swaps):
    """A hull in its own old paint: one ramp for another, tone for tone."""
    out = c.c.copy()
    for a, b in swaps.items():
        for t in range(8):
            out[c.c == RAMP[a] * 8 + t] = C(b, min(t, SIZE[RAMP[b]] - 1))
    c.c = out


SLIPPERS = '''
.rR..rR.
rRRkrRRk
rrrrrrrr
.qqq.qqq'''.split()


def hull_house(seed, keel, band, paint, lean, flowers, pipe=True):
    """A ship too old for the sea, with a window box: lime on her wall, and slippers on the step."""
    c, p = masonry.plot(5, 3)
    y = p.y
    c.rect(p.x0 + 3, y - 34, p.x1 - 3, y - 4, C('plaster', 4))
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    wall = (xx >= p.x0 + 3) & (xx <= p.x1 - 3) & (yy >= y - 34) & (yy <= y - 4)
    worn = noise(c.h, c.w, 9, seed + 20, 5)
    c.fill(wall & (worn > .66), 'plaster', 3)
    c.fill(wall & (xx > p.x1 - 12), 'plaster', 3)
    c.fill(wall & (yy > y - 9) & (worn > .45), 'plaster', 3)
    masonry.rubble(c, p.x0 + 1, y - 4, p.x1 - 1, y, seed, 4, 4)
    wx = 21 if lean else 72
    masonry.window(c, wx, y - 27, key=hubs.LIME)
    for x, lit in ((wx - 5, True), (wx + 16, False)):
        masonry.shutter(c, x, y - 27, 13, 4, lit, paint)
    c.rect(wx - 2, y - 13, wx + 17, y - 10, C('timber', 3)); c.rect(wx - 2, y - 13, wx + 17, y - 13, C('timber', 4)); c.rect(wx - 2, y - 10, wx + 17, y - 10, C('timber', 1))
    for i in range(9):
        x = wx - 1 + i * 2
        c.dot(x, y - 14, C('leaf', 3)); c.dot(x + 1, y - 14, C('leaf', 4)); c.dot(x + i % 2, y - 15, C(flowers, 3 - i % 2)); c.dot(x + 1, y - 16 + i % 3, C(flowers, 2))
    rail = hubs.hull(c, 5, 99, 14, y - 28, seed)
    for x in range(p.x0 + 2, p.x1 - 1):
        r = round(rail[x])
        c.shade((xx == x) & (yy > r) & (yy <= r + 4), -1)
    roof = Cel(c.w, c.h); roof.c = np.where(yy < y - 26, c.c, -1)
    dyed_hull(roof, {'tile': keel, 'water': band})
    c.c = np.where(roof.a, roof.c, c.c)
    c.map(66 if lean else 34, 27, hubs.PORTHOLE, hubs.BRASS_RING)
    smoke = [hubs.stovepipe(c, 80 if lean else 26, 2, 19)] if pipe else []
    d = hubs.port_door(c, p.door(2), y, paint)
    lamp = hubs.hang(c, 64, y - 26, hubs.SHIP_LAMP, hubs.SHIP_KEY) if lean else hubs.hang(c, 40, y - 26, hubs.SHIP_LAMP, hubs.SHIP_KEY, True)
    c.map(66 if lean else 30, y - 3, SLIPPERS, {'R': C(flowers, 3), 'r': C(flowers, 2), 'q': C(flowers, 1), 'k': C('ink', 0) if 'ink' in RAMP else INK})
    return hubs.done(c, p, d, smoke, lamp)


def mast():
    """Her mainmast, where they planted it: two yards, the shrouds, Monday's wash on all of it, and at the top their colours, a pair of slippers crossed."""
    c, yy, xx = canvas(132, 176)
    m, g = 64, 168
    for side in (-1, 1):                                              # the shrouds and their rungs
        for k in (0, 1, 2):
            c.line(m + side * 2, 44, m + side * (30 + k * 7), g - 3 - k, C('canvas', 2 if side < 0 else 1))
        for j in range(8):
            y = 76 + j * 11; f = (y - 44) / (g - 47)
            c.line(m + side * (2 + 28 * f), y, m + side * (2 + 42 * f), y, C('canvas', 3 if side < 0 else 2))
        rod(c, [(m + side * 27, g - 2), (m + side * 47, g - 4)], 1.4, 'drift', 3)
    for x0, x1, top in ((-3, 3, 92), (-2, 2, 40), (-1, 1, 10)):       # three lengths, each thinner
        foot = {92: g, 40: 96, 10: 44}[top]
        for x in range(x0, x1 + 1):
            f = (x - x0) / (x1 - x0)
            c.rect(m + x, top, m + x, foot, C('timber', 4 if f < .25 else 3 if f < .6 else 2 if f < .9 else 1))
    for y in (92, 95, 41, 44, 130, 133):
        c.rect(m - 4, y, m + 4, y, C('canvas', 4)); c.rect(m - 4, y + 1, m + 4, y + 1, C('canvas', 1))
    def nest(n):                                                      # the lookout's basket, full of geraniums now
        for y in range(44, 55):
            half = 9 - (y - 44) // 4
            for x in range(-half, half + 1):
                n.dot(m + x, y, C('timber', (4 if x < -3 else 3 if x < 4 else 2) - (y % 4 == 3)))
        n.rect(m - 10, 43, m + 10, 44, C('timber', 4)); n.rect(m - 10, 45, m + 10, 45, C('timber', 1))
        for i in range(10):
            x = m - 9 + i * 2
            n.dot(x, 42, C('leaf', 3)); n.dot(x + 1, 42, C('leaf', 4)); n.dot(x, 41, C('red', 2 + i % 2)); n.dot(x + (i % 3 == 0), 40, C('red', 3))
    lay(c, nest)
    for y, half in ((66, 40), (26, 24)):                              # the yards, a little out of true
        rod(c, [(m - half, y + 1), (m + half, y - 1)], 1.6, 'timber', 3)
    rope = lambda x: int(round(67 - (x - m) / 40. * 1 + 0))
    for x, w, h, ramp, tone, seed in ((27, 15, 24, P, 4, 1), (77, 10, 20, 'madder', 3, 3), (90, 12, 15, 'woad', 3, 5)):
        lay(c, hung, rope, x, w, h, ramp, tone, seed)
    lay(c, lambda n: n.map(45, 68, SHIRT, key(plaster='012345')))
    top = lambda x: 27
    lay(c, hung, top, 42, 9, 12, 'straw', 3, 2)
    lay(c, lambda n: n.map(72, 28, BREECHES, key(woad='..345')))
    def flag(n):
        for x in range(27):
            dy = int(round(1.6 * np.sin(x / 4.2)))
            for y in range(17):
                if x > 23 and (y + x) % 5 == 0:
                    continue
                n.dot(m + 2 + x, 6 + dy + y, C('soot', 1 + (np.cos(x / 4.2) > .2) + (y == 0)))
        for s, x0, x1 in ((0, 8, 19), (1, 19, 8)):                    # two slippers, crossed
            for k in range(12):
                x = x0 + (x1 - x0) * k // 11; y = 9 + k
                dy = int(round(1.6 * np.sin(x / 4.2)))
                n.dot(m + 2 + x, y + dy, C('plaster', 5)); n.dot(m + 3 + x, y + dy, C('plaster', 4))
                if k > 7:
                    n.dot(m + 1 + x, y + dy, C('plaster', 4)); n.dot(m + 4 + x, y + dy, C('plaster', 3))
    lay(c, flag)
    ball(c, m, 8, 2.4, 2.4, 'gilt', (4, 3, 2, 1))
    for x, r in ((-9, 4), (-3, 5), (5, 5), (11, 3)):                  # the stones it stands in
        ball(c, m + x, g - 1, r + 1, r * .8, S, (4, 3, 2, 1))
    ink(c)
    return done(c, m, sway=[[m + 2, 4, 29, 22], [24, 68, 82, 26]])


def cannon(frame):
    """She has not been fired since the wren moved in."""
    c, yy, xx = canvas(54, 40)
    g = 34
    for x in (14, 31):
        ball(c, x, g - 4, 5.2, 5.2, 'timber', (4, 3, 2, 1)); ball(c, x, g - 4, 1.6, 1.6, 'blackiron', (4, 3, 2, 1))
    plank(c, 8, g - 12, 37, g - 7, 3)
    def iron(n):
        rod(n, [(10, g - 15), (44, g - 21)], 5.2, 'blackiron', 2)
        for x, y, r in ((12, g - 15, 6.2), (26, g - 18, 5.9), (43, g - 21, 6.6)):
            q = (abs(xx - x) < 1.5) & (abs(yy - y) < r); n.fill(q, 'blackiron', np.where(yy < y - 1, 4, 2))
        ball(n, 5, g - 14, 2.4, 2.4, 'blackiron', (4, 3, 2, 1))
        n.fill(ellipse(n.h, n.w, 46.4, g - 21.4, 2.4, 4.8), 'blackiron', 0)
    lay(c, iron)
    def nest(n):
        n.fill(ellipse(n.h, n.w, 46, g - 18, 6, 3.6) & (yy >= g - 20), 'straw', np.where((xx + yy) % 3 == 0, 3, 2 - (xx > 47)))
        up = frame % 2
        n.map(43, g - 25 - up, '''
..uu..
.uUuk.
.uuuuo
uwwuu.
.wwu..'''.split(), {'u': C('umber', 3), 'U': C('umber', 4), 'w': C('plaster', 4), 'k': INK, 'o': C('amber', 3)})
    lay(c, nest)
    ink(c)
    return c


def slate():
    """The score, chalked on a hatch cover. The marks are the game's own to draw, in `board`; the shelf under it waits for cups."""
    c, yy, xx = canvas(64, 58)
    g = 52
    post(c, 7, 8, g, (4, 3, 1)); post(c, 54, 8, g, (4, 3, 1))
    plank(c, 5, 8, 58, 12, 3)
    c.rect(10, 13, 53, 35, C('slate', 0)); c.rect(11, 14, 52, 34, C('slate', 1))
    c.fill((noise(c.h, c.w, 9, 4, 3) > .7) & (xx > 11) & (xx < 52) & (yy > 14) & (yy < 34), 'slate', 2)     # years of rubbed chalk
    c.rect(11, 24, 52, 24, C('slate', 2))
    plank(c, 5, 43, 58, 46, 4)
    for x in (12, 49):
        c.line(x, 47, x + (3 if x < 30 else -3), 50, C('timber', 1))
    c.rect(43, 41, 46, 42, C('plaster', 5)); c.rect(38, 42, 40, 42, C('plaster', 4))           # the chalk
    ink(c)
    return done(c, 32, board=[11, 14, 42, 21], shelf=[14, 43])


def cup(kind):
    """What they play for, kept from richer days."""
    c, yy, xx = canvas(14, 16)
    if kind == 0:
        c.map(2, 2, 'eeddccb ebddcab .eddcb. .eddcb. ..dcb.. ...c... ..dcb.. .eddcb.'.split(), key(gilt='abcde'))
    elif kind == 1:                                                   # a pewter teapot
        c.map(1, 3, '....e..... ...dcb.... ..edcbb.d. d.eddcbbd. .deddcbb.. ..eddcbb.. ...dcbb...'.split(), key(silver='abcde'))
    elif kind == 2:                                                   # an egg cup, with its egg
        c.map(3, 1, '..e.. .eed. .edd. .gfh. .gfh. ..f.. ..f.. .gfh.'.split(), {**key(plaster='...cde'), 'f': C('copper', 3), 'g': C('copper', 4), 'h': C('copper', 1)})
    else:                                                             # a ruler, three inches, framed
        c.map(1, 3, 'ttttttttt TwkwkwkwU TwwwwwwwU uuuuuuuuU'.split(), {'t': C('timber', 5), 'T': C('timber', 4), 'u': C('timber', 2), 'U': C('timber', 1), 'w': C('straw', 4), 'k': C('timber', 1)})
    ink(c)
    return done(c, 7)


PARROT = '''
....ggg....
...gGggn...
..yygwkg...
..yygwwg...
...yGggn...
...GgrgN...
...GgrrnN..
...ggrrnN..
....grnnN..
....gbbnN..
.....bbiN..
.....oobi..
.......bi..
.......bi..
........i..'''.split()


def perch(frame):
    """He is deaf. He repeats what he believes he heard."""
    c, yy, xx = canvas(28, 50)
    g, x = 44, 13
    post(c, x, 18, g, (4, 3, 1))
    plank(c, x - 7, 17, x + 9, 19, 4)
    c.line(x - 4, g, x + 1, g - 5, C('timber', 3)); c.line(x + 6, g, x + 2, g - 5, C('timber', 1))
    c.rect(x - 7, 20, x - 5, 22, C('copper', 3)); c.rect(x - 7, 20, x - 7, 22, C('copper', 4))
    rows = PARROT if frame == 0 else ['...........'] + PARROT[:4] + PARROT[5:]
    lay(c, lambda n: n.map(x - 4, 5, rows, {'g': C('leaf', 4), 'G': C('leaf', 5), 'n': C('leaf', 3), 'N': C('leaf', 2), 'y': C('pale', 3), 'w': C('plaster', 5), 'k': INK,
                                           'r': C('madder', 3), 'b': C('woad', 2), 'i': C('woad', 1), 'o': C('copper', 2)}))
    ink(c)
    return c


def court(w, h, seed, village=False):
    """Crushed shell, rolled and raked, in a frame of ship's ribs; the worn place one throws from, and a ring scratched there. Laid flat."""
    c, yy, xx = canvas(w + 4, h + 4)
    m = (xx >= 2) & (xx < w + 2) & (yy >= 2) & (yy < h + 2)
    ramp = 'thaw' if village else 'sand'
    n, fine = noise(c.h, c.w, 26, seed, 9), noise(c.h, c.w, 7, seed + 1, 3)
    c.fill(m, ramp, np.where(n > .62, 5, 4))
    c.fill(m & (fine > .8), ramp, 3)
    for k in range(7):                                                # the rake's long strokes
        y = 10 + k * (h - 14) // 6 + int(rng(seed + k).integers(-2, 3))
        a, b = sorted(rng(seed * 3 + k).integers(20, w - 10, 2))
        c.line(a, y, b, y + 1, C(ramp, 3))
    g = rng(seed + 9)
    for _ in range(w * h // 420):                                     # bits of shell
        x, y = int(g.integers(8, w - 6)), int(g.integers(8, h - 6))
        c.dot(x, y, C(ramp, 5)); c.dot(x + 1, y, C(ramp, 5)); c.dot(x + 1, y + 1, C(ramp, 2))
    worn = ellipse(c.h, c.w, 22, h / 2 + 2, 15, 17)
    c.fill(worn & m & (fine > .3), ramp, 3)
    wood = 'drift' if not village else 'oak'
    for x0, y0, x1, y1 in ((2, 2, w + 1, 5), (2, h - 1, w + 1, h + 1)):
        for k, x in enumerate(range(x0, x1, 46)):
            e = min(x + 45, x1)
            plank(c, x, y0, e, y1, 3 + (k % 3 == 1), wood); c.rect(e, y0, e, y1, C(wood, 1))
        c.rect(x0 + 2, y1 + 1, x1 - 2, y1 + 1, C(ramp, 2))
    for x in (2, w - 1):
        for i, t in enumerate((4, 3, 1)):
            c.rect(x + i, 4, x + i, h - 1, C(wood, t))
    for x in range(8, w, 46):
        c.dot(x, 3, C('blackiron', 2)); c.dot(x + 1, 3, C('blackiron', 4)); c.dot(x, h, C('blackiron', 2))
    return c, {'foot': [2, 2]}


def iron_ball(ramp, band, frame):
    """A three-pounder, which has come down in the world: its band goes round as it rolls."""
    c, yy, xx = canvas(13, 13)
    m = ball(c, 6, 6, 4.7, 4.7, ramp, (4, 3, 2, 1))
    u = ((xx - 6) + (yy - 6) * .4 + frame * 2) % 8
    c.fill(m & (u >= 3) & (u < 4.4), band, np.where(yy < 6, 4, 3))
    if frame != 2:
        c.dot(4, 4, C('silver', 4))
    ink(c)
    return c


def plane_tree(seed, flip):
    """A plane: a pale trunk that sheds its bark in maps, and a broad crown with a lot of sky in it."""
    y = 66
    c = broad(68, 72, seed, roots(33, y, 3.4, 7, 6) + [[(32, 48, 2.6), (20, 38, 2), (10, 32, 1.1)], [(34, 48, 2.6), (47, 37, 2), (58, 31, 1.2)], [(33, y - 1, 4), (32, 56, 3.4), (34, 46, 3), (33, 26, 1.8)]], [
        (33, 20, 21, 13, -.15), (54, 26, 12, 9, 0), (12, 27, 11, 8.5, .04), (46, 15, 14, 10, .08), (20, 14, 14, 10, .2), (33, 9, 14, 7, .25), (33, 28, 12, 6, .05), (57, 24, 7, 5, .16), (11, 24, 7, 4.5, .2)], 'dryish', dark=1, bright=5, calm=.1)
    code, t = c.c // 8, c.c % 8
    bark = code == RAMP['timber']
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    patch = noise(c.h, c.w, 4, seed + 3, 3) > .52
    c.c = np.where(bark, np.where(patch, RAMP['canvas'] * 8 + np.clip(t + 1, 1, 5), RAMP['weed'] * 8 + np.clip(t, 1, 4)), c.c)
    return c, {'foot': c.foot, 'sway': [2, 2, c.w - 4, 42], 'rooted': True}


def chest(village=False):
    """Agatha's, lid up: a cushion where the gold was."""
    c, yy, xx = canvas(38, 34)
    g = 28
    c.rect(6, g - 21, 31, g - 11, C('chest', 1)); c.rect(7, g - 20, 30, g - 19, C('timber', 3)); c.rect(7, g - 18, 30, g - 12, C('timber', 1))
    plank(c, 5, g - 11, 32, g, 3); c.rect(5, g - 6, 32, g - 6, C('timber', 1))
    for x in (8, 18, 28):
        c.rect(x, g - 11, x + 1, g, C('gilt', 2)); c.rect(x, g - 11, x, g, C('gilt', 3)); c.rect(x, g - 21, x + 1, g - 18, C('gilt', 2))
    lay(c, lambda n: n.fill(ellipse(n.h, n.w, 18.5, g - 11.5, 11.5, 3.6) & (yy <= g - 10), 'madder', np.where(yy < g - 12, 3, 2)))
    ink(c)
    return done(c, 18)


def slippers():
    """A seventh pair, new, in their box. Nobody has said for whom."""
    c, yy, xx = canvas(24, 18)
    plank(c, 3, 7, 19, 13, 4)
    c.rect(4, 5, 18, 7, C('plaster', 5)); c.rect(5, 6, 17, 7, C('plaster', 3))
    c.map(7, 3, SLIPPERS, {'R': C('woad', 3), 'r': C('woad', 2), 'q': C('woad', 1), 'k': INK})
    ink(c)
    return done(c, 11)


def cushion():
    """The pig's own, sewn out of a topsail."""
    c, yy, xx = canvas(30, 14)
    m = ball(c, 14, 7, 12, 4.4, 'woad', (4, 3, 2, 1))
    c.fill(m & ((xx + yy) % 7 == 0), 'plaster', 4)
    ink(c)
    return done(c, 14)


def pieces():
    out = {'hull_blue': hull_house(3, 'woad', 'plaster', 'madder', True, 'red'), 'hull_rust': hull_house(8, 'rust', 'water', 'woad', False, 'petal'),
           'hull_green': hull_house(14, 'weed', 'woad', 'woad', True, 'lilac', False), 'mast': mast(),
           'cannon': done([cannon(f) for f in range(2)], 22), 'slate': slate(), 'perch': done([perch(f) for f in range(2)], 14),
           'court': court(272, 80, 5), 'court_village': court(144, 64, 11, True), 'plane_1': plane_tree(71, 0), 'plane_2': plane_tree(85, 1),
           'chest': chest(), 'slippers': slippers(), 'cushion': cushion()}
    out.update({'cup_%d' % k: cup(k) for k in range(4)})
    for name, ramp, band in (('ball_ours', 'blackiron', 'woad'), ('ball_theirs', 'rust', 'plaster')):
        out[name] = ([iron_ball(ramp, band, f) for f in range(4)], {'foot': [6, 11]})
    return out


if __name__ == '__main__':
    pack(FAMILY, pieces())

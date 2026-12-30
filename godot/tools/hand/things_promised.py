"""What the crown promised the places that joined it (Realm), once it has kept its word: a bell for the fog, a bath for forty,
a bench that doesn't sink, a table for a whole garrison, a stove nobody lets go out. things.py packs them."""
import sys
from things_crown import KETTLE
from things_village import *

SEA = 'drift'


def bell_big(c, cx, y0, lean):
    """The bell of a small ship, polished in front and green behind. It hangs from cx, y0; `lean`: how far its lip has swung."""
    half = (2, 3, 4, 4, 4, 5, 5, 5, 5, 6, 7, 8)
    for i, w in enumerate(half):
        x = cx + int(round(lean * i / 11))
        for dx in range(-w, w + 1):
            f = dx / w
            t = 2 if f < -.75 else 3 if f < -.1 else 2 if f < .5 else 1
            c.dot(x + dx, y0 + i, C('gilt', t - (i in (8, 11) and f > -.4)))
        if 1 < i < 10:
            c.dot(x - w + 2, y0 + i, C('gilt', 4 if i < 7 else 3))
    x = cx + int(round(lean))
    c.map(x + 4, y0 + 7, ['.v', 'vv', 'Vvv', '.VV'], {'v': C('weed', 2), 'V': C('weed', 1)})


HORN = '''
.U............
UtT...........
UttTT.........
UutTTTTT....Tt
UuttttTTTTTTtU
UuutttttttttTU
UuuUUUUUUU..UU
UuUU..........
.U............'''.split()


def fog_bell():
    """The wreck's own bell under a roof of its own. On its nail, retired: the tin trumpet Ola shouted through for thirty years."""
    cels = []
    for lean in (0, 0, 0, 0, 1, 2, 2, 1, 0, -1, -2, -2, -1, 0, 1, 1, 0, -1, -1, 0, 0, 0, 0, 0):
        c, yy, xx = canvas(48, 66)
        g, x0, x1, cx = 57, 11, 31, 22
        for x in (x0, x1):
            upright(c, x, 17, x + 3, g, 3, x, SEA)
            for y in (g - 1, g):                              # the tide's own mark on them
                c.rect(x, y, x + 3, y, C('weed', 1))
            c.dot(x + 1, g - 2, C('weed', 2)); c.dot(x + 3, g - 2, C('weed', 1))
        lay(c, rod, [(x0 + 3, 29), (x0 + 8, 22)], .8, SEA, 2)
        lay(c, rod, [(x1, 29), (x1 - 5, 22)], .8, SEA, 2)
        lay(c, level, x0 - 4, 18, x1 + 7, 21, 4, 7, (x0 + 1, x1 + 1), SEA)
        c.rect(cx - 1, 22, cx + 1, 23, C(IRON, 3))
        swung = int(round(lean * 1.4))
        c.line(cx + swung, 36, cx + swung + (lean > 0) - (lean < 0), 38, C(IRON, 3))
        lay(c, bell_big, cx, 24, lean)
        c.map(cx + swung - 1, 37, ['ii', 'iI'], {'i': C(IRON, 4), 'I': C(IRON, 2)})
        c.line(cx + swung, 39, x1 - 1, 43, C('straw', 1))     # its rope, to a cleat
        lay(c, lambda n: n.map(x1 - 1, 41, ['ssssss', 'SsSsSs', 'ssssss', '.sS...', '.sS...', '.sS...', '..sS..', '..sS..'], {'s': C('straw', 2), 'S': C('straw', 1)}))
        roof = poly(66, 48, [(x0 - 7, 18), (x0 + 1, 7), (x1 + 2, 7), (x1 + 10, 18)])
        def shingles(n):
            tiles(n, roof, x0 - 7, 18, 5, SEA, 5, {(0, 5): (O, 4), (1, 2): (O, 3)}, lambda x, y: 3 - (x > cx + 9))
            n.rect(x0, 6, x1 + 3, 7, C(SEA, 4)); n.rect(x0, 7, x1 + 3, 7, C(SEA, 2))
        lay(c, shingles)
        c.rect(x0 + 1, 37, x0 + 1, 38, C(IRON, 4)); c.line(x0 + 1, 38, x0 - 3, 42, C('straw', 1)); c.line(x0 + 2, 38, x0 + 4, 42, C('straw', 1))
        lay(c, lambda n: n.map(x0 - 7, 40, HORN, {'T': C('silver', 3), 't': C('silver', 2), 'U': C('silver', 1), 'u': C('silver', 0)}))
        footing(c, x0 + 1.5, g, 5); footing(c, x1 + 1.5, g, 5)
        ink(c)
        cels.append(c)
    return done(cels, 22)


BOOT = '''
..oOq
..oOq
..oOq
..oOq
..oOq
.ooOq
oOOOq
kkkkk'''.split()


def boots(c, x, foot, ramp, t=0, tall=8):
    """A pair, toes to the front, keeping somebody's place."""
    for dx, dy in ((4, -2), (0, 0)):
        lay(c, lambda n: n.map(x + dx, foot - tall + 1 + dy, BOOT[8 - tall:], {'o': C(ramp, 3 + t), 'O': C(ramp, 2 + t), 'q': C(ramp, 1 + t), 'k': C('jet', 1)}))


DUCK = '''
..ww.....
.owk.....
..wW...w.
..wWWWWW.
...WWWW..'''.split()


def miners_bath():
    """The cooper asked how big. A brewer's vat sawn across, and the queue: three pairs of boots, the last of them a goblin's."""
    cels = []
    for f in range(12):
        c, yy, xx = canvas(84, 52)
        g, cx, r, y0, dip = 38, 23, 18, 22, 5
        fold = {-4: 1, -1: -1, 1: 1, 3: -1}
        for x in range(cx - r, cx + r + 1):                   # its staves, closer together as it turns away
            u = (x - cx) / r
            d = dip * np.sqrt(max(0, 1 - u * u))
            k = int(np.floor(np.degrees(np.arcsin(u)) / 15))
            seam = x > cx - r and int(np.floor(np.degrees(np.arcsin((x - 1 - cx) / r)) / 15)) != k
            t = 4 if u < -.72 else 3 if u < .1 else 2 if u < .74 else 1
            for v in range(y0, g + 1):
                iron = v in (y0 + 5, y0 + 6, g - 4, g - 3)
                c.dot(x, int(round(v + d)), C(IRON, t + (t > 2) - (v in (y0 + 6, g - 3)) * 1) if iron else C(O, t + (fold.get(k, 0) if t > 1 else 0) - seam - (v in (y0 + 7, g - 2))))
        rim, well = ellipse(52, 84, cx, y0, r + .7, dip + .8), ellipse(52, 84, cx, y0, r - 1.4, dip - .8)
        c.fill(rim, O, np.where(xx + yy * 3 < cx + y0 * 3, 5, 4)); c.fill(well, O, 1)
        pool = well & move(well, 0, 2)
        c.fill(pool, 'tar', 3); c.fill(pool & (xx > cx + 4), 'tar', 2)
        for x, y, n in ((cx - 4, y0 - 1, 5), (cx + 7, y0 + 2, 4), (cx - 3, y0 + 3, 6)):   # the light on it, never still
            x += (0, 0, 1, 1, 2, 2, 2, 1, 1, 0, 0, 0)[f]
            c.fill(box(c, x, y, x + n, y) & pool, 'tar', 4)
        for x, y, rx, ry in ((cx - 11, y0 + 1, 5, 1.8), (cx - 6, y0 + 2.6, 4, 1.4), (cx + 12, y0, 3.4, 1.5), (cx + 9, y0 - 1.4, 3, 1)):   # a whole cake of soap
            m = ellipse(52, 84, x, y, rx, ry) & pool
            c.fill(m, 'snow', 4); c.fill(m & ~move(m, 0, 1), 'snow', 5); c.fill(m & ~move(m, 0, -1), 'snow', 3)
        dy = (0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 0)[f]
        lay(c, lambda n: n.map(cx - 5, y0 - 3 + dy, DUCK[:5 - dy], {'w': C('timber', 5), 'W': C('timber', 4), 'o': C('ember', 3), 'k': C('ink', 0)}), line=('tar', 1))
        def towel(n):
            for i in range(9):
                x, top = cx + 6 + i, y0 + int(round(dip * np.sqrt(1 - ((6 + i) / r) ** 2)))
                foot = top + 11 - (i > 5) * 2 - (i > 7)
                n.rect(x, top - 1, x, foot, C('linen', (5, 5, 4, 4, 3, 4, 4, 3, 2)[i]))
                n.rect(x, foot - 3, x, foot - 2, C('woad', (2, 2, 2, 1, 1, 2, 1, 1, 0)[i]))
        lay(c, towel)
        for x, y, w, h, s in ((cx - 21, g + 4, 9, 4, 4),):    # and the step up to it
            lay(c, level, x, y - h, x + w, y - h + 2, 4, s); c.rect(x + 1, y - 1, x + 2, y + 1, C(O, 2)); c.rect(x + w - 2, y - 1, x + w - 1, y + 1, C(O, 1))
        for x, ramp, t, tall in ((46, 'boot', 1, 7), (57, 'soot', 0, 8), (68, 'khaki', 1, 4)):
            boots(c, x, g + 4, ramp, t, tall)
        ink(c)
        cels.append(c)
    return done(cels, 33, mouths=[[15, 23], [30, 22]])


HERON = '''
..kkk......
.sswwaaa...
.kswwAAa...
..ww.......
..wws......
...wwss....
...wwSSSs..
...wwSSSSs.
....wsSSSSs
.....ssSSSk
......qss..
......q.q..
......q.q..
......q.q..'''.split()
# the same bird, having heard something
HERON_UP = '''
...kkk.....
..sswwaaa..
..kswwAAa..
...ww......
...ww......
...ww......
...wwss....
...wwSSSs..
...wwSSSSs.
....wsSSSSs
.....ssSSSk
......qss..
......q.q..
......q.q..
......q.q..
......q.q..'''.split()
GREYBIRD = {'k': C('jet', 1), 's': C('slate', 4), 'S': C('slate', 3), 'w': C('snow', 4), 'a': C('amber', 3), 'A': C('amber', 2), 'q': C('khaki', 1)}


def ferry_bench():
    """On four legs that go down until they meet something. Beside it, the fourth one. The heron was here first and is going nowhere."""
    cels = []
    for f in range(16):
        c, yy, xx = canvas(76, 72)
        g, x0, x1 = 60, 20, 50
        # the one before it, going down with dignity
        for a, b in (((2, 60), (3, 49)), ((13, 60), (15, 44))):
            lay(c, rod, [a, b], 1, SEA, 3)
        lay(c, rod, [(1, 53), (16, 47)], 1.1, SEA, 3); lay(c, rod, [(1, 58), (15, 53)], 1.1, SEA, 2)
        for x in (x0 + 5, x1 - 5):                            # the two legs behind
            post(c, x, 46, g - 3, (2, 1, 0), O)
        lay(c, rod, [(x0 + 3, g - 2), (x1 - 2, 50)], .8, O, 2)
        c.rect(x0 + 2, 20, x1, 42, C(O, 1))                   # the boards at its back, and the light between them
        for i, x in enumerate(range(x0 + 2, x1, 5)):
            upright(c, x, 21, x + 3, 42, 2, i + 3)
        lay(c, level, x0 - 1, 28, x1 + 3, 30, 3, 5)
        lay(c, level, x0, 38, x1 + 2, 41, 4, 9); c.rect(x0 + 2, 42, x1, 43, C(O, 0))
        for x in (x0, x1):
            lay(c, upright, x, 18, x + 2, g, 3, x)
            c.rect(x, g - 4, x + 2, g, C('moss', 1)); c.dot(x, g - 5, C('moss', 2)); c.dot(x + 1, g - 6, C('moss', 1))
        lay(c, level, x0 - 4, 46, x1 + 6, 50, 4, 11, (x0 + 1, x1 + 1))
        for y in (53, 57):                                    # two rungs, for those without wings
            lay(c, level, 32, y, 40, y + 1, 3, y)
        c.rect(32, 51, 32, g, C(O, 3)); c.rect(40, 51, 40, g, C(O, 1))
        roof = poly(72, 76, [(x0 - 7, 20), (x0 - 1, 8), (x1 + 3, 8), (x1 + 9, 20)])
        lay(c, thatch, roof, 11)
        c.map(x0 + 1, 13, ['.gg..', 'gGGg.', '.GG.g'], {'g': C('moss', 3), 'G': C('moss', 2)})
        up = f in (9, 10, 11, 12, 13)
        bird = HERON_UP if up else HERON
        lay(c, lambda n: n.map(24, 38 - len(bird), bird, GREYBIRD))
        c.rect(x1 + 5, 21, x1 + 5, 22, C(IRON, 3))
        lantern(c, x1 + 2, 22, f % 4)
        for x, w in ((1, 16), (x0 - 1, 7), (x1 - 2, 7)):      # what they stand in
            m = ellipse(72, 76, x + w / 2, g + .5, w / 2 + 1, 1.8)
            c.fill(m, 'mire', 1); c.fill(m & (yy < g), 'mire', 2)
        ink(c)
        tuft(c, 16, g, 3); tuft(c, 58, g, 2)
        cels.append(c)
    return done(cels, 37, flame=[55, 28])


CAT = '''
.o...o......
.oo.oo......
.ooooo.oooo.
oooooooOOOOo
oxoxooOOOOOO
.owwoOOOOOOO
..ooooooOOOo
.oOOOOOOOoo.'''.split()


def mess_table():
    """Room for all of them at once, and a helmet full of bread. The one stool there was is still taken."""
    c, yy, xx = canvas(88, 56)
    g = 46
    lay(c, level, 11, 13, 54, 16, 3, 3)                       # the bench behind it
    for x in (12, 50):                                        # trestles, crossed
        lay(c, rod, [(x, 28), (x + 6, g - 5)], 1, O, 2); lay(c, rod, [(x + 6, 28), (x, g - 5)], 1, O, 3)
    top = poly(56, 88, [(9, 17), (57, 17), (60, 27), (6, 27)])
    def boards(n):
        n.fill(top, O, 4); n.fill(top & (xx > 44), O, 3)
        for y in (17, 20, 23, 26):
            n.fill(top & (yy == y), O, 5 if y == 17 else 2)
        grain(n, top & (yy % 3 != 2), 4, 9)
        n.rect(6, 28, 60, 30, C(O, 3)); n.rect(6, 28, 60, 28, C(O, 5)); n.rect(6, 30, 60, 30, C(O, 1))
        for x in (14, 52):
            nail(n, x, 28)
    lay(c, boards)
    def bowl(n, x, y, soup=True):
        n.fill(ellipse(56, 88, x, y + 1, 3.4, 2), S, 2); n.fill(ellipse(56, 88, x, y, 3.4, 1.6), S, 4); n.fill(ellipse(56, 88, x, y, 2.3, .8), 'rust' if soup else S, 2 if soup else 3)
    for x, y, soup in ((14, 19, True), (24, 19, True), (44, 19, False), (53, 19, True), (12, 24, True), (21, 25, False), (46, 25, True), (55, 24, True)):
        lay(c, bowl, x, y, soup, line=(O, 1))
        c.rect(x + 5, y, x + 5, y + 1, C('silver', 2))
    lay(c, ball, 33, 17.6, 6, 5, 'blackiron', (3, 2, 2, 1))   # the pot, and its ladle
    lay(c, lambda n: (n.fill(ellipse(56, 88, 33, 13.6, 5.4, 1.8), 'blackiron', 3), n.fill(ellipse(56, 88, 33, 13.8, 4, 1), 'rust', 2)))
    lay(c, rod, [(35, 13), (39, 6)], .6, O, 4)
    lay(c, lambda n: n.map(27, 21, ['.tTt.tT..', 'tTTttTTt.', '55443322.', '.5443322.', '..443....'], {'t': C('tan', 3), 'T': C('tan', 2), **key(slate='012345')}))   # a helmet, of bread
    for x, y in ((18, 13), (49, 13)):                         # two candles, and all they have wept
        c.rect(x, y, x + 1, y + 5, C(P, 5)); c.rect(x + 1, y + 1, x + 1, y + 5, C(P, 3)); c.rect(x - 1, y + 6, x + 2, y + 6, C(IRON, 3))
        c.map(x, y - 3, ['f.', 'Ff', 'fF'], {'f': (C('flame', 3), C('flame', 3)), 'F': (C('flame', 4), C('flame', 4))})
    lay(c, level, 7, 36, 59, 39, 4, 8)                        # the bench this side, already somebody's favourite end
    c.rect(44, 36, 52, 36, C(O, 3))
    for x in (11, 32, 52):
        lay(c, post, x, 40, g, (3, 2, 1), O)
    whole, c = c, Cel(108, 56)
    c.put(whole, 20, 0)
    for a, b in ((12, 10), (20, 22)):                         # the stool
        rod(c, [(a, 35), (b, g - 2)], .8, O, 3)
    lay(c, lambda n: solid(n, ellipse(56, 108, 16, 34, 6.6, 2.4), O, 4, 2))
    lay(c, lambda n: n.map(10, 26, CAT, {'o': C('pelt', 3), 'O': C('pelt', 2), 'w': C('snow', 4), 'x': C('jet', 0)}))
    ink(c)
    return done(c, 53, flame=[54, 11], flames=[[38, 11], [69, 11]])


MITT = '''
..cccc..
..CCCC..
.wwWWx..
.wWWWxt.
.wWWWxTt
.wWWWx.T
.wWWWx..
..WWx...'''.split()
BIG_MITT = '''
...cccccc...
...CcCcCC...
..wwWWWWx...
..wWWWWWxt..
.wwWWWWWxTt.
.wWWWWWWxTTt
.wWWWWWWx.TT
.wWWWWWWx.TT
.wWWWWWWx...
..wWWWWx....
...WWxx.....'''.split()


def yard_stove():
    """Cast at Blackiron, carried up in pieces. Somebody is always feeding it; the snow keeps a respectful distance. Not all of the mittens are the drivers'."""
    cels = []
    for f in range(8):
        c, yy, xx = canvas(72, 78)
        g, cx = 66, 28
        k = noise(78, 72, 3, 9)
        thaw = ellipse(78, 72, 33, g - 1.5, 28, 7) & (np.hypot((xx - 33) / 28, (yy - g + 1.5) / 7) < .8 + k * .3)
        c.fill(thaw, 'cinders', 2); c.fill(thaw & (yy < g - 3), 'cinders', 1); c.fill(thaw & (k > .66), 'cinders', 3); c.fill(thaw & ~move(thaw, 0, 1), 'cinders', 0)
        for x, y, w in ((17, g, 10), (28, g + 1, 11), (39, g - 1, 8)):   # flat stones, to keep it from melting its own way down
            lay(c, ball, x + w / 2 - 2, y - 1, w / 2, 2, S, (4, 3, 3, 2))
        for x in (20, 34):
            lay(c, rod, [(x, 58), (x + (x > 28) * 3 - 1, g - 2)], 1.1, 'blackiron', 2)
        wide = lambda v: 8.4 + 2.2 * np.sin(np.pi * (v - 36) / 23)
        def belly(n):
            for y in range(36, 60):
                w = wide(y)
                for x in range(int(cx - w), int(cx + w) + 1):
                    u = (x - cx) / w
                    n.dot(x, y, C('blackiron', (4 if -.8 < u < -.55 else 3 if u < .05 else 2 if u < .65 else 1) - (y in (41, 54)) + (y in (40, 53) and u < .3)))
        lay(c, belly)
        def door(n):
            n.rect(22, 43, 31, 52, C('blackiron', 3)); n.rect(22, 52, 31, 52, C('blackiron', 1)); n.rect(31, 43, 31, 52, C('blackiron', 1)); n.rect(22, 43, 31, 43, C('blackiron', 4))
            n.rect(33, 46, 34, 48, C('gilt', 3)); n.dot(34, 48, C('gilt', 1))
            for x in range(23, 31):
                for j, y in enumerate(range(44, 51)):
                    hot = (4, 3, 3, 2, 2, 1, 1)[max(0, 6 - j - ((x * 5 + f * 3) % 4 == 0) + ((x * 3 + f * 5) % 7 == 0))] if j else 1
                    n.map(x, y, ['q'], {'q': C('blackiron', 1) if x in (25, 28) else (C('flame', hot), C('flame', hot))})
        lay(c, door, line=('blackiron', 0))
        lay(c, lambda n: (n.rect(cx - 11, 33, cx + 11, 35, C('blackiron', 2)), n.rect(cx - 11, 33, cx + 11, 33, C('blackiron', 4)), n.rect(cx + 8, 34, cx + 11, 35, C('blackiron', 1))))
        def pipe(n):
            for x, t in zip(range(cx - 8, cx - 3), (3, 4, 2, 2, 1)):
                n.rect(x, 9, x, 32, C('blackiron', t))
            for y in (15, 25):
                n.rect(cx - 9, y, cx - 3, y + 1, C('blackiron', 3)); n.rect(cx - 9, y + 1, cx - 3, y + 1, C('blackiron', 1)); n.dot(cx - 8, y, C('blackiron', 4))
            n.rect(cx - 8, 30, cx - 4, 32, C('umber', 1)); n.rect(cx - 8, 30, cx - 7, 32, C('umber', 2))   # where it runs hottest
        lay(c, pipe)
        lay(c, lambda n: (n.fill(poly(78, 72, [(cx - 11, 7), (cx - 6, 2), (cx - 1, 7)]), 'blackiron', 3), n.rect(cx - 11, 7, cx - 1, 7, C('blackiron', 2))))
        lay(c, lambda n: n.map(cx - 1, 22, KETTLE, key(oldcopper='.abcd') | {'k': C('blackiron', 3)}))
        lay(c, upright, 52, 20, 54, g, 3, 6)
        rope = [(cx - 4, 18), (34, 21), (44, 22), (52, 20)]
        for (a, b), (d, e) in zip(rope, rope[1:]):
            c.line(a, b, d, e, C('straw', 2))
        for x, y, rows, ramp, cuff in ((37, 23, MITT, 'madder', LINEN), (44, 23, MITT, 'woad', LINEN), (54, 26, BIG_MITT, 'pelt', 'snow')):   # the last on its own nail: it wouldn't go on the line
            lay(c, lambda n: n.map(x, y, rows, {'c': C(cuff, 5), 'C': C(cuff, 3), 'w': C(ramp, 4), 'W': C(ramp, 3), 'x': C(ramp, 2), 't': C(ramp, 3), 'T': C(ramp, 2)}))
        c.rect(59, 24, 59, 25, C(IRON, 3))
        for x, y in ((6, g - 3), (13, g - 3), (9, g - 9)):
            lay(c, log, x, y, 3.2)
        ink(c)
        cels.append(c)
    return done(cels, 33, flame=[27, 47], mouths=[[22, 4]])


def pieces():
    return dict(fog_bell=fog_bell(), miners_bath=miners_bath(), ferry_bench=ferry_bench(), mess_table=mess_table(), yard_stove=yard_stove())


if __name__ == '__main__':
    pack('things', pieces(), sys.argv[1])

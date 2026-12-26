"""What one eats and drinks, as the pack shows it: each small and large (icons.py packs them)."""
from things_shapes import *


def rows(text, **ramps):
    """A small thing from its rows, a letter a tone; it stands in the middle of its cell."""
    text = text.split()
    assert max(len(r) for r in text) <= 14 and len(text) <= 14, text[0]
    return lambda c: c.map(1, 1 + (14 - len(text)) // 2, text, key(**ramps))


def across(c):
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    return yy, xx


# ------------------------------------------------------------------ the apple

APPLE = rows('''
.......lLLL...
.....s.lLLl...
......sll.....
..444.s.332...
.45542s23332..
4554443333322.
4554433333322.
4444333333322.
4443333333221.
.44333333221..
.33333332221..
..333332211...
...332.211....''', ember='.12345', cocoa='.s', leaf='...lL')



# ------------------------------------------------------------------ bread

BREAD = rows('''
....33333333..
..3344w444w43.
.3333334w44433
3cccccc3444332
3cwwwcc2333322
3cwcwcc2222221
.3cwwcc222222.
.3ccwcc222221.
.3cwccc222221.
.3cccoc222211.
.3ccccc22211..
.222222211....''', crown='.12345', ivory='...cw', pale='...o')


HONEY_LOAF = rows('''
....444444....
..4455444433..
.445554444333.
.455544443333.
44554444333332
44444433333322
c443c4333b322b
c43cc433bb32ba
c33ccc43bbbbba
cccccc33bbbbba
.ccccccbbbbba.
.bbbbbbbbbaaa.
..aaaaaaaaaa..''', gold='..2345', chestnut='.abcd')

BRANNS_LUNCH = rows('''
..........gG..
...4444..gGGh.
..4444433gGGh.
.444444333gGGh
.yyyyyyyyyygGh
b333yy33332gGb
Bb333333222bbB
wBb333sSSsbbBw
wwBbbsSStSsBww
.wBBwsStSSsBw.
.BwwBBsSSswwB.
..wwBBwwBBww..
...BwwBBwwB...
.....BBww.....''', pale='..234', crown='...y', mire='..hGg', woad='.bB', plaster='....w', sand='..s.S', umber='..t')

FESTIVAL_PIE = rows('''
......kFFF....
......kFFFF...
......kFF.....
...4444k4444..
.443r44r44r43.
444r444r444r43
4r44rr4r4rr443
44rr44rrr44r33
344r444r444r32
23344rr4rr4332
.222333333222.
.edddddddddDD.
..edddddddDD..
....ddddDD....''', crown='.1234', ember='...r', madder='...F', slate='..Dde')

LAST_BISCUIT = rows('''
....4444......
..44555444....
.4455444443...
.454444o443...
44444444442w..
454o444442w...
44444444wwn...
4444444wn.....
344o4444wwww..
34444444o4432.
.344444443332.
.33344443332..
..2333333222.4
....22222..43.''', pale='..2345', sand='..n..w', umber='..o')


# ------------------------------------------------------------------ cheeses

def cut_wheel(c, cx, cy, rx, ry, h, a0, a1, rind, paste, top=4, side=3):
    """A cheese lying down, the wedge between `a0` and `a1` gone (degrees: 0 to the right, 90 to us): the two faces show its inside."""
    yy, xx = across(c)
    half = np.sqrt(np.clip(1 - ((xx - cx) / rx) ** 2, 0, 1))
    body = (np.abs(xx - cx) <= rx) & (yy >= cy) & (yy <= cy + h + ry * half)
    q = (xx - cx) / rx
    c.fill(body, rind, np.select([q < -.72, q < .1, q < .62], [side, side, side - 1], side - 2))
    c.fill(ellipse(c.h, c.w, cx, cy, rx, ry), rind, top)
    (x0, y0), (x1, y1) = [(cx + rx * np.cos(np.radians(a)), cy + ry * np.sin(np.radians(a))) for a in (a0, a1)]
    c.c[poly(c.h, c.w, [(cx, cy), (x0, y0), (x0, c.h), (x1, c.h), (x1, y1)])] = -1
    c.fill(poly(c.h, c.w, [(cx, cy), (x1, y1), (x1, y1 + h), (cx, cy + h)]), *paste[1])
    c.fill(poly(c.h, c.w, [(cx, cy), (x0, y0), (x0, y0 + h), (cx, cy + h)]), *paste[0])


CHEESE_WHEEL = rows('''
....333333....
..3344433333..
.334443333332.
33333333333332
23333332222222
22333325555555
22222245555o55
22222444555555
212224455555o5
22222445o55555
.2222444..5555
..111444......
...1114.......''', crown='.12345', amber='...o')


SHAFT_CHEESE = rows('''
....333333....
..3344333322..
.334433333222.
.333333331111.
.2233331wwww1.
.22221yywwvw1.
.22221yywvww1.
.21221yyvwww1.
.22221yvwwwv1.
.22211vywwvw1.
.12211yywvww1.
.11111yyvwww1.
..1111yy......
...111y.......''', blackiron='.1234', ivory='...yw', water='...v')


# ------------------------------------------------------------------ fish: six bodies, all with the head up on the left

def bend(*p, n=90):
    """A spine through a head, a pull and a tail."""
    u = np.linspace(0, 1, n)[:, None]
    a, b, d = [np.array(q, float) for q in p]
    return (1 - u) ** 2 * a + 2 * u * (1 - u) * b + u * u * d


class Body:
    """A bent body with its spine, its back's and its belly's reach: every pixel knows `t`, from its head (0) to its tail (1), and `q`, across it (-1 its back, 1 its belly)."""

    def __init__(self, c, spine, back, belly=None):
        self.c, self.spine, self.reach = c, spine, (back, belly or back)
        yy, xx = across(c)
        d = np.hypot(xx[..., None] - spine[:, 0], yy[..., None] - spine[:, 1])
        i = d.argmin(-1)
        way = np.gradient(spine, axis=0)
        self.way = way / np.hypot(*way.T)[:, None]
        s = (xx - spine[i, 0]) * -self.way[i, 1] + (yy - spine[i, 1]) * self.way[i, 0]
        self.t = i / (len(spine) - 1)
        w = np.where(s < 0, *[np.interp(self.t, *zip(*r)) for r in self.reach])
        self.q, self.m = s / w, d.min(-1) <= w

    def at(self, t, q):
        """The pixel at `t` and `q`."""
        i = int(t * (len(self.spine) - 1))
        w = np.interp(t, *zip(*self.reach[q > 0])) * abs(q) * (1 if q > 0 else -1)
        return round(self.spine[i, 0] - self.way[i, 1] * w), round(self.spine[i, 1] + self.way[i, 0] * w)

    def bands(self, *bands):
        """Down the body from its back: (how far, ramp, tone)."""
        for far, ramp, tone in reversed(bands):
            self.c.fill(self.m & (self.q <= far), ramp, tone)

    def spots(self, places, code, w=2, h=2):
        for t, q in places:
            x, y = self.at(t, q)
            self.c.rect(x, y, x + w - 1, y + h - 1, code)


class Fish:
    """One fish for both its pictures, told in the small one's pixels (1 to 14): the large is drawn again at its own size, with what only it has room for."""

    def __init__(self, c, spine, back, belly):
        self.c, self.large = c, c.w > 16
        self.z = 26 / 14 if self.large else 1
        z = self.z
        self.b = Body(c, bend(*[self.p(*q) for q in spine]), [(t, w * z) for t, w in back], [(t, w * z) for t, w in belly])

    def p(self, x, y):
        return (x - 7.5) * self.z + (self.c.w - 1) / 2, (y - 7.5) * self.z + (self.c.h - 1) / 2

    def fin(self, pts, ramp, tone, rays=()):
        """A fin; the large one has its rays, a tone darker."""
        m = poly(self.c.h, self.c.w, [self.p(*q) for q in pts])
        self.c.fill(m, ramp, tone)
        if self.large:
            for x0, y0, x1, y1 in rays:
                line = Cel(self.c.w, self.c.h)
                line.line(*[round(v) for v in (*self.p(x0, y0), *self.p(x1, y1))], INK)
                self.c.fill(m & line.a, ramp, tone - 1)

    def face(self, t, q, gill, ring):
        """An eye, and where the gill opens."""
        x, y = self.b.at(t, q)
        if self.large:
            for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                self.c.dot(x + dx, y + dy, ring)
            self.stroke([(.26 + .06 * (1 - k * k), k) for k in np.linspace(-.6, .7, 9)], gill)
        self.c.dot(x, y, INK)

    def stroke(self, places, code):
        """A line on the body, through (t, q)."""
        at = [self.b.at(*k) for k in places]
        for k, n in zip(at, at[1:]):
            self.c.line(*k, *n, code)



def fresh_fish(c):
    f = Fish(c, [(1.8, 3.6), (6, 5.4), (10.6, 10.6)], [(0, .5), (.12, 1.7), (.4, 3), (.7, 1.9), (.88, .9), (1, .9)], [(0, .6), (.12, 1.7), (.42, 3.3), (.7, 2), (.88, .9), (1, .9)])
    f.fin([(10, 10.2), (13.8, 6.6), (13.2, 9.4), (11.6, 11.6), (9.4, 13.2), (6.6, 13.8), (9.8, 10.6)], 'woad', 2, [(10.4, 10.4, 13.4, 7.6), (10.4, 10.4, 7.6, 13.4), (10.6, 10.6, 12.2, 9.8), (10.6, 10.6, 9.8, 12.2)])
    f.fin([(5, 2.6), (8.4, 1.4), (9.6, 5.8), (8, 6)], 'woad', 1, [(6.4, 1.8, 7.4, 4.2), (7.8, 1.6, 8.6, 5.2)])
    f.b.bands((-.45, 'woad', 2), (-.1, 'woad', 3), (.3, 'silver', 3), (.8, 'silver', 4), (2, 'silver', 3))
    f.fin([(4.4, 6.6), (6.4, 6.8), (5.8, 8.6)], 'woad', 3)
    f.face(.13, -.25, C('silver', 1), C('silver', 4))


def icefin(c):
    f = Fish(c, [(1.6, 5), (6.6, 6.2), (10.6, 11)], [(0, .5), (.15, 1.3), (.4, 1.9), (.7, 1.4), (.88, .8), (1, .8)], [(0, .6), (.15, 1.5), (.42, 2.4), (.7, 1.6), (.88, .8), (1, .8)])
    f.fin([(10, 10.6), (13.9, 8), (12.8, 10.6), (11.6, 12), (10.6, 13), (9, 14), (9.8, 11)], 'ice', 2, [(10.6, 11, 13.4, 8.6), (10.4, 11.2, 9.4, 13.6), (10.6, 11.2, 11.8, 11.6)])
    f.fin([(3.4, 4.6), (4.4, 1), (5.6, 2.4), (7.4, .8), (8.2, 2.6), (10.6, 1.4), (10.8, 3.6), (13, 3.4), (12.2, 5.6), (13.4, 6.8), (10.4, 9.6)], 'ice', 3)
    for x0, y0, x1, y1 in ((4.4, 1, 4.6, 4.6), (7.4, .8, 6.6, 5), (10.6, 1.4, 8.2, 6), (13, 3.4, 9.2, 7.4), (13.4, 6.8, 10, 9)):
        c.line(*[round(v) for v in (*f.p(x0, y0), *f.p(x1, y1))], C('ice', 1))
    f.b.bands((-.4, 'ice', 3), (.2, 'ice', 4), (2, 'ice', 5))
    f.face(.13, -.1, C('ice', 2), C('ice', 5))


def bridge_trout(c):
    f = Fish(c, [(1.8, 3.2), (7, 5), (10.8, 10.8)], [(0, .6), (.12, 1.6), (.4, 2.6), (.7, 1.9), (.88, 1.1), (1, 1.1)], [(0, .7), (.12, 1.8), (.3, 3.5), (.5, 4.2), (.7, 2.8), (.88, 1.1), (1, 1.1)])
    f.fin([(10, 10), (13, 7.4), (13.9, 8.6), (8.6, 13.9), (7.4, 13)], 'oldgold', 2, [(10.6, 10.6, 13, 8.4), (10.6, 10.6, 8.4, 13), (10.6, 10.6, 11.4, 11.4)])
    f.fin([(6, 3.4), (7.4, 1.6), (9.6, 2), (9.6, 5.6)], 'oldgold', 2, [(7.6, 1.8, 7.6, 4), (9, 2, 8.6, 5)])
    f.b.bands((-.4, 'oldgold', 2), (.1, 'oldgold', 3), (.8, 'pale', 4), (2, 'pale', 3))
    n = 2 if f.large else 1
    f.b.spots([(.36, -.3), (.52, -.62), (.6, -.12), (.76, -.4)] + [(.44, .02), (.88, -.2)] * f.large, C('ember', 3), n, n)
    f.fin([(4.6, 7.4), (6.6, 7.4), (6.2, 9.4)], 'oldgold', 3)
    f.face(.13, -.25, C('oldgold', 2), C('pale', 4))


def smug_pike(c):
    f = Fish(c, [(1.2, 2.2), (7, 5.6), (11.6, 11.6)], [(0, .6), (.17, .8), (.3, 1.6), (.6, 1.8), (.8, 1.3), (.92, .7), (1, .7)], [(0, .7), (.17, 1), (.32, 1.9), (.6, 2.1), (.8, 1.4), (.92, .7), (1, .7)])
    f.fin([(11, 11), (14, 8.8), (13.6, 11), (12.2, 12.2), (11, 13.6), (8.8, 14)], 'moss', 2, [(11.4, 11.4, 13.6, 9.6), (11.4, 11.4, 9.6, 13.6)])
    f.fin([(8.4, 5.8), (12.4, 5.2), (11.4, 9.4), (10, 9)], 'moss', 2, [(10.6, 5.6, 10, 7.6), (12, 5.4, 11, 8.8)])
    f.fin([(7.4, 9), (6.4, 12.4), (9.8, 11.2), (9.6, 10)], 'moss', 2, [(6.8, 11.8, 8.4, 9.8)])
    f.b.bands((-.1, 'moss', 2), (.4, 'moss', 3), (2, 'khaki', 5))
    f.b.spots([(.4, -.05), (.52, -.05), (.64, -.05), (.76, -.05)], C('moss', 4), 1 + f.large, 1)
    if f.large:
        f.b.spots([(.46, -.55), (.58, -.55), (.7, -.55)], C('moss', 4), 2, 1)
    f.face(.2, -.4, C('moss', 1), C('khaki', 4))


def moss_eel(c):
    large = c.w > 16
    z = 26 / 14 if large else 1
    u = np.linspace(0, 1, 160)
    wave = 3 * np.sin(u * 8.4 + .3)
    x, y = 2.8 + 9.6 * u + wave * .62, 3.6 + 7.6 * u - wave * .7
    b = Body(c, np.stack([(x - 7.5) * z + (c.w - 1) / 2, (y - 7.5) * z + (c.h - 1) / 2], 1), [(0, 1.1 * z), (.08, 1.6 * z), (.6, 1.4 * z), (1, .4 * z)])
    b.bands((-.1, 'bog', 1), (.5, 'bog', 2), (2, 'bog', 4))


def sunfin(c):
    f = Fish(c, [(1.6, 4.6), (6, 6.2), (10.6, 10.6)], [(0, .5), (.12, 2), (.42, 3.7), (.72, 2.2), (.9, .8), (1, .8)], [(0, .6), (.12, 2), (.42, 3.7), (.72, 2.2), (.9, .8), (1, .8)])
    f.fin([(10, 10.2), (13.8, 7.6), (13, 10), (11.6, 11.6), (10, 13), (7.6, 13.8)], 'gold', 2, [(10.6, 10.6, 13.4, 8.4), (10.6, 10.6, 8.4, 13.4), (10.6, 10.6, 11.4, 11.4)])
    f.fin([(4.6, 3), (8, 1), (12.6, 1.2), (10.6, 3.6), (10.4, 8), (8, 7)], 'gold', 2, [(8, 1, 7, 3.4), (10, 1.2, 8.2, 4.4), (12, 1.4, 9.4, 5.6)])
    f.fin([(3, 6.4), (1.4, 9.4), (1.6, 13.4), (4, 11.2), (8, 11), (8, 9)], 'gold', 2, [(1.6, 10, 3.6, 8), (1.8, 12.8, 4.6, 9.4), (4.4, 11, 6, 10)])
    f.b.bands((-.35, 'gold', 3), (.3, 'gold', 4), (2, 'gold', 5))
    f.face(.13, -.2, C('gold', 2), C('gold', 5))


# ------------------------------------------------------------------ meat

DRIED_MEAT = rows('''
.443..........
44433..444....
444333.44433..
34433324443332
.3443334443332
..34433s444332
...344sSs43332
....3sSs443332
..44sSs3344332
.4443s33334433
.44333.3334433
.344333.333332
..344332..3322
...33332...22.''', oxblood='.12345', straw='..Ss')

HUNTERS_STEW = rows('''
......ww......
.....ww.......
......ww......
......ww......
...DDmmMMDDD..
.DDmMMMrrgGDD.
3rrMMmrrrGgrr3
43rrrrMMrrrr32
44333333322221
.443333322221.
.443333222211.
..4333222211..
....2222111...
...222211111..''', plaster='....w', oxblood='..D.mM', rust='...r', timber='.1234', dryish='..gG')

LAMPLIGHTERS_SUPPER = rows('''
...55555......
.55ddddd44....
5dd54dddd54...
5d5443d5443d4.
4dd4433dd433d3
4d54d443d54d3.
3dd443d443d33.
.3dd43dd43d3..
..33dddddd33..
....333333.hh.
...........hhh
............hh''', blackiron='.d.345h'.replace('345h', '35').replace('d.', 'dh'), rust='.....'.replace('.....', '...43'))

FOUNTAIN_ROAST = rows('''
...........yw.
..........ywww
...3444...yyw.
..344433322y..
.3444333443322
.3443333433322
33433333333221
33333333332221
32222233322211
.2333322222111
gG22222111111g
wwbbbbbbbbbbbB
.wbbbbbbbbbBB.
...BBBBBBBB...''', gold='.1234', ivory='...yw', dryish='..gG', woad='..Bb')

CITY_BANQUET = rows('''
..ww..........
.wwy.ww.......
..wy.wwy.ww...
..wy..wy.wwy..
.44y4.wy..wyww
44454444y.wywy
4545345444.wy.
35443454454443
34443354445443
23443234444543
12333223443443
.1233212333332
..122211223321
....1111.1221.''', oxblood='.12345', ivory='...yw')

SPICED_SAUSAGE = rows('''
.s............
s.s44.........
.ss4443.......
..4433332.....
..44333332....
...43333332...
....33333rrr..
....2333rRwRr.
.....223rwRRr.
.rrr..22rRRwr.
rRwRr..2rRwRr.
rwRRr....rrr..
rRRwr.........
.rrr..........''', wine='..234', ember='..rR', ivory='...w', straw='..s')


SMUGGLERS_RUM = rows('''
....444433....
..4433333322..
.i4444333322h.
.iIhhhhhhhhgg.
.4433332222211
44331113322211
44311111322211
44310101322211
44331113322211
44331313322211
.4433332222211
.iIhhhhhhhhgg.
..43333222211.
...3332221....''', oak='012345', blackiron='..ghiI')


# ------------------------------------------------------------------ the large ones of what the small ones above are

def apple(c):
    """Polished on a sleeve: the window stands in it, four panes and their cross."""
    yy, xx = across(c)
    m = ellipse(28, 28, 8.8, 14.6, 7.2, 7.2) | ellipse(28, 28, 18.2, 14.6, 7.2, 7.2) | ellipse(28, 28, 13.5, 16.6, 10.6, 8.6) | ellipse(28, 28, 10, 22.4, 4.4, 3.2) | ellipse(28, 28, 17, 22.4, 4.4, 3.2)
    m &= ~ellipse(28, 28, 13.5, 6.6, 3.2, 1.8)
    q = np.hypot((xx - 13.5) / 12.4 + .42, (yy - 16) / 9.6 + .5)
    c.fill(m, 'ember', np.select([q < .72, q < 1.18, q < 1.42], [4, 3, 2], 1))
    c.fill(m & ellipse(28, 28, 13.5, 8.6, 4.4, 2), 'ember', 2)
    c.map(5, 11, ['55.55', '55.55', '.....', '55.55', '55.55'], key(ember='.12345'))
    c.map(12, 1, '''
.......LLLLL..
....lLLLMMLLl.
...lLLMMLLLl..
...lMMLLLll...
.s.lLllll.....
.sSll.........
..s...........
..sS..........
..sS..........
...s..........'''.split(), key(cocoa='..sS', leaf='..lLM'))


def bread(c):
    """A tin loaf of the day before: its cut end to us, three slashes on its back, crumbs."""
    yy, xx = across(c)
    face = {6: (4, 10), 7: (2, 12), 8: (1, 13), 9: (1, 13), 10: (1, 13), 11: (1, 13), 12: (2, 12), **{y: (2, 12) for y in range(13, 24)}, 24: (3, 11)}
    m = np.zeros((28, 28), bool)
    for y, (x0, x1) in face.items():
        m[y, x0:x1 + 1] = True
    whole = m.copy()
    for k in range(1, 14):
        whole |= move(m, k, -int(k * .36 + .5))
    d = 11 - (xx - 13) * .36 - yy
    c.fill(whole, 'crown', np.select([d > 3.4, d > .6, d > -.6, d > -1.6], [4, 3, 2, 1], 2))
    c.fill(whole & (d < -1.6) & ~move(whole, 0, -2), 'crown', 1)
    for x in (9, 14, 19):  # the baker's slashes, and the crumb in them
        y = round(7.6 - (x - 9) * .36)
        c.map(x - 1, y - 3, ['...ww', '..wwo', '.wwo.', 'wwo..'], key(crown='..o..w'))
    c.fill(m, 'crown', 3)
    inside = m & move(m, 1, 0) & move(m, -1, 0) & move(m, 0, 1) & move(m, 0, -1)
    c.fill(m & ~inside & ((xx > 9) | (yy > 22)), 'crown', 2)
    c.fill(inside, 'ivory', 4)
    c.fill(inside & ~move(inside, -1, -1), 'ivory', 3)
    for x, y, w, h in ((4, 9, 2, 1), (8, 10, 2, 2), (4, 13, 2, 2), (8, 15, 1, 2), (5, 18, 2, 1), (8, 20, 2, 2), (4, 21, 1, 1)):
        c.rect(x, y, x + w - 1, y + h - 1, C('pale', 4))
        c.rect(x, y, x + w - 1, y, C('pale', 3))
    c.map(17, 11, ['1...', '11..', '.1..', '.11.', '..11'], key(crown='.1'))  # it has cracked as it dried


LOAF_HONEY = [12, 14, 16, 16, 14, 13, 13, 15, 18, 19, 18, 15, 14, 14, 16, 20, 22, 22, 19, 16, 14, 14, 16, 17, 15, 12]


def honey_loaf(c):
    """A coiled loaf, and more honey than it can hold."""
    yy, xx = across(c)
    m = ellipse(28, 28, 13.5, 14.5, 12.6, 11.6) & (yy <= 24)
    q = np.hypot((xx - 13.5) / 12.6 + .42, (yy - 14.5) / 11.6 + .5)
    c.fill(m, 'chestnut', np.select([q < 1, q < 1.3], [3, 2], 1))
    c.fill(m & (yy > 22), 'chestnut', 1)
    low = np.array([0] + LOAF_HONEY + [0])[None, :]
    honey = m & (yy <= low)
    c.fill(m & (yy > low) & (yy <= low + 1), 'chestnut', 1)
    c.fill(honey, 'gold', np.select([q < .42, q < .86, q < 1.26], [5, 4, 3], 2))
    c.fill(honey & ~move(honey, 0, -1), 'gold', 2)
    c.fill(honey & ~move(honey, -1, 0) & (yy > 14), 'gold', 2)
    for x in (9, 16):  # the light in the two longest drops
        c.rect(x, 16, x, 17, C('gold', 5))


def cheese_wheel(c):
    """It has rolled: its rind is scuffed, and it brought some of the meadow along."""
    yy, xx = across(c)
    cut_wheel(c, 13.5, 9, 12.4, 6.6, 9.4, 18, 104, 'crown', (('crown', 5), ('crown', 4)), 3, 2)


def shaft_cheese(c):
    """Black rind, and through the white of it something of the seams it lay beside."""
    cut_wheel(c, 13.5, 7, 11.4, 5, 13.4, 18, 104, 'blackiron', (('ivory', 4), ('ivory', 3)), 3, 2)


SMALL = {'apple': APPLE, 'bread': BREAD, 'branns_lunch': BRANNS_LUNCH, 'honey_loaf': HONEY_LOAF, 'cheese_wheel': CHEESE_WHEEL,
         'fresh_fish': fresh_fish, 'icefin': icefin, 'bridge_trout': bridge_trout, 'smug_pike': smug_pike, 'moss_eel': moss_eel, 'sunfin': sunfin,
         'dried_meat': DRIED_MEAT, 'hunters_stew': HUNTERS_STEW, 'fountain_roast': FOUNTAIN_ROAST, 'city_banquet': CITY_BANQUET,
         'spiced_sausage': SPICED_SAUSAGE, 'festival_pie': FESTIVAL_PIE, 'last_biscuit': LAST_BISCUIT, 'shaft_cheese': SHAFT_CHEESE, 'smugglers_rum': SMUGGLERS_RUM}
LARGE = {'apple': apple, 'bread': bread, 'honey_loaf': honey_loaf, 'cheese_wheel': cheese_wheel, 'shaft_cheese': shaft_cheese,
         'fresh_fish': fresh_fish, 'icefin': icefin, 'bridge_trout': bridge_trout, 'smug_pike': smug_pike, 'moss_eel': moss_eel, 'sunfin': sunfin}

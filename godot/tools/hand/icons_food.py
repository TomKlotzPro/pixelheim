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
........lLLLL.
.....s.lLLLl..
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
..3344ww44w43.
.33334ww4ww433
3wwwwww4ww4332
3wowwwc2333322
3wwwowc2222221
.3wwwwc222222.
.3wowwc222221.
.3wwwwc222221.
.3wwowc222211.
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
....332...gGG.
..3344433.gGGh
33444444433gGh
23344444332gGh
y223443322ygGh
yyy2332yyyyghb
3yyy22yysSSbbB
b33yyy3sStSSwB
wbB333sStSSsb.
.wwBb2sSSStsb.
..bwwBBsssBb..
...BbwwbBw....
.....Bbw......''', pale='..234', crown='...y', mire='..hGg', woad='.bB', plaster='....w', sand='..s.S', umber='..t')

LAST_BISCUIT = rows('''
....4444......
..444433ww....
.4443333w.....
.443o333ww....
44333333www...
443333333wwwy.
4433o333333wy2
243333333o3322
22333333333222
.2233o3333222.
.122233322221.
..1122222211..
....111111..w2''', pale='.1234', umber='..o', ivory='...yw')

FESTIVAL_PIE = rows('''
......pfF.....
......pFFFF...
......pFF.....
....44p444....
..44rr44rr43..
.4rr44rr44rr3.
444rr44rr44r33
4rr44rr44rr443
344rr44rr44r32
2344444444r332
.222333333322.
.edddddddddDD.
..edddddddDD..
....ddddDD....''', crown='.1234', ember='...r', madder='...Ff', cocoa='...p', slate='..Dde')



# ------------------------------------------------------------------ cheeses

def cut_wheel(c, cx, cy, rx, ry, h, rind, paste):
    """A cheese lying down, a wedge of it gone: the two faces show its inside. `paste`: the lit one, the one in shade."""
    yy, xx = across(c)
    half = np.sqrt(np.clip(1 - ((xx - cx) / rx) ** 2, 0, 1))
    body = (np.abs(xx - cx) <= rx) & (yy >= cy) & (yy <= cy + h + ry * half)
    q = (xx - cx) / rx
    c.fill(body, rind, np.select([q < .1, q < .62], [2, 1], 0))
    c.fill(ellipse(c.h, c.w, cx, cy, rx, ry), rind, 3)
    (x0, y0), (x1, y1) = [(cx + rx * np.cos(np.radians(a)), cy + ry * np.sin(np.radians(a))) for a in (18, 104)]  # 0 to the right, 90 to us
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


def curve(*p):
    """A spine through every one of these points."""
    p = np.array([p[0], *p, p[-1]], float)
    u = np.linspace(0, 1, 60, endpoint=False)[:, None]
    return np.concatenate([(2 * b + (d - a) * u + (2 * a - 5 * b + 4 * d - e) * u ** 2 + (3 * b - a - 3 * d + e) * u ** 3) / 2 for a, b, d, e in zip(p, p[1:], p[2:], p[3:])] + [p[-1:]])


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

    def stroke(self, places, code):
        """A line on the body, through (t, q)."""
        at = [self.at(*k) for k in places]
        for k, n in zip(at, at[1:]):
            self.c.line(*k, *n, code)


MOSS_EEL = rows('''
...mMMm.......
.hbmMmmbb.....
hhhbn.nfbb....
hkhl...lfb....
hhl....lfbb...
.l.....lfMm..b
.......lfmmM.b
.......llfmnbb
........lffbb.
.........lll..''', bog='.bfhl', dry='.nmM', ink='k')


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
            self.b.stroke([(.26 + .06 * (1 - k * k), k) for k in np.linspace(-.35, .75, 9)], gill)
        self.c.dot(x, y, INK)



def fresh_fish(c):
    f = Fish(c, [(1.8, 3.6), (6, 5.4), (10.6, 10.6)], [(0, .5), (.12, 1.7), (.4, 3), (.7, 1.9), (.88, .9), (1, .9)], [(0, .6), (.12, 1.7), (.42, 3.3), (.7, 2), (.88, .9), (1, .9)])
    f.fin([(10, 10.2), (13.8, 6.6), (13.2, 9.4), (11.6, 11.6), (9.4, 13.2), (6.6, 13.8), (9.8, 10.6)], 'woad', 2, [(10.4, 10.4, 13.4, 7.6), (10.4, 10.4, 7.6, 13.4), (10.6, 10.6, 12.2, 9.8), (10.6, 10.6, 9.8, 12.2)])
    f.fin([(5, 2.6), (8.4, 1.4), (9.6, 5.8), (8, 6)], 'woad', 1, [(6.4, 1.8, 7.4, 4.2), (7.8, 1.6, 8.6, 5.2)])
    f.b.bands((-.45, 'woad', 2), (-.1, 'woad', 3), (.3, 'silver', 3), (.8, 'silver', 4), (2, 'silver', 3))
    f.fin([(5, 6.6), (7.4, 7.6), (6, 8.4)], 'woad', 3)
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
    """Fat, and there is still crust under its nose."""
    f = Fish(c, [(1.8, 3.4), (7, 5), (10.8, 10.8)], [(0, .6), (.12, 1.6), (.4, 2.5), (.7, 1.8), (.88, 1.1), (1, 1.1)], [(0, .7), (.12, 1.8), (.3, 3.2), (.5, 4), (.7, 2.8), (.88, 1.1), (1, 1.1)])
    f.fin([(10, 10), (13, 7.4), (13.9, 8.6), (8.6, 13.9), (7.4, 13)], 'khaki', 2, [(10.6, 10.6, 13, 8.4), (10.6, 10.6, 8.4, 13), (10.6, 10.6, 11.4, 11.4)])
    f.fin([(5.6, 3.6), (7.6, 1.4), (9, 2.4), (9.2, 5.6)], 'khaki', 2, [(7.6, 1.6, 7.6, 4), (8.6, 2.2, 8.4, 5)])
    f.b.bands((-.35, 'khaki', 2), (.1, 'khaki', 3), (.85, 'straw', 4), (2, 'straw', 3))
    n = 2 if f.large else 1
    spots = [(.36, -.15), (.5, -.6), (.6, -.05), (.8, -.35)]
    f.b.spots(spots, C('ember', 3), n, n)
    if f.large:
        f.fin([(5.2, 7.4), (7.4, 8.2), (6, 8.6)], 'khaki', 3)
    f.face(.13, -.25, C('khaki', 2), C('straw', 4))
    if f.large:
        c.map(1, 11, ['23', '12'], key(crown='.123'))


def smug_pike(c):
    f = Fish(c, [(1.2, 2.2), (7, 5.6), (11.6, 11.6)], [(0, .6), (.17, .8), (.3, 1.6), (.6, 1.8), (.8, 1.3), (.92, .7), (1, .7)], [(0, .7), (.17, 1), (.32, 1.9), (.6, 2.1), (.8, 1.4), (.92, .7), (1, .7)])
    f.fin([(11, 11), (14, 8.4), (13.4, 11), (12.2, 12.2), (11, 13.4), (8.4, 14)], 'umber', 2, [(11.4, 11.4, 13.6, 9.2), (11.4, 11.4, 9.2, 13.6)])
    f.fin([(8.2, 5.8), (11.6, 4.4), (11.2, 8.8), (10, 9)], 'umber', 2, [(10, 5.2, 9.6, 7.4), (11.4, 4.8, 10.6, 8.4)])
    f.fin([(7, 8.8), (5.4, 11.8), (9.2, 11), (9.4, 10)], 'umber', 2, [(6, 11.4, 7.8, 9.6)])
    f.b.bands((-.1, 'moss', 2), (.4, 'moss', 3), (2, 'khaki', 5))
    f.b.spots([(.4, -.05), (.52, -.05), (.64, -.05), (.76, -.05)], C('moss', 4), 1 + f.large, 1)
    if f.large:
        f.b.spots([(.46, -.55), (.58, -.55), (.7, -.55)], C('moss', 4), 2, 1)
    f.face(*((.2, -.4) if f.large else (.3, 0)), C('moss', 1), C('khaki', 4))


def moss_eel(c):
    """A ribbon that never lies straight, under its moss, and still dripping."""
    way = (curve((2, 6.4), (3.6, 3.8), (6.2, 4), (7.4, 7.2), (8.6, 10.6), (11.2, 11), (13, 8.4)) - 7.5) * 26 / 14 + 13.5
    Body(c, way, [(0, 1), (.3, 2), (.4, 3.4), (.8, 2.8), (1, .8)], [(0, 1), (1, .7)]).bands((2, 'bog', 3))  # one long fin, down to the tip of the tail
    b = Body(c, way, [(0, 1.7), (.07, 2.5), (.6, 2.2), (1, .75)])
    b.bands((-.1, 'bog', 1), (.5, 'bog', 2), (2, 'bog', 4))
    for x, y, moss in ((6, 3, ['..MMm..', '.MMmmm.', 'mMmmmmn', 'm.nm.nn', 'n..n..n', '...n...']), (12, 11, ['.Mm..', 'MMmm.', 'mmmmn', 'n.mn.', '..n..']), (17, 18, ['.MM.', 'Mmmm', 'mnmn', 'n..n'])):
        c.map(x, y, moss, key(dry='.nmM'))
    c.map(9, 19, ['.d', 'dd', 'dD'], key(water='...Dd'))
    c.fill(b.m & (b.t < .13) & (b.q < .3), 'bog', 3)  # the head, paler: its eye shows
    c.dot(*b.at(.07, -.15), INK)


def sunfin(c):
    f = Fish(c, [(1.6, 4.6), (6, 6.2), (10.6, 10.6)], [(0, .5), (.12, 2), (.42, 3.7), (.72, 2.2), (.9, .8), (1, .8)], [(0, .6), (.12, 2), (.42, 3.7), (.72, 2.2), (.9, .8), (1, .8)])
    f.fin([(10, 10.2), (13.8, 7.6), (13, 10), (11.6, 11.6), (10, 13), (7.6, 13.8)], 'gold', 2, [(10.6, 10.6, 13.4, 8.4), (10.6, 10.6, 8.4, 13.4), (10.6, 10.6, 11.4, 11.4)])
    f.fin([(4.6, 3), (8, 1), (12.6, 1.2), (10.6, 3.6), (10.4, 8), (8, 7)], 'gold', 2, [(8, 1, 7, 3.4), (10, 1.2, 8.2, 4.4), (12, 1.4, 9.4, 5.6)])
    f.fin([(3, 6.4), (1.4, 9.4), (1.6, 13.4), (4, 11.2), (8, 11), (8, 9)], 'gold', 2, [(1.6, 10, 3.6, 8), (1.8, 12.8, 4.6, 9.4), (4.4, 11, 6, 10)])
    f.b.bands((-.35, 'gold', 3), (.3, 'gold', 4), (2, 'gold', 5))
    if f.large:  # the salt it travelled in
        f.b.spots([(.42, -.62), (.5, -.1), (.64, -.45), (.74, .1)], C('plaster', 5), 2, 1)
    f.face(.13, -.2, C('gold', 2), C('gold', 5))


# ------------------------------------------------------------------ meat

DRIED_MEAT = rows('''
..44...44..44.
.4443.443.4443
sssSsssSssssSs
.4433.443.4432
.4343.432.4432
.4343.432.3432
44332.432.4332
43432.332.4343
43432.432.4343
.4332.432.4332
.3432.32..3432
.332..32..3432
.32...2...333.
...........32.''', oxblood='.12345', straw='..Ss')

HUNTERS_STEW = rows('''
.......ww.....
......ww......
......ww......
.......ww.....
...DDDDDwwD...
.DDmMMDDmMMDD.
3rrMMmrGgrmmr3
43rrrrrrGgrr32
44333333322221
.443333322221.
.443333222211.
..4333222211..
....2222111...
...222211111..''', plaster='....w', oxblood='..D.mM', rust='...r', timber='.1234', dryish='..gG')

FOUNTAIN_ROAST = rows('''
..........w.w.
.........wwwww
...333....wwy.
..34433...yy..
.3443333..32..
.34333333343..
34333333343221
33333333433221
33223334332221
23332243322211
.2222222222111
lLbbbbbbbbbgGb
bBbbbbbbbbbbBb
..BBBBBBBBBB..''', gold='.1234', ivory='...yw', leaf='...gG', amber='...lL', woad='..Bb')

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
...45555443...
..4322222223..
..5433333332..
.iIIhhhhhhhgg.
.4443333322221
44431113322221
44311111322221
44314141322221
44311115522211
44431155322211
.4443553322211
.iIIhhhhhhhgg.
..4433333222..
...33322221...''', oak='012345', blackiron='..ghiI')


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
    c.fill(honey, 'gold', np.select([q < .78, q < 1.2], [4, 3], 2))
    for x, y, rx, ry in ((14.5, 9.6, 8.4, 4.6), (15.4, 8.4, 3.8, 2)):  # the coil: each turn lit, its foot in the shade of itself
        turn = ellipse(28, 28, x, y, rx, ry)
        c.fill(honey & move(turn, 0, 1) & ~turn, 'gold', 2)
        c.fill(turn & ~move(turn, 1, 1) & (xx < x + 2), 'gold', 5)
    c.fill(honey & ~move(honey, 0, -1), 'gold', 2)
    c.fill(honey & ~move(honey, -1, 0) & (yy > 14), 'gold', 2)
    for x in (9, 16):  # the light in the two longest drops
        c.rect(x, 16, x, 17, C('gold', 5))


def cheese_wheel(c):
    """It has rolled: its rind is scuffed, and it brought some of the meadow along."""
    yy, xx = across(c)
    cut_wheel(c, 13.5, 9, 12.4, 6.6, 9.4, 'crown', (('crown', 5), ('crown', 4)))
    c.fill(c.a & ellipse(28, 28, 8.6, 6.8, 3.6, 1.6), 'crown', 4)
    side = c.c == C('crown', 2)
    c.fill(side & (yy + .4 * xx > 23.6), 'crown', 1)
    c.fill(side & ~move(side, 0, 1), 'crown', 4)
    face = (c.c == C('crown', 5)) & (xx > 13)
    c.fill(face & ~move(face, 0, 1), 'crown', 2)
    c.fill(face & (xx > 24), 'crown', 2)
    c.fill(face & (xx > 23) & (xx < 25) & (yy > 10), 'crown', 4)
    for x, y, w, h in ((16, 12, 3, 2), (21, 13, 2, 2), (18, 16, 2, 2), (15, 17, 2, 1), (22, 17, 2, 1), (12, 17, 1, 2)):
        c.rect(x, y, x + w - 1, y + h - 1, C('amber', 3)); c.rect(x, y, x + w - 1, y, C('amber', 2))
    c.map(5, 16, ['.33.', '33..'], key(crown='...3'))
    c.map(1, 17, '''
.g....
.gG...
g.G..g
Gg.Ggg
.GgGg.
..GG..'''.split(), key(grass='..Gg'))


def shaft_cheese(c):
    """Black rind, and through the white of it something of the seams it lay beside."""
    yy, xx = across(c)
    cut_wheel(c, 13.5, 6.6, 11.4, 5, 14, 'blackiron', (('ivory', 4), ('ivory', 3)))
    c.fill(c.a & ellipse(28, 28, 8.8, 5.2, 3.6, 1.4), 'blackiron', 4)
    side = c.c == C('blackiron', 2)
    c.fill(side & (xx > 6), 'blackiron', 1)
    c.fill(side & ~move(side, 0, 1), 'blackiron', 4)
    paste = (c.c == C('ivory', 4)) | (c.c == C('ivory', 3))
    c.fill(paste & ~(move(paste, 0, 1) & move(paste, 0, 2)) & (xx > 13), 'blackiron', 1)
    c.fill(paste & (xx > 22), 'blackiron', 1)
    c.map(11, 9, '''
..........vV
........vVV.
......vVV...
....vVV.V...
...vV....Vv.
..vV......V.
.vV......vV.
.V.....vVV..
.....vVV....
...vVV.V....
..vV....Vv..
.vV......VV.'''.split(), key(water='..Vv'))
    c.c[~grow(paste) & (xx > 13) & (yy > 8) & (c.c // 8 == RAMP['water'])] = -1


def slab(c, x, y, rx, ry, h, ramp, top, side):
    """A slice lying flat, a corner to us: its top, its two edges."""
    corner = [(x - rx, y), (x, y - ry), (x + rx, y), (x, y + ry)]
    c.fill(poly(28, 28, [corner[0], (x, y + ry), (x, y + ry + h), (x - rx, y + h)]), ramp, side)
    c.fill(poly(28, 28, [(x, y + ry), corner[2], (x + rx, y + h), (x, y + ry + h)]), ramp, side - 1)
    c.fill(poly(28, 28, corner), ramp, top)


def branns_lunch(c):
    """One biscuit, and the crumbs of the other."""
    yy, xx = across(c)
    cloth = poly(28, 28, [(1, 14), (4, 15), (13, 9), (22, 15), (26, 13), (25, 18), (14, 26), (12, 26), (2, 19)])
    u, v = (xx - 13.5) + (yy - 17) * 1.4, (xx - 13.5) - (yy - 17) * 1.4
    stripe = (np.floor(u / 3) % 2 == 0).astype(int) + (np.floor(v / 3) % 2 == 0)
    c.fill(cloth, 'woad', np.array([4, 3, 2])[stripe])
    c.fill(cloth & (stripe == 0), 'plaster', 4)
    slab(c, 10.5, 13.4, 8, 4, 2, 'pale', 3, 3)
    slab(c, 10.8, 11.6, 8.6, 4.2, 1, 'crown', 4, 3)
    slab(c, 10.5, 8, 8, 4.4, 2, 'pale', 2, 2)
    slab(c, 10.5, 7.6, 6.6, 3.4, 0, 'pale', 4, 4)
    c.map(12, 15, ['yy', 'yy', '.y'], key(crown='....y'))  # the cheese gives way in the sun
    b = Body(c, bend((21, 3), (25, 7), (22.6, 14)), [(0, 1.6), (.3, 2.6), (.7, 2.6), (1, 1.8)])
    b.bands((-.2, 'mire', 2), (.45, 'mire', 3), (2, 'mire', 4))
    b.spots([(.22, .1), (.42, -.3), (.56, .35), (.76, -.1)], C('mire', 5), 1, 2)
    disc = ellipse(28, 28, 17.6, 18.4, 5, 3.8)
    c.fill(move(disc, 0, 1), 'sand', 1)
    c.fill(disc, 'sand', 3)
    c.fill(disc & ~move(disc, 1, 1), 'sand', 4)
    for x, y in ((15, 18), (18, 17), (17, 20), (20, 19)):
        c.dot(x, y, C('sand', 1))
    c.map(6, 19, ['s...', 'ss..', '...s', '..ss', '....', '.ss.'], key(sand='...s'))


def dried_meat(c):
    """Three strips on a cord. Somebody has tried the middle one: the marks of the teeth are there, and so is all the meat."""
    yy, xx = across(c)
    for spine, wide, streaks in (
            (bend((5, 4.2), (4, 12), (6, 22.6)), [(0, 3.2), (.14, 3.1), (.5, 3.4), (.8, 2.8), (1, 1.6)], (-.1, .5)),
            (bend((13.4, 4), (14.6, 10), (13, 19)), [(0, 3), (.16, 2.8), (.5, 2.4), (.85, 2.8), (1, 1.8)], (.1,)),
            (bend((21.6, 4.2), (21, 12), (22.6, 23.8)), [(0, 3.2), (.12, 3.2), (.4, 2.8), (.7, 3.5), (1, 1.6)], (-.2, .45))):
        b = Body(c, spine, wide)
        b.bands((-.62, 'oxblood', 2), (.5, 'oxblood', 3), (2, 'oxblood', 4))
        for q in streaks:
            for t0, t1 in ((.24, .5), (.62, .84)):
                at = [b.at(t, q + .16 * np.sin(t * 16)) for t in np.linspace(t0, t1, 10)]
                for k, n in zip(at, at[1:]):
                    c.line(*k, *n, C('oxblood', 5))
    c.rect(1, 5, 26, 5, C('straw', 3))
    c.rect(1, 6, 26, 6, C('straw', 1))
    for x in range(2, 27, 4):
        c.rect(x, 5, x, 6, C('straw', 2))
    for x, y in ((11, 14), (13, 15), (15, 14)):
        c.rect(x, y, x, y + 1, C('oxblood', 1))


def hunters_stew(c):
    """Meat, herbs, and a bone nobody has asked about."""
    yy, xx = across(c)
    bowl = (((xx - 13.5) / 12.4) ** 2 + ((yy - 13) / 11) ** 2 <= 1) & (yy >= 13)
    f = (xx - 13.5) / (12.4 * np.sqrt(np.clip(1 - ((yy - 13) / 11) ** 2, .2, 1)))
    turned = np.select([f < -.6, f < .1, f < .62], [4, 3, 2], 1)
    c.fill(bowl | ((yy > 22) & (yy < 26) & (abs(xx - 13.5) < 6.4)), 'timber', turned)
    c.fill(bowl & ((yy == 20) | (yy > 22)), 'timber', np.maximum(turned - 1, 1))  # the lathe's ring, the shade over the foot
    rim, pot = ellipse(28, 28, 13.5, 13.4, 12.6, 4.4), ellipse(28, 28, 13.5, 13.6, 10.8, 3.2)
    c.fill(rim, 'timber', np.where(xx < 9, 5, 4))
    c.fill(rim & (xx > 19), 'timber', 3)
    c.fill(pot, 'oxblood', 2)
    c.fill(pot & move(pot, 0, 1), 'rust', 2)
    c.fill(pot & move(pot, 0, 2) & (xx < 15), 'rust', 3)
    for x, y in ((9, 13), (14, 11), (18, 13)):
        c.map(x, y, ['.55.', '5444', '3443', '.33.'], key(oxblood='.12345'))
    for x, y in ((13, 15), (17, 11), (21, 13)):
        c.map(x, y, ['.gG', 'gg.'], key(leaf='...gG'))
    c.map(4, 5, ['ww.ww', 'wwwwy', '.wwy.', '..wy.', '..wwy', '...wy', '...wy'], key(ivory='...yw'))
    for x, y, flip in ((12, 1, False), (18, 2, True)):
        c.map(x, y, ['..ww', '.ww.', 'ww..', 'ww..', '.ww.', '..ww', '..ww', '.ww.'], key(plaster='....w'), flip)


def lamplighters_supper(c):
    """Three in the pan, and at the end of its handle the hook that hangs it from a lamp."""
    large = c.w > 16
    z = 26 / 14 if large else 1
    yy, xx = across(c)
    x, y = (xx - (c.w - 1) / 2) / z + 7.5, (yy - (c.h - 1) / 2) / z + 7.5
    side = (x + y) / 2 ** .5
    grip = (abs(x - y - .1) < 1.25) & (side > 13.5) & (side < 19)
    c.fill(grip, 'blackiron', np.where(x > y, 3, 2))
    r = np.hypot((x - 6.6) / 5.9, (y - 6.4) / 5.6)
    c.fill(r <= 1, 'blackiron', np.where(x + y < 12, 4, 3))
    c.fill(r <= .84, 'blackiron', 1)
    c.fill((r <= .84) & (x + y > 15), 'blackiron', 2)
    for k, half in ((-1, 1.7), (0, 3), (1, 1.9)):
        a, b = 6.6 + k * 1.95, 6.4 + k * 1.95
        way, off = ((x - a) - (y - b)) / 2 ** .5, ((x - a) + (y - b)) / 2 ** .5 + .05 * (((x - a) - (y - b)) / 2 ** .5) ** 2
        m = np.hypot(np.clip(abs(way) - half, 0, None), off) <= 1.12
        c.fill(m, 'rust', np.select([off < -.35, off < .5], [4, 3], 2))
        if large:
            c.fill(m & (abs(abs(way) - half * .5) < .3) & (off > -.5), 'rust', 1)
            c.fill(m & (off < -.3) & (off > -.8) & (abs(way + half * .1) < .7), 'rust', 5)
    if large:
        c.map(23, 23, ['.gg.', 'g..G', 'g..G', '.GG.'], key(gilt='..Gg'))


def fountain_roast(c):
    """On its back on the platter of that day: a wave runs round the rim."""
    yy, xx = across(c)
    dish = ellipse(28, 28, 13.5, 20.6, 12.6, 4.4)
    c.fill(move(dish, 0, 1), 'woad', 1)
    c.fill(dish, 'woad', 3)
    c.fill(ellipse(28, 28, 13.5, 20, 10.4, 2.8), 'woad', 4)
    for x, y in ((6, 23), (11, 24), (16, 24), (21, 23)):
        c.map(x, y, ['ww..', '..w.'], key(woad='....w'))
    k = np.arange(28)
    top = np.interp(k, [1, 2, 3, 5, 8, 11, 14, 17, 20, 23, 25], [15, 12.4, 10, 7.4, 6, 6.2, 7.4, 9.2, 11.4, 14, 17])[None, :]
    foot = np.interp(k, [1, 2, 4, 8, 14, 20, 23, 25], [15, 17, 19, 20.4, 21, 20.4, 19, 17])[None, :]
    bird = (yy >= top) & (yy <= foot) & (xx > 0) & (xx < 26)
    deep = (yy - top) / (foot - top + .01) + (xx - 6) * .022
    c.fill(bird, 'gold', np.select([deep < .52, deep < .86], [3, 2], 1))
    c.fill(bird & ellipse(28, 28, 6.4, 9.4, 3.2, 2.2), 'gold', 4)
    for x, y, rows_ in ((11, 7, ['.pp', 'ppp']), (4, 13, ['pp', 'pp']), (15, 10, ['ppp', '.p.'])):  # where the fire was closest
        c.map(x, y, rows_, key(gold='..p'))
    wing = Body(c, bend((4, 15), (8, 18.4), (12, 16.4)), [(0, 1), (.4, 1.7), (1, .8)])
    c.fill(move(wing.m, 0, 1) & bird, 'gold', 1)
    wing.bands((.1, 'gold', 3), (2, 'gold', 2))
    leg = Body(c, bend((14.6, 17), (19.6, 15.4), (21.6, 9)), [(0, 2.8), (.28, 3.6), (.66, 2.2), (1, 1.3)])
    c.fill(move(leg.m, 1, 1) & c.a & bird, 'gold', 1)
    leg.bands((-.55, 'gold', 4), (.1, 'gold', 3), (2, 'gold', 2))
    c.map(18, 13, ['.pp', 'pp.'], key(gold='.p'))
    c.map(20, 2, ['..w.w.', 'w.wwww', 'wwwwwy', '.wwwyy', '.ywyy.', '..yy..'], key(ivory='...yw'))
    c.map(2, 19, ['.ll..', 'lwwwl', 'lwlwL', '.LLL.'], key(amber='..Ll', straw='....w'))
    c.map(20, 19, ['..GG', '.GgG', 'GgG.', 'gg..'], key(leaf='...gG'))


def city_banquet(c):
    """Five ribs in their glaze, and a sprig: it is the city."""
    for i, y in enumerate((3, 1, 2, 4, 7)):
        c.map(1 + 5 * i, y, ['w.ww.', 'wwwy.', '.wwy.', '.wwy.', '.wwy.', '..wwy', '..wwy', '..wwy', '..wwy'], key(ivory='...yw'))
    for i, (top, foot) in enumerate(((11, 22), (9, 24), (10, 25), (12, 25), (15, 24))):
        x = 1 + 5 * i
        for k, (t, up, down) in enumerate(((4, 1, 1), (4, 0, 0), (3, 0, 0), (3, 0, 0), (2, 1, 1))):
            c.rect(x + k, top + up, x + k, foot - down, C('oxblood', t))
            c.rect(x + k, foot - down - 3 + k // 3, x + k, foot - down, C('oxblood', t - 1))
            c.rect(x + k, foot - down, x + k, foot - down, C('oxblood', 1))
        c.rect(x + 1, top + 2, x + 1 + (i % 2), top + 4 + i % 3, C('oxblood', 5))
    c.map(11, 16, '''
g..........
.gG.g......
..ggGg..g..
...Gggg.Gg.
..g..Ggggg.
......G.Ggg
.....g...g.'''.split(), key(leaf='...gG'))


def spiced_sausage(c):
    """Cut on the square, with the pepper it came for."""
    b = Body(c, bend((5, 5), (11, 9), (18, 17)), [(0, 1.4), (.08, 3), (.3, 4.4), (1, 4.8)])
    b.bands((-.5, 'wine', 2), (.45, 'wine', 3), (2, 'wine', 4))
    for t in (.2, .52):  # the string that held it to the beam
        b.stroke([(t, k) for k in np.linspace(-1, 1, 7)], C('straw', 2))
        b.stroke([(t + .035, k) for k in np.linspace(-1, 1, 7)], C('wine', 2))
    c.map(1, 1, ['.ss..', 's..s.', 's..s.', '.ssss', '...ss'], key(straw='..s'))

    def cut(x, y, rx, ry):
        red = ellipse(28, 28, x, y, rx - 1, ry - 1)
        c.fill(ellipse(28, 28, x, y, rx, ry), 'wine', 2)
        c.fill(red, 'ember', 3)
        c.fill(red & ~move(red, 1, 1), 'ember', 4)
        for dx, dy, w, h in ((-2, -2, 2, 1), (1, -3, 1, 2), (1, 0, 2, 2), (-2, 1, 1, 2), (0, 3, 2, 1)):
            c.rect(round(x + dx), round(y + dy), round(x + dx) + w - 1, round(y + dy) + h - 1, C('ivory', 3))
    cut(20, 18.6, 5, 5.6)
    cut(6.6, 20.6, 5.2, 5)
    for x, y in ((13, 21), (12, 24), (15, 24)):
        c.rect(x, y, x + 1, y + 1, C('soot', 2))
        c.rect(x, y, x + 1, y, C('soot', 3))


def festival_pie(c):
    """The festival's own pennant is still in it."""
    yy, xx = across(c)
    dish = (((xx - 13.5) / 11.6) ** 2 + ((yy - 15) / 11) ** 2 <= 1) & (yy >= 15) & (yy < 26)
    c.fill(dish, 'slate', np.select([xx < 6, xx < 18], [4, 3], 2))
    c.fill(dish & (yy > 23), 'slate', 1)
    crust, inside = ellipse(28, 28, 13.5, 14, 12.6, 7), ellipse(28, 28, 13.5, 13.6, 10, 5)
    c.fill(move(crust, 0, 1) & (yy > 14), 'crown', 1)
    turn = np.arctan2((yy - 14) / 7, (xx - 13.5) / 12.6)
    c.fill(crust, 'crown', np.where(np.floor(turn * 9 / np.pi) % 2 == 0, 3, 2))
    c.fill(crust & ~move(crust, 1, 1), 'crown', 4)
    c.fill(inside, 'ember', 2)
    u, v = (xx - 13.5) + (yy - 13.6) * 1.8, (xx - 13.5) - (yy - 13.6) * 1.8
    c.fill(inside & (u % 8 < 3.6), 'crown', 3)
    c.fill(inside & (v % 8 < 3.6), 'crown', 4)
    hole = c.c == C('ember', 2)
    c.fill(hole & move(hole, 0, 1), 'ember', 3)
    c.rect(13, 1, 13, 12, C('cocoa', 3)); c.rect(14, 8, 14, 12, C('cocoa', 2))
    c.map(14, 1, ['ff.....', 'fffff..', 'mmmmmmm', 'dmmmm..', 'dd.....'], key(madder='..dmf'))


def last_biscuit(c):
    """The marks are a goblin's: small, close, and in no hurry."""
    yy, xx = across(c)
    q = np.hypot((xx - 13) / 11.6, (yy - 12.8) / 10.6)
    disc = q <= 1
    bite = np.min([np.hypot(xx - x, yy - y) - r for x, y, r in ((16.4, -1, 4), (16.6, 4.4, 3.3), (17.6, 9.6, 3.4), (22.6, 11.6, 3.2), (27, 12.4, 3.4), (22.4, 4.6, 5.4))], axis=0)
    c.fill((disc | move(disc, 0, 1) | move(disc, 0, 2)) & (bite > 0), 'pale', 1)
    top = disc & (bite > 0)
    c.fill(top, 'pale', np.where(q <= .82, 3, 2))
    c.fill(top & (q > .8) & (xx + yy < 22), 'pale', 4)
    c.fill(top & (bite < 1.5), 'ivory', np.where(xx > 19, 3, 4))
    for x, y in ((9, 6), (6, 11), (12, 12), (8, 17), (14, 18), (19, 17)):
        c.rect(x, y, x + 1, y, C('pale', 1)); c.rect(x, y + 1, x + 1, y + 1, C('pale', 4))
    c.map(20, 22, ['..ww', '..wp', '....', 'wp..'], key(pale='..p', ivory='....w'))


def smugglers_rum(c):
    """They scraped at it, and got as far as the jaw."""
    yy, xx = across(c)
    half = 9 + 3.4 * np.sin(np.pi * np.clip((yy - 4) / 20, 0, 1))
    f = (xx - 13.5) / half
    round_ = np.sqrt(np.clip(1 - f * f, 0, 1))
    body = (abs(f) <= 1) & (yy >= 4) & (yy <= 22.4 + 3 * round_)
    tone = np.select([f < -.55, f < .15, f < .68], [4, 3, 2], 1)
    seam = np.min([abs(xx - 13.5 - k * half) for k in (-.78, -.4, 0, .4, .78)], axis=0) < .5
    c.fill(body, 'oak', tone - seam)
    for y in (7, 20):
        sag = np.where(abs(xx[0] - 13.5) < 7, 1, 0)[None, :]
        c.fill(body & (yy == y + sag + 2), 'oak', np.maximum(tone - 2, 0))
        c.fill(body & (yy == y + sag), 'blackiron', np.select([f < -.5, f < .3], [4, 3], 2))
        c.fill(body & (yy == y + sag + 1), 'blackiron', np.select([f < -.5, f < .3], [3, 2], 1))
    lid = ellipse(28, 28, 13.5, 4.6, 9, 3)
    c.fill(lid, 'oak', 5); c.fill(lid & (xx > 15), 'oak', 4)
    c.fill(ellipse(28, 28, 13.5, 4.8, 7.4, 2), 'oak', 2)
    c.map(15, 4, ['.ww.', 'wwwu', '.uu.'], key(oak='...u.w'))
    c.map(8, 11, '''
..bbbbb...
.bbbbbbb..
bbbbbbbbb.
b..bbb..b.
b..bbb..bs
bbbb.bbbss
.bbbbbbss.
..b.bbss..
..b.bss..s
....ss..s.
...s...s..'''.split(), key(oak='.b...s'))


# ------------------------------------------------------------------ out of Perrine's oven, still warm

WARM_ROLL = rows('''
....333333....
..3344444433..
.334455444433.
33445544w44332
3344444ww44332
344444ww444332
34w444w4443322
3ww44444433322
3w444444333222
.3344433333222
..2222222222..
....222222....''', crown='.12345', ivory='....w')

APPLE_TURNOVER = rows('''
.....3333.....
...33444433...
..3445554433..
.344554444433.
.34455rr44433.
3444554rr44332
3445r444rr4332
3444rr444r4322
34444rr4443322
23232323232323
2.2.2.2.2.2.2.''', crown='.12345', ember='..r')

NIGHT_PIE = rows('''
....333333....
..3344444433..
.33445rr44433.
3344srr4444332
344srr44444332
344srrr4r44322
3344srrrr43322
.3334444433322
S2323232323232
.SSbbbbbbbbB..
.SSbbbbbbbbB..
..SBBBBBBBB...''', crown='.12345', ember='sr', slate='.BbS')


def lit_dome(c, m, cx, cy, rx, ry, ramp='crown'):
    """Baked: palest where the light finds it, darkest where it met the stone."""
    yy, xx = across(c)
    q = np.hypot((xx - cx) / rx + .4, (yy - cy) / ry + .46)
    c.fill(m, ramp, np.select([q < .42, q < .86, q < 1.24], [5, 4, 3], 2))
    c.fill(m & ~move(m, 0, -2), ramp, 1)


def warm_roll(c):
    """In a corner of her apron: it is too hot to hold, and nobody has ever waited."""
    yy, xx = across(c)
    cloth = poly(28, 28, [(2, 18), (13, 26), (26, 19), (20, 13), (7, 13)])
    c.fill(cloth, 'ivory', np.where(xx + yy < 32, 4, 3)); c.fill(cloth & ((xx - yy) % 7 == 0), 'blue', 3); c.fill(cloth & ~move(cloth, 0, -1), 'ivory', 2)
    m = ellipse(28, 28, 13.5, 13, 10.6, 8.6)
    lit_dome(c, m, 13.5, 13, 10.6, 8.6)
    for x in (9, 14, 19):
        c.map(x - 3, 8 + (x == 14), ['...ww', '..wwo', '.wwo.', 'wwo..', '.o...'], key(crown='..o', ivory='....w'))


def twisted(c, turns, x0, y0, step, r):
    """Dough wound on itself: each turn lies over the one before."""
    yy, xx = across(c)
    for k in range(turns):
        x, y = x0 + k * step, y0 - k * step
        turn = ellipse(c.h, c.w, x, y, r, r * .78)
        c.fill(turn & ~c.a, 'crown', 1); c.fill(turn, 'crown', 3)
        c.fill(turn & (xx - x + yy - y > r * .5), 'crown', 2)
        c.fill(turn & ~move(turn, 1, 0) | turn & ~move(turn, -1, 0) & (yy > y), 'crown', 1)
        c.fill(turn & (np.hypot(xx - x + r * .3, yy - y + r * .34) < r * .5), 'crown', 5)
        c.dot(int(x + r * .4), int(y + r * .2), C('gold', 4))


def CHEESE_TWIST(c):
    twisted(c, 5, 4, 11.6, 1.95, 2.9)


def cheese_twist(c):
    """She ties them asleep, and no two alike. This one is nearly a knot."""
    twisted(c, 6, 6.4, 21.4, 3, 5.3)


def apple_turnover(c):
    """Folded over once, pinched shut with a fork, and the apple has found the way out."""
    yy, xx = across(c)
    m = ellipse(28, 28, 13.5, 20, 12.6, 14.6) & (yy <= 20)
    lit_dome(c, m, 13.5, 14, 12.6, 9)
    for x in range(1, 27):                                    # the fork's marks along its edge
        if m[19, x] or m[20, x]:
            c.rect(x, 19, x, 21 + (x % 3 == 0), C('crown', 4 if x % 3 else 2))
    for x, y in ((8, 12), (13, 10), (18, 12)):
        c.map(x - 1, y - 2, ['..a.', '.aab', '.ab.', 'aab.', 'ab..'], key(ember='.ba'))
    c.map(20, 18, ['.gg.', 'gGgg', '.ggo', '..o.'], key(gold='..og.G'))


def night_pie(c):
    """The lid has a moon cut in it, to let the steam out and to say who made it."""
    yy, xx = across(c)
    dish = (((xx - 13.5) / 11.6) ** 2 + ((yy - 14) / 11) ** 2 <= 1) & (yy >= 14) & (yy < 25)
    c.fill(dish, 'slate', np.select([xx < 6, xx < 18], [4, 3], 2)); c.fill(dish & (yy > 22), 'slate', 1)
    crust = ellipse(28, 28, 13.5, 12.6, 12.6, 8)
    c.fill(move(crust, 0, 1) & (yy > 13), 'crown', 1)
    turn = np.arctan2((yy - 12.6) / 8, (xx - 13.5) / 12.6)
    c.fill(crust, 'crown', np.where(np.floor(turn * 10 / np.pi) % 2 == 0, 3, 2))
    lid = ellipse(28, 28, 13.5, 11.8, 10.4, 6)
    lit_dome(c, lid, 13.5, 11.8, 10.4, 6); c.fill(lid & ~move(lid, 0, -1), 'crown', 2)
    moon = ellipse(28, 28, 13, 11.8, 4.6, 4) & ~ellipse(28, 28, 15.4, 10.6, 4, 3.4)
    c.fill(moon, 'ember', 1); c.fill(moon & move(moon, 0, 1), 'ember', 2)
    c.map(19, 13, ['rr', '.r'], key(ember='..r'))


SMALL = {'apple': APPLE, 'bread': BREAD, 'branns_lunch': BRANNS_LUNCH, 'honey_loaf': HONEY_LOAF, 'cheese_wheel': CHEESE_WHEEL,
         'fresh_fish': fresh_fish, 'icefin': icefin, 'bridge_trout': bridge_trout, 'smug_pike': smug_pike, 'moss_eel': MOSS_EEL, 'sunfin': sunfin,
         'dried_meat': DRIED_MEAT, 'hunters_stew': HUNTERS_STEW, 'lamplighters_supper': lamplighters_supper, 'fountain_roast': FOUNTAIN_ROAST, 'city_banquet': CITY_BANQUET,
         'spiced_sausage': SPICED_SAUSAGE, 'festival_pie': FESTIVAL_PIE, 'last_biscuit': LAST_BISCUIT, 'shaft_cheese': SHAFT_CHEESE, 'smugglers_rum': SMUGGLERS_RUM,
         'warm_roll': WARM_ROLL, 'cheese_twist': CHEESE_TWIST, 'apple_turnover': APPLE_TURNOVER, 'night_pie': NIGHT_PIE}
LARGE = {name: globals()[name] for name in SMALL}

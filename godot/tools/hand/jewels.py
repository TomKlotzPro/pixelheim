"""Where the hero lays their jewels at home, and the jewels as they are seen there: a dressing table with an open box, a wider one with a
mirror, a case of glass on carved feet. Every jewel has its own place in each (`beds`: where its foot lies, on the picture), and its own
small drawing, in its metal and its stone, lit by night.

python -B jewels.py [folder]: draws them all again from nothing: jewels.png, jewels_lit.png, jewels.json."""
import colorsys
import sys
from things_shapes import *
from furniture import candle, leg, panel, piece, stand, top, worn

OAK, BOX, VELVET = 'cocoa', 'chestnut', 'underwood'
DATA = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../assets/data/')
ROWS = [row['holds'] for row in json.load(open(DATA + 'jewels.json', encoding='utf-8'))['rows']]
ITEMS = json.load(open(DATA + 'catalog.json', encoding='utf-8'))['items']
RINGS = [i for row in ROWS for i in row if ITEMS[i]['slot'] == 'ring']
NECKS = [i for row in ROWS for i in row if ITEMS[i]['slot'] == 'neck']


def small(rows, shines='', **ramps):
    """One jewel from its rows, an empty pixel all round it. `shines`: the letters that catch the light, the first of them where it glints."""
    rows, letters = rows.split(), key(**ramps)
    wide = max(map(len, rows))
    assert all(len(r) == wide for r in rows), rows
    c = Cel(wide + 2, len(rows) + 2)
    c.map(1, 1, rows, {ch: (v, v) if ch in shines else v for ch, v in letters.items()})
    return c


# the metals, from their dark up; what carries the jewel is a tone or two lower, so that the jewel is what one sees
SILVER, GOLD, IRON, CORD = dict(silver='.utsW'), dict(gilt='.efgG'), dict(iron='.kKJI'), dict(umber='.kl')

# a ring in its slit of velvet, its foot sunk in it
SUNK = {
    'band_of_grit': small('.II. kIJk k..k', 'I', **IRON),
    'ring_of_clarity': small('.wa. uabu u..u', 'wa', ice='..dbaw', **SILVER),
    'quickstep_ring': small('w..w eGge e..e', 'wG', mist='....vw', **GOLD),
    'garnet_ring': small('.Rr. urqu u..u', 'Rr', red='.qrR', **SILVER),
    'sapphire_ring': small('.Bb. ubcu u..u', 'Bb', blue='.cbB', **SILVER),
    'drowned_signet': small('.sM. nMmn n..n', 'Mm', bog='..n.mM', **SILVER),
    'kings_signet': small('gGGg eRRe e..e', 'GR', ember='...R', **GOLD),
    'skaters_ring': small('wwii uiiu u..u', 'wi', ice='...iiw', **SILVER),
    'refill_ring': small('.Tt. utUu u..u', 'Tt', water='..UttT', **SILVER),
    'duelists_ring': small('.gg. gJKf e..e', 'J', jet='.K..J', **GOLD),
    'miras_thimble': small('.Ws. Wsst rrrr', 'W', red='..r', **SILVER),
}
# a necklace on its pin: its chain, then what hangs of it
HUNG = {
    'bone_charm': small('k.k .k. Y.Y YYy Y.y', 'Y', ivory='...yY', **CORD),
    'inkwell_charm': small('k.k .k. .o. aBB BBb', 'aB', oldgold='...o', glacier='.bBa', **CORD),
    'rabbit_foot': small('e.e .f. .Hh HHh Yh.', 'GY', gilt='.ef', hide='...hH', ivory='...Y'),
    'lodestone_charm': small('k.k .k. .Ss SsT RT.', 'R', stone='..Ts.S', madder='...R', **CORD),
    'moon_pendant': small('u.u .u. .WW WW. .WW', 'W', silver='.u..W'),
    'fang_necklace': small('k.k kkk YkY yYy .Y.', 'Y', ivory='...yY', **CORD),
    'wolfstooth_collar': small('o.o ooo .s. .Y. .y.', 'Y', oxblood='..o', silver='...s', ivory='...yY'),
    'hawk_brooch': small('... ..B .Bb Bbb cb.', 'B', oldcopper='...cbB'),
    'owl_brooch': small('... W.W RWR WWs .s.', 'WR', silver='..tsW', red='..R'),
    'lion_brooch': small('... gGg GeG gGg .f.', 'G', **GOLD),
    'gulp_tooth': small('e.e .e. GGg GGg Y.Y', 'G', gilt='.e.gG', ivory='...yY'),
    'ferrymans_coin': small('k.k .k. oOo OWO obo', 'OW', oldgold='...oO', ivory='....W', blue='..b', **CORD),
    'smugglers_compass': small('p.p .p. oWo WRW oWo', 'WR', oldgold='.p.o', ivory='....W', red='..R'),
    'spoon_on_a_string': small('r.r .r. .NN .NN n..', '', red='.r', umber='...nN'),
}


# the same in the case, a little larger: nine necklaces on the velvet's slope, the five dearest each on a bust of its own (ON_BUSTS), and a ring
# on its cone, its stone to the front
BUST = {
    'bone_charm': small('.k.k. .k.k. ..k.. YY.YY yYYYy YY.yz', 'Y', ivory='..zyY', **CORD),
    'inkwell_charm': small('.k.k. .k.k. ..o.. .oOo. aaBBb aBBbb .bbc.', 'aB', oldgold='...oO', glacier='cbBa', **CORD),
    'rabbit_foot': small('.e.f. .e.f. ..gG. ..hHh .hHHg HHHh. YYh..', 'GY', gilt='.efgG', hide='....hH', ivory='...Y'),
    'lodestone_charm': small('.k.k. .k.k. ..k.. ..SSs .SSsT RSsTT RRT..', 'R', stone='..Ts.S', madder='...R', **CORD),
    'moon_pendant': small('.u.u. .u.u. ..u.. ..WW. .WW.. .WWs. ..WWs', 'W', silver='.utsW'),
    'fang_necklace': small('.k.k. .k.k. kkkkk YkYkY yYyYy .yYy. ..Y..', 'Y', ivory='...yY', **CORD),
    'wolfstooth_collar': small('.o.o. oOoOo .oOo. ..s.. ..YY. ..Yy. ..y..', 'YO', oxblood='..oO', silver='...s', ivory='...yY'),
    'hawk_brooch': small('..... ....B ..BBb BBBbc gBbb. .bbc. ...cb', 'Bg', oldcopper='...cbB', gilt='...g'),
    'owl_brooch': small('..... W...s WWsss RWkRs WWsst .Wst. ggggg', 'WR', silver='.ktsW', red='..R', gilt='...g'),
    'lion_brooch': small('..... ..... .gGg. gGGGf GeGef gGeGf gfRfg .gff.', 'G', red='.R', **GOLD),
    'gulp_tooth': small('e...e e...e .e.e. gGGGg GGGgf Ggggf Yy.Yy Y...y', 'GY', gilt='.efgG', ivory='...yY'),
    'ferrymans_coin': small('k...k k...k .k.k. .oOo. oOWOo obbbo .ooo.', 'OW', oldgold='...oO', ivory='....W', blue='..b', **CORD),
    'smugglers_compass': small('p...p p...p .p.p. .oWo. oWWRo oBRWo .oWo.', 'WR', oldgold='.p.o', ivory='....W', red='..R', slate='..B'),
    'spoon_on_a_string': small('r...r r...r .r.r. ..NNN ..NNn .nn.. nn...', 'N', red='..r', umber='...nN'),
}
CONE = {
    'band_of_grit': small('.... IIJJ .JK.', 'I', **IRON),
    'ring_of_clarity': small('.wa. swbt .tu.', 'wa', ice='..dbaw', **SILVER),
    'quickstep_ring': small('w..w GwwG .ge.', 'wG', mist='....vw', **GOLD),
    'garnet_ring': small('.Rr. sRqt .tu.', 'Rr', red='..qrR', **SILVER),
    'sapphire_ring': small('.Bb. sBct .tu.', 'Bb', blue='.cbB', **SILVER),
    'drowned_signet': small('.sM. mMmn .nn.', 'Mm', bog='..n.mM', **SILVER),
    'kings_signet': small('gGGg GRRf .ff.', 'GR', ember='...R', **GOLD),
    'skaters_ring': small('wwii swit .tu.', 'wi', ice='...iiw', **SILVER),
    'refill_ring': small('.Tt. sTUt .tu.', 'Tt', water='..UttT', **SILVER),
    'duelists_ring': small('.gg. GJKf .fe.', 'J', jet='.K..J', **GOLD),
    'miras_thimble': small('.Ws. WWst rrrr', 'W', red='..r', **SILVER),
}


def beds(places):
    """What the game asks: where each jewel's foot lies, moved as `stand` moves the picture."""
    return {i: [x + 2, y + 2] for i, (x, y) in places.items()}


GILT = {q: C('gilt', t) for q, t in zip('6789', (0, 1, 2, 4))}


def velvet(c, m, t=1):
    """A bed of velvet on the mask `m`: dark under its upper edge, its nap lit where it turns up at its foot."""
    c.fill(m, VELVET, t); c.fill(m & ~move(m, 0, 1), VELVET, 0); c.fill(m & ~move(m, 0, -1), VELVET, t + 1)


def box(c, x0, y0, x1, y1):
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    return (xx >= x0) & (xx <= x1) & (yy >= y0) & (yy <= y1)


def rolls(c, x, y, pitch=5):
    """The rings', open before one: two rolls of velvet, six to one and five to the other, each ring's foot in its slit. `x`, `y`: the
    upper left corner. Gives their places."""
    out, wide = {}, 6 * pitch
    for row, (first, many) in enumerate(((0, 6), (6, 5))):
        foot = y + 3 + row * 4
        velvet(c, box(c, x, foot - 3, x + wide - 2, foot))
        for k, ring in enumerate(RINGS[first:first + many]):
            at = x + k * pitch + (0 if many == 6 else pitch // 2)
            c.rect(at, foot, at + 3, foot, C(VELVET, 0))
            out[ring] = (at + 2, foot + 1)
    return out


def hooks(c, x, y, necks, pitch=4):
    """A row of necklaces from the column `x`, each on its brass pin."""
    out = {}
    for k, neck in enumerate(necks):
        c.dot(x + k * pitch, y, C('gilt', 2))
        out[neck] = (x + k * pitch, y)
    return out


def table(c, x0, x1, y, y1, seed, drawers):
    """Its board from the row `y` on, a rail of drawers under it, its feet turned out."""
    c.rect(x0 + 3, y + 3, x1 - 3, y1 - 5, C(OAK, 1))
    for x in (x0 + 2, x1 - 4):
        leg(c, x, y + 3, y1, 3, OAK, 2); c.dot(x - 1 if x < c.w / 2 else x + 3, y1, C(OAK, 2))
    for a, b in drawers:
        panel(c, a, y + 4, b, y1 - 5, OAK, 2); c.dot((a + b) // 2, y1 - 6, C('gilt', 3))
    c.rect(x0 + 5, y1 - 4, x1 - 5, y1 - 4, C(OAK, 0))
    top(c, x0, y - 2, x1, y, seed, 2, OAK, 3)


def jewel_table():
    """Small, and bought second hand: the casket on it stands open all day. Seven necklaces to a row of its lid, the rings before them, a
    candle for the evening."""
    c, yy, xx, cx, y1 = piece(2, 1, 20, 2)
    table(c, 0, c.w - 1, 28, y1, 4, ((7, 17), (20, 30)))
    lid = box(c, 2, 2, 32, 15) & ~((yy < 4) & ((xx < 4) | (xx > 30)) & ((xx + yy < 6) | (32 - xx + yy < 4))) | box(c, 8, 1, 26, 2)
    c.fill(lid, BOX, 2); c.fill(lid & ~move(lid, 1, 1), BOX, 4); c.fill(lid & ~move(lid, -1, 0), BOX, 1)
    velvet(c, box(c, 4, 3, 30, 15) | box(c, 3, 5, 31, 15))
    c.map(16, 1, ['98', '87'], GILT)
    places = {**hooks(c, 5, 4, NECKS[:7]), **hooks(c, 5, 10, NECKS[7:])}
    c.rect(2, 16, 32, 26, C(BOX, 1)); c.rect(2, 16, 2, 26, C(BOX, 3)); c.rect(2, 16, 32, 16, C('gilt', 1)); c.rect(2, 16, 18, 16, C('gilt', 2))    # the casket
    places.update(rolls(c, 3, 17))
    c.rect(2, 25, 32, 26, C(BOX, 2)); c.rect(2, 25, 32, 25, C(BOX, 4)); c.rect(32, 25, 32, 26, C(BOX, 1)); c.rect(16, 25, 18, 26, C('gilt', 2)); c.dot(16, 25, C('gilt', 4))
    c.rect(34, 25, 37, 26, C('gilt', 1)); c.rect(34, 25, 36, 25, C('gilt', 3))
    f = candle(c, 35, 24, 5)
    out, said = stand(c, 2, 1, flame=f)
    return out, dict(said, beds=beds(places))


def jewel_mirror():
    """A mirror between two wings of velvet, and a light on either side of it: whoever sits here sees what they own, and then themselves."""
    c, yy, xx, cx, y1 = piece(3, 1, 20, 2)
    mid = c.w / 2 - .5
    table(c, 0, c.w - 1, 28, y1, 7, ((7, 17), (20, 33), (36, 46)))
    places = {}
    for x0, necks in ((1, NECKS[:7]), (35, NECKS[7:])):
        near = (xx - x0) if x0 < mid else (x0 + 17 - xx)                       # it rises towards the glass
        wing = box(c, x0, 0, x0 + 17, 17) & (yy >= 3.4 - near * .17)
        c.fill(wing, BOX, 2); c.fill(wing & ~move(wing, 0, 1), BOX, 4); c.fill(wing & ~move(wing, 1, 0), BOX, 3); c.fill(wing & ~move(wing, -1, 0), BOX, 1)
        velvet(c, wing & move(wing, 1, 0) & move(wing, -1, 0) & move(wing, 0, 1) & (yy < 17))
        places.update(hooks(c, x0 + 3, 4, necks[:4])); places.update(hooks(c, x0 + 5, 10, necks[4:]))
    frame = ellipse(c.h, c.w, mid, 10, 8.6, 10.4)
    glass = ellipse(c.h, c.w, mid, 10, 6.6, 8.4)
    c.fill(frame, 'gilt', 2); c.fill(frame & ~move(frame, 1, 1), 'gilt', 4); c.fill(frame & ~move(frame, -1, -1), 'gilt', 1)
    c.fill(grow(glass) & ~glass, 'gilt', np.where(xx + yy < mid + 10, 1, 3))
    c.fill(glass, 'slate', 2); lean = xx - mid + (yy - 10) * .8                 # a room, seen from the side: its far wall, and the day across it
    c.fill(glass & (lean < -1), 'slate', 3); c.fill(glass & (lean > -6) & (lean < -3), 'slate', 5); c.fill(glass & (lean > 1) & (lean < 2.4), 'slate', 4); c.fill(glass & ~move(glass, 1, 1), 'slate', 1)
    c.map(int(mid) - 1, 0, ['.98.', '9887'], GILT)
    c.rect(11, 17, 42, 26, C(BOX, 1)); c.rect(11, 17, 11, 26, C(BOX, 3)); c.rect(11, 16, 42, 16, C('gilt', 1)); c.rect(11, 16, 30, 16, C('gilt', 3))      # the tray
    places.update(rolls(c, 12, 17))
    c.rect(41, 17, 42, 24, C(BOX, 2)); c.rect(11, 25, 42, 26, C(BOX, 2)); c.rect(11, 25, 42, 25, C(BOX, 4)); c.rect(42, 25, 42, 26, C(BOX, 1))
    flames = []
    for x in (5, 47):
        c.rect(x - 1, 25, x + 2, 26, C('gilt', 1)); c.rect(x - 1, 25, x + 1, 25, C('gilt', 3))
        flames.append(candle(c, x, 24, 3, x % 4))
    out, said = stand(c, 3, 1, flame=flames[0], flame2=flames[1])
    return out, dict(said, beds=beds(places))


ON_BUSTS = NECKS[-5:]
TORSO = ['...332...', '...321...', '...321...', '..33211..', '.3322111.', '332221111', '332221110', '322221110', '.3222110.', '.3222110.', '..32110..', '...gGf...', '..gGGff..']
CONES = ['.3.', '.3.', '32.', '322', '321', '321', '000']


def jewel_case():
    """Glass on four carved feet, lit from under its own cornice: five busts of black velvet before old silk, a slope for nine more, eleven
    little cones. Nobody was ever told not to touch. They simply don't."""
    c, yy, xx, cx, y1 = piece(4, 1, 30, 1)
    mid, w = c.w / 2 - .5, c.w
    black, green = key(jet='0123', gilt='..fgG'), key(**{VELVET: '01234'})
    inside = box(c, 4, 6, w - 5, 36)
    lamp = np.hypot((xx - mid) / 30, (yy - 5) / 20)                             # the silk, in the lamp's light
    c.fill(inside, 'canvas', np.select([lamp < .5, lamp < .9, lamp < 1.2], [4, 3, 2], 1))
    for x in (9, 13, 14, 50, 51, 56):                                          # the day in the glass
        c.shade(inside & (np.abs(xx + yy - x - 12) < .6) & (yy < 22), 1)
    places = {}
    for k, neck in enumerate(ON_BUSTS):
        x = 10 + k * 12
        c.map(x - 4, 8, TORSO, black)
        places[neck] = (x, 10)
    velvet(c, box(c, 5, 21, w - 6, 28)); velvet(c, box(c, 5, 29, w - 6, 36))
    places.update(hooks(c, 10, 22, NECKS[:-5], 6))
    for k, ring in enumerate(RINGS):
        x = 9 + k * 5
        c.map(x - 1, 30, CONES, green)
        places[ring] = (x + 1, 35)
    c.rect(int(mid) - 2, 6, int(mid) + 3, 6, C('gilt', 3)); c.rect(int(mid) - 1, 7, int(mid) + 2, 7, C('flame', 3)); c.rect(int(mid), 7, int(mid) + 1, 7, C('flame', 4))   # its lamp
    c.glow = np.where(inside, c.c, c.glow)
    for x in (1, w - 4):                                                       # its corners
        for i, t in enumerate((3, 2, 1)):
            c.rect(x + i, 5, x + i, 38, C(OAK, t))
        c.rect(x + 1, 8, x + 1, 35, C('gilt', 2)); c.rect(x + 1, 8, x + 1, 14, C('gilt', 3))
    c.rect(4, 6, 4, 36, C('ice', 2)); c.rect(4, 6, 4, 12, C('ice', 4)); c.rect(w - 5, 6, w - 5, 36, C('ice', 0))
    c.rect(0, 2, w - 1, 5, C(OAK, 2)); c.rect(0, 2, w - 1, 2, C(OAK, 4)); c.rect(0, 5, w - 1, 5, C(OAK, 0)); c.rect(w - 1, 3, w - 1, 5, C(OAK, 1))     # the cornice
    c.rect(1, 4, w - 2, 4, C('gilt', 1))
    for x in range(2, w - 2, 3):
        c.dot(x, 4, C('gilt', 3))
    c.map(int(mid) - 5, 0, ['....9988....', '..99888877..', '.9887777776.'], GILT)
    c.rect(0, 37, w - 1, 40, C(OAK, 2)); c.rect(0, 37, w - 1, 37, C(OAK, 4)); c.rect(1, 39, w - 2, 39, C('gilt', 1)); c.rect(1, 39, 30, 39, C('gilt', 2)); c.rect(0, 40, w - 1, 40, C(OAK, 0))
    worn(c, 1, w - 2, 37, 9, 12)
    for x, flip in ((2, False), (w - 9, True)):                                # a paw under each corner
        c.map(x, 41, ['DDCCB..', 'DCCBB..', '.DCBB..', 'DDCCCB.', 'DCBCBCB'], key(cocoa='ABCDE'), flip)
    c.rect(14, 41, w - 15, 42, C(OAK, 1)); c.map(int(mid) - 4, 41, ['EDDDDDDDCB', '.DCCCCCCB.', '..DC99CB..', '....88....'], {**key(cocoa='ABCDE'), **GILT})
    out, said = stand(c, 4, 1, flame=[int(mid), 7])
    return out, dict(said, beds=beds(places), worn=True)


PIECES = (jewel_table, jewel_mirror, jewel_case)
# a glint, opening: one of them is in the room at a time. And the spots of light the jewels throw round it when a row is whole, each lying
# away from the case (WAYS, a half turn of them), larger the further it fell, white here: the game gives it the colour of its jewel (THROWS)
GLINTS = (['o'], ['.o.', 'oWo', '.o.'], ['..o..', '..W..', 'oWWWo', '..W..', '..o..'])
SPOTS, WAYS = ((4, 1.8), (6, 2.6), (8.5, 3.4)), 8
THROWS = {                                                                     # by its stone, or else by its story: no two alike in a row
    'band_of_grit': ('umbra', 2), 'ring_of_clarity': ('water', 3), 'quickstep_ring': ('gold', 3), 'garnet_ring': ('red', 2), 'sapphire_ring': ('soul', 1),
    'bone_charm': ('flame', 2), 'inkwell_charm': ('blue', 1), 'rabbit_foot': ('grass', 1), 'lodestone_charm': ('flame', 1), 'moon_pendant': ('soul', 2),
    'fang_necklace': ('gold', 4), 'wolfstooth_collar': ('ember', 3), 'hawk_brooch': ('flame', 1), 'owl_brooch': ('umbra', 2), 'lion_brooch': ('gold', 3),
    'refill_ring': ('water', 3), 'skaters_ring': ('soul', 1), 'drowned_signet': ('grass', 1), 'ferrymans_coin': ('gold', 3), 'smugglers_compass': ('red', 2),
    'duelists_ring': ('umbra', 2), 'miras_thimble': ('soul', 2), 'spoon_on_a_string': ('red', 2), 'gulp_tooth': ('gold', 3), 'kings_signet': ('ember', 4),
}


def light(rows):
    c = Cel(len(rows[0]) + 2, len(rows) + 2)
    c.map(1, 1, rows, {'o': (C('hoar', 3), C('hoar', 3)), 'W': (C('hoar', 5), C('hoar', 5))})
    return c


def spot(long, wide, way):
    """A lozenge of light, `long` and `wide` from its middle, turned `way` eighths of a half turn: its heart, and a rim half as bright."""
    half = int(long) + 2
    c = Cel(2 * half + 1, 2 * half + 1)
    yy, xx = np.mgrid[-half:half + 1, -half:half + 1]
    turn = np.pi * way / WAYS
    far = np.abs(xx * np.cos(turn) + yy * np.sin(turn)) / long + np.abs(yy * np.cos(turn) - xx * np.sin(turn)) / wide
    c.fill(far < 1.06, 'slate', 3); c.fill(far < .6, 'hoar', 5)
    return c


def jewel(name, cel, foot):
    """What the game is told of one: where it catches the light, its first bright pixel, and the colour it throws."""
    y, x = np.argwhere(cel.glow >= 0)[0] if (cel.glow >= 0).any() else np.argwhere(cel.a)[0]
    cel.glow = np.where(cel.a, cel.c, cel.glow)                                # their own candle lights them whole
    ramp, tone = THROWS[name]
    return cel, {'foot': foot, 'catches': [int(x), int(y)], 'throws': lamplight(PAINTBOX[ramp][tone])}


def lamplight(paint):
    """A paint as a light: its hue, deeper and at its brightest. Thrown as it is on a warm floor, a paint looks like a scrap of paper."""
    hue, deep, _ = colorsys.rgb_to_hsv(*(int(paint[i:i + 2], 16) / 255 for i in (0, 2, 4)))
    return '%02x%02x%02x' % tuple(round(v * 255) for v in colorsys.hsv_to_rgb(hue, min(deep * 1.35, 1), 1))


def everything():
    out = {}
    for end, rings, necks in (('', SUNK, HUNG), ('_worn', CONE, BUST)):
        out.update({i + end: jewel(i, cel, [cel.w // 2, cel.h - 1]) for i, cel in rings.items()})
        out.update({i + end: jewel(i, cel, [cel.w // 2, 0]) for i, cel in necks.items()})
    out.update({'glint_%d' % (k + 1): (light(rows), {'foot': [len(rows[0]) // 2 + 1, len(rows) // 2 + 1]}) for k, rows in enumerate(GLINTS)})
    for k, (long, wide) in enumerate(SPOTS):
        for way in range(WAYS):
            cel = spot(long, wide, way)
            out['spot_%d_%d' % (k, way)] = cel, {'foot': [cel.w // 2, cel.h // 2]}
    for f in PIECES:
        cel, facts = f()
        out[f.__name__] = cel, dict(facts, far=4, through=True)                # who stands close before it is before it, where it hangs over their floor; behind it they show through
    return out


if __name__ == '__main__':
    assert set(SUNK) == set(CONE) == set(RINGS) and set(HUNG) == set(BUST) == set(NECKS), 'a jewel without its drawing'
    pack('jewels', everything(), sys.argv[1] if len(sys.argv) > 1 else WORLD)

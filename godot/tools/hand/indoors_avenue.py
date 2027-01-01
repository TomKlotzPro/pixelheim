"""Inside the two great houses of the avenue (assets/data/homes_avenue.json): the guildhall, where ten crafts sit on ten chairs of their
own making and walk on ten floors of their own laying, and the playhouse. Each room's shell and what only that room has.

python -B indoors_avenue.py: draws them all again from nothing: indoors_avenue.png, _lit.png and .json."""
import rooms
from furniture import *
from houses_quarter import FAN, TOOLS, WAVE
from masonry import ashlar
from rooms import GLASS_IN, grid_of

DYE = ('madder', 'woad', 'pine')                                              # the three pots the front was painted from, in the front's order


# ---------------------------------------------------------------- the guildhall: its walls, its ten floors

def guild_wall(c):
    """Good lime over green boards, and between the banners the fans of the front, small and gilt: the house has one carver."""
    rooms.lime(c, 5, 20, 811, 4, .8, 0)
    rooms.dado(c, 23, 29, 7, 'pine', 2, (9, 13))
    c.rect(0, 25, c.w - 1, 25, C('gilt', 1))
    rooms.rail(c, 20, 'cocoa', 3); rooms.skirting(c, 'cocoa', 3); rooms.plate(c, 27, 'cocoa', 2)


def laid_by(k, u, v, w, h, g):
    """One craft's floor: which matter and tone each of its `w` x `h` pixels has. Every one of them is right, they each said so."""
    zero = np.zeros_like(u)
    if k == 0:                                                                # the smith's: flags, a rivet at each corner out of habit
        a, b = (u + (v // 22 % 2) * 9) % 19, v % 22
        return ('ash', 2 - (a == 18) - (b == 21) + ((a == 0) & (b < 9)) - (((a == 2) | (a == 16)) & ((b == 2) | (b == 18))))
    if k == 1:                                                                # the tailor's: a twill
        up = np.where(u // 14 % 2 == 0, u % 14, 13 - u % 14)
        row = (v + up) // 6
        return ('chestnut', 2 - ((v + up) % 6 == 5) - ((row * 7 + u // 14 * 3) % 5 == 0) - (u % 14 == 13) * (v % 2))
    if k == 2:                                                                # the cobbler's: woven, like a sole
        a, b = u // 14, v // 11
        over = (a + b) % 2 == 0
        return ('boot', 3 - np.where(over, v % 11 % 4 == 3, u % 14 % 5 == 4) - (v % 11 == 10) - ((u % 14 == 13) & ~over))
    if k == 3:                                                                # the baker's: his oven's bricks
        a, b = (u + (v // 6 % 2) * 7) % 14, v % 6
        pick = ((u + (v // 6 % 2) * 7) // 14 * 5 + v // 6 * 3) % 7
        return ('umber', np.where((a == 13) | (b == 5), 0, np.where(pick == 2, 2, 1)))
    if k == 4:                                                                # the locksmith's: squares, and a key let into each corner
        a, b = u % 28, v % 22
        d = np.minimum(a, 28 - a) / 5 + np.minimum(b, 22 - b) / 4
        return ('oak', np.where(d < 1, 1, 3 - (a == 0) - (b == 0) - ((b % 7 == 6) & ((u // 28 + v // 22) % 2 == 0)) - ((a % 7 == 6) & ((u // 28 + v // 22) % 2 == 1))))
    if k == 5:                                                                # the potter's: tiles, no two fired alike
        a, b = u % 11, v % 11
        pick = (u // 11 * 3 + v // 11 * 5) % 7
        return ('russet', 2 - (a == 10) - (b == 10) - (pick == 3) * (a < 10) * (b < 10))
    if k == 6:                                                                # the farrier's: setts, as in a stable
        a, b = (u + (v // 7 % 2) * 4) % 9, v % 7
        rim = (a == 8) | (b == 6)
        return ('boulder', np.where(rim, 1, 2 + ((b == 0) & (a > 1) & (a < 6)) - ((a == 0) | (a == 7)) * ((b == 0) | (b == 5))))
    if k == 7:                                                                # the fishmonger's: a deck, and it was scrubbed this morning
        a = (u + (v // 9) * 23) % 47
        return ('drift', 2 - (v % 9 == 8) - (a == 0) + ((v % 9 == 0) & (a > 8) & (a < 22)) - ((v % 9 == 2) & ((a == 2) | (a == 45))))
    if k == 8:                                                                # the wheelwright's
        r, t = np.hypot(u - w / 2 + .5, (v - h / 2 + .5)), np.degrees(np.arctan2(v - h / 2 + .5, u - w / 2 + .5)) % 45
        rim = (np.abs(r - 25) < 2.1) | (np.abs(r - 6) < 1.6)
        spoke = (np.minimum(t, 45 - t) * np.radians(1) * r < 1.1) & (r > 6) & (r < 25)
        return ('hide', np.where(rim | spoke, 1, 2 + ((r > 7) & (r < 23)) * (u % 9 != 8) - (v % 8 == 7) * (r > 27)))
    a, b = np.abs((u + v) % 18 - 0), np.abs((u - v) % 18 - 0)                 # the chandler's: lozenges, waxed twice a week
    return ('hide', 3 - (a == 0) - (b == 0) - ((u + v) // 18 + (u - v) // 18) % 2 * 1 + zero)


def guild_floor(c, worn):
    """Ten bays between oak beams, and each craft has laid its own: all of one light, no two of one mind."""
    c.rect(0, 0, c.w - 1, c.h - 1, C('cocoa', 1))
    yy, xx = grid_of(c)
    w, across = (c.w - 24) // 5, (0, 56, c.h - 4)                              # where the beams cross: the middle one under the table's top, not at its feet
    for k in range(10):
        x0, y0 = 4 + k % 5 * (w + 4), across[k // 5] + 4
        h = across[k // 5 + 1] - y0
        m = (xx >= x0) & (xx < x0 + w) & (yy >= y0) & (yy < y0 + h)
        ramp, tone = laid_by(k, xx - x0, yy - y0, w, h, None)
        c.fill(m, ramp, tone)
        c.shade(m & ((yy == y0) | (xx == x0)), -1)
    for k in range(6):                                                        # the beams: lit on one side, pegged where they cross
        x, wide = k * (w + 4), 3 + (c.w - 24) % 5 * (k == 5); c.rect(x, 0, x + wide, c.h - 1, C('cocoa', 2)); c.rect(x, 0, x, c.h - 1, C('cocoa', 3)); c.rect(x + wide, 0, x + wide, c.h - 1, C('cocoa', 0))
    for y in across:
        c.rect(0, y, c.w - 1, y + 3, C('cocoa', 2)); c.rect(0, y, c.w - 1, y, C('cocoa', 3)); c.rect(0, y + 3, c.w - 1, y + 3, C('cocoa', 0))
        for i in range(6):
            x = i * (w + 4); c.rect(x, y, x + 3, y + 3, C('cocoa', 2)); c.rect(x + 1, y + 1, x + 2, y + 2, C('cocoa', 0)); c.dot(x + 1, y + 1, C('gilt', 1))
    c.shade((worn + (noise(c.h, c.w, 23, 104, 2) - .5) * .9 > .9) & (xx % (w + 4) > 3), 1)


# ---------------------------------------------------------------- the ten chairs. Far side: their faces; near side: their backs

def seat_of(ramp, t, up=17, wide=1):
    c, yy, xx, cx, y1 = piece(1, 1, up, wide)
    return c, yy, xx, cx, y1


def legs(c, y0, y1, ramp, t, xs=(4, 14)):
    for x in xs:
        leg(c, x, y0, y1, 2, ramp, t)


def chair_smith():
    """Iron, all of it. It has never creaked; it is cold until about the third item."""
    c, yy, xx, cx, y1 = seat_of(IRON, 3)
    for x, lean in ((4, -1), (14, 1)):                                       # two bars drawn out and curled
        c.rect(x, 6, x + 1, 20, C(IRON, 3)); c.rect(x, 6, x, 20, C(IRON, 4)); c.rect(x + 1, 7, x + 1, 20, C(IRON, 2))
    c.map(1, 3, ['ddd............ddd', 'd.dd..........dd.c', '.d.dd..dddd..dd.c.', '...cddddccccddcc..'], K)
    for x in (7, 9, 11):                                                      # three bars, each with a twist in it
        c.rect(x, 8, x, 14, C(IRON, 3)); c.map(x, 10, ['4', '1', '4'], {q: C(IRON, int(q)) for q in '14'})
    for y in (6, 15):
        c.rect(6, y, 13, y, C(IRON, 3)); c.rect(6, y + 1, 13, y + 1, C(IRON, 1))
    c.rect(3, 19, 16, 22, C(IRON, 3)); c.rect(3, 19, 16, 19, C(IRON, 4)); c.rect(3, 22, 16, 22, C(IRON, 1))
    for x in (4, 9, 15):
        c.dot(x, 20, C('tar', 5))
    legs(c, 23, y1, IRON, 2); c.rect(6, 27, 13, 27, C(IRON, 2))
    return stand(c, 1, 1)


def chair_baker():
    """A sheaf, in pear wood, tied where one leans; and a seat that has risen."""
    c, yy, xx, cx, y1 = seat_of('pale', 2)
    legs(c, 20, y1, 'umber', 2)
    for x, tip, y in ((1, 1, 5), (18, 18, 5), (5, 4, 2), (14, 15, 2)):         # five stalks out of one knot, an ear at the end of each
        rod(c, [(9.5, 14), ((9.5 + tip) / 2, 9.5), (tip, y + 3)], .8, 'pale', 1)
    rod(c, [(9.5, 18), (9.5, 4)], .8, 'pale', 2)
    ear = ['.4.', '43.', '.32', '43.', '.32', '.2.']
    for x, y, flip in ((0, 2, False), (4, 0, False), (8, 0, False), (13, 0, True), (17, 2, True)):
        lay(c, lambda n: n.map(x, y, ear, {q: C('straw', int(q) - 1) for q in '234'}, flip), line=('umber', 1))
    c.map(6, 12, ['.4433.', '.3322.'], {q: C('madder', int(q)) for q in '234'})
    for i in range(3):
        c.line(9 - i, 14, 7 - i * 2, 18, C('pale', 2)); c.line(10 + i, 14, 12 + i * 2, 18, C('pale', 1))
    seat = ellipse(c.h, c.w, 9.5, 20.5, 7.4, 3.4)
    solid(c, seat, 'umber', 3)
    for x in (6, 9, 12):
        c.line(x, 20, x + 2, 18, C('pale', 3)); c.line(x + 1, 21, x + 3, 19, C('umber', 1))
    return stand(c, 1, 1)


def chair_wheel():
    """Half of a wheel. The other half is on a cart, somewhere south of Saltmere."""
    c, yy, xx, cx, y1 = seat_of('oak', 3)
    r = np.hypot(xx - 9.5, yy - 17.5)
    top_ = yy < 18
    c.fill(top_ & (r < 9.2) & (r >= 8), IRON, 3); c.fill(top_ & (r < 9.2) & (r >= 8) & (xx < 8), IRON, 4)
    c.fill(top_ & (r < 8) & (r >= 5.6), 'oak', np.where(xx < 9, 4, 3)); c.fill(top_ & (r < 6.4) & (r >= 5.6), 'oak', 2)
    for a in (22, 56, 90, 124, 158):
        for i in range(2, 7):
            x, y = 9.5 + np.cos(np.radians(a)) * i, 17.5 - np.sin(np.radians(a)) * i
            c.dot(x, y, C('oak', 4)); c.dot(x + 1, y, C('oak', 2))
    c.fill(top_ & (r < 2.8), 'oak', 3); c.fill(top_ & (r < 1.4), IRON, 2)
    top(c, 2, 18, 17, 20, 9, 2, 'oak', 3)
    legs(c, 23, y1, 'oak', 2); c.rect(6, 27, 13, 27, C('oak', 1))
    return stand(c, 1, 1)


def chair_tailor():
    """Deep buttons, and every offcut since the first bolt. The tailor says it's a pattern."""
    c, yy, xx, cx, y1 = seat_of('madder', 2)
    m = (xx >= 3) & (xx <= 16) & (yy >= 4) & (yy <= 19) | ellipse(c.h, c.w, 9.5, 5.5, 6.6, 4) & (yy < 6)
    c.fill(grow(m), OAK, 3); c.fill(grow(m) & (xx > 15), OAK, 1); c.fill(grow(m) & ~move(grow(m), 1, 1), OAK, 4)
    c.fill(m, 'madder', 2)
    for x0, y0, x1, y_, ramp in ((3, 2, 8, 9, 'woad'), (9, 10, 16, 15, 'pine'), (3, 14, 6, 19, 'straw'), (13, 1, 16, 6, 'wine')):
        p = m & (xx >= x0) & (xx <= x1) & (yy >= y0) & (yy <= y_)
        c.fill(p, ramp, 2 if ramp != 'straw' else 1); c.fill(p & ((yy == y_) | (xx == x1)), ramp, 1 if ramp != 'straw' else 0)
    for x, y in ((6, 6), (12, 6), (9, 10), (6, 14), (13, 14)):
        c.dot(x, y, C('gilt', 3)); c.dot(x + 1, y + 1, C('madder', 0))
    c.shade(m & (xx == 3), 1); c.shade(m & (xx >= 15), -1)
    cushion = (xx >= 2) & (xx <= 17) & (yy >= 18) & (yy <= 22) & ~(((xx == 2) | (xx == 17)) & ((yy == 18) | (yy == 22)))
    c.fill(cushion, 'madder', 3); c.fill(cushion & (yy > 20), 'madder', 2); c.fill(cushion & (yy == 22), 'madder', 1)
    for x in range(3, 17, 2):
        c.dot(x, 23, C('gilt', 2)); c.dot(x, 24, C('gilt', 1))
    legs(c, 24, y1, OAK, 2)
    return stand(c, 1, 1)


def chair_cobbler():
    """From behind: a boot's leather laced up the middle, and four feet, in shoes. Brown ones. He only had the three pairs."""
    c, yy, xx, cx, y1 = seat_of('tan', 2)
    c.rect(4, 17, 15, 19, C('tan', 1))
    legs(c, 18, y1 - 3, 'umber', 1)
    m = (xx >= 3) & (xx <= 16) & (yy >= 2) & (yy <= 18) & ~((yy < 4) & ((xx < 5) | (xx > 14)))
    c.fill(m, 'umber', 2); c.fill(m & (xx > 13), 'umber', 1); c.fill(m & ((xx == 3) | (yy == 2)), 'umber', 3)
    for y in range(4, 18, 2):                                                # its stitches
        c.dot(5, y, C('straw', 3)); c.dot(14, y, C('straw', 2))
    for x in range(6, 14, 2):
        c.dot(x, 4, C('straw', 3))
    c.rect(9, 5, 10, 17, C('umber', 0))
    for i, y in enumerate(range(6, 17, 3)):                                   # and its lace
        c.line(7, y, 12, y + 2, C('plaster', 4)); c.line(12, y, 7, y + 2, C('plaster', 3)); c.dot(7, y, C('gilt', 3)); c.dot(12, y, C('gilt', 2))
    c.map(7, 2, ['.w..w.', 'w.ww.w'], {'w': C('plaster', 4)})
    for x in (3, 13):
        c.map(x - 1, y1 - 3, ['.33..', '.332.', '33322', '11111'], {q: C('boot', int(q)) for q in '123'})
    return stand(c, 1, 1)


def chair_locksmith():
    """From behind: a key one could open a mountain with. It is chained to the table, and to itself."""
    c, yy, xx, cx, y1 = seat_of('gilt', 2)
    c.rect(3, 18, 16, 21, C(OAK, 2)); c.rect(3, 18, 16, 18, C(OAK, 4)); c.rect(3, 21, 16, 21, C(OAK, 0)); legs(c, 21, y1, OAK, 2)
    for a, b in ((9.5, 4.2), (5.4, 8), (13.6, 8)):                             # the bow: three rings
        ring = ellipse(c.h, c.w, a, b, 3.6, 3.4) & ~ellipse(c.h, c.w, a, b, 1.7, 1.6)
        solid(c, ring, 'gilt', 2, 1)
    c.rect(8, 10, 11, 12, C('gilt', 3)); c.rect(8, 12, 11, 12, C('gilt', 1))
    c.rect(9, 12, 10, 29, C('gilt', 2)); c.rect(9, 12, 9, 29, C('gilt', 3)); c.rect(11, 23, 14, 25, C('gilt', 2)); c.rect(11, 25, 14, 25, C('gilt', 0)); c.rect(11, 27, 13, 28, C('gilt', 2)); c.rect(12, 23, 12, 24, C('gilt', 0))
    for i, x in enumerate(range(2, 8)):                                       # the chain, over the seat and down
        y = 19 + round(2.2 * np.sin(i / 5 * np.pi))
        c.dot(x, y, C(IRON, 4 if i % 2 else 2)); c.dot(x, y + 1, C(IRON, 1))
    c.map(2, 22, ['.cc.', 'c..b', '9887', '8776', '7k66'], K)
    return stand(c, 1, 1)


def chair_fish():
    """From behind: what is left of a pike, in ash wood gone grey. The fishmonger insisted."""
    c, yy, xx, cx, y1 = seat_of('drift', 3)
    c.rect(3, 19, 16, 21, C('drift', 3)); c.rect(3, 19, 16, 19, C('drift', 5)); c.rect(3, 21, 16, 21, C('drift', 1)); legs(c, 21, y1, 'drift', 2)
    tail = ['55......44', '455....443', '.455..443.', '..445443..', '...4433...', '....43....']
    c.map(5, 1, tail, {q: C('drift', int(q)) for q in '345'})
    c.rect(9, 6, 10, 19, C('drift', 4)); c.rect(10, 7, 10, 19, C('drift', 2)); c.rect(9, 6, 9, 19, C('drift', 5))
    for y, n in ((8, 3), (11, 5), (14, 6), (17, 6)):                           # the ribs, bent as they were
        for i in range(n):
            d = i * i // 9
            c.dot(8 - i, y - d + 1, C('drift', 4)); c.dot(8 - i, y - d + 2, C('drift', 1)); c.dot(11 + i, y - d + 1, C('drift', 3)); c.dot(11 + i, y - d + 2, C('drift', 1))
    return stand(c, 1, 1)


SHOE = ['.5444444.', '544333333', '543...433', '53.....32', '53.....32', '53.....32', '543...332', '.54...32.', '.44...22.']


def chair_farrier():
    """From behind: three shoes off three horses, the luck still in them, all of it upright."""
    c, yy, xx, cx, y1 = seat_of('iron', 3)
    c.rect(3, 19, 16, 21, C('oak', 3)); c.rect(3, 19, 16, 19, C('oak', 4)); c.rect(3, 21, 16, 21, C('oak', 1)); legs(c, 21, y1, 'oak', 2)
    shoe = SHOE[::-1]
    for x, y, by in ((1, 10, 0), (10, 10, -1), (5, 1, 0)):
        n = Cel(c.w, c.h)
        n.map(x, y, shoe, {q: C('tar', int(q) + by) for q in '2345'})
        c.c = np.where(grow(n.a) & ~n.a & c.a, INK, c.c)
        c.put(n, 0, 0)
    for x, y in ((6, 4), (12, 4), (6, 7), (12, 7), (2, 13), (2, 16), (17, 13), (17, 16)):
        c.dot(x, y, C('tar', 1))
    return stand(c, 1, 1)


def chair_potter():
    """Thrown, not built: it stands on its rim, and it rings if one sits down hard. The glaze ran; he left it."""
    c, yy, xx, cx, y1 = piece(1, 1, 3, 1)
    half = 6.2 + 1.9 * np.sin(np.pi * np.clip((yy - 4) / (y1 - 4), 0, 1))
    body = (np.abs(xx - 9.5) < half) & (yy >= 5) & (yy <= y1)
    f = (xx - 9.5) / half
    tone = np.select([f < -.55, f < .1, f < .62], [4, 3, 2], 1)
    c.fill(body, 'copper', np.clip(tone - 1, 1, 3))
    run = 13 + np.round((noise(1, c.w, 3, 5)[0] - .4) * 9).astype(int)
    glaze = body & (yy < run[None, :])
    c.fill(glaze, 'pool', np.clip(tone, 1, 4)); c.fill(glaze & ~move(glaze, 0, -1), 'pool', np.clip(tone - 1, 0, 3)); c.map(4, 9, ['.5', '55', '5.', '5.'], {'5': C('pool', 5)})
    lid = ellipse(c.h, c.w, 9.5, 5, 6.4, 2.8)
    c.fill(lid, 'pool', 4); c.fill(lid & ~move(lid, 0, -1), 'pool', 2); c.fill(ellipse(c.h, c.w, 9.5, 5.2, 3.6, 1.4), 'pool', 3)
    c.fill(body & ~glaze & ((yy == 17) | (yy == 20)), 'copper', np.clip(tone - 2, 0, 2))                                                                            # his fingers, going round
    c.rect(5, y1, 14, y1, C('copper', 1))
    return stand(c, 1, 1)


def chair_chandler(frame):
    """The end of the table, looking down it: the only chair in the hall one can read by. Three winters of tallow have run down its back."""
    c, yy, xx, cx, y1 = piece(1, 1, 24, 1)
    legs(c, 30, y1, 'oak', 2, (3, 13))
    c.rect(4, 35, 13, 35, C('oak', 1))
    top(c, 2, 27, 15, 29, 5, 2, 'oak', 3)
    c.rect(12, 10, 15, 31, C('oak', 3)); c.rect(12, 10, 12, 31, C('oak', 4)); c.rect(15, 10, 15, 31, C('oak', 1)); c.rect(13, 16, 14, 16, C('oak', 1)); c.rect(13, 23, 14, 23, C('oak', 1))
    c.rect(11, 9, 16, 10, C('gilt', 2)); c.rect(11, 9, 15, 9, C('gilt', 3)); c.rect(11, 10, 16, 10, C('gilt', 1))
    c.map(10, 10, ['.cbb.cb', '.cb..cb', '.c....b', '.c....b', '......b'], {'c': C('ivory', 4), 'b': C('ivory', 2)})
    f = candle(c, 12, 8, 4, frame); candle(c, 15, 8, 2, frame + 2)
    return c, f


# ---------------------------------------------------------------- what stands round them

MALLET = ['.4444433.', '455555432', '455555432', '444444321', '.2222211.', '....43...', '....43...', '....43...', '....42...']
HERRING = ['...445..5', '4k55554.4', '445544345', '...33...3']


def guild_table(frame):
    """Nine paces of oak, five planks, and no two crafts agree which is the head. The mallet lies where the peace is kept, in the dent it has made."""
    c, yy, xx, cx, y1 = piece(9, 2, 6)
    c.rect(10, 33, 135, 34, C(OAK, 1)); c.rect(10, 33, 135, 33, C(OAK, 2))
    for x in (6, 69, 132):                                                    # three turned pairs
        for i, (half, t) in enumerate(((3, 2), (3, 2), (2, 2), (2, 3), (3, 3), (3, 2), (2, 2), (3, 2))):
            c.rect(x + 4 - half, 30 + i, x + 4 + half, 30 + i, C(OAK, t)); c.rect(x + 4 - half, 30 + i, x + 5 - half, 30 + i, C(OAK, t + 1)); c.dot(x + 4 + half, 30 + i, C(OAK, 0))
    top(c, 2, 4, 143, 25, 91, 4, 'hide', 3, (8, 13, 17, 21))
    for x, y, n in ((40, 8, 0), (88, 13, 0), (120, 17, 0), (61, 21, 0)):      # where two lengths meet
        c.rect(x, y - 3, x, y, C('hide', 2))
    for x, y in ((31, 16), (97, 9), (111, 20), (52, 9)):                     # rings: each meeting leaves some
        ring = ellipse(c.h, c.w, x, y, 3, 2) & ~ellipse(c.h, c.w, x, y, 2, 1.1)
        c.shade(ring, -1)
    # the minutes, kept as they were spoken; a quill, and the ink that was wanted for longer than one had thought
    lay(c, lambda n: n.map(58, 9, ['.555555.555555.', '54444454444443.', '54333354333343.', '54444454444443.', '54333354333443.', '54444454444443.', '54334454333343.', '54444454444443.', '33333323333332.'], {q: C('ivory', int(q) - 1) for q in '2345'}), line=(OAK, 1))
    lay(c, lambda n: (n.map(75, 11, ['.vv.', 'vuuv', 'vvuu', '.uu.'], K), n.line(78, 11, 83, 5, C('plaster', 4)), n.line(79, 11, 84, 6, C('plaster', 2))), line=(OAK, 1))
    c.shade(ellipse(c.h, c.w, 94, 16.5, 5, 2.4), -1)                          # the dent
    lay(c, lambda n: n.map(88, 8, MALLET, {q: C('hide', int(q)) for q in '12345'}), line=(OAK, 0))
    for i, (x, y) in enumerate(((12, 6), (44, 14), (99, 17), (131, 15))):      # not one of them empty, nor alike
        ramp = ('drift', 'tar', 'copper', 'oldgold')[i]
        lay(c, lambda n: n.map(x, y, ['.wWWw..', 'wWwwW2.', '4333232', '4333212', '1111112', '433222.', '.3322..'], {**{q: C(ramp, int(q)) for q in '1234'}, 'w': C('ivory', 3), 'W': C('ivory', 4)}), line=(OAK, 0))
    lay(c, lambda n: n.map(27, 5, PLATE, K), line=(OAK, 1)); lay(c, lambda n: n.map(26, 6, HERRING, {**{q: C('tar', int(q)) for q in '345'}, 'k': INK}), line=(OAK, 1))
    lay(c, lambda n: n.map(114, 5, LOAF, CRUST), line=(OAK, 1)); c.map(125, 9, ['.2.', '23.'], CRUST)
    for x, y, rows in ((16, 18, ['.4444', '44334', '43444', '44443', '3333.']), (47, 5, ['4444.', '43344', '44434', '.3333'])):       # objections, in writing
        lay(c, lambda n: n.map(x, y, rows, {q: C('ivory', int(q) - 1) for q in '34'}), line=(OAK, 1))
    flames = []
    for x, y, n in ((36, 13, 5), (108, 13, 4)):                               # two branches of brass, three candles on each
        lay(c, lambda o: o.map(x - 5, y - 4, ['7.........7', '87..988..87', '.88.777.77.', '..8887777..', '....987....', '...98776...'], K), line=(OAK, 1))
        flames.append(candle(c, x, y - 5, n, frame)); candle(c, x - 5, y - 5, n - 2, frame + 1); candle(c, x + 5, y - 5, n - 1, frame + 2)
    return c, flames


def lay_fire(c, x, y, frame):
    fire(c, x, y, frame, 1.25, HEARTH)


def guild_hearth(frame):
    """An arch out of the gallery below, brought in where it could be of use. Over it the guild's own arms: ten gold studs in a ring,
    so that nobody is first."""
    c, yy, xx, cx, y1 = piece(4, 1, 44)
    foot = y1
    ashlar(c, 15, 3, 50, 24, 821, 3, 6, 11); c.shade((xx > 45) & (yy < 25), -1); c.shade((xx < 17) & (yy < 25), 1)
    c.rect(12, 1, 53, 4, C(S, 3)); c.rect(12, 1, 53, 1, C(S, 4)); c.rect(12, 4, 53, 4, C(S, 1)); c.shade((yy == 5) & (xx > 14) & (xx < 51), -1)
    r, part = np.hypot(xx - 32.5, (yy - 13.5) * 1.04), ((np.degrees(np.arctan2(yy - 13.5, xx - 32.5)) + 90) % 360 // 36).astype(int)
    for k in range(10):
        m = (r < 9.6) & (part == k)
        ramp, t = (('madder', 2), ('woad', 1), ('pine', 2), ('straw', 1), ('madder', 1))[k % 5]
        c.fill(m, ramp, t)
        a = np.radians(k * 36 - 72)
        c.dot(round(32.5 + np.cos(a) * 6.3), round(13.5 + np.sin(a) * 6.1), C('gilt', 4 if k in (0, 6, 7, 8, 9) else 3))
    rim = (r >= 8.6) & (r < 10.2)
    c.fill(rim, 'gilt', np.where(xx + yy < 44, 3, np.where(xx + yy > 50, 1, 2))); c.fill(r < 2.2, 'gilt', 2); c.dot(32, 13, C('gilt', 4)); c.fill((r >= 10.2) & (r < 11.2) & (xx + yy > 48), S, 1)
    # the jambs and the arch
    ashlar(c, 3, 31, 62, foot, 822, 3, 7, 13); c.shade((xx > 58) & (yy > 30), -1); c.shade((xx == 3) & (yy > 30), 1)
    far, turn = np.hypot(xx - 32.5, yy - 46), np.degrees(np.arctan2(46 - yy, 32.5 - xx))
    ring = (far < 21) & (yy < 46) & (yy > 30) | (np.abs(xx - 32.5) < 21) & (yy >= 46)
    c.fill(ring & (yy < 46), S, 4 - ((turn + 9) // 18 % 2 == 0)); c.shade(ring & (far > 19.6) & (yy < 46), -2)
    mouth = (far < 16.6) & (yy < 46) | (np.abs(xx - 32.5) < 16.6) & (yy >= 46) & (yy < foot - 1)
    c.fill(grow(mouth) & ~mouth & (yy < foot - 1), S, 1); c.fill(mouth, 'ink', 0)
    q = np.hypot((xx - 32.5) / 20, (yy - 56) / 24) + (noise(c.h, c.w, 4, 7) - .5) * .2
    for r, t in ((1.0, 0), (.74, 1), (.5, 2)):
        m = mouth & (q < r)
        c.fill(m, 'ember', t); c.glow = np.where(m, C('ember', t), c.glow)
    brick = mouth & (q < .92) & ((yy % 4 == 1) | ((xx + yy // 4 * 4) % 8 == 0))
    c.c = np.where(brick, shift(c.c, -1), c.c)
    coals(c, 20, 45, foot - 5, foot - 2, frame, 5)
    lay_fire(c, 32, foot - 4, frame)
    lay(c, lambda n: (rod(n, [(20, foot - 5), (43, foot - 3)], 1.4, OAK, 2), rod(n, [(24, foot - 2.5), (41, foot - 6)], 1.2, OAK, 1)), line=(OAK, 0))
    c.rect(43, foot - 4, 44, foot - 3, C('hide', 4)); c.rect(24, foot - 4, 35, foot - 4, C('ember', 4)); c.glow[foot - 4, 24:36] = C('ember', 4)
    for x in (18, 46):                                                       # two irons, their heads two small mallets
        c.rect(x, foot - 11, x + 1, foot - 2, C(IRON, 3)); c.rect(x + 1, foot - 10, x + 1, foot - 2, C(IRON, 1)); c.rect(x - 1, foot - 13, x + 2, foot - 11, C(IRON, 4)); c.rect(x - 1, foot - 11, x + 2, foot - 11, C(IRON, 2))
    c.rect(2, foot - 1, 63, foot, C(S, 3)); c.rect(2, foot - 1, 63, foot - 1, C(S, 4)); c.rect(2, foot, 63, foot, C(S, 1)); worn(c, 2, 63, foot - 1, 8)
    # the mantel: one oak, with the front's fans along it
    c.rect(1, 24, 64, 32, C(OAK, 2)); c.rect(1, 24, 64, 24, C(OAK, 4)); c.rect(1, 25, 64, 25, C(OAK, 3)); c.rect(1, 31, 64, 31, C(OAK, 1)); c.rect(1, 32, 64, 32, C(OAK, 0)); worn(c, 1, 64, 24, 4)
    for k in range(4):
        x = 6 + k * 15 - (k > 1)
        c.rect(x - 2, 26, x + 10, 30, C('madder', 1)); c.map(x, 26, FAN, {'a': C('gilt', 3 - (k > 2)), 'b': C('gilt', 1), 'c': C('madder', 3)})
    c.shade((yy == 33) & ~mouth, -1)
    lay(c, lambda n: n.map(4, 16, JUG, K)); lay(c, lambda n: n.map(53, 18, TANKARD, K))
    f = candle(c, 13, 23, 3, frame)
    return c, f


SQUARE, ROUND, SHIELD, DROP = ['ddddc', 'dckcb', 'dckcb', 'cbbbb'], ['.ddc.', 'dckcb', 'dckcb', '.cbb.'], ['ddddc', 'dckcb', '.ckb.', '..b..'], ['..d..', '.dkc.', 'dckcb', '.cbb.']
LOCKS = [(IRON, SQUARE), ('gilt', ROUND), ('copper', SHIELD), ('tar', SQUARE), ('gilt', DROP), (IRON, ROUND), ('rust', SQUARE), ('silver', SHIELD), ('copper', ROUND), (IRON, DROP)]  # ten makers


def guild_chest():
    """The common chest: ten hasps, ten locks, ten keys. The locksmith has lost his."""
    c, yy, xx, cx, y1 = piece(3, 1, 11)
    x1 = 47
    c.rect(2, 2, x1, 9, C('oak', 3)); strokes(c, 3, 3, x1 - 1, 8, 4, 40, (8, 19), .4); c.rect(2, 2, x1, 2, C('oak', 4)); c.rect(2, 2, 2, 9, C('oak', 4)); c.rect(x1, 3, x1, 9, C('oak', 1)); c.rect(2, 5, x1, 5, C('oak', 2)); worn(c, 2, x1, 2, 8)
    c.rect(2, 9, x1, 9, C('oak', 1)); c.rect(2, 10, x1, 10, INK)
    c.rect(2, 11, x1, y1, C('oak', 3)); strokes(c, 3, 12, x1 - 1, y1 - 1, 5, 44, (8, 18), .3); c.rect(2, y1, x1, y1, C('oak', 0)); c.rect(x1, 11, x1, y1, C('oak', 0)); c.rect(2, 11, 2, y1, C('oak', 4)); c.rect(2, 18, x1, 18, C('oak', 1))
    for x in (2, x1 - 2):                                                     # its corners, ironed
        c.rect(x, 2, x + 2, y1, C(IRON, 3)); c.rect(x, 2, x, y1, C(IRON, 4)); c.rect(x + 2, 3, x + 2, y1, C(IRON, 1))
    for i, (ramp, rows) in enumerate(LOCKS):
        x, y = 7 + i % 5 * 8, 11 + i // 5 * 8
        c.rect(x + 1, 6 if i < 5 else y - 2, x + 3, y, C(IRON, 3)); c.rect(x + 3, 6 if i < 5 else y - 2, x + 3, y, C(IRON, 1))                              # its hasp
        t = {'k': INK, 'b': C(ramp, 1), 'c': C(ramp, 2 + (ramp != IRON)), 'd': C(ramp, 4)}
        lay(c, lambda n: n.map(x, y, rows, t), line=('cocoa', 0))
    return stand(c, 3, 1)


def guild_masterpieces():
    """One from each, the best they ever made, on ten drawers that all stick but one (the carpenter's)."""
    c, yy, xx, cx, y1 = piece(4, 1, 14)
    y = 17                                                                    # what they stand on
    c.rect(3, y + 4, 62, y1 - 2, C('madder', 2)); c.rect(3, y + 4, 3, y1 - 2, C('madder', 3)); c.rect(62, y + 4, 62, y1 - 2, C('madder', 0))
    for i in range(5):
        x = 5 + i * 11 + (i > 2)
        panel(c, x, y + 5, x + 10, y1 - 4, 'madder', 2); c.rect(x + 4, y + 7, x + 6, y + 7, C('gilt', 3)); c.rect(x + 4, y + 8, x + 6, y + 8, C('gilt', 1))
    c.rect(3, y1 - 2, 62, y1 - 1, C('madder', 1)); c.rect(3, y1, 62, y1, C(OAK, 0))
    for x in (3, 32, 59):
        c.rect(x, y1 - 1, x + 3, y1, C(OAK, 2))
    top(c, 2, y, 63, y + 1, 7, 2, OAK, 3)
    def on(x, rows, key_):
        lay(c, lambda n: n.map(x, y - len(rows) + 1, rows, key_), line=('ink', 1))
    oak = {q: C('oak', int(q)) for q in '12345'}
    on(4, ['...444...', '.44.3.33.', '.4.434.3.', '4..434..3', '433343332', '4..434..2', '.4.434.2.', '.44.3.22.', '...332...', '...1.1...'], oak)                    # a wheel for a very small cart
    on(15, ['.99.', '9..8', '9..8', '.88.', '.98.', '.98.', '.98.', '.98.', '.987', '.98.', '.987', '.98.'], K)                                                           # a key nobody has the door for
    on(21, ['.555.', '55444', '54433', '.443.', '.443.', '54433', '44333', '44332', '.332.', '.111.'], {q: C('pool', int(q) - 1) for q in '12345'})                      # a jug
    on(28, ['..pq..', '.qrrp.', 'qrssqp', 'qrsrqp', '1qqqp1', '.1111.'], {**K, 'p': C('umber', 1), 'q': C('umber', 2), 'r': C('umber', 3), 's': C('umber', 4), '1': C(OAK, 2)})   # the spring's loaf
    on(36, ['..d..', '.dcb.', '.dbb.', '..c..', '.dcb.', '.dbb.', '..c..', '.dcb.', '.ddb.', 'dcccb', '.bbb.'], {'b': C('ivory', 1), 'c': C('ivory', 2), 'd': C('ivory', 4)})  # a candle, turned like a stair; it can't be lit
    on(43, ['.9888.', '98..87', '98..87', '98..87', '.8..7.', '1....1', '111111'], {**K, '1': C(OAK, 2)})                                                                  # a golden shoe
    on(51, ['.....5.....', '....554...4', '.5k55544.44', '55555544443', '.4444433.33', '...33.....3', '....1......', '...111.....'], {**{q: C('tar', int(q)) for q in '345'}, 'k': INK, '1': C(OAK, 2)})  # a pike, stuffed; he insisted
    return stand(c, 4, 1)


def guild_screen():
    """Three banners older than the hall, on hinges: what is behind them is nobody's business but the carpenter's."""
    c, yy, xx, cx, y1 = piece(2, 1, 20)
    for i, (x0, x1, ramp, t, lean) in enumerate(((2, 11, 'madder', 2, 2), (12, 21, 'woad', 1, -2), (22, 31, 'pine', 2, 2))):
        for x in range(x0, x1 + 1):                                           # each leaf stands at an angle: its top and foot slope
            k = (x - x0) / (x1 - x0)
            d = round((k if lean > 0 else 1 - k) * 2)
            a, b = 2 + d, y1 - 2 + d
            edge = x in (x0, x1)
            c.rect(x, a, x, b, C(OAK, 3 if x == x0 else 1) if edge else C(ramp, t + (0, 1, 0, -1, 0, 1, 0, -1)[(x - x0 - 1) % 8]))
            c.dot(x, a, C(OAK, 4 if lean > 0 else 3)); c.dot(x, a + 1, C(OAK, 1))
            if not edge:
                c.rect(x, b - 6, x, b - 1, C(OAK, 2)); c.dot(x, b - 6, C('gilt', 2)); c.dot(x, b - 7, C('gilt', 1 if x % 2 else 3)); c.dot(x, b, C(OAK, 0))
                c.dot(x, b - 1, C(OAK, 3 if lean > 0 else 2))
        c.map(x0 + 2, 11, ['..a..', '.a.b.', 'a...b', '.b.b.', '..b..'], {'a': C('gilt', 3), 'b': C('gilt', 1)})                                                # what they were for, nobody can say
    return stand(c, 2, 1)


def guild_minutes(frame):
    """The minutes of one meeting. They begin on the desk, go over its edge, and end on the floor, where they were last seen agreeing."""
    c, yy, xx, cx, y1 = piece(2, 1, 20)
    c.rect(9, 14, 13, y1 - 4, C(OAK, 2)); c.rect(9, 14, 9, y1 - 4, C(OAK, 3)); c.rect(13, 14, 13, y1 - 4, C(OAK, 0))
    c.rect(5, y1 - 4, 18, y1 - 2, C(OAK, 2)); c.rect(5, y1 - 4, 18, y1 - 4, C(OAK, 4)); c.rect(5, y1 - 2, 18, y1 - 2, C(OAK, 0))
    desk = (yy >= 6) & (yy <= 14) & (xx >= 3 - (yy - 6) // 4) & (xx <= 19 + (yy - 6) // 4)
    c.fill(desk, OAK, 3); c.fill(desk & (yy == 6), OAK, 4); c.rect(1, 15, 21, 16, C(OAK, 2)); c.rect(1, 15, 21, 15, C(OAK, 4)); c.rect(1, 16, 21, 16, C(OAK, 0))
    book = (yy >= 5) & (yy <= 13) & (xx >= 4) & (xx <= 18)
    c.fill(book, 'ivory', 3); c.fill(book & (xx == 11), 'ivory', 1); c.fill(book & (yy == 5), 'ivory', 4)
    for y in (7, 9, 11):
        c.rect(5, y, 9, y, C('ivory', 1)); c.rect(13, y, 17 - y % 4 // 2, y, C('ivory', 1))
    sheet = [(12, 14), (13, 18), (13, 24), (14, 29), (18, 32), (24, 32), (29, 33)]                 # the long page
    for i, ((a, b), (d, e)) in enumerate(zip(sheet, sheet[1:])):
        n = max(abs(d - a), abs(e - b), 1) * 2
        for k in range(n + 1):
            x, y = a + (d - a) * k / n, b + (e - b) * k / n
            if i < 4:
                c.rect(round(x), round(y), round(x) + 6, round(y), C('ivory', 4 if i % 2 == 0 else 3)); c.dot(round(x) + 6, round(y), C('ivory', 2))
            else:
                c.rect(round(x), round(y) - 2, round(x), round(y), C('ivory', 3 if i == 5 else 4)); c.dot(round(x), round(y), C('ivory', 2))
    for y in range(17, 28, 2):
        c.rect(14, y, 17, y, C('ivory', 1))
    c.map(28, y1 - 4, ['.44.', '4334', '4244', '.33.'], {q: C('ivory', int(q)) for q in '234'})
    f = candle(c, 3, 5, 5, frame); c.map(1, 6, ['88877'], K)
    return c, f


def guild_eleventh():
    """An eleventh chair, on two trestles, among its shavings: one leg of iron, one turned, one glazed, one in a shoe. There is a hook on it."""
    c, yy, xx, cx, y1 = piece(3, 1, 22)
    for x in (4, 41):                                                         # a joiner's low bench
        leg(c, x, y1 - 10, y1, 4, 'oak', 2)
    c.rect(8, y1 - 4, 40, y1 - 3, C('oak', 2)); c.rect(8, y1 - 4, 40, y1 - 4, C('oak', 3)); c.rect(8, y1 - 2, 40, y1 - 2, C('oak', 0))
    top(c, 2, y1 - 15, 47, y1 - 13, 15, 3, 'oak', 3)
    y = y1 - 14                                                               # what it stands on
    pale = {q: C('pale', int(q)) for q in '01234'}
    c.rect(16, y - 8, 18, y, C(IRON, 3)); c.rect(16, y - 8, 16, y, C(IRON, 4)); c.rect(18, y - 8, 18, y, C(IRON, 1)); c.rect(15, y, 19, y, C(IRON, 2))
    c.map(30, y - 8, ['.32', '343', '443', '.32', '.32', '343', '443', '.32', '332'], {q: C('oak', int(q) + 1) for q in '234'})
    c.rect(21, y - 7, 23, y - 1, C('pool', 3)); c.rect(21, y - 7, 21, y - 1, C('pool', 4)); c.rect(23, y - 7, 23, y - 1, C('pool', 1))
    c.rect(26, y - 7, 27, y - 3, C('umber', 2)); c.map(24, y - 2, ['.333', '3332', '1111'], {q: C('boot', int(q)) for q in '123'})
    y -= 1
    c.rect(15, y - 10, 33, y - 7, C('pale', 3)); c.rect(15, y - 10, 33, y - 10, C('pale', 4)); c.rect(15, y - 7, 33, y - 7, C('pale', 1))
    for x in (17, 30):                                                        # its back: two posts, a rail with a wing carved in it, half done
        c.rect(x, y - 20, x + 1, y - 10, C('pale', 3)); c.rect(x + 1, y - 20, x + 1, y - 10, C('pale', 1))
    c.rect(16, y - 21, 32, y - 17, C('pale', 3)); c.rect(16, y - 21, 32, y - 21, C('pale', 4)); c.rect(16, y - 17, 32, y - 17, C('pale', 1))
    c.map(19, y - 20, ['11..11', '.1111.', '..11..'], pale)                    # a letter's seal, to be gilt
    c.map(32, y - 15, ['99.', '..8', '..8', '.87'], K)                         # the hook
    y += 1
    c.map(37, y - 5, ['..33...', '44443.4', '...4324', '4443213', '2222111'], {q: C('hide', int(q)) for q in '1234'})                                           # a plane
    c.map(5, y - 4, ['..44..', '.4334.', '434434', '344343'], pale); c.map(8, y1 - 4, ['....44...', '..44334..', '.4344344.', '434434434', '344334343'], pale)                 # and what came off it
    return stand(c, 3, 1)


def guild_toolbox():
    """What built half the village: a saw, a square, a string with a weight on it. Something of another colour lies under the plane."""
    c, yy, xx, cx, y1 = piece(2, 1, 6)
    c.map(4, 3, ['.......444......', '.....44...33....', '...33.......32..'], {q: C('hide', int(q)) for q in '234'})      # its handle
    c.map(16, 3, ['33.......', '3432.....', '.3432....', '..34432..', '...34432.', '....34432', '.....3432'], {q: C('tar', int(q) + 1) for q in '234'}); c.map(14, 1, ['.43.', '4.32', '4332', '.32.'], {q: C('hide', int(q)) for q in '234'})   # the saw
    c.rect(5, 6, 6, 12, C('oak', 4)); c.rect(5, 11, 11, 12, C('gilt', 2)); c.rect(5, 11, 11, 11, C('gilt', 3))
    c.map(9, 5, ['..55..', '.5445.', '.44445', '.33344'], {q: C('ivory', int(q) - 1) for q in '345'}); c.rect(10, 7, 13, 7, C('madder', 2))                                                      # a playbill, folded small
    slats(c, 3, 13, 30, y1, 33, 'hide', 2, (7, 11)); c.rect(3, 12, 30, 13, C('hide', 3)); c.rect(3, 12, 30, 12, C('hide', 4)); c.rect(30, 13, 30, y1, C('hide', 0)); c.rect(3, y1, 30, y1, C('hide', 0)); c.rect(3, 14, 30, 14, C('hide', 1))
    for x in (6, 27):
        c.dot(x, 17, C(IRON, 3)); c.dot(x, y1 - 2, C(IRON, 3))
    c.line(24, 12, 24, 17, C('plaster', 4)); c.map(23, 18, ['898', '887', '.7.'], K)
    return stand(c, 2, 1)


def guild_window():
    """Three lights in oak, round-headed; in the middle one a gold stud, that somebody asked to have in lead and glass."""
    c = Cel(26, 34)
    c.rect(1, 4, 24, 20, C(OAK, 3)); c.rect(1, 4, 24, 4, C(OAK, 4)); c.rect(1, 4, 1, 20, C(OAK, 4)); c.rect(24, 5, 24, 20, C(OAK, 1))
    for i, x in enumerate((3, 10, 17)):
        c.rect(x, 7, x + 5, 18, C(OAK, 0)); c.rect(x + 1, 6, x + 4, 6, C(OAK, 0))
        rows = [['.aab..', 'aabbbc', 'awbbcc', 'abbbcd'], ['.aabb.', 'aabbbc', 'aabbcc', 'bbbccd'], ['.abbb.', 'abbbcc', 'bbbccd', 'bbccdd']][i]
        c.map(x, 6, [rows[0].replace('.', '.')] + rows[1:] + ['bbbccd', 'bbccdd', 'bcccdd', 'bccdde', 'cccdde', 'ccddde', 'cdddee', 'cddeee', 'ddeeee'], GLASS_IN)
        for y in (9, 13, 16):
            c.rect(x, y, x + 5, y, C('soot', 2))
        c.rect(x + (2, 3, 3)[i], 7, x + (2, 3, 3)[i], 18, C('soot', 2))
    c.map(11, 10, ['.99.', '9887', '.77.'], K)
    c.rect(0 + 1, 19, 24, 20, C(OAK, 3)); c.rect(1, 19, 24, 19, C(OAK, 4)); c.rect(1, 20, 24, 20, C(OAK, 1))
    return c, {'foot': [13, 33], 'hung': True, 'panes': [3, 6, 20, 13]}


def guild_banner(k):
    """A craft's own: its dye, its tool in gold, its foot cut as it pleased."""
    c = Cel(16, 34)
    yy, xx = grid_of(c)
    ramp = DYE[k % 3]
    foot = [19 - np.abs(xx - 7.5) * .5, 17 + (np.abs(xx - 7.5) > 2) * 1.6, 18.5 + 0 * xx][(k * 2 + k // 5) % 3]
    m = (xx >= 2) & (xx <= 13) & (yy >= 6) & (yy <= foot)
    c.fill(m, ramp, 2); c.fill(m & (xx == 2), ramp, 3); c.fill(m & ((xx == 13) | (xx == 12) & (yy > 9)), ramp, 1); c.fill(m & (yy == 6), ramp, 1)
    c.shade(m & (xx == 4 + k % 3) & (yy > 14), -1)
    c.fill(m & ~move(m, 0, -1), 'gilt', np.where(xx < 9, 3, 1))
    c.map(4, 8, TOOLS[k], {'a': C('gilt', 4), 'b': C('gilt', 2), 'k': C(ramp, 0)})
    c.rect(1, 4, 14, 5, C(IRON, 2)); c.rect(1, 4, 14, 4, C(IRON, 4)); c.dot(1, 4, C('gilt', 3)); c.dot(14, 4, C('gilt', 2)); c.dot(1, 5, C('gilt', 1)); c.dot(14, 5, C('gilt', 1))
    return hang(c, 1)


def guildhall():
    burning = [guild_hearth(i) for i in range(6)]
    laid_ = [guild_table(i) for i in range(4)]
    desk = [guild_minutes(i) for i in range(4)]
    wax = [chair_chandler(i) for i in range(4)]
    out = {'guild_' + f.__name__: f() for f in (chair_smith, chair_baker, chair_wheel, chair_tailor, chair_cobbler, chair_locksmith, chair_fish, chair_farrier, chair_potter)}
    out.update({f.__name__: f() for f in (guild_chest, guild_masterpieces, guild_screen, guild_eleventh, guild_toolbox, guild_window)})
    out.update({'guild_banner_%d' % k: guild_banner(k) for k in range(10)})
    out['guild_hearth'] = stand([c for c, _ in burning], 4, 1, flame=[32, 49], candles=[burning[0][1]], burns='hearth')
    out['guild_table'] = stand([c for c, _ in laid_], 9, 2, flame=laid_[0][1][0], flame2=laid_[0][1][1], fps=6)
    out['guild_minutes'] = stand([c for c, _ in desk], 2, 1, flame=desk[0][1], fps=6)
    out['guild_chair_chandler'] = stand([c for c, _ in wax], 1, 1, flame=wax[0][1], fps=6)
    return out


# ---------------------------------------------------------------- the playhouse: round, so nobody can be sent to sit in a corner

ROUND, EDGE = 72, 112                                                         # its ends' bend, and the row of the picture where the stage stops
CLOTH = 'wine'                                                                # the front's own curtain, cut from the same bolt


def bulge(x):
    """How far the stage comes forward at column `x` of the room: it leans towards whoever is listening."""
    return np.round(6 * np.clip(1 - ((np.asarray(x) - 199.5) / 150) ** 2, 0, 1)).astype(int)


def play_face():
    """The round wall, unrolled: the sky they play under, on boards; and at either side of it a gallery, its posts, its rail and its public, all painted."""
    c = Cel(336, 32)
    yy, xx = grid_of(c)
    y = yy + np.round(1.5 * np.sin(xx / 19) + 1.2 * np.sin(xx / 8 + 1))
    c.fill(yy >= 0, 'woad', np.select([y < 15, y < 21, y < 26], [0, 1, 2], 3))
    for x, y_, wide in ((92, 21, 17), (214, 18, 21), (258, 23, 14)):          # clouds, by somebody who had been told about clouds
        for i, (u, r) in enumerate(((.18, 2.6), (.45, 4), (.76, 3))):
            c.fill((np.hypot(xx - x - u * wide, yy - y_) < r) & (yy <= y_), 'woad', 3); c.fill((np.hypot(xx - x - u * wide, yy - y_) < r) & (yy <= y_ - r + 1.6), 'woad', 4)
        c.rect(x, y_, x + wide - 1, y_, C('woad', 2))
    far, near = 27 - 2.6 * np.sin(xx / 24 + .6) - 1.3 * np.sin(xx / 9), 30 - 2 * np.sin(xx / 15 + 2)
    c.fill(yy >= far, 'pine', 1); c.fill((yy >= far) & (yy < far + 1), 'pine', 2); c.fill(yy >= near, 'pine', 0)
    for x, y_ in ((70, 13), (83, 18), (104, 14), (131, 17), (149, 13), (170, 19), (188, 15), (206, 13), (240, 14), (251, 18), (268, 13)):
        c.dot(x, y_, C('gilt', 3 + (x % 3 == 0)))
    c.shade((xx % 17 == 16) & (yy < 31), -1); c.rect(0, 31, 335, 31, C('cocoa', 0))
    for x0 in (0, 279):                                                       # the gallery
        c.rect(x0, 0, x0 + 56, 31, C('cocoa', 0)); c.rect(x0, 0, x0 + 56, 1, C('cocoa', 2)); c.rect(x0, 2, x0 + 56, 2, C('cocoa', 0))
        for k in range(6):                                                    # its public, in the dark: they never cough
            cx, y_, bonnet = x0 + 5 + k * 9 + (k > 2), 9 + (0, 2, 1, 2, 0, 1)[k], k % 3 == 1
            c.fill(np.hypot(xx - cx, (yy - y_) * .95) < 2.7 + bonnet * .5, 'umber', 1); c.rect(cx - 3, y_ + 4, cx + 3, 18, C('umber', 0)); c.rect(cx - 2, y_ - 2, cx - 1, y_ - 1, C('umber', 2))
        for i in range(57):                                                   # a valance over them, a cloth over their rail
            c.rect(x0 + i, 3, x0 + i, 4 + (i % 19 in range(4, 15)), C(CLOTH, 1 + (i % 6 == 2))); c.dot(x0 + i, 5 + (i % 19 in range(4, 15)), C('gilt', 1))
            c.rect(x0 + i, 20, x0 + i, 27 + (i % 19 in range(3, 16)), C(CLOTH, 2 - (i % 6 > 3) - (i % 6 == 5))); c.dot(x0 + i, 28 + (i % 19 in range(3, 16)), C('gilt', 2))
        c.rect(x0, 17, x0 + 56, 19, C('cocoa', 2)); c.rect(x0, 17, x0 + 56, 17, C('hide', 3)); c.rect(x0, 19, x0 + 56, 19, C('cocoa', 0))
        for x in (x0, x0 + 18, x0 + 37, x0 + 55):
            c.rect(x, 2, x + 1, 31, C('cocoa', 2)); c.rect(x, 2, x, 31, C('cocoa', 3))
    return c


def playhouse_shell():
    """The round room whole, laid out as rooms.shell's are: the wall drawn flat, then bent, column by column."""
    w, h = 25, 13
    c = Cel(w * 16, h * 16 + 16)
    yy, xx = grid_of(c)
    aside = np.maximum(np.maximum(104 - xx, xx - 295), 0)
    ground = np.hypot(aside, yy - 119.5) < ROUND + .4
    face, whole, head = play_face(), ground.copy(), np.zeros(w * 16, int)
    for x in range(32, 368):
        y = head[x] = int(np.nonzero(ground[:, x])[0][0]) if ground[:, x].any() else 120
        c.c[y - 32:y, x] = face.c[:, x - 32]; whole[y - 32:y, x] = True
    front = EDGE - 1 + bulge(xx)
    stage, brow = ground & (yy <= front), ground & (yy > front) & (yy <= front + 12)
    # the pit: boards laid in rings, so that every seat is as good as the next
    r = np.hypot(xx - 199.5, (yy - 30) * 1.25)
    ring = (r // 10).astype(int)
    plank = ((np.arctan2((yy - 30) * 1.25, xx - 199.5) * (ring * 10 + 5) + rng(70).integers(0, 84, 64)[ring]) // 84).astype(int)
    flat = np.abs(xx - 199.5) < np.abs(yy - 30) * 1.25 * 1.25                 # a ring's joint is one pixel thick, whichever way it runs
    joint = np.where(flat, ring != np.roll(ring, 1, 0), ring != np.roll(ring, 1, 1)) | (plank != np.roll(plank, 1, 1)) & (ring == np.roll(ring, 1, 1))
    c.fill(ground, 'cocoa', 2); c.fill(ground & (rng(72).random((64, 64))[ring, plank % 64] < .22), 'umber', 1); c.shade(ground & joint, -1)
    trod = np.maximum(np.clip(1 - np.abs(xx - 199.5) / 52, 0, 1) * (yy > front), 1.1 - np.hypot((xx - 148) / 62, (yy - 137) / 13))
    c.shade(ground & (trod + (noise(c.h, c.w, 11, 71, 4) - .5) * .7 > .6) & ~joint, 1)
    run = (np.abs(xx - 199.5) < 20) & (yy >= 134) & (yy <= 189)               # a runner from the door, worn by three years of late arrivals
    c.fill(run, CLOTH, 1); c.fill(run & (np.abs(xx - 199.5) < 15), CLOTH, 2); c.fill(run & (np.abs(xx - 199.5) < 9) & (noise(c.h, c.w, 9, 73, 6) > .5), CLOTH, 3)
    c.fill(run & (np.abs(np.abs(xx - 199.5) - 16) < .8), 'gilt', np.where(xx < 200, 2, 1)); c.fill(run & ((yy == 136) | (yy == 187)) & (np.abs(xx - 199.5) < 17), 'gilt', 2)
    c.fill((np.abs(xx - 199.5) < 20) & ((yy == 133) | (yy == 190)) & (xx % 2 == 0), 'gilt', 2)
    # the stage: pale boards, scrubbed every night, and lightest where people stand to be looked at
    row = (yy - 48) // 7
    c.fill(stage, 'hide', 3 - (((xx + row * 53) // 71 * 5 + row * 3) % 4 == 0)); c.shade(stage & (((yy - 48) % 7 == 6) | ((xx + row * 53) % 71 == 0)), -1)
    c.shade(stage & (np.hypot((xx - 200) / 96, (yy - 97) / 24) + (noise(c.h, c.w, 13, 75, 5) - .5) * .45 < .85) & ((yy - 48) % 7 < 6), 1)
    c.fill(stage & (np.abs(np.hypot(xx - 199.5, (yy - 95) * 1.6) - 11) < .6) & ((xx + yy) % 5 != 0), 'ivory', 4)                         # a ring in chalk: stand here, die there
    c.shade(stage & (yy < head[xx] + 3), -1); c.shade(stage & ((xx < 95) | (xx > 304)), -1)
    c.fill(brow, 'cocoa', 2 - (xx % 23 == 0) - ((xx // 23 * 3) % 4 == 0)); c.fill(brow & (yy == front + 1), 'hide', 4); c.fill(brow & (yy == front + 2), 'hide', 2); c.fill(brow & (yy == front + 3), 'cocoa', 0)
    c.fill(brow & (yy == front + 5), 'gilt', np.where(xx < 200, 2, 1)); c.fill(brow & (yy == front + 10), 'gilt', 1); c.fill(brow & (yy >= front + 11), 'cocoa', 0); c.shade(ground & (yy > front + 12) & (yy <= front + 15), -1)
    for i in range(4):                                                        # four steps up to it, at one side: whoever has the middle is acting
        y, x0, x1 = EDGE + 5 + i * 4, 113 - i, 158 + i
        c.rect(x0, y - 1, x1, y + 2, C('hide', 3)); c.rect(x0, y - 1, x1, y - 1, C('hide', 4)); c.rect(x0 + 22 - i, y, x1 - 8 + i, y + 1, C('hide', 4)); c.rect(x0, y + 2, x1, y + 2, C('hide', 1)); c.rect(x1, y - 1, x1, y + 2, C('hide', 1))
    c.rect(110, EDGE + 20, 161, EDGE + 21, C('cocoa', 0))
    c.shade(ground & ~stage & ~brow & (yy < head[xx] + 3), -1)
    # its wall's top, eight wide all round
    band, seam = whole.copy(), noise(c.h, c.w, 9, 77)
    for k, t in enumerate((2, 2, 2, 1, 1, 0, 0, 0)):
        wider = grow(band) if k % 3 else grow(band) | move(grow(band), 1, 0) & grow(grow(band))
        edge = wider & ~band & (True if k < 6 else seam > .42 + (k - 6) * .16)
        c.fill(edge, 'cocoa', t + (k == 0) * (seam > .55)); c.shade(edge & (k < 4) & (np.floor(np.degrees(np.arctan2(yy - 104, xx - 199.5)) / 11.5) != np.floor(np.degrees(np.arctan2(yy - 104, xx - 201)) / 11.5)), -1)
        band = wider
    c.put(rooms.threshold('cocoa'), 12 * 16 - 9, (h - 1) * 16 - 1)
    return c, {'foot': [w * 8, h * 16 + 15], 'room': [w, h], 'look': 'playhouse'}


def shell_light(c, x, y, frame, k):
    """One footlight from the pit's side: the back of a gilt shell, and the flame it hides from the stalls."""
    c.map(x + 4, y - 9, [['-.', '+-', '*+', '+~'], ['.-', '-+', '+*', '~+'], ['..', '-.', '*+', '+~'], ['.~', '.-', '+*', '~+']][(frame + k) % 4], FIRE)
    lay(c, lambda n: n.map(x, y - 5, ['..aaaaa..', '.acacaca.', 'acacacaca', 'bcacacacb', '.bbbbbbb.'], {'a': C('gilt', 3), 'b': C('gilt', 1), 'c': C('gilt', 2)}), line=('cocoa', 0))
    return [x + 5, y - 7]


def play_lights(first, n, frame):
    """The footlights over `n` cells of the stage's edge from the cell `first` on, one to a cell."""
    c = Cel(n * 16 + 2, 24)
    points = [shell_light(c, k * 16 + 5, 14 + int(bulge((first + k) * 16 + 8)), frame, first + k * 3) for k in range(n)]
    return c, points


def swags(c, x0, n):
    """`n` swags of the pelmet from column `x0` on, their tails, and the gilt pole they hang from."""
    for s in range(n):
        for i in range(48):
            p = i / 47
            deep = 4 + 10 * np.sin(np.pi * p) ** .8
            for y in range(6, 6 + int(deep)):
                q = (y - 6) / deep
                c.dot(x0 + 48 * s + i, y, C(CLOTH, (3, 2, 1, 2, 3, 2, 1)[int((q * 3.2 + abs(p - .5) * 1.6) * 2) % 7] - (p > .8) * (q > .3)))
            c.dot(x0 + 48 * s + i, 6 + int(deep), C('gilt', 3 if p < .6 else 2)); c.dot(x0 + 48 * s + i, 7 + int(deep), C('gilt', 1 + (i % 2) * 2))
    for x in [x0] + [x0 + 48 * s - 4 for s in range(1, n)] + [x0 + 48 * n - 5]:
        for i in range(5):
            y = 14 + (3, 5, 4, 6, 3)[i]
            c.rect(x + i, 6, x + i, y, C(CLOTH, (3, 1, 2, 1, 2)[i])); c.dot(x + i, y + 1, C('gilt', 3 - (i > 2)))
    x1 = x0 + 48 * n - 1
    c.rect(x0, 3, x1, 6, C('gilt', 2)); c.rect(x0, 3, x1, 3, C('gilt', 4)); c.rect(x0, 6, x1, 6, C('gilt', 0)); c.rect(x0, 5, x1, 5, C('gilt', 1))
    for x in range(x0 + 3, x1, 6):
        c.dot(x, 4, C('gilt', 4)); c.dot(x + 1, 5, C('gilt', 3))


def play_pelmet(right):
    """What the great curtain hangs from, in two halves; the left one has the house's fan, over the middle of the stage: the only thing in it that was paid for.
    It is over the stage, its foot far under it."""
    n = 2 if right else 3
    c = Cel(48 * n + 2, 24)
    swags(c, 1, n)
    if not right:
        yy, xx = grid_of(c)
        x, y = 120.5, 13
        r, a = np.hypot(xx - x, yy - y), np.degrees(np.arctan2(y - yy, xx - x))
        fan = (r < 13.4) & (yy <= y) & (yy > 0)
        c.fill((r < 14.5) & (yy <= y + 1), 'cocoa', 0)
        c.fill(fan, 'gilt', 2); c.fill(fan & (np.floor(a / 15) % 2 == 0) & (r < 12.4), 'gilt', 3); c.fill(fan & (r >= 11.6) & (r < 12.6), CLOTH, 1); c.fill(fan & (r >= 12.6), 'gilt', np.where(xx < x + 2.5, 4, 2)); c.fill(fan & (r < 4.6), CLOTH, 2); c.fill(fan & (r < 2.6), 'gilt', 4)
        c.rect(int(x - 13), y, int(x + 14), y, C('gilt', 3)); c.rect(int(x - 13), y + 1, int(x + 14), y + 1, C('gilt', 1))
    out, facts = stand(c, 3, 1, foot=[121 if right else -23, 104], over=True)
    if right:
        out.c[:, 2] = -1                                                      # no line where it meets the other half
    return out, facts


def play_curtain(right):
    """Half the great curtain, drawn aside and tied. The stars were painted on by hand, and not by the same hand."""
    c = Cel(36, 112)
    out = lambda u: 1 + u if not right else 32 - u
    tie, foot = 66, 101
    for y in range(8, foot):
        inner = 31 - 14 * np.clip((y - 10) / (tie - 10), 0, 1) ** 2.2 if y <= tie else 17 + 9 * ((y - tie) / (foot - tie)) ** .55
        for u in range(int(inner) + 1):
            t = (2, 3, 3, 2, 1, 0)[int(u / inner * 5.2 % 1 * 5.99)] + (u > inner - 5) * (y > tie) - (y < 16) - (y in (tie + 4, tie + 5))
            c.dot(out(u), y, C('gilt', 3 if u > inner - 1 else 1) if u > inner - 2 or y > foot - 3 and (u + y) % 3 else C(CLOTH, max(0, min(3, t))))
        if tie <= y <= tie + 3:
            for u in range(int(inner) + 2):
                c.dot(out(u), y, C('gilt', (4, 3, 2, 0)[y - tie] - (u % 4 == 3) * (y < tie + 3)))
    for u, y in ((8, 26), (19, 33), (11, 47), (23, 21), (6, 58), (14, 82), (21, 92), (7, 90)):
        x = out(u)
        c.dot(x, y, C('gilt', 4)); c.dot(x + 1, y, C('gilt', 2)); c.dot(x, y + 1, C('gilt', 2)); c.dot(x, y - 1, C('gilt', 2)); c.dot(x - 1, y, C('gilt', 2))
    c.map(out(2) if not right else out(6), tie + 4, ['.3.', '343', '.2.', '323', '323', '313', '212'], {q: C('gilt', int(q)) for q in '1234'})
    return stand(c, 2, 1, foot=[17, 101])


def play_wood():
    """The wood, all of it. Three trees sawn out of one board; the birds are on the back."""
    c, yy, xx, cx, y1 = piece(3, 1, 20)
    for x, w, ramp in ((9, 3, 'umber'), (25, 4, 'umber'), (41, 3, 'umber')):
        c.rect(x - w // 2, 16, x - w // 2 + w, y1 - 3, C(ramp, 2)); c.rect(x - w // 2, 16, x - w // 2, y1 - 3, C(ramp, 3)); c.rect(x - w // 2 + w, 16, x - w // 2 + w, y1 - 3, C(ramp, 1))
    for x, y, rx, ry, ramp, bumps in ((10, 13, 8.5, 9, 'pine', 7), (41, 14, 7.6, 8.6, 'pine', 6), (25.5, 11, 10.5, 9.6, 'moss', 9)):
        a = np.arctan2(yy - y, xx - x)
        r = np.hypot((xx - x) / rx, (yy - y) / ry) + .07 * np.abs(np.sin(a * bumps / 2)) - .03
        c.fill(r < 1.08, 'pale', 2); c.fill(r < 1, ramp, 1)
        for k, (dx, dy, s) in enumerate(((-.12, -.14, .8), (-.22, -.28, .52))):   # two flat tones, each cut like the last
            c.fill(np.hypot((xx - x - dx * rx) / rx, (yy - y - dy * ry) / ry) + .07 * np.abs(np.sin(a * bumps / 2 + k)) < s, ramp, 2 + k)
    c.rect(1, y1 - 4, 48, y1, C('moss', 1))
    for x in range(1, 49):
        c.rect(x, y1 - 4 - (0, 1, 2, 1, 0, 2, 3, 1)[x % 8], x, y1 - 3, C('moss', 2 + (x % 8 in (2, 6))))
    c.rect(1, y1, 48, y1, C('pale', 1))
    return stand(c, 3, 1)


def play_tower():
    """A castle, seen from the only side it has. One batten shows, and the window is lit whatever happens in the scene."""
    c, yy, xx, cx, y1 = piece(2, 1, 20)
    c.rect(28, 12, 30, y1, C('pale', 2)); c.rect(28, 12, 28, y1, C('pale', 3)); c.line(25, y1 - 12, 31, y1, C('pale', 1))
    c.rect(5, 9, 26, y1, C('drift', 2)); c.rect(5, 9, 7, y1, C('drift', 3)); c.rect(23, 9, 26, y1, C('drift', 1))
    c.rect(3, 4, 28, 9, C('drift', 2)); c.rect(3, 4, 4, 9, C('drift', 3)); c.rect(26, 4, 28, 9, C('drift', 1)); c.rect(4, 10, 27, 10, C('drift', 0))
    for x in (3, 10, 17, 24):
        c.rect(x, 1, x + 4, 4, C('drift', 3 - (x > 20))); c.rect(x + 4, 1, x + 4, 4, C('drift', 1))
    for x, y in ((9, 14), (19, 13), (10, 23), (20, 27), (8, 30), (18, 20), (12, 6), (21, 7)):
        c.rect(x, y, x + 4, y, C('drift', 1)); c.dot(x, y + 1, C('drift', 1))
    c.rect(13, 14, 18, 20, C('cocoa', 0)); c.rect(14, 13, 17, 13, C('cocoa', 0)); c.rect(14, 14, 17, 20, C('straw', 3)); c.rect(14, 17, 17, 17, C('straw', 1)); c.rect(16, 14, 16, 20, C('straw', 1)); c.rect(13, 21, 18, 21, C('drift', 4))
    c.fill((np.hypot(xx - 15.5, (yy - y1 + 5) * .9) < 5.4) & (yy <= y1), 'cocoa', 0); c.fill((np.hypot(xx - 15.5, (yy - y1 + 5) * .9) < 4) & (yy <= y1), 'umber', 1); c.rect(15, y1 - 8, 15, y1, C('cocoa', 0))
    for i, x in enumerate(range(5, 27)):                                      # painted ivy, to hide a crack in the paint
        if (i * 5) % 7 < 4 and i < 9:
            c.rect(x, y1 - 14 + (i * 3) % 5 + i, x, y1 - 2 - (i % 3), C('moss', 2 - (i % 3 == 0)))
    return stand(c, 2, 1)


def play_sea(frame):
    """All two boards of it. They go opposite ways, which is a storm; the same way, it is only Tuesday."""
    c = Cel(66, 26)
    at = round(3.4 * np.sin(frame / 8 * 2 * np.pi))
    for back in (True, False):
        off, y, by = (at, 1, 0) if back else (-at + 9, 9, 1)
        n = Cel(66, 26)
        for x in range(1, 65):
            for j, line in enumerate(WAVE):
                q = line[(x + off) % 26]
                if q != '.':
                    n.dot(x, y + j, C('plaster', 4) if q == 'w' else C('woad', max(0, {'a': 3, 'b': 2, 'c': 1}[q] - (0 if back else 1) * (q != 'a'))))
            n.rect(x, y + 8, x, 21, C('woad', 1 - by + 0)); n.dot(x, y + 7, C('woad', 1))
            if (x + off) % 26 in (5, 6, 7, 17, 18):
                n.dot(x, y + 11, C('woad', 2 - by))
        c.put(n, 0, 0); c.shade((c.c >= 0) & (np.arange(26)[:, None] == 8 + 21 * (not back)), -1)
    c.rect(1, 20, 64, 22, C('oak', 2)); c.rect(1, 20, 64, 20, C('oak', 4)); c.rect(1, 22, 64, 22, C('oak', 0))                              # the rail it runs in
    for x, y in ((2 + max(0, at), 17), (58 + max(0, -at), 17)):
        c.rect(x, y, x + 4, y + 2, C('oak', 3)); c.rect(x, y, x + 4, y, C('oak', 4))                            # and what one pulls it by
    return c


def play_moon():
    """The moon, in tin, on a rope. It is let down for the love scenes and to be polished."""
    c = Cel(20, 44)
    yy, xx = grid_of(c)
    c.rect(9, 1, 9, 25, C('hide', 3)); c.rect(10, 1, 10, 25, C('hide', 1)); c.rect(8, 23, 11, 24, C('hide', 2))
    moon = (np.hypot(xx - 9, yy - 31) < 7.4) & (np.hypot(xx - 12.4, yy - 29.4) >= 5.8)
    c.fill(moon, 'gilt', 3)
    c.fill(moon & (np.hypot(xx - 9.8, yy - 31.6) >= 6.5), 'gilt', 4); c.fill(moon & (np.hypot(xx - 11.6, yy - 29.8) < 6.8), 'gilt', 2)
    c.glow = np.where(moon, C('gilt', 4), c.glow)
    return stand(c, 1, 0, hung=True, foot=[10, 31], flame=[7, 32], reach=48)


def play_window():
    """The one real window in the painted sky."""
    c = Cel(20, 34)
    c.rect(1, 14, 18, 31, C('oak', 2)); c.rect(1, 14, 18, 14, C('oak', 4)); c.rect(1, 14, 1, 31, C('oak', 3)); c.rect(18, 15, 18, 31, C('oak', 0))
    c.map(3, 16, ['aaabbbabbbcc', 'awabbbabbccc', 'waabbbbbbccd', 'aabbbbbbcccd', 'abbbbcbbccdd', 'abbbccbccddd', 'bbbcccbccdde', 'bbcccdccddde', 'bcccddccddee', 'bccdddcdddee', 'cccdddcddeee', 'ccdddedddeee', 'cdddeeddeeee'], GLASS_IN)
    c.rect(9, 15, 10, 29, C('oak', 3)); c.rect(10, 15, 10, 29, C('oak', 1)); c.rect(3, 22, 16, 22, C('soot', 2)); c.rect(6, 16, 6, 28, C('soot', 2)); c.rect(13, 16, 13, 28, C('soot', 2))
    c.rect(1, 29, 18, 30, C('oak', 3)); c.rect(1, 29, 18, 29, C('oak', 4)); c.rect(1, 31, 18, 31, C('oak', 0))
    low = Cel(20, 36); low.put(c, 0, 2)                                       # its sill is the stage's own floor: they built that up before it
    out, facts = stand(low, 1, 0, hung=True, foot=[10, 33])
    return out, dict(facts, panes=[5, 20, 12, 13])


def bed_act():
    """The bed one dies in, act four: its head cut out of a board and gilt by somebody who had once been told about a king's. Behind, it is battens."""
    c, yy, xx, cx, y1 = piece(1, 2, 17, 2)
    c.rect(18, 9, 20, 26, C('pale', 2)); c.rect(20, 9, 20, 26, C('pale', 1))
    head = (yy >= 2) & (yy <= 26) & (xx >= 1) & (xx <= 19) & ((np.hypot((xx - 10) / 9.4, (yy - 11) / 9.4) < 1) | (yy >= 11))
    inside = ~grow(~head) & ~grow(grow(~head))
    c.fill(head, 'gilt', 2); c.fill(head & ~move(head, 1, 1), 'gilt', 4); c.fill(head & ~move(head, -1, 0), 'gilt', 1); c.fill(inside, 'woad', 1); c.fill(inside & ~move(inside, 1, 1), 'woad', 0)
    c.map(7, 6, ['..4..', '4.3.2', '43332', '33322', '22221'], {q: C('gilt', int(q)) for q in '1234'}); c.dot(5, 14, C('gilt', 3)); c.dot(15, 13, C('gilt', 3)); c.dot(10, 14, C('gilt', 2))
    pillow(c, 4, 19, 17, 24)
    c.rect(3, 25, 18, 27, C('plaster', 4)); c.rect(3, 27, 18, 27, C('plaster', 2)); c.rect(14, 25, 18, 26, C('plaster', 3))
    c.rect(3, 28, 18, y1 - 6, C('woad', 2)); c.rect(3, 28, 5, y1 - 6, C('woad', 3)); c.rect(16, 28, 18, y1 - 6, C('woad', 1)); c.line(8, 30, 9, y1 - 7, C('woad', 1)); c.line(13, 32, 12, y1 - 7, C('woad', 1)); c.line(7, 31, 7, y1 - 8, C('woad', 3))
    for x, y in ((6, 31), (14, 30), (10, 35), (5, 38), (15, 37)):
        c.dot(x, y, C('gilt', 4)); c.dot(x + 1, y, C('gilt', 2))
    c.rect(2, y1 - 6, 19, y1 - 1, C('oak', 2)); c.rect(2, y1 - 6, 19, y1 - 6, C('gilt', 3)); c.rect(2, y1 - 5, 19, y1 - 5, C('gilt', 1)); c.rect(5, y1 - 3, 16, y1 - 2, C('gilt', 2)); c.rect(5, y1 - 2, 16, y1 - 2, C('gilt', 1)); c.rect(2, y1 - 1, 19, y1 - 1, C('oak', 0))
    for x in (2, 18):
        leg(c, x, y1 - 7, y1, 2, 'oak', 2); c.rect(x, y1 - 8, x + 1, y1 - 7, C('gilt', 3))
    return stand(c, 1, 2)


def play_trap():
    """A trapdoor, for goblins, ghosts, and once a tax collector. One of its boards is short; something shines, down there."""
    c = Cel(32, 16)
    c.rect(2, 2, 29, 13, C('cocoa', 0)); slats(c, 3, 3, 28, 12, 91, 'hide', 2, (4, 6)); c.rect(3, 3, 28, 3, C('hide', 4)); c.rect(3, 12, 28, 12, C('hide', 0))
    for x in (6, 23):
        c.rect(x, 3, x + 2, 5, C(IRON, 2)); c.dot(x, 3, C(IRON, 4))
    c.map(20, 8, ['.33.', '3..2', '.21.'], {q: C(IRON, int(q) + 1) for q in '123'})
    c.rect(10, 8, 14, 11, C('ink', 0)); c.map(11, 9, ['43.', '32.'], {q: C('gilt', int(q)) for q in '234'})
    return stand(c, 2, 1, flat=True)


def play_bench(k, cells, left):
    """A bench on its ring round the stage, from behind, no back to it: nobody was meant to lean. What is left there was left at the end of act four."""
    c = Cel(cells * 16 + 2, 34)
    sag = (34, 46)[k > 1]
    at = lambda x: 15 + round(sag * (np.sqrt(1 - ((left + x - 200) / 190) ** 2) - .985))
    end = cells * 16
    for x in (5, end // 2 - 1, end - 7):                                      # its legs, a pair at a time
        y = at(x)
        for i in range(3):
            c.rect(x + i, y + 2, x + i, y + 11, C('oak', 2 - (i == 2) * 2)); c.rect(x + i - 1 + (x > end // 2) * 2, y + 11, x + i - 1 + (x > end // 2) * 2, y + 12, C('oak', 1 - (i == 2)))
    for x in range(1, end + 1):
        y = at(x)
        c.rect(x, y - 6, x, y - 1, C('oak', 3 - ((x * 5 + k * 17) % 37 < 3))); c.dot(x, y - 6, C('oak', 2)); c.dot(x, y - 3, C('oak', 2 if (x + k * 9) % 44 > 5 else 3))                                         # two planks
        c.dot(x, y, C('oak', 4)); c.rect(x, y + 1, x, y + 3, C('oak', 2)); c.dot(x, y + 4, C('oak', 0))
        if (x * 7 + k * 31) % 41 < 9:                                         # polished, by people getting up
            c.dot(x, y - 1, C('oak', 4))
        for a, b, ramp in (((5, 25, CLOTH), (31, 49, 'woad')), ((15, 33, 'pine'), (39, 59, CLOTH)), ((30, 50, CLOTH), (56, 75, 'pine')), ((6, 26, 'woad'), (32, 50, CLOTH)))[k]:   # cushions
            if a <= x <= b:
                c.rect(x, y - 7 + (x in (a, b)), x, y, C(ramp, 2 + (x < a + 6) - (x > b - 3))); c.rect(x, y + 1, x, y + 1, C(ramp, 0)); c.dot(x, y, C(ramp, 1))
    if k == 0:                                                                # a shawl, over the end of it
        for i in range(11):
            y = at(52 + i); c.rect(52 + i, y - 6, 52 + i, y + 5 + (0, 1, 2, 3, 3, 4, 3, 3, 2, 1, 0)[i], C('straw', (3, 2, 2, 1, 2, 3, 2, 1, 2, 2, 1)[i])); c.dot(52 + i, y + 3, C('madder', 2))
    if k == 1:                                                                # the programme: one sheet, folded, mostly his name
        lay(c, lambda n: n.map(4, at(8) - 6, ['.4444...', '4434443.', '43344433', '.3344332', '...33222'], {q: C('ivory', int(q)) for q in '234'}), line=('cocoa', 0))
    if k == 2:                                                                # half an apple
        lay(c, lambda n: n.map(14, at(16) - 6, ['..u..', '.343.', '34443', '.232.'], {'u': C('umber', 1), '2': C('madder', 1), '3': C('madder', 3), '4': C('ivory', 4)}), line=('cocoa', 0))
    if k == 3:                                                                # a hat nobody has come back for
        lay(c, lambda n: n.map(58, at(62) - 8, ['...3332...', '..433321..', '..mmmmmm..', '4333333221', '.22222211.'], {**{q: C('moss', int(q)) for q in '1234'}, 'm': C('gilt', 2)}), line=('cocoa', 0))
    return stand(c, cells, 1, foot=[cells * 8 + 1, 30])


def play_royal():
    """The royal box: a chair, on two boxes. It is dusted every evening, in case."""
    c, yy, xx, cx, y1 = piece(2, 1, 24)
    for x0, x1, seed in ((1, 15, 95), (18, 32, 96)):                          # two boxes that came with fish in them
        slats(c, x0, y1 - 13, x1, y1, seed, 'hide', 2, (4, 5)); c.rect(x0, y1 - 13, x1, y1 - 13, C('hide', 4)); c.rect(x0, y1 - 5, x1, y1 - 4, C('hide', 3)); c.rect(x0, y1 - 3, x1, y1 - 3, C('hide', 0)); c.rect(x1, y1 - 13, x1, y1, C('hide', 0)); c.rect(x0, y1, x1, y1, C('hide', 0))
    for x in range(1, 33):                                                    # the best cloth, over what it stands on
        y = y1 - 13 + (0, 1, 2, 2, 1, 0, 0, 1)[x % 8]
        c.rect(x, y1 - 18, x, y, C(CLOTH, (3, 2, 2, 1)[x // 2 % 4])); c.rect(x, y1 - 18, x, y1 - 16, C(CLOTH, 3)); c.dot(x, y, C('gilt', 3 - (x > 20)))
    for x, y0 in ((7, 3), (8, 2), (9, 2), (10, 3)):                           # the chair, side on, towards the stage
        c.rect(x, y0, x, y1 - 16, C('gilt', (4, 3, 2, 1)[x - 7]))
    c.map(6, 0, ['..44..', '.4332.', '.3221.'], {q: C('gilt', int(q)) for q in '1234'})
    c.rect(11, 6, 12, 17, C(CLOTH, 2)); c.rect(12, 6, 12, 17, C(CLOTH, 1)); c.dot(11, 8, C('gilt', 3)); c.dot(11, 12, C('gilt', 3)); c.dot(11, 16, C('gilt', 3))
    c.rect(11, 18, 25, 20, C(CLOTH, 3)); c.rect(11, 20, 25, 20, C(CLOTH, 1)); c.rect(12, 18, 22, 18, C(CLOTH, 4)); c.rect(9, 21, 26, 22, C('gilt', 2)); c.rect(9, 21, 26, 21, C('gilt', 3)); c.rect(26, 21, 26, 22, C('gilt', 1))
    c.rect(24, 23, 25, y1 - 16, C('gilt', 2)); c.rect(25, 23, 25, y1 - 16, C('gilt', 1))
    c.rect(12, 12, 25, 13, C('gilt', 3)); c.rect(12, 13, 25, 13, C('gilt', 1)); c.rect(24, 13, 25, 18, C('gilt', 2)); c.dot(25, 12, C('gilt', 4)); c.dot(26, 12, C('gilt', 2))
    return stand(c, 2, 1)


def play_rail():
    """Every costume of the play, on one rail: the courier, the king, five hundred goblins (one, turned round between scenes), and the weather."""
    c, yy, xx, cx, y1 = piece(2, 1, 28)
    c.rect(3, 13, 30, 14, C('cocoa', 0))
    for x in (2, 30):
        leg(c, x, 7, y1, 2, 'oak', 2)
    c.rect(1, 6, 32, 7, C('oak', 3)); c.rect(1, 6, 32, 6, C('oak', 4)); c.rect(4, y1 - 3, 29, y1 - 2, C('oak', 1))
    for i, (x, w, long, ramp, t) in enumerate(((3, 6, 24, 'madder', 2), (9, 6, 19, 'moss', 2), (14, 7, 26, 'woad', 1), (21, 5, 22, 'straw', 1), (25, 6, 25, 'ash', 1))):
        for j in range(w):
            hem = 9 + long + ((0, 2, 1, 3, 0, 2, 1)[j] if i == 1 else (j % 3 == 1))
            c.rect(x + j, 9 + (j in (0, w - 1)), x + j, hem, C(ramp, max(0, t + (1, 1, 0, -1, 0, 0, -1)[j] - (j == w - 1)))); c.dot(x + j, hem, C(ramp, 0))
        c.map(x + w // 2 - 1, 7, ['.3', '32'], {q: C(IRON, int(q)) for q in '23'})
    c.line(4, 11, 8, 22, C('hide', 3)); c.map(5, 22, ['4443', '4342', '3332'], {q: C('hide', int(q)) for q in '234'})                      # a bag, sewn on
    c.rect(14, 10, 20, 12, C('ivory', 4)); c.dot(15, 11, INK); c.dot(18, 12, INK); c.dot(20, 11, C('ivory', 2)); c.rect(17, 13, 17, 34, C('gilt', 2))
    for y in (16, 22, 28):                                                    # rain, in silver thread
        c.map(26, y, ['3..', '.3.', '..2'], {q: C('silver', int(q)) for q in '23'})
    c.map(5, 1, ['4.4.4', '43433', '43332', '32221'], {q: C('gilt', int(q)) for q in '1234'})                                               # two crowns' worth of paper
    lay(c, lambda n: n.map(21, 0, ['..333..', '.34332.', '3433321', '3333221', '3.2.2.1'], {q: C('tar', int(q) + 1) for q in '1234'}), line=('cocoa', 0))
    for x, ramp in ((5, 'boot'), (12, 'boot'), (24, 'tar')):
        lay(c, lambda n: n.map(x, y1 - 4, ['32...', '32...', '3332.', '22211'], {q: C(ramp, int(q)) for q in '123'}), line=('cocoa', 0))
    return stand(c, 2, 1)


def play_storm():
    """The thunder: a sheet of copper on two cords, and a handle to shake it by. It has buckled where he takes hold of it, in the second act."""
    c, yy, xx, cx, y1 = piece(2, 1, 28)
    for x in (2, 29):
        leg(c, x, 3, y1 - 2, 3, 'oak', 2); c.rect(x - 1, y1 - 2, x + 4, y1, C('oak', 2)); c.rect(x - 1, y1 - 2, x + 4, y1 - 2, C('oak', 3)); c.rect(x - 1, y1, x + 4, y1, C('oak', 0))
    c.rect(1, 2, 32, 4, C('oak', 3)); c.rect(1, 2, 32, 2, C('oak', 4)); c.rect(1, 4, 32, 4, C('oak', 1))
    for x in (9, 23):
        c.rect(x, 5, x, 8, C('hide', 3))
    bend = np.round(1.6 * np.sin((yy - 8) / 5.5) * np.clip((yy - 12) / 14, 0, 1)).astype(int)
    u = xx - 7 - bend
    sheet = (u >= 0) & (u <= 19) & (yy >= 8) & (yy <= 33) & ~((u > 14) & (yy > 47 - u))
    c.fill(sheet, 'copper', np.array([4, 3, 3, 2, 2, 1, 1, 2, 3, 4, 4, 3, 2, 2, 1, 1, 1, 2, 2, 1])[np.clip(u + ((yy > 20) * 2), 0, 19)])
    c.fill(sheet & (yy == 8), 'copper', 4); c.fill(sheet & (yy == 33), 'copper', 0); c.fill(sheet & (yy > 45 - u) & (u > 13), 'copper', 4)
    c.rect(8, 34, 21, 35, C('oak', 3)); c.rect(8, 34, 21, 34, C('oak', 4)); c.rect(8, 35, 21, 35, C('oak', 1))
    return stand(c, 2, 1)


def play_paint(frame):
    """Where he is made young, old, and king. The glass has a crack; he acts round it."""
    c, yy, xx, cx, y1 = piece(2, 1, 18)
    glass = ellipse(c.h, c.w, 16.5, 9, 7.4, 8.4)
    c.fill(ellipse(c.h, c.w, 16.5, 9, 9.4, 10), 'gilt', np.where(xx + yy < 24, 3, 1)); c.fill(ellipse(c.h, c.w, 16.5, 9, 8.6, 9.2), 'gilt', 2)
    c.fill(glass, 'mist', np.where(xx - yy * .6 < 8, 3, 2)); c.fill(glass & (np.abs(xx - yy * -.7 - 19) < 1.6), 'mist', 4); c.line(19, 1, 21, 7, C('ink', 1)); c.line(21, 7, 19, 11, C('ink', 1))
    top(c, 1, 19, 32, 22, 97, 2, 'oak', 3); c.rect(3, 25, 30, y1 - 4, C('oak', 2)); c.rect(3, 25, 30, 25, C('oak', 0)); c.rect(4, 26, 15, 29, C('oak', 3)); c.rect(18, 26, 29, 29, C('oak', 3)); c.rect(4, 29, 29, 29, C('oak', 1)); c.dot(9, 27, C('gilt', 3)); c.dot(23, 27, C('gilt', 3))
    leg(c, 2, 24, y1, 3, 'oak', 2); leg(c, 28, 24, y1, 3, 'oak', 2)
    for x, ramp, t in ((8, 'madder', 3), (12, 'ivory', 4), (19, 'straw', 3)):
        c.rect(x, 19, x + 2, 20, C('drift', 3)); c.rect(x, 18, x + 2, 18, C(ramp, t)); c.dot(x + 2, 20, C('drift', 1))
    c.map(23, 17, ['..4', '.33', '22.'], {q: C('hide', int(q)) for q in '234'})
    a, b = candle(c, 4, 20, 6, frame), candle(c, 28, 20, 4, frame + 2)
    return c, [a, b]


def play_script(frame):
    """The play. It has been corrected so often that it lies open by itself, and only at one page."""
    c, yy, xx, cx, y1 = piece(1, 1, 12, 1)
    c.rect(9, 14, 11, y1 - 2, C('oak', 2)); c.rect(9, 14, 9, y1 - 2, C('oak', 3)); c.rect(5, y1 - 2, 15, y1, C('oak', 2)); c.rect(5, y1 - 2, 15, y1 - 2, C('oak', 4)); c.rect(5, y1, 15, y1, C('oak', 0))
    c.rect(1, 6, 18, 14, C('oak', 3)); c.rect(1, 6, 18, 6, C('oak', 1)); c.rect(1, 14, 18, 15, C('oak', 1)); c.rect(1, 14, 18, 14, C('oak', 4))
    c.rect(2, 6, 9, 12, C('ivory', 4)); c.rect(10, 6, 17, 12, C('ivory', 3)); c.rect(9, 6, 9, 12, C('ivory', 2)); c.rect(2, 13, 17, 13, C('ivory', 1))
    for y in (8, 10):
        c.rect(3, y, 7, y, C('ivory', 1)); c.rect(11, y, 16, y, C('ivory', 1))
    c.line(10, 7, 16, 11, C('soot', 1)); c.line(10, 8, 15, 12, C('soot', 1))  # one line of it is out
    return c, candle(c, 17, 6, 3, frame)


def playhouse():
    glass, desk = [play_paint(i) for i in range(4)], [play_script(i) for i in range(4)]
    out = {f.__name__: f() for f in (play_wood, play_tower, play_moon, play_window, play_trap, play_royal, play_rail, play_storm)}
    out['bed_act'], out['covers_act'] = bed_act(), bedclothes(bed_act, 5, 20, 28, 43, ('plaster', 4))
    for side, right in (('left', False), ('right', True)):
        out['play_curtain_' + side], out['play_pelmet_' + side] = play_curtain(right), play_pelmet(right)
    for k in range(4):
        lit = [play_lights(10 + k * 2, 2, i) for i in range(4)]
        out['play_lights_%d' % k] = stand([c for c, _ in lit], 2, 1, foot=[17, 17], flame=lit[0][1][0], flame2=lit[0][1][1], reach=60, fps=6)
    for name, (k, cells, left) in {'play_bench_a': (0, 4, 112), 'play_bench_b': (1, 4, 224), 'play_bench_c': (2, 5, 96), 'play_bench_d': (3, 5, 224)}.items():
        out[name] = play_bench(k, cells, left)
    out['play_sea'] = stand([play_sea(i) for i in range(8)], 4, 1, fps=3)
    out['play_paint'] = stand([c for c, _ in glass], 2, 1, flame=glass[0][1][0], flame2=glass[0][1][1], fps=6)
    out['play_script'] = stand([c for c, _ in desk], 1, 1, flame=desk[0][1], fps=6)
    return out


LOOKS = {'guildhall': (guild_wall, guild_floor, 'cocoa')}
SHELLS = {  # look, the room's cells, its fires (px from the inner wall's left end), the cells feet go to, the door's column
    'guildhall': ('guildhall', 25, 13, [168], [(12, 8), (5, 5), (19, 4), (5, 8)], 12),
}


def everything():
    rooms.LOOKS.update(LOOKS)
    rooms.SHELLS.update(SHELLS)
    return {**{name: rooms.shell(name) for name in SHELLS}, **guildhall(), 'playhouse': playhouse_shell(), **playhouse()}


if __name__ == '__main__':
    pack('indoors_avenue', everything())

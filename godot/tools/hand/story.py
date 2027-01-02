"""What a scene of the story lays down for the time it is told (cutscene.gd's "prop"): Fafnyr's collar, off him, the scale he leaves, and the lamp Morvax counts; the five keepsakes, which stay at the feet of the square's lanterns (LampArt.five); the beam that fell across Bram (Npc._pin); and Maren's hearthstone, with what lay under it."""
import sys
from things_shapes import *
from things import cobble_foot, crook
from ruins import fallen

IRONS = key(iron='abcdef')
SEAL = key(blackiron='.2.35', ember='..e..o')


def collar_open():
    """The collar as it fell from his neck: a hoop on the ground, open at the front, the seal hanging from one end and the chain from the other."""
    c, yy, xx = canvas(56, 28)
    rim = ellipse(c.h, c.w, 24, 9, 15, 6) & (yy > 3)
    band = np.zeros_like(rim)
    for i in range(6):
        band |= move(rim, 0, i)
    inside = ellipse(c.h, c.w, 24, 9.5, 12.6, 4.2)
    gap = (yy > 12) & (xx > 21 + (yy - 12) * .4) & (xx < 31 + (yy - 12) * .4)
    far, near = rim & ~inside & (yy <= 9), band & ~rim & (yy > 9) & ~gap
    c.fill(inside & move(rim & ~inside, 0, 3) & (yy < 9), 'iron', 1)
    c.fill(rim & ~inside & ~(gap & (yy > 12)), 'iron', np.where(xx + yy < 33, 4, 3))
    c.fill(near, 'iron', np.select([xx < 14, xx < 21, xx > 34], [3, 2, 1], 2))
    c.fill(near & ~move(near, 0, -1), 'iron', 0)
    c.fill(far & (yy < 5) & (xx > 14) & (xx < 21), 'iron', 5)
    for x, y in ((11, 13), (16, 16), (37, 13)):
        c.dot(x, y, C('iron', 5)); c.dot(x + 1, y + 1, C('iron', 0))
    ink(c)
    lay(c, lambda n: n.map(18, 14, ['.555.', '53o33', '53e32', '3oe22', '.e22.'], SEAL))
    for x, y in ((35, 16), (40, 18), (45, 17)):
        lay(c, lambda n: n.map(x, y, ['.edc.', 'e..cb', 'd..bb', '.cbb.'], IRONS))
    return done(c, 24)


def scale_warm():
    """One of his, as long as a forearm, and the warmth still in it."""
    c, yy, xx = canvas(17, 19)
    c.map(3, 2, '''
....rr.....
...rRRr....
..rRRQQq...
.rRRRQQQq..
.RRoRQQqq..
rRooyRQqqp.
rRoyYyRqqp.
RRoyWyoqqp.
.RoyyyoqpP.
.RRoyoqqpP.
..RRoRqpP..
...RRqqP...
....RpP....'''.split(), {**key(oxblood='Ppq.QR', ember='.....o', flame='..yYW'), 'r': C('oxblood', 5)})
    ink(c)
    warm = np.isin(c.c, [C('ember', 5), C('flame', 2), C('flame', 3), C('flame', 4)])
    c.glow = np.where(warm, c.c, c.glow)
    return done(c, 8)


def scale_sunk(frame):
    """The same one on the floor of the square's basin, left of the water that falls: its colours drowned, the warmth still along its ridge, and every
    few seconds the light goes over it. It lies in the fountain's own pixels (things_yard.fountain): the two stand on one foot."""
    c, yy, xx = canvas(72, 88)
    c.map(19, 46, '''
.....ooo.
...ooRRQo
..oRRQYQo
.oRQQYQPo
oRQQYQPPo
oQPYPPPo.
oQYPPoo..
.ooo.....'''.split(), key(oxblood='.pPQRY', water='.o'))
    c.c = np.where((c.c == C('water', 1)) & ((xx - 35) ** 2 / 17 ** 2 + (yy - 50) ** 2 / 100 >= .94), -1, c.c)   # its shadow stays in the water
    ridge, body = c.c == C('oxblood', 5), np.isin(c.c, [C('oxblood', t) for t in range(1, 6)])
    c.glow = np.where(ridge, C('ember', 4), np.where(c.c == C('oxblood', 4), C('ember', 2), c.glow))
    k = frame % 12 // 2
    over = (yy == (47, 48, 49, 50, 51, 52)[k]) & (xx > 20 + k % 3) & (xx < 23 + k % 3) & body                                    # a ripple crosses it
    c.fill(over, 'water', 3); c.glow[over] = -1
    for lag, tone in ((0, 4), (1, 3)):
        m = body & (xx - 19 + (yy - 46) == 3 + (frame - lag) * 2) & (yy < 51)
        c.fill(m, 'flame', tone); c.glow = np.where(m, C('flame', tone), c.glow)
    return c


def tams_ladle():
    """Black iron, its handle wrapped in sailcloth: stood on its bowl."""
    c, yy, xx = canvas(15, 18)
    c.map(2, 2, '''
.......dd..
......d..d.
......c....
.....vw....
.....uv....
....vw.....
....uv.....
....vw.....
....c......
...cc......
.eedc......
edccbb.....
dccbba.....
.cbba......'''.split(), key(blackiron='abcde', canvas='...uvw'))
    ink(c)
    return done(c, 5)


def lianes_lantern():
    """A brass storm-lantern, stars etched in its glass."""
    c, yy, xx = canvas(14, 17)
    c.map(2, 2, '''
...cc...
..c..b..
..c..b..
...dc...
..edcb..
.eddccb.
..gGhg..
..hggG..
..gGhg..
.eddccb.
.dccbba.'''.split(), key(gold='abcde.', blue='gG..h'))
    ink(c)
    return done(c, 6)


def oskars_shield():
    """Rimmed in bronze, dented and polished, stood on its edge."""
    c, yy, xx = canvas(17, 16)
    c.map(2, 2, '''
...eeedd...
.eeSSSRdc..
.eSSSRRRdc.
eSSSedRRRc.
eSSedcbRRc.
eSRRcbRQRb.
dRRRRRQQRb.
.dRRRRRRb..
.ccRRRRcb..
...cbbbb...'''.split(), key(copper='.abcde', iron='..QRS'))
    ink(c)
    return done(c, 7)


def marens_promise():
    """The brooch with their five marks, on the cloth she kept it in."""
    c, yy, xx = canvas(19, 13)
    c.map(2, 2, '''
..mmmmmmmmmm..
.mmmmedcbmmml.
.mmmedadbbmml.
mmmmdadabbmmll
mmmmcdadbbmmll
mmmmmcbbbmmmll
lllllllllllllk
.kkkkkkkkkkkk.'''.split(), key(gold='.abcde', lilac='klm'))
    ink(c)
    return done(c, 9)


def last_ingot():
    """From the seam the seal was cast from, their five marks in it."""
    c, yy, xx = canvas(19, 11)
    c.map(2, 2, '''
..eeeeeeeeed..
.eeoeoeoeoeod.
.edddddddddddc
eccccccccccccb
bbbbbbbbbbbbba'''.split(), key(blackiron='abcde', ember='....o'))
    ink(c)
    return done(c, 9)


def lamp_crooked():
    """The new one by the bridge: a street lamp put up by somebody who never had before. Its post leans; the lantern hangs straight all the same."""
    c, yy, xx = canvas(54, 50)
    x, top, g = 12, 5, 43
    lean = lambda y: round((g - 1 - y) * .2)
    for y in range(top + 6, g):
        post(c, x + lean(y), y, y)
    flame = crook(c, x + lean(top + 6), top, 0, True)
    cobble_foot(c, x + 1, g)
    ink(c)
    return done(c, x + 1, flame=flame)



def beam_fallen():
    """A rafter of the smithy's, down across the street: its far end still burns, its near one shows the sawn wood."""
    c, yy, xx = canvas(34, 56)
    fallen(c, 22, 3, 5, 48, 5, 8, 3)
    c.c[39:] = -1
    c.map(8, 38, ['.ttsssd.', 'tsddddsk', 'sdskksdk', 'sdddddkk', '.kkkkkk.'], key(timber='..kdst'))
    ink(c)
    return done(c, 12)


def hearthstone():
    """The slab before Maren's fire, sixty years of slippers in the middle of it and the soot along its far edge."""
    c, yy, xx = canvas(40, 24)
    top = poly(c.h, c.w, [(6, 4), (33, 4), (36, 13), (3, 13)])
    c.fill(top, 'stone', 3)
    c.fill(ellipse(c.h, c.w, 19, 9, 9, 3) & top, 'stone', 4)
    c.fill(top & (yy < 6) & ((xx * 7) % 11 < 8), 'char', 2)
    c.fill(top & ~move(top, 1, 0), 'stone', 5)
    c.line(24, 5, 27, 9, C('stone', 1)); c.line(27, 9, 26, 12, C('stone', 1))
    c.rect(3, 14, 36, 17, C('stone', 1)); c.rect(3, 14, 35, 14, C('stone', 5)); c.rect(4, 17, 36, 17, C('stone', 0)); c.rect(11, 15, 11, 16, C('stone', 0))
    ink(c)
    return done(c, 20)


def hearth_hole():
    """What was under it: a hole in the floor as deep as an arm, and in it a tin box with five letters, the fifth's seal not like the others'."""
    c, yy, xx = canvas(40, 26)
    hole = poly(c.h, c.w, [(7, 6), (32, 6), (35, 21), (4, 21)])
    c.fill(hole, 'char', 0)
    c.fill(hole & (yy < 10), 'earth', np.where((xx * 5 + yy * 3) % 13 < 3, 2, 1))
    c.fill(hole & ~move(hole, 0, 1), 'ash', 1)
    c.fill(move(hole, 0, 1) & ~hole, 'ash', 5)
    c.map(11, 5, '''
.......kkkk........
...kkkkpppkkkkk....
..kpppkpppkpppkkk..
.kkppqkpppkqppkppk.
kppkpqkpppkqpkpppk.
kpppkqkprpkqkpppk..
kqppkqkrRrkqkppqk..
kkqpkkkprpkkkpqkk..
ktttttttttttttttk..
kTTTTTTTTTTTTTTuk..
kTuTTTToTTTTTTTuk..
kTTTTTTTTTTToTuuk..
kuuuuuuuuuuuuuvvk..
.kkkkkkkkkkkkkkk...'''.split(), {**key(plaster='...q.p', iron='.vuTt.', red='..rR.'), 'o': C('rust', 3)})
    return done(c, 20)


if __name__ == '__main__':
    pack('story', {'collar_open': collar_open(), 'scale_warm': scale_warm(), 'scale_sunk': done([scale_sunk(f) for f in range(24)], 35, under=[35, 84], over=True), 'lamp_crooked': lamp_crooked(), 'tams_ladle': tams_ladle(), 'lianes_lantern': lianes_lantern(),
                   'oskars_shield': oskars_shield(), 'marens_promise': marens_promise(), 'last_ingot': last_ingot(), 'beam_fallen': beam_fallen(), 'hearthstone': hearthstone(), 'hearth_hole': hearth_hole()}, sys.argv[1] if len(sys.argv) > 1 else WORLD)

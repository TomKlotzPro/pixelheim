"""What a scene of the story lays down for the time it is told (cutscene.gd's "prop"): Fafnyr's collar, off him, the scale he leaves, and the lamp Morvax counts; the five keepsakes, which stay at the feet of the square's lanterns (LampArt.five); and the beam that fell across Bram (Npc._pin)."""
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


if __name__ == '__main__':
    pack('story', {'collar_open': collar_open(), 'scale_warm': scale_warm(), 'lamp_crooked': lamp_crooked(), 'tams_ladle': tams_ladle(), 'lianes_lantern': lianes_lantern(),
                   'oskars_shield': oskars_shield(), 'marens_promise': marens_promise(), 'last_ingot': last_ingot(), 'beam_fallen': beam_fallen()}, sys.argv[1] if len(sys.argv) > 1 else WORLD)

"""What is carried from where it is made to where it is missed (Wants), as the pack and the counter show it: each small and
large (icons.py packs them). Bulky things: each fills its cell."""
from icons_food import across, rows
from things_shapes import *


# ------------------------------------------------------------------ Bram's cheese, less the slice he checked it by

CHEESE = rows('''
....444444....
..4455554443..
.455555554443.
44522555444433
4452234yyyyyyY
344444dyyyoyyY
233444dyoyyyyY
222333dyyyyoyY
322222dyyyyyyY
332222dYYYYYYd
.33222d.......
..2222d.......
....11........''', tile='.12345', crown='..odYy')


def cheese(c):
    yy, xx = across(c)
    rx, half = 12.4, np.sqrt(np.clip(1 - ((xx - 13.5) / 12.4) ** 2, 0, 1))
    side = (np.abs(xx - 13.5) <= rx) & (yy >= 9) & (yy <= 17.5 + 6 * half)
    q = (xx - 13.5) / rx
    c.fill(side, 'tile', np.select([q < -.72, q < -.3], [2, 3], 2))
    c.fill(side & (yy >= 15.5 + 6 * half), 'tile', 1)
    c.fill(ellipse(28, 28, 13.5, 9, rx, 6.2), 'tile', 3)
    c.fill(ellipse(28, 28, 13.2, 8.6, 11, 5), 'tile', 4)
    c.fill(ellipse(28, 28, 10.5, 7, 6.4, 2.4), 'tile', 5)
    # His thumb: pressed in, its lines going round.
    c.fill(ellipse(28, 28, 8, 9.6, 3.4, 2.2), 'tile', 2)
    c.fill(ellipse(28, 28, 8.3, 9.9, 2.4, 1.4), 'tile', 3)
    # The slice gone: the paste pale where the light comes in, and the wheel's own shade on the other side of the cut.
    c.c[(yy > 9) & (xx >= 14)] = -1
    c.fill(poly(28, 28, [(13.5, 9), (26, 10), (26, 19), (13.5, 18)]), 'crown', 5)
    c.fill(poly(28, 28, [(13.5, 16.4), (26, 17.4), (26, 19.4), (13.5, 18.4)]), 'crown', 4)
    c.fill(poly(28, 28, [(12, 9), (14.4, 9), (14.4, 23.6), (12, 24)]), 'crown', 3)
    c.c[(yy > 9) & (xx > 24)] = c.c[(yy > 18) & (xx > 14)] = -1
    c.rect(14, 9, 25, 9, C('tile', 2)); c.rect(24, 10, 24, 18, C('crown', 4))
    for x, y, w in ((17, 12, 2), (21, 14, 1), (22, 11, 1), (18, 15, 1)):
        c.rect(x, y, x + w, y + (w > 1), C('crown', 3)); c.dot(x, y, C('crown', 2))


# ------------------------------------------------------------------ Mira's wool, a bale tied twice

WOOL = rows('''
....cccccc....
..44c4444c43..
.455c5444c443.
.455C5554C443.
4555C5544C4433
5554c5444c4433
4554c4454c4433
4445C4444C4333
4444C4544C4433
.445c4445c433.
.444c4444c333.
..44C4443C32..
...3C3333C2...
....cccccc....''', moult='..2345', umber='.cC')


def wool(c):
    yy, xx = across(c)
    m = ellipse(28, 28, 13.5, 14, 11.4, 10.6)
    for a in range(0, 360, 30):  # the fleece pushes out between the ties
        m |= ellipse(28, 28, 13.5 + 9.6 * np.cos(np.radians(a)), 14 + 8.8 * np.sin(np.radians(a)), 3.2, 3.1)
    q = (xx - 13.5) / 12 * .62 + (yy - 14) / 11 * .78
    c.fill(m, 'moult', np.select([q < -.45, q < .28, q < .72], [5, 4, 3], 2))
    for x, y, t in ((6, 8, 4), (12, 5, 4), (19, 8, 3), (4, 15, 4), (9, 19, 3), (21, 13, 3), (15, 12, 3), (6, 22, 2), (22, 20, 2), (16, 23, 2), (11, 12, 5), (15, 18, 3)):
        c.map(x, y, ['.aa.', 'a..a', '..a.'], {'a': C('moult', t - 1 if t > 2 else 1)})
    for x0, bow in ((8, 0), (18, 1)):  # tied twice, the second with a bow
        for y in range(1, 27):
            x = x0 + round(1.6 * np.sin((y - 1) / 25 * np.pi) * (-1 if x0 < 13 else 1))
            for dx in (0, 1):
                if m[y, x + dx]:
                    c.dot(x + dx, y, C('umber', 2 + (y % 3 > 0) - dx))
    c.map(15, 10, ['.33.33.', '3..3..2', '332322.', '.23222.', '.2..1..', '2...1..'], key(umber='.123'))


# ------------------------------------------------------------------ salt herring, a barrel of it

HERRING = rows('''
..w.w.....w.w.
..wSw.ww..wSw.
...S.wWSk..S..
..sS.wSSSw.Ss.
..sSSsSSsSSSs.
.433332222111.
.JJjjjjiiiihh.
.444333222111.
.444333222111.
.444333222111.
.JJjjjjiiiihh.
.344333222111.
..3333222211..
...22221111...''', silver='..sSW', woad='...w', oak='.1234', blackiron='..hij', stone='...J', ink='k')


def herring(c):
    for x, y, up in ((4, 1, 0), (17, 2, 1), (10, 3, 0)):  # tails up, as they were packed
        c.map(x, y, ['w...w', 'ww.ww', 'wwwWw', '.wWw.', '.sSs.', '.sSS.', '.sSS.', '.sSS.', '.sSS.'], key(woad='..ww', silver='..sSW'), flip=bool(up))
    c.map(13, 5, ['..ww..', '.wWWw.', 'wWSSSk', 'wSSSSS', 'wSSSs.', '.sSSs.'], key(woad='..w', silver='..sSW', ink='k'))  # one the other way
    drum(c, 13.5, 11, 26, 9, 1.6, hoops=(14, 15, 22, 23), ramp='oak')
    c.fill(ellipse(28, 28, 13.5, 11, 9, 1.6) & ~ellipse(28, 28, 13.5, 11.4, 7.6, .9), 'oak', 4)
    for x, y in ((7, 12), (12, 13), (18, 12), (21, 13)):  # salt
        c.dot(x, y, C('plaster', 5))


# ------------------------------------------------------------------ lemons, a crate from over the sea

LEMONS = rows('''
.......lL.....
..55444lLL43..
.5554443l5443.
.554442455442.
45442554544225
55422554442255
ooooooOooooooo
oxoOOOOoooOoxo
nnnnnnnnnnnnnn
mmmmmmmmmmmmmm
ooooOOOoooooOo
oxoooooOOOooxo
nnnnnnnnnnnnnn
.m..........m.''', crown='..2345', leaf='....lL', oak='.mnoO', ink='x')


def lemons(c):
    for cx, cy in ((13.6, 6.2), (6.2, 8.4), (21.2, 8.4), (10.2, 11.6), (18, 11.8)):  # one over the other, each with its two ends
        m = ellipse(28, 28, cx, cy, 4.9, 3.9)
        for x in (cx - 5, cx + 5):
            m[round(cy), round(x)] = True
        c.fill(grow(m) & c.a, 'crown', 1)
        c.fill(m, 'crown', 4)
        c.fill(m & ~ellipse(28, 28, cx - 1.2, cy - 1.1, 4.9, 3.9), 'crown', 3)
        c.fill(m & ~ellipse(28, 28, cx - .4, cy - .4, 4.9, 3.9), 'crown', 2)
        c.fill(ellipse(28, 28, cx - 1.8, cy - 1.5, 1.7, 1), 'crown', 5)
    c.map(15, 1, ['...lL.', '.llLL.', 'llLLl.', 'lLll..', '.l....'], key(leaf='...lL'))
    for y in (14, 20):  # two boards and a post at each end
        c.rect(1, y, 26, y + 4, C('oak', 3)); c.rect(1, y, 26, y, C('oak', 5)); c.rect(1, y + 4, 26, y + 4, C('oak', 2))
        c.rect(8, y + 2, 13, y + 2, C('oak', 2)); c.rect(16, y + 3, 22, y + 3, C('oak', 2)); c.rect(18, y + 1, 21, y + 1, C('oak', 4))
    c.rect(2, 19, 25, 19, C('oak', 0))
    for x in (2, 22):
        c.rect(x, 13, x + 3, 26, C('oak', 4)); c.rect(x, 13, x, 26, C('oak', 5)); c.rect(x + 3, 14, x + 3, 26, C('oak', 2))
        for y in (16, 22):
            c.dot(x + 1, y, C('blackiron', 1)); c.dot(x + 2, y, C('blackiron', 3))


# ------------------------------------------------------------------ lamp oil, in Blackiron's own iron

OIL = rows('''
.....yYYx.....
.....yYYx.....
....o4332o....
.o.4433221.o..
o.443322211.o.
o443322221110.
.4433yY222110.
.443yYYy22110.
.443YYzy22110.
.443yYYy22110.
.3433xx222100.
..33322221100.
...332221110..
....1111100...''', blackiron='01234', amber='..xyYz', stone='..o')


def oil(c):
    yy, xx = across(c)
    for x in (3.4, 23.6):  # its ears
        c.fill(ellipse(28, 28, x, 11, 2.9, 3.6) & ~ellipse(28, 28, x, 11, 1.3, 2), 'blackiron', 3)
    body = ellipse(28, 28, 13.5, 16.4, 10.4, 9.9) & (yy >= 7)
    q = (xx - 13.5) / 10.4 * .8 + (yy - 16) / 10 * .5
    c.fill(body, 'blackiron', np.select([q < -.52, q < -.1, q < .4], [4, 3, 2], 1))
    c.fill(body & (yy >= 24), 'blackiron', 1)
    c.fill(poly(28, 28, [(6, 10), (8, 8.6), (7, 17), (5, 20)]), 'stone', 3)
    c.rect(9, 5, 18, 7, C('blackiron', 3)); c.rect(9, 5, 18, 5, C('blackiron', 4)); c.rect(16, 6, 18, 7, C('blackiron', 1))
    c.rect(11, 1, 16, 4, C('amber', 3)); c.rect(11, 1, 12, 4, C('amber', 4)); c.rect(15, 1, 16, 4, C('amber', 2)); c.rect(11, 4, 16, 4, C('amber', 2))
    c.map(10, 11, '''
...yy...
...yY...
..yYYy..
..yYYy..
.yYYZYx.
.yYZZYx.
.yYYZYx.
.xyYYyx.
..xyyx..'''.split(), key(amber='..xyYZ'))  # the drop painted on it


# ------------------------------------------------------------------ the Mirefen's honey

HONEY = rows('''
....wWWWww....
...wWWWwwvv...
..wWwWWwwvvv..
...rrrRRrrr...
...5444333R...
..554444333...
.5z544444333..
.5z5444443332.
.5z4444443332.
.544444443332.
.554444433322.
..4444433332..
...33333222...''', amber='..2345', plaster='..vwWz', ember='..rR')


def honey(c):
    yy, xx = across(c)
    jar = poly(28, 28, [(6, 10), (21, 10), (24, 13), (24, 23), (21, 26.5), (6, 26.5), (3, 23), (3, 13)])
    q = (xx - 13.5) / 10.5
    c.fill(jar, 'amber', np.select([q < -.72, q < .1, q < .62], [4, 4, 3], 2))
    c.fill(jar & ellipse(28, 28, 10, 21, 6, 4), 'amber', 5)
    c.fill(jar & (yy >= 24), 'amber', 2)
    c.rect(5, 13, 6, 21, C('ivory', 4)); c.dot(5, 23, C('ivory', 4)); c.rect(21, 15, 21, 20, C('amber', 4))
    cloth = poly(28, 28, [(7, 1), (20, 1), (23, 4), (25.5, 11), (22, 9.6), (19.5, 11.6), (16, 9.8), (13, 11.8), (10, 9.8), (7, 11.6), (4.5, 9.6), (1.8, 11), (4, 4)])
    c.fill(cloth, 'plaster', np.select([q < -.3, q < .45], [5, 4], 3))
    for x0, y0, x1, y1 in ((8, 7, 6, 10), (13, 7, 13, 10), (18, 7, 20, 10), (21, 7, 23, 9)):
        c.line(x0, y0, x1, y1, C('plaster', 2))
    for x, y in ((9, 3), (14, 2), (18, 4), (12, 5)):  # a small check in the cloth
        c.rect(x, y, x + 1, y, C('madder', 3))
    c.rect(4, 6, 23, 6, C('ember', 2)); c.rect(5, 7, 22, 7, C('ember', 3))
    c.map(18, 7, ['33.33', '3.3.3', '.323.', '.3.2.', '3...2'], key(ember='..23'))
    c.map(9, 11, ['5445', '5445', '.54.', '.55.', '..5.'], key(amber='....45'))


# ------------------------------------------------------------------ Greyhold's cider, a keg on its side

CIDER = rows('''
..JJ4444JJ5...
.4Jj4444Jj45..
.4Jj4444Jj455.
4JJj3333JJj55.
4Jjj3333Jjjn54
3Jj33333Jjnnn4
3Jj22222Jj4nNN
3Jj22222Jj44nN
2jj22222jj455.
.1jj1111jj44..
..1jj111jj1...
.bBBBBBBBBrR..
.bb.....brRPR.
.........rRRr.''', oak='.12345', stone='...jJ', timber='.bB', amber='..nN', ember='..rRP')


def cider(c):
    yy, xx = across(c)
    for x in range(1, 20):  # staves lying down, fat at the middle
        half = 8.4 + 1.3 * np.sin(np.pi * (x - 1) / 18)
        for y in range(int(round(11.5 - half)), int(round(11.5 + half)) + 1):
            f = (y - 11.5) / half
            t = 4 if f < -.55 else 3 if f < .1 else 2 if f < .65 else 1
            hoop = x in (4, 5, 15, 16)
            c.dot(x, y, C('stone', max(1, t)) if hoop else C('oak', max(0, t - (x in (6, 17)) - any(abs(f - s) < .09 for s in (-.5, -.05, .45)))))
    end = ellipse(28, 28, 19.6, 11.5, 4.2, 8.6)
    c.fill(end, 'oak', 2)
    c.fill(ellipse(28, 28, 19.9, 11.5, 3.2, 7.3), 'oak', 4)
    c.fill(ellipse(28, 28, 20.5, 12.5, 2.5, 6.1), 'oak', 3)
    for x in (19, 21):
        c.line(x, 5, x, 18, C('oak', 2))
    c.map(19, 12, ['.nN...', 'nnNNNN', '.mnnnN', '...mnn', '....nn'], key(amber='..mnN'))  # the tap
    c.map(24, 18, ['.y', 'yY', 'y.'], key(amber='..y.Y'))
    for x in (4, 13):  # what keeps it from rolling
        c.map(x, 20, ['4...43', '44.443', '333332', '.2222.'], key(timber='..234'))
    ball(c, 22.4, 23, 3.6, 3.4, 'ember', tones=(5, 4, 3, 2))
    c.dot(22, 19, C('cocoa', 2)); c.map(23, 18, ['lL', 'l.'], key(leaf='...lL'))


# ------------------------------------------------------------------ Frostgate's furs, a bundle strapped

FURS = rows('''
..5.55.55.5...
.55s5555s5554.
.54s5455s5443.
.4.s4.44s.43..
.bBsBbBBsBbBb.
bBBsBBbBsBBbba
.bbsbBbbsbBba.
.a.sb.bbs.ba..
.gGsGGgGsGgGg.
gGGsgGGgsGGggh
ggGsGgGGsgGgh.
.ghsggghsghgh.
..hShhhhShhh..
...S....S.....''', hoar='...345', hide='..abB', pelt='.hgG', umber='.Ss')


def furs(c):
    yy, xx = across(c)
    for y0, ramp, tones in ((18, 'pelt', (4, 3, 2)), (10, 'hide', (4, 3, 2)), (2, 'moult', (5, 4, 3))):
        for x in range(1, 27):
            edge = (x * 7 + y0) % 5 // 2
            low = y0 + 7 - (0 if 2 < x < 25 else 2) + ((x * 5 + y0) % 4 > 1)
            for y in range(y0 + (0 if 2 < x < 25 else 2) + (edge > 1), min(low, 26) + 1):
                deep = (y - y0) / 8 + (x - 13) / 60
                c.dot(x, y, C(ramp, tones[0] if deep < .3 else tones[1] if deep < .68 else tones[2]))
        for x, y in ((4, 3), (9, 2), (14, 4), (19, 3), (23, 5), (7, 5), (17, 6), (12, 6)):  # the hair, lying one way
            c.line(x, y0 + y - 1, x + 1, y0 + y, C(ramp, tones[2] - (y > 4)))
    for x in (7, 18):  # two straps and their buckles
        c.rect(x, 1, x + 2, 26, C('umber', 2)); c.rect(x, 1, x, 26, C('umber', 3)); c.rect(x + 2, 1, x + 2, 26, C('umber', 1))
        c.map(x - 1, 11, ['jJJJi', 'J...i', 'J.k.i', 'J...i', 'jiiii'], key(amber='..ijJ', ink='k'))


SMALL = {'trade_cheese': CHEESE, 'trade_wool': WOOL, 'trade_herring': HERRING, 'trade_lemons': LEMONS, 'trade_oil': OIL, 'trade_honey': HONEY, 'trade_cider': CIDER, 'trade_furs': FURS}
LARGE = {'trade_cheese': cheese, 'trade_wool': wool, 'trade_herring': herring, 'trade_lemons': lemons, 'trade_oil': oil, 'trade_honey': honey, 'trade_cider': cider, 'trade_furs': furs}

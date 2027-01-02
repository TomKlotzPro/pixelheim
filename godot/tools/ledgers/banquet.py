"""The great hall's table laid for a banquet, 188 x 134, seen from its head as the council's is (council.py), and over it
what each of banquet.json's menus puts there, a picture of its own (CouncilScreen); then each menu's stamp, as works.py's.
The first guest is in already, by the hero's chair, with his chin on the cloth. `python banquet.py` paints them into the
game, then `python facts.py`."""
from council import *
import works
CROWN = ['.....l.....', 'l....g....g', 'gl..lgg..gg', 'glg.lgg.ggG', 'gllglgggggG', 'ggggggggggG', 'GGGGGGGGGGG', 'gggggggggGG']
LINEN = ['fffaea', 'f4e6ca', 'dec8a8', 'b89a84', '8a6e6c']
CLOTH = ['e8684c', 'c8443e', '9c2e38', '6c2234', '4a1a2c']
CRUST = ['ffe09c', 'f0b460', 'cc8440', '985632', '64382a']
MEAT = ['ffbc78', 'd07c44', 'a04c30', '70302c', '48202a']
SILVER = ['ffffff', 'dedeea', 'aeaec4', '7c7c9e', '505074']
LEAF = ['d8ea90', '9cc45c', '689844', '426c3e', '2c4a36']
BERRY = ['ff9c80', 'ea5044', 'b8303c', '801e38', '50162c']
ORANGE = ['ffe08c', 'fcb44c', 'ee8432', 'ba562a', '7c362a']
PUMPKIN = ['ffd484', 'f6a044', 'da742e', 'a24a2a', '68322a']
COPPER = ['ffd4a4', 'e2945e', 'b26442', '7a423c', '4c2c32']
SUGAR = ['ffffff', 'f2f6fe', 'd0dcf2', '9cacd6', '6c7cb0']
FISH = ['f8fefe', 'c4dee0', '88b0c2', '5a82a2', '385472']
BOARD = ['e8b47c', 'c88c5c', '9a6040', '6c3f34', '44262a']
DUSK = ['4a4688', '6a5298', '9c669c', 'd88888', 'f8b47c', 'ffd890']


# ---- what the dishes are made of: (x, y) the middle of where one stands, `s` how large it is ----------------------------

def shade(p, x, y, rx, ry): p.step(oval(x + 2, y + 1.5, rx, ry), CLOTH, 1); p.step(oval(x + 2, y + 1.5, rx, ry), LINEN, 1)

def tray(p, x, y, rx, ry, tones=SILVER):
    """A dish of silver, or a board: its rim, its well."""
    shade(p, x, y + 1, rx + 1, ry + 1); a = oval(x, y, rx, ry); p.put(near(a | shift(a, 0, 1)), K); p.put(shift(a, 0, 1), tones[3]); p.put(a, tones[1]); p.put(rim(a, 0, -1), tones[0]); b = oval(x, y, rx - 2.2, ry - 1.4); p.put(b, tones[2]); p.put(b & shift(b, 1, 1), tones[1]); return a

def steam(p, x, y, s, n=2):
    for i in range(n):
        a = x + (i - (n - 1) / 2) * 9 * s; h = (13 + i % 2 * 9) * s; k = 1 - i % 2 * 2
        m = brush([(a, y), (a + 2 * k * s, y - h * .3), (a - 1.6 * k * s, y - h * .68), (a + 2.4 * k * s, y - h)], .8, 2 * s + .4, .5); p.veil(m, 'fff6e6', .3); p.veil(m & shift(m, 1, 0), 'fff6e6', .22)

def sprig(p, x, y, r, seed=1):
    for i in range(5): a = i * 1.26 + seed; m = oval(x + math.cos(a) * r, y + math.sin(a) * r * .5, max(1.2, r * .5), max(1, r * .34)); p.put(m, LEAF[1 + i % 3]); p.put(rim(m, -1, -1), LEAF[0])

BREWS = {'stew': (['f6b45c', 'd8843c', 'a85a34'], ['ffe0a0', 'ec5c40', LEAF[1]]), 'cold': (['e8f0b0', 'bcd484', '94b468'], ['fffbe6', 'e4f0c0', LEAF[2]]), 'wine': (['d85c64', 'a03044', '6c1e34'], ['ffc868', 'f09438', '4a1a2c'])}
def pot(p, x, y, s, brew='stew'):
    """Sela's: it has fed forty, and been a bucket once."""
    rx, h = 15 * s, 13 * s; top = y - h; shade(p, x, y, rx, 4 * s)
    for k in (-1, 1): g = oval(x + k * (rx + 1.5 * s), top + 4.5 * s, 3.2 * s, 3 * s) - oval(x + k * (rx + 1.5 * s), top + 4.5 * s, 1.7 * s, 1.5 * s); p.put(near(g), K); p.put(g, COPPER[3])
    body = fill([(x - rx, top, 1), (x + rx, top, 1), (x + rx * .98, top + h * .62), (x + rx * .6, y + 2 * s), (x, y + 3 * s), (x - rx * .6, y + 2 * s), (x - rx * .98, top + h * .62)]); p.swell(body, COPPER, K)
    lip = oval(x, top, rx + 1, 4.6 * s); p.put(near(lip), K); p.put(lip, COPPER[1]); p.put(rim(lip, 0, -1), COPPER[0]); inn = oval(x, top + .4, rx - 1.6, 3.4 * s); p.put(near(inn) & lip, COPPER[3])
    B, floats = BREWS[brew]; p.put(inn, B[1]); p.put(rim(inn, 0, -1), B[2])
    for i in range(9): q = (round(x + (rnd(i, 2) - .5) * rx * 1.5), round(top + (rnd(i, 3) - .5) * 4 * s)); p.put({q, (q[0] + 1, q[1])} & inn, floats[i % 3])
    ld = brush([(x + 4 * s, top), (x + 9 * s, top - 9 * s), (x + 12 * s, top - 15 * s)], 1.6, 1.4, 2); p.put(near(ld) - inn, K); p.put(ld, SILVER[2]); p.put(rim(ld, -1, 0), SILVER[0])
    if brew == 'cold': sprig(p, x - 4 * s, top - .5, 2.6 * s)
    else: steam(p, x - 2 * s, top - 2, s)

def loaf(p, x, y, rx, ry, cuts=3):
    m = oval(x, y, rx, ry); p.swell(m, CRUST, K)
    for i in range(cuts): a = x + (i - (cuts - 1) / 2) * rx * .56; c = line((a + ry * .5, y - ry * .62), (a - ry * .4, y + ry * .1)) & m; p.put(c, 'fff0c4'); p.put(shift(c, 1, 0) & m, CRUST[3])

def bread(p, x, y, s): tray(p, x, y, 17 * s, 5.4 * s, BOARD); loaf(p, x - 5 * s, y - 4 * s, 9 * s, 5 * s); loaf(p, x + 7 * s, y - 3 * s, 8 * s, 4.6 * s); loaf(p, x + 1 * s, y - .5 * s, 10 * s, 4.6 * s)

def wheel(p, x, y, s):
    """A cheese somebody has started: the council's, moved."""
    C = ['fff4b4', 'ffde78', 'f2ba4a', 'c88632', '8a5228']; tray(p, x, y, 17 * s, 5.6 * s, BOARD); rx, ry, h = 12 * s, 4.8 * s, 7 * s; a = oval(x, y - h, rx, ry); side = set().union(*(shift(a, 0, i) for i in range(round(h) + 1))) - a
    p.put(near(a | side), K); p.put(side, C[2]); p.put({q for q in side if q[0] > x + rx * .45}, C[3]); p.put(rim(a | side, 1, 1) & side, C[4]); p.put(a, C[1]); p.put(rim(a, -1, -1), C[0]); w = poly((x, y - h), (x + rx * 1.1, y - h - ry * .3), (x + rx * 1.1, y - h + ry), (x + rx * .4, y - h + ry * 1.2)) & a; p.put(w, C[3]); p.put(rim(w, -1, 0), C[4])
    for u, v, r in ((-5, 0, 1.6), (-1.5, 2, 1.1), (-3, -2.4, 1)): p.put(oval(x + u * s, y - h + v * s, r * s * 1.3, r * s * .8) & a, C[3])
    for u, v in ((-6, 5), (-1, 6), (3, 6.5)): p.put(oval(x + u * s, y - h + v * s, 1.3 * s, 1.4 * s) & side, C[4])
    g = poly((x + 9 * s, y + 1 * s), (x + 17 * s, y - 2 * s), (x + 18 * s, y + 2.4 * s), (x + 10 * s, y + 4 * s)); p.ink(g, C, K, 1)

def greens(p, x, y, s):
    """A white bowl with the garden in it."""
    shade(p, x, y, 13 * s, 4 * s); b = fill([(x - 14 * s, y - 7 * s, 1), (x + 14 * s, y - 7 * s, 1), (x + 9 * s, y + 1.5 * s), (x, y + 3 * s), (x - 9 * s, y + 1.5 * s)])
    for i in range(11): a = (i - 5) / 5; u, v = x + a * 11 * s, y - (8 + (1 - a * a) * 5 + rnd(i, 8) * 3) * s; m = fill([(u, v - 5 * s), (u + 3.4 * s, v), (u + a * 2, v + 4 * s), (u - 3.4 * s, v)]); p.put(near(m), LEAF[4]); p.cel(m, LEAF, 1); p.put(line((u, v - 3 * s), (u + a, v + 3 * s)) & m, LEAF[0])
    for u, v in ((-7, 9), (1, 10), (8, 8.6)): r = oval(x + u * s, y - v * s, 2.4 * s, 2.3 * s); p.swell(r, BERRY, K); p.put({(round(x + u * s), round(y - (v - 2.2) * s))}, 'fff4ec')
    p.swell(b, SUGAR, K); p.put(rim(b, 0, -1), 'ffffff'); p.put({q for q in b if q[1] == round(y - 4 * s)}, '7c94cc')

def roast(p, x, y, s):
    """The joint, its bone, and what was put round it to look modest."""
    tray(p, x, y, 21 * s, 6.6 * s); bone = brush([(x + 11 * s, y - 7 * s), (x + 20 * s, y - 10 * s)], 2.6 * s, 2.2 * s, 2.4 * s) | oval(x + 20.5 * s, y - 12 * s, 2.1 * s, 2 * s) | oval(x + 22.4 * s, y - 9 * s, 2.1 * s, 2 * s); p.ink(bone, ['fffaf0', 'f0e0c8', 'ccb4a0', '9c8480'], K, 1)
    m = fill([(x - 16 * s, y - 5 * s), (x - 11 * s, y - 13 * s), (x - 1 * s, y - 15.5 * s), (x + 9 * s, y - 11 * s), (x + 14 * s, y - 6.5 * s), (x + 8 * s, y - 1 * s), (x - 7 * s, y)]); p.swell(m, MEAT, K)
    for i in range(4): p.put(line((x - 11 * s + i * 5.4 * s, y - (12 - abs(i - 1)) * s), (x - 7 * s + i * 5 * s, y - 4 * s)) & shrink(m), MEAT[3])
    p.put(brush([(x - 9 * s, y - 11 * s), (x - 3 * s, y - 13 * s), (x + 2 * s, y - 12.6 * s)], .7, 1.3 * s, .7) & m, 'ffe2ac')
    for i, u in enumerate((-15, -9, 9, 15)): o = oval(x + u * s, y - (0 if abs(u) < 10 else 2) * s + 1, 3 * s, 2.4 * s); p.swell(o, CRUST, K)
    sprig(p, x - 3 * s, y + 1 * s, 3.4 * s, 2); sprig(p, x + 4 * s, y + 1.4 * s, 3 * s)

def berry(p, x, y, r):
    m = fill([(x - r, y - r * .5), (x - r * .4, y - r * .95), (x + r * .4, y - r * .95), (x + r, y - r * .5), (x + r * .62, y + r * .5), (x, y + r * 1.25), (x - r * .62, y + r * .5)]); p.put(near(m), BERRY[4]); p.cel(m, BERRY, 1 if r < 4 else 2)
    for u, v in ((-.4, -.1), (.35, -.25), (.05, .45)) if r < 4 else ((-.55, -.25), (0, -.4), (.5, -.2), (-.3, .2), (.25, .15), (0, .7)): p.put({(math.floor(x + u * r), math.floor(y + v * r))}, 'ffe0a0')
    for k in (-1, 0, 1): p.put(line((x, y - r * .9), (x + k * r * .7, y - r * (.75 if k else 1.4))), LEAF[1 + (k == 1)])

def strawberries(p, x, y, s):
    """Nineteen of them, the best in front."""
    foot = fill([(x - 3 * s, y - 5 * s, 1), (x + 3 * s, y - 5 * s, 1), (x + 6 * s, y + 2 * s, 1), (x - 6 * s, y + 2 * s, 1)]); shade(p, x, y + 1, 9 * s, 3 * s); p.ink(foot, SILVER[1:], K, 1); a = oval(x, y - 6 * s, 14 * s, 4 * s); p.put(near(a), K); p.put(a, SILVER[1]); p.put(rim(a, 0, 1), SILVER[3]); p.put(rim(a, 0, -1), SILVER[0])
    for n, up in ((1, 20), (2, 16.4), (3, 12.6), (4, 9)):
        for i in range(n): berry(p, x + (i - (n - 1) / 2) * 6 * s, y - up * s, 3.1 * s)

def fish(p, x, y, s):
    """Out of Saltmere, laid on its lemons."""
    tray(p, x, y, 23 * s, 6.4 * s)
    for u in (-13, -4, 6, 14): l = oval(x + u * s, y + 2.2 * s, 3.4 * s, 2.4 * s); p.put(near(l), K); p.put(l, 'ffe070'); p.put(shrink(l), 'fff6b8'); p.put({(round(x + u * s), round(y + 2.2 * s))}, 'f0b83c')
    tail = poly((x + 14 * s, y - 5 * s), (x + 23 * s, y - 12 * s), (x + 21 * s, y - 5.6 * s), (x + 23.5 * s, y), (x + 14 * s, y - 3.4 * s)); p.ink(tail, FISH, K, 1); fin = poly((x - 5 * s, y - 9 * s), (x + 3 * s, y - 14 * s), (x + 7 * s, y - 8 * s)); p.ink(fin, FISH[1:], K, 1)
    m = fill([(x - 20 * s, y - 4.4 * s), (x - 13 * s, y - 9.4 * s), (x - 2 * s, y - 10.6 * s), (x + 9 * s, y - 7.4 * s), (x + 16 * s, y - 4.2 * s), (x + 7 * s, y - 1 * s), (x - 5 * s, y + .6 * s), (x - 15 * s, y - .4 * s)]); p.swell(m, FISH, K); p.put({q for q in shrink(m) if (q[0] + q[1] % 4 // 2 * 2) % 4 == 0 and q[1] % 2 == 0 and x - 9 * s < q[0] < x + 10 * s and q[1] < y - 3 * s}, FISH[3]); g = stroke([(x - 11 * s, y - 9 * s), (x - 9.4 * s, y - 5 * s), (x - 11.4 * s, y - 1 * s)]) & m; p.put(g, FISH[4]); p.put({q for q in m if q[1] > y - 2.4 * s}, 'ffd8c4')
    p.put(line((x - 16.6 * s, y - 6 * s), (x - 14.4 * s, y - 6 * s)), FISH[4]); sprig(p, x + 1 * s, y - 1 * s, 3.6 * s)

def melons(p, x, y, s):
    tray(p, x, y, 18 * s, 5.8 * s, BOARD); m = oval(x - 5 * s, y - 8 * s, 10.5 * s, 9 * s); G = ['f0f0b0', 'ccd888', '98b464', '64884c', '40603e']; p.swell(m, G, K)
    for k in (-.75, -.3, .2, .65): c = stroke([(x - 5 * s + k * 3 * s, y - 16.4 * s), (x - 5 * s + k * 11 * s, y - 8 * s), (x - 5 * s + k * 3 * s, y + .4 * s)]) & m; p.put(c, G[3])
    p.put(line((x - 5 * s, y - 17 * s), (x - 3 * s, y - 20 * s)), LEAF[3])
    for i, (u, v) in enumerate(((7, -5), (12, -2), (5, 0))): o = fill([(x + (u - 7) * s, y + v * s - 3 * s, 1), (x + (u + 7) * s, y + v * s - 3 * s, 1), (x + (u + 3.4) * s, y + (v + 2.6) * s), (x + (u - 3.4) * s, y + (v + 2.6) * s)]); p.put(near(o), K); p.put(o, 'ffb45c'); p.put(rim(o, 0, -1), 'ffd890'); p.put(rim(o, 0, 1), G[2]); p.put(rim(o - rim(o, 0, 1), 0, 1), 'fff0c0')

def pie(p, x, y, rx, ry, h, seed=0, crown=False):
    a = oval(x, y - h, rx, ry); side = set().union(*(oval(x, y - h + i, rx - i * .5, ry) for i in range(round(h) + 1))) - a; shade(p, x, y, rx, ry); p.put(near(a | side), K); p.put(side, BOARD[1]); p.put({q for q in side if (q[0] + seed) % 4 == 0}, BOARD[2]); p.put({q for q in side if q[0] > x + rx * .5}, BOARD[2]); p.put(rim(a | side, 0, 1), BOARD[3])
    p.put(a, CRUST[2]); inn = oval(x, y - h, rx - 2.4, ry - 1.6); p.put(a - inn, CRUST[1]); p.put({q for q in a - inn if (q[0] * 2 + q[1] + seed) % 5 < 2}, CRUST[0]); p.put(rim(a, 0, 1), CRUST[2]); p.put(inn, CRUST[1])
    if crown: return inn
    p.put(inn, 'b8443c' if seed % 2 else 'c87034'); p.put({q for q in inn if (q[0] + q[1] * 2) % 7 < 3}, CRUST[1]); p.put({q for q in inn if (q[0] - q[1] * 2) % 7 < 3}, CRUST[0]); p.put(rim(inn, 0, -1), CRUST[3]); return inn

def pies(p, x, y, s): pie(p, x - 9 * s, y - 4 * s, 10 * s, 4 * s, 4 * s, 1); pie(p, x + 10 * s, y - 3 * s, 10 * s, 4 * s, 4 * s, 2); pie(p, x, y + 1 * s, 12 * s, 4.8 * s, 5 * s, 3); steam(p, x, y - 6 * s, s * .8, 2)

def wheel_pie(p, x, y, s):
    """As big as a cartwheel: the crown is cut in its lid, and it steams by its slits."""
    inn = pie(p, x, y, 36 * s, 12 * s, 7 * s, 2, True); lid = oval(x, y - 7 * s, 36 * s, 12 * s)
    for i in range(44): a = i * math.tau / 44; m = oval(x + math.cos(a) * 34 * s, y - 7 * s + math.sin(a) * 10.8 * s, 2.7 * s, 1.9 * s); p.put(m, CRUST[1 + (math.sin(a) + math.cos(a) > .5)]); p.put(rim(m, -1, -1), CRUST[0]); p.put(rim(m, 1, 1), CRUST[3])
    y += 2 * s; p.tone(shrink(inn, 2), CRUST[:3], lambda a, b: .75 + math.hypot((a - x + 9) / 3, b - y + 11 * s) / 11)
    m = fill([(x - 12 * s, y - 5 * s, 1), (x - 14 * s, y - 13.4 * s, 1), (x - 6.6 * s, y - 9.6 * s, 1), (x, y - 16 * s, 1), (x + 6.6 * s, y - 9.6 * s, 1), (x + 14 * s, y - 13.4 * s, 1), (x + 12 * s, y - 5 * s, 1)]) & shrink(inn); p.put(shift(m, 1, 1) | near(m), CRUST[3]); p.put(m, CRUST[0]); p.put(rim(m, 0, -1) | rim(m, -1, 0), 'fff4cc'); p.put(rim(m, 0, 1) | rim(m, 1, 0), CRUST[1])
    for k in range(8): a = math.radians(22 + k * 45); u, v = x + math.cos(a) * 25 * s, y - 9 * s + math.sin(a) * 7.6 * s; l = oval(u, v, 3.2 * s, 1.3 * s) & inn; p.put(l, 'a8402c'); p.put(rim(l, 0, 1), CRUST[0]); p.put(rim(l, 0, -1), CRUST[3])
    steam(p, x - 20 * s, y - 14 * s, s * 1.1, 1); steam(p, x + 22 * s, y - 14 * s, s, 1)

def gourd(p, x, y, rx, ry):
    shade(p, x, y + ry * .8, rx, ry * .4); m = oval(x - rx * .42, y, rx * .6, ry) | oval(x + rx * .42, y, rx * .6, ry) | oval(x, y, rx * .7, ry * 1.04); p.swell(m, PUMPKIN, K)
    for k in (-.78, -.36, .36, .78): p.put(stroke([(x + k * rx * .3, y - ry * .86), (x + k * rx, y), (x + k * rx * .4, y + ry * .9)]) & m, PUMPKIN[3])
    t = brush([(x, y - ry * .8), (x + 1, y - ry * 1.15), (x + rx * .26, y - ry * 1.4)], rx * .2 + .8, rx * .16 + .8, rx * .2 + .8); p.ink(t, LEAF[1:], K, 1); l = fill([(x - 1, y - ry * .95), (x - rx * .5, y - ry * 1.2), (x - rx * .7, y - ry * .74), (x - rx * .3, y - ry * .72)]); p.ink(l, LEAF, K, 1)

def pumpkins(p, x, y, s): gourd(p, x + 9 * s, y - 7 * s, 8 * s, 6.4 * s); gourd(p, x - 4 * s, y - 8.5 * s, 13.5 * s, 10.5 * s); p.put({(round(x + 9 * s), round(y + 1.6 * s)), (round(x + 13 * s), round(y + 1 * s))}, ORANGE[2])

def oranges(p, x, y, s):
    shade(p, x, y, 12 * s, 4 * s)
    for n, up in ((4, 8), (3, 12), (2, 16)):
        for i in range(n): u, v = x + (i - (n - 1) / 2) * 6.2 * s, y - up * s; m = oval(u, v, 3.7 * s, 3.6 * s); p.swell(m, ORANGE, ORANGE[4]); p.put({(round(u + s), round(v - 2.4 * s))}, LEAF[3])
    for u, v, k in ((-11, 12, -1), (3, 20, 1), (12, 11, 1)): l = fill([(x + u * s, y - v * s), (x + (u + 3 * k) * s, y - (v + 2.6) * s), (x + (u + 5.4 * k) * s, y - (v + .6) * s), (x + (u + 2.6 * k) * s, y - (v - 1) * s)]); p.ink(l, LEAF, K, 1)
    b = fill([(x - 14 * s, y - 6.5 * s, 1), (x + 14 * s, y - 6.5 * s, 1), (x + 8.6 * s, y + 1.4 * s), (x, y + 2.8 * s), (x - 8.6 * s, y + 1.4 * s)]); p.swell(b, ['a8c4ec', '7894d0', '5068ac', '384880', '283058'], K); p.put({q for q in b if q[1] == round(y - 4.4 * s)}, 'f4dca0'); p.put(rim(b, 0, -1), 'dce8fc')

def seven(p, x, y, s):
    """One pan, and seven little bowls round it."""
    def bowl(a, b, c): r = oval(a, b, 5.2 * s, 2.6 * s); low = shift(r, 0, 2); p.put(near(r | low), K); p.put(low, LINEN[2]); p.put(r, LINEN[0]); p.put(oval(a, b, 3.6 * s, 1.6 * s), c)
    shade(p, x, y + 2, 24 * s, 9 * s)
    for a, b, c in ((-19, -9, LEAF[1]), (0, -12, 'fbe468'), (19, -9, BRASS[1])): bowl(x + a * s, y + b * s, c)
    a = oval(x, y, 19 * s, 7.4 * s); low = shift(a, 0, 3); h = box(round(x + 17 * s), round(y - 1), round(x + 31 * s), round(y + 1)); p.put(near(a | low | h), K); p.put(low, '3c3656'); p.put(a, '6c6688'); p.put(rim(a, 0, -1), 'a8a2c0'); p.put(h, '8a84a8')
    w = oval(x, y, 16.4 * s, 5.6 * s); p.put(w, MEAT[2]); p.put(rim(w, 0, -1), MEAT[3])
    for a, b, t in ((-11, -1, CRUST), (-5, -3, LEAF), (1, -3, CRUST), (8, -3, MEAT), (12, 0, LEAF), (-7, 2, MEAT), (-1, 1, LEAF), (5, 1, CRUST), (0, 4, MEAT), (-12, 2, LEAF)): r = oval(x + a * s, y + b * s, 2.9 * s, 1.5 * s) & w; p.put(r, t[2]); p.put(r - shift(r, 0, 1), t[1])
    for a, b, c in ((-24, 3, 'ffffff'), (-14, 11, '5a4048'), (3, 13, BERRY[2]), (19, 10, ORANGE[2])): bowl(x + a * s, y + b * s, c)
    steam(p, x, y - 7 * s, s)

def swan(p, x, y, s):
    """All sugar. Nobody will dare."""
    tray(p, x, y, 21 * s, 5.8 * s); neck = brush([(x - 9 * s, y - 6 * s), (x - 15 * s, y - 13 * s), (x - 8.6 * s, y - 19 * s), (x - 10 * s, y - 26 * s), (x - 15 * s, y - 25 * s)], 4.6 * s, 3.2 * s, 3.4 * s); body = fill([(x - 15 * s, y - 6 * s), (x - 7 * s, y - 11 * s), (x + 4 * s, y - 10 * s), (x + 17 * s, y - 14 * s), (x + 14 * s, y - 4 * s), (x + 4 * s, y + 1 * s), (x - 9 * s, y)]); p.put(near(neck | body), K); p.cel(neck, SUGAR, 1); p.swell(body, SUGAR, None); p.put(near(body) & neck, SUGAR[2])
    w = fill([(x - 6 * s, y - 7 * s), (x + 3 * s, y - 15 * s), (x + 16 * s, y - 19 * s), (x + 15 * s, y - 13 * s), (x + 11 * s, y - 7 * s), (x + 2 * s, y - 3 * s)]); p.put(near(w), SUGAR[4]); p.cel(w, SUGAR, 1)
    for i in range(3): p.put(stroke([(x + (-2 + i * 4) * s, y - (5 + i * 1.4) * s), (x + (6 + i * 3.4) * s, y - (10 + i * 1.6) * s), (x + (14 + i * .6) * s, y - (13 + i * 1.6) * s)]) & w, SUGAR[2])
    b = poly((x - 16 * s, y - 26 * s), (x - 21 * s, y - 23.4 * s), (x - 16 * s, y - 23 * s)); p.ink(b, ORANGE[1:], K, 1); p.put({(round(x - 14 * s), round(y - 25.4 * s))}, SUGAR[4])
    c = fill([(x - 14.6 * s, y - 27.6 * s, 1), (x - 15.4 * s, y - 32 * s, 1), (x - 12.8 * s, y - 30 * s, 1), (x - 11.4 * s, y - 33 * s, 1), (x - 10 * s, y - 30 * s, 1), (x - 7.4 * s, y - 32 * s, 1), (x - 8 * s, y - 27.6 * s, 1)]); p.ink(c, BRASS, K, 1)
    for u in (-14, -4, 7, 15): f = oval(x + u * s, y + 1.6 * s, 2.6 * s, 1.6 * s); p.put(f, 'f8c8d0'); p.put(rim(f, 0, -1), 'fff0f0'); p.put({(round(x + u * s), round(y + 1.4 * s))}, 'fbd070')

# Each menu's dishes, the furthest first: which, where, how large.
FAR, LEFT, RIGHT, NEAR = (94, 78, .62), (62, 97, .84), (127, 97, .84), (94, 117, 1.05)
COLD = lambda p, x, y, s: pot(p, x, y, s, 'cold')
WINE = lambda p, x, y, s: pot(p, x, y, s, 'wine')
MENUS = {
    'supper': ((bread, 94, 79, .66), (greens, *LEFT), (wheel, *RIGHT), (pot, 94, 115, 1.15)),
    'spring': ((bread, 94, 79, .66), (greens, *LEFT), (strawberries, *RIGHT), (roast, 94, 117, 1.1)),
    'summer': ((bread, 94, 79, .66), (melons, *LEFT), (COLD, 127, 97, .8), (fish, 94, 117, 1.15)),
    'autumn': ((wheel, 94, 79, .66), (roast, 61, 97, .8), (pies, 127, 97, .86), (pumpkins, 95, 119, 1.15)),
    'winter': ((WINE, 94, 80, .56), (oranges, *LEFT), (roast, 128, 97, .8), (pot, 94, 115, 1.15)),
    'seven': ((bread, 94, 79, .66), (greens, *LEFT), (wheel, *RIGHT), (seven, 92, 112, 1.3)),
    'crown': ((wheel, 122, 78, .52), (roast, 60, 96, .74), (fish, 129, 97, .76), (swan, 97, 84, .9), (wheel_pie, 94, 118, .98)),
}


# ---- the hall ------------------------------------------------------------------------------------------------------------

DOG = """
..KK....KK..
.KnnKKKKnnK.
KnNnmmmmnNnK
KNKmmmmmmKNK
KNKmkmmkmKNK
.KKmmmmmmKK.
..KmwwwwmK..
..KwwkkwwK..
...KwwwwK...""".strip('\n')

GREEN, MIXED = LEAF[1:4], (('ffd070', 'd8903c'), ('fff0dc', 'dcc4b0'), ('ec6850', 'a83840'))
SEASONS = {
    'spring': (GREEN, (('ffd4e0', 'e48ca8'), ('ffffff', 'd8d0e0'), ('fff0a0', 'dcb04c'))), 'summer': (GREEN, (('ffe05c', 'dc9430'), ('ffb04c', 'c86430'), ('fff8dc', 'e0c890'))),
    'autumn': (('f4b050', 'd07434', '94402c'), (('ec5c38', '9c2c30'), ('ffe08c', 'd89c40'), ('b8dc78', '6c9448'))), 'winter': (('7cb498', '3c7466', '28504e'), (('ffffff', 'b8cce8'), ('f04c48', 'a02838'), ('ffffff', 'b8cce8'))),
    'crown': (GREEN, (('ffe890', 'dc9c3c'), ('ffe890', 'dc9c3c'), ('f05c50', 'a42c3c'))),
}
def garlands(p, on, look=(GREEN, MIXED)):
    for i, (a, b, sag) in enumerate((((48, 8), (84, 8), 9), ((105, 8), (141, 8), 9), ((10, 14), (29, 9), 6), ((160, 9), (179, 14), 6))): garland(p, a, b, sag, on, i + 3, *look)

def garland(p, a, b, sag, on, seed, green, blooms):
    for i in range(27):
        t = i / 26; x, y = a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t + math.sin(t * math.pi) * sag; m = oval(x, y + rnd(i, seed) * 2, 2.6, 2.2) & on; p.put(near(m) & on, K)
    for i in range(27):
        t = i / 26; x, y = a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t + math.sin(t * math.pi) * sag; m = oval(x, y + rnd(i, seed) * 2, 2.6, 2.2) & on; p.put(m, green[1 + i % 2]); p.put(rim(m, -1, -1), green[0])
    for i in range(2, 26, 4): t = i / 26; x, y = a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t + math.sin(t * math.pi) * sag + 1; f = oval(x, y, 1.7, 1.6) & on; p.put(f, blooms[i // 4 % 3][0]); p.put(rim(f, 0, 1), blooms[i // 4 % 3][1])

def plate(p, x, z):
    u, v = at(x, z); r = 12.5 / z; shade(p, u, v, r, r * .4); a = oval(u, v, r, r * .4); p.put(near(a), K); p.put(a, SILVER[1]); p.put(rim(a, 0, -1), SILVER[0]); b = oval(u, v, r * .68, r * .26); p.put(b, SILVER[2]); p.put(b & shift(b, 1, 1), SILVER[1])

def cups(p):
    """One by each of the near plates, to be raised."""
    for k in (-1, 1): cup(p, *at(k * 53, 1.2), 1.3)

def cup(p, u, v, z):
    r, h = 5.2 / z, 15 / z; foot = oval(u, v, r * .8, r * .34); stem = box(round(u - .5), round(v - h * .5), round(u + .5) + 1, round(v)); c = fill([(u - r, v - h, 1), (u + r, v - h, 1), (u + r * .8, v - h * .55), (u, v - h * .38), (u - r * .8, v - h * .55)]); lip = oval(u, v - h, r, r * .36)
    p.put(near(foot | stem | c | lip), K); p.cel(foot, BRASS, 1); p.put(stem, BRASS[2]); p.cel(c, BRASS, 1); p.put(lip, BRASS[1]); p.put(oval(u, v - h + .3, r * .72, r * .24), CLOTH[3])

def hall():
    p = Plate(WIDE, TALL); t = p.torn(83, 11); n = noise(15, 83); flat = lambda x, y: n(x * .4, y * 1.8); p.inks = {K}; fires = ((59, 45), (129, 47)); lit = lambda x, y: min(math.hypot((x - a) / 1.25, y - b) for a, b in fires)
    wall = {q for q in t if q[1] < 61}; p.tone(wall, WALL, lambda x, y: .3 + lit(x, y) / 15 + flat(x, y) * .9 - .4)
    for x, y in wall:
        j = y // 9
        if y % 9 == 0 or (x + j % 2 * 9) % 18 == 0: p.step({(x, y)}, WALL, 1)
        elif y % 9 == 1 and (x * 5 + j) % 13 < 6: p.step({(x, y)}, WALL, -1)
    fl = {q for q in t if q[1] >= 61}; p.tone(fl, FLOOR, lambda x, y: .4 + lit(x, y - 8) / 23 + flat(x, y) * .8 - .4); p.step({q for q in fl if math.floor((q[0] - 94) / (q[1] - 21) * 3.1) != math.floor((q[0] - 93) / (q[1] - 21) * 3.1)}, FLOOR, 1)
    for x in (38, 150): w = window(p, x, t); p.tone(w, DUSK, lambda a, b: (b - 7) / 6.6 + (rnd(a // 5, b // 3) - .5) * .7); p.put({(x + 3, 13), (x - 4, 18)}, 'fff4dc'); leads(p, x, w)
    bn = fill([(83, 4, 1), (106, 4, 1), (106, 36, 1), (94.5, 41, 1), (83, 36, 1)]) & t; p.put(near(bn) & t, K); p.tone(bn, RED, lambda x, y: 1.35 + math.sin((x - 81) * .56) * .8); p.put({q for q in bn if q[1] in (6, 7) or q[0] in (84, 104)}, BRASS[2]); p.rows(89, 16, CROWN, {'l': BRASS[0], 'g': BRASS[1], 'G': BRASS[2]})
    garlands(p, t)
    for s in (-1, 1): side_chair(p, s, 1.86, 2.34, t); side_chair(p, s, 1.22, 1.56, t)
    w = OAK[1:]; bk = fill([(83, 64, 1), (83, 38, 1), (87, 35), (94.5, 33.6), (102, 35), (106, 38, 1), (106, 64, 1)]); p.ink(bk, w, K, 2); inn = box(86, 41, 103, 64); p.put(inn, CLOTH[2]); p.put(rim(inn, 0, -1) | rim(inn, -1, 0), CLOTH[3]); p.put({(x, y) for x, y in inn if (x + y) % 6 == 0 and (x - y) % 6 == 0}, CLOTH[0]); [p.ink(oval(x, 36.5, 2, 2), BRASS, K, 1) for x in (83.5, 105.5)]
    # the cloth, the crown's runner down it, and its fall at our end
    tb = quad(-90, 90, 1, 2.64); fr = box(3, 124, 185, 132); far = lambda x, y: .2 + math.hypot((x - 94) / 2.1, y - 74) / 36 + flat(x / 2, y) * .2 - .15
    p.put(near(tb | fr), K); p.tone(tb, LINEN, far); p.put(rim(tb, 0, -1), LINEN[0]); run = quad(-46, 46, 1, 2.64); p.tone(run, CLOTH, lambda x, y: .5 + far(x, y)); g = quad(-44, 44, 1, 2.64) - quad(-41.6, 41.6, 1, 2.64); p.put(g, BRASS[1])
    fold = lambda x, y: math.sin(x * .55) * 1.1 + .1; p.tone(fr, LINEN[1:3], fold); dr = {q for q in fr if 48 <= q[0] < 140}; p.tone(dr, CLOTH[1:3], fold); p.put({q for q in dr if q[0] in (50, 51, 136, 137) or q[1] == 130}, BRASS[2]); p.put(box(3, 124, 185, 125), LINEN[2]); p.put(box(48, 124, 140, 125), CLOTH[2])
    p.rows(69, 53, DOG, {'K': K, 'n': 'a8683c', 'N': '7a4a30', 'm': 'd89c5c', 'k': K, 'w': 'fff0d8'})
    for z in (1.7, 1.3): [plate(p, s * 73, z) for s in (-1, 1)]
    cups(p)
    candle(p, 59, 73, 7, t | tb); candle(p, 129, 73, 9, t | tb)
    keep = tb | fr | near(tb | fr); p.px = {q: c for q, c in p.px.items() if q in t or q in keep}; p.fringe(t, keep); return p

def laid(menu, bare):
    """What `menu` puts on the cloth, alone."""
    p = hall(); p.inks = set()
    if menu in SEASONS: garlands(p, shrink(p.torn(83, 11), 2), SEASONS[menu])
    for dish, x, y, s in MENUS[menu]:
        if y > 100: cups(p)
        dish(p, x, y, s)
    p.px = {q: c for q, c in p.px.items() if bare.px.get(q) != c}; return p


# ---- the stamps, 24 x 20 --------------------------------------------------------------------------------------------------

def ground(p, back, cloth):
    for y in range(20): p.put(box(0, y, 24, y + 1), back[min(len(back) - 1, y * len(back) // 13)])
    p.put(box(0, 13, 24, 20), cloth[1]); p.put(box(0, 13, 24, 14), cloth[0]); p.put(box(0, 18, 24, 20), cloth[2])
def feast_supper(p): ground(p, ('7c4a44', '945848', 'b06c4c'), LINEN); pot(p, 11.5, 15.6, .6)
def feast_spring(p): ground(p, ('b8dce0', 'd4ead8', 'eef4d0'), ('c8e08c', 'a4c868', '7ca44c')); berry(p, 17.6, 7.4, 4.4); berry(p, 7, 8.4, 5.4); berry(p, 14, 13, 4.6)
def feast_summer(p): ground(p, ('6cb4d8', '98d0e0', 'cce8e0'), ('fff0c0', 'f0d898', 'd4b070')); fish(p, 11.6, 14.6, .52)
def feast_autumn(p): ground(p, ('f0b070', 'f8c888', 'fce0a8'), ('d89458', 'b87444', '8c5236')); gourd(p, 11, 11, 8.6, 6.8); gourd(p, 19, 14.4, 4, 3.2)
def feast_winter(p):
    ground(p, ('34407c', '4a5894', '6878b0'), LINEN); p.put({(3, 3), (8, 6), (14, 2), (19, 5), (21, 9), (5, 9), (11, 4)}, 'ffffff'); oranges(p, 12, 16.4, .72)
def feast_seven(p): ground(p, ('5c6c94', '7488a8', '94a8bc'), LINEN); seven(p, 11.5, 11.5, .42)
def feast_crown(p): ground(p, ('8a2a38', 'a83a40', 'c04c44'), ('ffe49c', 'e0a850', 'a87038')); swan(p, 13, 16.8, .47)

if __name__ == '__main__':
    bare = hall(); bare.image().save(os.path.join(OUT, 'banquet.png'))
    for one in MENUS:
        laid(one, bare).image().save(os.path.join(OUT, 'banquet_%s.png' % one)); name = 'feast_' + one; setattr(works, name, globals()[name]); works.stamp(name).image().save(os.path.join(OUT, name + '.png'))

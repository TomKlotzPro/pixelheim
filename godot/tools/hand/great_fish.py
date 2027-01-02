"""The eight great fish one holds up before letting them go (features/trade_fishing/line_screen.gd), and what one holds them with.

python -B great_fish.py [folder]: draws great_fish.png and .json again from nothing, in assets/world/. Each fish twice: whole,
on its side, as it is held up (`held_`); and a stone's throw off, as it leaps (`leap_`). With them the hands it lies on, the one that has the rod and the one that winds, the reel,
and the box of what one puts on the hook. The waters are great_waters.py's; its shadow under them is the screen's own.
python -B great_fish.py look OUT.png lays the eight together."""
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[0:0] = [HERE + '/../portraits', HERE + '/../opening']  # before this folder: its kit.py is another
import sitter as S
from brushes import *
from PIL import Image
from hands_forge import WORLD, pack
from mine_things import GLOVE, LINE, glove, sleeve

GOLD = 'fff0b0 fbcf62 ee9c3a cc6a34 8f4038 56283a'.split()
PALE = 'fffbe8 f8ead0 e6cfb4 c9a898 957584 5c4a66'.split()
PIKE = 'eef0b4 b2ba62 768a48 4e6641 34493e 232f39'.split()
BOG = 'e2d6ae b3a67a 84805c 5c6250 3f4848 282f3c'.split()
SNOWED = 'fffdf4 f6dccc ea9f86 c4635a 7a5a78 41466e'.split()
NIGHT = 'f2fbf4 bfe6e4 7fb9cc 4d83ac 32568a 22305e'.split()
REEF = 'f2d8a8 cfa276 a07458 765244 523a42 33273a'.split()
STEELY = 'f6f6f0 cfd8e0 93a7c0 5f78a2 3c4f82 26305a'.split()
MOON = 'fbf6e8 e2e0dc bfc2cc 959ab0 6d708e 484a6c'.split()
WATER = '1b3a50'


class Fish:
    """A spine, how far the body goes over and under it, and every pixel's place on it: how far along (0 the nose), how far across (-1 the back)."""
    def __init__(s, w, h, spine, up, down):
        s.l = Layer(w, h); s.path = curve(spine, False, 60); s.up, s.down = up, down; s.n = len(s.path) - 1; s.at = {}; s.long = sum(math.dist(a, b) for a, b in zip(s.path, s.path[1:]))
        for i in range(s.n * 3 + 1):
            t = i / (s.n * 3)
            for a in (-1, 1):
                r = width(t, s.up if a < 0 else s.down)
                for k in range(int(r * 2) + 1):
                    x, y = s.spot(t, a * k / max(.5, r * 2)); q = (math.floor(x), math.floor(y))
                    if q not in s.at: s.at[q] = (t, a * k / max(.5, r * 2))
        s.m = set(s.at)
    def way(s, t):
        i = min(s.n - 1, int(t * s.n)); a, b = s.path[max(0, i - 2)], s.path[min(s.n, i + 3)]; d = math.dist(a, b) or 1; return (b[0] - a[0]) / d, (b[1] - a[1]) / d
    def spot(s, t, v):
        """Where (along, across) is, `v` beyond 1 being off the body."""
        f = max(0, min(1, t)) * s.n; i = min(s.n - 1, int(f)); a, b = s.path[i], s.path[i + 1]; u = f - i; x, y = a[0] + (b[0] - a[0]) * u, a[1] + (b[1] - a[1]) * u; ux, uy = s.way(t)
        r = width(max(0, min(1, t)), s.up if v < 0 else s.down) * v; over = (t - max(0, min(1, t))) * s.long
        return x - uy * r + ux * over, y + ux * r + uy * over
    def fin(s, cols, root, tips, rays=5, seed=1, tone=1.6):
        """A fin from a stretch of the edge `root` ((along, across) twice) to its tips, in pixels from each root's own end."""
        a, b = s.spot(*root[0]), s.spot(*root[1]); pts = [(*a, 1)] + [(a[0] + (b[0] - a[0]) * k + dx, a[1] + (b[1] - a[1]) * k + dy, 1) for k, dx, dy in tips] + [(*b, 1)]; m = poly(*pts); l = s.l
        l.ink(m, cols[2], LINE); foot = [s.spot(root[0][0] + (root[1][0] - root[0][0]) * k / 12, root[0][1] + (root[1][1] - root[0][1]) * k / 12) for k in range(13)]; d = max(math.hypot(*q[1:]) for q in tips)
        l.tone(m, cols, lambda x, y: tone + 1.5 * (1 - min(math.hypot(x - q[0], y - q[1]) for q in foot) / d), .5, (3, 3), seed)
        for i in range(1, rays + 1):
            k = i / (rays + 1); u = k * (len(tips) - 1); j = min(len(tips) - 2, int(u)) if len(tips) > 1 else 0; e = [(a[0] + (b[0] - a[0]) * q[0] + q[1], a[1] + (b[1] - a[1]) * q[0] + q[2]) for q in tips]; end = e[0] if len(e) == 1 else tuple(e[j][c] + (e[j + 1][c] - e[j][c]) * (u - j) for c in (0, 1))
            l.put(stroke([(a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k), end]) & m, cols[4 if i % 2 else 3])
        l.put(edge(m, -1, 0) & edge(m, 0, -1), cols[0]); return m
    def body(s, cols, belly=PALE, line=.5, j=.7, seed=3, low=.45):
        """Dark along the back, a long light under it, pale below `low`."""
        l = s.l; l.ink(s.m, cols[2], LINE)
        def f(x, y):
            t, v = s.at[x, y]
            return 3.9 if v < -.82 else 3.0 - (v + .82) * 1.2 if v < -.5 else .9 + abs(v + .42) * 2.4 if v < -.2 else 1.3 + (v + .2) * 1.6
        l.tone(s.m, cols, f, j, (9, 2), seed); pale = {q for q in s.m if s.at[q][1] > low + .1 * math.sin(s.at[q][0] * 9)}
        l.tone(pale, belly, lambda x, y: .2 + (s.at[x, y][1] - low) / (1 - low) * 2.9, .5, (9, 2), seed + 1); l.runs(s.m, 3); l.tidy(s.m)
    def scales(s, cols, long_=8.0, high=6, low=.5, frm=.24, to=.9):
        """Its rows of scales, each told by the shade of its round end, and quiet where the light is."""
        rows = {}
        for (x, y), (t, v) in s.at.items():
            if frm < t < to and -.84 < v < low:
                r = math.floor((v + 1) * high); u = t * s.long / long_ + (r % 2) * .5; a, b = (v + 1) * high - r - .5, u - math.floor(u)
                if abs((a * 2) ** 2 * .9 + ((b - .1) / .8) ** 2 - 1) < .24 and b > .3: rows[x, y] = v < -.12
        for q, deep in rows.items(): s.l.px[q] = cols[min(5, cols.index(s.l.px[q]) + 1)] if s.l.px[q] in cols else cols[3]
    def head(s, cols, gill=.23, eye=(.095, -.26), r=3.4, iris='e8c45a', mouth=((0, .1), (.05, .3), (.085, .34))):
        l = s.l; g = [s.spot(gill - .02, -.5), s.spot(gill + .018, -.16), s.spot(gill + .012, .35), s.spot(gill - .04, .74)]; cheek = {q for q in s.m if s.at[q][0] < gill - .03 + .05 * (1 - s.at[q][1] ** 2) and -.55 < s.at[q][1] < .62}
        l.tone(cheek, cols, lambda x, y: 1.1 + abs(s.at[x, y][1] + .3) * 1.9, .5, (7, 2), 8); l.tidy(cheek)
        arc = stroke(g) & s.m; l.put(arc, cols[3]); l.put({q for q in arc if s.at[q][1] > -.1}, cols[4]); l.put({(x - 1, y) for x, y in arc if -.3 < s.at[x, y][1] < .3} & s.m, cols[1])
        l.put(stroke([s.spot(*q) for q in mouth]) & grown(s.m), cols[5]); l.put(stroke([(lambda p: (p[0], p[1] + 1))(s.spot(*q)) for q in mouth]) & s.m, cols[1])
        x, y = s.spot(*eye); l.put(oval(x, y, r + 1, r + .8), cols[4]); l.put(oval(x, y, r, r), iris); l.put(oval(x + .2, y, r - .4, r - .6) - oval(x - .8, y - .9, r - 1, r - 1.2), mix(iris, cols[4], .45)); l.put(oval(x, y, r * .5, r * .5), '1a1420'); l.put({(math.floor(x - r * .4), math.floor(y - r * .5))}, 'fffbe8')
    def whisker(s, cols, frm, *pts, w=2.4):
        a = s.spot(*frm); m = brush([a] + [(a[0] + x, a[1] + y) for x, y in pts], w, w * .7, 1); s.l.ink(m, cols[1], LINE); s.l.put(edge(m, 0, 1), cols[3])
    def image(s): return s.l.image()


def grown(m): return m | near(m)


# ---- the eight -------------------------------------------------------------------

def button():
    """A goldfish from a fair, let go in a river by a child who thought it would like the room."""
    f = Fish(196, 112, [(18, 58), (70, 52), (122, 55), (160, 62)], (4, 24, 33, 30, 19, 9, 8), (4, 19, 28, 26, 16, 9, 8))
    f.fin(GOLD, ((.985, -1), (.985, 1)), [(0, 30, -32), (.2, 34, -22), (.45, 15, -2), (.8, 32, 22), (1, 24, 34)], 9, 4, 1.0)
    f.fin(GOLD, ((.30, -.9), (.80, -.9)), [(0, 4, -17), (.3, 6, -17), (.7, 8, -12), (1, 8, -8)], 11, 5, 1.2)
    f.fin(GOLD, ((.70, .9), (.82, .9)), [(.1, 6, 16), (1, 11, 11)], 4, 6, 1.0)
    f.body(GOLD, low=.5); f.scales(GOLD, 9.0, 6, .5, .26); f.head(GOLD, .25, (.11, -.28), 3.8)
    f.fin(GOLD, ((.42, .78), (.50, .84)), [(0, 4, 18), (1, 11, 13)], 4, 7, 1.0); f.fin(GOLD, ((.265, .34), (.285, .62)), [(0, 20, 9), (1, 17, 17)], 4, 8, .7)
    for p in ((.03, .55), (.06, .62)): f.whisker(GOLD, p, (-3, 5), (-2, 10), w=2)
    l = f.l; l.put({q for q in f.m if f.at[q][1] < -.55 and noise(q[0] / 11, q[1] / 7, 4) > .62}, 'fff4d8'); return l.image()                                 # some of it never turned


def lodger():
    """A pike. It had a pail of Bertil's once, and sent it back clean."""
    f = Fish(262, 74, [(8, 40), (70, 34), (150, 34), (222, 41)], (2.4, 7, 15, 17, 17, 15, 7), (3, 9, 15, 17, 16, 13, 6))
    f.fin(PIKE, ((.985, -1), (.985, 1)), [(0, 20, -20), (.3, 24, -12), (.5, 13, 0), (.7, 24, 14), (1, 19, 20)], 8, 4, 1.2)
    f.fin(PIKE, ((.76, -.9), (.90, -.9)), [(.1, 4, -16), (.6, 11, -14), (1, 11, -6)], 6, 5, 1.2); f.fin(PIKE, ((.76, .9), (.88, .9)), [(.1, 6, 15), (1, 12, 8)], 5, 6, 1.2)
    f.body(PIKE, low=.52)
    for i in range(54):                                                      # what one sees of it in the weed: pale drops, in rows
        t, v = .27 + .66 * ((i * .618) % 1), -.68 + 1.02 * ((i * .381 + .1) % 1); x, y = f.spot(t, v); m = oval(x, y, 2.6 + rnd(i, 1) * 1.6, 1.3 + rnd(i, 2) * .5) & f.m; f.l.put(m, 'd3d88c' if v < .05 else PIKE[0])
    f.head(PIKE, .265, (.145, -.42), 3.1, 'f0cf5c', ((.0, .12), (.07, .22), (.125, .3)))
    f.fin(PIKE, ((.29, .55), (.32, .8)), [(0, 17, 7), (1, 13, 14)], 4, 7, .9); f.fin(PIKE, ((.56, .86), (.61, .9)), [(0, 8, 12), (1, 14, 7)], 4, 8, .9); return f.image()


def passenger(hooked=True):
    """Older than the bridge. It has one hook in its lip, and has had for forty years."""
    f = Fish(330, 104, [(26, 46), (96, 42), (186, 46), (300, 58)], (11, 21, 25, 22, 17, 12, 7, 4), (11, 21, 27, 25, 17, 12, 8, 4))
    f.fin(BOG, ((.985, -1), (.985, 1)), [(0, 14, -15), (.5, 21, 0), (1, 13, 15)], 7, 4, 1.4); f.fin(BOG, ((.44, .92), (.95, .92)), [(0, 5, 10), (.5, 7, 12), (1, 10, 10)], 18, 6, 1.5)
    f.fin(BOG, ((.29, -.94), (.33, -.94)), [(.1, 3, -12), (1, 9, -7)], 3, 5, 1.2); f.body(BOG, low=.5, j=1.1)
    f.l.tone({q for q in f.m if f.at[q][0] > .2 and f.at[q][1] < .5 and noise(q[0] / 10, q[1] / 6, 9) > .6}, BOG, lambda x, y: 3.4 + f.at[x, y][1] * -.6, .8, (5, 2), 12); f.l.tidy(f.m)
    f.head(BOG, .205, (.085, -.5), 2.2, 'd8b85a', ((.0, .1), (.05, .26), (.105, .22)))
    f.fin(BOG, ((.215, .45), (.24, .72)), [(0, 22, 11), (1, 17, 19)], 4, 7, 1.1); f.fin(BOG, ((.42, .86), (.45, .9)), [(0, 9, 11), (1, 13, 7)], 3, 8, 1.1)
    f.whisker(BOG, (.02, -.2), (-13, 5), (-20, 18), (-15, 34), w=3); f.whisker(BOG, (.085, .3), (9, 14), (26, 21), (48, 19), w=3)
    x, y = f.spot(.02, .3)
    if hooked: barb = stroke([(x + 1, y - 3), (x - 4, y + 1), (x - 4, y + 6), (x, y + 8), (x + 3, y + 5)]); f.l.put(near(barb), LINE); f.l.put(barb, 'd06a48'); f.l.put(oval(x + 1.5, y - 3.5, 1.6, 1.6), 'f0a070')
    return f.image()


def knitted(l, x, y):
    """One of Gunnar's mittens, by its cuff."""
    R = 'f08a6a d6503f a8313f 742743'.split(); cuff = poly((x + 1, y + 6), (x + 10, y - 1), (x + 15, y + 5), (x + 6, y + 12)); hand = fill([(x + 7, y + 12), (x + 15, y + 5), (x + 24, y + 10), (x + 29, y + 20), (x + 25, y + 28), (x + 17, y + 27), (x + 11, y + 20)]); thumb = brush([(x + 18, y + 9), (x + 27, y + 9), (x + 31, y + 13)], 7, 7, 6)
    for m, k in ((thumb, .6), (hand, .2), (cuff, 0)): l.ink(m, R[1], LINE); l.tone(m, R, lambda a, b: k + (a - x - 8 + b - y - 4) / 13, .4, (3, 2), 5)
    l.put({q for q in hand if (q[0] + q[1]) % 4 == 0 and (q[0] - q[1]) % 4 < 2}, R[2]); l.put({q for q in cuff if (q[0] - q[1]) % 3 == 0}, 'f4e4c8'); l.put(stroke([(x + 13, y + 20), (x + 20, y + 15), (x + 26, y + 17)]) | stroke([(x + 14, y + 22), (x + 21, y + 17), (x + 27, y + 19)]), 'f4e4c8', hand)


def mitten(pair=False):
    """Out of the ice. Gunnar's mitten is on its near fin, and has been for eleven winters; the other, since he threw it in after."""
    f = Fish(226, 104, [(14, 46), (70, 41), (134, 43), (184, 48)], (4, 15, 22, 23, 18, 10, 7), (4, 15, 21, 22, 17, 10, 7))
    f.fin(SNOWED, ((.985, -1), (.985, 1)), [(0, 22, -22), (.25, 25, -14), (.5, 17, 0), (.75, 25, 16), (1, 20, 22)], 8, 4, 1.8)
    if pair: knitted(f.l, *f.spot(.36, .72))
    f.fin(SNOWED, ((.42, -.92), (.56, -.92)), [(.1, 5, -17), (1, 11, -8)], 6, 5, 2.4); f.fin(SNOWED, ((.80, -.9), (.84, -.9)), [(.2, 5, -7), (1, 8, -4)], 2, 6, 2.4); f.fin(SNOWED, ((.70, .9), (.80, .9)), [(.1, 6, 14), (1, 11, 8)], 4, 7, 1.6)
    l = f.l; cold = ['dfeef4', 'b4cbe0', '86a0c6', '5f739f', '4a5484', '343a62']; f.body(cold, SNOWED, low=.16)
    for i in range(46): t, v = .26 + .68 * ((i * .618) % 1), -.7 + .8 * ((i * .381) % 1); x, y = f.spot(t, v); l.put(oval(x, y, 1.5, 1.2) & f.m, 'fffaf0')
    f.head(cold, .235, (.105, -.28), 3.2, 'f2d27a'); f.fin(SNOWED, ((.52, .88), (.57, .9)), [(0, 6, 13), (1, 12, 8)], 3, 9, 1.4)
    f.fin(SNOWED, ((.25, .45), (.275, .72)), [(0, 15, 9), (1, 11, 15)], 3, 8, 1.2); knitted(l, *f.spot(.262, .6)); return l.image()


def pilot():
    """She has her own lights, in a row, and the year the lighthouse was out the boats followed them in."""
    f = Fish(216, 116, [(16, 60), (66, 56), (126, 57), (176, 60)], (4, 20, 29, 28, 20, 9, 6), (4, 20, 30, 29, 19, 9, 6))
    f.fin(NIGHT, ((.985, -1), (.985, 1)), [(0, 26, -32), (.2, 28, -24), (.5, 9, 0), (.8, 28, 24), (1, 26, 32)], 8, 4, 1.6)
    f.fin(NIGHT, ((.30, -.93), (.86, -.9)), [(0, 9, -24), (.14, 9, -16), (.5, 7, -7), (1, 6, -5)], 12, 5, 1.8); f.fin(NIGHT, ((.48, .93), (.88, .9)), [(0, 9, 20), (.2, 9, 13), (.6, 7, 6), (1, 6, 5)], 9, 6, 1.8)
    f.body(NIGHT, NIGHT, low=.6, j=.9); f.scales(NIGHT, 7, 8, .5, .28, .9); f.head(NIGHT, .25, (.11, -.2), 4.4, 'cfe6d8'); f.fin(NIGHT, ((.27, .1), (.29, .36)), [(0, 24, -2), (1, 22, 9)], 4, 8, .8); l = f.l
    for i in range(11):
        x, y = f.spot(.15 + i * .076, .42 + .1 * math.sin(i * .6)); l.put(oval(x, y, 3.2, 3.2) & f.m, NIGHT[4]); l.put(oval(x, y, 2.1, 2.1), 'ffe9a0'); l.put({(math.floor(x - .5), math.floor(y - .5))}, 'fffdf0')
    return l.image()


def cobbler():
    """It has been handing back boots for years. It only wants to know whose they are."""
    f = Fish(226, 124, [(20, 62), (70, 58), (130, 60), (178, 64)], (13, 31, 36, 32, 25, 14, 10), (15, 30, 34, 30, 22, 14, 10))
    f.fin(REEF, ((.985, -1), (.985, 1)), [(0, 20, -12), (.3, 28, -12), (.5, 30, 0), (.7, 28, 12), (1, 20, 12)], 8, 4, 1.4)
    f.fin(REEF, ((.28, -.93), (.86, -.9)), [(0, 0, -11), (.12, 2, -17), (.3, 3, -12), (.5, 4, -16), (.72, 6, -16), (1, 7, -5)], 13, 5, 1.5); f.fin(REEF, ((.66, .92), (.82, .9)), [(.1, 4, 15), (.8, 10, 13), (1, 9, 5)], 6, 6, 1.5)
    f.body(REEF, low=.62, j=1.0); l = f.l
    for i, (t, v, a, b) in enumerate(((.33, -.45, 11, 7), (.46, .05, 13, 7), (.58, -.5, 11, 6), (.70, -.02, 11, 6), (.82, -.4, 7, 5), (.38, .38, 8, 4), (.60, .42, 8, 3))): x, y = f.spot(t, v); m = {q for q in oval(x, y, a, b) if noise(q[0] / 4, q[1] / 3, i) > .28} & f.m; l.tone(m, REEF, lambda p, q: 3.1 + (q - y) / 9, .7, (4, 2), 20 + i)
    for i in range(40): t, v = .2 + .74 * ((i * .618) % 1), -.7 + 1.2 * ((i * .381) % 1); l.put({tuple(map(math.floor, f.spot(t, v)))}, REEF[0])
    l.tidy(f.m); f.head(REEF, .30, (.14, -.5), 4.0, 'e8a84a', ((-.005, .0), (.06, .18), (.135, .36))); lip = brush([f.spot(.0, .05), f.spot(.06, .3), f.spot(.125, .5)], 5, 5.4, 3) & grown(f.m); l.put(near(lip) & f.m, REEF[4]); l.tone(lip, 'f6d0b4 dfa48c b87868'.split(), lambda x, y: .6 + (x - f.spot(.0, .05)[0]) / 16, .3, (4, 2), 3); l.put(edge(lip, 0, 1), REEF[4]); l.put(stroke([f.spot(-.005, .0), f.spot(.06, .18), f.spot(.135, .36)]), REEF[5])
    f.fin(REEF, ((.315, .1), (.34, .5)), [(0, 25, 2), (.5, 29, 12), (1, 19, 17)], 6, 8, 1.0); x, y = f.spot(.06, .34)                                                                    # a lace, still tied
    lace = stroke([(x, y), (x - 3, y + 9), (x + 2, y + 16), (x - 1, y + 25)]); l.put(near(lace), LINE); l.put(lace, 'e0c08a'); l.put(box(int(x) - 2, int(y) + 25, 2, 3), '8f8aa0'); return l.image()


def needle():
    """It went through Brin's boat, in by one side and out by the other, and never said a word."""
    f = Fish(372, 132, [(94, 62), (160, 54), (236, 57), (318, 68)], (7, 20, 24, 20, 14, 8, 5), (5, 17, 22, 19, 13, 8, 5)); l = f.l
    f.fin(STEELY, ((.985, -1), (.985, 1)), [(0, 30, -42), (.16, 32, -36), (.5, 9, 0), (.84, 32, 34), (1, 30, 40)], 8, 4, 2.4); f.fin(STEELY, ((.24, -.93), (.40, -.93)), [(0, 14, -34), (.12, 20, -30), (.5, 10, -9), (1, 9, -4)], 7, 5, 2.6); f.fin(STEELY, ((.66, .92), (.76, .9)), [(.2, 9, 14), (1, 11, 5)], 4, 6, 1.6)
    a, b = f.spot(0, -.62), f.spot(0, .3); bill = poly((a[0] + 3, a[1]), (8, 73), (8, 75), (b[0] + 3, b[1] + 1)); l.ink(bill, STEELY[2], LINE); l.tone(bill, STEELY, lambda x, y: 1.0 + (y - a[1] - (a[0] - x) * .14) / 3.2, .3, (12, 2), 4)
    f.body(STEELY, low=.18); l.runs(f.m, 5); f.head(STEELY, .2, (.075, -.2), 4.6, 'd8d4c0', ((.0, .5), (.05, .6), (.1, .55))); f.fin(STEELY, ((.225, .5), (.275, .74)), [(0, 34, 30), (.4, 32, 34), (1, 12, 22)], 5, 8, 1.2); return l.image()


def sunday():
    """She lies on the water at noon with one fin up, and hasn't an enemy in the world."""
    f = Fish(196, 222, [(20, 112), (60, 108), (110, 108), (150, 112)], (12, 42, 56, 57, 50, 40), (14, 42, 55, 56, 50, 40)); l = f.l
    f.fin(MOON, ((.68, -.93), (.90, -.93)), [(.1, 24, -46), (.3, 31, -46), (.9, 20, -26), (1, 10, -8)], 6, 5, 1.8); f.fin(MOON, ((.68, .93), (.90, .93)), [(.1, 24, 46), (.3, 31, 46), (.9, 20, 26), (1, 10, 8)], 6, 6, 2.2)
    f.fin(MOON, ((.97, -1), (.97, 1)), [(0, 10, 4), (.16, 17, 2), (.3, 15, 0), (.44, 20, 0), (.58, 16, 0), (.72, 20, 0), (.86, 15, 0), (1, 9, -4)], 11, 4, 2.0); f.body(MOON, low=.66, j=1.1)
    for i in range(34): t, v = .3 + .64 * ((i * .618) % 1), -.8 + 1.5 * ((i * .381) % 1); x, y = f.spot(t, v); m = oval(x, y, 2 + rnd(i, 1) * 3, 1.4 + rnd(i, 2) * 2) & f.m; l.put(m, MOON[1] if v < .2 else MOON[0])
    f.head(MOON, .255, (.125, -.18), 4.8, 'cfc8b0', ((-.02, -.02), (.03, .05), (.055, .1))); f.fin(MOON, ((.285, -.02), (.30, .2)), [(0, 22, -9), (1, 20, 6)], 4, 8, 1.4)
    for i in (0, 1, 2): l.put(stroke([f.spot(.33 + i * .1, .5 + .04 * i), f.spot(.40 + i * .1, .58), f.spot(.47 + i * .1, .5)]) & f.m, MOON[3])
    return l.image()


EIGHT = {'button': button, 'lodger': lodger, 'passenger': passenger, 'mitten': mitten, 'pilot': pilot, 'cobbler': cobbler, 'needle': needle, 'sunday': sunday}


# ---- what one holds them with ----------------------------------------------------

def leaping(im):
    """The same a stone's throw off, out of the water for a moment: going up, over, and down."""
    out = []; side = 0
    for deg in (34, 4, -36):
        r = im.rotate(deg, Image.NEAREST, expand=True); w, h = r.width // 2, r.height // 2; small = Image.new('RGBA', (w, h)); d, e = small.load(), r.load()
        for x in range(w):
            for y in range(h):
                q = [e[x * 2 + a, y * 2 + b] for a in (0, 1) for b in (0, 1)]; full = [c for c in q if c[3]]
                if len(full) > 1: d[x, y] = max(full, key=lambda c: (full.count(c), sum(c[:3])))
        out.append(small); side = max(side, w, h)
    whole = []
    for s in out: one = Image.new('RGBA', (side, side)); one.paste(s, ((side - s.width) // 2, (side - s.height) // 2)); whole.append(one)
    return whole, (side // 2, side // 2)


def hold():
    """The hand that has the rod, above the reel."""
    l = Layer(190, 210); x, y = 150, 40; sleeve(l, (x - 8, y + 10), (x - 28, y + 46), (x - 62, y + 104), (x - 92, y + 190)); glove(l, x, y, -62); return l.image()


CANE = 'f4dc9a d9ab5c a8743c 704a34 43303a'.split()


def crank():
    """The other, round and round, a quarter of a turn a picture. Its foot is the reel's middle."""
    out = []
    for i in range(6):
        l = Layer(150, 230); cx, cy = 34, 34; a = math.tau * i / 6; x, y = cx + math.cos(a) * 9, cy + math.sin(a) * 9
        sleeve(l, (x + 8, y + 10), (x + 24, y + 44), (x + 42, y + 104), (x + 56, y + 210)); m = brush([(cx, cy), (x, y)], 3, 3, 3); l.ink(m, S.BRASS[1], LINE); l.ink(brush([(x, y), (x + 4, y + 1)], 4, 4, 4), S.WOOD[1], LINE); glove(l, x + 4, y + 2, 8); out.append(l.image())
    return out


def reel():
    l = Layer(36, 36); m = oval(18, 18, 13, 13); l.ink(m, CANE[2], LINE); l.tone(m, CANE, lambda x, y: .8 + math.hypot(x - 13, y - 12) / 6, .5, (4, 2), 3); l.put(m - oval(18, 18, 11.6, 11.6), S.BRASS[1]); l.put(edge(m, -1, 0) | edge(m, 0, -1), S.BRASS[0]); l.put(edge(m, 1, 0) | edge(m, 0, 1), S.BRASS[3])
    for i in range(6): a = math.tau * i / 6 + .3; l.put(oval(18 + math.cos(a) * 7.2, 18 + math.sin(a) * 7.2, 1.7, 1.7), CANE[4])
    o = oval(18, 18, 3, 3); l.ink(o, S.BRASS[1], LINE); l.put(edge(o, -1, 0) | edge(o, 0, -1), S.BRASS[0]); return l.image()


def cradle(right):
    """A hand under it, palm up, and the sleeve that hangs from it."""
    l = Layer(150, 200); x, y = (60, 30) if right else (90, 30); d = 1 if right else -1; sleeve(l, (x + d * 4, y + 12), (x + d * 15, y + 50), (x + d * 30, y + 110), (x + d * 38, y + 190))
    palm = fill([(x - 15, y - 2), (x - 9, y - 7), (x + 9, y - 7), (x + 15, y - 2), (x + 11, y + 9), (x, y + 14), (x - 11, y + 9)]); l.ink(palm, GLOVE[1], LINE); l.put(edge(palm, 0, -1), GLOVE[0]); l.put({q for q in palm if q[1] > y + 6}, GLOVE[2])
    for i in (-9, -3, 3, 9): f = brush([(x + i, y + 3), (x + i * 1.12, y - 8)], 5.4, 5.2, 4.6); l.ink(f, GLOVE[1], LINE); l.put(edge(f, -1, 0), GLOVE[0]); l.put(edge(f, 1, 0), GLOVE[2])
    return l.image()


def box_():
    """Pike's own tackle box, open: nine places, and a smell one can nearly see."""
    l = Layer(213, 34); m = box(1, 1, 211, 32); l.ink(m, S.WOOD[2], LINE); l.tone(m, S.WOOD, lambda x, y: 1.6 + y / 30 + x / 400, .8, (20, 2), 4); l.runs(m, 5); l.put(box(1, 1, 211, 1), S.WOOD[0])
    for i in range(9): n = box(5 + i * 23, 5, 21, 21); l.put(n, '2b1f37'); l.put(box(5 + i * 23, 5, 21, 1), '1c1228'); l.put(box(5 + i * 23, 25, 21, 1), S.WOOD[1])
    for x in (8, 200): l.put(box(x, 28, 5, 3), S.BRASS[1]); l.put(box(x, 28, 5, 1), S.BRASS[0])
    return l.image()


ABOVE = {'button': (26, 6.4, GOLD, 'fff4d8'), 'lodger': (32, 5, PIKE, '3c5436'), 'passenger': (52, 8, BOG, '3f4848'), 'mitten': (28, 5.6, 'dfeef4 a9c0dc 7f95bc 5f739f 4a5484 343a62'.split(), 'd6503f'), 'pilot': (24, 5.6, NIGHT, 'ffe9a0'), 'cobbler': (30, 9, REEF, '5a4440'), 'needle': (46, 5.4, STEELY, 'cfd8e0'), 'sunday': (26, 19, MOON, 'fbf6e8')}


def above(name, pair=False):
    """It from the bank, as small as the people on it: its back going by under the water, its tail one way and the other."""
    long_, thick, cols, mark = ABOVE[name]; out = []; cx, cy = 40, 22
    for frame in range(4):
        l = Layer(80, 44); x0 = cx - long_ // 2; body, tail, fins = {}, set(), set()
        for x in range(long_):
            t = x / long_; y = cy + math.sin(frame * math.pi / 2 - t * 4.6) * t * 2.6; r = math.sqrt(max(.1, 1 - (t * 2 - 1) ** 2)) if name == 'sunday' else width(t, (.3, .8, 1, .92, .66, .3, .2, .7)) if t < 1 else .7
            for v in range(-math.ceil(thick * r / 2), math.ceil(thick * r / 2) + 1):
                if abs(v) <= thick * r / 2 and not (t > .93 and abs(v) < 1): (tail.add((x0 + x, round(y) + v)) if t > .88 and name != 'sunday' else body.__setitem__((x0 + x, round(y) + v), (t, v / (thick * r / 2 + .01))))
        k = .74 if name == 'sunday' else .27; rx = x0 + long_ * k; reach = thick * {'sunday': .5, 'mitten': .7}.get(name, .45); back = 0 if name == 'sunday' else 4     # its fins laid back: straight out, they are wings
        for d in (-1, 1): fins |= poly((rx - 1, cy + d * thick * .36), (rx + 3, cy + d * thick * .36), (rx + 5 + back, cy + d * (thick * .36 + reach)), (rx + 3 + back, cy + d * (thick * .36 + reach)))
        whole = set(body) | tail | fins; l.put(shift(whole, 1, 3), '16303c'); l.put(near(whole), mix(cols[3], '1f4a5e', .65)); l.put(tail | fins, cols[2]); l.put({q for q in tail | fins if (q[0] + q[1]) % 3 == 0}, cols[3])
        for q, (t, v) in body.items(): l.put({q}, cols[2 if v < -.1 else 3])
        l.put({q for q, (t, v) in body.items() if -.5 < v < -.05 and .06 < t < .8}, cols[1])
        if name == 'button': l.put({q for q, (t, v) in body.items() if .05 < t < .14 or .42 < t < .56 and v > -.2}, mark)
        if name in ('lodger', 'passenger', 'cobbler'): l.put({q for q, (t, v) in body.items() if int(t * 9) % 2 and abs(v) > .25 and .2 < t < .8}, mark)
        if name == 'mitten': l.put(box(int(rx) + 3 + back, int(cy + thick * .36 + reach) - 2, 4, 4), mark); l.put(box(int(rx) + 3 + back, int(cy + thick * .36 + reach) - 2, 4, 1), 'f4e4c8')
        if name == 'mitten' and pair: l.put(box(int(rx) + 3 + back, int(cy - thick * .36 - reach) - 1, 4, 4), mark); l.put(box(int(rx) + 3 + back, int(cy - thick * .36 - reach) - 1, 4, 1), 'f4e4c8')
        if name == 'pilot': l.put({(x0 + 3 + i * 3, cy + (i % 2)) for i in range(6)}, mark)
        if name == 'passenger':
            for d in (-1, 1): l.put(stroke([(x0, cy + d), (x0 - 4, cy + d * 5), (x0 + 2, cy + d * 9)]), cols[1])
        if name == 'needle': l.put(box(x0 - 15, cy, 16, 1), cols[1]); fin = poly((cx - 8, cy), (cx - 2, cy), (cx - 1, cy - 9)); l.ink(fin, cols[3], LINE); l.put(edge(fin, -1, 0), cols[1])
        if name == 'sunday':
            fin = poly((cx + 3, cy), (cx + 11, cy), (cx + 11, cy - 15), (cx + 8, cy - 15)); l.ink(fin, cols[1], LINE); l.put(edge(fin, -1, 0), cols[0]); l.put(edge(fin, 1, 0), cols[3])
            gull = oval(cx + 9, cy - 18, 4.4, 2.8) | oval(cx + 5, cy - 20.4, 2, 2); l.ink(gull, 'fffdf4', LINE); l.put({q for q in gull if q[1] > cy - 18 and q[0] > cx + 7}, 'b4bccc'); l.put({(cx + 2, cy - 20), (cx + 3, cy - 20)}, 'eeb04a')                                # asleep on it
        out.append(l.image())
    return out


def tiny(im, wide=26):
    """The same on its page of the notebook, as wide as a find is there."""
    k = im.width / wide; high = round(im.height / k); d = im.load(); l = Layer(28, 28); here = {}
    for x in range(wide):
        for y in range(min(26, high)):
            q = [d[min(im.width - 1, int((x + a / 4) * k)), min(im.height - 1, int((y + b / 4) * k))] for a in range(4) for b in range(4)]; on = [c[:3] for c in q if c[3]]
            if len(on) > 7: here[x + 1, y + (28 - min(26, high)) // 2] = '%02x%02x%02x' % max(on, key=lambda c: (on.count(c), sum(c)))
    l.ink(set(here), cols_dark, LINE)
    for q, c in here.items(): l.put({q}, c)
    return l.image()


cols_dark = '2b1f37'


def pliers():
    """Pike's own hand, and what it has had in its pocket for forty years. Its foot is where they bite."""
    l = Layer(190, 150); SKIN = 'f4c8a0 dc9f78 b0705c 7c4a4c'.split(); WOOL = '7f8a78 5f6c64 46524f 323c42 242a34'.split(); x, y = 14, 20; arm = brush([(x + 58, y + 12), (x + 100, y + 50), (x + 172, y + 122)], 21, 27, 36); l.ink(arm, WOOL[2], LINE); l.tone(arm, WOOL, lambda a, b: 1.2 + (b - y - 10 - (a - x - 58) * .95) / 13, .8, (4, 6), 5); cuff = brush([(x + 55, y + 9), (x + 62, y + 16)], 24, 24, 24); l.ink(cuff, WOOL[1], LINE); l.tone(cuff, WOOL, lambda a, b: .8 + (b - y - 6) / 16, .6, (2, 5), 6)
    for d in (-1, 1): arm_ = brush([(x, y + d), (x + 14, y + d * 3), (x + 30, y + 3 + d * 6)], 3.4, 4, 4); l.ink(arm_, S.STEEL[2] if hasattr(S, 'STEEL') else '8a90a8', LINE); l.put(edge(arm_, 0, -1), 'e6ecf0')
    o = oval(x + 13, y, 2.4, 2.4); l.ink(o, 'c8ccd8', LINE); palm = fill([(x + 24, y - 6), (x + 42, y - 9), (x + 57, y + 2), (x + 56, y + 17), (x + 40, y + 19), (x + 26, y + 12)]); l.ink(palm, SKIN[1], LINE); l.tone(palm, SKIN, lambda a, b: .4 + (b - y + 8) / 13, .6, (4, 2), 7)
    for i, k in enumerate((-5, 0, 5, 10)): f = brush([(x + 40, y + k), (x + 30 - i % 2, y + k - 1), (x + 24, y + k + 1)], 6, 5.6, 4.8); l.ink(f, SKIN[1], LINE); l.put(edge(f, 0, -1), SKIN[0]); l.put(edge(f, 0, 1), SKIN[2])
    return l.image()


def hung():
    """The hook, on a nail over his bench. Forty years, and it has kept its point."""
    l = Layer(15, 17); l.put(box(6, 1, 3, 3), LINE); l.put(box(7, 2, 1, 1), 'c8ccd8'); barb = stroke([(7, 3), (7, 9), (6, 12), (3, 13), (1, 10), (2, 8)]); l.put(near(barb), LINE); l.put(barb, 'd06a48'); l.put({(7, 4), (7, 5), (2, 8)}, 'f6b080'); return l.image()


def slate(im, cm):
    """Pike's own way of writing down a fish: whoever held it, and it, in chalk, on one scale (40 pixels to somebody of a metre seventy)."""
    l = Layer(128, 62); m = box(1, 1, 126, 60); l.ink(m, S.WOOD[2], LINE); l.tone(m, S.WOOD, lambda x, y: 1.4 + (x + y) / 90, .6, (14, 2), 4); l.put(edge(m, 0, -1) | edge(m, -1, 0), S.WOOD[0]); s = box(5, 5, 118, 52); l.tone(s, '4a5262 3d4454 333a49'.split(), lambda x, y: .8 + (y - x * .2) / 40, .8, (22, 3), 7); l.runs(s, 6); l.put(edge(s, 0, -1) | edge(s, -1, 0), LINE)
    chalk, dust = 'f2efe2', '8a92a0'; you = oval(22, 17.5, 4, 4.4) | poly((18, 23), (26, 23), (28, 26), (29, 36), (27, 36), (26, 29), (26, 41), (18, 41), (18, 29), (17, 36), (15, 36), (16, 26)) | box(18, 41, 3, 13) | box(23, 41, 3, 13) | box(25, 34, 6, 6)
    rim = near(you) ; l.put(you, dust); l.put(rim - box(0, 54, 60, 9), chalk); l.put(box(10, 54, 108, 1), dust)
    w = round(cm * 40 / 170); h = max(3, round(im.height * w / im.width)); d = im.resize((im.width, im.height)).load(); on = set()
    for x in range(w):
        for y in range(h):
            q = [d[min(im.width - 1, int((x + a) * im.width / w)), min(im.height - 1, int((y + b) * im.height / h))][3] > 0 for a in (.2, .5, .8) for b in (.2, .5, .8)]
            if sum(q) > 3: on.add((x + 42 + (72 - w) // 2, y + 53 - h - max(0, (36 - h) // 2)))
    l.put(on, dust); l.put(near(on), chalk); return l.image()


CM = {'button': 104, 'lodger': 131, 'passenger': 243, 'mitten': 118, 'pilot': 97, 'cobbler': 139, 'needle': 296, 'sunday': 228}


def pieces():
    out = {'hold': ([hold()], (150, 40)), 'crank': (crank(), (34, 34)), 'reel': ([reel()], (18, 18)), 'cradle_l': ([cradle(False)], (90, 30)), 'cradle_r': ([cradle(True)], (60, 30)), 'box': ([box_()], (106, 17))}
    for name, draw in EIGHT.items(): im = draw(); out['held_' + name] = ([im], (im.width // 2, im.height // 2)); out['leap_' + name] = leaping(im); out['sign_' + name] = (above(name), (40, 22)); out['small_' + name] = ([tiny(im)], (0, 0)); out['slate_' + name] = ([slate(im, CM[name] * (.72 if name == 'sunday' else 1))], (64, 31))
    out['held_passenger_free'] = ([passenger(False)], out['held_passenger'][1]); out['held_mitten_pair'] = ([mitten(True)], out['held_mitten'][1]); out['sign_mitten_pair'] = (above('mitten', True), (40, 22)); out['pliers'] = ([pliers()], (14, 20)); out['hook'] = ([hung()], (7, 8))
    return out


def look(out):
    ims = [f() for f in EIGHT.values()]; sheet = Image.new('RGBA', (760, 560), (38, 58, 78, 255)); x = y = row = 0
    for im in ims:
        if x + im.width > 760: x, y, row = 0, y + row, 0
        sheet.alpha_composite(im, (x, y)); x += im.width; row = max(row, im.height)
    sheet.resize((1520, 1120), 0).convert('RGB').save(out)


if __name__ == '__main__':
    if sys.argv[1:2] == ['look']: look(sys.argv[2]); sys.exit()
    pack('great_fish', pieces(), sys.argv[1] if len(sys.argv) > 1 else WORLD, 1400)

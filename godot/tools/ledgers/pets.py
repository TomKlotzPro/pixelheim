"""Hortense's shop from the inside, 188 x 92, for the page where the little ones are chosen (PetsScreen): planks, a lantern, the half
door open on the street, and a bed of straw with nobody drawn in it: whoever is for sale lies there alive. Somebody has been at the
broom. `python pets.py` paints it into the game, then `python facts.py`."""
import math, os
from ink import *
from places import BRASS, OAK, IRON
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../assets/ui/book/ledger'); K = '24121e'
WALL = ['dc9c5c', 'b87848', '8e5640', '684038', '4a2e38', '342436']
STRAW = ['fff2b4', 'f8d878', 'e0ac50', 'b47c3c', '7c5034', '503430']
WICKER = ['e8b878', 'bc8048', '8a5438', '583430']

def view():
    p = Plate(188, 92); t = p.torn(53, 9); lamp = (44, 26); grain = noise(7, 11); lit = lambda x, y: math.hypot((x - lamp[0]) / 1.5, y - lamp[1])
    # the wall: planks, each its own board
    board = lambda x: (x + 3) // 13
    p.tone(t, WALL, lambda x, y: .55 + lit(x, y) / 24 + (rnd(board(x), 4) - .5) * .7 + (grain(x, y * .3) - .5) * .8)
    p.step({q for q in t if (q[0] + 3) % 13 == 0}, WALL, 1); p.step({q for q in t if (q[0] + 3) % 13 == 1}, WALL, -1)
    p.put({q for q in t if rnd(board(q[0]), q[1] // 5, 9) > .93 and (q[0] + 3) % 13 in (5, 6) and q[1] % 5 in (1, 2)}, WALL[4])
    bm = box(0, 8, 188, 15) & t; p.tone(bm, OAK, lambda x, y: .5 + lit(x, y) / 26 + (y - 8) * .22); p.put(rim(bm, 0, 1), K); p.put(rim(bm, 0, -1) & t, OAK[1])
    # the half door, the street in the sun behind it
    d = box(143, 20, 172, 84) & t; p.put(near(d) | near(near(d) | d), K); p.put(box(141, 18, 174, 20) | box(141, 18, 143, 84) | box(172, 18, 174, 84), OAK[2]); p.put(box(141, 18, 174, 19), OAK[1])
    day = box(143, 20, 172, 52); p.put(day, 'cfe6d8'); p.put({q for q in day if q[1] > 33 + 2 * math.sin(q[0] * .4)}, 'a9c97a'); p.put({q for q in day if q[1] > 43}, 'f0dca8'); p.put(oval(150, 33, 5, 5) & day, '78a45c'); p.put(oval(149, 31.6, 3, 2.6) & day, '98c070'); p.put(box(150, 36, 151, 44), '7a5a40')
    p.put(poly((159, 34), (165, 27), (171, 34)) & day, 'cc6a4c'); p.put(box(160, 34, 171, 43) & day, 'f2e2c0'); p.put(box(164, 37, 167, 43), '7a4c3c')
    low = box(143, 53, 172, 84); p.put(box(142, 51, 173, 54), 'e4f0ee'); p.put(box(142, 53, 173, 54), '7c98b4'); p.tone(low - box(142, 51, 173, 54), ['7ca8cc', '5580ac', '39508a', '28295a'], lambda x, y: .7 + (x - 143) / 16 + (1 if (x - 143) % 7 == 0 else 0)); p.put(box(143, 60, 172, 62) | box(143, 74, 172, 76), IRON[2]); p.put(box(143, 60, 172, 61) | box(143, 74, 172, 75), IRON[1])
    p.veil(poly((143, 50), (143, 21), (96, 84), (150, 84)) & t - d, 'ffe8b0', .13)
    # a shelf: a brush, a jar, a bowl
    s = box(72, 38, 126, 41) & t; p.put(near(s), K); p.put(s, OAK[1]); p.put(rim(s, 0, 1), OAK[3])
    p.ink(oval(82, 34.5, 4, 3.6) | box(80, 29, 85, 32), ['e8f4e4', 'a4ccc0', '6c98a0', '48647c'], K, 1); p.put(box(80, 28, 85, 30), 'c88450'); p.ink(poly((92, 32), (106, 32), (103, 38), (95, 38)), ['f08a68', 'cc5644', '943440', '6a2434'], K, 1)
    p.ink(box(111, 34, 121, 36), OAK, K, 1); p.put({(x, y) for x in range(112, 121, 2) for y in (36, 37)}, 'fff0c8')
    # the broom, chewed
    p.put(near(line((134, 24), (130, 66))), K); p.put(line((134, 24), (130, 66)), OAK[1]); b = poly((126, 66), (134, 66), (136, 80), (122, 80)); p.put(near(b), K); p.tone(b, STRAW, lambda x, y: 1.6 + (x - 124) / 7 + (x % 2) * .8); p.put(box(126, 66, 135, 68), 'b83a38'); p.put({q for q in b if q[1] > 75 and rnd(q[0], 3) > .5}, K)
    # a hurdle at the back, the lantern over it
    h = box(4, 52, 122, 74) & t; p.put(near(h) & t, K); p.tone(h, WICKER, lambda x, y: .5 + lit(x, y) / 42 + (1 if ((x // 6) + (y // 3)) % 2 else 0) + (.8 if y % 3 == 2 else 0))
    for x in range(8, 122, 12): st = box(x, 47, x + 3, 76) & t; p.put(near(st) & t, K); p.put(st, WICKER[1]); p.put({q for q in st if q[0] == x}, WICKER[0])
    x, y = lamp; p.put(box(x, 14, x + 1, y - 7), K); p.ink(poly((x - 5, y - 3), (x, y - 8), (x + 1, y - 8), (x + 6, y - 3)), BRASS, K, 1); g = box(x - 3, y - 2, x + 4, y + 8); p.put(near(g), K); p.put(g, 'ffd468'); p.put(oval(x + .5, y + 3.5, 2.2, 3.4), 'fffbe0'); p.put({q for q in g if q[0] in (x - 3, x + 3)}, 'f0a040'); p.ink(box(x - 4, y + 9, x + 5, y + 11), BRASS, K, 1)
    for r, k in ((30, .08), (20, .1), (12, .14)): p.veil(oval(x + .5, y + 3, r, r * .85) & t - g, 'ffc45c', k)
    # the straw, a hollow in its middle that somebody has already chosen
    top = lambda x: 70 + 5.5 * math.exp(-((x - 80) / 34) ** 2) - 3 * math.sin(x / 13) - 1.4 * math.sin(x / 4.3) + abs(x - 80) * .03
    m = {q for q in t if q[1] >= top(q[0]) and q[0] < 178}; n = noise(3, 5); p.put(near(m) & t, STRAW[4])
    p.tone(m, STRAW, lambda x, y: 1.1 + lit(x, y) / 60 + (n(x, y * 2) - .5) * 1.9 + (y - top(x)) * .05 - (.9 if y - top(x) < 1.4 else 0))
    for i in range(70):
        a, c = 6 + rnd(i, 1) * 168, rnd(i, 2); b = top(a) + 1 + c * 18; e = rnd(i, 3) * 7 - 3.5; p.put(line((a, b), (a + 5 + rnd(i, 4) * 4, b + e)) & t, STRAW[0 if rnd(i, 5) > .6 else 1 if rnd(i, 5) > .3 else 3])
    p.px = {q: c for q, c in p.px.items() if q in t}; p.fringe(t); return p

if __name__ == '__main__': view().image().save(os.path.join(OUT, 'pets.png'))

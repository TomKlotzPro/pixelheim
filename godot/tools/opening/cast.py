"""Who lives on the roofs: the cat, before and after; and at her window an old woman with a braid gone white."""
from paint import *
CATS = {'dusk': 'ffd49c f59a4a d8743a 9c4a3c 5e2f42'.split(), 'fire': 'ffe48c ff9c40 d8602e 8c3530 4a2036'.split()}
def cat(t=0, look=0, c='dusk'):
    """From behind, on the ridge, watching the mount: 40 x 56, its seat on row 34. `t` swings the tail, `look` turns the head."""
    p = Pic(40, 56); O = CATS[c]; s = math.sin(2 * math.pi * t); D = lambda *q: [(x * 1.3, y * 1.25, *r) for x, y, *r in q]
    b = p.ink(fill(D((15, 9), (20, 12.6), (22, 19), (23.4, 27.6, 1), (6.6, 27.6, 1), (8, 19), (10, 12.6))), O[1]); p.put(b - shift(b, -4, 0), O[2]); p.put(b - shift(b, -1, 0), O[3]); p.put(b - shift(b, 1, 0), O[0])
    for y in (14.6, 18, 21.6): p.put(brush(D((11.6, y - .7), (15, y + .7), (18.8, y - .7)), .8, 2, .8) & b, O[3])
    p.put(stroke(D((15, 11), (15.2, 24))) & b, O[2])
    for x in (-1, 1): h = p.ink(oval(*D((15 + x * 6.2, 25.4))[0], 5, 3), O[1 if x < 0 else 2]); p.put(edge(h, 0, -1), O[0 if x < 0 else 1])
    hx = 15 + look * 1.2
    for x in (-1, 1): e = p.ink(poly(*D((hx + x * 6.8, .4), (hx + x * 1.4, 5.2), (hx + x * 6.6, 8))), O[1 if x < 0 else 2]); p.put(edge(e, -1, 0), O[0])
    h = p.ink(oval(*D((hx, 9.2))[0], 9, 7), O[1]); p.put(h - shift(h, -2, -2), O[2]); p.put(edge(h, -1, 0) | edge(h, 0, -1), O[0])
    if not look:
        for x in (-2.6, 0, 2.6): p.put(brush(D((hx + x * 1.2, 4.6), (hx + x, 8.6)), 1.6, 1.6, .8) & h, O[3])
    else:
        X, Y = map(math.floor, D((hx, 9))[0]); p.stamp(X - 11, Y - 3, '...k......\n..kyk.....\n..kyk.....\n.wwww.....\nkpwwww....\n.wkkww....\n..www.....', {'k': INK, 'w': 'fff2dc', 'p': 'd86a6a', 'y': 'b8d85c'})
        for x in (1, 3.4): p.put(brush(D((hx + x, 4.8), (hx + x + .6, 8)), 1.4, 1.4, .6) & h, O[3])
    q = brush(D((16, 26.4), (21 + s, 29), (22 + 2.4 * s, 34.6), (20 + 5 * s, 41)), 4.4, 4.6, 3.2); p.ink(q, O[2]); p.put(edge(q, -1, 0), O[1]); p.put({k for k in q if k[1] % 5 < 2 and k[1] > 38}, O[3]); return p
def fury(t=0, c='fire'):
    """The same cat, the same ridge, and something in the sky: 44 x 40, its paws on row 37."""
    p = Pic(44, 40); O = CATS[c]; j = math.sin(2 * math.pi * t); w = lambda x, y: (x, y + .7 * j)
    tail = brush([(35, 22), (39, 14 + j), (37 + j, 4)], 4, 7, 4); tail |= {(x + a, y) for x, y in edge(tail, 1, 0) if y % 3 == round(t * 4) % 2 for a in (1, 2)} | {(x - a, y) for x, y in edge(tail, -1, 0) if y % 3 == 1 for a in (1,)}
    p.ink(tail, O[2]); p.put(edge(tail, 1, 0), O[0]); p.put({q for q in tail if q[1] % 5 == 0}, O[3])
    for x, k, tn in ((15, 11, 3), (30, 33, 3), (12, 9, 2), (34, 35, 2)): l = p.ink(brush([(x, 24), ((x + k) / 2 + .6, 30), (k, 36.6)], 5, 3.6, 3), O[tn - 1]); p.put(edge(l, -1, 0), O[1 if tn == 2 else 2])
    b = fill([w(8, 24), w(11, 16), w(17, 9), w(23, 7), w(30, 9.6), w(35, 16), w(37, 24), w(33, 28), w(25, 24), w(17, 24.6), w(12, 28)])
    sp = {(x + (a if abs(x - 23) > 6 else 0) * (1 if x > 23 else -1), y - i) for x, y in edge(b, 0, -1) if (x + round(t * 4)) % 3 == 0 and y < 20 for i in (1, 2) for a in (i // 2,)}
    p.ink(b | sp, O[1]); p.put(b - shift(b, 0, -5), O[2]); p.put(b - shift(b, 0, -2), O[3]); p.put(edge(b | sp, 0, -1), O[0])
    for x in (16, 20, 24.6, 29): p.put(brush([w(x, 9.6), w(x - .6, 14), w(x + .6, 18)], 1.6, 1.8, .6) & b, O[3])
    hx, hy = 8, 20 + .7 * j; h = p.ink(oval(hx, hy, 6.4, 5.6), O[1]); p.put(h - shift(h, -1, -2), O[2]); p.put(edge(h, 0, -1), O[0])
    for x, k in ((-3, -7), (4, 9)): e = p.ink(poly((hx + x - 1.4, hy - 3.4), (hx + x + 2, hy - 5), (hx + k, hy - 7.6)), O[1]); p.put(edge(e, 0, -1), O[0])
    p.stamp(math.floor(hx) - 5, math.floor(hy) - 2, 'kk...kk.\nykk.kky.\n.yk.ky..\n..wnw...\n.wrrrw..\n.trrrt..\n..rrr...', {'k': INK, 'y': 'f6f07a', 'w': 'fff2dc', 'n': 'd86a6a', 'r': '8a1f34', 't': 'fffdf0'}); return p

MAREN = '''
.....hhhhh......
...hhhhhhhhh....
..hhhHhhhHhhh...
..hhHssssshHh...
..hHsssssssHh...
.hhsnnssnnsHhh..
.hHsgkggkgsaHh..
.hhssaassssaHh..
.hHrsssassraHh..
..hhssmmmsaHhh..
..hHhassaahHh...
.lllhHaaaHhlll..
lllllhvvvhllLLl.
llLllhvvvhlLlLLl
llLlllhvhllLLlLL
llLllllhlllLLlLL
llLLlllhllLLLlLL
'''
def old(p, x, y, fire=False):
    """Fifty years on. She has shut these shutters every evening of them."""
    c = {'h': 'fffaf0', 'H': 'd0bcd0', 's': 'fbd3a4', 'a': 'dd9a7c', 'n': 'c4a8bc', 'k': '4a2a5c', 'g': 'c98a3c', 'r': 'f2a088', 'm': '9c4a4c', 'l': 'b493dc', 'L': '8468b4', 'v': 'f0e4e0'}
    if fire: c = {**c, 'h': 'ffe6b0', 'H': 'c4806c', 's': 'ffc07a', 'a': 'c8684a', 'l': 'c87a9c', 'L': '7c4a78', 'v': 'ffd8a0', 'n': 'b4786c', 'r': 'f08a5c'}
    p.stamp(x, y, MAREN, c)

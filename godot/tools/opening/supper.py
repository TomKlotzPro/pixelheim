"""Picture 4: five lanterns, one hammer and stew for five. `python3 supper.py` paints it into 4/."""
from brushes import *
NIGHT = '0a0e2c 0c1335 101a40 14214c 1a2959 203466'.split()
SNOW = 'ffe9b8 f3bd8a c98a86 8f6f96 5f5a92 41477c 2c3566 1f2650'.split()
IRON = '9a93a8 6a6480 474261 302b49 201b36'.split()
WARM = 'fff6d0 ffdf8a ffb648 f0842e'.split()
SKIN = 'ffd9a0 eba76c bf7552 86493f 52293a'.split()
def lantern(l, x, y, lit_=True):
    b = box(x - 9, y - 26, 18, 24); l.ink(b, IRON[2]); l.put(box(x - 6, y - 23, 12, 18), WARM[1] if lit_ else SNOW[4]); l.ink(poly((x - 10, y - 26), (x + 10, y - 26), (x, y - 36)), IRON[1]); l.ink(box(x - 10, y - 3, 20, 3), IRON[1])
def bowl(l, x, y): l.ink(fill([(x - 17, y, 1), (x + 17, y, 1), (x + 11, y + 12), (x - 11, y + 12)]), '8c5a42'); l.ink(oval(x, y, 17, 4), 'e08a3a')
def paint():
    p = Picture('4', [[6, 8, 0], [46, 14, 6.6]])
    a = Layer(); a.tone(box(0, 0, W, H), NIGHT[::-1], lambda x, y: 5.6 - y / 40, .8, (50, 3), 5); p.layer(a, .05)
    b = Layer(); m = under([(-5, 118), (120, 110), (250, 104), (380, 112), (485, 120)]); b.tone(m, SNOW, lambda x, y: 1 + math.hypot((x - 220) / 60, (y - 160) / 26), 1, (14, 3), 2); p.layer(b, .4)
    c = Layer()
    for x, c1 in ((64, '7a4038'), (158, '4a5a78'), (268, '4c6a50'), (352, '7a68a8')): c.ink(fill([(x - 46, 170, 1), (x - 44, 60), (x - 20, 10), (x + 20, 10), (x + 44, 60), (x + 46, 170, 1)]), c1)
    p.layer(c, .6)
    d = Layer(); d.ink(fill([(170, 150, 1), (254, 150, 1), (258, 180), (212, 200), (166, 180)]), IRON[3]); d.ink(oval(212, 150, 42, 9), 'e08a3a')
    for x, y in ((92, 138), (158, 118), (272, 120), (340, 140)):
        bowl(d, x, y)
        for s in (-1, 1): d.ink(oval(x + s * 16, y + 5, 7, 8), SKIN[1])
    p.layer(d, .8); e = Layer()
    for x, y in ((40, 192), (118, 204), (296, 204), (352, 196)): lantern(e, x, y)
    e.ink(brush([(430, 206), (424, 100), (420, 40)], 4, 4, 4), '6a4a4a'); lantern(e, 400, 96); bowl(e, 404, 188); p.layer(e, 1); p.done()
if __name__ == '__main__': paint()

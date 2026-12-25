"""Picture 6, first half: the chain, and the link that gives. `python3 chain.py` paints it into 6a/."""
from fafnyr import *
NIGHT = '0a0e2c 0c1335 101a40 14214c 1a2959 203466'.split()
IRON = 'dfe7f2 a4b0cc 717ca2 4b5279 33365a 232343 161530'.split()
def ring(cx, cy, rx, ry, th, deg):
    out = turn([(-rx + ry, -ry), (rx - ry, -ry), (rx, 0), (rx - ry, ry), (-rx + ry, ry), (-rx, 0)], deg, (cx, cy)); inn = turn([(-rx + ry, -ry + th), (rx - ry, -ry + th), (rx - th, 0), (rx - ry, ry - th), (-rx + ry, ry - th), (-rx + th, 0)], deg, (cx, cy)); return fill(out) - fill(inn)
def bar(cx, cy, rx, th, deg): return brush(turn([(-rx, 0), (0, 0), (rx, 0)], deg, (cx, cy)), th, th, th)

def paint():
    p = Picture('6a', [[20, 15, 0], [32, 15, 2.5]])
    a = Layer(); a.tone(box(0, 0, W, H), NIGHT[::-1], lambda x, y: 5.6 - y / 60, .8, (60, 3), 5); p.layer(a, .05)
    b = Layer(); b.tone(under([(-5, 214), (100, 200), (240, 208), (380, 190), (485, 170)]), RED[3:], lambda x, y: 2 + (y - 200) / 20, 1.4, (18, 5), 3); p.layer(b, .5)
    c = Layer(); deg = 9
    at = lambda k: (240 + k * 100 * math.cos(math.radians(deg)), 128 + k * 100 * math.sin(math.radians(deg)))
    for k in (-2, 2): c.ink(ring(*at(k), 74, 36, 20, deg), IRON[2])
    p.layer(c, 1)
    fr = []
    for i in range(6):
        l = Layer(320, 130, (80, 64)); gap = i * 3
        mid = ring(*at(0), 74, 36, 20, deg); cut = box(240 - gap, 60, gap * 2, 66) if i else set(); l.ink(mid - cut, IRON[1])
        for k in (-1, 1): l.ink(bar(*at(k), 62, 22, deg), IRON[2])
        fr.append(l)
    p.sheet('link', fr, 1, 2, on=1.0, beat=[.5, .4, .3, .08, .08, 9]); p.done()
if __name__ == '__main__': paint()

"""A fox on its evening round: it trots, stops, looks back over its shoulder. Drawn by beasts.py, with its forms; seen from the side alone.

`python fox.py OUT.png`: every frame, large."""
from beasts import Stage, stride
from kit import *

FOX = (('idle', 2, 1.2, True), ('look', 1, 1, True), ('walk', 6, 11, True))
FUR = {str(t): C('rust', t) for t in range(6)}
FUR.update({'k': C('jet', 0), 'n': C('cocoa', 0), 'w': C('plaster', 4), 'v': C('plaster', 3), 'u': C('plaster', 2)})
HEAD = '''
.n..n....
.4n.4n...
.44.44...
.4444433.
.34k44443k
.v3wwwvv..
..vwv.....'''


def leg(s, front, joint, foot, away):
    X, Y = lambda x: s.mid + x, lambda y: s.floor - y
    (jx, jy), (fx, fy) = joint, foot
    knee = ((jx + fx) / 2 + (.4 + .4 * fy), (jy + fy) / 2) if front else (fx * .6 + jx * .4 - 1.3, fy * .5 + jy * .5)
    m = s.limb((X(jx), Y(jy), 1. if front else 1.6), (X(knee[0]), Y(knee[1]), .6), (X(fx), Y(fy) - .4, .45))
    s.form(m, 'rust', (2, 2, 1, 1) if away else (4, 3, 3, 2), (.12, .5, .8))
    s.c.fill(m & (s.y > Y(knee[1]) + 1), 'cocoa', 0)
    return m


def fox(row, act, i):
    s = Stage(48, 39)
    X, Y = lambda x: s.mid + x, lambda y: s.floor - y
    hx, hy, sx, sy, nx, ny = -4.6, 8.8, 3.6, 9.1, 7.2, 12
    near, far = ((sx + .4, 0), (hx - .8, 0)), ((sx + 2., .8), (hx + 1.4, .8))
    wave = 0
    if act == 'walk':
        a, b, c, d = stride(i, 6, .9)
        bob = (0, .7, .3, 0, .7, .3)[i]
        hy, sy, ny, wave = hy + bob * .5, sy + bob, ny - 1.2 + bob, (0, .5, .8, .4, -.2, -.4)[i]
        near, far = ((sx + .6 + a[0], a[1] * .8), (hx - .4 + c[0], c[1] * .8)), ((sx + 1. + b[0], .8 + b[1] * .8), (hx + .4 + d[0], .8 + d[1] * .8))
    elif act == 'look':
        nx, ny = sx + .2, 14.4
    elif i:
        wave = .8
    x, y = X(hx - 1.4), Y(hy + .4)  # the brush, as long as half of it, white at its tip
    low = 1.2 if act != 'walk' else 0
    t = s.limb((x, y, 1.), (x - 3.6, y + .6 + low - wave, 2.1), (x - 7.4, y + 1.6 + low * 2 - wave * 1.6, 1.9), (x - 9.8, y + 1.4 + low * 2.2 - wave * 2, .7))
    s.form(t, 'rust', (4, 4, 3, 2), (.16, .56, .84))
    s.c.fill(t & (s.x < x - 7.2), 'plaster', 3)
    s.c.fill(t & (s.x < x - 7.2) & (s.y > y + 2 + low * 2 - wave * 1.6), 'plaster', 2)
    for j, joint in ((1, (hx + .8, hy - .4)), (0, (sx + 1.2, sy - .8))):
        leg(s, j == 0, joint, far[j], True)
    m = s.limb((X(hx), Y(hy), 2.1), (X(-.6), Y((hy + sy) / 2 + .1), 1.8), (X(sx), Y(sy), 2.2))
    s.form(m, 'rust', (4, 4, 3, 2), (.16, .6, .88))
    leg(s, False, (hx, hy - .4), near[1], False)
    leg(s, True, (sx + .2, sy - .8), near[0], False)
    n = s.limb((X(sx + .4), Y(sy + .3), 1.9), (X(nx), Y(ny - .6), 1.4))
    s.form(n, 'rust', (4, 4, 3, 2), (.2, .6, .88), 0)
    s.c.fill(n & (s.x > X(sx + 1.4)) & (s.y > Y(ny - 2.2)), 'plaster', 3)
    rows, ax = [r for r in HEAD.split('\n') if r.strip()], 2
    if act == 'look':
        wide = max(map(len, rows))
        rows, ax = [r.ljust(wide, '.')[::-1] for r in rows], wide - 3
    s.map(X(nx) - ax, Y(ny) - 4, rows, FUR, 1)
    return s.done()


CAST = {'fox': (fox, FOX, [14, 26, 20, 13], ())}

if __name__ == '__main__':
    import sys
    from PIL import Image
    frames = [fox(0, act, i).image() for act, n, _, _ in FOX for i in range(n)]
    sheet = Image.new('RGB', (5 * 48, 2 * 30), (98, 163, 74))
    for j, f in enumerate(frames):
        sheet.paste(f, (j % 5 * 48, j // 5 * 30 + 27 - 39), f)
    big(sheet, 6).save(sys.argv[1])

"""The deer that come out of the woods at first light: a stag, a hind, a spotted fawn. Drawn by beasts.py, with its forms.

They are only ever seen from the side: both rows are one drawing. `python deer.py OUT.png [stag ...]`: every frame, large."""
import numpy as np
from beasts import Stage, stride
from kit import *

DEER = (('idle', 4, 1.2, True), ('graze', 4, 1.6, True), ('look', 1, 1, True), ('back', 1, 1, True), ('walk', 6, 6, True), ('leap', 6, 12, True), ('sleep', 2, .8, True), ('stamp', 3, 5, False))

COAT = {str(t): C('russet', t) for t in range(6)}
COAT.update({'k': C('jet', 0), 'n': C('cocoa', 0), 'd': C('cocoa', 1), 'D': C('cocoa', 2), 'E': C('cocoa', 3), 'w': C('plaster', 4), 'v': C('plaster', 3), 'V': C('plaster', 2), 'u': C('plaster', 1),
             'a': C('ivory', 3), 'A': C('ivory', 2), 'b': C('ivory', 1), 'B': C('ivory', 0)})

# A head, going right, and where the neck enters it. The ears say what it thinks.
HIND = {
    'up': ('''
.3...2...
343.32...
4v3432...
.3v3443..
..34443..
..4k4443.
..3444433k
...23vwwk.
....2vv...''', (4, 7)),
    'ear': ('''
.....2...
....32...
33..32...
4v333443..
.3334443..
..4k4443.
..3444433k
...23vwwk.
....2vv...''', (4, 7)),
    'look': ('''
3....2...
43..32...
4v3.32...
.3v3443..
..34443..
..4k4443.
..3444433k
...23vwwk.
....2vv...''', (4, 7)),
    'run': ('''
33.......
4v332....
.3v3332..
..344443..
..34k4443.
..2344443k
...23vwwk.
....2vv...''', (3, 5)),
    'doze': ('''
.........
33...2...
4v3.32...
.3v3443..
..34443..
..3kk443.
..2444433k
...23vwwk.
....2vv...''', (4, 7)),
    'down': ('''
33.......
4v33.....
.3v343...
..34444..
...3k443.
...24444.
....2344..
.....3vw..
.....2wwk.
......kk..''', (3, 2)),
}
YOUNG = {
    'up': ('''
3..2...
43.2...
4v343..
.3k443.
.34443k
..2vwk.''', (3, 5)),
    'ear': ('''
...2...
33.2...
4v343..
.3k443.
.34443k
..2vwk.''', (3, 5)),
    'look': ('''
3..2...
43.2...
4v343..
.3k443.
.34443k
..2vwk.''', (3, 5)),
    'run': ('''
33.....
4v432..
.3k443.
.34443k
..2vwk.''', (3, 4)),
    'doze': ('''
33.2...
4v343..
.33443.
.3kk43k
..2vwk.''', (3, 4)),
    'down': ('''
33.....
4v43...
.3443..
.23k4..
..234..
...3vw.
....kk.''', (2, 2)),
}
# His crown: each beam goes out and up and comes in again, its tines off its fore side. (across, up) from his brow, thinner to its tip.
CROWN = (
    ('far', ((1.6, .4), (5, 2), (7.4, 5.2), (7.2, 8.8), (5.4, 11.2)), ((7.2, 7.4), (9.6, 9), (10.4, 11.4)), ((5.8, 2.8), (9, 3.4), (10.6, 5.2))),
    ('near', ((0, 0), (-3.6, 1.6), (-5.8, 4.8), (-6, 8.8), (-4.8, 11.6)), ((-6, 6.6), (-9, 8), (-10.2, 10.6)), ((-5, 3.4), (-2.4, 4.8), (-1.4, 7)), ((-.6, .4), (2.4, 1.6), (3.4, 4))),
)


KINDS = {  # hip, shoulder, how thick there and between, legs, neck, head, how tall it stands against the hind
    'stag': dict(hip=(-6.4, 15), sho=(4.8, 14.8), round=(3.7, 3.3, 4.2), leg=(1.5, .85, .6), neck=(3.6, 2.5), head=(9.8, 20.8), heads=HIND, z=1.05, cell=(72, 62)),
    'hind': dict(hip=(-5.6, 14.4), sho=(4.4, 14.2), round=(3.4, 3., 3.4), leg=(1.3, .75, .55), neck=(2.4, 1.6), head=(8.8, 21), heads=HIND, z=1.),
    'fawn': dict(hip=(-3.4, 9.6), sho=(2.6, 9.5), round=(2.2, 1.8, 2.1), leg=(.95, .55, .45), neck=(1.5, 1.2), head=(5, 13.4), heads=YOUNG, z=.67, tones=(4, 4, 3, 2)),
}


def pose(k, act, i):
    """Where all of it is, in the kind's own measures: hip, shoulder, head, the feet, their knees where they fold."""
    z, (hx, hy), (sx, sy), (nx, ny) = k['z'], k['hip'], k['sho'], k['head']
    p = dict(hip=(hx, hy), sho=(sx, sy), head=(nx, ny), face='up', turned=False, flat=False, tail=0, near=((sx + .6, 0), (hx - 1.6, 0)), far=((sx + 4.4 * z, 1.6 * z), (hx + 2.4 * z, 1.6 * z)), knees=None)
    if act == 'idle':
        p['face'] = ('up', 'up', 'ear', 'up')[i]
        p['head'] = (nx, ny + (0, 0, .6, .6)[i])
        p['tail'] = i == 3
    elif act == 'look':
        p['face'], p['head'] = 'look', (nx - .8 * z, ny + 1.6 * z)
    elif act == 'back':
        p['face'], p['head'], p['turned'] = 'look', (sx + 1.6 * z, ny + 1.4 * z), True
    elif act == 'graze':
        dx, dy = ((0, 0), (.6, -.6), (.8, 0), (-.4, .4))[i]
        p['sho'] = (sx, sy - .9 * z)
        p['face'], p['head'], p['tail'] = 'down', (sx + (7.6 + dx) * z, (7.4 + dy) * z), i == 2
        p['near'] = ((sx + 2.4 * z, 0), (hx - 1.6, 0))
        p['far'] = ((sx - .8 * z, 1), (hx + 1.4, 1))
    elif act == 'walk':
        a, b, c, d = stride(i, 6, .95 * z)
        bob = (0, .8, .4, 0, .8, .4)[i] * z
        p['hip'], p['sho'] = (hx, hy + bob * .5), (sx, sy + bob)
        p['head'] = (nx + .8 * z, ny - .8 * z + bob * .6)
        p['near'] = ((sx + .8 + a[0], a[1] * z), (hx - .8 + c[0], c[1] * z))
        p['far'] = ((sx + 1.6 + b[0], 1 + b[1] * z), (hx + .4 + d[0], 1 + d[1] * z))
    elif act == 'leap':
        near, far = LEAP[i][3:]
        p['hip'], p['sho'] = [(hx + (x - HX) * z, hy + (y - HY) * z) for x, y, HX, HY in ((*LEAP[i][0], -5.6, 14.4),)][0], (sx + (LEAP[i][1][0] - 4.4) * z, sy + (LEAP[i][1][1] - 14.2) * z)
        p['head'], p['face'], p['tail'] = (nx + (LEAP[i][2][0] - 8.8) * z, ny + (LEAP[i][2][1] - 21) * z), 'run', 1
        p['near'], p['far'], p['knees'] = [[(x * z, y * z) for x, y in legs[1::2]] for legs in (near, far)] + [[[(x * z, y * z) for x, y in legs[::2]] for legs in (near, far)]]
    elif act == 'sleep':
        p['hip'], p['sho'] = (hx + .4 * z, (4.6 + i * .5) * z), (sx - .4 * z, (4.8 + i * .4) * z)
        p['head'], p['face'], p['flat'] = (sx + 4 * z, 11.4 * z + i * .3), 'doze', True
        p['near'] = ((sx - .6 * z, 0), (hx + 8.6 * z, 0))
        p['far'] = ((sx + 5.6 * z, 0), (hx + 9.4 * z, 1))
        p['knees'] = [[(sx + 3.4 * z, 1.1 * z), (hx + 3 * z, 1 * z)], [(sx + 4.6 * z, 2 * z), (hx + 4 * z, 1.6 * z)]]
    elif act == 'stamp':
        p['face'], p['head'] = 'look', (nx + (.2, .8, 0)[i] * z, ny + (1.4, .2, 1)[i] * z)
        if i == 0:
            p['near'] = ((sx + 4.2 * z, 4.6 * z), p['near'][1])
            p['far'] = ((sx + .8 * z, 1.4 * z), p['far'][1])
            p['knees'] = [[(sx + 5.2 * z, 9 * z), None], [None, None]]
        elif i == 1:
            p['near'] = ((sx + 2.2 * z, 0), p['near'][1])
    return p


# A bound, in the hind's measures: hip, shoulder, head, then the near and the far legs: knee, foot (fore), hock, foot (hind).
LEAP = (
    ((-5, 12.2), (4.6, 13), (10, 18), ((6, 6.4), (6.8, 0), (-7.6, 4.8), (-3.2, 0)), ((8, 7.2), (9, 1), (-5.4, 5.6), (-.8, 1))),            # it gathers itself
    ((-5.8, 14.4), (4.8, 18.4), (9.6, 25), ((9, 14.8), (5.6, 11.4), (-10.4, 6.4), (-12.8, 0)), ((10.6, 15.8), (7.4, 12.4), (-8.4, 7), (-10.6, 1))),  # it is off
    ((-6.2, 16), (4.8, 17.4), (10.6, 23), ((10, 15), (14.8, 13.4), (-12, 13.6), (-17.2, 11.4)), ((11, 16.6), (16, 15.6), (-11, 15.4), (-16, 13.6))),  # all of it one line
    ((-6, 17.2), (4.8, 15.4), (10.6, 20.6), ((8.6, 10.4), (11.4, 5), (-10.8, 12.4), (-8.6, 7.6)), ((10.2, 11.4), (13.4, 6.8), (-9, 13.4), (-6.4, 9))),  # down again
    ((-5.4, 16.6), (4.6, 12.8), (10.6, 18.4), ((6, 6.4), (6.8, 0), (-7.8, 9.4), (-3.4, 6)), ((7.8, 7.4), (9.4, 1), (-5.8, 10.4), (-1.4, 7.2))),  # on its fore feet
    ((-4.6, 13.6), (4.8, 14), (10.2, 20), ((3.8, 6.6), (.6, 1.4), (-6, 5), (-.6, 0)), ((5.6, 7.4), (3, 3), (-4, 5.8), (2, 1))),            # its hind ones come under it
)


def leg(s, k, front, joint, foot, away, knee=None):
    """One leg, thin as it is: the knee of a fore one gives forward, the hock of a hind one stands out behind."""
    X, Y = lambda x: s.mid + x, lambda y: s.floor - y
    (jx, jy), (fx, fy), (a, b, e) = joint, foot, k['leg']
    z = k['z']
    if knee is None:
        if front:
            knee = ((jx + fx) / 2 + (.3 + .5 * fy) * z, (jy + fy) / 2 - .4 * z)
        else:
            knee = (fx * .62 + jx * .38 - (1.7 - .2 * fy) * z, fy * .56 + jy * .44)
    kx, ky = knee
    m = s.limb((X(jx), Y(jy), a if front else a * 1.45), (X(kx), Y(ky), b), (X(fx), Y(fy) - e, e))
    low = 1 if away else 0
    s.form(m, 'russet', [t - low for t in (3, 3, 2, 1)], (.12, .5, .8))
    hoof = m & (s.y > Y(fy) - 1.6)
    s.c.fill(hoof, 'cocoa', 0 if away else 1)
    return m


def deer(kind):
    k = KINDS[kind]
    z = k['z']

    def draw(row, act, i):
        s = Stage(*k.get('cell', (48, 39)))
        X, Y = lambda x: s.mid + x, lambda y: s.floor - y
        p = pose(k, act, i)
        (hx, hy), (sx, sy), (nx, ny) = p['hip'], p['sho'], p['head']
        rh, rw, rc = k['round']
        fore, hind = (sx + .8 * z, sy - rc * .3), (hx - .3 * z, hy - rh * .2)
        near, far = p['knees'] or ((None, None), (None, None))
        if p['flat']:
            fore, hind = (sx + z, sy - rc * .5), (hx + z, hy - rh * .3)
        for j, joint in ((1, hind), (0, fore)):
            leg(s, k, j == 0, (joint[0] + 1.4 * z, joint[1] + .4), p['far'][j], True, far[j])
        # the trunk: deep in the chest, drawn up at the flank
        m = s.limb((X(hx), Y(hy), rh), (X((hx + sx) / 2 - .6 * z), Y((hy + sy) / 2 + .1), rw), (X(sx), Y(sy), rc))
        s.form(m, 'russet', k.get('tones', (4, 3, 2, 1)), (.16, .58, .86))
        m |= leg(s, k, False, hind, p['near'][1], False, near[1])
        rump = m & s.blob(X(hx - rh * 1.05), Y(hy - rh * .15), rh * .72, rh * .9)
        s.c.fill(rump, 'plaster', 3)
        s.c.fill(rump & (s.y > Y(hy - rh * .45)), 'plaster', 2)
        leg(s, k, True, fore, p['near'][0], False, near[0])
        if kind == 'fawn':
            for a, up in ((.1, 1), (.42, 1), (.74, 1), (-.08, -.4), (.26, -.4), (.58, -.4)):  # two rows of spots along its flank
                s.map(X(hx + (sx - hx) * a), Y(hy + (sy - hy) * a + up), ('w',), COAT)
        tail(s, k, X(hx - rh), Y(hy + rh * .35), p['tail'])
        neck(s, k, kind, X(sx), Y(sy), X(nx), Y(ny), p)
        return s.done()
    return draw


def tail(s, k, x, y, up):
    z = k['z']
    t = s.limb((x + .4, y, 1. * z), (x - (1.4 if up else .5) * z, y + (-1.4 if up else 2.) * z, (.9 if up else .6) * z))
    s.form(t, 'plaster' if up else 'russet', (4, 4, 3, 3) if up else (5, 5, 4, 3), (.2, .6, .9), 0)


def neck(s, k, kind, sx, sy, nx, ny, p):
    a, b = k['neck']
    z = k['z']
    m = s.limb((sx + .4 * z, sy - .6 * z, a), ((sx * .4 + nx * .6), (sy * .42 + ny * .58), (a + b) / 2 * .92), (nx, ny, b))
    if kind == 'stag':
        for x, y, r in ((.8, 3.4, 1.9), (3.2, 1.6, 1.7), (4.6, -1.2, 1.5)):  # his mane hangs in locks
            m |= s.blob(sx + x, sy + y, r, r * 1.2)
        s.form(m, 'cocoa', (3, 2, 2, 1), (.16, .5, .74), 0)
    else:
        s.form(m, 'russet', (4, 3, 2, 1), (.2, .6, .88), 0)

    def put(drawn, dx=0, dy=0, before=1):
        rows, (ax, ay) = drawn
        rows = [r for r in rows.split('\n') if r.strip()]
        if p['turned']:
            wide = max(map(len, rows))
            rows, ax, dx = [r.ljust(wide, '.')[::-1] for r in rows], wide - 1 - ax, -dx
        s.map(nx - ax + dx, ny - ay + 1 + dy, rows, COAT, before)
    if kind == 'stag':
        crown(s, p, nx, ny, 0)
    put(k['heads'][p['face']])
    if kind == 'stag':
        crown(s, p, nx, ny, 1)


# Where on the head it stands (across, up from the neck's end), and by how much the head tips it forward.
BROW = {'down': (2.6, 1.8, 8), 'run': (.4, 5.2, -14), 'look': (1, 6.4, -4)}


def crown(s, p, nx, ny, near):
    bx, by, tips = BROW.get(p['face'], (1, 6.4, 0))
    a, side = np.radians(tips), -1 if p['turned'] else 1
    for j, branch in enumerate(CROWN[near][1:]):
        at = [(nx + side * (bx + .86 * (x * np.cos(a) + y * np.sin(a))), ny - by - .86 * (y * np.cos(a) - x * np.sin(a))) for x, y in branch]
        r = (.8, .7, .6, .5, .5) if j == 0 else (.5,) * 3
        s.form(s.limb(*[(x, y, w) for (x, y), w in zip(at, r)]), 'ivory', (3, 3, 2, 2) if near else (2, 2, 1, 1), (.2, .6, .9), 0)


CAST = {kind: (deer(kind), DEER, body, ()) for kind, body in (('stag', [23, 28, 26, 34]), ('hind', [13, 14, 22, 26]), ('fawn', [17, 24, 13, 16]))}

if __name__ == '__main__':
    import sys
    from PIL import Image
    sheets = []
    for name, (make, columns, _, _) in CAST.items():
        if sys.argv[2:] and name not in sys.argv[2:]:
            continue
        frames = [make(0, act, i).image() for act, n, _, _ in columns for i in range(n)]
        per, (w, h) = 9, frames[0].size
        ground = 62 if h == 72 else 39
        sheet = Image.new('RGB', (per * 48, -(-len(frames) // per) * 46), (98, 163, 74))
        for j, f in enumerate(frames):
            sheet.paste(f, (j % per * 48 - (w - 48) // 2, j // per * 46 + 43 - ground), f)
        sheets.append(big(sheet, 4))
    out = Image.new('RGB', (max(s.width for s in sheets), sum(s.height + 6 for s in sheets)))
    y = 0
    for s in sheets:
        out.paste(s, (0, y))
        y += s.height + 6
    out.save(sys.argv[1])

"""Those who live on the water: the heron, who has all day; the drake, the duck and her young. Drawn by beasts.py, with its forms."""
import numpy as np
from beasts import Stage
from kit import *

HERON = (('idle', 4, 1, True), ('walk', 4, 3, True), ('sleep', 2, 1, True), ('fly', 6, 8, True), ('strike', 7, 9, False))
FOWL = (('idle', 4, 2.5, True), ('walk', 4, 6, True), ('sleep', 2, 1.5, True), ('dip', 4, 3, True))


# ---------------------------------------------------------------- the heron

GREY = {**{str(t): C('slate', t) for t in range(6)}, 'w': C('frost', 5), 'W': C('frost', 4), 'v': C('frost', 3), 'k': C('jet', 0), 'j': C('jet', 1), 'J': C('jet', 2),
        'y': C('gold', 4), 'o': C('gold', 3), 'O': C('gold', 2), 'l': C('tarnish', 4), 'L': C('tarnish', 3), 'm': C('tarnish', 2), 's': C('silver', 4), 'S': C('silver', 3), 'z': C('silver', 2)}

# Its folded wing, its back a cloak of long plumes; the neck is hung on its breast.
BODY = '''
.....34443...
...3444444...
..344444443..
.3444333344..
.3433333334..
2333222333j..
22322222jj...
.21122jj.....
..11.........'''
NECK = {
    'tall': ('''
......kkk.....
...kkkwwkyy...
..k..wwwwoyyy.
.....WwwW.....
......Ww......
.......Ww.....
.......Wwj....
......Wwj.....
.....Wwj......
....Wwwj......
....Wwwwj.....
....Wwwww.....
....WWwww.....
.....WWww.....''', (2, -13)),
    'low': ('''
.........kkk.....
......kkkwwkyy...
.....k..wwwwoyyy.
........WwwW.....
........Ww.......
.......Wwj.......
......Wwj........
....WWwj.........
....Wwwwj........
....Wwwww........
....WWwww........
.....WWww........''', (2, -11)),
    'back': ('''
.....kkk......
...kkwwkyy....
..k.wwwwoyyy..
....WwwW......
.....Ww.......
.....Wwj......
.....Wwwj.....
.....Wwwj.....
....Wwwj......
....Wwwwj.....
....Wwwww.....
....WWwww.....
.....WWww.....''', (2, -12)),
    'aim': ('''
...........kkk.....
........kkkwwkyy...
.......k.Wwwwwoyyy.
......WWWwwWW......
....WWwwwjj........
....Wwwjj..........
....Wwwww..........
....WWwww..........
.....WWww..........''', (2, -8)),
    'stab': ('''
WWww...........
.WWwwww........
..vWwwwww......
....WWwwwwk....
......WWwwkk...
.........wwwk..
..........wwkk.
..........ooyk.
...........oyy.
............yy.
.............y.''', (4, 1)),
    'tucked': ('''
....kkkk......
..kkwwwkyy....
.k.wwwwwoyyyy.
...WwwwwW.....
...WWwwwwj....
...vWWwwwj....
....vWwww.....
....WWww......''', (2, -7)),
}


def heron_legs(s, near, far, floor):
    """Two stilts, each a knee that bends backwards; `near`, `far`: how far forward and up its foot is, None: drawn up into its feathers."""
    for foot, tone, dx in ((far, 'mL', 0), (near, 'Ll', 2)):
        if foot is None:
            s.map(s.mid + dx - 1, floor - 8, ('LL', 'L.'), GREY)
            continue
        step, up = foot
        hip, knee, toe = (s.mid + dx - 1, floor - 9), (s.mid + dx - 1 + step * .4 - (up > 0), floor - 5 - up * .7), (s.mid + dx - 1 + step, floor - up)
        s.c.line(*map(round, hip), *map(round, knee), GREY[tone[1]])
        s.c.line(*map(round, knee), *map(round, toe), GREY[tone[0]])
        s.c.dot(round(toe[0]) + 1, round(toe[1]), GREY[tone[0]])
        s.hand |= s.c.a


def foam(c, x, y, rows):
    """Pale strokes on the water, laid last: no line round them."""
    own = Cel(c.w, c.h)
    own.map(round(x), round(y), rows, {'q': C('water', 5), 'Q': C('water', 4)})
    c.c = np.where(own.a & ((c.c < 0) | (c.c == INK)), own.c, c.c)
    return c


def heron_stands(neck, near=(0, 0), far=(-2, 0), dy=0, fish=None):
    s = Stage(72, 62)
    heron_legs(s, near, far, s.floor)
    x, y = round(s.mid) - 7, s.floor - 17 + dy
    rows, (nx, ny) = NECK[neck]
    s.map(x, y, BODY, GREY)
    s.map(x + 4 + nx, y + 5 + ny, rows, GREY)
    if fish:
        s.map(x + 4 + nx + fish[0], y + 5 + ny + fish[1], fish[2], GREY)
    return s


def wing(s, side, inner, outer, cx, cy):
    """One wing, spread: `side` 1 towards us, -1 the far one; over the level by `inner` degrees at the shoulder, `outer` at its tip."""
    span, lies, n = 23., .6, 24
    lean = np.radians(np.linspace(inner, outer, n))
    out, high = np.cumsum(np.cos(lean)) * span / n, np.cumsum(np.sin(lean)) * span / n
    out, high = np.r_[0, out], np.r_[0, high]
    at = lambda r, x: (cx + x, cy + side * lies * np.interp(r * n, range(n + 1), out) - np.interp(r * n, range(n + 1), high))
    fore = lambda r: 3.5 + 3 * np.sin(np.pi / 2 * min(r / .42, 1)) - 8 * max(0, (r - .42) / .58) ** 1.7
    hind = lambda r: -4 - 2.4 * r ** .7
    under = side > 0 and inner + outer > 50  # raised towards us it shows its lining
    dark, mid, pale = (2, 3, 4) if under else (1, 3, 4) if side > 0 else (1, 2, 3)
    tips = [at(r, x) for r, x in ((1, -1.6), (.88, -2.6), (.97, -3.8), (.84, -4.4), (.91, -6), (.78, -5.8), (.82, -7.6), (.7, -6.4))]  # the last quills, apart
    rs = np.linspace(0, .94, 14)
    full = s.poly(*(at(r, fore(r)) for r in rs), *tips, *(at(r, hind(r)) for r in np.linspace(.66, 0, 8)))
    cover = s.poly(*(at(r, fore(r)) for r in rs[:11]), *(at(r, fore(r) - 6.2 + 2.4 * r) for r in rs[:11][::-1]))
    edge = s.poly(*(at(r, fore(r)) for r in rs[:10]), *(at(r, fore(r) - 1.8) for r in rs[:10][::-1]))
    s.c.shade(grow(full) & ~full, -1)
    s.c.fill(full, 'slate', dark)
    for r in (.3, .46, .62, .76):  # a line between two quills
        (x0, y0), (x1, y1) = at(r, fore(r) - 6), at(r + .08, hind(r) + .8)
        quill = s.limb((x0, y0, .45), (x1, y1, .45)) & full
        s.c.fill(quill, 'slate', dark + (1 if under else -1))
    s.c.fill(cover & full, 'slate', mid)
    s.c.fill(edge & full, 'slate', pale)
    x, y = at(.42, fore(.42) - 1)  # the pale patch at its wrist
    s.c.fill(s.limb((x, y, .8)) & full, 'frost', 5 if side > 0 else 4)
    s.hand |= full


FLAPS = ((74, 46), (54, 56), (16, 34), (-14, 8), (-34, -26), (18, -16))  # the arm leads, the tip comes after


def heron_flies(i):
    s = Stage(72, 62)
    cx, cy = s.mid - 1, (37, 37, 35, 32, 31, 33)[i]  # it rides up on the stroke
    inner, outer = FLAPS[i]
    wing(s, -1, inner, outer, cx, cy - 1)
    # Its legs trail behind like something it forgot to put away.
    s.map(cx - 19, cy + 1, ('mm..........', '.LLLLLLLLLLL'), GREY)
    s.map(cx - 9, cy - 2, '''
.......3444433....
....34444444433...
.2234443333333332.
2222223333333322..
.....22222222.....''', GREY)
    s.map(cx + 5, cy - 4, '''
......kkk.....
...kkkwwkyy...
..Ww.wwwwoyyy.
.WwwwwwwW.....
.WwwwwwW......
..WWwwj.......
...vWj........''', GREY)
    wing(s, 1, inner, outer, cx, cy + 1)
    return s


def heron(row, act, i):
    if act == 'fly':
        return heron_flies(i).done()
    if act == 'walk':
        neck, near, far = (('tall', (0, 0), (-3, 1)), ('back', (-1, 0), (1, 4)), ('tall', (-3, 1), (0, 0)), ('low', (1, 4), (-1, 0)))[i]
        return heron_stands(neck, near, far).done()
    if act == 'sleep':
        return heron_stands('tucked', (0, 0), None, dy=i).done()
    if act == 'strike':
        fish = {4: (17, 1, ('.sS', 'sSz', 'S..')), 5: (12, 1, ('Ss.', '.zS'))}.get(i)
        s = heron_stands(('low', 'aim', 'stab', 'stab', 'aim', 'back', 'tall')[i], fish=fish)
        splash = {2: ('..q..q..', 'q..qq..q', '.qQqqQq.'), 3: ('q......q', '........', 'q.QqqQ.q')}.get(i)
        return foam(s.done(), s.mid + 10, s.floor - 2, splash) if splash else s.done()
    return heron_stands(('tall', 'tall', 'back', 'tall')[i]).done()


# ---------------------------------------------------------------- the ducks: what is under the water is their own affair

DRAKE = {'G': C('pine', 2), 'g': C('pine', 3), 'h': C('pine', 4), 'H': C('pine', 1), 'w': C('frost', 5), 'b': C('chestnut', 2), 'B': C('chestnut', 3), 'c': C('chestnut', 1), '4': C('linen', 5), '3': C('linen', 4), '2': C('linen', 3), '1': C('linen', 2),
         'y': C('gold', 4), 'Y': C('gold', 3), 'o': C('gold', 2), 'k': C('jet', 0), 'K': C('jet', 1), 'u': C('blue', 2), 'U': C('blue', 1)}
DUCK = {**DRAKE, 'G': C('oak', 3), 'g': C('oak', 4), 'h': C('oak', 5), 'H': C('oak', 1), 'w': C('oak', 4), 'b': C('oak', 3), 'B': C('oak', 4), 'c': C('oak', 2), '4': C('oak', 4), '3': C('oak', 3), '2': C('oak', 2), '1': C('oak', 1),
        'y': C('gold', 3), 'Y': C('gold', 2), 'o': C('gold', 1), 'K': C('oak', 1)}
AFLOAT = {
    'up': ('''
..........hgG...
.........hgkGyy.
.........ggGGYYo
..K......Gwww...
.K.44444.BBb....
wK433333uuBBbb..
.ww3333322Bbbb..
...222221cbbc...'''),
    'on': ('''
................
...........hgG..
..........hgkGyy
..K.......ggGGYY
.K.44444.Bwww...
wK433333uuBBbb..
.ww3333322Bbbb..
...222221cbbc...'''),
    'doze': ('''
................
......hgG.......
.....hgGGG......
..K.4YgGGwB.....
.K.44YY3wBBb....
wK433333uuBBbb..
.ww3333322Bbbb..
...222221cbbc...'''),
    'tail': ('''
.....K.....
....KKw....
....www....
...4www3...
...4333.oo.
..43332.o..
..4333211..
..4333221..'''),
}
YOUNG = {'y': C('straw', 4), 'Y': C('straw', 3), 'u': C('straw', 2), 'b': C('oak', 2), 'B': C('oak', 1), 'k': C('jet', 0), 'o': C('gold', 2)}
CHICKS = {
    'up': ('...bb.', '..bkYo', 'b.YYY.', 'bbuYY.', '.uuuy.'),
    'on': ('......', '...bb.', 'b.bkYo', 'bbuYY.', '.uuuy.'),
    'doze': ('......', '..bb..', 'bbYYb.', 'bbuYYy', '.uuuy.'),
    'tail': ('..b..', '.bBb.', '.bub.', '.uub.', '.uub.'),
}


def afloat(poses, key, wide):
    """On the water, their flat side down; on their way, they leave a line."""
    def draw(row, act, i):
        s = Stage(32, 28)
        pose = {'sleep': 'doze', 'dip': 'tail'}.get(act, 'up' if act == 'walk' or i < 3 else 'on')
        rows = poses[pose] if not isinstance(poses[pose], str) else [r for r in poses[pose].split('\n') if r]
        sunk = act == 'sleep' and i or act == 'dip' and i in (1, 2)
        s.map(s.mid - len(rows[0]) / 2 + .5, s.floor - len(rows) + 1 + bool(sunk), rows, key)
        c = s.done()
        x, y = s.mid - wide / 2, s.floor
        if act == 'walk':
            foam(c, x - 6, y, (('....qq', 'q..QQ.')[::1], ('...qq.', '.q.QQ.'), ('..qq.q', 'qq.Q..'), ('.qq.qq', 'q.QQ..'))[i])
            foam(c, x + wide - 1, y, ('qq', '.q') if i % 2 else ('q.', 'qq'))
        elif act == 'dip':
            foam(c, x + wide / 2 - 7, y, ('.q.........q.', '..qQ.....Qq..') if i % 2 else ('q..Q.....Q..q', '...q.....q...'))
        else:
            foam(c, x - 1, y, ('.' * (wide - 2) + 'qq',) if i % 2 else ('q' + '.' * (wide - 1) + 'q',))
        return c
    return draw


CAST = {
    'heron': (heron, HERON, [27, 36, 18, 26], ('fly',)),
    'drake': (afloat(AFLOAT, DRAKE, 14), FOWL, [9, 19, 14, 9], ()),
    'duck': (afloat(AFLOAT, DUCK, 14), FOWL, [9, 19, 14, 9], ()),
    'duckling': (afloat(CHICKS, YOUNG, 6), FOWL, [13, 22, 6, 6], ()),
}

if __name__ == '__main__':
    # python fowl.py OUT.png: every frame, large
    import sys
    from PIL import Image
    k, sheets = 6, []
    only = sys.argv[2:]
    for name, (make, columns, _, _) in CAST.items():
        if only and name not in only:
            continue
        frames = [make(0, act, i).image() for act, n, _, _ in columns for i in range(n)]
        w = frames[0].width
        per = 10
        sheet = Image.new('RGB', (per * w, -(-len(frames) // per) * w), (70, 150, 150))
        for j, f in enumerate(frames):
            sheet.paste(f, (j % per * w, j // per * w), f)
        sheets.append(sheet.resize((sheet.width * k // 2, sheet.height * k // 2), Image.NEAREST))
    out = Image.new('RGB', (max(s.width for s in sheets), sum(s.height + 6 for s in sheets)))
    y = 0
    for s in sheets:
        out.paste(s, (0, y))
        y += s.height + 6
    out.save(sys.argv[1])

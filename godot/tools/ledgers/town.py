"""What several of the pictures share: a timbered house, its lit panes, a street lamp, a tree, the cat."""
from ink import *
GOLD = ['fffbd6', 'ffe88e', 'fbc658', 'e09540', 'a85a3a']

def pane(p, x, y, w, h, line=INK, bar='8d5a58', tones=GOLD):
    p.ink(box(x, y, x + w, y + h), tones, line, 1)
    if w > 3: p.put(box(x + w // 2, y, x + w // 2 + 1, y + h), bar)
    if h > 4: p.put(box(x, y + h // 2, x + w, y + h // 2 + 1), bar)

def roof(p, x, foot, w, peak, lean, tones, line=INK, over=3, row=4, snow=None):
    """Shingles, laid by somebody in a hurry: `lean` in from each side at the ridge."""
    r = p.ink(poly((x - over, foot + 2), (x + lean, foot - peak), (x + w - lean, foot - peak), (x + w + over, foot + 2)), tones, line, 3)
    for q in r:
        if (foot - q[1]) % row == 0 and (q[0] + ((foot - q[1]) // row) % 2 * 3) % 6 < 4 and p.px.get(q) in tones[:3]: p.px[q] = tones[min(3, tones.index(p.px[q]) + 1)]
    p.put(rim(r, 0, -1), tones[0])
    if snow: m = {q for q in r if q[1] < foot - peak + 3 + (rnd(q[0] // 4, foot) * 3)}; p.put(m, snow[1]); p.put(rim(m, 0, -1), snow[0]); p.put(rim(m, 0, 1), snow[2])
    return r

def house(p, x, foot, w, h, peak, lean, wall, roofs, beam, line=INK, chimney=True, smoke=None, far=False):
    """A timbered front, foot at `foot`, its walls `h` high and its roof `peak` more."""
    top = foot - h
    if chimney:
        c, d = round(x + w * .66), 4 if far else 5
        if smoke: m = set().union(*(oval(c + d / 2 + u, top - peak - d - v, r * 1.25, r) for u, v, r in ((1, 3, 1.5), (3, 7, 2.2), (7, 10, 2.8)))); p.put(m, smoke[1]); p.put(rim(m, -1, -1), smoke[0])
        p.ink(box(c, top - peak - d, c + d, top), wall[1:], line, 1); p.ink(box(c - 1, top - peak - d - 1, c + d + 1, top - peak - d + 1), wall[1:], line, 1)
    m = p.ink(box(x, top, x + w, foot), wall, line, 2); b = 1 if far else 2
    for a in (x + 1, x + w - 1 - b): p.put(box(a, top, a + b, foot) & m, beam)
    if h > 13: p.put(box(x, top + 7, x + w, top + 7 + b) & m, beam); p.put((line_(x + 2, top + 7, x + 7, top) | line_(x + w - 3, top + 7, x + w - 8, top)) & m, beam)
    roof(p, x, top, w, peak, lean, roofs, line, 3 if far else 4); return m
def line_(a, b, c, d): return line((a, b), (c, d))

def door(p, x, foot, w, h, leaf, line=INK, lit=None):
    m = p.ink(box(x, foot - h, x + w, foot), leaf, line, 1); p.put(box(x + w // 2, foot - h, x + w // 2 + 1, foot), leaf[2])
    if lit: p.tone(box(x, foot - h, x + w // 2 + 1, foot), lit, lambda a, b: (foot - b) / h * 1.4)
    p.put({(x + w - 2, foot - h // 2)}, GOLD[2]); return m

def lamp(p, x, foot, h, on=True, line=INK, post='4a3a50', glow=None, light='ffe9a0'):
    """A street lamp: `glow` a veil of light round it over what is there."""
    if glow and on:
        for r, k in ((h * .42, .16), (h * .24, .24)): p.veil(oval(x + .5, foot - h + 2.5, r, r), glow, k)
    w = 1 if h > 14 else 0; m = box(x, foot - h + 5, x + 1 + w, foot); p.put(near(m), line); p.put(m, post); a = box(x - 1, foot - h + 1, x + 2 + w, foot - h + 5); p.put(near(a), line); p.put(a, light if on else '5c5470'); p.put({(x, foot - h + 2), (x, foot - h + 3)}, 'fffdf0' if on else '7a7290'); p.put(box(x - 1, foot - h, x + 2 + w, foot - h + 1), line); p.put({(x, foot - h - 1), (x + w, foot - h - 1)}, line)

CAT = """
.K....K...
KoK..KoK..
KooKKooK..
KoooooooK.
KokookooK.
KooppoooK.
.KwwwwoKK.
.KooOoooOK
.KoooOoooK
.KowooOooK
..KwKKwoK.""".strip('\n')
def cat(p, x, y, line=INK, coat=('f0a050', 'c86c34', 'ffe9cc')): p.rows(x, y, CAT, {'K': line, 'o': coat[0], 'O': coat[1], 'k': line, 'p': 'e0707a', 'w': coat[2]})

def tree(p, x, foot, r, tones, line=INK, trunk='5a3a34', seed=1):
    """A round crown on a short trunk, in clumps."""
    t = box(x - 1, foot - 6, x + 1, foot); p.put(near(t), line); p.put(t, trunk); m = set()
    for i in range(6): a = i / 6 * 6.283 + seed; m |= oval(x + math.cos(a) * r * .5, foot - 5 - r + math.sin(a) * r * .42, r * .62, r * .56)
    p.put(near(m), line); n = noise(r * .55, seed)
    p.tone(m, tones, lambda a, b: 1.3 + ((a - x) + (b - (foot - 5 - r))) / r * 1.1 + (n(a, b) - .5) * 1.8); p.put(rim(m, -1, -1), tones[0]); return m

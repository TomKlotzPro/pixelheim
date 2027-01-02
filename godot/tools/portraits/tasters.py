"""Somebody with a plate in front of them (features/trade_cooking/face_screen.gd): the faces of sitter.py's cast again, as they look at it, as they chew
with their eyes shut, as it turns out to be theirs, and as it turns out not to be; and a small round of each for the notebook.

python -B tasters.py [folder]: draws tasters.png and .json again from nothing, in assets/world/. python -B tasters.py look OUT.png [names] lays them side by side."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import draw as D
import sitter as S
from PIL import Image

EYES, BROWS, MOUTH = S.Sitter.eyes, S.Sitter.brows, S.Sitter.mouth
# Each: who paints them; then, as it is theirs and as it isn't: eyes, mouth, how far up the brows go, how red the cheeks.
WHO = {
    'perrine': ('perrine-2', ('up', 'smile', 2.2, 0), ('shut', 'calm', 0, 0)), 'wenna': ('wenna', ('glad', 'smile', 1, .25), ('soft', 'set', .6, 0)),
    'sela': ('sela', ('soft', 'smile', 1.4, .2), ('side', 'set', 1, 0)), 'maren': ('maren', ('shut', 'smile', .6, 0), ('stern', 'set', -.6, 0)),
    'morvax': ('morvax', ('up', 'calm', 2, 0), ('low', 'wry', 1, 0)), 'mayor': ('mayor', ('glad', 'smile', 2, .3), ('low', 'down', 1.6, 0)),
    'bram': ('bram', ('up', 'smile', 2.4, 0), ('stern', 'down', 1.4, 0)), 'child': ('child', ('glad', 'smile', 2, .35), ('low', 'down', .6, 0)),
    'smith': ('smith', ('glad', 'smile', 1, .6), ('side', 'set', 1.4, 0)), 'tomas': ('tomas', ('side', 'smile', 1, 0), ('stern', 'down', -.6, 0)),
    'loras': ('loras', ('shut', 'calm', 2.4, 0), ('tired', 'down', 1, 0)), 'ola': ('ola', ('glad', 'smile', 1.6, .3), ('side', 'set', 0, 0)),
    'pike': ('pike', ('soft', 'smile', 1.8, 0), ('side', 'down', .4, 0)), 'garrick': ('garrick', ('up', 'smile', 2, 0), ('tired', 'set', 0, 0)),
    'gunnar': ('gunnar', ('up', 'smile', 2.2, .5), ('shut', 'set', -.4, 0)), 'bertil': ('bertil', ('glad', 'smile', 1.4, .2), ('side', 'set', 0, 0)),
    'ulla': ('ulla', ('soft', 'smile', 1, 0), ('stern', 'set', 0, 0))}


def posed(draw, eyes, mouth, up=0.0, red=0.0, full=False):
    """Their own portrait, painted again with other eyes: `up` is how far the brows go, `red` how warm the cheeks, `full` a mouth with something in it."""
    def e(s, kind='calm', iris='5a4030', far=None, near_=None): EYES(s, eyes, iris)
    def b(s, R, near_=((-10.4, -3.6), (-6.4, -5.4), (-2, -3.8)), far=((1.8, -4), (4.4, -5.2), (7.2, -3.8)), w=2): BROWS(s, R, tuple((x, y - up) for x, y in near_), tuple((x, y - up) for x, y in far), w)
    def m(s, kind='calm', lips=.35, x=-2.8, y=12):
        if red or full:
            for pts, k in (([(-10.4, 4.6), (-6.4, 3.8), (-3.4, 5.6), (-4.4, 9), (-8.4, 9.8), (-10.6, 7.6)], red), ([(3.4, 5), (6.6, 4.4), (6.4, 8.4), (4, 9)], red)):
                if k:
                    for q in S.fill(s.T(pts)) & s.f: s.px[q] = S.mix(s.px[q], 'd8503c', k * .55)
        MOUTH(s, mouth, lips, x, y)
        if full: s.put(S.stroke(s.T([(-8.6, 9), (-8.8, 12), (-7, 14.6)])), s.S[2], s.f); s.put(S.stroke(s.T([(-7.6, 8.4), (-5, 9)])), s.S[0], s.f)
    S.Sitter.eyes, S.Sitter.brows, S.Sitter.mouth = e, b, m
    try: return draw().image()
    finally: S.Sitter.eyes, S.Sitter.brows, S.Sitter.mouth = EYES, BROWS, MOUTH


def faces(name):
    draw, love, bad = WHO[name]; draw = D.CAST[draw]
    return {'looks_' + name: ([posed(draw, 'low', 'calm')], (32, 64)), 'chews_' + name: ([posed(draw, 'shut', 'set', .4, 0, True), posed(draw, 'shut', 'calm', .4, 0, True)], (32, 64)),
            'loves_' + name: ([posed(draw, *love)], (32, 64)), 'minds_' + name: ([posed(draw, *bad)], (32, 64))}


def round_(name):
    """Cut out round the eyes, for the notebook."""
    im = posed(D.CAST[WHO[name][0]], *WHO[name][1]); cx, cy = 30, 29; r = 12; out = Image.new('RGBA', (27, 27)); d = out.load(); s = im.load()
    for x in range(27):
        for y in range(27):
            q = ((x - 13) ** 2 + (y - 13) ** 2) ** .5
            if q < r: c = s[x - 13 + cx, y - 13 + cy]; d[x, y] = c if c[3] else (241, 224, 181, 255)
            elif q < r + 1.1: d[x, y] = (58, 36, 20, 255)
    return out


if __name__ == '__main__':
    if sys.argv[1:2] == ['look']:
        names = sys.argv[3:] or list(WHO); sheet = Image.new('RGB', (64 * 5 * 2, 66 * ((len(names) + 1) // 2)), (232, 205, 160))
        for i, n in enumerate(names):
            x = (i % 2) * 320; y = i // 2 * 66; f = faces(n)
            for j, im in enumerate([f['looks_' + n][0][0], f['chews_' + n][0][0], f['loves_' + n][0][0], f['minds_' + n][0][0], round_(n)]): sheet.paste(im, (x + j * 64, y), im)
        sheet.resize((sheet.width * 2, sheet.height * 2), 0).save(sys.argv[2]); sys.exit()
    sys.path.insert(1, HERE + '/../hand')
    from hands_forge import WORLD, pack
    P = {}
    for n in WHO: P |= faces(n); P['small_' + n] = ([round_(n)], (13, 26))
    pack('tasters', P, sys.argv[1] if len(sys.argv) > 1 else WORLD)

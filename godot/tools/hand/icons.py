"""The icons, by our own hand: each thing small (16 x 16: lists, pockets, the shop) and large (28 x 28: the stamp of the
chosen one), each skill (16 x 16: its medallion, the bar) and each small mark. Needs numpy and Pillow.

A family is a script beside this one, icons_<family>.py, with any of these: a name, and the function that draws it on the
cel it is given. The tool draws the plum line round it: the thing itself keeps one empty pixel all round.

    SMALL  = {'iron_sword': fn}     items by id, 16 x 16 (the thing: 14 x 14 at most)
    LARGE  = {'iron_sword': fn}     the same items, 28 x 28 (the thing: 26 x 26 at most)
    SKILLS = {'Power Strike': fn}   skills by their English name, 16 x 16
    MARKS  = {'stats/attack': fn}   stats/, screens/, ailments/, hoard/, 16 x 16

    python icons.py proof OUT.png icons_blades               # a family looked at: small x8 and x3 on each paper, large x5 and x3
    python icons.py proof OUT.png icons_blades iron_sword    # those alone
    python icons.py pack                                     # assets/ui/icons/: small.png, large.png and icons.json
"""
import glob
import importlib
import json
import os
import sys
from PIL import Image, ImageDraw
from kit import Cel, INK, big

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.normpath(os.path.join(HERE, '../../assets/ui/icons'))
S, L = 16, 28
ACROSS = 24  # pictures a line in small.png and large.png
PAPER, STAMP, CREAM, BAR = (246, 231, 200), (150, 184, 204), (250, 240, 214), (58, 38, 40)


def drawn(fn, size, name):
    cel = Cel(size, size)
    fn(cel)
    a = cel.a
    assert a.any(), name + ' is empty'
    assert not (a[0].any() or a[-1].any() or a[:, 0].any() or a[:, -1].any()), name + ' touches its border: keep one empty pixel all round, the line goes there'
    cel.outline(INK)
    return cel


def families(names=None):
    sys.path.insert(0, HERE)
    found = names or sorted(os.path.basename(p)[:-3] for p in glob.glob(os.path.join(HERE, 'icons_*.py')))
    return [importlib.import_module(n) for n in found]


def on(ground, cel, k, pad=2):
    im = Image.new('RGB', ((cel.w + 2 * pad) * k, (cel.h + 2 * pad) * k), ground)
    art = big(cel.image(), k)
    im.paste(art, (pad * k, pad * k), art)
    return im


def proof(path, family, only):
    f = families([family])[0]
    cells = []
    names = list(dict.fromkeys([*getattr(f, 'SMALL', {}), *getattr(f, 'LARGE', {}), *getattr(f, 'SKILLS', {}), *getattr(f, 'MARKS', {})]))
    for name in names:
        if only and name not in only:
            continue
        small = next((g[name] for g in (getattr(f, k, {}) for k in ('SMALL', 'SKILLS', 'MARKS')) if name in g), None)
        large = getattr(f, 'LARGE', {}).get(name)
        cell = Image.new('RGB', (470 if large else 232, 196), (120, 104, 100))
        if small:
            cel = drawn(small, S, name)
            cell.paste(on(PAPER, cel, 8), (4, 14))
            for i, ground in enumerate((PAPER, STAMP, BAR)):
                cell.paste(on(ground, cel, 3, 1), (170, 14 + i * 58))
        if large:
            cel = drawn(large, L, name)
            ground = Image.new('RGB', (34 * 5, 34 * 5), STAMP)
            ImageDraw.Draw(ground).ellipse((4 * 5, 4 * 5, 30 * 5, 30 * 5), fill=CREAM)
            art = big(cel.image(), 5)
            ground.paste(art, (15, 15), art)
            cell.paste(ground, (232, 14))
            cell.paste(on(PAPER, cel, 2, 1), (406, 14))
        ImageDraw.Draw(cell).text((4, 1), name, fill=(255, 245, 225))
        cells.append(cell)
    wide = max(c.width for c in cells)
    across = max(1, 1880 // (wide + 4))
    sheet = Image.new('RGB', (across * (wide + 4), -(-len(cells) // across) * 200), (70, 58, 62))
    for i, c in enumerate(cells):
        sheet.paste(c, (i % across * (wide + 4), i // across * 200))
    sheet.save(path)
    print(path, sheet.size, len(cells), 'drawn')


def pack():
    told = {'about': 'The icons by our own hand (tools/hand/icons.py): where each lies in small.png (16 x 16) and large.png (28 x 28).'}
    os.makedirs(OUT, exist_ok=True)
    small, large = [], []
    for f in families():
        for name, fn in getattr(f, 'SMALL', {}).items():
            small.append(('items', name, fn))
        for name, fn in getattr(f, 'SKILLS', {}).items():
            small.append(('skills', name, fn))
        for name, fn in getattr(f, 'MARKS', {}).items():
            small.append((*name.split('/', 1), fn))
        for name, fn in getattr(f, 'LARGE', {}).items():
            large.append(('large', name, fn))
    for file, size, all_ in (('small', S, small), ('large', L, large)):
        all_.sort(key=lambda one: one[:2])
        sheet = Image.new('RGBA', (ACROSS * size, max(1, -(-len(all_) // ACROSS)) * size))
        for i, (group, name, fn) in enumerate(all_):
            assert name not in told.get(group, {}), name + ' is drawn twice'
            sheet.paste(drawn(fn, size, name).image(), (i % ACROSS * size, i // ACROSS * size))
            told.setdefault(group, {})[name] = [i % ACROSS, i // ACROSS]
        sheet.save(os.path.join(OUT, file + '.png'))
    with open(os.path.join(OUT, 'icons.json'), 'w', encoding='utf-8') as out:
        groups = ['  %s: %s' % (json.dumps(g), json.dumps(v) if isinstance(v, str) else '{\n' + ',\n'.join('    %s: %s' % (json.dumps(n), json.dumps(at)) for n, at in v.items()) + '\n  }') for g, v in told.items()]
        out.write('{\n' + ',\n'.join(groups) + '\n}\n')
    print({g: len(v) for g, v in told.items() if g != 'about'})


if __name__ == '__main__':
    if sys.argv[1] == 'proof':
        proof(sys.argv[2], sys.argv[3], sys.argv[4:])
    else:
        pack()

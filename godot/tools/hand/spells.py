"""What a skill, a weapon and a landed blow play on whoever they reach, by our own hand: strips of frames, packed a sheet a
family in assets/world/spells/, with assets/world/spells.json. Needs numpy and Pillow.

A family is a script beside this one, spells_<family>.py, with SPELLS: a name, and what it is:

    SPELLS = {'fireball': {'frames': [cel, cel...], 'fps': 14, 'loop': True, 'glow': True, 'at': [16, 20]}}

- frames: cels all one size (even, 48 x 48 at most, BIG for a great skill's), transparent where there is nothing; the last
  ones thin out to nothing when it does not loop.
- at: the point of the frame that stands on the fighter's body (the middle of the chest), or, for what flies, its own heart.
  What flies is drawn pointing up: the game turns it by quarter turns.
- ground: for what stands on the ground (a spike, a fire): how many px under `at` it touches it; the game sets that line at the
  fighter's feet, a great foe's too.
- way: for what is drawn striking to the right. 'side': the game mirrors it for a blow that goes left; 'turn': it turns it by
  quarters too, for one that goes up or down.
- strikes: the frame its blow lands on, for what takes its time (0 if it says nothing).
- rests: for what is planted and stays: the frame it goes round from, once those before it have played (it comes up).
- shaded: for what is no light, how far it goes to the hour's own colour by night (.25 bone and iron, .5 snow and great ice);
  all others are as bright at night as they are drawn.
- from: for what falls from the sky, where it comes from, px from where it lands, for a blow that goes right.
- shade: for what is laid on the ground (a look's `ground`) and only darkens it.
- sheer: how solid it is (1 if it says nothing), for what stays so long that those behind it must be seen through it.
- flash: it lights the whole place for an instant (a bolt from the sky): dimmed for a player who turned flashes off.
- glow: the frames are added onto the world as light (a dark pixel adds nothing: no outline); else they are laid as they are.

    python spells.py proof OUT.png spells_fire [name...]    # every frame x4 on grass, on night and on snow
    python spells.py film OUT.gif spells_fire fireball      # it moving, x6, day and night side by side
    python spells.py pack [spells_fire...]                  # every sheet again, or those named
"""
import glob
import importlib
import json
import os
import sys
import numpy as np
from PIL import Image, ImageDraw
from kit import Cel, WORLD, big, save

HERE = os.path.dirname(os.path.abspath(__file__))
BIG = (96, 144)
WIDE = 2048  # of a sheet: some phones' browsers take no picture over 4096 either way
GROUNDS = {'grass': (98, 163, 74), 'night': (30, 44, 74), 'snow': (222, 232, 240)}


def families(names=None):
    sys.path.insert(0, HERE)
    found = names or sorted(os.path.basename(p)[:-3] for p in glob.glob(os.path.join(HERE, 'spells_*.py')))
    return [importlib.import_module(n) for n in found]


def checked(name, spell):
    first = spell['frames'][0]
    for cel in spell['frames']:
        assert (cel.w, cel.h) == (first.w, first.h), name + ': a frame of another size'
        assert cel.w % 2 == 0 and cel.h % 2 == 0 and cel.w <= BIG[0] and cel.h <= BIG[1], name + ': even, and %d x %d at most' % BIG
    assert first.w * len(spell['frames']) <= WIDE, name + ': wider than the sheet'
    assert 2 <= len(spell['frames']) <= 16, name + ': 2 to 16 frames'
    return first


def laid(cel, ground, glow):
    """A frame as the game shows it on a flat ground."""
    base = np.zeros((cel.h, cel.w, 3), int) + ground
    art = np.array(cel.image()).astype(int)
    seen = art[..., 3:] > 0
    out = np.minimum(255, base + art[..., :3]) if glow else art[..., :3]
    return Image.fromarray(np.where(seen, out, base).astype(np.uint8))


def proof(path, family, only):
    rows = []
    for name, spell in families([family])[0].SPELLS.items():
        if only and name not in only:
            continue
        first = checked(name, spell)
        row = Image.new('RGB', (len(spell['frames']) * (first.w * 4 + 4), 14 + 3 * (first.h * 4 + 4)), (70, 58, 62))
        for i, cel in enumerate(spell['frames']):
            for j, ground in enumerate(GROUNDS.values()):
                row.paste(big(laid(cel, ground, spell.get('glow', False)), 4), (i * (first.w * 4 + 4), 14 + j * (first.h * 4 + 4)))
        ImageDraw.Draw(row).text((2, 1), '%s: %d frames of %d x %d, %s fps' % (name, len(spell['frames']), first.w, first.h, spell['fps']), fill=(255, 245, 225))
        rows.append(row)
    sheet = Image.new('RGB', (max(r.width for r in rows), sum(r.height + 6 for r in rows)), (40, 32, 36))
    y = 0
    for r in rows:
        sheet.paste(r, (0, y))
        y += r.height + 6
    sheet.save(path)
    print(path, sheet.size)


def film(path, family, name):
    spell = families([family])[0].SPELLS[name]
    first = checked(name, spell)
    shots = []
    for cel in [*spell['frames'], *([] if spell.get('loop') else [Cel(first.w, first.h)] * 4)]:
        im = Image.new('RGB', (first.w * 12, first.h * 6))
        for j, ground in enumerate((GROUNDS['grass'], GROUNDS['night'])):
            im.paste(big(laid(cel, ground, spell.get('glow', False)), 6), (j * first.w * 6, 0))
        shots.append(im)
    shots[0].save(path, save_all=True, append_images=shots[1:], duration=round(1000 / spell['fps']), loop=0)


def pack(names=None):
    """Each family on a sheet of its own, spells/<family>.png, so that the game loads only those it plays; spells.json says
    where each strip is. All of them, or only those named."""
    path = os.path.join(WORLD, 'spells.json')
    told = json.load(open(path, encoding='utf-8')) if names else {}
    for family in families(names):
        on = family.__name__.split('_', 1)[1]
        told = {n: t for n, t in told.items() if t['on'] != on}
        placed, x, y, row = [], 0, 0, 0
        for name, spell in sorted(family.SPELLS.items(), key=lambda one: (-one[1]['frames'][0].h, one[0])):
            assert name not in told, '%s: drawn in %s and in %s' % (name, on, told.get(name, {}).get('on'))
            first = checked(name, spell)
            wide = first.w * len(spell['frames'])
            if x and x + wide > WIDE:
                x, y, row = 0, y + row, 0
            placed += [(cel, x + i * first.w, y) for i, cel in enumerate(spell['frames'])]
            told[name] = {'on': on, 'cell': [x, y, first.w, first.h], 'frames': len(spell['frames']), 'fps': spell['fps'], 'loop': spell.get('loop', False), 'glow': spell.get('glow', False), 'at': spell.get('at', [first.w // 2, first.h // 2]), **{k: spell[k] for k in ('ground', 'way', 'strikes', 'from', 'shade', 'rests', 'shaded', 'sheer', 'flash') if k in spell}}
            x, row = x + wide, max(row, first.h)
        whole = Cel(max(px + c.w for c, px, _ in placed), y + row)
        for cel, px, py in placed:
            whole.put(cel, px, py)
        save(whole, os.path.join(WORLD, 'spells', on))
        print('%-8s %3d strips, %d x %d' % (on, len(family.SPELLS), whole.w, whole.h))
    with open(path, 'w', encoding='utf-8') as out:
        out.write('{\n' + ',\n'.join('  %s: %s' % (json.dumps(n), json.dumps(told[n])) for n in sorted(told)) + '\n}\n')


if __name__ == '__main__':
    {'proof': lambda: proof(sys.argv[2], sys.argv[3], sys.argv[4:]), 'film': lambda: film(*sys.argv[2:5]), 'pack': lambda: pack(sys.argv[2:])}[sys.argv[1]]()

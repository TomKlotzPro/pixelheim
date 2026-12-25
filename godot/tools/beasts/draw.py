"""Draws the codex's beasts into assets/ui/book/beasts, or only those named: `python3 godot/tools/beasts/draw.py [wolf dragon ...]` (needs Pillow).
Their kit is the faces' (../portraits/kit.py), on a wider sheet. One that changes size needs its red thread fitted again: PARTS in ../codex_art.py."""
import sys
from pathlib import Path

import deep, outlaws, snow, wood
import kit

BEASTS = Path(__file__).resolve().parents[2] / 'assets/ui/book/beasts'
CAST = {name: group for group in (wood, deep, outlaws, snow) for name in group.CAST}

if __name__ == '__main__':
    for name in sys.argv[1:] or CAST:
        group = CAST[name]
        kit.N = group.N  # each group has a sheet of its own size
        beast = group.cut(group.CAST[name]())
        most = (150, 100) if name == 'dragon' else (112, 88)
        assert beast.width <= most[0] and beast.height <= most[1] and set(beast.getchannel('A').getdata()) == {0, 255}, (name, beast.size)
        beast.save(BEASTS / f'{name}.png')
    print(len(sys.argv[1:] or CAST), 'beasts in', BEASTS)

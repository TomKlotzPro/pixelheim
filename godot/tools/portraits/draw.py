"""Draws the faces of everyone who talks into assets/ui/faces, or only those named: `python3 godot/tools/portraits/draw.py [maren bram-2 ...]` (needs Pillow)."""
import sys
from pathlib import Path

import guard, harbour, lanes, mines, portraits, quarter, snow, spared, square, voices, works
from kit import N

FACES = Path(__file__).resolve().parents[2] / 'assets/ui/faces'
ISLES = [__import__(each.stem) for each in sorted(Path(__file__).parent.glob('isle_*.py'))]  # a file an isle of the Offing
CAST = {name: draw for group in (portraits, square, lanes, harbour, mines, snow, works, voices, guard, quarter, spared, *ISLES) for name, draw in group.CAST.items()}

if __name__ == '__main__':
    for name in sys.argv[1:] or CAST:
        face = CAST[name]().image()
        assert face.size == (N, N) and set(face.getchannel('A').getdata()) == {0, 255}, name
        face.save(FACES / f'{name}.png')
    print(len(sys.argv[1:] or CAST), 'faces in', FACES)

"""Draws the codex's beasts into assets/ui/book/beasts, or only those named: `python3 godot/tools/beasts/draw.py [wolf dragon ...]`
(needs numpy and Pillow). Their hand is hand.py's. One that changes size needs its red thread fitted again (PARTS in
../codex_art.py), and its medallion (FACES in ../hud_art.py)."""
import sys
from pathlib import Path

import beasts
import fireborn
import greenskins
import outlaws
import undead

BEASTS = Path(__file__).resolve().parents[2] / 'assets/ui/book/beasts'
CAST = {**beasts.CAST, **greenskins.CAST, **undead.CAST, **fireborn.CAST, **outlaws.CAST}

if __name__ == '__main__':
    names = sys.argv[1:] or CAST
    for name in names:
        most = (150, 100) if name == 'dragon' else (112, 88)
        beast = CAST[name]().finish().cut(*most)
        assert beast.width <= most[0] and beast.height <= most[1] and set(beast.getchannel('A').getdata()) == {0, 255}, (name, beast.size)
        beast.save(BEASTS / f'{name}.png')
    print(len(names), 'beasts in', BEASTS)

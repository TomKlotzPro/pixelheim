"""Inside Maren's side of the village (assets/data/homes_maren.json): each room's shell and what only that room has.

python -B indoors_maren.py: draws them all again from nothing: indoors_maren.png, _lit.png and .json."""
import rooms
from furniture import *

LOOKS = {
    # Limewash over crooked timber, boards darkened by fifty years of the same three walks.
    'maren': (rooms.home_mended_wall, lambda c, w: rooms.boards(c, 41, rooms.DARK, (6, 9), (40, 90), w, .2), 'timber'),
}
SHELLS = {  # look, the room's cells, its fires (px from the inner wall's left end), the cells feet go to
    'maren': ('maren', 20, 12, [96], [(8, 4), (12, 6), (3, 5)]),
}


def everything():
    rooms.LOOKS.update(LOOKS)
    rooms.SHELLS.update(SHELLS)
    return {name: rooms.shell(name) for name in SHELLS}


if __name__ == '__main__':
    pack('indoors_maren', everything())

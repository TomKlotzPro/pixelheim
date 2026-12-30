"""What is laid out before the castle on the day of the crowning (scripts/crown_scene.gd): the red carpet, from the door's step down the great
stair and over the stones to the fountain.

python -B crowning.py [folder]: draws it again from nothing: crowning.png, crowning.json."""
import sys
from things_village import *

G, R = 'gilt', 'red'
## The stair under it (royal_great.py's `stair_great`): how deep each of its treads is, the riser's two rows with it.
TREADS = [6, 6, 5, 5, 5, 5]
LONG = 108


def carpet():
    """Three cells wide: a gilt line and a dark one down each side, a small crown every cell and a half; it goes down each step, and a fringe where it ends."""
    w = 46
    c = Cel(w + 2, LONG + 4)
    x0, x1, y1 = 1, w, LONG
    c.rect(x0, 1, x1, y1, C(R, 1))
    for a, b in ((x0, 1), (x1, -1)):
        c.rect(a, 1, a, y1, C(R, 0)); c.rect(a + 2 * b, 1, a + 3 * b, y1, C(G, 3)); c.rect(a + (3 if b > 0 else -2) * 1, 1, a + (3 if b > 0 else -2) * 1, y1, C(G, 2)); c.rect(a + 5 * b, 1, a + 5 * b, y1, C(R, 0))
    c.rect(x0 + 6, 1, x0 + 7, y1, C(R, 2))                                      # the light comes from the left of it
    foot = 1 + sum(TREADS)
    y = 1
    for deep in TREADS:                                                        # over each step: its edge in the light, its riser in the shade
        c.shade(_rows(c, y, y), 1); c.shade(_rows(c, y + deep - 2, y + deep - 1), -1)
        y += deep
    c.shade(_rows(c, foot, foot), -1)
    mid = (x0 + x1) // 2
    for y in range(foot + 9, y1 - 12, 24):
        c.map(mid - 3, y, ['g..g..g', 'gG.G.Gg', 'gGGGGGg', 'ggggggg'], {'g': C(G, 2), 'G': C(G, 4)})
    c.rect(x0, y1 - 5, x1, y1 - 3, C(G, 3)); c.rect(x0, y1 - 3, x1, y1 - 3, C(G, 1)); c.rect(x0, y1, x1, y1, C(R, 0))
    for x in range(x0, x1 + 1, 2):
        c.rect(x, y1 + 1, x, y1 + 1 + (x % 6 == 1), C(G, 3))
    return c, {'foot': [c.w // 2, 1], 'cells': [3, 7], 'flat': True}


def _rows(c, y0, y1):
    yy = np.mgrid[:c.h, :c.w][0]
    return (yy >= y0) & (yy <= y1) & c.a.astype(bool)


if __name__ == '__main__':
    pack('crowning', {'carpet_crown': carpet()}, sys.argv[1] if len(sys.argv) > 1 else WORLD)

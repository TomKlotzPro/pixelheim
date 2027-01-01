"""What the mayor hands over with each name he gives the courier (Standing), to be seen in his hand on the square (things.py) and on a nail at the
hero's home ever after (furniture.py): the page where 'passing through' is crossed out, the key of a small desk, the captain's whistle, and the
big ledger with Odo's plan slipped in it. No letters to read: what is written is strokes."""
from things_shapes import *

BRASS = key(gilt='012345')
PAGE = ['pppppppppp.', 'pssssssssqq', 'psnnnsnnsqr', 'pssssssssqq', 'pRRRRRRRRRq', 'psnnnnsnsqq', 'pRRRRRRRRRq', 'pssssssssqq', 'pskkskkksqq', 'pskkkkskksq', 'pssssssssqq', 'pqqqqqqqqqr']
KEY = ['..554...', '.55.43..', '.5...3..', '.54..3..', '..5433..', '...43...', '...42...', '...43...', '...42...', '...4332.', '...42...', '...43322', '...32.2.']
WHISTLE = ['...rrrrr...', '..r.....r..', '..r.....r..', '...r...r...', '....r.r....', '.....5.....', '..555443333', '.5444444432', '.54221.3322', '.54211.....', '.543333....', '..3322.....']
TOWERS = ['....k.......k....', '...kkk.....kkk...', '..kkkkk.k.kkkkk..', '...kskkkkkkksk...', '...kskssksskksk..', '...kssskkksssk...', '...kkkkkkkkkkk...']


def page(c, x, y):
    """The ledger's own page, torn out along the seam: a line crossed out, and again so it holds; under it, one written large."""
    c.map(x, y, PAGE, {'p': C('ivory', 4), 's': C('ivory', 3), 'q': C('ivory', 2), 'r': C('ivory', 1), 'n': C('ivory', 1), 'R': C('red', 2), 'k': C('soot', 1)})


def a_key(c, x, y, tag=True):
    """Small, and turned so often that it shines."""
    c.map(x, y, KEY, BRASS)
    if tag:                                     # the mayor's red tape: so it isn't lost again
        c.rect(x + 1, y + 4, x + 2, y + 4, C('red', 3)); c.rect(x, y + 5, x + 1, y + 7, C('red', 2)); c.dot(x, y + 8, C('red', 3)); c.dot(x, y + 5, C('red', 3))


def whistle(c, x, y):
    c.map(x, y, WHISTLE, {**BRASS, 'r': C('red', 2)})


def ledger(c, x, y):
    """Shut, strapped, its corners in brass; Odo's plan sticks out of the top, with towers on it."""
    c.rect(x + 1, y, x + 19, y + 12, C('ivory', 3)); c.rect(x + 1, y, x + 19, y, C('ivory', 4)); c.rect(x + 19, y, x + 19, y + 12, C('ivory', 1)); c.rect(x + 1, y, x + 1, y + 12, C('ivory', 4))
    c.map(x + 2, y + 2, TOWERS, {'k': C('tar', 2), 's': C('ivory', 2)})
    y += 10
    c.rect(x, y, x + 20, y + 12, C('wine', 2)); c.rect(x, y, x + 20, y, C('wine', 3)); c.rect(x, y, x, y + 12, C('wine', 3)); c.rect(x + 20, y, x + 20, y + 12, C('wine', 1))
    c.rect(x + 1, y + 11, x + 20, y + 12, C('ivory', 3)); c.rect(x + 1, y + 12, x + 20, y + 12, C('ivory', 1)); c.rect(x, y + 11, x, y + 12, C('wine', 1))
    c.rect(x + 3, y + 1, x + 3, y + 10, C('wine', 1))
    for cx, cy, a, b in ((x + 18, y, 1, 1), (x + 18, y + 8, 1, -1)):
        c.rect(cx, cy, cx + 2, cy + 2, C('gilt', 3)); c.rect(cx, cy, cx + 2, cy, C('gilt', 4)); c.rect(cx, cy + 2, cx + 1, cy + 2, C('gilt', 2))
    c.rect(x + 9, y, x + 11, y + 10, C('umber', 2)); c.rect(x + 9, y, x + 9, y + 10, C('umber', 3)); c.rect(x + 8, y + 4, x + 12, y + 7, C('gilt', 3)); c.rect(x + 8, y + 4, x + 12, y + 4, C('gilt', 4)); c.rect(x + 9, y + 6, x + 11, y + 6, C('gilt', 1))


GIVEN = {'page': (page, 11, 12), 'key': (a_key, 8, 13), 'whistle': (whistle, 11, 12), 'ledger': (ledger, 21, 23)}


def given():
    """Each by itself, its foot under it, as the mayor holds it out."""
    out = {}
    for name, (draw, w, h) in GIVEN.items():
        c, yy, xx = canvas(w + 8, h + 8)
        draw(c, 4, 4)
        ink(c)
        out['named_' + name] = done(c, 4 + (w - 1) / 2)
    return out

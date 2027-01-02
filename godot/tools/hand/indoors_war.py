"""What only the castle's war room has (interiors.json, castle_war): on its back wall the banner of each place that rode under the crown, and the
crown's own. Its shell is rooms.py's.

python -B indoors_war.py: draws them again from nothing: indoors_war.png and .json."""
from furniture import *
from masonry import grid_of

INKS = {'w': C('snow', 5), 's': C('mist', 3), 'k': C('blue', 1), 'o': C('flame', 3), 'O': C('flame', 1), 'h': C('hide', 4), 'H': C('hide', 2), 'y': C('gilt', 3), 'Y': C('gilt', 1), 'l': C('leaf', 3)}
HUNG = {  # its cloth, and what is sewn on it
    'saltmere': (('blue', 2), ['..wwww....ww', '.ww..ww..ww.', 'ww....wwww..', '............', '..wwww....ww', '.ss..ss..ss.', 'ss....ssss..', '............', '..wwww....ww', '.ss..ss..ss.', 'ss....ssss..']),
    'mirefen': (('moss', 2), ['......y.....', '..y...y...y.', '..y...y...y.', '..Y.y.Y...Y.', '..l.y.l.y.l.', 'l.l.Y.l.y.l.', '.ll.l.l.Y.ll', '..l.l.l.l.l.', '..lll.l.lll.', '...ll.l.ll..', '....lllll...']),
    'greyhold': (('lilac', 2), ['ww..wwww..ww', 'ww..wwww..ww', 'wwwwwwwwwwww', '.wwwwwwwwss.', '..wwwwwwss..', '..www..wss..', '..ww....ss..', '..ww....ss..', '..ww....ss..', '.wwwwwwwwss.', 'wwwwwwwwwsss']),
    'blackiron': (('blackiron', 2), ['.oooooooo...', '.oooooooooo.', '.ooooooooOO.', '.OOOOOOOO...', '....hH......', '....hH......', '....hH......', '....hH......', '....hH......', '....hH......', '....HH......']),
    'frostgate': (('ice', 1), ['.....w......', '....www.....', '....wwws....', '...wwwss..w.', '...wwksswww.', '..wwkkkswwss', '..wkkkkkkwks', '.wkkkkkkkkkk', '.kkkkkkkkkkk', 'kkkkkkkkkkkk']),
    'crown': (('wine', 1), ['y....yy....y', 'yy..yyyy..yy', 'yyyyyyyyyyyy', 'yyyyyyyyyyyY', '.yyyyyyyyyY.', '.YYYYYYYYYY.', '............', '.yyyyyyyyyY.', '.YYYYYYYYYY.']),
}


def banner(cloth, sewn):
    """Eighteen wide on a gilt rod, a border of its own dye, cut to two tongues at the foot."""
    c = Cel(26, 37)
    yy, xx = grid_of(c)
    (ramp, t), x0, x1, y0 = cloth, 4, 21, 7
    low = 32 - np.abs(np.abs(xx - 12.5) - 4.6).astype(int) * .9
    m = (xx >= x0) & (xx <= x1) & (yy >= y0) & (yy <= low)
    fold = np.sin((xx - 5) / 2.7 + yy * .03)
    c.fill(m, ramp, np.where(fold > .8, t + 1, np.where(fold < -.8, t - 1, t)))
    c.fill(m & ((xx == x0) | (xx == x1)), ramp, t - 1); c.fill(m & (yy == y0), ramp, max(0, t - 1))
    rim = m & ~move(m, 0, -1)
    c.fill(rim, 'gilt', 1); c.fill(move(rim, 0, -1) & m, 'gilt', 2)
    for j, row in enumerate(sewn):
        for i, q in enumerate(row):
            if q != '.':
                c.dot(7 + i, 12 + (11 - len(sewn)) // 2 + j, INKS[q])
    c.rect(3, 5, 22, 6, C('gilt', 1)); c.rect(3, 5, 21, 5, C('gilt', 3)); c.rect(2, 4, 3, 7, C('gilt', 2)); c.rect(22, 4, 23, 7, C('gilt', 1))
    c.outline()
    return c, {'foot': [13, 36], 'cells': [1, 0], 'hung': True}


if __name__ == '__main__':
    pack('indoors_war', {'hung_' + name: banner(*look) for name, look in HUNG.items()}, sys.argv[1] if len(sys.argv) > 1 else WORLD)

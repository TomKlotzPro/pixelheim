"""The first morning in a house of one's own (scripts/features/home_rolls): three rolls in a checked cloth on the table, hot still, and a word
stood against them; then the crumbs. python -B home_rolls.py packs assets/world/home_rolls.png and .json. Its foot lies on the table's front edge."""
from things_shapes import *

K = {**key(ivory='abcde', blue='ABCDE'), **{q: C('umber' if q in '123' else 'tan', int(q) - (q == '4')) for q in '1234'}, '5': C('tan', 4), 't': C('tar', 4)}
CLOTH = ['.......cdd..........', '.....cddBdeec.......', '...cBBBACBBBCBc.....', '.cdeeBeedBeeeBeec...', 'dBBBCABBBCABBBCABBc.', '.ceeeBeeeBeeeBeeeBec',
         '..cBBBABBBCABBBCABBc', '...cdeeBeeeBeeeBeec.', '.....cBBACBBBACBcb..', '.......cdeBeeecb....', '.........cccbb......']
ROLL = ['..454..', '.45543.', '3454432', '2344321', '.22211.']
NOTE = ['.eeee', 'ettte', 'eeeee', 'ettee', 'eeeed', 'ettte', 'deeed', '.cccc']
CRUMBS = [(6, 4), (9, 6), (12, 3), (8, 7), (14, 6), (11, 5)]
STEAM = [[(9, 3), (9, 2), (10, 1), (15, 3)], [(9, 2), (10, 1), (10, 0), (15, 2), (14, 3)], [(10, 2), (9, 1), (9, 0), (14, 2), (15, 1)], [(9, 3), (10, 0), (14, 1), (15, 0)]]


def cloth():
    c = Cel(26, 22)
    c.map(3, 9, CLOTH, K)
    c.outline()
    return c


def warm(frame):
    c = cloth()
    for x, y in ((6, 8), (13, 7), (9, 11)):
        lay(c, lambda n: n.map(x, y, ROLL, K), line=('umber', 0))
    lay(c, lambda n: n.map(18, 8, NOTE, K), line=('ivory', 0))
    for x, y in STEAM[frame]:
        c.dot(x, y + 2, C('ivory', 4))
    return c


def had():
    c = cloth()
    for x, y in CRUMBS:
        c.dot(3 + x, 9 + y, K['4' if x % 2 else '3'])
    c.map(15, 12, ['.eeee.', 'etttte', 'eeeeed', '.ettee', '..dd..'], K)
    return c


if __name__ == '__main__':
    pack('home_rolls', {'warm': ([warm(i) for i in range(4)], {'foot': [13, 20]}), 'had': (had(), {'foot': [13, 20]})})

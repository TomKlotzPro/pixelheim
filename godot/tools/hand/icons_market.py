"""The icons of what the night market sells for the pack (icons.py): the flask of moon tea, the jar with weather in it."""
from isle_lanterns import C, P

FLASK = ['.....oo.......', '.....oo.......', '....cbba......', '...cbbbba.....', '..cbbbbbba....', '..cbbSSbba....', '.cbbSSbbbba...', '.cbbSbbbbba...', '.cbbSSbbbba...', '..cbbSSbba....', '..cbbbbbba....', '...bbbbba.....']
JAR = ['...oooooo.....', '...oOOOOo.....', '..gggggggg....', '.GGnnnnnngg...', '.GnnwwwnnnG...', '.GnwwwwwwnG...', '.GnwwwwwwnG...', '.GnnnyynnnG...', '.GnsnyynsnG...', '.GnnyynnnnG...', '.GnsnynsnnG...', '..gggggggg....']
KEY = {'o': C('oak', 3), 'O': C('oak', 4), 'a': C('blue', 0), 'b': C('blue', 1), 'c': C('blue', 3), 'S': C('silver', 4), 'g': C('ice', 2), 'G': C('ice', 4), 'n': C('slate', 1), 'w': C(P, 4), 'y': C('amber', 4), 's': C('ice', 3)}


def small(rows):
    return lambda c: c.map(2, 2, rows, KEY)


def large(rows):
    """Twice as big, on the larger picture."""
    return lambda c: c.map(3, 2, [''.join(ch * 2 for ch in row[:12]) for row in rows for _ in (0, 1)], KEY)


SMALL = dict(moon_tea=small(FLASK), weather_jar=small(JAR))
LARGE = dict(moon_tea=large(FLASK), weather_jar=large(JAR))

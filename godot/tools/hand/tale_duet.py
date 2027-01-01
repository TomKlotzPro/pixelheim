"""One Coin Short (assets/data/tale_duet.json): what the tale alone needs, packed as `tale_duet`: `python -B tale_duet.py`."""
from furniture import *


def duet_screen():
    """Osmund's screen, down the middle of the pool on its own feet: six leaves of linen on hinges, each at an angle to the last, so that it
    stands. What it is for, everybody knows, and nobody has seen."""
    c = Cel(22, 70)
    turn, high = [5, 15, 6, 15, 6, 15, 7], 19
    for i, (a, b) in enumerate(zip(turn, turn[1:])):
        y0, tone = 21 + i * 7, 4 if b > a else 2                              # a leaf turned to the left has the light
        for k in range(abs(b - a) + 1):
            x, y = a + k * (1 if b > a else -1), y0 + round(7 * k / abs(b - a))
            edge = k in (0, abs(b - a))
            c.rect(x, y - high, x, y, C(OAK, 3 if tone == 4 else 1) if edge else C('ivory', tone - (k % 4 == 2)))
            c.dot(x, y - high, C(OAK, 4 if tone == 4 else 2)); c.dot(x, y - 1, C(OAK, 3 if tone == 4 else 1)); c.dot(x, y, C(OAK, 1))
            if not edge:
                c.dot(x, y - high + 3, C('woad', 3 if tone == 4 else 2)); c.dot(x, y - 5, C('woad', 3 if tone == 4 else 2))
    c.outline()
    return c, dict(foot=[11, 66])


def coin_flat():
    """One coin that has held up a theatre for a year: twice as wide as it was, and its king with it."""
    c = Cel(12, 10)
    c.map(2, 2, ['.444444.', '45554443', '45343432', '33322221', '.211111.'], {q: C('gilt', max(0, int(q) - 1)) for q in '12345'})
    c.outline()
    return c, dict(foot=[6, 7])


def coin_boxed():
    """The same, home, on the velvet made for it."""
    c = Cel(8, 5)
    c.map(1, 1, ['.4443.', '454332', '.3221.'], {q: C('gilt', max(0, int(q) - 1)) for q in '12345'})
    return c, dict(foot=[4, 3])


def duet_wedge():
    """Oak, cut to measure."""
    c = Cel(12, 10)
    c.map(2, 2, ['......44', '...44333', '.4433322', '43332221', '11111111'], {q: C(OAK, int(q)) for q in '1234'})
    c.outline()
    return c, dict(foot=[6, 7])


if __name__ == '__main__':
    pack('tale_duet', {f.__name__: f() for f in (duet_screen, coin_flat, coin_boxed, duet_wedge)})

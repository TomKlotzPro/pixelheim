"""The far courier (features/isle_far), as one makes them out in the haze: a boat, somebody up in it with a bag at their hip,
a donkey sat in the bow, a lamp at the stern; both arms up and down again in a loop of eight. Two tones and no outline: nobody
has ever seen them nearer. `python far_rower.py` draws assets/world/isle_far."""
from things_village import *

FAMILY = 'isle_far'
ARMS = ((27, 23), (21, 14), (22, 7), (26, 3.5))
WAVE = (0, 1, 2, 3, 2, 3, 2, 1)


def rower(hand):
    w, h = 58, 42
    c, yy, xx = canvas(w, h)
    blob = lambda x, y, rx, ry: ((xx + .5 - x) / rx) ** 2 + ((yy + .5 - y) / ry) ** 2 < 1
    def limb(a, b, r):
        along = np.clip(((xx + .5 - a[0]) * (b[0] - a[0]) + (yy + .5 - a[1]) * (b[1] - a[1])) / ((b[0] - a[0]) ** 2 + (b[1] - a[1]) ** 2), 0, 1)
        return np.hypot(xx + .5 - a[0] - along * (b[0] - a[0]), yy + .5 - a[1] - along * (b[1] - a[1])) < r
    far = np.zeros((h, w), bool)
    # the donkey, its two ears the highest thing of it
    far |= blob(17, 26, 6.5, 7) | poly(h, w, [(12, 24), (11, 14), (17, 13), (22, 24)]) | blob(12, 15, 4.2, 3.2) | blob(8, 17, 3.2, 2.3)
    far |= poly(h, w, [(12, 13), (10, 4), (12, 3), (15, 12)]) | poly(h, w, [(15, 13), (16, 4), (18, 4), (18, 13)])
    # who rows: legs, coat, bag, head, cap
    far |= poly(h, w, [(32, 30), (31, 16), (34, 13), (38, 13), (41, 16), (41, 30)]) | blob(36.5, 9, 3.6, 3.8)
    far |= poly(h, w, [(31, 8), (33, 4), (39, 4), (41, 8)]) | poly(h, w, [(29, 8), (29, 9), (34, 9), (34, 7)])
    far |= poly(h, w, [(40, 20), (46, 20), (46, 26), (40, 26)]) | limb((33, 16), hand, 1.5) | limb((40, 16), (73 - hand[0], hand[1]), 1.5)
    # the hull and its oar, the pole of the lamp
    hull = poly(h, w, [(3, 23), (9, 27), (30, 29), (48, 27), (55, 22), (53, 31), (47, 37), (12, 37), (6, 32)])
    c.fill(far, 'slate', 2)
    c.fill(far & ~np.roll(np.roll(far, 1, 0), 1, 1), 'slate', 3)
    c.fill(poly(h, w, [(50, 10), (51, 10), (51, 27), (50, 27)]), 'slate', 2)
    c.fill(hull, 'slate', 1)
    c.fill(hull & ~np.roll(hull, 1, 0), 'slate', 3)
    c.fill(poly(h, w, [(28, 26), (30, 26), (22, 39), (20, 39)]), 'slate', 2)
    c.fill(blob(50.5, 11, 2.6, 3), 'amber', 5)
    return c


def pieces():
    return {'rower': ([rower(ARMS[n]) for n in WAVE], {'foot': [29, 37]})}


if __name__ == '__main__':
    pack(FAMILY, pieces())

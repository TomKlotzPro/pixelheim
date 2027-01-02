"""Who races the courier's boat (features/boat, Dolphins): one of them in the seven tilts of a leap, out of the water nose first,
over, and in again, its back always the arc of it. `python dolphins.py` draws assets/world/dolphins."""
from things_village import *

FAMILY = 'dolphins'
TILTS = (58, 40, 20, 0, -20, -40, -58)
LONG = 31.


def leaping(tilt):
    """Its spine, bent the way it goes, and how thick it is along it: a beak, a brow, the deep of the chest, the stalk of the tail."""
    w, h = 52, 50
    c, yy, xx = canvas(w, h)
    s = np.linspace(0, 1, 90)
    a = np.radians(tilt)
    u, v = (.47 - s) * LONG, 15. * (s - .42) ** 2
    px, py = w / 2 + u * np.cos(a) + v * np.sin(a), h / 2 - u * np.sin(a) + v * np.cos(a)
    thick = np.interp(s, (0, .07, .12, .2, .36, .55, .78, .93, 1), (.8, 1.1, 2.3, 3.5, 4.3, 3.6, 1.7, .9, .7))
    # where each pixel lies by it: how far down the spine, and how far over its back (-1) or its belly (1)
    far = np.hypot(xx[..., None] + .5 - px, yy[..., None] + .5 - py) - thick
    k = far.argmin(-1)
    body = far.min(-1) < 0
    gx, gy = np.gradient(px), np.gradient(py)
    side = ((xx + .5 - px[k]) * gy[k] - (yy + .5 - py[k]) * gx[k]) / np.hypot(gx[k], gy[k]) / thick[k]
    # the fin on its back, the flukes and the flipper, each swept behind
    def swept(at, root, tip, over):
        i = int(at * 89)
        t = np.array([gx[i], gy[i]]) / np.hypot(gx[i], gy[i])
        n = np.array([t[1], -t[0]]) * over
        o = np.array([px[i], py[i]])
        return poly(h, w, [o - t * root, o + n * tip + t * tip * .8, o + t * root])
    c.fill(swept(.5, 3.4, 8.2, -1), 'slate', 1)
    c.fill(swept(.96, 1.6, 5.4, -1) | swept(.96, 1.6, 5.4, 1), 'slate', 1)
    c.fill(body, 'slate', np.where(side < -.72, 3, np.where(side < .02, 2, np.where(side < .38, 3, np.where(side < .8, 5, 4)))))
    c.fill(body & (s[k] < .11), 'slate', np.where(side < .2, 2, 4))
    c.fill(swept(.34, 1.8, 7., 1), 'slate', 1)
    i = int(.165 * 89)
    c.dot(int(px[i] + gy[i] * 0 + .0), int(py[i]), C('slate', 0))
    c.outline()
    return c


def pieces():
    cels = [leaping(t) for t in TILTS]
    return {'leap': (cels, {'foot': [cels[0].w // 2, cels[0].h // 2]})}


if __name__ == '__main__':
    pack(FAMILY, pieces())

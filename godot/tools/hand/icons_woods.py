"""The four woods Bertil's trees give (features/trade_wood/), a billet of each: its bark, its end, and what fell on it."""
from icons_food import across
from things_shapes import *


def billet(bark, tones, heart, mark, deep=.5):
    """A short length of it, its sawn end towards us. `tones` its bark's, `heart` the ramp and tone of the middle of its end."""
    def draw(c):
        yy, xx = across(c)
        k = c.w / 28
        ax, ay, bx, by, r = 8.4 * k, 18.4 * k, 20.6 * k, 9.6 * k, 5.8 * k
        long = np.hypot(bx - ax, by - ay)
        ux, uy = (bx - ax) / long, (by - ay) / long
        t, d = (xx - ax) * ux + (yy - ay) * uy, -(xx - ax) * uy + (yy - ay) * ux
        body = (np.abs(d) <= r) & (t >= 0) & (t <= long + r * .42 * np.sqrt(np.clip(1 - (d / r) ** 2, 0, 1)))
        q = d / r
        c.fill(body, bark, np.select([q < -.66, q < -.1, q < .5], [tones[0], tones[1], tones[2]], tones[3]))
        # Its furrows run along it.
        rut = body & (np.abs(np.sin(q * 7.5 + np.round(t / (3.4 * k)) * 1.7)) < .3 * deep) & (np.sin(t / k * .9 + q * 5) > -.35)
        c.fill(rut & (q > -.66), bark, max(tones[3] - 1, 0))
        end = (t / (r * .5)) ** 2 + q ** 2
        c.fill(end <= 1.05, bark, tones[3])
        c.fill(end <= .74, 'straw', 4)
        c.fill((end <= .74) & (d + t < -r * .2), 'straw', 5)
        c.fill(end <= .3, *heart)
        c.fill(end <= (.06 if k == 1 else .0), 'timber', 2)
        mark(c, k)
    return draw


def spots(ramp, *at):
    """Dots on the large one, and the first two alone on the small."""
    def draw(c, k):
        if k == 1:
            for x, y, tone in at:
                c.dot(x, y, C(ramp, tone))
        else:
            for x, y, tone in at[:3]:
                c.dot(int(x * k), int(y * k), C(ramp, tone))
    return draw


KEYS = spots('khaki', (18, 20, 4), (21, 19, 4), (20, 20, 3), (18, 21, 3), (18, 22, 3), (19, 23, 2), (21, 21, 3), (22, 22, 2), (20, 18, 2), (22, 20, 3))
LEAF = spots('leaf', (18, 20, 4), (20, 19, 4), (20, 21, 2), (17, 21, 4), (18, 21, 3), (19, 20, 4), (19, 21, 3), (21, 20, 3), (21, 19, 3), (22, 18, 3), (18, 22, 2), (20, 20, 3), (17, 22, 2), (22, 20, 2), (23, 17, 2))
SPRIG = spots('pine', (17, 21, 3), (20, 20, 4), (22, 19, 2), (18, 21, 3), (19, 20, 3), (21, 19, 3), (17, 19, 4), (19, 18, 4), (21, 17, 4), (18, 20, 4), (20, 18, 3), (19, 22, 2), (21, 21, 2), (23, 20, 2), (20, 21, 2), (22, 20, 2), (23, 18, 3))
BERRY = spots('ember', (19, 20, 4), (21, 21, 2), (20, 21, 3), (19, 21, 3), (20, 20, 4), (20, 22, 2), (21, 20, 3))

WOODS = {
    'ash_wood': billet('khaki', (4, 3, 3, 2), ('straw', 3), KEYS, .6),
    'oak_wood': billet('timber', (4, 3, 2, 1), ('timber', 4), LEAF, 1),
    'fir_wood': billet('russet', (4, 3, 2, 1), ('straw', 3), SPRIG, .8),
    'yew_wood': billet('russet', (5, 4, 3, 2), ('ember', 3), BERRY, .5),
}
SMALL = WOODS
LARGE = WOODS

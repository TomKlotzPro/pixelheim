"""What stands in the castle's bedchamber and in its library: a bed for five that one sleeps in, the village in two tall windows, a copper bath
before a painted screen; books to the cornice, a ladder that rolls, long windows one can sit in.

Drawn with the rest of the furniture (furniture.py)."""
from things_shapes import *
from masonry import ashlar, grid_of
from rooms import strokes, nudge

S, IRON, OAK = 'stone', 'blackiron', 'cocoa'
GILT = {q: C('gilt', t) for q, t in zip('6789=', range(5))}


# ---- what the windows look on: one long view, each window a stretch of it

VIEW = (150, 46)


def view_of_home():
    """The village from the castle's height: its roofs, the bell tower, the mountain behind; by night the same, a few windows awake, and the moon."""
    w, h = VIEW
    c, yy, xx = canvas(w, h)
    night = np.full((h, w), C('blue', 0))
    c.fill(yy >= 0, 'blue', 3); c.fill(yy > 13, 'blue', 4)
    for x, y, rx, ry in ((14, 8, 7, 1.7), (19, 7, 4, 2), (47, 11, 6, 1.6), (122, 9, 8, 1.8), (117, 8, 5, 2.2), (134, 14, 6, 1.4)):
        c.fill(ellipse(h, w, x, y, rx, ry), 'mist', 5); c.fill(ellipse(h, w, x + 1, y + 1.2, rx - 1, ry - .8), 'mist', 4)
    night[yy > 13] = C('blue', 1)
    g = rng(12)
    for _ in range(40):
        x, y = int(g.integers(0, w)), int(g.integers(0, 15))
        night[y, x] = C('blue', 3 if g.random() < .7 else 4)
    ridge = 21 - 14 * np.clip(1 - np.abs(xx - 31) / 21, 0, 1) - 6 * np.clip(1 - np.abs(xx - 51) / 14, 0, 1) - 6 * np.clip(1 - np.abs(xx - 128) / 26, 0, 1) - .9 * np.abs(np.sin(xx * .8))
    peak = yy >= ridge
    lee = peak & ((xx > 32 + (yy - 7) * .25) & (xx < 46) | (xx > 52) & (xx < 90) | (xx > 129))
    c.fill(peak, 'slate', 3); c.fill(lee, 'slate', 2)
    cap = peak & (yy < 12 + 1.6 * np.sin(xx * 1.7)) & (xx < 60)
    c.fill(cap, 'mist', 5); c.fill(cap & lee, 'mist', 3)
    night[peak] = C('ink', 2); night[cap] = C('blue', 1); night[cap & lee] = C('blue', 2)
    hill = yy >= 20 - 1.6 * np.sin(xx / 11 + .6)
    c.fill(hill, 'leaf', 3); c.fill(hill & ~move(hill, 0, 2), 'leaf', 4); night[hill] = C('jet', 1)
    for x in range(1, w, 4):                                                  # woods on its flank
        y = int(17 - 1.6 * np.sin(x / 11 + .6)) + (x * 7) % 3
        c.map(x, y, ['.p.', 'ppp', 'ppq'], {'p': C('leaf', 2), 'q': C('leaf', 1)}); night[y + 1:y + 3, x:x + 3] = C('jet', 0)
    roofs = [(13, 22, 11, 'tile', 2), (27, 23, 10, 'thatch', 2), (39, 21, 11, 'slate', 3), (113, 22, 11, 'thatch', 2), (126, 21, 12, 'tile', 2),
             (6, 29, 15, 'thatch', 2), (22, 30, 16, 'tile', 2), (40, 29, 14, 'thatch', 3), (95, 31, 13, 'slate', 3), (110, 30, 15, 'tile', 2), (127, 29, 16, 'slate', 3)]
    for k, (x, y, wide, ramp, t) in enumerate(roofs):                          # the far ones, then the near
        if k == 5:
            near = yy >= 28
            c.fill(near, 'leaf', 3); c.fill(near & (yy < 30), 'leaf', 4); night[near] = C('jet', 1)
        deep = 4 if k < 5 else 5
        body = (xx >= x + 1) & (xx <= x + wide - 2) & (yy > y + deep) & (yy <= y + deep + (4 if k < 5 else 9))
        c.fill(body, 'plaster', 3); c.fill(body & (xx > x + wide - 5), 'plaster', 2); night[body] = C('jet', 1)
        top_ = (yy >= y) & (yy <= y + deep) & (xx >= x + (y + deep - yy) * .7) & (xx <= x + wide - 1 - (y + deep - yy) * .3)
        c.fill(top_, ramp, t); c.fill(top_ & (yy == y), ramp, t + 1); c.fill(top_ & (yy == y + deep), ramp, t - 1); c.fill(top_ & (xx > x + wide - 4), ramp, t - 1); night[top_] = C('jet', 0); night[top_ & (yy == y)] = C('blue', 1)
        for i, q in enumerate((x + 3, x + wide - 6)):
            c.rect(q, y + deep + 2, q + 1, y + deep + 3, C('timber', 1))
            if (k * 2 + i) % 5 in (0, 3):                                      # who is still up
                night[y + deep + 2:y + deep + 4, q:q + 2] = C('flame', 2)
        if k % 2:
            c.rect(x + 3, y - 2, x + 4, y + 1, C(S, 2)); c.dot(x + 3, y - 2, C(S, 4))
    for x, y, r in ((25, 29, 3), (37, 28, 4), (108, 28, 4), (124, 28, 3.4), (144, 30, 4)):    # and what grew between them
        m = ellipse(h, w, x, y, r, r - .6)
        c.fill(m, 'leaf', 2); c.fill(m & ~move(m, 1, 1), 'leaf', 4); c.fill(m & ~move(m, -2, -2), 'leaf', 1); night[m] = C('ink', 2)
    tower = (xx >= 102) & (xx <= 108) & (yy >= 16) & (yy < 32)                 # the bell's
    c.fill(tower, 'plaster', 3); c.fill(tower & (xx > 106), 'plaster', 1); c.fill(tower & (xx == 102), 'plaster', 4); night[tower] = C('jet', 1)
    spire = (yy >= 7) & (yy <= 16) & (np.abs(xx - 105) <= (yy - 6) * .45)
    c.fill(spire, 'woad', 1); c.fill(spire & (xx < 105), 'woad', 2); night[spire] = C('jet', 0); night[spire & ~move(spire, -1, 0)] = C('blue', 2)
    c.rect(105, 5, 105, 7, C('gilt', 2)); c.rect(104, 19, 106, 22, C('jet', 1)); c.dot(105, 21, C('gilt', 2)); night[19:23, 104:107] = C('flame', 1)
    moon = ellipse(h, w, 121, 10, 5, 5)
    night[ellipse(h, w, 121, 10, 7.6, 7.6)] = C('blue', 1); night[moon] = C('pale', 5); night[moon & ellipse(h, w, 124, 12.4, 3.4, 3.2)] = C('pale', 4)
    for x, y in ((118, 9), (119, 9), (122, 7), (119, 12)):
        night[y, x] = C('pale', 4)
    c.glow = night
    return c


def tall_window(x0, seed):
    """Three cells wide and taller than the wall: its arch goes up through the coping, so that one sees more sky. A stretch of the view from `x0` on."""
    from furniture import hang, worn
    H = 47
    c, yy, xx = canvas(50, H)
    mid = 24.5
    arch = lambda half, top: ((np.abs(xx - mid) <= half) & (yy >= top + half * .62)) | ((np.hypot((xx - mid) / (half + .4), (yy - top - half * .62) / (half * .62)) <= 1) & (yy <= top + half * .62))
    outer, inner = arch(23, 1) & (yy <= H - 4), arch(18, 5) & (yy <= H - 9)
    c.fill(outer, S, 3); c.fill(outer & ~move(outer, 1, 1), S, 5); c.fill(outer & ~move(outer, -1, 0), S, 1); c.fill(outer & ~move(outer, 0, 1), S, 5)
    ang = np.degrees(np.arctan2(15.3 - yy, xx - mid))                          # the arch's stones, a key in the middle
    c.fill(outer & ~inner & (yy < 15) & ((ang % 22.5) < 3.2), S, 1)
    key_ = outer & ~inner & (yy < 8) & (np.abs(xx - mid) < 3.4 - yy * .12)
    c.fill(key_, S, 4); c.fill(key_ & (xx < mid - 2), S, 5); c.fill(key_ & (xx > mid + 1.6), S, 2)
    for y in range(18, H - 9, 7):
        c.fill(outer & ~inner & (yy == y), S, 1)
    c.fill(grow(inner) & ~inner, S, 1); c.fill(grow(inner) & ~inner & (yy > H - 11), S, 4)
    out = Cel(50, H)
    out.put(view_of_home(), 6 - x0, 1)
    c.c, c.glow = np.where(inner, out.c, c.c), np.where(inner, out.glow, -1)
    bars = inner & ((np.abs(xx - mid) < 1) | (np.abs(np.abs(xx - mid) - 9.5) < .6) | (yy == 16) | (yy == 27))
    lead = inner & ((np.abs(xx - mid) < 1) | (yy == 16))
    c.fill(bars, IRON, 2); c.fill(lead, S, 3); c.fill(lead & (xx < mid), S, 4); c.fill(lead & (yy == 16) & (np.abs(xx - mid) > 1), S, 2)
    c.rect(1, H - 9, 48, H - 6, C(S, 3)); c.rect(1, H - 9, 48, H - 9, C(S, 5)); c.rect(1, H - 6, 48, H - 6, C(S, 1)); worn(c, 2, 47, H - 9, seed, 11)
    for x in (14, 31):
        c.rect(x, H - 8, x, H - 6, C(S, 1))
    c.rect(3, H - 5, 46, H - 5, C(S, 0))
    c, said = hang(c, 3)
    return c, dict(said, panes=[8, 7, 37, H - 14], reach=112, **({'moon': True} if x0 > 90 else {}))


# ---- the bed

def _velvet(c, m, ramp, t, x, wide=5.0, seed=0):
    """Heavy cloth hanging on `m`: deep folds, their crests lit from the left. `x`: how far along it each pixel is."""
    fold = np.sin(x / wide * 6.283 + seed) + .45 * np.sin(x / wide * 2.4 + seed * 2)
    c.fill(m, ramp, np.select([fold > .95, fold > -.15, fold > -.95], [t + 1, t, t - 1], max(0, t - 2)))


CREST = ['.......=9.......', '......=998......', '..9...9987...8..', '.998.899887.987.', '.88798989878877.', '..877988887776..', '...8888877766...', '..777777776666..']


def bed_great():
    """The canopy bed: red velvet lined with the night, a crest nobody asked for, linen for five. A blanket from the road lies across its foot, darned."""
    from furniture import piece, stand, worn, leg
    c, yy, xx, cx, y1 = piece(4, 3, 40, 3)
    mid = c.w / 2 - .5
    # the wall behind, night-blue lining in folds, a few gold stamps
    back = (yy >= 13) & (yy <= 46) & (np.abs(xx - mid) <= 27)
    _velvet(c, back, 'tar', 1, np.abs(xx - mid), 7)
    c.fill(back & (yy < 21), 'tar', 0)
    for k, y in enumerate((23, 30)):
        for x in range(int(mid) - 18 + (k % 2) * 6, int(mid) + 20, 12):
            c.map(x, y, ['.8.', '8=8', '.8.'], GILT)
    head = (np.abs(xx - mid) <= 23) & (yy >= 37) & (yy <= 50) | (np.hypot((xx - mid) / 15, (yy - 38) / 8.5) <= 1) & (yy <= 38)
    c.fill(head, OAK, 2); c.fill(head & ~move(head, 0, 1), OAK, 4); c.fill(head & move(head, 0, 1) & ~move(head, 0, 2), OAK, 3); c.fill(head & ~move(head, 1, 0), OAK, 4); c.fill(head & ~move(head, -1, 0), OAK, 0)
    for x in (int(mid) - 20, int(mid) + 13):                                   # a panel each side, the sealed letter between
        c.rect(x, 40, x + 8, 47, C(OAK, 1)); c.rect(x + 1, 41, x + 8, 47, C(OAK, 3)); c.rect(x + 1, 41, x + 7, 46, C(OAK, 2))
    c.map(int(mid) - 5, 34, ['999999999999', '979999999977', '987799997787', '98887RR78887', '98888RR88887', '988888888887', '877777777777'], {**GILT, 'R': C('wine', 2)})
    # the bed itself
    x0, x1 = int(mid) - 27, int(mid) + 28
    c.rect(x0, 47, x1, y1 - 6, C(OAK, 1))
    for a, b in ((x0 + 4, int(mid) - 2), (int(mid) + 3, x1 - 4)):              # two great pillows
        c.rect(a + 1, 46, b - 1, 54, C('plaster', 4)); c.rect(a, 47, b, 53, C('plaster', 4)); c.rect(a + 1, 54, b - 1, 54, C('plaster', 2)); c.rect(b, 48, b, 53, C('plaster', 2)); c.rect(a + 2, 53, b - 1, 53, C('plaster', 3))
        c.rect(a + 2, 47, a + 9, 47, C('plaster', 5)); c.rect((a + b) // 2 - 4, 49, (a + b) // 2 + 5, 50, C('plaster', 3)); c.rect((a + b) // 2 - 2, 50, (a + b) // 2 + 3, 51, C('ivory', 2)); c.dot(a + 1, 47, C('plaster', 3)); c.dot(b - 1, 47, C('plaster', 3))
    m = int(mid)                                                              # and a small one between them, where the head goes
    c.rect(m - 11, 46, m + 12, 55, C('plaster', 2)); c.rect(m - 10, 47, m + 11, 54, C('plaster', 5)); c.rect(m + 10, 48, m + 11, 54, C('plaster', 4)); c.rect(m - 8, 54, m + 11, 54, C('plaster', 3))
    for x in (m - 7, m + 7):                                                 # a linen case, banded at its ends
        c.rect(x, 47, x, 54, C('slate', 4)); c.dot(x, 54, C('slate', 3))
    c.rect(m - 3, 49, m + 3, 49, C('plaster', 4)); c.rect(m - 4, 50, m + 4, 50, C('plaster', 3)); c.rect(m - 3, 51, m + 3, 51, C('plaster', 4))
    for x in (m - 11, m + 12):
        c.dot(x, 46, C('plaster', 4)); c.dot(x, 55, C('plaster', 4))
    c.rect(x0 + 1, 55, x1 - 1, 58, C('plaster', 4)); c.rect(x0 + 1, 55, x1 - 1, 55, C('plaster', 3)); c.rect(x0 + 1, 58, x1 - 1, 58, C('ivory', 1))   # the sheet turned down, its hem embroidered
    for x in range(x0 + 4, x1 - 3, 6):
        c.map(x, 56, ['b.b', '.b.'], {'b': C('slate', 3)})
    cover = (xx >= x0) & (xx <= x1) & (yy >= 59) & (yy <= y1 - 6)
    c.fill(cover, 'wine', 2)
    u, v = np.abs(xx - mid), yy - 59
    c.fill(cover & (u < 19) & (((xx - int(mid) + 2 * v) % 16 < 1.5) | ((xx - int(mid) - 2 * v) % 16 < 1.5)), 'wine', 1)                            # quilted
    c.fill(cover & (u >= 20) & (u < 21), 'gilt', 2); c.fill(cover & (u >= 21) & (u < 24), 'wine', 1); c.fill(cover & (u >= 24), 'wine', 2)
    c.fill(cover & (xx <= x0 + 1), 'wine', 3); c.fill(cover & (xx >= x1 - 2), 'wine', 0); c.fill(cover & (yy == 59), 'wine', 1); c.fill(cover & (yy == 60) & (xx < mid), 'wine', 3)
    throw = (xx >= x0 - 1) & (xx <= x1 + 1) & (yy >= 71) & (yy <= 78)          # the wool of the road, grey and blue
    c.fill(throw, 'slate', 2); c.fill(throw & (yy == 71), 'slate', 4); c.fill(throw & ((yy == 73) | (yy == 77)), 'slate', 1); c.fill(throw & (yy == 75) & (xx % 6 < 4), 'ivory', 2); c.fill(throw & (xx > x1 - 2), 'slate', 0); c.shade(throw & (np.abs(xx - mid + 9 - (yy - 71) * .3) < 1), -1)
    c.rect(x1 - 15, 73, x1 - 12, 76, C('rust', 2)); c.rect(x1 - 15, 73, x1 - 12, 73, C('rust', 3)); c.dot(x1 - 16, 74, C('ivory', 3)); c.dot(x1 - 11, 75, C('ivory', 3))   # the darn
    # its foot: a low board, two posts with a gilt ball
    c.rect(x0 - 1, y1 - 8, x1 + 1, y1 - 1, C(OAK, 2)); c.rect(x0 - 1, y1 - 8, x1 + 1, y1 - 8, C(OAK, 4)); c.rect(x0 - 1, y1 - 7, x1 + 1, y1 - 7, C(OAK, 3)); worn(c, x0, x1, y1 - 8, 5, 9); c.rect(x0 - 1, y1 - 1, x1 + 1, y1 - 1, C(OAK, 0))
    for a in range(x0 + 4, x1 - 8, 13):
        c.rect(a, y1 - 5, a + 9, y1 - 3, C(OAK, 1)); c.rect(a + 1, y1 - 4, a + 9, y1 - 3, C(OAK, 3))
    for x in (x0 - 3, x1):
        leg(c, x, y1 - 14, y1, 4, OAK, 3); c.map(x - 1, y1 - 19, ['.9=8..', '9=9987', '999877', '.8877.', '..77..'], GILT); c.rect(x, y1 - 14, x + 3, y1 - 13, C('gilt', 1)); c.rect(x, y1 - 2, x + 3, y1, C(OAK, 1))
    # the hangings, drawn in by a cord, falling to the floor beside the pillows
    for way in (-1, 1):
        d = (xx - mid) * way                                                   # 0 in the middle, growing outwards
        inside = np.select([yy < 20, yy < 41, yy < 45], [19 - (yy - 12) * .1, 18.4 + np.clip(yy - 20, 0, 99) ** 1.35 * .155, 27.4], 27.4 - (yy - 45) * .14)
        m = (d >= inside) & (d <= 32.4 - (yy > 41) * (yy < 46) * 1.2) & (yy >= 12) & (yy <= 63)
        _velvet(c, m, 'wine', 2 if way < 0 else 1, d - inside * .55, 5.6, .8)
        c.fill(m & (d < inside + 1), 'tar', 2 if way > 0 else 1)
        c.fill(m & (yy >= 62), 'gilt', 1); c.fill(m & (yy == 62) & ((xx % 3) > 0), 'gilt', 2)
        cord = m & (yy >= 42) & (yy <= 44)
        c.fill(cord, 'gilt', 2); c.fill(cord & (yy == 42), 'gilt', 4); c.fill(cord & (yy == 44), 'gilt', 1)
        a = int(mid + way * 29)
        c.map(a - 1, 45, ['.9.', '998', '.8.', '9=8', '987', '7.7'], GILT)
    # the canopy: a carved cornice, its crest, a valance in deep scallops
    a, b = int(mid) - 33, int(mid) + 34
    for x in range(a + 1, b):
        k = (x - a - 1) % 11
        low = 16 + int(round(3.2 * np.sin(np.pi * (k + .5) / 11)))
        c.rect(x, 11, x, low, C('wine', (3, 3, 2, 2, 2, 2, 2, 1, 1, 1, 0)[k])); c.dot(x, low, C('gilt', 3 if k < 6 else 2)); c.dot(x, low + 1, C('gilt', 1))
        if k == 5:
            c.map(x - 1, low + 1, ['.8.', '987', '.7.'], GILT)
    c.rect(a, 11, b, 11, C('wine', 0))
    c.rect(a, 6, b, 10, C(OAK, 3)); c.rect(a, 6, b, 6, C('gilt', 3)); c.rect(a, 7, b, 7, C(OAK, 4)); c.rect(a, 10, b, 10, C('gilt', 1)); c.rect(a, 9, b, 9, C(OAK, 1)); c.rect(b, 7, b, 9, C(OAK, 1)); worn(c, a, b, 6, 8, 12)
    c.map(int(mid) - 7, 0, CREST, GILT)
    for x in (a, b - 3):
        c.map(x, 2, ['.98.', '9=87', '9887', '.77.'], GILT)
    return stand(c, 4, 3)


def covers_great():
    """What goes over whoever sleeps there: the bed open in its middle, then its covers drawn up round one body, twice, a breath apart."""
    bed, facts = bed_great()
    yy, xx = grid_of(bed)
    mid, chin, y1 = bed.w // 2, 58, 72
    inside = (xx >= mid - 26) & (xx <= mid + 26) & (yy > chin - 2) & (yy <= y1)
    side = (xx - mid) / 11.5
    was = bed.c
    thrown = Cel(bed.w, bed.h)                                                 # the covers thrown to the right, over the empty half
    lane = inside & (xx <= mid + 13 - (yy - chin) * .25) & (xx >= mid - 15)
    thrown.fill(lane, 'plaster', 4); thrown.shade(lane & (np.abs(xx - mid + 2 - (yy - chin) * .3) < 2), -1); thrown.fill(lane & (yy == chin + 5) & (np.abs(xx - mid) < 7), 'plaster', 3); thrown.fill(lane & (xx <= mid - 14), 'plaster', 2)
    fold = inside & ~lane & (xx > mid) & (xx <= mid + 19 - (yy - chin) * .25)
    thrown.fill(fold, 'plaster', 3); thrown.fill(fold & ~move(fold, 1, 0), 'plaster', 5); thrown.fill(fold & ~move(fold, -1, 0), 'wine', 0)
    foot = inside & (xx >= mid - 16) & (xx <= mid + 14) & (yy >= y1 - 3)
    thrown.fill(foot, 'wine', 2); thrown.fill(foot & (yy == y1 - 3), 'wine', 3); thrown.fill(foot & (yy == y1), 'wine', 1)
    out = [thrown]
    for breath in (0, 1):
        c = Cel(bed.w, bed.h)
        rise = np.round((2.4 + breath * (yy < chin + 9)) * np.clip(1 - side ** 2 * 1.02, 0, 1)).astype(int)
        top = chin + 2 - rise
        m = inside & (yy >= top) & (np.abs(side) < 1.25)
        c.c = np.where(m, was[np.clip(yy + rise, chin + 5, y1), xx], -1)
        c.fill(m & (yy < top + 3), 'plaster', 4); c.fill(m & (yy < top + 3) & (side > .5), 'plaster', 3); c.fill(m & (yy == top) & (side < .3), 'plaster', 5); c.fill(m & (yy == top + 3), 'wine', 1)
        c.shade(m & (yy > top + 3) & (side > -.8) & (side < -.35), 1); c.shade(m & (yy > top + 3) & (side > .45) & (side < 1), -1)
        c.shade(m & (np.abs(side - .05) < .09) & (yy > chin + 9), -1)
        out.append(c)
    return out, dict(facts, chin=[mid, chin], inside=[mid - 13, mid + 13, y1])


# ---- the fire, the bath, what one dresses at

def tent_painted(n, x, y):
    """A small oil in a gilt frame: a tent, a fire, a great deal of sky. The only thing the hero hung here themselves."""
    n.rect(x, y, x + 25, y + 19, C('gilt', 2)); n.rect(x, y, x + 25, y, C('gilt', 4)); n.rect(x, y, x, y + 19, C('gilt', 3)); n.rect(x + 25, y + 1, x + 25, y + 19, C('gilt', 1)); n.rect(x, y + 19, x + 25, y + 19, C('gilt', 1)); n.rect(x + 2, y + 2, x + 23, y + 17, C(OAK, 0))
    n.map(x + 3, y + 3, ['bbbbsbbbbbbbbbmmbbbb', 'bbbbbbbbbsbbbmmbbbsb', 'bsbbbbbbbbbbbmmbbbbb', 'bbbbbbbsbbbbbbmmbbbb', 'ccccbbbbbbbbbbbbbbcc', 'cchcccbbbcbbbbcccccc', 'chhhhccccwcccchhhccc', 'hhhhhhhcwWvchhhhhhhh', 'gggghhhwWWvvhhhhhggg',
                              'gggggggwWovvvggggggg', 'ggggggwWoovvvggggggg', 'gggGGwWWOoVvvvgfgggg', 'GGGGGGGGOOGGGGfFfGGG', 'GGGGgGGGGGGGGGtFtGGG'],
          {'b': C('blue', 0), 'c': C('blue', 1), 's': C('blue', 4), 'm': C('pale', 4), 'h': C('pine', 0), 'g': C('pine', 1), 'G': C('pine', 2), 'w': C('canvas', 4), 'W': C('canvas', 3), 'v': C('canvas', 2), 'V': C('canvas', 1), 'o': C('flame', 2), 'O': C('flame', 1), 'f': C('flame', 1), 'F': C('flame', 3), 't': C('timber', 1)})


def hearth_chamber(frame):
    """Pale stone, a small painting over it; inside, blue tiles a sailor paid a debt with. The clock on the mantel is right twice a day, and nobody minds."""
    from furniture import fire, coals, candle, worn, HEARTH
    c, yy, xx = canvas(66, 66)
    foot, mid = 63, 32.5
    ashlar(c, 13, 5, 52, 34, 211, 4, 6, 15)
    lean = np.abs(xx - mid) > 20 - np.clip(20 - yy, 0, 20) * .12
    c.c[lean & (yy < 35)] = -1
    c.shade((xx > 47) & (yy < 35), -1); c.shade((np.abs(xx - mid + (noise(66, 66, 6, 4) - .5) * 9) < (yy - 20) * .5) & (yy < 35) & (yy > 20), -1)
    c.rect(11, 1, 54, 4, C(S, 4)); c.rect(11, 1, 54, 1, C(S, 5)); c.rect(11, 4, 54, 4, C(S, 1)); c.rect(16, 2, 49, 2, C('soot', 1))
    lay(c, tent_painted, 20, 8, line=(S, 1))
    ashlar(c, 3, 39, 62, foot, 217, 4, 8, 16)
    c.shade((xx > 58) & (yy > 38), -1)
    mouth = (np.abs(xx - mid) <= 20) & (yy > 41) & (yy <= foot - 3) & ~((yy < 46) & (np.abs(xx - mid) > 20 - (46 - yy) * 1.7))
    rim = grow(grow(mouth)) & ~mouth & (yy > 38)
    c.fill(rim, S, 5); c.fill(rim & (xx > mid + 18), S, 3); c.fill(grow(mouth) & ~mouth & (yy > 38), S, 1)
    c.fill(mouth, 'ink', 0)
    q = np.hypot((xx - mid) / 21, (yy - 61) / 19) + (noise(66, 66, 5, 27) - .5) * .2
    for r, t in ((1.0, 0), (.76, 1), (.5, 2)):
        m = mouth & (q < r)
        c.fill(m, 'ember', t); c.glow = np.where(m, C('ember', t), c.glow)
    brick = mouth & (q < .95) & ((yy % 5 == 1) | ((xx + yy // 5 * 5) % 10 == 0))
    c.c = np.where(brick, shift(c.c, -1), c.c)
    for x in (13, 47):                                                         # the tiles, three a side: a ship, a windmill, a ship
        for k, y in enumerate((46, 51, 56)):
            c.rect(x, y, x + 4, y + 4, C('mist', 4)); c.rect(x, y + 4, x + 4, y + 4, C('mist', 2)); c.rect(x + 4, y, x + 4, y + 4, C('mist', 2))
            c.map(x, y, ['..b.', '.bb.', 'bbbb'] if k % 2 == 0 else ['b..b', '.bb.', 'b..b'], {'b': C('blue', 1)})
    coals(c, 19, 45, foot - 5, foot - 3, frame, 41)
    for x, k in ((-5, 1), (5, 4)):
        fire(c, mid + x, foot - 6, frame + k, .8, HEARTH)
    lay(c, lambda n: (rod(n, [(20, foot - 6), (40, foot - 4)], 1.4, OAK, 2), rod(n, [(28, foot - 4), (46, foot - 7)], 1.3, OAK, 1)), line=(OAK, 0))
    for x in (23, 37):
        c.rect(x, foot - 6, x + 2, foot - 6, C('ember', 4))
    for x in (18, 46):
        c.rect(x, foot - 12, x, foot - 3, C(IRON, 3)); c.map(x - 1, foot - 15, ['.9.', '987', '.7.'], GILT)
    c.rect(1, 35, 64, 39, C(S, 4)); c.rect(1, 35, 64, 35, C(S, 5)); c.rect(1, 38, 64, 38, C(S, 2)); c.rect(1, 39, 64, 39, C(S, 0)); worn(c, 2, 63, 35, 19, 12)
    for x in (5, 57):                                                          # carved ends
        c.map(x, 40, ['5554', '5443', '.543', '.443', '..32'], {str(t): C(S, t) for t in range(6)})
    f, g = candle(c, 5, 34, 6, frame), candle(c, 58, 34, 4, frame + 2)
    for x in (3, 56):
        c.rect(x, 34, x + 5, 34, C('gilt', 2)); c.rect(x, 34, x + 1, 34, C('gilt', 4))
    lay(c, lambda n: n.map(11, 26, ['...77...', '..9998..', '.9wwww7.', '.9wkww7.', '.9wkkw7.', '.9wwww7.', '.999877.', '99998777'], {**GILT, 'w': C('ivory', 4), 'k': INK}), line=(S, 1))   # the clock
    lay(c, lambda n: n.map(47, 28, ['.sssssr', 'srsssrs', 'ssrsrss', 'sssrsss', 'rrrrrrr'], {'s': C('ivory', 3), 'r': C('ivory', 1)}), line=(S, 1))       # a letter to answer
    c.rect(1, foot - 2, 64, foot, C(S, 3)); c.rect(1, foot - 2, 64, foot - 2, C(S, 5)); c.rect(1, foot, 64, foot, C(S, 1)); worn(c, 1, 64, foot - 2, 12)
    for x in (18, 44):
        c.rect(x, foot - 1, x, foot, C(S, 1))
    c.rect(26, foot - 2, 38, foot - 2, C('ash', 4))
    return c, f, g


def bath_copper(frame):
    """Beaten from one sheet by Tomas's cousin, higher at one end to lean on; the water still hot, a cork ship on it."""
    from furniture import piece
    c, yy, xx, cx, y1 = piece(3, 2, 2, 1)
    cu, mid, my = 'copper', (c.w - 1) / 2, 14
    for x in (9, 38):                                                          # its feet
        c.rect(x, y1 - 5, x + 5, y1, C('gilt', 1)); c.rect(x, y1 - 5, x + 1, y1 - 1, C('gilt', 3)); c.rect(x - 1, y1 - 1, x + 6, y1, C('gilt', 0)); c.rect(x - 1, y1 - 1, x + 2, y1 - 1, C('gilt', 2))
    rise = np.clip((14 - xx) / 14, 0, 1) ** 1.5 * 6                            # the end one leans on
    rim = np.hypot((xx - mid) / 23.4, (yy + rise * .7 - my) / 9.6)
    body = (np.abs(xx - mid) <= 23.2 - np.clip(yy - my, 0, 99) ** 1.7 * .035) & (yy >= my - rise) & (yy <= y1 - 3) & ((yy <= y1 - 7) | (np.hypot((xx - mid) / 22, (yy - (y1 - 13)) / 10.4) <= 1))
    q = (xx - mid) / 23
    c.fill(body, cu, np.select([q < -.82, q < -.3, q < .28, q < .72], [3, 4, 3, 2], 1))
    c.fill(body & (np.abs(q + .56) < .07) & (yy > my + 5) & (yy < y1 - 7), cu, 5)
    c.fill(body & (yy > y1 - 7), cu, np.where(q < .1, 2, 1)); c.fill(body & (np.abs(yy - (y1 - 9)) < .6) & (q > -.7), cu, 1)
    for x in range(8, 46, 5):                                                  # where the hammer fell
        for y in (22, 26):
            if body[y, x]:
                nudge(c, x + (y == 26) * 2, y, -1); nudge(c, x + 1 + (y == 26) * 2, y, -1)
    lip = rim <= 1
    c.fill(lip, cu, 4); c.fill(lip & ~move(lip, 1, 1), cu, 5); c.fill(lip & ~move(lip, -1, -1), cu, 3)
    hole = np.hypot((xx - mid) / 20.6, (yy + rise * .55 - my) / 7.4) <= 1
    c.fill(hole, cu, 1); c.fill(hole & (yy < my - 3), cu, 0); c.fill(hole & (xx < 11), cu, 2)
    water = hole & (np.hypot((xx - mid - 1) / 18.6, (yy - my - 1.6) / 5) <= 1)
    c.fill(water, 'water', 3); c.fill(water & (yy < my), 'water', 2); c.fill(water & (noise(c.h, c.w, 6, 50 + frame, 2) > .62), 'water', 4)
    foam = water & ((np.hypot((xx - 37) / 7, (yy - 14) / 3) < 1) | (np.hypot((xx - 31) / 4, (yy - 17) / 1.8) < 1))
    c.fill(foam, 'plaster', 5); c.fill(foam & ~move(foam, 0, -1), 'plaster', 3); c.fill(foam & (xx > 39), 'plaster', 4)
    dy = frame % 2
    c.map(20, 11 + dy, ['..w..', '..ww.', '..w..', 'tttt.', '.uu..'], {'w': C('plaster', 5), 't': C('tan', 3), 'u': C('umber', 2)})
    towel = (xx >= 9) & (xx <= 16) & (yy >= my + 5 - (xx < 12)) & (yy <= 29 + (xx % 3 == 0))    # over the edge, with a blue line
    c.fill(towel, 'plaster', 4); c.fill(towel & (xx >= 15), 'plaster', 2); c.fill(towel & (yy == 26), 'slate', 3); c.fill(towel & (xx == 9), 'plaster', 5); c.fill(towel & (xx == 12), 'plaster', 3)
    return c


def screen_painted():
    """Four leaves of it, painted by somebody homesick for the coast: reeds, two herons, a boat going home. It keeps the draught off, and the eyes."""
    from furniture import piece, stand
    c, yy, xx, cx, y1 = piece(4, 1, 30)
    foot = y1 - 7
    picture, py, px = canvas(66, 44)
    picture.fill(py >= 0, 'ivory', 3); picture.fill(py > 19, 'pool', 4); picture.fill(py > 31, 'pool', 3)
    sun = ellipse(44, 66, 40, 11, 5.2, 5.2)
    picture.fill(sun, 'rust', 3); picture.fill(sun & (py % 3 == 1) & (py > 11), 'ivory', 3)
    hills = py > 17 - 5 * np.clip(1 - np.abs(px - 12) / 17, 0, 1) - 3 * np.clip(1 - np.abs(px - 36) / 16, 0, 1)
    picture.fill(hills & (py <= 19), 'pool', 3)
    for y, a, b in ((23, 3, 13), (25, 30, 44), (27, 8, 17), (29, 48, 62), (34, 20, 33), (36, 38, 47)):
        picture.rect(a, y, b, y, C('pool', 5))
    picture.map(37, 20, ['..w...', '..ww..', '..www.', '..w...', 'ttttt.', '.uuu..'], {'w': C('plaster', 5), 't': C('umber', 1), 'u': C('umber', 0)})
    for x, y, flip in ((20, 18, False), (52, 20, True)):                       # the herons, one looks, one fishes
        picture.map(x, y, ['..kk....', '.wwkkkk.' if not flip else '.wwkkk..', '.ww.....', '.ww.....', '..wwsss.', '..wwwsss', '...wwss.', '....l.l.', '....l.l.', '....l.l.', '....l.l.', '....l.l.'], {'w': C('plaster', 5), 's': C('slate', 3), 'k': C('tar', 1), 'l': C('tar', 2)}, flip)
    for x, h, lean in ((3, 15, 1), (6, 20, 1), (8, 12, -1), (17, 9, 1), (31, 15, -1), (34, 10, 1), (59, 19, -1), (62, 14, -1), (47, 13, -1)):
        for i in range(h):
            picture.dot(x + int(lean * (i / h) ** 2 * 4), 42 - i, C('moss', 2 + (i > h * .6)))
        if h > 13:
            picture.rect(x + lean * 4, 42 - h - 3, x + lean * 4, 42 - h + 1, C('umber', 2))
    for k in range(4):                                                         # leaves folded one towards us, one away
        x0, away = 1 + k * 16, k % 2
        for i in range(16):
            by = round((i if away else 15 - i) * .27)
            t = -1 if away else 0
            x = x0 + i
            c.rect(x, 2 + by, x, foot + by, C(OAK, 3 + t))
            for y in range(4 + by, foot - 7 + by):
                if 1 < i < 14:
                    j = min(43, y - by - 2)
                    c.dot(x, y, int(shift(picture.c[j, min(65, k * 16 + i)], t)))
            if 1 < i < 14:
                c.rect(x, foot - 6 + by, x, foot - 2 + by, C('wine', 2 + t)); c.dot(x, foot - 6 + by, C('gilt', 2 + t)); c.dot(x, foot - 7 + by, C(OAK, 1))
            c.dot(x, 2 + by, C('gilt', 3 + t)); c.dot(x, 3 + by, C('gilt', 1)); c.dot(x, foot + by, C(OAK, 1))
        for i in (0, 15):
            by = round((i if away else 15 - i) * .27)
            c.rect(x0 + i, 2 + by, x0 + i, foot + 3 + by, C(OAK, 4 + t if i == 0 else 1))
    return stand(c, 4, 1)


def wardrobe():
    """Oak, big enough for a court and always open: eleven hangers and the one coat. On top, rolled and roped, the tent. In case."""
    from furniture import piece, stand, worn, panel
    c, yy, xx, cx, y1 = piece(3, 1, 40)
    x0, x1, y0 = 3, 46, 14
    c.rect(x0, y0, x1, y1 - 3, C(OAK, 2)); c.rect(x0, y0, x0, y1 - 3, C(OAK, 4)); c.rect(x1 - 1, y0, x1, y1 - 3, C(OAK, 1))
    c.rect(x0 - 1, y1 - 7, x1 + 1, y1 - 2, C(OAK, 2)); c.rect(x0 - 1, y1 - 7, x1 + 1, y1 - 7, C(OAK, 4)); c.rect(x0 - 1, y1 - 2, x1 + 1, y1 - 2, C(OAK, 0))
    c.rect(x0 + 4, y1 - 5, x1 - 4, y1 - 3, C(OAK, 1)); c.rect(x0 + 5, y1 - 4, x1 - 4, y1 - 3, C(OAK, 3)); c.rect(23, y1 - 4, 26, y1 - 4, C('gilt', 3)); c.rect(23, y1 - 3, 26, y1 - 3, C('gilt', 1))      # a drawer
    for x in (x0, x1 - 5):
        c.rect(x, y1 - 1, x + 5, y1, C(OAK, 1)); c.rect(x, y1 - 1, x + 2, y1 - 1, C(OAK, 3))
    a, b, t0, t1 = 12, 37, y0 + 6, y1 - 9
    c.rect(a, t0, b, t1, C('ink', 0)); c.rect(a, t0, b, t0 + 1, C('jet', 0)); c.rect(a + 1, t1 - 1, b, t1, C(OAK, 1)); c.rect(a, t0 + 3, b, t0 + 3, C('gilt', 1)); c.rect(a, t0 + 3, a + 8, t0 + 3, C('gilt', 3))
    for x in (13, 24, 27, 30, 33):                                             # the bare ones
        c.map(x, t0 + 4, ['.t..', '.t..', 'ttt.', 't..t'], {'t': C(T, 3)}); c.dot(x + 3, t0 + 7, C(T, 2))
    lay(c, lambda n: n.map(15, t0 + 4, ['....t....', '...ttt...', '..xyyxw..', '.xyyyxxw.', 'xyyy8xxwv', 'xyyx8xxwv', 'xyyx8xxwv', 'x.yx8xx.v', '..yx8xx..', '..yxxxw..', '..yxxxw..', '..yxwxw..', '..xxwxw..', '..xxwww..', '..888877.'], {'t': C(T, 4), 'x': C('slate', 2), 'y': C('slate', 3), 'w': C('slate', 1), 'v': C('slate', 0), '8': C('gilt', 3), '7': C('gilt', 1)}), line=('ink', 0))
    lay(c, lambda n: n.map(27, t1 - 5, ['bB..bB.', 'bB..bB.', 'bB..bB.', 'bBB.bBB', 'kkk.kkk'], {'b': C('boot', 3), 'B': C('boot', 2), 'k': C('boot', 0)}), line=('ink', 0))
    for x, way in ((4, 1), (38, -1)):                                          # the doors, folded back
        c.rect(x, y0 + 5, x + 7, y1 - 8, C(OAK, 3 if way > 0 else 2)); c.rect(x, y0 + 5, x, y1 - 8, C(OAK, 4 if way > 0 else 3)); c.rect(x + 7, y0 + 5, x + 7, y1 - 8, C(OAK, 1))
        for p, q in ((y0 + 8, y0 + 20), (y0 + 24, y1 - 11)):
            c.rect(x + 2, p, x + 5, q, C(OAK, 1)); c.rect(x + 3, p + 1, x + 5, q, C(OAK, 4 if way > 0 else 3)); c.rect(x + 3, p + 1, x + 4, q - 1, C(OAK, 2))
        c.rect(x + (6 if way > 0 else 1), y0 + 21, x + (6 if way > 0 else 1), y0 + 23, C('gilt', 3))
    c.rect(x0 - 2, y0 - 1, x1 + 2, y0 + 3, C(OAK, 3)); c.rect(x0 - 2, y0 - 1, x1 + 2, y0 - 1, C(OAK, 5)); c.rect(x0 - 2, y0 + 1, x1 + 2, y0 + 1, C(OAK, 2)); c.rect(x0 - 2, y0 + 3, x1 + 2, y0 + 3, C(OAK, 0)); worn(c, x0 - 1, x1 + 1, y0 - 1, 6, 9)
    # the tent, as it was carried
    roll = (xx >= 9) & (xx <= 38) & (yy >= 4) & (yy <= y0 - 2)
    c.fill(roll, 'canvas', 3); c.fill(roll & (yy < 6), 'canvas', 5); c.fill(roll & (yy > 9), 'canvas', 2); c.fill(roll & (yy == y0 - 2), 'canvas', 1); c.fill(roll & (yy == 8) & (xx % 9 < 6), 'canvas', 2)
    end = ellipse(c.h, c.w, 38.5, 8, 3.6, 4.4)
    c.fill(end, 'canvas', 3); c.fill(end & ~move(end, 1, 1), 'canvas', 5); c.fill(ellipse(c.h, c.w, 38.5, 8, 1.9, 2.5), 'canvas', 1); c.fill(ellipse(c.h, c.w, 38.7, 8.2, .9, 1.2), 'canvas', 4)
    for x in (14, 30):
        c.rect(x, 3, x + 1, y0 - 2, C('hide', 3)); c.rect(x, 3, x, y0 - 2, C('hide', 4)); c.map(x - 1, 8, ['h..h', '.hh.'], {'h': C('hide', 2)})
    c.rect(5, 6, 8, 7, C(T, 3)); c.rect(5, 6, 8, 6, C(T, 5))                   # its pole
    return stand(c, 3, 1)


def mirror_long():
    """A long glass in a walnut frame, tilted to be kind."""
    from furniture import piece, stand
    c, yy, xx, cx, y1 = piece(1, 1, 30, 3)
    mid = (c.w - 1) / 2
    for x in (3, c.w - 6):                                                     # its two posts on their feet
        c.rect(x, 12, x + 1, y1 - 2, C(OAK, 4)); c.rect(x + 1, 12, x + 1, y1 - 2, C(OAK, 1)); c.map(x - 1, 8, ['.9..', '9=8.', '887.', '.7..'], GILT)
        c.rect(x - 2, y1 - 1, x + 3, y1, C(OAK, 2)); c.rect(x - 2, y1 - 1, x + 2, y1 - 1, C(OAK, 4))
    c.rect(4, y1 - 5, c.w - 6, y1 - 4, C(OAK, 2)); c.rect(4, y1 - 5, c.w - 6, y1 - 5, C(OAK, 4))
    out = ((np.abs(xx - mid) <= 6.6) & (yy >= 9) & (yy <= y1 - 7)) | (np.hypot((xx - mid) / 7, (yy - 9) / 7.6) <= 1) & (yy <= 9)
    c.fill(out, OAK, 3); c.fill(out & ~move(out, 1, 1), OAK, 5); c.fill(out & ~move(out, -1, -1), OAK, 1)
    glass = move(out, 2, 0) & move(out, -2, 0) & move(out, 0, 2) & move(out, 0, -2)
    c.fill(grow(glass) & ~glass, 'gilt', 1); c.fill(grow(glass) & ~glass & (xx < mid), 'gilt', 3)
    c.fill(glass, 'slate', 3); c.fill(glass & (yy > 24), 'slate', 2); c.fill(glass & (yy > 33), 'ash', 2)
    band = (xx - mid) * 1.3 + (yy - 14)
    c.fill(glass & (np.abs(band) < 3.2), 'mist', 4); c.fill(glass & (np.abs(band - 6.4) < 1.1), 'mist', 3); c.fill(glass & (np.abs(band - 19) < 1.1), 'slate', 3)
    return stand(c, 2, 1)


def rug_barefoot():
    """Wool as deep as a finger, the colour of cream; the road-rose in its middle, for whoever wakes and does not know where they are."""
    w, h = 176, 84
    c = Cel(w + 2, h + 2)
    yy, xx = grid_of(c)
    x0, x1, y0, y1 = 5, w - 4, 2, h - 2
    ex, ey = np.minimum(xx - x0, x1 - xx), np.minimum(yy - y0, y1 - yy)
    e = np.minimum(ex, ey)
    body = e >= 0
    c.fill(body, 'plaster', 3)
    for d0, d1, ramp, t in ((0, 0, 'slate', 0), (1, 1, 'gilt', 1), (2, 8, 'slate', 1), (9, 9, 'gilt', 1), (10, 10, 'plaster', 2)):
        c.fill(body & (e >= d0) & (e <= d1), ramp, t)
    for x in range(x0 + 14, x1 - 12, 15):                                      # in the border, a bud and a wave by turns
        for y in (y0 + 4, y1 - 6):
            c.map(x, y, ['.g.', 'gGg', '.g.'] if (x // 15) % 2 else ['b..', '.bb', 'b..'], {'g': C('gilt', 1), 'G': C('gilt', 3), 'b': C('slate', 3)})
    for y in range(y0 + 15, y1 - 13, 13):
        for x in (x0 + 4, x1 - 6):
            c.map(x, y, ['.g.', 'gGg', '.g.'], {'g': C('gilt', 1), 'G': C('gilt', 3)})
    field = body & (e > 10)
    g = rng(8)
    for _ in range(90):                                                        # the pile, brushed by feet
        x, y = int(g.integers(x0 + 12, x1 - 16)), int(g.integers(y0 + 12, y1 - 12))
        c.rect(x, y, x + int(g.integers(2, 5)), y, C('ivory', 2 if g.random() < .5 else 4))
    mx, my = (x0 + x1) / 2, (y0 + y1) / 2
    u, v = xx - mx, (yy - my) * 1.42
    r, a = np.hypot(u, v), np.degrees(np.arctan2(v, u))
    ring = lambda q0, q1: field & (r >= q0) & (r < q1)
    c.fill(ring(0, 31), 'plaster', 4); c.fill(ring(29.4, 31), 'gilt', 1); c.fill(ring(25.6, 29.4), 'slate', 2); c.fill(ring(24.4, 25.6), 'gilt', 1)
    for spread, long, turn, tones in ((13, 21, 45, (('slate', 3), ('slate', 2))), (11, 25.5, 0, (('wine', 2), ('wine', 1)))):
        for k in range(4):                                                     # its points, each half lit
            off = (a - turn - k * 90 + 180) % 360 - 180
            m = field & (np.abs(off) < 45) & (r * np.cos(np.radians(off)) / long + np.abs(r * np.sin(np.radians(off))) / (spread * .55) < 1)
            c.fill(m & (off < 0), *tones[0]); c.fill(m & (off >= 0), *tones[1])
    c.fill(ring(0, 3.4), 'gilt', 2); c.fill(ring(0, 1.7), 'gilt', 4)
    for sx in (-1, 1):                                                         # a sprig in each corner
        for sy in (-1, 1):
            q = {'b': C('slate', 2), 'g': C('gilt', 2), 'w': C('wine', 2)}
            c.map(int(mx + sx * 60) - 4, int(my + sy * 20) - 3, ['....w....', '..b.b.b..', 'g..bbb..g', '.bb.b.bb.', '...bbb...', '....b....', '....g....'], q)
    for y in range(y0, y1 + 1, 2):
        for x, by in ((x0 - 1, -1), (x1 + 1, 1)):
            for i in range(3 - (y % 6 == 0)):
                c.dot(x + by * i, y + (i == 2), C('ivory', 3 - (by > 0)))
    return c, {'foot': [c.w // 2, c.h - 1], 'cells': [11, 5], 'flat': True}


def niche_iron(full=False):
    """A hole in the thickest of the walls, shut by a lattice as wide as a thumb. What it keeps, it keeps."""
    from furniture import hang
    c, yy, xx = canvas(34, 34)
    out = (xx >= 2) & (xx <= 31) & (yy >= 7) & (yy <= 21) | (np.hypot((xx - 16.5) / 15, (yy - 8) / 6.4) <= 1) & (yy <= 8)
    c.fill(out, S, 3); c.fill(out & ~move(out, 1, 1), S, 5); c.fill(out & ~move(out, -1, 0), S, 1)
    hole = (xx >= 6) & (xx <= 27) & (yy >= 8) & (yy <= 19) | (np.hypot((xx - 16.5) / 11, (yy - 9) / 4.4) <= 1) & (yy <= 9)
    c.fill(grow(hole) & ~hole, S, 1); c.fill(hole, 'ink', 0)
    if full:
        for x, y in ((7, 9), (21, 8), (23, 13)):
            c.map(x, y, ['.44..', '.33..', '4433.', '43332', '33322'], {'4': C('hide', 4), '3': C('hide', 3), '2': C('hide', 1)})
        c.map(7, 15, ['...=9....98..........', '.9987.9.9887.........', '99888799988879.......', '88777877787777.......'], GILT)
    c.c[~out] = -1
    lattice = hole & (((xx - yy) % 6 == 0) | ((xx + yy) % 6 == 0))
    c.fill(lattice, IRON, 3); c.fill(hole & ((xx - yy) % 6 == 0) & ((xx + yy) % 6 == 0), IRON, 4)
    c.fill(hole & ~move(hole, 1, 0), IRON, 4); c.fill(hole & ~move(hole, -1, 0), IRON, 2); c.fill(hole & ~move(hole, 0, -1), IRON, 2)
    lay(c, lambda n: n.map(14, 10, ['.bccb.', 'b....a', 'dddddc', 'dc88cb', 'dc78cb', 'cbbbba'], {**{q: C(IRON, t) for t, q in enumerate('abcde')}, **GILT}), line=(IRON, 0))
    c.rect(2, 20, 31, 21, C(S, 3)); c.rect(2, 20, 31, 20, C(S, 5)); c.rect(2, 22, 31, 22, C(S, 0))
    return hang(c, 2)


def hanging_blue():
    """Four cells of old blue cloth on a rod behind a small bed: it hides a crack, and makes a headboard of nothing."""
    from furniture import hang
    c, yy, xx = canvas(66, 34)
    cloth = (xx >= 3) & (xx <= 62) & (yy >= 5) & (yy <= 29 + (np.sin(xx * .9) > .3))
    _velvet(c, cloth, 'slate', 1, xx, 7.5, 1)
    c.fill(cloth & (yy < 7), 'slate', 0); c.fill(cloth & (yy >= 27) & (yy < 29), 'gilt', 1); c.fill(cloth & (yy == 27) & (xx % 4 < 3), 'gilt', 2)
    for k, y in enumerate((11, 19)):
        for x in range(9 + (k % 2) * 6, 58, 12):
            c.map(x, y, ['.8.', '8=8', '.8.'], GILT)
    c.rect(1, 3, 64, 4, C('gilt', 2)); c.rect(1, 3, 64, 3, C('gilt', 4)); c.rect(0, 2, 1, 5, C('gilt', 3)); c.rect(64, 2, 65, 5, C('gilt', 1))
    for x in range(6, 62, 7):
        c.rect(x, 2, x, 6, C('gilt', 1))
    return hang(c, 4)


def dresser_ewer():
    """Three drawers, a jug and its basin. The bottom drawer holds letters nobody was in for; one day."""
    from furniture import piece, stand, worn
    c, yy, xx, cx, y1 = piece(1, 1, 20)
    c.rect(2, 13, 15, y1 - 1, C(OAK, 2)); c.rect(2, 13, 2, y1 - 1, C(OAK, 4)); c.rect(15, 13, 15, y1 - 1, C(OAK, 0)); c.rect(2, y1 - 1, 15, y1 - 1, C(OAK, 0)); c.rect(2, y1, 4, y1, C(OAK, 1)); c.rect(13, y1, 15, y1, C(OAK, 0))
    for y in (17, 23, 29):
        c.rect(4, y, 13, y + 4, C(OAK, 3)); c.rect(4, y, 13, y, C(OAK, 4)); c.rect(4, y + 4, 13, y + 4, C(OAK, 1)); c.rect(6, y + 2, 7, y + 2, C('gilt', 3)); c.rect(10, y + 2, 11, y + 2, C('gilt', 3))
    c.rect(4, 33, 9, 33, C('ivory', 4))                                       # a corner of one of them
    c.rect(1, 12, 16, 15, C(OAK, 3)); c.rect(1, 14, 16, 14, C(OAK, 5)); worn(c, 1, 16, 14, 3, 7); c.rect(1, 15, 16, 15, C(OAK, 1))
    lay(c, lambda n: n.map(3, 4, ['....ww......', '...wbvww....', '....wv..w...', '...wwvv.w...', '..wbwbvvw...', '..wwwwvv....', '.wwwwwvvvv..', 'wbbwbbwbbvv.', '.wwwwwwvvv..', '..vvvvvvv...'], {'w': C('plaster', 5), 'v': C('plaster', 2), 'b': C('slate', 2)}))
    return stand(c, 1, 1)


def chaise_blue():
    """To sit on for a minute after walking for a year. One end is worn already: the end with the view."""
    from furniture import piece, stand
    c, yy, xx, cx, y1 = piece(3, 1, 16)
    for x in (6, 24, 42):
        c.map(x, y1 - 5, ['987', '.8.', '987', '.7.', '.8.', '87.'], GILT)
    back = (yy <= 20) & (yy >= 13 - np.clip((xx - 20) / 24, 0, 1) ** 1.6 * 10) & (xx >= 16) & (xx <= 46)
    c.fill(back, 'slate', 2); c.fill(back & ~move(back, 0, 1), 'gilt', 3); c.fill(back & move(back, 0, 1) & ~move(back, 0, 2), 'gilt', 1); c.fill(back & ~move(back, -2, 0), 'slate', 1)
    for x in range(22, 44, 7):
        for y in (12, 16):
            if back[y, x] and back[y - 3, x]:
                c.dot(x, y, C('slate', 0)); c.dot(x + 1, y - 1, C('slate', 3))
    roll = ellipse(c.h, c.w, 43, 9, 5, 6)                                      # the head's end, rolled over
    c.fill(roll, 'slate', 2); c.fill(roll & (xx < 42), 'slate', 3); c.fill(roll & ~move(roll, 1, 1), 'slate', 4); c.fill(roll & ~move(roll, -1, -1), 'slate', 1); c.rect(44, 6, 44, 11, C('slate', 1)); c.dot(43, 12, C('slate', 1))
    seat = (xx >= 2) & (xx <= 47) & (yy >= 17) & (yy <= 26)
    c.fill(seat, 'slate', 2); c.fill(seat & (yy < 21), 'slate', 3); c.fill(seat & (yy == 17), 'slate', 4); c.fill(seat & (yy == 21), 'slate', 4); c.fill(seat & (yy >= 25), 'gilt', 1); c.fill(seat & (yy == 25), 'gilt', 3); c.fill(seat & (xx >= 46) & (yy < 25), 'slate', 1)
    c.fill(seat & (yy < 20) & (yy > 17) & (np.abs(xx - 34) < 6), 'slate', 4)
    lay(c, lambda n: n.map(3, 13, ['.wwwwwwwwww....', 'wwvwwwwwwwwwv..', 'wwwwvwwwwwwwvv.', 'rrrrrrrrrrrrrr.', 'wwwwwwwwwwwwvv.', 'wwwwvwwwwwwwv..', '.wwwvwwwwwwwv..', '.rrrrrrrrrrrr..', '.wwwvwwwwwwwv..', '.wwwvwwwwwvww..', '.wwwwwwwwwvwv..', '.rrrrrrrrrrrr..', '.w.w.w.w.w.w...'], {'w': C('plaster', 4), 'v': C('plaster', 2), 'r': C('wine', 2)}))   # the road's blanket's sister
    return stand(c, 3, 1)


def letterbox():
    """A post box of one's own, indoors, on its post by the door: nobody asked for it, and it is never empty."""
    from furniture import piece, stand
    c, yy, xx, cx, y1 = piece(1, 1, 20)
    c.rect(7, 22, 10, y1 - 2, C(OAK, 2)); c.rect(7, 22, 7, y1 - 2, C(OAK, 4)); c.rect(10, 22, 10, y1 - 2, C(OAK, 1)); c.rect(7, 22, 10, 23, C(OAK, 0))
    c.rect(4, y1 - 2, 13, y1, C(OAK, 2)); c.rect(4, y1 - 2, 13, y1 - 2, C(OAK, 4)); c.rect(4, y1, 13, y1, C(OAK, 1))
    c.rect(3, 6, 14, 21, C('red', 1)); c.rect(3, 6, 3, 21, C('red', 2)); c.rect(14, 6, 14, 21, C('red', 0)); c.rect(3, 20, 14, 21, C('red', 0)); c.rect(4, 7, 4, 18, C('red', 2))
    c.rect(2, 3, 15, 6, C('red', 1)); c.rect(3, 2, 14, 2, C('red', 2)); c.rect(2, 3, 15, 3, C('red', 2)); c.rect(2, 6, 15, 6, C('red', 0))
    c.rect(5, 9, 12, 11, C('gilt', 2)); c.rect(5, 9, 12, 9, C('gilt', 4)); c.rect(6, 10, 11, 10, C('ink', 0))
    lay(c, lambda n: n.map(6, 5, ['..www.', 'wwwwww', 'wwwwwv', 'wwwwvv', 'wwwwvv'], {'w': C('ivory', 4), 'v': C('ivory', 2)}), line=('red', 0))
    c.rect(7, 15, 10, 17, C('gilt', 2)); c.rect(7, 15, 10, 15, C('gilt', 4)); c.rect(7, 17, 10, 17, C('gilt', 1))
    return stand(c, 1, 1)


# ---- the library

def bookcase(seed, full=True, ladder=False):
    """Five boards of books under a cornice, a brass rail along it for the ladder. Not `full`: what one brought in a satchel, and the room it leaves."""
    from furniture import piece, stand, worn, books, lying, jar, chart_roll
    c, yy, xx, cx, y1 = piece(3, 1, 52)
    x0, x1, foot = 1, 48, y1 - 4
    g = rng(seed)
    c.rect(x0, 7, x1, foot, C(OAK, 1)); c.rect(x0 + 4, 9, x1 - 4, foot - 7, C('ink', 0))
    for k in range(5):
        y = 18 + k * 10
        c.rect(x0 + 4, y - 9, x1 - 4, y - 8, C('jet', 0)); c.rect(x0 + 4, y - 7, x1 - 4, y - 1, C(OAK, 0))
        c.rect(x0 + 4, y, x1 - 4, y, C(OAK, 4)); c.rect(x0 + 4, y + 1, x1 - 4, y + 1, C(OAK, 1)); worn(c, x0 + 4, x1 - 4, y, seed + k, 9)
        x, end, high = x0 + 5, x1 - 5, 8 if k else 7
        if full:
            aside = int(g.integers(0, 4)) if k else 9                          # one board in two leaves room for something else than books
            keep = {0: 13, 1: 9, 2: 10}.get(aside, 0)
            while x < end - keep - 1:
                w = [min(int(g.integers(2, 5)), end - keep - x + 1)]
                x = books(c, x, y - 1, w, int(g.integers(1, 9999)), high)
            if aside == 0:
                lying(c, x + 1, y - 1, (10, 9, 7), seed + k)
            elif aside == 1:
                jar(c, x + 2, y - 1, 'moss', 2)
            elif aside == 2:
                for q in range(3):
                    c.rect(x + 1 + q * 3, y - 3, x + 3 + q * 3, y - 1, C('ivory', 3)); c.dot(x + 2 + q * 3, y - 2, C('ivory', 1)); c.rect(x + 1 + q * 3, y - 3, x + 2 + q * 3, y - 3, C('ivory', 4))
        elif k != int(seed) % 4:
            x += int(g.integers(0, 14))
            x = books(c, x, y - 1, [int(g.integers(2, 5)) for _ in range(int(g.integers(2, 5)))], int(g.integers(1, 9999)), high)
            c.map(x, y - high, ['.....', 'ab...', 'aab..', '.aab.', '.aabb', '..aab', '..aab'][-(high - 1):], {'a': C('tan', 1), 'b': C('tan', 0)})   # the last one leans
            if k == 3:
                lying(c, x + 8, y - 1, (9, 7), seed)
    for a in (x0, x1 - 3):                                                     # fluted sides
        c.rect(a, 8, a + 3, foot, C(OAK, 2)); c.rect(a, 8, a, foot, C(OAK, 4)); c.rect(a + 2, 10, a + 2, foot - 8, C(OAK, 1)); c.rect(a + 3, 8, a + 3, foot, C(OAK, 0 if a == x0 else 1))
    c.rect(x0, foot - 6, x1, foot, C(OAK, 2)); c.rect(x0, foot - 6, x1, foot - 6, C(OAK, 4)); c.rect(x0, foot, x1, foot, C(OAK, 0)); c.rect(x0 + 6, foot - 4, x1 - 6, foot - 2, C(OAK, 1)); c.rect(x0 + 7, foot - 3, x1 - 6, foot - 2, C(OAK, 3))
    c.rect(x0, 2, x1, 7, C(OAK, 3)); c.rect(x0, 2, x1, 2, C(OAK, 5)); c.rect(x0, 4, x1, 4, C(OAK, 2)); c.rect(x0, 7, x1, 7, C(OAK, 0)); worn(c, x0 + 1, x1 - 1, 2, seed, 8)
    for x in range(x0 + 1, x1, 4):
        c.rect(x, 5, x + 1, 6, C(OAK, 4)); c.dot(x + 1, 6, C(OAK, 1))
    c.rect(x0, 9, x1, 9, C('gilt', 3)); c.rect(x0, 10, x1, 10, C('gilt', 1)); c.rect(x0 + 1, 8, x0 + 2, 11, C('gilt', 2)); c.rect(x1 - 2, 8, x1 - 1, 11, C('gilt', 2))
    if ladder:
        def rungs(n):
            for x in (25, 37):
                n.rect(x, 8, x + 1, y1 - 2, C(T, 4)); n.rect(x + 1, 8, x + 1, y1 - 2, C(T, 2)); n.rect(x - 1, 7, x + 2, 11, C('gilt', 2)); n.rect(x - 1, 7, x + 1, 7, C('gilt', 4)); n.rect(x - 1, 11, x + 2, 11, C('gilt', 1))
                n.rect(x - 1, y1 - 3, x + 2, y1, C('gilt', 1)); n.rect(x, y1 - 3, x + 1, y1 - 2, C('gilt', 3))
            for y in range(16, y1 - 4, 7):
                n.rect(27, y, 36, y + 1, C(T, 3)); n.rect(27, y, 36, y, C(T, 5)); n.rect(30, y, 33, y, C(T, 4))
        lay(c, rungs)
    return stand(c, 3, 1)


def the_road_out():
    """What the library looks on: the fields, and the road one came by, all the way to the sea."""
    w, h = 136, 46
    c, yy, xx = canvas(w, h)
    night = np.full((h, w), C('blue', 0))
    c.fill(yy >= 0, 'blue', 3); c.fill(yy > 11, 'blue', 4)
    for x, y, rx, ry in ((22, 9, 11, 1.9), (30, 7, 6, 2.6), (66, 12, 9, 1.4), (104, 8, 12, 2), (97, 6, 6, 2.4), (126, 13, 7, 1.3)):
        c.fill(ellipse(h, w, x, y, rx, ry), 'mist', 5); c.fill(ellipse(h, w, x + 1, y + 1.3, rx - 1, ry - .8), 'mist', 4)
    night[yy > 12] = C('blue', 1)
    g = rng(31)
    for _ in range(64):
        x, y = int(g.integers(0, w)), int(g.integers(0, 15))
        night[y, x] = C('blue', 3 if g.random() < .7 else 4)
    sea = yy >= 18
    c.fill(sea, 'water', 3); c.fill(sea & (yy == 18), 'water', 4); night[sea] = C('ink', 2); night[sea & (yy == 18)] = C('blue', 1)
    for x, y in ((52, 20), (70, 19), (78, 21), (60, 21)):
        c.rect(x, y, x + 5, y, C('water', 5)); night[y, x:x + 4] = C('blue', 2)
    c.map(73, 14, ['.w..', '.ww.', '.www', '.w..', 'tttt'], {'w': C('plaster', 5), 't': C('umber', 1)})
    far = yy >= 21 - 5 * np.clip(1 - np.abs(xx - 16) / 34, 0, 1) - 6 * np.clip(1 - np.abs(xx - 122) / 30, 0, 1) + 1.5 * np.sin(xx / 9)
    c.fill(far, 'leaf', 2); c.fill(far & ~move(far, 0, 1), 'leaf', 3); night[far] = C('jet', 0)
    mid = yy >= 25 + 1.6 * np.sin(xx / 13 + 1)
    c.fill(mid, 'leaf', 3); c.fill(mid & ~move(mid, 0, 1), 'leaf', 4); night[mid] = C('jet', 1)
    for x0, x1, y0, ramp, t in ((6, 26, 28, 'thatch', 3), (92, 114, 28, 'thatch', 4), (28, 44, 32, 'leaf', 4), (112, 132, 33, 'thatch', 3), (2, 20, 34, 'leaf', 4)):   # fields, their furrows
        m = (xx >= x0 - (yy - y0) * .5) & (xx <= x1 - (yy - y0) * .2) & (yy >= y0) & (yy <= y0 + 4)
        c.fill(m, ramp, t); c.fill(m & ((xx + yy) % 4 == 0), ramp, t - 1); c.fill(grow(m) & ~m & (yy > y0 - 2), 'leaf', 2)
    way = 67 + 13 * np.sin((yy - 18) * .36) * np.clip((yy - 17) / 12, 0, 1.3)   # the road, wider as it comes
    road = (yy >= 21) & (np.abs(xx - way) <= np.clip((yy - 19) * .19, .5, 4))
    c.fill(road, 'sand', 3); c.fill(road & ~move(road, 1, 0), 'sand', 4); c.fill(road & ~move(road, -1, 0), 'sand', 1); night[road] = C('slate', 1); night[road & ~move(road, 1, 0)] = C('slate', 2)
    for x, y in ((14, 24), (19, 25), (47, 29), (53, 24), (84, 24), (90, 26), (118, 25), (125, 27), (33, 26), (101, 36), (55, 37)):
        c.map(x, y - 5, ['..p..', '.ppp.', '.ppq.', 'pppqq', '..t..'], {'p': C('leaf', 2), 'q': C('leaf', 1), 't': C('umber', 1)}); night[y - 4:y - 1, x + 1:x + 4] = C('jet', 0)
    for x, y in ((88, 31), (42, 25)):                                          # a farm or two
        c.map(x, y - 3, ['.rrrr.', 'rrrrrr', '.pppq.', '.pkpq.'], {'r': C('tile', 2), 'p': C('plaster', 3), 'q': C('plaster', 2), 'k': C('timber', 1)}); night[y - 3:y + 1, x:x + 6] = C('jet', 0); night[y, x + 2] = C('flame', 2)
    c.glow = night
    return c


def window_bay():
    """Three long lights side by side, the middle one higher: eight cells of day, and the road out in them."""
    from furniture import hang, worn
    H = 52                                                                     # the last eight rows are left to the seat
    c, yy, xx = canvas(130, H)
    foot, inner, outer = 43, np.zeros((H, 130), bool), np.zeros((H, 130), bool)
    for mid, half, top in ((22.5, 17, 9), (64.5, 20, 4), (106.5, 17, 9)):
        for m, d in ((inner, 0), (outer, 4)):
            a, t = half + d, top - d
            rise = (half + d) * .62
            m |= (((np.abs(xx - mid) <= a) & (yy >= t + rise)) | (np.hypot((xx - mid) / (a + .4), (yy - t - rise) / rise) <= 1) & (yy <= t + rise)) & (yy <= foot - (5 if d == 0 else 0))
    outer |= (yy >= 22) & (yy <= foot) & (xx >= 2) & (xx <= 127)
    c.fill(outer, S, 3); c.fill(outer & ~move(outer, 1, 1), S, 5); c.fill(outer & ~move(outer, -1, 0), S, 1)
    for y in range(17, foot - 5, 7):
        c.fill(outer & ~inner & (yy == y), S, 1)
    c.fill(grow(inner) & ~inner, S, 1); c.fill(grow(inner) & ~inner & (yy > foot - 7), S, 4)
    for x in (43, 85):                                                         # the shafts between
        c.rect(x - 1, 20, x + 1, foot - 5, C(S, 4)); c.rect(x - 1, 20, x - 1, foot - 5, C(S, 5)); c.rect(x + 1, 20, x + 1, foot - 5, C(S, 2)); c.rect(x - 2, 18, x + 2, 20, C(S, 5)); c.rect(x - 2, 20, x + 2, 20, C(S, 2))
    out = Cel(130, H)
    out.put(the_road_out(), -3, 1)
    c.c, c.glow = np.where(inner, out.c, c.c), np.where(inner, out.glow, -1)
    for mid, half in ((22.5, 17), (64.5, 20), (106.5, 17)):
        bars = inner & (np.abs(xx - mid) <= half) & ((np.abs(np.abs(xx - mid) - half * .36) < .6) | (yy == 18) | (yy == 29))
        c.fill(bars, IRON, 2)
        key_ = outer & ~inner & (yy < (9 if half == 17 else 4)) & (np.abs(xx - mid) < 3)
        c.fill(key_, S, 4); c.fill(key_ & (xx < mid - 1.6), S, 5); c.fill(key_ & (xx > mid + 1.6), S, 2)
    c.rect(1, foot - 4, 128, foot - 1, C(S, 3)); c.rect(1, foot - 4, 128, foot - 4, C(S, 5)); c.rect(1, foot - 1, 128, foot - 1, C(S, 1)); worn(c, 2, 127, foot - 4, 3, 13)
    for x in (22, 64, 106):
        c.rect(x, foot - 3, x, foot - 1, C(S, 1))
    c, said = hang(c, 8)
    return c, dict(said, panes=[8, 6, 118, 34], reach=104, shafts=[24, 66, 108])


def window_seat():
    """As long as the windows: green velvet gone pale where the sun sits, three cushions, and a book face down that somebody will be back for."""
    from furniture import piece, stand, panel, worn
    c, yy, xx, cx, y1 = piece(8, 1, 8)
    x0, x1 = 2, 127
    c.rect(x0, 9, x1, y1, C(OAK, 2)); c.rect(x0, y1, x1, y1, C(OAK, 0))
    for x in range(x0 + 3, x1 - 14, 15):
        panel(c, x, 17, x + 11, y1 - 2, OAK, 2)
    seat = (xx >= x0) & (xx <= x1) & (yy >= 3) & (yy <= 14)
    c.fill(seat, 'moss', 2); c.fill(seat & (yy > 10), 'moss', 1); c.fill(seat & (yy == 10), 'moss', 3); c.fill(seat & (yy == 14), 'moss', 0); c.fill(seat & (yy < 5), 'moss', 1)
    c.fill(seat & (yy > 4) & (yy < 9) & (np.hypot((xx - 60) / 30, (yy - 7) / 3) < 1), 'moss', 3)
    for x in range(x0 + 21, x1, 21):
        c.rect(x, 4, x, 13, C('moss', 0)); c.dot(x + 10, 7, C('moss', 0))
    c.rect(x0, 15, x1, 15, C(OAK, 4)); worn(c, x0, x1, 15, 4, 9)
    def cushion(n, x, ramp, t, lean=0):
        for j, y in enumerate(range(0, 11)):
            by = round(lean * (10 - j) / 10)
            pull = 1 if j in (0, 10) else 0
            n.rect(x + by + pull, y, x + by + 11 - pull, y, C(ramp, t)); n.dot(x + by + pull, y, C(ramp, t + 1)); n.dot(x + by + 11 - pull, y, C(ramp, t - 1))
        n.rect(x + lean + 2, 1, x + lean + 9, 1, C(ramp, t + 1)); n.rect(x + 1, 10, x + 10, 10, C(ramp, t - 1)); n.rect(x + 4 + lean // 2, 5, x + 7 + lean // 2, 5, C(ramp, t - 1)); n.dot(x + 5 + lean // 2, 4, C('gilt', 2))
    lay(c, cushion, 4, 'wine', 2); lay(c, cushion, 14, 'thatch', 3, 2); lay(c, cushion, 113, 'wine', 2, -1)
    lay(c, lambda n: n.map(72, 5, ['..aabb...', '.aaabbb..', 'aaaabbbb.', 'waaabbbbw', '.www.www.'], {'a': C('tar', 3), 'b': C('tar', 2), 'w': C('ivory', 3)}))
    return stand(c, 8, 1)


def table_reading(frame):
    """Six cells of old oak that took nine people and one door off its hinges to bring in: two candles, and a book left open."""
    from furniture import piece, top, leg, candle, books, lying
    c, yy, xx, cx, y1 = piece(6, 2, 6)
    x0, x1 = 3, 94
    for x in (x0 + 3, x1 - 8):
        leg(c, x, 24, y1, 6, OAK, 2); c.rect(x - 1, y1 - 2, x + 6, y1, C(OAK, 1)); c.rect(x - 1, y1 - 2, x + 5, y1 - 2, C(OAK, 3)); c.rect(x, 27, x + 5, 28, C(OAK, 4))
    c.rect(x0 + 10, y1 - 5, x1 - 10, y1 - 4, C(OAK, 1)); c.rect(x0 + 10, y1 - 5, x1 - 10, y1 - 5, C(OAK, 3))
    top(c, x0, 7, x1, 23, 61, 3, OAK, 3, (12, 18))
    felt = (xx >= x0 + 4) & (xx <= x1 - 4) & (yy >= 9) & (yy <= 21)
    c.fill(felt, 'moss', 2); c.fill(felt & ((xx == x0 + 4) | (xx == x1 - 4) | (yy == 9) | (yy == 21)), 'gilt', 1); c.fill(felt & (yy == 10), 'moss', 1); c.fill(felt & (yy == 20), 'moss', 3)
    lay(c, lambda n: n.map(38, 9, ['..wwwwwwww.vvvvvvvv..', '.wwwwwwwwwwvvvvvvvvv.', '.wkkkkkkwwvkkkkkkkvv.', '.wwwwwwwwwvvvvvvvvvv.', 'wwkkkkkwwwvvkkkkkvvvv', 'wwwwwwwwwwvvvvvvvvvvv', 'wwkkkkkkwwvvkkkkkkvvv', 'wwwwwwwwwwvvvvvvvvvvv', 'sssssssssttssssssssss', '.ccccccccccccccccccc.'], {'w': C('ivory', 4), 'v': C('ivory', 3), 'k': C('ash', 2), 's': C('ivory', 2), 't': C('ivory', 1), 'c': C('wine', 1)}))
    c.rect(58, 17, 60, 21, C('wine', 3))                                       # its ribbon
    lay(c, lambda n: (lying(n, 12, 19, (13, 11, 12), 5),)); lay(c, lambda n: (lying(n, 78, 14, (9, 8), 11),))
    lay(c, lambda n: n.map(66, 14, ['.ggg....', 'gmmmg...', 'gmMmg...', 'gmmmg...', '.gggb...', '....bb..', '.....bb.'], {'g': C('gilt', 3), 'm': C('mist', 3), 'M': C('mist', 5), 'b': C(OAK, 4)}), line=('moss', 0))   # a glass, for the small print
    out = []
    for x, k in ((31, 0), (71, 2)):
        def stick(n, x=x, k=k):
            n.rect(x - 2, 12, x + 3, 13, C('gilt', 2)); n.rect(x - 2, 12, x + 1, 12, C('gilt', 4)); n.rect(x, 9, x + 1, 12, C('gilt', 3)); n.rect(x + 1, 9, x + 1, 12, C('gilt', 1)); n.rect(x - 1, 9, x + 2, 9, C('gilt', 3))
            out.append(candle(n, x, 8, 4, frame + k))
        lay(c, stick)
    return c, out


def rug_reading():
    """Moss green, a gold line and laurels at its ends; under a table, where the crumbs go."""
    w, h = 176, 84
    c = Cel(w + 2, h + 2)
    yy, xx = grid_of(c)
    x0, x1, y0, y1 = 5, w - 4, 2, h - 2
    e = np.minimum(np.minimum(xx - x0, x1 - xx), np.minimum(yy - y0, y1 - yy))
    body = e >= 0
    c.fill(body, 'pine', 2)
    for d0, d1, ramp, t in ((0, 0, 'pine', 0), (1, 1, 'gilt', 1), (2, 7, 'pine', 1), (8, 8, 'gilt', 2), (9, 9, 'pine', 0)):
        c.fill(body & (e >= d0) & (e <= d1), ramp, t)
    for x in range(x0 + 8, x1 - 6, 11):
        for y in (y0 + 4, y1 - 5):
            c.map(x, y, ['.g.', 'gGg', '.g.'], {'g': C('gilt', 1), 'G': C('gilt', 3)})
    for y in range(y0 + 15, y1 - 10, 11):
        for x in (x0 + 3, x1 - 5):
            c.map(x, y, ['.g.', 'gGg', '.g.'], {'g': C('gilt', 1), 'G': C('gilt', 3)})
    for x in (x0 + 22, x1 - 22):                                               # a laurel at each end
        for way in (-1, 1):
            for k in range(8):
                a = np.radians(90 - way * (20 + k * 19))
                px, py = x + np.cos(a) * 11, (y0 + y1) / 2 + np.sin(a) * 15
                c.map(int(px) - 1, int(py) - 1, ['.l.', 'lLl', '.l.'] if k % 2 else ['ll.', 'lLl', '.ll'], {'l': C('pine', 4), 'L': C('pine', 5)})
        c.map(x - 2, int((y0 + y1) / 2) - 2, ['..g..', '.gGg.', 'gGWGg', '.gGg.', '..g..'], {'g': C('gilt', 1), 'G': C('gilt', 3), 'W': C('gilt', 4)})
    for y in range(y0, y1 + 1, 2):
        for x, by in ((x0 - 1, -1), (x1 + 1, 1)):
            for i in range(3 - (y % 6 == 0)):
                c.dot(x + by * i, y + (i == 2), C('gilt', 3 - (by > 0)))
    return c, {'foot': [w // 2 + 1, h + 1], 'cells': [11, 5], 'flat': True}


def globe_great():
    """The world as far as anyone has walked it, on three brass feet; beyond, whoever painted it put a sea-serpent and a full stop."""
    from furniture import piece, stand
    c, yy, xx, cx, y1 = piece(2, 2, 12)
    mx, my, r = 16.5, 17, 11.4
    for x, lean in ((6, -1), (24, 1), (15, 0)):
        rod(c, [(mx + lean * 7, 27), (mx + lean * 11, y1 - 2)], 1.4, OAK, 3 if lean < 1 else 2); c.rect(int(mx + lean * 11) - 1, y1 - 2, int(mx + lean * 11) + 2, y1, C('gilt', 2)); c.rect(int(mx + lean * 11) - 1, y1 - 2, int(mx + lean * 11), y1 - 2, C('gilt', 4))
    rod(c, [(mx - 9, y1 - 7), (mx + 9, y1 - 7)], 1, OAK, 2)
    ball_ = np.hypot(xx - mx, yy - my) <= r
    c.fill(ball_, 'water', 2); c.fill(ball_ & (np.hypot(xx - mx + 3.4, yy - my + 3.8) < 6.4), 'water', 3); c.fill(ball_ & (np.hypot(xx - mx + 2.6, yy - my + 3) > 11.4), 'water', 1)
    land = np.zeros_like(ball_)
    for x, y, rx, ry in ((11, 12, 4.6, 3.4), (14, 15, 3.4, 3), (21, 11, 3.4, 2.4), (23, 19, 3.6, 4), (20, 22, 3, 2.4), (11, 22, 2.6, 2)):
        land |= ellipse(c.h, c.w, x, y, rx, ry)
    land &= np.hypot(xx - mx, yy - my) <= r - 1
    c.fill(land, 'sand', 3); c.fill(land & (xx > 20), 'sand', 2); c.fill(land & ~move(land, 0, 1), 'sand', 4); c.fill(land & (np.hypot(xx - mx + 2.6, yy - my + 3) > 11.4), 'sand', 1)
    c.map(12, 13, ['.g.', 'gg.'], {'g': C('leaf', 3)}); c.map(22, 18, ['g..', 'gg.', '.g.'], {'g': C('leaf', 3)})
    c.map(14, 20, ['.s.s', 's.s.'], {'s': C('water', 4)})
    ring = (np.abs(np.hypot((xx - mx) / 13.8, (yy - my - 2) / 5.4) - 1) < .1) & (yy > my + 1)          # the horizon's ring, in front of it only
    c.fill(ring, OAK, 3); c.fill(ring & ~move(ring, 0, 1), OAK, 5)
    arc_ = (np.abs(np.hypot(xx - mx, yy - my) - 12.9) < .9) & (yy < my + 4)
    c.fill(arc_, 'gilt', 2); c.fill(arc_ & (xx < mx) & (yy < my), 'gilt', 4); c.fill(arc_ & (xx > mx + 7), 'gilt', 1)
    c.map(15, 1, ['.98.', '9887', '.77.'], GILT)
    return stand(c, 2, 2)


def desk_letters(frame):
    """The writing desk: green leather, a quill that has been chewed, a candle, pigeonholes that are only full of string."""
    from furniture import piece, top, leg, candle, panel
    c, yy, xx, cx, y1 = piece(3, 2, 16)
    x0, x1 = 2, 47
    for x in (x0 + 1, x1 - 13):                                                # its two chests of drawers
        c.rect(x, 31, x + 12, y1 - 1, C(OAK, 2)); c.rect(x, 31, x, y1 - 1, C(OAK, 4)); c.rect(x + 12, 31, x + 12, y1 - 1, C(OAK, 0)); c.rect(x, y1 - 1, x + 12, y1 - 1, C(OAK, 0))
        for y in (33, 39):
            c.rect(x + 2, y, x + 10, y + 4, C(OAK, 3)); c.rect(x + 2, y, x + 10, y, C(OAK, 4)); c.rect(x + 2, y + 4, x + 10, y + 4, C(OAK, 1)); c.rect(x + 5, y + 2, x + 7, y + 2, C('gilt', 3))
        for q in (x, x + 10):
            c.rect(q, y1, q + 2, y1, C(OAK, 1))
    c.rect(x0 + 14, 31, x1 - 14, y1 - 6, C('ink', 0)); c.rect(x0 + 14, 31, x1 - 14, 32, C(OAK, 1))
    c.rect(x0 + 1, 3, x1 - 1, 15, C(OAK, 2)); c.rect(x0 + 1, 3, x1 - 1, 3, C(OAK, 5)); c.rect(x0 + 1, 4, x1 - 1, 4, C(OAK, 3)); c.rect(x0 + 1, 3, x0 + 1, 15, C(OAK, 4)); c.rect(x1 - 1, 4, x1 - 1, 15, C(OAK, 0))
    for k, x in enumerate(range(x0 + 4, x1 - 8, 10)):                          # pigeonholes
        c.rect(x, 6, x + 7, 13, C('ink', 0)); c.rect(x, 13, x + 7, 13, C(OAK, 4))
        c.map(x + 1, 8, [['.....', 'wwwws', 'vvvvs', 'wwwws', 'vvvvs'], ['..s..', '.shs.', 'shhhs', 'shhhs', '.sss.'], ['wv.wv', 'wv.wv', 'wvrwv', 'wvrwv', 'wvrwv'], ['.....', '.....', 'ggg..', 'gGgg.', 'ggggg']][k % 4], {'w': C('ivory', 3), 'v': C('ivory', 2), 's': C('hide', 2), 'h': C('hide', 4), 'r': C('wine', 2), 'g': C('gilt', 1), 'G': C('gilt', 3)})
    top(c, x0, 16, x1, 27, 71, 3, OAK, 3)
    leather = (xx >= x0 + 9) & (xx <= x1 - 9) & (yy >= 18) & (yy <= 25)
    c.fill(leather, 'moss', 2); c.fill(leather & ((yy == 18) | (yy == 25) | (xx == x0 + 9) | (xx == x1 - 9)), 'gilt', 1); c.fill(leather & (yy == 19), 'moss', 1)
    lay(c, lambda n: n.map(18, 18, ['wwwwwwwww..', 'wkkkkwkkw..', 'wwwwwwwww..', 'wkkkkkkww..', 'wwwwwwwww..', 'wkkkwwwww..', 'vvvvvvvvv..'], {'w': C('ivory', 4), 'v': C('ivory', 2), 'k': C('ash', 2)}), line=('moss', 0))
    lay(c, lambda n: n.map(30, 12, ['.....ww', '....www', '...www.', '..wwv..', '..wv...', '.kkk...', 'kkbkk..', 'kbbkk..', '.kkk...'], {'w': C('plaster', 5), 'v': C('plaster', 3), 'k': C('tar', 1), 'b': C('tar', 2)}))
    out = []
    def stick(n):
        n.rect(5, 23, 10, 24, C('gilt', 2)); n.rect(5, 23, 8, 23, C('gilt', 4)); n.rect(7, 21, 8, 23, C('gilt', 3))
        out.append(candle(n, 7, 20, 5, frame))
    lay(c, stick)
    lay(c, lambda n: n.map(39, 21, ['.rrr.', 'rRrrr', 'rrrrr', '.rrr.'], {'r': C('wine', 2), 'R': C('wine', 4)}), line=(OAK, 1))      # wax
    return c, out[0]


def frame_letter(filled=True):
    """One of the five, under glass, its seal broken and flattened out; or the frame that waits for it."""
    from furniture import hang
    c, yy, xx = canvas(18, 34)
    c.rect(3, 9, 14, 25, C('gilt', 2)); c.rect(3, 9, 14, 9, C('gilt', 4)); c.rect(3, 9, 3, 25, C('gilt', 3)); c.rect(14, 10, 14, 25, C('gilt', 1)); c.rect(3, 25, 14, 25, C('gilt', 1)); c.rect(4, 10, 13, 24, C(OAK, 1)); c.rect(4, 10, 13, 10, C(OAK, 0)); c.rect(4, 10, 4, 24, C(OAK, 0))
    c.rect(8, 6, 9, 6, C('gilt', 1)); c.dot(7, 7, C('gilt', 1)); c.dot(10, 7, C('gilt', 1)); c.dot(6, 8, C('gilt', 1)); c.dot(11, 8, C('gilt', 1))
    if filled:
        c.map(5, 11, ['wwwwwwwv', 'wkkkkkwv', 'wwwwwwwv', 'wkkkkkkv', 'wkkkkwwv', 'wwwwwwwv', 'wkkkkkwv', 'wkkkwwwv', 'wwwwwwwv', 'wwwwrrwv', 'wwwrRrrv', 'wwwwrrwv', 'vvvvvvvv'], {'w': C('ivory', 4), 'v': C('ivory', 2), 'k': C('ash', 3), 'r': C('wine', 2), 'R': C('wine', 4)})
    else:
        c.rect(5, 11, 13, 24, C('moss', 1)); c.rect(5, 11, 13, 11, C('moss', 0)); c.rect(5, 11, 5, 24, C('moss', 0)); c.dot(9, 13, C('gilt', 4)); c.dot(9, 14, C('moss', 0))
    return hang(c, 1)


def library():
    from furniture import stand
    tables, desks = [table_reading(i) for i in range(4)], [desk_letters(i) for i in range(4)]
    out = {'shelf_wall_%d' % (k + 1): bookcase(q, True, k == 1) for k, q in enumerate((5, 18, 27, 44))}
    out.update({'shelf_wall_%d_bare' % (k + 1): bookcase(q, False, k == 1) for k, q in enumerate((5, 18, 27, 44))})
    out.update({'window_bay': window_bay(), 'window_seat': window_seat(), 'rug_reading': rug_reading(), 'globe_great': globe_great(),
                'table_reading': stand([c for c, _ in tables], 6, 2, flame=tables[0][1][0], flame2=tables[0][1][1]),
                'desk_letters': stand([c for c, _ in desks], 3, 2, flame=desks[0][1]), 'frame_letter': frame_letter(), 'frame_empty': frame_letter(False)})
    return out


def chamber():
    from furniture import stand
    fire_ = [hearth_chamber(i) for i in range(6)]
    return {'bed_great': bed_great(), 'covers_great': covers_great(), 'window_home': tall_window(12, 3), 'window_home_2': tall_window(100, 7),
            'hearth_chamber': stand([c for c, _, _ in fire_], 4, 1, flame=[32, 54], candles=[fire_[0][1], fire_[0][2]], smoke=[32, 5]),
            'bath_copper': stand([bath_copper(i) for i in range(4)], 3, 2), 'screen_painted': screen_painted(), 'wardrobe': wardrobe(), 'mirror_long': mirror_long(),
            'rug_barefoot': rug_barefoot(), 'niche_iron': niche_iron(), 'niche_iron_2': niche_iron(True), 'hanging_blue': hanging_blue(), 'dresser_ewer': dresser_ewer(), 'chaise_blue': chaise_blue(), 'letterbox': letterbox()}

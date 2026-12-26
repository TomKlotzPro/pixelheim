"""Over the water: boards on two cables, a slack rope to hold; and the harbour's old jetty."""
from places_matter import *
from places_ways import deck

# The boards of a cell: how wide, how old, how far each end stops short.
BOARDS = (((4, 3, 0, 1), (3, 4, 1, 0), (5, 3, 0, 0), (4, 2, 1, 1)), ((3, 3, 1, 0), (5, 4, 0, 1), (4, 2, 0, 0), (4, 3, 1, 0)))


def planking(across, first, last, kind=0):
    """One cell of a bridge, its near edge hanging under it: the cell is 16 x 16 above `foot`, the next one down hides the rest.
    `across`: one walks west to east on it, so its boards lie north to south. `kind` 1: one board broken, one new."""
    c, g = Cel(18, 21), rng(kind * 7 + 3)
    n = Cel(16, 16)                                           # drawn as if one walked west to east, turned after
    x = 0
    for k, (wide, t, a, b) in enumerate(BOARDS[kind]):
        ramp, t = ('hide', 4) if kind and k == 1 else (GREY, t)
        n.rect(x, a, x + wide - 2, 15 - b, C(ramp, t)); n.rect(x, a, x, 15 - b, C(ramp, t + 1)); n.rect(x + wide - 1, 1, x + wide - 1, 14, C(GREY, 0))
        if not (kind and k == 1):                             # feet have worn it pale, and thin, where everybody walks
            y0, y1 = 5 + int(g.integers(0, 2)), 10 + int(g.integers(0, 2))
            n.rect(x, y0, x + wide - 2, y1, C(ramp, t + 1)); n.rect(x + 1, y0 + 1, x + wide - 2, y1 - 1, C(ramp, min(5, t + 1 + (t < 3))))
            y = int(g.integers(11, 13)); n.rect(x + 1, y, x + 1, y + 2, C(ramp, t - 1))
        for y in (2, 13):                                     # tied down, each on its own
            n.rect(x, y, x + wide - 2, y, C(HEMP, 5)); n.rect(x, y + 1, x + wide - 2, y + 1, C(HEMP, 3))
        x += wide
    if kind:                                                  # the third has lost its end
        for x, y in ((8, 11), (9, 12), (10, 10)):
            n.c[y:, x] = -1
        n.c[13, 8:11] = C(HEMP, 5); n.c[14, 8:11] = C(HEMP, 3)
    if first or last:                                         # where it comes to land: stones, let in the bank
        for on, x in ((first, 0), (last, 13)):
            if on:
                for y0, y1, t in ((0, 4, 3), (5, 10, 4), (11, 15, 3)):
                    n.rect(x, y0, x + 2, y1, C(S, t)); n.rect(x, y0, x + 2, y0, C(S, t + 1)); n.rect(x, y1, x + 2, y1, C(S, t - 2)); n.rect(x + 2, y0, x + 2, y1, C(S, t - 1))
    c.c[1:17, 1:17] = n.c if across else n.c.T
    edge = c.c[16, 1:17] if across else np.where(np.arange(16) % 16 >= 0, C(GREY, 2), 0)
    for i, v in enumerate(edge):                              # the ends of its boards, the cable under them
        gap = v < 0 or v == C(GREY, 0)
        c.dot(1 + i, 17, C(GREY, 0) if gap else C(GREY, 2)); c.dot(1 + i, 18, C(HEMP, 3 - (i % 4 == 2)))
    c.rect(1, 19, 16, 19, INK)
    return c, dict(foot=[9, 17], cells=[1, 1], flat=True)


def stake(n, x, y0, y1):
    """A post, its head split by the mallet, the rope made fast round it."""
    post(n, x, y0, y1, (4, 3, 1), GREY); n.rect(x, y0 - 1, x + 2, y0 - 1, C(GREY, 5)); n.dot(x + 2, y0 - 1, C(GREY, 3)); n.dot(x + 1, y0, C(GREY, 2))
    n.rect(x, y0 + 2, x + 2, y0 + 2, C(HEMP, 5)); n.rect(x, y0 + 3, x + 2, y0 + 3, C(HEMP, 2)); n.rect(x, y0 + 4, x + 2, y0 + 4, C(HEMP, 4))


def rope_across(west, east):
    """The rail of a bridge one crosses west to east, a cell of it: one slack rope from the post at its `west` end to the one at its
    `east` end, low between them, a cord down to the boards. It stands on the cell's near edge, and again on its far one."""
    c = Cel(26, 20)
    u = (np.arange(3, 21) - 3) / 16
    if west and east:
        y = 5 + 5 * np.sin(np.clip(u, 0, 1) * np.pi)
    else:
        y = np.full(18, 9.) - (4 * (1 - u) ** 2 if west else 4 * np.clip(u, 0, 1) ** 2 if east else 0)
    lay(c, lambda q: rope(q, [(x + 3, int(round(v))) for x, v in enumerate(y)], 2, 4))
    low = int(np.nonzero(c.a[:, 11])[0].max()) + 1
    c.rect(11, low, 11, 14, C(HEMP, 3))
    for there, x in ((west, 2), (east, 18)):
        if there:
            lay(c, stake, x, 3, 13)
    c.c[:, :0 if west else 3] = -1; c.c[:, 22 if east else 19:] = -1
    n = Cel(23, 16)
    n.c[1:-1, 1:-1] = c.c[1:15, 1:22]
    return n, dict(foot=[11, 14], cells=[1, 1])


def rope_along(north, south):
    """The same beside a bridge one crosses north to south, 9 to its left and 9 to its right: a post at the cell's far edge, or its near
    one, or none. Its foot is the cell's."""
    c, g = Cel(11, 34), 29
    lay(c, lambda q: rope(q, [(4, y) for y in range(g - 23 if north else g - 21, g - 8 if south else g - 3)], 2, 4))
    for there, y in ((north, g - 15), (south, g)):
        if there:
            lay(c, stake, 3, y - 10, y - 1)
    c.c[:0 if north else g - 20] = -1
    if not south:
        c.c[g - 4:] = -1
    n = Cel(9, 32)
    n.c[1:-1, 1:-1] = c.c[1:31, 1:8]
    return n, dict(foot=[4, g], cells=[1, 1])


def pieces():
    out = {}
    for name, across, first, last in (('x_w', 1, 1, 0), ('x', 1, 0, 0), ('x_e', 1, 0, 1), ('x_one', 1, 1, 1), ('y_n', 0, 1, 0), ('y', 0, 0, 0), ('y_s', 0, 0, 1), ('y_one', 0, 1, 1)):
        out['bridge_' + name] = planking(across, first, last)
        out['jetty_' + name] = deck(bool(across), bool(first) and not last, False, True)
    out.update(bridge_x_b=planking(1, 0, 0, 1), bridge_y_b=planking(0, 0, 0, 1))
    for name, first, last in (('_w', 1, 0), ('', 0, 0), ('_e', 0, 1), ('_one', 1, 1)):
        out['bridge_rope_x' + name] = rope_across(first, last)
    for name, first, last in (('_n', 1, 0), ('', 0, 0), ('_s', 0, 1), ('_one', 1, 1)):
        out['bridge_rope_y' + name] = rope_along(first, last)
    return out

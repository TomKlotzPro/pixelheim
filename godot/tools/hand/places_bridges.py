"""Over the water: boards on two cables, a slack rope to hold; and the harbour's old jetty."""
from places_matter import *

# The boards of a cell: how wide, how old, how far each end stops short.


def stake(n, x, y0, y1):
    """A post, its head split by the mallet, the rope made fast round it."""
    post(n, x, y0, y1, (4, 3, 1), GREY); n.rect(x, y0 - 1, x + 2, y0 - 1, C(GREY, 5)); n.dot(x + 2, y0 - 1, C(GREY, 3)); n.dot(x + 1, y0, C(GREY, 2))
    n.rect(x, y0 + 2, x + 2, y0 + 2, C(HEMP, 5)); n.rect(x, y0 + 3, x + 2, y0 + 3, C(HEMP, 2)); n.rect(x, y0 + 4, x + 2, y0 + 4, C(HEMP, 4))


def rope_across(west, east):
    """The rail of a bridge one crosses west to east, a cell of it: a slack rope from the post at its `west` end to the one at its `east`
    end, low between them. It stands on the boards' near edge, and again on their far one, and hides neither."""
    c = Cel(26, 20)
    u = np.clip((np.arange(3, 21) - 3) / 16, 0, 1)
    if west and east:
        y = 5 + 5 * np.sin(u * np.pi)
    else:
        y = 9.4 - 4.4 * (1 - u) ** 2 if west else 9.4 - 4.4 * u ** 2 if east else 9.4 + .8 * np.sin(u * np.pi)
    line = [(x + 3, int(round(v))) for x, v in enumerate(y)]
    rope(c, line, 2, 4)
    for x, v in line:                                         # dark under it alone: a line all round it was a beam
        c.dot(x, v + 2, INK)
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
    for name, first, last in (('_w', 1, 0), ('', 0, 0), ('_e', 0, 1), ('_one', 1, 1)):
        out['bridge_rope_x' + name] = rope_across(first, last)
    for name, first, last in (('_n', 1, 0), ('', 0, 0), ('_s', 0, 1), ('_one', 1, 1)):
        out['bridge_rope_y' + name] = rope_along(first, last)
    return out

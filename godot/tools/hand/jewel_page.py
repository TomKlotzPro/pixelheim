"""The jewel case as the courier's book shows it (tools/pack_art.py lays it on the page): the casket open before one, lined with green
velvet, five rows of five cushions, and in each the hollow its own jewel has pressed there, the one thing a missing one shows of itself."""
import importlib
from things_shapes import *
from jewels import BOX, GILT, ROWS, VELVET, box

AT = (13, 27)  # its upper left corner on the page
W, H = 196, 185
COLUMNS, LINES = (9, 45, 81, 116, 152, 188), (9, 43, 76, 110, 143, 177)  # the cushions' edges
LARGE = {name: fn for family in ('jewels', 'uniques') for name, fn in importlib.import_module('icons_' + family).LARGE.items()}


def cushions():
    """Each jewel's, its column and its row: {id: (x0, y0, x1, y1)}, both ends in."""
    return {i: (COLUMNS[k], LINES[j], COLUMNS[k + 1] - 1, LINES[j + 1] - 1) for j, row in enumerate(ROWS) for k, i in enumerate(row)}


def beds():
    """Where each lies on the page: its middle, then its cushion [x, y, wide, tall]."""
    return {i: [AT[0] + (x0 + x1 + 1) // 2, AT[1] + (y0 + y1 + 1) // 2, AT[0] + x0, AT[1] + y0, x1 - x0 + 1, y1 - y0 + 1] for i, (x0, y0, x1, y1) in cushions().items()}


def shape(name):
    """The jewel's own outline, on its cushion's middle: 28 x 28."""
    cel = Cel(28, 28)
    LARGE[name](cel)
    return grow(cel.a)


def case():
    c, yy, xx = canvas(W, H)
    whole = box(c, 1, 1, W - 3, H - 3) & ~((np.minimum(xx - 1, W - 3 - xx) + np.minimum(yy - 1, H - 3 - yy)) < 2)
    c.fill(move(whole, 1, 2), 'timber', 0)                                     # its shade on the page
    c.fill(whole, 'ink', 0)
    wood = whole & move(whole, 1, 0) & move(whole, -1, 0) & move(whole, 0, 1) & move(whole, 0, -1)
    c.fill(wood, BOX, 2)
    strips = noise(H, W, 26, 4, 3)
    c.fill(wood & (strips > .6), BOX, 3); c.fill(wood & (strips < .3), BOX, 1)
    c.fill(wood & ~move(wood, 1, 1), BOX, 4); c.fill(wood & ~move(wood, -1, -1), BOX, 0)
    inside = box(c, 8, 8, W - 8, H - 8)
    c.fill(grow(grow(inside)), BOX, 1); c.fill(grow(grow(inside)) & (xx + yy > W), BOX, 3)
    line = grow(inside) & ~inside
    c.fill(line, 'gilt', np.where(xx + yy < W * .8, 2, 3)); c.fill(line & (xx + yy < W * .8) & ((xx + yy) % 23 < 9), 'gilt', 1); c.fill(line & (xx + yy > W) & ((xx + yy) % 31 < 7), 'gilt', 4)
    c.fill(inside, VELVET, 0)
    for name, (x0, y0, x1, y1) in cushions().items():
        k, j = COLUMNS.index(x0), LINES.index(y0)
        m = box(c, x0 + 1, y0 + 1, x1 - 1, y1 - 1) & ~(((xx == x0 + 1) | (xx == x1 - 1)) & ((yy == y0 + 1) | (yy == y1 - 1)))
        c.fill(m, VELVET, 1)
        lit = np.hypot((xx - x0 - 9) / 20, (yy - y0 - 8) / 15) < 1.05 - .07 * (k + j)    # its nap, where the light leans on it: less, further from the lamp
        c.fill(m & lit, VELVET, 2)
        c.fill(m & ~move(m, 1, 0) | m & ~move(m, 0, 1), VELVET, 3 if k + j < 5 else 2)
        c.fill(m & ~move(m, -1, 0) | m & ~move(m, 0, -1), VELVET, 0)
        cx, cy = (x0 + x1 + 1) // 2, (y0 + y1 + 1) // 2
        hole = np.zeros((H, W), bool); hole[cy - 14:cy + 14, cx - 14:cx + 14] = shape(name)
        c.fill(move(hole, 1, 1) & ~hole, VELVET, 3 if k + j < 6 else 2)
        c.fill(hole, VELVET, 1); c.fill(hole & ~move(hole, 1, 1), VELVET, 0); c.fill(hole & ~move(hole, 2, 2) & (k + j < 5), VELVET, 0)
    shade = inside & ((yy < 11) | (xx < 10))                                   # the casket's own depth, on its upper side
    c.shade(shade, -1)
    corner = ['8999998776.', '9888888887.', '98777777766', '987.......6', '987.......', '987', '987', '987', '877', '77.', '66.']
    corner = [r.ljust(11, '.') for r in corner]
    for fx, fy in ((0, 0), (1, 0), (0, 1), (1, 1)):
        rows = [r[::-1] if fx else r for r in (corner[::-1] if fy else corner)]
        c.map(W - 4 - 10 if fx else 2, H - 4 - 10 if fy else 2, rows, GILT)
    c.map(W // 2 - 8, H - 10, ['...9988877...', '.99888888776.', '9988877888776', '.98887788776.', '..888778876..', '...8887776...'], {**GILT})
    c.rect(W // 2 - 2, H - 8, W // 2 - 1, H - 6, C('ink', 0))
    return c


if __name__ == '__main__':  # a proof: bare, and with every jewel in its bed
    import sys
    bare = case()
    full = case()
    for name, (x0, y0, x1, y1) in cushions().items():
        cel = Cel(28, 28); LARGE[name](cel); cel.outline(INK)
        full.put(cel, (x0 + x1 + 1) // 2 - 14, (y0 + y1 + 1) // 2 - 14)
    page = Image.new('RGB', (2 * W + 30, H + 20), (243, 226, 184))
    for i, one in enumerate((bare, full)):
        page.paste(one.image(), (10 + i * (W + 10), 10), one.image())
    big(page, int(sys.argv[2])).save(sys.argv[1])

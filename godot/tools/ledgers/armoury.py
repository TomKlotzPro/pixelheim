"""The corner where the armour waits, 188 x 104, by the light of the morning: the game stands the figure on the left in what hangs
on it, and whoever has come to change on the right. `python armoury.py`."""
from rooms import *

STEEL = ['f4f6fc', 'c4ccdc', '8c94b0', '5c607e', '3a3a56']

def stand():
    """Two of a height, face to face with us. The cat has found the third thing here that fits: a kettle hat, upside down."""
    p, t, flat = begin(73); K = '24141f'; p.inks = {K}
    W = ['fff6d4', 'fbe4b4', 'e8c49c', 'c89c88', '9c7480', '705670', '4c3c58']; up = {q for q in t if q[1] < 60}
    p.tone(up, W, lambda x, y: .9 + math.hypot((x - 58) / 2, y - 22) / 15 + flat(x, y) * .9 - .4)
    for j, y in enumerate(range(8, 60, 9)):                                                # the wall's stones, where the limewash is thin
        p.step({(x, y) for x in range(200) if (x * 7 + j * 31) % 53 < 30} & up, W, 1); p.step({(x, v) for x in range(8 + j % 2 * 11, 200, 23) for v in range(y, y + 9) if (x + j) % 3} & up, W, 1)
    # boards to the waist, and the floor
    lo = {q for q in t if 60 <= q[1] < 82}; B = ['f0b87c', 'cc8c58', 'a0644a', '744644', '50303c', '38222f']
    p.tone(lo, B, lambda x, y: 1 + math.hypot((x - 58) / 2.2, y - 62) / 20 + flat(x, y) * .6 - .3); boards(p, lo, B, K, 11); r = box(0, 58, 188, 61) & t; p.ink(r, B, K, 1); p.step(box(0, 80, 188, 82) & t, B, 1)
    fl = {q for q in t if q[1] >= 82}; floor(p, fl, ['ffdca4', 'eab478', 'c48658', '965c4c', '684042', '482c38', '301e2c'], lambda x, y: .7 + math.hypot((x - 62) / 2.6, (y - 88) * 1.3) / 10 + flat(x, y) * .7 - .3, 83)
    # the light, from a window out of the picture
    p.veil(poly((0, 2), (22, 2), (96, 82), (52, 82)) & (up | lo), 'fff0b8', .3); p.veil(poly((52, 82), (96, 82), (112, 103), (66, 103)) & fl, 'fff0b8', .34)
    # on the wall: a round shield that has seen things, a pair of swords in their places, a peg with nothing on it
    s = oval(95, 30, 14, 14); p.ink(s, ['f07c5c', 'c04c44', '8c3040', '5c2036'], K, 3, (1, 1)); i = oval(95, 30, 14, 14) - oval(95, 30, 11.4, 11.4); p.put(i, STEEL[2]); p.put(rim(s, 1, 1) & i, STEEL[3]); p.put(rim(s, -1, -1), STEEL[0])
    p.put(near(oval(95, 30, 11.4, 11.4)) & s, STEEL[3]); b = oval(95, 30, 3.4, 3.4); p.ink(b, STEEL, K, 1); p.put({(93, 28), (94, 28), (93, 29)}, 'ffffff'); p.put(line((99, 22), (103, 27)) | line((86, 35), (89, 38)), '5c2036')
    for x in (160, 170):
        bl = box(x, 24, x + 3, 48) | {(x + 1, 48), (x + 1, 49)}; p.ink(bl, STEEL, K, 1); p.put(box(x + 1, 25, x + 2, 46), STEEL[0]); g = box(x - 3, 21, x + 6, 24); p.ink(g, BRASS, K, 1); p.ink(box(x, 15, x + 3, 21), ('a86848', '784438', '4c2c30'), K, 1); p.ink(box(x, 12, x + 3, 15), BRASS, K, 1)
    p.ink(box(154, 27, 178, 30) & t, B, K, 1); p.put({(156, 28), (176, 28)}, BRASS[0])
    p.ink(box(22, 28, 25, 31), B, K, 1); p.ink(box(20, 26, 27, 28), B, K, 1)
    # the workbench's end: an oil flask, a whetstone, a rag
    p.ink(box(157, 72, 162, 96), B[1:], K, 2); tp = box(150, 66, 189, 72) & grow(t); p.ink(tp, B, K, 2); p.put(rim(tp, 0, 1), B[0])
    bottle(p, 164, 66, 4, ['f8d878', 'd8a040', '9c6830', '684028'], K, 3); w = poly((171, 66), (173, 62), (183, 62), (182, 66)); p.ink(w, STEEL[1:], K, 1); rg = fill([(151, 66, 1), (152, 63), (156, 64), (159, 66, 1), (159, 74), (155, 71), (152, 75, 1)]); p.ink(rg, ('f4ecdc', 'd4c4c0', 'a08c9c'), K, 1)
    # the kettle hat, and who is in it
    br = oval(96, 97, 13, 3.4); bw = fill([(86, 96, 1), (106, 96, 1), (103, 102), (96, 104), (89, 102)]); p.ink(bw, STEEL[1:], K, 2); p.ink(br, STEEL, K, 1); p.put(oval(96, 97, 10, 2), STEEL[3])
    p.rows(87, 88, SLEEPER, {'K': K, 'o': RUST[0], 'O': RUST[1], 'k': K, 'p': 'e0707a', 'w': RUST[2]})
    for x, wide in ((52, 13), (136, 11)): p.veil(oval(x, 95, wide, 3) & fl, '301e2c', .35)   # where the two of them stand
    p.over += [bw | near(bw) | br | near(br)]; return end(p, t, 'a08078')

if __name__ == '__main__': stand().image().save(os.path.join(OUT, 'stand.png'))

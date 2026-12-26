"""A wanted notice (84 x 108; the window is the beast's, the rest the words'), the stamp of one that is down, the mark of a grudge."""
import os
from ink import *
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../assets/ui/book/ledger')
OLD, K = ['fff1cc', 'f3dcaa', 'e2c084', 'c09a62', '8c6640'], '4a2a1e'

def poster():
    p = Plate(84, 108); n = noise(17, 5); e = noise(4, 9)
    paper = {(x, y) for x, y in box(2, 3, 81, 105) if x > 2 + (e(0, y) > .62) and x < 79 + (e(50, y) > .5) and y > 3 + (e(x, 0) > .66) and y < 103 + (e(x, 60) > .45)}
    for x, y, r in ((1.4, 80, 3.4), (.6, 85.6, 3.8), (1.6, 91, 3)): paper -= oval(x, y, r, r)  # the goose did not care for it
    curl = poly((62, 106), (82, 86), (82, 108), (62, 108)); paper -= curl; paper -= poly((0, 0), (12, 0), (0, 10))
    back = fill([(62, 105, 1), (64, 96), (70, 91.5), (81, 86, 1), (74, 97), (68, 102)]); ear = fill([(11, 3, 1), (11, 8), (8, 11), (2, 12, 1), (5, 7)])
    whole = paper | back | ear
    p.put({q for q in shift(whole, 1, 1) | shift(whole, 2, 2) | shift(whole, 2, 3)}, 'cdb27c'); p.put({q for q in shift(back, 1, 2) | shift(back, 2, 3) if q not in paper}, 'b4955e')
    p.put(near(whole), '7a5434'); p.tone(paper, OLD, lambda x, y: .75 + max(abs(x - 41) / 40, abs(y - 54) / 52) ** 3 * 1.35 + (n(x, y) - .5) * 1.1)
    p.put(rim(paper, -1, 0) | rim(paper, 0, -1), OLD[0]); p.put(rim(paper, 1, 0) | rim(paper, 0, 1), OLD[3])
    p.put({q for q in shift(back, -2, -1) | shift(back, -1, -2) if q in paper}, OLD[3]); p.put({q for q in shift(ear, 1, 1) | shift(ear, 2, 2) if q in paper}, OLD[3])
    p.ink(back, ['fffaea', 'f7e4b8', 'd8b478', 'a87e4c'], '7a5434', 2); p.ink(ear, ['fffaea', 'f7e4b8', 'd8b478', 'a87e4c'], '7a5434', 1)
    # the folds it came in
    p.step({(x, 54) for x in range(80)} & paper, OLD, 1); p.step({(x, 55) for x in range(80)} & paper, OLD, -1)
    # the window: a woodcut's frame, light where the beast stands, the ground cut in strokes
    w = box(6, 11, 78, 71); p.put(box(4, 9, 80, 73) & paper, K); p.put(box(5, 10, 79, 72) & paper, OLD[1]); p.tone(w, ['fffbe8', 'fbecc4', 'f3dba4', 'e4c284', 'd2aa6c'], lambda x, y: math.hypot((x - 42) / 1.25, y - 44) / 10.5 - .6 + (n(x * 2, y * 2) - .5) * .7)
    p.put(near(w) & paper, K)
    for x, y in ((4, 9), (76, 9), (4, 69), (76, 69)): c = box(x, y, x + 4, y + 4) & paper; p.put(c, K); p.put(box(x + 1, y + 1, x + 3, y + 3) & paper, 'c8503a')
    for a, b, y in ((9, 26, 66), (32, 51, 65), (57, 74, 66), (14, 40, 68), (45, 70, 68), (8, 20, 70), (26, 58, 70), (63, 76, 70)): p.put(box(a, y, b, y + 1), 'b48850' if y < 70 else '94683c')
    for i in range(9): a = -math.pi * (.08 + i * .105); p.put(line((42 + math.cos(a) * 33, 46 + math.sin(a) * 30), (42 + math.cos(a) * 44, 46 + math.sin(a) * 40)) & w, 'c89c60')
    # between the name and the price: a rule with a lozenge, printed a little short
    p.put(box(12, 88, 35, 89) | box(49, 88, 72, 89), 'a87a4c'); p.put(poly((42, 85.4), (45.4, 88.5), (42, 91.6), (38.6, 88.5)) & paper, 'c8503a'); p.put({(36, 88), (47, 88)}, 'a87a4c')
    # the pin, and the shadow it throws
    p.put(line((43, 8), (47, 12)) & paper, 'b48850'); m = oval(42, 5.4, 3.6, 3.6); p.put(near(m), '5a1c1c'); p.cel(m, ['ff8c70', 'd8402f', 'a82a2c', '7c1c28'], 2); p.put({(40, 3), (41, 3), (40, 4)}, 'ffe0cc')
    return p

def paid():
    """Struck in a hurry and at a slant: a double frame, and a tick too large for it. The rubber missed here and there."""
    p = Plate(40, 28); R, L, D = 'c4262c', 'e8594a', '96182a'; at = (20, 15); T = lambda x, y: fill([(a, b, 1) for a, b in turn([(-x, -y), (x, -y), (x, y), (-x, y)], -14, at)])
    m = (T(17, 9.4) - T(14.6, 7)) | (T(13.4, 5.8) - T(12.4, 4.8))
    tick = brush(turn([(-8, -1), (-3, 4)], -14, at), 2.8, 3.6, 4) | brush(turn([(-3, 4), (3, -4), (11, -11)], -14, at), 4, 3.8, 2)
    m -= grow(tick); gap = noise(4, 11); m = {q for q in m if gap(q[0] * .7, q[1] * 1.6) < .84}; p.put(m, R); p.put(tick, R); p.put(rim(tick, -1, -1), L); p.put(rim(tick, 1, 1), D); return p

def claw():
    """Three claws through the paper, and the dark behind it."""
    p = Plate(24, 24)
    for a, b, c, w in (((4, 3), (6, 12), (3, 20), 3), ((12, 1), (13, 11), (9, 22.4), 3.8), ((20, 3), (20, 11), (17, 19), 3)):
        m = brush([a, b, c], .8, w, .6); lip = shift(m, 1, 0) | shift(m, 1, 1); p.put(lip - m, 'fff6da'); p.put(shift(lip, 1, 0) - lip - m, 'b48850'); p.put(m, '5a1820'); p.put(rim(m, -1, 0), '2e0c16'); p.put(m - rim(m, -1, 0) - shift(m, -1, 0), 'a0282c')
    return p

if __name__ == '__main__':
    for f in (poster, paid, claw): f().image().save(os.path.join(OUT, f.__name__ + '.png'))

"""What the dog has buried (scripts/features/tale_dog): the earth he turns up, the six things that come out of it, each somebody's, and the nine
coats in one hole. python -B tale_dog.py packs assets/world/tale_dog.png and .json. A `foot` is the middle of a piece's bottom."""
from kit import *

K = {'#': C('ink', 0), 'd': C('soil', 1), 'e': C('soil', 2), 'E': C('soil', 3), 'k': C('ink', 1), 'W': C('plaster', 4), 'w': C('plaster', 2), 'B': C('blue', 2),
     'b': C('blue', 1), 'P': C('blue', 3), 'L': C('chestnut', 2), 'l': C('chestnut', 1), 'N': C('chestnut', 3), 'Y': C('gilt', 3), 'y': C('gilt', 2), 'o': C('gilt', 1),
     'R': C('red', 3), 'r': C('red', 2), 'q': C('red', 1), 'G': C('leaf', 3), 'g': C('leaf', 2), 'S': C('stone', 5), 's': C('stone', 3), 'j': C('stone', 2)}
THINGS = {
    'boot': ['..LLLL...', '..lNNL...', '..lLLL...', '..lLLL...', '..lLLLL..', '..lLLLLNN', '..llLLLLL', '..#######'],
    'receipt': ['yYYYYYYYy', 'YWWWWWWWY', 'YWjjjwWWY', 'YWWWWWWWY', 'YWjjjjjWY', 'YWWWWrrWY', 'YWWWWrrWY', 'yoooooooy'],
    'towel': ['.WWWWWWW.', 'WWWWWWWWw', 'BBBBBBBBb', 'WWWWWWWWw', 'WWWWWWWWw', 'BBBBBBBBb', 'WWWWWWWWw', '.wwwwwww.'],
    'glasses': ['y........y', 'y........y', '.yyy..yyy.', 'yPWPyyPWPy', 'yPPPy.yPPy', '.yyy..yyy.'],
    'whistle': ['....y....', '...y.y...', '....y....', '.SSSSSSSS', 'SS##SSsss', 'Ss##Ss...', '.SssSs...', '..sss....'],
    'slipper': ['......qq.', '.....qRRq', '..rrrRRrq', '.rRYRRrqq', 'rRRRrrqqq', 'qqqqqqqqq'],
}


def earth(deep):
    """A heap of it, and the hole beside once he has been at it."""
    c = Cel(24, 12)
    if deep:
        c.map(1, 1, ['............EE........', '..........EeeeE.......', '.........EeeEeeE......', '...kkkkk.eeeeeeeE.....', '.kk#####keeEeeeed.....', 'k########keeeeedd.....', 'kk######kkeedeedd.....',
                     '.EkkkkkkEdddddd..d....', '..eeEeee..............'], K)
    else:
        c.map(1, 3, ['.......EeE............', '.....EeeeeEe..........', '...EeeEeeeeeeE........', '..eeeeeeEeeeeed.......', '.eeEeedeeeeedddd......', '.ddddddddddddd........'], K)
    return c


def coats():
    """Nine little knitted coats in the one hole, sleeves over the edge, gone round and round until they made a nest."""
    c = Cel(36, 22)
    c.map(2, 7, ['....kkkkkkkkkkkkkkkkkkkkkkkk....', '..kk########################kk..', '.k############################k.', 'k##############################k'], K)
    bands = [('R', 'r', 'q'), ('Y', 'y', 'o'), ('G', 'g', 'g'), ('P', 'B', 'b'), ('W', 'W', 'w')]
    for i, (hi, mid, lo) in enumerate(bands[::-1]):  # from the back rim round to the front one, each a roll of knitting
        y = 7 + i * 2
        half = [10, 13, 15, 15, 12][i]
        for x in range(18 - half, 18 + half):
            bow = int(round(((x - 18) / half) ** 2 * (-2 if i > 1 else 2)))
            stitch = (x + i) % 3
            c.dot(x, y + bow, K[hi if stitch else mid])
            c.dot(x, y + bow + 1, K[mid if stitch else lo])
            c.dot(x, y + bow + 2, K[lo])
    c.map(1, 11, ['RR..', 'rRR.', '.qrR', '..qq'], K)
    c.map(30, 9, ['.PP.', 'PBBP', 'bb.B', '...b'], K)
    c.map(7, 16, ['.Yy', 'YYy', 'yo.'], K)
    return c


if __name__ == '__main__':
    parts = {'heap': (earth(0), {'foot': [10, 9]}), 'hole': (earth(1), {'foot': [10, 9]}), 'coats': (coats(), {'foot': [18, 17]})}
    for name, rows in THINGS.items():
        c = Cel(len(rows[0]) + 4, len(rows) + 4)
        c.map(2, 2, rows, K)
        c.outline()
        parts[name] = (c, {'foot': [c.w // 2, c.h - 2]})
    pack('tale_dog', parts)

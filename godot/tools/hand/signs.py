"""The boards hung over the village's doors, each with its trade painted on it (needs numpy and Pillow; run it to draw
assets/world/signs.png again).

A board is 18 wide and 14 high under two links of chain, its foot the bracket's end it hangs from (ShopSign swings it
from there). `bracket` is the iron a house whose picture has none hangs its own from.
"""
from kit import C, INK, Cel, pack

IRON, SHINE = C('stone', 1), C('stone', 3)
KEY = {
    'o': INK, 'i': C('stone', 1), 'I': C('stone', 2), 'j': C('stone', 3), 'J': C('stone', 5),
    'c': C('plaster', 2), 'w': C('plaster', 4), 'W': C('plaster', 5), 'g': C('flame', 1), 'G': C('flame', 2), 'Y': C('flame', 3),
    'b': C('timber', 1), 'B': C('timber', 3), 'L': C('timber', 4), 't': C('water', 2), 'T': C('water', 3), 'U': C('water', 4),
    'r': C('red', 1), 'R': C('red', 2), 'P': C('red', 3), 'e': C('leaf', 3), 'E': C('leaf', 4), 'a': C('earth', 3), 'A': C('earth', 5),
}
# Each trade: its board's wood (ramp, tone), and what is painted on it, 14 x 10.
TRADES = {
    'inn': (('timber', 2), ['..............', '...wWwWWw.....', '..wWWWWWWw....', '..oGYYGGgooo..', '..oGYYGGgo.o..', '..oGYYGGgo.o..', '..oGYYGGgooo..', '..oGYGGggo....', '..oogggggo....', '...ooooooo....']),
    'goods': (('water', 1), ['.....e.E......', '......oo......', '....oAAAAo....', '...oooooooo...', '....oAAAao....', '...oAAAAaao...', '..oAAwAAAaao..', '..oAAwAAAaao..', '..oaAAAAaaao..', '...oooooooo...']),
    'forge': (('tile', 1), ['..............', '...G......Y...', '....G..Y......', '.ooooooooooo..', '.oJJJJJjjjjIo.', '..oojjjIIoo...', '....oIIio.....', '....oIIio.....', '..oojjIIioo...', '..ooooooooo...']),
    'brews': (('lilac', 1), ['.....oooo.....', '......BB......', '.....owwo.....', '.....o..o.....', '....oUTTto....', '...oUWTTTto...', '...oUWTTTto...', '...oUTTTtto...', '....ottttо....'.replace('о', 'o'), '.....oooo.....']),
    'home': (('timber', 3), ['..............', '..............', '..oooo........', '.oGYYGooooooo.', '.oYooYGGGGGGo.', '.oGooGoogogoo.', '.oGGGGo.ogogo.', '..oooo...o.o..', '..............', '..............']),
    'school': (('slate', 0), ['..............', '....w.....WW..', '...W.W....WW..', '..W...W.......', '.WWwWWwW......', '..W...W..WW...', '..W.w.W..WW...', '..W.w.W.WwwW..', '..WWWWW..W.W..', '..............']),
}


def board(wood, icon):
    cel = Cel(20, 19)
    for x in (5, 14):  # its two chains
        cel.dot(x, 1, SHINE); cel.dot(x, 2, IRON); cel.dot(x, 3, SHINE)
    ramp, tone = wood
    cel.rect(1, 4, 18, 17, INK)
    cel.rect(2, 5, 17, 16, C(ramp, tone))
    cel.rect(2, 5, 17, 5, C(ramp, tone + 2))
    cel.rect(2, 16, 17, 16, C(ramp, tone - 1))
    for x, y in ((1, 4), (18, 4), (1, 17), (18, 17)):  # its corners cut
        cel.c[y, x] = -1
    cel.map(3, 6, icon, KEY)
    return cel


def bracket():
    """An arm out of the wall on its left, a curl under it; its end is where a board hangs."""
    cel = Cel(16, 9)
    cel.map(1, 1, ['i............', 'IjjjjjjjjjjjI', 'iIIIIIIIIIIIi', 'i.ii.......i.', 'i...i........', 'iii.i........', 'i..ii........'], {'i': IRON, 'I': C('stone', 2), 'j': SHINE})
    return cel


if __name__ == '__main__':
    pieces = {name: (board(*of), {'foot': [10, 1]}) for name, of in TRADES.items()}
    pieces['bracket'] = (bracket(), {'foot': [10, 3]})
    pack('signs', pieces)

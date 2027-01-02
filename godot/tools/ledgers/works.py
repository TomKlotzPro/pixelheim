"""The village's works and its wishes, each a postage stamp of 30 x 26, perforations and shadow and all (its picture is 24 x 20).
`python works.py [id ...]` paints them into art/; the file's name is the work's id in town.json."""
import os, sys
from ink import *
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../assets/ui/book/ledger'); K = '2e1c28'
P = {'K': K, 'w': 'fffaf0', 'W': 'e2cdb0', 'r': 'e0583e', 'R': '9c3038', 'o': 'f2a24e', 'O': 'c06a34', 'y': 'ffd864', 'Y': 'd89a34', 'g': '86c054', 'G': '4c8440', 'b': '68a0d8', 'B': '34609c', 's': 'f4b884', 'S': 'c88450', 'd': 'a4663e', 'D': '6e4030',
     'p': 'f49cbc', 'q': 'c8608c', 'n': 'b87844', 'N': '7a4a30', 'h': 'd4d0dc', 'H': '9490a8', 'e': '54506c', 'v': 'b08cd0', 'V': '6e4c94', 'l': 'fff4bc', 'a': 'b4e4e4', 'A': '5caab8', 'm': 'e8bc70', 'M': 'a8743c', 'x': '3c2430'}
THATCH, RED, SLATE, MOSS, PLUM, SNOW = ('ffdc84', 'e0a850', 'a87038'), ('f08a68', 'cc5644', '943440'), ('b4c4e0', '7c90b8', '52608c'), ('bcd470', '86a44c', '587c40'), ('d09cd0', '9c68a4', '6c4480'), ('ffffff', 'dce6f8', 'a4b4dc')
CREAM, STONE = ('fff6dc', 'e0c49c'), ('dcd8dc', 'a8a2b0')

def sky(p, *cs, ground=None, at=15):
    n = len(cs)
    for y in range(20): p.put(box(0, y, 24, y + 1), cs[min(n - 1, y * n // at)])
    if ground: p.put({(x, y) for x in range(24) for y in range(at, 20)}, ground[0]); p.put(box(0, 18, 24, 20), ground[-1])
def hut(p, x, f, w, h, k, roof, wall=CREAM, lean=2, over=2):
    m = box(x, f - h, x + w, f); p.put(near(m), K); p.put(m, wall[0]); p.put(box(x + w - 2, f - h, x + w, f) | box(x, f - h, x + w, f - h + 1), wall[1])
    r = poly((x - over, f - h + 1), (x + lean, f - h - k), (x + w - lean, f - h - k), (x + w + over, f - h + 1)); p.put(near(r), K); p.put(r, roof[1]); p.put({q for q in r if (f - h - q[1]) % 3 == 0 and (q[0] + (f - h - q[1]) // 3 * 2) % 5 < 3}, roof[2]); p.put(rim(r, 0, -1), roof[0]); p.put(rim(r, 0, 1), roof[2])
def win(p, x, y, w=3, h=3, lit=True): p.put(box(x - 1, y - 1, x + w + 1, y + h + 1), K); p.put(box(x, y, x + w, y + h), 'ffe07c' if lit else '9cc4d8'); p.put({(x, y)}, 'fffbe0')
def dor(p, x, f, w=3, h=5, c='a8683c'): p.put(box(x - 1, f - h - 1, x + w + 1, f), K); p.put(box(x, f - h, x + w, f), c); p.put({(x + w - 1, f - h // 2)}, 'ffd864')
def post(p, x, f, h, light='ffe88c', glow='ffb850', r=5):
    if r: p.veil(oval(x + .5, f - h + 2, r, r), glow, .35); p.veil(oval(x + .5, f - h + 2, r * .6, r * .6), glow, .4)
    p.put(box(x - 1, f - h + 4, x + 2, f), K); p.put(box(x, f - h + 5, x + 1, f), '7c708c'); p.put(box(x - 2, f - h, x + 3, f - h + 5), K); p.put(box(x - 1, f - h + 1, x + 2, f - h + 4), light); p.put({(x, f - h + 2)}, 'ffffff'); p.put({(x, f - h - 1)}, K)
def tree(p, x, f, r, c=('b4d870', '7cac4c', '4c7c40')): p.put(box(x - 1, f - 4, x + 1, f), '7a4a30'); m = oval(x, f - 3 - r, r, r); p.put(near(m), K); p.put(m, c[1]); p.put(rim(m, 1, 1), c[2]); p.put(rim(m, -1, -1), c[0])
DAY, GRASS, DUSK, NIGHT = ('8cc8e4', 'b8e0e8', 'e4f2dc'), ('a4cc64', '7cac4c'), ('6c5a9c', 'b074a0', 'f0a088', 'fcd090'), ('232a5c', '34407c', '50589c')

def odos_store(p): sky(p, 'ffe9a8', 'ffdf94', 'fdf0c0', ground=('dcb878', 'c09458')); hut(p, 5, 16, 15, 7, 6, THATCH); dor(p, 14, 16, 3, 5, '5c3430'); win(p, 7, 12, 4, 2); a = box(4, 9, 21, 12); p.put(near(a), K); p.put(a, 'fffaf0'); p.put({q for q in a if (q[0] // 2) % 2 and q[1] < 12}, 'e0583e'); p.put({(x, 11) for x in range(4, 21) if (x // 2) % 2 == 0}, 'e2cdb0'); p.rows(0, 13, ['.KKK.', 'KyyyK', 'KyKyK', 'KYyYK', '.KKK.'], P)
def hildas_forge(p):
    sky(p, '4c2838', '5c3040', '6c3844', ground=('4a2c34', '38202c'), at=16); p.veil(oval(12, 9, 11, 9), 'ff8c3c', .4); p.veil(oval(12, 8, 7, 6), 'ffb84c', .45)
    p.rows(3, 9, ['KKKKKKKKKKKKKKKKK', 'KhhhhhhhhhhhhhhhK', '.KHHHHHHHHHHHHHK.', '..KKKHHHHHHKKKK..', '.....KHHHHK......', '....KHHHHHHK.....', '...KeeeeeeeeK....', '...KKKKKKKKKK....'], P); p.rows(8, 6, ['..KKKKKK.', '.KlllllyK', 'KoKKKKKK.'], P); p.rows(11, 0, ['KKKK.....', 'KhhhK....', 'KHHHHK...', '.KeeHK...', '..KKKnK..', '....KnnK.', '.....KnnK', '......KKK'], P); p.put({(6, 4), (4, 6), (17, 7), (9, 3), (20, 5), (3, 2)}, 'ffe07c')
def vexs_brewery(p):
    sky(p, 'dcb0dc', 'e8c8dc', 'f4dcd8', ground=('a080a0', '84688c'), at=16); [p.put(oval(x, y, r, r * .9), c) for x, y, r, c in ((14, 1, 5, 'a8dc84'), (10, 4, 3, '8ccc6c'), (17, 5, 2.4, '8ccc6c'))]
    p.rows(3, 6, ['..KKKKKKKKKKKKKK..', '.KggglgggggglgggK.', 'KKKKKKKKKKKKKKKKKK', 'KHeeeeeeeeeeeeexxK', '.KHeeeeeeeeeeexxK.', '.KHeeeeeeeeeeexxK.', '.KeeeeeeeeeeexxxK.', '..KeeeeeeeeexxxK..', '...KKKKKKKKKKKK...', '....KoyyoyoyyK....', '...KKnnnKnnnKKK...'], P); p.put({(9, 3), (15, 3), (12, 0)}, 'dcf8b4')
def the_inn(p): sky(p, *NIGHT, ground=('54609c', '404c84'), at=17); p.put(oval(20, 3, 2, 2), 'fff4bc'); p.put({(3, 3), (13, 1), (8, 2)}, 'c8d0f0'); hut(p, 3, 17, 14, 11, 4, RED); win(p, 5, 7), win(p, 11, 7); win(p, 5, 12); dor(p, 11, 17, 3, 5); p.rows(17, 7, ['KKKKKKK', '..K..K.', '.KKKKKK', '.KhKwwK', '.KnnnnK', '.KNKKNK', '..K..K.'], P)
def street_lamps(p): sky(p, *DUSK, ground=('8c6484', '74506f')); p.put(poly((0, 15), (0, 9), (4, 6), (8, 9), (8, 15)), '7c4c7c'); p.put(poly((17, 15), (17, 10), (20, 7), (25, 9), (25, 15)), '7c4c7c'); p.put({(3, 11), (4, 11), (20, 12)}, 'ffd87c'); post(p, 12, 18, 16, r=7); p.put({(16, 3), (17, 2)}, 'fffaf0'); p.put(box(10, 17, 15, 19), K); p.put(box(11, 17, 14, 18), '7c708c')
def market_stalls(p): sky(p, *DAY, ground=('ecd098', 'd0ac70')); [p.put(box(a, 5, a + 2, 17), K) for a in (3, 19)]; a = poly((1, 7), (4, 1), (20, 1), (23, 7)); p.put(near(a), K); p.put(a, 'fffaf0'); p.put({q for q in a if (q[0] // 3) % 2 == 0}, 'e0583e'); p.put({(x, 7) for x in range(2, 22) if (x // 3) % 2 == 0}, 'b43c3c'); p.rows(2, 10, ['.oo.gg..yy..rr..oo..', 'ooOogGgyyYyrrRrooOo.', 'KKKKKKKKKKKKKKKKKKKK', 'KnnnnnnnnnnnnnnnnnnK', 'KNnnNnnnNnnnNnnnNnNK', 'KNNNNNNNNNNNNNNNNNNK', 'KKKKKKKKKKKKKKKKKKKK'], P)
def thatch_cottage(p): sky(p, *DAY, ground=GRASS); tree(p, 20, 14, 4); hut(p, 4, 15, 13, 6, 6, THATCH); dor(p, 11, 15); win(p, 6, 11); p.put(brush([(-2, 17), (10, 19), (26, 16)], 3, 3, 4), '68a0d8'); p.put({(3, 18), (4, 18), (14, 18), (15, 18), (20, 17)}, 'dff2fa')
def fountain(p): sky(p, *DAY, ground=('d8cce0', 'b4a8c4')); p.rows(3, 1, ['........K.........', '....a...K...a.....', '...a.aaKrKaa.a....', '..a...KrrRK...a...', '..a...KrRRK...a...', '.a..a..KRK..a..a..', '.a.a.KKKKKKK.a.a..', '.a.a.KwhhhHK.a.a..', '...a..KKhKK..a....', 'KKKKKKKKhKKKKKKKKK', 'KabbaabKhKbaabbaaK', 'KKKKKKKKKKKKKKKKKK', 'KwwwwhhhhhhhhhHHHK', '.KwhhKhhhKhhhKHHK.', '.KhhhHhhhHhhhHHHK.', '..KKKKKKKKKKKKKK..'], {**P, 'a': 'f2fcff', 'b': '68a0d8'})
def slate_hall(p): sky(p, 'f8c49c', 'fcd8a8', 'fff0c8', ground=GRASS); hut(p, 3, 16, 18, 6, 7, SLATE, STONE, 1); p.put(box(9, 10, 15, 16), K); p.put(box(10, 11, 14, 16), 'a8683c'); p.put(line((10, 11), (13, 15)) | line((13, 11), (10, 15)), '6e4030'); win(p, 5, 12, 2, 2, False); win(p, 17, 12, 2, 2, False)
def moss_cottage(p): sky(p, 'd4e8b8', 'e8f0c4', 'f8f4d4', ground=GRASS); p.put(brush([(26, 11), (20, 14), (23, 20)], 4, 6, 8), '68a0d8'); p.put({(20, 15), (21, 15), (22, 18)}, 'dff2fa'); hut(p, 4, 15, 12, 5, 7, MOSS); dor(p, 10, 15, 3, 4); win(p, 6, 12, 2, 2); p.put({(6, 5), (11, 4), (14, 8)}, 'f49cbc'); p.put({(3, 17), (8, 18), (13, 17)}, 'fffaf0'); p.put(box(12, 0, 13, 2), 'e2cdb0')
def grand_avenue(p):
    sky(p, *NIGHT, ground=('3c5470', '304460'), at=12); m = poly((4, 12), (12, 2), (20, 12)); p.put(m, '8c80b8'); p.put({q for q in m if q[0] > 11}, '6c609c'); p.put(poly((9, 6), (12, 2), (15, 6)), 'f0ecfc'); p.put(poly((10, 12), (14, 12), (21, 20), (3, 20)), 'e8bc84'); p.put(poly((11, 12), (13, 12), (15, 20), (9, 20)), 'ffdca0')
    p.put({(9, 11), (15, 11)}, 'ffe88c'); [p.put(box(x, 11, x + 1, 13), K) or p.put({(x, 10)}, 'ffe88c') for x in (7, 17)]; post(p, 4, 17, 9, r=4); post(p, 20, 17, 9, r=4)
def flower_beds(p):
    sky(p, *DAY, ground=('8c5c40', '744a38'), at=13); p.put(box(0, 12, 24, 14), '7cac4c')
    for x, y, a, b in ((4, 5, 'e0583e', 'ffd864'), (12, 3, 'fffaf0', 'f2a24e'), (20, 6, 'f49cbc', 'ffd864')): p.put(box(x, y + 2, x + 1, 16), '4c8440'); p.put({(x - 1, 12), (x - 2, 11), (x + 1, 13), (x + 2, 12)}, '86c054'); m = oval(x + .5, y + .5, 3.4, 3.4) - {(x - 2, y - 2), (x + 2, y - 2), (x - 2, y + 2), (x + 2, y + 2)}; p.put(near(m), K); p.put(m, a); p.put({(x, y), (x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)}, b)
    [p.put({(x, 17), (x - 1, 16), (x + 1, 16)}, '86c054') or p.put({(x, 15)}, c) for x, c in ((8, 'ffd864'), (16, 'e0583e'), (0, 'f49cbc'), (23, 'b08cd0'))]
def river_bridge(p): sky(p, *DAY, ground=('68a0d8', '4c84c0'), at=11); p.put(box(0, 9, 24, 12), '7cac4c'); p.put(box(0, 17, 24, 20), '5c94d0'); [p.put(box(x, y, x + w, y + 1), 'dff2fa') for x, y, w in ((8, 14, 4), (14, 15, 3), (3, 16, 4), (10, 17, 5), (18, 17, 4), (1, 19, 3), (15, 19, 4))]; b = brush([(-3, 14), (12, 7), (27, 14)], 5, 5, 5); p.put(near(b), K); p.put(b, 'b87844'); p.put({q for q in b if q[0] % 3 == 0}, '7a4a30'); p.put(rim(b, 0, -1), 'e8b878'); r = brush([(-3, 8), (12, 1.6), (27, 8)], 1.6, 1.6, 1.6); [p.put(box(x, y, x + 1, y + 6), K) for x, y in ((3, 6), (8, 4), (15, 4), (20, 6))]; p.put(near(r), K); p.put(r, 'e8c894')
def station(p, x=8, f=16, roof=THATCH): hut(p, x, f, 9, 5, 4, roof, lean=2, over=1); dor(p, x + 5, f, 2, 4); p.put(box(x + 1, f - 3, x + 3, f - 1), 'ffe07c'); p.rows(x + 10, f - 5, ['KKKK', 'KrrK', 'KwwK', 'KKKK', '.KK.'], P)
def waystation_saltmere(p): sky(p, *DAY, ground=('f4e0a8', 'dcc080'), at=14); p.put(box(0, 9, 24, 13), '4c94b8'); p.put({(3, 10), (4, 10), (17, 11), (18, 11), (9, 10), (21, 9), (12, 12), (13, 12)}, 'c8ecf0'); p.rows(17, 3, ['..K...', '.KwK..', '.KwwK.', 'KwwwK.', 'KKKKKK', '.KnnK.'], P); station(p, 7, 17); post(p, 2, 17, 10, 'c8f4e4', 'a8f0d8', 4)
def waystation_blackiron(p): sky(p, 'e8a474', 'f0b884', 'f8d09c', ground=('a87c58', '8c6448')); m = poly((9, 15), (13, 5), (17, 3), (21, 0), (25, 3), (25, 15)); p.put(near(m), K); p.put(m, '5c5068'); p.put(poly((13, 5), (17, 3), (21, 0), (18, 8), (13, 12)), '7c7088'); station(p, 7, 17); post(p, 2, 17, 10)
def waystation_greyhold(p): sky(p, 'b4c4e4', 'd0d0e4', 'f0dcd4', ground=('b0a474', '948858')); p.rows(12, 0, ['KK.KKK.KKK..', 'hK.KhK.KhKK.', 'hKKKhKKKhKhK', 'KhhhhhhhHHKK', 'KhhhhhhhHHK.', 'KhhKhhhhHHK.', 'KhhKhhhhHHK.', 'KhhhhhhhHHK.', 'KhHhhhHhHHK.', 'KhhhhhhhHHK.', 'KhhhhhhhHHK.', 'KhhhhhhhHHK.', 'KhhhhhhhHHK.', 'KhhhhhhhHHK.', 'KhhhhhhhHHK.'], P); p.rows(16, 0, ['K'], P); station(p, 7, 17, RED); post(p, 2, 17, 10)
def waystation_frostgate(p): sky(p, '7cb0d8', 'a8d0e8', 'd8ecf4', ground=('f4f8ff', 'c8d8f4'), at=15); m = poly((9, 15), (18, 1), (27, 15)); p.put(m, '8ca4d4'); p.put(poly((14, 7), (18, 1), (22, 7), (19, 6), (17, 8)), 'ffffff'); station(p, 7, 17, SNOW); post(p, 2, 17, 10, 'dffaff', 'a8e4f8', 4); p.put({(4, 2), (10, 4), (22, 11), (13, 2), (7, 8), (16, 16)}, 'ffffff')
def lamp_mirefen(p):
    sky(p, '5c7c74', '7c9c88', 'a4bc9c', ground=('5c7458', '445c4c')); p.put(poly((17, 15), (19, 4), (18, 1), (20, 4), (23, 2), (21, 6), (21, 15)), '3c5048'); post(p, 10, 18, 15, r=8)
    for x0, x1, y in ((0, 8, 12), (13, 24, 14), (2, 10, 16), (15, 22, 11), (0, 5, 9)): p.veil(box(x0, y, x1, y + 1) | box(x0 + 1, y + 1, x1 - 2, y + 2), 'e8f0dc', .6)
    [p.put(box(x, h, x + 1, 19), '2e4438') or p.put(box(x, h, x + 1, h + 3), '8c5c3c') for x, h in ((4, 11), (6, 13), (15, 12))]
def post_house(p): sky(p, *DAY, ground=('e4c88c', 'c8a468')); hut(p, 3, 16, 13, 7, 5, RED); dor(p, 11, 16, 3, 5); p.rows(4, 10, ['KKKKKK', 'KwKKwK', 'KwwwwK', 'KKKKKK'], P); p.rows(14, 1, ['.....KK..', 'KK..KwwK.', 'KwKKwwKoo', 'KwwwwwwK.', '.KwwwwK..', '..KKKK...', '.KwrwK...', '..KKK....'], P); p.rows(19, 11, ['.KKK.', 'KrrrK', 'KKKKK', 'KrrrK', 'KRRRK', '.KKK.'], P)
def pet_shop(p): sky(p, *DAY, ground=GRASS); hut(p, 2, 16, 20, 7, 6, THATCH, lean=4); dor(p, 4, 16, 3, 5, '5580ac'); p.put(box(4, 11, 7, 13), '3c2430'); p.put(box(9, 9, 21, 16), K); p.put(box(10, 10, 20, 15), '4a2c34'); p.rows(10, 10, ['..n....e..', '.nnn.neeen', 'nnnnneeeee', 'yyyyyyyyyy', 'YyYYyYyYyY'], P); p.put(box(9, 15, 21, 16), 'c88450'); p.put({(3, 18), (12, 18), (19, 17)}, 'fffaf0')
def clerk_round(p):  # Prudence's satchel on its hook in the counting house, and the coin she tried it with
    sky(p, 'd8c8a0', 'e4d6b0', 'ecdfbe', ground=('b88858', '94683e'), at=16); p.put(box(0, 15, 24, 16), K); p.put(box(11, 0, 13, 2), '6e4030')
    strap = line((12, 2), (5, 9)) | line((12, 2), (19, 9)); p.put(near(strap), K); p.put(strap, 'b87844')
    b = box(4, 8, 20, 18) - {(4, 8), (19, 8), (4, 17), (19, 17)}; p.put(near(b), K); p.put(b, 'b87844'); p.put(rim(b, 0, 1) | rim(b, 1, 0), '8c5430')
    f = box(4, 8, 20, 13) - {(4, 8), (19, 8), (4, 12), (19, 12)}; p.put(f, 'dca468'); p.put(rim(f, 0, -1), 'f4cc94'); p.put(box(5, 13, 19, 14), '6e4030'); p.put(box(10, 11, 14, 15), K); p.put(box(11, 12, 13, 14), 'ffd864')
    p.rows(16, 12, ['.KKKK.', 'KlyyyK', 'KyYyyK', 'KyYyYK', 'KyyYYK', '.KKKK.'], P)
def wish_bram_fence(p):
    sky(p, *DAY, ground=GRASS, at=14); p.put(box(0, 9, 24, 12), '68a0d8'); p.put({(2, 10), (3, 10), (19, 11), (20, 11), (21, 9)}, 'dff2fa')
    p.rows(7, 0, ['...KKKKK...', '..KeeeeeK..', '.KeeeeeexK.', '.KennddexK.', '.KnnddddKK.', '.KwKdwKdK..', '.KnddDddK..', '..KnKKdK...', '..KKddKKK..', '.KbbbbbbBK.', 'KbbbbbbbbBK', 'KddKKKKddDK'], P)
    for x in (2, 11, 20): m = box(x, 8 if x != 11 else 13, x + 3, 19); p.put(near(m), K); p.put(m, 'b87844'); p.put(rim(m, -1, 0), 'e8b878')
    for y in (11, 15): m = box(0, y, 24, y + 2); p.put(near(m), K); p.put(m, 'c88450'); p.put(box(0, y, 24, y + 1), 'e8b878')
    p.rows(7, 10, ['KddDK.KddDK', '.KKK...KKK.'], P)
def wish_ana_kennel(p): sky(p, *DAY, ground=GRASS); hut(p, 3, 17, 16, 8, 7, RED, ('e8b878', 'b87844'), 6, 2); d = oval(11, 14, 5, 5) & box(0, 9, 24, 17); p.put(near(d) & box(0, 0, 24, 17), K); p.put(d, '3c2430'); p.rows(6, 10, ['.KK....KK.', 'KNNKKKKNNK', 'KNmmmmmmNK', '.KmKmmKmK.', '.KmmKKmmK.', '..KwppwK..', '..KKKKKK..'], P); p.rows(17, 16, ['KK..KK.', 'KwKKwwK', '.KwwwK.', 'KwwKKwK'], P)
def wish_cat_box(p):
    sky(p, 'f8dcac', 'f4d09c', 'ecc490'); w = box(4, 1, 20, 12); p.put(near(w), K); p.put(w, 'a4d4e8'); p.put(poly((4, 1), (11, 1), (4, 9)), 'dff2fa'); p.put(box(11, 1, 13, 12), 'b87844')
    for x in (0, 21): m = box(x, 1, x + 3, 13); p.put(near(m), K); p.put(m, '86a44c'); p.put({q for q in m if q[1] % 3 == 0}, '587c40')
    p.rows(6, 3, ['.K.......K..', 'KoK.....KoK.', 'KooKKKKKooK.', 'KoooOoOoooK.', 'KoKKoooKKoK.', 'KoooopooooKK', 'KwwwKKKwwooO', '.KwwwwwwKKoO', '..KKKKKKooOO'], P); b = box(2, 12, 22, 17); p.put(near(b), K); p.put(b, 'c06a34'); p.put(box(2, 12, 22, 13), 'f2a24e'); p.put({(6, 15), (12, 15), (17, 15)}, '8c4428'); p.rows(3, 9, ['g...', 'Gg..', '.G..'], P); p.rows(19, 9, ['..g', '.gG', '.G.'], P)
def wish_pip_swing(p):
    sky(p, *DAY, ground=GRASS, at=16)
    for m in (box(2, 3, 4, 18), box(20, 3, 22, 18), box(0, 1, 24, 3)): p.put(near(m), K); p.put(m, 'b87844'); p.put(rim(m, -1, -1) & m, 'e8b878')
    p.put(line((8, 4), (12, 14)) | line((14, 4), (18, 12)), 'fff0c8'); p.rows(9, 4, ['..KKKKK....', '.KhhhHHKKK.', '.KHHHHHKHHK', '.KKKKKKKKK.', '.KoossoK...', '.KsKsKsK...', '..KsRsK....', '.KKbbbKK...', 'KsKbbbKsK..', '.KKbbbKKKKK', '..KnnnnnssK', '.KKKKKKKKK.'], P)
def wish_nell_bell(p):
    sky(p, *DAY, ground=GRASS); m = box(4, 1, 6, 18); p.put(near(m), K); p.put(m, 'b87844'); p.put(rim(m, -1, 0), 'e8b878'); m = box(4, 1, 18, 3); p.put(near(m), K); p.put(m, 'b87844'); p.put(rim(m, 0, -1), 'e8b878'); p.put(line((6, 7), (10, 3)), K)
    p.rows(8, 3, ['.....KK......', '....KyyK.....', '...KlyyYK....', '..KlyyyYYK...', '..KlyyyYYK...', '..KlyyyYYK...', '.KlyyyyyYYK..', 'KlyyyyyyyYYK.', 'KKKKKKKKKKKK.', '....KMMK.....', '.....KK......'], P); p.put({(20, 7), (21, 8), (21, 9), (20, 10), (22, 5), (23, 6), (23, 7), (23, 8), (23, 9), (23, 10), (22, 12)} | {(8, 8), (7, 9), (7, 10), (8, 11)}, 'e0583e')
def wish_mira_dye(p):
    sky(p, 'fdf0c8', 'fbe6b4', 'f8dca4', ground=('d4b07c', 'b89060'), at=14); p.put(line((0, 1), (12, 2), (24, 1)), K)
    for x, c, d in ((2, 'e0583e', '9c3038'), (9, 'ffd864', 'd89a34'), (16, '68a0d8', '34609c')): m = box(x, 2, x + 6, 9 - (x == 9)); p.put(near(m) - box(0, 0, 24, 2), K); p.put(m, c); p.put(box(x + 4, 2, x + 6, 9 - (x == 9)), d); p.put(box(x, 2, x + 1, 8), mix(c, 'ffffff', .4))
    for x, c, d in ((1, '68a0d8', '34609c'), (13, 'e0583e', '9c3038')): p.rows(x, 10, ['.KKKKKKKK.', 'KccccccddK', 'KKKKKKKKKK', 'KmnnmnnNNK', 'KhhhhhhHHK', 'KmnnmnnNNK', 'KmnnmnnNNK', '.KKKKKKKK.'], {**P, 'c': c, 'd': d})
def wish_tomas_sundial(p): sky(p, 'fff0b4', 'ffe8a0', 'fdf4cc', ground=GRASS); p.put(oval(20, 3, 4, 4), 'ffc84c'); p.put(oval(20.5, 2.5, 2.6, 2.6), 'fff4bc'); p.rows(2, 4, ['.........K........', '........KYK.......', '.......KYyK.......', '......KYyyK.......', '..KKKKYyyyKKKKK...', '.KwwhKKKKKKwKhwK..', 'KwKwwwwwwwwwwwhHK.', 'KwhwwKwwwwwwKhHHK.', '.KKwwwwwKwwwhHKK..', '..KKKKKKKKKKKKK...', '.....KwhhHHK......', '.....KwhhHHK......', '....KwhhhHHHK.....', '...KKKKKKKKKKK....'], P)
def wish_hessa_birds(p):
    sky(p, *DAY, ground=GRASS); m = box(11, 11, 13, 19); p.put(near(m), K); p.put(m, 'b87844'); r = poly((3, 6), (12, 0), (21, 6)); p.put(near(r), K); p.put(r, 'cc5644'); p.put(rim(r, -1, -1), 'f08a68'); [p.put(box(x, 6, x + 1, 11), K) for x in (6, 17)]; m = box(3, 11, 21, 13); p.put(near(m), K); p.put(m, 'c88450'); p.put(box(3, 11, 21, 12), 'e8b878')
    p.rows(7, 6, ['.KK..', 'KnKK.', 'OnmnK', 'KmmnN', '.KKK.'], P); p.rows(13, 7, ['..KK', '.KnK', 'KnmO', 'KKKK'], P); p.rows(0, 13, ['.KK...', 'KnKK..', 'OwmnK.', '.KmnNK', '..KKK.'], P); p.put({(10, 10), (12, 10)}, 'ffd864')
def wish_aldric_flag(p): sky(p, *DAY, ground=GRASS); p.put(oval(3, 7, 4, 2), 'fffaf0'); m = box(5, 1, 7, 19); p.put(near(m), K); p.put(m, 'e2cdb0'); p.put(box(6, 1, 7, 19), 'a8683c'); p.put(oval(6, 1, 1.6, 1.4), 'ffd864'); f = fill([(8, 2, 1), (13, 4), (18, 2), (23, 3, 1), (23, 12, 1), (18, 11), (13, 13), (8, 11, 1)]); p.put(near(f), K); p.put(f, 'e0583e'); p.put(rim(f, 0, -1), 'f49c7c'); p.put({q for q in f if q[0] in (12, 13, 20)}, 'b43c3c'); p.rows(12, 3, ['.KK....', 'KwwK...', 'ynwK.KK', 'KKwwKwK', '.KwwwwK', '.KwwwWK', '..KKKK.'], P)
def statue_of_the_five(p):
    sky(p, 'b4d0ec', 'd0e0ec', 'f4ecdc', ground=('b0a8b8', '948ca4'), at=17); Z = {'K': K, 'b': 'f0bc70', 'B': 'b88044', 'd': '7a4c30'}; one = ['..KK..', '.KbBK.', '.KbBK.', '..KK..', '.KbBK.', 'KbbBBK', 'KbbBdK', 'KKbBKK', '.KbdK.', '.KBdK.']
    for x, y, zz in ((5, 1, {'K': K, 'b': 'c08c50', 'B': '94643c', 'd': '64402c'}), (13, 1, {'K': K, 'b': 'c08c50', 'B': '94643c', 'd': '64402c'}), (1, 4, Z), (17, 4, Z), (9, 3, Z)): p.rows(x, y, one, zz)
    p.rows(13, 0, ['.KKK', 'KyyK', 'KylK', '.KKK', '.KbK', 'KbBK', 'KBK.', '.K..'], {**Z, 'y': 'ffd864', 'l': 'fffbe0'})
    m = box(1, 13, 23, 18); p.put(near(m), K); p.put(m, 'd4d0dc'); p.put(box(1, 16, 23, 18), '9490a8'); p.put(box(1, 13, 23, 14), 'fffaf0'); p.put(box(8, 15, 16, 16), 'b88044')
def lantern_walk(p):
    sky(p, *NIGHT); m = poly((-3, 20), (5, 9), (9, 7), (14, 0), (19, 6), (22, 12), (28, 20)); p.put(near(m), K); p.put(m, '6c64a0'); p.put(poly((14, 0), (19, 6), (22, 12), (28, 20), (14, 20), (16, 10)), '544c88'); p.put(poly((11, 4), (14, 0), (17, 4), (14, 3)), 'f0ecfc'); p.put({(3, 3), (21, 2), (7, 2)}, 'c8d0f0'); r = line((4, 19), (20, 16), (5, 12), (18, 9), (11, 6), (15, 3)); p.put(r, 'a89cd0')
    for x, y in ((4, 18), (12, 17), (20, 15), (12, 13), (6, 11), (12, 9), (18, 8), (12, 5)): p.veil(near({(x, y)}) | {(x - 1, y - 1), (x + 1, y - 1)}, 'ff9c3c', .6); p.put({(x, y)}, 'fff0a8')
def healers_hall(p): sky(p, 'c4e8d4', 'd8f0dc', 'f0f8e4', ground=GRASS); hut(p, 3, 17, 18, 8, 6, ('a8e0b4', '6cb48c', '40846c'), ('ffffff', 'd8dce8')); p.put(box(10, 11, 15, 17), K); p.put(box(11, 12, 14, 17), 'a8683c'); win(p, 5, 11, 2, 3), win(p, 17, 11, 2, 3); p.rows(9, 2, ['..KKK..', '..KnK..', '..KwK..', '.KwwwK.', 'KwrrrwK', 'KrrrrRK', '.KKKKK.'], P)
def royal_road(p):
    sky(p, *DAY, ground=GRASS, at=9); m = poly((10, 9), (14, 9), (22, 20), (2, 20)); p.put(near(m), K); p.put(m, 'c4c0cc')
    for y, w in ((10, 2), (12, 3), (14, 4), (17, 5)):
        for x in range(12 - 2 * w, 12 + 2 * w + 1, w): p.put({(x + (y // 2) % 2, y), (x + (y // 2) % 2, y + 1)}, '8c88a0'); p.put({(x + 1, y)} & m, 'ece8f0')
        p.put({(x, y + 1) for x in range(24)} & m, '9490a8')
    post(p, 4, 14, 7, r=3); post(p, 19, 12, 6, r=3)
def great_market(p): market_stalls(p); [p.put(line((0, 2), (11, 4)) | line((12, 4), (23, 2)), K)]; [p.put(poly((x, y), (x + 3, y), (x + 1.5, y + 3)), c) for x, y, c in ((1, 2, 'ffd864'), (6, 3, '68a0d8'), (14, 3, '86c054'), (19, 2, 'ffd864'))]
def royal_walls(p):
    sky(p, *DAY, ground=GRASS); m = box(0, 6, 24, 17); p.put(m, 'b4b0c0'); p.put(box(0, 6, 24, 7) | box(0, 5, 24, 6), K); [p.put(box(x, 2, x + 4, 6), K) or p.put(box(x + 1, 3, x + 3, 6), 'cc5644') for x in (0, 6, 14, 20)]
    for y in range(9, 17, 3): p.put({(x, y) for x in range(24)}, '9490a8'); p.put({(x + (y % 2) * 3, y - 1) for x in range(0, 24, 6)}, '9490a8')
    for x in (3, 14): p.put(box(x - 1, 6, x + 8, 17), K); p.put(box(x, 7, x + 7, 15), 'd63a48'); p.put(box(x, 15, x + 3, 17) | box(x + 4, 15, x + 7, 17), 'd63a48'); p.put(box(x, 7, x + 7, 8), 'ffd864'); p.rows(x + 1, 9, ['y.y.y', 'yyyyy', 'YYYYY'], P)
def muster_yard(p):
    sky(p, *DAY, ground=GRASS, at=14); p.put(box(0, 12, 24, 14), '7cac4c')
    p.rows(0, 2, ['...KyK.K...', '..KyyKyyK..', '..KKyyyKK..', '.KwWWWWWDK.', 'KKwWWWWWDKK', 'nnwWWWWWDnn', 'KKyyyyyyyKK', '.KwWWWWWDK.', '.KwWWWWWDK.', '.KMyyyyyMK.', '..KKKKKKK..', '....KnK....', '....KnK....', '..KKKnKKK..', '..KnnnnnK..', '..KKKKKKK..'], P)
    for a, b in (((15, 13), (13, 18)), ((20, 13), (22, 18))): m = brush([a, b], 1.6, 1.6, 1.6); p.put(near(m), K); p.put(m, 'b87844')
    m = oval(17.5, 8, 5.6, 6.6); p.put(near(m), K); p.put(m, 'e8bc70'); p.put(rim(m, 1, 1), 'a8743c'); p.put(oval(17.5, 8, 4, 4.8), 'e0583e'); p.put(oval(17.5, 8, 2, 2.6), 'ffd864'); a = line((9, 1), (15, 4)); p.put(near(a) - m, K); p.put(a, 'fffaf0')

# what the crown owes the places of its realm (realm.json's promises), each by its picture's name
def fog_bell(p):
    sky(p, 'a4b4c8', 'c0ccd4', 'dce0dc', ground=('ecd098', 'd0ac70'), at=16); p.put(box(0, 11, 24, 15), '7c9cb4'); [p.veil(box(a, y, b, y + 1) | box(a + 1, y + 1, b - 2, y + 2), 'f4f4ec', .7) for a, b, y in ((0, 7, 9), (15, 24, 12), (0, 5, 14))]
    [p.put(box(x - 1, 5, x + 3, 19), K) or p.put(box(x, 5, x + 2, 18), 'a08a74') or p.put(box(x, 5, x + 1, 18), 'c5b18f') for x in (5, 17)]; p.rows(7, 5, ['....KK....', '...KlyK...', '..KlyyYK..', '..KlyyYK..', '..KlyyYK..', '.KlyyyYYK.', 'KlyyyyYYYK', 'KKKKKKKKKK', '....KmK...', '.....mK...', '......mKKK'], P)
    r = poly((1, 6), (5, 0), (19, 0), (23, 6)); p.put(near(r), K); p.put(r, '8c7c70'); p.put({q for q in r if q[1] % 3 == 2 and q[0] % 4}, '6c5c5c'); p.put(rim(r, 0, -1), 'c5b18f')
def miners_bath(p):
    sky(p, 'c48c64', 'd4a078', 'e4bc94', ground=('8c6448', '74503c'), at=14); [p.veil(oval(x, y, a, b), 'ffffff', .55) for x, y, a, b in ((9, 4, 3, 2), (13, 1, 4, 2), (15, 4, 2, 1.6))]
    p.rows(2, 6, ['...KKKKKKKKKKKK...', '.KKwwwaaAAAAwwKKK.', 'KmKwwaaaAAAAAAAKNK', 'KmmKKKaaAAAKKKwwNK', 'KmnnnnKKKKKnnNwWNK', 'KhhhhhhhhhhhhHwWeK', 'KmnnNnnnnNnnnNbBNK', 'KmnnNnnnnNnnnNwWNK', 'KhhhhhhhhhhhhHHHeK', '.KnnNnnnnNnnnNNNK.', '..KKKKKKKKKKKKKK..'], P); p.rows(19, 13, ['KK.K.', 'KdKdK', 'KdKdK', 'dDdDK', 'KKKKK'], P)
def ferry_bench(p):
    sky(p, '5c7c74', '7c9c88', 'a4bc9c', ground=('4c7478', '3c5c64'), at=15); p.put({(2, 17), (3, 17), (19, 18), (20, 18), (12, 19)}, '8cb4ac'); p.put(box(5, 6, 19, 14), '6e4030'); p.put({(x, y) for x in range(5, 19) for y in range(6, 14) if x % 3 == 0}, '4c2c30')
    [p.put(box(x - 1, 5, x + 3, 19), K) or p.put(box(x, 5, x + 2, 18), 'a4663e') or p.put(box(x, 5, x + 1, 18), 'c88450') for x in (4, 18)]; p.put(box(2, 12, 22, 16), K); p.put(box(3, 13, 21, 15), 'c88450'); p.put(box(3, 13, 21, 14), 'ecc088')
    p.rows(8, 5, ['.KKK....', 'KwwooK..', '.KwKK...', '.KwK....', '.KwhKK..', '.KhhhHK.', '..KHHHHK', '...oKoK.'], P); r = poly((0, 7), (4, 1), (20, 1), (24, 7)); p.put(near(r), K); p.put(r, THATCH[1]); p.put({q for q in r if q[0] % 3 == 0 and q[1] > 2}, THATCH[2]); p.put(rim(r, 0, -1), THATCH[0])
def mess_table(p):
    sky(p, '847ca0', 'a098b4', 'bcb4c4', ground=('8480a0', '6c688c'), at=12); [p.veil(oval(x, 4, 4, 4), 'ffd880', .45) for x in (6, 18)]; t = poly((3, 8), (21, 8), (24, 13), (0, 13)); p.put(near(t), K); p.put(t, 'c88450'); p.put(rim(t, 0, -1), 'ecc088'); p.put(box(1, 10, 23, 11), 'a4663e'); p.put(box(0, 13, 24, 15), K); p.put(box(1, 13, 23, 14), 'ecc088')
    [p.put(box(x, 15, x + 3, 19), K) or p.put(box(x + 1, 15, x + 2, 18), 'a4663e') for x in (3, 18)]; [p.rows(x, y, ['KKKK', 'hrrh', 'KHHK'], P) for x, y in ((2, 9), (18, 9))]; [p.rows(x, 2, ['.o.', '.l.', 'KwK', 'KwK', 'KwK', 'KwK', 'KhK'], P) for x in (5, 16)]; p.rows(8, 4, ['....KK', '...KmK', 'KKKmKK.', 'KeRReeK', 'KheeexK', 'KheeexK', '.KexxK.', '..KKK..'], P)
def yard_stove(p):
    sky(p, '34407c', '4c5c9c', '7484b8', ground=('f4f8ff', 'c8d8f4'), at=15); p.put({(2, 3), (20, 2), (4, 9), (22, 8), (17, 6)}, 'ffffff'); p.veil(oval(12, 12, 10, 8), 'ffb850', .35); p.veil(oval(12, 12, 7, 6), 'ffd880', .35); p.put(oval(12, 18, 10, 2), '8c6c60')
    p.rows(6, 0, ['...KKK......', '..KKKKK.....', '...KHK......', '...KHK......', '...KHK.KK...', '...KHKKOOKO.', '...KHKKoOOK.', 'KKKKKKKKKKKK', 'KhHHHHHHHeeK', '.KHeeeeeexK.', 'KHeKKKKKeexK', 'KHKoKoKoKexK', 'KHKyKyKyKexK', 'KHKlKlKlKexK', 'KHeKKKKKeexK', '.KHeeeeexxK.', '..KKKKKKKK..', '..KK....KK..'], P)
def royal_gardens(p):
    sky(p, *DAY, ground=('f4e6c0', 'dcc898')); h = box(0, 8, 24, 16); p.put(near(h), K); p.put(h, '7cac4c'); p.put(box(0, 8, 24, 10), 'b4d870'); p.put(box(0, 14, 24, 16), '4c7c40'); p.put({(2, 11), (5, 12), (20, 11), (22, 12)}, 'a4cc64')
    a = (oval(11.5, 8, 7.6, 7.6) & box(0, 0, 24, 9)) | box(4, 8, 20, 17); p.put(near(a), K); p.put(a, '5c9448'); d = (oval(11.5, 8, 4.4, 4.4) & box(0, 0, 24, 9)) | box(7, 8, 17, 17); p.put(near(d), K); p.put(d, '34543c')
    p.put(box(8, 12, 16, 14), 'fffaf0'); p.put(box(8, 14, 16, 15), 'e2cdb0'); p.put(box(8, 15, 9, 17) | box(15, 15, 16, 17), 'fffaf0'); p.put(box(8, 9, 16, 10), 'fffaf0'); p.put({(x, y) for x in (9, 11, 13, 15) for y in (10, 11)}, 'e2cdb0')
    for x, y in ((4, 14), (5, 10), (4, 6), (7, 3), (10, 1)): p.put(box(x, y, x + 2, y + 2), 'e0583e'); p.put({(x + 1, y + 1)}, '9c3038')
    for x, y in ((18, 14), (17, 10), (18, 6), (15, 3), (12, 1)): p.put(box(x, y, x + 2, y + 2), 'fffaf0'); p.put({(x + 1, y + 1)}, 'e2cdb0')
    p.put({(9, 18), (15, 18), (3, 18), (20, 17)}, 'dcc898')

WORKS = [n for n in '''odos_store hildas_forge vexs_brewery the_inn street_lamps market_stalls thatch_cottage fountain slate_hall moss_cottage grand_avenue flower_beds
river_bridge waystation_saltmere waystation_blackiron waystation_greyhold waystation_frostgate lamp_mirefen post_house pet_shop clerk_round wish_bram_fence wish_ana_kennel wish_cat_box
wish_pip_swing wish_nell_bell wish_mira_dye wish_tomas_sundial wish_hessa_birds wish_aldric_flag statue_of_the_five lantern_walk healers_hall royal_road great_market royal_walls muster_yard fog_bell miners_bath ferry_bench mess_table yard_stove royal_gardens'''.split()]

def stamp(name):
    """The picture on its bit of gummed paper."""
    pic = Plate(24, 20); globals()[name](pic); p = Plate(30, 26); paper = box(1, 1, 27, 23); teeth = {(x, y) for x in range(28) for y in (0, 23) if x % 5 in (1, 2)} | {(x, y) for x in (0, 27) for y in range(24) if y % 5 in (1, 2)}
    m = paper | teeth; p.put(shift(m, 1, 1) | shift(m, 2, 2), 'cdb27c'); p.put(m, '7a5a34'); p.put(box(1, 1, 27, 23), 'fffaea'); p.put({(x, y) for x, y in rim(paper, 1, 0) | rim(paper, -1, 0) if y % 5 not in (1, 2)} | {(x, y) for x, y in rim(paper, 0, 1) | rim(paper, 0, -1) if x % 5 not in (1, 2)}, '7a5a34')
    p.px.update({(x + 2, y + 2): c for (x, y), c in pic.px.items() if 0 <= x < 24 and 0 <= y < 20}); return p

if __name__ == '__main__':
    for n in sys.argv[1:] or WORKS: stamp(n).image().save(os.path.join(OUT, n + '.png'))

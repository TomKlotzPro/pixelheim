"""The picture in the crypt's floor (scripts/features/watch_floor): the garrison round its tower, laid in small stones by one of
them, who left himself out; and the oil lamps set round it. Packed with dungeon_more.py's own."""
from dungeon_things import *

WIDE, TALL = 92, 57  # half of it, seen from where the hero stands: it lies on the floor
FACES = {
    'ida': ('''....hhhhh....
               ...hHHhhhh...
               ...hssssSh...
               ..hhksskSh...
               ..h.sssSSh...
               ..h.ssSsS.h..
               .....ssS..h..
               ...bbBBbb.h..
               ..bBBBBbbbh..
               ..bBBbbbbbbg.
               ..bBbbbbbsgGg
               ..bBbbbbbbgGg''', {'h': C('ash', 3), 'H': C('ash', 5)}),
    'oswin': ('''.....sss.....
                 ....sssss....
                 ...sssssSs...
                 ...sksskSS...
                 ...sssssSS...
                 ...hHhhhHh...
                 ..hh.ssS.hh..
                 ....bbbbb....
                 ..bBBBbbbbb..
                 .bBBBbbbbbbt.
                 .bBBbbbbbsttT
                 .bBBbbbbbbttT''', {'h': C('rust', 3), 'H': C('rust', 4)}),
    'rolf': ('''....hhhhhh...
                ...hHHhhhhh..
                ..hhHhhhhhh..
                ..hssssSShh..
                ..hkksSkkh...
                ...ssssSS....
                ...ssskS.....
                ....ssS......
                ..bbBBbbbb...
                .bBBBbbbbbb..
                .bBBbbbbbbb..
                .bBBbbbbbbb..''', {'h': C('oxblood', 3), 'H': C('oxblood', 4)}),
    'lute': ('''....hhhhh..t.
                ..hhHhhhhh.tT
                ..hhssssShht.
                ..hsksskSh.t.
                ..hssssSSh.t.
                ...sssSS..t..
                ....ssS...t..
                ..bbBBbbb.t..
                .bBBBbbbbTtT.
                .bBBbbbsTTkTT
                .bBBbbbbTTkTT
                .bBBbbbbbTTT.''', {'h': C('jet', 0), 'H': C('jet', 2), 's': C('umber', 3), 'S': C('umber', 2)}),
    'cat': ('''....hhhhh....
               ...hHhhhhh...
               ...hssssShn.n
               ...skskkkknnn
               ...ssskkSkNnN
               ...sssssS.nnn
               ....sSsS.nnnn
               ...bbBBbbnnnn
               ..bBBBbbbnnn.
               .bBBBbbbbbnn.
               .bBBbbbbbb.n.
               .bBBbbbbbb.nn''', {'h': C('chestnut', 1), 'H': C('chestnut', 2), 'n': C('ash', 4), 'N': C('jet', 0)}),
    'spear': ('''....mmmm...M.
                 ...mMMmmm..M.
                 .mmMMmmmmmmt.
                 ...ssssSS..t.
                 ...sksskS..t.
                 ...ssssSS..t.
                 ...hhhhhh..t.
                 ....hhhh...t.
                 ..bbBBbbb..t.
                 .bBBBbbbbbst.
                 .bBBbbbbbbbt.
                 .bBBbbbbbbbt.''', {'h': C('chestnut', 0)}),
    'letter': ('''....hhhhh....
                  ...hHHhhhh...
                  ...hssssSh...
                  ...sksskS....
                  ...sssssS....
                  ....sSsS.....
                  ....sSS......
                  ..bbBBbbb....
                  .bBBBbbbbbp..
                  .bBBbbbbsppPp
                  .bBBbbbbbpPrp
                  .bBBbbbbbpppp''', {'h': C('straw', 2), 'H': C('straw', 3)}),
    'cook': ('''...ppppp.....
                ..pPPpppp....
                ..pPPpppp....
                ...ppppp.....
                ...sssSS.....
                ...kssks.....
                ..ssssSSS....
                ...sSSSS.....
                ..bpPPppb....
                .bBpPpppbbgGg
                .bBpPpppbsGGg
                .bBpPpppbbggg''', {'g': C('tan', 1), 'G': C('tan', 3), 's': C('skin', 3), 'S': C('skin', 2)}),
    'smith': ('''....hhhh..mmm
                 ...hHhhhh.mMm
                 ..hssssSSh.t.
                 ..hsksskSh.t.
                 ...sssssS..t.
                 ..hhhhhhhh.t.
                 ..hHHhhhhh.t.
                 ..hHHhhhhh.t.
                 ..bhHHhhhbst.
                 .bBhHhhhbbbt.
                 .bBBhhhbbbbt.
                 .bBBbhbbbbbt.''', {'h': C('oldgold', 2), 'H': C('oldgold', 4), 's': C('soil', 5), 'S': C('soil', 4)}),
    'bow': ('''....hhhh.....
               ...hHHhhh.t..
               ..hHHhhhhh.t.
               ..hhssSShh..t
               ..hksskShh..t
               ..hhssSShh..t
               ..hhhSShhh..t
               ..hHhhhhhh..t
               .hHHHhhhhhht.
               .hHHhhhhhst..
               .hHHhhhhhhh..
               .hHHhhhhhhh..''', {'h': C('moss', 1), 'H': C('moss', 3)}),
    'dog': ('''....NNNNN....
               ...NNNNNNN...
               ..nNkNNNkNn..
               .nnNNPPPNNnn.
               .nnNPPkPPNnn.
               .nn.PPkPP.nn.
               ..n.nPPPn.n..
               ....bBBbb....
               ...bbBBbbbn..
               ...NNPPNNNnn.
               ..NNPPPNNNnnn
               ..NNPPPNNNnnn
               ..NNNPPNNnnnn''', {'n': C('chestnut', 1), 'N': C('chestnut', 3)}),
    'trowel': ('''..........tt.
                  .........tTt.
                  ........tTt..
                  ........mt...
                  .......m.....
                  .mmmmmmm.....
                  .mMMMMMm.....
                  .mMMMMm......
                  .mMMMm.......
                  .mMMm........
                  .mMm...gg.rr.
                  .mm.bb.gg.rr.
                  ....bb..PP...
                  ........PP...''', {'r': C('oxblood', 3)}),
}
ALL = {'k': C('ink', 0), 's': C('skin', 4), 'S': C('skin', 3), 'r': C('oxblood', 3), 'b': C('woad', 1), 'B': C('woad', 2), 'g': C('oldgold', 2), 'G': C('oldgold', 4),
       't': C('timber', 2), 'T': C('timber', 4), 'm': C('keep', 2), 'M': C('keep', 4), 'p': C('canvas', 4), 'P': C('canvas', 5), 'd': C('keep', 1)}
ROUND = ['ida', 'spear', 'lute', 'oswin', 'dog', 'cook', 'trowel', 'letter', 'smith', 'rolf', 'bow', 'cat']  # from the north, as the sun goes

def rows(text):
    return [r.strip() for r in text.split('\n')]


def keep(c, x, y, sky):
    """Greyhold as they knew it, its lamp lit; (x, y) the middle of its gate's foot, `sky` where there is night to draw on."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    to = np.hypot(xx - x, (yy - (y - 25)) * 1.2)
    way = np.degrees(np.arctan2((yy - (y - 25)) * 1.2, xx - x)) % 45
    c.fill(sky & (to > 5) & (to < 13) & (np.minimum(way, 45 - way) * to < 45), 'oldgold', np.where(to < 9, 4, 2))
    for dx, dy in ((-29, -18), (-33, -3), (-15, -27), (14, -27), (27, -15), (33, -2), (-22, -12), (20, -9), (-10, -16), (30, 5), (-29, 6)):
        c.dot(x + dx, y + dy, C('canvas', 5))
        if dx % 3 == 0:
            c.dot(x + dx + 1, y + dy, C('canvas', 3)); c.dot(x + dx, y + dy + 1, C('canvas', 3))
    grey = lambda x0, y0, x1, y1: (c.rect(x + x0, y + y0, x + x1, y + y1, C('keep', 3)), c.rect(x + x0, y + y0, x + x0 + 1, y + y1, C('keep', 4)), c.rect(x + x1 - 1, y + y0, x + x1, y + y1, C('keep', 2)))
    teeth = lambda x0, x1, y0: [c.rect(x + i, y + y0 - 2, x + i + 1, y + y0 - 1, C('keep', 4)) for i in range(x0, x1, 4)]
    grey(-4, -16, 5, 0)
    grey(-22, -7, 23, 9); teeth(-15, 17, -7)
    for x0 in (-24, 18):
        grey(x0, -12, x0 + 7, 9); teeth(x0, x0 + 8, -12)
        c.rect(x + x0 + 3, y - 7, x + x0 + 4, y - 4, C('crown', 3))
    c.map(x - 6, y - 23, ['.....rr......', '....rRRr.....', '...rRRrrr....', '..rRRrrrrr...', '.rRRrrrrrrr..', 'rRRrrrrrrrrr.', '.MMMmmmmmmd..'], {'r': C('oxblood', 3), 'R': C('oxblood', 4), 'M': C('keep', 4), 'm': C('keep', 3), 'd': C('keep', 2)})
    c.rect(x, y - 13, x + 1, y - 9, C('crown', 3))
    for i, half in enumerate((2, 3, 4, 4, 4, 4, 4, 4)):  # the gate, shut
        c.rect(x - half + 1, y + 2 + i, x + half, y + 2 + i, C('timber', 1 + (i % 3 == 1)))
    c.rect(x - 22, y + 10, x + 23, y + 10, C('slate', 0))
    for dx, dy, t in ((0, -26, 5), (1, -26, 5), (0, -25, 5), (1, -25, 5), (0, -27, 4), (1, -27, 4), (-1, -26, 4), (2, -26, 4), (-1, -25, 4), (2, -25, 4), (0, -24, 4), (1, -24, 4), (0, -28, 3), (1, -28, 3), (-2, -26, 3), (3, -25, 3)):
        shining(c, x + dx, y + dy, 'crown', t)


def picture():
    c, yy, xx = canvas(2 * WIDE + 4, 2 * TALL + 4)
    h, w = c.h, c.w
    cx, cy = w / 2 - .5, h / 2 - .5
    u, v = (xx - cx) / WIDE, (yy - cy) / TALL
    r, a = np.hypot(u, v), np.degrees(np.arctan2(u, -v)) % 360
    c.fill(r < 1, 'slate', 1)
    # a rope of blue and white all round it, between two lines
    band = (r < .97) & (r > .885)
    c.fill(band, 'canvas', 4); c.fill(band & ((a / 6 + r * 9) % 1 < .5), 'woad', 1)
    c.fill((r < .985) & (r > .955), 'oldgold', 3)
    # twelve places on old marble
    place = (r < .885) & (r > .47)
    c.fill(place, 'canvas', 4)
    c.fill(place & (noise(h, w, 21, 8) > .6), 'canvas', 3)
    across = np.abs(((a - 15) % 30 + 15) % 30 - 15) * np.pi / 180 * r * np.hypot(np.sin(np.radians(a)) * TALL, np.cos(np.radians(a)) * WIDE)
    c.fill(place & (across < 1.3), 'slate', 2)
    c.fill((r < .885) & (r > .865), 'slate', 1)
    # the night in the middle, a string of checks round it
    c.fill((r < .5) & (r > .44), 'oldgold', np.where((a / 6).astype(int) % 2 == 0, 3, 1))
    c.fill((r < .44), 'slate', 0); c.fill((r < .42), 'woad', 0); c.fill((r < .42) & (noise(h, w, 13, 4) > .62), 'slate', 1)
    # small stones, two pixels wide, no two of one batch
    g = rng(12)
    each = np.repeat(np.repeat(g.random((h // 2 + 1, w // 2 + 1)), 2, 0), 2, 1)[:h, :w]
    c.shade(each < .12, -1); c.shade((each > .93) & (r < .955), 1)
    keep(c, int(cx), int(cy) + 5, r < .42)
    c.shade((each < .2) & (r < .42) & (c.c // 8 == RAMP['keep']), -1)
    faces = np.zeros((h, w), bool)
    for k, who in enumerate(ROUND):
        art, key = FACES[who]
        art = rows(art)
        one = Cel(15, len(art) + 2)
        one.map(1, 1, art, {**ALL, **key})
        one.outline(C('slate', 0))
        t = np.radians(k * 30)
        x, y = int(round(cx + np.sin(t) * WIDE * .69 - 7)), int(round(cy - np.cos(t) * TALL * .69 - one.h / 2))
        c.put(one, x, y)
        faces[y - 2:y + one.h + 2, x - 2:x + one.w + 2] = True
    # fifty years of boots: stones gone from it here and there, never from a face
    gone = (np.repeat(np.repeat(noise(h // 2 + 1, w // 2 + 1, 5, 31), 2, 0), 2, 1)[:h, :w] > .8) & (each > .3) & (r > .5) & (r < 1) & ~faces
    c.c[gone] = -1
    c.shade(c.a & move(gone, 0, -1), 1); c.shade(c.a & move(gone, 0, 1) & ~gone, -1)
    return laid(c)


def lamp():
    """A clay lamp, out, then burning (three ways the flame stands)."""
    out = []
    for frame in range(4):
        c = Cel(14, 14)
        c.map(1, 6, ['......b....', '...aaaacb..', 'e.aakkkab.c', 'eaabbbbbc.c', '.eabbbbbdc.', '..cbbbbdd..', '...cdddd...'], {'k': C('ink', 0), **{k: C('oldcopper', t) for k, t in zip('abcde', (5, 4, 3, 2, 4))}})
        c.outline()
        c.dot(1, 7, INK)
        if frame:
            for x, y, t in ((1, 7, 3), (1, 6, 4), (2, 6, 3), (1, 5, 4), (2, 5, 2), ((1, 1, 2)[frame - 1], 4, 3), ((2, 1, 1)[frame - 1], 3, 2)):
                shining(c, x, y, 'flame', t)
        out.append(framed(c))
    return out, {'foot': [7, 12], 'cells': [0, 0], 'lies': 'stand', 'flame': [2, 5]}


def watch_floor():
    return {'watch_floor': picture(), 'watch_lamp': lamp()}


if __name__ == '__main__':  # python watch_floor.py OUT.png: a look at them, on the crypt's flags
    import sys
    from PIL import Image
    out = Image.new('RGBA', (200, 140), (70, 62, 78, 255))
    out.alpha_composite(picture()[0].image(), (6, 4))
    for i, cel in enumerate(lamp()[0]):
        out.alpha_composite(cel.image(), (10 + i * 16, 124))
    out.resize((out.width * 6, out.height * 6), Image.NEAREST).save(sys.argv[1])

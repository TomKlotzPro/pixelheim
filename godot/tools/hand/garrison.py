"""Greyhold's garrison (the cellars of chapter 4): seven soldiers fifty years dead and still at their posts, each with the one
thing Captain Hale's register says of him; that thing left tidy once he is told the watch is over; and the portcullis over a
stair, with its small lamps. python garrison.py   packs garrison.png, _lit.png and .json in assets/world.
A soldier's six frames: four at his post, one to attention, one with his helmet off."""
from foes import *
from foes_who import Hollow

IDLE, PRESENT, BARE = 'idle', 'present', 'bare'
COPPER = {q: C('copper', i + 1) for i, q in enumerate('nphT')}
HELM = Hollow.heads[FRONT][:6]
# Under the helmet: a man, cropped short, and a small light still in him.
CROP = rows('''...bccb...
               ..bcccba..
               ..344332..
               .23@33@21.
               .23322321.
               ..232221..
               ..122211..
               ...1111...''')


class Post(Hollow):
    """One of the seven: the Hollow Guard's body, neither spear nor shield, and a warmer light in the eyes."""
    stage, both = IDLE, 0
    key = dict(Hollow.key, **{'@': (C('flame', 2), C('flame', 3)), '^': (C('cinders', 5), C('cinders', 4))}, **COPPER)
    at_ease = (-.62, 1.02), (.62, 1.02)

    def held(self, x, y, turn, p):
        pass

    def guard(self, x, y, rx=0):
        pass

    def pose(self, f, anim, i):
        p = self.ease(f, 'idle', i)
        p.hip = (0, [0, -1, -1, 0][i])
        p.hand, p.off = self.at_ease
        p.level = p.offlevel = 2
        if self.stage == IDLE:
            self.doing(p, i)
        else:  # up straight, the hand to the brim; then the helmet under the arm
            p.hip, p.chest = (0, -1), (0, -1)
            if self.stage == PRESENT:
                p.hand = (-.74, -.5)
            else:
                p.face = 'shut'
        return p

    def doing(self, p, i):
        """What he does at his post."""

    def head(self, f, p, x, y):
        if self.stage != BARE:
            return super().head(f, p, x, y)
        self.paste([r.replace('@', '1') for r in CROP], x, y - 1)

    def over(self, f, p):
        if self.stage == BARE:
            self.paste(HELM, self.off[0] + 2.5, self.off[1] + 2)
        self.thing(p)

    def thing(self, p):
        """Before him, what the register speaks of."""

    def shot(self, stage, i=0):
        self.stage = stage
        return self.figure(FRONT, self.pose(FRONT, 'idle', i))

    def frames(self):
        return [self.shot(IDLE, i) for i in range(4)] + [self.shot(PRESENT), self.shot(BARE)]


PEG = rows('''.cdee.
              .bcde.
              .bcde.
              JiIIiJ
              .bcde.
              ..cd..
              ..cd..
              ..cd..
              ..cd..
              .bcde.
              .JiIJ.''')


class Dunn(Post):
    """One leg of mist, and one of ash with an iron foot, that tells the weather."""
    leg = 11

    def doing(self, p, i):
        p.hand, p.off = (-.72, .95), (.5, .92)
        p.hip = (0, [0, 0, 0, -1][i])

    def legs(self, f, p, hip):
        half = [r[:5] for r in rows(self.wisps)]
        for j, row in enumerate(half):
            wave = math.sin(p.i / 4 * 2 * math.pi - j * .9) * j * .25
            self.paste([row], hip[0] - 2 + wave, hip[1] + j, ring=0)
        self.paste(PEG, hip[0] + 3, hip[1] + len(PEG) - (self.stage == IDLE and p.i == 3))


POT = rows('''..hTTTTTTh..
              .h-**---**-p.
              ppppphhhppppp
              p.phTThpppn.p
              .phTThpppppn.
              .phThppppppn.
              .phhpppppppn.
              .nppppppppnn.
              ..npppppppnn.
              ...nnnnnnn...
              ..nn.nn..nn..
              .nn..nn...nn.''')
CLEAN_POT = [r.replace('-', 'n').replace('*', 'n') for r in POT]
# It shines a little, as his eyes do: warm for fifty years.
STEAM = [['.^.....', '^......', '^....^.', '.^..^..', '.^..^..'], ['^......', '^......', '.^..^..', '..^.^..', '.^...^.'],
         ['^......', '.^.....', '..^..^.', '..^...^', '.^...^.'], ['.^.....', '..^....', '..^.^..', '.^...^.', '^....^.']]


class Cobb(Post):
    """The pot nobody lit a fire under, warm all the same, and his ladle going round in it."""

    def doing(self, p, i):
        p.off = (.95 + (0, .12, .16, .06)[i], .72)
        p.head = (1, 0)

    def thing(self, p):
        x = 13
        self.paste(POT, x, 0)
        if self.stage == IDLE:  # round it goes, its bowl in the broth
            dip = (x + (-2, 0, 2, 0)[p.i], -11 + (0, 1, 0, -1)[p.i])
            self.limb([self.off, (self.off[0] + 1, self.off[1] - 3), dip], 2, ('timber', 4), 0)
        else:
            self.limb([(x + 2, -12), (x + 6, -18)], 2, ('timber', 4), 0)

    def flourish(self, f, p):  # the steam, that no line goes round
        part = self.paste(STEAM[p.i % 4], 14, -15, lay=False)
        free = part.a & ~self.cel.a
        self.cel.c, self.cel.glow = np.where(free, part.c, self.cel.c), np.where(free, part.glow, self.cel.glow)


BIG = '''..AABBBBBBEE..
              .AABBBBBBBBEE.
              3AABBBBBBBBE22
              33ABBBBBBBEE21
              333ABBBBBEE221
              3332BBBBE22211
              33322EEE222211
              .cccccdLccbbb.
              .333332222111.
              .333332222111.
              ..3323.2211...'''
TINY = rows('''..444..
               .43332.
               .43322.
               3333211''')
# The strap has never done up, and he has never undone it.
FACE = rows('''...32222...
               ..c22221c..
               .3c22221c1.
               .3c@22@2c1.
               .2c22221c1.
               .22c222c11.
               ..22ccc11..
               ...11111...''')


class Hask(Post):
    """The largest recruit Hale ever signed, and the one size helmets come in."""
    chest, wide, leg, neck = 10, 6.4, 10, 1
    armw, arm = 3, 4.6
    torso = {FRONT: BIG}
    at_ease = (-.86, .98), (.86, .98)
    wisps = '''.33323222110.
               .33222221110.
               ..322122110..
               ..32.122.10..
               ..2..12..1...
               ......1......'''

    def doing(self, p, i):
        p.head = ((0, 0, 1, 0)[i], 0)

    def head(self, f, p, x, y):
        self.paste([r.replace('@', '1').replace('c', '2') for r in FACE] if self.stage == BARE else FACE, x, y)
        if self.stage != BARE:
            self.paste(TINY, x + (0, 0, 1, 0)[p.i if self.stage == IDLE else 0], y - 7)

    def over(self, f, p):
        if self.stage == BARE:
            self.paste(TINY, self.off[0], self.off[1] - 1)


DESK = rows('''fffffffffffffffff
               eeeeeeeeeeeeeeeed
               bbbbbbbbbbbbbbbbb
               .decdddddddcddcb.
               .dcbddddddbcddcb.
               .deccccccccccdcb.
               .dcbddddddddbdcb.
               .decdddddddcddcb.
               .bbbbbbbbbbbbbba.''')
LETTER = rows('''WWWWWWWV
                 WoooWoWV
                 WWWWWWWV
                 WooWWWWV''')
INKPOT = rows('''.ll.
                 lJJl
                 lOOl''')
CANDLE = rows('''.*.
                 .+.
                 .-.
                 .w.
                 .V.
                 iIi''')
QUILL = rows('''..wW
                .wW.
                .w..
                k...''')


class Ness(Post):
    """At a crate, by a candle end, four words into a letter home."""

    def doing(self, p, i):
        p.hand = (-.32 + (0, .14, .28, .42)[i], .62)
        p.off = (.8, .7)
        p.head = (0, 1)

    def thing(self, p):
        self.paste(DESK, 0, 1)
        self.paste(CANDLE, 6, -8)
        self.paste(INKPOT, -6, -8, ring=0)
        if self.stage == IDLE:
            self.paste(LETTER, 0, -7, ring=0)
            self.paste(QUILL, self.hand[0] + 1, self.hand[1] - 1, ring=0)
        else:
            self.paste(LETTER, self.off[0] + 3, self.off[1] + (0 if self.stage == PRESENT else -1), ring=0)


GLOVE = {'a': C('copper', 4), 'b': C('copper', 3), 'c': C('copper', 2), 'd': C('copper', 1), 'e': C('flame', 3), 'f': C('flame', 2)}
MITT = rows('''..a..a.....
               .ab.ab.a...
               .ab.ab.ab..
               .ab.ab.ab..
               .abbbbbbb.a
               .abbbbbbbab
               .abbbbbbbbc
               .bbbbbbbbc.
               ..bbbbbcc..
               ..cbbbcd...
               .eeeeeef...
               .efffffff..
               .abbbbbcd..'''.replace('efffffff', 'cccccccd'))


class Orrin(Post):
    """Two gloves, both for the same hand. He is still looking for the mistake."""
    key = Post.key
    fist = None

    def doing(self, p, i):
        p.hand, p.off = (-1.15, (.2, .2, .34, .34)[i]), (1.25, (.34, .34, .2, .2)[i])

    def thing(self, p):
        for x, y in (self.hand, self.off):
            part = self.new()
            px, py = self.px(x, y)
            low = 0 if self.stage == IDLE or (self.stage == PRESENT and (x, y) == tuple(self.hand)) else 1
            art = MITT[::-1] if low else MITT
            part.map(round(px) - 5, round(py) - (2 if low else 9), art, GLOVE)
            self.lay(part)


FIDDLE = {'a': C('hair', 2), 'b': C('umber', 2), 'c': C('umber', 1), 'd': C('hair', 0), 'k': INK, 'e': C('timber', 1), 'f': C('timber', 5), 'w': C('plaster', 4)}
VIOLIN = rows('''...aaaa...aaa.........
                 ..abbbba.abbbb........
                 .abbbbbbbbbbbbb.......
                 .abbkbbbbbkbbbbeeeeee.
                 .bbbbffbbbbbbbbeeeeeed
                 .bbbkbbbbbkbbbc.....dd
                 ..bbbbbc.bbbbc........
                 ...cccc...ccc.........''')


class Fitch(Post):
    """A fiddle with its strings taken off, and he plays it with his whole heart."""

    def doing(self, p, i):
        p.hand = (-.15 + (0, .3, .55, .25)[i], .02 + (0, -.05, -.1, -.05)[i])
        p.off = (1.7, .32)
        p.head = (-1, 1)

    def thing(self, p):
        part = self.new()
        if self.stage == IDLE:
            x, y = self.px(self.top[0] - 2, self.top[1] + 1)
            part.map(round(x) - 1, round(y) - 2, VIOLIN, FIDDLE)
            self.lay(part)
            h = self.hand
            self.limb([(h[0] - 8, h[1] + 7), (h[0] + 9, h[1] - 9)], 1, ('plaster', 4), 0)
            self.limb([(h[0] - 8, h[1] + 8), (h[0] + 9, h[1] - 8)], 1, ('timber', 2), 0)
            self.limb([(h[0], h[1]), (h[0], h[1])], 2, ('wraith', 4), 0)
        else:
            turned = [''.join(c) for c in zip(*[r.ljust(22, '.') for r in VIOLIN])]
            x, y = self.px(self.off[0] + (6 if self.stage == BARE else 2), self.off[1] - 2)
            part.map(round(x) - 3, round(y) - 6, turned[::-1], FIDDLE)
            self.lay(part)


STRAP = {'r': C('red', 2), 'R': C('red', 3), 'x': C('red', 1), 'y': C('flame', 3), 'q': C('flame', 1)}
COLLAR = rows('''..rRRr..
                 .r....r.
                 r......x
                 xr....rx
                 .xrrrrx.
                 ...yq...''')


class Tully(Post):
    """A lead pulled tight, and nothing whatever at the other end."""

    def doing(self, p, i):
        p.off = (.95 + (0, .1, .16, .04)[i], .3)
        p.chest = ((1, 1, 2, 1)[i], 0)

    def thing(self, p):
        if self.stage == IDLE:
            pull = (0, 1, 2, 0)[p.i]
            end = (17 + pull, -7 - (p.i % 2))
            self.limb([self.off, ((self.off[0] + end[0]) / 2, (self.off[1] + end[1]) / 2 + (2 - pull) * .6), (end[0] - 3, end[1])], 2, ('red', 3), 0)
            part = self.new()
            x, y = self.px(*end)
            part.map(round(x) - 3, round(y) - 2, COLLAR, STRAP)
            self.lay(part)
        else:
            self.limb([self.off, (self.off[0] + 1, self.off[1] + 7), (self.off[0] + 2, self.off[1] + 9)], 2, ('red', 3), 0)
            part = self.new()
            x, y = self.px(self.off[0] + 2, self.off[1] + 11)
            part.map(round(x) - 3, round(y) - 2, COLLAR, STRAP)
            self.lay(part)


MEN = {'dunn': Dunn, 'cobb': Cobb, 'hask': Hask, 'ness': Ness, 'orrin': Orrin, 'fitch': Fitch, 'tully': Tully}


# ---- what each leaves, tidy
def still(w, h, *maps):
    """Things laid on one another, their feet on the ground line."""
    c = Cel(w, h)
    for x, y, art, key in maps:
        c.map(x, y, art, key)
    c.outline()
    return c


def left_dunn():
    c = Cel(18, 20)
    art, _ = tilted(PEG, -14)
    c.map(1, 19 - len(art), [r for r in art], KEY)
    c.outline()
    return c


def left_ness():
    key = dict(KEY)
    c = Cel(21, 22)
    c.map(2, 12, DESK, key)
    c.map(3, 9, INKPOT, key)
    c.map(8, 10, ['....wWW.', 'k.wwWW..', '.kkw....'], key)
    c.outline()
    return c


def left_orrin():
    c = Cel(26, 15)
    flat = [''.join(r) for r in zip(*MITT)]
    c.map(2, 1, [r[::-1] for r in flat][:9], GLOVE)
    c.map(8, 3, [r[::-1] for r in flat][:7], GLOVE)
    c.outline()
    return c


def left_tully():
    c = Cel(22, 13)
    m = ellipse(13, 22, 9, 7, 7, 4) & ~ellipse(13, 22, 9, 7, 4.6, 2.2)
    c.fill(m, 'red', np.where(~move(m, 0, 1), 3, 2))
    m = ellipse(13, 22, 9, 6, 4, 2.4) & ~ellipse(13, 22, 9, 6, 2, 1)
    c.fill(m, 'red', np.where(~move(m, 0, 1), 4, 1))
    c.map(12, 5, COLLAR, STRAP)
    c.outline()
    return c


def cobbs_left():
    return still(17, 16, (2, 2, CLEAN_POT, COPPER))


def hasks_left():
    big = rows('''..4443..
                  .443322.
                  .433222.
                  33332221
                  .111110.''')
    return still(12, 8, (2, 1, big, dict(KEY, **{str(t): C('wraith', t) for t in range(5)})))


def fitchs_left():
    return still(26, 12, (2, 2, VIOLIN, FIDDLE))


LEFT = {'dunn': left_dunn, 'cobb': cobbs_left, 'hask': hasks_left, 'ness': left_ness, 'orrin': left_orrin, 'fitch': fitchs_left, 'tully': left_tully}


# ---- the way down
def portcullis(w, h, round_=0):
    """Iron over a stair's mouth, `w` wide and `h` high, its head `round_` under an arch: flat bars riveted where they cross, spikes let into
    the sill, rust where the damp sits."""
    c = Cel(w + 4, h + 4)
    up, over = range(2, w + 1, 4), range(5, h - 4, 6)
    for x in up:
        c.rect(x, 2, x, h - 1, C('stone', 3)); c.rect(x + 1, 2, x + 1, h - 1, C('stone', 1))
        c.dot(x, h, C('stone', 4)); c.dot(x + 1, h, C('stone', 2)); c.dot(x, h + 1, C('stone', 2))
    for y in over:
        c.rect(2, y, w + 1, y, C('stone', 3)); c.rect(2, y + 1, w + 1, y + 1, C('stone', 0))
        for x in up:
            c.dot(x, y, C('stone', 5)); c.dot(x + 1, y + 1, C('stone', 1))
    for k in range(w * h // 40):
        x, y = 2 + (k * 7) % w, 3 + (k * 11) % (h - 4)
        if c.a[y, x]:
            c.dot(x, y, C('rust', 2))
    if round_:
        yy, xx = np.mgrid[0:c.h, 0:c.w]
        head = ellipse(c.h, c.w, w / 2 + 1.5, 2 + round_, w / 2, round_)
        c.c = np.where((yy < 2 + round_) & ~head, -1, c.c)
        rim = head & (yy < 2 + round_) & ~move(head, 0, 1)
        c.fill(rim, 'stone', 3)
    c.outline()
    return cropped([c], (w // 2 + 2, h + 2))


def lamp(lit):
    """A post's lamp, no bigger than a pear, on its hook."""
    c = Cel(9, 12)
    art = ['..l..', '..l..', '.JiJ.', 'JiiIJ', 'l+*+l' if lit else 'lOlOl', 'l***l' if lit else 'lllOl', 'l-*-l' if lit else 'lOlOl', '.JiJ.']
    c.map(2, 2, art, KEY)
    c.outline()
    return cropped([c], (4, 2))


def wick(i):
    """The light at a knight's feet, for one who has gone: a clay saucer, a finger of flame."""
    c = Cel(11, 15)
    c.map(2, 2, [['...*...', '..**...', '..*+*..', '..+++..', '..-+-..'], ['.......', '...*...', '..*+*..', '..+++..', '..-+-..'],
                 ['....*..', '...**..', '..*+*..', '..+++..', '..-+-..']][i], KEY)
    c.map(2, 7, ['...w...', '.uUVVu.', 'uUVVVUu', '.uuUUu.'], KEY)
    c.outline()
    return c


def cropped(cels, foot):
    """Frames cut to what any of them holds, with one empty pixel round it, and where their foot went."""
    held = np.any([c.a for c in cels], 0)
    ys, xs = np.nonzero(held.any(1))[0], np.nonzero(held.any(0))[0]
    x0, y0, x1, y1 = int(xs[0]) - 1, int(ys[0]) - 1, int(xs[-1]) + 2, max(int(ys[-1]) + 2, foot[1] + 1)
    out = []
    for c in cels:
        cut = Cel(x1 - x0, y1 - y0)
        cut.put(c, -x0, -y0)
        out.append(cut)
    return out, {'foot': [foot[0] - x0, foot[1] - y0]}


def pieces():
    got = {}
    for name, who in MEN.items():
        man = who()
        got[name] = cropped(man.frames(), (man.cell // 2, man.ground))
        thing = LEFT[name]()
        got[name + '_left'] = cropped([thing], (thing.w // 2, int(np.nonzero(thing.a.any(1))[0][-1])))
    got.update(portcullis_arch=portcullis(22, 36, 10), portcullis_well=portcullis(22, 27), lamp_out=lamp(False), lamp_lit=lamp(True),
               wick=cropped([wick(i) for i in range(3)], (5, 12)))
    return got


if __name__ == '__main__':
    pack('garrison', pieces())

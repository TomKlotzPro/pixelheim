"""Who keeps the sea cave's garden (garden.py): one of the smugglers, long dead, a straw hat on their skull and leeks to water.
A skeleton (foes_who.py) with a can where the sword was, seen from the front and the side; packed with dungeon_more.py's."""
from foes_who import *

CAN_KEY = {'l': C('silver', 3), 'm': C('silver', 2), 'n': C('silver', 1), 'o': C('silver', 0),
           '5': C('blackstraw', 5), '6': C('blackstraw', 4), '7': C('blackstraw', 3), '8': C('blackstraw', 2), 'q': C('oxblood', 3), 'Q': C('oxblood', 2)}
HANGS = '''...mnn...
           ..m...n..
           .lmmmmo.m
           .lmmnno.n
           .lmmnnomn
           .lmmnnon.
           .mmnnoo..'''
# From the front its spout comes at us, a stub before it.
SHOWS = '''..mnn..
           .m...n.
           .lmmno.
           llmmno.
           mllmno.
           .nmmno.
           .mmnoo.'''
TIPS = '''..mm.....
          .m..lm...
          .m.lmmn..
          ..nmmmno.
          ..lmmnnmo
          ...mnno.nm
          ....no...n'''
HAT = {FRONT: '''....5567....
                 ...555677...
                 ...qqqqQQ...
                 .5556666778.
                 555566667788
                 .8888888888.''',
       SIDE: '''...5567.....
                ..555677....
                ..qqqqQQ....
                5556666677..
                .55566667778
                ..888888888.'''}
DROP, GLINT = C('water', 4), C('water', 5)


class Gardener(Skeleton):
    key = {**Skeleton.key, **CAN_KEY, 'z': INK, 'Z': INK}  # no fire in the eyes: nobody's foe
    carry = {FRONT: (-1.05, .8, -70), SIDE: (.25, .8, -60), BACK: (1., .75, -70)}

    def held(self, x, y, turn, p):
        if p.anim == 'pour':
            self.paste(TIPS, x + 3, y + 5)
            self.mouth = (x + 8, y + 5)
        else:
            self.paste(SHOWS if self.f == FRONT else HANGS, x + (0 if self.f == FRONT else 1), y + 6)

    def second(self, x, y, turn, p):
        """The other hand is free."""

    def head(self, f, p, x, y):
        super().head(f, p, x, y)
        gap = {('idle', 2): 2, ('walk', 1): 2, ('walk', 4): 2}.get((p.anim, p.i), 1)
        sway = ([0, 1, 1, 0, -1, -1][p.i] if f != SIDE else [0, -1, 0][p.i % 3]) if p.anim == 'walk' else 0
        self.paste(HAT[f], x + sway, y - 6 - gap)

    def pour(self, f, p, i):
        """Bent to it, the can out ahead and tipped."""
        p.hip, p.chest, p.head = (0, 0), (2, 0), (1, 1)
        p.feet = ((-2, 0), (2, 0))
        p.hand, p.off = (1.15, .35 + (i % 2) * .05), (.7, .5)

    def fill(self, f, p, i):
        """Down on its heels, the can in the water."""
        p.hip, p.chest, p.head = (-1, 3), (3, 1), (1, 1)
        p.feet = ((-3, 0), (2, 0))
        p.hand, p.off = (1.2, 1.1 + i * .15), (.6, .8)

    def frame(self, f, anim, i):
        cel = super().frame(f, anim, i)
        if anim == 'pour':
            mx, my = self.px(*self.mouth)
            for s in range(4):  # what falls from the rose, each thread a beat behind the last
                for y in range(int(my) + 1 + (i * 2 + s * 3) % 5, self.ground, 5):
                    fell = y - my
                    x = int(mx + s * 1.4 - 1 + fell * .12)
                    cel.dot(x, y, GLINT if s % 2 else DROP)
                    if y + 1 < self.ground:
                        cel.dot(x, y + 1, DROP)
        return cel


def gardener():
    """Standing (4, from the front), walking (6), pouring (4), filling the can (2)."""
    who = Gardener()
    return [who.frame(f, anim, i) for f, anim, n in ((FRONT, 'idle', 4), (SIDE, 'walk', 6), (SIDE, 'pour', 4), (SIDE, 'fill', 2)) for i in range(n)], {'foot': [who.cell // 2, who.ground]}


if __name__ == '__main__':  # python gardener.py OUT.png: a look at them, on the turf
    from PIL import Image
    frames, _ = gardener()
    out = Image.new('RGBA', (48 * 8, 48 * 2), (86, 118, 74, 255))
    for i, cel in enumerate(frames):
        out.alpha_composite(cel.image(), (i % 8 * 48, i // 8 * 48))
    out.resize((out.width * 4, out.height * 4), Image.NEAREST).save(sys.argv[1])

"""The Five of the story, in stone, before the castle (royal.py packs them): each modelled in clay (clay.py), then cut in the crown's stone.
Tam with his ladle, Oskar behind his shield, Liane and the lantern, Morvax who paid, and Maren, who has asked for hers to come down."""
from clay import FAR, Clay, Joint, Skin
from things_shapes import *

FACES = np.pi / 2


def stone(base=1, steps=(-.42, -.02, .4, .84), **k):
    return Skin(S, base, steps, **k)


def folds(wide=3.4, much=.34, lean=0.):
    """Cloth cut in stone: a ridge in the light, a groove after it."""
    def grain(clay, lx, ly):
        f = np.mod((lx + 40 + lean * ly) / wide, 1)
        return np.where(f < .34, much * .6, np.where(f > .72, -much, 0))
    return grain


SKIN, CLOTH, HARD = stone(1, group='skin'), stone(1), stone(2, (-.2, .25, .7))
HEAD = {'k': C(S, 0), 'd': C(S, 1), 'm': C(S, 2), 's': C(S, 3), 'l': C(S, 4), 'h': C(S, 5)}


class Figure:
    """Somebody standing, facing us, a little turned. Its own measures: 0 the soles, 46 the top of the head; right is its own right hand."""

    def __init__(self, w=64, h=78, foot=(32, 70), turn=.0, above=.3):
        self.c = Clay(w, h, foot, FACES + turn, above)
        self.c.deep = .12

    def ball(self, p, size, skin=CLOTH, **turn):
        self.c.ball(Joint(p).to(0, 0, 0, **turn), size, skin)

    def limb(self, pts, r, skin=CLOTH, smooth=True):
        self.c.limb(pts, r, skin, smooth)

    def sheet(self, pts, skin=CLOTH):
        self.c.sheet(pts, skin)

    def legs(self, apart=3.4, thick=3.1, fore=(0, 0), knee=11, boots=4.4):
        for k, f in zip((1, -1), fore):
            skin = stone(1, group='leg%d' % k)
            self.limb(((0, 21, k * apart * .8), (f * .5 + .8, knee, k * apart), (f, 2, k * (apart + .4))), (thick + .6, thick - .2, thick - .7), skin)
            self.limb(((f - .5, 7.6, k * (apart + .2)), (f, 2.2, k * (apart + .4))), (thick + .2, thick - .1), HARD.like(group='boot%d' % k))
            self.limb(((f - .6, 1.6, k * (apart + .4)), (f + boots, 1.2, k * (apart + 1.2))), (2.3, 1.7), HARD.like(group='boot%d' % k))

    def hem(self, pts, wide, at, skin, sag=1.6):
        """Cloth down from `pts`' first, cut across `at` up from the ground as a hem is: a shallow bow, never a balloon. Before what it hides."""
        c = self.c
        self.limb(pts, wide, skin, False)
        x, y, _ = c.see((pts[-1][0], at, pts[-1][2]))
        u = np.clip((c.x - x) / (wide[-1] + .5), -1, 1)
        off = (c.part == len(c.skins) - 1) & (c.y > y + sag * np.sqrt(1 - u ** 2))
        c.part[off], c.z[off] = -1, FAR

    def robe(self, hem=1, top=23, wide=(5.6, 9.6), fore=0., deep=3.6, much=.34):
        self.hem(((0, top, 0), (.4 + fore * .4, (top + hem) / 2 + 2, 0), (fore, hem - 3, 0)), (wide[0], (wide[0] + wide[1]) / 2, wide[1]), hem, stone(1, grain=folds(deep, much), group='robe'))

    def cloak(self, pts, wide, hem, deep=4.2):
        self.hem(pts, wide, hem, stone(0, (-.2, .2, .7), grain=folds(deep, .42), group='cloak'))

    def arm(self, k, elbow, hand, sho=(0, 33.4, 7), thick=(3, 2.5, 2), skin=None, fist=2.1):
        skin = skin or stone(1, group='arm%d' % k)
        self.limb(((sho[0], sho[1], k * sho[2]), elbow, hand), thick, skin, False)
        if fist:
            self.c.ball(Joint(hand), (fist, fist, fist), SKIN.like(group='hand%d' % k))

    def head(self, rows, at=(1, 41.4, 0), size=(5, 5.6, 5), mid=None):
        self.limb(((0, 34, 0), (.6, 38, 0)), (2.7, 2.5), SKIN)
        self.c.ball(Joint(at), size, SKIN)
        self.c.face((at[0] + 5, at[1], at[2]), rows, HEAD, near=9, mid=mid)

    def done(self):
        cel = self.c.paint()
        cel.glow[:] = -1
        return cel


# ------------------------------------------------------------------ the five

def tam():
    """The cook: the ladle up like a sword, the pot under his arm, the apron he climbed in."""
    f = Figure(turn=-.2)
    f.robe(13, 26, (6.4, 7.8), deep=4)
    f.legs(3.9, 3.5, (1.5, 0))
    f.ball((0, 27, 0), (6.4, 8.6, 7.6), stone(1, group='coat'))
    f.ball((1.6, 24, 0), (6.4, 6, 7.8), stone(1, group='coat'))
    f.limb(((0, 34, -5.8), (0, 34.6, 0), (0, 34, 5.8)), (3.3, 3.8, 3.3), stone(1, group='coat'))
    f.sheet(((6.6, 32, 3), (6.6, 32, -3), (9, 25, -4.6), (8.8, 12, -5), (9, 11, 0), (8.8, 12, 5), (9, 25, 4.6)), stone(3, (.2, .72), grain=folds(4.6, .3)))
    f.limb(((7.4, 25.4, 7), (9.4, 24.8, 0), (7.4, 25.4, -7)), (.8, .9, .8), stone(1, (.4, .9)))
    f.arm(1, (3, 32, 13.4), (4.4, 39.6, 12.8), thick=(3.2, 2.7, 2.1))
    f.limb(((4.4, 34, 13.4), (4.8, 50, 11.6)), (.9, .9), HARD.like(group='ladle'))
    f.ball((6.4, 52, 11), (3.2, 2.5, 3.4), HARD.like(group='ladle'))
    f.ball((5, 22.6, -11), (5, 5, 5), stone(1, (-.3, .1, .5, .9), group='pot'))
    f.limb(((5, 26.8, -15.6), (8, 27.4, -11), (5, 26.8, -6.6)), (.9, 1, .9), HARD)
    f.arm(-1, (-1, 27, -12.4), (8.8, 23, -13.4), thick=(3.2, 2.7, 2.1))
    f.head("""
...msmlmd..
.mlsmlmsmd.
mlmsmsmdsmd
smlmmlmsmdd
msmhhhlmmsd
dmlhhhllsmd
.lmmhmmssd.
.lhdhhdssm.
.lhhslhssm.
.mlmmmmsmd.
.dmslssmdd.
..dmsmmdd..
...ddmdd...""".split(), (1, 41, 0), (4.8, 5.2, 4.8), (5, 7))
    return f.done()


def oskar(armed=True):
    """He complained all the way up, and stood at the front of it: legs apart, the shield on the ground before him, the pick on his shoulder."""
    f = Figure(turn=.2)
    f.robe(11, 25, (7, 8.8), deep=4)
    f.legs(5.4, 3.9, (0, 1), boots=4.6)
    f.ball((0, 28.6, 0), (6.4, 8.6, 8.8), stone(1, group='mail'))
    f.limb(((0, 34, -7.8), (0, 35.2, 0), (0, 34, 7.8)), (4.3, 4.3, 4.3), stone(1, group='mail'))
    f.limb(((6, 22.4, 7), (7.8, 21.6, 0), (6, 22.4, -7)), (1.1, 1.3, 1.1), stone(1, (.3, .8)))
    if armed:
        f.limb(((7, 22, 8.6), (-2, 48, 12.6)), (1, 1), HARD.like(group='haft'))
        f.limb(((-2, 45, 5.4), (-2.4, 48.4, 12.4), (-2, 44.4, 19.6)), (.7, 1.9, .7), HARD.like(group='pick'))
    f.arm(1, (1.6, 26, 14), (7.4, 25.8, 9.2), (0, 34, 9), (3.8, 3.1, 2.4), fist=2.5)
    if armed:
        f.ball((10.4, 13, -7.4), (2.4, 11.6, 9.8), stone(1, (-.5, 0, .5, .86), group='shield'), yaw=-.1)
    f.arm(-1, (2, 26.6, -14), (9.4, 24, -8.6), (0, 34, -9), (3.8, 3.1, 2.4), fist=2.5)
    f.head("""
...lhhls...
..lhhlssm..
.lhhllssmd.
.lhhllssmd.
hhhhhhlllsm
.dmmhlmmdd.
.sdshldsmd.
.ssshhssmd.
.mlssssmmd.
.lhmllmsmd.
.lhlsslsmd.
..lhslsmd..
..slhsmd...
...sls.....""".split(), (1, 41.4, 0), (4.8, 5.4, 4.8), (5, 6))
    c = f.done()
    if not armed:
        return c
    x, y, _ = f.c.see((13, 13, -8.2))                       # what a siege did to its face: the rim, the boss, the dents
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    d = np.hypot((xx - round(x)) / 9.6, (yy - round(y)) / 11.4)
    on = (d < 1.02) & c.a & (c.c != INK)
    c.shade(on & (d > .7) & (d < .82), -1)
    ball(c, round(x), round(y), 3, 3, S, (5, 4, 2, 1))
    for dx, dy in ((-4, -5), (3, 5), (5, -3)):
        c.map(round(x) + dx, round(y) + dy, ['ds', '.h'], HEAD)
    return c


def liane():
    """The one who counted the stars: her lantern as high as she can hold it, the book shut on one finger."""
    f = Figure(turn=-.12)
    f.cloak(((-4, 34, 0), (-6, 18, 0), (-7, -2, 0)), (5.4, 8.6, 11.6), 2)
    f.robe(1, 25, (4.4, 8.4), deep=3.2)
    for k in (1, -1):
        f.limb(((6, 1.2, 2.6 * k), (9.4, .9, 3 * k)), (1.7, 1.3), HARD.like(group='toe%d' % k))
    f.ball((0, 28.8, 0), (4.4, 7.4, 5.6), stone(1, group='coat'))
    f.limb(((0, 34, -4.6), (0, 34.8, 0), (0, 34, 4.6)), (2.8, 3.1, 2.8), stone(1, group='coat'))
    f.limb(((4, 24.4, 4.4), (5.2, 23.8, 0), (4, 24.4, -4.4)), (.9, 1, .9), stone(1, (.4, .9)))
    f.arm(1, (2, 37, 13), (4, 46.4, 15.4), thick=(2.7, 2.3, 1.8), fist=1.9)
    f.arm(-1, (0, 26, -9.6), (7, 25.4, -3.4), thick=(2.7, 2.3, 1.8), fist=1.8)
    f.c.rock(Joint((7.6, 28, -4.4)).to(0, 0, 0, roll=.24), (1.5, 4.6, 3.6), HARD, 3, .96)
    f.head("""
.....mlm...
....mlsmd..
....dmmdd..
..mlslsmmd.
.mlslsmsmmd
mlsmhhhmsmd
msmhhhhlmmd
mslmmhmmsmd
dmlhdhhdsmd
.mlhhhhlsmd
.dslhslssd.
..mshmmsd..
...mslsd...
....ddd....""".split(), (1, 41, 0), (4.4, 5, 4.4), (5, 7))
    return f.done()


def morvax():
    """He paid: chin up, a plan of the city in one hand, and the other showing where it will go."""
    f = Figure(turn=.28)
    f.cloak(((-3.6, 34.4, -1.6), (-6, 20, -2.6), (-7, -1, -3.4)), (6, 8.4, 11), 2)
    f.robe(9, 25, (4.6, 7), deep=3)
    f.legs(3.2, 2.9, (4, 0))
    f.ball((0, 29, 0), (4.6, 7.8, 6.2), stone(1, group='coat'))
    f.limb(((0, 34.6, -5.4), (0, 35.4, 0), (0, 34.6, 5.4)), (3, 3.3, 3), stone(1, group='coat'))
    f.limb(((4, 24.4, 4.6), (5.4, 23.8, 0), (4, 24.4, -4.6)), (.9, 1.1, .9), stone(1, (.4, .9)))
    f.limb(((-2, 36, 6.6), (4, 34.6, 2.4), (4.6, 31, -4.8)), (1.9, 1.8, 1.9), HARD.like(group='collar'))
    f.arm(1, (4, 33.4, 13.6), (7, 36.8, 20.4), thick=(2.8, 2.3, 1.8), fist=2)
    f.limb(((7, 36.8, 20.4), (8, 38, 24.6)), (1.1, .7), SKIN)
    f.arm(-1, (-1.6, 25, -10.6), (6, 22.4, -7.6), thick=(2.8, 2.3, 1.8), fist=2)
    f.limb(((7, 15.4, -11), (6.6, 29.6, -5)), (1.7, 1.7), HARD.like(group='plan'))
    f.head("""
...mlmlm...
..mlslsmmd.
.msmmsmsmdd
.mlhhhlmsmd
.lhhhhhlsmd
.lmmhhmmsmd
.lhdhhdssm.
.lhhshlssm.
.slhslssmd.
..mmddmmm..
..mdlsdmd..
...msmmd...
....md.....""".split(), (1.4, 42.4, 0), (4.4, 5.2, 4.4), (5, 7))
    return f.done()


def maren():
    """The youngest, and the one who came home: arms folded, looking down at whoever reads the plinth."""
    f = Figure(turn=.0)
    f.cloak(((-3.6, 34.4, 0), (-5, 24, 0), (-6, 8, 0)), (5.8, 8, 10), 11)
    f.robe(9, 25, (4.4, 7.2), deep=3)
    f.legs(3, 2.8, (0, 2))
    f.ball((0, 28.6, 0), (4.4, 7.4, 5.8), stone(1, group='coat'))
    f.limb(((-1, 34, -5), (-1, 34.6, 0), (-1, 34, 5)), (2.9, 3.1, 2.9), stone(1, group='coat'))
    f.limb(((4, 24.4, 4.4), (5.2, 23.8, 0), (4, 24.4, -4.4)), (.9, 1.1, .9), stone(1, (.4, .9)))
    f.arm(-1, (2.4, 27.4, -9.4), (7.4, 28.2, 2.6), thick=(2.8, 2.4, 1.9), fist=1.8)
    f.arm(1, (2.4, 27.2, 9.4), (8.6, 30.2, -2.8), thick=(2.8, 2.4, 1.9), fist=1.8)
    f.head("""
...mlslm...
..mlsmlsmd.
.mlsmsmlsmd
mlsmhhhmmsd
mlmhhhhlmsd
msmmhhmmsmd
mldhdhhdsmd
mslhhhhlsmd
msmhhslssmd
mlmsmmssmmd
msddmssddsd
mlm.dd..msd
.md......d.""".split(), (1.6, 40.8, 0), (4.4, 5, 4.4), (5, 7))
    return f.done()


FIVE = {'tam': tam, 'oskar': oskar, 'liane': liane, 'morvax': morvax, 'maren': maren}

if __name__ == '__main__':  # python royal_five.py OUT.png: the five, large, on grass
    import sys
    out, x = Image.new('RGBA', (5 * 56 + 8, 84), (132, 185, 75, 255)), 0
    for draw in FIVE.values():
        im = draw().image()
        out.alpha_composite(im, (x, 3)); x += 56
    big(out.convert('RGB'), 5).save(sys.argv[1])

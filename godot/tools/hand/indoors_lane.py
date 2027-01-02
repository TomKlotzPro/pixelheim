"""Inside the lane's four houses (assets/data/homes_lane.json): each room's shell and what only that room has.
A sailor's house rigged as a ship, a meadow's underside, a weaver's hive, a joiner's workshop.

python -B indoors_lane.py: draws them all again from nothing: indoors_lane.png, _lit.png and .json."""
import rooms
from furniture import *
from masonry import grid_of, rubble as from_masonry
from rooms import boards, flags, plate, skirting

TWINE = {q: C('hide', int(q)) for q in '12345'}
WHITE = {'5': C('pallor', 5), '4': C('pallor', 4), '3': C('pallor', 3), '2': C('pallor', 2), 'k': INK}


def rope(c, pts, thick=2, t=4):
    """A laid rope through `pts`: lit above, dark under, its strands every third pixel."""
    k = 0
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        n = int(max(abs(x1 - x0), abs(y1 - y0), 1))
        for i in range(n + (pts[-1] == (x1, y1))):
            x, y = round(x0 + (x1 - x0) * i / n), round(y0 + (y1 - y0) * i / n)
            flat = abs(x1 - x0) >= abs(y1 - y0)
            for j in range(thick):
                c.dot(x + (0 if flat else j), y + (j if flat else 0), C('hide', t - j * 2 // max(1, thick - 1) - (k % 3 == 2)))
            k += 1


# ---- Pip's: his grandfather built it as he would have built a ship


RIBS = ((38, 1), (100, 1), (168, -1), (214, -1), (249, -1))                  # where the frames stand (px from the wall's left end), and which way each leans in


def hull_wall(c):
    """White lead on the strakes, blue under the rail, and the frames of a ship nobody ever launched; a hand rope, for the swell."""
    g = rng(11)
    yy, xx = grid_of(c)
    for y, h in ((5, 5), (10, 5), (15, 5)):
        x = -int(g.integers(0, 60))
        while x < c.w:
            n = int(g.integers(70, 130))
            c.rect(x, y, x + n - 1, y + h - 1, C('pallor', 4)); c.rect(x, y + h - 1, x + n - 1, y + h - 1, C('pallor', 2)); c.rect(x, y, x + n - 1, y, C('pallor', 5 if g.random() < .6 else 4))
            c.rect(x + n - 1, y, x + n - 1, y + h - 1, C('pallor', 2)); c.dot(x + n - 3, y + 2, C('pallor', 2)); c.dot(x + 1, y + 2, C('pallor', 2))
            rooms.strokes(c, x + 2, y + 1, x + n - 4, y + h - 2, int(g.integers(9999)), 130, (8, 20), .5)
            x += n
    c.shade((yy > 4) & (yy < 7 + (noise(32, c.w, 19, 5) > .5)), -1)
    rooms.dado(c, 23, 29, 23, 'woad', 1, (7, 11))
    c.shade((yy > 27) & (yy < 30) & (noise(32, c.w, 14, 8, 3) > .62), 1)      # where boots have kicked it
    c.rect(0, 20, c.w - 1, 20, C('oak', 4)); c.rect(0, 21, c.w - 1, 21, C('oak', 3)); c.rect(0, 22, c.w - 1, 22, C('oak', 0))
    skirting(c, 'oak', 2); plate(c, 4, 'oak', 2)
    posts = [-6, *(x for x, _ in RIBS), c.w + 4]
    for a, b in zip(posts, posts[1:]):                                        # the rope hangs from frame to frame
        n = b - a
        for x in range(max(0, a + 5), min(c.w, b)):
            u = (x - a - 2) / n
            y = 23 + int(round(min(3.4, n / 16) * 4 * u * (1 - u)))
            c.dot(x, y, C('hide', 5 if x % 4 < 3 else 3)); c.dot(x, y + 1, C('hide', 3 if x % 4 < 2 else 2)); nudge(c, x, y + 2, -1)
    for x, way in RIBS:
        lean = np.where(yy < 17, np.round(12 * (np.clip(16 - yy, 0, 12) / 12.) ** 2.2), 0)
        m = (yy >= 4) & (yy <= 30) & (xx >= x - (lean if way < 0 else 0)) & (xx <= x + 4 + (lean if way > 0 else 0))
        c.fill(grow(m) & ~m & (yy > 4) & (yy < 31), 'cinder', 2)
        c.fill(m, 'oak', 3); c.fill(m & ~move(m, 1, 0), 'oak', 4); c.fill(m & ~move(m, -1, 0), 'oak', 1); c.fill(m & (way > 0) & (yy < 16) & ~move(m, -1, -1), 'oak', 1)
        for y in (6, 11, 19, 27):
            c.dot(x + 2 + way * (4 if y == 6 else 1 if y == 11 else 0), y, C(IRON, 1)); c.dot(x + 2 + way * (4 if y == 6 else 1 if y == 11 else 0), y - 1, C(IRON, 4))


def deck(c, worn):
    """Scrubbed every Saturday, wind or no wind: pale planks, pitch in the seams, a dark margin all round, and pegs where two lengths meet."""
    boards(c, 47, [('drift', 3), ('drift', 3), ('drift', 3), ('drift', 3), ('oak', 4)], (7, 8), (80, 150), worn, .04)
    g = rng(13)
    for y in range(6, c.h, 7):
        x = 0
        while x < c.w:
            n = int(g.integers(26, 90)); c.rect(x, y, min(c.w - 1, x + n), y, C('drift', 1)); x += n + int(g.integers(2, 6))
    for w, t in ((9, 2),):
        yy, xx = grid_of(c)
        edge = np.minimum(np.minimum(xx, c.w - 1 - xx), np.minimum(yy, c.h - 1 - yy))
        c.fill(edge < w, 'oak', t); c.fill(edge == w - 1, 'oak', 0); c.fill(edge == 0, 'oak', 1); c.fill((edge == w - 2) & (noise(c.h, c.w, 21, 3) > .42), 'oak', 3)
        c.fill((edge < w - 1) & (np.abs(np.minimum(xx, c.w - 1 - xx) - np.minimum(yy, c.h - 1 - yy)) < 1), 'oak', 1)
        for x in range(30, c.w - 20, 47):
            for y in (4, c.h - 5):
                c.dot(x, y, C('oak', 0)); c.dot(x, y - 1, C('oak', 3))


def bed_wardrobe(asleep=False):
    """The wardrobe on the green: a green wardrobe, a bunk on it, and a ladder of rope that is always up when it is time to wash."""
    c, yy, xx, cx, y1 = piece(2, 2, 30, 1)
    f = y1 - 28                                                               # the first row of its face
    c.rect(2, 9, 33, f + 1, C('pine', 1)); c.rect(3, 10, 32, f, C('pine', 2)); c.rect(22, 10, 32, 11, C('pine', 1))   # its top, looked down on
    # the bunk: a rail lashed at each corner, a pillow, a flag for a blanket
    slats(c, 3, 4, 20, 9, 47, 'drift', 3, (4, 6)); c.rect(2, 2, 21, 4, C('drift', 4)); c.rect(2, 2, 21, 2, C('drift', 5)); c.rect(2, 4, 21, 4, C('drift', 1))
    pillow(c, 4, 9, 19, 15)
    blanket(c, 3, 17, 20, f - 1, 'madder', 2, 11, 2)
    c.fill((xx >= 3) & (xx <= 20) & (yy >= 22) & (yy <= 26), 'pallor', np.where(xx > 17, 3, np.where((xx > 8) & (xx < 11), 3, 4)))
    c.rect(3, 16, 20, 17, C('pallor', 4)); c.rect(3, 18, 20, 18, C('pallor', 2)); c.rect(3, 16, 11, 16, C('pallor', 5))
    for x in (2, 20):
        leg(c, x, 1, f + 1, 2, 'drift', 4); c.rect(x, 5, x + 1, 6, C('hide', 4)); c.rect(x, 7, x + 1, 7, C('hide', 2))
    # what he keeps up there: a lantern, a biscuit tin, a feather in a jar
    lay(c, lambda n: (n.rect(24, 24, 31, 29, C('tar', 2)), n.rect(24, 24, 31, 24, C('tar', 4)), n.rect(24, 26, 31, 26, C('gilt', 2)), n.rect(31, 25, 31, 29, C('tar', 1))), line=('pine', 0))
    lay(c, lambda n: n.map(26, 12, ['...5.', '..54.', '.54..', '.44..', '.4...', 'yzzx.', 'yzxx.', 'yyxx.', '.xx..'], {**K, '5': C('pallor', 5), '4': C('pallor', 3)}), line=('pine', 0))
    # its face
    c.rect(2, f, 33, y1 - 1, C('pine', 2)); c.rect(1, f - 1, 34, f + 1, C('pine', 3)); c.rect(1, f - 1, 34, f - 1, C('pine', 4)); c.rect(1, f + 1, 34, f + 1, C('pine', 1)); c.rect(2, f + 2, 33, f + 2, C('pine', 0))
    c.rect(2, f + 2, 2, y1 - 1, C('pine', 3)); c.rect(33, f + 2, 33, y1 - 1, C('pine', 1)); worn(c, 1, 34, f - 1, 5, 7)
    for a, b in ((4, 16), (19, 31)):
        c.rect(a, f + 4, b, y1 - 4, C('pine', 2)); c.rect(a, f + 4, b, f + 4, C('pine', 3)); c.rect(a, f + 4, a, y1 - 4, C('pine', 3)); c.rect(b, f + 5, b, y1 - 4, C('pine', 0)); c.rect(a, y1 - 4, b, y1 - 4, C('pine', 0))
        for y, z in ((f + 7, f + 12), (f + 15, y1 - 7)):
            panel(c, a + 2, y, b - 2, z, 'pine', 2)
    c.rect(17, f + 4, 18, y1 - 4, C('pine', 1)); c.rect(17, f + 4, 17, y1 - 4, C('ink', 0))
    c.map(14, f + 13, ['98', '87'], K); c.map(20, f + 13, ['98', '87'], K)
    for x, y, n in ((8, y1 - 5, 3), (13, f + 5, 2), (26, y1 - 4, 4), (4, f + 9, 1)):      # ten winters of him: the wood shows
        c.rect(x, y, x + n, y, C('oak', 3))
    chalk = ['.33......', '3k3......', '.3.......', '.3...33..', '.333333..', '..3333...', '...3.3...']   # what he is saving up to fight
    c.map(6, f + 15, [r[:9] for r in chalk], {'3': C('pine', 5), 'k': C('pine', 1)})
    lay(c, lambda n: (n.rect(11, f + 3, 14, f + 9, C('woad', 2)), n.rect(11, f + 5, 14, f + 5, C('pallor', 4)), n.rect(11, f + 8, 14, f + 9, C('pallor', 4)), n.rect(14, f + 3, 14, f + 9, C('woad', 1))), line=('pine', 0))   # a shirt that did not want to go in
    c.rect(2, y1 - 2, 33, y1, C('pine', 1)); c.rect(2, y1 - 2, 33, y1 - 2, C('pine', 3)); c.rect(2, y1, 33, y1, C('pine', 0)); c.rect(7, y1 - 1, 28, y1, C('ink', 0))
    # the ladder
    for x in (22, 30):
        for y in range(f - 3, y1 - 1):
            c.dot(x + (y % 9 == 4), y, C('hide', 5 - (y % 3 == 2) - (x > 25))); c.dot(x + 1 + (y % 9 == 4), y, C('hide', 2))
    for k, y in enumerate(range(f + 3, y1 - 2, 6)):
        c.rect(21, y, 32, y, C('drift', 5)); c.rect(21, y + 1, 32, y + 1, C('drift', 3)); c.rect(21, y + 2, 32, y + 2, C('pine', 0)); c.dot(32, y, C('drift', 3))
    return stand(c, 2, 2)


def covers_wardrobe():
    cels, facts = bedclothes(bed_wardrobe, 5, 21, 19, 33, ('pallor', 4))
    return cels, dict(facts, chin=[13, 19], inside=[5, 21, 33])


DOVES = {  # in a hole, seen from before, looking left or right, asleep; and walking
    'left': ['..55...', '.5k54..', '95554..', '.55543.', '5554433', '5544333'], 'right': ['...55..', '..45k5.', '..45559', '.34555.', '3344555', '3334455'],
    'down': ['.......', '..554..', '.55544.', '9554443', '5555433', '5544333'], 'nest': ['.......', '...55..', '..5554.', '.k55543', '9554433', '5544333'],
}
BIRD = {**WHITE, '9': C('amber', 2)}


def pigeonholes(frame):
    """The post's: letters to the left, doves to the right. Nobody has told the doves."""
    c = Cel(50, 34)
    c.rect(2, 6, 47, 30, C('oak', 3)); c.rect(2, 6, 2, 30, C('oak', 4)); c.rect(47, 7, 47, 30, C('oak', 1)); c.rect(2, 30, 47, 30, C('oak', 0))
    c.rect(1, 4, 48, 6, C('oak', 4)); c.rect(1, 4, 48, 4, C('oak', 5)); c.rect(1, 6, 48, 6, C('oak', 1)); worn(c, 1, 48, 4, 7)
    who = {(3, 0): ('left', 'left', 'down', 'left'), (4, 1): ('nest', 'nest', 'nest', 'left'), (2, 2): ('right', 'right', 'right', 'left'), (3, 2): ('left', 'nest', 'nest', 'nest'), (1, 0): ('right', 'left', 'right', 'right')}
    g = rng(17)
    for j in range(3):
        for i in range(5):
            x, y = 4 + i * 9, 8 + j * 7
            c.rect(x, y, x + 6, y + 5, C('cocoa', 0)); c.rect(x, y, x + 6, y, C('ink', 0)); c.rect(x + 6, y, x + 6, y + 5, C('cocoa', 1)); c.rect(x - 1, y + 6, x + 7, y + 6, C('oak', 4)); c.rect(x + 7, y - 1, x + 7, y + 6, C('oak', 2))
            if (i, j) in who:
                for k in range(3):
                    c.dot(x + 1 + int(g.integers(0, 5)), y + 5, C('straw', 2 + k % 2))
                c.map(x, y, DOVES[who[i, j][frame]], BIRD)
                c.dot(x - 1, y + 6, C('straw', 3)); c.dot(x + 5, y + 6, C('straw', 2))
            elif (i + j) % 2:                                                 # letters: a pile with a ribbon round it, or one with its seal up
                c.map(x, y + 1, [['.44443.', '4444443'][(i + j) % 4 > 1], '2222222', '444w443', '222w222', '444w443'], {'4': C('ivory', 4), '3': C('ivory', 3), '2': C('ivory', 1), 'w': C('madder', 2)})
            else:
                c.map(x, y + 1, ['4444443', '3444432', '4344323', '4433w22', '4444332'], {'4': C('ivory', 4), '3': C('ivory', 3), '2': C('ivory', 2), 'w': C('madder', 3)})
    return c


def helm(frame):
    """The wheel of a ship that is a house. He has the watch; the hill has not moved. One of the spokes is a wooden spoon: it is his third."""
    c, yy, xx, cx, y1 = piece(2, 1, 21)
    x, y = 17, 14
    c.rect(x - 7, y1 - 2, x + 7, y1, C('oak', 1)); c.rect(x - 7, y1 - 2, x + 7, y1 - 2, C('oak', 3)); c.rect(x - 7, y1, x + 7, y1, C('oak', 0))           # its post, bolted to the deck
    for i, t in enumerate((4, 3, 3, 2, 1, 0)):
        c.rect(x - 3 + i, 16, x - 3 + i, y1 - 3, C('oak', t))
    c.rect(x - 4, 27, x + 3, 29, C('hide', 3)); c.rect(x - 4, 27, x + 3, 27, C('hide', 5)); c.rect(x - 4, 28, x + 3, 28, C('hide', 2)); c.rect(x - 4, 30, x + 3, 30, C('oak', 0))
    wheel = Cel(c.w, c.h)
    for k in range(8):                                                        # the spokes, each with its handle past the rim
        a = np.radians(22.5 + 45 * k)
        dx, dy = np.cos(a), np.sin(a)
        for r in np.arange(2.5, 13.6, .4):
            q = 4 if r > 10.8 else 3
            wheel.dot(round(x + dx * r), round(y + dy * r), C('chestnut', q))
            if r > 11.4:
                wheel.dot(round(x + dx * r + abs(dy)), round(y + dy * r + abs(dx)), C('chestnut', 2))
    r = np.hypot(xx - x, yy - y)
    rim = (r >= 7.4) & (r < 10.3)
    side = (xx - x) + (yy - y)
    wheel.fill(rim, 'chestnut', np.where(side < -5, 4, np.where(side < 6, 3, 2))); wheel.fill(rim & (r >= 9.4) & (side > 0), 'chestnut', 1); wheel.fill(rim & (r < 8.3) & (side < 0), 'chestnut', 1)
    wheel.fill((r >= 8.5) & (r < 9.3) & (side < 3), 'gilt', np.where(side < -5, 3, 2))   # a band of brass let into it
    wheel.fill(r < 3.4, 'gilt', np.where(side < -1, 3, np.where(side < 2, 2, 1))); wheel.dot(x, y, C('gilt', 0)); wheel.dot(x - 1, y - 1, C('gilt', 4))
    a = np.radians(-67.5)                                                     # the king spoke, a knot on it: when that one is up, she goes straight
    for i in (11, 12):
        wheel.rect(round(x + np.cos(a) * i) - 1, round(y + np.sin(a) * i), round(x + np.cos(a) * i) + 1, round(y + np.sin(a) * i), C('madder', 3 if i == 12 else 2))
    ink(wheel)
    c.put(wheel, 0, 0)
    lay(c, lambda n: n.map(27, 18, ['4...', '.4..', '.543', '.443', '..32'], {'5': C('hide', 5), '4': C('hide', 4), '3': C('hide', 3), '2': C('hide', 2)}))   # the spoon
    return c


def porthole(lean):
    """Brass off a ship that no longer needed it; the horizon in it is not quite level, and neither is the other one's."""
    c = Cel(22, 34)
    yy, xx = np.mgrid[0:34, 0:22]
    x, y = 10.5, 12.5
    r = np.hypot(xx - x, yy - y)
    side = (xx - x) + (yy - y)
    c.fill(r < 9.2, 'oldgold', np.where(side < -7, 4, np.where(side < 5, 3, 2))); c.fill((r < 9.2) & (r > 8.2) & (side > 4), 'oldgold', 1); c.fill((r < 6.8), 'oldgold', np.where(side < 0, 1, 4))
    glass = r < 6
    hill = yy - y - 1.4 - (xx - x) * lean
    for m, day, night in ((glass, ('blue', 4), ('blue', 0)), (glass & (hill > -5), ('ice', 3), ('blue', 0)), (glass & (hill > -2), ('mist', 4), ('blue', 1)), (glass & (hill > 0), ('leaf', 4), ('leaf', 1)), (glass & (hill > 2), ('leaf', 3), ('leaf', 0))):
        c.fill(m, *day); c.glow = np.where(m, C(*night), c.glow)
    c.map(7, 8, ['..w', '.w.', 'w..'], rooms.GLASS_IN)
    c.dot(13, 9, C('blue', 4)); c.glow[9, 13] = C('ivory', 4)                 # a star, at night
    for a in range(6):
        c.dot(round(x + np.cos(np.radians(30 + a * 60)) * 7.7), round(y + np.sin(np.radians(30 + a * 60)) * 7.7), C('oldgold', 5 if a in (3, 4) else 0))
    c.rect(18, 11, 20, 14, C('oldgold', 3)); c.rect(18, 11, 20, 11, C('oldgold', 5)); c.rect(20, 12, 20, 14, C('oldgold', 1))   # its hinge
    cel, facts = hang(c, 1)
    return cel, dict(facts, panes=[8, 10, 10, 10])


def stove_galley(frame):
    """Out of the same ship: a brass rail so that nothing slides, a kettle tied to it, and soup. There is always one bowl more than there are people."""
    c, yy, xx, cx, y1 = piece(2, 1, 36)
    c.rect(1, y1 - 3, 32, y1, C('tile', 2)); c.rect(1, y1 - 3, 32, y1 - 3, C('tile', 4)); c.rect(1, y1, 32, y1, C('tile', 0))                                # it stands on tiles
    for x in range(6, 32, 6):
        c.rect(x, y1 - 3, x, y1, C('tile', 1))
    for i, t in enumerate((4, 3, 2, 2, 1, 0)):                                # the pipe, through the deckhead
        c.rect(23 + i, 1, 23 + i, 22, C(IRON, t))
    for y in (2, 13):
        c.rect(22, y, 29, y + 1, C(IRON, 3)); c.rect(22, y, 26, y, C(IRON, 4)); c.rect(22, y + 2, 29, y + 2, C(IRON, 0))
    c.map(20, 17, ['998', '.87'], K)                                          # the key of the damper
    body = (xx >= 4) & (xx <= 30) & (yy >= 25) & (yy <= y1 - 6)
    c.fill(body, IRON, 2); c.fill(body & (xx == 4), IRON, 4); c.fill(body & (xx == 5), IRON, 3); c.fill(body & (xx >= 29), IRON, 0); c.fill(body & (yy == y1 - 6), IRON, 0)
    for x in (5, 27):                                                         # four short legs
        c.map(x, y1 - 6, ['dcb.', '.dcb', '.cb.'], K)
    c.rect(2, 22, 32, 24, C(IRON, 3)); c.rect(2, 22, 32, 22, C(IRON, 4)); c.rect(2, 24, 32, 24, C(IRON, 0))
    door = (xx >= 7) & (xx <= 18) & (yy >= 28) & (yy <= 40)
    c.fill(grow(door), IRON, 0); c.fill(door, 'ink', 0)
    q = np.hypot((xx - 12.5) / 8, (yy - 41) / 11) + (noise(c.h, c.w, 3, 9) - .5) * .2
    for r, t in ((1.0, 0), (.8, 1), (.55, 2)):
        m = door & (q < r); c.fill(m, 'ember', t); c.glow = np.where(m, C('ember', t), c.glow)
    coals(c, 8, 17, 37, 40, frame, 5); fire(c, 12.5, 38, frame, .62)
    for x in (10, 15):                                                        # the bars before it
        c.rect(x, 28, x, 40, C(IRON, 1))
    c.rect(7, 34, 18, 34, C(IRON, 1))
    panel(c, 21, 28, 27, 34, IRON, 2); c.map(21, 35, ['.....', 'd9998'], K); panel(c, 21, 37, 27, 40, IRON, 2)
    c.map(22, 30, ['.d..d', 'dddd.', '.d..d'], K)                              # a fish cast in its door
    # what is on it, and the rail
    lay(c, lambda n: n.map(4, 12, KETTLE, {**K, 'e': C('copper', 5), 'd': C('copper', 4), 'c': C('copper', 3), 'b': C('copper', 2), 'a': C('copper', 1)}), line=(IRON, 0))
    lay(c, lambda n: n.map(16, 17, ['5444443', '3333321', '3222211', '.22211.'], {q: C('rust', int(q)) for q in '12345'}), line=(IRON, 0))
    c.rect(2, 19, 32, 19, C('gilt', 3)); c.rect(2, 20, 32, 20, C('gilt', 1))
    for x in (2, 12, 22, 32):
        c.rect(x, 18, x, 22, C('gilt', 2)); c.dot(x, 18, C('gilt', 4))
    c.rect(8, 21, 8, 21, C('hide', 4))
    return c


def table_roped(frame):
    """Tied down at its four feet, in case the hill rolls: a lip all round, supper for three, a plate over the bowl of whoever is late."""
    c, yy, xx, cx, y1 = piece(3, 2, 10, 3)
    x0, x1 = 5, 50
    for x in (x0 + 3, x1 - 6):
        leg(c, x, 28, y1 - 1, 4, 'oak', 2)
    c.rect(x0 + 4, 31, x1 - 4, 33, C('oak', 0)); c.rect(x0 + 6, y1 - 6, x1 - 6, y1 - 5, C('oak', 2)); c.rect(x0 + 6, y1 - 6, x1 - 6, y1 - 6, C('oak', 3))
    top(c, x0, 9, x1, 27, 31, 3, 'oak', 3, (14, 20))
    c.rect(x0, 9, x1, 10, C('oak', 4)); c.rect(x0, 11, x1, 11, C('oak', 2)); c.rect(x0, 9, x0 + 1, 27, C('oak', 4)); c.rect(x0 + 2, 12, x0 + 2, 26, C('oak', 2)); c.rect(x1 - 1, 9, x1, 27, C('oak', 2)); c.rect(x0, 27, x1, 27, C('oak', 5)); c.rect(x0, 26, x1, 26, C('oak', 4))
    for x, k in ((x0 + 1, -1), (x1 - 2, 1)):                                  # the ropes, their rings in the deck
        rope(c, [(x, 30), (x + k * 3, y1 - 3)], 2)
        c.map(x + k * 3 - 1, y1 - 3, ['.d.', 'c.b', '.b.'], K)
    bowl = ['.45554.', '4RrrrR3', '4433332', '.33322.', '..222..']
    for x, y in ((11, 14), (13, 20)):
        lay(c, lambda n: n.map(x, y, bowl, {**WHITE, 'R': C('rust', 3), 'r': C('rust', 4)}), line=('oak', 1))
    c.map(19, 16, ['ih', '.g', '.3', '.2'], K); c.map(21, 22, ['ih', '.g', '.2'], K)
    lay(c, lambda n: n.map(35, 15, ['..555..', '.54443.', '5444433', 'wwwwwww', '4433332', '.33322.', '..222..'], {**WHITE, 'w': C('woad', 2)}), line=('oak', 1))    # his, kept warm
    lay(c, lambda n: n.map(33, 22, LOAF, CRUST), line=('oak', 1)); c.map(44, 23, ['.4', '42'], CRUST)
    lay(c, lambda n: lantern(n, 24, 10, frame), line=('oak', 0)); c.rect(23, 20, 31, 20, C('oak', 1))
    return c, [27, 16]


def bed_hammock():
    """Slung from the wall to a stump of mast. He has never slept in a bed: the first one stood still, and he was sick."""
    c, yy, xx, cx, y1 = piece(1, 2, 14, 3)
    m0, m1 = 12, 40                                                           # its cloth, from row to row
    mid = 11.5
    c.map(10, 1, ['.dd.', 'd..b', '.cb.'], K)                                 # the ring
    for x in range(5, 19, 2):                                                 # the cords at its head
        c.line(11 + (x > 11), 4, x, m0 + 1, C('hide', 4 if x < 12 else 3))
    for i, t in enumerate((4, 3, 3, 2, 1)):                                   # the stump, and the turns round it
        c.rect(9 + i, 39, 9 + i, y1, C('oak', t))
    c.rect(8, y1 - 1, 14, y1, C('oak', 1)); c.rect(8, y1 - 1, 14, y1 - 1, C('oak', 3)); c.rect(9, 38, 13, 38, C('oak', 5))
    for x in range(6, 18, 2):
        c.line(x, m1 - 2, 11 + (x > 11), 44, C('hide', 4 if x < 12 else 3))
    c.rect(8, 43, 14, 44, C('hide', 4)); c.rect(8, 45, 14, 45, C('hide', 2)); c.rect(13, 43, 14, 44, C('hide', 3))
    u = (yy - (m0 + m1) / 2) / ((m1 - m0) / 2)
    half = 8.6 * (1 - .34 * np.abs(u) ** 3.2)
    cloth = (yy >= m0) & (yy <= m1) & (np.abs(xx - mid) <= half)
    f = (xx - mid) / half
    c.fill(cloth, 'canvas', np.where(f < -.74, 5, np.where(f < -.4, 3, np.where(f < .5, 4, np.where(f < .8, 3, 2)))))
    c.fill(cloth & (yy >= m1 - 1), 'canvas', 2)
    inside = cloth & (np.abs(f) < .74)
    c.fill(inside & (yy > 20) & (yy < 37), 'woad', np.where(f < -.42, 2, np.where(f > .36, 0, 1)))
    c.fill(inside & ((yy == 24) | (yy == 33)), 'pallor', np.where(f > .36, 2, 3)); c.fill(inside & (yy > 18) & (yy < 21), 'pallor', np.where(f > .4, 3, 4))
    pillow(c, 7, 13, 16, 17)
    for y in (16, 27, 35):                                                    # a patch of another sail
        c.dot(4, y, C('canvas', 2))
    return stand(c, 1, 2)


def covers_hammock():
    cels, facts = bedclothes(bed_hammock, 7, 18, 21, 37, ('pallor', 4))
    return cels, dict(facts, chin=[14, 21], inside=[7, 18, 37])


def cabin_door():
    """Varnished every spring. The captain sleeps in there. The captain is his mother."""
    c = Cel(26, 34)
    c.rect(2, 3, 23, 31, C('oak', 3)); c.rect(2, 3, 23, 3, C('oak', 5)); c.rect(2, 3, 2, 31, C('oak', 4)); c.rect(23, 4, 23, 31, C('oak', 1)); c.rect(4, 5, 21, 31, INK)
    c.rect(5, 6, 20, 27, C('chestnut', 2)); c.rect(5, 6, 5, 27, C('chestnut', 3)); c.rect(20, 6, 20, 27, C('chestnut', 1)); c.rect(5, 6, 20, 6, C('chestnut', 3))
    panel(c, 7, 19, 11, 26, 'chestnut', 2); panel(c, 14, 19, 18, 26, 'chestnut', 2)
    yy, xx = np.mgrid[0:34, 0:26]
    r, side = np.hypot(xx - 12.5, yy - 12), xx - 12.5 + yy - 12
    c.fill(r < 5, 'oldgold', np.where(side < -2, 4, np.where(side < 3, 3, 1))); m = r < 3.3; c.fill(m, 'canvas', np.where(yy < 11, 3, 4)); c.rect(12, 9, 12, 15, C('canvas', 2)); c.dot(10, 10, C('canvas', 5))   # its light, a curtain drawn behind it
    c.map(17, 18, ['998', '.87'], K)
    c.rect(3, 28, 22, 31, C('oak', 2)); c.rect(3, 28, 22, 28, C('oak', 4)); c.rect(3, 31, 22, 31, C('oak', 0)); c.rect(9, 28, 16, 28, C('oak', 5))   # a sill to step over, for the sea that might come in
    lay(c, lambda n: n.map(8, 1, ['...........', '..4.444.4..', '.434333434.', '..3.333.3..', '....222....'], {q: C('gilt', int(q) - 1) for q in '234'}), line=('oak', 0))
    return hang(c, 1)


def bin_flour():
    """Flour, to the brim, and the toe of one small boot."""
    c, yy, xx, cx, y1 = piece(1, 1, 7)
    drum(c, 8.5, 9, y1, 6, 1.2, (12, 13, y1 - 3), 'hide')
    mouth = ellipse(c.h, c.w, 8.5, 9, 6, 2.6)
    c.fill(mouth, 'hide', 1); c.fill(ellipse(c.h, c.w, 8.5, 8.4, 5.2, 2.2), 'ivory', 4); c.fill(ellipse(c.h, c.w, 7, 7.6, 3, 1.2), 'pallor', 5); c.fill(mouth & ~move(mouth, 0, -1), 'hide', 4)
    lay(c, lambda n: n.map(8, 2, ['..344.', '.34443', '.33333', '.22222', '..322.', '..33..'], {q: C('boot', int(q)) for q in '1234'}), line=('boot', 0))
    c.map(4, 11, ['4..', '.5.', '.4.', '.4.'], {'4': C('ivory', 3), '5': C('ivory', 4)}); c.rect(3, y1, 6, y1, C('ivory', 3)); c.dot(13, y1, C('ivory', 3))
    return stand(c, 1, 1)


def chest_sea():
    """All he brought ashore, and the ship he brought it from, in its bottle."""
    c, yy, xx, cx, y1 = piece(2, 1, 10)
    top(c, 3, 11, 30, 15, 9, 1, 'woad', 1); c.rect(3, 15, 30, 15, C('woad', 2)); c.rect(3, 11, 30, 11, C('woad', 0))
    c.rect(3, 17, 30, y1, C('woad', 1)); c.rect(3, 17, 30, 17, C('woad', 0)); c.rect(3, 18, 3, y1, C('woad', 2)); c.rect(29, 18, 30, y1, C('woad', 0)); c.rect(3, y1, 30, y1, C('woad', 0))
    for x, y, n in ((6, y1 - 1, 5), (22, y1 - 1, 4), (13, 15, 4), (27, 16, 2)):
        c.rect(x, y, x + n, y, C('oak', 3))
    c.map(11, 19, ['...4444....', '.44555544.4', '4545555544.', '.44455444.4', '...444.....'], {'4': C('ivory', 2), '5': C('ivory', 3)})   # a fish he painted on a quiet night
    for x in (5, 26):
        c.map(x, 20, ['3.3', '4.3', '.4.'], TWINE)
    glass = ellipse(c.h, c.w, 13, 6, 8, 4.4)
    g = Cel(c.w, c.h)
    g.fill(glass, 'tar', 4); g.fill(glass & (yy > 7), 'woad', 2); g.fill(glass & (yy == 7), 'woad', 3); g.rect(21, 5, 24, 7, C('tar', 4)); g.rect(21, 7, 24, 7, C('tar', 3)); g.rect(25, 5, 26, 7, C('hide', 3))
    g.map(8, 2, ['...5.5...', '..55.55..', '.555.555.', '2.2..2..2', '.2222222.'], {'5': C('pallor', 5), '2': C('oak', 1)}); g.map(6, 3, ['z', 'z'], K)
    ink(g); c.put(g, 0, 0)
    c.rect(8, 11, 9, 11, C('oak', 3)); c.rect(18, 11, 19, 11, C('oak', 3))
    return stand(c, 2, 1)


def rope_coil():
    """Forty fathoms, coiled with the sun, though there is nothing to moor."""
    c, yy, xx, cx, y1 = piece(1, 1, 0)
    lid = ellipse(c.h, c.w, 8.5, 8, 7.4, 5)
    for k in (3, 2, 1):
        c.fill(move(lid, 0, k), 'hide', 1 + (k == 2)); c.fill(move(lid, 0, k) & ((xx + k * 2) % 4 == 0), 'hide', 1)
    r = np.hypot((xx - 8.5) / 7.4, (yy - 8) / 5)
    for q in (1.05, .7, .4):
        c.fill(r < q, 'hide', 1); c.fill(r < q - .09, 'hide', np.where((xx + yy * 2) % 5 == 0, 3, 4)); c.fill((r < q - .09) & (r > q - .24) & (yy < 7), 'hide', 5)
    c.fill(r < .17, 'hide', 0)
    rope(c, [(14, 11), (16, 14)], 2)
    return stand(c, 1, 1)


def doves_deck(frame):
    """Two that came in by the ridge and are expected at supper."""
    c = Cel(34, 18)
    walk = [['.55......', 'k554.....', '95555554.', '.55555443', '..554433.', '...9.9...'], ['.........', '.........', '..555554.', '55555443.', 'k5554433.', '9..9.9...']]
    for x, y, flip, n in ((3, 3, False, (0, 0, 1, 1)), (21, 8, True, (1, 0, 0, 0))):
        lay(c, lambda k: k.map(x, y, walk[n[frame]], BIRD, flip))
    for x, y in ((14, 10), (17, 12), (12, 13)):
        c.dot(x, y, C('tan', 3)); c.dot(x + 1, y, C('tan', 2))
    return c


def rug_compass():
    """Sailcloth, five coats of paint, and the winds on it as he had them by heart. The red point is the helm's."""
    w, h = 80, 64
    c = Cel(w + 2, h + 2)
    yy, xx = grid_of(c)
    body = (xx >= 2) & (xx <= w - 1) & (yy >= 2) & (yy <= h - 1)
    ex, ey = np.minimum(xx - 2, w - 1 - xx), np.minimum(yy - 2, h - 1 - yy)
    edge, cx, cy = np.minimum(ex, ey), (w + 1) / 2, (h + 1) / 2
    c.fill(body, 'woad', 1); c.fill(body & (edge < 5), 'pallor', 3); c.fill(body & (edge == 0), 'pallor', 2); c.fill(body & (edge == 5), 'woad', 0); c.fill(body & (edge == 7), 'pallor', 2)
    along = np.where(ey < ex, xx, yy)
    c.fill(body & (edge >= 1) & (edge < 4) & ((along + edge) % 7 < 3), 'madder', 2)                                                       # a rope painted round it
    dx, dy = xx - cx, (yy - cy) * 1.0
    r = np.hypot(dx, dy)
    c.fill((r < 23.4) & (r > 21.6), 'pallor', 3); c.fill((r < 20.6) & (r > 19.7), 'pallor', 2)
    for k in range(32):
        a = np.radians(k * 11.25)
        for q in (24, 25) if k % 4 else (24, 25, 26):
            c.dot(round(cx + np.cos(a) * q), round(cy + np.sin(a) * q), C('pallor', 3))
    def point(turn, long, half, light, dark):
        a = np.radians(turn)
        u, v = dx * np.cos(a) + dy * np.sin(a), -dx * np.sin(a) + dy * np.cos(a)
        m = (u >= 0) & (u <= long) & (np.abs(v) <= half * np.where(u < half, u / half, 1 - (u - half) / (long - half)))
        c.fill(m & (v <= 0), *light); c.fill(m & (v > 0), *dark)
    for k in range(4):
        point(45 + k * 90, 20.5, 5, ('oldgold', 3), ('oldgold', 1))
    for k in range(4):
        point(k * 90, 21, 5, ('pallor', 5), ('woad', 2) if k != 3 else ('madder', 2))
    c.fill(r < 2.4, 'oldgold', 4); c.fill(r < 1.2, 'woad', 0)
    c.fill(body & (edge > 7) & (c.c == C('woad', 1)) & (noise(c.h, c.w, 17, 26, 8) > .6), 'woad', 2)   # paint gone where one stands to talk
    c.map(2, h - 3, ['1', '1'], {'1': C('woad', 0)})
    return c, {'foot': [c.w // 2, c.h - 1], 'cells': [5, 4], 'flat': True}


def window_stern():
    """The stern gallery: five lights under a carved arch, the hill behind them. It lies a little to port, as hills do."""
    c = Cel(66, 34)
    yy, xx = np.mgrid[0:34, 0:66]
    mid = 32.5
    arch = 9 + np.round(((xx - mid) / 27) ** 2 * 3.4)
    whole = (np.abs(xx - mid) <= 26) & (yy >= arch - 3) & (yy <= 22)
    c.fill(whole, 'oak', 3); c.fill(whole & ~move(whole, 0, 1), 'oak', 5); c.fill(whole & move(~whole, 0, 1) & (yy < 14), 'oak', 5); c.fill(whole & ~move(whole, -1, 0), 'oak', 1)
    glass = np.zeros((34, 66), bool)
    for k in range(5):
        x = 9 + k * 10
        glass |= (xx >= x) & (xx <= x + 7) & (yy >= arch) & (yy <= 20)
    c.fill(grow(glass) & ~glass & whole, 'oak', 1); c.fill(move(grow(glass) & ~glass, 1, 0) & ~glass & whole & (yy > arch), 'oak', 3)
    lie = yy - (xx - mid) * .035
    far = 15.4 - 2.2 * np.sin((xx - 6) / 13.)
    near = 18.2 + 1.6 * np.sin((xx + 9) / 10.)
    for m, day, night in ((glass, ('ice', 3), ('blue', 0)), (glass & (lie < 12), ('blue', 4), ('blue', 0)), (glass & (lie > far - .5), ('mist', 4), ('blue', 1)), (glass & (lie > far + .6), ('leaf', 4), ('blue', 1)), (glass & (lie > near), ('leaf', 3), ('ink', 2))):
        c.fill(m, *day); c.glow = np.where(m, C(*night), c.glow)
    for x, y, rows in ((22, 10, ['.www..', 'wwwwww']), (43, 11, ['.www', 'wwww'])):          # two clouds
        for j, row in enumerate(rows):
            for i, q in enumerate(row):
                if q == 'w' and glass[y + j, x + i]:
                    c.dot(x + i, y + j, C('mist', 5)); c.glow[y + j, x + i] = C('blue', 0)
    for x, y in ((11, 13), (24, 11), (34, 12), (46, 11), (52, 14)):            # and at night, stars; a window lit on the hill
        if glass[y, x]:
            c.glow[y, x] = C('ivory', 4)
    for y, x in ((17, 30), (17, 31)):
        c.glow[y, x] = C('amber', 3)
    c.map(29, 14, ['.uu.', 'uuuu', '.44.', '.44.'], {'u': C('rust', 2), '4': C('plaster', 4)})
    for x in (11, 32, 51):                                                    # the light on the panes
        for i in range(4):
            if glass[17 - i, x + i]:
                c.dot(x + i, 17 - i, C('mist', 5))
    lay(c, lambda n: [n.map(x, y, rows, {q: C('gilt', int(q) - 1) for q in '1234'}) for x, y, rows in ((25, 3, ['......444......', '...44434344....', '.4433222223344.', '433..3...3..332']), (5, 8, ['.44', '433', '32.', '3..']), (57, 8, ['44.', '334', '.23', '..3']))], line=('oak', 0))
    c.rect(5, 21, 60, 22, C('oak', 4)); c.rect(5, 21, 60, 21, C('oak', 5)); c.rect(5, 23, 60, 23, C('oak', 1)); worn(c, 5, 60, 21, 9)
    lay(c, lambda n: n.map(48, 17, ['.......44.', '....44433.', '.9443322..', '.832.t.t..', '....t...t.'], {**K, '4': C('gilt', 4), '3': C('gilt', 3), '2': C('gilt', 2), 't': C('oak', 2)}), line=('oak', 0))   # his glass, on its legs: he keeps an eye on the well
    lay(c, lambda n: n.map(9, 16, ['.p.R..', 'pR.pRp', '.LpLR.', 'ML.LLM', '.LMLM.', '.4433.', '.3322.', '..22..'], {'p': C('petal', 3), 'R': C('madder', 3), 'L': C('moss', 3), 'M': C('moss', 2), **{q: C('rust', int(q)) for q in '1234'}}), line=('oak', 0))
    return c, {'foot': [33, 33], 'cells': [4, 0], 'hung': True, 'panes': [9, 9, 48, 12]}


def table_chart(frame):
    """The lane as a chart, every puddle sounded. The pond is ringed in red."""
    c, yy, xx, cx, y1 = piece(2, 2, 8, 1)
    for x in (4, 28):
        leg(c, x, 27, y1, 4, 'oak', 2)
    c.rect(5, 29, 30, 32, C('oak', 0)); top(c, 2, 8, 33, 26, 37, 4, 'oak', 3, (12, 18))
    paper = (xx >= 5) & (xx <= 30) & (yy >= 10) & (yy <= 24)
    c.fill(move(paper, 1, 1), 'oak', 1); c.fill(paper, 'ivory', 4); c.fill(paper & ((xx == 30) | (yy == 24)), 'ivory', 2); c.fill(paper & (yy == 10), 'ivory', 3)
    c.map(4, 9, ['.32', '321', '21.'], {q: C('ivory', int(q)) for q in '123'}); c.map(29, 23, ['.23', '232', '32.'], {q: C('ivory', int(q)) for q in '123'})
    for x, y in ((8, 21), (10, 20), (12, 20), (14, 19), (16, 18), (18, 18), (20, 17), (22, 17), (24, 16), (26, 16)):       # the road, dotted like a course
        c.dot(x, y, C('madder', 2))
    for x, y, ramp in ((9, 16, 'woad'), (14, 13, 'moss'), (20, 12, 'rust'), (12, 23, 'straw'), (19, 21, 'rust')):
        c.map(x, y, ['.a.', 'aaa', '.b.'], {'a': C(ramp, 2), 'b': C('ivory', 2)})
    pond = ellipse(c.h, c.w, 25.5, 20.4, 3, 1.7)
    c.fill(grow(grow(pond)) & paper, 'madder', 3); c.fill(grow(pond) & paper, 'ivory', 4); c.fill(pond, 'woad', 3)
    lay(c, lambda n: n.map(6, 11, ['.44.', '4433', '3322', '.22.'], {q: C('boulder', int(q)) for q in '234'}), line=('oak', 1))    # a stone to hold it down
    lay(c, lambda n: n.map(15, 14, ['..4..', '..3..', '.4.3.', '.4.3.', '4...3', '4...2'], {q: C('gilt', int(q)) for q in '234'}), line=('ivory', 1))
    lay(c, lambda n: lantern(n, 28, 5, frame), line=('oak', 0))
    return c, [31, 11]


def pips():
    tables, charts = [table_roped(i) for i in range(4)], [table_chart(i) for i in range(4)]
    return {'bed_wardrobe': bed_wardrobe(), 'covers_wardrobe': covers_wardrobe(), 'pigeonholes': hang([pigeonholes(i) for i in range(4)], 3, fps=1), 'helm': stand(helm(0), 2, 1),
            'porthole': porthole(.16), 'porthole_2': porthole(-.13), 'stove_galley': stand([stove_galley(i) for i in range(4)], 2, 1, flame=[12, 34], burns='hearth', steam=[13, 12]),
            'table_roped': stand([c for c, _ in tables], 3, 2, flame=tables[0][1]), 'table_chart': stand([c for c, _ in charts], 2, 2, flame=charts[0][1]), 'window_stern': window_stern(), 'bed_hammock': bed_hammock(), 'covers_hammock': covers_hammock(), 'cabin_door': cabin_door(),
            'bin_flour': bin_flour(), 'chest_sea': chest_sea(), 'rope_coil': rope_coil(), 'doves_deck': ([doves_deck(i) for i in range(4)], {'foot': [17, 17], 'cells': [2, 1], 'flat': True, 'fps': 2}), 'rug_compass': rug_compass()}


# ---- Mira's: white lime, and every colour the valley gives


DYES = (('madder', 2), ('madder', 3), ('rust', 3), ('rust', 4), None, ('moss', 4), ('moss', 3), ('fen', 3), ('woad', 3), ('woad', 2), ('lilac', 1), ('wine', 2))   # the rainbow, in the order it is boiled; one is missing


def lime_wall(c):
    """Limewashed each spring, over whatever the year had splashed; her trials brushed on it under the beam, a row a year, and a dado of weld."""
    rooms.lime(c, 5, 22, 61, 4, .7, 1)
    rooms.dado(c, 23, 29, 67, 'oldgold', 3, (8, 13))
    c.rect(0, 21, c.w - 1, 21, C('timber', 4)); c.rect(0, 22, c.w - 1, 22, C('timber', 2))
    skirting(c, 'timber', 2); plate(c, 9, 'timber', 3)
    g = rng(71)
    x, k = 5, 0
    while x < c.w - 6:                                                        # the trials: a lick of the brush each
        dye = DYES[k % len(DYES)] or ('straw', 3)
        w = 5 + int(g.integers(0, 3))
        for j in range(3):
            c.rect(x + int(g.integers(0, 2)), 7 + j, x + w - int(g.integers(0, 2)), 7 + j, C(dye[0], dye[1] + (j == 0)))
        x += w + 4; k += 1
    for x, y, n in ((64, 23, 3), (206, 23, 4), (242, 24, 2)):                 # and splashes nobody has got to yet
        c.rect(x, y, x, y + n, C(('woad', 'madder', 'woad')[n % 3], 2))


def honey_floor(c, worn):
    """Boards the colour of honey, from the wax she spills; under the vats they are every other colour."""
    boards(c, 83, [('umber', 3), ('umber', 3), ('timber', 3)], (9, 11), (60, 120), worn, .12)
    g = rng(89)
    for k in range(38):
        a, r = g.random() * 6.3, g.random() ** .6
        x, y = round(232 + np.cos(a) * r * 40), round(28 + np.sin(a) * r * 18)
        dye = [d for d in DYES if d][int(g.integers(0, 11))]
        c.rect(x, y, x + int(g.integers(0, 3)), y, C(dye[0], max(1, dye[1] - 1)))


ROOFS = {'R': C('madder', 3), 'r': C('madder', 2), 'B': C('woad', 3), 'b': C('woad', 2), 'S': C('straw', 3), 's': C('straw', 2), 'G': C('moss', 3), 'g': C('moss', 1), 'P': C('plaster', 4), 'p': C('plaster', 3), 't': C('timber', 2), 'y': C('straw', 4),
         'n': C('slate', 3), 'N': C('slate', 4), 'm': C('slate', 2), 'T': C('fen', 2), 'U': C('fen', 1), 'f': C('petal', 3), 'd': C('ink', 1)}
WOVEN = {  # the village in weft: each house as one knows it
    'inn': ['....RRRRR..n', '...RRRRRRRnn', '..RRRRRRRRRr', '.RRRRRRRRRrr', '.PPPPPPPPPp.', '.PyPPtPPyPp.', '.PPPPtPPPPp.'],
    'boat': ['..BBBB..', '.BBBBBb.', 'BBBBBBbb', '.PPPPPp.', '.PPtPyp.', '.PPtPPp.'],
    'moss': ['..GfGG..', '.GGGGfg.', 'GfGGGGgg', '.PPPPPp.', '.PyPtPp.', '.PPPtPp.'],
    'straw': ['..SSSS...', '.SSSSSSs.', 'SSSSSSSss', '.PPPPPPp.', '.PtPPyPp.', '.PtPPPPp.'],
    'tower': ['.n...', 'nnnm.', '.NNm.', '.Nym.', '.NNm.', '.NNm.', '.NNm.', '.NNm.', '.NNm.'],
    'tree': ['.TT.', 'TTTU', 'TTUU', '.UU.', '.t..'], 'wall': ['n.n.n.n.n', 'NNNNNNNNm', 'NNNNNNNNm', 'NNNdddNNm', 'NNddddNNm', 'NNddddNNm', 'NNddddNNm'],
}


def loom_great(frame):
    """The great loom: the village grows from the bottom up and has got to the mountain's knees. Above that, it is still string."""
    c, yy, xx, cx, y1 = piece(5, 2, 30)
    x0, x1, base = 11, 70, 49                                                 # the cloth, left to right, and its last row over the roller
    c.rect(9, 10, 72, base + 3, C('cocoa', 0))
    warp = (xx >= x0) & (xx <= x1) & (yy >= 9) & (yy <= base)
    c.fill(warp, 'ivory', np.where(xx % 2 == 0, 3, 1)); c.fill(warp & (yy < 12), 'ivory', np.where(xx % 2 == 0, 2, 0))
    u, v = xx - x0, base - yy
    fell = np.select([u < 7, u < 13, u < 22, u < 30, u < 39, u < 46, u < 53], [25, 29, 33, 31, 35, 28, 24], 21)   # how high it is woven, in steps, colour by colour
    cloth = warp & (v < fell)
    knee = 17 + np.maximum(0, 17 - np.abs(u - 28) * .74)
    c.fill(cloth, 'glacier', 3)                                               # what there is of the sky
    c.fill(cloth & (v < knee), 'slate', 3); c.fill(cloth & (v < knee) & (u > 28 + (v - 17) * .4), 'slate', 2); c.fill(cloth & (v < knee - 9), 'slate', 2)
    c.fill(cloth & (v > 28) & (v < knee) & (np.abs(u - 28) < 5 + (v % 3)), 'pallor', 4)
    hill = 18 + np.round(2.4 * np.sin((u + 4) / 9.))
    c.fill(cloth & (v < hill), 'fen', 2); c.fill(cloth & (v < hill - 2), 'moss', 3); c.fill(cloth & (v < 13 + np.round(np.sin(u / 7.) * 1.4)), 'moss', 4)
    road = np.abs(v - (9.5 + np.clip((u - 9) * .13, 0, 7) + 1.2 * np.sin(u / 6.))) < 1.1
    c.fill(cloth & road & (u > 7) & (u < 54), 'straw', 4)
    c.fill(cloth & (v < 8 + (np.sin(u / 5.) > .3)), 'woad', 2); c.fill(cloth & (v < 7) & ((u + v * 5) % 13 < 5) & (v % 2 == 1), 'woad', 3); c.fill(cloth & (v == 8) & (np.sin(u / 5.) > .3), 'fen', 1)
    for name, x, z in (('tower', 40, 13), ('straw', 29, 15), ('tree', 25, 15), ('inn', 15, 12), ('moss', 46, 15), ('boat', 34, 10), ('tree', 44, 10), ('tree', 55, 13), ('tree', 12, 14), ('straw', 48, 9), ('wall', 0, 8)):
        rows = WOVEN[name]
        c.map(x0 + x, base - z - len(rows) + 1, rows, ROOFS)
    c.map(x0 + 10, base - 13, ['56', '34', '34', '12', '12'], {'5': C('chestnut', 3), '6': C('skin', 3), '3': C('madder', 3), '4': C('chestnut', 3), '1': C('madder', 3), '2': C('chestnut', 1)})   # and somebody by the gate, two threads wide
    c.fill(warp & (v < 5), 'madder', 2); c.fill(warp & (v == 4), 'straw', 3); c.fill(warp & (v < 4) & ((np.abs((u % 8) - 4) + np.abs(v - 1.5)) < 2.2), 'straw', 3); c.fill(warp & (v < 4) & ((np.abs((u % 8) - 4) + np.abs(v - 1.5)) < 1), 'woad', 2)
    c.fill(warp & (v == fell), 'cocoa', 1); c.shade(cloth & (xx == x1), -1); c.shade(cloth & (v == fell - 1), 1)
    for x, dye in ((15, 'fen'), (22, 'slate'), (31, 'pallor'), (45, 'glacier'), (53, 'madder'), (60, 'moss')):       # her bobbins, each hanging where it left off
        y = base - int(fell[0, x0 + x - 5]) + 1
        c.rect(x + 6, y - 2, x + 6, y + 1, C(dye, 3)); c.rect(x + 5, y + 2, x + 7, y + 5, C(dye, 3)); c.rect(x + 7, y + 2, x + 7, y + 5, C(dye, 1)); c.rect(x + 5, y + 6, x + 7, y + 6, C('timber', 4)); c.rect(x + 5, y + 1, x + 7, y + 1, C('timber', 4))
    # the heddle rod, and the two rollers
    c.rect(8, 14, 73, 15, C('timber', 4)); c.rect(8, 16, 73, 16, C('timber', 1))
    for x in range(x0, x1, 4):
        c.dot(x, 17, C('madder', 3)); c.dot(x, 18, C('madder', 2))
    for i, t in enumerate((4, 5, 4, 3, 2, 1)):
        c.rect(5, 4 + i, 76, 4 + i, C('timber', t)); c.rect(x0, 4 + i, x1, 4 + i, C('ivory', max(0, t - 1)))
        c.rect(5, base + 1 + i, 76, base + 1 + i, C('timber', t))
    for x in range(x0, x1 + 1, 2):
        c.rect(x, 5, x, 8, C('ivory', 2))
    m = (xx >= x0) & (xx <= x1) & (yy >= base + 1) & (yy <= base + 6)
    c.fill(m, 'madder', np.select([yy < base + 3, yy < base + 5], [3, 2], 1)); c.fill(m & (u % 8 > 2) & (u % 8 < 6) & (yy > base + 1) & (yy < base + 5), 'straw', 3)
    # its two posts, as thick as a door's
    for x, dark in ((2, 0), (73, 1)):
        for i, t in enumerate((4, 3, 3, 3, 2, 1)):
            c.rect(x + i, 1, x + i, y1 - 2, C('timber', t - dark if t > 1 else t))
        c.rect(x, 1, x + 5, 1, C('timber', 5)); c.rect(x - 1, 3, x + 6, 3, C('timber', 0)); c.rect(x - 1, 2, x + 6, 2, C('timber', 4))
        c.rect(x - 2, y1 - 3, x + 7, y1, C('timber', 2)); c.rect(x - 2, y1 - 3, x + 7, y1 - 3, C('timber', 4)); c.rect(x - 2, y1, x + 7, y1, C('timber', 0))
        for y in (22, 36):
            c.map(x + 1, y, ['.4..', '4554', '2442', '.21.'], {q: C('timber', int(q)) for q in '1245'})
    c.rect(8, y1 - 6, 73, y1 - 5, C('timber', 3)); c.rect(8, y1 - 6, 73, y1 - 6, C('timber', 4)); c.rect(8, y1 - 4, 73, y1 - 4, C('timber', 0))
    c.map(77, 6, ['.dd', 'd..', '.dd', '..d', 'dd.'], K)
    for x in (1, 71):                                                         # a lamp to each post: grey is done by day, faces by night
        lay(c, lambda n: lantern(n, x, 9, (frame + x) % 4), line=('timber', 0))
    return c, [74, 15], [4, 15]


def skeins(frame=0):
    """Half the rim of a cart's wheel, and on it a rainbow that has worked for a living. One peg is empty, and has an onion under it."""
    c = Cel(66, 34)
    for k, dye in enumerate(DYES):
        x = 5 + k * 5
        y = 6 + round(((k - 5.5) / 5.5) ** 2 * 5)
        if dye:
            n = 15 + (k * 7) % 3
            c.rect(x - 1, y, x + 4, y + n + 1, C(dye[0], 0))
            c.rect(x, y, x + 3, y + n, C(*dye)); c.rect(x, y, x, y + n - 1, C(dye[0], dye[1] + 1)); c.rect(x + 3, y, x + 3, y + n, C(dye[0], dye[1] - 1))
            for j in range(2, n, 4):                                          # the twist
                c.dot(x + 1, y + j + 1, C(dye[0], dye[1] - 1)); c.dot(x + 2, y + j, C(dye[0], dye[1] - 1)); c.dot(x + 1, y + j + 2, C(dye[0], dye[1] + 1))
            c.rect(x, y + n - 2, x + 3, y + n - 2, C('ivory', 2)); c.dot(x, y + n, C(dye[0], 0)); c.dot(x + 3, y + n, C(dye[0], 0))
        else:
            c.rect(x + 1, y - 1, x + 2, y + 3, C('timber', 4)); c.rect(x + 2, y, x + 2, y + 3, C('timber', 1))
            lay(c, lambda n: n.map(x - 1, 24, ['..4...', '..43..', '.5443.', '554433', '544332', '.4332.'], {q: C('rust', int(q)) for q in '2345'}), line=('rust', 0))
    yy, xx = np.mgrid[0:34, 0:66]
    arch = 3 + np.round(((xx - 34.5) / 29.) ** 2 * 5)
    rim = (xx >= 3) & (xx <= 65) & (yy >= arch) & (yy <= arch + 3) & (xx < 65)
    c.fill(rim, 'timber', 3); c.fill(rim & (yy == arch), 'timber', 5); c.fill(rim & (yy == arch + 3), 'timber', 1)
    for x in range(8, 64, 11):
        c.dot(x, int(arch[0, x]) + 1, C(IRON, 1))
    return c


def hive_glass(frame):
    """A pane in the wall, and behind it the bees, at it. The hole is on the garden's side; the curtain is for when they want the evening off."""
    c = Cel(34, 34)
    yy, xx = np.mgrid[0:34, 0:34]
    c.rect(2, 4, 31, 28, C('timber', 3)); c.rect(2, 4, 31, 4, C('timber', 5)); c.rect(2, 4, 2, 28, C('timber', 4)); c.rect(31, 5, 31, 28, C('timber', 1)); c.rect(2, 28, 31, 28, C('timber', 0))
    glass = (xx >= 5) & (xx <= 28) & (yy >= 8) & (yy <= 25)
    c.fill(grow(glass) & ~glass, 'timber', 1); c.fill(glass, 'amber', 2)
    comb = (yy - 8) <= 15.5 - ((xx - 16.5) / 12.) ** 2 * 6 + np.sin(xx * 1.1) * .8
    c.fill(glass & ~comb, 'amber', 1); c.glow = np.where(glass, C('amber', 1), c.glow)
    m = glass & comb
    row = (yy - 8) // 3
    cell = ((xx + row % 2 * 2) % 4 < 3) & ((yy - 8) % 3 < 2)                   # wax, and what is in it: capped above, honey, brood in the middle
    c.fill(m, 'straw', 3); c.glow = np.where(m, C('amber', 2), c.glow)
    for t, w in ((('straw', 4), row < 2), (('amber', 4), (row >= 2) & (noise(34, 34, 5, 6) > .42)), (('amber', 3), (row >= 2) & (noise(34, 34, 5, 6) <= .42)), (('amber', 1), (np.hypot(xx - 16, (yy - 18) * 1.4) < 5))):
        c.fill(m & cell & w, *t)
        c.glow = np.where(m & cell & w, C(t[0], min(t[1], 3)), c.glow)
    g = rng(97)
    for k in range(17):                                                       # the bees: most of them walk, some of them only look as if they did
        a, r = g.random() * 6.3, g.random() ** .7
        x, y = 16 + np.cos(a) * r * 10, 15 + np.sin(a) * r * 6
        go = (k % 3 > 0) * np.array([0, 1, 2, 1])[(frame + k) % 4]
        x, y = round(x + go * np.cos(a * 3)), round(y + go * np.sin(a * 3) * .7)
        c.map(x, y, [['b1'], ['1b'], ['b', '1']][k % 3], {'b': C('hair', 0), '1': C('soot', 1)}); c.dot(x + (k % 2), y - 1, C('ivory', 4))
    c.map(7, 9, ['...w', '..w.', '.w..', 'w...'], {'w': C('mist', 5)}); c.map(11, 9, ['.w', 'w.'], {'w': C('mist', 4)})
    for x in range(5, 29):                                                    # the curtain, rolled up
        c.rect(x, 6, x, 8 + (x % 5 == 2), C('woad', (3, 2, 2, 1, 2)[x % 5]))
    c.rect(4, 5, 29, 5, C('timber', 4)); c.map(3, 26, ['998', '887'], K); c.map(28, 26, ['998', '887'], K)
    return c


def window_mira():
    """Blue panes in a deep white reveal, and on the sill a jar of what is left over from every colour."""
    c = Cel(26, 34)
    yy, xx = np.mgrid[0:34, 0:26]
    r = (np.abs(xx - 12.5) <= 9.5) & (yy >= 4 + np.round(np.abs(xx - 12.5) ** 3 / 260.)) & (yy <= 21)
    c.fill(r, 'pallor', 3); c.fill(r & ~move(r, 1, 1), 'pallor', 2); c.fill(r & ~move(r, -1, 0), 'pallor', 5)
    hole = (np.abs(xx - 12.5) <= 7.5) & (yy >= 6 + np.round(np.abs(xx - 12.5) ** 3 / 200.)) & (yy <= 19)
    c.fill(hole, 'timber', 2)
    tint = np.array([[('mist', 4), ('ice', 3), ('mist', 5)], [('ice', 3), ('mist', 4), ('ice', 4)], [('leaf', 4), ('leaf', 3), ('leaf', 4)]], dtype=object)
    for j in range(3):
        for i in range(3):
            m = hole & (xx >= 5 + i * 5) & (xx <= 8 + i * 5 + (i == 2)) & (yy >= 6 + j * 5 - (j == 0)) & (yy <= 9 + j * 5)
            c.fill(m, *tint[j][i]); c.glow = np.where(m, C('blue', 1 if (i + j) % 2 else 0), c.glow)
    c.map(6, 11, ['..w', '.w.', 'w..'], rooms.GLASS_IN); c.map(15, 7, ['.w', 'w.'], rooms.GLASS_IN)
    c.rect(1, 21, 24, 23, C('timber', 3)); c.rect(1, 21, 24, 21, C('timber', 5)); c.rect(1, 23, 24, 23, C('timber', 1))
    lay(c, lambda n: n.map(15, 14, ['RByGR', 'yRBRG', 'BGRyB', 'w...w', 'w...w', '.www.'], {'R': C('madder', 3), 'B': C('woad', 3), 'y': C('straw', 3), 'G': C('moss', 3), 'w': C('mist', 3), '.': -1}), line=('timber', 0))
    cel, facts = hang(c, 1)
    return cel, dict(facts, panes=[7, 8, 16, 14])


def pheasant():
    """The thatcher's first. He said it was a pheasant."""
    c = Cel(18, 34)
    c.map(2, 8, ['.55.........', '5k54........', '.544.....5..', '..544..555..', '..4545544...', '..3454543...', '...34433....', '....332.....', '.....3......', '....3.3.....'], {'5': C('thatch', 5), '4': C('thatch', 4), '3': C('thatch', 2), '2': C('thatch', 1), 'k': INK})
    c.rect(7, 5, 7, 7, C('hide', 2)); c.dot(7, 4, C(IRON, 3))
    return hang(c, 1)


def hearth_skep(frame):
    """Built round, in clay and lime, by somebody who had only ever built hives. It draws beautifully."""
    c, yy, xx, cx, y1 = piece(2, 1, 32, 1)
    cx = 17.5
    c.rect(2, y1 - 3, 33, y1, C('boulder', 3)); c.rect(2, y1 - 3, 33, y1 - 3, C('boulder', 4)); c.rect(2, y1, 33, y1, C('boulder', 1))
    for x in (9, 17, 26):
        c.rect(x, y1 - 2, x, y1 - 1, C('boulder', 1))
    for i, t in enumerate((4, 4, 4, 3, 3, 2, 2)):                             # the flue
        c.rect(14 + i, 1, 14 + i, 12, C('pallor', t))
    v = np.clip((y1 - 3 - yy) / 37., 0, 1)
    half = 15.2 * np.sqrt(np.clip(1 - v ** 2.3, 0, 1))
    dome = (yy >= 9) & (yy <= y1 - 4) & (np.abs(xx - cx) <= half)
    f = (xx - cx) / 15.2
    c.fill(dome, 'pallor', np.where(f < -.62, 5, np.where(f < .2, 4, np.where(f < .66, 3, 2))))
    ring = (yy - 9) % 5 == 4                                                  # coil on coil
    c.fill(dome & ring, 'pallor', np.where(f < .2, 3, 1)); c.fill(dome & ((yy - 9) % 5 == 0) & (f < .1), 'pallor', 5)
    mouth = (np.abs(xx - cx) <= 8.6 * np.sqrt(np.clip(1 - ((y1 - 4 - yy) / 17.) ** 2.6, 0, 1))) & (yy <= y1 - 4) & (yy >= y1 - 21)
    c.fill(grow(grow(mouth)) & ~mouth & dome, 'cinder', 3); c.fill(grow(mouth) & ~mouth & dome, 'cinder', 1); c.fill(mouth, 'ink', 0)
    for y in range(12, y1 - 21):                                              # smoke, over the mouth
        c.shade(dome & (yy == y) & (np.abs(xx - cx) < (y - 9) * .34), -1)
    q = np.hypot((xx - cx) / 9, (yy - (y1 - 4)) / 16)
    for r, t in ((1.0, 0), (.8, 1), (.55, 2)):
        m = mouth & (q < r); c.fill(m, 'ember', t); c.glow = np.where(m, C('ember', t), c.glow)
    coals(c, 11, 24, y1 - 7, y1 - 4, frame, 7); fire(c, cx, y1 - 6, frame, .8)
    for x, y, n in ((10, y1 - 4, 8), (17, y1 - 5, 8)):
        c.rect(x, y, x + n, y + 1, C('cocoa', 2)); c.rect(x, y, x + n, y, C('cocoa', 4)); c.dot(x + n, y, C('tan', 4))
    lay(c, lambda n: n.map(27, y1 - 12, ['..99..', '.8..8.', '444444', '334443', '333332', '.3322.'], {**K, '4': C('copper', 4), '3': C('copper', 3), '2': C('copper', 1)}), line=('cinder', 0))   # the wax, melting where it can't burn
    return c


def vats(frame):
    """Madder on the boil, woad in the tub, and a hank coming out of it yellow and going blue as one looks."""
    c, yy, xx, cx, y1 = piece(3, 1, 22, 1)
    # the copper, on its fire
    c.rect(2, y1 - 2, 24, y1, C('boulder', 2)); c.rect(2, y1 - 2, 24, y1 - 2, C('boulder', 4)); c.rect(2, y1, 24, y1, C('boulder', 0))
    for x in (3, 21):
        c.rect(x, y1 - 9, x + 2, y1 - 3, C('boulder', 2)); c.rect(x, y1 - 9, x, y1 - 3, C('boulder', 4)); c.rect(x, y1 - 9, x + 2, y1 - 9, C('boulder', 4))
    c.rect(6, y1 - 8, 20, y1 - 3, C('ink', 0)); coals(c, 7, 19, y1 - 5, y1 - 3, frame, 11); fire(c, 13, y1 - 4, frame, .5)
    body = ellipse(c.h, c.w, 13, y1 - 15, 11.4, 9) & (yy >= y1 - 17)
    f = (xx - 13) / 11.4
    c.fill(body, 'copper', np.where(f < -.6, 4, np.where(f < .25, 3, np.where(f < .7, 2, 1)))); c.fill(body & (yy > y1 - 9), 'copper', 1); c.fill(body & (np.abs(f + .5) < .08), 'copper', 5)
    lip = ellipse(c.h, c.w, 13, y1 - 18, 11.4, 4)
    c.fill(lip, 'copper', 4); c.fill(lip & (yy > y1 - 18), 'copper', 5); brew = ellipse(c.h, c.w, 13, y1 - 18, 9.6, 2.8); c.fill(brew, 'madder', 2); c.fill(brew & ~move(brew, 0, 1), 'madder', 0)
    for x, y in (((9, 0), (16, 1)), ((12, 1), (18, 0)), ((8, 1), (14, 0)), ((11, 0), (17, 1)))[frame % 4]:
        c.rect(x, y1 - 18 + y, x + 1, y1 - 18 + y, C('madder', 4))
    # the tub of woad
    drum(c, 38, y1 - 16, y1, 11, 2.2, (y1 - 12, y1 - 11, y1 - 4), 'oak')
    lid = ellipse(c.h, c.w, 38, y1 - 16, 11, 3.8); c.fill(lid, 'oak', 4); c.fill(lid & (yy > y1 - 16), 'oak', 5)
    brew = ellipse(c.h, c.w, 38, y1 - 16, 9.2, 2.6); c.fill(brew, 'woad', 1); c.fill(brew & ~move(brew, 0, 1), 'woad', 0); c.rect(32, y1 - 16, 35, y1 - 16, C('fen', 4)); c.rect(40, y1 - 15, 44, y1 - 15, C('woad', 3))
    for x, n in ((29, 6), (33, 3), (46, 8)):                                  # what ran down
        c.rect(x, y1 - 13, x, y1 - 13 + n, C('woad', 2))
    # the pole across both, the hank over the tub, the paddle in the pot
    lay(c, lambda n: (n.rect(1, 4, 51, 5, C('timber', 4)), n.rect(1, 6, 51, 6, C('timber', 2))), line=('timber', 0))
    for i, x in enumerate(range(34, 43)):
        for y in range(5, 20 + (i * 5) % 3):
            ramp = ('woad', 2) if y < 9 else ('water', 2) if y < 12 else ('moss', 4) if y < 16 else ('straw', 3)
            c.dot(x, y, C(ramp[0], ramp[1] + (i in (1, 2)) - (i > 6)))
    for x in (33, 43):
        c.rect(x, 7, x, 20, C('cocoa', 0))
    c.rect(33, 3, 43, 3, C('cocoa', 0)); c.rect(34, 4, 42, 4, C('woad', 3))
    lay(c, lambda n: n.line(18, 3, 15, 21, C('drift', 4)), line=('cocoa', 0))
    return c


def wheel_spinning():
    """The great wheel: one turn of it is eleven of the spindle, and the apprentice has counted."""
    c, yy, xx, cx, y1 = piece(2, 1, 20)
    x, y = 12, 15
    r = np.hypot(xx - x, yy - y)
    w = Cel(c.w, c.h)
    for k in range(10):
        a = np.radians(18 + 36 * k)
        for q in np.arange(1.5, 10.5, .4):
            w.dot(round(x + np.cos(a) * q), round(y + np.sin(a) * q), C('timber', 4 if np.cos(a) + np.sin(a) < .3 else 3))
    side = (xx - x) + (yy - y)
    w.fill((r >= 9.6) & (r < 11.8), 'timber', np.where(side < -4, 5, np.where(side < 6, 4, 2))); w.fill((r >= 11) & (r < 11.8) & (side > 2), 'timber', 1); w.fill(r < 2.2, 'timber', 3); w.dot(x, y, C(IRON, 1))
    ink(w)
    for x2, y2 in ((5, y1), (13, y1), (29, y1)):                              # its bench, on three legs
        c.line(x2 + (3 if x2 < 9 else 0 if x2 < 20 else -4), 29, x2, y2, C('timber', 2)); c.line(x2 + (4 if x2 < 9 else 1 if x2 < 20 else -3), 29, x2 + 1, y2, C('timber', 1))
    c.rect(4, 27, 30, 29, C('timber', 3)); c.rect(4, 27, 30, 27, C('timber', 5)); c.rect(4, 29, 30, 29, C('timber', 1))
    c.rect(11, 15, 13, 27, C('timber', 3)); c.rect(11, 15, 11, 27, C('timber', 4))
    c.put(w, 0, 0)
    c.rect(27, 12, 28, 27, C('timber', 3)); c.rect(28, 12, 28, 27, C('timber', 1)); c.rect(24, 17, 31, 17, C(IRON, 3)); c.map(23, 15, ['.4.', '454', '454', '.3.'], {q: C('ivory', int(q) - 1) for q in '345'})
    lay(c, lambda n: n.map(24, 3, ['..445..', '.44554.', '4455544', '4445443', '3444433', '.33433.', '..322..', '..322..'], {q: C('ivory', int(q) - 1) for q in '2345'}), line=('timber', 0)); c.map(25, 8, ['mmmmm'], {'m': C('madder', 3)})
    c.line(21, 9, 24, 15, C('ivory', 4)); c.line(14, 4, 24, 16, C('ivory', 3))
    return stand(c, 2, 1)


def table_wax(frame):
    """Where the bees' share is squared: candles hung by their wicks, thicker from left to right, honey in jars. The honey is their idea."""
    c, yy, xx, cx, y1 = piece(3, 1, 24)
    for x in (4, 42):
        leg(c, x, 28, y1, 4, 'timber', 2)
    c.rect(6, y1 - 5, 44, y1 - 4, C('timber', 2)); c.rect(6, y1 - 5, 44, y1 - 5, C('timber', 3)); c.rect(5, 29, 45, 30, C('timber', 0))
    top(c, 2, 20, 47, 25, 43, 3, 'timber', 3, (14, 22)); worn(c, 2, 47, 25, 9)
    # the rack
    for x in (4, 28):
        c.rect(x, 3, x + 1, 21, C('timber', 3)); c.rect(x + 1, 3, x + 1, 21, C('timber', 1))
    c.rect(3, 3, 30, 4, C('timber', 4)); c.rect(3, 3, 30, 3, C('timber', 5)); c.rect(3, 5, 30, 5, C('timber', 1))
    for k, x in enumerate((8, 12, 16, 20, 24)):
        c.rect(x, 6, x, 7, C('ivory', 1)); w = (k + 1) // 2; n = 14 + k // 2
        c.rect(x, 8, x + w, n + 2, C('straw', 4)); c.rect(x + w, 9, x + w, n + 2, C('straw', 2)); c.dot(x, n + 3, C('straw', 3))
    lay(c, lambda n: n.map(33, 10, ['.pppp.', '.4444.', '433332', '9YYY98', '9YYY98', '9YYY88', '9YY988', '.8888.'], {**K, '4': C('hide', 4), '3': C('hide', 3), '2': C('hide', 2), '9': C('amber', 3), 'Y': C('amber', 4), '8': C('amber', 2), 'p': C('ivory', 4)}), line=('timber', 0))
    lay(c, lambda n: n.map(39, 15, ['.pppp.', '433332', '9YY998', '9YY988', '.8888.'], {**K, '4': C('hide', 4), '3': C('hide', 3), '2': C('hide', 2), '9': C('amber', 3), 'Y': C('amber', 4), '8': C('amber', 2), 'p': C('ivory', 4)}), line=('timber', 0))
    lay(c, lambda n: (n.rect(6, 19, 15, 23, C('straw', 3)), n.rect(6, 19, 15, 19, C('straw', 5)), n.rect(15, 20, 15, 23, C('straw', 2)), n.map(9, 20, ['.b.', 'bbb'], {'b': C('straw', 2)})), line=('timber', 0))
    at = candle(c, 21, 24, 4, frame)
    return c, at


def table_tailor():
    """Where one learns to sew (features/trade_sewing/): half a cloak in chalk on it, her scissors, and everything else pushed to one end."""
    c, yy, xx, cx, y1 = piece(3, 1, 16)
    for x in (4, 42): leg(c, x, 20, y1, 4, 'timber', 2)
    c.rect(6, y1 - 5, 44, y1 - 4, C('timber', 2)); c.rect(6, y1 - 5, 44, y1 - 5, C('timber', 3)); c.rect(5, 21, 45, 22, C('timber', 0))
    top(c, 2, 9, 47, 17, 43, 3, 'timber', 3, (14, 22)); worn(c, 2, 47, 17, 9)
    c.rect(5, 10, 31, 16, C('ivory', 4)); c.rect(5, 10, 31, 10, C('ivory', 5)); c.rect(5, 16, 31, 20, C('ivory', 3)); c.rect(5, 20, 31, 20, C('ivory', 1)); c.rect(31, 11, 31, 20, C('ivory', 2))
    for x, y in ((8, 16), (9, 14), (11, 13), (13, 12), (16, 11), (18, 11), (20, 11), (23, 12), (25, 13), (27, 14), (28, 16)): c.dot(x, y, C('woad', 3))
    lay(c, lambda n: n.map(14, 13, ['rr.....', 'r.r44..', 'rrr3444', 'r.r33..', 'rr.....'], {'r': C('madder', 3), '4': C(IRON, 5), '3': C(IRON, 3)}), line=('timber', 0))
    lay(c, lambda n: n.map(34, 6, ['ttttt', 'bbbbb', 'bBBbb', 'bbbbb', 'ttttt'], {'t': C('hide', 4), 'b': C('woad', 3), 'B': C('woad', 4)}), line=('timber', 0))
    lay(c, lambda n: n.map(40, 8, ['ttttt', 'bbbbb', 'bBBbb', 'bbbbb', 'ttttt'], {'t': C('hide', 4), 'b': C('straw', 3), 'B': C('straw', 4)}), line=('timber', 0))
    lay(c, lambda n: n.map(37, 13, ['.w.w..', 'rrRrr.', 'rRrrrr', '.rrrr.'], {'w': C('ivory', 5), 'r': C('madder', 3), 'R': C('madder', 4)}), line=('timber', 0))
    return stand(c, 3, 1)


def stand_tailor():
    """Somebody with no arms and no opinion: she tries everything on it first. The scarf on it is red, and waits."""
    c, yy, xx, cx, y1 = piece(1, 1, 27)
    c.rect(cx, 26, cx + 1, y1 - 2, C('timber', 3)); c.rect(cx + 1, 26, cx + 1, y1 - 2, C('timber', 1))
    for x0, x2 in ((cx, cx - 6), (cx + 1, cx + 7)): c.line(x0, y1 - 4, x2, y1, C('timber', 3))
    c.line(cx, y1 - 3, cx, y1, C('timber', 2)); c.map(cx - 1, 2, ['.44.', '4543', '.33.', '.32.', '.32.'], {q: C('timber', int(q)) for q in '2345'})
    half = np.where(yy < 11, 4 + (yy - 7) * .8, np.where(yy < 18, 7.2 - (yy - 11) * .35, 4.8 + (yy - 18) * .36)); body = (yy >= 7) & (yy <= 27) & (np.abs(xx - cx - .5) <= half); f = (xx - cx - .5) / 7.5
    c.fill(body, 'ivory', np.where(f < -.5, 5, np.where(f < .15, 4, np.where(f < .55, 3, 2)))); c.fill(body & (yy == 27), 'ivory', 1); c.fill(body & (xx == cx) & (yy % 3 > 0), 'ivory', 2); c.fill(body & (yy == 18), 'ivory', 2)
    lay(c, lambda n: n.map(cx - 6, 7, ['.rRRRRRRrr..', 'rRRrrrrrRRr.', '.rrrrrrrrr..', '..rRr.......', '..rRr.......', '..rRr.......', '..rrr.......', '..r.r.......'], {'r': C('madder', 3), 'R': C('madder', 4)}), line=('madder', 0))
    return stand(c, 1, 1)


def bed_weaver():
    """Nothing is thrown away here: the blanket is the ends of every cloth she ever sold, in the order she sold them."""
    c, y1, x1 = bed_frame(10)
    lay(c, lambda n: n.map(5, 5, ['..4.4..', '.44444.', '..444..', '...4...'], {'4': C('straw', 3)}), line=('timber', 1))
    pillow(c, 4, 12, x1 - 2, 17); c.rect(3, 18, x1 - 1, 21, C('pallor', 4)); c.rect(3, 21, x1 - 1, 21, C('pallor', 2)); c.rect(3, 18, 10, 18, C('pallor', 5))
    stripes = [('madder', 2), ('madder', 2), ('straw', 3), ('woad', 2), ('woad', 2), ('woad', 3), ('ivory', 3), ('moss', 3), ('moss', 3), ('rust', 3), ('lilac', 1), ('lilac', 1), ('straw', 3), ('madder', 3), ('fen', 3), ('fen', 3), ('ivory', 3), ('rust', 4), ('woad', 2)]
    for y in range(22, y1 - 5):
        ramp, t = stripes[(y - 22) % len(stripes)]
        c.rect(3, y, x1 - 1, y, C(ramp, t)); c.rect(3, y, 4, y, C(ramp, min(5, t + 1))); c.rect(x1 - 4, y, x1 - 1, y, C(ramp, max(0, t - 1)))
    footboard(c, y1, x1)
    return stand(c, 1, 2)


def covers_weaver():
    return bedclothes(bed_weaver, 5, 16, 23, 38, ('pallor', 4))


def basket_wool():
    """A basket of balls, wound tight. The cat did two of them."""
    c, yy, xx, cx, y1 = piece(1, 1, 5, 1)
    balls = [(6, 7, 3.4, 'woad', 2), (13, 6, 3.6, 'straw', 3), (9.5, 10, 3.6, 'madder', 3), (15, 11, 3, 'moss', 3), (4.5, 12, 3, 'rust', 3)]
    for x, y, r, ramp, t in balls:
        lay(c, lambda n: [n.fill(ellipse(n.h, n.w, x, y, r, r), ramp, t), n.fill(ellipse(n.h, n.w, x - 1, y - 1, r * .5, r * .5), ramp, t + 1), n.line(round(x - r + 1), round(y + 1), round(x + 1), round(y + r - 1), C(ramp, t - 1)), n.line(round(x - 1), round(y + 1), round(x + r - 1), round(y - 1), C(ramp, t - 1))], line=(ramp, 0))
    for y in range(12, y1 + 1):
        half = 8 - (y - 12) // 4
        for x in range(round(cx + .5 - half), round(cx + .5 + half) + 1):
            c.dot(x, y, C('hide', (4 if (x + y // 2 * 2) % 4 < 2 else 3) - (x > cx + 3) - (y == y1)))
    c.rect(2, 12, 17, 13, C('hide', 4)); c.rect(2, 12, 17, 12, C('hide', 5)); c.rect(2, 14, 17, 14, C('hide', 1))
    c.line(15, y1, 19, y1 - 1, C('woad', 3))
    return stand(c, 1, 1)


def banners():
    """One for everything: rolled up, standing in a churn, waiting for something to happen."""
    c, yy, xx, cx, y1 = piece(1, 1, 24, 1)
    for x, lean, high, ramp, t in ((6, -2, 6, 'madder', 2), (12, 2, 4, 'fen', 3), (9, 0, 2, 'woad', 2)):
        def roll(n):
            for y in range(high, 28):
                q = round(x + lean * (28 - y) / 24.)
                n.rect(q - 1, y, q + 2, y, C(ramp, t)); n.dot(q - 1, y, C(ramp, t + 1)); n.dot(q + 2, y, C(ramp, t - 1))
                if (y - high) % 9 in (4, 5):
                    n.rect(q - 1, y, q + 2, y, C('straw', 3 if (y - high) % 9 == 4 else 2))
            q = round(x + lean); n.rect(q, high - 2, q + 1, high - 1, C('gilt', 3))
        lay(c, roll, line=(ramp, 0))
    drum(c, 9.5, 26, y1, 6.4, .8, (29, 30, y1 - 3), 'oak'); m = ellipse(c.h, c.w, 9.5, 26, 6.4, 2.2)
    c.fill(m & (yy > 26), 'oak', 5)
    return stand(c, 1, 1)


def rug_rags():
    """Rags, plaited and sewn round and round: one can read off it what the valley has worn out."""
    w, h = 96, 34
    c = Cel(w + 2, h + 2)
    yy, xx = grid_of(c)
    r = np.sqrt(((xx - 48.5) / 46.5) ** 4 + ((yy - 17.5) / 16.) ** 4) ** .5
    ring = np.floor(r * 9).astype(int)
    tones = [('woad', 2), ('ivory', 2), ('madder', 2), ('madder', 3), ('straw', 2), ('woad', 1), ('ivory', 2), ('moss', 2), ('rust', 2)]
    for k, (ramp, t) in enumerate(tones):
        m = (ring == k) & (r <= 1)
        c.fill(m, ramp, t)
        c.fill(m & ((np.where(np.abs(xx - 48.5) / 46.5 > np.abs(yy - 17.5) / 16., yy, xx) + k) % 5 == 0), ramp, max(0, t - 1))
    rim = (r <= 1)
    c.fill(rim & ~move(rim, 0, -1), 'cocoa', 1)
    return c, {'foot': [c.w // 2, c.h - 1], 'cells': [6, 2], 'flat': True}


def miras():
    looms, wax = [loom_great(i) for i in range(4)], [table_wax(i) for i in range(4)]
    hive, facts = hang([hive_glass(i) for i in range(4)], 2, fps=3)
    return {'loom_great': stand([one[0] for one in looms], 5, 2, flame=looms[0][1], flame2=looms[0][2], reach=92), 'skeins': hang(skeins(), 4), 'hive_glass': (hive, dict(facts, panes=[8, 11, 22, 16])), 'window_mira': window_mira(), 'pheasant': pheasant(),
            'hearth_skep': stand([hearth_skep(i) for i in range(4)], 2, 1, flame=[17, 38], burns='hearth'), 'vats': stand([vats(i) for i in range(4)], 3, 1, flame=[13, 34], burns='fire', steam=[13, 17]), 'wheel_spinning': wheel_spinning(),
            'table_wax': stand([c for c, _ in wax], 3, 1, flame=wax[0][1]), 'bed_weaver': bed_weaver(), 'covers_weaver': covers_weaver(), 'basket_wool': basket_wool(), 'banners': banners(), 'rug_rags': rug_rags(), 'table_tailor': table_tailor(), 'stand_tailor': stand_tailor()}


# ---- Bram's: one tidy room, and a meadow for a ceiling


def warm(c, m=True):
    """Whatever of `m` is grey stone is field stone, brown from the plough."""
    grey = (c.c >= C('stone', 0)) & (c.c <= C('stone', 5)) & m
    c.c = np.where(grey, c.c - C('stone', 0) + C('boulder', 0), c.c)


def under_wall(c):
    """Stones out of his own field, limed to the shoulder, and over them the sod: earth, and the roots of everything he mows."""
    yy, xx = grid_of(c)
    rooms.stones(c, 5, 29, 131, 3, 6, (8, 16), 1)
    warm(c)
    lime = (yy >= 5) & (yy < 23 + np.round(.9 * np.sin(xx / 15.) + .5 * np.sin(xx / 6.3)))
    c.fill(lime, 'pallor', 4); c.fill(lime & (noise(32, c.w, 133, 9, 4) > .62), 'pallor', 5)
    joints = noise(32, c.w, 137, 5, 3)
    c.fill(lime & (joints > .72) & (yy > 12), 'pallor', 3); c.fill(lime & ~move(lime, 0, -1), 'pallor', 3)
    foot = 12 + np.round(1.5 * np.sin(xx / 13.) + 1.3 * np.sin(xx / 5.1))
    sod = (yy >= 5) & (yy <= foot)
    c.fill(sod, 'soil', 2); c.fill(sod & (noise(32, c.w, 139, 6, 3) > .6), 'soil', 3); c.fill(sod & (noise(32, c.w, 141, 5, 3) > .66), 'soil', 1); c.fill(sod & (yy >= foot - 1), 'soil', 1); c.fill((yy > foot) & (yy <= foot + 2) & lime, 'pallor', 2)
    g = rng(143)
    for k in range(9):                                                        # stones in it
        x, y = int(g.integers(4, c.w - 6)), int(g.integers(6, 9))
        c.map(x, y, ['.44.', '4332', '.22.'], {q: C('boulder', int(q)) for q in '234'})
    x = 4
    while x < c.w - 3:                                                        # the roots: fine ones by the dozen, a strong one now and then
        strong = g.random() < .28
        n = int(g.integers(9, 15) if strong else g.integers(3, 8))
        y, q = int(foot[0, x]) - 2, float(x)
        way = float(g.choice([-.32, .32, -.15, .15]))
        for j in range(n):
            q += way * np.sin(j / 2.6 + x)
            c.dot(round(q), y + j, C('tan' if strong else 'hide', 4 if strong and j < n - 3 else 3))
            if strong and j < n - 4:
                c.dot(round(q) + 1, y + j, C('hide', 2))
            if strong and j in (4, 7):
                s = 1 if (x + j) % 2 else -1
                c.dot(round(q) + s * 2, y + j + 1, C('hide', 3)); c.dot(round(q) + s * 3, y + j + 2, C('hide', 3))
        x += int(g.integers(4, 11))
    c.fill(lime & (np.hypot((xx - 206) / 13., (yy - 20) / 7.) < 1) & (yy > foot + 2), 'ivory', 3); c.fill(lime & (np.hypot((xx - 205) / 10., (yy - 20) / 5.) < 1) & (yy > foot + 2), 'ivory', 4)   # where a shoulder has polished it
    plate(c, 17, 'timber', 2); c.rect(0, 5, c.w - 1, 5, C('soil', 0))
    skirting(c, 'boulder', 2)


def swept_flags(c, worn):
    """Flags as broad as the cart could bring, swept every morning, twice."""
    flags(c, 151, [('drift', 3), ('drift', 3), ('boulder', 3)], (14, 18), (24, 42), worn=worn)
    c.c = np.where(c.c == C('soot', 2), C('soil', 1), c.c)


def hearth_bram(frame):
    """Field stones and a beam. Over it, clean in the soot, the shape of a sword somebody took down for an afternoon."""
    c, yy, xx, cx, y1 = piece(3, 1, 34)
    cx = 24.5
    # the breast, limed, with what thirty winters breathed on it
    c.rect(7, 1, 42, 21, C('pallor', 3)); c.rect(7, 1, 9, 21, C('pallor', 5)); c.rect(10, 1, 13, 21, C('pallor', 4)); c.rect(40, 1, 42, 21, C('pallor', 2)); c.rect(7, 1, 42, 1, C('pallor', 2))
    soot = (np.hypot((xx - cx) / 18.5, (yy - 22) / 21.) + (noise(c.h, c.w, 153, 7, 4) - .5) * .16 < 1) & (yy <= 21) & (yy > 1) & (xx > 8) & (xx < 42)
    c.fill(soot, 'cinder', 3); c.fill(soot & (np.hypot((xx - cx) / 16.5, (yy - 22) / 17.5) < 1), 'cinder', 1)
    c.map(12, 7, ['................44......', '.................5......', '..5555555555555555.....4', '55555555555555555555555.', '.44444444444444445444444', '.................4.....4', '................44......'], {'5': C('pallor', 5), '4': C('pallor', 3)})
    for x in (17, 25):                                                        # its two pegs
        c.rect(x, 12, x + 1, 14, C('timber', 5)); c.rect(x + 1, 12, x + 1, 14, C('timber', 3)); c.rect(x, 15, x + 1, 15, C('cinder', 0))
    # the stones, the mouth
    w = Cel(c.w, c.h); w_rows = (3, 25, 46, y1 - 3); from_masonry(w, *w_rows, 155, 3, 6, (6, 12)); warm(w); c.put(w, 0, 0)
    c.rect(3, 25, 3, y1 - 3, C('boulder', 4)); c.rect(46, 25, 46, y1 - 3, C('boulder', 1))
    mouth = (np.abs(xx - cx) <= 11.4 * np.sqrt(np.clip(1 - ((y1 - 4 - yy) / 19.) ** 4, 0, 1))) & (yy <= y1 - 4) & (yy >= y1 - 22)
    ring = grow(grow(grow(mouth))) & ~mouth & (yy < y1 - 3)
    a = np.arctan2(yy - (y1 - 8), xx - cx)
    c.fill(ring, 'boulder', np.where((a * 5.4).astype(int) % 2 == 0, 4, 3)); c.fill(grow(mouth) & ~mouth & (yy < y1 - 3), 'cinder', 1); c.fill(mouth, 'ink', 0)
    q = np.hypot((xx - cx) / 12, (yy - (y1 - 4)) / 17)
    for r, t in ((1.0, 0), (.8, 1), (.55, 2)):
        m = mouth & (q < r); c.fill(m, 'ember', t); c.glow = np.where(m, C('ember', t), c.glow)
    coals(c, 15, 34, y1 - 7, y1 - 4, frame, 9); fire(c, cx, y1 - 6, frame, .86)
    for x, y, n in ((14, y1 - 4, 11), (24, y1 - 5, 11)):
        c.rect(x, y, x + n, y + 1, C('cocoa', 2)); c.rect(x, y, x + n, y, C('cocoa', 4)); c.dot(x + n, y, C('tan', 4))
    lay(c, lambda n: n.map(27, y1 - 21, ['.....b.', '.....b.', '..bbbb.', '.b...b.', 'dcccccb', 'dccccba', 'dccccba', '.cccba.'], K), line=('ink', 0))
    c.rect(1, y1 - 3, 48, y1, C('boulder', 3)); c.rect(1, y1 - 3, 48, y1 - 3, C('boulder', 4)); c.rect(1, y1, 48, y1, C('boulder', 1)); worn(c, 1, 48, y1 - 3, 7)
    for x in (11, 23, 37):
        c.rect(x, y1 - 2, x, y1 - 1, C('boulder', 1))
    # the beam, and on it his best cheese under glass, a candle, a jar of poppies
    c.rect(1, 22, 48, 26, C('timber', 3)); c.rect(1, 22, 48, 22, C('timber', 5)); c.rect(1, 25, 48, 25, C('timber', 2)); c.rect(1, 26, 48, 26, C('timber', 1)); c.rect(3, 27, 46, 27, C('soil', 0)); worn(c, 1, 48, 22, 5); rooms.strokes(c, 3, 23, 46, 25, 157, 30, (5, 12), .3)
    lay(c, lambda n: n.map(1, 10, ['.....5.....', '....555....', '..5544332..', '.54tttt332.', '.5tttttt32.', '54tYYYYYt32', '5tYYYYYYy32', '5tYoYYYoy32', '5tYYoYYyy32', '5tooooooo32', '55555444443'], {'5': C('mist', 5), '4': C('mist', 4), '3': C('mist', 3), '2': C('mist', 2), 't': C('slate', 2), 'Y': C('straw', 4), 'y': C('straw', 3), 'o': C('straw', 1)}), line=('soil', 1))
    at = candle(c, 39, 21, 3, frame)
    lay(c, lambda n: n.map(42, 12, ['.r..r.', 'rRr.Rr', '.g.g..', '.g.gR.', '..gg..', '.wwww.', '.w44w.', '.w44w.', '.3443.'], {'r': C('red', 3), 'R': C('red', 2), 'g': C('moss', 3), 'w': C('mist', 3), '4': C('mist', 2), '3': C('mist', 1), '.': -1}), line=('soil', 1))
    return c, at


GOAT = ['.......3h...3h....', '......3h...3h.....', '.....3h...3h......', '.....3h..3h.......', '.....h555h5.......', '..225555555555....', '.2225555555555555.', '...55k555555555555', '...555555555555555', '..5555545555555555', '.555554v5555555555', '5k5555v.5555555555', '%', '%', '...ee...v555555555', '...ee...vv55555555', '....e...vvv5555555']
CHEWS = [('.55554..v555555555', '..444...v555555555'), ('.55554..v555555555', '...444..v555555555'), ('.55554..v555555555', '..444...v555555555'), ('.55554..v555555555', '.444....v555555555')]


def hatch_goat(frame):
    """A door at the top of a ladder, for the scythe and him. The left half of the roof isn't his to mow, and she is at it; now and then she looks in."""
    c = Cel(34, 34)
    yy, xx = np.mgrid[0:34, 0:34]
    c.rect(2, 2, 25, 23, C('timber', 3)); c.rect(2, 2, 25, 2, C('timber', 5)); c.rect(2, 2, 2, 23, C('timber', 4)); c.rect(25, 3, 25, 23, C('timber', 1))
    sky = (xx >= 5) & (xx <= 23) & (yy >= 5) & (yy <= 21)
    c.fill(grow(sky) & ~sky, 'timber', 1)
    for m, day, night in ((sky, ('ice', 3), ('blue', 0)), (sky & (yy < 13), ('blue', 3), ('blue', 0)), (sky & (yy < 8), ('blue', 2), ('midnight', 1))):
        c.fill(m, *day); c.glow = np.where(m, C(*night), c.glow)
    c.map(6, 9, ['.ww.', 'wwww'], {'w': C('mist', 5)})
    for x, y in ((7, 7), (10, 12)):
        c.glow[y, x] = C('ivory', 4)
    # its shutter, thrown back on the wall: planks, a cross-bar, a hinge
    c.rect(26, 4, 31, 22, C('timber', 2)); c.rect(26, 4, 31, 4, C('timber', 4)); c.rect(28, 5, 28, 21, C('timber', 1)); c.rect(26, 8, 31, 9, C('timber', 4)); c.rect(26, 17, 31, 18, C('timber', 4)); c.rect(31, 5, 31, 22, C('timber', 1)); c.rect(26, 10, 31, 10, C('timber', 0)); c.rect(26, 19, 31, 19, C('timber', 0))
    for x in range(3, 25):                                                    # the meadow comes in over the sill
        n = (4, 2, 5, 3, 3, 6, 2, 4)[x % 8]
        c.rect(x, 22 - n, x, 22, C('grass', 3 if x % 3 else 4)); c.glow[22 - n:23, x] = -1
        c.rect(x, 22, x, 22 + (0, 2, 1, 0, 3, 1, 0, 2)[x % 8], C('grass', 2 if x % 2 else 1))
    g = Cel(34, 34)
    rows = list(GOAT); rows[12], rows[13] = CHEWS[frame]
    lay(g, lambda n: n.map(9, 5, rows, {'5': C('pallor', 5), '4': C('pallor', 3), 'v': C('pallor', 2), '2': C('coral', 3), '3': C('hide', 4), 'h': C('hide', 2), 'k': INK, 'e': C('pallor', 3)}), line=('ink', 0))
    g.shade(g.a & (g.c == C('pallor', 5)) & (yy > 17), -1); g.shade(g.a & (g.c == C('pallor', 5)) & (xx + yy > 37), -1)
    out = g.a & ((xx <= 24) & (yy >= 3))
    c.c = np.where(out, g.c, c.c); c.glow = np.where(out, -1, c.glow)
    stalk = [(0, 0), (0, 1), (0, 0), (1, 0)][frame]
    lay(c, lambda n: n.map(4 + stalk[0], 16 + stalk[1], ['rR....', 'RRgggg'], {'r': C('red', 3), 'R': C('red', 2), 'g': C('moss', 4)}), line=('ink', 0))
    for x, y in ((21, 21), (4, 13)):
        c.map(x, y, ['rr', 'Rr'], {'r': C('red', 3), 'R': C('red', 2)}); c.glow[y:y + 2, x:x + 2] = -1
    return c


def ladder_scythe():
    """Its rungs are hollow in the middle. The scythe lives on the third, where he can find it with his eyes shut and wishes he couldn't."""
    c, yy, xx, cx, y1 = piece(1, 1, 24, 4)
    for x in (7, 17):
        c.rect(x, 1, x + 1, y1, C('timber', 4)); c.rect(x + 1, 1, x + 1, y1, C('timber', 2))
    for y in range(4, y1 - 2, 6):
        c.rect(9, y, 16, y, C('timber', 5)); c.rect(9, y + 1, 16, y + 1, C('timber', 2)); c.rect(11, y, 14, y, C('hide', 5)); c.rect(9, y + 2, 16, y + 2, C('soil', 0))
    def scythe(n):
        n.line(21, 12, 23, y1 - 3, C('drift', 4)); n.line(22, 12, 24, y1 - 3, C('drift', 2)); n.map(19, 24, ['443', '.32'], {q: C('drift', int(q)) for q in '234'})
        n.map(4, 9, ['.......555555544.', '...555544444443dd', '.5544433.......db', '543..............'], {'5': C('mist', 5), '4': C('mist', 3), '3': C('mist', 2), 'd': C(IRON, 4), 'b': C(IRON, 2)})
    lay(c, scythe, line=('soil', 0))
    return stand(c, 1, 1)


def roots_mugs():
    """The strong roots, from the meadow upstairs. They hold a mug each, a ladle, one sock; one of them has put out a leaf."""
    c = Cel(50, 34)
    yy, xx = np.mgrid[0:34, 0:50]
    for x, n, lean in ((6, 15, 2), (17, 12, -2), (27, 16, 2), (38, 13, -1), (45, 10, 1)):
        for j in range(n):
            q = round(x + lean * np.sin(j / 4.2))
            c.dot(q, 4 + j, C('hide', 5)); c.dot(q + 1, 4 + j, C('hide', 3))
            if j < 4:
                c.dot(q - 1, 4 + j, C('hide', 4))
        q = round(x + lean * np.sin(n / 4.2)); c.map(q - 1, 3 + n, ['.42', '42.', '.44'], {'4': C('hide', 5), '2': C('hide', 3)})   # they end in a crook: he taught them that
    mug = ['.4443.', '144432', '1.4432', '.14432', '.44322', '..222.']
    for x, y, ramp in ((5, 20, 'madder'), (15, 16, 'woad'), (37, 17, 'straw')):
        lay(c, lambda n: n.map(x, y, mug, {q: C(ramp, min(4, int(q))) for q in '1234'}), line=('soil', 1))
    lay(c, lambda n: n.map(27, 20, ['.3.', '.3.', '.3.', '.3.', '.3.', '343', '3432', '.22.'], {'3': C(IRON, 3), '4': C(IRON, 4), '2': C(IRON, 1)}), line=('soil', 1))
    lay(c, lambda n: n.map(43, 14, ['555.', 'rrr.', '555.', '444.', '44444', '.4443'], {'5': C('pallor', 5), '4': C('pallor', 4), '3': C('pallor', 3), 'r': C('madder', 3)}), line=('soil', 1))
    c.map(29, 14, ['.gG.', 'gGG.', '.g..'], {'g': C('leaf', 3), 'G': C('leaf', 4)})
    return hang(c, 3)


def cushion_lean():
    """Nailed to the wall at the height of a shoulder. The lime round it has been polished for years by somebody large."""
    c = Cel(26, 34)
    lay(c, lambda n: (n.rect(6, 14, 19, 24, C('madder', 2)), n.rect(5, 15, 20, 23, C('madder', 2)), n.rect(6, 14, 18, 14, C('madder', 4)), n.rect(5, 15, 5, 22, C('madder', 3)), n.rect(19, 16, 20, 23, C('madder', 1)), n.rect(7, 24, 19, 24, C('madder', 1)),
                      n.rect(8, 18, 17, 20, C('madder', 1)), n.rect(9, 20, 17, 21, C('madder', 3)), n.map(6, 14, ['99'], K), n.map(18, 14, ['98'], K)), line=('madder', 0))
    return hang(c, 1)


def window_round():
    """A round one, in a ring of stones: he found the ring first, and built the wall to it."""
    c = Cel(26, 34)
    yy, xx = np.mgrid[0:34, 0:26]
    r, a = np.hypot(xx - 12.5, yy - 14), np.arctan2(yy - 14, xx - 12.5)
    c.fill(r < 10.6, 'boulder', np.where((a * 2.55 + 20).astype(int) % 2 == 0, 4, 3)); c.fill((r < 10.6) & (r > 9.6) & (xx + yy > 28), 'boulder', 1); c.fill(r < 7.6, 'timber', 2)
    glass = r < 6.7
    for m, day, night in ((glass, ('ice', 4), ('blue', 0)), (glass & (yy > 12), ('ice', 3), ('blue', 0)), (glass & (yy > 15 + np.round(np.sin(xx / 3.))), ('leaf', 4), ('blue', 1)), (glass & (yy > 18), ('leaf', 3), ('ink', 2))):
        c.fill(m, *day); c.glow = np.where(m, C(*night), c.glow)
    bars = glass & ((xx == 10) | (xx == 15) | (yy == 14)); c.fill(bars, 'timber', 1); c.glow = np.where(bars, -1, c.glow)
    c.map(8, 9, ['..w', '.w.', 'w..'], rooms.GLASS_IN); c.glow[10, 16] = C('ivory', 4)
    cel, facts = hang(c, 1)
    return cel, dict(facts, panes=[8, 10, 12, 12])


def table_bram(frame):
    """Laid for two. Between them his helmet: eleven days a soldier, and since then it has drained the peas."""
    c, yy, xx, cx, y1 = piece(2, 2, 9, 2)
    for x in (4, 30):
        leg(c, x, 27, y1, 4, 'timber', 2)
    c.rect(6, 29, 31, 31, C('soil', 0)); top(c, 2, 9, 35, 26, 161, 4, 'timber', 4, (14, 20))
    cloth = (xx >= 9) & (xx <= 28) & (yy >= 9) & (yy <= 29)
    c.fill(cloth, 'pallor', 4); c.fill(cloth & ((xx % 5 == 0) | (yy % 5 == 0)), 'woad', 3); c.fill(cloth & (xx % 5 == 0) & (yy % 5 == 0), 'woad', 2); c.fill(cloth & (yy > 26), 'pallor', 3); c.fill(cloth & (yy > 26) & (xx % 5 == 0), 'woad', 2); c.fill(cloth & (yy == 29), 'pallor', 2)
    plate_ = ['.4554.', '455554', '454554', '344443', '.3333.']
    for x in (3, 29):
        lay(c, lambda n: n.map(x, 14, plate_, WHITE), line=('timber', 1))
    c.rect(10, 15, 10, 19, C(IRON, 4)); c.rect(27, 15, 27, 19, C(IRON, 4))
    # the helmet, crown down, on its chin strap
    def helm_(n):
        n.map(12, 12, ['.gGgGg...Gg..', 'gGGgGGgGgGGg.', '5555555555554', '4444444444443', '.4k44k44k443.', '.44k44k44433.', '..4k44k4433..', '...444433....', '....3333.....'],
              {'g': C('moss', 4), 'G': C('grass', 4), '5': C('mist', 4), '4': C('slate', 3), '3': C('slate', 2), 'k': C('slate', 0)})
        n.map(11, 14, ['9'], K); n.map(24, 14, ['8'], K)
    lay(c, helm_, line=('slate', 0))
    lay(c, lambda n: n.map(5, 21, ['.454.', '45443', '44332'], {q: C('tan', int(q) - 1) for q in '2345'}), line=('timber', 1))
    lay(c, lambda n: n.map(28, 4, ['.444..', '.555..', '.344..', '34443.', '4444.3', '4444.3', '34433.', '.333..'], {q: C('rust', int(q)) for q in '345'}), line=('timber', 1))
    at = candle(c, 7, 13, 4, frame)
    return c, at


def post_training():
    """Somebody to hit, in a scarf he knitted for it. The mug at its foot is still warm: he brings one after."""
    c, yy, xx, cx, y1 = piece(1, 1, 26, 3)
    c.rect(4, y1 - 2, 19, y1, C('timber', 2)); c.rect(4, y1 - 2, 19, y1 - 2, C('timber', 4)); c.rect(4, y1, 19, y1, C('timber', 0))
    for i, t in enumerate((4, 3, 3, 2, 1)):
        c.rect(9 + i, 30, 9 + i, y1 - 3, C('timber', t))
    c.line(8, y1 - 3, 9, y1 - 8, C('timber', 3)); c.line(15, y1 - 3, 14, y1 - 8, C('timber', 1))
    body = (np.abs(xx - 11.5) <= 5.4 + 1.2 * np.sin((yy - 14) / 5.)) & (yy >= 13) & (yy <= 31)            # sacking, stuffed, sewn up often
    f = (xx - 11.5) / 6.
    c.fill(body, 'canvas', np.where(f < -.6, 5, np.where(f < .3, 4, np.where(f < .7, 3, 2)))); c.fill(body & (yy == 31), 'canvas', 2)
    for y in (18, 27):
        c.fill(body & (yy == y), 'hide', 3); c.fill(body & (yy == y + 1), 'canvas', 2)
    c.map(7, 21, ['.11.', '1331', '1331', '.11.'], {'1': C('hide', 2), '3': C('woad', 3)}); c.map(12, 22, ['1.1.1', '1.1.1'], {'1': C('hide', 2)})   # a patch, a seam
    head = np.hypot(xx - 11.5, (yy - 7) * 1.04) < 5.2
    c.fill(head, 'canvas', np.where((xx - 11.5) + (yy - 7) < -3, 5, np.where((xx - 11.5) + (yy - 7) < 3, 4, 3)))
    c.rect(8, 6, 15, 6, C('canvas', 3)); c.map(6, 1, ['..uuuuuu..', '.uUUUUUuu.', 'uuuuuuuuuu'], {'u': C('hide', 2), 'U': C('hide', 3)})                              # a straw head under his second-best hat; no face, he asked it
    lay(c, lambda n: (n.rect(6, 12, 17, 14, C('madder', 2)), n.rect(6, 12, 17, 12, C('madder', 3)), [n.rect(x, 12, x, 14, C('ivory', 3)) for x in (8, 12, 16)], n.map(14, 14, ['rrw', 'www', 'rrr', 'www', 'rrr', 'w.w'], {'r': C('madder', 2), 'w': C('ivory', 3)})), line=('madder', 0))
    lay(c, lambda n: (n.rect(17, 19, 21, 20, C('timber', 3)), n.rect(17, 19, 21, 19, C('timber', 4)), n.line(21, 21, 21, 8, C('drift', 4))), line=('soil', 0))   # its one arm, with a lath for a sword
    lay(c, lambda n: n.map(1, y1 - 5, ['4443.', '34432', '3443.', '.222.'], {q: C('woad', int(q)) for q in '234'}), line=('soil', 0))
    return stand(c, 1, 1)


def bed_bram():
    """Made to a soldier's measure, and he was measured on the day he slouched. Two socks, drying over the end."""
    c, y1, x1 = bed_frame(8)
    pillow(c, 4, 10, x1 - 2, 15); c.rect(3, 16, x1 - 1, 19, C('pallor', 4)); c.rect(3, 19, x1 - 1, 19, C('pallor', 2)); c.rect(3, 16, 10, 16, C('pallor', 5))
    blanket(c, 3, 20, x1 - 1, y1 - 6, 'moss', 1, 11, 3, ('straw', 2))
    footboard(c, y1, x1)
    lay(c, lambda n: [n.map(x, y1 - 8, ['rrr', '555', '555', '554', '4444'] if x < 9 else ['rrr', '555', '555', '554', '.444'], {'5': C('pallor', 5), '4': C('pallor', 3), 'r': C('madder', 3)}) for x in (5, 11)], line=('timber', 0))
    return stand(c, 1, 2)


def covers_bram():
    return bedclothes(bed_bram, 5, 16, 21, 34, ('pallor', 4))


def box_feet():
    """Where the bed goes on: a box, a cushion, and two hollows in it."""
    c, yy, xx, cx, y1 = piece(1, 1, 3)
    top(c, 2, 8, 15, 11, 163, 1, 'timber', 3); c.rect(2, 12, 15, y1, C('timber', 2)); c.rect(2, 12, 15, 12, C('timber', 4)); c.rect(2, 16, 15, 16, C('timber', 1)); c.rect(2, y1, 15, y1, C('timber', 0)); c.rect(2, 12, 2, y1, C('timber', 3))
    lay(c, lambda n: (n.rect(3, 3, 14, 9, C('moss', 3)), n.rect(2, 4, 15, 8, C('moss', 3)), n.rect(3, 3, 13, 3, C('moss', 4)), n.rect(4, 5, 13, 7, C('moss', 2)), n.rect(6, 6, 11, 7, C('moss', 1)), n.rect(3, 9, 14, 9, C('moss', 1))), line=('moss', 0))
    return stand(c, 1, 1)


def mat_rush():
    """Rushes, plaited square. The dog had it made."""
    w, h = 56, 34
    c = Cel(w + 2, h + 2)
    yy, xx = grid_of(c)
    m = (xx >= 2) & (xx <= w - 1) & (yy >= 2) & (yy <= h - 1)
    ex, ey = np.minimum(xx - 2, w - 1 - xx), np.minimum(yy - 2, h - 1 - yy)
    e = np.minimum(ex, ey)
    block = ((xx - 2) // 6 + (yy - 2) // 6) % 2 == 0
    c.fill(m, 'canvas', np.where(block, np.where(yy % 6 == 1, 2, 3), np.where(xx % 6 == 1, 2, 3)))
    c.fill(m & (e < 4), 'canvas', 2); c.fill(m & (e < 4) & ((np.where(ey < ex, xx, yy) + e) % 6 < 3), 'moss', 2); c.fill(m & (e == 4), 'canvas', 1); c.fill(m & (yy == h - 1), 'soil', 1)
    return c, {'foot': [c.w // 2, c.h - 1], 'cells': [4, 2], 'flat': True}


def brams():
    fires, tables = [hearth_bram(i) for i in range(4)], [table_bram(i) for i in range(4)]
    goat, facts = hang([hatch_goat(i) for i in range(4)], 2, fps=2)
    return {'hearth_bram': stand([c for c, _ in fires], 3, 1, flame=[24, 42], burns='hearth', candles=[fires[0][1]]), 'hatch_goat': (goat, dict(facts, panes=[8, 8, 6, 14])), 'ladder_scythe': ladder_scythe(), 'roots_mugs': roots_mugs(),
            'cushion_lean': cushion_lean(), 'window_round': window_round(), 'table_bram': stand([c for c, _ in tables], 2, 2, flame=tables[0][1]), 'post_training': post_training(), 'bed_bram': bed_bram(), 'covers_bram': covers_bram(), 'box_feet': box_feet(), 'mat_rush': mat_rush()}


# ---- Old Tomas's: a workshop somebody sleeps in


def log_wall(c):
    """Round logs, laid by him and his father; moss in the joints, a knot where a branch was, and the bark left on where nobody would look."""
    g = rng(171)
    c.rect(0, 5, c.w - 1, 31, C('cocoa', 0))
    for k, y in enumerate((5, 13, 21)):
        x = -int(g.integers(0, 60))
        while x < c.w:
            n = int(g.integers(110, 190)); t = int(g.choice([0, 0, -1]))
            for j, q in enumerate((3, 4, 5, 4, 3, 3, 2, 0)):                  # as round as they grew
                c.rect(x, y + j, min(c.w - 1, x + n - 1), y + j, C('oak', max(0, q + (t if j < 7 else 0))))
            rooms.strokes(c, max(0, x + 2), y + 1, min(c.w - 1, x + n - 4), y + 6, int(g.integers(9999)), 90, (10, 26), .3)
            c.rect(x + n - 1, y, x + n - 1, y + 6, C('oak', 0)); c.rect(x + n - 2, y + 1, x + n - 2, y + 6, C('oak', 2)); c.rect(x + n, y + 1, x + n, y + 5, C('oak', 5))
            for a in (int(x + g.integers(14, 50)), int(x + g.integers(60, n - 12))):
                c.map(a, y + 2, ['.222.', '24442', '.222.'], {'2': C('oak', 2), '4': C('oak', 1)})
            x += n
        for _ in range(8):                                                    # moss, where the draught used to be
            a = int(g.integers(8, c.w - 16)); c.rect(a, y + 7, a + int(g.integers(4, 13)), y + 7, C('moss', 2)); c.rect(a + 2, y + 6, a + 4, y + 6, C('moss', 3))
        for x in (0, c.w - 9):                                                # the ends of the side walls' logs, halved into these
            c.map(x, y, ['.555555..', '55444443.', '54433443.', '54344343.', '54344343.', '54433443.', '.4333332.', '..00000..'], {q: C('pale' if q in '54' else 'oak', {'5': 4, '4': 3, '3': 3, '2': 1, '0': 0}[q]) for q in '54320'})
    c.shade(grid_of(c)[0] == 5, -1)
    skirting(c, 'oak', 2); plate(c, 19, 'oak', 3)


def new_boards(c, worn):
    """He laid it himself, out of what was left of everybody's roof: pale boards, a pencil line nobody rubbed out, sawdust in the seams."""
    boards(c, 173, [('oak', 4), ('oak', 4), ('hide', 4)], (10, 13), (56, 110), worn, .3)
    yy, xx = grid_of(c)
    g = rng(177)
    for k in range(70):
        a, r = g.random() * 6.3, g.random() ** .7
        x, y = round(152 + np.cos(a) * r * 60), round(36 + np.sin(a) * r * 20)
        c.rect(x, y, x + int(g.integers(0, 4)), y, C('pale', 4 if k % 3 else 5))


def stairs_nowhere():
    """The finest thing he ever made. The upstairs is planned for spring; somebody has already left their slippers for it."""
    c, yy, xx, cx, y1 = piece(3, 2, 30)
    n = 6
    at = [(4 + k * 7, y1 - 6 - k * 8) for k in range(n)]
    for k, (x, y) in enumerate(at):                                           # the side, a step at a time
        deep = min(y1, y + 15) if k else y1
        c.rect(x, y + 3, x + 7, deep, C('chestnut', 2)); c.rect(x, y + 3, x, deep, C('chestnut', 3)); c.rect(x, deep, x + 7, deep, C('chestnut', 0)); c.rect(x, deep - 1, x + 7, deep - 1, C('chestnut', 1))
        if k:
            c.rect(x + 2, y + 6, x + 5, y + 10, C('chestnut', 1)); c.rect(x + 2, y + 6, x + 5, y + 6, C('chestnut', 0)); c.rect(x + 3, y + 10, x + 5, y + 10, C('chestnut', 3))
    x, y = at[-1]
    c.rect(x + 8, y + 3, x + 9, y + 12, C('chestnut', 1)); c.rect(x + 8, y + 3, x + 8, y + 9, C('pale', 4)); c.dot(x + 9, y + 5, C('pale', 4)); c.dot(x + 9, y + 9, C('pale', 5))   # sawn off, for now
    for x, y in at:
        c.rect(x - 1, y, x + 9, y + 2, C('chestnut', 4)); c.rect(x - 1, y, x + 9, y, C('chestnut', 5)); c.rect(x - 1, y + 2, x + 9, y + 2, C('chestnut', 1)); c.rect(x + 2, y + 1, x + 6, y + 1, C('tan', 4))
    lay(c, lambda k: k.map(at[-1][0] + 1, at[-1][1] - 3, ['.33.33.', '3443443', '2222222'], {q: C('madder', int(q)) for q in '234'}), line=('chestnut', 0))   # the slippers
    for k, (x, y) in enumerate(at[:-1]):                                      # turned balusters
        for q in (x + 2, x + 6):
            r = y - 9 - (q - x - 2) * 8 // 7
            c.rect(q, r, q, y - 1, C('tan', 4)); c.rect(q + 1, r, q + 1, y - 1, C('chestnut', 1)); c.dot(q - 1, r + 6, C('tan', 3)); c.dot(q + 1, r + 6, C('chestnut', 2)); c.dot(q - 1, y - 2, C('tan', 3))
    x0, y0 = at[0][0] - 1, at[0][1] - 12
    for i in range(34):                                                       # the rail, rubbed by one hand, going up
        y = y0 - round(i * 8 / 7)
        c.rect(x0 + i, y, x0 + i, y + 2, C('chestnut', 3)); c.dot(x0 + i, y, C('chestnut', 5)); c.dot(x0 + i, y + 3, C('chestnut', 0))
    c.map(x0 + 33, y0 - 40, ['.44.', '4554', '3..4', '..43'], {q: C('chestnut', int(q)) for q in '345'})
    lay(c, lambda k: (k.rect(1, y0 + 2, 4, y1, C('chestnut', 3)), k.rect(1, y0 + 2, 1, y1, C('chestnut', 5)), k.rect(4, y0 + 2, 4, y1, C('chestnut', 1)), k.rect(0, y0 + 9, 5, y0 + 10, C('chestnut', 4)), k.rect(0, y1 - 5, 5, y1 - 4, C('chestnut', 4)),
                      k.map(0, y0 - 5, ['..44..', '.4554.', '455543', '.4433.', '444443', '.3322.', '..32..'], {**{q: C('chestnut', int(q)) for q in '2345'}})), line=('chestnut', 0))   # the newel: an acorn, his mark
    whole = Cel(c.w, c.h); whole.put(c, 1, 0)
    return stand(whole, 3, 2)


def bench_joiner(frame):
    """Beech, a hand thick, and older than he admits. Whatever leaves here straight was held in that vice."""
    c, yy, xx, cx, y1 = piece(4, 1, 20)
    for x in (6, 54):
        leg(c, x, 22, y1, 6, 'timber', 2)
    c.rect(12, 25, 53, y1 - 6, C('cocoa', 0)); c.rect(8, y1 - 6, 58, y1 - 4, C('timber', 2)); c.rect(8, y1 - 6, 58, y1 - 6, C('timber', 4))
    for x, w, ramp, t in ((14, 18, 'pale', 3), (18, 22, 'oak', 4), (30, 16, 'pale', 2)):                 # what he is keeping for something good
        y = {14: y1 - 8, 18: y1 - 10, 30: y1 - 12}[x]
        c.rect(x, y, x + w, y + 1, C(ramp, t)); c.rect(x, y, x + w, y, C(ramp, t + 1)); c.rect(x + w, y, x + w, y + 1, C(ramp, t + 1))
    top(c, 2, 13, 63, 19, 181, 4, 'tan', 3, (30, 44)); worn(c, 2, 63, 19, 11)
    for x in (24, 36, 48):
        c.dot(x, 17, C('timber', 0)); c.dot(x + 1, 17, C('timber', 1))
    lay(c, lambda n: (n.rect(2, 20, 11, 30, C('chestnut', 3)), n.rect(2, 20, 11, 20, C('chestnut', 5)), n.rect(11, 21, 11, 30, C('chestnut', 1)), n.rect(5, 24, 8, 27, C('chestnut', 1)), n.rect(5, 24, 7, 26, C('chestnut', 4)), n.line(2, 29, 11, 23, C('drift', 4))), line=('timber', 0))
    lay(c, lambda n: n.map(4, 5, ['.44.', '4553', '.43.', '.53.', '4553', '.43.', '.43.', '.53.', '4553', '.43.', '.43.', '.42.', '.42.', '.42.', '.42.'], {q: C('pale', int(q)) for q in '2345'}), line=('timber', 0))   # a leg, turned, held upright: the fourth
    lay(c, lambda n: (n.rect(16, 15, 41, 17, C('pale', 4)), n.rect(16, 15, 41, 15, C('pale', 5)), n.rect(16, 17, 41, 17, C('pale', 2))), line=('timber', 0))    # the board, the plane on it, and what it takes off
    lay(c, lambda n: n.map(27, 8, ['....bb.....', '...bbb..4..', '.44ab.444..', '45555444433', '44444444432', '33333333322'], {q: C('chestnut', int(q)) for q in '2345'} | {'a': C(IRON, 4), 'b': C(IRON, 3)}), line=('timber', 0))
    c.map(20, 9, ['.555.', '5..45', '5.4.4', '.4.44', '..44.', '.44..'], {'5': C('pale', 5), '4': C('pale', 4)}); c.map(38, 20, ['.45', '4.4', '4..', '.44'], {'5': C('pale', 5), '4': C('pale', 4)})
    lay(c, lambda n: n.map(44, 10, ['.4444.', '455543', '433332', '433332', '.3322.'], {q: C('copper', int(q)) for q in '2345'}), line=('timber', 0)); c.line(47, 9, 50, 3, C('drift', 4)); c.line(48, 9, 51, 3, C('drift', 2))   # glue, and its brush
    lay(c, lambda n: lantern(n, 55, 6, frame), line=('timber', 0))
    c.map(12, 21, ['5..', '45.', '.4.'], {'5': C('pale', 5), '4': C('pale', 4)})
    return c, [58, 12]


def board_tools():
    """Each has its place, and its place is drawn round it. One place is empty: that one is in the block by the door, where he left it."""
    c = Cel(66, 34)
    yy, xx = np.mgrid[0:34, 0:66]
    c.rect(2, 4, 63, 29, C('drift', 4)); c.rect(2, 4, 63, 4, C('drift', 5)); c.rect(2, 29, 63, 29, C('drift', 2)); c.rect(63, 5, 63, 29, C('drift', 2))
    for y in (12, 21):
        c.rect(2, y, 63, y, C('drift', 3))
    tools = Cel(66, 34)
    st = {'5': C('mist', 5), '4': C('mist', 3), '3': C('slate', 3), '2': C('slate', 2), 'a': C('chestnut', 4), 'b': C('chestnut', 3), 'c': C('chestnut', 1), 'g': C('gilt', 3)}
    tools.map(5, 7, ['aab.................', 'a.bb5555555555555555', 'a.bc4444444444444444', 'aabc333333333333333.', '.cc...3.3.3.3.3.3...'], st)               # the saw
    tools.map(31, 7, ['4555543', '4444432', '..ab...', '..ab...', '..ab...', '..ab...', '..ab...', '..ab...', '..bc...'], st)                                                    # the hammer
    for x, n in ((5, 6), (10, 7), (15, 9), (20, 10)):                         # chisels, by size
        tools.rect(x, 15, x + 2, 18, C('chestnut', 4)); tools.rect(x + 2, 15, x + 2, 18, C('chestnut', 2)); tools.rect(x, 19, x + 2, 19, C('gilt', 3)); tools.rect(x + 1, 20, x + 1, 14 + n, C('mist', 4)); tools.rect(x + 2, 20, x + 2, 14 + n, C('slate', 3))
    tools.map(29, 19, ['bb5555555555', 'bc3333333333', 'bc..........', 'bc..........', 'bc..........', 'bc..........', 'bc..........'], st)                                   # the square
    tools.map(52, 7, ['...bb...', '..b..b..', '..b..b..', '..bc.b..', '...bcb..', '...4....', '...4....', '...43...', '...4....', '...43...', '...4....'], st)                          # the brace
    lay(c, lambda n: n.put(tools, 0, 0), line=('soot', 1))
    axe = Cel(66, 34)                                                         # the axe's place: a line, and nothing in it
    axe.map(41, 7, ['.ooooo..', 'ooooooo.', 'ooooooo.', '.ooo.oo.', '.....oo.', '.....oo.', '.....oo.', '.....oo.', '.....oo.', '.....oo.', '......oo', '......oo', '......oo', '.......o'], {'o': C('soot', 1)})
    m = axe.a
    c.fill(grow(m) & ~m, 'soot', 1); c.fill(m, 'drift', 5)
    for x in (3, 62):
        for y in (5, 28):
            c.dot(x, y, C(IRON, 2))
    return c


def window_hearts():
    """Red shutters folded back, a heart cut in each: his wife's idea. He cuts it into everything now."""
    c = Cel(34, 34)
    c.rect(8, 5, 25, 21, C('oak', 3)); c.rect(8, 5, 25, 5, C('oak', 5)); c.rect(25, 6, 25, 21, C('oak', 1)); c.rect(10, 7, 23, 19, C('oak', 1))
    for j in range(3):
        for i in range(2):
            day, night = ((('ice', 4), ('blue', 0)), (('mist', 4), ('blue', 1)), (('leaf', 4), ('ink', 2)))[j] if (i + j) % 2 else ((('mist', 4), ('blue', 1)), (('ice', 3), ('blue', 0)), (('leaf', 3), ('blue', 0)))[j]
            for y in range(8 + j * 4, 11 + j * 4):
                for x in range(11 + i * 7, 16 + i * 7):
                    c.dot(x, y, C(*day)); c.glow[y, x] = C(*night)
    c.map(12, 8, ['..w', '.w.', 'w..'], rooms.GLASS_IN); c.map(19, 12, ['.w', 'w.'], rooms.GLASS_IN)
    for x in (2, 26):
        c.rect(x, 6, x + 5, 20, C('madder', 3 if x == 2 else 2)); c.rect(x, 6, x + 5, 6, C('madder', 4)); c.rect(x + 5, 7, x + 5, 20, C('madder', 1)); c.rect(x, 20, x + 5, 20, C('madder', 1)); c.rect(x, 16, x + 5, 16, C('madder', 1))
        c.map(x + 1, 9, ['k.k', 'kkk', '.k.'], {'k': C('cocoa', 0)})
    c.rect(6, 21, 27, 23, C('oak', 4)); c.rect(6, 21, 27, 21, C('oak', 5)); c.rect(6, 23, 27, 23, C('oak', 1))
    lay(c, lambda n: n.map(19, 14, ['.g.g.', 'gGgGg', '.gGg.', '34443', '.333.'], {'g': C('moss', 2), 'G': C('moss', 4), '4': C('pale', 4), '3': C('pale', 2)}), line=('oak', 0))
    cel, facts = hang(c, 2)
    return cel, dict(facts, panes=[13, 10, 12, 11])


def doors_leaning():
    """The village's spare doors: one that swelled, one that shrank, one with a heart for a house that has yet to be asked for."""
    c, yy, xx, cx, y1 = piece(2, 1, 28, 1)
    def door(n, x, y, w, ramp, t, arch):
        m = (xx >= x) & (xx <= x + w) & (yy >= y + (np.round(((xx - x - w / 2.) / (w / 2.)) ** 2 * 4) if arch else 0)) & (yy <= y1)
        n.fill(m, ramp, t)
        for k in range(x + 4, x + w, 4):
            n.fill(m & (xx == k), ramp, t - 1)
        n.fill(m & ~move(m, 1, 0), ramp, t + 1); n.fill(m & ~move(m, 0, 1), ramp, t + 2); n.fill(m & ~move(m, -1, 0), ramp, max(0, t - 2)); n.fill(m & (yy >= y1 - 1), ramp, max(0, t - 2))
        for z in (y + 9, y1 - 8):
            n.rect(x + 1, z, x + w - 5, z + 1, C(IRON, 2)); n.rect(x + 1, z, x + w - 6, z, C(IRON, 4))
    lay(c, lambda n: door(n, 17, 2, 16, 'water', 1, True), line=('ink', 0))
    lay(c, lambda n: (door(n, 9, 6, 14, 'madder', 2, False), n.map(18, 26, ['98', '87'], K)), line=('ink', 0))
    lay(c, lambda n: (door(n, 1, 12, 13, 'pine', 2, False), n.map(5, 25, ['k.k', 'kkk', '.k.'], {'k': C('ink', 0)}), n.map(11, 29, ['9', '8'], K)), line=('ink', 0))
    return stand(c, 2, 1)


def chair_three():
    """Three legs, and it leans on the fourth all the same: that one is in the vice."""
    c, yy, xx, cx, y1 = piece(1, 1, 13, 1)
    def col(n, x, a, b, t):                                                   # it all tips towards where the leg isn't
        d = (x - 3) // 5
        n.rect(x, a + d, x, b + d, C('pale', t))
    def chair(n):
        for x, y in ((7, 23), (12, 24)):                                      # the two at the back
            n.rect(x, 19, x, y, C('pale', 2)); n.rect(x + 1, 19, x + 1, y, C('pale', 1))
        n.rect(3, 19, 4, y1, C('pale', 4)); n.rect(4, 19, 4, y1, C('pale', 2))                            # and the one at the front
        for x in range(4, 16):
            if x in (4, 5, 14, 15):
                col(n, x, 1, 11, 5 if x in (4, 14) else 3)
            else:
                for y, t in ((2, 5), (3, 4), (4, 4), (5, 4), (6, 2)):
                    col(n, x, y, y, t)
        for x in range(3, 17):
            for y, t in ((12, 3), (13, 4), (14, 4), (15, 4), (16, 5), (17, 3), (18, 2)):
                col(n, x, y, y, t - (x == 16 and y > 12))
        n.map(8, 4, ['k.k', 'kkk', '.k.'], {'k': C('cocoa', 1)})
    lay(c, chair, line=('cocoa', 0))
    return stand(c, 1, 1)


def chair_tomas():
    """Three legs, and not a wobble between them: the hero's (tale_joinery_1). The heart is the same one."""
    c, yy, xx, cx, y1 = piece(1, 1, 13, 1)
    def chair(n):
        for x in (4, 14):                                                     # the two at the back
            n.rect(x, 19, x + 1, y1 - 3, C('pale', 3)); n.rect(x + 1, 19, x + 1, y1 - 3, C('pale', 1))
        n.rect(9, 19, 11, y1, C('pale', 4)); n.rect(9, 19, 9, y1, C('pale', 5)); n.rect(11, 19, 11, y1, C('pale', 2))      # and the one at the front
        n.rect(5, 23, 14, 24, C('pale', 3)); n.rect(5, 24, 14, 24, C('pale', 1)); n.rect(9, 22, 11, 25, C('pale', 4))
        for x in (4, 14):
            n.rect(x, 1, x + 1, 12, C('pale', 5)); n.rect(x + 1, 2, x + 1, 12, C('pale', 3))
        for y, t in ((2, 5), (3, 4), (4, 4), (5, 4), (6, 2), (9, 4), (10, 2)):
            n.rect(6, y, 13, y, C('pale', t))
        for y, t in ((12, 3), (13, 4), (14, 4), (15, 4), (16, 5), (17, 3), (18, 2)):
            n.rect(2 + (y < 14), y, 17 - (y < 14), y, C('pale', t))
        n.map(8, 3, ['k.k', 'kkk', '.k.'], {'k': C('cocoa', 1)})
    lay(c, chair, line=('cocoa', 0))
    return stand(c, 1, 1)


def cradle():
    """The best joints in the house, and nobody has ordered it. The quilt is new."""
    c, yy, xx, cx, y1 = piece(2, 1, 12)
    r = np.hypot((xx - 16.5) / 16., (yy - (y1 - 17)) / 17.)                   # the rockers
    rock = (r < 1) & (r > .86) & (yy > y1 - 5)
    c.fill(rock, 'chestnut', 3); c.fill(rock & (yy == y1), 'chestnut', 1)
    c.rect(6, 12, 28, y1 - 3, C('chestnut', 3)); c.rect(6, 12, 28, 12, C('chestnut', 5)); c.rect(6, y1 - 3, 28, y1 - 3, C('chestnut', 0)); c.rect(6, y1 - 4, 28, y1 - 4, C('chestnut', 1))
    for x in range(8, 28, 4):                                                 # hearts all along it
        c.map(x, 17, ['k.k', 'kkk', '.k.'], {'k': C('chestnut', 1)})
    c.rect(6, 8, 27, 11, C('pallor', 4)); c.rect(8, 7, 26, 7, C('pallor', 5)); c.rect(14, 8, 27, 11, C('woad', 3)); c.rect(14, 8, 27, 8, C('woad', 4)); c.rect(18, 8, 19, 11, C('pallor', 4)); c.rect(24, 8, 25, 11, C('pallor', 4)); c.rect(14, 11, 27, 11, C('woad', 2)); c.rect(12, 8, 13, 11, C('pallor', 3))
    head = (xx >= 2) & (xx <= 7) & (yy >= 1 + np.abs(xx - 4.5) * .8) & (yy <= y1 - 3)
    foot = (xx >= 27) & (xx <= 31) & (yy >= 6 + np.abs(xx - 29) * .8) & (yy <= y1 - 3)
    for m in (head, foot):
        c.fill(grow(m) & ~m & c.a, 'chestnut', 0); c.fill(m, 'chestnut', 4); c.fill(m & ~move(m, 1, 0), 'chestnut', 5); c.fill(m & ~move(m, -1, 0), 'chestnut', 2)
    c.map(4, 6, ['.4', '44', '.4', '44', '.4'], {'4': C('chestnut', 2)})
    return stand(c, 2, 1)


def stove_belly(frame):
    """It burns what he spoils. It has not had a warm winter since the boy got good."""
    c, yy, xx, cx, y1 = piece(1, 1, 34, 4)
    cx = 12.5
    c.rect(1, y1 - 2, 24, y1, C('boulder', 3)); c.rect(1, y1 - 2, 24, y1 - 2, C('boulder', 5)); c.rect(1, y1, 24, y1, C('boulder', 1)); c.rect(9, y1 - 1, 9, y1, C('boulder', 1)); c.rect(18, y1 - 1, 18, y1, C('boulder', 1))
    for i, t in enumerate((4, 3, 2, 1, 0)):
        c.rect(10 + i, 1, 10 + i, 20, C(IRON, t))
    for y in (3, 12):
        c.rect(9, y, 15, y + 1, C(IRON, 3)); c.rect(9, y, 13, y, C(IRON, 4)); c.rect(9, y + 2, 15, y + 2, C(IRON, 0))
    half = 4.5 + 5.6 * np.sin(np.pi * np.clip((yy - 17) / 30., 0, 1)) ** .8
    body = (yy >= 20) & (yy <= y1 - 6) & (np.abs(xx - cx) <= half)
    f = (xx - cx) / half
    c.fill(body, IRON, np.where(f < -.7, 4, np.where(f < -.3, 3, np.where(f < .5, 2, np.where(f < .8, 1, 0)))))
    c.rect(6, 19, 19, 20, C(IRON, 3)); c.rect(6, 19, 19, 19, C(IRON, 5)); c.rect(6, 21, 19, 21, C(IRON, 0)); c.rect(4, y1 - 7, 21, y1 - 6, C(IRON, 3)); c.rect(4, y1 - 7, 21, y1 - 7, C(IRON, 4))
    for x in (5, 18):
        c.map(x, y1 - 5, ['dcb', '.cb', '.dc'] if x > 9 else ['dcb', 'dc.', 'cb.'], K)
    door = (np.abs(xx - cx) <= 5.4) & (yy >= 27) & (yy <= 37)
    c.fill(grow(door), IRON, 0); c.fill(door, 'ink', 0)
    q = np.hypot((xx - cx) / 6, (yy - 38) / 9)
    for r, t in ((1.0, 0), (.8, 1), (.55, 2)):
        m = door & (q < r); c.fill(m, 'ember', t); c.glow = np.where(m, C('ember', t), c.glow)
    coals(c, 8, 17, 35, 37, frame, 13); fire(c, cx, 36, frame, .5)
    for x in (10, 15):
        c.rect(x, 27, x, 37, C(IRON, 1))
    for x in (8, 12, 16):                                                     # the slits under it
        c.rect(x, 40, x + 1, 40, C('ember', 3)); c.glow[40, x:x + 2] = C('ember', 3)
    lay(c, lambda n: n.map(15, 12, ['..55.', '.5..5', '44443', '43332', '43332', '.332.'], {q: C('rust', int(q)) for q in '2345'}), line=(IRON, 0))
    return c


def bed_logs():
    """Four posts with the bark on, and a heart he began to carve the year they married. She said the left half was plenty."""
    c, y1, x1 = bed_frame(12, 0, 'oak')
    c.rect(3, 4, 16, 14, C('oak', 4)); c.rect(3, 4, 16, 4, C('oak', 5)); c.rect(3, 14, 16, 14, C('oak', 1))
    c.map(5, 5, ['.44...33.', '4444.3..3', '44444...3', '44444...3', '.4444..3.', '..444.3..', '...443...', '....4....'], {'4': C('oak', 1), '3': C('oak', 3)})
    for x in (2, x1 - 1):
        c.rect(x, 1, x + 1, y1, C('cocoa', 2)); c.rect(x, 1, x, y1, C('cocoa', 4)); c.rect(x, 1, x + 1, 1, C('pale', 4))
        for y in range(6, y1, 7):
            c.dot(x, y, C('cocoa', 1))
    pillow(c, 4, 14, x1 - 2, 19); c.rect(3, 20, x1 - 1, 22, C('pallor', 4)); c.rect(3, 22, x1 - 1, 22, C('pallor', 2)); c.rect(3, 20, 10, 20, C('pallor', 5))
    patches = [('rust', 3), ('canvas', 4), ('moss', 2), ('straw', 3), ('madder', 2), ('canvas', 3)]
    for y in range(23, y1 - 5):                                               # a quilt of squares
        for x in range(3, x1):
            ramp, t = patches[((x - 3) // 5 + (y - 23) // 5 * 2) % len(patches)]
            edge = (x - 3) % 5 == 4 or (y - 23) % 5 == 4
            c.dot(x, y, C(ramp, max(0, t - edge + (x < 6) - (x > x1 - 4))))
    footboard(c, y1, x1, 'oak'); c.map(8, y1 - 5, ['k.k', 'kkk', '.k.'], {'k': C('oak', 0)})
    return stand(c, 1, 2)


def covers_logs():
    return bedclothes(bed_logs, 5, 16, 25, 40, ('pallor', 4))


CURLS = [['.55.', '5..4', '5.44', '.44.'], ['.55', '5.4', '4..', '.44'], ['55..', '.45.', '..45', '..4.'], ['.5.', '5.4', '.44'], ['.555.', '5...4', '4.44.', '.4...'], ['5.', '45', '.4']]


def curls(c, m, seed, n):
    """Shavings by the handful inside `m`: the ones underneath in the dark, the last ones on top."""
    g = rng(seed)
    ys, xs = np.nonzero(m)
    for k in range(n):
        i = int(g.integers(0, len(ys)))
        deep = k * 3 // n
        rows = CURLS[int(g.integers(0, len(CURLS)))]
        c.map(int(xs[i]) - 1, int(ys[i]) - 1, rows, {'5': C('pale', 3 + deep), '4': C('pale', 2 + (deep > 0))}, g.random() < .5)


def shavings():
    """Ankle-deep, and in one corner only."""
    c = Cel(66, 36)
    yy, xx = np.mgrid[0:36, 0:66]
    d = np.hypot((xx - 2) / 58., (yy - 33) / 32.) + (noise(36, 66, 191, 8, 4) - .5) * .34
    heap = (d < .62) & (xx > 2) & (yy > 3) & (xx < 62) & (yy < 33)
    c.fill(heap, 'pale', 2); c.fill(heap & ~move(heap, 0, -1), 'pale', 1); c.fill(heap & (d < .4), 'pale', 3)
    curls(c, (d < .66) & (xx > 4) & (yy > 4) & (xx < 58) & (yy < 30), 193, 120)
    curls(c, (d < 1.02) & (d > .6) & (xx > 4) & (yy > 4) & (xx < 58) & (yy < 30), 197, 16)
    return c, {'foot': [33, 35], 'cells': [4, 2], 'flat': True}


def bed_shavings():
    """Why the corner is so deep: he sleeps in it. He has a house of his own, and this is softer."""
    c, yy, xx, cx, y1 = piece(1, 2, 2, 2)
    m = (np.hypot((xx - cx - .5) / 10., (yy - 18) / 16.6) + (noise(c.h, c.w, 199, 5, 4) - .5) * .16) < .96
    m &= (yy > 1) & (yy < y1) & (xx > 0) & (xx < c.w - 1)
    c.fill(m, 'pale', 3); c.fill(m & ~move(m, 0, -2), 'pale', 1); curls(c, m & move(m, 2, 2) & move(m, -2, -2), 201, 60)
    c.rect(5, 6, 16, 11, C('chestnut', 3)); c.rect(5, 6, 15, 6, C('chestnut', 5)); c.rect(5, 11, 16, 11, C('chestnut', 1)); c.rect(9, 7, 9, 10, C('chestnut', 1)); c.rect(13, 7, 13, 10, C('chestnut', 1))   # his coat, rolled
    blanket(c, 4, 17, 17, 31, 'fen', 2, 13, 2, ('canvas', 3)); c.rect(4, 15, 17, 16, C('pallor', 4)); c.rect(4, 16, 17, 16, C('pallor', 2))
    return stand(c, 1, 2)


def covers_shavings():
    return bedclothes(bed_shavings, 6, 19, 18, 33, ('pallor', 4))


def desk_bills(frame):
    """A spike, and on it a season of bills; the drawer is for the ones he hasn't had the heart to open."""
    c, yy, xx, cx, y1 = piece(2, 1, 17)
    for x in (3, 27):
        leg(c, x, 24, y1, 4, 'oak', 2)
    c.rect(7, 25, 26, 25, C('cocoa', 0)); top(c, 2, 13, 31, 17, 203, 6, 'oak', 3, (14, 20))
    c.rect(8, 19, 22, 23, C('cocoa', 0)); c.rect(9, 20, 23, 24, C('oak', 3)); c.rect(9, 20, 23, 20, C('oak', 5)); c.rect(9, 24, 23, 24, C('oak', 0)); c.map(15, 22, ['98'], K)   # it won't shut
    c.map(9, 17, ['.4554.544.45', '445445454544', '343443344343'], {q: C('ivory', int(q) - 1) for q in '345'})
    c.rect(8, 3, 8, 6, C(IRON, 4))                                            # the spike
    for k, (x, w) in enumerate(((4, 9), (5, 8), (3, 9), (5, 9), (4, 8))):
        c.rect(x, 14 - k * 2, x + w, 15 - k * 2, C('ivory', 3)); c.rect(x, 14 - k * 2, x + w, 14 - k * 2, C('ivory', 4)); c.rect(x + w, 15 - k * 2, x + w, 15 - k * 2, C('ivory', 1)); c.dot(x + 2 + k, 14 - k * 2, C('madder', 3))
    c.rect(3, 16, 13, 16, C('oak', 1))
    c.map(17, 11, ['..4444444', '.4.22.224', '444444443', '333333333'], {'4': C('ivory', 4), '3': C('ivory', 2), '2': C('slate', 2), '.': C('ivory', 4)}); c.dot(24, 13, C('madder', 3))
    at = candle(c, 28, 15, 4, frame)
    c.map(15, 11, ['.5', '45', '4.', '3.'], {'5': C('pallor', 5), '4': C('pallor', 3), '3': C('ink', 0)}); c.map(14, 14, ['222', '111'], {'2': C('slate', 2), '1': C('slate', 0)})
    return c, at


def pole_lamps():
    """A lamplighter's pole, with its hook and its wick. He was the boy. It is kept oiled, and nobody has asked him why."""
    c, yy, xx, cx, y1 = piece(1, 1, 28, 1)
    def pole(n):
        n.line(15, 6, 7, y1 - 1, C('tan', 4)); n.line(16, 6, 8, y1 - 1, C('tan', 3))
        n.map(13, 1, ['.99..', '9..8.', '...8.', '..98.', '..98.', '..98.'], K); n.map(12, 5, ['+', '-'], {'+': C('amber', 4), '-': C('amber', 2)})
        for y in (17, 30):
            x = round(15 - (y - 6) * 8 / (y1 - 7.)); n.rect(x, y, x + 1, y + 1, C('gilt', 3)); n.dot(x + 1, y + 1, C('gilt', 1))
    lay(c, pole, line=('cocoa', 0))
    return stand(c, 1, 1)


def tomases():
    benches, desks = [bench_joiner(i) for i in range(4)], [desk_bills(i) for i in range(4)]
    return {'stairs_nowhere': stairs_nowhere(), 'bench_joiner': stand([c for c, _ in benches], 4, 1, flame=benches[0][1], reach=88), 'board_tools': hang(board_tools(), 4), 'window_hearts': window_hearts(), 'doors_leaning': doors_leaning(), 'chair_three': chair_three(), 'chair_tomas': chair_tomas(), 'cradle': cradle(),
            'stove_belly': stand([stove_belly(i) for i in range(4)], 1, 1, flame=[12, 33], burns='hearth'), 'bed_logs': bed_logs(), 'covers_logs': covers_logs(), 'shavings': shavings(), 'bed_shavings': bed_shavings(), 'covers_shavings': covers_shavings(),
            'desk_bills': stand([c for c, _ in desks], 2, 1, flame=desks[0][1]), 'pole_lamps': pole_lamps()}


# ---- all of them

LOOKS = {  # its wall, its floor, what the other walls' tops are made of
    'doves': (hull_wall, deck, 'oak'),
    'bees': (lime_wall, honey_floor, 'timber'),
    'meadow': (under_wall, swept_flags, 'moss'),
    'logs': (log_wall, new_boards, 'oak'),
}
SHELLS = {  # look, the room's cells, its fires (px from the inner wall's left end), the cells feet go to, its door's column
    'doves': ('doves', 22, 11, [194], [(10, 3), (14, 4), (5, 4)], 10),
    'bees': ('bees', 22, 12, [18], [(11, 4), (4, 3), (15, 4), (7, 6)], 11),
    'meadow': ('meadow', 18, 11, [72], [(9, 4), (6, 5), (13, 4)], 9),
    'logs': ('logs', 20, 12, [16], [(6, 5), (11, 4), (4, 6), (14, 7)], 6),
}


def everything():
    rooms.LOOKS.update(LOOKS)
    rooms.SHELLS.update(SHELLS)
    return {**{name: rooms.shell(name) for name in SHELLS}, **pips(), **miras(), **brams(), **tomases()}


if __name__ == '__main__':
    pack('indoors_lane', everything())

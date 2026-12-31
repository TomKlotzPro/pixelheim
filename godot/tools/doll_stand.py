"""An armour stand as big as the hero of the pack's page, and their clothes on it with nobody inside: a post of dark oak on a turned
foot, a tailor's bust of linen, a knob for a hat; sleeves that hang empty, helms one sees into, boots side by side on the foot,
gloves over the belt, the weapon straight up in an iron holder, the shield leant on the foot.

The clothes are doll_art.py's, painted with its hands, its legs and its face taken away; it calls this and writes the layers."""
import math
from unittest import mock

import doll_art as d
from doll_art import BRASS, INK, METAL, box, brush, cel, fill, line, near, oval, poly, ramp, stroke

OAK, CANVAS = ramp("b9804f 7d5038 54342f 36222a"), ramp("e2d5bd bdad98 8d7e78 5f5468")
MAIL = ramp("a9a7b8 6b6880 474459 2f2b3e")
DARK = "2c1f2a"  # the inside of what nobody wears
X, FLOOR = 114, 156  # the post's middle; what stands on the ground


def dense(pts):
    """More points on a long straight way, or the brush leaves dots of it."""
    out = list(pts[:1])
    for (x0, y0, *_), (x1, y1, *_) in zip(pts, pts[1:]):
        n = max(1, round(math.dist((x0, y0), (x1, y1)) / 8))
        out += [(x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n) for i in range(1, n + 1)]
    return out


folds_ = d.folds


def folds(p, m, tones, *lines):
    folds_(p, m, tones, *((tone, w, *dense(pts)) for tone, w, *pts in lines))


def ring(p, y, rx, ry, h, tones=OAK, x=X):
    """A turn of the lathe."""
    m = cel(p, set().union(*(oval(x, y + i, rx, ry) for i in range(h + 1))), tones, (1, -.6), 3)
    p.put(oval(x + .6, y - .2, rx - 1.4, ry - .8), tones[1], m)
    p.put({q for q in stroke([(x - rx * .5, y - ry + 1), (x + rx * .3, y - ry + .6), (x + rx * .8, y - ry * .4)])}, tones[0], m)


def post(p, y, low):
    m = cel(p, box(X - 3, y, 6, low - y), OAK, turn=2)
    p.put({q for q in m if q[0] < X - 1}, OAK[2])


def bust(p):
    """With nothing on it."""
    ring(p, 149, 28, 6.4, 3)
    ring(p, 144, 15, 3.8, 2)
    m = cel(p, fill([(109.4, 104, 1), (108, 111), (110.6, 119), (109.4, 129), (107.6, 138), (110, 144, 1), (118, 144, 1), (120.4, 138), (118.6, 129), (117.4, 119), (120, 111), (118.6, 104, 1)]), OAK, turn=3)
    folds(p, m, OAK, (0, 1.6, (117.6, 106), (116, 119), (118.6, 138)), (2, 2.4, (110.6, 106), (111.6, 119), (109.6, 138)))
    ring(p, 119, 5.4, 1.6, 1)
    ring(p, 101.4, 15, 3.6, 2)
    m = cel(p, fill([(105, 50), (100, 55), (98.6, 64), (102.4, 77), (100.6, 89), (99, 100, 1), (106, 103), (115, 104), (124, 103), (129.4, 99.6, 1), (127, 89), (125.4, 77), (129.6, 64), (128.6, 55), (123, 50), (114, 48.4)]), CANVAS, (1, -.7), 5)
    folds(p, m, CANVAS, (2, 5, (102, 56), (104, 70), (104, 98)), (0, 2, (126.6, 56), (126.4, 66), (123.6, 76)), (0, 1.6, (123.6, 86), (125, 92), (126.6, 98)))
    for way in ([(118, 50), (119.6, 64), (118.6, 78), (120, 103)], [(106.6, 52), (107, 66), (108.6, 78), (106.6, 102)]):  # how it was sewn
        line(p, way, CANVAS[3], m)
        p.put({q for q in stroke(d.moved(way, 1, 0)) if q[1] % 4}, CANVAS[0], m)
    cel(p, oval(101.4, 60, 2.6, 5.6), OAK, turn=1)  # where an arm would begin
    tape = cel(p, brush([(101.4, 79.4), (113, 81.6), (126, 78.6)], 3, 3, 3) & m, d.RED[1:] + d.RED[3:], turn=1)
    p.put(oval(119.4, 81, 1.6, 1.8), BRASS[0], tape)
    ring(p, 48, 8.4, 2.4, 2)
    post(p, 21, 47)
    ring(p, 40, 4.6, 1.4, 1)
    cel(p, oval(X, 18, 6.4, 3.8), OAK, turn=2)


def collar(p):
    """Down the neck of it: dark, and the post in it."""
    hole = p.part(oval(X, 50.4, 10, 3.6), DARK, INK)
    p.put({q for q in box(X - 3, 45, 6, 9) & hole if q[1] < 52}, OAK[1])
    p.put({q for q in box(X - 3, 45, 2, 9) & hole if q[1] < 52}, OAK[2])


def mouth(p, x, y, rx=3.6):
    """A sleeve's end, and nothing in it."""
    p.part(oval(x, y, rx, 1.7), DARK, INK)


FAR = [(125, 59), (134, 74), (136.6, 87)]


def far_arm(p, tones, w=(11, 10.5, 7)):
    s = cel(p, brush(FAR, *w), tones, (1, -.6), 3)
    folds(p, s, tones, (2, 2.6, (124, 62), (130, 74), (133, 86)), (3, 1.4, (130, 75), (134, 78), (139, 74)), (3, 1.2, (132, 82), (136, 83), (140, 80)), (0, 1.5, (131, 60), (137, 70), (140, 82)))
    mouth(p, 137, 89.4)
    return s


bracer_ = d.bracer


def bracer(p, tones, far=False):
    if not far:
        bracer_(p, tones)
        return mouth(p, 88, 89)
    m = cel(p, fill([(129.4, 76, 1), (141.4, 74, 1), (141.4, 88.4, 1), (132, 89, 1)]), tones, (1, -.4), 3)
    for y in (78, 84):
        line(p, [(129, y + 1), (142, y)], tones[3], m)
    mouth(p, 136.6, 89)


near_arm_ = d.near_arm


def near_arm(p, *look, **more):
    m = near_arm_(p, *look, **more)
    mouth(p, 87.6, 90)
    return m


def sleeve_end(p, s, tones):
    p.part(oval(85.4, 102, 5.2, 2.4) & s, DARK, INK)


def far_sleeve(p, tones, trim):
    """The other of the near one, as wide, on the far side."""
    s = cel(p, fill([(119, 52), (127, 50.6), (133, 58), (140, 73), (145, 88), (147, 100), (143, 108, 1), (134, 104), (128, 92), (126, 78), (121, 66)]), tones, (1, -.6), 5)
    folds(p, s, tones, (2, 4, (127, 60), (132, 76), (134, 98)), (3, 1.7, (131, 68), (136, 84), (138, 104)), (0, 1.8, (133, 60), (140, 78), (144, 96)))
    cuff = {q for q in s if (q[0], q[1] + 4) not in s and q[1] > 90}
    p.put(cuff, trim[1])
    p.put({q for q in s - cuff if (q[0], q[1] + 1) in cuff}, tones[3])
    p.part(oval(139.4, 102, 4.4, 2.4) & s, DARK, INK)


def skirt(p, *_):
    """Mail under the plates, down to the foot."""
    m = cel(p, fill([(101, 90), (98, 114), (94, 137, 1), (104, 140.6), (115, 141.6), (126, 140.6), (135, 137, 1), (131, 114), (127, 90)]), MAIL, (1, -.5), 5)
    folds(p, m, MAIL, (2, 5, (103, 98), (100, 118), (98, 139)), (3, 2, (108, 100), (105, 122), (104, 141)), (3, 2, (115, 100), (115, 122), (114, 142)), (3, 2, (122, 100), (126, 122), (127, 140)), (0, 2, (127, 98), (130, 116), (133, 136)))
    p.put(d.mail(m), MAIL[3])


def cloak(p, tones, torn=False, sewn=None):
    """Off the shoulders and straight down, spread behind."""
    m = fill([(103, 50), (94, 58), (88, 78), (83, 104), (78, 128), (75, 144, 1), (86, 147), (100, 149, 1), (114, 147.6), (128, 149, 1), (142, 147), (153, 144, 1), (150, 128), (145, 104), (140, 78), (134, 58), (125, 50)])
    if torn:
        for x, y, w, h in ((80, 149, 3, 9), (89, 151, 3, 13), (98, 152, 2.6, 8), (107, 152, 3, 14), (119, 152, 2.6, 10), (130, 152, 3, 13), (141, 151, 2.6, 9), (149, 150, 2.6, 11)):
            m -= poly((x - w, y), (x + w, y), (x + 1, y - h))
    cel(p, m, tones, (1, -.5), 5)
    folds(p, m, tones, (2, 7, (96, 62), (90, 96), (84, 144)), (3, 2, (97, 60), (92, 98), (89, 150)), (3, 2, (92, 74), (86, 108), (80, 148)), (0, 2.2, (94, 90), (90, 116), (85, 146)), (3, 2, (102, 86), (99, 118), (98, 150)),
          (2, 5, (113, 100), (113, 122), (112, 148)), (3, 2, (124, 86), (127, 118), (129, 150)), (0, 2.2, (130, 84), (134, 116), (137, 148)), (3, 2, (133, 66), (140, 104), (145, 150)), (0, 1.8, (136, 66), (145, 108), (150, 142)))
    if tones is d.SHADOW:
        for x, y in ((85, 122), (93, 136), (89, 104), (137, 128), (142, 110)):
            d.star(p, x, y, "d8c8f4", x % 2)
    elif tones is d.OCHRE:
        patch = p.part(poly((83, 118), (92, 116), (94, 126), (85, 128)) & m, tones[2], tones[3])
        p.put({q for q in near(patch) if sum(q) % 3 == 0}, d.PAGE[1], m)
    if sewn:
        sewn(p, m)


# The heads. Under a hat there is nothing but the post; a helm and a hood have a far side, and it is dark between.
def helm_inside(p, shell):
    p.part(fill([(103, 26), (126, 24), (127.6, 34), (125, 43), (118, 46.6), (109, 46), (104, 41)]), DARK, INK)
    p.put(box(X - 3, 36, 6, 11), OAK[2])
    p.put(box(X, 36, 2, 11), OAK[1])


def far_cheek(p, shell):
    m = cel(p, fill([(121, 31, 1), (128, 30, 1), (128, 37), (124.6, 46, 1), (120.6, 44), (122, 38)]), shell[1:] + shell[3:], turn=1)
    p.put({q for q in m if (q[0] - 1, q[1]) not in m}, shell[1])


def hood_inside(p, tones):
    p.part(fill([(110, 24), (123, 20), (130, 28), (130.4, 38), (126, 48), (119, 53), (108, 48), (105, 36)]), DARK, INK)
    p.put(fill([(119, 24), (127, 28), (127.6, 38), (123, 47), (119, 49), (122, 38), (121, 30)]), tones[3])
    cel(p, brush([(121, 20.6), (129, 26.6), (130.4, 37), (126.4, 46.6), (118, 53)], 3.4, 4, 3.4), tones, turn=1)


def pad(p, *_):
    """What a crown rests on: a cushion on the knob."""
    m = cel(p, fill([(99.6, 28), (100, 20), (105, 15), (114, 13), (122.6, 14.6), (127.4, 19.6), (127.6, 26), (114, 31)]), ramp("a84a56 7c2c44 541d38 38152c"), (1, -.8), 4)
    folds(p, m, ["", "", "", "38152c"], (3, 1.3, (106, 16), (104, 22), (105, 28)), (3, 1.3, (114, 14), (114, 21), (114, 29)), (3, 1.3, (121, 15.6), (123, 21), (122, 27)))


BEFORE = {"Guard-Iron": helm_inside, "Guard-Warden": helm_inside, "Guard-Crown": helm_inside, "Warrior-Dragon": helm_inside, "Warrior-Wyrm": helm_inside,
          "Archer-Greymaw": hood_inside, "Archer-Oilskin": hood_inside, "Mage-Frost": hood_inside, "Wild-Stag": hood_inside, "Wild-Bird": hood_inside}
AFTER = {"Guard-Iron": far_cheek, "Guard-Crown": far_cheek, "Warrior-Dragon": far_cheek}


def head(name):
    paint, *look = d.HEADS[name]

    def empty(p):
        BEFORE.get(name, lambda *_: None)(p, *look[:1])
        paint(p, *look)
        AFTER.get(name, lambda *_: None)(p, *look[:1])
    return d.painted(empty).image()


def hung(back, body, arm, wind=None):
    """What falls behind the stand, and what is on it."""
    def behind(p):
        if wind:
            wind(p)

    def before(p):
        back(p)
        body(p)
        collar(p)
    on = d.painted(before).image()
    on.alpha_composite(d.painted(arm).image())
    return d.painted(behind).image(), on


nothing = lambda *_, **__: set()
NOBODY = dict(folds=folds, legs=nothing, greaves=skirt, scarf=nothing, tail=nothing, train=nothing, face=nothing, eyes=nothing, shaded=nothing, nape=nothing, ear=nothing, locks=nothing, head_bare=pad,
              far_arm=far_arm, near_arm=near_arm, bracer=bracer, far_sleeve=far_sleeve, sleeve_end=sleeve_end, cloak=cloak, four=hung,
              MANTLE=[(103, 50), (93, 58), (86, 78), (80, 104), (74, 130), (70, 146, 1), (84, 150), (100, 152), (114, 151), (128, 152), (144, 150), (158, 146, 1), (154, 130), (148, 104), (142, 78), (135, 58), (125, 50)],
              OVER_ARM=[(107, 52), (98, 51), (90, 57), (84, 73), (80, 94), (76, 120), (72, 144, 1), (82, 148), (92, 149, 1), (94, 122), (96, 98), (99, 80), (105, 66)])


# What stands beside it.
def boots(p):
    for dx, dy in ((21, -2), (-9, 0)):
        d.shoe(p, dx, dy, METAL, True)
        p.part(oval(105.6 + dx, 125.6 + dy, 7, 1.8), DARK, INK)


def gloves(p):
    """A pair, folded over the belt."""
    for x, y, tones in ((110.6, 80.6, METAL[1:] + METAL[3:]), (105.4, 81.6, METAL)):
        cel(p, brush([(x - 3, y + 11), (x - 5.6, y + 15), (x - 5, y + 19)], 3.4, 3.4, 2.6), tones, turn=1)
        m = cel(p, fill([(x - 3.6, y + 7), (x - 4, y + 15), (x - 3.4, y + 22), (x - 1, y + 24.4), (x + 2.4, y + 23.6), (x + 4, y + 18), (x + 3.6, y + 7)]), tones, turn=2)
        for i in (-1, 1.6):
            line(p, [(x + i, y + 16), (x + i, y + 25)], tones[3], m)
        c = cel(p, fill([(x - 5.4, y, 1), (x + 5.4, y - .6, 1), (x + 4, y + 8.6, 1), (x - 4, y + 9, 1)]), tones, turn=2)
        line(p, [(x - 4, y + 7), (x + 4, y + 6.6)], tones[3], c)


# Each weapon's own line, from the hilt or the head it is told by to its other end, as doll_art.py has it leaning; and whether it
# is turned over to stand: an axe head up, a sword point down.
LEANS = {"sword": ((88, 80), (85.4, 156), False), "dagger": ((88, 84), (86.8, 131), False), "rapier": ((88.4, 80), (82, 157), False), "greatsword": ((59.6, 3), (94.4, 115), True),
         "axe": ((88.8, 80), (83, 154), True), "hammer": ((88.8, 80), (83, 150), True), "mace": ((88.8, 80), (84.4, 154), True), "crossbow": ((89.6, 78), (84.2, 148), True),
         "bow": ((77, 41), (74.4, 145), False), "staff": ((82, 34), (93, 157), False), "spear": ((79, 10), (93, 157), False), "scythe": ((84, 17), (94, 157), False), "wand": ((69, 56), (91.8, 105), False)}
HOLDER = 61  # the column it stands in, or a little nearer the stand for a wide one
LEFT, TOP, RIGHT = 42, 26, 185  # of the room beside the stand: what it wears is told to the left and the right of it, and its title above (StandScreen)
RAISED = {"dagger": 26, "wand": 20}  # short ones, held higher
LEVEL = ("hammer", "crossbow")  # their head is drawn level whatever the haft leans, and would tip if it were turned with it


def straight(name):
    """Its painter's points turned until it is upright, about the middle of its own line."""
    (x0, y0), (x1, y1), over = LEANS[name]
    turn, cx, cy = math.atan2(x1 - x0, y1 - y0), round((x0 + x1) / 2), (y0 + y1) / 2

    def at(x, y):
        dx, dy = x - cx, y - cy
        if name in LEVEL:
            x = dx - dy * math.tan(turn)
            y = dy + x * .08
        else:
            x, y = dx * math.cos(turn) - dy * math.sin(turn), dx * math.sin(turn) + dy * math.cos(turn)
        return cx + (-x if name == "scythe" else x), cy + (-y if over else y)
    to = lambda pts: [(*at(*q[:2]), *q[2:]) for q in pts]
    plumb = lambda pts, near: [(cx if abs(x - cx) < near else x, y) for x, y in to(pts)]  # no bend left in a haft, nor in a bow's string

    def boxed(x, y, w, h):
        a, b = at(x + w / 2, y + h / 2)
        return box(round(a - w / 2), round(b - h / 2), w, h)
    turned = dict(poly=lambda *pts: poly(*to(pts)), fill=lambda pts: fill(to(pts)), brush=lambda pts, *w: brush(dense(plumb(pts, 3.2)), *w), stroke=lambda pts: stroke(plumb(pts, 1.2 if name == "bow" else 0)),
                  oval=lambda x, y, *r: oval(*at(x, y), *r), box=boxed)
    p = d.sheet()
    with mock.patch.multiple(d, **turned):
        d.WEAPONS[name](p)
        if name == "wand":
            d.sparks(p)
    return p.px, cx


def in_holder(name):
    """A weapon straight up, its foot in an iron holder on the floor."""
    def paint(p):
        px, middle = straight(name)
        foot = FLOOR - 4 - RAISED.get(name, 0)
        down = max(foot - max(y for _, y in px), TOP - min(y for _, y in px))  # a long haft is cut to the page
        column = max(HOLDER, LEFT + middle - min(x for x, _ in px))
        ring(p, FLOOR - 4, 9.4, 2.6, 2, d.BLACK, column)
        cel(p, box(column - 2, foot - 4, 4, FLOOR - foot), d.BLACK, turn=1)
        p.px.update({(x + column - middle, y + down): c for (x, y), c in px.items() if y + down < foot})
        s = cel(p, fill([(column - 5, foot - 11, 1), (column + 5, foot - 11, 1), (column + 3.6, foot, 1), (column - 3.6, foot, 1)]), d.BLACK, turn=2)
        p.put({q for q in s if q[1] == min(r[1] for r in s)}, d.BLACK[0])
    return paint


# `order`: as doll_art.py's, for a stand. What has no drawing here (bare hands, a head without a hat) isn't there.
ORDER = [
    {"layer": "stand/body/{body}_behind"},
    {"layer": "stand/post"},
    {"layer": "stand/weapon/{weapon}_rest"},
    {"layer": "stand/weapon/{weapon}_metal", "tint": "weapon", "lighten": 0.18},
    {"layer": "stand/{feet}", "tint": "feet", "lighten": 0.22},
    {"layer": "stand/body/{body}"},
    {"layer": "stand/{hands}", "tint": "hands", "lighten": 0.22},
    {"layer": "stand/head/{head}"},
    {"layer": "shield/{shield}_held", "tint": "offhand", "lighten": 0.2},
    {"layer": "shield/{shield}", "tint": "offhand", "lighten": 0.2},
    {"layer": "shield/{shield}_mark"},
]


def layers():
    out = {}
    with mock.patch.multiple(d, **NOBODY):
        out.update({"stand/post": d.painted(bust).image(), "stand/boot": d.held(boots).image(), "stand/glove": d.held(gloves).image()})
        # what they set out in, and their own head, are never hung up
        for name in d.HEADS:
            if not name.startswith("Human-"):
                out["stand/head/" + name] = head(name)
        for name, (make, *look) in d.BODIES.items():
            if name in ("Own-Mantle", "Own-Gown") or not name.startswith(("Own-", "Human-")):
                out["stand/body/%s_behind" % name], out["stand/body/" + name] = make(*look)
    for name in d.WEAPONS:
        out["stand/weapon/%s_metal" % name], out["stand/weapon/%s_rest" % name] = d.split(d.held(in_holder(name)))
    return {name: art for name, art in out.items() if art.getbbox()}


def leant(at, art):
    """Where the shields' own layers (`at`, by doll_art.py) lie on this page: on the floor, against the foot; a mantle over the shoulder."""
    out = {}
    for shape in [*d.SHIELDS, "orb", "lamp", "jar"]:
        mine = [name for name in at if name.split("_")[0] == "shield/" + shape]
        right, low = (max(art[name].getbbox()[i] for name in mine) for i in (2, 3))
        dx, dy = (-13, -12) if shape == "mantle" else (min(10, RIGHT - right), FLOOR - low)
        out.update({name: [at[name][0] + dx, at[name][1] + dy] for name in mine})
    return out

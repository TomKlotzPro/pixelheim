"""What one sees from the top of the Ashen Mountain (maps-src/summit.txt, SummitView): the whole Reach, a long way down, each place with its lights on.
`python3 godot/tools/title/summit.py [OUT.png]` paints it with the title's own brushes and colours into assets/summit/: the sky, the land under it,
the thin clouds that drift across, its colours hour by hour (as pack.py's) and where the lights are. OUT.png: a look at the five hours."""
import json, sys
import far as country
from paint import *
from sky import streak
from pack import packed
W, H, FAR = 720, 480, 130  # how wide, how high, and the horizon
country.W = W
# One stands over these clouds, a whole sea of them: the title's dawn is rose, which is a lot of rose. Here it is gold and cream on the
# crests, pale apricot down their flanks and a grey mauve in the hollows.
for name, dawn in zip(NEARC, 'fffbe8 fff0c8 fbdfb0 e8c6a4 bdaaac 988fa6 837f9e'.split()): PAL[name] = (*PAL[name][:3], dawn, PAL[name][4])
OUT = os.path.join(HERE, '..', '..', 'assets', 'summit')
MOON_AT = (232, 102)
LIGHTS = []  # [x, y, whose]

def light(x, y, whose, n=1):
    LIGHTS.extend([x + i, y, whose] for i in range(n))

def sky():
    p = Layer(W, H); every = box(0, 0, W, FAR + 20); mx, my = MOON_AT
    def f(x, y):
        v = (min(y, FAR + 4) / FAR) ** 1.25 * 9 + 1.6 * math.exp(-((x - mx) / 60) ** 2 - ((y - my) / 26) ** 2) + 1.2 * math.exp(-((x - 520) / 120) ** 2 - ((y - FAR) / 22) ** 2)
        return 8.5 if math.hypot(x + .5 - mx, y + .5 - my) < 13.4 else v + (noise(x / 44, y / 3, 3) - .5) * 1.4
    p.tone(every, SKY, f); p.runs(every, 9)
    d = oval(mx, my, 10.5, 10.5); p.put(oval(mx, my, 12.5, 12.5), MOONC[3]); p.put(d, MOONC[0]); p.put(d - shift(d, -1, -1), MOONC[1])
    for q in ((-4, -3.6, 3.6, 2.6), (2.2, -4.6, 2.4, 2), (3.4, .6, 3, 2.3), (-1.4, 4, 3, 2.1), (-6, 1.6, 1.6, 1.3)): p.put(oval(mx + q[0], my + q[1], q[2], q[3]), MOONC[2], d)
    for a in ((40, 44, 120, 3, 11), (286, 56, 150, 3, 12), (470, 40, 130, 3, 13), (560, 78, 110, 3, 14), (96, 96, 90, 2, 15), (360, 98, 120, 2, 16), (180, 20, 140, 3, 17), (610, 104, 90, 2, 18)): streak(p, *a[:4], SKY[6:9] if a[1] > 70 else SKY[4:7], a[4])
    return p

def wood(p, x0, x1, line, deep, seed):
    """A wood from far off: one dark mass, its round heads lit from the upper left where they stand out."""
    heads = []; x = x0
    while x < x1: r = 2.6 + 2.4 * rnd(round(x), seed); heads.append((x, line(x) + 1.6 * rnd(round(x), seed, 2), r * 1.3, r)); x += r * 1.5
    m = {(x, y) for x in range(x0, x1) for y in range(round(line(x)) + 2, round(line(x) + deep * min(1, (x - x0 + 6) / 26, (x1 - x + 6) / 26)))}; m |= {q for a in heads for q in oval(*a)}
    p.tone(m, TREE, lambda x, y: 4.4 + (y - line(x)) * .05 - (noise(x / 8, y / 3.4, seed) - .5) * 2.2); p.runs(m, 3)
    for a in heads + [(x + 4 + 5 * rnd(round(x), 1, seed), y + 5 + 4 * rnd(round(x), 2, seed), rx * .9, ry * .8) for x, y, rx, ry in heads[1:-2:2]]: p.put({q for q in oval(*a) if q not in oval(a[0] + 1.3, a[1] + 1.5, a[2], a[3])}, TREE[2], m)

def bank(p, foot, grown, seed):
    """One bank of cloud, its round heads lit from the upper left; whatever lies under its crest is cloud too."""
    heads = []; x = -30
    while x < W + 30: r = (6 + 7 * rnd(round(x), seed, 51)) * grown; heads.append((x, foot(x) - (r * .8 if rnd(round(x), seed, 52) > .55 else 0), r * 1.3, r)); x += r * .95
    heads += [(x + (rnd(i, seed, 53) - .5) * 14, y + r * (.5 + .5 * rnd(i, seed, 54)), rx * .9, r * .8) for i, (x, y, rx, r) in enumerate(heads)]; form, top = {}, {}
    for a in sorted(heads, key=lambda a: a[1]):
        for x, y in oval(*a):
            if 0 <= x < W and 0 <= y < p.h: u, v = (x + .5 - a[0]) / a[2], (y + .5 - a[1]) / a[3]; form[x, y] = -u * .55 - v * .75 + math.sqrt(max(0, 1 - u * u - v * v)) * .2; top[x] = min(y, top.get(x, p.h))
    for x in range(W):
        for y in range(top.get(x, p.h), p.h):
            d = y - top[x]; k = form.get((x, y), -.2) + (noise(x / 7, y / 2.2, 60 + seed) - .5) * .35 - d * .012
            p.px[x, y] = NEARC[1 if d < 2 and k > .5 else 2 if k > .62 else 3 if k > .12 else 4 if k > -.5 else 5]
    m = {(x, y) for x in top for y in range(top[x], min(p.h, top[x] + 60))}; p.runs(m, 4); p.tidy(m)

def banks(p):
    """The sea of clouds, far under everything: bank before bank; it lies lower in the middle, where the land is."""
    for j in range(14): bank(p, lambda x: 190 + 21 * j ** 1.06 + max(0, 118 - 26 * j) * max(0, 1 - ((x - 372) / (300 - 12 * j)) ** 4) + 7 * math.sin(x / (47 + 5 * j) + j * 2.1), 1 + .09 * j, j)

def front():
    """And what of it comes up against the mountain: it stands before the cliffs' feet and the lowest steps (at SummitView.FRONT on the map)."""
    p = Layer(W, 220); line = curve([(-20, 6), (40, 14), (96, 30), (140, 66), (200, 104), (280, 134), (360, 146), (440, 136), (530, 108), (600, 78), (650, 44), (690, 20), (740, 8)], False, 60)
    def at(x): return next((y0 + (y1 - y0) * (x - x0) / max(.01, x1 - x0) for (x0, y0), (x1, y1) in zip(line, line[1:]) if x0 <= x <= x1), 8)
    for j in range(5): bank(p, lambda x: at(x) + 20 * j ** 1.1 + 4 * math.sin(x / (31 + 6 * j) + j * 1.7), 1.15 + .14 * j, 40 + j)
    return p

HOUSE = '.tt.\nttuu\nwlss'
def village(p):
    """Home: its wall, its roofs close together, the keep over them."""
    cx, cy = 440, 168; ring = oval(cx, cy, 31, 9.4); p.tone(ring, FIELD, lambda x, y: 2.6 + (y - cy) * .1 + noise(x / 4, y / 2, 5)); wall = ring - oval(cx, cy - 1.2, 29.6, 8)
    p.put({q for q in wall if q[1] > cy - 3}, WALL[2]); p.put({(x, y - 1) for x, y in wall if y > cy - 3 and x % 2}, WALL[1]); p.put({(x, y + 1) for x, y in wall if y > cy}, FIELD[6])
    country.tower(p, cx - 3, cy - 4, 9, 9, STONE); country.tower(p, cx - 6, cy - 3, 4, 13, STONE); country.tower(p, cx + 5, cy - 3, 4, 11, STONE); p.put({(cx - 4, cy - 17), (cx - 3, cy - 17), (cx - 4, cy - 18), (cx - 2, cy - 18), (cx - 3, cy - 18)}, ROOF[1])
    spots = [(-24, -3), (-18, -5), (-12, -5.6), (12, -5.6), (18, -4.6), (23, -2), (-27, 1), (-20, 0), (-14, -1), (-8, 0), (12, -1), (18, 0), (25, 2), (-22, 4), (-15, 4), (-7, 5), (0, 3), (7, 5), (14, 4), (20, 5)]
    for i, (a, b) in enumerate(spots):
        x, y = cx + a - 2, round(cy + b) - 2; r = (ROOF, ROOF, SLATE)[i % 3]; p.stamp(x, y, HOUSE, {'t': r[1], 'u': r[3], 'w': WALL[1], 's': WALL[3], 'l': WALL[2]}); light(x + 1 + i % 2, y + 2, 'home')
    for x, y in ((cx - 4, cy - 12), (cx + 7, cy - 10), (cx, cy - 8), (cx + 3, cy - 8)): light(x, y, 'home')
    for x, y in ((cx - 1, cy + 8), (cx + 3, cy + 8), (cx + 12, cy + 15), (cx - 44, cy + 6), (cx + 45, cy + 9)): light(x, y, 'home')

def land():
    p = Layer(W, H); mx = MOON_AT[0]
    # the sea and the moon's road on it
    sea = box(0, FAR, W, 50); p.tone(sea, SEAC, lambda x, y: (y - FAR) ** .66 * .46 + min(2.2, abs(x - mx) / 52) + (noise(x / 26, y / 1.5, 11) - .5) * 1.3); p.runs(sea, 7)
    for y in range(FAR, FAR + 44):
        for x in range(mx - 60, mx + 60):
            v = noise(x / (4 + (y - FAR) * .1), y / 1.1, 21) - abs(x + .5 - mx) / (9 + (y - FAR) * .4) * .42
            if v > .3: p.px[x, y] = GLINT[0 if v > .48 else 1]
    p.runs(sea, 3)
    for x, y in ((262, 139), (196, 143)): p.stamp(x, y - 5, '..w....\n.wws...\n.wwss..\nwwwsss.\n..k....\nkkkkkk.', {'w': SEAC[1], 's': SEAC[2], 'k': SEAC[6]}); light(x + 2, y - 1, 'sea')
    # the white mountains, and the pass in them
    k = Layer(W, H)
    for a in ((34, 92, 60, 44, 3), (78, 104, 30, 46, 4), (4, 106, 40, 30, 1), (112, 114, 30, 40, 2), (700, 104, 70, 50, 6), (656, 114, 40, 50, 7)): country.snow(k, *a)
    p.px.update({q: c for q, c in k.px.items() if q[1] < 156})
    for x, y in ((57, 138), (61, 139), (66, 137), (70, 140), (62, 143), (75, 138), (55, 142)): light(x, y, 'frost')
    # low blue lands, one behind the other
    a = under([(0, 146), (40, 143), (92, 140), (128, 140), (168, 143), (196, 150), (210, 157), (232, 162)], 0, 232, 210); b = under([(296, 158), (318, 148), (350, 142), (400, 139), (450, 141), (500, 137), (560, 139), (620, 135), (720, 138)], 296, W, 210)
    for m, x0 in ((a, 0), (b, 400)): p.tone(m, FARH, lambda x, y: .9 + (y - 140) * .1 + abs(x - x0) * .001, 1, (16, 2.4), 5); p.runs(m, 4); p.put({q for q in m if (q[0], q[1] - 1) not in m}, FARH[0])
    # Saltmere on its white head of land, the light at the end
    s = Layer(W, H); s.put(fill([(233, 160, 1), (235, 152, 1), (238, 149), (246, 147), (258, 147), (266, 151), (276, 157, 1), (270, 162, 1), (250, 164)]), CHALK[1]); c = set(s.px)
    s.tone(c, CHALK, lambda x, y: 1 + (x - 246) * .07 + noise(x / 1.6, y / 6, 4) * 1.6 - .8); s.put({q for q in c if (q[0], q[1] - 1) not in c or (q[0], q[1] - 2) not in c}, FARH[1]); s.tidy(c)
    s.stamp(240, 128, country.LIGHTHOUSE, {'k': CHALK[4], 'g': CHALK[2], 'w': CHALK[0], 's': CHALK[2], 't': SLATE[1], 'u': SLATE[2]})
    for x, y in ((251, 151), (256, 149), (261, 152), (267, 155), (256, 155)): s.stamp(x, y - 4, '.tt..\nttttu\nwwwss\nwwwss', {'t': SLATE[1], 'u': SLATE[2], 'w': CHALK[0], 's': CHALK[2]}); light(x + 1 + 52, y - 1 - 14, 'sea')
    p.px.update({(x + 52, y - 14): c for (x, y), c in s.px.items()}); LIGHTS.append([295, 118, 'beacon'])
    b = under([(0, 156), (60, 152), (130, 155), (190, 160), (250, 166), (300, 165), (350, 158), (410, 155), (470, 154), (540, 150), (620, 152), (720, 148)], 0, W, 230)
    p.tone(b, FARH, lambda x, y: 2.1 + (y - 156) * .07, 1.2, (12, 2), 15); p.runs(b, 4); p.put({(x, y) for x, y in b if (x, y - 1 - int(noise(x / 3, 1, 4) * 2.4)) not in b}, FARH[2])
    # Greyhold on its crag
    k = Layer(W, H); country.greyhold(k); p.px.update({(x - 340, y - 4): c for (x, y), c in k.px.items() if y < 172})
    for x, y in ((468, 119), (468, 120), (487, 125), (474, 129), (480, 130), (470, 131), (486, 131)): light(x - 340, y - 4, 'grey')
    # the plain: fields in the dark, the river through them to the sea
    c = under([(0, 172), (80, 166), (170, 168), (260, 173), (330, 169), (400, 163), (480, 163), (560, 160), (640, 162), (720, 158)], 0, W, H)
    def plain(x, y): u = (x - 440) / (1 + (y - 120) * .012); return 3.3 + (y - 165) * .035 + (1 if (int(u // 17) + int((y - 100) ** .8 // 4)) % 3 == 0 else 0) * .8 - (noise(x / 30, y / 9, 7) - .5) * 1.6
    p.tone(c, FIELD, plain); p.runs(c, 5)
    for w, pts in ((1.4, [(268, 160), (300, 166), (338, 168), (372, 172), (398, 180)]), (2.4, [(398, 180), (424, 184), (462, 182), (492, 186), (500, 194)]), (3.6, [(500, 194), (486, 204), (440, 210), (410, 224), (420, 250)])):
        r = brush(pts, w, w * 1.2, w * 1.3); p.put({(x, y + 1) for x, y in r}, FIELD[6]); p.put(r, RIVER[2]); p.put({q for q in r if noise(q[0] / 7, q[1] / 1.2, 9) > .6}, RIVER[0]); p.runs(r, 3)
    for x0, x1, y, k, deep, seed in ((92, 276, 165, 4, 15, 3), (584, W, 166, 3, 16, 4), (246, 372, 189, 5, 16, 5), (516, 604, 186, 4, 13, 6)): wood(p, x0, x1, lambda x: y + k * math.sin(x / 27), deep, seed)
    for x, y in ((152, 176), (157, 178), (186, 181), (224, 180), (229, 182)): light(x, y, 'wood')
    village(p)
    # Mirefen: black water, and who lives over it
    for x, y, a in ((520, 161, 15), (544, 166, 18), (506, 168, 12), (530, 172, 16)): m = oval(x, y, a, 2.2); p.put(m, RIVER[4]); p.put({q for q in m if q[1] < y - 1}, RIVER[3])
    for x, y in ((512, 160), (522, 158), (531, 162), (541, 161), (551, 166), (518, 167), (536, 169)): p.stamp(x, y - 4, '.tt.\ntttu\n.wl.\n.k.k', {'t': ROOF[3], 'u': ROOF[4], 'w': WALL[3], 'l': WALL[2], 'k': WALL[4]}); light(x + 2, y - 2, 'fen')
    for x, y in ((500, 166), (546, 170), (526, 174), (559, 163), (514, 172)): light(x, y, 'fen')
    # Blackiron: a wheel over a hole, two chimneys and what comes out of them
    g = Layer(W, H); m = under([(352, 160), (364, 153), (380, 150), (404, 151), (420, 157)], 352, 420, 162); g.put(m, FARH[3]); g.put({q for q in m if (q[0], q[1] - 1) not in m}, FARH[2])
    g.put(box(380, 133, 3, 18), CHALK[4]); g.put(box(380, 133, 1, 18), CHALK[3]); g.put(box(386, 138, 2, 13), CHALK[4]); g.put(poly((388, 152), (388, 146), (392, 142), (398, 142), (402, 146), (402, 152)), CHALK[4]); g.put(box(391, 142, 7, 1), CHALK[3])
    for q in ([(364, 152), (368, 135)], [(373, 152), (369, 135)], [(366, 146), (372, 146)], [(367, 141), (371, 141)]): g.put(stroke(q), CHALK[4])
    g.put(oval(369, 134, 3, 3) - oval(369, 134, 1.8, 1.8), CHALK[4]); p.px.update({(x + 218, y - 5): c for (x, y), c in g.px.items()})
    for x, y, n in ((609, 142, 3), (609, 143, 3), (614, 143, 2), (614, 144, 2), (598, 126, 3), (604, 131, 2), (590, 146, 1), (584, 149, 1), (578, 150, 1)): light(x, y, 'iron', n)
    banks(p)
    return p

def wisps():
    """Thin ones, nearer: they go across in front of it all."""
    p = Layer(W + 240, H, True)
    for i, (x, y, w, n) in enumerate(((40, 30, 130, 4), (300, 66, 150, 3), (560, 24, 120, 4), (760, 70, 140, 3), (120, 188, 110, 3), (420, 196, 140, 3), (700, 190, 120, 3), (60, 300, 200, 4), (420, 330, 240, 5), (720, 290, 200, 4))): streak(p, x, y, w, n, NEARC[2:5], 30 + i)
    return p

def worn(ramp, over, by):
    """`ramp`'s colours with those of `over` laid on them, each so much (`by`): hour by hour."""
    def mix(a, b, k): return ''.join('%02x' % round(p + (q - p) * k) for p, q in zip(rgb(a), rgb(b)))
    return {name: tuple(mix(a, b, k) for a, b in zip(PAL[name], PAL[on])) for name, on, k in zip(ramp, over, by)}

def year():
    """The land's colours as they are, turned, and under snow: five rows of hours.png each, as SummitView.YEAR."""
    turned = {**worn(TREE, (ROOF[0], ROOF[1], ROOF[1], ROOF[2], ROOF[3], ROOF[4], ROOF[4]), (.6, .62, .58, .5, .4, .3, .2)), **worn(FIELD, (EARTH[0], EARTH[0], EARTH[1], EARTH[1], EARTH[2], EARTH[2], EARTH[2]), (.45, .5, .5, .45, .4, .3, .2))}
    white = {**worn(FIELD, [SNOW[i] for i in (0, 0, 1, 1, 2, 3, 4)], (.95, .95, .94, .92, .9, .88, .85)), **worn(MIST, SNOW[1:4], (.9, .9, .9)), **worn(FARH, [SNOW[i] for i in (0, 1, 1, 2, 3)], (.7, .65, .6, .5, .4)),
             **worn(TREE, [SNOW[i] for i in (0, 1, 2, 4, 4, 4, 4)], (.95, .85, .5, .2, .12, .08, .05)), **worn(ROOF[:2] + SLATE[:2], (SNOW[0], SNOW[0], SNOW[0], SNOW[1]), (.9, .9, .9, .9))}
    return [PAL, {**PAL, **turned}, {**PAL, **white}]

def main():
    os.makedirs(OUT, exist_ok=True); drawn = {'sky': sky(), 'land': land(), 'wisps': wisps(), 'front': front()}
    keys = sorted({c for p in drawn.values() for c in p.px.values()}, key=list(PAL).index); columns = {}
    for k in keys: columns.setdefault(rgb(PAL[k][0]), len(columns))
    hours = Image.new('RGB', (len(columns), 3 * len(HOURS)))
    for k in keys:
        for i, c in enumerate(c for look in year() for c in look[k]): hours.putpixel((columns[rgb(PAL[k][0])], i), rgb(c))
    assert len(columns) < 256
    hours.save(os.path.join(OUT, 'hours.png'), optimize=True)
    for name, p in drawn.items(): packed(p.image(), columns, name).save(os.path.join(OUT, name + '.png'), optimize=True)
    with open(os.path.join(OUT, 'summit.json'), 'w', encoding='utf-8') as out: out.write(json.dumps({'horizon': FAR, 'moon': MOON_AT, 'lights': LIGHTS}, separators=(',', ':')) + '\n')
    if len(sys.argv) > 1:
        ink = {'home': (255, 190, 90), 'sea': (255, 226, 160), 'beacon': (255, 250, 220), 'frost': (150, 220, 255), 'grey': (214, 196, 255), 'wood': (200, 220, 120), 'fen': (120, 255, 150), 'iron': (255, 120, 50)}; s = Image.new('RGB', (W * 2, H * 2 * 2))
        for i, hour in enumerate((2, 3)):
            im = drawn['sky'].image(hour)
            for n in ('land', 'wisps'): im.alpha_composite(drawn[n].image(hour).crop((0, 0, W, H)))
            if hour == 2:
                for x, y, who in LIGHTS: im.putpixel((x, y), ink[who] + (255,))
            s.paste(im.convert('RGB').resize((W * 2, H * 2), 0), (0, i * H * 2))
        s.save(sys.argv[1])
    print('%d colours, %d lights' % (len(columns), len(LIGHTS)))

if __name__ == '__main__': main()

"""The cards of the courier's own post (scripts/features/courier_post/), a picture for each who writes: a front of 284 by 188 of
the game's pixels, the scene in WINDOW put together from the village's own drawn pieces over a sky and a ground of its own, then
what its sender left on the paper, the stamp of where it comes from and the postmark. The words are written by the game, under it.
Into assets/courier_post/. `look OUT.png [card...]` lays them out instead.

Run from godot/: python3 -B tools/postcard/courier.py (needs Pillow and numpy)."""
import json, math, os, random, sys
from PIL import Image, ImageChops, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE]
sys.dont_write_bytecode = True
import draw
from draw import GODOT, PAINTBOX, PAPER, hx, rect
OUT = f'{GODOT}/assets/courier_post/'
draw.W, draw.H = 284, 188
WINDOW = (10, 10, 264, 122)
_, _, W, H = WINDOW
KRAFT = [hx(c) for c in 'eccb96 dcb67e cfa469 b98a54 9a6f45 744f38'.split()]
COLD = [hx(c) for c in 'f6fafa e2eaee cfdae2 b2c2d0 8fa3b8 6a7f99'.split()]
WHITE = [hx(c) for c in 'fffef6 f8f2e2 ece2cc d8c9ac b5a184 8d7963'.split()]
_sheets = {}


def _open(path):
    if path not in _sheets: _sheets[path] = Image.open(f'{GODOT}/assets/{path}.png').convert('RGBA')
    return _sheets[path]


def _about(path):
    if path + '.json' not in _sheets: _sheets[path + '.json'] = json.load(open(f'{GODOT}/assets/{path}.json'))
    return _sheets[path + '.json']


def painted(path, x, y): return _open(path).crop((x, y, x + W, y + H))


def cut(family, name, frame=0, flip=False, lit=False):
    sheet = f'world/{family}'; x, y, w, h = _about(sheet)[name]['at']
    out = _open(sheet + '_lit' * lit).crop((x + frame * w, y, x + (frame + 1) * w, y + h))
    return out.transpose(Image.FLIP_LEFT_RIGHT) if flip else out


def shade(im, x, foot, wide):
    """What stands shades the ground under it, a flat oval down and to the right."""
    mask = Image.new('L', im.size, 0); ImageDraw.Draw(mask).ellipse([x - wide // 2 + 2, foot - 3, x + wide // 2 + 4, foot + 2], fill=255)
    im.paste(tinted(im, (0.76, 0.72, 0.84)), (0, 0), mask)


def put(im, family, name, x, foot, frame=0, flip=False, shaded=True):
    """A piece stood on the ground line `foot`, its middle at `x`."""
    what = cut(family, name, frame, flip)
    if shaded: shade(im, x, foot, int(what.width * 0.8))
    im.alpha_composite(what, (x - what.width // 2, foot - what.height)) if x >= what.width // 2 and foot >= what.height else laid(im, what, x - what.width // 2, foot - what.height)


def laid(im, what, x, y):
    whole = Image.new('RGBA', (im.width + 800, im.height + 800)); whole.paste(what, (x + 400, y + 400)); im.alpha_composite(whole.crop((400, 400, 400 + im.width, 400 + im.height)))


def figure(im, folder, name, x, foot, column=0, row=0, flip=False, shaded=True, by=None):
    about = _about(f'world/{folder}/{folder}'.replace('folk/folk', 'hero/rig')); line = about if folder == 'folk' else about[name]
    cell, under = ((48, 48), (24, 40)) if folder == 'folk' else (line['cell'], line['foot'])
    at = line.get('line', 10 ** 6) if folder != 'folk' else 10 ** 6
    y = row + column // at * 2; column %= at
    what = _open(f'world/{folder}/{name}').crop((column * cell[0], y * cell[1], (column + 1) * cell[0], (y + 1) * cell[1]))
    if flip: what = what.transpose(Image.FLIP_LEFT_RIGHT)
    if by: what = tinted(what, by)
    if shaded: shade(im, x, foot, max(14, cell[0] // 3))
    laid(im, what, x - (cell[0] - under[0] if flip else under[0]), foot - under[1])


def who(im, name, x, foot, way='down', column=0, by=None): figure(im, 'folk', name, x, foot, column, {'down': 0, 'right': 1, 'left': 1, 'up': 2}[way], way == 'left', by=by)
def tinted(im, by): r, g, b, a = im.split(); return Image.merge('RGBA', [band.point(lambda v, k=k: int(min(255, v * k))) for band, k in zip((r, g, b), by)] + [a])


def bands(im, tones, top, foot, seed):
    """A sky as the paintings have it: flat bands, their edges drawn out in long streaks."""
    rnd = random.Random(seed); px = im.load(); edges = []
    for k in range(1, len(tones)):
        line = top + (foot - top) * k / len(tones); edge = []
        while len(edge) < W: edge += [int(line + rnd.choice((-3, -1, -1, 0, 0, 1, 2, 4)))] * rnd.randrange(9, 42)
        edges.append(edge)
    for x in range(W):
        for y in range(top, foot): px[x, y] = tones[sum(y >= edge[x] for edge in edges)]


def cloud(im, x, y, wide, tones, seed):
    rnd = random.Random(seed); d = ImageDraw.Draw(im); tall = wide * 0.2
    for k, tone in ((0, tones[1]), (1, tones[0])):
        r2 = random.Random(seed)
        for i in range(7):
            at = (i + 0.5) / 7; r = tall * (0.55 + 0.6 * math.sin(math.pi * at)) * r2.uniform(0.8, 1.15); cx = x + wide * at; cy = y - r * 0.5 - (2 if k else 0)
            d.ellipse([cx - r * 1.5, cy - r, cx + r * 1.5, cy + r * (0.55 if k else 1)], fill=tone)
    below = Image.new('L', im.size, 0); ImageDraw.Draw(below).rectangle([0, int(y), W, int(y) + int(tall) + 4], fill=255); return below


def ridge(im, tone, rim, base, amp, seed, foot=H, sharp=False):
    """Hills one behind another: a flat tone, its edge to the light a shade up."""
    rnd = random.Random(seed); waves = [(rnd.uniform(0.008, 0.02) * (i + 1), rnd.uniform(0, 6.3), 1 / (i + 1)) for i in range(4)]; px = im.load()
    for x in range(W):
        s = sum(a * (abs(math.sin(x * f + p)) * 2 - 1 if sharp else math.sin(x * f + p)) for f, p, a in waves) / 2
        top = int(base - amp * s)
        for y in range(max(0, top), foot): px[x, y] = rim if y < top + 2 else tone


def ground(im, ramp, top, seed, blades=True):
    """The near ground: three flat tones in drifts, a tuft here and there."""
    tones = [hx(c) for c in PAINTBOX[ramp]]; rnd = random.Random(seed); d = ImageDraw.Draw(im); rect(im, 0, top, W, H - top, tones[3]); rect(im, 0, top, W, 2, tones[4])
    for _ in range(26):
        x, y, w = rnd.randrange(-20, W), rnd.randrange(top + 5, H), rnd.randrange(16, 60); d.ellipse([x, y, x + w, y + max(2, w // 9)], fill=tones[2] if rnd.random() < 0.6 else tones[4])
    if blades:
        for _ in range(16): x, y = rnd.randrange(4, W - 4), rnd.randrange(top + 6, H - 1); d.line([x, y, x - 1, y - 3], fill=tones[1]); d.line([x + 2, y, x + 3, y - 4], fill=tones[4])


DAY = [hx(c) for c in '7db9dd 97c9e2 b4d9e4 d2e7e0 eef0d6'.split()]
LATE = [hx(c) for c in '3f4a86 6b5a98 a7709a dd8a78 f5b46c fbd88c'.split()]
NIGHT = [hx(c) for c in '12163a 1a2150 243068 33457f 4a6098'.split()]
GREY = [hx(c) for c in '8fa6ba a5b8c6 bccad0 d3dad6 e6e6d8'.split()]
CLOUD = [hx('fffaea'), hx('d5dfe6')]
DARK, LAMPLIT = (0.46, 0.48, 0.78), (0.86, 0.76, 0.86)


def day(seed, ramp='grass', top=78, sky=DAY, hills=('8fb8a8', 'a9cdb0', '5d9a6a', '7db572')):
    im = Image.new('RGBA', (W, H)); bands(im, sky, 0, top + 4, seed)
    if sky is DAY: [cloud(im, x, y, w, CLOUD, seed + x) for x, y, w in ((18 + seed % 40, 24, 54), (170 + seed % 30, 16, 70))]
    ridge(im, hx(hills[0]), hx(hills[1]), top - 12, 9, seed + 1); ridge(im, hx(hills[2]), hx(hills[3]), top - 2, 6, seed + 2); ground(im, ramp, top, seed + 3); return im


EVENING = (0.84, 0.72, 0.86)


def dusk(seed, ramp='deepish'):
    return day(seed, ramp, sky=LATE, hills=('5d5f92', '7d76a8', '3c6a6a', '54876f'))


def late(im, seed, top=78):
    """The low sun's own tint over all there is but the sky."""
    sky = Image.new('RGBA', (W, H)); bands(sky, LATE, 0, top + 4, seed)
    bare = ImageChops.difference(im.convert('RGB'), sky.convert('RGB')).convert('L').point(lambda v: 0 if v else 255)
    out = tinted(im, EVENING); out.paste(sky, (0, 0), bare); return out


def sea(seed, line=58):
    im = Image.new('RGBA', (W, H)); bands(im, DAY, 0, line, seed); cloud(im, 30, 22, 60, CLOUD, seed); cloud(im, 176, 30, 48, CLOUD, seed + 4); bands(im, [hx(c) for c in PAINTBOX['water'][4:0:-1]], line, H, seed + 1); rnd = random.Random(seed)
    for _ in range(46): y = rnd.randrange(line + 2, H); rect(im, rnd.randrange(W), y, rnd.randrange(6, 30), 1, hx(PAINTBOX['water'][4 if y < 80 else 3]))
    return im


def by_night(im, *lit):
    """`im` after dark: a cold tint over all of it, then what shines: the ground round a lamp (x, y, how far), a piece's own lights (family, piece, x, foot)."""
    out = tinted(im, DARK)
    for x, y, r in [one for one in lit if len(one) == 3]:
        for k, by in ((1.0, (0.66, 0.6, 0.74)), (0.68, (0.9, 0.78, 0.74)), (0.4, (1.06, 0.94, 0.74))):
            mask = Image.new('L', im.size, 0); ImageDraw.Draw(mask).ellipse([x - r * k, y - r * k * 0.72, x + r * k, y + r * k * 0.72], fill=255); mask.paste(0, (0, 0, W, 79)); out.paste(tinted(im, by), (0, 0), mask)
    for one in [one for one in lit if len(one) > 3]:
        what = cut(one[0], one[1], lit=True); laid(out, what, one[2] - what.width // 2, one[3] - what.height)
    return out


def stars(im, count, foot, seed):
    rnd = random.Random(seed)
    for _ in range(count): im.putpixel((rnd.randrange(W), rnd.randrange(foot)), rnd.choice([hx('fffaea'), hx('b9c6ec'), hx('8ea2d0')]))


def room(wall, floor, line, seed):
    """Indoors: a wall with its beams, a plank floor."""
    im = Image.new('RGBA', (W, H)); w = [hx(c) for c in PAINTBOX[wall]]; f = [hx(c) for c in PAINTBOX[floor]]
    rect(im, 0, 0, W, line, w[2]); rect(im, 0, 0, W, 9, f[1]); rect(im, 0, 9, W, 2, f[0]); rect(im, 0, line - 7, W, 7, w[1]); rect(im, 0, line, W, H - line, f[2])
    for x in range(20, W, 74): rect(im, x, 9, 9, line - 9, f[1]); rect(im, x, 9, 2, line - 9, f[2]); rect(im, x + 8, 9, 1, line - 9, f[0])
    rnd = random.Random(seed)
    for y in range(line, H, 9):
        rect(im, 0, y, W, 1, f[1])
        for _ in range(4): rect(im, rnd.randrange(W), y, 1, 9, f[1])
        for _ in range(3): rect(im, rnd.randrange(W - 30), y + rnd.randrange(2, 8), rnd.randrange(8, 28), 1, f[3])
    rect(im, 0, line, W, 2, f[0]); return im


# ---- the scenes, one for each who writes -------------------------------------------------

def hilda():
    im = painted('world/hands_forge_room', 20, 62); laid(im, cut('hands_forge', 'hilda_lit', 4), 126, 0); laid(im, cut('hands_forge', 'front'), 78, 82); laid(im, cut('hands_forge', 'horseshoe_hung', 1), 232, -4); return im


def odo():
    im = day(3); put(im, 'houses_town', 'shop', 112, 110); put(im, 'things', 'crates_stack', 20, 112); put(im, 'things', 'barrel_apples', 212, 114); put(im, 'things', 'barrel', 232, 117)
    who(im, 'odo', 138, 117); figure(im, 'beasts', 'cat', 190, 119); return im


def sela():
    im = room('plaster', 'timber', 72, 4); laid(im, cut('furniture', 'beam_hams'), 168, 2); laid(im, cut('furniture', 'hearth_kitchen_0', 2), 20, 12); put(im, 'furniture', 'casks', 244, 92); put(im, 'furniture', 'counter_inn', 196, 110)
    who(im, 'sela', 158, 106); put(im, 'furniture', 'dish_soup', 196, 92, shaded=False); put(im, 'furniture', 'table_round', 46, 118); put(im, 'hands_inn', 'bowl', 46, 94, shaded=False); return im


def aldric():
    im = day(9); put(im, 'houses_town', 'hall', 132, 108); put(im, 'things', 'dovecote', 18, 108); put(im, 'things', 'flagpole', 246, 110, 1); who(im, 'mayor', 128, 117); figure(im, 'beasts', 'sparrow', 72, 117); figure(im, 'beasts', 'sparrow', 86, 120, 1, flip=True); return im


def bram():
    im = Image.new('RGBA', (W, H)); bands(im, DAY, 0, 90, 12); cloud(im, 150, 26, 66, CLOUD, 5); ridge(im, hx('8fb8a8'), hx('a9cdb0'), 74, 8, 31); g = [hx(c) for c in PAINTBOX['grass']]; px = im.load(); at = lambda x: int(46 + x * 0.2 + 3 * math.sin(x / 31))
    for x in range(W):
        for y in range(at(x), H): px[x, y] = g[4] if y < at(x) + 2 else g[3] if (y + int(3 * math.sin(x / 19))) % 23 > 5 else g[2]
    for x in (14, 31, 48, 65): put(im, 'things', 'fence_10', x, at(x) + 3, shaded=False)
    who(im, 'bram', 58, at(58) + 5, 'right'); put(im, 'nature', 'oak_small_1', 18, at(18) + 2); put(im, 'tale_cheese', 'wheel_1', 148, at(148) + 7, 2); figure(im, 'beasts', 'hen_white', 186, at(186) + 8, 3); figure(im, 'beasts', 'hen_brown', 214, at(214) + 14, 4)
    for x, y, r in ((122, 78, 4), (114, 76, 3), (106, 75, 2)): ImageDraw.Draw(im).ellipse([x - r, y - r, x + r, y + r // 2], fill=g[5])
    put(im, 'tale_cheese', 'goose', 112, 104, 1); return im


def ana():
    im = day(17); put(im, 'houses_homes', 'cottage_moss', 66, 102); put(im, 'nature', 'orchard_apple', 244, 98); put(im, 'things', 'washing_1', 160, 108); put(im, 'things', 'washing_2', 212, 112); who(im, 'ana', 128, 116); figure(im, 'beasts', 'hen_brown', 92, 117); figure(im, 'beasts', 'chick', 78, 118); figure(im, 'beasts', 'chick', 104, 120, 1); return im


def tomas():
    im = day(23, 'turning', hills=('9fae9a', 'b9c4a8', '8a8b4d', 'aba45a')); put(im, 'nature', 'autumn_2', 32, 98); put(im, 'nature', 'autumn_1', 232, 96); put(im, 'things', 'well_old', 170, 104); put(im, 'things', 'bucket', 198, 110); put(im, 'things', 'bench_wide', 104, 110); who(im, 'tomas', 104, 113); put(im, 'nature', 'rock_2', 262, 116); return im


def hessa():
    im = dusk(29); put(im, 'nature', 'oak_great', 226, 104); put(im, 'nature', 'birch_1', 24, 98); put(im, 'things', 'shrine', 122, 104); who(im, 'keeper', 154, 110)
    put(im, 'tale_hessa', 'bucket_red', 92, 110); [put(im, 'nature', n, x, y) for n, x, y in (('flower_white_1', 60, 112), ('flower_lilac_1', 76, 116), ('flower_white_2', 184, 116))]; return late(im, 29)


def vex():
    im = day(41, 'deepish', sky=GREY, hills=('7c97a0', '97aeb0', '4a7f70', '66997c')); put(im, 'houses_town', 'alchemist', 118, 108); who(im, 'alchemist', 168, 117); put(im, 'things', 'cauldron', 200, 116); [put(im, 'nature', n, x, y) for n, x, y in (('mushroom_1', 226, 110), ('mushroom_2', 242, 117), ('mushroom_3', 252, 106), ('fern_1', 22, 114))]
    laid(im, cut('hands_forge', 'puff_1'), 196, 68); laid(im, cut('hands_forge', 'puff_0'), 212, 48); return im


def nell():
    im = day(47); put(im, 'houses_homes', 'cottage_thatch', 214, 96); put(im, 'nature', 'oak_1', 20, 94); put(im, 'tale_den', 'hatch_open', 128, 108); put(im, 'things', 'lantern_1', 184, 104)
    out = by_night(im, (184, 78, 62), (128, 98, 30), ('houses_homes', 'cottage_thatch', 214, 96)); [who(out, n, x, y, 'right', by=LAMPLIT) for n, x, y in (('crowd_kid', 62, 115), ('child', 78, 110), ('child_alt', 98, 113))]; put(out, 'tale_den', 'goose_stand', 160, 112); laid(out, cut('things', 'lantern_1'), 175, 65); stars(out, 46, 50, 3); return out


def hortense():
    im = day(53); put(im, 'houses_pets', 'pet_shop', 70, 100); who(im, 'hortense', 122, 110); figure(im, 'pets', 'bear_2_honey', 176, 112, 10); figure(im, 'pets', 'dog_2_russet', 212, 118); figure(im, 'pets', 'cat_2_grey', 246, 116, 10, flip=True); figure(im, 'pets', 'owl_2_brown', 20, 112); return im


def bakers():
    im = day(59); put(im, 'houses_quarter', 'bakery', 74, 106); put(im, 'tale_bakery', 'table_asleep', 176, 114); put(im, 'nature', 'oak_small_1', 244, 102); put(im, 'things', 'sacks', 124, 110)
    out = by_night(im, (176, 86, 54), ('houses_quarter', 'bakery', 74, 106)); stars(out, 40, 50, 8); return out


def auberon():
    im = Image.new('RGBA', (W, H), hx('2a1a3a')); d = ImageDraw.Draw(im); t = [hx(c) for c in PAINTBOX['timber']]
    bands(im, LATE, 0, 84, 6); [rect(im, 0, y, W, 9, t[2] if k % 2 else t[3]) for k, y in enumerate(range(84, H, 9))]; rect(im, 0, 84, W, 2, t[4])
    put(im, 'tale_play', 'mountain', 86, 88, shaded=False); put(im, 'tale_play', 'mountain', 118, 92, shaded=False); put(im, 'tale_play', 'dragon_tail', 196, 106); put(im, 'tale_play', 'dragon_head', 160, 104); put(im, 'tale_play', 'fire', 130, 108, 1); who(im, 'auberon', 82, 110, 'right'); put(im, 'tale_play', 'goose', 108, 113)
    for x in (-62, 222): laid(im, cut('tale_play', 'curtain'), x, 0); laid(im, cut('tale_play', 'curtain'), x, 46)
    return im


def leant(what, by):
    """A house as Gudrun's string finds it: its rows slid over, one pixel at a time."""
    out = Image.new('RGBA', (what.width + 40, what.height))
    for y in range(what.height): out.paste(what.crop((0, y, what.width, y + 1)), (int((what.height - y) * by), y))
    return out


def gudrun():
    im = day(61); shade(im, 84, 104, 100); laid(im, leant(cut('houses_homes', 'blue_house'), 0.16), 24, 0); put(im, 'houses_homes', 'cottage_east', 222, 100); who(im, 'gudrun', 156, 113, 'left'); d = ImageDraw.Draw(im); d.line([142, 8, 142, 98], fill=hx('fff1ea')); d.polygon([(140, 98), (144, 98), (142, 104)], fill=hx('a6a5b2'))
    [put(im, 'tale_geraniums', n, x, y) for n, x, y in (('bertha', 30, 116), ('ernest', 52, 119), ('mathilde', 184, 118), ('colonel', 206, 116))]; return im


def tilly():
    im = day(67, 'deepish'); put(im, 'houses_quarter', 'tall_house_red', 56, 100); put(im, 'houses_quarter', 'tall_house_green', 200, 100); [put(im, 'things', 'lamp_post', x, y) for x, y in ((128, 104), (24, 116), (246, 116))]
    out = by_night(im, (128, 72, 66), (24, 82, 52), (246, 82, 52), ('houses_quarter', 'tall_house_red', 56, 100), ('houses_quarter', 'tall_house_green', 200, 100)); [put(out, 'things', 'lamp_post', x, y, shaded=False) for x, y in ((128, 104), (24, 116), (246, 116))]; who(out, 'tilly', 150, 113, 'left', by=LAMPLIT); stars(out, 30, 40, 12); return out


def osmund():
    im = day(71); put(im, 'houses_quarter', 'bathhouse', 108, 106); put(im, 'neighbours', 'neighbour_towels', 222, 108); who(im, 'osmund', 150, 116); put(im, 'neighbours', 'neighbour_bathtub', 34, 118); [laid(im, cut('hands_forge', p), x, y) for p, x, y in (('puff_0', 24, 78), ('puff_1', 34, 54))]; return im


def prudence():
    im = day(73, hills=('9fb4b4', 'b9cbbd', '5d9a6a', '7db572')); put(im, 'houses_quarter', 'counting_house', 112, 106); who(im, 'prudence', 196, 112); put(im, 'things', 'coins_drying', 236, 118); put(im, 'furniture', 'strongbox', 30, 116); return im


def bench():
    im = dusk(79); put(im, 'things', 'fountain', 66, 110, 2); put(im, 'nature', 'oak_great', 220, 100); put(im, 'things', 'bench_wide', 150, 112); who(im, 'morvax', 150, 115); who(im, 'maren', 190, 116, 'left'); figure(im, 'beasts', 'cat', 116, 118); return late(im, 79)


def forge():
    im = painted('ui/opening/3b/0', 190, 24); ridge(im, hx('3b2f5c'), hx('6a5388'), 84, 6, 5); ridge(im, hx('2c2349'), hx('4d3c70'), 96, 3, 9); put(im, 'houses_hubs', 'morvax_forge', 94, 110); laid(im, cut('houses_hubs', 'morvax_forge', lit=True), 26, 4)
    put(im, 'furniture', 'table_round_2', 198, 114); [put(im, 'hands_inn', 'mug', x, 92, shaded=False) for x in (190, 206)]; who(im, 'morvax', 172, 114); return im


def brin():
    im = painted('world/hands_quay_room', 150, 84); laid(im, cut('hands_quay', 'brin', 1), 30, 62); put(im, 'things', 'nets', 226, 118, shaded=False); put(im, 'hands_quay', 'gull_stand', 184, 102, shaded=False); put(im, 'things', 'boat_sail', 34, 52, shaded=False); return im


def garrick():
    im = day(83, 'rust' if 'rust' in PAINTBOX else 'earth', sky=LATE, hills=('5d5f92', '7d76a8', '613448', '90494a')); laid(im, cut('headframe', 'back'), 26, 48); laid(im, cut('headframe', 'wheel_0'), 33, 30); laid(im, cut('headframe', 'front'), 30, 60); put(im, 'houses_hubs', 'iron_long', 196, 104)
    put(im, 'headframe', 'heap', 118, 116); put(im, 'headframe', 'tub_full', 86, 118); who(im, 'garrick', 140, 116); put(im, 'things', 'lantern_3', 252, 114); return im


def pike():
    im = Image.new('RGBA', (W, H)); bands(im, GREY, 0, 62, 88); ridge(im, hx('6d8f86'), hx('86a696'), 54, 7, 6, 66); w = [hx(c) for c in PAINTBOX['fen']]; rect(im, 0, 62, W, H - 62, w[3]); rnd = random.Random(4)
    for _ in range(60): rect(im, rnd.randrange(W), rnd.randrange(64, H), rnd.randrange(10, 44), 1, rnd.choice([w[2], w[4], w[2]]))
    put(im, 'houses_hubs', 'stilt_hut', 54, 104, shaded=False); put(im, 'houses_hubs', 'stilt_hut', 224, 86, shaded=False); [put(im, 'nature', n, x, y, shaded=False) for n, x, y in (('reed_3_wet', 104, 92), ('reed_4_wet', 116, 98), ('reed_3_wet', 186, 120), ('reed_4_wet', 252, 116), ('mire_2', 8, 88))]
    figure(im, 'beasts', 'heron', 128, 90, shaded=False); put(im, 'things', 'boat', 158, 112, shaded=False); who(im, 'pike', 158, 106); figure(im, 'beasts', 'frog', 92, 116, shaded=False); return im


def keep():
    im = day(97, 'deepish', sky=GREY, hills=('7c97a0', '97aeb0', '6c8a80', '86a292')); put(im, 'houses_hubs', 'keep', 118, 112); [put(im, 'things', 'standard_red_tower', x, 116) for x in (22, 214)]; [figure(im, 'folk', n, x, y) for n, x, y in (('ulla', 118, 118), ('guard', 62, 116), ('guard', 174, 116))]; [put(im, 'tale_cheese', 'goose', x, 119, k) for k, x in enumerate((232, 246, 260))]; return im


def dance():
    im = day(101); put(im, 'houses_town', 'inn', 122, 92); [put(im, 'things', 'lantern_2', x, 112) for x in (20, 244)]
    out = by_night(im, (20, 82, 60), (244, 82, 60), (134, 104, 92), ('houses_town', 'inn', 122, 92)); laid(out, cut('things', 'garland_lamp'), 54, 12); [laid(out, cut('things', 'lantern_2'), x - 9, 73) for x in (20, 244)]
    for n, x, y, way, k in (('guard', 48, 114, 'right', 6), ('joss', 68, 116, 'left', 5), ('ulla', 108, 113, 'right', 0), ('bram', 130, 114, 'left', 0), ('fenn', 170, 116, 'right', 5), ('mira', 190, 117, 'left', 5), ('serra', 220, 112, 'left', 0)): who(out, n, x, y, way, k, LAMPLIT)
    stars(out, 24, 14, 5); return out


def frost():
    im = painted('ui/opening/6a/0', 20, 62); s = [hx(c) for c in PAINTBOX['snow']]; ridge(im, s[1], s[2], 88, 4, 3); house = tinted(cut('houses_hubs', 'frost_house'), (0.62, 0.64, 0.9)); laid(im, house, 26, 14)
    laid(im, cut('houses_hubs', 'frost_house', lit=True), 26, 14)
    laid(im, tinted(cut('year', 'year_snowman'), (0.8, 0.82, 0.98)), 146, 74); who(im, 'linnea', 196, 112); [laid(im, tinted(cut('nature', n), (0.55, 0.58, 0.85)), x, y) for n, x, y in (('snow_1', 222, 30), ('snow_2', 240, 36))]; return im


def fafnyr():
    im = painted('ui/opening/3/0', 190, 36); about = _about('sit/fafnyr_fly'); cw, ch = about['cell']; laid(im, _open('sit/fafnyr_fly').crop((3 * cw, ch, 4 * cw, 2 * ch)), 4, -42); return im


def snikt():
    im = room('plaster', 'timber', 62, 14); laid(im, cut('furniture', 'shelf_plates'), 30, 14); laid(im, cut('furniture', 'herbs_line'), 104, 10); laid(im, cut('furniture', 'shields'), 190, 14); [who(im, n, x, 88) for n, x in (('sela', 78), ('bram', 108), ('mayor', 170), ('tomas', 198))]; who(im, 'snikt-small', 139, 92) if os.path.getsize(f'{GODOT}/assets/world/folk/snikt-small.png') else None
    put(im, 'tale_dinner', 'table_dinner', 138, 112); put(im, 'tale_dinner', 'napkin_hat', 138, 84, shaded=False); return im


def signe():
    im = sea(5); cliff = cut('isle_gulls', 'cliff'); laid(im, cut('isle_gulls', 'cliff_far'), 196, 62); laid(im, cliff, -8, 40); px = cliff.load(); head = lambda x: 40 + next(y for y in range(cliff.height) if px[x + 8, y][3] > 200)
    put(im, 'isle_gulls', 'slate', 26, head(26) + 4); who(im, 'signe', 54, head(54) + 5, 'right'); [put(im, 'isle_gulls', 'puffin', x, head(x) + 4, k % 4, flip=k % 3 == 1, shaded=False) for k, x in enumerate((74, 88, 103, 117, 132, 147, 164, 180, 196, 210))]; put(im, 'isle_gulls', 'puffin_walk', 38, head(38) + 9, 1, shaded=False); return im


def constance():
    """Her twelve storeys of pigeonholes go on up, out of the picture."""
    im = sea(9, 66); s = [hx(c) for c in PAINTBOX['sand']]; ridge(im, s[3], s[4], 84, 3, 9); ridge(im, s[2], s[3], 110, 2, 19); tower = cut('isle_letters', 'office'); shade(im, 74, 104, 56); laid(im, tower, 74 - tower.width // 2, 104 - tower.height)
    put(im, 'isle_letters', 'line', 222, 92); put(im, 'isle_letters', 'table', 150, 110); who(im, 'constance', 118, 112, 'right'); [put(im, 'isle_letters', n, x, y, shaded=False) for n, x, y in (('bottle', 206, 116), ('sealed', 28, 114), ('gull', 240, 110), ('paper_boat_wet', 240, 76))]; return im


def agatha():
    im = sea(12, 50); s = [hx(c) for c in PAINTBOX['sand']]; ridge(im, s[3], s[4], 62, 3, 7); g = [hx(c) for c in PAINTBOX['grass']]; ridge(im, g[3], g[4], 78, 2, 17); laid(im, cut('isle_pirates', 'court'), -6, 84)
    put(im, 'isle_pirates', 'plane_1', 232, 80); put(im, 'isle_pirates', 'hull_rust', 52, 88); put(im, 'isle_pirates', 'perch', 126, 80); put(im, 'isle_pirates', 'cannon', 176, 78); who(im, 'pirate_agatha', 92, 106, 'right'); figure(im, 'beasts', 'pig', 206, 108, 6)
    [put(im, 'isle_pirates', n, x, y, shaded=False) for n, x, y in (('ball_ours', 186, 104), ('ball_theirs', 176, 116), ('ball_ours', 150, 110), ('cup_1', 22, 108))]; return im


def vesna():
    im = dusk(61, 'basalt'); cone = cut('isle_smoke', 'cone'); laid(im, cone, -18, 92 - cone.height); put(im, 'isle_smoke', 'tree', 200, 108); put(im, 'isle_smoke', 'bench', 40, 116); put(im, 'isle_smoke', 'rack', 88, 112); who(im, 'vesna', 128, 114); im = late(im, 61); laid(im, cut('isle_smoke', 'cone', lit=True), -18, 92 - cone.height); laid(im, cut('isle_smoke', 'tree', lit=True), 200 - 65, 108 - 112); return im


def anselm():
    """Patience from above, as he draws her: her shell, her oaks, her goats; and her eye, on him."""
    im = Image.new('RGBA', (W, H)); w = [hx(c) for c in PAINTBOX['water']]; rect(im, 0, 0, W, H, w[3]); rnd = random.Random(8); [rect(im, rnd.randrange(W), rnd.randrange(H), rnd.randrange(8, 34), 1, rnd.choice((w[4], w[2], w[4]))) for _ in range(70)]
    about = json.load(open(f'{GODOT}/assets/world/isle_turtle/turtle.json')); things = _open('world/isle_turtle/things'); mid = (-22, 62); piece = lambda n: things.crop((about['things'][n][0], about['things'][n][1], about['things'][n][0] + about['things'][n][2], about['things'][n][1] + about['things'][n][3]))
    hw, hh, fx, fy = about['head']; laid(im, _open('world/isle_turtle/head').crop((0, hh * 2, hw, hh * 3)), mid[0] + 214 - fx, mid[1] - fy); laid(im, _open('world/isle_turtle/shell'), mid[0] - about['shell'][0], mid[1] - about['shell'][1])
    for n, x, foot in (('oak_a', 26, 46), ('oak_c', 112, 56), ('hut', 66, 64), ('young_b', 138, 88), ('bush_a', 20, 112), ('desk', 92, 92), ('goat_0_side', 46, 98), ('goat_1_graze', 128, 108), ('goat_2_front', 62, 112)): what = piece(n); shade(im, x, foot, int(what.width * 0.7)); laid(im, what, x - what.width // 2, foot - what.height)
    who(im, 'anselm', 92, 84); return im


def bertil():
    """The burnt bank west of the bridge: his five pegs, and what has come up round them."""
    im = day(71, 'ashfield', sky=DAY, hills=('8d8a9a', 'a7a3ac', '6a6272', '837a84')); g = [hx(c) for c in PAINTBOX['grass']]; d = ImageDraw.Draw(im); rnd = random.Random(5); trees = (('oak_young_2', 40, 100), ('ash_young_2', 92, 92), ('fir_young_2', 150, 96), ('yew_young_2', 118, 114), ('oak_young_1', 196, 110))
    for k, far, wide in ((2, 20, 26), (3, 15, 20), (4, 12, 9)):
        for _, x, foot in trees:
            for _ in range(7): dx, dy, r = rnd.randint(-far, far), rnd.randint(-far // 4, far // 4), rnd.randint(wide // 2, wide); d.ellipse([x + dx - r // 2, foot + dy - r // 9 - 1, x + dx + r // 2, foot + dy + r // 9 + 1], fill=g[k])
    for n, x, foot in sorted(trees, key=lambda t: t[2]): put(im, 'felled', n, x, foot)
    who(im, 'bertil', 230, 108, 'left'); [put(im, 'nature', n, x, y, shaded=False) for n, x, y in (('flower_white_1', 54, 104), ('flower_blue_1', 106, 98), ('flower_white_1', 172, 102))]; return im


def mirelle():
    """The card hardly holds it, and she has chosen the largest there is."""
    im = day(67); put(im, 'houses_homes', 'cottage_thatch', 250, 96); put(im, 'nature', 'oak_great', 14, 98); put(im, 'houses_bank', 'town_bank', 122, 117); who(im, 'mirelle', 219, 116, 'left'); return im


def maren():
    im = dusk(103); put(im, 'houses_homes', 'cottage_thatch', 84, 102); put(im, 'things', 'bench_wide', 172, 110); who(im, 'maren', 172, 113); figure(im, 'beasts', 'cat', 198, 114); put(im, 'nature', 'oak_great', 236, 98); put(im, 'things', 'lantern_1', 146, 106)
    put(im, 'nature', 'flower_white_1', 30, 114); put(im, 'nature', 'flower_blue_1', 118, 116); im = late(im, 103); laid(im, cut('houses_homes', 'cottage_thatch', lit=True), 24, -4); laid(im, cut('things', 'lantern_1', lit=True), 137, 67); return im


def pip():
    """His own hand: chalks on the back of a bill, the goose the largest thing there is."""
    im = Image.new('RGBA', (W, H), hx('f8f2e2')); d = ImageDraw.Draw(im); ink, red, blue, green, gold = (hx(c) for c in ('4b3345', 'c2413f', '44699a', '5c8f4e', 'e0a032'))
    def scrawl(pts, c, w=2): d.line([(x + (k * 7 % 3) - 1, y + (k * 5 % 3) - 1) for k, (x, y) in enumerate(pts)], fill=c, width=w, joint='curve')
    for x in range(0, W, 7): scrawl([(x, 112 - (x * 13 % 5)), (x + 5, 106 + (x * 7 % 5)), (x + 8, 114)], green)
    scrawl([(60, 92), (50, 74), (62, 60), (96, 58), (126, 64), (148, 50), (140, 72), (120, 92), (88, 98), (60, 92)], ink, 3); scrawl([(62, 62), (56, 40), (58, 22), (68, 14), (78, 20), (76, 32), (72, 44), (76, 60)], ink, 3)
    for k in range(7): scrawl([(70 + k * 9, 66 + k % 3 * 2), (66 + k * 9, 84 - k % 2 * 3)], hx('cdb27f'), 1)
    d.polygon([(58, 24), (40, 30), (58, 31)], fill=gold, outline=ink); rect(im, 65, 21, 3, 3, ink); scrawl([(84, 98), (84, 112), (76, 114)], gold, 3); scrawl([(108, 96), (108, 111), (100, 114)], gold, 3)
    scrawl([(178, 70), (176, 92), (170, 110)], ink, 3); scrawl([(177, 92), (186, 110)], ink, 3); scrawl([(162, 84), (177, 76), (192, 82)], ink, 3); d.ellipse([170, 54, 186, 70], fill=hx('f8f2e2'), outline=ink, width=2); d.rectangle([188, 82, 202, 94], outline=ink, fill=hx('ba8d7b'), width=2); scrawl([(172, 72), (196, 84)], ink, 2); scrawl([(168, 56), (178, 48), (188, 56)], red, 3)
    d.ellipse([11, 12, 33, 34], outline=gold, width=3); [scrawl([(22 + int(15 * math.cos(a)), 23 + int(15 * math.sin(a))), (22 + int(21 * math.cos(a)), 23 + int(21 * math.sin(a)))], gold) for a in (0, 0.8, 1.6, 2.4, 3.2, 4.0, 4.8, 5.5)]
    scrawl([(212, 110), (212, 84), (230, 68), (248, 84), (248, 110)], blue, 3); scrawl([(206, 86), (230, 64), (254, 86)], red, 3); rect(im, 226, 94, 9, 16, blue); return im


# a card: its paper, its stamp, what its sender left on it and where (the mark's own corner, on the card)
CARDS = {
    'hilda': (hilda, KRAFT, 'pick', 'soot', (238, 138)), 'odo': (odo, PAPER, 'goose', 'coin', (246, 150)), 'sela': (sela, PAPER, 'bell', 'ring', (222, 138)), 'aldric': (aldric, WHITE, 'bell', 'wax', (246, 148)),
    'bram': (bram, PAPER, 'goose', 'cheese', (212, 142)), 'ana': (ana, WHITE, 'goose', 'thread', (64, 166)), 'tomas': (tomas, PAPER, 'bell', 'petal', (232, 146)), 'hessa': (hessa, WHITE, 'bell', 'petal', (232, 146)),
    'vex': (vex, COLD, 'goose', 'blot', (232, 142)), 'nell': (nell, KRAFT, 'goose', 'blot', (232, 142)), 'hortense': (hortense, PAPER, 'goose', 'paw', (240, 148)), 'bakers': (bakers, PAPER, 'goose', 'flour', (200, 140)),
    'auberon': (auberon, WHITE, 'bell', 'feather', (218, 144)), 'gudrun': (gudrun, KRAFT, 'goose', 'thread', (64, 166)), 'tilly': (tilly, COLD, 'bell', 'soot', (238, 138)), 'osmund': (osmund, COLD, 'goose', 'drops', (200, 142)),
    'prudence': (prudence, WHITE, 'bell', 'coin', (246, 150)), 'bench': (bench, PAPER, 'goose', 'blot', (232, 142)), 'forge': (forge, KRAFT, 'far', 'soot', (238, 138)), 'brin': (brin, WHITE, 'fish', 'drops', (200, 142)),
    'garrick': (garrick, KRAFT, 'pick', 'soot', (238, 138)), 'pike': (pike, PAPER, 'reed', 'drops', (200, 142)), 'keep': (keep, COLD, 'tower', 'wax', (246, 148)), 'dance': (dance, PAPER, 'bell', 'ring', (222, 138)),
    'frost': (frost, COLD, 'flake', 'drops', (200, 142)), 'fafnyr': (fafnyr, PAPER, '', '', (0, 0)), 'snikt': (snikt, KRAFT, 'goose', 'cheese', (212, 142)), 'signe': (signe, WHITE, 'far', 'feather', (218, 144)),
    'constance': (constance, PAPER, 'far', 'wax', (246, 148)), 'agatha': (agatha, KRAFT, 'far', 'ring', (222, 138)), 'vesna': (vesna, KRAFT, 'far', 'soot', (238, 138)), 'anselm': (anselm, PAPER, 'far', 'blot', (232, 142)),
    'bertil': (bertil, KRAFT, 'goose', 'petal', (232, 146)), 'mirelle': (mirelle, WHITE, 'bell', 'coin', (246, 150)), 'pip': (pip, PAPER, 'goose', 'goose', (196, 138)), 'maren': (maren, PAPER, 'bell', 'wax', (246, 148)),
}


def scorched(im):
    """Where he held it: one corner gone, brown, then black, then nothing."""
    rnd = random.Random(7); px = im.load()
    for x in range(im.width):
        for y in range(im.height):
            far = math.hypot(im.width - x, (im.height - y) * 1.3) + 5 * math.sin(x / 5) + 4 * math.sin(y / 4) + rnd.choice((0, 0, 1))
            if far < 34: px[x, y] = (0, 0, 0, 0)
            elif far < 38: px[x, y] = hx('2e2036')
            elif far < 44: px[x, y] = hx('55303e')
            elif far < 54: px[x, y] = hx('a07850')
            elif far < 62: px[x, y] = draw.PAPER[3]


def front(name):
    scene, paper, stamp, mark, at = CARDS[name]; im = draw.card(paper, sum(map(ord, name))); draw.ring(im, 9, 9, W + 2, H + 2, paper[5]); im.paste(scene(), (WINDOW[0], WINDOW[1])); rect(im, 9, 132, W + 2, 1, paper[0])
    if stamp: im.alpha_composite(cut('hands_post', 'stamp_' + stamp), (246, 5)); im.alpha_composite(cut('hands_post', 'postmark'), (206, 8))
    if mark: left = cut('hands_post', 'mark_' + mark); left = left.crop(left.getbbox()); im.alpha_composite(left.crop((0, 0, min(left.width, im.width - at[0]), min(left.height, im.height - at[1]))), at)
    if name == 'fafnyr': scorched(im)
    return im


if __name__ == '__main__':
    if sys.argv[1:2] == ['look']:
        names = sys.argv[3:] or list(CARDS); wide = 4; sheet = Image.new('RGBA', (wide * 292, -(-len(names) // wide) * 196), hx('3b3656'))
        for k, name in enumerate(names): sheet.alpha_composite(front(name), (k % wide * 292 + 4, k // wide * 196 + 4))
        sheet.save(sys.argv[2]); sys.exit()
    os.makedirs(OUT, exist_ok=True)
    for name in CARDS: front(name).save(OUT + name + '.png', optimize=True)

"""`preview.py HOUR OUT.png [boxes] [wide] [t=0] [age=4]`: every layer laid together at that hour, 3 screen pixels to one, the way the game shows it. `preview.py sheet OUT.png`: the five hours together."""
import json, os, sys
from PIL import Image, ImageChops, ImageDraw, ImageFilter
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = HERE + '/out/'
HOURS = 'golden', 'dusk', 'night', 'dawn', 'day'; FRAME = (66, 40, 493, 280)
LIT = {'golden': 0, 'dusk': .8, 'night': 1, 'dawn': .25, 'day': 0}

def recolour(im, hour):
    """The game's own way: each colour looked up in hours.png, at that hour's row."""
    h = Image.open(OUT + 'hours.png').convert('RGB'); d = h.load(); row = HOURS.index(hour); to = {d[i, 0]: d[i, row] for i in range(h.width)}
    im = im.convert('RGBA'); return Image.frombytes('RGBA', im.size, b''.join(bytes(to[p[:3]] + (p[3],)) if p[3] else b'\0\0\0\0' for p in im.getdata()))

def picture(hour, t=0, age=4):
    j = json.load(open(OUT + 'title.json')); j = {**j, **(j['ages'] + [{}])[age]}; im = Image.new('RGBA', (560, 320)); lay = lambda n: recolour(Image.open(OUT + n + '.png'), hour)
    for n in ('sky', 'clouds_far', 'clouds_near', 'range', 'lands', 'valley', 'hill', 'cast', 'grass'):
        if n == 'cast':
            for who, k in (('cat', 4), ('courier', 6)):
                s = lay(who); w = s.width // k; f = s.crop((w * (t % k), 0, w * (t % k + 1), s.height)); x, y = j[who]; im.alpha_composite(f, (x - w // 2, y - s.height + 1))
            continue
        im.alpha_composite(lay(n if n != 'valley' or age == 4 else f'valley_{age}').crop((0, 0, 560, 320)))
        if n == 'valley' and LIT[hour]: im = lamps(im, j['lamps'], LIT[hour])
        if n == 'sky' and hour == 'night':
            import random; r = random.Random(4); x0, y0, x1, y1 = j['stars']; d = im.load()
            for i in range(90): d[r.randrange(x0, x1), int(y0 + (y1 - y0) * r.random() ** 1.6)] = r.choice(((233, 238, 224, 255), (120, 146, 186, 255), (120, 146, 186, 255), (160, 180, 205, 255)))
    return im

def lamps(im, ls, share):
    """A stand-in for the game's lights: a warm pixel or two, and a glow round it."""
    ls = ls[:round(len(ls) * share)]; glow = Image.new('RGB', im.size); g = ImageDraw.Draw(glow)
    for x, y, k, *_ in ls:
        for r, c in {'w': ((4, (26, 13, 3)), (2, (40, 22, 6))), 'f': ((14, (30, 14, 3)), (6, (50, 24, 6))), 'l': ((9, (24, 12, 3)), (5, (38, 20, 5)), (2, (60, 34, 10))), 'h': ((16, (22, 15, 6)), (8, (44, 30, 12)), (3, (80, 60, 24)))}[k]: g.ellipse((x - r, y - r, x + r, y + r), fill=c)
    out = ImageChops.add(im.convert('RGB'), glow.filter(ImageFilter.GaussianBlur(1.2))).convert('RGBA'); d = out.load()
    for x, y, k, *_ in ls:
        for a, b in {'w': ((0, 0), (0, 1)), 'l': ((0, 0),), 'f': (), 'h': ((0, 0), (1, 0), (0, 1), (1, 1))}[k]: d[x + a, y + b] = (255, 226, 138, 255) if b == 0 else (255, 178, 84, 255)
    return out

def shown(hour, boxes=False, wide=False, t=0, age=4):
    im = picture(hour, t, age); im = im if wide else im.crop(FRAME); im = im.resize((im.width * 3, im.height * 3), 0); d = ImageDraw.Draw(im); ox, oy = (0, 0) if wide else FRAME[:2]
    if boxes:
        for x0, y0, x1, y1 in ((176, 62, 383, 93), (82, 112, 199, 237)): d.rectangle(((x0 - ox) * 3, (y0 - oy) * 3, (x1 - ox) * 3, (y1 - oy) * 3), outline=(255, 255, 255, 255), width=2)
    return im.convert('RGB')

if __name__ == '__main__':
    a = sys.argv[1:]; t, age = (next((int(k[len(n):]) for k in a if k.startswith(n)), d) for n, d in (('t=', 0), ('age=', 4)))
    if a[0] == 'sheet':
        s = Image.new('RGB', (2 * 854 + 12, 3 * 484 + 4), (24, 18, 30))
        for i, h in enumerate(HOURS): s.paste(picture(h, i, age).crop(FRAME).resize((854, 480), 0).convert('RGB'), (4 + i % 2 * 858, 4 + i // 2 * 484))
        s.save(a[1])
    else: shown(a[0], 'boxes' in a, 'wide' in a, t, age).save(a[1])

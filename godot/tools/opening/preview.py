"""`preview.py N SECOND OUT.png [scale=3] [grey] [canvas]`: picture N laid together as the game shows it at that second. `canvas`: all 480 x 270 of it."""
import json, math, os, sys
from PIL import Image, ImageChops, ImageDraw
from pack import RINGS
HERE = os.path.dirname(os.path.abspath(__file__)); SCREEN = (427, 240); MID = (26.5, 15)

def camera(keys, t):
    """The screen's corner in the picture at `t`: from key to key, easing."""
    if t <= keys[0][2]: return keys[0][:2]
    for (x0, y0, a), (x1, y1, b) in zip(keys, keys[1:]):
        if t <= b: u = (t - a) / (b - a); u = u * u * (3 - 2 * u); return x0 + (x1 - x0) * u, y0 + (y1 - y0) * u
    return keys[-1][:2]
def along(keys, t):
    """A sheet's corner on its path: straight from point to point."""
    if t <= keys[0][2]: return keys[0][:2]
    for (x0, y0, a), (x1, y1, b) in zip(keys, keys[1:]):
        if t <= b: u = (t - a) / (b - a); return x0 + (x1 - x0) * u, y0 + (y1 - y0) * u
    return keys[-1][:2]
def frame(s, t):
    """Which frame of a sheet shows at `t`, or None. fps alone: it goes round. "on": it starts there, once, and its last frame stays ("gone": then nothing). "hold": its first frame is there before that. "until": it is not there from then on. "beat": seconds a frame, one by one (without "on" it goes round)."""
    if t >= s.get('until', 1e9): return None
    if t < s.get('on', 0): return 0 if s.get('hold') else None
    t -= s.get('on', 0) - s.get('from', 0); n = s['frames']
    if 'beat' in s:
        i = 0; t = t if 'on' in s else t % sum(s['beat'])
        while i < n - 1 and t >= s['beat'][i]: t -= s['beat'][i]; i += 1
        return None if s.get('gone') and i == n - 1 and t >= s['beat'][i] else i
    i = int(t * s.get('fps', 6))
    if 'on' in s and not s.get('loop'): return (None if s.get('gone') else n - 1) if i >= n else i
    return i % n
def picture(n, t, canvas=False):
    d = f'{HERE}/{n}/'; j = json.load(open(d + f'{n}.json')); cx, cy = camera(j['camera'], t); im = Image.new('RGBA', SCREEN if not canvas else (480, 270), (0, 0, 0, 255))
    off = (lambda k: (0, 0)) if canvas else (lambda k: (-round(MID[0] + (cx - MID[0]) * k), -round(MID[1] + (cy - MID[1]) * k)))
    def lay(src, x, y):
        a, b = max(0, -x), max(0, -y); src = src.crop((a, b, src.width, src.height))
        if src.width > 0 and src.height > 0 and x + a < im.width and y + b < im.height: im.alpha_composite(src, (x + a, y + b))
    for i, (name, depth) in enumerate(j['layers']):
        lay(Image.open(d + name).convert('RGBA'), *off(depth))
        for s in j['sheets']:
            if s.get('over', len(j['layers']) - 1) != i: continue
            f = frame(s, t)
            if f is None: continue
            sh = Image.open(d + s['file']).convert('RGBA'); w = sh.width // s['frames']; ox, oy = off(s['depth']); x, y = along(s['path'], t) if 'path' in s else s['at']; lay(sh.crop((w * f, 0, w * f + w, sh.height)), round(x) + ox, round(y) + oy)
        if j.get('snow') and i == j['snow'].get('over', len(j['layers']) - 1): snow(im, j['snow'], t)
        if j.get('embers') and i == j['embers'].get('over', len(j['layers']) - 1): embers(im, j['embers'], t)
    im = im.convert('RGB')
    for x, y, r, c, *on in j['lights']:
        if on and t < on[0]: continue
        ring = Image.new('L', im.size); d, (ox, oy) = ImageDraw.Draw(ring), off(1)
        for out, light in RINGS: d.ellipse([x + ox - r * out, y + oy - r * out, x + ox + r * out, y + oy + r * out], fill=light)
        im = ImageChops.add(im, ImageChops.multiply(Image.new('RGB', im.size, rgb(c)), Image.merge('RGB', (ring,) * 3)))
    return im
def embers(im, s, t):
    """A stand-in for the game's sparks: they rise."""
    import random; r = random.Random(3); px = im.load()
    for i in range(s.get('flakes', 60)):
        z = r.random(); x, y = r.uniform(0, 460), r.uniform(0, 260); a = (x + s.get('wind', -14) * t * (.5 + z) + 4 * math.sin(t * (1 + z) + i)) % im.width; b = (y - s.get('rise', 26) * t * (.5 + z)) % im.height
        for q in ((0, 0), (1, 0), (0, 1)) if z > .8 else ((0, 0),):
            if int(a) + q[0] < im.width and int(b) + q[1] < im.height: px[int(a) + q[0], int(b) + q[1]] = tuple(int(c * (.6 + .4 * z)) for c in rgb(s.get('color', 'ffb850'))) + (255,)
def snow(im, s, t):
    """A stand-in for the game's flakes."""
    import random; r = random.Random(7); px = im.load()
    for i in range(s.get('flakes', 60)):
        z = r.random(); x, y, v = r.uniform(0, 500), r.uniform(0, 260), 10 + 26 * z; a = (x + s.get('wind', -8) * t * (.4 + z) + 5 * math.sin(t * (.6 + z) + i)) % im.width; b = (y + v * t) % im.height
        for q in ((0, 0), (1, 0), (0, 1), (1, 1)) if z > .82 else ((0, 0),):
            if int(a) + q[0] < im.width and int(b) + q[1] < im.height: px[int(a) + q[0], int(b) + q[1]] = tuple(int(c * (.45 + .55 * z)) for c in rgb(s.get('color', 'e6eef8')))+ (255,)
def rgb(c): return tuple(int(c.lstrip('#')[i:i + 2], 16) for i in (0, 2, 4))

if __name__ == '__main__':
    a = [v for v in sys.argv[1:] if v not in ('grey', 'canvas') and '=' not in v]; k = next((int(v[6:]) for v in sys.argv if v.startswith('scale=')), 3)
    im = picture(a[0], float(a[1]), 'canvas' in sys.argv); im = im.convert('L').convert('RGB') if 'grey' in sys.argv else im; im.resize((im.width * k, im.height * k), 0).save(a[2])

"""The title's brushes and its colours. A layer holds names of colours, not colours: each has its five hours (golden, dusk, night, dawn, day: the last the game's alone, from the hill, HillPicture)."""
import math, os, sys
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.append(f'{HERE}/../portraits')
from kit import curve, turn
W, H = 560, 320
HOURS = 'golden', 'dusk', 'night', 'dawn', 'day'
SUN, MOON, SEA = (214, 137), (214, 109), 150  # where it sets, where it rises, the horizon

# ---------------------------------------------------------------- colours, light to dark: a row an hour
PAL = {}
def ramp(name, *rows):
    rows = [r.split() for r in rows]; assert len(rows) == 5 and len({len(r) for r in rows}) == 1, (name, [len(r) for r in rows])
    for i, c in enumerate(zip(*rows)): PAL[f'{name}{i}'] = c
    return [f'{name}{i}' for i in range(len(rows[0]))]
def rgb(c): return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4))

SKY = ramp('sky', '6f9ab8 80a6bc 93b2bd a8bfbb bcc9b6 d2d5b0 e6dda8 f4dd9e fbd48e fcc67e f9b372 f6a56a',
                  '2a2658 382c69 4a3478 623d84 7d468a 9d508c be5e8a d86f82 ea857a f59e74 fbb87a ffd18a',
                  '0a0e2c 0c1335 101a40 14214c 1a2959 203466 283f72 324c7f 3c5a8a 45658f 4d6f95 53769a',
                  '86a0cf 98aed5 acb9d9 c0c3db d2cbda e2d2d7 efd8d0 f8dec8 fee6c2 ffeec4 fff4cc fff8d8',
                  '4482bd 4f8fc7 5d9ccf 6ca8d6 7db5dc 90c1e2 a3cde7 b5d7ea c6e0ec d5e7ee e3edec eef3ea')
SUNC = ramp('sun', 'fffbe2 fff0b8 ffdc92', 'ffd18b ffd28a fed18a', '53769b 52769a 53759a', 'fff8d9 fff7d8 fef8d8', 'eff3ea eef4ea eef3eb')
MOONC = ramp('moon', 'fbd48f fbd38e fad48e fbd58e', 'ea857b ea847a e9857a ea867a', 'fdfbee dfe6de c6d4d8 5476a2', 'fff3e0 f9e6d2 f4dfd0 fee7c2', 'c7e0ec c6e1ec c6e0ed c5e0ec')
BANK = ramp('bk', 'ffe6a6 f7c192 d8a294 ae8fa0 9785a0', 'ffc682 f28a7a b25e8a 7e4886 653e7c', '7592b8 41598a 2b3d6e 21305f 1c2852', 'fff4de f7d4ce d6b7cb b8a8ca a69ec6', 'ffffff e9f1f6 cfdeea b3c9de 9db8d4')
FARC = ramp('cf', 'fff3d2 fddcaa f2c29e dba99c c096a0 a68ba4', 'ffcf90 ff9f7c e8788a c05e90 934f8e 6c4482', '88a0c4 6380ab 486493 344d7d 273c6b 1e2f5a', 'fffce9 ffead7 fad4cd e8bfcb cfb0cd b4a5ca', 'ffffff f3f7f9 deeaf2 c8dbea b3cce1 9fbcd7')
NEARC = ramp('cn', 'fff8da ffe29f ffc27a ef9d74 cb8280 a07188 7d6c92', 'ffe29a ffae78 f97b78 d05882 964588 663a7c 46316c', 'b4c8e0 7892ba 506b9a 385080 293b6c 1f2e5a 182449', 'fffdf1 ffefd9 fed5c5 f0b9c1 d2a6c3 b09ac5 9292c3', 'ffffff f6f9fa e4edf4 cbdcea afc7de 97b3d1 86a3c6')

SNOW = ramp('sn', 'fff1d2 f7d5b6 dab2b0 b99db1 9d8fb1', 'ffbc9c ed8f92 bd7098 905c97 6f4f8e', '95acce 7089b4 516999 3d5282 304170', 'fff5eb f8ddd9 ddc4d5 c0b1d1 a7a4cc', 'ffffff e8f0f6 c9d9e8 a7bed8 8ea8c8')
MOUNT = ramp('mt', 'f0c89c d8a78e ba8b88 9b7787 80667f 685878 55496d 453d60', 'ef948a c97489 9f5c8a 7c4b88 603f7f 4a3672 3a2e64 2e2654', '6683b0 4d6798 3b5182 2d406d 24345b 1c294b 16213e 111a32', 'ebc9ca d3b2c8 b99ebc 9f8eb5 8780ab 7271a0 616490 525881', 'e0d2c6 c4b4ae a99ba2 8f8799 78748f 636380 525472 444863')
EMBER = ramp('mg', 'f0c89b d8a78d ba8b87 9b7786 806680 685877 55496c', 'ffa07e e67c74 b9606f 8f4a72 6f3d6d 543460 402b56', 'c07a6c 9a5a62 744459 543555 3f2b4e 2e2243 221b38', 'ebc9c9 d3b2c7 b99ebb 9f8eb4 8780aa 7271a1 616491', 'e0d2c5 c4b4ad a99ba1 8f8798 787490 636381 525473')
LAVA = ramp('lv', 'ffe08c f79652 cb5a42', 'ffe894 ff9148 e34e3c', 'ffeea0 ff9640 dc452f', 'ffdca6 f29672 c26558', 'ffd98a ee8a50 c25a48')
RED = ramp('rd', 'e6b08c cb9079 ae7672 8a5f6e 664a66', 'ea857a bf5d69 954765 6b3963 4a2c5c', '6e729c 55537c 42416c 303159 23264c', 'e6bab5 cda0a5 ad8899 8c7591 6b6189', 'dca394 c08078 a2686c 7f5768 5f4861')

SEAC = ramp('se', 'ffe3a4 f3c88f d2b196 a4a6a2 7c9aa0 608798 4f748c', 'ffca8c f3968b c07694 895f9a 625694 4a4b86 3b4176', '86a7c2 5a7da4 41618e 304b7a 263d68 1e3158 182848', 'fff1d4 f4d8cb d5c5d1 b5b5d1 99a7cc 839ac3 718bb6', 'a6d5dc 92cad6 7abccd 61aac0 4a95b2 3a80a2 306d92')
GLINT = ramp('gl', 'fff6cc ffe4a2', 'ffe5a4 ffbd86', 'f6f8e6 bfd4e0', 'fffff3 fff1dd', 'd9eff2 b4dce8')
FARH = ramp('fh', 'dccb9c bbbb90 98a88b 7a9189 647d85', 'cf9195 977894 6d6991 515a8c 404c7d', '4a6590 385279 2c4467 223758 1b2d4a', 'dbd2cc bcc3c6 9eb1bf 859cb3 6e88a5', 'cddcb2 adc8a5 8eb29c 739b97 5e8692')
CHALK = ramp('ck', 'fff4d8 efd9b6 c9ae9e 9a8b94 716c82', 'ffc6a8 dd9698 a4749a 74588f 524578', '93a9c8 6b84ac 4c638e 374b74 293a5e', 'fff8ea f0ded8 d1c3cf aca9c4 8b91b4', 'ffffff ebeff0 c8d3de 97a8bf 6e7f9b')

FIELD = ramp('fd', 'f4de8c dccf76 bdbb68 97a45f 72905c 547759 3f5f56', '93a59a 6e8f93 527a87 41687b 33576e 284760 1f3952', '43607f 34516e 29435f 203651 192b44 142338 0f1b2d', 'e0dbbb c4d0b4 a3bdaa 84a99f 699392 537984 436276', 'e8e690 ced56c b1c458 90b14f 6d994b 4e7f4c 3a6750')
MIST = ramp('mi', 'dccf75 bdbb69 97a45e', '6e8f94 527a88 41687c', '34516f 294360 203652', 'fff0e6 f1e0e2 dccfdd', 'ced56d b1c459 90b150')
TREE = ramp('tr', 'cbb65e 95994f 68814d 496b4d 35554b 284347 1f343f', 'c98d86 5a7e82 3b6573 2b5063 203e54 183044 122437', '4c6f8c 2f4e6a 203a54 172d43 112235 0d1a2a 0a1421', 'c4c69e 95af96 719690 567d81 427374 355264 2b4356', 'bccf5a 88ae4b 5f944a 45794a 34624a 284f48 1f3d42')
RIVER = ramp('rv', 'ffe7ac f0cd96 b9bfa2 86a8a2 5f8c94 4a7284', 'ffc98e ee9490 a5739a 6a6096 4a5486 394674', '8db0c6 5c80a5 3f608c 2d4a76 233b62 1c3051', 'fff0d6 efd9d2 cbccd6 a4b6cd 82a0bf 698aad', 'd8f0ec b2e0e0 88cbd4 62b1c6 4897b2 397e9c')
WARMW = ramp('rw', 'b9bfa3 86a8a3', 'ffb468 c9807a', 'ffc060 b87a50', 'cbccd7 a4b6ce', '88cbd5 62b1c5')
WALL = ramp('wl', 'ffeac0 eec89b cb9f86 98757c 6b5668', 'f2b09c c08792 8c6388 624c76 473a63', '7285ab 52658f 3c4c73 2c395c 212c4a', 'fce7d8 e6cac5 c5a9b5 9a8aa4 777292', 'fffbee f3e4cc d6c2b4 a3939f 6f6a80')
ROOF = ramp('rf', 'f6a964 d9764c a7504a 74394a 522c42', 'e88a7c b85b70 844468 583458 3f2849', '6470a0 48507f 353b64 272c4e 1d213e', 'f0b49c cf8c86 a56d7b 7e5571 604560', 'f0a06a d8704e b04e48 7e3c48 583041')
SLATE = ramp('sl', 'c3bd9c 8b9998 647789 4a4f70 383a56', 'b98a9c 796f94 54588a 3e4272 2e315a', '6f8db2 4c6690 384c75 2a395c 1f2b48', 'd9cfd0 a9afc0 8493b0 676f94 505878', 'b9cbd6 86a3bc 607fa2 475c82 374463')
STONE = ramp('st', 'f7dfb4 d4b999 aa978e 7f7381 5b546d', 'd59a9a a2799a 76608f 554b7b 3e3a63', '6b83aa 4e648f 3a4c74 2b3a5c 202c48', 'f3e1d6 d8c6c9 b5abbd 9290ab 73779a', 'f2efe2 d3d1cb aeafb5 848a9b 5f667d')
INKC = ramp('ink', '2e2036', '211a3c', '0c1024', '3b3350', '2b2438')

HILL = ramp('hg', 'fbe984 d2c95e a2b150 76974a 547e48 3d6648 2f5047 253f41 1c2f37', 'f3a78c 6f9a88 4c7d78 376a70 295762 1f4553 173645 112838 0d1e2d', '8fb2cc 47708a 2f5570 21425b 193449 13293a 0f202e 0b1824 08111b', 'fff2d2 cdd3aa a3bf9f 7ea795 638f89 4d787b 3d626c 314f5c 273e4c', 'eeee8c ccd85f a4c04f 7fa84a 5d8f49 447649 345f49 294b43 1e383b')
FLOWER = ramp('fl', 'fffbea f8d24e e8694e b48ad0', 'f6cfd0 f0a85c d14a5c 9a72c4', 'b9cfe6 8f98a0 6d4a78 5f6cae', 'fffdf4 fbdc86 ec8a80 c3a3da', 'ffffff ffd93e ee5a48 a67fd6')
WOOD = ramp('wd', 'f0bf7c bf8453 8c5a42 5f3c3c 432b36', 'e09a80 9a6266 6a4458 483050 33243f', '6d86a8 44587c 303f60 222d4a 182038', 'ecc8a8 bf9484 8e6c70 685062 4d3e54', 'e5be88 b98655 8a5d44 60403e 452e38')
EARTH = ramp('ea', 'f3d79a d5b07a a98464', 'd89a88 a07480 70566e', '5f7fa0 456082 324866', 'f0dcc4 d2b8a8 a99390', 'f2deae d8b98a ad8f70')
POOL = ramp('po', 'f3d79b d5b07b a98465', 'eab07c c98a72 8e6878', 'e0ad68 a86c46 60403f', 'f3dcc0 d6b8a4 ab9490', 'f2dfb0 d8ba8c ad9072')
WGLOW = ramp('wg', 'ffeabf eec89a cb9f87', 'ffc890 dc9a7c a6727a', 'eeb97c b67c54 70504f', 'fce7d6 e8cac0 c8aab2', 'fffbed f3e4cb d6c2b3')
SCARF = ramp('sc', 'ff9a6a e8452f b22a30 74203a', 'ff8a6c e23c38 a62440 6a1c42', 'c66a72 a2303f 701f3a 471832', 'ffa488 ea5a4c b83c48 7c2e4a', 'ff8a6a e63e34 b22834 76203c')
COAT = ramp('co', 'e9bd86 a87c56 7d5744 5a3d3f 3f2a38', 'f0a082 95625c 6b4653 4a334d 342540', '93adc8 4d5f80 353f5c 262d47 191f36', 'e6c4a2 ac8a74 836663 614d5a 473b50', 'dfc094 a37f5f 795b4b 573f43 3d2c3a')
LEATHER = ramp('le', 'eeb068 b8763f 7f4c36', 'e0907a 9a5c50 663c48', '7a7f98 4d5068 34374f', 'eec096 bd8c68 8a6058', 'e6b070 b27845 7b4e3a')
PAPER = ramp('pa', 'fffbe8 e8d5b0 c23b36', 'ffe6d2 d3a8a4 b03040', 'ccdbe8 8fa3bf 80303f', 'fffdf2 ecdccb c8504c', 'ffffff e6dfcc c43a38')
CAT = ramp('ca', 'ffd07a f59a3c cf6a2c 95432f fff2d6 9fc04a', 'ffb478 e27e42 b2543c 7a3444 f6d2c0 a9b850', 'b79a8c 8f6a62 6b4c55 46364d b3c0d0 cfe06a', 'ffd49a f2a462 cc7850 985648 fff4e2 a4bf6a', 'ffcf82 f29a42 cc6c32 914634 fffaf0 94bf4e')

def worn(ramp, over, by):
    """`ramp`'s colours with those of `over` laid on them, each so much (`by`): hour by hour."""
    def mix(a, b, k): return ''.join('%02x' % round(p + (q - p) * k) for p, q in zip(rgb(a), rgb(b)))
    return {name: tuple(mix(a, b, k) for a, b in zip(PAL[name], PAL[on])) for name, on, k in zip(ramp, over, by)}
def year():
    """The land's colours as they are, once it has turned, and under snow."""
    dry, snow = [EARTH[i] for i in (0, 0, 1, 1, 2, 2, 2, 2, 2)], lambda *at: [SNOW[i] for i in at]
    turned = {**worn(TREE, [ROOF[i] for i in (0, 1, 1, 2, 3, 4, 4)], (.6, .62, .58, .5, .4, .3, .2)), **worn(FIELD, dry, (.45, .5, .5, .45, .4, .3, .2)), **worn(HILL, dry, (.4, .5, .5, .45, .4, .32, .24, .16, .1)), **worn(FLOWER, dry, (.4, .5, .6, .6))}
    white = {**worn(FIELD, snow(0, 0, 1, 1, 2, 3, 4), (.95, .95, .94, .92, .9, .88, .85)), **worn(MIST, snow(1, 2, 3), (.9, .9, .9)), **worn(FARH, snow(0, 1, 1, 2, 3), (.7, .65, .6, .5, .4)),
             **worn(TREE, snow(0, 1, 2, 3, 4, 4, 4), (.96, .9, .74, .34, .16, .1, .05)), **worn(EARTH, snow(1, 2, 3), (.66, .6, .55)), **worn(ROOF[:2] + SLATE[:2], snow(0, 0, 0, 1), (.9, .9, .9, .9)),
             **worn(HILL, snow(0, 0, 1, 2, 2, 3, 4, 4, 4), (.96, .95, .94, .92, .9, .88, .85, .6, .4)), **worn(FLOWER, snow(0, 1, 1, 2), (.9, .9, .9, .9))}
    return PAL, {**PAL, **turned}, {**PAL, **white}
def hours(names):
    """hours.png: a column for each of `names`, and its rows the five hours of each of the year's looks (HillPicture.season_row)."""
    looks = year(); im = Image.new('RGB', (len(names), len(looks) * len(HOURS)))
    for x, k in enumerate(names):
        for y, c in enumerate(c for look in looks for c in look[k]): im.putpixel((x, y), rgb(c))
    return im

# ---------------------------------------------------------------- shapes: sets of pixels
def raster(pts, pad, draw, S=5):
    x0, y0 = math.floor(min(q[0] for q in pts) - pad) - 1, math.floor(min(q[1] for q in pts) - pad) - 1
    w, h = math.ceil(max(q[0] for q in pts) + pad) + 1 - x0, math.ceil(max(q[1] for q in pts) + pad) + 1 - y0
    im = Image.new('L', (w * S, h * S)); draw(ImageDraw.Draw(im), lambda x, y: ((x - x0) * S, (y - y0) * S), S); d = im.resize((w, h), Image.BOX).tobytes()
    return {(x0 + i % w, y0 + i // w) for i, v in enumerate(d) if v > 127}
def fill(pts):
    """A smooth shape; (x, y, 1) is a sharp corner."""
    c = curve(pts); return raster(c, 0, lambda d, at, S: d.polygon([at(*q) for q in c], fill=255))
def poly(*pts): return raster(pts, 0, lambda d, at, S: d.polygon([at(*q[:2]) for q in pts], fill=255))
def brush(pts, a, b, c):
    """A tapered stroke: its widths at the start, the middle and the end."""
    path = curve(pts, False, 24); n = len(path) - 1
    def draw(d, at, S):
        for i, q in enumerate(path):
            t = i / n; r = (a * (1 - t) * (1 - 2 * t) + 4 * b * t * (1 - t) + c * t * (2 * t - 1)) * S / 2; x, y = at(*q)
            if r > 0: d.ellipse((x - r, y - r, x + r, y + r), fill=255)
    return raster(path, max(a, b, c), draw)
def stroke(pts, k=60):
    """A pen line, one pixel, its elbows taken out."""
    path = []
    for x, y in curve(pts, False, k):
        q = (math.floor(x), math.floor(y))
        if not path or path[-1] != q: path.append(q)
    i = 1
    while i < len(path) - 1:
        a, b = path[i - 1], path[i + 1]
        if abs(a[0] - b[0]) == 1 and abs(a[1] - b[1]) == 1: del path[i]
        else: i += 1
    return set(path)
def oval(cx, cy, rx, ry): return {(x, y) for x in range(math.floor(cx - rx), math.ceil(cx + rx) + 1) for y in range(math.floor(cy - ry), math.ceil(cy + ry) + 1) if ((x + .5 - cx) / rx) ** 2 + ((y + .5 - cy) / ry) ** 2 <= 1}
def box(x, y, w, h): return {(i, j) for i in range(x, x + w) for j in range(y, y + h)}
def near(m): return {(x + a, y + b) for x, y in m for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))} - m
def shift(m, a, b): return {(x + a, y + b) for x, y in m}
def under(top, x0=0, x1=W, foot=H):
    """All that lies below a line of points, a height for each column."""
    ys = {}
    for x, y in curve(top, False, 60): ys.setdefault(math.floor(x), y)
    last = None; m = set()
    for x in range(x0, x1):
        last = ys.get(x, last)
        if last is not None: m |= {(x, y) for y in range(round(last), foot)}
    return m
def heights(top):
    ys = {}
    for x, y in curve(top, False, 90): ys.setdefault(math.floor(x), y)
    return ys

def rnd(x, y=0, s=0):
    n = (x * 374761393 + y * 668265263 + s * 1274126177) & 0xffffffff; n = ((n ^ n >> 13) * 1274126177) & 0xffffffff
    return ((n ^ n >> 16) & 0xffff) / 65535
def noise(x, y, s=0):
    i, j = math.floor(x), math.floor(y); u, v = x - i, y - j; u, v = u * u * (3 - 2 * u), v * v * (3 - 2 * v)
    return (rnd(i, j, s) * (1 - u) + rnd(i + 1, j, s) * u) * (1 - v) + (rnd(i, j + 1, s) * (1 - u) + rnd(i + 1, j + 1, s) * u) * v

class Layer:
    def __init__(s, w=W, h=H, wrap=False): s.w, s.h, s.wrap, s.px = w, h, wrap, {}
    def put(s, m, c, on=None):
        for x, y in m:
            if s.wrap: x %= s.w
            if 0 <= x < s.w and 0 <= y < s.h and (on is None or (x, y) in on): s.px[x, y] = c
        return m
    def ink(s, m, c, line='ink0'): s.put(near(m), line); return s.put(m, c)
    def tone(s, m, cols, f, j=0, k=(7, 2), seed=0):
        """Colour laid in strokes: `f` is the step in `cols`, `j` how ragged the steps are, `k` how long and how thick the strokes."""
        n = len(cols) - 1
        for x, y in m:
            a = x % s.w if s.wrap else x
            if 0 <= a < s.w and 0 <= y < s.h: s.px[a, y] = cols[max(0, min(n, math.floor(f(x, y) + ((noise(x / k[0], y / k[1], seed) - .5) * j if j else 0))))]
        return m
    def runs(s, m, n=3, ys=None):
        """No crumbs: along a row, a run shorter than `n` takes the colour before it."""
        rows = {}
        for x, y in m:
            if (x, y) in s.px: rows.setdefault(y, []).append(x)
        for y, xs in rows.items():
            xs.sort(); i = 0; prev = None
            while i < len(xs):
                j = i
                while j + 1 < len(xs) and xs[j + 1] == xs[j] + 1 and s.px[xs[j + 1], y] == s.px[xs[i], y]: j += 1
                if j - i + 1 < n and prev is not None and xs[i] - 1 == prev[0]:
                    for x in xs[i:j + 1]: s.px[x, y] = prev[1]
                prev = (xs[j], s.px[xs[j], y]); i = j + 1
    def tidy(s, m):
        """No lone pixel: it takes the colour most of its neighbours have."""
        for x, y in sorted(m):
            if (x, y) not in s.px: continue
            q = [s.px[r] for r in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)) if r in m and r in s.px]
            if q and s.px[x, y] not in q: s.px[x, y] = max(sorted(set(q)), key=q.count)
    def stamp(s, x, y, text, pal, flip=False):
        """Typed pixels, a letter each."""
        rows = text.strip('\n').split('\n')
        for j, r in enumerate(rows):
            if flip: r = r.ljust(max(map(len, rows)))[::-1]
            for i, ch in enumerate(r):
                if ch not in '. ' and 0 <= x + i < s.w and 0 <= y + j < s.h: s.px[x + i, y + j] = pal[ch]
    def image(s, hour=0):
        im = Image.new('RGBA', (s.w, s.h)); d = im.load(); c = {k: rgb(v[hour]) + (255,) for k, v in PAL.items()}
        for q, k in s.px.items(): d[q] = c[k]
        return im
def sheet(frames):
    """Frames side by side."""
    w, h = frames[0].w, frames[0].h; s = Layer(w * len(frames), h)
    for i, f in enumerate(frames): s.px.update({(x + i * w, y): c for (x, y), c in f.px.items()})
    return s

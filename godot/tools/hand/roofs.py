"""What a house's shadow is cut from: its roofs, measured on its own picture.

`measure(cel, facts)` gives [[x0, x1, eave, tx0, tx1, top, way], ...]: a mass that stands from x0 to x1 (pixels from
its foot's middle), its walls `eave` high, and narrows to tx0..tx1 at its `top`: "ridge" (along the front: a roof whose
slope we see), "gable" (from the front to the back: its pointed end faces us), "point" (a cone, a hip on a tower),
"round" (a tower with no corner) or "flat". The first is the house, the others what rises over it: a chimney, a turret. Heights are the picture's rows over
its foot; ShadowsLayer makes ground and height of them.

python -B roofs.py OUT.png  draws every house with what was measured over it, to be judged by eye."""
import numpy as np

SPIKE = 5        # what rises this far over the roof stands on it
CRUMB = 40       # and is this many pixels of the picture at least: a bird, a pennant's pole and a rounded corner are none
WALL = 10        # a wall goes on this far over its door
RUIN = 26        # a burnt house's walls, where they still stand
LIGHTHOUSE = [[-16, 16, 84, -16, 16, 84, 'round'], [-12, 12, 112, -12, 12, 112, 'round']]
# Those whose towers hide their walls, by hand. The first mass shades all the ground it stands on: where one sees through (a ruin, a frame), the part that hides its own.
HAND = {
    'keep': [[-76, 76, 61, -76, 76, 61, 'flat'], [-76, -38, 94, -57, -57, 134, 'point'], [39, 76, 94, 57, 57, 134, 'point'], [-30, 31, 117, -8, 8, 132, 'point']],
    'observatory': [[-63, 63, 36, -58, 57, 59, 'ridge'], [-30, 34, 66, -12, 16, 96, 'point'], [-35, -12, 72, -34, -26, 99, 'point']],
    'guard_b': [[-32, 37, 58, -32, 37, 58, 'flat'], [-32, 2, 74, -16, -16, 84, 'point'], [13, 37, 67, 27, 27, 87, 'point']],
    'castle_great': [[-228, 254, 106, -222, 180, 152, 'ridge'], [-292, -226, 160, -292, -226, 160, 'round'], [-62, 32, 204, -32, 2, 260, 'ridge'], [28, 54, 228, 41, 41, 276, 'point'],
                     [-65, -29, 130, -47, -47, 192, 'point'], [28, 66, 123, 47, 47, 166, 'point'], [113, 145, 197, 129, 129, 266, 'point'], [163, 209, 139, 186, 186, 186, 'point'],
                     [227, 285, 160, 256, 256, 236, 'point'], [265, 295, 76, 280, 280, 116, 'point']],
    'castle_ruin': [[-66, 60, 90, -6, 12, 162, 'gable'], [-292, -226, 160, -292, -226, 160, 'round'], [-226, -170, 46, -226, -170, 46, 'flat'], [-130, -66, 50, -130, -66, 50, 'flat'], [58, 92, 34, 58, 92, 34, 'flat'],
                    [96, 146, 70, 116, 124, 104, 'gable'], [160, 230, 36, 160, 230, 36, 'flat'], [232, 280, 84, 232, 280, 84, 'round']],
    'raised_castle': [[-62, 32, 146, -62, 32, 146, 'flat'], [-292, -226, 160, -292, -226, 160, 'round'], [-226, -62, 58, -226, -62, 58, 'flat'], [58, 252, 50, 58, 252, 50, 'flat'],
                     [-140, -128, 196, -140, -128, 196, 'flat'], [28, 54, 168, 28, 54, 168, 'round'], [58, 140, 110, 58, 140, 153, 'ridge'], [232, 288, 94, 232, 288, 94, 'round']],
    'lighthouse_dark': LIGHTHOUSE, 'lighthouse_mended': LIGHTHOUSE, 'lighthouse_lit': LIGHTHOUSE,
}
HAND['castle_crowned'] = HAND['castle_great']


def tops(alpha, foot):
    """How high the picture reaches over its foot, a column at a time."""
    high = np.where(alpha.any(0), foot[1] - alpha.argmax(0), 0)
    return np.maximum(high, 0)


def shape(x0, x1, eave, tx0, tx1, top, xs):
    """The outline of one roof over the columns `xs`."""
    out = np.full(len(xs), float(top))
    left, right = xs < tx0, xs > tx1
    if tx0 > x0:
        out[left] = eave + (top - eave) * (xs[left] - x0) / (tx0 - x0)
    if tx1 < x1:
        out[right] = eave + (top - eave) * (x1 - xs[right]) / (x1 - tx1)
    return out


def runs(mask):
    """[(first, last)] of the stretches where `mask` holds."""
    edges = np.flatnonzero(np.diff(np.concatenate([[0], mask.astype(int), [0]])))
    return list(zip(edges[::2], edges[1::2] - 1))


def main_roof(high, eave):
    """The roof that fits the outline `high` best: what stands over it costs little (a chimney), what falls short much."""
    stands = np.flatnonzero(high > eave * 0.7)
    x0, x1 = int(stands[0]), int(stands[-1])
    xs = np.arange(x0, x1 + 1)
    seen = high[x0:x1 + 1].astype(float)
    best = None
    for top in np.unique(np.percentile(seen, np.arange(30, 101, 5)).round()):
        for a in range(0, (x1 - x0) // 2 + 1, 2):
            for b in range(0, (x1 - x0) // 2 + 1, 2):
                if top <= eave and (a or b):
                    continue
                off = seen - shape(x0, x1, eave, x0 + a, x1 - b, top, xs)
                cost = np.minimum(np.maximum(off, 0), 8).sum() + 2 * np.maximum(-off, 0).sum() + 0.15 * (a + b)
                if best is None or cost < best[0]:
                    best = (cost, x0 + a, x1 - b, float(top))
    return x0, x1, best[1], best[2], best[3]


def measure(alpha, facts, name=''):
    if name in HAND:
        return HAND[name]
    foot = facts['foot']
    high = tops(alpha, foot)
    if 'back' in facts:  # a ruin, open to the sky
        stands = np.flatnonzero(high > RUIN)
        x0, x1 = float(stands[0] - foot[0]), float(stands[-1] - foot[0])
        return [[x0, x1, RUIN, x0, x1, RUIN, 'flat']]
    door = facts.get('door')
    eave = min(foot[1] - door[1] + WALL if door else high.max() * 0.5, high.max() * 0.8)
    x0, x1, tx0, tx1, top = main_roof(high, eave)
    way = 'gable' if tx1 - tx0 < (x1 - x0) * 0.25 else 'ridge'
    out = [[x0, x1, eave, tx0, tx1, top, way]]
    past = np.zeros(len(high))
    past[x0:x1 + 1] = high[x0:x1 + 1] - shape(x0, x1, eave, tx0, tx1, top, np.arange(x0, x1 + 1))
    for a, b in runs(past > SPIKE):
        tip = high[a:b + 1]
        if past[a:b + 1].sum() < CRUMB or b - a < 3:
            continue
        flat = np.flatnonzero(tip >= tip.max() - 2)
        pointed = len(flat) < (b - a + 1) * 0.4
        at = a + (flat[0] + flat[-1]) / 2
        out.append([a, b, float(np.percentile(tip, 20)) if pointed else float(np.median(tip)), at if pointed else a, at if pointed else b, float(tip.max() if pointed else np.median(tip)), 'point' if pointed else 'flat'])
    return [[round(float(v) - foot[0], 1) if i in (0, 1, 3, 4) else round(float(v), 1) if i < 6 else v for i, v in enumerate(r)] for r in out]


if __name__ == '__main__':
    import json
    import sys
    from PIL import Image, ImageDraw
    cells = []
    for family in ('houses_town', 'houses_homes', 'houses_sites', 'houses_hubs', 'houses_hero', 'houses_castle'):
        sheet = Image.open('assets/world/%s.png' % family).convert('RGBA')
        for name, facts in json.load(open('assets/world/%s.json' % family)).items():
            x, y, w, h = facts['at']
            piece = sheet.crop((x, y, x + w, y + h))
            found = measure(np.array(piece)[..., 3] > 127, facts, name)
            back = Image.new('RGB', (w * 3, h * 3 + 12), (120, 150, 90))
            big = piece.resize((w * 3, h * 3), 0)
            back.paste(big, (0, 12), big)
            draw = ImageDraw.Draw(back)
            draw.text((2, 0), name, fill=(255, 255, 255))
            fx, fy = facts['foot']
            for i, (x0, x1, eave, tx0, tx1, top, way) in enumerate(found):
                pts = [(x0, 0), (x0, eave), (tx0, top), (tx1, top), (x1, eave), (x1, 0)]
                draw.line([((fx + a) * 3 + 1, (fy - b) * 3 + 13) for a, b in pts], fill={'ridge': (255, 40, 40), 'gable': (255, 240, 60), 'point': (80, 240, 255), 'flat': (255, 120, 255)}[way], width=3)
            cells.append(back)
    wide, x, y, row = 2400, 0, 0, 0
    out = Image.new('RGB', (wide, 6000), (40, 40, 40))
    for c in cells:
        if x + c.width > wide:
            x, y, row = 0, y + row + 6, 0
        out.paste(c, (x, y))
        x, row = x + c.width + 6, max(row, c.height)
    out.crop((0, 0, wide, y + row)).save(sys.argv[1])

"""The barn owl that crosses the Deepwood when its whole floor is lit: seen from behind and above as it goes up the picture, a long glide on
broad barred wings, and a slow beat. python -B owl.py [folder] packs assets/world/owl.png and .json. The game flies it: scripts/features/foxfire/owl.gd."""
import sys
from kit import *

WIDE, HIGH, MID, SHOULDER = 51, 37, 25, 16
UP, DARK = 'canvas', 'ash'
# How far out its wings reach (a share of their span), how far their tips stand over its shoulders, and how broad they are held.
GLIDE = ((1, 2, 1),)
BEAT = ((.78, 11, .9), (.92, 7, 1), (1, 1, 1), (.94, -4, .95), (.8, -6, .8), (.74, 1, .74))
SPAN = 20
BACK = {'1': C(UP, 1), '2': C(UP, 2), '3': C(UP, 3), '4': C(UP, 4), '5': C(UP, 5), 'g': C(DARK, 2), 'G': C(DARK, 3), 'p': C('pallor', 5), 'P': C('pallor', 4)}
# The pale dish of its face over the brow, its round head, the mantle, its short barred tail.
BODY = '''
..ppppp..
.P55555P.
P4555554P
P4455544P
.3444443.
..22222..
.3445443.
.34g5443.
.3444G43.
.3445443.
..34443..
..34432..
...333...
..34443..
..22222..
..34443..
..22222..
..34443..
...222...'''


def wing(c, side, reach, lift, broad):
    y, x = np.mgrid[0:HIGH, 0:WIDE].astype(float)
    out = np.clip((x - MID) * side - 2, 0, None)
    r = out / (SPAN * reach)
    rise = lift * np.clip(r, 0, 1) ** 1.6
    at = y - SHOULDER + rise
    tip = np.sqrt(np.clip(1 - (np.clip(r - .72, 0, 1) / .28) ** 2, 0, 1))
    # Out and forward to its wrist, then swept back to a round end.
    swept = 5.2 * np.clip((r - .42) / .58, 0, 1) ** 1.5
    fore = -4.6 * np.sin(np.pi / 2 * np.clip(r / .42, 0, 1)) * (.35 + .65 * tip) + swept
    hind = 1.6 + (5 - 1.9 * r) * broad * tip + swept * .8 - 1.5 * np.sin(np.pi * np.clip(r / .5, 0, 1)) * (r < .5)
    hind = hind - (np.round(out) % 4 == 0) * (r > .3)  # its quills end apart
    m = ((x - MID) * side > 1) & (r <= 1) & (at >= fore) & (at <= hind)
    t = (at - fore) / np.maximum(hind - fore, 1)
    quill = (np.round(out) % 4 == 0) & (t > .46)
    bar = ((t > .58) & (t < .7)) | ((t > .84) & (t < .95))
    tone = np.select([t < .18, t < .46, bar, quill], [5, 4, 1, 2], 3)
    tone = tone - ((r > .82) & (t > .14)) - ((side > 0) & (t < .14))
    c.fill(m, UP, tone)
    # A row of grey pearls on its coverts.
    pearls = m & (np.abs(t - .36) < .07) & (np.round(out) % 4 == 2)
    c.fill(pearls, 'pallor', 4)
    return m


def owl(reach, lift, broad):
    c = Cel(WIDE, HIGH)
    for side in (-1, 1):
        wing(c, side, reach, lift, broad)
    c.map(MID - 4, SHOULDER - 9, [r for r in BODY.split('\n') if r], BACK)
    c.outline()
    return c


def pieces():
    return {'glide': ([owl(*f) for f in GLIDE], dict(foot=[MID, SHOULDER])), 'beat': ([owl(*f) for f in BEAT], dict(foot=[MID, SHOULDER]))}


if __name__ == '__main__':
    pack('owl', pieces(), sys.argv[1] if len(sys.argv) > 1 else WORLD)

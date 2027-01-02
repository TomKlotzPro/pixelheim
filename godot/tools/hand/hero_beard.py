"""A borrowed beard (Brewing, scripts/state/brewing.gd): a layer of the hero's own sheets, under their hat and over their collar, on every
frame they have. Run it, and assets/world/hero/beard.png is drawn again."""
import os
import arms
import rig
from hero import HERE, WORN
from kit import *

KEY = dict(H=C('plaster', 5), h=C('plaster', 4), d=C('plaster', 3), D=C('plaster', 2))
# For each facing its rows, and where the chin is in them: whiskers up to the ears, and down to the belt.
ROWS = {
    'front': ('''
        h.......d
        hh.....dd
        hHHhhhhdd
        .HHhdhhd.
        .HhhdhdD.
        .hHhhddD.
        ..hhdhD..
        ..hhddD..
        ...hdD...
        ....D....'''.split(), (4, 2)),
    'side': ('''
        h......
        hh.....
        hHhhhhd
        .HHhhhd
        ..HhdhD
        ..HhhdD
        ...hhdD
        ...hhD.
        ....hD.
        ....D..'''.split(), (3, 2)),
    'quarter': ('''
        h.......
        hh.....d
        hHHhhhhd
        .HHhdhhd
        .HhhhdhD
        ..hHhddD
        ..hhdhD.
        ...hhdD.
        ....dD..
        ....D...'''.split(), (4, 2)),
}


def beard(facing, column):
    p = rig.pose(facing, column)
    if facing not in ROWS: return Cel(rig.CELL, rig.CELL)                 # from behind nobody would know
    rows, chin = ROWS[facing]
    if p['facing'] in rig.ASIDE and p['action'] == 'walk' and p['frame'] % 3: rows = rows[:-3] + ['.' + r[:-1] for r in rows[-3:]] if facing == 'front' else rows[:-3] + [r[1:] + '.' for r in rows[-3:]]
    return rig.seat(p, rows, KEY, chin)


if __name__ == '__main__':
    grid(os.path.join(HERE, 'beard'), arms.layer(beard), WORN)

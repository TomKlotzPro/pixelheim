"""What five places under the ground are made of: a sea cave, a garrison's crypt, a mine, an ice cave, the kings' vault.
python dungeons.py [look]   packs dungeon_<look>.png, _lit.png and .json in assets/world."""
import sys
from kit import *
from dungeon_rock import *
from dungeon_things import *

LOOKS = ('sea', 'crypt', 'mine', 'ice', 'vault')
WALLS = {'sea': sea_rock, 'crypt': crypt_rock, 'mine': mine_rock, 'ice': ice_rock, 'vault': vault_rock}
THINGS = {'sea': sea_things, 'crypt': crypt_things, 'mine': mine_things, 'ice': ice_things, 'vault': vault_things}
# what a room may ask of any of them
EVERYWHERE = (['face_left', 'face_right', 'deep', 'lamp', 'stair_down', 'stair_up', 'gate_shut', 'gate_open', 'chest', 'chest_open', 'boulder', 'barrel', 'crate']
              + ['%s_%d' % (n, k) for n in ('face', 'foot') for k in range(1, 9)] + ['floor_%d' % k for k in range(1, 65)] + ['cap_in_' + k for k in ('ne', 'se', 'sw', 'nw')]
              + ['%s_%d' % (n, m) for n in ('cap', 'worn') for m in range(16)])


def pieces(look):
    out = dict(WALLS[look](), **THINGS[look]())
    assert set(EVERYWHERE) <= set(out), (look, sorted(set(EVERYWHERE) - set(out)))
    return out


if __name__ == '__main__':
    for look in sys.argv[1:] or LOOKS:
        got = pieces(look)
        pack('dungeon_' + look, got)
        print(look, len(got))

"""What five places under the ground are made of: a sea cave, a garrison's crypt, a mine, an ice cave, the kings' vault.
python dungeons.py [look]   packs dungeon_<look>.png, _lit.png and .json in assets/world, and its rock, <look>_rock.png; with no look the forge's too."""
import sys
from kit import *
from dungeon_rock import *
import dungeon_deep
from dungeon_deep import deep, forge
from dungeon_caught import CAUGHT, caught
from dungeon_things import *
import dungeon_reigns as reigns

LOOKS = ('sea', 'crypt', 'mine', 'ice', 'vault', *reigns.KINGS)
WALLS = {'sea': sea_rock, 'crypt': crypt_rock, 'mine': mine_rock, 'ice': ice_rock, 'vault': vault_rock, **{k: v[0] for k, v in reigns.KINGS.items()}}
THINGS = {'sea': sea_things, 'crypt': crypt_things, 'mine': mine_things, 'ice': ice_things, 'vault': vault_things, **{k: v[1] for k, v in reigns.KINGS.items()}}
# what a floor may be strewn with by a hash of its cell, one in a dozen or so: the floors themselves have nothing on them that one would know again
SCATTER = {'sea': ('damp_1', 'damp_2', 'pebbles_1', 'pebbles_2', 'shells'), 'crypt': ('damp_1', 'damp_2', 'broken_1', 'broken_2', 'crack_1', 'crack_2', 'crack_3'),
           'mine': ('dust_1', 'dust_2', 'pebbles_1', 'pebbles_2', 'rubble', 'board', 'crack_1', 'crack_2'), 'ice': ('crack_1', 'crack_2', 'crack_3', 'drift_1', 'drift_2', 'plate_1'),
           'vault': ('inlay_1', 'inlay_2', 'inlay_3', 'broken_1', 'broken_2', 'crack_1', 'crack_2', 'crack_3'), **{k: v[3] for k, v in reigns.KINGS.items()}}
dungeon_deep.DEEP.update({k: v[2] for k, v in reigns.KINGS.items()})
# what a room may ask of any of them
EVERYWHERE = (['wall', 'wall_low', 'foot', 'floor', 'floor_low', 'dark', 'lamp', 'stair_down', 'stair_up', 'gate_shut', 'gate_open', 'chest', 'chest_open', 'boulder', 'barrel', 'crate']
              + ['worn_%d' % m for m in range(16)])
# and of its walls: rock nobody laid has a crust and a lip, a mason's work a coping and two ends
BUILT, HOLLOW = {'rim', 'end_left', 'end_right'}, {'crust', 'lip'}


def pieces(look):
    out = dict(WALLS[look](), **THINGS[look](), **(caught(look) if look in CAUGHT else {}))
    assert set(EVERYWHERE) <= set(out), (look, sorted(set(EVERYWHERE) - set(out)))
    assert BUILT <= set(out) or HOLLOW <= set(out), look
    for name in SCATTER[look]:
        out[name][1]['scatter'] = True
    return out


if __name__ == '__main__':
    for look in sys.argv[1:] or LOOKS:
        got = pieces(look)
        pack('dungeon_' + look, got)
        deep(look)
        print(look, len(got))
    if not sys.argv[1:]:
        forge()

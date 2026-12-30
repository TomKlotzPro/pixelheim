"""ledger.json: each piece's size, and where the game lays something on one."""
import glob, json, os
from PIL import Image
import realm
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../assets/ui/book/ledger')
ABOUT = ('The pictures of the last pages (tools/ledgers/). All in the art\'s pixels, three to the screen\'s one. `size` of each piece, and what the game lays on it, counted from its corner: '
         'poster.`window` (x, y, wide, high) the beast\'s drawing, its feet on the window\'s foot; `name` and `price` the words\' boxes under it; `paid` and `claw` the corners those two are laid at. '
         'line.`track` where the bead\'s middle stands at nothing and at the full, and its height; `ticks` as many steps; bead.`middle`. trophies.`places` the middle of each trophy\'s foot on its board, the first shown first. stand.`places` where the armour stand and the hero have their feet. realm.`camps` the foot of each camp\'s mark, `names` the middle of each place\'s name.')
FACTS = {'poster': {'window': [6, 11, 72, 60], 'name': [6, 74, 72, 14], 'price': [6, 91, 72, 12], 'paid': [22, 40], 'claw': [55, 9]},
         'line': {'track': [5, 74, 4], 'ticks': 10}, 'bead': {'middle': [4, 5]},
         'trophies': {'places': [[66, 40], [94, 40], [122, 40], [52, 70], [80, 70], [108, 70], [136, 70]]}, 'stand': {'places': [[52, 96], [136, 96]]}, 'realm': realm.facts()}
def write():
    pieces = {}
    for f in sorted(glob.glob(OUT + '/*.png')): n = os.path.basename(f)[:-4]; pieces[n] = {'size': list(Image.open(f).size), **FACTS.get(n, {})}
    json.dump({'about': ABOUT, 'pieces': pieces}, open(OUT + '/ledger.json', 'w'), indent=1); return len(pieces)
if __name__ == '__main__': print(write(), 'pieces')

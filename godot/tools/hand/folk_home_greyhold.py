"""Greyhold at home (homes_greyhold.json): the sergeant without his two pails, and the garrison he raises, one lad so far."""
from folk_looks import PAIL, R, alike, capped

# The smallest size there was. It comes down to his eyebrows, and he looks at the world from under it.
HELM = tuple(R('....' + top + '.... ...XXXxxxz.... ..XXXxxxxzz... ..XXxxxxxxzz.. .XXxxxxxxxxzz. ' + brim) for top, brim in (('XXXxx.', 'zzzzzzzzzzzzzz'), ('XXXxx.', '.zzzzzzzzzzzzz'), ('XXXxx.', 'zzzzzzzzzzzzzz')))
BROW = {0: {'r': [(28, 32), (32, 29), (29, 24)], 'front': 'r'}, 1: {'l': [(23, 32), (28, 29), (29, 24)], 'front': 'l'}, 2: {'r': [(27, 32), (32, 29), (29, 24)], 'front': 'r'}}

HOMES = {
    'home_fenwick': alike('fenwick', {'L': 'f'}, skin='pale', H=('timber', 3), A=('wine', 2), C=('soot', 3), over={0: (-4, 0, R('..bsfB.. .u.sB.u. .u....u. .u....u. .u....u.')), 2: (-4, 0, R('.u....u. ..u..u.. ...uu... ...uu...'))}),
    'home_recruit': alike('child', head=capped('child', HELM, (6, 6, 6)), skin='fair', H=('hair', 3), A=('madder', 2), C=('umber', 2), X=('tar', 5),
                          props={'pail': PAIL}, held={0: [('pail', 'l', 0)], 1: [('pail', 'l', 0)], 2: [('pail', 'l', 0)]}, task=[{}, BROW[0], BROW[0], {}]),
}

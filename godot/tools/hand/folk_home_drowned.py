"""Who still rows in to Undertow (isle_drowned.py): Marin, its last lamplighter."""
from folk_looks import FLAT_CAP, HANGS, HELD_LAMP, PIT_LAMP, SHIFT, alike, capped

HOMES = {
    # a seaman's cap and jersey, a beard the salt has had, and the lamp he never saw a reason to put down
    'marin': alike('pike', {'L': 'W', 'l': 'w', 'i': 'v', 'I': 'v'}, build='bent', head=capped('pike', FLAT_CAP, (2, 3, 2)), skin='tan', H=('plaster', 5), A=('tide', 2), C=('umber', 2), X=('woad', 2), drop=2,
                   props={'lamp': PIT_LAMP}, rest=HANGS, held=HELD_LAMP, **SHIFT),
}

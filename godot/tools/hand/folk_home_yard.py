"""Who works by Blackiron's furnace (scripts/features/ironworks): met in the open, never at home, for the fire isn't let out."""
from folk_looks import APRON, FELT_HAT, HEM, R, alike, capped

HOMES = {}

# The founder. A felt hat as wide as a door against the sparks, an ox's whole back for an apron, and no eyebrows since the spring.
HOMES['pit_founder'] = alike('dorran', build='stout', head=capped('dorran', FELT_HAT, (4, 4, 4)), skin='tan', H=('soot', 2), A=('plaster', 3), C=('hide', 2), X=('umber', 3), bare=.5,
                             over={k: (dx, dy, [r.replace('W', 'C').replace('w', 'c').replace('v', 'd').replace('V', 'D') for r in rows]) for k, (dx, dy, rows) in APRON.items()},
                             low={k: (dx, dy, [r.replace('W', 'C').replace('w', 'c').replace('v', 'd').replace('V', 'D') for r in rows]) for k, (dx, dy, rows) in HEM.items()}, bowed=1)

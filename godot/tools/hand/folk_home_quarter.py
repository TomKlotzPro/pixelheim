"""Who keeps the red house across the river (homes_quarter.json), as folk_looks.py has everybody else."""
from folk_looks import APRON, HEM, R, SHAWL, WHO, alike
from folk_quarter import QUARTER

SELA = WHO['sela']
HOMES = {
    # The second floor of the red house: in black since a year nobody asks about, her sleeves up, and a ladle.
    'widow_red': dict(build='stout_robe', skin='fair', H=('stone', 4), A=('jet', 3), C=('jet', 3), X=('madder', 4), bare=.5, sit='talk', head=QUARTER['prudence']['head'],
                      over={**APRON, 0: (-4, 0, R('.XxffxZ. ..XWWZ.. ..WWwv.. .WWWwwv. .WWwwwv.'))}, low=HEM, props={k: SELA['props'][k] for k in ('ladle', 'ladle_s')}, held=SELA['held'],
                      rest={0: {'r': [(30, 30), (33, 32), (33, 28)], 'l': [(16, 30), (14, 33), (18, 35)]}, 1: {'r': [(21, 29), (26, 32), (30, 31)]}, 2: {'l': [(16, 30), (13, 32), (13, 28)]}}),
    # The blue house: of a great calm, a white plait over her shoulder, and a shawl the colour of the family.
    'lady_blue': alike('odile', {'W': 'h'}, skin='brown', H=('silver', 4), A=('lilac', 2), C=('lilac', 2), X=('madder', 3), over=SHAWL),
}

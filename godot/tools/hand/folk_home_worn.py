"""Who wears what was made for him: the captain, and the sword he tripped over (tale_smithing_3.json, features/trades); Bram, and his elbow;
Pip, and a cape in the hero's own cloth, whichever it is (tale_sewing_1.json, _2, features/trade_sewing)."""
from folk_looks import R, WHO
from folk_guard import GUARD
from kit import DYES

HOMES = {
    'captain_sword': dict(GUARD['captain'], low={
        0: (2, 5, R('.yo... .uo... oOOo.. ..uK.. ..uuK. ...uK. ...uuK ....oK')),
        1: (-9, 4, R('.........yo .......ouu. .....uOo... ...uuKo.... .uuKK...... oKK........')),
        2: (-9, 5, R('...yo. ...uo. ..oOOo ..Ku.. .Kuu.. .Ku... Kuu... Ko....'))}),
    'bram_mended': dict(WHO['bram'], mend={0: (-10, 2, 5, 4, 'tile'), 1: (-7, 0, 5, 4, 'tile'), 2: (5, 0, 5, 4, 'tile')}),
}
CAPE = dict(WHO['child'],
            behind={0: (-7, 0, R('...RrrrrrrR... ..RRrrrrrrrq.. .RRRrrrrrrrqq. .RRrrrrrrrrrq. RRRrrrrrrrrrqq RRrrrrrrrrrrqq RRrr......rrqq Rr.........rq.')), 1: (-9, 0, R('....RRr ...RRrr ..RRRrr ..RRrrq .RRRrrq .RRrrrq RRrrrq. RRrrqq. .rqq...'))},
            over={0: (-4, -1, R('.RRrrrq. ..RYrq..')), 1: (-3, -1, R('RRrr. .rqq.')), 2: (-5, -1, R('..RRRRrr.. .RRRRrrrq. .RRRrrrrq. RRRRrrrrqq RRRrrrrrqq RRRrrrrqqq RRrrrrrqqq Rr.rrrq.qq'))})
HOMES.update({'child_cape' + ('_' + cloth if cloth != 'red' else ''): dict(CAPE, **({'dye': cloth} if cloth != 'red' else {})) for cloth in ('red', 'blue', 'green', 'plum')})
HOMES.update({'captain_sword_' + cloth: dict(HOMES['captain_sword'], dye=cloth) for cloth in DYES})

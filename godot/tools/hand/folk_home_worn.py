"""Who wears what was made for him: the captain, and the sword he tripped over (tale_smithing_3.json, features/trades)."""
from folk_looks import R
from folk_guard import GUARD

HOMES = {
    'captain_sword': dict(GUARD['captain'], low={
        0: (2, 5, R('.yo... .uo... oOOo.. ..uK.. ..uuK. ...uK. ...uuK ....oK')),
        1: (-9, 4, R('.........yo .......ouu. .....uOo... ...uuKo.... .uuKK...... oKK........')),
        2: (-9, 5, R('...yo. ...uo. ..oOOo ..Ku.. .Kuu.. .Ku... Kuu... Ko....'))}),
}

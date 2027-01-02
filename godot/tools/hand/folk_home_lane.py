"""Who is at home in the lane and nowhere else: the old sailor who built Pip's house, and the joiner's apprentice, who is his grandson."""
from folk_looks import APRON, R, alike, capped
from kit import C

KNIT = (R('....XXxx.... ..XXXxxxxz.. .XXxxxxxxxz. .xXxXxXxzxz. .WWwwwwwwvv.'), R('....XXxx.... ..XXXxxxxz.. .XXxxxxxxxz. .xXxXxXxzxz. .WWwwwwwwvv.'), R('....XXxx.... ..XXXxxxxz.. .XXxxxxxxxz. .xXxXxXxzxz. .WWwwwwwwvv.'))
JERSEY = {0: (-4, 0, R('..xXXz.. ..WxzwV. .aaXzab. .WwwwwV. .aaaaab. .WwwwwV.')), 1: (-3, 0, R('...Xz.. ..WxwV. ..aaab. ..WwwV. ..aaab. ..WwwV.')), 2: (-4, 0, R('..WwwwV. .aaaaab. .WwwwwV. .aaaaab. .WwwwwV.'))}
HIDE = str.maketrans('Wwv', 'Ttu')

HOMES = {
    'home_sailor': alike('brann', {'T': 'h', 'R': 'f', 'r': 's'}, build='stout', head=capped('brann', KNIT, (3, 3, 3)), skin='tan', H=('plaster', 5), A=('blue', 1), C=('umber', 2), X=('red', 2), sit='mug', over=JERSEY),
    'home_joiner': alike('joss', build='man', skin='fair', H=('hair', 4), A=('plaster', 4), C=('moss', 2), X=('timber', 3), bare=.5, sit='talk', over={k: (x, y, [r.translate(HIDE) for r in rows]) for k, (x, y, rows) in APRON.items()}),
}

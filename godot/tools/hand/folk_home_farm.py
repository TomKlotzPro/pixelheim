"""Who lives at the farm: python -B folk.py home_farm_wife home_farm_farmer"""
from folk_looks import APRON, BRACES, FELT_HAT, HEM, alike, capped

HOMES = {
    # she has fed everybody who ever came up that path, twice
    'home_farm_wife': alike('brenna', skin='fair', H=('ash', 4), A=('madder', 2), C=('slate', 2), X=('straw', 3), over=APRON, low=HEM),
    # up at four; the hat comes off for bread and for nothing else
    'home_farm_farmer': alike('ferrol', head=capped('ferrol', FELT_HAT, (3, 3, 3)), skin='tan', H=('ash', 4), A=('straw', 2), C=('umber', 2), X=('thatch', 3), over=BRACES),
}

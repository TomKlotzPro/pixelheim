"""The world's one paintbox, and cels that store a matter and a tone, never a loose colour (needs numpy and Pillow).

Every family of the world's pictures (houses, trees, folk, beasts, things) is drawn by a script beside this one that
imports it. A pixel is an int `code = ramp*8 + tone` (-1: air): shade, snow and night are look-ups on it, so a thing is
drawn once. The look to hold is .claude/skills/pixelheim-godot/target/day.png and night.png.
"""
import json
import os
import numpy as np
from PIL import Image, ImageDraw
from roofs import measure

W, H = 427, 240

# Dark to light. Lights turn warm, shades turn to blue and plum.
# Six tones a matter at most. Below them the deepest gaps fall into two darks that all share, and that ties the picture together.
PLUM, DEEP = '4a3350', '182c42'
PAINTBOX = {
    'ink':     ['2e2036', PLUM, DEEP],
    'grass':   ['2d6d50', '438a4c', '62a34a', '84b94b', 'a9ce55', 'dfe88a'],
    'leaf':    [DEEP, '1e4a4b', '2a6a4d', '458c47', '78b03f', 'b7d650', 'eef095'],
    'pine':    [DEEP, '1d4650', '286354', '3f8359', '74a95c', 'b4cf72'],
    'earth':   [PLUM, '74505f', '976b6c', 'ba8d7b', 'dab08c', 'edcca1', 'f9e5bf'],
    'tile':    [PLUM, '7a2f43', 'a94343', 'cf5f44', 'e98750', 'f8b46c', 'ffe2a4'],
    'thatch':  ['4b3345', '74504c', 'a07850', 'c9a057', 'e6c66c', 'f7e59c'],
    'plaster': ['6b5a7d', '9a86a0', 'c8b2b0', 'e8d5bb', 'f8ecd0', 'fffbec'],
    'timber':  ['35203a', '55303e', '7b4a42', 'a26a4a', 'c98f5c', 'e9bd80'],
    'stone':   ['3b3656', '5a5678', '7f7d98', 'a6a5b2', 'cbc8c4', 'ebe6d8'],
    'water':   ['1b2f57', '1f5078', '2a7a92', '46a5a4', '80cdb6', 'c6efd0'],
    # water.py's: the fen's water, green over black; the ice; the beach
    'fen':     ['182c3a', '213d3c', '31543f', '4c6f49', '7d9457', 'b9c47e'],
    'ice':     ['2f4a7c', '4f7db0', '84b2d4', 'b4d8e8', 'dcf0f4', 'fbffff'],
    'sand':    ['7d5c60', 'ad8671', 'cfa67a', 'e7c78f', 'f3dcaa', 'fdf1cf'],
    'skin':    ['7a3b45', 'b0654c', 'dc9866', 'f6c795', 'ffe6c2'],
    'petal':   ['6a3f6e', 'ad6a94', 'e29ab4', 'f8c8ce', 'fff1ea'],
    'red':     ['5a1a40', '98264a', 'd63a48', 'f46c56', 'ffab84'],
    'blue':    ['27306a', '3a57a0', '558dcc', '8fc6e6', 'd4f0f4'],
    'lilac':   ['4a3a78', '7563aa', 'a695d0', 'd2c6ea', 'f4effa'],
    'hair':    ['7a2c38', 'b84a2e', 'e67a34', 'fbb050', 'ffdd8a'],
    'flame':   ['a8402e', 'ea7a2e', 'fbb440', 'ffe07a', 'fffbd8'],
    # the land's other countries (ground.py)
    'dry':     ['4a6a4a', '6a8847', '8c9f49', 'afb552', 'cdc964', 'eee69a'],
    'dryish':  ['3c6c4d', '57894a', '77a14a', '99b74e', 'bbcc5c', 'e6e792'],
    'deep':    ['1f4a52', '2a6358', '3c7f5e', '579a66', '7db572', 'b5d693'],
    'deepish': ['265c51', '377752', '4f9154', '6eaa58', '93c263', 'cadf8e'],
    'peat':    ['2b3540', '434a45', '5d604a', '7a7753', '9a9264', 'c2b98a'],
    # the grass through the year (ground.py): fresher in spring, turned in autumn, dead straw in winter
    'springing': ['2a7050', '3f9049', '5fae48', '84c64c', 'aeda5b', 'e6f29a'],
    'turning': ['4b5a48', '69744a', '8a8b4d', 'aba45a', 'c6ba70', 'e8dba4'],
    'wintered': ['4c4a50', '686251', '88805c', 'a89d6f', 'c6b98a', 'e6dcb6'],
    'snowfield': ['5f6ea3', '8296c4', 'a9bfdf', 'cbdcee', 'e6eff5', 'fbfcf8'],
    'rime':    ['4b4a6b', '6c6c8a', '8b8ca6', 'a9abbf', 'c3c6d3', 'd9dbe2', 'ecedee'],
    'ashfield': ['2e2434', '493e4a', '665a62', '857a7c', 'a39a97', 'c4bcb4'],
    'cinders': ['3a2a40', '5a4450', '78605f', '977d73', 'b39a88', 'ccb59c', 'e2d0b5'],
    'soil':    ['3f2a40', '5a3c47', '78524f', '976d5c', 'b48a6e', 'd0aa86'],
    'snow':    ['41508a', '6d86ba', '9fbbdc', 'cde0ee', 'eff5f4', 'fffdf2'],  # the hubs' own, tone for tone
    'amber':   [PLUM, '7d4a3c', 'b8742f', 'e0a032', 'f5cd4e', 'fdee94'],
    'cinder':  ['2c2340', '40344f', '5b4d62', '80717d', 'aa9b9d', 'd3c7ba'],
    'mire':    [DEEP, '27443f', '43614a', '6a8455', '98aa66', 'c9d08c'],
    'copper':  [PLUM, '7d4350', 'ab5b4d', 'd2835e', 'f0b088', 'ffe6cc'],
    'ash':     ['43354f', '5f5068', '80717f', 'a3969a', 'c6bbb4', 'e6ddcf'],
    'char':    ['2c2340', '40344f', '5b4d62', '80717d', 'aa9b9d', 'd3c7ba'],
    'pale':    ['6a4048', 'a06c4e', 'cf9a5c', 'ecc07a', 'f9dfa4', 'fff4d2'],
    'rust':    ['3b2542', '613448', '90494a', 'bb6a49', 'de9657', 'f5c98a'],
    'tar':     ['211d38', '2f3353', '45526f', '687a8d', '98a7a8', 'c9d0c2'],
    'slate':   ['2a2848', '3a426c', '54678c', '7c91aa', 'abbdc6', 'dde7df'],
    'weed':    ['3b3350', '54515e', '74755f', '9b9b66', 'c4c07e', 'e8e3ab'],
    'basalt':  ['2d2340', '48394f', '6a5563', '8e7777', 'b69c8f', 'dfc8ad'],
    'blackstraw': ['2a2038', '423447', '62504f', '877053', 'b39a66', 'dcc88b'],
    'boot':    ['38233c', '5a3440', '7c4c44', '9c6a4c', 'bd8c60'],
    'tan':     ['5f2f3e', '925043', 'c27e55', 'e2ae7c', 'f6d3a4'],
    'umber':   ['43243a', '6d3c40', '97603f', 'bd8356', 'dfac7b'],
    'cocoa':   ['2f1d38', '4b2c3d', '6e4440', '916049', 'b88861'],
    'chestnut': ['472a3c', '6b3e40', '8d563f', 'b47c48', 'dba862'],
    'jet':     ['1c1a30', '2c2740', '433c56', '625a74', '8d86a0'],
    'straw':   ['6d4440', 'a87842', 'd8aa52', 'f3d274', 'fdf0b0'],
    'silver':  ['55507a', '8480a4', 'b0aec8', 'd8d8e4', 'f6f5f4'],
    'blackiron': ['1d1b31', '2f2c44', '46435c', '625f78', '8a889c'],
    'moss':    ['20303a', '31493c', '4a6641', '6c864b', '9cb061'],
    'gilt':    ['5c3440', '95603a', 'cf963c', 'f0c655', 'fff0a6'],
    'soot':    ['2b2238', '3f364c', '574d61', '776e7e', '9f97a4', 'c8c2c8'],
    'wine':    ['431a3a', '66233f', '8e3350', 'b64f63', 'dc8481'],
    'khaki':   ['3a3346', '555039', '7b7643', 'a39c54', 'c9c270', 'e8de98'],
    # the small beasts and the farm (beasts.py, farm.py)
    'jelly':   ['154a45', '1a7446', '2b9a42', '5ec945', 'aeea5c', 'effcae'],
    'pelt':    ['2f2a3e', '47425a', '666177', '8d8998', 'b7b3bd', 'e2dedf'],
    'hoar':    ['3a4576', '6880b4', '97b0d8', 'c5d8f0', 'e8f3fd', 'ffffff'],
    'gloom':   ['1f1633', '33254e', '4b3a70', '6c5a98', '988ac2'],
    'mist':    ['4a5478', '7888a2', 'a6bcc4', 'cfe2de', 'eefaf2', 'ffffff'],
    'chest':   ['34253f', '524057', '745b70', '9a7f92', 'c6abb2'],
    'hex':     ['4a2360', '8a3c98', 'cc5cc4', 'f394e4', 'ffd8f4'],
    # the foes on two legs (foes.py)
    'fel':     ['1e4a4b', '2f8a3e', '8be02e', 'e2ff8a'],
    'wraith':  ['3a4470', '5a7399', '86a9bd', 'b3d5d8', 'def3ea'],
    # the great beasts (great.py)
    'boulder': [PLUM, '5f4c55', '7d6658', 'a18868', 'c8ae84', 'ead8ab'],
    'frostfur':['47578c', '6c8dbb', 'a0c1db', 'cfe4ec', 'eef7f6', 'ffffff'],
    'hide':    ['3b2740', '5c3f48', '80594d', 'a37a5c', 'c69d74', 'e8c99b'],
    'ivory':   ['6a5268', 'a18a84', 'd2bb9b', 'f0e0bd', 'fff9e4'],
    'gold':    ['6b2c3c', 'a34e30', 'd9852e', 'f4b63e', 'fcdb68', 'fff4b4'],
    'ember':   ['4a1a38', '6e2039', '982a3a', 'c13f38', 'e3673f', 'fba465'],
    'pool':    ['1a2c3a', '223f49', '2f5a63', '47787a', '84aea2', 'd3e6d3'],  # the marsh's puddles, the sky low in them
    # what lies still until one is near (beasts.py): a slime's jelly, the bog, drowned linen
    'gel':     ['153a42', '20574f', '39785a', '6aa561', 'a8ca74', 'ecf5c6'],
    'bog':     ['172436', '24404a', '3b5c52', '628060', '9ba970', 'dedcaa'],
    'linen':   ['2b3049', '47566a', '6b8086', '95a8a0', 'c2ccb8', 'e8e8d4'],
    # the greenskins, grown up (foes_who.py): the orc's and the goblins' hide, the troll's bark and wet stone
    'greenskin': ['27303c', '3f4d4a', '5c6c56', '818b62', 'a9ae78', 'd0cd9a'],
    'oldhide': ['2c2740', '494452', '686459', '888271', 'aaa48c', 'cfcab0'],
    # wood the sea and the rain have washed grey (things_harbour.py)
    'drift':   ['33283f', '55434d', '7a665f', 'a08a74', 'c5b18f', 'e6d8b6'],
    # the village's wood: years of weather, no orange left in it (things_village.py)
    'oak':     ['34223a', '52363e', '735046', '967054', 'ba966e', 'ddc294'],
    # paint on a house after ten winters: red lead and woad (masonry.py); tone for tone 'red' and 'blue'
    'madder':  ['451f38', '6f2d3e', '9a4343', 'bd6450', 'dfa27a'],
    'woad':    ['28295a', '39508a', '5580ac', '88b0ca', 'c8e0e2'],
    # under the ground (dungeon_rock.py): the sea cave's rock and its sand, the mine, the ice cave, the kings' stone and what is left of their gold
    'reef':    ['16243f', '1f3f55', '2f6068', '4a857d', '7aac93', 'b9d3ae'],
    'silt':    ['2f2c4c', '514c68', '78707f', 'a2948f', 'cbbca2', 'eee2bd'],
    'pit':     ['2b1c36', '4b2f41', '71474a', '996755', 'c28f64', 'e6bf8a'],
    'tread':   ['5e3b46', '71474a', '87594f', '996755', 'ab7759', 'c28f64'],  # its floor, in half steps round the third
    'glacier': ['1d2559', '35478f', '5f79c4', '9aaee8', 'c6d6f7', 'f3f9fd'],
    'regal':   ['1c1736', '302851', '4a3f6e', '6c5f8e', '9688ad', 'c5bace'],
    'oldgold': ['33233a', '64452f', '98703a', 'c49c50', 'e0c684', 'f5ecc4'],
    # what a tent is made of (tents.py): hemp canvas after a few summers
    'canvas':  ['47384f', '6c5a62', '97806f', 'bfa585', 'dcc79d', 'f3e6c1'],
    # the walls, gates and mouths of the places (places.py), with the rock under the ground above: Greyhold's stone, the kings' gold
    'keep':    ['28243f', '413f5e', '5d5f7d', '7e839b', 'a3a8b5', 'cbcdc8'],
    'crown':   ['55283a', '914d31', 'cd8833', 'f2be4a', 'fde28a', 'fff8cf'],
    # the bosses (bosses.py, bosses_foundry.py)
    'robe':    ['2a1533', '47203f', '692c46', '8a3f4c', 'a85c58', 'c98a74'],
    'shroud':  ['2a1d38', '3d2a4e', '573f68', '7a5c86', 'a385a8'],
    'pallor':  ['3f3a5e', '6b6684', '98929f', 'c3bab6', 'e6ddcd', 'fbf5e4'],
    'soul':    ['24427e', '2f7cc0', '56bfec', 'aeeeff', 'f4ffff'],
    'membrane': ['21142c', '341b35', '4f2338', '6f3039', '8f4740', 'b0684c'],
    'tide':    ['16223f', '1c3a55', '265967', '3c7d7c', '6aa595', 'b4d6bd'],
    'coral':   ['43304a', '6e5560', '9b7f76', 'c3a88e', 'e2cfad'],
    'oldwolf': ['201e31', '37374a', '535564', '757882', '9d9fa3', 'c8c6c0'],
    'frost':   ['27314f', '415273', '647996', '8fa3b6', 'bccad2', 'e6ecea'],
    'thaw':    ['2f2c48', '55506a', '857a7d', 'b5a08a', 'ddc7a0', 'f6e8c6'],
    'oxblood': ['27162f', '47203a', '6f2a38', '99403a', 'bd6043', 'dc9560'],
    'slag':    ['3b2a36', '63473f', '8e6b4c', 'b4915f', 'd3b681', 'ecd9ab'],
    'tarnish': ['2b1e33', '4a3439', '6f533d', '957748', 'bd9f60', 'e6d29a'],
    'moult':   ['3d3450', '635872', '8f8389', 'b5a99f', 'd3c8b4', 'ebe2cc'],
    'iron':    ['3a3358', '555377', '777a9a', 'a0a5b8', 'cdd0d2', 'f6f3e6'],
    'oldcopper': ['2c1d35', '4d2b38', '78433a', '9d6243', 'bd8a5a', 'dcbd8c'],
    'hagash':  ['1b1c31', '30364d', '4c5569', '6b7784', '8f9a9c', 'b9beb5'],
    'votive':  ['2b1650', '56308a', '8f58c8', 'c49cec', 'f3e6ff'],
    'scorched': ['4a1a38', '6e2039', '982a3a', 'c13f38', 'e3673f', 'fba465'],
    'umbra':   ['2a1550', '4f2a96', '7d4ad6', 'ae86ff', 'e6d6ff'],
    # the rock the rooms under the ground were cut in, seen past their walls (dungeon_deep.py): from each one's dark up.
    # Its dark is a hair off that of any other ramp: the game lays the rock wherever a wall's picture has it (dungeon.gdshader)
    'mould':   ['2d2036', '45313c', '5d4343', '7b594a', 'a07a5c', 'c8a67c'],
    'lode':    ['2a1c36', '4f3042', '71464c', '965f52', 'b8785b', 'dba873'],
    'abyss':   ['15243f', '224a63', '306c7a', '438a86', '5fa595', '98c9ac'],
    'floe':    ['132646', '183b63', '20557f', '2f7799', '6aa8bc', 'c0e4e2'],
    'sunk':    ['1b1f42', '34375f', '535881', '7b84a8', 'aab6cc'],  # wood, seen through an arm's length of ice
    'marble':  ['2d2037', '413153', '574569', '716084', '9181a9', 'bbadcd'],
    'minefield': ['2d2032', '4b3841', '68514f', '876f69', 'a58d80', 'c7b19c'],  # Blackiron's ground: the ash over red earth (ground.py)
    'underwood': ['16292a', '1f3a2c', '2b5239', '3f7446', '639b4f', 'a3c55f'],  # what grows in the dark between the trunks; its second tone is Woods.DEPTHS
    'russet':  ['3b2238', '5c2f3c', '86483c', 'ab6641', 'cb8c56', 'e6bd86'],  # the deer's summer coat (deer.py)
    'midnight': ['17173c', '222a5e', '323f86', '4e63ae', '8199d6', 'c3d3f2'],  # the sky a mage has cut a robe from (hero.py)
    # what Blackiron's ground is stained with (ground.py): the red of the ore, the black of the coal, the ochre its pool leaves
    'orefield': ['35203a', '572e3f', '784343', '99594b', 'b8775f', 'd5a181'],
    'coalfield': ['1e1b30', '2c293d', '3d394b', '524e5e', '6f6b78', '96929a'],
    'ochrefield': ['49323f', '735149', '9a7450', 'bb9661', 'd6b77f', 'eedbad'],
    # the Kings' Vault, a king a floor (dungeon_reigns.py): each one's stone, and the rock behind it
    'noon':    ['2d2b4c', '5a5a80', '938ba4', 'c6b8ac', 'ead9b8', 'fcf4d8'],
    'chalk':   ['2c2238', '4b4259', '6c6279', '8f8594', 'b9ada9', 'e4d7c0'],
    'malachite': ['0f2a2e', '1a4643', '256055', '3a7d63', '74b083', 'c3e6b0'],
    'serpent': ['10262b', '1b3f3d', '28574c', '417457', '79a470', 'c0d79c'],
    'mourning': ['281a3c', '432c55', '63456f', '86658b', 'b08fa8', 'e2cbcb'],
    'grave':   ['231636', '3d2848', '553a59', '75566f', '9f7f8c', 'd0b2ae'],
    'porphyry': ['24131f', '46242d', '6c3735', '95523f', 'bf7f58', 'ecc498'],
    'onyx':    ['090b17', '161a2b', '252c44', '3b4767', '5d6e95', 'a5b6d6'],
    'nightfall': ['05060e', '0c1020', '161d34', '26324f', '40527a', '7f95bd'],
    'lapis':   ['121a40', '1c2b61', '2b438a', '466ab6', '86a8dc'],
    'undertow': ['0b1e29', '17333d', '254b50', '3c6c6a', '719b8d', 'bcd4b7'],
}
# the matters a cloak of the hero's is cut from, over again, and its hem's: hero.py tells them from the rest by a hair, for the
# game to put one's own cloth and one's own thread there
for _n in ('red', 'blue', 'lilac', 'umber', 'amber', 'tile', 'water', 'moss', 'midnight', 'thatch', 'jet'):
    PAINTBOX[_n + '_cloak'] = PAINTBOX[_n + '_hem'] = PAINTBOX[_n]
NAMES = list(PAINTBOX)
RAMP = {n: i for i, n in enumerate(NAMES)}
SIZE = np.array([len(PAINTBOX[n]) for n in NAMES])
DAY = np.zeros((len(NAMES) * 8, 3), np.uint8)
for _n, _hexes in PAINTBOX.items():
    for _t in range(8):
        _h = _hexes[min(_t, len(_hexes) - 1)]
        DAY[RAMP[_n] * 8 + _t] = [int(_h[i:i + 2], 16) for i in (0, 2, 4)]


def C(ramp, tone):
    return RAMP[ramp] * 8 + int(max(0, min(SIZE[RAMP[ramp]] - 1, tone)))


INK = C('ink', 0)
EYE, IRIS = C('jet', 0), C('ink', 1)  # a person's eye, a pixel over the other: dark, then softer; `softly` leaves it as it is


def shift(code, by):
    """The same matter `by` tones lighter (or darker), kept on its ramp."""
    code = np.asarray(code)
    r, t = code // 8, code % 8
    return np.where(code < 0, code, r * 8 + np.clip(t + by, 0, SIZE[np.clip(r, 0, len(SIZE) - 1)] - 1))


# the country's cloth (Realm.flag) where it isn't red, from its deepest fold to its brightest edge, tone for tone 'red' and a tent's 'ember'
DYES = {'blue': (('glacier', 0), *(('blue', t) for t in range(4))), 'green': tuple(('leaf', t) for t in range(5)), 'plum': (('shroud', 0), ('hex', 0), ('petal', 0), ('shroud', 3), ('shroud', 4))}


def dyed(c, ramp, cloth):
    """The same picture, whatever it has of `ramp` in one of DYES (red stays as it is)."""
    for a in (c.c, c.glow) if cloth in DYES else ():
        was = a.copy()
        for t in range(8):
            a[was == RAMP[ramp] * 8 + t] = C(*DYES[cloth][min(t, 4)])
    return c


def rng(seed):
    return np.random.default_rng(seed)


def noise(h, w, scale, seed, sy=None):
    """Smooth value noise in 0..1, `scale` px a cell (`sy`: its own height)."""
    sy = sy or scale
    g = rng(seed).random((int(h / sy) + 3, int(w / scale) + 3))
    y, x = np.arange(h) / sy, np.arange(w) / scale
    yi, xi = y.astype(int), x.astype(int)
    fy, fx = y - yi, x - xi
    fy, fx = (fy * fy * (3 - 2 * fy))[:, None], (fx * fx * (3 - 2 * fx))[None, :]
    a, b = g[yi][:, xi], g[yi][:, xi + 1]
    c, d = g[yi + 1][:, xi], g[yi + 1][:, xi + 1]
    return (a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy


def poly(h, w, pts):
    im = Image.new('1', (w, h))
    ImageDraw.Draw(im).polygon([(round(x), round(y)) for x, y in pts], fill=1, outline=1)
    return np.array(im)


def ellipse(h, w, cx, cy, rx, ry):
    y, x = np.mgrid[0:h, 0:w]
    return ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1


def move(m, dx, dy, fill=False):
    """A mask or a code map moved by whole pixels."""
    out = np.full_like(m, fill)
    h, w = m.shape
    out[max(0, dy):h + min(0, dy), max(0, dx):w + min(0, dx)] = m[max(0, -dy):h + min(0, -dy), max(0, -dx):w + min(0, -dx)]
    return out


def grow(m):
    return m | move(m, 1, 0) | move(m, -1, 0) | move(m, 0, 1) | move(m, 0, -1)


def tidy(idx, mask, times=1):
    """No lone pixel: one unlike its four neighbours takes the tone most of them share."""
    for _ in range(times):
        n = [np.where(move(mask, dx, dy), move(idx, dx, dy, -99), -99) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))]
        lone = mask & np.all([k != idx for k in n], axis=0)
        st = np.sort(np.stack(n), axis=0)
        most = np.where(st[1] == st[2], st[1], np.where(st[2] == st[3], st[2], np.where(st[0] == st[1], st[0], st[3])))
        idx = np.where(lone & (most != -99), most, idx)
    return idx


SLOPES = 0


class Cel:
    """A piece on its own clear canvas. `glow`: codes shown as they are at night (a flame, a lit pane)."""

    def __init__(self, w, h):
        self.w, self.h = w, h
        self.c = np.full((h, w), -1, int)
        self.glow = np.full((h, w), -1, int)
        # what the seasons ask of it (snow.py), each as it was laid, so what is painted over it since has it no more: a roof's
        # covering and which of its slopes it is, and what climbs a wall
        self.roof, self.slope, self.leafy = (np.full((h, w), -1, int) for _ in range(3))
        self.ups = {}  # and on what else looks up: {(x, y): (its code, how deep snow lies there)}

    def roofed(self, mask):
        """A slope of a roof, just covered."""
        global SLOPES
        SLOPES += 1
        self.roof, self.slope = np.where(mask, self.c, self.roof), np.where(mask, SLOPES, self.slope)

    def up(self, x0, x1, y, deep=1):
        """A ledge just painted, both ends in: snow lies on it wherever nothing is painted over it afterwards."""
        for x in range(max(0, int(x0)), min(self.w, int(x1) + 1)):
            if 0 <= y < self.h:
                self.ups[x, int(y)] = int(self.c[int(y), x]), deep

    @property
    def a(self):
        return self.c >= 0

    def fill(self, mask, ramp, tone):
        """Paints `tone` (a number or a map of them) of `ramp` where `mask` is."""
        t = np.clip(np.broadcast_to(np.asarray(tone), mask.shape).astype(int), 0, SIZE[RAMP[ramp]] - 1)
        self.c = np.where(mask, RAMP[ramp] * 8 + t, self.c)
        self.glow = np.where(mask, -1, self.glow)

    def dot(self, x, y, code):
        x, y = int(x), int(y)
        if 0 <= x < self.w and 0 <= y < self.h:
            self.c[y, x], self.glow[y, x] = code, -1

    def rect(self, x0, y0, x1, y1, code):
        """Both ends in."""
        self.c[max(0, y0):y1 + 1, max(0, x0):x1 + 1] = code
        self.glow[max(0, y0):y1 + 1, max(0, x0):x1 + 1] = -1

    def line(self, x0, y0, x1, y1, code):
        n = int(max(abs(x1 - x0), abs(y1 - y0), 1))
        for i in range(n + 1):
            self.dot(round(x0 + (x1 - x0) * i / n), round(y0 + (y1 - y0) * i / n), code)

    def shade(self, mask, by):
        self.c = np.where(mask & self.a, shift(self.c, by), self.c)

    def map(self, x, y, rows, key, flip=False):
        """Pixels placed by hand: a string a row, a letter a colour, '.' air."""
        for j, row in enumerate(rows):
            for i, ch in enumerate(row[::-1] if flip else row):
                if ch not in '. ':
                    v = key[ch]
                    if isinstance(v, tuple):  # (day, night): it shines
                        self.dot(x + i, y + j, v[0])
                        if 0 <= x + i < self.w and 0 <= y + j < self.h:
                            self.glow[y + j, x + i] = v[1]
                    else:
                        self.dot(x + i, y + j, v)

    def put(self, other, x, y):
        """Another cel laid on this one."""
        x0, y0, x1, y1 = max(0, x), max(0, y), min(self.w, x + other.w), min(self.h, y + other.h)
        if x0 >= x1 or y0 >= y1:
            return
        o = other.c[y0 - y:y1 - y, x0 - x:x1 - x]
        g = other.glow[y0 - y:y1 - y, x0 - x:x1 - x]
        self.glow[y0:y1, x0:x1] = np.where(o >= 0, g, self.glow[y0:y1, x0:x1])
        self.c[y0:y1, x0:x1] = np.where(o >= 0, o, self.c[y0:y1, x0:x1])
        for mine, its in ((self.roof, other.roof), (self.slope, other.slope), (self.leafy, other.leafy)):
            mine[y0:y1, x0:x1] = np.where(o >= 0, its[y0 - y:y1 - y, x0 - x:x1 - x], mine[y0:y1, x0:x1])
        self.ups.update({(a + x, b + y): how for (a, b), how in other.ups.items()})

    def outline(self, code=INK):
        """The plum line round what stands (one pixel outside the shape)."""
        self.c = np.where(grow(self.a) & ~self.a, code, self.c)

    def softly(self):
        """The line round a person, then every dark line of theirs in the colour of what it holds: the deepest tone of the matter
        beside it, one lighter where the light comes from (up, left) if that matter is bright there. An EYE stays as dark as it is."""
        self.outline()
        ink, air = self.c == INK, ~self.a
        best, most = np.full(self.c.shape, -1), np.zeros(self.c.shape)
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (-1, 1), (1, -1), (-1, -1)):
            o = move(self.c, dx, dy, -1)
            light = DAY[np.clip(o, 0, None)].sum(axis=2) / 765.
            v = np.where(ink & (o >= 0) & (o != INK) & (o != EYE), (.5 if dx and dy else 1) + light * .2, -1)
            best, most = np.where(v > most, o, best), np.maximum(v, most)
        lit = (move(air, 1, 0) | move(air, 0, 1) | move(air, 1, 1)) & ~(move(air, -1, 0) | move(air, 0, -1))
        self.c = np.where(ink & (best >= 0), best // 8 * 8 + (lit & (best % 8 >= 3)), self.c)

    def image(self, colours=None):
        out = np.zeros((self.h, self.w, 4), np.uint8)
        out[..., :3] = (DAY if colours is None else colours)[np.clip(self.c, 0, None)]
        out[..., 3] = self.a * 255
        out[~self.a] = 0
        return Image.fromarray(out)


def big(im, k=3):
    return im.resize((im.width * k, im.height * k), Image.NEAREST)


def save(cel, path, colours=None, wide=None):
    """`path`.png: its day. `path`_lit.png: only what shines of it at night, where anything does, in its first `wide` columns."""
    cel.image(colours).save(path + '.png')
    if (cel.glow >= 0).any():
        lit = Cel(wide or cel.w, cel.h)
        lit.c = np.where(cel.a, cel.glow, -1)[:, :lit.w]
        lit.image().save(path + '_lit.png')


WORLD = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../assets/world'))


def worn(*kept):
    """The paintbox as people wear it: cloth dyed with plants and earths, not out of a tube. The louder a colour, the more it
    gives up (a quarter at most), its hue and its light kept; skin and the ramps `kept` (the hero's,
    which the game swaps by their exact colours) stay as they are."""
    rgb = DAY / 255.
    lin = np.where(rgb <= .04045, rgb / 12.92, ((rgb + .055) / 1.055) ** 2.4)
    lms = np.cbrt(lin @ np.array([[.4122214708, .2119034982, .0883024619], [.5363325363, .6806995451, .2817188376], [.0514459929, .1073969566, .6299787005]]))
    lab = lms @ np.array([[.2104542553, 1.9779984951, .0259040371], [.7936177850, -2.4285922050, .7827717662], [-.0040720468, .4505937099, -.8086757660]])
    loud = np.clip((np.hypot(lab[:, 1], lab[:, 2]) - .06) / .1, 0, 1)
    lab[:, 1:] *= (1 - .25 * loud * loud * (3 - 2 * loud))[:, None]
    lms = (lab @ np.array([[1, 1, 1], [.3963377774, -.1055613458, -.0894841775], [.2158037573, -.0638541728, -1.2914855480]])) ** 3
    lin = np.clip(lms @ np.array([[4.0767416621, -1.2684380046, -.0041960863], [-3.3077115913, 2.6097574011, -.7034186147], [.2309699292, -.3413193965, 1.7076147010]]), 0, 1)
    out = np.round(np.where(lin <= .0031308, lin * 12.92, 1.055 * lin ** (1 / 2.4) - .055) * 255).astype(np.uint8)
    skin = np.isin(np.arange(len(DAY)) // 8, [NAMES.index(n) for n in ('skin', 'umber', *kept)])
    out[skin] = DAY[skin]
    return out


WIDEST = 4096  # some phones' browsers take no picture wider or higher


def grid(path, rows, colours=None):
    """A figure's sheet: `rows` of cels all one size (a row a facing, a column a frame) in `path`.png and `path`_lit.png.
    One wider than WIDEST is folded: so many columns a line, the rest on further lines of as many rows. Gives that number,
    which the figure's json tells the game as its `line` (None: not folded)."""
    w, h = rows[0][0].w, rows[0][0].h
    columns = max(len(r) for r in rows)
    lines = -(-columns * w // WIDEST)
    line = -(-columns // lines)
    whole = Cel(w * line, h * len(rows) * lines)
    for j, row in enumerate(rows):
        for i, cel in enumerate(row):
            assert (cel.w, cel.h) == (w, h), '%s: row %d, frame %d has its own size' % (path, j, i)
            whole.put(cel, i % line * w, (i // line * len(rows) + j) * h)
    save(whole, path, colours)
    return line if lines > 1 else None


def write(path, about):
    """A family's json, a line a piece."""
    with open(path, 'w', encoding='utf-8') as out:
        out.write('{\n' + ',\n'.join('  %s: %s' % (json.dumps(n), json.dumps(about[n])) for n in sorted(about)) + '\n}\n')


BAND = 1024  # how wide a season's part of a sheet is (shaders/season.gdshaderinc has the same)


def pack(family, pieces, folder=WORLD, wide=BAND, year=()):
    """A family's sheet: assets/world/`family`.png, _lit.png and .json. `pieces`: {name: (cel or [cel, one a frame], facts)}.
    `facts` are in the piece's own pixels, at least "foot": [x, y], the middle of its base on the ground line.
    `year`: the same pieces once more for each other season, {name: cel or [cel]}, side by side in the one sheet: autumn's a
    BAND to the right of summer's, then winter's, and spring's where it has one of its own. The json tells where summer's are."""
    if not year:
        from snow import year as seasons
        year = seasons(family, pieces)
    os.makedirs(folder, exist_ok=True)
    x = y = row = 0
    placed, about = [], {}
    order = sorted(pieces.items(), key=lambda p: (-(p[1][0][0] if isinstance(p[1][0], list) else p[1][0]).h, p[0]))
    for name, (cels, facts) in order:
        cels = cels if isinstance(cels, list) else [cels]
        w, h = cels[0].w, cels[0].h
        assert 'foot' in facts, name + ' stands nowhere'
        if family.startswith('houses_'):
            facts = dict(facts, roofs=measure(np.asarray(cels[0].a) > 0, facts, name))
        for c in cels:
            assert (c.w, c.h) == (w, h), name + ': a frame of another size'
            assert not (c.a[0].any() or c.a[-1].any() or c.a[:, 0].any() or c.a[:, -1].any()), name + ' touches its border: one empty pixel all round'
        if x and x + w * len(cels) > wide:
            x, y, row = 0, y + row, 0
        for i, c in enumerate(cels):
            placed.append((c, x + i * w, y, name, i))
        about[name] = dict({'at': [x, y, w, h], 'frames': len(cels)}, **facts)
        x, row = x + w * len(cels), max(row, h)
    whole = Cel((len(year) + 1) * BAND if year else max(px + c.w for c, px, *_ in placed), y + row)
    for c, px, py, name, i in placed:
        whole.put(c, px, py)
        for k, look in enumerate(year):
            other = look[name][i] if isinstance(look[name], list) else look[name]
            assert (other.w, other.h) == (c.w, c.h) and not (other.a[0].any() or other.a[-1].any() or other.a[:, 0].any() or other.a[:, -1].any()), name + ': another season of another size'
            whole.put(other, px + (k + 1) * BAND, py)
    save(whole, os.path.join(folder, family), wide=max(px + c.w for c, px, *_ in placed))
    write(os.path.join(folder, family + '.json'), about)


def save_paintbox(folder):
    json.dump({n: ['#' + h for h in v] for n, v in PAINTBOX.items()}, open(folder + '/paintbox.json', 'w'), indent=1)
    im = Image.new('RGB', (8 * 22 + 64, len(NAMES) * 16 + 6), (58, 48, 62))
    d = ImageDraw.Draw(im)
    for j, n in enumerate(NAMES):
        d.text((4, 5 + j * 16), n, fill=(240, 230, 210))
        for i, h in enumerate(PAINTBOX[n]):
            d.rectangle((60 + i * 22, 4 + j * 16, 80 + i * 22, 16 + j * 16), fill='#' + h)
    big(im, 2).save(folder + '/paintbox.png')


if __name__ == '__main__':  # its own check: a piece packed comes back whole, where its json says it is
    import tempfile
    lamp, stone = Cel(10, 20), Cel(12, 8)
    lamp.rect(4, 2, 5, 17, C('timber', 3)); lamp.dot(4, 2, C('flame', 2)); lamp.glow[2, 4] = C('flame', 3); lamp.outline()
    stone.rect(2, 2, 9, 5, C('stone', 3)); stone.outline()
    with tempfile.TemporaryDirectory() as tmp:
        pack('check', {'lamp': ([lamp, lamp], {'foot': [5, 19]}), 'stone': (stone, {'foot': [6, 7]})}, tmp)
        told = json.load(open(tmp + '/check.json'))
        sheet, lit = Image.open(tmp + '/check.png'), Image.open(tmp + '/check_lit.png')
        for name, cel in (('lamp', lamp), ('stone', stone)):
            x, y, w, h = told[name]['at']
            assert sheet.crop((x, y, x + w, y + h)).tobytes() == cel.image().tobytes(), name
        assert told['lamp']['frames'] == 2 and lit.size == sheet.size and np.array(lit)[..., 3].sum() == 2 * 255
        try:
            pack('bad', {'x': (Cel(4, 4), {})}, tmp)
        except AssertionError:
            print('kit: right')
        else:
            raise SystemExit('a piece without a foot was taken')

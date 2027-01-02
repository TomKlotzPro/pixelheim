"""The great crystals of the heart of Blackiron (features/trade_mine, mining.json's `heart`): each dark, then alight from within, as
the west gallery's are (singers.py, whose hand they are in), but as tall as houses.

python -B mine_heart.py [folder]: draws mine_heart.png and .json again from nothing, in assets/world/."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import singers

singers.SINGERS.update({
    'heart_1': (112, 150, 'soul', [(28, 10, 74, 8), (84, 101, 80, 8.4), (40, 26, 104, 11), (73, 84, 112, 11.6), (56, 54, 138, 16), (34, 18, 46, 7), (80, 93, 44, 7.4), (63, 70, 62, 9), (47, 41, 40, 7.4), (70, 74, 26, 6)]),
    'heart_2': (88, 122, 'umbra', [(24, 8, 62, 7), (64, 79, 56, 7), (44, 48, 112, 13), (30, 22, 70, 8.6), (58, 67, 40, 6.6), (38, 34, 34, 6.4)]),
    'heart_3': (90, 126, 'water', [(60, 78, 74, 7.6), (26, 12, 52, 6.8), (44, 39, 116, 13), (62, 70, 46, 7.4), (32, 24, 38, 6.8), (50, 55, 28, 6)]),
    'heart_4': (70, 92, 'petal', [(20, 7, 46, 6), (50, 63, 54, 6.4), (34, 37, 83, 10.4), (23, 17, 28, 5.6), (46, 51, 32, 6)]),
    'heart_5': (66, 84, 'soul', [(46, 58, 42, 6), (20, 9, 50, 6), (33, 30, 76, 9.6), (44, 49, 26, 5.4), (24, 19, 26, 5.4)]),
})


if __name__ == '__main__':
    out = {}
    for name in ('heart_%d' % i for i in range(1, 6)):
        cels, about = singers.singer(name); out[name] = ([cel.image() for cel in cels], tuple(about['foot']))
    sys.modules.pop('kit')                                                 # hands_forge's is the portraits'
    from hands_forge import pack, WORLD
    pack('mine_heart', out, sys.argv[1] if len(sys.argv) > 1 else WORLD, 1000)

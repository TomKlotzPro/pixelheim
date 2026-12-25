"""Picture 3: five of the village on the mountain path, in the last of the sun. `python road.py` paints it into 3/."""
from paint import *
from people import FIVE, C as WEAR, lantern
from rooftops import mount, leave
C = {'sky': '2c2862 3f3176 593a85 7a448c 9c5090 c0608a dc7680 ef9176 fbb070 ffca78 ffe092 fff0b6'.split(), 'rock': 'ffc890 f09a7c c8707c 9c5478 77447a 583a74 42326a 33295c'.split(), 'snow': 'fff0c8 ffd2a0 f8a894 d083a0 a070a8 7c61a2 5f5296'.split(), 'fire': 'ffe89a ff9a50 d8505a 8a3a66'.split(),
     'hill': 'ffc88c e89a86 bc7a8c 906490 6c528a 4f437a 3a3566 2b2952'.split(), 'path': 'ffdc9a f0ac74 c47e68 945a62 6a425a 4a3050 342443 241a34'.split(), 'grass': 'ffe08a d8a85c 98805a 645c58 443f52 2f2c44 211d34'.split()}

def sky():
    p = Pic(); sx, sy = 300, 128
    f = lambda x, y: min(9.4, (max(0, y + 6) / 150) ** 1.1 * 8.2) * (1 - .1 * min(1, abs(x - sx) / 300)) + 3.4 * math.exp(-((x - sx) / 96) ** 2 - ((y - sy) / 40) ** 2) + (noise(x / 46, y / 3, 3) - .5) * 1.2
    p.tone(box(0, 0, W, H), C['sky'], f); p.runs(box(0, 0, W, H), 9); p.put(oval(sx, sy, 17, 17), C['sky'][10]); p.put(oval(sx, sy, 14, 14), C['sky'][11]); p.put(oval(sx, sy, 11, 11), 'fffbe4')
    return p
def far():
    p = Pic(); a = under([(0, 136), (40, 128), (70, 133), (104, 118), (130, 126), (160, 112), (190, 128), (230, 122), (260, 136), (300, 138), (480, 136)]); p.tone(a, C['hill'], lambda x, y: 1.4 + (y - 126) * .03, 1.4, (18, 3), 4); p.runs(a, 5); mount(p, 402, 34, 1.7, C, 116, -1, 230, 90); return p
def valley():
    p = Pic(); a = under([(0, 158), (60, 150), (120, 160), (190, 154), (260, 166), (330, 160), (400, 172), (480, 166)]); p.tone(a, C['hill'], lambda x, y: 3 + (y - 158) * .05, 1.4, (18, 3), 9); p.runs(a, 5); return p
def path():
    p = Pic(); a = under([(0, 208), (80, 206), (160, 207), (250, 205), (330, 203), (400, 198), (480, 190)]); p.tone(a, C['path'], lambda x, y: 1.6 + (y - 206) * .14, 1.6, (12, 2), 9); p.runs(a, 4); return p
def fore():
    p = Pic(); a = under([(0, 226), (60, 236), (130, 246), (240, 250), (360, 246), (430, 234), (480, 222)]); p.put(a, C['path'][7]); p.put(edge(a, 0, -1), C['path'][3]); return p
WHO = {'maren': (62, 4.4), 'morvax': (124, 4), 'tam': (184, 4.6), 'oskar': (246, 3.4), 'liane': (312, 3.4)}
def three():
    sheets = []; os.makedirs(HERE + '/3', exist_ok=True)
    for n, (x, fps) in WHO.items():
        k = 8; f = [FIVE[n](i / k).outline() for i in range(k)]; save(sheet(f), f'{HERE}/3/{n}.png'); sheets.append({'file': n + '.png', 'frames': k, 'fps': fps, 'at': [x - 60, 208 - 134], 'depth': .8, 'over': 3})
    leave(3, [(sky(), .03), (far(), .12), (valley(), .4), (path(), .8), (fore(), 1)], {'camera': [[0, 18, 0], [53, 12, 4.35]], 'sheets': sheets, 'lights': []})
if __name__ == '__main__': three()

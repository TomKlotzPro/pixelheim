"""Everybody who may come to a banquet, at table (Banquet's `guests`): seated in front view behind the high table, or in profile at a long
one, what the table hides of them left out. `python folk_feast.py` draws assets/world/folk/feast.png, a row a person (the hero has their own
sheet) and feast.json: which row, and which frames each pose has, first in front view then in profile to the right."""
import json, os, sys
from kit import *
from folk import BUILDS, HERE, draw
from folk_guard import GUARD
from folk_looks import WHO
from folk_quarter import QUARTER

WHO.update(GUARD)
WHO.update(QUARTER)
SIZE, AT = 36, (6, 4)  # what of a person's cell is kept, and from where
EDGE = (31, 31)        # in profile: from that row and that column on, they are under the table
# A pose is the frames of both views: the near arm's elbow and hand (r), the far one's (l), typed from a plain figure's shoulders (row 26), and
# what else `draw` takes. In front view the right arm is the one that does things.
CUP = [('mug', 'r', 1)]
SPOON = [('spoon', 'r', 1)]
POSES = {
    'rest': [dict(f=((15, 29), (19, 29), (31, 29), (28, 29)), s=((25, 30), (32, 29), (27, 29), (33, 28))),
             dict(f=((15, 29), (19, 29), (31, 29), (28, 29)), s=((25, 30), (32, 29), (27, 29), (33, 28)), down=1)],
    'eat': [dict(f=((15, 29), (19, 29), (31, 29), (27, 29)), s=((26, 30), (34, 28), (27, 29), (32, 28)), head=(1, 1), things=SPOON),
            dict(f=((15, 29), (19, 29), (32, 27), (26, 23)), s=((27, 28), (30, 23), (27, 29), (32, 28)), front='r', things=SPOON)],
    'cup': [dict(f=((15, 29), (19, 29), (32, 28), (28, 26)), s=((26, 29), (32, 25), (27, 29), (32, 28)), front='r', things=CUP),
            dict(f=((15, 29), (19, 29), (33, 26), (27, 23)), s=((27, 27), (31, 22), (27, 29), (32, 28)), front='r', things=CUP, face='shut', head=(-1, 0))],
    'toast': [dict(f=((15, 29), (19, 29), (33, 24), (32, 17)), s=((27, 24), (31, 17), (27, 29), (32, 28)), front='r', things=CUP, glad=True),
              dict(f=((15, 29), (19, 29), (33, 24), (32, 16)), s=((27, 24), (32, 16), (27, 29), (32, 28)), front='r', things=CUP, glad=True, down=1)],
    'clap': [dict(f=((15, 29), (18, 25), (31, 29), (28, 25)), s=((26, 29), (29, 27), (28, 27), (32, 23)), glad=True),
             dict(f=((15, 29), (21, 26), (31, 29), (25, 26)), s=((26, 29), (31, 25), (28, 27), (32, 25)), glad=True)],
    'laugh': [dict(f=((15, 29), (20, 28), (31, 29), (27, 28)), s=((25, 30), (28, 28), (27, 29), (33, 28)), glad=True, face='shut', head=(-1, -1)),
              dict(f=((15, 29), (20, 28), (31, 29), (27, 28)), s=((25, 30), (28, 28), (27, 29), (33, 28)), glad=True, face='shut', head=(-1, 0), down=1)],
    'talk': [dict(f=((15, 29), (19, 29), (33, 28), (34, 24)), s=((27, 27), (33, 24), (27, 29), (32, 28)), glad=True),
             dict(f=((15, 29), (19, 29), (33, 28), (35, 22)), s=((27, 26), (34, 21), (27, 29), (32, 28)), glad=True)],
    'nap': [dict(f=((15, 29), (21, 29), (31, 29), (25, 29)), s=((26, 30), (33, 29), (28, 29), (34, 28)), face='shut', head=(3, 4), tilt=1),
            dict(f=((15, 29), (21, 29), (31, 29), (25, 29)), s=((26, 30), (33, 29), (28, 29), (34, 28)), face='shut', head=(3, 5), tilt=1)],
}


def at_table(who, facing, p):
    """One frame of `who` seated at table."""
    b = BUILDS[who['build']]
    low = b['arms'][0][1] - 29  # a child's shoulders are lower
    near, far = b['side'][0][0] + b.get('lean', 0), b['side'][0][0] + 2 + b.get('lean', 0)
    if facing == 1:
        elbow, hand, elbow_l, hand_l = p['s']
        arms = {'r': [(near, 26), elbow, hand], 'l': [(far, 26), elbow_l, hand_l]}
    else:
        elbow_l, hand_l, elbow, hand = p['f']
        out = b['arms'][2][0] - 29  # and a big man's further out
        arms = {'l': [(b['arms'][0][0], 26), (elbow_l[0] - out, elbow_l[1]), hand_l], 'r': [(b['arms'][2][0], 26), (elbow[0] + out, elbow[1]), hand]}
    down = p.get('down', 0)
    arms = {h: [(x, y + low + (down if i == 0 else 0)) for i, (x, y) in enumerate(points)] for h, points in arms.items()}
    head = p.get('head', (0, 0))
    if facing == 0:
        head = (0, head[1])
    # what they carry about (a spear, a yoke, a quiver) stays by the door
    spoon = {**who, 'behind': {}, 'props': {**who.get('props', {}), 'spoon': (['.v', '.v', 'v.'], (0, 2))}}
    c = draw(spoon, facing, {'sit': True, 'down': down, **arms, 'glad': p.get('glad'), 'face': p.get('face'), 'head': head, 'things': p.get('things', []), 'front': p.get('front') if facing == 0 else None})
    if 'dye' in who:
        dyed(c, 'red', who['dye'])
    if facing == 1:
        c.c[EDGE[0]:, EDGE[1]:] = -1
    out = Cel(SIZE, SIZE)
    x, y = AT
    out.c, out.glow = c.c[y:y + SIZE, x:x + SIZE].copy(), c.glow[y:y + SIZE, x:x + SIZE].copy()
    a = c.a
    a[y:y + SIZE, x:x + SIZE] = False
    assert not a.any(), 'cut short'
    return out


def feast():
    """Who may come, by their look, and all their frames."""
    data = os.path.join(HERE, '..', '..', 'data')
    with open(os.path.join(data, 'banquet.json'), encoding='utf-8') as f:
        guests = json.load(f)['guests']
    looks = {}

    def look(o):
        if isinstance(o, dict):
            if 'id' in o and 'sprite' in o:
                looks.setdefault(o['id'], o['sprite'])
            for v in o.values():
                look(v)
        elif isinstance(o, list):
            for v in o:
                look(v)
    with open(os.path.join(data, 'npcs.json'), encoding='utf-8') as f:
        look(json.load(f))
    return [looks[g] for g in guests] + ['snikt', 'snikt-small']  # he comes to Sela's table (tale_dinner)


if __name__ == '__main__':
    names = feast()
    rows = [[at_table(WHO[n], facing, p) for facing in (0, 1) for frames in POSES.values() for p in frames] for n in names]
    grid(os.path.join(HERE, 'feast'), rows, worn())
    first, frames = 0, {}
    for pose, of in POSES.items():
        frames[pose] = [first, len(of)]
        first += len(of)
    with open(os.path.join(HERE, 'feast.json'), 'w', encoding='utf-8') as out:
        out.write('{\n  "cell": %d,\n  "at": [%d, %d],\n  "side": %d,\n  "frames": %s,\n  "who": %s\n}\n' % (SIZE, *AT, first, json.dumps(frames), json.dumps(names)))
    print(len(names), 'at table')

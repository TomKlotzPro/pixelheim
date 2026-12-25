"""Draws every tent into assets/tents, by day and what shines of it at night, with tents.json: `python3 godot/tools/tents/draw.py` (needs Pillow).

wild.py, road.py and friends.py each draw theirs into out/ beside them; this runs the three, takes what they drew and
measures how wide and tall each stands, for its shadow. Given a folder, it takes the pictures already drawn there."""
import json, shutil, subprocess, sys
from pathlib import Path
from PIL import Image

HERE = Path(__file__).resolve().parent
TENTS = HERE.parents[1] / 'assets/tents'
SHEETS = ('wild', 'road', 'friends')
N = 48


def stands(day):
    """How wide it stands about its two cells' middle, by the columns that are cloth and not a rope or a peg, and how tall."""
    alpha = day.getchannel('A').load()
    cloth = [x for x in range(8, 40) if sum(alpha[x, y] > 0 for y in range(N)) >= 14]
    return {'wide': 2 * max(24 - cloth[0], cloth[-1] - 23), 'tall': N - day.getbbox()[1]}


def take(out):
    facts = TENTS / 'tents.json'
    known = json.loads(facts.read_text()) if facts.exists() else {}
    taken = []
    for sheet in SHEETS:
        lines = out / f'{sheet}.json'
        for name, about in (json.loads(lines.read_text()) if lines.exists() else {}).items():
            day, lit = (Image.open(out / f'{name}{end}.png').convert('RGBA') for end in ('', '_lit'))
            assert day.size == lit.size == (N, N), name
            day.save(TENTS / f'{name}.png')
            lit.save(TENTS / f'{name}_lit.png')
            known[name] = {key: about[key] for key in ('flaps', 'lamp', 'smoke', 'door')} | stands(day)
            taken.append(name)
    facts.write_text('{\n' + ',\n'.join(f'\t"{name}": {json.dumps(known[name])}' for name in sorted(known)) + '\n}\n')
    print(len(taken), 'tents in', TENTS, *taken)


if __name__ == '__main__':
    if sys.argv[1:]:
        take(Path(sys.argv[1]))
    else:
        for sheet in SHEETS:
            subprocess.run([sys.executable, HERE / f'{sheet}.py'], check=True)
        take(HERE / 'out')
        shutil.rmtree(HERE / 'out')

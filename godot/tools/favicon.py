"""The game's icon (the web build's favicon and home-screen icon, the desktop window's): the name's own P, cut in gold (title/name.py), on the title's night with its moon, over the courier's hill.
Drawn on a 64x64 grid, written at 8x (512 px), so Godot's 128 px favicon is an exact 2x.
`python3 godot/tools/favicon.py` writes godot/assets/icon.png. Needs Pillow."""
import os, sys
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE + '/title')
from paint import PAL, rgb
N, NIGHT = 64, 2  # the grid, and the night's row in the title's colours


def main():
    ink = lambda name: rgb(PAL[name][NIGHT]) + (255,)
    im = Image.new('RGBA', (N, N))
    hill = lambda x: 53 - round(4 * (1 - ((x - 40) / 40) ** 2))
    for y in range(N):
        for x in range(N):
            if min(x, N - 1 - x) + min(y, N - 1 - y) < 4: continue  # its corners rounded
            c = 'sky%d' % min(8, 1 + y // 7)
            far = (x - 53) ** 2 + (y - 10) ** 2
            if far <= 40: c = 'moon0' if far < 28 or x < 53 else 'moon1'
            if y >= hill(x): c = 'hg%d' % (2 if y == hill(x) else 5 if y < hill(x) + 4 else 7)
            im.putpixel((x, y), ink(c))
    for x, y in ((51, 8), (55, 12), (50, 12), (56, 7)): im.putpixel((x, y), ink('moon2'))
    for x, y in ((6, 8), (57, 30), (12, 26), (59, 40), (5, 36), (38, 5)): im.putpixel((x, y), ink('moon1'))
    sheet = Image.open(HERE + '/../assets/title/name.png'); high = sheet.height // 4
    for row in (0, 1):
        p = sheet.crop((6, row * high + 6, 37, (row + 1) * high - 6))
        im.alpha_composite(p, (13, 11))
    im.resize((N * 8, N * 8), Image.NEAREST).save(HERE + '/../assets/icon.png', optimize=True)


if __name__ == '__main__':
    main()

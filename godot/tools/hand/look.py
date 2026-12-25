"""To look closely, which is most of the work.
python look.py day.png 120 80 200 110 7   that corner (x y w h), seven times larger, in look.png
python look.py FOLDER                     every picture in it side by side on grass, three times larger, in look.png"""
import glob, sys
from PIL import Image

if len(sys.argv) > 2:
    x, y, w, h, k = map(int, sys.argv[2:7])
    im = Image.open(sys.argv[1]).convert('RGBA').crop((x, y, x + w, y + h))
else:
    im, k = Image.new('RGBA', (460, 460), (132, 185, 75)), 3
    x = y = 3
    row = 0
    cels = [Image.open(f).convert('RGBA') for f in glob.glob(sys.argv[1] + '/*.png') if '_lit' not in f]
    for p in sorted(cels, key=lambda p: -p.height):
        if x + p.width > im.width:
            x, y, row = 3, y + row + 4, 0
        im.alpha_composite(p, (x, y)) if y + p.height <= im.height else print('no room left on the sheet')
        x, row = x + p.width + 5, max(row, p.height)
im.resize((im.width * k, im.height * k), 0).convert('RGB').save('look.png')

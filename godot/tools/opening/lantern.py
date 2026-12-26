#!/usr/bin/env python3
"""The storm lantern of picture 4 alone, lit: it hangs over the courier's table
while a world is built (scripts/loading.gd). `python3 godot/tools/opening/lantern.py`
draws it into assets/ui/book/lantern.png (needs Pillow)."""
import os

from brushes import Layer, pack
from supper import BRASS, lantern

alone = Layer(35, 60)
lantern(alone, 17, 57, BRASS)
pack(alone.image()).save(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../assets/ui/book/lantern.png'), optimize=True)

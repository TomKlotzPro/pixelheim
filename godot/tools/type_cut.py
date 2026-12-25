#!/usr/bin/env python3
"""The game's type, cut from Alegreya: godot/assets/fonts/Alegreya-Regular.ttf
and Alegreya-Bold.ttf, which UiStyle draws every word read with.

Alegreya is a book's face: made for 11 points of ink, it is small, thin and
close on a screen beside pixel art. Its variable file (google/fonts,
ofl/alegreya/Alegreya[wght].ttf, SIL OFL 1.1, no reserved name) is cut in two
weights, with every letter it has (a hero's name may be in any script), each:

- drawn SCALE times larger in its em, so 20 px of it is as wide in French as
  the 20 px of Nunito the pages were laid out for, its lower case as tall;
- given a wider word space (SPACE), the narrow no-break space of French and a
  no-break hyphen;
- given one set of figures, lining and tabular, raised to the capitals and
  FIGURE wide, which is 11 px at 20: columns stand on whole pixels;
- given the line box UiStyle.TRIM cuts (LINE: 21 and 8 at 20 px);
- made to print the strings' typewriter quotes as a printer sets them, the
  apostrophe clear of its letters.

Its arrows are left out: the pixel face behind it draws those.

    python3 godot/tools/type_cut.py 'Alegreya[wght].ttf'   (needs fonttools)
"""
import sys
from pathlib import Path

from fontTools.feaLib.builder import addOpenTypeFeaturesFromString
from fontTools.pens.recordingPen import DecomposingRecordingPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.subset import Options, Subsetter
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

OUT = Path(__file__).resolve().parent.parent / "assets" / "fonts"
WEIGHTS = {"Regular": 500, "Bold": 740}
SCALE = 1.08
SPACE = 0.03  # added to the word space, in ems
FIGURE = 0.55
LINE = (1.011, 0.353)
ARROWS = range(0x2190, 0x2200)
FIGURES = "zero one two three four five six seven eight nine".split()
FEATURES = """
@word = [%s];
@shut = [@word period comma exclam question ellipsis percent parenright];
feature liga { %s } liga;
feature calt {
  sub @shut quotesingle' by apostrophe;
  sub quotesingle' [@word ellipsis] by quoteleft;
  sub [@shut apostrophe] quotedbl' by quotedblright;
  sub quotedbl' [@word ellipsis parenleft quotesingle] by quotedblleft;
} calt;
"""


def redrawn(font, name, scale, wide):
    """The glyph `name` drawn `scale` times as large, in the middle of `wide`."""
    glyphs = font.getGlyphSet()
    shape = DecomposingRecordingPen(glyphs)
    glyphs[name].draw(shape)
    pen = TTGlyphPen(None)
    shape.replay(TransformPen(pen, (scale, 0, 0, scale, (wide - glyphs[name].width * scale) / 2, 0)))
    glyph = pen.glyph()
    glyph.recalcBounds(font["glyf"])
    return glyph


def cut(source, style):
    font = instantiateVariableFont(TTFont(source), {"wght": WEIGHTS[style]})
    for field, words in {2: style, 4: f"Alegreya {style}", 6: f"Alegreya-{style}"}.items():
        font["name"].setName(words, field, 3, 1, 0x409)
    names = font.getBestCmap()
    ligatures = {"f_f_i": "f f i", "f_f_l": "f f l", "f_f": "f f", "fi": "f i", "fl": "f l"}
    ligatures = {made: parts for made, parts in ligatures.items() if made in font.getGlyphOrder()}
    wanted = Options(layout_features=["kern"], name_IDs=range(15), notdef_outline=True, hinting=False, glyph_names=True)
    wanted.drop_tables += ["STAT"]
    subsetter = Subsetter(wanted)
    subsetter.populate(unicodes=set(names) - set(ARROWS), glyphs=[*ligatures, *(f"{name}.tf" for name in FIGURES)])
    subsetter.subset(font)
    head, space = font["head"], font["hmtx"]
    head.unitsPerEm = em = round(head.unitsPerEm / SCALE)

    raised = font["glyf"]["O"].yMax / font["glyf"]["zero.tf"].yMax
    for name in FIGURES:
        font["glyf"][name] = redrawn(font, f"{name}.tf", raised, round(FIGURE * em))
        space[name] = (round(FIGURE * em), font["glyf"][name].xMin)
    word = space["space"][0] + round(SPACE * em)
    space["space"] = (word, 0)
    font["glyf"]["narrowspace"], space["narrowspace"] = TTGlyphPen(None).glyph(), (round(word * 0.6), 0)
    # An apostrophe no pair closes up: kerned for print, "L'Ancienne" read "ĽAncienne" at 20 px.
    font["glyf"]["apostrophe"], space["apostrophe"] = font["glyf"]["quoteright"], space["quoteright"]
    for table in font["cmap"].tables:
        table.cmap.update({0xA0: "space", 0x202F: "narrowspace", 0x2010: "hyphen", 0x2011: "hyphen", 0x2019: "apostrophe"})

    word_glyphs = sorted({name for code, name in names.items() if chr(code).isalnum()})
    addOpenTypeFeaturesFromString(font, FEATURES % (" ".join(word_glyphs), " ".join(f"sub {parts} by {made};" for made, parts in ligatures.items())), tables=["GSUB"])
    up, down = (round(part * em) for part in LINE)
    font["hhea"].ascent, font["hhea"].descent, font["hhea"].lineGap = up, -down, 0
    box = font["OS/2"]
    box.sTypoAscender, box.sTypoDescender, box.sTypoLineGap, box.usWinAscent, box.usWinDescent = up, -down, 0, up, down
    return font


if __name__ == "__main__":
    for style in WEIGHTS:
        cut(sys.argv[1], style).save(OUT / f"Alegreya-{style}.ttf")

#!/usr/bin/env python3
# The loading picture (PIX-296): the title's painting at its first second,
# laid together from the layers the game draws it with (assets/title/, see
# tools/title/pack.py), PIXELHEIM cut in gold over it to the pixel where
# TitleScreen cuts it. So the desktop app's boot splash, the web page while
# the game arrives and a launch's first frame are one picture.
#
# It writes three files:
# - godot/assets/splash.png, the canvas's 1280x720: the boot splash
#   (project.godot) and the web page's picture (the export copies it beside
#   index.html);
# - godot/tools/title/round.png, the painting round that frame, which a touch screen
#   of another shape sees too (scripts/touch.gd): carried inside the page;
# - in godot/web/shell.html, between its "splash.py" markers: the town's
#   windows, which catch the last of the sun one by one as the game arrives
#   (each with its own glass, to lay over the picture until its turn), the
#   page's words, English and French, and the desk's paper label and ribbon
#   (assets/ui/desk/) they are written on.
#
#   python3 godot/tools/splash.py           (needs Pillow)
#   python3 godot/tools/splash.py --check   (fails when any of them is stale)
import base64
import io
import json
import os
import sys

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "title"))
import pack  # noqa: E402

ROOT = os.path.join(HERE, "..")
PNG = os.path.join(ROOT, "assets", "splash.png")
ROUND = os.path.join(HERE, "title", "round.png")
SHELL = os.path.join(ROOT, "web", "shell.html")
FONT = os.path.join(ROOT, "assets", "fonts", "press-start-2p.woff2")
DESK = os.path.join(ROOT, "assets", "ui", "desk")
VIEW = (1280, 720)
# The painting's pixels on the canvas, and its corner there (TitlePicture._fit).
PX = 3
AT = ((VIEW[0] - pack.SIZE[0] * PX) // 2, (VIEW[1] - pack.SIZE[1] * PX) // 2)
# The sun in a window's glass, the pixel and the one under it (TitlePicture.SUN).
SUN = ("fff6cf", "ffd98a")
# The near-black round the name's letters, the font's pixels as Godot draws
# them (it cuts a bitmap letter's outline its own way): read off a frame of
# the title, column and row.
RIM = {"P": "21 31 41 42 25 35 45", "I": "21 51 22 23 24", "X": "40 02 34 45 46", "E": "21 31 41 51 24 34 44",
       "L": "", "H": "40 41 24 34 44 45 46", "M": "23 43 24 44 45 46"}
# The page's words (PIX-517), in the game's voice; French in the house style
# (U+202F before : ; ! ?). The page's own cut of Alegreya has Latin-1, the
# dashes and the ellipsis.
WORDS = {
    "en": {
        "tips": [
            "A courier never reads the post.",
            "Five letters, fifty years late. Better late than never.",
            "Fafnyr sleeps under the Ashen Mountain. Mostly.",
            "An ember lamp on every post road: follow them home.",
            "Talk to everyone. Somebody always knows something.",
            "Fall in a fight and you wake at the inn. Nobody will mention it.",
            "Hilda's forge is warm. So is Hilda, on good days.",
            "The village grows as its people come home.",
        ],
        "stalled": "The first visit downloads the whole game. Later visits are quicker.",
        "unit": "MB",
        "failed": "The road is out: the game didn't arrive.",
        "again": "Try again",
        "missing": "This browser is missing:",
        "elsewhere": "Pixelheim is already open in another tab.",
        "close": "Close that tab and the game opens here.",
    },
    "fr": {
        "tips": [
            "Un messager ne lit jamais le courrier.",
            "Cinq lettres, cinquante ans de retard. Mieux vaut tard que jamais.",
            "Fafnyr dort sous la Montagne des Cendres. La plupart du temps.",
            "Une lampe de braise sur chaque route du courrier\u202f: suivez-les.",
            "Parlez \u00e0 tout le monde. Quelqu'un sait toujours quelque chose.",
            "Tombez au combat et vous vous r\u00e9veillez \u00e0 l'auberge. Personne n'en parlera.",
            "La forge de Hilda est chaleureuse. Hilda aussi, les bons jours.",
            "Le village grandit quand les siens rentrent \u00e0 la maison.",
        ],
        "stalled": "La premi\u00e8re visite t\u00e9l\u00e9charge tout le jeu. Les suivantes sont plus rapides.",
        "unit": "Mo",
        "failed": "La route est coup\u00e9e\u202f: le jeu n'est pas arriv\u00e9.",
        "again": "R\u00e9essayer",
        "missing": "Il manque \u00e0 ce navigateur\u202f:",
        "elsewhere": "Pixelheim est d\u00e9j\u00e0 ouvert dans un autre onglet.",
        "close": "Fermez cet onglet-l\u00e0 et le jeu s'ouvrira ici.",
    },
}


def rgb(code):
    return tuple(int(code[i:i + 2], 16) for i in (0, 2, 4))


def painting():
    """The layers in their order at the golden hour, nothing moved: what
    TitlePicture shows at nought seconds but the sun in the windows."""
    places = json.load(open(os.path.join(pack.TITLE, "title.json"), encoding="utf-8"))
    laid = Image.new("RGBA", pack.SIZE)
    for name in pack.LAYERS:
        if name == "grass":
            for who in ("cat", "courier"):
                sheet = pack.layer(who)
                wide = sheet.width // places["frames"][who]
                foot = places[who]
                laid.alpha_composite(sheet.crop((0, 0, wide, sheet.height)), (foot[0] - wide // 2, foot[1] - sheet.height + 1))
        laid.alpha_composite(pack.layer(name).crop((0, 0) + pack.SIZE))
    return laid.convert("RGB"), [lamp for lamp in places["lamps"] if lamp[2] == "w"]


def logo(canvas):
    """PIXELHEIM as TitleScreen._logo cuts it: a block of letters stepping
    back into dark bronze, a rim of near-black under it, the gold face with
    its first thirty rows lighter. One of the font's pixels is eight of the
    canvas."""
    pen = ImageDraw.Draw(canvas)
    font = ImageFont.truetype(FONT, 8)

    def cell(index, x, y, drop, color, rows=8):
        left, top = 336 + index * 68 + x * 8, 84 + drop + y * 8
        pen.rectangle((left, top, left + 7, top + rows - 1), fill=color)
    for index, char in enumerate("PIXELHEIM"):
        mask = Image.new("L", (8, 8), 0)
        ImageDraw.Draw(mask).text((0, 0), char, font=font, fill=255)
        lit = [(x, y) for x in range(8) for y in range(8) if mask.getpixel((x, y)) > 127]
        for at in RIM[char].split():
            cell(index, int(at[0]), int(at[1]), 8, "#140a03")
        for drop, color in ((8, "#4a2408"), (6, "#4a2408"), (4, "#8a4f14"), (2, "#8a4f14"), (0, "#f2c14e")):
            for x, y in lit:
                cell(index, x, y, drop, color)
        for x, y in lit:
            if y < 4:
                cell(index, x, y, 0, "#ffe08f", min(8, 30 - y * 8))


def scene():
    """The loading picture, the painting round it, and what the page needs to
    bring them alive."""
    laid, windows = painting()
    panes = []
    for x, y, _, _ in windows:
        left, top = AT[0] + x * PX, AT[1] + y * PX
        if 0 <= left < VIEW[0] and 0 <= top < VIEW[1]:
            panes.append([left, top] + ["#%02x%02x%02x" % laid.getpixel((x, y + down)) for down in (0, 1)])
        for down in (0, 1):
            laid.putpixel((x, y + down), rgb(SUN[down]))
    whole = laid.resize((laid.width * PX, laid.height * PX), Image.NEAREST)
    picture = whole.crop((-AT[0], -AT[1], VIEW[0] - AT[0], VIEW[1] - AT[1]))
    logo(picture)
    # Nothing under the frame but the page's own night (#status-stage).
    laid.paste(rgb("1c120a"), (-(AT[0] // PX), -AT[1] // PX, (VIEW[0] - AT[0]) // PX, (VIEW[1] - AT[1]) // PX))
    return picture, laid, {"panes": panes, "words": WORDS}


def packed(picture):
    """A PNG of it. A hundred and seventy colours and the name's: a palette
    holds them all."""
    small = picture.quantize(256, dither=Image.Dither.NONE)
    assert small.convert("RGB").tobytes() == picture.tobytes(), "more colours than a palette holds"
    out = io.BytesIO()
    small.save(out, "PNG", optimize=True)
    return out.getvalue()


def carried(png):
    return "url(data:image/png;base64,%s)" % base64.b64encode(png).decode()


def piece(name):
    with open(os.path.join(DESK, name + ".png"), "rb") as png:
        return carried(png.read())


def written(shell, mark, text):
    """The shell with `text` between its `mark`ed comment and the next end."""
    begin, end = "/* splash.py: %s */\n" % mark, "/* splash.py: end */"
    head, rest = shell.split(begin, 1)
    return head + begin + text + "\n" + end + rest.split(end, 1)[1]


def main():
    picture, beyond, live = scene()
    stale = []
    for path, wanted in ((PNG, picture), (ROUND, beyond)):
        # The pixels, not the bytes: another zlib packs the same picture
        # another way.
        if not os.path.exists(path) or Image.open(path).convert("RGB").tobytes() != wanted.tobytes():
            stale.append(os.path.relpath(path, ROOT))
            if "--check" not in sys.argv:
                with open(path, "wb") as png:
                    png.write(packed(wanted))
    with open(SHELL, encoding="utf-8") as page:
        shell = page.read()
    with open(ROUND, "rb") as png:
        round_it = carried(png.read())
    wanted = written(shell, "the painting round the frame, the desk's label and ribbon", ":root {\n\t--round: %s;\n\t--label: %s;\n\t--ribbon: %s;\n}" % (round_it, piece("button"), piece("button_chosen")))
    wanted = written(wanted, "the windows and the words", "const SCENE = " + json.dumps(live, separators=(",", ":")) + ";")
    if wanted != shell:
        stale.append(os.path.relpath(SHELL, ROOT))
    if "--check" in sys.argv:
        if stale:
            print("stale: %s (run python3 godot/tools/splash.py)" % ", ".join(stale))
        return len(stale)
    with open(SHELL, "w", encoding="utf-8") as page:
        page.write(wanted)
    print("written: %s; %d windows, shell.html %d bytes" % (", ".join(stale) or "nothing new", len(live["panes"]), len(wanted.encode())))
    return 0


if __name__ == "__main__":
    sys.exit(main())

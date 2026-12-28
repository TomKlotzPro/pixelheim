#!/usr/bin/env python3
# The loading picture (PIX-296): the title's painting at its first second,
# laid together from the layers the game draws it with (assets/title/, see
# tools/title/pack.py), PIXELHEIM (tools/title/name.py) over it to the pixel
# where TitleScreen hangs it. So the desktop app's boot splash, the web page while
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

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "title"))
import pack  # noqa: E402

ROOT = os.path.join(HERE, "..")
PNG = os.path.join(ROOT, "assets", "splash.png")
ROUND = os.path.join(HERE, "title", "round.png")
SHELL = os.path.join(ROOT, "web", "shell.html")
DESK = os.path.join(ROOT, "assets", "ui", "desk")
VIEW = (1280, 720)
# The painting's pixels on the canvas, and its corner there (TitlePicture._fit).
PX = 3
AT = ((VIEW[0] - pack.SIZE[0] * PX) // 2, (VIEW[1] - pack.SIZE[1] * PX) // 2)
# The sun in a window's glass, the pixel and the one under it (TitlePicture.SUN).
SUN = ("fff6cf", "ffd98a")
# Where the name hangs (TitleScreen.LOGO_AT), on the painting's own pixels.
NAME_AT = (274, 24)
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
        "making": "Now its colours are mixed for this computer. The first time takes longest.",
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
        "making": "Le jeu m\u00eale ses couleurs pour cet ordinateur. La premi\u00e8re fois est la plus longue.",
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
    """PIXELHEIM as TitleScreen.lettering lays it: its block, then its gold."""
    sheet = Image.open(os.path.join(pack.TITLE, "name.png")).convert("RGBA")
    high = sheet.height // 4
    for row in (0, 1):
        word = sheet.crop((0, row * high, sheet.width, (row + 1) * high)).resize((sheet.width * PX, high * PX), Image.NEAREST)
        canvas.paste(word, NAME_AT, word)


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

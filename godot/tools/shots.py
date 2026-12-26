"""Several of the game's pictures at once, and one sheet of them all: a line a picture, its name, a bar, the harness's words.

    python3 tools/shots.py /tmp/out <<'END'
    town|--map town --at 12,20
    town_night|--map town --at 12,20 night
    pack|--map town inventory --lang en
    END

Each is OUT/<name>.png by shot.sh, unseen and unheard, 1280x720 and in French unless its line says otherwise; the sheet is
OUT/sheet.png. What a run said is beside it, OUT/<name>.txt. P=3 takes three at a time (5), WEB=1 draws them with the browser's renderer. The sheet needs Pillow.
"""
import concurrent.futures
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ACROSS, WIDE = 3, 640


def lines(text):
    """[name, words] of each picture asked for."""
    out = [[part.strip() for part in line.split("|", 1)] for line in text.splitlines() if line.strip() and not line.lstrip().startswith("#")]
    wrong = [line for line in out if len(line) != 2 or not line[0]]
    if wrong or len({line[0] for line in out}) != len(out):
        raise SystemExit("a line is name|words, each name its own: %s" % (wrong or [line[0] for line in out]))
    return out


def take(folder, name, words):
    shot = os.path.join(folder, name + ".png")
    if os.path.exists(shot):
        os.remove(shot)
    words = words if "--lang" in words else words + " --lang fr"
    said = subprocess.run(["bash", os.path.join(HERE, "shot.sh"), "--res", "1280x720", *words.split(), "--shot", shot],
                          stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True).stdout
    with open(os.path.join(folder, name + ".txt"), "w", encoding="utf-8") as out:
        out.write(said)
    broke = [line for line in said.splitlines() if "SCRIPT ERROR" in line or "SHADER ERROR" in line or "Parse Error" in line]
    print("%-28s %s" % (name, "no picture: " + (said.strip().splitlines() or ["it said nothing"])[-1] if not os.path.exists(shot) else broke[0] if broke else "ok"), flush=True)
    return os.path.exists(shot) and not broke


def sheet(folder, names):
    from PIL import Image, ImageDraw  # only here: the pictures need it no more than the tests do
    tall = WIDE * 720 // 1280
    whole = Image.new("RGB", (ACROSS * WIDE, -(-len(names) // ACROSS) * (tall + 16)))
    for i, name in enumerate(names):
        x, y = i % ACROSS * WIDE, i // ACROSS * (tall + 16)
        with Image.open(os.path.join(folder, name + ".png")) as picture:
            whole.paste(picture.convert("RGB").resize((WIDE, tall), Image.LANCZOS), (x, y + 16))
        ImageDraw.Draw(whole).text((x + 4, y + 2), name, fill="white")
    whole.save(os.path.join(folder, "sheet.png"))
    print(os.path.join(folder, "sheet.png"))


def main():
    folder = os.path.abspath(sys.argv[1])
    os.makedirs(folder, exist_ok=True)
    asked = lines(sys.stdin.read())
    with concurrent.futures.ThreadPoolExecutor(int(os.environ.get("P", 5))) as several:
        went = list(several.map(lambda one: take(folder, *one), asked))
    there = [name for name, _ in asked if os.path.exists(os.path.join(folder, name + ".png"))]
    if there:
        sheet(folder, there)
    sys.exit(0 if all(went) else 1)


if __name__ == "__main__":
    main()

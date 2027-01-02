#!/usr/bin/env python3
"""The guide an agent reads before it edits (.claude/skills/pixelheim-godot/),
held short and true: each page under its cap of words, no line longer than
LINE words, and nothing in backticks that the code no longer has.

    python3 godot/tools/guide.py            # every page: words, cap, what's wrong
    python3 godot/tools/guide.py ui.md      # that page

A page at its cap: take out what the code says by itself before adding.
"""

import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent.parent
PAGES = REPO / ".claude/skills/pixelheim-godot"
CAPS = {
    "SKILL.md": 1720, "art.md": 3640, "land.md": 2780, "ui.md": 4500, "world.md": 4500, "story.md": 2500, "verify.md": 2300,
    "perf.md": 2500, "realm.md": 1100, "pets.md": 1000, "skills.md": 700, "saves.md": 1100, "playtest.md": 1300, "hand.md": 900, "release.md": 800, "town.md": 1060,
    "chapters.md": 900, "year.md": 500, "homes.md": 520, "tales.md": 800, "sea.md": 940, "rise.md": 710, "deeds.md": 500, "trades.md": 1180, "endings.md": 950,
}
LINE = 70
# Where a name may live, and what is read there.
HOMES = ("godot/scripts", "godot/shaders", "godot/scenes", "godot/tools", "godot/test", "godot/assets/data", "godot/assets/ui",
         "godot/web", "godot/locale", "scripts", ".github", ".claude/workflows", ".claude/mods")
READ = {".gd", ".gdshader", ".gdshaderinc", ".py", ".sh", ".json", ".jsonl", ".txt", ".yml", ".tscn", ".cfg", ".html", ".js", ".pot"}
# Words in backticks that aren't ours: git's, the engine's, a placeholder's.
OUTSIDE = {
    "Authored", "Codename", "chore", "slug", "topic", "userfs", "caffeinate", "tomklotz", "godot", "GODOT",
    "getAudioBuffer", "is_action_just_pressed", "origin", "main", "x_lit",
}


def names():
    """Every word the code, its data and its file names hold."""
    said = set()
    for home in HOMES:
        for path in (REPO / home).rglob("*"):
            said.update(re.findall(r"\w+", path.name))
            if path.suffix in READ and path.is_file():
                said.update(re.findall(r"\w+", path.read_text(encoding="utf-8", errors="ignore")))
    for path in (REPO / "godot/assets").rglob("*"):
        said.update(re.findall(r"\w+", path.relative_to(REPO).as_posix()))
    for single in ("godot/project.godot", "godot/export_presets.cfg", "godot/.gutconfig.json", ".gitattributes"):
        said.update(re.findall(r"\w+", (REPO / single).read_text(encoding="utf-8")))
    return said


def wrong(page, known):
    """What is wrong with a page, a sentence each."""
    text = page.read_text(encoding="utf-8")
    out = []
    words = len(text.split())
    if words > CAPS.get(page.name, 0):
        out.append(f"{words} words, over its {CAPS.get(page.name, 0)}")
    for number, line in enumerate(text.split("\n"), 1):
        if len(line.split()) > LINE and not line.startswith(("description:", "|")):
            out.append(f"line {number}: {len(line.split())} words, over {LINE}: {line[:60]}...")
        gone = [name for span in re.findall(r"`([^`]+)`", line) for name in re.findall(r"(?<![#\w])[A-Za-z_]\w{3,}", span)
                if name not in known and name not in OUTSIDE and not name.endswith("_")]
        if gone:
            out.append(f"line {number}: no longer in the code: {', '.join(dict.fromkeys(gone))}")
    return out


def main(argv):
    known = names()
    bad = 0
    for page in sorted(PAGES.glob("*.md")):
        if argv and page.name not in argv:
            continue
        told = wrong(page, known)
        bad += len(told)
        print(f"{page.name}: {len(page.read_text(encoding='utf-8').split())} words of {CAPS.get(page.name, 0)}", *told, sep="\n  ")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

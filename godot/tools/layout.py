#!/usr/bin/env python3
"""What each script and tool is, in its own words: its path, its length and
the first sentence of its doc (a script's first `##` paragraph, a tool's
docstring or its first comment).

    python3 godot/tools/layout.py                  # every one
    python3 godot/tools/layout.py lamp night       # those whose line has both words

It is asked, never written down: kept in the README, the list was edited 98
times in four weeks (PIX-358).
"""

import re
import sys
from pathlib import Path

GODOT = Path(__file__).resolve().parent.parent


def doc_paragraph(lines):
    """The first `##` doc paragraph of a script's lines, joined: its `##`
    lines up to an empty `##` line or the first line that isn't doc."""
    words = []
    for line in lines:
        text = line.rstrip("\n")
        if not text.startswith("##") or text.startswith("## areas:"):
            if words:
                break
            continue
        text = text[2:].strip()
        if not text:
            if words:
                break
            continue
        words.append(text)
    return " ".join(words)


# A sentence longer than this is cut at its first clause (": ", "; " or
# " - ") past CLAUSE characters: a line of the list, not the whole doc.
LONG = 160
CLAUSE = 40


def first_sentence(paragraph):
    """Up to the first full stop outside brackets, quotes and code: "The
    map's pages (PIX-266: "it grew."). Then..." keeps its brackets whole.
    A long one stops at its first clause."""
    depth = 0
    quoted = {'"': False, "`": False}
    clause = None
    for i, char in enumerate(paragraph):
        if char in quoted:
            quoted[char] = not quoted[char]
        elif char in "([":
            depth += 1
        elif char in ")]":
            depth = max(0, depth - 1)
        elif depth == 0 and not any(quoted.values()):
            rest = paragraph[i : i + 3]
            if char == "." and (i + 1 == len(paragraph) or paragraph[i + 1] == " "):
                sentence = paragraph[: i + 1]
                break
            if clause is None and i >= CLAUSE and (rest[:2] in (": ", "; ") or rest == " - "):
                clause = i
    else:
        sentence = paragraph
    if len(sentence) > LONG and clause is not None:
        return paragraph[:clause]
    return sentence


def tool_paragraph(text):
    """A tool's first paragraph: its docstring's, or its head comment's."""
    text = re.sub(r"\A#!.*\n", "", text)
    found = re.match(r'\s*(?:"""|\'\'\')(.*?)(?:"""|\'\'\'|\n\s*\n)', text, re.S)
    if found:
        return " ".join(found.group(1).split())
    said = []
    for line in text.split("\n"):
        if not line.startswith("#") or line.strip() == "#":
            break
        said.append(line.lstrip("# ").strip())
    return " ".join(said)


def lines():
    out = []
    for path in sorted((GODOT / "scripts").rglob("*.gd")):
        text = path.read_text(encoding="utf-8")
        out.append(_line(path, text, doc_paragraph(text.split("\n"))))
    for path in sorted(p for p in (GODOT / "tools").rglob("*") if p.suffix in (".py", ".sh", ".gd")):
        text = path.read_text(encoding="utf-8")
        if path.suffix == ".gd":
            out.append(_line(path, text, doc_paragraph(text.split("\n"))))
        else:
            out.append(_line(path, text, tool_paragraph(text)))
    return out


def _line(path, text, paragraph):
    return f"{path.relative_to(GODOT).as_posix()} ({text.count(chr(10))}): {first_sentence(paragraph) or '(no doc yet)'}"


def main(argv):
    wanted = [word.lower() for word in argv]
    print("\n".join(line for line in lines() if all(word in line.lower() for word in wanted)))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

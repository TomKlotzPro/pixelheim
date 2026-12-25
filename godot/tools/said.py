#!/usr/bin/env python3
"""Which flows and unit tests still expect a line the branch has changed.

A line is its own key, so whatever expects the old words goes red minutes
later, on CI: v0.479's « A BUTTON? » became « A button? », one flow still
asked for the capitals, and the release waited for another round. This names
them in a second (check.sh quick runs it):

    python3 godot/tools/said.py [BASE]      # what changed since BASE (origin/main)

A gone line is one that BASE's catalogue or any commit's since had, and this
one's has not. Named is a flow's pattern that a gone line matches and none
said now does, and a text in a test that holds a piece of a gone line.
"""
import glob
import json
import os
import re
import subprocess
import sys

TOOLS = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TOOLS)
import flows  # noqa: E402

GODOT = os.path.dirname(TOOLS)
PO = os.path.join(GODOT, "locale", "fr.po")
# What a line takes in as it is said: {beast}, %s.
SLOT = re.compile(r"\{\w+\}|%[sd%]")
# A shorter piece of a line is in half the others too.
LEAST = 10


def lines(po):
    """Every line of a catalogue, in English and French."""
    return {json.loads(text) for text in re.findall(r'^msg(?:id|str) (".+")$', po, re.M)} - {""}


def pieces(gone, now):
    """The gone lines' pieces between their slots that no line says now."""
    said = "\n".join(now)
    cut = {piece.strip() for line in gone for piece in SLOT.split(line)}
    return {piece for piece in cut if len(piece) >= LEAST and piece not in said}


def flow_waits(expect, gone, now):
    """The gone line a flow's expectation was written for, or ""."""
    for _field, text in flows.fields(expect):
        # A place's name, a number: no line's words.
        if " " not in text:
            continue
        pattern = re.compile(text)
        for line in gone:
            if pattern.fullmatch(line) and not any(pattern.fullmatch(other) for other in now):
                return line
    return ""


def test_waits(row, cut):
    """The gone piece a test's row of code asks for, or ""."""
    if re.search(r"^\s*#|assert_false|assert_not|assert_does_not", row):
        return ""
    return next((piece for piece in cut if piece in row.replace('\\"', '"')), "")


def git(*args):
    return subprocess.run(["git", *args], cwd=GODOT, capture_output=True, text=True, check=True).stdout


def main(base):
    now = lines(open(PO, encoding="utf-8").read())
    commits = git("log", "--format=%H", base + "..HEAD", "--", PO).split()
    gone = set().union(*(lines(git("show", commit + ":godot/locale/fr.po")) for commit in [base] + commits)) - now
    cut = pieces(gone, now)
    found = [("the flow " + name, flow_waits(expect, gone, now)) for name, _args, expect, _tags in flows.read_flows()]
    for path in sorted(glob.glob(os.path.join(GODOT, "test", "**", "*.gd"), recursive=True)):
        for number, row in enumerate(open(path, encoding="utf-8"), 1):
            found.append(("%s:%d" % (os.path.relpath(path, GODOT), number), test_waits(row, cut)))
    found = [(where, line) for where, line in found if line]
    for where, line in found:
        print("%s still expects « %s »" % (where, line[:100]))
    print("%d lines changed, %d still expected" % (len(gone), len(found)))
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else "origin/main"))

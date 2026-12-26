"""lost_names.py: what a script asks of one of the game's own classes that the class doesn't have: a function renamed or
moved, a field gone. In play it is an error on the day its line runs; Godot warns of it, but only under its debugger.

    python3 tools/lost_names.py      from godot/, once imported (5 seconds)

A test's stand-ins give a class names of their own, so the tests are read only for what doesn't compile."""
import glob
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
WARNED = re.compile(r'The (?:property|method) "([^"]+)" is not present on the inferred type "([^"]+)"')
AT = re.compile(r"\((res://\S+?)\)")


def classes(root):
    """The game's own class names."""
    named = (re.search(r"^class_name (\w+)", open(path, encoding="utf-8").read(), re.M) for path in glob.glob(root + "/scripts/**/*.gd", recursive=True))
    return {found.group(1) for found in named if found}


def lost(said, own):
    """What Godot warned of, of the game's classes in its scripts and tools, a line each, then what doesn't compile."""
    lines, out = said.split("\n"), []
    for line, after in zip(lines, lines[1:]):
        warned, at = WARNED.search(line), AT.search(after)
        if warned and at and warned.group(2) in own and not at.group(1).startswith("res://test/"):
            out.append("%s: %s has no %s" % (at.group(1), warned.group(2), warned.group(1)))
    broken = re.search(r"^BROKEN: (.*)$", said, re.M)
    if broken is None:
        out.append("Godot stopped before it had read every script")
    elif broken.group(1):
        out += [path + ": doesn't compile" for path in broken.group(1).split(", ")]
    return sorted(set(out))


def main():
    # Its debugger stops at an error and waits to be told: an empty stdin sends it on.
    run = subprocess.run(["godot", "--headless", "-d", "--audio-driver", "Dummy", "--path", HERE, "-s", "tools/lost_names.gd"],
                         stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, encoding="utf-8", errors="replace", timeout=300)
    found = lost(run.stdout, classes(HERE))
    print("\n".join(found) or "every name asked of the game's classes is there")
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main())

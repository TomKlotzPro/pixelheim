"""No function, constant, variable or signal of the game's scripts that nothing uses: neither a script, nor a scene, nor a
test. What the harness calls by a name built from a word (`step_`, `field_`) has that word in its lists.

    python3 -m unittest discover -s godot/tools -p 'test_*.py'
"""
import collections
import re
import unittest
from pathlib import Path

GODOT = Path(__file__).resolve().parent.parent
# What the engine itself calls.
ENGINE = {
    "_ready", "_process", "_physics_process", "_draw", "_input", "_unhandled_input", "_init", "_notification", "_gui_input",
    "_enter_tree", "_exit_tree", "_get_minimum_size", "_has_point", "_to_string", "_initialize", "_finalize",
    "_unhandled_key_input", "_make_custom_tooltip",
}


def code(text):
    return re.sub(r"(?m)^\s*#.*$", "", text)


def dead():
    used, declared = collections.Counter(), []
    lists = set()
    for home in ("scripts", "scenes", "test", "tools"):
        for path in sorted((GODOT / home).rglob("*")):
            if path.suffix not in (".gd", ".tscn", ".txt") or "fixtures" in path.parts:
                continue
            text = path.read_text(encoding="utf-8")
            if path.suffix == ".txt":
                lists.update(re.findall(r"\w+", text))
                continue
            text = code(text)
            used.update(re.findall(r"[A-Za-z_]\w*", text))
            if home == "scripts":
                declared += [(path.relative_to(GODOT).as_posix(), name) for name in re.findall(r"(?m)^\s*(?:static )?(?:func|const|var|signal)\s+(\w+)", text)]
    used.update(re.findall(r"[A-Za-z_]\w*", (GODOT / "project.godot").read_text(encoding="utf-8")))
    said = lambda name: re.sub(r"^(step|field)_", "", name) in lists if re.match(r"(step|field)_", name) else False
    return [f"{path}: {name}" for path, name in declared if name not in ENGINE and used[name] < 2 and not said(name)]


class DeadNamesTest(unittest.TestCase):
    def test_every_name_is_used(self):
        self.assertEqual(dead(), [])


if __name__ == "__main__":
    unittest.main()

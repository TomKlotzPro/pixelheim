"""Tests for monkey.py: every start is flags the harness knows, and what a run
said is told apart by its cause, a run that never reported included.

    python3 -m unittest discover -s godot/tools -p 'test_*.py'
"""
import os
import sys
import unittest

TOOLS = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TOOLS)
import monkey  # noqa: E402

SAID = """MONKEY error :: Invalid call (bag.gd:12 _sell) :: bag.gd:12 _sell :: at 3.0 s, town(1, 2), open nothing, pressed e :: --monkey 1:60
screenshot saved; map=town monkey=1 found
"""


class Monkeys(unittest.TestCase):
    def test_every_start_gives_flags_the_harness_has(self):
        known = set()
        for folder, _, files in os.walk(os.path.join(monkey.GODOT, "scripts")):
            for name in files:
                if name == "harness_flags.txt":
                    with open(os.path.join(folder, name), encoding="utf-8") as table:
                        known |= {line.split(" ")[0] for line in table if "|" in line}
        for start in monkey.STARTS:
            unknown = [word for word in monkey.words(start, "", 1, 60) if word.startswith("--") and word not in known]
            self.assertEqual(unknown, [], start)

    def test_a_cause_is_its_kind_and_where_it_comes_from(self):
        causes = monkey.found(SAID, 0)
        self.assertEqual([cause for cause, _ in causes], ["error: Invalid call (bag.gd:12 _sell)"])

    def test_a_run_that_never_reported_is_a_find(self):
        self.assertEqual(monkey.found("handle_crash: signal 11", -11)[0][0], "it stopped")
        self.assertEqual(monkey.found("", "never")[0][0], "it hangs")
        self.assertEqual(monkey.found("screenshot saved; map=town", 0), [])


if __name__ == "__main__":
    unittest.main()

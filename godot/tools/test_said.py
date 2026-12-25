"""Tests for said.py: a flow or a unit test left expecting a line that has
changed is named, and nothing else is.

    python3 -m unittest discover -s godot/tools -p 'test_*.py'
"""
import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import said  # noqa: E402

GONE = {"A BUTTON? In a quarry?", "Word is {beast} got its gold back. Somebody GAVE it back!"}
NOW = {"A button? In a quarry?", "Word is {beast} has its gold again.", "Bring {beast} home before dark."}


class SaidTest(unittest.TestCase):
    def test_a_flow_that_waits_for_the_old_words(self):
        self.assertEqual(said.flow_waits(r"map=town said=A BUTTON\?.*", GONE, NOW), "A BUTTON? In a quarry?")
        self.assertEqual(said.flow_waits(r"map=town said=A button\?.*", GONE, NOW), "")
        self.assertEqual(said.flow_waits(r"said=.* cell=\(4, 2\)", GONE, NOW), "", "it matches a line said now")

    def test_a_test_that_holds_a_piece_of_a_gone_line(self):
        cut = said.pieces(GONE, NOW)
        self.assertIn("got its gold back", said.test_waits('\tassert_has(words, "Word is Mossback got its gold back. Somebody GAVE it back!")', cut))
        self.assertEqual(said.test_waits('## Somebody GAVE it back: got its gold back. Somebody GAVE it back!', cut), "", "a comment")
        self.assertEqual(said.test_waits('\tassert_does_not_have(words, "Word is Mossback got its gold back. Somebody GAVE it back!")', cut), "")
        self.assertEqual(said.test_waits('\tassert_has(words, "Bring Mossback home before dark.")', cut), "")


if __name__ == "__main__":
    unittest.main()

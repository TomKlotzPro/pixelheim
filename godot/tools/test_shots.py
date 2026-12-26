"""The list shots.py reads: a line a picture.

    python3 -m unittest discover -s godot/tools -p 'test_*.py'
"""
import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import shots  # noqa: E402


class LinesTest(unittest.TestCase):
    def test_a_name_and_its_words(self):
        self.assertEqual(shots.lines("town|--map town\n\n# a note\n night | --map town night \n"), [["town", "--map town"], ["night", "--map town night"]])

    def test_what_is_no_picture_is_refused(self):
        for text in ("town", "|--map town", "a|x\na|y"):
            with self.assertRaises(SystemExit, msg=text):
                shots.lines(text)


if __name__ == "__main__":
    unittest.main()

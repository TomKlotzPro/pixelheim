"""Every data file is in the one form data_form.py writes, and the form keeps what it is given.

    python3 -m unittest discover -s godot/tools -p 'test_*.py'
"""
import json
import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import data_form  # noqa: E402


class DataFormTest(unittest.TestCase):
    def test_every_file_is_in_the_form(self):
        off = [os.path.basename(path) for path in data_form.files() if len(set(data_form.formed(path))) > 1]
        self.assertEqual(off, [], "python3 godot/tools/data_form.py")

    def test_nothing_is_lost_and_no_line_that_can_break_is_too_long(self):
        value = {"é": ["x" * 90, {"a": [1, 2.5, None, True], "b": "y" * 90}], "empty": [], "none": {}}
        said = data_form.form(value)
        self.assertEqual(json.loads(said), value)
        self.assertLess(max(map(len, said.splitlines())), data_form.WIDE)


if __name__ == "__main__":
    unittest.main()

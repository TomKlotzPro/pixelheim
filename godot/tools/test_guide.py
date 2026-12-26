"""The guide stays short and true (guide.py).

    python3 -m unittest discover -s godot/tools -p 'test_*.py'
"""
import tempfile
import unittest
from pathlib import Path

import guide


class GuideTest(unittest.TestCase):
    def test_every_page_is_short_and_names_what_exists(self):
        known = guide.names()
        self.assertEqual({page.name: told for page in guide.PAGES.glob("*.md") if (told := guide.wrong(page, known))}, {})

    def test_a_long_line_a_lost_name_and_a_page_with_no_cap_are_told(self):
        with tempfile.TemporaryDirectory() as folder:
            page = Path(folder) / "new.md"
            page.write_text("Ask `Lamps.now` or `gone_since`.\n" + "word " * 71, encoding="utf-8")
            told = guide.wrong(page, {"Lamps"})
        self.assertEqual(len(told), 3, told)


if __name__ == "__main__":
    unittest.main()

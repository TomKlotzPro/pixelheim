"""web_shaders.py keeps each shader's source to the letter, but for the one
line that differs by machine, which the page (web/shell.html) puts back.

    python3 -m unittest discover -s godot/tools -p 'test_*.py'
"""
import os
import unittest

import web_shaders

SHELL = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "web", "shell.html")


class WebShadersTest(unittest.TestCase):
    def test_the_sources_come_back_to_the_letter(self):
        shared = "#version 300 es\n#define MAX_LIGHTS 64\n\n#define MAX_LIGHTS_PER_ITEM uint(16)\n\nvoid main() {\n}\n"
        programs = [{"v": shared, "f": shared + "\n\n\nfloat a;\n"}, {"v": shared, "f": "#define LIT\n" + shared}]
        kept = web_shaders.packed(programs)
        back = [["\n\n".join(kept["pieces"][at] for at in cut).replace(web_shaders.YOURS, "#define MAX_LIGHTS 64") for cut in one] for one in kept["programs"]]
        self.assertEqual(back, [[one["v"], one["f"]] for one in programs])
        self.assertEqual(len(kept["pieces"]), len(set(kept["pieces"])), "each piece once")

    def test_the_page_puts_back_the_line_that_was_taken(self):
        with open(SHELL, encoding="utf-8") as shell:
            page = shell.read()
        self.assertIn("replace('%s', lights)" % web_shaders.YOURS, page)
        self.assertIn("fetch('shaders.json')", page)
        self.assertIn("platform === 'macOS'", page, "on Windows they are made twice, and at every launch")


if __name__ == "__main__":
    unittest.main()

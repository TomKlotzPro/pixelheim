"""The loading screen's live points (PIX-517), as tools/splash.py wrote them
into web/shell.html: the windows the sun finds as the game arrives, and the
page's words in both languages, each letter in the page's type, the French in
the house style; and the page itself small. Read off the shell, so they run
without Pillow; with it, the shell and the picture are checked against
splash.py too.

    python3 -m unittest discover -s godot/tools -p 'test_*.py'
"""
import importlib.util
import json
import os
import re
import subprocess
import sys
import unittest

TOOLS = os.path.dirname(os.path.abspath(__file__))
SHELL = os.path.join(TOOLS, "..", "web", "shell.html")
PICTURE = os.path.join(TOOLS, "..", "assets", "splash.png")
W, H = 1280, 720


def scene():
    with open(SHELL, encoding="utf-8") as shell:
        page = shell.read()
    return json.loads(re.search(r"^const SCENE = (\{.*\});$", page, re.M).group(1))


def lines(words):
    return words["tips"] + [words[key] for key in sorted(words) if key != "tips"]


class SplashTest(unittest.TestCase):
    def setUp(self):
        self.scene = scene()

    def test_the_windows_catch_the_sun_in_the_picture(self):
        panes = self.scene["panes"]
        self.assertGreater(len(panes), 12, "enough of them to tell how far it has got")
        self.assertEqual(len({(x, y) for x, y, _, _ in panes}), len(panes), "each once")
        for x, y, *glass in panes:
            self.assertTrue(0 <= x <= W - 3 and 0 <= y <= H - 6)
            for ink in glass:
                self.assertRegex(ink, r"^#[0-9a-f]{6}$")

    def test_both_languages_say_the_same_things(self):
        english, french = self.scene["words"]["en"], self.scene["words"]["fr"]
        self.assertEqual(sorted(english), sorted(french))
        self.assertEqual(len(english["tips"]), len(french["tips"]))
        self.assertGreaterEqual(len(english["tips"]), 6, "enough lines for a minute's wait")
        for words in (english, french):
            self.assertEqual(len(set(lines(words))), len(lines(words)), "no line twice")
            for line in lines(words):
                self.assertTrue(line.strip() == line and line != "")

    def test_the_pages_type_has_every_letter(self):
        # The shell's own cut of Alegreya: Latin-1, and these.
        for words in self.scene["words"].values():
            for line in lines(words):
                for letter in line:
                    self.assertTrue(0x20 <= ord(letter) <= 0x7e or 0xa0 <= ord(letter) <= 0xff or letter in "\u0152\u0153\u2013\u2014\u2019\u2026\u202f", "%r in: %s" % (letter, line))
                # A label as wide as the canvas at the most, at 20 px a letter.
                self.assertLess(len(line), 90, line)

    def test_the_french_is_in_the_house_style(self):
        for line in lines(self.scene["words"]["fr"]):
            self.assertIsNone(re.search(r"[  ](?=[:;!?])|(?<=[^\s ])[:;!?]", line), "U+202F before : ; ! ? in: %s" % line)
            self.assertNotIn("’", line, "straight apostrophes")

    def test_the_page_is_small(self):
        # The loading screen is the page and its picture: under 200 KB.
        self.assertLess(os.path.getsize(SHELL) + os.path.getsize(PICTURE), 200 * 1024)

    @unittest.skipUnless(importlib.util.find_spec("PIL"), "needs Pillow")
    def test_the_shell_and_the_picture_are_splash_pys(self):
        done = subprocess.run([sys.executable, os.path.join(TOOLS, "splash.py"), "--check"], capture_output=True, text=True)
        self.assertEqual(done.returncode, 0, done.stdout + done.stderr)


if __name__ == "__main__":
    unittest.main()

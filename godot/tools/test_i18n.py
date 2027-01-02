"""Tests for i18n.py's catalogue references (PIX-273): a `#:` reference names
the file a string was found in, never its line, so editing a script changes
the catalogue only when one of its strings changes. With lines, every edit
moved the references below it, and two branches that touched one script
conflicted in messages.pot and fr.po with no string changed.

    python3 -m unittest discover -s godot/tools -p 'test_*.py'
"""
import json
import os
import re
import shutil
import sys
import tempfile
import unittest

TOOLS = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TOOLS)
import i18n  # noqa: E402

LOCALE = os.path.join(os.path.dirname(TOOLS), "locale")


class ReferenceTest(unittest.TestCase):
    def test_a_reference_is_a_file(self):
        strings = i18n.gather()
        self.assertGreater(len(strings), 1000)
        for where in set(strings.values()):
            self.assertRegex(where, r"^[\w./-]+\.(gd|json|py)$", "a file, no line")

    def test_the_catalogues_carry_no_line(self):
        for name in ("messages.pot", "fr.po"):
            self.assertEqual(i18n.line_references(os.path.join(LOCALE, name)), [], name)

    def test_editing_a_script_leaves_the_catalogue_alone(self):
        # A copy of what i18n.py reads, a script edited without touching its
        # strings: lines added above them and a word in a comment.
        with tempfile.TemporaryDirectory() as root:
            for folder in ("scripts", os.path.join("assets", "data")):
                shutil.copytree(os.path.join(i18n.ROOT, folder), os.path.join(root, folder))
            os.makedirs(os.path.join(root, "assets", "maps"))
            for name in i18n.MAPS_DATA:
                shutil.copy(os.path.join(i18n.ROOT, "assets", "maps", name + ".json"), os.path.join(root, "assets", "maps"))
            saved = i18n.ROOT
            try:
                i18n.ROOT = root
                before = i18n.pot(i18n.gather())
                path = os.path.join(root, "scripts", "world_things.gd")
                with open(path, encoding="utf-8") as file:
                    source = file.read()
                with open(path, "w", encoding="utf-8") as file:
                    file.write("\n\n## An edit that adds no string.\nvar _unused := 0\n" + source)
                self.assertEqual(i18n.pot(i18n.gather()), before)
            finally:
                i18n.ROOT = saved


class SentenceTest(unittest.TestCase):
    """A key of text.gd's NOT_WORDS that holds a sentence, or a file with words
    that DATA doesn't name, is English on the screen in every language, and
    nothing says so. Notes of music aside, and the streets' names (for whoever
    lays them)."""

    def test_every_sentence_of_the_data_is_in_the_catalogue(self):
        known, lost = i18n.gather(), []

        def walk(value, file, keys):
            if isinstance(value, dict):
                for key, one in value.items():
                    walk(one, file, keys + [key])
            elif isinstance(value, list):
                for one in value:
                    walk(one, file, keys)
            elif isinstance(value, str) and "about" not in keys and not value.startswith("!"):
                if re.search("[a-z] [a-z]", value) and value not in known:
                    lost.append("%s: %s: %s" % (file, "/".join(keys), value))

        data = os.path.join(i18n.ROOT, "assets", "data")
        for file in sorted(os.listdir(data)):
            if file.endswith(".json") and file not in ("audio.json", "streets.json"):
                with open(os.path.join(data, file), encoding="utf-8") as opened:
                    walk(json.load(opened), file, [])
        self.assertEqual(lost, [])


class HandedTest(unittest.TestCase):
    def test_a_line_and_its_french_in_the_house_style(self):
        self.assertEqual(i18n.handed("Well?\n  Alors ?\n\nTwo\\nlines\nDeux\\nlignes\n"), {"Well?": "Alors\u202f?", "Two\nlines": "Deux\nlignes"})

    def test_a_line_without_its_french_is_refused(self):
        with self.assertRaises(SystemExit):
            i18n.handed("Well?\nAlors ?\nAnd?")


class SetLineTest(unittest.TestCase):
    """A line's rules, written into the catalogues (PIX-478, PIX-484)."""

    def test_the_dash_holds_and_a_questions_last_word_stays_whole(self):
        nbsp, narrow, hyphen = "\u00a0", "\u202f", "\u2011"
        self.assertEqual(i18n.set_line("Inferno - the room burns"), "Inferno" + nbsp + "- the room burns")
        self.assertEqual(i18n.set_line("well-made, -5 HP"), "well-made, -5 HP", "a hyphen in a word or a number is no dash")
        self.assertEqual(i18n.set_line("Qui êtes-vous" + narrow + "?"), "Qui êtes" + hyphen + "vous" + narrow + "?")
        asked = "Peut-être, mais où est-il passé" + narrow + "?"
        self.assertEqual(i18n.set_line(asked), asked, "only the last word's hyphen")
        self.assertEqual(i18n.set_line("Là-haut, au-delà-même"), "Là" + hyphen + "haut, au-delà-même", "« là-haut » is never cut in two")
        once = i18n.set_line("Quel temps fait-il" + narrow + "? - Maren")
        self.assertEqual(i18n.set_line(once), once, "a set line stays as it is")

    def test_every_catalogue_line_is_set(self):
        self.assertEqual(i18n.unset_lines(os.path.join(LOCALE, "fr.po")), [])
        english = i18n.read_po(os.path.join(LOCALE, "en.po"))
        self.assertGreater(len(english), 100)
        for source, said in english.items():
            if source == "":
                continue  # the header
            self.assertEqual(said, i18n.set_line(source))
            self.assertNotEqual(said, source, "only the strings a rule changes")

    def test_french_says_test_de_jeu(self):
        # PIX-689: « (playtest de Tom) » in What's new; the house's word is « test de jeu ».
        french = i18n.read_po(os.path.join(LOCALE, "fr.po"))
        self.assertEqual([said for said in french.values() if "playtest" in said.lower()], [])


if __name__ == "__main__":
    unittest.main()

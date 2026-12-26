"""A map and its sketch say the same (mapgen.py)."""
import unittest

import mapgen


class MapgenTest(unittest.TestCase):
    def test_every_map_has_its_sketch_and_they_say_the_same(self):
        self.assertEqual(mapgen.names_of(mapgen.MAPS, ".json"), mapgen.names_of(mapgen.SKETCHES, ".txt"))
        for name in mapgen.names_of(mapgen.MAPS, ".json"):
            with self.subTest(name):
                same = mapgen.parse(mapgen.drawn(name), name) == mapgen.load(name)
                self.assertTrue(same, "%s and its sketch differ: tools/mapgen.py %s if the sketch is right, with --read if the map is" % (name, name))

    def test_a_sketch_read_again_keeps_its_words_and_its_characters(self):
        old = "# A hut by the sea.\nid hut\nspawn 1 1\nportal 1 1 map sea 2 3 barred vault\nkey . grass coast\nkey x wall -\nmap\nxx\nx.\n"
        doc = mapgen.parse(old, "hut")
        self.assertEqual(mapgen.sketch(doc, old), old)
        doc["tiles"][1][1] = "door"
        new = mapgen.sketch(doc, old)
        self.assertIn("key D door coast", new)
        self.assertNotIn("grass", new)
        self.assertEqual(mapgen.parse(new, "hut"), doc)

    def test_a_row_too_short_or_a_character_without_its_key_is_refused(self):
        for rows in ("..\n.", ".?"):
            with self.assertRaises(SystemExit):
                mapgen.parse("id hut\nspawn 0 0\nkey . grass -\nmap\n" + rows, "hut")


if __name__ == "__main__":
    unittest.main()

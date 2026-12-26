"""lost_names.py reads what Godot's debugger says of the scripts."""
import unittest

import lost_names

SAID = '''WARNING: The property "hp" is not present on the inferred type "Player" (but may be present on a subtype).
     at: GDScript::reload (res://scripts/hud_corner.gd:41)
WARNING: The method "bark()" is not present on the inferred type "Node" (but may be present on a subtype).
     at: GDScript::reload (res://scripts/hud_corner.gd:50)
WARNING: The property "hits" is not present on the inferred type "Player" (but may be present on a subtype).
     at: GDScript::reload (res://test/unit/test_stun.gd:177)
BROKEN: %s
'''


class LostNamesTest(unittest.TestCase):
    def test_a_name_a_class_of_ours_lacks_is_said(self):
        self.assertEqual(lost_names.lost(SAID % "", {"Player"}), ["res://scripts/hud_corner.gd:41: Player has no hp"])

    def test_a_script_that_doesnt_compile_is_said(self):
        self.assertIn("res://test/unit/test_x.gd: doesn't compile", lost_names.lost(SAID % "res://test/unit/test_x.gd", set()))

    def test_a_run_cut_short_is_no_clean_run(self):
        self.assertEqual(lost_names.lost("Godot Engine v4\n", {"Player"}), ["Godot stopped before it had read every script"])

    def test_the_games_classes_are_found(self):
        self.assertIn("Player", lost_names.classes(lost_names.HERE))


if __name__ == "__main__":
    unittest.main()

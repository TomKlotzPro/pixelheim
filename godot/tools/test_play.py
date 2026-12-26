"""Tests for play.py (PIX-423): the keys an agent types read as the
bridge's steps, `start`'s options as the game's command line, the
state's text kept short and only Chrome's WebGL noise kept out of
`errors` (PIX-435).

    python3 -m unittest discover -s godot/tools -p 'test_*.py'
"""
import contextlib
import io
import json
import os
import sys
import types
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import play  # noqa: E402


class KeysTest(unittest.TestCase):
    def test_a_hold_a_tap_and_a_wait(self):
        self.assertEqual(play.parse_keys("right:1.2, e, wait:2"), [
            {"keys": ["right"], "seconds": 1.2},
            {"keys": ["e"], "seconds": None},
            {"keys": [], "seconds": 2.0},
        ])

    def test_keys_held_together(self):
        self.assertEqual(play.parse_keys("up+left:0.5"), [{"keys": ["up", "left"], "seconds": 0.5}])

    def test_the_harness_names_read_as_godots(self):
        self.assertEqual([step["keys"] for step in play.parse_keys("esc, Esc, pgup, pgdn")],
                         [["Escape"], ["Escape"], ["PageUp"], ["PageDown"]])

    def test_a_letter_keeps_its_case_for_a_name_typed(self):
        self.assertEqual([step["keys"] for step in play.parse_keys("R,o,b")], [["R"], ["o"], ["b"]])

    def test_spaces_and_empty_parts_are_skipped(self):
        self.assertEqual(len(play.parse_keys(" e ,, esc , ")), 2)

    def test_what_cannot_be_played_is_refused(self):
        for text in ("", " , ", "right:soon", "right:-1", "wait", "up+:1", ":1"):
            with self.assertRaises(ValueError, msg=text):
                play.parse_keys(text)


class PointTest(unittest.TestCase):
    def test_a_click_a_drag_and_a_wait(self):
        self.assertEqual(play.parse_point("click 640,360; drag 10,10 200,10; wait .4;"),
                         [["click", 640, 360], ["drag", 10, 10, 200, 10], ["wait", 0.4]])

    def test_what_no_hand_does_is_refused(self):
        for text in ("", " ; ", "click", "click 5", "poke 1,2", "drag 1,2", "click a,b"):
            with self.assertRaises(ValueError, msg=text):
                play.parse_point(text)

    def test_a_phone(self):
        options = play.parser().parse_args(["start", "--view", "844x390", "--scale", "3", "--touch"])
        self.assertEqual((options.view, options.scale, options.touch), ([844, 390], 3, True))


class CapTest(unittest.TestCase):
    def test_short_text_is_left_whole(self):
        state = {"text": ["Options", "Glow"], "hp": 9}
        self.assertEqual(play.capped(state), state)

    def test_long_text_is_cut_saying_how_much(self):
        # What's new open printed 340 KB (PIX-435).
        state = {"text": ["What's new", "x" * 5000, "more"], "hp": 9}
        text = play.capped(state)["text"]
        self.assertEqual(sum(map(len, text[:-1])), play.TEXT_CAP)
        self.assertEqual(text[0], "What's new")
        self.assertEqual(text[-1], "[%d more characters cut]" % (5014 - play.TEXT_CAP))
        self.assertEqual(play.capped(state)["hp"], 9)
        self.assertEqual(len(state["text"][1]), 5000, "the state itself untouched")


class HeardTest(unittest.TestCase):
    def test_only_the_headless_chromes_webgl_noise_is_counted_apart(self):
        session = play.Session(types.SimpleNamespace(on=lambda *_: None), "")
        for line in ["warning: WebGL: INVALID_OPERATION: bindBuffer: object does not belong to this context",
                     "warning: [.WebGL-0x1]GL_INVALID_OPERATION: glBufferSubData: buffer overflow",
                     "warning: WebGL: too many errors, no more errors will be reported to the console for this context.",
                     "warning: WebGL: CONTEXT_LOST_WEBGL: loseContext: context lost",
                     "error: WebGL2 is not available"]:
            session.heard(line)
        self.assertEqual(session.webgl, 3)
        self.assertEqual(session.said, ["warning: WebGL: CONTEXT_LOST_WEBGL: loseContext: context lost",
                                        "error: WebGL2 is not available"], "a real problem stays in errors")


class BootTest(unittest.TestCase):
    def test_a_build_without_the_paid_packs_says_so_instead_of_waiting(self):
        def never(*_, **__):
            raise TimeoutError()
        page = types.SimpleNamespace(on=lambda *_: None, wait_for_function=never, screenshot=lambda **_: None)
        session = play.Session(page, "")
        session.heard("error: Pixelheim needs its paid packs, and these aren't installed: Leohpaz's sounds and music.")
        with self.assertRaises(SystemExit) as refused:
            session.boot(300)
        self.assertIn("Leohpaz's sounds and music", str(refused.exception))

    def test_the_words_are_the_games(self):
        with open(os.path.join(play.HERE, "..", "scripts", "paid_art.gd")) as source:
            self.assertIn(play.NO_PACKS, source.read())


class StartTest(unittest.TestCase):
    def args(self, *argv):
        return play.game_args(play.parser().parse_args(["start", *argv]))

    def test_a_plain_launch_from_the_title(self):
        self.assertEqual(self.args(), ["--fixed-fps", "60", "--", "play"])
        self.assertEqual(self.args("--lang", "fr"), ["--fixed-fps", "60", "--", "play"], "the browser's language says it")

    def test_presets_make_a_harness_run_that_stays_up(self):
        self.assertEqual(self.args("--lang", "fr", "--role", "mage", "--level", "5", "--map", "overworld", "--at", "93,33"), [
            "--fixed-fps", "60", "--", "--screenshot", "play", "--lang", "fr",
            "--role", "mage", "--level", "5", "--map", "overworld", "--at", "93,33"])

    def test_more_harness_flags_after_the_presets(self):
        self.assertEqual(self.args("--level", "8", "--flags", "fight --foe orc --foe-distance 3")[4:], [
            "play", "--level", "8", "fight", "--foe", "orc", "--foe-distance", "3", "hurt"])

    def test_a_fight_always_hurts_and_kill_is_refused(self):
        self.assertEqual(self.args("--flags", "fight hurt").count("hurt"), 1)
        self.assertNotIn("hurt", self.args("--flags", "pack"))
        with self.assertRaises(SystemExit):
            self.args("--flags", "fight kill")

    def test_every_command_finds_its_session_by_port(self):
        self.assertEqual(play.parser().parse_args(["look"]).port, play.FIRST_PORT)
        self.assertEqual(play.parser().parse_args(["keys", "e", "--port", "9000"]).port, 9000)
        self.assertIsNone(play.parser().parse_args(["start"]).port, "start finds a free one")

    def test_keys_are_required(self):
        with self.assertRaises(SystemExit), contextlib.redirect_stderr(io.StringIO()):
            play.parser().parse_args(["keys"])

    def test_another_build_and_a_slow_line(self):
        options = play.parser().parse_args(["start", "--export", "/tmp/main-web", "--kbps", "8000"])
        self.assertEqual((options.export, options.kbps), ("/tmp/main-web", 8000))
        self.assertEqual(play.parser().parse_args(["start"]).export, play.EXPORT)

    def test_the_page_times_its_frames(self):
        # The shim is the page's script as it is handed over: its four blanks filled, its frames counted.
        shim = play.SHIM % (json.dumps(["play"]), json.dumps("[]"), play.LONG_MS, play.LONG_MS)
        self.assertIn('window.pixelheimArgs = ["play"];', shim)
        self.assertIn("ended - began > %d || gap > %d" % (play.LONG_MS, play.LONG_MS), shim)
        self.assertIn("uniform [^;]*? m_\\w+/g", shim, "the regex that reads a shader's uniforms comes through whole")


if __name__ == "__main__":
    unittest.main()

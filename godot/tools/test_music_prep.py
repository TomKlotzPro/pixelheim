"""The bundle's music (PIX-416): the manifest gives every track and story
theme a retro track out of the bundle's zips, with its runner-up and why;
the prep pads a loop with its own next samples, levels within the peak and
leaves out a slot this build doesn't play. The tracks themselves are paid
and never in this repo.

    python3 -m unittest discover -s godot/tools -p 'test_*.py'
"""
import os
import re
import unittest
import zipfile

import music_prep

# The bundle's zips, where Tom keeps them.
ZIPS = os.environ.get("LEOHPAZ_MUSIC_ZIPS", os.path.expanduser("~/playground/leohpaz-music/zips"))


class MusicPrepTest(unittest.TestCase):
    def setUp(self):
        self.manifest = music_prep.sound_prep.load(music_prep.MANIFEST)
        self.audio = music_prep.sound_prep.load(music_prep.sound_prep.AUDIO)

    def sources(self, of=None):
        """(slot, [zip, member]) for every file a soundtrack's slots read
        (music_prep.SETS; every soundtrack's without `of`)."""
        for name in [of] if of else music_prep.SETS:
            for slot, entry in self.manifest[name].items():
                yield slot, entry["from"]
                if "intro" in entry:
                    yield slot, entry["intro"][:2]

    def test_every_slot_has_a_track(self):
        slots = set(self.audio["tracks"]) | {"theme_" + theme for theme in self.audio["themes"]}
        self.assertEqual(sorted(slots - set(self.manifest["tracks"])), [], "slots the bundle plays nothing for")
        self.assertEqual(sorted(set(self.manifest["tracks"]) - slots), [], "picks for no slot")
        for slot, entry in [pair for of in music_prep.SETS for pair in self.manifest[of].items()]:
            self.assertLessEqual(set(entry), {"from", "intro", "cut", "fade", "phrases", "runnerUp", "why"}, slot)
            self.assertTrue(entry["runnerUp"] and entry["why"], "%s: its runner-up and why" % slot)
            if "intro" in entry:
                self.assertGreater(entry["intro"][2], 0, "%s: the handover, in seconds" % slot)

    # Orchestral in both soundtracks, with no retro track of their own: the
    # opening's score (PIX-575) and every other story moment's cue (PIX-577:
    # the dreams, the collar, the Vault's door, both endings). The title has
    # its retro theme in the Retro soundtrack (PIX-580).
    ORCHESTRAL = {"theme_opening", "theme_dream", "theme_dream_deep", "theme_collar", "theme_vault", "theme_ending", "theme_ending_rest"}

    def test_every_track_is_a_retro_one_from_a_zip(self):
        for of, kind in [("tracks", "Retro"), ("orchestral", "Orchestral")]:
            for slot, (zip_name, member) in self.sources(of):
                self.assertEqual(os.path.basename(zip_name), zip_name, slot)
                kind = "Orchestral" if slot in self.ORCHESTRAL else kind
                self.assertRegex(zip_name, r"^LEOHPAZ_RPG-Music.*_%s\.zip$" % kind, "%s in \"%s\": the %s version" % (slot, of, kind.lower()))
                self.assertRegex(member.lower(), r"\.(wav|ogg)$", slot)
                self.assertNotIn("..", member, slot)

    def test_every_retro_track_has_its_orchestral_twin(self):
        # The Soundtrack setting: each slot the Retro one plays from a retro
        # zip has a track in the Orchestral one, an intro where it has one.
        retro = {slot for slot in self.manifest["tracks"] if slot not in self.ORCHESTRAL}
        self.assertEqual(sorted(self.manifest["orchestral"]), sorted(retro))
        for slot in retro:
            self.assertEqual("intro" in self.manifest["orchestral"][slot], "intro" in self.manifest["tracks"][slot], slot)

    def test_a_soundtrack_weighs_its_own_tracks_and_the_shared_ones(self):
        listed = {"tracks": {"town": {"bytes": 3}, "theme_opening": {"bytes": 5}}, "orchestral": {"town": {"bytes": 4}}}
        self.assertEqual(music_prep.sizes(listed), {"tracks": 8, "orchestral": 9})

    def test_every_track_is_in_its_zip(self):
        if not os.path.isdir(ZIPS):
            self.skipTest("the bundle's zips aren't here (%s)" % ZIPS)
        members = {}
        for slot, (zip_name, member) in self.sources():
            if zip_name not in members:
                with zipfile.ZipFile(os.path.join(ZIPS, zip_name)) as archive:
                    members[zip_name] = set(archive.namelist())
            self.assertIn(member, members[zip_name], slot)

    def test_no_track_may_hold_words(self):
        # The game speaks English and French: no singing, no choir.
        words = re.compile(r"(?<![a-z])(voiced?|vocals?|songs?|sing(ing)?|choir|(?<!no_)chorus|lyrics?)(?![a-z])", re.I)
        for slot, (_, member) in self.sources():
            self.assertIsNone(words.search(member), "%s: %s" % (slot, member))

    def test_a_loop_is_padded_with_its_own_next_samples(self):
        # The encoder pads a track's end up to 64 samples: a loop's pad is
        # its own next samples after its loopBegin, at least one.
        pad, graph = music_prep.rounded(100, 0, True)
        self.assertEqual(pad, 28)
        self.assertIn("atrim=start_sample=0:end_sample=28", graph)
        pad, graph = music_prep.rounded(128, 70, True)
        self.assertEqual(pad, 64, "never a loop back to its first sample")
        self.assertIn("atrim=start_sample=70:end_sample=134", graph)
        # A theme plays once: silence, and none where none is needed.
        self.assertEqual(music_prep.rounded(100, 0, False), (28, "[0:a]apad=pad_len=28[out]"))
        self.assertEqual(music_prep.rounded(128, 0, False)[0], 0)

    def test_an_intro_is_never_cut_short(self):
        # Frost's intro ends on its handover; one ringing on past it is refused.
        self.assertIn("atrim=end_sample=705600", music_prep.joined(705600, 705600))
        with self.assertRaises(ValueError):
            music_prep.joined(476280, 542430)

    def test_a_score_is_cut_to_its_scene(self):
        # PIX-575: the opening's, its segments one after another; an edge the
        # edit made is eased, the file's own start and end join as they loop.
        graph = music_prep.cut([[1.0, 2.0], [0, 99], [0, 0.5]], 0.25, 3 * music_prep.RATE)
        self.assertIn("asplit=3[s0][s1][s2]", graph)
        self.assertIn("[s0]atrim=start_sample=44100:end_sample=88200,asetpts=PTS-STARTPTS,afade=t=in:d=0.02,afade=t=out:st=0.98000:d=0.02[c0]", graph)
        self.assertIn("[s1]atrim=start_sample=0:end_sample=132300,asetpts=PTS-STARTPTS[c1]", graph, "the whole track, untouched")
        self.assertIn("concat=n=3:v=0:a=1,afade=t=out:st=4.25000:d=0.25[out]", graph, "4.5 s, the last quarter second fading")
        with self.assertRaises(ValueError):
            music_prep.cut([[2.0, 1.0]], 0.1, 3 * music_prep.RATE)
        # The opening's phrases lie in its cut, in order.
        entry = self.manifest["tracks"]["theme_opening"]
        seconds = list(entry["phrases"].values())
        self.assertEqual(seconds, sorted(seconds))
        self.assertAlmostEqual(entry["phrases"]["theme"], entry["cut"][0][1] - entry["cut"][0][0], msg="the theme comes in where the track begins")

    def test_a_track_is_levelled_within_its_peak(self):
        manifest = {"loudness": -34.5, "peak": -15.5}
        self.assertEqual(music_prep.gain_for(-20.0, -6.0, manifest), -14.5)
        self.assertEqual(music_prep.gain_for(-20.0, 0.0, manifest), -15.5, "a loud peak holds it lower")
        self.assertLess(music_prep.gain_for(-30.0, -1.0, manifest), -4.5)

    def test_a_slot_this_build_lacks_is_left_out(self):
        # The private repo may run ahead of a branch: its new slot is skipped.
        manifest = {"tracks": {"town": {}, "theme_dawn": {}, "a_place_to_come": {}}}
        self.assertEqual(music_prep.slots(manifest, self.audio), ["town", "theme_dawn"])
        self.assertEqual(music_prep.slots(manifest, self.audio, "orchestral"), [], "a manifest from before the soundtracks")

    def test_the_tracks_stay_out_of_this_repo(self):
        with self.assertRaises(ValueError):
            music_prep.sound_prep.refuse_public(os.path.join(music_prep.sound_prep.GODOT, "assets", "audio", "music"))


if __name__ == "__main__":
    unittest.main()

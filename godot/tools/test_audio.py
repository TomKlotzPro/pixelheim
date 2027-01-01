"""Every sound the scripts ask for by name exists, and every audio file has
its level in audio.json's "levels" (the audio pass): Sound skips a name it
doesn't know in silence, so a typo would never be heard, and a file
without a level would be the one nobody measured. PIX-411: every event is
some moment's, and no family's loudest take, through its bus at the full
slider, passes 0 dBFS (the web has no limiter). PIX-416: nor does any music
track, the bundle's at the music's loudness and within its size budget.

    python3 -m unittest discover -s godot/tools -p 'test_*.py'
"""
import glob
import json
import os
import re
import math
import unittest
import wave

GODOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")


def read(*parts):
    with open(os.path.join(GODOT, *parts)) as f:
        return f.read()


DOC = json.loads(read("assets", "data", "audio.json"))
SOUND = read("scripts", "sound.gd")
UI_SOUNDS = set(re.findall(r'^\t"(\w+)": \[\[', SOUND[SOUND.index("const UI_SOUNDS"):SOUND.index("const UI_RATE")], re.M))
# A call's name literals: "coin", or both of "coin" if landed else "bump";
# never a key, of a .get("sound", "coin") or a step["name"], around the name.
NAME = re.compile(r'(?<!get\()(?<!\[)"(\w+)"')
CALLS = {
    "play": (re.compile(r'Sound\.play(?:\.bind)?\((.*)'), set(DOC["events"])),
    "play_track": (re.compile(r'Sound\.play_track\((.*)'), set(DOC["tracks"])),
    "play_theme": (re.compile(r'Sound\.play_theme\((.*)'), set(DOC["themes"])),
    "a reveal's sound": (re.compile(r'"sound": ("\w+")'), set(DOC["events"])),
}


def scripts():
    for path in glob.glob(os.path.join(GODOT, "scripts", "**", "*.gd"), recursive=True):
        rel = os.path.relpath(path, GODOT)
        for number, line in enumerate(read(rel).splitlines(), 1):
            yield rel, number, line


class AudioTest(unittest.TestCase):
    def test_every_sound_named_in_the_scripts_exists(self):
        asked = 0
        named = set()
        for path, number, line in scripts():
            for kind, (call, known) in CALLS.items():
                match = call.search(line)
                if not match:
                    continue
                # The argument only: up to the call's closing paren.
                argument = match.group(1).split(")")[0]
                for name in NAME.findall(argument):
                    if name in ("false", "true"):
                        continue
                    asked += 1
                    self.assertIn(name, known, "%s:%d %s(\"%s\") names no sound" % (path, number, kind, name))
                    named.add(name)
        self.assertGreater(asked, 90, "the scan found the calls")
        # PIX-411: an event no moment asks for (by name, or through the
        # tables Sound chooses by) is one a typo orphaned.
        chosen = set(DOC["blows"].values()) | set(DOC["casts"].values()) | set(DOC["steps"].values())
        chosen |= {"hit_blade", "kill", "step_dirt", "cast"} | {e for e in DOC["events"] if e.startswith("kill_")}
        # PIX-413: a weapon's swing, a skill's impact, a foe's growl and voice,
        # a patch's, an animal's call, a place's bed.
        chosen |= set(DOC["swings"].values()) | set(DOC["gathers"].values()) | {"swing", "gather", "foe_bite"}
        chosen |= {e for e in DOC["events"] if e.startswith(("impact_", "foe_noticed_", "animal_"))}
        chosen |= {"%s_%s" % (kind, what) for kind in DOC["voices"].values() for what in ("attack", "hurt", "death")}
        chosen |= {place["bed"] for place in DOC["places"].values() if "bed" in place}
        # PIX-414: a place's sprinkle of the packs' one-shots (a cave's drips).
        chosen |= {one["event"] for ones in DOC["ambience"].values() for one in ones if "event" in one}
        # PIX-585: a piece's loop, heard where it stands (Sound.near).
        chosen |= {one["event"] for one in DOC["near"].values()}
        # The duet's two voices, each who hums (Bather.HUMS).
        chosen |= {"hum", "hum_low"}
        self.assertEqual(sorted(set(DOC["events"]) - named - chosen), [], "events no moment asks for")

    def test_every_theme_a_cutscene_plays_exists(self):
        story = json.loads(read("assets", "data", "story.json"))
        themes = [step["name"] for steps in story["scenes"].values() for step in steps if step.get("kind") == "theme"]
        self.assertTrue(themes)
        for name in themes:
            self.assertIn(name, DOC["themes"])

    def test_every_audio_file_has_its_level(self):
        levels = DOC["levels"]
        files = set()
        for path in glob.glob(os.path.join(GODOT, "assets", "audio", "*", "*.wav")):
            rel = os.path.relpath(path, os.path.join(GODOT, "assets", "audio"))[:-len(".wav")]
            # The packs' takes, installed: the prep levelled them (PIX-411).
            if rel.startswith("paid/"):
                continue
            # A variant's number goes: ambience/greenwood_1_3 is ambience/greenwood_1,
            # ambience/birds_2 is ambience/birds.
            key = re.sub(r"_\d+$", "", rel) if rel.startswith("ambience/") and not rel.startswith("ambience/bed_") else rel
            files.add(key)
            self.assertIn(key, levels, "%s.wav has no level in audio.json's levels" % rel)
        self.assertEqual(sorted(set(levels) - files), [], "levels for files that aren't there")
        for key, db in levels.items():
            self.assertTrue(-24 <= db <= 24, "%s: %s dB is past what a player takes" % (key, db))

    def test_no_familys_loudest_take_clips_at_the_full_slider(self):
        # PIX-411: a take's peak, its own level, its family's, the most a
        # stinger is varied by, then its bus at the full slider: under 0 dBFS,
        # as the web plays it (no limiter there). A pack's take is brought
        # under its family's peak by the prep (tools/sound_prep.py), and an
        # installed one is checked by the peak it was measured at.
        bus = const("LOUDNESS_DB")
        vary = const("VARY_DB")
        loudest = {}
        for event, entry in DOC["events"].items():
            family = DOC["families"][entry["family"]]
            varies = "feet" not in family
            for take in entry["takes"]:
                peak = take_peak(take) + DOC["levels"].get(take, 0)
                varied = vary if varies and take.startswith("sfx/") else 0
                loudest[take] = max(loudest.get(take, -99), peak + family["db"] + varied)
            pack = family["peak"] + family["db"] + (vary if varies else 0)
            loudest["the packs' " + entry["family"]] = pack
        for event, names in PAID.get("events", {}).items():
            # PIX-414: the private repo can run ahead of this branch (its
            # takes pushed before the PR that names them merges): an event
            # audio.json doesn't have yet is no moment of this build's.
            if event not in DOC["events"]:
                print("note: takes.json's %s is no event here yet: skipped" % event)
                continue
            family = DOC["families"][DOC["events"][event]["family"]]
            for name in names:
                # PIX-413: none over its family's peak, as the prep holds them.
                self.assertLessEqual(PAID["takes"][name]["peak"], family["peak"] + 0.1, "%s: over %s's peak" % (name, event))
                loudest["paid/" + name] = PAID["takes"][name]["peak"] + family["db"] + (vary if "feet" not in family else 0)
        self.assertGreater(len(loudest), 30)
        for take, peak in loudest.items():
            self.assertLess(peak + bus, 0.0, "%s peaks at %.1f dBFS through its bus" % (take, peak + bus))

    def test_no_track_clips_at_the_full_slider(self):
        # PIX-416: the game's renders by their peak and level, the bundle's
        # by the true peak the prep measured, through the Music bus at the
        # full slider: under 0 dBFS, the web having no limiter.
        bus = const("LOUDNESS_DB")
        renders = [name for name, track in DOC["tracks"].items() if "fallback" not in track]
        for name in renders + ["theme_" + theme for theme in DOC["themes"]]:
            key = "music/" + name
            self.assertLess(take_peak(key) + DOC["levels"][key] + bus, 0.0, key)
        for slot, track in installed_music():
            self.assertLessEqual(track["peak"], MUSIC["peak"] + 0.2, slot)
            self.assertLess(track["peak"] + bus, 0.0, "%s peaks at %.1f dBFS through its bus" % (slot, track["peak"] + bus))

    def test_a_track_written_in_notes_is_its_whole_loop(self):
        # PIX-498: a track tools/synth.py renders from its "voices" (the Night
        # of Ash's) is its "beats" at its "bpm", not a sample more: Sound
        # loops it at "seconds", and a tail there would be a gap every pass.
        written = {name: track for name, track in DOC["tracks"].items() if "voices" in track}
        self.assertIn("ashnight", written)
        for name, track in written.items():
            self.assertAlmostEqual(track["beats"] * 60 / track["bpm"], track["seconds"], msg=name)
            with wave.open(os.path.join(GODOT, "assets", "audio", "music", name + ".wav")) as f:
                self.assertEqual(f.getnframes(), round(track["seconds"] * f.getframerate()), name)
            for voice in track["voices"]:
                beats = sum(float(note.split(":")[1]) for note in voice["notes"].split())
                self.assertAlmostEqual(beats, track["beats"], msg="%s: a voice ends with the loop" % name)
                # A loop keeps its offset (synth.write), so no narrow square.
                self.assertEqual(voice.get("duty", 0.5), 0.5, name)

    def test_the_bundles_tracks_play_at_the_musics_loudness(self):
        # PIX-416: as the v0.307 tracks are heard (-37.5 LUFS off their mono
        # renders, 3 LU more on both channels), so a place changing its
        # track never jumps in level.
        # music_prep never lifts a track past the peak ceiling (gain_for), so a
        # wide one (the orchestral title, v0.396) may sit below, its peak at it.
        for slot, track in installed_music():
            if track["loudness"] < MUSIC["loudness"] - 0.5:
                self.assertAlmostEqual(track["peak"], MUSIC["peak"], delta=0.5, msg="%s: quiet without its peak at the ceiling" % slot)
            else:
                self.assertAlmostEqual(track["loudness"], MUSIC["loudness"], delta=0.5, msg=slot)

    def test_the_bundles_tracks_keep_to_their_budget(self):
        # PIX-416: every byte of them is in the web build's download.
        if not PAID_MUSIC:
            self.skipTest("the bundle isn't installed (scripts/fetch-private-art.sh)")
        # Each soundtrack alone: the web fetches only the one chosen.
        paid = os.path.join(GODOT, "assets", "audio", "paid")
        for name, files in soundtracks().items():
            total = sum(os.path.getsize(os.path.join(paid, file)) for file in files.values())
            self.assertGreater(total, 0, name)
            self.assertLessEqual(total, MUSIC["budgetMiB"] * 2 ** 20, "%.1f MiB of %s music" % (total / 2 ** 20, name))

    def test_both_soundtracks_are_complete(self):
        # Options' Soundtrack: every track and story theme has a file in the
        # Orchestral soundtrack and one in the Retro, each its own but for a
        # slot the manifest plays the same in both.
        if not PAID_MUSIC:
            self.skipTest("the bundle isn't installed (scripts/fetch-private-art.sh)")
        slots = set(DOC["tracks"]) | {"theme_" + theme for theme in DOC["themes"]}
        sets = soundtracks()
        for name, files in sets.items():
            self.assertEqual(sorted(slots - set(files)), [], "slots the %s soundtrack has no track for" % name)
            for slot in slots:
                self.assertTrue(os.path.exists(os.path.join(GODOT, "assets", "audio", "paid", files[slot])), files[slot])
        for slot in slots:
            self.assertEqual(sets["orchestral"][slot] != sets["retro"][slot], slot in MUSIC["orchestral"], "%s: a twin where the manifest names one" % slot)


def const(name):
    return float(re.search(r"^const %s := (-?[\d.]+)" % name, SOUND, re.M).group(1))


def take_peak(take):
    """A take's sample peak in dBFS: a rendered WAV's, or a blip's loudest."""
    if take.startswith("blip/"):
        block = SOUND[SOUND.index("const UI_SOUNDS"):SOUND.index("const UI_RATE")]
        line = re.search(r'^\t"%s": (\[\[.*\]\]),$' % take[len("blip/"):], block, re.M).group(1)
        return 20 * math.log10(max(float(v) for v in re.findall(r"(-?[\d.]+)\]", line)))
    with wave.open(os.path.join(GODOT, "assets", "audio", take + ".wav")) as f:
        assert f.getsampwidth() == 2, take
        frames = f.readframes(f.getnframes())
    samples = memoryview(frames).cast("h")
    return 20 * math.log10(max(max(samples), -min(samples)) / 32768)


PAID_LIST = os.path.join(GODOT, "assets", "audio", "paid", "takes.json")
PAID = json.loads(read("assets", "audio", "paid", "takes.json")) if os.path.exists(PAID_LIST) else {}
# PIX-416: the bundle's music, its manifest and the list the prep wrote.
MUSIC = json.loads(read("assets", "audio", "paid_music.json"))
PAID_MUSIC_LIST = os.path.join(GODOT, "assets", "audio", "paid", "music.json")
PAID_MUSIC = json.loads(read("assets", "audio", "paid", "music.json")) if os.path.exists(PAID_MUSIC_LIST) else {}


def installed_music():
    """(slot, its entry) for each installed track this build plays: the
    private repo may run ahead of this branch (a slot pushed before the PR
    naming it merges), and such a slot is no music of this build's."""
    known = set(DOC["tracks"]) | {"theme_" + theme for theme in DOC["themes"]}
    for of in ("tracks", "orchestral"):
        for slot, track in PAID_MUSIC.get(of, {}).items():
            if slot not in known:
                print("note: music.json's %s is no slot here yet: skipped" % slot)
                continue
            yield slot, track


def soundtracks():
    """Each soundtrack's file by slot, as Sound.paid_music picks them:
    music.json's "tracks" for the Retro one, and for the Orchestral one its
    "orchestral" over the slots only "tracks" has."""
    retro = {slot: track["file"] for slot, track in PAID_MUSIC["tracks"].items()}
    twins = {slot: track["file"] for slot, track in PAID_MUSIC.get("orchestral", {}).items()}
    return {"orchestral": {**retro, **twins}, "retro": retro}


if __name__ == "__main__":
    unittest.main()

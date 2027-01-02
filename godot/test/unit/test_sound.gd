extends GutTest
## Sound (PIX-128): the web synth's renders are all present, and each place,
## floor and fight gets the theme and weather the web would give it
## (trackForState, ambienceForState); the sound pass's renders (PIX-158) too,
## with its themes, extras and beds. PIX-411: every moment an event of its
## own, its takes the game's or the packs', the music stepping back under a
## jingle and taken up where it was left, a step for every ground. PIX-416:
## the music from Leohpaz's bundle where it's installed, every slot playing
## something without it, the loops landing where the prep meant.

const DOC := "res://assets/data/audio.json"


## The mixer as the player set it: a jingle that a test before this one
## played may still hold the music back, letting go by the machine's clock.
func before_each() -> void:
	if Sound._duck != null and Sound._duck.is_valid():
		Sound._duck.custom_step(60.0)


func after_each() -> void:
	Sound.withheld = false


func test_every_rendered_sound_is_shipped() -> void:
	var doc: Dictionary = SaveCodec.parse_json(FileAccess.get_file_as_string(DOC))
	var stingers := {}
	for event: String in doc["events"]:
		for take: String in doc["events"][event]["takes"]:
			if take.begins_with("sfx/"):
				stingers[take] = true
				assert_true(ResourceLoader.exists("res://assets/audio/%s.wav" % take), "%s: %s" % [event, take])
	for track: String in doc["tracks"]:
		# PIX-416: a slot the game has no render for plays one that has.
		var own := String(doc["tracks"][track].get("fallback", track))
		assert_false(doc["tracks"][own].has("fallback"), "%s falls back on a render" % track)
		assert_true(ResourceLoader.exists("res://assets/audio/music/%s.wav" % own), track)
		assert_gt(float(doc["tracks"][own]["seconds"]), 1.0)
	for place: String in doc["ambience"]:
		for index in doc["ambience"][place].size():
			# A one-shot the packs fill is an event's, not a render (PIX-414).
			for variant in int(doc["ambience"][place][index].get("variants", 0)):
				assert_true(ResourceLoader.exists("res://assets/audio/ambience/%s_%d_%d.wav" % [place, index, variant]))
	assert_eq(stingers.size(), 29, "the web's 17 SFX, then the dodge, the roar and the bounty (PIX-158), Teo's bell (PIX-253 step 9), a way out rising where a boss fell (PIX-339), a crystal singing, a duck on the water, a postcard's shutter, the boat's sail, Undertow's bell, the whistle for Tomorrow and his answer, every one some moment's")
	assert_eq(doc["tracks"].size(), 21, "the web's 10, nine places with their own in the bundle (PIX-416), the Night of Ash's (PIX-498), the Offing's")


## The sound pass (PIX-158): every render tools/synth.py makes is shipped.
func test_the_newer_sounds_are_shipped() -> void:
	var doc: Dictionary = SaveCodec.parse_json(FileAccess.get_file_as_string(DOC))
	for name: String in doc["ambienceExtras"]:
		for variant in int(doc["ambienceExtras"][name]["variants"]):
			assert_true(ResourceLoader.exists("res://assets/audio/ambience/%s_%d.wav" % [name, variant]), name)
	for name: String in doc["beds"]:
		assert_true(ResourceLoader.exists("res://assets/audio/ambience/bed_%s.wav" % name), name)
	for name: String in doc["themes"]:
		assert_true(ResourceLoader.exists("res://assets/audio/music/theme_%s.wav" % name), name)
	for scene_id: String in ["ending_home", "ending_stay"]:
		var themes: Array = Cutscene.scenes()[scene_id].filter(func(step: Dictionary) -> bool: return step["kind"] == "theme")
		assert_eq(themes.size(), 1, "%s opens with its theme" % scene_id)
		assert_true(doc["themes"].has(themes[0]["name"]))


func test_a_theme_plays_once_then_hands_over() -> void:
	Sound.withheld = true
	Sound.play_theme("dawn", "victory")
	assert_eq(Sound.track, "theme:dawn")
	var stream := load("res://assets/audio/music/theme_dawn.wav") as AudioStreamWAV
	assert_eq(stream.loop_mode, AudioStreamWAV.LOOP_DISABLED)
	Sound._theme_over(Sound._music)
	assert_eq(Sound.track, "victory", "then what it named")
	Sound.play_theme("ending")
	Sound._theme_over(Sound._music)
	assert_eq(Sound.track, "", "or nothing, for the world to choose")
	Sound.stop_music()


## PIX-416: the bundle's ending (157 s) outlasts its scene (46 s): the
## scene's close hands it over to its `then`, as its end would have.
func test_a_scene_ending_hands_its_theme_over() -> void:
	Sound.stop_music()
	Sound.play_theme("ending", "victory")
	if FileAccess.file_exists(Sound.PAID_MUSIC):
		assert_true(Sound._music.stream is AudioStreamOggVorbis, "the bundle's ending")
	Sound.end_theme()
	assert_eq(Sound.track, "victory", "its then, though the theme still plays")
	Sound.end_theme()
	assert_eq(Sound.track, "victory", "a track plays on")
	Sound.play_theme("dawn")
	Sound.end_theme()
	assert_eq(Sound.track, "theme:dawn", "no then: the world replaces it")
	Sound.stop_music()
	Sound._resume_at.clear()


func test_extras_and_beds_take_only_what_exists() -> void:
	Sound.set_extras(["birds", "thunder", "fire"] as Array[String])
	assert_eq(Sound.extras, ["birds", "fire"] as Array[String])
	Sound.set_bed("wind")
	assert_eq(Sound.bed, "wind")
	Sound.set_bed("rain")
	assert_eq(Sound.bed, "rain", "a shower's (PIX-224)")
	Sound.set_bed("thunder")
	assert_eq(Sound.bed, "", "an unknown bed is silence")
	Sound.stop_all()
	assert_eq(Sound.extras, [] as Array[String])


## The stutters a player feels (2026-12-04): the long loops are readied
## under a build, not at their first play: every place's bed and every sound
## heard near, as it plays (looping whole), each once; nothing where sounds
## stream (the desktop).
func test_the_loops_readied_ahead_are_the_beds_and_the_near_sounds() -> void:
	var doc: Dictionary = SaveCodec.parse_json(FileAccess.get_file_as_string(DOC))
	var loops := Sound.loops()
	var paths := loops.map(func(stream: AudioStreamWAV) -> String: return stream.resource_path)
	var events: Array = doc["near"].values().map(func(near: Dictionary) -> String: return near["event"])
	for place: String in doc["places"]:
		events.append(String(doc["places"][place].get("bed", "")))
	for event: String in events:
		var takes := Sound.takes_of(event)
		if not takes.is_empty():
			assert_has(paths, "res://assets/audio/%s.wav" % takes[0], event)
	for bed: String in doc["beds"]:
		assert_has(paths, "res://assets/audio/ambience/bed_%s.wav" % bed)
	for stream in loops:
		assert_eq(stream.loop_mode, AudioStreamWAV.LOOP_FORWARD, stream.resource_path)
		assert_gt(stream.loop_end, 0, stream.resource_path)
		assert_eq(paths.count(stream.resource_path), 1, stream.resource_path)
	var were := Sound.samples
	Sound.samples = false
	assert_eq(Sound.warm(), 0, "streamed, a take needs no readying")
	Sound.samples = true
	assert_eq(Sound.warm(), loops.size(), "as samples, every loop not yet ready")
	# PIX-616: asked once a map is shown, they are readied one a frame, never
	# all under a map's build (110 ms in the first door's frame). (The quiet
	# run's driver keeps none, so here every loop is always still to ready.)
	assert_eq(Sound.warm(1), 1, "one when one is asked")
	Sound.warm_soon()
	Sound._process(0.0)
	assert_true(Sound.warming, "one a frame while any is left")
	Sound.samples = false
	Sound._process(0.0)
	assert_false(Sound.warming, "and over once none is")
	Sound.samples = were


## PIX-413: a place's own bed from the packs stands in for the game's wind
## or silence under it; never for the rain, never while it's hushed, and
## without the packs the game's own as before.
func test_a_place_has_its_own_bed_where_the_packs_are() -> void:
	var saved: Dictionary = Sound._paid
	Sound._paid = {}
	Sound.set_ambience("frost")
	assert_eq(Sound.ambience, "", "no hearth at the Frostgate")
	Sound.set_bed("wind")
	assert_eq(Sound.bed, "wind", "without the packs, the game's wind")
	Sound._paid = {"amb_frost": ["ambience/bed_deepwind"]}
	Sound.set_bed("wind")
	assert_eq(Sound.bed, "amb_frost", "the pack's own wind stands in")
	Sound.set_bed("wind", true)
	assert_eq(Sound.bed, "wind", "hushed, the game's")
	Sound.set_bed("rain")
	assert_eq(Sound.bed, "rain", "the rain over all")
	# PIX-414: where a shower is the place, its bed is the pack's rain, else
	# the game's; and a village house's roof has none of the game's.
	Sound.set_ambience("rain")
	Sound.set_bed("rain")
	assert_eq(Sound.bed, "rain", "without the pack's rain, the game's")
	Sound._paid = {"amb_rain": ["ambience/bed_rain"]}
	Sound.set_bed("rain")
	assert_eq(Sound.bed, "amb_rain", "the pack's rain in the open")
	Sound.set_ambience("rain_inside")
	Sound.set_bed("")
	assert_eq(Sound.bed, "", "no rain on the roof without the packs")
	Sound.set_ambience("crypt")
	Sound.set_bed("deepwind")
	assert_eq(Sound.bed, "deepwind", "the Kings' Vault's deeper wind without the packs")
	Sound.withheld = true
	Sound.set_bed("")
	assert_eq(Sound.bed, "", "held back, the game's silence")
	Sound.withheld = false
	Sound.set_ambience("forest_day")
	assert_eq(Sound.ambience, "greenwood", "the woods keep their one-shots")
	Sound.stop_all()
	assert_eq(Sound.place, "")
	assert_eq(Sound.bed, "", "stopped: no place's bed comes back")
	Sound._paid = saved


## PIX-585: a piece heard where it stands loops its take from the packs on
## its family's bus, carrying as far as its reach; the game has none of its
## own, so until the packs land it is silence, as is a kind it doesn't know.
func test_a_piece_heard_where_it_stands_loops_its_take() -> void:
	var saved: Dictionary = Sound._paid
	Sound._paid = {"amb_piles": ["ambience/bed_wind"]}
	var near := Sound.near("piles")
	assert_eq(near["bus"], "Ambience")
	assert_eq(near["reach"], 4.0, "the jetty's piles from a few cells off")
	assert_eq((near["stream"] as AudioStreamWAV).loop_mode, AudioStreamWAV.LOOP_FORWARD, "a loop, as a bed is")
	assert_eq(Sound.near("thunder"), {}, "a kind it doesn't know")
	Sound.withheld = true
	assert_eq(Sound.near("piles"), {}, "held back, as on the web before its packs land: silence")
	Sound.withheld = false
	Sound._paid = saved
	# Each kind is an event of its own, a bed's family, with its reach.
	for kind: String in Sound._doc["near"]:
		var entry: Dictionary = Sound._doc["near"][kind]
		assert_eq(Sound._doc["events"][entry["event"]]["family"], "ambience", kind)
		assert_between(float(entry["reach"]), 2.0, 8.0, "close by: %s" % kind)


## PIX-615: on the web a take is decoded whole in the frame it first plays
## (the coast's bed was 16 ms of the walk into Saltmere's hand-over), so the
## place past a line has its takes made ready as its map is drawn: decoded
## a few seconds a unit into plain sound that is the same sound, the bed's
## loop with it, then played from then on. The desktop streams: nothing.
func test_a_place_past_the_line_is_made_ready_a_unit_at_a_time() -> void:
	var take := "ambience/bed_wind"
	var path := "res://assets/audio/%s.wav" % take
	var saved: Dictionary = Sound._paid
	var kept: Variant = Sound._streams.get(path)
	Sound._paid = {"amb_coast": [take]}
	var slices := Slicer.new()
	Sound.warm_place("coast", slices, false)
	assert_true(slices.done(), "the desktop streams its ambience: nothing to do")
	Sound.warm_place("forest_day", slices, true)
	assert_true(slices.done(), "a place without the packs' takes: nothing either")
	Sound.warm_place("coast", slices, true)
	var source := Sound._stream(path)
	var total := roundi(source.get_length() * source.mix_rate)
	assert_eq(slices.left(), ceili(total / float(Sound.PLAIN_FRAMES)) + 2, "a few seconds a unit, put together, then handed over")
	assert_eq(Sound._take(take), source, "the take as it was until it's ready")
	slices.finish()
	var made := Sound._take(take)
	assert_ne(made, source, "the plain take plays from then on")
	assert_eq(made.format, AudioStreamWAV.FORMAT_16_BITS)
	assert_eq(made.mix_rate, source.mix_rate)
	assert_eq(made.loop_mode, AudioStreamWAV.LOOP_FORWARD, "a bed loops, as set_bed plays it")
	assert_eq(made.loop_end, total)
	assert_eq(made.data.size(), total * 2, "every frame, mono 16-bit")
	# The same sound, across the units' joins too.
	var playback := source.instantiate_playback()
	playback.start(0.0)
	var frames := playback.mix_audio(AudioServer.get_mix_rate() / source.mix_rate, total)
	var off := 0
	var loudest := 0.0
	for i in range(0, total, 37):
		loudest = maxf(loudest, absf(frames[i].x))
		if absf(made.data.decode_s16(i * 2) / 32767.0 - frames[i].x) > 0.001:
			off += 1
	assert_eq(off, 0, "frames that differ from the take's own")
	assert_gt(loudest, 0.01, "and a sound, not silence")
	Sound._paid = saved
	if kept == null:
		Sound._streams.erase(path)
	else:
		Sound._streams[path] = kept


## PIX-413's review: Sound outlives the world it leaves, so back at the
## title the last place's bed and birds go quiet.
func test_the_title_hushes_the_last_place() -> void:
	var saved: Dictionary = Sound._paid
	Sound._paid = {"amb_forest_day": ["ambience/bed_deepwind"]}
	Sound.set_ambience("forest_day")
	Sound.set_bed("")
	Sound.set_extras(["birds"] as Array[String])
	assert_eq(Sound.bed, "amb_forest_day", "the woods' own bed")
	var title: Node = preload("res://scripts/title_screen.gd").new()
	add_child(title)
	assert_eq(Sound.place, "")
	assert_eq(Sound.bed, "", "no birdsong under the title")
	assert_eq(Sound.extras, [] as Array[String])
	title.close()
	await get_tree().process_frame
	Sound._paid = saved
	Sound.stop_all()


func test_places_and_fights_choose_the_webs_themes() -> void:
	assert_eq(Sound.track_for("town", ""), "town")
	assert_eq(Sound.track_for("overworld", ""), "world")
	assert_eq(Sound.track_for("deepwood", ""), "deepwood")
	assert_eq(Sound.track_for("town_shop", ""), "interior")
	assert_eq(Sound.track_for("seacave_galleries", ""), "descent", "below ground")
	assert_eq(Sound.track_for("shafts", ""), "descent")
	assert_eq(Sound.track_for("overworld", "battle"), "battle", "a hunt takes over")
	assert_eq(Sound.track_for("vault_5", "boss"), "boss")


## What the soundscape reads of a world, with nothing of the world built.
class NightWorld extends "res://test/bare_world.gd":
	func _init() -> void:
		map = MapData.load_by_id("town")
		player_cell = Vector2i(30, 30)
		foes = Foes.new()
		view = MapView.new(map, self)


## PIX-498: while the Night of Ash runs the village burns to a track of its
## own, its fights under it, the bundle's or the game's own; the dawn's
## theme, then the town's tune, each crossfaded in as a change of place is.
func test_the_night_of_ash_plays_its_own_track_until_the_dawn() -> void:
	assert_eq(Sound.track_for("town", "", true), "ashnight")
	assert_eq(Sound.track_for("overworld", "", true), "ashnight", "from the road in")
	assert_eq(Sound.track_for("town", "battle", true), "ashnight", "the night's fights are the night's")
	assert_eq(Sound.track_for("town", "", false), "town")
	var world: NightWorld = add_child_autofree(NightWorld.new())
	var ears: Soundscape = add_child_autofree(Soundscape.new())
	ears.world = world
	var seen: bool = GameState.title_seen
	var step: int = GameState.progression.prologue
	GameState.title_seen = true
	for held: bool in [true, false]:
		Sound.withheld = held
		Sound.stop_music()
		GameState.progression.prologue = Prologue.SELA
		ears.refresh()
		assert_eq(Sound.track, "ashnight", "held back: %s" % held)
		assert_eq(Sound._heard, "ashnight", "a track of its own with the bundle and without")
		assert_true(Sound._music.playing)
		assert_has(ears._soundscape(), "fire", "the fire is still heard")
		world.foes.hunted_at = GameClock.played()
		ears.refresh()
		assert_eq(Sound.track, "ashnight", "a hound on the hunt doesn't take it")
		world.foes.hunted_at = -100.0
		# The dawn's theme (dawn_screen.gd), then the day.
		Sound.play_theme("dawn")
		assert_eq(Sound.track, "theme:dawn")
		GameState.progression.prologue = Prologue.DONE
		ears.refresh()
		assert_eq(Sound.track, "town", "the town's tune once the night is over")
		assert_eq(Sound._heard, "town")
		assert_true(Sound._fade.is_running(), "crossfaded, as a change of place is")
	GameState.title_seen = seen
	GameState.progression.prologue = step
	Sound.stop_all()
	Sound._resume_at.clear()


## PIX-416: a place with an identity of its own has its own slot, which
## plays its fallback's music without the bundle.
func test_places_with_their_own_music() -> void:
	var expected := {
		"saltmere": "coast", "frostgate": "frost", "greyhold": "greyhold", "blackiron": "fernoir",
		"mountain_road": "mountain", "town_inn": "inn", "cellars_crypt": "crypt", "vault_3": "crypt",
		"icecave_lake": "icecave", "keep": "interior", "observatory": "interior",
	}
	for map_id: String in expected:
		assert_eq(Sound.track_for(map_id, ""), expected[map_id], map_id)
	assert_eq(Sound.track_for("town", "boss"), "dragon", "the Night of Bells' dragon on the square")
	assert_eq(Sound.track_for("town", "battle"), "battle")
	Sound.withheld = true
	assert_eq(Sound.heard_as("coast"), "world", "the Reach's chiptune without the bundle")
	assert_eq(Sound.heard_as("mountain"), "world", "the road is outdoors: the Reach's, no longer the rooms' tune")
	assert_eq(Sound.heard_as("crypt"), "descent")
	assert_eq(Sound.heard_as("dragon"), "boss")
	assert_eq(Sound.heard_as("town"), "town")


## PIX-416: every slot and theme plays something, the bundle's track where
## it's installed and the game's WAV without it (or held back).
func test_every_slot_resolves_with_the_bundle_and_without() -> void:
	var doc: Dictionary = SaveCodec.parse_json(FileAccess.get_file_as_string(DOC))
	var keys: Array[String] = []
	for name: String in doc["tracks"]:
		keys.append(name)
	for name: String in doc["themes"]:
		keys.append("theme_" + name)
	for held: bool in [true, false]:
		Sound.withheld = held
		for key in keys:
			var looped := not key.begins_with("theme_")
			var heard := Sound.heard_as(key) if looped else key
			var stream := Sound._music_of(heard, looped)
			if Sound._bundled(heard):
				assert_true(stream is AudioStreamOggVorbis, key)
				assert_eq((stream as AudioStreamOggVorbis).loop, looped, key)
			else:
				assert_true(stream is AudioStreamWAV, "%s: the game's own %s" % [key, heard])
			assert_gt(stream.get_length(), 1.0, key)
	if not FileAccess.file_exists(Sound.PAID_MUSIC):
		pending("the bundle isn't installed (scripts/fetch-private-art.sh)")
		return
	for key in keys:
		assert_true(Sound._paid_music.has(key), "%s: the bundle has a track for it" % key)


## Options' Soundtrack: Orchestral unless Retro is chosen, each slot its
## twin's file, a slot with no twin (the opening's score) the same in both;
## the place's track crossfades to its twin from its start as it is chosen,
## and a story theme playing is left to end.
func test_the_soundtrack_chosen_plays_each_slots_twin() -> void:
	if not FileAccess.file_exists(Sound.PAID_MUSIC):
		pending("the bundle isn't installed (scripts/fetch-private-art.sh)")
		return
	Sound.stop_music()
	assert_eq(Sound.soundtrack, "orchestral", "the default")
	var orchestral := Sound._paid_music
	Sound.play_track("town")
	assert_eq(Sound.report()["music"], "orch_town.ogg")
	Sound._resume_at["town"] = 12.0
	Sound.set_soundtrack("retro")
	assert_eq([Sound.report()["music"], Sound.report()["fading"]], ["music_town.ogg", "orch_town.ogg"], "its twin, crossfading")
	assert_lt(Sound._music.get_playback_position(), 0.2, "from its start")
	assert_false(Sound._resume_at.has("town"), "where the other recording was left says nothing of this one")
	for key: String in Sound._paid_music:
		# The story's cues are orchestral in both (PIX-575, PIX-577).
		assert_eq(Sound._path_in(orchestral, key) == Sound._path_in(Sound._paid_music, key), key in ["theme_opening", "theme_dream", "theme_dream_deep", "theme_collar", "theme_vault", "theme_ending", "theme_ending_rest"], key)
	Sound.set_soundtrack("a soundtrack to come")
	assert_eq(Sound.soundtrack, "retro", "an unknown one changes nothing")
	Sound.play_theme("dawn")
	Sound._fade.custom_step(Sound.CROSSFADE_S + 0.1)
	Sound.set_soundtrack("orchestral")
	assert_eq([Sound.report()["music"], Sound.report()["fading"]], ["music_theme_dawn.ogg", ""], "a theme playing ends as it began")
	Sound.stop_music()
	Sound._resume_at.clear()


## On the web a soundtrack just chosen has its packs to fetch: until a
## slot's file is here the other soundtrack's stands in, so the music plays
## on and swaps as the pack lands (`_take_over`).
func test_the_other_soundtrack_stands_in_until_the_chosen_ones_pack_lands() -> void:
	if not FileAccess.file_exists(Sound.PAID_MUSIC):
		pending("the bundle isn't installed (scripts/fetch-private-art.sh)")
		return
	var list := "user://music_list_test.json"
	var file := FileAccess.open(list, FileAccess.WRITE)
	file.store_string(JSON.stringify({
		"tracks": {"town": {"file": "music_town.ogg"}, "world": {"file": "not_landed.ogg"}},
		"orchestral": {"town": {"file": "not_landed.ogg"}, "world": {"file": "orch_world.ogg"}},
	}))
	file.close()
	for chosen: String in GameSettings.SOUNDTRACKS:
		Sound.soundtrack = chosen
		var here := Sound.paid_music(list)
		assert_eq([Sound._path_in(here, "town").get_file(), Sound._path_in(here, "world").get_file()], ["music_town.ogg", "orch_world.ogg"], chosen)
	Sound.soundtrack = "orchestral"
	DirAccess.remove_absolute(list)


## PIX-416: a place sharing the music already playing (its fallback's,
## without the bundle) carries on with it, from where it is.
func test_a_slot_sharing_the_music_playing_carries_on() -> void:
	Sound.withheld = true
	Sound.stop_music()
	Sound.play_track("world")
	var playing := Sound._music
	Sound.play_track("coast")
	assert_eq(Sound.track, "coast")
	assert_eq(Sound._music, playing, "no crossfade into the same music")
	assert_true(playing.playing)
	Sound.play_track("town")
	Sound._fade.custom_step(Sound.CROSSFADE_S + 0.1)
	assert_eq(Sound._heard, "town")
	Sound.stop_music()
	assert_eq(Sound._heard, "")
	Sound._resume_at.clear()


## PIX-416: the private repo may run ahead of this build: a slot it doesn't
## have, or a file that isn't here, is left out.
func test_the_bundles_list_takes_only_what_this_build_plays() -> void:
	var list := "user://music_list_test.json"
	var file := FileAccess.open(list, FileAccess.WRITE)
	file.store_string(JSON.stringify({"tracks": {
		"a_place_to_come": {"file": "music_a_place_to_come.ogg", "loopBegin": 0.0},
		"town": {"file": "no_such_file.ogg", "loopBegin": 0.0},
	}}))
	file.close()
	assert_eq(Sound.paid_music(list), {})
	assert_eq(Sound.paid_music("user://no_list.json"), {})
	DirAccess.remove_absolute(list)


## PIX-416: each of the bundle's tracks loops onto its loopBegin: decoded
## by Godot across the loop, it plays on exactly as it does started there.
func test_the_bundles_loops_land_on_their_loop_begin() -> void:
	if Sound._paid_music.is_empty():
		pending("the bundle isn't installed (scripts/fetch-private-art.sh)")
		return
	var rate := AudioServer.get_mix_rate()
	for key: String in Sound._paid_music:
		if key.begins_with("theme_"):
			continue
		var stream := Sound._music_of(key, true)
		var across := stream.instantiate_playback()
		across.start(stream.get_length() - 0.1)
		var heard := across.mix_audio(1.0, roundi(0.2 * rate))
		# A start lands a sample late on some (its seek's rounding, where the
		# loop's lands on the sample meant): the best of it and a sample before.
		var best := INF
		for early: float in [0.0, 1.0]:
			var there := stream.instantiate_playback()
			there.start(stream.loop_offset - early / Sound.PAID_MUSIC_RATE)
			var plain := there.mix_audio(1.0, roundi(0.1 * rate))
			var half := heard.size() - plain.size()
			var worst := 0.0
			# Past the resampler's first few frames, which differ on a fresh start.
			for i in range(16, plain.size()):
				worst = maxf(worst, (heard[half + i] - plain[i]).abs().length())
			best = minf(best, worst)
		assert_lt(best, 0.001, "%s plays on from its loopBegin" % key)


func test_the_weather_follows_the_place() -> void:
	assert_eq(Sound.ambience_for("overworld"), "forest_day")
	assert_eq(Sound.ambience_for("overworld", "", true), "forest_night")
	assert_eq(Sound.ambience_for("town"), "town", "the square's bustle by day")
	assert_eq(Sound.ambience_for("town", "", true), "forest_night")
	assert_eq(Sound.ambience_for("deepwood"), "deepforest")
	assert_eq(Sound.ambience_for("deepwood", "", true), "deepforest_night", "no birdsong in the Bois-Profonds at night")
	assert_eq(String(Sound._doc["places"]["deepforest_night"]["bed"]), "amb_forest_night")
	assert_eq(Sound.ambience_for("mirefen"), "marsh")
	assert_eq(Sound.ambience_for("mirefen", "mire", true), "marsh_night")
	assert_eq(Sound.ambience_for("town_house"), "indoor")
	# PIX-413: the audit's places, and the Reach by the ground underfoot.
	assert_eq(Sound.ambience_for("saltmere", "coast"), "coast", "the sea at Saltmere, no birdsong")
	assert_eq(Sound.ambience_for("saltmere"), "coast", "off its region too")
	# The night market murmurs while it is tied up; by day its posts are the sea's.
	var ring := NightMarket.origin() + NightMarket.CRAB
	GameState.world.steps = 12 * 60.0
	assert_eq(Soundscape.heard("offing", ring), "offing")
	GameState.world.steps = 15 * 60.0
	assert_eq(Sound.ambience_for(Soundscape.heard("offing", ring), "", true), "market", "at nine in the evening")
	assert_eq(Soundscape.heard("offing", Vector2i(86, 12)), "offing", "and only there")
	assert_eq(Sound.ambience_for("blackiron", "mines"), "ash", "Fernoir's ash, no birdsong")
	assert_eq(Sound.ambience_for("frostgate", "frost"), "frost", "no hearth at the Frostgate")
	assert_eq(Sound.ambience_for("mountain_road", "road"), "ash", "nor on the mountain road")
	assert_eq(Sound.ambience_for("overworld", "ash"), "ash")
	assert_eq(Sound.ambience_for("overworld", "marsh", true), "marsh_night")
	assert_eq(Sound.ambience_for("shafts"), "mines")
	assert_eq(Sound.ambience_for("shafts_gallery"), "mines", "a laid-out floor by its dungeon")
	assert_eq(Sound.ambience_for("seacave"), "cave")
	# PIX-414: the forge, the crypts, the ice cave, a shower, the river.
	assert_eq(Sound.ambience_for("town_smith"), "smithy")
	assert_eq(Sound.ambience_for("town_smith", "", true, true), "smithy", "the forge over the rain on its roof")
	assert_eq(Sound.ambience_for("cellars_crypt"), "crypt")
	assert_eq(Sound.ambience_for("vault_1"), "crypt", "the Kings' Vault a crypt's, quiet")
	assert_eq(Sound.ambience_for("icecave_lake"), "ice_cave")
	assert_eq(Sound.ambience_for("overworld", "", false, true), "rain")
	assert_eq(Sound.ambience_for("overworld", "forest", true, true), "rain_forest", "through the Reach's woods")
	assert_eq(Sound.ambience_for("deepwood", "", false, true), "rain_forest")
	assert_eq(Sound.ambience_for("saltmere", "coast", false, true), "rain")
	assert_eq(Sound.ambience_for("town_inn", "", true, true), "rain_inside", "the inn on a rainy night")
	assert_eq(Sound.ambience_for("overworld", "", false, true, true), "rain", "the rain over the river")
	assert_eq(Sound.ambience_for("overworld", "", true, false, true), "river")
	assert_eq(Sound.ambience_for("overworld", "forest", false, false, true), "river")
	assert_eq(Sound.ambience_for("overworld", "ash", false, false, true), "ash", "no songbird by the river through the ash")
	assert_eq(Sound.ambience_for("town", "", false, false, true), "river")
	assert_eq(Sound.ambience_for("mirefen", "", false, false, true), "marsh", "the Mirefen's pools lie still")
	for map_id: String in ["overworld", "town", "saltmere", "blackiron", "frostgate", "mountain_road", "shafts", "seacave", "deepwood", "mirefen", "town_inn", "town_smith", "cellars", "vault_3", "icecave"]:
		for night: bool in [false, true]:
			for wet: bool in [false, true]:
				assert_true(Sound._doc["places"].has(Sound.ambience_for(map_id, "", night, wet, wet)), map_id)
	for place: String in Sound._doc["places"]:
		var entry: Dictionary = Sound._doc["places"][place]
		assert_true(entry.get("sprinkle", "") == "" or Sound._doc["ambience"].has(entry["sprinkle"]), place)
		assert_true(entry.get("bed", "") == "" or Sound._doc["events"][entry["bed"]]["family"] == "ambience", place)
	for place: String in Sound.RAIN_PLACES:
		assert_true(Sound._doc["places"].has(place), place)
	for key: String in ["coast", "ash", "frost", "mines", "cave", "marsh_night", "forest_day", "forest_night", "town", "rain", "rain_forest", "rain_inside", "crypt", "ice_cave", "smithy", "river"]:
		assert_ne(String(Sound._doc["places"][key].get("bed", "")), "", "%s has a bed of its own" % key)
	# A sprinkle's one-shot names an event of the sprinkle family (PIX-414).
	for sprinkle: String in Sound._doc["ambience"]:
		for one: Dictionary in Sound._doc["ambience"][sprinkle]:
			assert_true(one.has("event") != one.has("variants"), "%s: an event's or a render's" % sprinkle)
			if one.has("event"):
				assert_eq(Sound._doc["events"][one["event"]]["family"], "sprinkle", sprinkle)
	# The Kings' Vault breathes the deeper wind (PIX-257); the caves their own.
	assert_eq(Depths.wind("vault_2"), "deepwind")
	assert_eq(Depths.wind("seacave"), "wind")


## PIX-414: running water is heard within RIVER_NEAR cells of its water or
## its bridge, either way and on the diagonal; still water never.
func test_a_river_is_heard_near_it() -> void:
	var map := MapData.new()
	map.id = "overworld"
	map.grid[Vector2i(10, 10)] = "water"
	map.grid[Vector2i(10, 20)] = "bridge"
	assert_true(Sound.near_river(map, Vector2i(10, 10)), "in it")
	assert_true(Sound.near_river(map, Vector2i(10 + Sound.RIVER_NEAR, 10 - Sound.RIVER_NEAR)), "at the edge of hearing")
	assert_false(Sound.near_river(map, Vector2i(10 + Sound.RIVER_NEAR + 1, 10)), "a step past it")
	assert_true(Sound.near_river(map, Vector2i(10, 20 + Sound.RIVER_NEAR)), "by its bridge")
	assert_false(Sound.near_river(map, Vector2i(30, 30)))
	map.id = "mirefen"
	assert_false(Sound.near_river(map, Vector2i(10, 10)), "the Mirefen's pools lie still")
	# The real ones: the Reach's river under its bridge, the village's stream.
	var reach := MapData.load_by_id("overworld")
	assert_true(Sound.near_river(reach, reach.grid.find_key("bridge")))
	assert_false(Sound.near_river(reach, reach.spawn), "not where the Reach opens")
	var town := MapData.load_by_id("town")
	assert_true(Sound.near_river(town, town.grid.find_key("water")))


## PIX-414: a cave drips and its stones fall, the packs' one-shots, on
## Sound's own dice: what it sprinkles never moves the game's (it moved where
## the Tidecaller fell). Without the packs the cave keeps quiet, no hearth.
func test_a_cave_drips_on_sounds_own_dice() -> void:
	var saved: Dictionary = Sound._paid
	for place: String in ["cave", "mines", "crypt", "ice_cave"]:
		assert_eq(String(Sound._doc["places"][place]["sprinkle"]), "cave", place)
	Sound._paid = {}
	Sound.set_ambience("cave")
	seed(414)
	var first := randi()
	var second := randi()
	seed(414)
	var asked := Sound.asked
	for i in 300:
		Sound._sprinkle()
	assert_eq(Sound.asked, asked, "without the packs, silence")
	Sound._paid = {"cave_drip": ["ambience/marsh_0_0", "ambience/marsh_0_1"], "cave_stones": ["ambience/indoor_1_0"]}
	for i in 300:
		Sound._played_at.clear()
		Sound._sprinkle()
	assert_between(Sound.asked - asked, 30, 90, "drips and now and then a stone, some one tick in five")
	assert_eq(randi(), first, "the game's dice as they were")
	# The game's own renders (a room's pops) on Sound's dice too.
	Sound.set_ambience("indoor")
	for i in 50:
		Sound._sprinkle()
	assert_eq(randi(), second, "and still")
	Sound._paid = saved
	Sound.stop_all()
	Sound._played_at.clear()
	Sound._last.clear()


## PIX-415: the birds, crickets, chatter and fire roll Sound's dice too.
func test_the_extras_never_move_the_games_dice() -> void:
	Sound.set_ambience("")
	Sound.set_extras(["birds", "crickets", "chatter", "fire"] as Array[String])
	seed(415)
	var first := randi()
	seed(415)
	var before := Sound._dice.state
	Sound._process(float(Sound._doc["ambienceTick"]) * 20.0)
	assert_ne(Sound._dice.state, before, "Sound's dice rolled")
	assert_eq(randi(), first, "the game's as they were")
	Sound.stop_all()


func test_music_loops_its_whole_render() -> void:
	Sound.withheld = true
	Sound.stop_music()
	Sound.play_track("world")
	var stream := load("res://assets/audio/music/world.wav") as AudioStreamWAV
	assert_eq(stream.loop_mode, AudioStreamWAV.LOOP_FORWARD)
	assert_gt(stream.loop_end, 0)
	Sound.stop_music()


func test_the_pages_sounds_are_short_audible_blips() -> void:
	var script := preload("res://scripts/sound.gd")
	for name: String in script.UI_SOUNDS:
		var stream: AudioStreamWAV = script._synth(script.UI_SOUNDS[name])
		var seconds := 0.0
		var samples := 0
		for blip: Array in script.UI_SOUNDS[name]:
			seconds += float(blip[0])
			samples += int(float(blip[0]) * script.UI_RATE)
		assert_eq(stream.data.size(), samples * 2, "%s: 16-bit mono, every blip in turn" % name)
		assert_lt(seconds, 0.6 if name.begins_with("hum") else 0.15, "%s stays a blip, or a sung note" % name)
		var loud := 0
		for i in range(0, stream.data.size(), 2):
			var sample := stream.data.decode_s16(i)
			loud = maxi(loud, absi(sample))
		assert_gt(loud, 1000, "%s can be heard" % name)


## PIX-411: every event belongs to a family the game has, on a bus it has,
## and every take it names is there: a rendered stinger, a blip made in
## sound.gd; the tables that choose one (a weapon's blow, a skill's theme, a
## foe's family, the ground) name events that are.
func test_every_event_resolves() -> void:
	var doc: Dictionary = SaveCodec.parse_json(FileAccess.get_file_as_string(DOC))
	for family: String in doc["families"]:
		assert_gt(AudioServer.get_bus_index(doc["families"][family]["bus"]), 0, family)
		assert_gt(int(doc["families"][family]["voices"]), 0, family)
	for event: String in doc["events"]:
		var entry: Dictionary = doc["events"][event]
		assert_true(doc["families"].has(entry["family"]), "%s: its family" % event)
		for take: String in entry["takes"]:
			if take.begins_with("blip/"):
				assert_true(Sound.UI_SOUNDS.has(take.trim_prefix("blip/")), "%s: %s" % [event, take])
			else:
				# A stinger, or the weather's own render (the thunder, PIX-491).
				assert_true((take.begins_with("sfx/") or take.begins_with("ambience/")) and ResourceLoader.exists("res://assets/audio/%s.wav" % take), "%s: %s" % [event, take])
	for table: String in ["blows", "casts", "steps", "swings", "gathers"]:
		for key: String in doc[table]:
			assert_true(doc["events"].has(doc[table][key]), "%s: %s" % [table, key])
	for family: String in Bestiary.family_names():
		assert_true(doc["events"].has("kill_" + family), "a fall for %s" % family)
		assert_true(doc["events"].has("foe_noticed_" + family), "a growl for %s (PIX-413)" % family)
	assert_eq(Sound.of_family("kill", "skeleton"), "kill_undead")
	assert_eq(Sound.of_family("kill", "no_such_foe"), "kill", "a foe of no family falls plainly")
	assert_eq(Sound.of_family("foe_noticed", "wolf"), "foe_noticed_beasts")
	assert_eq(Sound.blow_for(""), "hit_blade", "bare hands, a blade's blow")
	assert_eq(Sound.blow_for("hunting_bow"), "hit_arrow")
	assert_eq(Sound.blow_for("war_hammer"), "hit_blunt")
	assert_eq(Sound.blow_for("apprentice_staff"), "hit_spell")
	assert_eq(Sound.swing_for("hunting_bow"), "shoot", "a bow's shot (PIX-413)")
	assert_eq(Sound.swing_for("apprentice_staff"), "bolt")
	assert_eq(Sound.swing_for(""), "swing")
	assert_eq(Sound.cast_for("Fireball"), "cast_fire")
	assert_eq(Sound.cast_for("No Such Skill"), "cast")
	assert_eq(Sound.impact_for("Fireball"), "impact_fire", "where it lands, its theme's")
	assert_eq(Sound.impact_for("No Such Skill"), "hit_spell")
	assert_eq(Sound.gather_for("blackiron_ore"), "mine")
	assert_eq(Sound.gather_for("forest_herb"), "gather")
	# PIX-413: every foe a voice of its kind, every kind's voice a moment.
	for monster_id: String in Bestiary._data()["monsters"]:
		assert_true(doc["voices"].has(monster_id), "%s has a voice" % monster_id)
	for kind: String in doc["voices"].values():
		assert_true(doc["events"].has(kind + "_hurt"), "%s cries out" % kind)
	assert_eq(Sound.voice_for("frost_wolf", "attack"), "wolf_attack")
	assert_eq(Sound.voice_for("dragon", "attack", "foe_bite"), "foe_bite", "a kind without it, the plain one")
	assert_eq(Sound.voice_for("no_such_foe", "death"), "")


## PIX-411: a take is never the one its event played last, and every one
## of them comes up.
func test_no_take_plays_twice_running() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 411
	var last := -1
	var seen := {}
	for i in 300:
		var index := Sound.pick(4, last, dice)
		assert_ne(index, last)
		assert_between(index, 0, 3)
		seen[index] = true
		last = index
	assert_eq(seen.size(), 4, "every take comes up")
	assert_eq(Sound.pick(1, 0, dice), 0, "a lone take plays every time")
	# Through play: three takes standing in for a hit's.
	var saved: Dictionary = Sound._paid
	Sound._paid = {"hit_blade": ["sfx/hit", "sfx/hurt", "sfx/coin"]}
	var before := -1
	for i in 20:
		Sound._played_at.clear()
		Sound.play("hit_blade")
		assert_ne(int(Sound._last["hit_blade"]), before)
		before = int(Sound._last["hit_blade"])
	Sound._paid = saved
	Sound._last.clear()


## PIX-411: without the packs' takes (the web build before they land), every event
## plays its own; a list naming takes that aren't here gives none.
func test_without_the_packs_every_event_plays_its_own() -> void:
	assert_eq(Sound.paid_takes("user://no_such_takes.json"), {})
	var list := "user://pix411_takes.json"
	var file := FileAccess.open(list, FileAccess.WRITE)
	file.store_string(JSON.stringify({"events": {"hit_blade": ["not_here_1"]}}))
	file.close()
	assert_eq(Sound.paid_takes(list), {}, "listed but not installed")
	DirAccess.remove_absolute(list)
	var saved: Dictionary = Sound._paid
	Sound._paid = {"hit_blade": ["paid/hit_blade_1"]}
	assert_eq(Sound.takes_of("hit_blade"), ["paid/hit_blade_1"], "the pack's where it's here")
	Sound.withheld = true
	assert_eq(Sound.takes_of("hit_blade"), ["sfx/hit"], "held back: the game's own")
	assert_eq(Sound.takes_of("ui_tick"), ["blip/tick"])
	Sound.withheld = false
	assert_eq(Sound.takes_of("ui_tick"), ["blip/tick"], "an event the packs don't fill keeps its own")
	Sound._paid = saved
	# Where the packs are installed, every take they list is a file here.
	for event: String in Sound._paid:
		for take: String in Sound._paid[event]:
			assert_true(ResourceLoader.exists("res://assets/audio/%s.wav" % take), take)


## One asked at its own pitch is heard at it, whichever foot and however it
## varies: some ninety of them, the trades' most of all, were played plain.
func test_a_pitch_asked_for_is_heard() -> void:
	Sound._played_at.clear()
	Sound.play("step_grass", true, 2.0)
	Sound.play("hit_blade", true, 0.5)
	for heard: Array in [["step_grass", 1.7, 2.1], ["hit_blade", 0.4, 0.6]]:
		var pool: Array = Sound._pools[Sound._doc["events"][heard[0]]["family"]]
		assert_true(pool.any(func(voice: AudioStreamPlayer) -> bool: return voice.pitch_scale > heard[1] and voice.pitch_scale < heard[2]), heard[0])


## PIX-411: every ground the hero can walk on has its step, one of the
## nine surfaces (PIX-585: planks over water, a bridge's or a jetty's, are
## not a house's boards).
func test_every_ground_has_its_step() -> void:
	var surfaces := {}
	for tile: String in WorldTiles.TILE_INFO:
		if WorldTiles.TILE_INFO[tile]:
			var event := Sound.step_for(tile)
			assert_true(Sound._doc["steps"].has(tile), "%s has its own step" % tile)
			assert_eq(Sound._doc["events"][event]["family"], "step", tile)
			surfaces[event] = true
	assert_eq(surfaces.keys().size(), 9, "grass, dirt, sand, stone, wood, planks, snow, ice and the marsh's mud and water")
	assert_eq(Sound.step_for("grass"), "step_grass")
	assert_eq(Sound.step_for("marsh"), "step_mud", "squelch and splash (PIX-413)")
	assert_eq(Sound.step_for("water"), "step_mud", "the Mirefen's shallows, waded (PIX-519)")
	assert_eq(Sound.step_for("bridge"), "step_planks", "and its walks' planks")
	assert_eq(Sound.step_for("dock"), "step_planks", "a jetty's deck (PIX-585)")
	# Paved over, a bridge's deck is still planks: the street's paving
	# stops at its ends.
	for look: String in Streets.LOOKS:
		assert_eq(Sound.step_for("bridge", look), "step_planks", look)
	assert_eq(Sound.step_for("floor"), "step_wood", "a house's boards")
	# A cave's "floor" is its rock: every dungeon's floors, drawn by hand or
	# laid from a seed, walked on wood before the review.
	for dungeon_id: String in Depths.dungeons():
		for floor_def: Dictionary in Depths.floors(dungeon_id):
			var map := MapData.load_by_id(String(floor_def["mapId"]))
			assert_eq(Sound.step_for("floor", map.style), "step_stone", map.id)
	# A stone room's floor is stone, as world.gd reads it (PIX-411's review).
	for room_id: String in RoomArt.STONE_ROOMS:
		assert_eq(Sound.step_for("floor", "stone"), "step_stone", room_id)
	# A paved street is stone; gravel, packed in the dirt, stays the dirt's,
	# as a field's soil is.
	for look: String in Streets.LOOKS:
		assert_eq(Sound.step_for("path", look), "step_dirt" if look in ["gravel", "soil"] else "step_stone", look)


## PIX-411: a jingle steps the music and the weather back, in a blink, and
## lets them back to where the player set them once it's done.
func test_a_jingle_ducks_the_music_and_lets_it_back() -> void:
	var level := func(bus: String) -> float: return AudioServer.get_bus_volume_db(AudioServer.get_bus_index(bus))
	Sound.apply_volumes()
	var music: float = level.call("Music")
	var weather: float = level.call("Ambience")
	var effects: float = level.call("SFX")
	Sound._played_at.clear()
	Sound.play("level_up")
	Sound._duck.custom_step(Sound.DUCK_DOWN_S + 0.01)
	assert_almost_eq(level.call("Music"), music + Sound.DUCK_DB, 0.05, "the music steps back")
	assert_almost_eq(level.call("Ambience"), weather + Sound.DUCK_DB, 0.05, "and the weather")
	assert_almost_eq(level.call("SFX"), effects, 0.01, "the effects don't")
	Sound._duck.custom_step(60.0)
	assert_almost_eq(level.call("Music"), music, 0.01, "back where the player set it")
	assert_almost_eq(level.call("Ambience"), weather, 0.01)
	assert_eq(Sound.ducked, 0.0)
	Sound._played_at.clear()
	Sound.play("hit_blade")
	assert_false(Sound._duck.is_running(), "a blow doesn't duck")


## PIX-417: on the web a change of place hushes the music before the map is
## built, under its whole build, and lets it back gently after: the build's
## long frame counts as one. The weather and the effects play on (samples,
## which no long frame holds). Elsewhere nothing hushes.
func test_the_web_hushes_the_music_around_a_build() -> void:
	var level := func(bus: String) -> float: return AudioServer.get_bus_volume_db(AudioServer.get_bus_index(bus))
	var was: bool = Sound.hushes_builds
	Sound.hushes_builds = true
	Sound.apply_volumes()
	var music: float = level.call("Music")
	var weather: float = level.call("Ambience")
	Sound.hush()
	var waited := 0.0
	while waited < Sound.HUSH_S - 0.001:
		Sound._ease_hush(1.0 / 60.0)
		waited += 1.0 / 60.0
		if waited >= Sound.HUSH_S - 0.055:
			assert_almost_eq(level.call("Music"), music + Sound.HUSH_DB, 0.05, "all the web has queued hushed before the build")
	assert_almost_eq(level.call("Ambience"), weather, 0.01, "the weather plays on")
	Sound._ease_hush(1.0 / 30.0)  # the build begins a frame after the wait
	assert_almost_eq(level.call("Music"), music + Sound.HUSH_DB, 0.05, "hushed as the build begins")
	Sound._ease_hush(0.3)  # the build's frame
	assert_lt(level.call("Music"), music + Sound.HUSH_DB / 2.0, "not back at once after it")
	assert_gt(level.call("Music"), music + Sound.HUSH_DB, "but on its way back")
	for i in 60:
		Sound._ease_hush(1.0 / 60.0)
	assert_almost_eq(level.call("Music"), music, 0.01, "back where the player set it")
	assert_eq(Sound.hushed, 0.0)
	assert_true(Crossing.DOOR_FADE >= Sound.HUSH_S, "a dark fade is long enough to hush under")
	Sound.hushes_builds = false
	Sound.hush()
	Sound._ease_hush(0.1)
	assert_eq(Sound.hushed, 0.0, "the desktop mixes on its own thread: no hush")
	Sound.hushes_builds = was
	Sound.apply_volumes()


## world.gd with nothing of the world built: what a build's hush asks of it.
class BareWorld extends World:
	func _ready() -> void:
		hud = Hud.new()
		hud.root = CanvasLayer.new()
		add_child(hud)
		add_child(hud.root)
		crossing = Crossing.new()
		crossing.world = self
		add_child(crossing)
		arrival = Arrival.new()
		arrival.world = self
		add_child(arrival)

	func _process(_delta: float) -> void:
		pass

	func _unhandled_input(_event: InputEvent) -> void:
		pass


## PIX-438: the hero has gone into the door before the place changes, so the
## dissolve's picture doesn't show them standing in it, and is back after.
func test_the_hero_is_gone_into_the_door_before_the_place_changes() -> void:
	var world: BareWorld = add_child_autofree(BareWorld.new())
	world.player = add_child_autofree(preload("res://test/bare_hero.gd").new())
	var was: bool = Sound.hushes_builds
	for web: bool in [false, true]:
		Sound.hushes_builds = web
		var seen: Array = []
		world.crossing._through_door(func() -> void: seen.append(world.player.modulate.a))
		await wait_until(func() -> bool: return not seen.is_empty(), 2.0)
		assert_almost_eq(seen[0], 0.0, 0.1, "gone as the place changes, web: %s" % web)
		assert_eq(world.player.modulate.a, 1.0, "back in the new place, web: %s" % web)
	Sound.hushes_builds = was
	Sound.hushed = 0.0
	Sound._hush_left = 0.0
	Sound.apply_volumes()


## PIX-420: a map built where no door is (a scene's place, Lantern Night's
## stalls, a place grown round the hero: World.hushed_build) waits on the
## same hush on the web, the screen held in the dark the new map fades in
## from; a second asked meanwhile is dropped, as a door's. Elsewhere it is
## built at once.
func test_a_map_built_without_a_door_waits_on_the_hush_too() -> void:
	var world: BareWorld = add_child_autofree(BareWorld.new())
	var dark := func() -> int: return world.hud.root.get_children().filter(func(node: Node) -> bool: return node.has_meta("fade")).size()
	var was: bool = Sound.hushes_builds
	Sound.hushes_builds = false
	assert_true(await world.hushed_build(), "built at once off the web")
	assert_eq(Sound.hushed, 0.0, "nothing hushed there")
	assert_eq(dark.call(), 0, "nor darkened")
	Sound.hushes_builds = true
	var built: Array = []
	var build := func() -> void:
		if await world.hushed_build():
			built.append([Sound.hushed, dark.call()])
	build.call()
	assert_eq(built, [], "on the web not at once")
	assert_eq(dark.call(), 1, "the screen dark while it waits")
	assert_false(await world.hushed_build(), "a second asked meanwhile is dropped")
	await wait_until(func() -> bool: return not built.is_empty(), 2.0)
	assert_eq(built.size(), 1, "built once")
	assert_lt(built[0][0], 0.0, "under the music's hush")
	assert_eq(built[0][1], 1, "in the dark")
	await wait_process_frames(1)
	assert_eq(dark.call(), 0, "gone after the build's frame, under the new map's fade-in")
	Sound.hushes_builds = was
	Sound.hushed = 0.0
	Sound._hush_left = 0.0
	Sound.apply_volumes()


## PIX-420 review: a story's build (the dawn, the ending, the morning after
## the Night of Bells: World.hushed_build(true)) asked while a change of
## place holds the hush isn't dropped, the story having moved on: it waits
## for that change to end, then hushes and builds. Off the web too, behind a
## dark fade (_through_dark holds `passing` there).
func test_a_story_build_waits_out_a_change_of_place() -> void:
	var world: BareWorld = add_child_autofree(BareWorld.new())
	var was: bool = Sound.hushes_builds
	var built: Array[String] = []
	var build := func(what: String, must: bool) -> void:
		if await world.hushed_build(must):
			built.append(what)
	Sound.hushes_builds = true
	build.call("door", false)
	build.call("story", true)
	assert_false(await world.hushed_build(), "a door's asked meanwhile is still dropped")
	await wait_until(func() -> bool: return built.size() == 2, 2.0)
	assert_eq(built, ["door", "story"] as Array[String], "the story's built after the change under way, not dropped")
	Sound.hushes_builds = false
	world.crossing.passing = true
	build.call("dawn", true)
	await wait_process_frames(3)
	assert_eq(built.size(), 2, "not built while the dark fade runs")
	world.crossing.passing = false
	await wait_until(func() -> bool: return built.size() == 3, 1.0)
	assert_eq(built[-1], "dawn", "built once it has")
	Sound.hushes_builds = was
	Sound.hushed = 0.0
	Sound._hush_left = 0.0
	Sound.apply_volumes()


## Its camera: it only says whose it is.
class Rig extends CameraRig:
	func take_back() -> void:
		follows = true


## The world as the board's and the post's close and the morning after the
## Night of Bells find it (Stage.after_board, Stage.after_post, Night._day):
## its map, the hero's cell, the hushes asked (`must` or not), given or
## dropped (a story's never is: World.hushed_build), and each place drawn,
## with the way it was come to (World.go, PIX-500).
class BoardWorld extends "res://test/bare_world.gd":
	var hush_given := true
	var asked: Array[bool] = []
	var drawn: Array = []

	func _init() -> void:
		map = MapData.new()
		player_cell = Vector2i(43, 27)
		camera_rig = Rig.new()
		camera_rig.follows = false
		messages = Said.new()

	func hushed_build(must := false) -> bool:
		asked.append(must)
		return hush_given or must

	func load_map(id: String) -> MapData:
		var next := MapData.new()
		next.id = id
		return next

	func go(place: MapData, at: Vector2i, how: int, _turning := Callable()) -> bool:
		drawn.append([place.id, at, how])
		return true


## The hero's map drawn again unseen (Arrival.draw_grown), given or not.
class Grown extends Arrival:
	var given := true
	var asked := 0
	var begun := 0

	func draw_grown() -> bool:
		asked += 1
		return given

	func begin_grown() -> void:
		begun += 1


## The hero free to have their own map drawn again round them.
class Walks extends Crossing:
	func walks_on() -> bool:
		return true


class Said extends Messages:
	var lines: Array = []

	func log_lines(more: Array, _later := false, _here := false) -> void:
		lines.append_array(more)


## A place grown round the hero (back from the board with something built, a
## piece of post that grew a hub) is drawn again with no dark and no door, then
## told; and while a change of place holds the hero, neither: its news waits.
## (Until 2026-12-30 it came in from a dark, after the music's hush, and Tom
## found the town blinking at each thing he bought.)
func test_the_town_after_the_board_is_drawn_again_with_no_dark() -> void:
	var world: BoardWorld = autofree(BoardWorld.new())
	var grown := Grown.new()
	world.arrival = autofree(grown)
	world.harness = true
	world.map.id = "town"
	var stage: Stage = autofree(Stage.new())
	stage.world = world
	var kept: Array[String] = GameState.reveals.duplicate()
	GameState.reveals.assign(["the_inn"])
	# PIX-504: the game quit with the board open, its ledger leaving the tree
	# after the world has.
	await stage.after_board()
	assert_eq(grown.asked, 0, "no town drawn on a world out of the tree")
	add_child(world)
	grown.given = false
	await stage.after_board()
	assert_eq([grown.asked, GameState.reveals.size()], [1, 1], "gone elsewhere meanwhile: told as they come back")
	grown.given = true
	await stage.after_board()
	assert_eq([grown.asked, GameState.reveals.size()], [2, 0], "told once it is drawn")
	# A work paid for is begun for its tour to bring in; with no tour (a
	# harness run's), it is drawn all the same.
	world.crossing = autofree(Walks.new())
	GameState.reveals.assign(["project:the_inn"])
	await stage.after_board()
	assert_eq([grown.begun, grown.asked, GameState.reveals.size()], [1, 3, 0], "no tour, and the work is there")
	GameState.reveals.assign(kept)
	var post: PostState = GameState.post
	GameState.post = PostState.new()
	Routes.tally(GameState.post, "saltmere", "bram", int(Hubs.marks()[0]))
	world.map.id = "saltmere"
	await stage.after_post()
	GameState.post = post
	assert_eq(grown.asked, 4, "a hub grown by the post the same way")
	assert_eq([world.asked, world.drawn], [[], []], "and neither through a dark")


## PIX-420 review: the morning after the Night of Bells is the story's: its
## day begun (questing.bells_day), the square is drawn whatever change of
## place holds the hush, as a story's build (World.hushed_build(true)
## waits it out), never dropped.
func test_the_morning_after_the_night_of_bells_is_never_dropped() -> void:
	var world: BoardWorld = autofree(BoardWorld.new())
	world.hush_given = false
	var night: Night = autofree(Night.new())
	night.world = world
	var kept := {}
	for section: String in ["hero", "pack", "settlement", "progression", "world", "slot", "dirty"]:
		kept[section] = GameState.get(section)
	var lent: Node = autofree(preload("res://scripts/state/game_state.gd").new())
	lent.new_game("Robin", "warrior")
	for section: String in ["hero", "pack", "settlement", "progression", "world"]:
		GameState.set(section, lent.get(section))
	GameState.slot = GameState.NO_SLOT
	await night._day()
	for section: String in kept:
		GameState.set(section, kept[section])
	assert_eq(world.asked, [true], "the hush asked as a story's")
	assert_eq(world.drawn, [["town", Town.square() + Vector2i(0, 4), Passage.CUT]], "the square come to though a change of place held the hush")
	assert_eq(world.messages.lines.size(), 2, "the day's line said, and the fountain's")
	assert_true(world.camera_rig.follows)


## PIX-411: a place's music is taken up where it was left; a fight's starts
## from its top.
func test_a_place_takes_its_music_up_where_it_left_it() -> void:
	Sound.stop_music()
	Sound._resume_at.clear()
	Sound.play_track("town")
	Sound._music.seek(5.0)
	Sound.play_track("battle")
	assert_almost_eq(float(Sound._resume_at.get("town", 0.0)), 5.0, 0.5, "where the town's music was")
	assert_almost_eq(Sound._music.get_playback_position(), 0.0, 0.5, "the fight from its top")
	Sound._fade.custom_step(Sound.CROSSFADE_S + 0.1)
	assert_almost_eq(Sound._music.volume_db, Sound._music_level("battle"), 0.01, "the fight in at its level")
	Sound.play_track("town")
	assert_false(Sound._resume_at.has("battle"), "a fight isn't taken up again")
	assert_almost_eq(Sound._music.get_playback_position(), 5.0, 0.5, "the town's again from there")
	assert_true(Sound._fading.playing, "the fight fading as the town comes in, together")
	# Halfway, the two together at the music's full power: no dip.
	Sound._fade.custom_step(Sound.CROSSFADE_S / 2.0)
	var rising := db_to_linear(Sound._music.volume_db - Sound._music_level("town"))
	var falling := db_to_linear(Sound._fading.volume_db - Sound._music_level("battle"))
	assert_almost_eq(rising * rising + falling * falling, 1.0, 0.02, "the crossfade holds its power halfway")
	Sound._fade.custom_step(Sound.CROSSFADE_S)
	assert_false(Sound._fading.playing, "the fight gone once the town is in")
	Sound.stop_music()
	Sound._resume_at.clear()


## PIX-416 review: the music streams on the web too, where a sample is
## decoded whole at its first play, kept for good and looped from its start.
func test_the_music_streams() -> void:
	for player: AudioStreamPlayer in [Sound._music, Sound._fading]:
		assert_eq(player.playback_type, AudioServer.PLAYBACK_TYPE_STREAM)


## A track with an intro loops from its loopBegin, not from the top (PIX-411).
func test_a_track_with_an_intro_loops_from_its_loop_begin() -> void:
	Sound.withheld = true
	var name := "title"
	var tracks: Dictionary = Sound._doc["tracks"]
	var was: Dictionary = tracks[name].duplicate()
	tracks[name]["loopBegin"] = 2.0
	Sound.track = ""
	Sound.play_track(name)
	var stream: AudioStreamWAV = Sound._music.stream
	assert_eq(stream.loop_begin, roundi(2.0 * stream.mix_rate), "the loop starts after the intro")
	tracks[name] = was
	stream.loop_begin = 0
	Sound.stop_music()



## PIX-504: only a harness run let go of its sounds before quitting; a
## window closed on a sound still playing left its stream "still in use at
## exit". The close is now the game's to answer, after the same farewell.
func test_a_closed_window_waits_for_every_sound_to_be_let_go() -> void:
	assert_false(get_tree().auto_accept_quit, "the close is the game's to answer")
	var sound: Node = preload("res://scripts/sound.gd").new()
	add_child_autofree(sound)
	sound.play("door")
	var players := sound.find_children("*", "AudioStreamPlayer", false, false)
	assert_true(players.any(func(player: AudioStreamPlayer) -> bool: return player.playing), "a sound playing at the close")
	await sound.farewell()
	get_tree().paused = false
	assert_true(sound.released, "none played after")
	for player: AudioStreamPlayer in players:
		assert_false(player.playing or player.stream != null, "%s let go" % player.bus)


## PIX-518: the web build starts without the packs' audio and mounts it when
## it lands. Until then a slot plays the game's own; a pack landing with no
## track for the music playing changes nothing playing; after it the next
## take and the next change of track are the packs', the bundle's track from
## its start.
func test_a_pack_landing_without_the_playing_track_changes_nothing_playing() -> void:
	var before := _before_the_packs()
	assert_eq(Sound.heard_as("coast"), "world", "not here yet: the game's own")
	assert_eq(Sound.takes_of("ui_tick"), ["blip/tick"])
	Sound.play_track("world")
	Sound._resume_at["town"] = 3.0
	var playing := Sound._music
	var stream := playing.stream
	Sound._land({"ui_tick": ["sfx/hurt"]}, {"town": LANDED})
	assert_eq(Sound.takes_of("ui_tick"), ["sfx/hurt"], "the next take is the packs'")
	assert_true(Sound._music == playing and playing.stream == stream and playing.playing, "what plays plays on")
	assert_eq(Sound.report()["music"], "world.wav")
	assert_false(Sound._resume_at.has("town"), "the bundle's from its start")
	Sound.play_track("town")
	assert_eq(Sound.report()["music"], "landed.ogg", "the next change of track the bundle's")
	assert_false(Sound.mount("user://no_such.pck"), "a pack that didn't come")
	_after_the_packs(before)


## PIX-552: the title began on the game's own tune, the bundle's landed
## after it and no change of track followed, so the web's title played the
## old theme for good. A pack landing with the track for the music playing
## crossfades to it from its start, the old tune still under it: no cut.
func test_a_landed_pack_crossfades_the_playing_slot_to_the_bundles_track() -> void:
	var before := _before_the_packs()
	Sound.play_track("title")
	Sound._music.seek(5.0)
	await wait_seconds(0.2)
	var own := Sound._music
	assert_gt(own.get_playback_position(), Sound.JUST_BEGUN_S, "the game's own title well begun")
	Sound._land({}, {"title": LANDED})
	assert_eq(Sound.report(), {"track": "title", "music": "landed.ogg", "fading": "title.wav", "paidEvents": 0, "paidTracks": 1}, "the bundle's over the game's own")
	assert_true(Sound._music.stream is AudioStreamOggVorbis and (Sound._music.stream as AudioStreamOggVorbis).loop, "round and round, as a track")
	assert_lt(Sound._music.get_playback_position(), 0.2, "from its start")
	await wait_seconds(Sound.TAKEOVER_S - 0.5)
	assert_true(own.playing, "still crossfading: about %.1f s" % Sound.TAKEOVER_S)
	await wait_seconds(0.8)
	assert_eq(Sound.report()["fading"], "", "then the bundle's alone")
	# The other tracks' pack lands after: the title's is no longer new.
	var bundled := Sound._music
	Sound._land({}, {"title": LANDED, "town": LANDED})
	assert_true(Sound._music == bundled and bundled.playing and Sound.report()["fading"] == "", "a later pack doesn't start it over")
	_after_the_packs(before)


## PIX-552: a tune that has only just begun is replaced in a plain fade, not
## heard twice over.
func test_a_tune_just_begun_gives_way_at_once() -> void:
	var before := _before_the_packs()
	Sound.play_track("title")
	var own := Sound._music
	Sound._land({}, {"title": LANDED})
	assert_eq(Sound.report()["music"], "landed.ogg")
	await wait_seconds(Sound.FADE_S + 0.3)
	assert_false(own.playing, "the game's own gone in %.2f s" % Sound.FADE_S)
	_after_the_packs(before)


## PIX-552: any slot, a place heard as its fallback's and a story theme too.
func test_a_landed_pack_takes_over_a_shared_tune_and_a_story_theme() -> void:
	var before := _before_the_packs()
	Sound.play_track("coast")
	assert_eq(Sound.report()["music"], "world.wav", "the coast on the Reach's tune")
	Sound._land({}, {"world": LANDED})
	assert_eq([Sound.report()["music"], Sound._heard], ["landed.ogg", "world"], "the bundle's Reach under the coast")
	var reach := Sound._music
	Sound._land({}, {"world": LANDED, "coast": LANDED})
	assert_true(Sound._music != reach and Sound._heard == "coast", "then the coast's own")
	Sound.stop_music()
	Sound._land({}, {})
	Sound.play_theme("dawn", "town")
	Sound._land({}, {"theme_dawn": LANDED})
	assert_eq([Sound.track, Sound.report()["music"]], ["theme:dawn", "landed.ogg"], "the theme in the bundle's dress")
	assert_false((Sound._music.stream as AudioStreamOggVorbis).loop, "once through")
	assert_eq(Sound._after_theme, "town", "handing over as it would have")
	_after_the_packs(before)


## PIX-552: the desktop app has the tracks from the start: the title plays
## the bundle's from the first note, nothing is fetched and nothing lands.
func test_the_tracks_here_from_the_start_play_from_the_first_note() -> void:
	var before := _before_the_packs()
	Sound._paid_music = {"title": LANDED}
	Sound.play_track("title")
	assert_eq(Sound.report(), {"track": "title", "music": "landed.ogg", "fading": "", "paidEvents": 0, "paidTracks": 1}, "the bundle's at once, the game's own never started")
	var playing := Sound._music
	Sound._land({}, {"title": LANDED})
	assert_true(Sound._music == playing and Sound.report()["fading"] == "", "the lists read again change nothing")
	assert_null(Sound._pack_fetched, "no pack is fetched off the web")
	assert_eq(Sound.packs_of("retro"), ["title_retro.pck", "sfx.pck", "music_retro.pck"] as Array[String], "on the web the title's track comes first, and only the chosen soundtrack's")
	_after_the_packs(before)


## PIX-573: every launch of the web build played a flash of the game's own
## title tune, then the bundle's. With its pack on its way the title starts
## on nothing, and the bundle's fades in from its start when it lands: the
## game's own is never played.
func test_the_webs_title_waits_in_silence_for_its_pack() -> void:
	var before := _before_the_packs()
	Sound._title_wait = Sound.TITLE_WAIT_S
	Sound.play_track("title")
	await wait_seconds(0.3)
	assert_eq(Sound.report(), {"track": "title", "music": "", "fading": "", "paidEvents": 0, "paidTracks": 0}, "asked for, and silent")
	# The takes' pack first changes nothing: the title's track isn't in it.
	Sound._land({"ui_tick": ["sfx/hurt"]}, {})
	assert_eq(Sound.report()["music"], "", "still waiting")
	Sound._land({}, {"title": LANDED})
	assert_eq(Sound.report(), {"track": "title", "music": "landed.ogg", "fading": "", "paidEvents": 0, "paidTracks": 1}, "the bundle's alone: the game's own never played")
	assert_lt(Sound._music.get_playback_position(), 0.2, "from its start")
	assert_lt(Sound._music.volume_db, -40.0, "faded in")
	assert_true((Sound._music.stream as AudioStreamOggVorbis).loop, "round and round, as a track")
	assert_false(Sound._waiting, "the wait over")
	_after_the_packs(before)


## PIX-573: the pack not here after the wait (a slow line), the game's own
## title fades in; landing later still, the bundle's takes over as PIX-552
## had it. A pack that didn't come at all (offline) ends the wait at once.
func test_the_title_falls_back_on_its_own_tune_after_the_wait() -> void:
	var before := _before_the_packs()
	Sound._title_wait = 0.2
	Sound.play_track("title")
	assert_eq(Sound.report()["music"], "", "waiting")
	await wait_seconds(0.4)
	assert_eq(Sound.report(), {"track": "title", "music": "title.wav", "fading": "", "paidEvents": 0, "paidTracks": 0}, "the game's own after the wait")
	assert_lt(Sound._music.volume_db, Sound.level_of("music/title") - 1.0, "faded in")
	Sound._land({}, {"title": LANDED})
	assert_eq([Sound.report()["music"], Sound.report()["fading"]], ["landed.ogg", "title.wav"], "the late pack takes over")
	Sound.stop_music()
	Sound._land({}, {})
	Sound._title_wait = Sound.TITLE_WAIT_S
	Sound.play_track("title")
	Sound._pack_came(["title_orchestral.pck", null])
	assert_eq([Sound.report()["music"], Sound._title_wait], ["title.wav", 0.0], "no pack to wait for: the game's own at once")
	# Another track asked for meanwhile is never held.
	Sound.stop_music()
	Sound._title_wait = Sound.TITLE_WAIT_S
	Sound.play_track("title")
	Sound.play_track("town")
	assert_eq([Sound.report()["music"], Sound._waiting], ["town.wav", false], "a place's track plays at once")
	_after_the_packs(before)


## A track as a pack lands it: the test's own two seconds of Ogg.
const LANDED := {"path": "res://test/fixtures/landed.ogg", "loopBegin": 0.0}


## Sound as the web build starts, no pack landed and nothing held back;
## what it had, for `_after_the_packs`.
func _before_the_packs() -> Array:
	var before := [Sound._paid, Sound._paid_music, Sound.withheld]
	Sound.stop_music()
	Sound.withheld = false
	Sound._land({}, {})
	return before


func _after_the_packs(before: Array) -> void:
	Sound.stop_music()
	Sound._paid = before[0]
	Sound._paid_music = before[1]
	Sound.withheld = before[2]
	Sound._title_wait = 0.0
	Sound._resume_at.clear()

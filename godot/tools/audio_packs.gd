extends SceneTree
## The web build's audio packs (PIX-518): the packs' takes (sfx.pck) and,
## for each soundtrack (Options: Soundtrack), its title's track and the
## opening's score (title_orchestral.pck, title_retro.pck; PIX-552, PIX-575:
## small and fetched first, the title being the first thing heard and New
## Game a click from it) and its other tracks (music_orchestral.pck,
## music_retro.pck) as Godot imported them, each in a pack of its own beside
## the page. A soundtrack's packs hold all it plays, the slots that are the
## same in both too, so a player fetches only the one chosen. The Web
## preset leaves them out of index.pck (its exclude_filter), so the game
## starts without waiting on 50 MB of audio;
## Sound fetches these once it runs and mounts them (`Sound.packs_of`, `mount`).
## Run after the import, before or after the export; without the paid audio
## installed it writes nothing. The packs hold paid audio: they ship in the
## built site only, never in this repo (godot/export/ is git-ignored).
##
##   godot --headless --audio-driver Dummy --path godot -s tools/audio_packs.gd [-- <out>]
##
## <out> is the export's folder (export/web by default).

const PAID := "res://assets/audio/paid"
## The soundtracks, as GameSettings.SOUNDTRACKS names them, and the takes'
## pack, as `Sound.SFX_PACK`.
const SOUNDTRACKS: Array[String] = ["orchestral", "retro"]
const SFX_PACK := "sfx.pck"
## A soundtrack's title pack holds the title's track and the opening's score
## (the "title" and "theme_opening" slots: New Game is a click away from the
## title, and its scene is cut to that score, PIX-575), its music pack every
## other.
const TITLE: Array[String] = ["title", "theme_opening"]


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "export/web"
	if not DirAccess.dir_exists_absolute(PAID):
		print("no paid audio installed: no packs")
		quit()
		return
	DirAccess.make_dir_recursive_absolute(out)
	var packs := {SFX_PACK: [] as Array[String]}
	for file in DirAccess.get_files_at(PAID):
		if file.get_extension() == "wav":
			packs[SFX_PACK].append(PAID.path_join(file))
	# music.json (tools/music_prep.py): "tracks" is the retro soundtrack and the
	# slots both play, "orchestral" each other slot's orchestral twin.
	var listed: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PAID.path_join("music.json")))
	for soundtrack in SOUNDTRACKS:
		for slot: String in listed["tracks"]:
			var twin: Dictionary = listed.get("orchestral", {}).get(slot, {}) if soundtrack == "orchestral" else {}
			var pack := "%s_%s.pck" % ["title" if slot in TITLE else "music", soundtrack]
			if not packs.has(pack):
				packs[pack] = [] as Array[String]
			packs[pack].append(PAID.path_join(str(twin.get("file", listed["tracks"][slot]["file"]))))
	for pack: String in packs:
		var files: Array[String] = packs[pack]
		if files.is_empty():
			continue
		var packer := PCKPacker.new()
		var failed := packer.pck_start(out.path_join(pack))
		for file in files:
			# A sound is its .import, which names what the import made of it.
			var made := ConfigFile.new()
			failed = failed if failed != OK else made.load(file + ".import")
			var path := str(made.get_value("remap", "path", ""))
			for part: String in [file + ".import", path]:
				failed = failed if failed != OK else packer.add_file(part, part)
		failed = failed if failed != OK else packer.flush()
		if failed != OK:
			printerr("%s: %s (was the project imported?)" % [pack, error_string(failed)])
			quit(1)
			return
		print("%s: %d sounds, %.1f MiB" % [pack, files.size(), FileAccess.get_size(out.path_join(pack)) / 1048576.0])
	quit()

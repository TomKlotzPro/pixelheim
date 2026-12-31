class_name GameSettings
## areas: screen
## Device preferences (src/app/settings.ts), deliberately NOT part of the save
## so they never travel inside a save code: volumes (applied once audio lands,
## PIX-128), the CRT scanlines, fullscreen, reduced motion and key bindings.
## The web's renderer choice did not survive the port.

const SECTION := "settings"
## The soundtracks, the default first: Leohpaz's orchestral recordings, and
## his retro ones of the same tunes (Options: Soundtrack).
const SOUNDTRACKS: Array[String] = ["orchestral", "retro"]

var path := "user://settings.cfg"
## 0..1
var music_volume := 0.7
## Which of the bundle's two recordings the music plays (SOUNDTRACKS).
var soundtrack: String = SOUNDTRACKS[0]
## 0..1
var sfx_volume := 0.7
## 0..1: the weather, birds and fire, on a slider of its own (PIX-411).
var ambience_volume := 0.7
var reduce_motion := false
var muted := false
var scanlines := false
var fullscreen := false
## Rebound primary keys: action -> physical keycode (Controls).
var bindings := {}
## The save slot Continue resumes.
var last_slot := 1
## The newest version whose notes were read (What's new), so the title can
## flag a new one (hasUnseenChanges); "" before any.
var seen_version := ""
## The version whose shaders this computer has drawn once and keeps
## (ShaderWarm): its launch waits for them no more.
var drawn_version := ""
## How the pack lists what it holds (InventoryState.SORTS).
var pack_sort := "kind"
## The frame the last postcard was put in (Postcards.FRAMES).
var postcard_frame := "plain"
## Accessibility (PIX-160): what's read in the big type, attack marks in
## hazard stripes, and the first-time hints (with the ones already given).
var large_text := false
var clear_warnings := false
## Bright things bloom softly (PIX-222).
var glow := true
## The lamps and fires cast shadows at night (PIX-490), off by default since
## 2026-11-18: the long wedges read as a field of view (Tom). Kept under
## `night_shadows`, so an older file's `shadows` takes the new default.
var shadows := false
## The lamps and the lantern shape the art they light (PIX-528): on by
## default since PIX-546, the depth shaped from the art's forms (PIX-529).
var relief := true
## The lights' rim on what stands (PIX-531, PIX-545): the lamps', the moon's,
## the lightning's and the lit inner edge, all through LightRig.rim_on.
var rim := true
## Lightning flashes (PIX-491): off, a strike is one slow soft brightening,
## as it is with Reduce motion.
var flashes := true
var hints := true
var hints_seen: Array[String] = []
## Quest marks over people, and where the active step leads (PIX-240).
var quest_marks := true
## All the HUD always shown: its skills and potions never rest in calm play
## (HudSlots.rests), nor the Next line in a fight (HudNext.fade_line).
var hud_always := false
## The language the game speaks (PIX-195): a Text.LANGUAGES code, or ""
## to follow the system's.
var language := ""
## Harness runs read the player's settings but never write them.
var read_only := false


func _init(file_path := "user://settings.cfg") -> void:
	path = file_path


func load_file() -> void:
	# A phone reads at arm's length (PIX-214): large text unless told otherwise.
	large_text = Touch.enabled()
	relief = default_relief()
	var config := ConfigFile.new()
	if config.load(path) != OK:
		return
	music_volume = clampf(config.get_value(SECTION, "music_volume", music_volume), 0.0, 1.0)
	var kept := str(config.get_value(SECTION, "soundtrack", soundtrack))
	soundtrack = kept if kept in SOUNDTRACKS else soundtrack
	sfx_volume = clampf(config.get_value(SECTION, "sfx_volume", sfx_volume), 0.0, 1.0)
	ambience_volume = clampf(config.get_value(SECTION, "ambience_volume", ambience_volume), 0.0, 1.0)
	reduce_motion = config.get_value(SECTION, "reduce_motion", reduce_motion)
	last_slot = config.get_value(SECTION, "last_slot", last_slot)
	scanlines = config.get_value(SECTION, "scanlines", scanlines)
	muted = config.get_value(SECTION, "muted", muted)
	fullscreen = config.get_value(SECTION, "fullscreen", fullscreen)
	seen_version = str(config.get_value(SECTION, "seen_version", seen_version))
	drawn_version = str(config.get_value(SECTION, "drawn_version", drawn_version))
	pack_sort = str(config.get_value(SECTION, "pack_sort", pack_sort))
	postcard_frame = str(config.get_value(SECTION, "postcard_frame", postcard_frame))
	large_text = config.get_value(SECTION, "large_text", large_text)
	clear_warnings = config.get_value(SECTION, "clear_warnings", clear_warnings)
	glow = config.get_value(SECTION, "glow", glow)
	shadows = config.get_value(SECTION, "night_shadows", shadows)
	relief = config.get_value(SECTION, "relief", relief)
	rim = config.get_value(SECTION, "rim", rim)
	flashes = config.get_value(SECTION, "flashes", flashes)
	hints = config.get_value(SECTION, "hints", hints)
	quest_marks = config.get_value(SECTION, "quest_marks", quest_marks)
	hud_always = config.get_value(SECTION, "hud_always", hud_always)
	language = str(config.get_value(SECTION, "language", language))
	hints_seen.assign(config.get_value(SECTION, "hints_seen", []))
	var saved: Variant = config.get_value(SECTION, "bindings", {})
	bindings = {}
	if saved is Dictionary:
		for action: String in saved:
			if Controls.BINDABLE.has(action):
				bindings[action] = int(saved[action])


## Light relief's default, for a player with no settings file or one from
## before the option: on (PIX-546). A file that says keeps what it says.
static func default_relief() -> bool:
	return true


func save_file() -> void:
	if read_only:
		return
	var config := ConfigFile.new()
	config.set_value(SECTION, "music_volume", music_volume)
	config.set_value(SECTION, "soundtrack", soundtrack)
	config.set_value(SECTION, "sfx_volume", sfx_volume)
	config.set_value(SECTION, "ambience_volume", ambience_volume)
	config.set_value(SECTION, "reduce_motion", reduce_motion)
	config.set_value(SECTION, "last_slot", last_slot)
	config.set_value(SECTION, "scanlines", scanlines)
	config.set_value(SECTION, "muted", muted)
	config.set_value(SECTION, "fullscreen", fullscreen)
	config.set_value(SECTION, "seen_version", seen_version)
	config.set_value(SECTION, "drawn_version", drawn_version)
	config.set_value(SECTION, "pack_sort", pack_sort)
	config.set_value(SECTION, "postcard_frame", postcard_frame)
	config.set_value(SECTION, "large_text", large_text)
	config.set_value(SECTION, "clear_warnings", clear_warnings)
	config.set_value(SECTION, "glow", glow)
	config.set_value(SECTION, "night_shadows", shadows)
	config.set_value(SECTION, "relief", relief)
	config.set_value(SECTION, "rim", rim)
	config.set_value(SECTION, "flashes", flashes)
	config.set_value(SECTION, "language", language)
	config.set_value(SECTION, "hints", hints)
	config.set_value(SECTION, "quest_marks", quest_marks)
	config.set_value(SECTION, "hud_always", hud_always)
	config.set_value(SECTION, "hints_seen", hints_seen)
	config.set_value(SECTION, "bindings", bindings)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	config.save(path)

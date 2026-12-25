class_name TentArt
## areas: field town travel combat
## The tents people and packs sleep in, one to each folk, pitched in the
## world. Ours, drawn by tools/tents/draw.py into assets/tents: one flat
## triangle in four cloths stood for every camp (Tom: « je les trouve pas
## belles »); now who sleeps there decides the tent, so a camp says whose it
## is before its pack is seen.
##
## A picture is 48x48: its last row its ground line, the two cells it stands
## on its columns 8 to 39, its pegs, ropes and small things past them. What
## tents.json says of each, in its pixels: the cloth the wind moves ("flaps",
## each from its top row), its lantern ("lamp") and its smoke hole ("smoke"),
## null without, its doorway's columns ("door"), and how "wide" and "tall" it
## stands, for its shadow. `<name>_lit` is what shines of it at night.

const ART := "res://assets/tents/%s.png"
const TILE := MapView.TILE
## Its picture's top left, from its west cell's.
const AT := Vector2(-8, -32)
## How far a flap's foot goes in the wind, in pixels (MapLayer.sway).
const FLAP := 1.5
## Whose tent each kind that camps pitches. Any other is a beast (a slime, a
## wolf, a crab, a wyvern) or a golem, which pitches none: it squats in one
## a traveller left, under snow on the SNOWY maps.
const SLEEPERS := {
	"goblin": "goblin", "goblin_digger": "goblin_mine", "goblin_spear": "goblin_mine", "orc": "orc", "troll": "troll",
	"skeleton": "grave", "ghost": "grave",
	"pirate": "pirate", "pirate_gunner": "pirate", "pirate_captain": "pirate",
	"turncoat": "bandit", "turncoat_bowman": "bandit", "cutthroat": "bandit",
	"yeti": "yeti", "wendigo": "yeti",
}
const SNOWY := ["frostgate", "mountain_road"]
## How much of its night's light shows: whole, the desktop's bloom burnt the
## inside of Sela's to white, her pots with it.
const LIT := Color(0.88, 0.88, 0.88)
## Its lantern's light on the ground before its door: how wide and deep, and
## how strong at its heart. Paint, not a light (PIX-221: no camp adds one).
const SPILL := Vector2(52, 28)
const SPILL_PEAK := 0.3

static var _about := {}
static var _spill: Texture2D


## What tents.json says of `name`'s tent, {} for what is no tent.
static func about(name: String) -> Dictionary:
	if _about.is_empty():
		_about = JSON.parse_string(FileAccess.get_file_as_string("res://assets/tents/tents.json"))
	return _about.get(name, {})


## The tent a pack of `species` sleeps in on map `map_id`.
static func of(species: String, map_id: String) -> String:
	return SLEEPERS.get(species, "traveller_snow" if map_id in SNOWY else "traveller")


## `name`'s tent on `cell` and the one east of it, hung on `root` (on its
## foot): its cloth in the wind and see-through round a hero behind it, its
## shadow, its smoke, and what shines of it at night, lit at its own minute
## of the evening as the huts' windows are (MapView.hut_glows) and out while
## `spawn`'s pack is down (a wild camp's).
static func pitch(view: MapView, root: Node2D, cell: Vector2i, name: String, spawn := "") -> void:
	var facts := about(name)
	var flaps: Array = facts["flaps"]
	var look := {"see": true, "hung": not flaps.is_empty(), "span": 0.0, "reach": 0.0 if flaps.is_empty() else FLAP}
	for i in flaps.size():
		var box: Array = flaps[i]
		look[["part", "part_too"][i]] = Rect2(float(box[0]), float(box[1]), float(box[2]), float(box[3]))
	var ground := Vector2(cell * TILE) - root.position
	var lit := _cloth(name + "_lit", ground, look.merged({"lit": true}))
	lit.self_modulate = LIT
	var glows: Array[Sprite2D] = [lit]
	if facts["lamp"] != null:
		# Under the cloth: only what falls before the tent shows.
		var spill := Sprite2D.new()
		spill.texture = _spilt()
		spill.material = Lights.glow()
		spill.scale = SPILL / spill.texture.get_size()
		spill.position = ground + Vector2(AT.x + (float(facts["door"][0]) + float(facts["door"][1]) + 1.0) / 2.0, TILE)
		root.add_child(spill)
		glows.append(spill)
	root.add_child(_cloth(name, ground, look))
	root.add_child(lit)
	for glow in glows:
		glow.visible = false
		glow.set_meta("cell", cell)
		glow.set_meta("spawn", spawn)
		view.hut_glows.append(glow)
	if facts["smoke"] != null:
		SettlementsLayer._add_smoke_thread(view, Vector2(cell * TILE) + AT + Vector2(float(facts["smoke"][0]), float(facts["smoke"][1])), "camp")
	MapLayer.cast(view, Vector2(cell * TILE) + Vector2(TILE, TILE), float(facts["wide"]), float(facts["tall"]))


## A tent's picture `art`, its origin at the top of its two cells: what
## stands north of it is behind the tent, and seen through it there
## (see_through.gdshaderinc); one beside it is not, and takes no bite of it.
static func _cloth(art: String, ground: Vector2, look: Dictionary) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = load(ART % art) as Texture2D
	sprite.centered = false
	sprite.position = ground
	sprite.offset = AT
	MapLayer.sway(sprite, look)
	return sprite


static func _spilt() -> Texture2D:
	if _spill == null:
		_spill = Lights.glow_texture(int(SPILL.x) / 2, Lights.FIRE, SPILL_PEAK, 4)
	return _spill

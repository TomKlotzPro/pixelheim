class_name TentArt
## areas: field town travel combat
## The tents people and packs sleep in, one to each folk, pitched in the
## world. Ours, drawn by tools/hand/tents.py into WorldArt's "tents": who
## sleeps there decides the tent, so a camp says whose it is before its pack
## is seen.
##
## A tent stands with its foot in the middle of its two cells' lower edge and
## reaches past them at the sides and above. What tents.json says of each, in
## its pixels: the cloth the wind moves ("flaps", a box each from where it
## hangs), its lantern ("lamp") and its smoke hole ("smoke"), null without,
## its way in ("door", a box), and how "wide" and "tall" it stands, for its
## shadow.

const FAMILY := "tents"
const TILE := MapView.TILE
## How far a flap's foot goes in the wind, in pixels (MapLayer.sway).
const FLAP := 1.5
## Whose tent each kind that camps pitches. Any other is a beast (a slime, a
## wolf, a crab, a wyvern) or a golem, which pitches none: it squats in one
## a traveller left, under snow in the Frostgate.
const SLEEPERS := {
	"goblin": "goblin", "goblin_digger": "goblin_mine", "goblin_spear": "goblin_mine", "orc": "orc", "troll": "troll",
	"skeleton": "grave", "ghost": "grave",
	"pirate": "pirate", "pirate_gunner": "pirate", "pirate_captain": "pirate",
	"turncoat": "bandit", "turncoat_bowman": "bandit", "cutthroat": "bandit",
	"yeti": "yeti", "wendigo": "yeti",
}
const SNOWY := "frostgate"
## How much of its night's light shows: whole, the desktop's bloom burnt the
## inside of Sela's to white, her pots with it.
const LIT := Color(0.88, 0.88, 0.88)
## Its lantern's light on the ground before its door: how far past the door's
## sides (both together) and how deep, and how strong at its heart. Paint, not
## a light (PIX-221: no camp adds one).
const SPILL := Vector2(32, 30)
const SPILL_PEAK := 0.3

static var _spill: Texture2D


## What tents.json says of `name`'s tent, {} for what is no tent (a camp's
## fire, log and bedroll are drawn on the same sheet: HamletArt).
static func about(name: String) -> Dictionary:
	var facts := WorldArt.about(FAMILY, name)
	return facts if facts.has("door") else {}


## Every tent there is.
static func names() -> Array:
	return WorldArt.named(FAMILY).filter(func(name: String) -> bool: return not about(name).is_empty())


## Where its picture's top left goes, from the top left of its west cell.
static func corner(name: String) -> Vector2:
	return Vector2(TILE, TILE) - WorldArt.foot(FAMILY, name)


## The tent a pack of `species` sleeps in on map `map_id`.
static func of(species: String, map_id: String) -> String:
	return SLEEPERS.get(species, "traveller_snow" if map_id == SNOWY else "traveller")


## `name`'s tent on `cell` and the one east of it, hung on `root` (on its
## foot): its cloth in the wind, a hero behind it seen through it, its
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
	var at := corner(name)
	var lit := _cloth(name, true, ground, look.merged({"lit": true}))
	lit.self_modulate = LIT
	var glows: Array[Sprite2D] = [lit]
	if facts["lamp"] != null:
		# Under the cloth: only what falls before the tent shows.
		var door: Array = facts["door"]
		var spill := Sprite2D.new()
		spill.texture = _spilt()
		spill.material = Lights.glow()
		spill.scale = Vector2(float(door[2]) + SPILL.x, SPILL.y) / spill.texture.get_size()
		spill.position = ground + Vector2(at.x + float(door[0]) + float(door[2]) / 2.0, TILE)
		root.add_child(spill)
		glows.append(spill)
	root.add_child(_cloth(name, false, ground, look))
	root.add_child(lit)
	for glow in glows:
		glow.visible = false
		glow.set_meta("cell", cell)
		glow.set_meta("spawn", spawn)
		view.hut_glows.append(glow)
	if facts["smoke"] != null:
		SettlementsLayer.add_smoke_thread(view, Vector2(cell * TILE) + at + Vector2(float(facts["smoke"][0]), float(facts["smoke"][1])), "camp")
	MapLayer.cast(view, Vector2(cell * TILE) + Vector2(TILE, TILE), float(facts["wide"]), float(facts["tall"]))


## `name`'s picture, or what shines of it (`lit`), its origin on its root, the
## line it is sorted on: whoever stands behind that is drawn under the tent, and
## seen in it (see_through.gdshaderinc). From the top of its cells, as it was,
## one beside it was under its side and out of sight.
static func _cloth(name: String, lit: bool, ground: Vector2, look: Dictionary) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = WorldArt.texture(FAMILY, name, 0, lit)
	sprite.centered = false
	sprite.position.x = ground.x
	sprite.offset = corner(name) + Vector2(0, ground.y)
	MapLayer.sway(sprite, look)
	return sprite


static func _spilt() -> Texture2D:
	if _spill == null:
		_spill = Lights.glow_texture(26, Lights.FIRE, SPILL_PEAK, 4)
	return _spill

class_name HeroDoll
extends Control
## areas: screen title
## The hero big, in the gear they wear: drawn layers (assets/ui/book/doll/,
## by tools/doll_art.py) laid from back to front on the book's grid: a
## helmet's and an armour's, the weapon's and the shield's shape, gloves and
## boots, each in its item's own colour, as the small hero of the world is
## dressed (HeroArt). It breathes, blinks and its cloak stirs once told to.

const DIR := "doll/"
## The part of the book's page the layers are drawn for, in the art's
## pixels: the doll takes this much room whatever is worn.
const ROOM := Rect2(36, 6, 164, 154)
## A breath, in and out: everything but the boots sinks a pixel of the art,
## the head a moment after the body.
const BREATH_S := 2.6
const NOD_S := 0.12
## How long the eyes stay shut, and how many breaths between two blinks.
const BLINK_S := 0.12
const BLINK_EVERY := 2

## The helmets and the armours by the name of their drawing (head/, body/ of
## doll.json, tools/doll_art.py), the clothes each class set out in, and
## nobody's.
const HEADS := {
	"leather_cap": "Archer-Leather",
	"iron_helm": "Guard-Iron",
	"wyrm_visor": "Warrior-Wyrm",
	"greymaw_hood": "Archer-Greymaw",
	"oilskin_hood": "Archer-Oilskin",
	"blackiron_helm": "Warrior-Blackiron",
	"warden_helm": "Guard-Warden",
	"frost_hood": "Mage-Frost",
	"brakemans_cap": "Archer-Brakeman",
	"rolfs_nightcap": "Archer-Purple",
}
const BODIES := {
	"leather_armor": "Archer-Leather",
	"traveler_cloak": "Archer-Traveler",
	"shadow_cloak": "Archer-Shadow",
	"mage_robe": "Mage-Midnight",
	"iron_armor": "Soldier-Iron",
	"scaled_mail": "Warrior-Scaled",
	"runic_armor": "Guard-Runic",
	"city_plate": "Warrior-Gilded",
	"oilskin_coat": "Archer-Oilskin",
	"blackiron_plate": "Warrior-Blackiron",
	"warden_hauberk": "Guard-Warden",
	"frostweave_robe": "Mage-Frost",
	"knights_mail": "Guard-Knight",
	"ranger_jerkin": "Archer-Ranger",
	"silkweave_robe": "Mage-Silk",
	"resignation_mail": "Soldier-Blue",
	"nobodys_cloak": "Mage-Cyan",
}
const OWN := {
	"warrior": "Own-Warrior",
	"mage": "Own-Mage",
	"rogue": "Own-Rogue",
	"cleric": "Own-Cleric",
	"ranger": "Own-Ranger",
	"paladin": "Own-Paladin",
	"necromancer": "Own-Necromancer",
}
const PLAIN := "Human-Worker-Red"

static var _doc := {}
var _sinks: Array[Control] = []
var _head: Array[Control] = []
## The cloak, or the scarf's end: what the wind moves, a pixel over and back.
var _wind: Array[Control] = []
var _lids: TextureRect
var _breath: Tween


func _init() -> void:
	custom_minimum_size = ROOM.size * Book.PX
	mouse_filter = Control.MOUSE_FILTER_IGNORE


static func doc() -> Dictionary:
	if _doc.is_empty():
		_doc = JSON.parse_string(FileAccess.get_file_as_string(Book.DIR + DIR + "doll.json"))
	return _doc


## Dressed in `worn` (slot -> item id, and whose: Figures.clad).
func wear(worn: Dictionary) -> void:
	Layout.clear(self)
	_sinks.clear()
	_head.clear()
	_wind.clear()
	for layer in layers(worn):
		var piece := _piece(layer["name"])
		piece.modulate = layer["tint"]
		var name: String = layer["name"]
		if name.ends_with("_wind"):
			_wind.append(piece)
		elif name.begins_with("head/"):
			_head.append(piece)
		elif not name.begins_with("feet/"):
			_sinks.append(piece)
	_lids = _piece("blink")
	_lids.visible = false
	_head.append(_lids)
	# Dressed while it breathes, the new pieces breathe from where they stand.
	if _breath != null:
		breathe()


func _piece(layer: String) -> TextureRect:
	var at: Array = doc()["at"][layer]
	var piece := Book.drawn(Book.texture(DIR + layer), Vector2(at[0], at[1]) - ROOM.position)
	add_child(piece)
	return piece


## What `worn` is drawn with, by the names doll.json's layers are made of.
static func shapes(worn: Dictionary) -> Dictionary:
	return {
		"head": HEADS.get(worn.get("head", ""), PLAIN),
		"body": BODIES.get(worn.get("body", ""), OWN.get(worn.get("role", ""), PLAIN)),
		"weapon": Catalog.item(worn.get("weapon", "")).get("sprite", "none"),
		"shield": Catalog.item(worn.get("offhand", "")).get("shape", "none"),
		"hands": "glove" if worn.get("hands", "") != "" else "bare",
		"feet": "boot" if worn.get("feet", "") != "" else "plain",
	}


## The layers `worn` asks for, back to front: {"name", "tint"}. One that
## has no drawing (bare hands hold no weapon) is left out, as doll.json says.
static func layers(worn: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for entry: Dictionary in doc()["order"]:
		var name := String(entry["layer"]).format(shapes(worn))
		if doc()["at"].has(name):
			var tint := Color.WHITE
			if entry.has("tint"):
				tint = Figures.tint_of(Catalog.item(worn.get(entry["tint"], "")), Color.WHITE).lightened(float(entry["lighten"]))
			out.append({"name": name, "tint": tint})
	return out


## Alive on the page: a slow breath and a blink now and then, for as long
## as it is shown; still with Reduce motion.
func breathe() -> void:
	if _breath != null:
		_breath.kill()
	if GameState.settings.reduce_motion:
		return
	var tween := create_tween().set_loops()
	_breath = tween
	for breath in BLINK_EVERY:
		for way: Vector2 in [Vector2.DOWN, Vector2.UP]:
			tween.tween_interval(BREATH_S / 2.0 - 2.0 * NOD_S)
			tween.tween_callback(_shift.bind(_sinks, way))
			tween.tween_interval(NOD_S)
			tween.tween_callback(_shift.bind(_head, way))
			tween.tween_interval(NOD_S)
			tween.tween_callback(_shift.bind(_wind, way.orthogonal()))
	tween.tween_callback(_lids.show)
	tween.tween_interval(BLINK_S)
	tween.tween_callback(_lids.hide)


## `pieces` moved a pixel of the art `way`.
func _shift(pieces: Array[Control], way: Vector2) -> void:
	for piece in pieces:
		piece.position += way * Book.PX

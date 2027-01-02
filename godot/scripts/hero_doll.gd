class_name HeroDoll
extends Control
## areas: screen title
## The hero big, in the gear they wear: drawn layers (assets/ui/book/doll/,
## by tools/doll_art.py) laid from back to front on the book's grid: a
## helmet's and an armour's, the weapon's and the shield's shape, gloves and
## boots, each in its item's own colour, their hair and their skin the ones they
## chose, as the small hero of the world is dressed (HeroArt). It breathes,
## blinks and its cloak stirs once told to.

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
	"starweave_hat": "Mage-Star",
	"crownsguard_helm": "Guard-Crown",
	"dawnwatch_circlet": "Guard-Dawn",
	"dragonscale_helm": "Warrior-Dragon",
	"greenwood_hood": "Wild-Stag",
	"fenlight_hat": "Wild-Fen",
	"nightjar_hood": "Wild-Bird",
	"emberforged_helm": "Wild-Ember",
	"brakemans_cap": "Archer-Brakeman",
	"rolfs_nightcap": "Archer-Purple",
	"airy_hat": "Archer-Airy",
	"village_crown": "Own-Crown",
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
	"starweave_robe": "Mage-Star",
	"crownsguard_plate": "Guard-Crown",
	"dawnwatch_mail": "Guard-Dawn",
	"greenwood_cloak": "Wild-Stag",
	"fenlight_robe": "Wild-Fen",
	"nightjar_leathers": "Wild-Bird",
	"emberforged_plate": "Wild-Ember",
	"knights_mail": "Guard-Knight",
	"ranger_jerkin": "Archer-Ranger",
	"silkweave_robe": "Mage-Silk",
	"resignation_mail": "Soldier-Blue",
	"nobodys_cloak": "Mage-Cyan",
	"royal_mantle": "Own-Mantle",
	"royal_gown": "Own-Gown",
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

## Set before `wear`: their clothes on an armour stand, nobody in them. It
## neither breathes nor blinks.
var on_stand := false

static var _doc := {}
static var _own := {}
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


## The part of doll.json for the hero, or for a stand.
static func _said(hung: bool) -> Dictionary:
	return doc()["stand"] if hung else doc()


## Dressed in `worn` (slot -> item id, and whose: Figures.clad).
func wear(worn: Dictionary) -> void:
	Layout.clear(self)
	_sinks.clear()
	_head.clear()
	_wind.clear()
	for layer in layers(worn, on_stand):
		var piece := _piece(layer["name"], worn)
		piece.modulate = layer["tint"]
		var name: String = layer["name"]
		if name.ends_with("_wind"):
			_wind.append(piece)
		elif name.begins_with("head/"):
			_head.append(piece)
		elif not name.begins_with("feet/"):
			_sinks.append(piece)
	if on_stand:
		return
	_lids = _piece("blink", worn)
	_lids.visible = false
	_head.append(_lids)
	# Dressed while it breathes, the new pieces breathe from where they stand.
	if _breath != null:
		breathe()


func _piece(layer: String, worn: Dictionary) -> TextureRect:
	var at: Array = _said(on_stand)["at"][layer]
	var piece := Book.drawn(own(Book.texture(DIR + layer), layer, worn), Vector2(at[0], at[1]) - ROOM.position)
	add_child(piece)
	return piece


## `art`, the drawing of `layer` at some size, in the hair and the skin of
## `worn`, or in the cloth of their scarf: `dyes` is what each tone turns to
## (doll.json's, or another size's). Coloured once a session.
static func own(art: Texture2D, layer: String, worn: Dictionary, dyes: Dictionary = doc()["dyes"]) -> Texture2D:
	var theirs: Array[String] = ["hair", "skin"]
	if layer == "cloak/own_trim_wind":
		theirs = ["hem"]
	elif layer.begins_with("body/") or layer.begins_with("cloak/") or layer.begins_with("stand/body/") or layer == "satchel":
		theirs = ["cloth"]
	elif not (layer.begins_with("head/") or layer in ["hands/bare", "blink"]):
		return art
	var swap := {}
	for part in theirs:
		var tones: Dictionary = dyes["cloth" if part == "hem" else part].get(worn.get(part, ""), {})
		for tone: String in tones:
			swap[tone.hex_to_int()] = String(tones[tone]).hex_to_int()
	if swap.is_empty():
		return art
	var key := "%s %s" % [art.resource_path, theirs.map(func(part: String) -> String: return worn.get(part, ""))]
	if not _own.has(key):
		_own[key] = ImageTexture.create_from_image(Figures.dyed(art.get_image(), maxi(art.get_width(), art.get_height()), swap))
	return _own[key]


## What `worn` is drawn with, by the names doll.json's layers are made of. A
## hat has a drawing for each cut of the hair it lets out.
static func shapes(worn: Dictionary) -> Dictionary:
	var head: String = HEADS.get(worn.get("head", ""), PLAIN)
	var cut := "%s_%s" % [head, worn.get("cut", "")]
	var body: String = BODIES.get(worn.get("body", ""), OWN.get(worn.get("role", ""), PLAIN))
	var cloaked := HeroArt.cloaked(worn)
	return {
		"head": cut if doc()["at"].has("head/" + cut) else head,
		"body": body,
		"cloak": "own" if cloaked else "none",
		"cape": "own" if cloaked and body not in doc()["plated"] else "none",
		"emblem": worn["emblem"] if cloaked else "none",
		"weapon": Catalog.item(worn.get("weapon", "")).get("sprite", "none"),
		"shield": Catalog.item(worn.get("offhand", "")).get("shape", "none"),
		"hands": "glove" if worn.get("hands", "") != "" else "bare",
		"feet": "boot" if worn.get("feet", "") != "" else "plain",
	}


## The layers `worn` asks for, back to front: {"name", "tint"}. One that
## has no drawing (bare hands hold no weapon) is left out, as doll.json says.
## `hung`: on an armour stand, where a hat has no hair under it.
static func layers(worn: Dictionary, hung := false) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var by := shapes(worn.merged({"cut": ""}, true) if hung else worn)
	for entry: Dictionary in _said(hung)["order"]:
		var name := String(entry["layer"]).format(by)
		# Their own cloak is in the place of the one it came with, the scarf's ends in it.
		if by["cloak"] == "own" and name == "body/%s_wind" % by["body"]:
			continue
		if _said(hung)["at"].has(name):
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
	if on_stand or GameState.settings.reduce_motion:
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

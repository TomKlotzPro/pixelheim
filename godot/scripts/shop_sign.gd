class_name ShopSign
## areas: town +town-age*
## The town's shop signs (PIX-134, PIX-553): a small wooden board for each
## trade, painted with what it sells (the inn's tankard, the store's sack, the
## anvil, a still, a key for the house), hanging by two chains from the iron
## bracket its house has by the door. Drawn by tools/hand/signs.py. The board
## swings in the world's wind (shaders/sign.gdshader), each door on its own
## beat, still with Reduce motion; the door's lantern lights it at night and
## rims its edge. Who is inside is told by the nameplate that rises as the hero
## walks up (world_hud.gd); the board carries no words.

const FAMILY := "signs"
## The board over each sign's door, by its label. The hall has none, nor the
## castle: its bell and its banners say what it is.
const BOARDS := {"GOODS": "goods", "INN": "inn", "FORGE": "forge", "BREWS": "brews", "FOR SALE": "home", "HOME": "home", "SCHOOL": "school"}
## How wide a board hangs, with a pixel or two of air: the nameplate pushed
## down beside it keeps this clear (HudNameplate.plate_spot, PIX-571).
const WIDE := 24.0
## How far a door's lantern lights the sign by it, and how bright.
const LIT_REACH := 56.0
const LIT_ENERGY := 0.5

static var _swing: ShaderMaterial


## What the nameplate says about a door: {"name", "about"}. `target` is the
## map the door leads to ("" for the house, which opens by its deed).
static func about(label: String, target: String, house_owned: bool, house_tier := 1) -> Dictionary:
	if Town.deeds().has(target):
		var shop := Economy.shop(Economy.shop_at(target))
		return {"name": Town.deeds()[target]["name"], "about": shop["keeper"]}
	match target:
		"town_inn":
			return {"name": "The Inn", "about": _keeper(target, "a bed and a stew")}
		"town_hall":
			return {"name": "Town Hall", "about": _keeper(target, "the town's ledger")}
	if label == "SCHOOL":
		return {"name": Text.t("The School"), "about": Npcs.by_id("villager_ana", [])["name"]}
	if label == "HOME" or (target == "" and house_owned):
		return {"name": Town.house_tier_name(house_tier), "about": "Your house"}
	if label == "FOR SALE":
		return {"name": "For sale", "about": Text.sum(Text.t("A house: %dg, at the door"), Town.deed_cost())}
	return {"name": label.capitalize(), "about": ""}


## The one who keeps a place: the villager who stays put in it.
static func _keeper(map_id: String, otherwise: String) -> String:
	for npc: Dictionary in Npcs.townsfolk():
		if npc["mapId"] == map_id and not npc.get("wander", false):
			return npc["name"]
	return otherwise


## The signs still hanging: a burnt house has lost its sign with its roof
## (PIX-146).
static func standing(signs: Array, ruins: Array[Dictionary]) -> Array:
	return signs.filter(func(sign_def: Dictionary) -> bool:
		var door := Vector2i(int(sign_def["x"]), int(sign_def["y"]))
		return not ruins.any(func(ruin: Dictionary) -> bool: return (ruin["rect"] as Rect2i).has_point(door)))


## The board for `label`, hung from its node's origin; on a house whose picture
## has no bracket, its own (`bracket`), from the wall on its left.
static func build(label: String, bracket := false) -> Node2D:
	var root := Node2D.new()
	if bracket:
		var iron := WorldArt.sprite(FAMILY, "bracket")
		iron.name = "bracket"
		iron.material = Relief.material(Relief.DOMED, false)
		root.add_child(iron)
	var board := WorldArt.sprite(FAMILY, BOARDS.get(label, "goods"))
	board.name = "board"
	board.material = swing()
	root.add_child(board)
	for piece: CanvasItem in root.get_children():
		piece.light_mask |= Lights.SIGN
	return root


## The lantern by a door, its `halo` drawn, lights that door's `sign`: a light
## at its glass that reaches the signs alone (Lights.SIGN), a child of the
## halo, so it is lit and put out with it. Steady, so the night's shadows never
## take it for a flame to cast from (NightShadowsLayer).
static func light(halo: Node2D) -> void:
	var lamp := Lights.make(Vector2.ZERO, LIT_REACH, Lights.LAMP, LIT_ENERGY)
	lamp.range_item_cull_mask = Lights.SIGN
	halo.add_child(lamp)


## What hangs wears this (shaders/sign.gdshader): it swings in the world's
## wind, its origin its hinge, and the lights rim it.
static func swing() -> ShaderMaterial:
	if _swing == null:
		_swing = ShaderMaterial.new()
		_swing.shader = preload("res://shaders/sign.gdshader")
	return _swing

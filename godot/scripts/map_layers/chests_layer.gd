class_name ChestsLayer
extends MapLayer
## areas: town quest
## The chests, shut or open, and the treasure and finds that lie out on the
## ground (Interactables.chests_on), each quest's find marked where it lies;
## MapView's `decor_chests` unit. What grows to be picked, and how a pickup
## lies, is PatchesLayer's.

## How far one of a kind's own light goes after dark.
const GLEAM_REACH := 40.0


func build(view: MapView, slices: Slicer) -> void:
	slices.add("decor_chests", func() -> void: _decor_chests(view))


## The chests and the treasure on the ground, as they stand; and the old
## oak a find lies in the hollow of (its `mark`), there before the find and
## after it: one of the old giants, its foot at the top of the find's cell,
## so the find lies at its roots.
static func _decor_chests(view: MapView) -> void:
	view.chest_sprites = {}
	for chest: Dictionary in Interactables.chests_on(view.data.id):
		if chest.get("mark", "") == "oak":
			WoodsLayer.add_wood(view, Woods.GIANT, Vector2(Vector2i(int(chest["x"]), int(chest["y"])) * TILE) + Vector2(TILE / 2.0, 1))
	show_finds(view)


## The finds that lie out and aren't drawn yet, drawn: as the map is, once a
## quest keeping one is taken, and a picked one back from a lapsed clock.
static func show_finds(view: MapView) -> void:
	for chest: Dictionary in Interactables.chests_on(view.data.id):
		if view.chest_sprites.has(chest["id"]) or not Interactables.lies_out(chest, GameState.progression.quests):
			continue
		var opened := GameState.spoils.is_opened(chest)
		if opened and chest["look"] != "chest":
			continue
		var cell := Vector2i(int(chest["x"]), int(chest["y"]))
		if chest["look"] != "chest":
			# A pouch on the road, herbs in the grass, a canary in her cage:
			# picked up, the size of what lies about.
			var unique := Catalog.is_unique(chest.get("loot", {}).get("itemId", ""))
			var lying := _quest_find(chest, cell) if chest.has("quest") or unique else (PatchesLayer.find("forest_herb", cell) if chest["look"] == "herb" else PatchesLayer.pickup(WorldArt.texture("things", "find_canary" if chest["look"] == "cage" else "pouch"), cell, 1.0))
			if unique:
				lying.add_child(gleam())
			view.actors.add_child(lying)
			view.chest_sprites[chest["id"]] = lying
			continue
		var sprite := Sprite2D.new()
		sprite.set_meta("snow", PropsLayer.snowy(view, cell))
		if view.data.style == "cave":
			sprite.set_meta("of", DungeonArt.family(view.dressing["look"]))
		if not opened and Catalog.is_unique(chest.get("loot", {}).get("itemId", "")):
			sprite.add_child(gleam())
		show_chest(sprite, opened)
		sprite.position = MapView.center(cell)
		sprite.add_to_group("decor")
		view.actors.add_child(sprite)
		view.chest_sprites[chest["id"]] = sprite
		# Furniture blocks the tile; ground treasure never does. The grid
		# knows too, so nothing spawns or paces into it.
		view.data.covered[cell] = true
		var body := StaticBody2D.new()
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(TILE, TILE)
		shape.shape = rect
		body.add_child(shape)
		body.position = MapView.center(cell)
		body.add_to_group("decor")
		view.actors.add_child(body)


## What one of a kind gives off where it lies: an ember light on the ground
## round it, a glint over it, and its own lamp after dark.
static func gleam() -> Node2D:
	var out := Node2D.new()
	out.name = "gleam"
	out.show_behind_parent = true
	var halo := Sprite2D.new()
	halo.texture = LootPop.wide()
	halo.material = Lights.glow()
	halo.modulate = Color(LootPop.KEPT_LIGHT, 0.6)
	halo.scale.y = 0.7
	out.add_child(halo)
	out.add_child(Lights.make(Vector2.ZERO, GLEAM_REACH, LootPop.KEPT_LIGHT, 0.7))
	return out


## A find a quest sends the hero to, or one of a kind: the thing itself (PatchesLayer.find; as
## the road's small brown pouch it was lost among the stumps and pebbles),
## under the burnt steads' glint (AshRuins: lit day and night), and a jarred
## wisp (its `mark`) in the fen's wisps' halo and light.
static func _quest_find(chest: Dictionary, cell: Vector2i) -> Node2D:
	var lying := PatchesLayer.find(chest["loot"]["itemId"], cell)
	lying.add_child(glint())
	if chest.get("mark", "") == "wisp":
		var halo := Sprite2D.new()
		halo.texture = MireArt.halo()
		halo.material = Lights.glow()
		lying.add_child(halo)
		lying.add_child(Lights.make(Vector2.ZERO, MireDressing.WISP_REACH, MireArt.WISP, MireDressing.WISP_ENERGY))
	return lying


## The burnt steads' glint, over what lies in the middle of a cell.
static func glint() -> AnimatedSprite2D:
	var out := AnimatedSprite2D.new()
	out.sprite_frames = AshRuins.glint_frames()
	out.centered = false
	out.material = Lights.unshaded()
	out.position = Vector2(-TILE / 2.0, -TILE)
	out.play()
	return out


## `sprite`, in the middle of its cell, drawn as a chest shut or open, its
## foot on the cell's: the lid stands up over it, so an open one is taller. A
## dungeon's is of its own make (its `of`: DungeonArt's sheets).
static func show_chest(sprite: Sprite2D, opened: bool) -> void:
	var of := String(sprite.get_meta("of", "things"))
	var art := "chest_open" if opened else ("chest_snow" if sprite.get_meta("snow", false) else "chest")
	sprite.texture = WorldArt.texture(of, art)
	sprite.centered = false
	sprite.offset = Vector2(0, TILE / 2.0) - WorldArt.foot(of, art)
	if opened and sprite.has_node("gleam"):
		sprite.get_node("gleam").queue_free()


## The lid thrown open pulls the chest up tall a moment, its foot on the
## ground, and it settles; not with Reduce motion.
static func spring_open(sprite: Sprite2D) -> void:
	if GameState.settings.reduce_motion:
		return
	var at := sprite.position.y
	var stretch := func(by: float) -> void:
		sprite.scale = Vector2(1.0 - by / 2.0, 1.0 + by)
		sprite.position.y = at - by * TILE / 2.0
	sprite.create_tween().tween_method(stretch, 0.25, 0.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

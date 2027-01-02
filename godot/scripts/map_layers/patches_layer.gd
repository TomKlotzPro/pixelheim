class_name PatchesLayer
extends MapLayer
## areas: town rooms travel +town-age*
## What lies on the ground to be picked, and the post boxes as they stand
## (PIX-143, PIX-250, PIX-286, PIX-320): MapView's `decor_patches` unit,
## the day's patches dealt and grown back, and how a pickup lies (PIX-359).
## The day's patches are dealt at the end of the gates' plan (`plan_gates`,
## GatesLayer), where they always were.

## Things lying on the ground to pick up (PIX-286): their icons at this
## scale, half a cell; their shadow this far below their middle; and the
## bob's beat, in seconds.
const PICKUP_SCALE := 0.5
const PICKUP_SHADOW := 3.0
const PICKUP_BOB := 0.6


## Today's patches on the ground.
func build(view: MapView, slices: Slicer) -> void:
	slices.add("decor_patches", func() -> void:
		view.patch_sprites = {}
		for cell: Vector2i in view.patches:
			_add_patch_sprite(view, cell))


## A patch on the ground: its material, hidden while it grows back.
static func _add_patch_sprite(view: MapView, cell: Vector2i) -> void:
	var patch: Dictionary = view.patches[cell]
	var root := find(patch["item"], cell)
	view.ground.add_child(root)
	view.patch_sprites[patch["id"]] = root
	root.visible = Gathering.is_ready(GameState.world, patch["id"])


## `item` lying at `cell`, as big as it is: our own picture of it (`find_`),
## never its icon out of the pack.
static func find(item: String, cell: Vector2i) -> Node2D:
	return pickup(WorldArt.texture("things", "letter" if item == "oak_letter" else "find_" + item), cell, 1.0)


## Something lying on the ground to pick up (PIX-286): its 16 px icon at
## half its size, half a cell and smaller than the hero's head (at full size
## a herb lay as big as the hero), on a small shadow, lifting a pixel off it
## and down again, with a glint that comes and goes, so it reads as
## something to pick by more than its size. In the middle of `cell`, its
## pixels on the art's grid; still with Reduce motion but for the glint.
## `scale`: a quest's find lies at its icon's full size (PIX-604).
static func pickup(texture: Texture2D, cell: Vector2i, scale := PICKUP_SCALE) -> Node2D:
	var root := Node2D.new()
	root.position = MapView.center(cell)
	root.add_to_group("decor")
	var beat := absf(sin(cell.x * 12.9 + cell.y * 78.2))
	# A find with no icon shows its glint alone: no shadow of nothing.
	if texture != null:
		var shadow := Sprite2D.new()
		shadow.texture = _pickup_shadow()
		shadow.material = EnemyDrawing.foot_shade()
		shadow.position = Vector2(0, PICKUP_SHADOW) * scale / PICKUP_SCALE
		shadow.scale = Vector2.ONE * scale / PICKUP_SCALE
		shadow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		root.add_child(shadow)
	var sprite := Sprite2D.new()
	sprite.name = "item"
	sprite.texture = texture
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale = Vector2.ONE * scale
	if texture != null:
		sprite.offset = texture.get_size().posmod(2.0) / 2.0
	root.add_child(sprite)
	if not GameState.settings.reduce_motion:
		# A whole pixel of the art up, a while, and down: its own tween,
		# gone with it.
		var bob := sprite.create_tween().set_loops()
		bob.tween_interval(PICKUP_BOB * (0.5 + beat))
		bob.tween_property(sprite, "position:y", -1.0, 0.0)
		bob.tween_interval(PICKUP_BOB)
		bob.tween_property(sprite, "position:y", 0.0, 0.0)
		bob.tween_interval(PICKUP_BOB * (1.5 - beat))
	var glint := ColorRect.new()
	glint.color = Color(1, 1, 0.9)
	glint.size = Vector2(2, 2)
	glint.position = Vector2(4, -6)
	glint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sprite.add_child(glint)
	# The glint's own tween: it goes when the glint goes.
	var twinkle := glint.create_tween().set_loops()
	twinkle.tween_property(glint, "modulate:a", 0.0, 0.6).set_delay(beat * 1.5)
	twinkle.tween_property(glint, "modulate:a", 1.0, 0.25)
	return root


## The shadow a pickup lies on: a soft dark lozenge, a little narrower than
## the half-size icon, made once.
static var _shadow_texture: Texture2D


static func _pickup_shadow() -> Texture2D:
	if _shadow_texture == null:
		var image := Image.create(6, 2, false, Image.FORMAT_RGBA8)
		image.fill(Color(0, 0, 0, EnemyDrawing.SHADOW_ALPHA))
		for corner: Vector2i in [Vector2i(0, 0), Vector2i(5, 0), Vector2i(0, 1), Vector2i(5, 1)]:
			image.set_pixelv(corner, Color(0, 0, 0, 0.4))
		_shadow_texture = ImageTexture.create_from_image(image)
	return _shadow_texture


## Deals day `day`'s wild patches (PIX-250), unless they're dealt already;
## whether they changed.
static func deal_patches(view: MapView, day: int) -> bool:
	if view.patch_decks.is_empty() or day == view.patch_day:
		return false
	view.patch_day = day
	view.patches = Gathering.patches_on(view.patch_decks, day, view.data.id)
	var hidden := _hidden(view)
	for cell: Vector2i in view.patches.keys():
		if not _open(view, cell, hidden):
			_move_patch(view, cell, hidden)
	# A healed lamp's morning find, picked as a patch is (PIX-324).
	view.patches.merge(Lamps.finds(Lamps.now(view.data.id), day), true)
	return true


## Dealt again, now all that keeps its ground stands (a landmark, a herb's bed, a
## stead): one in seven grew under one, and one moved was lost to the next.
static func deal_again(view: MapView) -> void:
	view.patch_day = -1
	deal_patches(view, Gathering.day_of(GameState.world.steps))


## Whether a patch may grow on `cell`: nothing grows under what stands, what
## the Post's routes put up (PIX-322), the Mirefen's dead trees and huts
## (PIX-401), a landmark's walls and bushes (Landmarks); nor on what a feature
## draws as something else, the Mirefen's planks and shallows
## (MapView.drawn_as, PIX-519); nor where it would be `hidden`.
static func _open(view: MapView, cell: Vector2i, hidden: Dictionary) -> bool:
	return not (view.data.covered.has(cell) or view.drawn_as.has(cell) or view.bare.has(cell) or hidden.has(cell))


## The cells under what is drawn wider or taller than its own: a landmark's tree
## or bush, the rampart's towers, an old wall. On the first day of every game both patches of
## the first errand's reeds grew there, and nobody saw a blade of them.
static func _hidden(view: MapView) -> Dictionary:
	var out := {}
	var towers: Dictionary = view.rampart.get("towers", {})
	for cell: Vector2i in towers:
		_hide(out, Rampart.FAMILY, towers[cell], HouseArt.foot_of(Rect2i(cell, Vector2i.ONE)))
	for one: Dictionary in view.get_meta("landmarks", {}).get("stand", []):
		if one["piece"] != Landmarks.WELL:
			var family := HouseArt.family_of(one["piece"])
			_hide(out, family if family != "" else Woods.FAMILY, one["piece"], one["foot"])
	for one in view.ruins:
		_hide(out, Woods.FAMILY if one["piece"] == Ruins.STONE else Ruins.FAMILY, one["piece"], HouseArt.foot_of(Rect2i(one["cell"], Vector2i(one["wide"], 1))))
	return out


static func _hide(cells: Dictionary, family: String, piece: String, foot: Vector2) -> void:
	var drawn := Rect2(foot - WorldArt.foot(family, piece), WorldArt.size(family, piece))
	for y in range(floori(drawn.position.y / TILE), floori((foot.y - 1) / TILE) + 1):
		for x in range(floori(drawn.position.x / TILE), ceili(drawn.end.x / TILE)):
			if drawn.has_point(MapView.center(Vector2i(x, y))):
				cells[Vector2i(x, y)] = true


## The patch dealt on `cell`, which isn't open, on the nearest ground of its
## deck that is: hidden, it was a herb the day never had.
static func _move_patch(view: MapView, cell: Vector2i, hidden: Dictionary) -> void:
	var patch: Dictionary = view.patches[cell]
	view.patches.erase(cell)
	var region := view.data.region_at(cell)
	var deck: Array = view.patch_decks[region]
	if region in Gathering.CLEAR_OF_CAMPS:
		deck = Gathering.clear_of_camps(deck, view.data.id)
	var open := deck.filter(func(at: Vector2i) -> bool: return _open(view, at, hidden) and not view.patches.has(at))
	if not open.is_empty():
		view.patches[open.reduce(func(near: Vector2i, at: Vector2i) -> Vector2i: return at if at.distance_squared_to(cell) < near.distance_squared_to(cell) else near)] = patch


## Patches that have grown back show again; when the day turns while the
## hero is here, yesterday's go and the new day's grow elsewhere (PIX-250).
static func refresh_patches(view: MapView) -> void:
	if deal_patches(view, Gathering.day_of(GameState.world.steps)):
		for spot_id: String in view.patch_sprites:
			view.patch_sprites[spot_id].queue_free()
		view.patch_sprites = {}
		for cell: Vector2i in view.patches:
			_add_patch_sprite(view, cell)
	for spot_id: String in view.patch_sprites:
		view.patch_sprites[spot_id].visible = Gathering.is_ready(GameState.world, spot_id)


## How much of a post box's letter stands out over the box.
const LETTER_OUT := 6


## The day's post standing out of the box drawn on `root` with its foot at
## `foot`: hidden till show_post_box finds some.
static func add_post(root: Node2D, foot := Vector2(TILE / 2.0, 0)) -> Sprite2D:
	var letter := WorldArt.sprite("things", "letter")
	letter.position = foot + Vector2(0, HamletArt.size("letter").y - LETTER_OUT - HamletArt.size("post_box").y)
	letter.visible = false
	root.add_child(letter)
	# Behind the box: only its top is out of the slot.
	root.move_child(letter, 0)
	return letter


## The post box as it stands (PIX-320): a letter out of its slot while it holds
## the day's post, none once it's taken (or while the threads wait). Looked at
## again each second and as E takes the post. The waystations' boxes too
## (PIX-322), the same day's post in each. Nothing on a map without a box.
static func show_post_box(view: MapView) -> void:
	var boxes: Array[Sprite2D] = view.post_boxes.duplicate()
	boxes.append(view.post_box)
	var full := not GameState.posting.in_box().is_empty()
	for box: Sprite2D in boxes:
		if box != null and is_instance_valid(box):
			box.visible = full

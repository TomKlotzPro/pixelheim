class_name ArmourStands
extends MapLayer
## areas: rooms +town_house*
## The armour stands of the hero's home (Odo's `stands`), each with the outfit
## hung on it, its weapon and its shield beside it (HeroArt.on_stand).
## What hangs there is Household's (`on_stand`), stand by stand in the order
## the room lays them.

const PIECE := "outfit_stand"
const GROUP := &"hung_outfits"


## The stands of the room on view, first to last.
static func of(view: MapView) -> Array:
	return (view.room.get("pieces", []) as Array).filter(func(piece: Dictionary) -> bool: return piece["name"] == PIECE)


## Which of them stands on `cell`, -1 for none.
static func at(view: MapView, cell: Vector2i) -> int:
	return of(view).find_custom(func(piece: Dictionary) -> bool: return (piece["cells"] as Rect2i).has_point(cell))


## Where stand `index` is seen, what hangs on it with it.
static func seen(view: MapView, index: int) -> Rect2:
	var wood := picture(of(view)[index])
	return wood if GameState.household.on_stand(index).is_empty() else wood.grow_side(SIDE_TOP, HeroArt.HAT)


## Where a piece of the room is drawn.
static func picture(piece: Dictionary) -> Rect2:
	return Rect2(piece["foot"] - WorldArt.foot(piece["family"], piece["name"]), WorldArt.size(piece["family"], piece["name"]))


func build(view: MapView, slices: Slicer) -> void:
	if RoomArt.at_home(view.data.id):
		slices.add("outfits", func() -> void: dress(view))


## Each in what hangs on it now, over its own wood.
static func dress(view: MapView) -> void:
	for node in view.actors.get_children():
		if node.is_in_group(GROUP):
			node.free()
	var all := of(view)
	for index in all.size():
		var outfit := worn(GameState.household.on_stand(index))
		if outfit.is_empty():
			continue
		var hung := Sprite2D.new()
		hung.texture = HeroArt.on_stand(outfit.merged({"cloth": GameState.hero.look.get("cloth", "")}))
		hung.centered = false
		hung.position = all[index]["foot"]
		hung.offset = corner() - WorldArt.foot("furniture", PIECE)
		hung.material = see_through_material()
		hung.add_to_group(GROUP)
		hung.add_to_group("decor")
		view.actors.add_child(hung)


## Where on the stand's picture the outfit's own lies (tools/hand/furniture_armoury.py).
static func corner() -> Vector2:
	var at: Array = WorldArt.about("furniture", PIECE)["wears"]
	return Vector2(at[0], at[1])


## An outfit as the drawings know it: slot -> item id.
static func worn(outfit: Dictionary) -> Dictionary:
	var out := {}
	for slot: String in outfit:
		out[slot] = outfit[slot]["itemId"]
	return out

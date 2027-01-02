class_name ReignsLayer
extends MapLayer
## areas: dungeon +vault*
## What is large on a floor of the Kings' Vault and stands nowhere else: its
## king is in it (depths.json's `sights`, drawn by tools/hand/dungeon_reigns.py
## on the floor's own sheet). Nothing of it changes where one may walk: a thing
## is let into a wall, laid in the floor, or stands on cells that already block
## (`instead` of what was drawn there).


func build(view: MapView, slices: Slicer) -> void:
	if not Depths.floor_of(view.data.id).has("reign"):
		return
	slices.add("reign_candles", func() -> void: Candles.light_all(view))
	for sight: Dictionary in Depths.floor_of(view.data.id).get("sights", []):
		slices.add("reign_sight", func() -> void: set_out(view, sight))


## `sight` set out: its foot at (`x`, `y`) in cells, `on` the "wall", the
## "floor" or standing ("stand"); or a shaft of daylight (DayShaft); or words
## alone.
static func set_out(view: MapView, sight: Dictionary) -> void:
	var at := Vector2(float(sight["x"]), float(sight["y"])) * MapView.TILE
	if sight.has("shaft"):
		DayShaft.fall(view, at, sight["shaft"])
		return
	if not sight.has("piece"):
		return
	var art := String(sight.get("art", DungeonArt.family(view.dressing["look"])))
	var out := WorldArt.sprite(art, sight["piece"])
	out.position = at
	match String(sight["on"]):
		"stand":
			for cell: Dictionary in sight.get("instead", []):
				var was: Variant = view.prop_nodes.get(Vector2i(int(cell["x"]), int(cell["y"])))
				if was is Node:
					(was as Node).queue_free()
			out.material = DungeonLayer.see_through_material()
			view.actors.add_child(out)
		"wall":
			out.material = Relief.material(Relief.PLAIN, false)
			view.dungeon_objects.add_child(out)
		"floor":
			out.material = Relief.material(Relief.PLAIN, false)
			out.light_mask |= Lights.FLOOR
			view.dungeon_ground.add_child(out)
	if art == DungeonArt.family(view.dressing["look"]) and DungeonArt.shines(art, sight["piece"]):
		var lit := WorldArt.sprite(art, sight["piece"], true)
		lit.material = Lights.unshaded()
		out.add_child(lit)
	if WorldArt.about(art, sight["piece"]).has("flames"):
		out.add_child(Candles.new(view, Candles.of(art, sight["piece"])))
	if sight.has("throws"):
		out.add_child(WindowLight.new(art, sight["piece"]))
	if sight.has("gives"):
		out.add_child(GoldAnswer.new(view, art, sight["piece"], sight["gives"]))


## Who plays on `view`, null until they are on it.
static func hero(view: MapView) -> Player:
	for one in view.actors.get_children():
		if one is Player:
			return one
	return null

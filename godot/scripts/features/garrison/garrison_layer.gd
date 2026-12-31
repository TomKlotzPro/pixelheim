class_name GarrisonLayer
extends MapLayer
## areas: dungeon story +cellars* +greyhold*
## The garrison's posts, their portcullis and the hall's lights, on the floors
## of the Greyhold cellars (GarrisonPosts), and the register's key in the keep
## too, where it is found; and over them the keep's seven windows, dark these
## fifty years, one more lit every night for each man who has been told that
## the watch is over.

const FORT := "greyhold"
const KEEP := "keep"
## A lamp stood in a window: its halo, and how bright.
const HALO := 9
const HALO_PEAK := 0.5


func build(view: MapView, slices: Slicer) -> void:
	if String(Depths.floor_of(view.data.id).get("dungeon", "")) == "cellars":
		slices.add("garrison", func() -> void: view.dungeon_objects.add_child(GarrisonPosts.new(view)))
	elif view.data.id == KEEP:
		slices.add("garrison", func() -> void: view.under.add_child(GarrisonPosts.new(view)))
	elif view.data.id == FORT:
		slices.add("garrison", _light_the_keep.bind(view))


static func _light_the_keep(view: MapView) -> void:
	var lit := Garrison.count(GameState.progression)
	var glass := keep_panes(view)
	for i in glass.size():
		if i < lit:
			var halo := LightsLayer.halo_of(HALO, HALO_PEAK, GarrisonPosts.AMBER)
			halo.position = glass[i].offset + glass[i].texture.get_size() / 2.0
			halo.visible = true
			glass[i].add_child(halo)
		else:
			glass[i].set_meta("dark", true)
			glass[i].visible = false


## The keep's windows in its picture: what shines of it at night over its gate.
static func windows() -> Array[Rect2i]:
	var gate: Array = HouseArt.about(KEEP)["door"]
	var mouth := Rect2i(int(gate[0]), int(gate[1]), int(gate[2]) - int(gate[0]), int(gate[3]) - int(gate[1]))
	return HouseArt.panes(KEEP).filter(func(box: Rect2i) -> bool: return box.position.y < mouth.position.y and not box.intersects(mouth))


## The same as they stand on `view`.
static func keep_panes(view: MapView) -> Array[Sprite2D]:
	var out: Array[Sprite2D] = []
	for house in view.homes:
		if house["piece"] != KEEP:
			continue
		var foot := WorldArt.foot(HouseArt.family_of(KEEP), KEEP)
		var boxes := windows()
		for pane: Sprite2D in view.panes:
			if (pane.get_parent() as Node2D).position == HouseArt.foot_of(house["rect"]) and Rect2i(pane.offset + foot, pane.texture.get_size()) in boxes:
				out.append(pane)
	return out

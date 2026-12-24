class_name KingsCountLayer
extends MapLayer
## areas: dungeon +vault*
## The Hollow King's things and his pile (KingsCount) laid in his hall, under
## everyone who walks there, while he keeps it.


func build(view: MapView, slices: Slicer) -> void:
	var boss := String(Depths.floor_of(view.data.id).get("boss", ""))
	if boss != "" and String(Depths.idea(view.data.id).get("kind", "")) == "count" and boss not in GameState.progression.hunted:
		slices.add("kings_count", func() -> void: view.dungeon_objects.add_child(KingsCount.new(view)))

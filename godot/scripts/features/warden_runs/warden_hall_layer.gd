class_name WardenHallLayer
extends MapLayer
## areas: dungeon combat +shafts*
## The Seam Warden's hall (WardenHall), on the floor that has walls to run
## through: painted as it will be with all of them down, while any stands.


func build(view: MapView, slices: Slicer) -> void:
	if WardenRun.walls(view.data.id).is_empty():
		return
	var work := {}
	if not WardenRun.standing(view.data.id).is_empty():
		var whole := MapData.load_by_id(view.data.id)
		slices.add("warden_plan", func() -> void: work["plan"] = DungeonLook.plan(whole))
		DungeonArt.painting(whole, work, slices)
	slices.add("warden_hall", func() -> void: view.dungeon_objects.add_child(WardenHall.new(view, work)))

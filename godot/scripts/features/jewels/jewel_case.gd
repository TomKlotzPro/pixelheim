class_name JewelCase
extends MapLayer
## areas: rooms +town_house*
## The case the hero's jewels lie in at home (Odo's `jewels`), whichever of its
## three the room has, and each jewel in its own bed there, as small as it is
## seen from the door (tools/hand/jewels.py). What lies in it is Household's
## (`jewels`), its page JewelScreen.

const PIECES: Array[String] = ["jewel_table", "jewel_mirror", "jewel_case"]
const FAMILY := "jewels"
const GROUP := &"laid_jewels"


## The one in the room on view, {} where there is none.
static func of(view: MapView) -> Dictionary:
	if not RoomArt.at_home(view.data.id):
		return {}
	var found := (view.room["pieces"] as Array).filter(func(piece: Dictionary) -> bool: return piece["name"] in PIECES)
	return {} if found.is_empty() else found[0]


## Whether it stands on `cell`.
static func at(view: MapView, cell: Vector2i) -> bool:
	var case := of(view)
	return not case.is_empty() and (case["cells"] as Rect2i).has_point(cell)


func build(view: MapView, slices: Slicer) -> void:
	if of(view).is_empty():
		return
	slices.add("jewels", func() -> void:
		var bed := Node2D.new()
		bed.name = "jewels"
		# Sorted as its case is (RoomsLayer._furnish): by its far side.
		bed.position = of(view)["foot"] - Vector2(0, far(of(view)))
		bed.add_to_group(GROUP)
		bed.add_to_group("decor")
		for what: String in ["laid", "lit"]:
			var part := Node2D.new()
			part.name = what
			bed.add_child(part)
		var lit := bed.get_node("lit") as Node2D
		lit.visible = false
		view.night_glows.append(lit)
		view.actors.add_child(bed)
		dress(view))


## The jewels over their case, as they lie there now: each by day, and over it
## what shines of it at night.
static func dress(view: MapView) -> void:
	var case := of(view)
	for bed in view.actors.get_children():
		if not bed.is_in_group(GROUP):
			continue
		var said := WorldArt.about(FAMILY, case["name"])
		var end := "_worn" if said.get("worn", false) else ""
		for part: Node2D in [bed.get_node("laid"), bed.get_node("lit")]:
			for was in part.get_children():
				was.free()
			for id: String in GameState.household.jewels():
				var lit := part.name == &"lit"
				var jewel := WorldArt.sprite(FAMILY, id + end, lit)
				jewel.position = place(case, id) + Vector2(0, far(case))
				if lit:
					jewel.material = Lights.unshaded()
				part.add_child(jewel)


static func far(case: Dictionary) -> float:
	return WorldArt.about(FAMILY, case["name"])["far"]


## Where the jewel `id` of the case on view catches the light.
static func catches(view: MapView, id: String) -> Vector2:
	var case := of(view)
	var drawn := id + ("_worn" if WorldArt.about(FAMILY, case["name"]).get("worn", false) else "")
	var at: Array = WorldArt.about(FAMILY, drawn)["catches"]
	return case["foot"] + place(case, id) + Vector2(at[0], at[1]) - WorldArt.foot(FAMILY, drawn)


## Where the bed of `id` is, from the foot of its `case`.
static func place(case: Dictionary, id: String) -> Vector2:
	var bed: Array = WorldArt.about(FAMILY, case["name"])["beds"][id]
	return Vector2(bed[0], bed[1]) - WorldArt.foot(FAMILY, case["name"])

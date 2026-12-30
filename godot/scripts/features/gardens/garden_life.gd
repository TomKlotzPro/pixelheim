class_name GardenLife
extends MapLayer
## areas: town night +town-age*
## What lives in the Royal Gardens (Royal.GARDENS, laid by Yards.GARDENS):
## butterflies over the two beds, a petal off the arch now and then and the bird
## that comes to the basin to drink (GardenBird) by day, fireflies by night.

## A foot of each rose bed's cells: red on the left, white on the right.
const BEDS := [Vector2i(51, 29), Vector2i(56, 29), Vector2i(51, 31), Vector2i(56, 31), Vector2i(51, 30), Vector2i(56, 30)]
## The top of the arch, the roses the petals leave.
const ARCH := Vector2(864, 430)
const PETALS := {Color("d84a58"): -10.0, Color("f4e6dc"): 10.0}


## Whether the gardens stand on map `id`.
static func stand_in(id: String) -> bool:
	return id == "town" and Royal.GARDENS in GameState.settlement.projects


func build(view: MapView, slices: Slicer) -> void:
	if not stand_in(view.data.id):
		return
	slices.add("decor_gardens", func() -> void:
		var flowers := PackedVector2Array()
		for cell: Vector2i in BEDS:
			flowers.append(MapView.center(cell) + Vector2(0, 6))
		var flies := Butterflies.new(flowers, 3)
		flies.add_to_group("decor")
		view.actors.add_child(flies)
		var bird := GardenBird.new()
		bird.add_to_group("decor")
		view.actors.add_child(bird)
		view.set_meta("gardens", [flies, bird])
		var glows := Motes.make_fireflies()
		glows.amount = 7
		glows.position = Vector2(864, 484)
		glows.emission_rect_extents = Vector2(46, 26)
		glows.z_index = 7
		glows.hide()
		glows.add_to_group("decor")
		view.actors.add_child(glows)
		view.set_meta("garden_glows", glows)
		if GameState.settings.reduce_motion:
			return
		for colour: Color in PETALS:
			var petals := Motes.over_view(2, 11.0, Vector2(0.3, 1.0), 25.0, Vector2(3, 7), Vector2(0.3, 0.6))
			petals.position = ARCH + Vector2(PETALS[colour], 0)
			petals.emission_rect_extents = Vector2(9, 6)
			Motes.tumble(petals, Motes.SCRAP, 2, Vector2(1.5, 3.0))
			petals.color = colour
			petals.z_index = 7
			petals.add_to_group("decor")
			view.actors.add_child(petals))


## What flies by day is asleep, and what glows is out.
func set_night(view: MapView, night: bool) -> void:
	var them := of(view)
	for one: Node2D in them:
		one.awake = not night
	if not them.is_empty():
		(view.get_meta("garden_glows") as Node2D).visible = night


## [the butterflies, the bird], or [] where there are none.
static func of(view: MapView) -> Array:
	var them: Array = view.get_meta("gardens") if view != null and view.has_meta("gardens") else []
	return them if them.all(func(one: Variant) -> bool: return is_instance_valid(one)) else []

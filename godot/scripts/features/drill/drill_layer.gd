class_name DrillLayer
extends MapLayer
## areas: travel field +overworld*
## Hortense's meadow (Drill), drawn by tools/hand/drill.py: her cart on two
## wheels again where the paths meet, once her shop is built (till then it waits
## further up the wall, TracksLayer), and before it on the grass what an animal
## needs to run: a basket of sticks, a hurdle nobody throws past, and a straw man
## with a shield on one arm and a sack of flour on the other; and a rope, with her
## mule (DrillMule) for whoever takes the other end.

const ART := "drill"
## The cells the cart blocks, its foot in the middle of their row.
const CART := Rect2i(27, 55, 4, 1)
## What E is pressed on, by exercise, each on a cell of its own: the rope is the
## mule's, whose cells are two.
const THINGS := {"stick": Vector2i(34, 59), "straw_man": Vector2i(27, 58), "rope": Vector2i(25, 56)}
const PIECES := {"stick": "basket", "straw_man": "straw_man"}
const MULE: Array[Vector2i] = [Vector2i(24, 56), Vector2i(25, 56)]
## The group the straw man is in, for who strikes him to turn him.
const STRAW_MAN := &"drill_straw_man"
## Under the straw man's arms: nobody stands where they come round.
const ARMS: Array[Vector2i] = [Vector2i(26, 58), Vector2i(28, 58)]
## The cells of the hurdle, the last its foot.
const HURDLE: Array[Vector2i] = [Vector2i(25, 59), Vector2i(25, 60), Vector2i(25, 61)]
## The view's meta holding the lantern's glass, bright after dark.
const LIT := &"drill_lit"


static func shown(map_id: String) -> bool:
	return map_id == Drill.MAP and Drill.open(GameState.progression, GameState.settlement)


## The exercise whose thing stands on `cell`, or "".
static func at(map_id: String, cell: Vector2i) -> String:
	if not shown(map_id) or cell not in THINGS.values() + MULE:
		return ""
	return "rope" if cell in MULE else THINGS.find_key(cell)


## Where an exercise's thing is drawn, for the E cap over it.
static func box(what: String) -> Rect2:
	if what == "rope":
		return Rect2(DrillMule.HOME - Vector2(10, 36), Vector2(36, 36))
	var size := WorldArt.texture(ART, PIECES[what]).get_size()
	return Rect2(_foot(THINGS[what]) - WorldArt.foot(ART, PIECES[what]), size)


static func _foot(cell: Vector2i) -> Vector2:
	return Vector2(cell * TILE) + Vector2(TILE / 2.0, TILE - 1.0)


## The cells something of hers stands on.
static func stands() -> Array[Vector2i]:
	var out: Array[Vector2i] = HURDLE + ARMS + MULE
	out.append_array([THINGS["stick"], THINGS["straw_man"]])
	if Drill.shop(GameState.settlement):
		out.append_array(_cart())
	return out


static func _cart() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for x in CART.size.x:
		out.append(CART.position + Vector2i(x, 0))
	return out


## The cells nothing of the country's grows on.
static func spots_on(map_id: String) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if map_id == Drill.MAP:
		out.append_array(stands() + _cart())
		for i in Drill.MEADOW.get_area():
			out.append(Drill.MEADOW.position + Vector2i(i % Drill.MEADOW.size.x, i / Drill.MEADOW.size.x))
	return out


func plan(view: MapView, slices: Slicer) -> void:
	if shown(view.data.id):
		slices.add("plan_drill", func() -> void:
			for cell in stands():
				view.data.covered[cell] = true)


func build(view: MapView, slices: Slicer) -> void:
	if shown(view.data.id):
		slices.add("decor_drill", func() -> void:
			if Drill.shop(GameState.settlement):
				_stand_cart(view)
			for what: String in PIECES:
				_stand(view, PIECES[what], _foot(THINGS[what])).get_child(0).add_to_group(&"drill_" + what)
			_stand(view, "hurdle", _foot(HURDLE[-1]))
			view.actors.add_child(DrillMule.new())
			for cell in stands():
				block(view, cell))


static func _stand(view: MapView, piece: String, foot: Vector2) -> Node2D:
	var root := Node2D.new()
	root.position = foot
	root.add_to_group("decor")
	var drawn := WorldArt.sprite(ART, piece)
	drawn.material = see_through_material()
	root.add_child(drawn)
	view.actors.add_child(root)
	return root


static func _stand_cart(view: MapView) -> void:
	var foot := HouseArt.foot_of(CART)
	var root := _stand(view, "cart", foot)
	var glass := WorldArt.sprite(ART, "cart", true)
	glass.material = Lights.unshaded()
	glass.visible = DayNight.is_night(GameState.world.steps)
	view.set_meta(LIT, glass)
	root.add_child(glass)
	cast(view, foot, CART.size.x * TILE, 40.0)
	var flame: Array = WorldArt.about(ART, "cart")["flame"]
	LightsLayer.add_candle(view, foot - WorldArt.foot(ART, "cart") + Vector2(flame[0], flame[1]))


func set_night(view: MapView, night: bool) -> void:
	var glass: Variant = view.get_meta(LIT) if view.has_meta(LIT) else null
	if is_instance_valid(glass):
		glass.visible = night

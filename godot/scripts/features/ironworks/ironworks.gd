class_name Ironworks
extends MapLayer
## areas: travel field night +blackiron*
## Blackiron's ironworks, at the bend of its road: the blast furnace, which is
## never let out, its fire in the arch on the ground before it and its smoke lit
## from under by night, the floor its iron is run out on (CastingFloor), and its
## founder, who wheels the slag to the heap (SlagPot). It burns whatever the story
## has come to. Only drawn, but for what it all stands on.

const MAP := "blackiron"
const FAMILY := "ironworks"
## The furnace's foot, and the top the view goes up to (CameraRig.sight).
const FOOT := Vector2(759, 272)
const TOP := Vector2(760, 150)
## The cells it all stands on: the furnace, its floor, its founder and his pot,
## the pigs, the heap.
const STANDS := [Rect2i(45, 15, 5, 1), Rect2i(45, 16, 7, 1), Rect2i(40, 17, 8, 2), Rect2i(48, 17, 3, 1), Rect2i(41, 15, 3, 1), Rect2i(49, 23, 5, 2)]
## Where no dead tree is drawn: round them, and before them to the road.
const CLEAR := [Rect2i(39, 13, 14, 6), Rect2i(49, 19, 5, 7)]
## The rails to the heap, from the founder's side of the furnace.
const RAILS: Array[Vector2i] = [Vector2i(50, 17), Vector2i(50, 18), Vector2i(50, 19), Vector2i(50, 20), Vector2i(50, 21)]
## How far the fire in its arch lights the yard, and how hard; the glow over the
## arch, and over its throat.
const REACH := 128.0
const ENERGY := 0.62
const GLOW := 52
const THROAT := 40
const PEAK := 0.3
const BLAZE_FPS := 9.0
## The heads of a rail in its cell, across it or along, and the runs of each that
## catch the light: [from, how long]. The moon's, or a fire's within so far.
const HEADS := [5, 10]
const RUNS := [[1, 5], [9, 3], [3, 7], [11, 4]]
const MOONLIT := Color(0.66, 0.76, 0.94, 0.7)
const FIRELIT := Color(1.0, 0.72, 0.34, 0.75)
const LIT_FROM := 64.0
## Its pigs of iron, piled by the yard for whoever carts them off.
const PIGS := Vector2i(41, 15)
const META := "casting_floor"
const POT := "slag_pot"


func plan(view: MapView, slices: Slicer) -> void:
	if view.data.id != MAP:
		return
	slices.add("plan_ironworks", func() -> void:
		for cell in _cells(CLEAR):
			view.bare[cell] = true
			if view.solid_scatter.erase(cell):
				view.data.covered.erase(cell)
		for cell in taken():
			view.data.covered[cell] = true)


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id != MAP:
		return
	slices.add("ironworks", func() -> void:
		for i in RAILS.size():
			var rail := WorldArt.sprite(Rampart.FAMILY, "rail_%d" % DungeonLook.ways_of(RAILS, i))
			rail.position = Vector2(RAILS[i] * TILE) + Vector2(TILE / 2.0, TILE)
			rail.add_to_group("decor")
			view.ground.add_child(rail)
		_rails_shine(view)
		_furnace(view)
		var pigs := WorldArt.sprite(FAMILY, "pigs")
		see_through(pigs)
		cast(view, stand_on(view, pigs, PIGS, Vector2(TILE * 1.5, TILE - 2)).position + Vector2(TILE * 1.5, 0), 40, 14)
		view.set_meta(META, CastingFloor.new(view, point("flame")))
		view.set_meta(POT, SlagPot.new(view))
		for cell in taken():
			block(view, cell))


## The cells nobody walks on.
static func taken() -> Array[Vector2i]:
	return _cells(STANDS)


static func _cells(rects: Array) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for rect: Rect2i in rects:
		for i in rect.get_area():
			out.append(rect.position + Vector2i(i % rect.size.x, i / rect.size.x))
	return out


## What the furnace's picture says stands at `fact`, in map pixels.
static func point(fact: String) -> Vector2:
	var at: Array = WorldArt.about(FAMILY, "furnace")[fact]
	return FOOT + Vector2(at[0], at[1]) - WorldArt.foot(FAMILY, "furnace")


static func _furnace(view: MapView) -> void:
	var root := Node2D.new()
	root.position = FOOT
	root.add_to_group("decor")
	var stack := WorldArt.sprite(FAMILY, "furnace")
	see_through(stack)
	root.add_child(stack)
	# What its fires light of it by night.
	var lit := WorldArt.sprite(FAMILY, "furnace", true)
	lit.material = Lights.unshaded()
	lit.visible = false
	root.add_child(lit)
	view.night_glows.append(lit)
	var blaze := AnimatedSprite2D.new()
	blaze.sprite_frames = WorldArt.frames(FAMILY, "blaze", BLAZE_FPS)
	blaze.centered = false
	blaze.offset = -WorldArt.foot(FAMILY, "blaze")
	blaze.position = point("throat") - FOOT
	blaze.material = Lights.unshaded()
	if not GameState.settings.reduce_motion:
		blaze.play()
	root.add_child(blaze)
	view.actors.add_child(root)
	cast(view, FOOT, 60, 108)
	cast(view, FOOT + Vector2(46, 0), 34, 24)
	LightsLayer.add_halo(view, point("flame"), GLOW, PEAK)
	LightsLayer.add_halo(view, point("throat") - Vector2(0, 8), THROAT, PEAK)
	LightsLayer.add_halo(view, point("lamp"), LightsLayer.LAMP_HALO, LightsLayer.LAMP_HALO_PEAK)
	# It breathes with its bellows.
	var light := Lights.make(point("flame") + Vector2(0, 14), REACH, Lights.FIRE, ENERGY)
	light.set_meta("pulse", true)
	view.props.add_child(light)
	SettlementsLayer.add_smoke_thread(view, point("throat") - Vector2(0, 14), "furnace").light_mask = 0


## The heads of every rail of the map, worn bright, catching what light there is
## of a night. Drawn once, when all its fires stand.
static func _rails_shine(view: MapView) -> void:
	var lines := {}
	for i in RAILS.size():
		lines[RAILS[i]] = DungeonLook.ways_of(RAILS, i)
	for piece: Dictionary in view.workings.get("pieces", []):
		if String(piece["art"]).begins_with("rail_"):
			lines[piece["cell"]] = int(String(piece["art"]).trim_prefix("rail_"))
	var shine := Node2D.new()
	shine.material = Lights.unshaded()
	shine.visible = false
	shine.add_to_group("decor")
	shine.draw.connect(func() -> void:
		var fires := view.props.get_children().filter(func(one: Node) -> bool: return one is PointLight2D)
		for cell: Vector2i in lines:
			var across: bool = lines[cell] & 5 == 0
			if not across and lines[cell] & 10 != 0:
				continue
			var at := Vector2(cell * TILE)
			var lit := fires.any(func(fire: PointLight2D) -> bool: return fire.position.distance_to(at) < LIT_FROM)
			for i in HEADS.size():
				var run: Array = RUNS[absi(hash([cell, i])) % RUNS.size()]
				var from := Vector2(run[0], HEADS[i]) if across else Vector2(HEADS[i], run[0])
				shine.draw_rect(Rect2(at + from, Vector2(run[1], 1) if across else Vector2(1, run[1])), FIRELIT if lit else MOONLIT))
	view.ground.add_child(shine)
	view.night_glows.append(shine)


## The floor's iron on `view`, or its founder's pot, by its meta; or null.
static func of(view: MapView, meta := META) -> Node:
	return view.get_meta(meta) if view != null and view.has_meta(meta) and is_instance_valid(view.get_meta(meta)) else null

class_name Flood
extends SecondHalf
## areas: dungeon combat +seacave*
## The Tidecaller's sea in the second half of its fight. « The tide floods
## the grotto! »: from its roar on, the rim of its hall (all of its floor but
## the `island` round the font: depths.json, the floor's `flood`) is wet
## sand; `tell` seconds later the sea creeps in over it from the walls, and
## so in and out by the tide's own rule (Tide.at). It is never deep: nothing
## is shut and nobody is hurt, but whoever stands in it, hero or foe, wades
## at `pace`. It pays who understood it: a Tidecaller drawn out there that
## the sea leaves on dry sand sits stranded for `daze` seconds.

## The shader's own rule (dungeon.gdshader's sea_way): the red a cell needs
## to be under water, with the sea out and with it in; and as high as this
## sea comes, short of the deep.
const OUT := 1.0
const IN := 0.44
const MOST := 0.97
## The rim's red by the island, and how much more a cell further out.
const SHORE := 0.6
const SLOPE := 0.15
const EBB_S := 1.2

## The rim: each cell's red, how readily the sea takes it.
var rim := {}
var clock := 0.0
var phase := ""
var level := 0.0
## How often the sea has left it stranded this visit.
var stranded := 0
## The hall's own pools, waded whatever the sea does.
var _pools := {}
var _ebb: Tween


func _init(of_view: MapView) -> void:
	super(of_view)
	name = "flood"


func _numbers() -> Dictionary:
	return Depths.floor_of(view.data.id)["flood"]


## Each cell's red round the island of `map`: none on it, nor further from
## its middle than the hall goes.
static func rim_of(map: MapData) -> Dictionary:
	var numbers: Dictionary = Depths.floor_of(map.id)["flood"]
	var middle := Vector2(float(numbers["x"]), float(numbers["y"]))
	var out := {}
	for cell: Vector2i in map.grid:
		var away := (Vector2(cell) + Vector2(0.5, 0.5)).distance_to(middle)
		if away > float(numbers["island"]) and away <= float(numbers["far"]):
			out[cell] = minf(1.0, SHORE + SLOPE * (away - float(numbers["island"])))
	return out


## Whether a cell of `red` lies under a sea standing at `at_level`.
static func under(red: float, at_level: float) -> bool:
	return red > lerpf(OUT, IN, at_level)


func _begin() -> void:
	if _ebb != null:
		_ebb.kill()
	else:
		_pools = view.data.shallows.duplicate()
	rim = rim_of(view.data)
	var image := Image.create(view.data.size.x, view.data.size.y, false, Image.FORMAT_RGB8)
	for cell: Vector2i in rim:
		image.set_pixelv(cell, Color(rim[cell], 0, 0))
	view.stone.set_shader_parameter("tideway", ImageTexture.create_from_image(image))
	clock = float(_numbers()["low"]) - float(_numbers()["tell"])
	phase = "told"
	Sound.play("mark")
	queue_redraw()


func _go_on(delta: float) -> void:
	clock += delta
	var now := Tide.at(_numbers(), clock)
	if now["phase"] != phase and not (phase == "told" and now["phase"] == "low"):
		if phase == "told":
			queue_redraw()
		phase = now["phase"]
		if phase == "rise":
			Sound.play("bucket_fill")
		elif phase == "fall":
			Sound.play("douse")
	var was := level
	_stand(float(now["level"]) * MOST)
	var red := float(rim.get(Packs.cell_of(foe.global_position), 0.0))
	if under(red, was) and not under(red, level):
		_strand()


## The sea at `at_level`: its look, and who wades in it.
func _stand(at_level: float) -> void:
	if at_level == level:
		return
	level = at_level
	view.stone.set_shader_parameter("tide", level)
	for cell: Vector2i in rim:
		if under(rim[cell], level):
			view.data.shallows[cell] = true
			view.data.drag[cell] = float(_numbers()["pace"])
		else:
			view.data.drag.erase(cell)
			if not _pools.has(cell):
				view.data.shallows.erase(cell)


func _strand() -> void:
	stranded += 1
	foe.daze(int(_numbers()["daze"]))
	world.fx.float_text(Text.t("High and dry"), foe.global_position + Vector2(0, -34), Color(0.75, 0.9, 1.0))


## The sea goes out for good, and the floor dries.
func _end() -> void:
	phase = ""
	queue_redraw()
	_ebb = create_tween()
	_ebb.tween_method(_stand, level, 0.0, 0.0 if GameState.settings.reduce_motion else EBB_S)
	_ebb.tween_callback(func() -> void:
		_ebb = null
		view.stone.set_shader_parameter("tideway", null)
	)


## Told on the ground, as the glass hall's bands are.
func _draw() -> void:
	if phase == "told":
		for cell: Vector2i in rim:
			if view.data.is_walkable(cell):
				draw_rect(Rect2(cell * MapView.TILE, Vector2.ONE * MapView.TILE), Telegraph.TURN)


## The report's flood=.
func describe() -> String:
	return "%s stranded %d" % [phase if phase != "" else "dry", stranded]

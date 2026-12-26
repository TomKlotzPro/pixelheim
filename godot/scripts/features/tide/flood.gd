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
const TELLS_S := 0.25

var numbers: Dictionary
## The rim's floor: each cell's red, how readily the sea takes it; and the
## picture of it (dungeon.gdshader's `tideway`).
var rim := {}
var _mask: ImageTexture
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
	numbers = Depths.floor_of(view.data.id)["flood"]
	# The walls take it in the picture alone: up to their foot, no dry strip.
	var image := Image.create(view.data.size.x, view.data.size.y, false, Image.FORMAT_RGB8)
	for cell: Vector2i in view.data.grid:
		var red := red_of(cell)
		image.set_pixelv(cell, Color(red, 0, 0))
		if red > 0.0 and view.data.is_walkable(cell):
			rim[cell] = red
	_mask = ImageTexture.create_from_image(image)


## A cell's red: none on the island, nor further from its middle than the
## hall goes.
func red_of(cell: Vector2i) -> float:
	var out := (Vector2(cell) + Vector2(0.5, 0.5)).distance_to(Vector2(float(numbers["x"]), float(numbers["y"]))) - float(numbers["island"])
	return minf(1.0, SHORE + SLOPE * out) if out > 0.0 and out <= float(numbers["reach"]) else 0.0


## Whether a cell of `red` lies under a sea standing at `at_level`.
static func under(red: float, at_level: float) -> bool:
	return red > lerpf(OUT, IN, at_level)


func _begin() -> void:
	if _ebb != null:
		_ebb.kill()
	else:
		_pools = view.data.shallows.duplicate()
	view.stone.set_shader_parameter("tideway", _mask)
	clock = float(numbers["low"]) - float(numbers["tell"])
	phase = "told"
	Sound.play("mark")
	_tell(true)


func _go_on(delta: float) -> void:
	clock += delta
	var now := Tide.at(numbers, clock)
	if now["phase"] != phase and not (phase == "told" and now["phase"] == "low"):
		if phase == "told":
			_tell(false)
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
			view.data.drag[cell] = float(numbers["pace"])
		else:
			view.data.drag.erase(cell)
			if not _pools.has(cell):
				view.data.shallows.erase(cell)


func _strand() -> void:
	stranded += 1
	foe.wounds.daze(int(numbers["daze"]))
	world.fx.float_text(Text.t("High and dry"), foe.global_position + Vector2(0, -34), Color(0.75, 0.9, 1.0))


## The sea goes out for good, and the floor dries.
func _end() -> void:
	if phase == "told":
		_tell(false)
	phase = ""
	_ebb = create_tween()
	_ebb.tween_method(_stand, level, 0.0, 0.0 if GameState.settings.reduce_motion else EBB_S)
	_ebb.tween_callback(func() -> void:
		_ebb = null
		view.stone.set_shader_parameter("tideway", null)
	)


## The way the sea is about to take told in blue, or no more (the shader's
## `told`).
func _tell(on: bool) -> void:
	create_tween().tween_method(func(much: float) -> void: view.stone.set_shader_parameter("told", much), 0.0 if on else 1.0, 1.0 if on else 0.0, TELLS_S)


## The report's flood=.
func describe() -> String:
	return "%s stranded %d" % [phase if phase != "" else "dry", stranded]

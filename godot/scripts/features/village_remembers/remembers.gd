class_name Remembers
extends MapLayer
## areas: town story travel field +mountain_road* +frostgate*
## What the valley keeps of Fafnyr, before the collar comes off and after.
## Before: the traces the hero comes on, one a chapter (story.json's
## `traces`: a hollow in the ash, a voice in the smoke, a word from under the
## rock), each shown once and never after its time. After: his answer to
## Maren for the roofs (the scene `roofs`) and the wood he stacks against her
## wall from then on; and once Morvax has his answer, Fafnyr on Hilda's
## chimney every morning and the five lanterns left standing on the square.
## The rules are pure; what stands is drawn here, the wood by the town's
## yards (MapView._plan_hamlet).

const SCENE := "roofs"
## Where the scene waits for the hero: this near Maren's door.
const ROOFS_REACH := 16.0
## The round logs he brings, against the west wall of Maren's house.
const WOOD: Array[Dictionary] = [
	{"art": "woodpile", "cell": Vector2i(17, 10), "given": true},
	{"art": "woodpile", "cell": Vector2i(16, 10), "given": true},
]
## Fafnyr's mornings on the chimney end at noon, in steps since six.
const MORNING := 360.0
## His Mini World sheet at a whole size (PIX-314: a little larger drew its
## pixels uneven), his belly on the chimney's top, not his feet.
const DRAGON_SCALE := 1.0
const DRAGON_LIFT := Vector2(0, -6)
## The hollow, in pixels: a bed pressed smooth, the stones pushed round it
## (the field's own boulder, AshLand's, at half its size), and the cells the field
## leaves bare for it.
const BED := Vector2i(100, 66)
const STONES := 19
const BED_CELLS := Rect2i(40, 16, 7, 4)
## How far the row's one light reaches, in pixels.
const ROW_LIGHT := 52.0

static var _hollow: Texture2D


static func traces() -> Array:
	return Story.traces()


static func trace_id(trace: Dictionary) -> String:
	return "trace:" + String(trace["id"])


## The trace the hero comes on at `cell` of `map_id`, or {}: `met` says
## whether a condition holds (Npcs.beat_met), `seen` is the story ledger.
static func trace_at(map_id: String, cell: Vector2i, seen: Array, met: Callable) -> Dictionary:
	for trace: Dictionary in traces():
		if trace["map"] == map_id and trace_id(trace) not in seen and Vector2(cell).distance_to(_at(trace)) <= float(trace["reach"]) \
				and trace["when"].all(met) and not met.call(trace["until"]):
			return trace
	return {}


static func _at(trace: Dictionary) -> Vector2:
	return Vector2(float(trace["at"][0]), float(trace["at"][1]))


## Whether Fafnyr answers for the roofs now: the collar off, by day, the
## hero in Maren's end of town.
static func roofs_due(map_id: String, cell: Vector2i, progression: ProgressionState, steps: float) -> bool:
	return map_id == "town" and Bells.over(progression) and progression.bells == Bells.NONE and SCENE not in progression.story_seen \
			and not DayNight.is_night(steps) and Vector2(cell).distance_to(Vector2(Yards.MAREN)) <= ROOFS_REACH


## What Fafnyr has laid in the town's yards.
static func wood(progression: ProgressionState) -> Array[Dictionary]:
	return WOOD if SCENE in progression.story_seen else ([] as Array[Dictionary])


## Whether Fafnyr lies on Hilda's chimney at `steps`.
static func dragon_up(progression: ProgressionState, settlement: SettlementState, steps: float) -> bool:
	return Homecoming.chosen(progression) != "" and "hildas_forge" in Town.done_projects(settlement) and fposmod(steps, DayNight.DAY_CYCLE_STEPS) < MORNING


# --- The layer ------------------------------------------------------------------

func plan(view: MapView, slices: Slicer) -> void:
	if view.data.id == "overworld":
		slices.add("plan_hollow", func() -> void:
			for y in range(BED_CELLS.position.y, BED_CELLS.end.y):
				for x in range(BED_CELLS.position.x, BED_CELLS.end.x):
					var cell := Vector2i(x, y)
					view.bare[cell] = true
					view.patches.erase(cell)
					if view.solid_scatter.has(cell):
						view.solid_scatter.erase(cell)
						view.data.covered.erase(cell))


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id == "overworld":
		slices.add("hollow", func() -> void: _draw_hollow(view))
	elif view.data.id == "town" and Homecoming.chosen(GameState.progression) != "" and GameState.progression.bells == Bells.NONE:
		slices.add("remembers", func() -> void:
			for i in Town.lanterns().size():
				# One light for the row: with five, too many reach the hall's
				# front (test_night_light).
				view.actors.add_child(Stage.lantern(i, ROW_LIGHT if i == Town.lanterns().size() / 2 else 0.0))
			show_dragon(view, dragon_up(GameState.progression, GameState.settlement, GameState.world.steps)))


## Fafnyr on the forge or gone from it: made the first time he is there.
static func show_dragon(view: MapView, up: bool) -> void:
	var dragon := dragon_of(view)
	if dragon == null and up:
		var spec := PunyArt.monster("dragon")
		dragon = AnimatedSprite2D.new()
		dragon.sprite_frames = PunyArt.frames(spec)
		dragon.position = MapView.center(Homecoming.dragon_cell()) + DRAGON_LIFT
		dragon.scale = Vector2.ONE * DRAGON_SCALE
		dragon.play(PunyArt.pick(dragon.sprite_frames, "idle", "left"))
		dragon.speed_scale = 0.5
		dragon.add_to_group("decor")
		view.actors.add_child(dragon)
		view.set_meta("forge_dragon", dragon)
	if dragon != null:
		dragon.visible = up


static func dragon_of(view: MapView) -> AnimatedSprite2D:
	return view.get_meta("forge_dragon") if view.has_meta("forge_dragon") else null


## The hollow lying flat in the ash from the start: only its words wait for
## their chapter.
static func _draw_hollow(view: MapView) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = hollow_texture()
	for trace: Dictionary in traces():
		if trace["id"] == "hollow":
			sprite.position = (_at(trace) + Vector2(0.5, 0.5)) * TILE
	sprite.add_to_group("decor")
	view.ground.add_child(sprite)


## The bed in the Ash's inks, and its ring of the field's stones greyed by
## the ash: Shade has no such piece.
static func hollow_texture() -> Texture2D:
	if _hollow == null:
		var image := Image.create(BED.x, BED.y, false, Image.FORMAT_RGBA8)
		var middle := Vector2(BED) / 2.0
		var bed := middle - Vector2(14, 13)
		for y in BED.y:
			for x in BED.x:
				var off := ((Vector2(x, y) + Vector2(0.5, 0.5) - middle) / bed).length()
				if off < 1.0:
					# Darkest at its rim, where the ash was heaped up.
					image.set_pixel(x, y, Color(GroundDetail.INKS["K"], 0.5 if off > 0.9 else 0.28))
		# A copy: headless, get_image() hands back the shared tile itself.
		var stone: Image = PunyTerrain.sheet().tile_texture(AshLand.BOULDER).get_image().duplicate()
		stone.convert(Image.FORMAT_RGBA8)
		for y in stone.get_height():
			for x in stone.get_width():
				var ink := stone.get_pixel(x, y)
				if ink.a > 0.0:
					stone.set_pixel(x, y, Color(ink.v * 0.95, ink.v * 0.9, ink.v * 0.86, ink.a))
		stone.resize(stone.get_width() / 2, stone.get_height() / 2, Image.INTERPOLATE_NEAREST)
		var used := stone.get_used_rect()
		for i in STONES:
			# None where the hero looks in from the road, on its last side.
			var way := Vector2.from_angle(PI * 0.62 + TAU * 0.88 * i / (STONES - 1))
			image.blend_rect(stone, used, Vector2i((middle + way * (bed + Vector2(5, 4)) - Vector2(used.size) / 2.0).round()))
		_hollow = ImageTexture.create_from_image(image)
	return _hollow

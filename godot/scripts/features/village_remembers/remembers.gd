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
## yards (SettlementsLayer._plan_hamlet).

const SCENE := "roofs"
## Where the scene waits for the hero: this near Maren's door.
const ROOFS_REACH := 16.0
## The round logs he brings, against the west wall of Maren's house.
const WOOD: Array[Dictionary] = [
	{"art": "woodpile", "cell": Vector2i(17, 9), "given": true},
	{"art": "chopping_block", "cell": Vector2i(18, 10), "given": true},
]
## Fafnyr's mornings on the chimney end at noon, in steps since six.
const MORNING := 360.0
## Fafnyr with the collar off him, asleep: the last of his lying down.
const FREED := {"sheet": "bosses/fafnyr_free", "family": "ours"}
## The cells of the Ash the field leaves bare for the hollow, and what he
## pressed into them, in pixels from their corner: his flanks, turned over
## once in the night, then his chin and his tail curled round.
const BED_CELLS := Rect2i(40, 16, 7, 4)
const FLANKS: Array[Rect2i] = [Rect2i(20, 15, 50, 32), Rect2i(38, 20, 40, 28)]
const CHIN_AND_TAIL: Array[Rect2i] = [Rect2i(12, 28, 24, 16), Rect2i(68, 28, 18, 16), Rect2i(77, 24, 14, 14), Rect2i(82, 16, 10, 15), Rect2i(82, 11, 8, 10), Rect2i(77, 10, 9, 5)]
## Where the ash he heaped up round it throws its shade.
const LIP := Vector2i(1, 2)
## The Ash's own tones, dark to light (`ashfield` in tools/hand/kit.py), the
## two palest a little paler: the region's tone takes them down to the others'.
const ASH: Array[Color] = [Color("2e2434"), Color("493e4a"), Color("665a62"), Color("857a7c"), Color("b2a8a5"), Color("d6cdc5")]
## The stones where he left off pushing, short of the road: [pixel, piece,
## turned round]. Our own (`ash_stone_1` to `_3`): a stone, 0; a pair, 1; a
## chip, 2.
const STONES: Array[Array] = [
	[Vector2i(6, 19), 0, false], [Vector2i(11, 11), 1, false], [Vector2i(3, 30), 2, false], [Vector2i(4, 41), 0, false], [Vector2i(12, 45), 2, true],
	[Vector2i(27, 5), 1, true], [Vector2i(35, 7), 0, false], [Vector2i(41, 2), 2, false], [Vector2i(55, 6), 0, false], [Vector2i(62, 8), 2, true], [Vector2i(66, 3), 0, true],
	[Vector2i(90, 5), 2, false], [Vector2i(95, 10), 0, false], [Vector2i(97, 18), 1, true], [Vector2i(94, 32), 2, true], [Vector2i(88, 39), 0, false],
]
## The five lanterns' one light, as bright on the ground as one each: how far
## it reaches, in pixels, the cell it stands on (short of the hall's front,
## which has lights enough: test_night_light), how much further it goes
## across, and how strong it is.
const ROW_LIGHT := 80.0
const ROW_MIDDLE := Vector2i(40, 23)
const ROW_WIDE := 1.25
const ROW_ENERGY := 0.6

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
	return map_id == "town" and Homecoming.dragon_done(progression) and progression.bells == Bells.NONE and SCENE not in progression.story_seen \
			and not DayNight.is_night(steps) and Vector2(cell).distance_to(Vector2(Yards.MAREN)) <= ROOFS_REACH


## What Fafnyr has laid in the town's yards.
static func wood(progression: ProgressionState) -> Array[Dictionary]:
	return WOOD if SCENE in progression.story_seen else ([] as Array[Dictionary])


## Whether Fafnyr lies on Hilda's chimney at `steps`.
static func dragon_up(progression: ProgressionState, settlement: SettlementState, steps: float) -> bool:
	return Homecoming.chosen(progression) != "" and Homecoming.dragon_done(progression) and "hildas_forge" in Town.done_projects(settlement) and fposmod(steps, DayNight.DAY_CYCLE_STEPS) < MORNING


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
		return
	if _bench_stands(view):
		slices.add("plan_bench", func() -> void: view.data.covered[Homecoming.bench() + Vector2i.RIGHT] = true)
	if _row_stands(view):
		slices.add("plan_lanterns", func() -> void:
			for cell in row():
				view.data.covered[cell] = true)


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id == "overworld":
		slices.add("hollow", func() -> void: _draw_hollow(view))
		return
	if _bench_stands(view):
		slices.add("bench", func() -> void:
			# He sits on its left half, the other kept for company.
			var bench := WorldArt.sprite("things", "bench_wide")
			bench.position = MapView.center(Homecoming.bench()) + Vector2(TILE / 2.0, -1)
			bench.offset.y += 5
			bench.material = MapLayer.see_through_material()
			bench.add_to_group("decor")
			view.actors.add_child(bench)
			block(view, Homecoming.bench() + Vector2i.RIGHT))
	if _row_stands(view):
		slices.add("remembers", func() -> void:
			# One light for the five: with one each, too many reach the hall's
			# front (test_night_light).
			var light := Lights.make(MapView.center(ROW_MIDDLE), ROW_LIGHT, Lights.LANTERN, ROW_ENERGY, true)
			light.scale.x = ROW_WIDE
			light.add_to_group("decor")
			for i in row().size():
				var post := Stage.lantern(i, 0.0)
				view.actors.add_child(post)
				block(view, row()[i])
			view.actors.add_child(light)
			show_dragon(view, dragon_up(GameState.progression, GameState.settlement, GameState.world.steps)))


## The cells of the five lanterns left on the square: where the Night of Bells
## had them, clear of the way down from the hall's door, of where one reads
## the boards and of who stands about (test_village_remembers).
static func row() -> Array[Vector2i]:
	return Town.lanterns()


## Whether the five lanterns are left on the square of `view`: Morvax has his
## answer, and it is no Night of Bells (which sets out its own).
static func _row_stands(view: MapView) -> bool:
	return view.data.id == "town" and Homecoming.chosen(GameState.progression) != "" and GameState.progression.bells == Bells.NONE


## Whether Morvax's bench stands by the fountain: from the morning he waits
## there with his question, and kept for him whatever he is answered.
static func _bench_stands(view: MapView) -> bool:
	return view.data.id == "town" and Bells.over(GameState.progression) and GameState.progression.bells == Bells.NONE


## Fafnyr on the forge or gone from it: made the first time he is there. He
## lies over its slates (`roof` in its facts) and goes with its picture:
## sorted by a cell of his own, he was hidden behind its ridge.
static func show_dragon(view: MapView, up: bool) -> void:
	var dragon := dragon_of(view)
	if dragon == null and up:
		dragon = AnimatedSprite2D.new()
		dragon.sprite_frames = Figures.frames(FREED)
		dragon.offset.y = -FigureArt.feet(FREED)
		dragon.animation = "death_left"
		dragon.frame = dragon.sprite_frames.get_frame_count(dragon.animation) - 1
		dragon.add_to_group("decor")
		var forge := forge_of(view)
		if forge != null:
			var slates := HouseArt.point(forge_piece(view), Vector2.ZERO, HouseArt.about("smith")["roof"])
			dragon.position.x = slates.x
			dragon.offset.y += slates.y
			dragon.material = MapLayer.see_through_material()
			forge.add_child(dragon)
		else:
			# An ending before Hilda has her roof back: on the ground there.
			dragon.position = MapView.center(Homecoming.dragon_cell())
			view.actors.add_child(dragon)
		view.set_meta("forge_dragon", dragon)
	if dragon != null:
		dragon.visible = up


## The picture it wears, its wing up or not: what hangs on it is placed from
## that one's foot (HouseArt.point).
static func forge_piece(view: MapView) -> String:
	return "smith" + (HouseArt.GROWN if view.homes.any(func(house: Dictionary) -> bool: return house["piece"] == "smith" + HouseArt.GROWN) else "")


## Hilda's forge as it stands, null while it is a ruin.
static func forge_of(view: MapView) -> Node2D:
	for rect: Rect2i in view.houses:
		if rect.has_point(Homecoming.dragon_cell()):
			return view.houses[rect]
	return null


static func dragon_of(view: MapView) -> AnimatedSprite2D:
	return view.get_meta("forge_dragon") if view.has_meta("forge_dragon") else null


## The hollow lying flat in the ash from the start: only its words wait for
## their chapter.
static func _draw_hollow(view: MapView) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = hollow_texture()
	sprite.centered = false
	sprite.position = BED_CELLS.position * TILE
	# The ground's own, or the night turns it bluer than the ash it lies in.
	sprite.material = view.ground_tint
	sprite.add_to_group("decor")
	view.ground.add_child(sprite)


## The bed, the light on it from the upper left: the ash heaped round it, the
## wall on the light's side in the shade and the one across from it lit, and
## round them the field's stones. Laid by whole pictures, not a pixel at a
## time: it comes in a slice.
static func hollow_texture() -> Texture2D:
	if _hollow == null:
		var image := _blank()
		var bed := FLANKS + CHIN_AND_TAIL
		var pressed := _ovals(bed)
		var heap := _ovals(bed, 2)
		_lay(image, ASH[2], heap, LIP)
		_lay(image, ASH[4], heap)
		_lay(image, ASH[5], _ovals(bed, 1))
		_lay(image, ASH[1], pressed)
		var lit := _both(pressed, _moved(pressed, Vector2i(2, 3)))
		_lay(image, ASH[4], lit)
		_lay(image, ASH[3], _both(lit, _moved(pressed, Vector2i(-2, -2))))
		var deepest: Array[Rect2i] = []
		for flank in FLANKS:
			deepest.append(flank.grow_individual(-9, -8, -9, -8))
		_lay(image, ASH[2], _ovals(deepest))
		for stone: Array in STONES:
			var piece := HamletArt.picture("ash_stone_%d" % (stone[1] + 1))
			if stone[2]:
				piece.flip_x()
			image.blend_rect(piece, Rect2i(Vector2i.ZERO, piece.get_size()), stone[0])
		_hollow = ImageTexture.create_from_image(image)
	return _hollow


const WHOLE := Rect2i(Vector2i.ZERO, BED_CELLS.size * TILE)


static func _blank() -> Image:
	return Image.create(WHOLE.size.x, WHOLE.size.y, false, Image.FORMAT_RGBA8)


static func _filled(ink: Color) -> Image:
	var image := _blank()
	image.fill(ink)
	return image


## `mask` in `ink`, moved by `at`.
static func _lay(image: Image, ink: Color, mask: Image, at := Vector2i.ZERO) -> void:
	image.blit_rect_mask(_filled(ink), mask, WHOLE, at)


static func _moved(mask: Image, at: Vector2i) -> Image:
	var moved := _blank()
	moved.blit_rect_mask(mask, mask, WHOLE, at)
	return moved


## A mask of `ovals`, each `grow` pixels larger all round.
static func _ovals(ovals: Array[Rect2i], grow := 0) -> Image:
	var mask := _blank()
	for box in ovals:
		var oval := Rect2(box.grow(grow))
		for row in int(oval.size.y):
			var half := oval.size.x / 2.0 * sqrt(1.0 - pow((row + 0.5) / oval.size.y * 2.0 - 1.0, 2.0))
			var from := roundi(oval.get_center().x - half)
			mask.fill_rect(Rect2i(from, int(oval.position.y) + row, roundi(oval.get_center().x + half) - from, 1), Color.WHITE)
	return mask


## Where both masks are.
static func _both(one: Image, other: Image) -> Image:
	var mask := _blank()
	mask.blit_rect_mask(one, other, WHOLE, Vector2i.ZERO)
	return mask



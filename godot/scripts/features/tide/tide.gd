class_name Tide
extends Node2D
## areas: dungeon combat +seacave*
## The tide in the sea cave (its idea to play with): the sea breathes in and
## out on a clock of its own. At low tide its channels (`ford` cells) are wet
## sand, walked over; the water creeps up them from the middle, ankle-deep
## first, and at high tide they are shut. A raft (`raft` cells, across water
## always deep) is the other way about: the rising sea floats it across, and
## as the water leaves it drifts off again. Straight across, it holds; askew,
## it has come loose: about to go, or away, out in open water where nobody
## takes it for a bridge (raft_at). Whoever is caught, hero or foe,
## is washed to the nearest bank, and it costs them the same share of their
## health (never the hero's last point). Its numbers are depths.json's (the
## dungeon's `idea`), one clock for the whole floor, begun as the hero
## arrives; nothing is saved. As the sea always turns, no bank ever holds
## anyone (test_tide walks them all).

const FORD := "ford"
const RAFT := "raft"
const DEEP := "sea"
## Rising, the water is waded once it stands this high.
const WADED := 0.3
## How far a body's feet reach about its place, the hero's lowest: what the
## water must not close on.
const REACH := Vector2(5, 7)
## How long the sea takes to carry one caught to the bank, how far from the
## hero a tide turning is still heard, in cells.
const WASH_S := 0.3
const HEARD := 14
## How wide a board of a raft's planks (a pier's, PunyTerrain.deck) is at
## most, in pixels.
const BOARD := 4
## The furthest a raft drifts, in cells.
const DRIFT := 4
## A loose raft's slant: a pixel up or down for so many across. How often it
## swings, askew or straight again, before it goes: odd, so it goes askew.
const LEAN := 6.0
## The two ropes that hold its boards together, this far in from its ends.
const LASHED := 4
const ROPE := Color("c9a977")
const ROPE_SHADE := Color("7d5b3c")
const SWINGS := 5

var view: MapView
## The floor's channels, its rafts' places and its always deep water.
var fords: Array[Vector2i] = []
var rafts: Array[Vector2i] = []
## Seconds the tide has run, and whether the sea stands high.
var clock := 0.0
var high := false
## Bodies washed ashore this visit: the hero, and foes.
var washed := [0, 0]
var _ford_body: StaticBody2D
var _raft_body: StaticBody2D
## Each raft: its cells, its middle and how far off it lies at low water, in
## pixels; and how they lie now (raft_at).
var _rafts: Array[Dictionary] = []
var _lies := Vector2.ZERO
var _phase := ""


# --- The rule ------------------------------------------------------------------

## The tide `seconds` in: {phase, `level` of the water 0 to 1, and how far
## into its phase, `of` 0 to 1}. The sea stands `high` (is_high) from the end
## of its rise to the end of its fall.
static func at(numbers: Dictionary, seconds: float) -> Dictionary:
	var left := fposmod(seconds, period(numbers))
	for phase: String in ["low", "rise", "high", "fall"]:
		var lasts := float(numbers[phase])
		if left < lasts:
			var of := left / lasts
			var level: float = {"low": 0.0, "rise": of, "high": 1.0, "fall": 1.0 - of}[phase]
			return {"phase": phase, "level": level, "of": of}
		left -= lasts
	return {"phase": "low", "level": 0.0, "of": 0.0}


static func period(numbers: Dictionary) -> float:
	return float(numbers["low"]) + float(numbers["rise"]) + float(numbers["high"]) + float(numbers["fall"])


static func is_high(phase: String) -> bool:
	return phase == "high" or phase == "fall"


## The cells of `map` shut while the sea is `up`, or down: its channels, or
## its rafts' places.
static func shut_at(map: MapData, up: bool) -> Dictionary:
	var out := {}
	for cell: Vector2i in cells_of(map, FORD if up else RAFT):
		out[cell] = true
	return out


static func cells_of(map: MapData, tile: String) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for cell: Vector2i in map.grid:
		if map.grid[cell] == tile:
			out.append(cell)
	return out


## The rafts on `map`, each its cells side by side.
static func rafts_of(map: MapData) -> Array[Array]:
	var left := cells_of(map, RAFT)
	var out: Array[Array] = []
	while not left.is_empty():
		var each: Array[Vector2i] = [left.pop_back()]
		var i := 0
		while i < each.size():
			for step: Vector2i in BlackIce.WAYS:
				if left.has(each[i] + step):
					left.erase(each[i] + step)
					each.append(each[i] + step)
			i += 1
		out.append(each)
	return out


## How far off, in cells, a raft lies at low water: the furthest it drifts,
## DRIFT at most, onto open sea; ZERO for one with nowhere to go.
static func drift_of(map: MapData, raft: Array[Vector2i]) -> Vector2i:
	for far in range(DRIFT, 0, -1):
		for way: Vector2i in BlackIce.WAYS:
			if raft.all(func(cell: Vector2i) -> bool: return open_sea(map, cell + way * far)):
				return way * far
	return Vector2i.ZERO


## Whether `cell` is deep water with deep water all round it, corners too:
## what floats there lies out of reach of every bank, no bridge and no step.
static func open_sea(map: MapData, cell: Vector2i) -> bool:
	for y in range(-1, 2):
		for x in range(-1, 2):
			if map.tile_at(cell + Vector2i(x, y)) != DEEP:
				return false
	return true


## How a raft lies at `now`: `x` how far it has drifted off, 0 at its mooring
## to 1 away, and `y` how far askew it is. Straight, it holds; through the
## fall it swings loose (`still`, for Reduce motion, holds it askew instead,
## so its picture alone says it is about to go); then it is away, and
## straightens only as it moors again.
static func raft_at(numbers: Dictionary, now: Dictionary, still: bool) -> Vector2:
	var of: float = now["of"]
	match String(now["phase"]):
		"fall":
			return Vector2(0.0, 1.0 if still else 0.5 - 0.5 * cos(PI * SWINGS * of))
		"low":
			# Away over the first of the low water, for as long as the fall took.
			var gone := of * float(numbers["low"]) / float(numbers["fall"])
			return Vector2(1.0 if still else smoothstep(0.0, 1.0, gone), 1.0)
		"rise":
			var off := 1.0 if still else 1.0 - smoothstep(0.0, 1.0, of)
			return Vector2(off, minf(1.0, off * 4.0))
	return Vector2.ZERO


## Where the sea comes into `map`, for dungeon.gdshader's `tideway`, a texel
## a cell: red its channels, green its always deep water, under a raft's
## place too. Null where it doesn't.
static func mask(map: MapData) -> ImageTexture:
	var image := Image.create(maxi(map.size.x, 1), maxi(map.size.y, 1), false, Image.FORMAT_RGB8)
	var found := false
	for cell: Vector2i in map.grid:
		match String(map.grid[cell]):
			FORD:
				image.set_pixelv(cell, Color.RED)
				found = true
			RAFT, DEEP:
				image.set_pixelv(cell, Color.GREEN)
				found = map.style == "cave"
	return ImageTexture.create_from_image(image) if found else null


## The bank one caught on `cell` is washed to: the nearest open cell, by the
## cells of the water they are in; `cell` itself when it isn't shut.
static func bank_of(map: MapData, cell: Vector2i) -> Vector2i:
	var seen := {cell: true}
	var next: Array[Vector2i] = [cell]
	while not next.is_empty():
		var here: Vector2i = next.pop_front()
		if map.is_walkable(here) and not map.portals.has(here):
			return here
		for step: Vector2i in BlackIce.WAYS:
			var beside := here + step
			if not seen.has(beside) and (map.shut.has(beside) or map.is_walkable(beside)):
				seen[beside] = true
				next.append(beside)
	return cell


# --- The floor's own tide --------------------------------------------------------

func _init(of_view: MapView) -> void:
	view = of_view
	name = "tide"
	fords = cells_of(view.data, FORD)
	rafts = cells_of(view.data, RAFT)
	_ford_body = _blocks(fords)
	_raft_body = _blocks(rafts)
	for each: Array[Vector2i] in rafts_of(view.data):
		var middle := 0.0
		for cell in each:
			middle += MapView.center(cell).x / each.size()
		var planks := {}
		for cell in each:
			planks[cell] = "bridge"
		_rafts.append({"cells": each, "planks": planks, "middle": middle, "off": Vector2(drift_of(view.data, each) * MapView.TILE)})
	clock = float(_numbers()["start"])
	var now := at(_numbers(), clock)
	_phase = now["phase"]
	_turn(is_high(_phase))
	_show(now)


func _numbers() -> Dictionary:
	return Depths.idea(view.data.id)


func _blocks(cells: Array[Vector2i]) -> StaticBody2D:
	var body := StaticBody2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(MapView.TILE, MapView.TILE)
	for cell in cells:
		var shape := CollisionShape2D.new()
		shape.shape = box
		shape.position = MapView.center(cell)
		body.add_child(shape)
	add_child(body)
	return body


func _physics_process(delta: float) -> void:
	var world := get_tree().current_scene as World
	# Drawn ahead, or already left: the sea waits for the hero.
	if world == null or world.view != view:
		return
	clock += delta
	var now := at(_numbers(), clock)
	var phase: String = now["phase"]
	var turned := false
	if phase != _phase:
		_phase = phase
		var near := heard(world.player_cell)
		if near and phase == "rise":
			Sound.play("bucket_fill")
		elif near and phase == "fall":
			Sound.play("douse")
		if is_high(phase) != high:
			_turn(is_high(phase))
			turned = true
	_catch(world, turned)
	_show(now)


## Whether the hero at `cell` is by any of its water.
func heard(cell: Vector2i) -> bool:
	return (fords + rafts).any(func(each: Vector2i) -> bool: return maxi(absi(each.x - cell.x), absi(each.y - cell.y)) <= HEARD)


## The sea come up, or gone: what it shuts and what it opens.
func _turn(up: bool) -> void:
	high = up
	view.data.shut = shut_at(view.data, up)
	view.stone.set_shader_parameter("barred", up)
	_ford_body.collision_layer = 1 if up else 0
	_raft_body.collision_layer = 0 if up else 1


## The water and the raft as they stand at `now`: a look, but for who wades.
func _show(now: Dictionary) -> void:
	var level: float = now["level"]
	view.stone.set_shader_parameter("tide", level)
	var wade := level >= WADED and not high
	for cell in fords:
		if wade:
			view.data.shallows[cell] = true
		else:
			view.data.shallows.erase(cell)
	var lies := raft_at(_numbers(), now, GameState.settings.reduce_motion)
	if lies != _lies:
		_lies = lies
		queue_redraw()


## The rafts as they lie, board by board: askew, each stands whole pixels
## higher or lower than the last, as the wind leans cloth (sway.gdshader).
func _draw() -> void:
	var size := Vector2(BOARD, MapView.TILE)
	for raft in _rafts:
		var cells: Array[Vector2i] = raft["cells"]
		var off := (Vector2(raft["off"]) * _lies.x).round()
		for cell in cells:
			var planks := PunyTerrain.deck(raft["planks"], cell)
			var cut := Vector2(planks % PunySheet.OWN_COLUMNS, planks / PunySheet.OWN_COLUMNS) * MapView.TILE
			for x in range(0, MapView.TILE, BOARD):
				var at := Vector2(cell * MapView.TILE) + Vector2(x, 0)
				var lean := roundf((at.x + BOARD / 2.0 - float(raft["middle"])) / LEAN * _lies.y)
				draw_texture_rect_region(PunyTerrain.DECKS, Rect2(at + off + Vector2(0, lean), size), Rect2(cut + Vector2(x, 0), size))
		_lash(cells, float(raft["middle"]), off)


## Rope round a raft's boards near both ends, a turn over each: a raft, not a
## bridge somebody left short of its banks.
func _lash(cells: Array[Vector2i], middle: float, off: Vector2) -> void:
	var over := Rect2(Vector2(cells[0]), Vector2.ONE)
	for cell in cells:
		over = over.merge(Rect2(Vector2(cell), Vector2.ONE))
	over = Rect2(over.position * MapView.TILE, over.size * MapView.TILE)
	for x: float in [over.position.x + LASHED, over.end.x - LASHED - 2.0]:
		var lean := roundf((x + 1.0 - middle) / LEAN * _lies.y)
		for y in range(1, int(over.size.y) - 1):
			var twist := y % 3 == 2
			draw_rect(Rect2(Vector2(x, over.position.y + y + lean) + off, Vector2(2, 1)), ROPE_SHADE if twist else ROPE)


## Whoever stands where the sea is shut is washed to the bank; as it turns
## (`turning`), one with no more than a foot over the edge is set back off it.
## Asked every tick, so one a skill or a charge carries in is caught as well.
func _catch(world: World, turning: bool) -> void:
	var hero := world.player
	if not hero.dead and not hero.stepping and not _dry(hero, turning):
		_wash_hero(world)
	for node: Node in get_tree().get_nodes_in_group("mobs"):
		var foe := node as Enemy
		if foe == null:
			continue
		if turning:
			foe.route.ground_changed()
		if not foe.dying and foe.is_physics_processing() and not _dry(foe, turning):
			_wash_foe(foe)


## Whether `body` stands on open ground, set back from the edge if `turning`.
func _dry(body: Node2D, turning: bool) -> bool:
	var cell := Packs.cell_of(body.global_position)
	if view.data.shut.has(cell):
		return false
	if turning:
		for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
			if view.data.shut.has(Packs.cell_of(body.global_position + corner * REACH)):
				body.global_position = Packs.middle(cell)
	return true


## What the sea takes from one of `most` health.
func _cost(most: int) -> int:
	return maxi(1, roundi(most * float(_numbers()["wash"])))


func _wash_hero(world: World) -> void:
	var hero := world.player
	washed[0] += 1
	Sound.play("fish_cast")
	# As a step no blow can reach (PlayerSkills's Shadowstep), never the last
	# point of their health.
	hero.stepping = true
	_carry(hero).tween_callback(func() -> void: hero.stepping = false)
	var cost := mini(_cost(int(GameState.hero.stats["maxHp"])), GameState.hero.hp - 1)
	if cost > 0:
		GameState.upkeep.hurt(cost)
		hero.health.hp = GameState.hero.hp
		world.fx.float_number(cost, hero.global_position + Player.OVER, Color(1, 0.35, 0.35), false, hero)
	world.fx.float_text(Text.t("Washed ashore"), hero.global_position + Player.OVER - Vector2(0, 12), Color(0.75, 0.9, 1.0))


## A foe at peace was never in it: it knows its own cave, and is only out of
## the water's way.
func _wash_foe(foe: Enemy) -> void:
	foe.set_physics_process(false)
	_carry(foe).tween_callback(foe.set_physics_process.bind(true))
	if foe.hunting:
		washed[1] += 1
		foe.wounds.chip(_cost(int(foe.fighter["maxHp"])), Color(0.75, 0.9, 1.0), "fish_cast")


## `body` carried to its bank.
func _carry(body: Node2D) -> Tween:
	var bank := Packs.middle(bank_of(view.data, Packs.cell_of(body.global_position)))
	var carried := body.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	carried.tween_property(body, "global_position", bank, WASH_S)
	return carried


## The report's tide=.
func describe() -> String:
	var lie := "away" if _lies.x > 0.0 else ("askew" if _lies.y > 0.0 else "moored")
	return "%s %d %d %s washed %d %d" % [_phase, fords.size(), rafts.size(), lie, washed[0], washed[1]]

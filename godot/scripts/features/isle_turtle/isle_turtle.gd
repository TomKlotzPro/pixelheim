class_name IsleTurtle
extends Node2D
## areas: travel
## The isle that won't hold still, whole: her shell with its wood, its hut and its goats on
## it, and hung round it a head, four flippers and a tail. Nobody says what she is. She
## breathes, and everything on her with her; asleep, her head is some rocks awash. What
## wakes her is Turtle's. Awake, she carries whoever stands on her brow (`carry`): the keys
## point where to go, she comes round slowly and throws up two waves, and no haze turns her.
## Her garden never turns: her head goes round it.

enum { LIES, WINDS, WAKES, SWIMS }

const ART := "res://assets/world/isle_turtle/"
const SKIRT := 17.0
## Further up than anything on the map stands.
const FIRST := 8192.0
const Z_SWIMS := 3
## Her rows on head.png: her eye shut, half open, open; asleep with the chain on.
enum { SHUT, HALF, OPEN, AWASH }
## Pixels a second and how she gathers them, radians a second.
const SPEED := 235.0
const GAINS := 75.0
const COASTS := 95.0
const TURNS := 1.15
## How far out a flipper reaches, in pixels.
const FIN := 56.0
## A breath of hers, in seconds.
const BREATH := 7.0
const HOP_S := 0.45
## How many strokes her bow wave is drawn in, a side.
const CREST := 110
## How far from her brow one may stand, on her rim, to step onto it, and from another shore.
const ON_BROW := 110.0
const FROM_SHORE := 84.0
## The bar one walks round, from the drum's middle; and the chain from there to the rocks:
## its links, and how far it strays while nobody pulls.
const BAR := Vector2(25, 17)
const LINKS := 30
const STRAYS := 7.0
const RUST: Array[Color] = [Color("bb6a49"), Color("613448")]
const WHO := "anselm"
## Undertow's houses as they are drawn, in its own cells.
const ROOFS := Rect2i(3, 2, 20, 20)

static var here: IsleTurtle
static var _table := {}

var view: MapView
var world: World
var phase := LIES
var heading := 0.0
var velocity := Vector2.ZERO
var lid := AWASH
## Goes up at each scratch felt and dies away: how hard she shivers.
var shiver := 0.0
var wound := 0.0
var _since := 0.0
var _paddles := 0.0
var _way := 0
var _with_boat := false
var _layer := 0
var _bar := 0.0
var _clank := 0
var _turned := 0.0
## Half turns done, and how far the rocks have come for them so far.
var _hauls := 0
var _hauled := 0.0
var _chain := Node2D.new()
var _said: Label
## The wake: {at, side, born, much}, as the boat's.
var _trail: Array[Dictionary] = []
var _sea := Node2D.new()
var _under := Node2D.new()
var _rises := Node2D.new()
var _foam := Sprite2D.new()
var _shell := Sprite2D.new()
var _head: Sprite2D
var _fins: Array[Sprite2D] = []
## How far each is folded back, 0 to 1.
var _folds: Array[float] = [0.0, 0.0, 0.0, 0.0]
var _tail: Sprite2D
var _trees: Array[Sprite2D] = []
var _goats: Array[Sprite2D] = []
var _capstan: Sprite2D
var _anselm: AnimatedSprite2D
var _mark: Sprite2D
var _smoke := Node2D.new()
var _lit: Sprite2D
var _reefs: Array[Node2D] = []
## Where the haze last drew back for her.
var _parted := Vector2.INF


static func table() -> Dictionary:
	if _table.is_empty():
		_table = JSON.parse_string(FileAccess.get_file_as_string(ART + "turtle.json"))
	return _table


## Whether she has the hero on her brow, on the open sea.
static func under_way() -> bool:
	return is_instance_valid(here) and here.phase == SWIMS


## Whether the hero's map is hers and she is drawn on it.
static func about(on: World) -> bool:
	return is_instance_valid(here) and on.map.id == Offing.MAP and here.view == on.view


static func thing(name: String) -> Sprite2D:
	var box: Array = table()["things"][name]
	var out := Sprite2D.new()
	out.texture = preload("res://assets/world/isle_turtle/things.png")
	out.region_enabled = true
	out.region_rect = Rect2(box[0], box[1], box[2], box[3])
	out.centered = false
	out.offset = Vector2(-int(box[2]) / 2, 2 - int(box[3]))
	return out


func _ready() -> void:
	here = self
	y_sort_enabled = true
	_rises.y_sort_enabled = true
	_sea.light_mask = 0
	_sea.draw.connect(_draw_sea)
	# Sorted before anybody, so under their feet, though drawn where she is.
	for part: Node2D in [_sea, _under]:
		var first := Node2D.new()
		first.position.y = -FIRST + (1.0 if part == _under else 0.0)
		part.position.y = -first.position.y
		first.add_child(part)
		add_child(first)
	for i in 4:
		var fin := _part("fin")
		fin.modulate = Color(0.72, 0.86, 0.95, 0.82)
		_fins.append(fin)
		_under.add_child(fin)
	_tail = _part("fin")
	_tail.modulate = _fins[0].modulate
	_under.add_child(_tail)
	_head = _part("head")
	_under.add_child(_head)
	_foam.texture = load(ART + "foam.png")
	_foam.vframes = 3
	_foam.centered = false
	_foam.offset = -_at("foam")
	_foam.light_mask = 0
	_under.add_child(_foam)
	_shell.texture = load(ART + "shell.png")
	_shell.centered = false
	_shell.offset = -_at("shell")
	_under.add_child(_shell)
	_chain.draw.connect(_draw_chain)
	_under.add_child(_chain)
	add_child(_rises)
	for name: String in Turtle.STANDS:
		var piece := _stand(thing(name), Turtle.STANDS[name])
		if name.begins_with("oak") or name.begins_with("young"):
			piece.material = MapLayer.see_through_material()
			_trees.append(piece)
		if name == "hut":
			piece.material = MapLayer.see_through_material()
			var lit := thing(name)
			lit.texture = preload("res://assets/world/isle_turtle/things_lit.png")
			lit.material = Lights.unshaded()
			_lit = lit
			piece.add_child(lit)
			_smoke.position = Vector2(16, -60)
			_smoke.draw.connect(_draw_smoke)
			piece.add_child(_smoke)
	_capstan = _stand(thing("capstan_0"), Turtle.CAPSTAN)
	_capstan.offset.y += 4
	for i in Turtle.GOATS.size():
		_goats.append(_stand(thing("goat_%d_side" % i), Turtle.GOATS[i]))
	var art := Figures.villager(WHO)
	_anselm = AnimatedSprite2D.new()
	_anselm.sprite_frames = Figures.frames(art)
	_anselm.material = Npc.rim_material()
	var his := Node2D.new()
	his.position = Vector2(Turtle.ANSELM * 16) + Vector2(8, 8)
	_anselm.position.y = Figures.lift(art)
	his.add_child(EnemyDrawing.ground_shadow(_anselm, 1.0, _anselm.position.y))
	his.add_child(_anselm)
	_rises.add_child(his)
	_anselm.play("idle_down")
	_mark = Npc.mark_sprite("offer", false)
	his.add_child(_mark)
	_mark.position = Npc.mark_spot(_mark.texture.get_size(), _anselm.sprite_frames, "idle_down", _anselm.position, Vector2.ONE)
	settle()


func _exit_tree() -> void:
	# The drawing gone, not the world closing.
	if is_instance_valid(world) and not world.is_queued_for_deletion() and world.is_inside_tree():
		_let_go()
	if here == self:
		here = null


## Taken off her by other means (the map's travel, a fall): on foot where they are, and
## she is where she last lay.
func _let_go() -> void:
	if phase == LIES or not is_instance_valid(world) or not is_instance_valid(world.player):
		return
	if phase == SWIMS:
		world.player.z_index -= Z_SWIMS
	_hold(false, phase == SWIMS)
	phase = LIES
	if is_inside_tree() and not is_queued_for_deletion():
		settle()


static func _at(name: String) -> Vector2:
	var at: Array = table()[name]
	return Vector2(at[-2], at[-1])


func _part(name: String) -> Sprite2D:
	var cell: Array = table()[name]
	var out := Sprite2D.new()
	out.texture = load(ART + name + ".png")
	out.region_enabled = true
	out.region_rect = Rect2(0, 0, cell[0], cell[1])
	out.centered = false
	out.offset = -_at(name)
	return out


func _frame(part: Sprite2D, column: int, row: int) -> void:
	part.region_rect.position = Vector2(column, row) * part.region_rect.size


func _stand(piece: Sprite2D, cell: Vector2i) -> Sprite2D:
	piece.position = Vector2(cell * 16) + Vector2(8, 15)
	_rises.add_child(piece)
	return piece


## To where the save has her, her cells there on the map and its blockers.
func settle() -> void:
	var was := view.data.afoot.keys()
	Turtle.lay(view.data, GameState)
	for cell: Vector2i in was:
		BlockersLayer.lay(view.tile_layer, view.data, cell, true)
		view.drawn_as.erase(cell)
	for cell: Vector2i in view.data.afoot:
		if view.data.afoot[cell]:
			view.tile_layer.erase_cell(cell)
			view.drawn_as[cell] = "grass"
	position = Turtle.middle(GameState)
	heading = int(Turtle.place(GameState)["way"]) * TAU / 16.0
	velocity = Vector2.ZERO
	_trail.clear()
	_cover(true)
	_stand_before(false)
	z_index = 0
	lid = HALF if GameState.has_seen(Turtle.FRIEND) else AWASH
	reset_physics_interpolation()
	_pose(0.0)


## Her own cells are water again: she is off.
func _cast_off() -> void:
	for cell: Vector2i in view.data.afoot:
		BlockersLayer.lay(view.tile_layer, view.data, cell, true)
		view.drawn_as.erase(cell)
	view.data.afoot = {}
	_cover(false)
	# Over the reefs she passes, trees and all.
	z_index = Z_SWIMS
	_ashore = get_tree().get_nodes_in_group("decor").filter(func(thing: Node) -> bool:
		if not thing is Node2D:
			return false
		var cell := Packs.cell_of(thing.position - Vector2(0, 2))
		return Offing.ISLES.has(Offing.isle_at(cell)) and view.data.tile_at(cell) not in Offing.WATER)


func brow() -> Vector2:
	return position + Turtle.brow(heading)


## The hero's cell from her middle, and whether it is one of hers.
func local(cell: Vector2i) -> Vector2i:
	return cell - Vector2i((position / 16.0).round())


func carries(at: Vector2) -> bool:
	return GameState.has_seen(Turtle.FRIEND) and phase == LIES and at.distance_to(brow()) <= (ON_BROW if view.data.afoot.has(Packs.cell_of(at)) else FROM_SHORE)


func _physics_process(delta: float) -> void:
	_since += delta
	shiver = maxf(0.0, shiver - delta * 1.3)
	if phase != LIES and not _hopping and not world.player.position.is_equal_approx(_held_at):
		_let_go()
	match phase:
		SWIMS:
			_swim(delta)
		WINDS:
			_wind(delta)
	if phase != LIES:
		_held_at = world.player.position
	_pose(delta)


# --- Drawn ------------------------------------------------------------------------

func _pose(delta: float) -> void:
	var calm: bool = GameState.settings.reduce_motion
	var time := GameClock.played()
	var awake := lid != AWASH
	var breath := 0.0 if calm else sin(time * TAU / BREATH)
	var shakes := 0.0 if calm else shiver * sin(time * 42.0)
	var much := clampf(velocity.length() / SPEED, 0.0, 1.0)
	_rises.position = Vector2(roundf(shakes * 1.3), roundf(-breath * 1.4 - much))
	_shell.position = _rises.position
	if absf(angle_difference(_way * TAU / 16.0, heading)) > TAU / 16.0 * 0.62 or delta == 0.0:
		_way = posmod(roundi(heading / (TAU / 16.0)), 16)
	var angle := _way * TAU / 16.0
	_frame(_head, _way, lid)
	_head.position = Turtle.head_at(angle) + Vector2(0, SKIRT + (10.0 if not awake else 0.0) + roundf(breath * (1.0 if not awake else 1.8)))
	_hauled = move_toward(_hauled, _hauls, delta * 4.0)
	_chain.visible = Turtle.beat(GameState) == "chain"
	if _chain.visible:
		# The rocks come nearer on it, then up out of the water.
		_head.position -= (Vector2.from_angle(angle) * 4.0 * _hauled + Vector2(0, 5.0 * maxf(0.0, _hauled - 1.0))).round()
		_chain.queue_redraw()
	# A leg that goes by itself, as a dog's does, when the place is the right one.
	_paddles += delta * (1.4 + 4.6 * much + (26.0 if phase == LIES and shiver > 0.75 else 0.0))
	for i in 4:
		var side: float = [-1.0, 1.0, -1.0, 1.0][i]
		var off := angle + side * (0.95 if i < 2 else 2.3)
		var beat := sin(_paddles + (0.0 if i < 2 else 1.6))
		var moves := awake and (phase != LIES or shiver > 0.0)
		_fins[i].visible = awake or (i == 3 and shiver > 0.75)
		_fins[i].position = Vector2.from_angle(off) * Turtle.HALF * 0.98 + Vector2(0, SKIRT)
		# Along her side where a shore is in its way.
		_folds[i] = move_toward(_folds[i], float(not _wet(position + _fins[i].position + Vector2.from_angle(off) * FIN)), delta * 2.5)
		var points := off - side * beat * 0.38 * (1.0 if phase == SWIMS else 0.3) + side * (1.4 if i < 2 else 0.7) * _folds[i]
		var row := (0 if i < 2 else 6) + (0 if side < 0.0 else 3) + (clampi(1 + roundi(beat), 0, 2) if moves or i == 3 and shiver > 0.75 else 1)
		_frame(_fins[i], posmod(roundi(points / (TAU / 16.0)), 16), row)
	_tail.visible = awake
	_frame(_tail, posmod(_way + 8, 16), 12)
	_tail.position = -Vector2.from_angle(angle) * Turtle.HALF + Vector2(0, SKIRT)
	_foam.frame = 0 if calm else int(time * (1.6 + 4.0 * much)) % 3
	for i in _trees.size():
		_trees[i].skew = 0.0 if calm else 0.022 * sin(time * TAU / BREATH + 0.5) + 0.03 * shakes + velocity.x / SPEED * 0.03
	for i in _goats.size():
		_look(i)
	_frame_of(_capstan, "capstan_%d" % posmod(int(wound / (PI / 12.0)), 6))
	if _mark != null:
		_mark.visible = phase == LIES and Turtle.beat(GameState) in ["meet", "map"]
	_lit.visible = Weather.lamps_lit(view.data, GameState.world.steps)
	_sea.queue_redraw()
	_smoke.queue_redraw()
	if _parted != position and HazeLayer.part(view, position / 16.0):
		_parted = position


func _frame_of(piece: Sprite2D, name: String) -> void:
	var box: Array = table()["things"][name]
	piece.region_rect = Rect2(box[0], box[1], box[2], box[3])
	piece.offset = Vector2(-int(box[2]) / 2, 2 - int(box[3]) + (4 if piece == _capstan else 0))


## The goats know: while she itches they look at the place, all three.
func _look(i: int) -> void:
	var goat := _goats[i]
	var pose := ["graze", "lie", "side"][(i + int(GameClock.played() / 9.0)) % 3] as String
	var to := Vector2.ZERO
	if phase != LIES and not (phase == WINDS and _hauls < 2):
		to = Vector2.from_angle(heading)
	elif Turtle.beat(GameState) == "itch":
		to = Vector2(Turtle.ITCHES[Turtle.itches(GameState)] - Turtle.GOATS[i])
	elif Turtle.beat(GameState) in ["chain", "wake"]:
		to = Vector2(Turtle.CAPSTAN - Turtle.GOATS[i])
	if to != Vector2.ZERO:
		pose = "side" if absf(to.x) >= absf(to.y) else "front" if to.y > 0.0 else "back"
		goat.flip_h = to.x < 0.0
	_frame_of(goat, "goat_%d_%s" % [i, pose])


const SMOKE: Array[Color] = [Color("cbc8c4"), Color("a6a5b2")]


func _draw_smoke() -> void:
	for k in 6:
		var age := fposmod(GameClock.played() * 0.22 + k / 6.0, 1.0)
		var at := Vector2(sin(age * 7.0 + k) * 2.0 + age * 14.0 - velocity.x * 0.09 * age, -age * 26.0).round()
		var size := 2.0 + floorf(age * 3.0)
		_smoke.draw_rect(Rect2(at, Vector2(size, size)), Color(SMOKE[k % 2], 0.75 * (1.0 - age)))


## What she leaves on the water, the two waves at her breast, and her breath.
func _draw_sea() -> void:
	var now := GameClock.played()
	var last := []
	for i in _trail.size():
		var point := _trail[i]
		var age: float = (now - float(point["born"])) / 3.2
		var wide: float = (96.0 + 90.0 * age) * float(point["much"])
		var side: Vector2 = Vector2(point["side"]) * Vector2(1.0, 0.68)
		var at: Vector2 = Vector2(point["at"]) - position
		var ends := [at + side * wide, at - side * wide]
		if not last.is_empty() and (ends[0] as Vector2).distance_to(last[0]) < 60.0:
			var quad := PackedVector2Array([last[0], ends[0], ends[1], last[1]])
			if not Geometry2D.triangulate_polygon(quad).is_empty():
				_sea.draw_colored_polygon(quad, Color(BoatWake.SMOOTH, 0.34 * (1.0 - age)))
			for arm in 2:
				_lace(last[arm], ends[arm], age, i * 2 + arm + int(float(point["born"]) * 10.0))
		last = ends
	var much := velocity.length() / SPEED
	if much < 0.2 or GameState.settings.reduce_motion:
		return
	# Thrown off either side of her breast, whole and highest where it leaves her, torn
	# further on, with a little spray off its lip.
	for side: float in [-1.0, 1.0]:
		for k in CREST:
			var along := k / float(CREST)
			if _chance(int(now * 7.0) + k / 4, int(side) + 3) < (along - 0.4) * 1.5:
				continue
			var rolls := 0.5 + 0.28 * sin(k * 0.21 - now * 5.0) + 0.22 * sin(k * 0.53 - now * 8.0)
			var out := Vector2.from_angle(heading + side * (0.2 + along * 1.4)) * Turtle.HALF * (1.04 + 0.34 * along + 0.03 * rolls) + Vector2(0, SKIRT)
			var high := roundf((12.0 * (1.0 - along) + 2.0) * much * (0.4 + 0.6 * rolls))
			var at := (out - Vector2(1, high)).round()
			if _chance(int(now * 7.0) + k, 21 + int(side)) > along:
				_sea.draw_rect(Rect2(at, Vector2(3.0, high + 2.0)), BoatWake.LACE)
			_sea.draw_rect(Rect2(at, Vector2(3.0, 1.0 + rolls)), BoatWake.FOAM)
			if _chance(int(now * 9.0) + k, 11 + int(side)) < 0.07:
				_sea.draw_rect(Rect2(at - Vector2(-side, 3.0 + 4.0 * _chance(k, 5)), Vector2(1, 1)), BoatWake.FOAM)


func _lace(from: Vector2, to: Vector2, age: float, pick: int) -> void:
	for k in 9:
		if _chance(pick, k) < age:
			continue
		var at := from.lerp(to, k / 9.0) + Vector2(_chance(pick, k + 20) - 0.5, _chance(pick, k + 40) - 0.5) * (3.0 + 12.0 * age)
		_sea.draw_rect(Rect2(at.round(), Vector2(4.0 if age < 0.5 else 2.0, 2.0 if age < 0.4 else 1.0)), BoatWake.FOAM if age < 0.5 else BoatWake.LACE)


static func _chance(a: int, b: int) -> float:
	return absi(hash(Vector2i(a, b))) % 1000 / 1000.0


# --- Scratched ----------------------------------------------------------------------

## The oar on the ground at the map's `cell`, and what she makes of it.
func scratch(cell: Vector2i) -> void:
	if _since < 0.42:
		return
	_since = 0.0
	var felt := Turtle.scratch(local(cell), GameState)
	var at := Vector2(cell * 16) + Vector2(8, 10)
	var oar := thing("oar")
	oar.position = at - position
	_rises.add_child(oar)
	var rubs := oar.create_tween()
	for i in 3:
		rubs.tween_property(oar, "position:x", at.x - position.x + (5.0 if i % 2 == 0 else -5.0), 0.1)
	rubs.tween_callback(oar.queue_free)
	Sound.play("step_grass")
	shiver = [0.0, 0.25, 0.55, 1.0][felt]
	var says: Array = [["Nothing.", "..."], ["A shiver?"], ["The ground shivers!"], ["There!"]][felt]
	world.fx.float_text(Text.t(says[randi() % says.size()]), at + Vector2(0, -26), Color("f8ecd0") if felt < 3 else Color("fdee94"))
	if felt == 1:
		Sound.play("rumble", true, 1.5, -12.0)
	elif felt == 2:
		Sound.play("rumble", true, 1.2, -6.0)
		world.camera_rig.shake(1.2, 0.3)
	elif felt == 3:
		_found()


func _found() -> void:
	Sound.play("rumble", true, 0.7)
	shiver = 2.4
	if not GameState.settings.reduce_motion:
		world.camera_rig.shake(2.6, 1.1)
	GameState.save_now(GameState.QUIET)
	world.messages.flash([
		Text.t("The whole island sighs. Something very big kicks the water, out at the back, like a dog's leg."),
		Text.t("It purrs. Islands do not purr. The goats look at you as if you were slow."),
		Text.t("A long, happy groan. The rocks at the end lift a hand out of the water, and a chain pulls them down again."),
	][Turtle.itches(GameState) - 1])


# --- The capstan ----------------------------------------------------------------------

## Hands on a bar. The keys push it round; let go and the pawl holds.
func take_bar() -> void:
	var off := (world.player.global_position - _drum()) / BAR
	_bar = off.angle()
	phase = WINDS
	_hold(true)


func _drum() -> Vector2:
	return position + Vector2(Turtle.CAPSTAN * 16) + Vector2(8, 10)


func _wind(delta: float) -> void:
	var hero := world.player
	var asked := hero.heading() if Screen.holds() == 0 else Vector2.ZERO
	var on := Vector2(-sin(_bar), cos(_bar))
	# Round the way they began, whichever way is held then.
	var along := asked.dot(on.normalized())
	var by := 0.0
	if asked != Vector2.ZERO:
		by = signf(_turned if _turned != 0.0 else along) * Turtle.pushed(along, _turned) * delta
	_bar += by
	wound += by
	_turned += by
	hero.position = _drum() + Vector2.from_angle(_bar) * BAR
	if by != 0.0:
		hero.turn(on * signf(by))
		hero.gait.walk(hero.dir_name(), absf(by) * BAR.x, delta)
	else:
		hero.gait.halt()
	shiver = maxf(shiver, 0.18 * float(by != 0.0))
	if int(absf(_turned) / (TAU / 8.0)) > _clank:
		_clank += 1
		Sound.play("hit_blocked", true, 0.7 + 0.02 * _clank, -9.0)
		world.camera_rig.shake(0.8, 0.1)
		if _clank % 4 == 0:
			_strains(_clank / 4)
	if absf(_turned) >= TAU * Turtle.TURNS:
		_snap()


## What each half turn brings: the chain up out of the grass, the rocks nearer, the rocks out
## of the water; and what somebody says of it who doesn't look up from his map.
func _strains(half: int) -> void:
	var says := ["", Text.t("Mind! The coast isn't dry!"), Text.t("The rocks are nearer. Rocks don't do that."), Text.t("I'll have to start again.")]
	if half >= says.size():
		return
	_hauls = half
	shiver = 0.5
	Sound.play("rumble", true, 1.3 - 0.15 * half, -12.0 + 2.0 * half)
	if not GameState.settings.reduce_motion:
		world.camera_rig.shake(float(half), 0.3)
	if is_instance_valid(_said):
		_said.queue_free()
	# Clear of his roof, at his shoulder.
	_said = world.fx.say(says[half], position + Vector2(Turtle.ANSELM * 16) + Vector2(44, -32))


## From the drum to the rocks: strewn in the grass until somebody pulls, then straighter and
## higher over its shade, and dripping where it was in the sea.
func _draw_chain() -> void:
	var from := Vector2(Turtle.CAPSTAN * 16) + Vector2(8, 13)
	var to := _head.position - _head.position.normalized() * 30.0 - Vector2(0, 6)
	var taut := clampf(absf(_turned) / (TAU * Turtle.TURNS) * 1.6, 0.0, 1.0)
	var calm: bool = GameState.settings.reduce_motion
	for k in LINKS:
		var along := (k + 0.5) / LINKS
		var at := from.lerp(to, along) + Vector2(sin(along * 17.0) * 3.0, sin(along * 11.0) * STRAYS) * (1.0 - taut) * sin(PI * along)
		var high := 5.0 * taut * sin(PI * along)
		_chain.draw_rect(Rect2((at + Vector2(0, 1)).round(), Vector2(4, 1)), Color(0.13, 0.09, 0.2, 0.35))
		_chain.draw_rect(Rect2((at - Vector2(0, high)).round(), Vector2(4, 2) if k % 2 == 0 else Vector2(3, 1)), RUST[k % 2])
		if taut > 0.5 and along > 0.6 and not calm and k % 3 == 0:
			var falls := fposmod(GameClock.played() * 1.7 + k * 0.37, 1.0)
			_chain.draw_rect(Rect2((at + Vector2(1, 9.0 * falls - high)).round(), Vector2(1, 2)), Color(BoatWake.FOAM, 1.0 - falls))


## Off the bar, onto the cell beside.
func leave_bar() -> void:
	_hold(false)
	phase = LIES
	var best := Offing.NOWHERE
	var at := world.player.global_position
	for cell: Vector2i in view.data.afoot:
		if view.data.afoot[cell] and (best == Offing.NOWHERE or Packs.middle(cell).distance_to(at) < Packs.middle(best).distance_to(at)):
			best = cell
	_stand_hero(best)


func _snap() -> void:
	leave_bar()
	Turtle.set_free(GameState)
	wake()


## The hero put on `cell`, the save with them.
func _stand_hero(cell: Vector2i) -> void:
	var hero := world.player
	hero.position = Packs.middle(cell)
	hero.reset_physics_interpolation()
	world.player_cell = cell
	world.last_player_position = hero.position
	GameState.move_to(world.map, cell, hero.facing)


## The hero held, by her or by what they hold.
func _hold(held: bool, friends := false) -> void:
	var hero := world.player
	hero.aloft = held
	_held_at = hero.position
	if held:
		_layer = hero.collision_layer
		hero.collision_layer = 0
		hero.gait.halt()
	else:
		hero.collision_layer = _layer
		world.camera_rig.ahead = Vector2.ZERO
		world.camera_rig.close = false
	if friends:
		for friend in world.friends():
			friend.visible = not held
			friend.process_mode = Node.PROCESS_MODE_DISABLED if held else Node.PROCESS_MODE_INHERIT
			if not held:
				friend.come_up()


# --- She wakes --------------------------------------------------------------------------

## The chain parts, and after eighty years somebody very large looks round. Nothing is
## said while she does.
func wake() -> void:
	phase = WAKES
	_hold(true)
	world.player.face(Turtle.head_at(heading))
	var calm: bool = GameState.settings.reduce_motion
	Sound.play("ruin_falls", true, 0.8)
	if not calm:
		world.camera_rig.shake(3.0, 0.7)
	shiver = 1.4
	var anchor := thing("anchor")
	anchor.position = Turtle.head_at(heading) + Vector2(20, 6)
	_rises.add_child(anchor)
	var flies := anchor.create_tween()
	flies.set_parallel()
	flies.tween_property(anchor, "position:x", anchor.position.x - 70.0, 1.1)
	flies.tween_property(anchor, "position:y", anchor.position.y - 46.0, 0.45).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	flies.tween_property(anchor, "position:y", anchor.position.y + 50.0, 0.65).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD).set_delay(0.45)
	flies.tween_property(anchor, "rotation", -5.0, 1.1)
	flies.chain().tween_callback(anchor.queue_free)
	lid = SHUT
	# The view comes down to her eye, and stands there while it opens.
	world.camera_rig.ahead = _to_eye()
	world.camera_rig.close = true
	for step: Array in [[1.1, "bucket_fill", SHUT], [2.6, "rumble", SHUT], [1.8, "", HALF], [1.6, "", OPEN]]:
		await get_tree().create_timer(step[0], false).timeout
		if not is_inside_tree() or phase != WAKES:
			return
		if step[1] != "":
			Sound.play(step[1], true, 0.6, -6.0)
		lid = step[2]
	# She looks. Nobody is in a hurry.
	await get_tree().create_timer(3.6, false).timeout
	if not is_inside_tree() or phase != WAKES:
		return
	lid = HALF
	await get_tree().create_timer(0.35, false).timeout
	lid = OPEN
	Sound.play("distant_roar", true, 0.55, -10.0)
	await get_tree().create_timer(2.2, false).timeout
	if not is_inside_tree() or phase != WAKES:
		return
	GameState.mark_seen(Turtle.FRIEND)
	phase = LIES
	lid = HALF
	_hold(false)
	GameState.save_now()
	Sound.play("quest_done")
	world.messages.flash(Text.t("She has seen you. Behind you, a map-maker drops a pencil."))


func _to_eye() -> Vector2:
	return position + Turtle.head_at(heading) * 0.95 - world.player.position


# --- She swims --------------------------------------------------------------------------

## Off, with the hero on her brow, and their boat behind her if she lay there.
func carry() -> void:
	var boat: Dictionary = GameState.settlement.boat
	_with_boat = not boat.is_empty() and view.data.afoot.keys().any(func(cell: Vector2i) -> bool: return (cell - Vector2i(int(boat["x"]), int(boat["y"]))).length() <= 3.0)
	if _with_boat and is_instance_valid(Boat.here):
		Boat.here.queue_free()
		Boat.here = null
	var hero := world.player
	_hold(true, true)
	hero.z_index += Z_SWIMS
	_cast_off()
	var from := hero.position
	phase = SWIMS
	lid = OPEN
	_since = 0.0
	_from = from - brow()
	Sound.play("rumble", true, 0.8, -6.0)
	if not GameState.has_seen("isle:turtle:carried"):
		GameState.mark_seen("isle:turtle:carried")
		world.messages.flash(Text.t("Point, and she goes. She has been everywhere, and has missed most of it."))


var _from := Vector2.ZERO
var _hopping := false
## Where she or her capstan last had the hero.
var _held_at := Vector2.ZERO


func _swim(delta: float) -> void:
	if _hopping:
		return
	var hero := world.player
	var asked := hero.heading() if Screen.holds() == 0 else Vector2.ZERO
	var speed := velocity.dot(Vector2.from_angle(heading))
	if asked != Vector2.ZERO:
		var off := angle_difference(heading, asked.angle())
		heading += clampf(off, -TURNS * delta, TURNS * delta)
		var wanted := SPEED * clampf(0.25 + 0.75 * cos(off), 0.12, 1.0)
		speed = move_toward(speed, wanted, (GAINS if wanted > speed else COASTS) * delta)
	else:
		speed = move_toward(speed, 0.0, COASTS * delta)
	velocity = Vector2.from_angle(heading) * speed
	for step: Vector2 in [Vector2(velocity.x, 0) * delta, Vector2(0, velocity.y) * delta]:
		if step == Vector2.ZERO or clear(position + step):
			position += step
		else:
			velocity *= 0.9
			if not GameState.has_seen("isle:turtle:roofs") and Rect2i(Packs.cell_of(position - Turtle.HALF), Vector2i(Turtle.HALF / 8.0)).grow(1).intersects(Rect2i(Undertow.at(ROOFS.position), ROOFS.size)):
				GameState.mark_seen("isle:turtle:roofs")
				world.messages.flash(Text.t("She goes round Undertow. She has never cared to look down people's chimneys."))
	hero.position = brow() + _from * (1.0 - smoothstep(0.0, HOP_S, _since))
	hero.turn(Vector2.from_angle(heading))
	hero.gait.face(hero.dir_name())
	hero.sprite.play("idle_" + hero.dir_name())
	world.camera_rig.ahead = velocity * 0.3 - Turtle.brow(heading) * 0.35
	_stand_before(true)
	_leave_wake()
	var cell := Packs.cell_of(hero.position)
	if cell != world.player_cell:
		if not GameState.has_seen("isle:turtle:haze") and not Offing.open_sea().has_point(cell) and not Offing.way_in().has_point(cell):
			GameState.mark_seen("isle:turtle:haze")
			world.messages.flash(Text.t("The haze moves aside for her. She has never noticed it."))
		world.hud.cards.name_place(world.map, cell)
		Offing.charted(GameState.world.discovered.get_or_add(Offing.MAP, {}), cell)


func _leave_wake() -> void:
	var now := GameClock.played()
	while not _trail.is_empty() and now - float(_trail[0]["born"]) > 3.2:
		_trail.pop_front()
	var much := velocity.length() / SPEED
	var stern := position - Vector2.from_angle(heading) * Turtle.HALF * 0.6 + Vector2(0, SKIRT)
	if much > 0.12 and (_trail.is_empty() or stern.distance_to(_trail[-1]["at"]) >= 12.0):
		_trail.append({"at": stern, "side": velocity.orthogonal().normalized(), "born": now, "much": much})


## Whether all of her floats with her middle at `at`: no rock nor sand under her shell or
## her chin, and the map's edges well off. Shoals are nothing to her.
func clear(at: Vector2) -> bool:
	var sea := Rect2(Vector2.ZERO, Vector2(view.data.size * 16)).grow_individual(-250, -190, -250, -190)
	if not sea.has_point(at):
		# In it already (a save, an old haunt), she may come out.
		return sea.get_center().distance_to(at) < sea.get_center().distance_to(position)
	for i in 28:
		var side := Vector2.from_angle(i * TAU / 28.0) * (Turtle.HALF + Vector2(6, 4)) + Vector2(0, SKIRT * 0.5)
		if not _wet(at + side) or not _wet(at + side * 0.55):
			return false
	var nose := Turtle.head_at(heading) + Vector2(0, SKIRT)
	return _wet(at + nose) and _wet(at + nose * 1.16)


## Nor are the lone reefs, which no boat gets over: only an isle stops her, and the roofs
## of Undertow, whose streets are somebody's whenever the sea is out of them.
func _wet(at: Vector2) -> bool:
	var cell := Packs.cell_of(at)
	if ROOFS.has_point(Undertow.own(cell)):
		return false
	return view.data.tile_at(cell) in Offing.WATER or not Offing.ISLES.keys().any(func(id: String) -> bool: return Offing.box(id).has_point(cell))


## What stands dry on an isle (a belfry, a lighthouse, its folk; no drowned roof), and what
## of it is before her now, its foot further down than her middle: as high as she is drawn.
var _ashore: Array[Node] = []
var _before := {}


func _stand_before(swims: bool) -> void:
	for thing in _ashore:
		if is_instance_valid(thing) and (swims and thing.position.y > position.y) != _before.has(thing):
			thing.z_index += -Z_SWIMS if _before.has(thing) else Z_SWIMS
			if not _before.erase(thing):
				_before[thing] = true


## What stands on a reef she lies over is under her, and back when she goes.
func _cover(covered: bool) -> void:
	for thing: Node2D in _reefs:
		if is_instance_valid(thing):
			thing.visible = true
			if thing is CollisionObject2D:
				(thing as CollisionObject2D).collision_layer = 1
	_reefs.clear()
	if not covered:
		return
	for node in get_tree().get_nodes_in_group("decor"):
		var thing := node as Node2D
		if thing != null and thing.get_parent() == get_parent() and view.data.afoot.has(Packs.cell_of(thing.position - Vector2(0, 2))):
			_reefs.append(thing)
			thing.visible = false
			if thing is CollisionObject2D:
				(thing as CollisionObject2D).collision_layer = 0


## The dry land her brow is by, NOWHERE on open water.
func shore() -> Vector2i:
	return Offing.ashore(view.data, Packs.cell_of(brow()), Vector2.from_angle(heading), 5) if phase == SWIMS else Offing.NOWHERE


func word() -> String:
	return Text.t("Let go") if phase == WINDS else Text.t("Go ashore") if shore() != Offing.NOWHERE else Text.t("Rest here")


## What the prompt stands over while she or her capstan has the hero.
static func rests_at() -> Rect2:
	if not is_instance_valid(here) or here.world == null or here.phase not in [SWIMS, WINDS] or here._hopping or here.velocity.length() > SPEED * 0.6:
		return Rect2()
	return Rect2(here.world.player.position - Vector2(8, 24), Vector2(16, 32))


## E aboard: she lies where she is, on whole cells, and is ground again.
func rest() -> void:
	var to := shore()
	var at := Vector2i((position / 16.0).round())
	if not clear(Vector2(at * 16)):
		at = Vector2i((position / 16.0).floor())
	Turtle.moor(at, posmod(roundi(heading / (TAU / 16.0)), 16), GameState)
	# And on the chart, where the hero sees her lie, no longer where they found her.
	GameState.settlement.turtle.merge({"day": Gathering.day_of(GameState.world.steps), "sx": at.x, "sy": at.y}, true)
	_hopping = true
	velocity = Vector2.ZERO
	settle()
	if _with_boat:
		var berth := Turtle.berth(view.data, Packs.cell_of(position - Turtle.head_at(heading)))
		GameState.settlement.boat = {} if berth == Offing.NOWHERE else {"x": berth.x, "y": berth.y, "way": _way}
	var cell := to if to != Offing.NOWHERE else _brow_cell()
	var from := world.player.position
	var hop := create_tween()
	hop.tween_method(func(by: float) -> void:
		world.player.position = from.lerp(Packs.middle(cell), by) - Vector2(0, 14.0 * sin(PI * by) * float(to != Offing.NOWHERE)), 0.0, 1.0, HOP_S)
	await hop.finished
	_hopping = false
	phase = LIES
	world.player.z_index -= Z_SWIMS
	_hold(false, true)
	_stand_hero(cell)
	var isle := Offing.isle_at(cell)
	if isle != "":
		GameState.mark_seen(Offing.landed_mark(isle))
	GameState.save_now()


func _brow_cell() -> Vector2i:
	var best := Offing.NOWHERE
	for cell: Vector2i in view.data.afoot:
		if view.data.afoot[cell] and (best == Offing.NOWHERE or Packs.middle(cell).distance_to(brow()) < Packs.middle(best).distance_to(brow())):
			best = cell
	return best


func _unhandled_input(event: InputEvent) -> void:
	if phase not in [WINDS, SWIMS] or _hopping or Screen.holds() > 0:
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		if phase == WINDS:
			leave_bar()
		elif _since > HOP_S:
			rest()

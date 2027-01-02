class_name MarchRoad
extends March
## areas: story combat town travel
## The march from the castle's stair to Morvax's door: dusk on the avenue, the
## people at their doors with a lamp and nobody making a speech; then the
## mountain road, where the old kings' gate shuts at the sound of so many boots
## and Blackiron opens it, and where the wind has the last stretch to itself and
## the Frostgate's people lead. Whoever isn't there is done without: neither of
## the two stops anybody for long.

## The way they have come by when the hero is first seen on each map, and from
## how far along it they are seen (out of the castle's door; under the gate).
const CAME := {
	Ascent.TOWN: [[Vector2(2104, 300), Vector2(2060, 348), Vector2(1720, 360)], 0.0],
	Ascent.ROAD: [[Vector2(280, 860), Vector2(280, 376)], 424.0],
}
## Who sees them off, along the way out: each cell, and the way they look.
const DOORS := [[106, 19, "down"], [101, 19, "down"], [95, 19, "down"], [90, 19, "down"], [85, 19, "down"], [79, 19, "down"]]
const PIP := [39, 3, "down"]
## The lamp each has in hand: where it hangs from their feet, and its light.
const LAMP := Vector2(8, -10)
const LAMP_REACH := 58.0
## The kings' gate across the road: the middle of its foot, and where its bars are
## stopped and where they give. It has its ground to itself (Ascent.GATE_GROUND; its wyverns
## nest up on the lintel), its west pier in the pass's trees and its east one on open ground.
const GATE := Vector2(416, 250)
const PIER: Array[Vector2i] = [Vector2i(28, 15), Vector2i(29, 15)]
const GATE_WIDE := 80.0
const HEARS := 74.0
const LIFTS := 62.0
const FALL_S := 0.34
## The windy stretch along the brow, and the gusts that come down it.
const WINDY := Rect2(324, 136, 122, 76)
const GUST_S := 4.6
const CARRIES := 46.0
const STREAKS := 46
## Morvax at his door.
const MORVAX := Vector2(312, 114)
const AT_HIM := 34.0

var gate: Sprite2D
var bars: Sprite2D
var morvax: Marcher
## How high the bars are, and what has been done of the gate: "open" (nobody has
## come), "shut", "lifting", "up".
var high := LIFTS
var gate_is := "open"
var wind := 0.0
var _bar: StaticBody2D
var _streaks: Node2D
var _roped: Array[Marcher] = []
var _gusting := 0.0
var _pip_said := false
var _blown := false


static func clear_ground(view: MapView) -> void:
	for cell in Ascent.gate_cells(view.data.id):
		if view.solid_scatter.erase(cell):
			view.data.covered.erase(cell)
		view.bare[cell] = true
	for cell in PIER:
		view.data.covered[cell] = true


## The gate as it stands on the mountain road the year round, its bars up.
static func stand_gate(view: MapView) -> void:
	var frame := WorldArt.sprite("march", "gate")
	frame.name = "kings_gate"
	frame.position = GATE
	frame.material = MapLayer.see_through_material()
	view.stand.add_child(frame)
	for cell in PIER:
		MapLayer.block(view, cell)
	var iron := WorldArt.sprite("march", "bars")
	iron.name = "bars"
	iron.show_behind_parent = true
	frame.add_child(iron)
	_hang(iron, LIFTS)


## The bars `up` px off the ground: what is over the lintel's foot is inside it.
static func _hang(iron: Sprite2D, up: float) -> void:
	var size := WorldArt.size("march", "bars")
	iron.region_enabled = true
	iron.region_rect = Rect2(0, roundf(up), size.x, size.y - roundf(up))


func _sets_out() -> void:
	var map_id := view.data.id
	var way: Array[Vector2] = []
	way.assign(CAME[map_id][0])
	# Woken on the way, they are down the road from where the hero stands.
	var hero := world.player.global_position
	if map_id == Ascent.ROAD and hero.distance_to(way[-1]) > 48.0:
		way.assign(_road_to(hero))
	column = Column.new(world, way, CAME[map_id][1])
	add_child(column)
	world.camera_rig.stands_back = true
	if map_id == Ascent.ROAD:
		_set_road()
	else:
		for door: Array in DOORS:
			var lamp := WorldArt.sprite("garrison", "lamp_lit")
			lamp.material = Lights.unshaded()
			lamp.position = Packs.middle(Vector2i(door[0], door[1])) + Vector2(0, 1)
			lamp.offset += LAMP
			lamp.add_child(Lights.make(LAMP, LAMP_REACH, Marcher.TORCH_LIGHT, 0.8, true))
			add_child(lamp)


## The road from its foot to `spot`, for a column found already on it.
func _road_to(spot: Vector2) -> Array[Vector2]:
	var out: Array[Vector2] = [CAME[Ascent.ROAD][0][0]]
	var from: Vector2i = Ascent.COMES_TO[Ascent.ROAD]
	var to := Packs.cell_of(spot)
	for cell in Packs.route(Packs.route_grid(view.data, Rect2i(Vector2i.ZERO, view.data.size)), from, to):
		out.append(Packs.middle(cell))
	return out if out.size() > 1 else Array(CAME[Ascent.ROAD][0], TYPE_VECTOR2, "", null)


func _set_road() -> void:
	gate = view.stand.get_node("kings_gate")
	bars = gate.get_node("bars")
	gate_is = "up" if GameState.has_seen(Ascent.GATE) else "open"
	_bar = StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(GATE_WIDE, 10)
	shape.shape = box
	shape.disabled = true
	_bar.add_child(shape)
	_bar.position = GATE - Vector2(0, 4)
	add_child(_bar)
	morvax = Marcher.new(world, {"sheet": "morvax", "group": ""})
	morvax.facing = "down"
	morvax.position = MORVAX
	add_child(morvax)
	_streaks = Node2D.new()
	_streaks.z_index = 20
	_streaks.material = Lights.unshaded()
	_streaks.draw.connect(_draw_wind)
	add_child(_streaks)


func _goes(delta: float) -> void:
	var hero := world.player.global_position
	if world.map.id == Ascent.TOWN:
		if not _pip_said and hero.y < 8.0 * MapView.TILE and absf(hero.x - 40.5 * MapView.TILE) < 60.0:
			_pip_said = true
			world.messages.log_here(Ascent.words()["pip"])
		return
	if gate_is == "open" and hero.y > GATE.y and hero.distance_to(GATE) < HEARS:
		_shuts()
	_blow(hero, delta)


# --- The kings' gate ----------------------------------------------------------

func _shuts() -> void:
	gate_is = "shut"
	_bar.get_child(0).disabled = false
	var falls := create_tween()
	falls.tween_method(_lift, LIFTS, 0.0, FALL_S).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	falls.tween_callback(func() -> void:
		Sound.play("strike")
		world.camera_rig.shake(5.0, 0.35)
		world.fx.dust(GATE + Vector2(-20, 2))
		world.fx.dust(GATE + Vector2(20, 2)))
	world.messages.log_here(Ascent.words()["gate"]["falls"])
	var wait := create_tween()
	wait.tween_interval(1.6)
	wait.tween_callback(_to_the_gate)


func _lift(up: float) -> void:
	high = up
	_hang(bars, up)


## Whoever opens it, up to the bars past the hero.
func _to_the_gate() -> void:
	var theirs := not column.of("blackiron").is_empty()
	var hands := column.some("blackiron", 3)
	var said: Array = Ascent.words()["gate"]["blackiron" if theirs else "others"]
	var at := 0
	for one in hands:
		one.set_meta("posted", true)
		one.go(GATE + Vector2(-26 + 26 * at, 10), (func() -> void:
			one.look("up")
			if one == hands[-1]:
				_heave(hands, said, theirs)))
		at += 1


## Three heaves by those whose grandfathers made it; without them, one push.
func _heave(hands: Array[Marcher], said: Array, theirs: bool) -> void:
	gate_is = "lifting"
	var work := create_tween()
	hands[0].say(said[0], true)
	work.tween_interval(1.1)
	work.tween_callback(hands[1 % hands.size()].say.bind(said[1]))
	work.tween_interval(1.9)
	var from := 0.0
	for share: float in ([0.3, 0.64, 1.0] if theirs else [1.0]):
		if theirs:
			work.tween_callback(hands[0].say.bind(said[2] if from == 0.0 else said[3], true))
		work.tween_callback(func() -> void:
			Sound.play("rumble")
			for one in hands:
				one.sprite.play(Figures.pick(one.sprite.sprite_frames, "give", "up")))
		work.tween_method(_lift, from * LIFTS, share * LIFTS, 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		work.tween_callback(world.camera_rig.shake.bind(2.0, 0.2))
		work.tween_interval(0.45)
		from = share
	work.tween_callback(func() -> void:
		gate_is = "up"
		_bar.get_child(0).disabled = true
		GameState.mark_seen(Ascent.GATE)
		Sound.play("shortcut_open")
		hands[-1].say(said[-1])
		for one in hands:
			column.falls_in(one))


# --- The wind -----------------------------------------------------------------

## Along the brow: a gust in so many seconds, which takes the torches and carries
## the hero back, unless they are on the Frostgate's rope.
func _blow(hero: Vector2, delta: float) -> void:
	var in_it := WINDY.has_point(hero)
	if in_it and not GameState.has_seen(Ascent.LEDGE) and not _blown:
		_blown = true
		_into_the_wind()
	_gusting = fmod(_gusting + delta, GUST_S) if in_it else 0.0
	var blows := clampf(sin(_gusting / GUST_S * TAU) * 1.6, 0.15, 1.0) if in_it else 0.0
	wind = move_toward(wind, blows, delta * 2.2)
	Marcher.calm = 1.0 - 0.75 * wind
	if wind > 0.35 and in_it and _roped.is_empty():
		_push(Vector2(CARRIES * (wind - 0.3) * delta, 0))
	if _blown and not in_it and not GameState.has_seen(Ascent.LEDGE) and hero.x < WINDY.position.x + 20.0:
		_out_of_it()
	if wind > 0.0 or not _roped.is_empty():
		_streaks.queue_redraw()


func _into_the_wind() -> void:
	var said: Array = Ascent.words()["ledge"]["others" if column.of("frostgate").is_empty() else "frostgate"]
	_roped = column.of("frostgate").slice(0, 2)
	Sound.play("whiff")
	for one in _roped:
		one.set_meta("posted", true)
	_lead_on()
	var who := column.some("frostgate", 2)
	who[0].say(said[0], true)
	get_tree().create_timer(2.4, false).timeout.connect(who[1 % who.size()].say.bind(said[1]))


## The Frostgate's two before the hero, as far on as the rope lets them.
func _lead_on() -> void:
	if _roped.is_empty():
		return
	for i in _roped.size():
		var to := Vector2(maxf(WINDY.position.x - 6.0 - 16.0 * (_roped.size() - i), world.player.global_position.x - 20.0 - 16.0 * i), 152.0)
		_roped[i].go(to, Callable(), 110.0)
	get_tree().create_timer(0.3, false).timeout.connect(_lead_on)


func _out_of_it() -> void:
	GameState.mark_seen(Ascent.LEDGE)
	var who := column.some("frostgate", 1)
	who[0].say(Ascent.words()["ledge"]["frostgate" if not _roped.is_empty() else "others"][2], true)
	for one in _roped:
		column.falls_in(one)
	_roped.clear()
	_streaks.queue_redraw()


func _draw_wind() -> void:
	if not _roped.is_empty():
		var last := _roped[-1].position + Vector2(0, -9)
		for to: Vector2 in [_roped[0].position + Vector2(0, -9), world.player.global_position + Vector2(0, -9)] + column.people.filter(func(one: Marcher) -> bool: return one not in _roped and WINDY.grow(40).has_point(one.position)).map(func(one: Marcher) -> Vector2: return one.position + Vector2(0, -9)):
			var mid := (last + to) / 2.0 + Vector2(0, 5)
			_streaks.draw_polyline([last, mid, to], Color("d9c49a"), 1.0)
			last = to
	var now := GameClock.played()
	for i in STREAKS:
		var age := fmod(now * (1.5 + 0.11 * (i % 7)) + i * 0.618, 1.0)
		var at := WINDY.position + Vector2(-130.0 + 330.0 * age, -46.0 + fmod(i * 37.0, 132.0) + 14.0 * age)
		_streaks.draw_rect(Rect2(at.round(), Vector2(5 + i % 9, 1)), Color(0.86, 0.91, 1.0, 0.62 * wind * sin(age * PI)))


# --- Morvax -------------------------------------------------------------------

func _by_him() -> bool:
	return morvax != null and (GameState.has_seen(Ascent.LEDGE) or not _blown) and world.player.global_position.distance_to(morvax.position) < AT_HIM and not Ascent.letter_read(GameState)


func prompt() -> Variant:
	return Rect2(morvax.position - Vector2(9, 32), Vector2(18, 32)) if _by_him() else null


## His letter, at his own door; then what he knows, and out of the way.
func presses() -> bool:
	if not _by_him():
		return false
	morvax.look(Gait.dir_of(world.player.global_position - morvax.position))
	world.player.face(morvax.position - world.player.global_position)
	var him := Npcs.by_id(Ascent.MORVAX, [])
	var box := DialogueBox.new()
	box.npc = {"id": "march", "name": him["name"], "sprite": him["sprite"], "lines": Letters.answer(Letters.fifth_quest()).slice(0, 2) + Ascent.words()["letter"]}
	box.must_hear = true
	GameState.dialogue_closed.connect(func(_who: String) -> void:
		world.messages.log_here(GameState.questing.deliver(Ascent.MORVAX))
		morvax.go(MORVAX + Vector2(26, 4), func() -> void:
			morvax.look("left")
			morvax.say(Ascent.words()["stair"])), CONNECT_ONE_SHOT)
	world.add_child(box)
	return true


func leads() -> Dictionary:
	var title := Text.t("The march")
	if world.map.id == Ascent.TOWN:
		return Bearing.at_place(title, Text.t("Lead them out by the north gate"), Ascent.TOWN, Vector2i(40, 2))
	if not GameState.has_seen(Ascent.GATE):
		return Bearing.at_place(title, Text.t("Lead them up the mountain road"), Ascent.ROAD, Vector2i(27, 14))
	if not Ascent.letter_read(GameState):
		return Bearing.at_place(title, Text.t("Give Morvax his letter"), Ascent.ROAD, Packs.cell_of(MORVAX))
	return Bearing.at_place(title, Text.t("Take the stair behind his anvil"), Ascent.ROAD, Vector2i(17, 5))


func says() -> String:
	if world.map.id == Ascent.TOWN:
		return "%s; avenue" % super()
	return "%s; gate %s%s%s" % [super(), gate_is, ".windy" if wind > 0.3 else "", ".read" if Ascent.letter_read(GameState) else ""]


func _exit_tree() -> void:
	world.camera_rig.stands_back = false
	Marcher.calm = 1.0

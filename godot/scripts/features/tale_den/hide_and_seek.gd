class_name HideAndSeek
extends Node2D
## areas: town story
## The second trial, and the game Nell plays again at dusk: one counts at the well
## with one's eyes shut, then looks for four children in ten places
## (NightGuard.PLACES). Each found trails along behind and is no help whatever. The
## time is kept once the tale is told.

const WELL_SIDE := Vector2i(35, 32)
const LINE_S := 1.15
## How far apart the lids are wide open and between two lashes (Eyelids.open), and how
## long they take to shut.
const WIDE := 3.4
const SLIT := 0.17
const LID_S := 0.45
## The children run off one after the other, from the well.
const LEAVES_S := 1.3
const GIGGLES := 3.6 * 16
const EVERY_S := 2.6
const APART := 15
## Walked into, one is found as well.
const TOUCH := 17.0

var world: World
var first := not Tales.told(NightGuard.ID, GameState)
## Who is behind what still, {place: Hider}, and whose turn each is (HIDERS).
var behind := {}
var who := {}
## Those found, in order, and the hero's steps they follow.
var found: Array[Hider] = []
var _trail: Array[Vector2] = []
var goose: Sprite2D
var counting := true
var began := 0.0
## They looked between their lashes as they counted.
var peeked := false
var _lids: Eyelids
var _counts := 0.0
var _tick := 0.0
var _helps := 4.0

## The game on the square now, null for none.
static var now: HideAndSeek


## Whether E at `cell` looks behind what stands there, whatever it is else: the two
## boards opened the village's works.
static func looks_behind(cell: Vector2i) -> bool:
	return is_instance_valid(now) and now.is_inside_tree() and NightGuard.place_at(cell) != ""


func _ready() -> void:
	now = self
	for id: String in [NightGuard.PIP, NightGuard.NELL, "crowd_kid", "pit_lad"]:
		_away(id)
	y_sort_enabled = true
	_count()


## Whoever hides isn't about the town as well.
func _away(id: String) -> void:
	var child := Guards.one(world, id)
	if child != null:
		child.data = child.data.merged({"hours": [0, 0], "wander": false}, true)
		child.set_away(true)


func _count() -> void:
	var hero := world.player
	_hold(true)
	_lids = Eyelids.new()
	_lids.open = WIDE
	_lids.night = Weather.lamps_lit(world.map, GameState.world.steps)
	add_child(_lids)
	var shut := 0.01 if GameState.settings.reduce_motion else LID_S
	var tween := create_tween()
	tween.tween_property(_lids, "open", 0.0, shut).set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(func() -> void:
		hero.position = MapView.center(WELL_SIDE)
		hero.reset_physics_interpolation()
		hero.face(Vector2.LEFT)
		hero.drawing.play("idle")
		world.camera_rig.cut()
		_hide()
		_lids.keys.show())
	var lines: Array = Tales.by_id(NightGuard.ID)["cries"]["count"]
	for i in lines.size():
		# Left and right, as they are heard, and clear of what is seen between the lashes.
		var line := _lids.says(lines[i], [Vector2(330, 250), Vector2(40, 220), Vector2(620, 200), Vector2(620, 480), Vector2(330, 250)][i])
		tween.tween_callback(_heard.bind(i))
		tween.tween_property(line, "modulate:a", 1.0, 0.15)
		tween.tween_interval(LINE_S)
		tween.tween_property(line, "modulate:a", 0.0, 0.15)
	tween.tween_callback(func() -> void:
		counting = false
		for place: String in behind:
			behind[place].position = _behind(place)
			behind[place].facing = "down"
			behind[place].rest()
		_lids.keys.hide())
	tween.tween_property(_lids, "open", WIDE, shut).set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(func() -> void:
		_lids.queue_free()
		_lids = null
		began = GameClock.played()
		_hold(false))


## The count goes by: they run off, and whoever holds a key down sees them go, between
## two lashes, and is seen.
func _counted(delta: float) -> void:
	if who.is_empty():
		return
	_counts += delta
	for i in behind.size():
		if _counts > 0.4 + i * LEAVES_S:
			var place: String = behind.keys()[i]
			behind[place].go(_behind(place), delta)
	var looks := Input.is_action_pressed("interact") or Input.is_action_pressed("attack") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	_lids.open = move_toward(_lids.open, SLIT if looks and _counts > 0.3 else 0.0, delta * 1.4)
	if _lids.open >= SLIT and not peeked:
		peeked = true
		Sound.play("ring_hit", true, 0.8, -6.0)
		create_tween().tween_property(_lids.says(Guards.cry("saw"), Vector2(330, 560)), "modulate:a", 1.0, 0.1)


func _heard(line: int) -> void:
	match line:
		1, 3:
			for step in 5:
				get_tree().create_timer(step * 0.16, false).timeout.connect(Sound.play.bind("step_stone", true, 1.3, -3.0 - step * 3.0))
		2:
			Sound.play("door", true, 1.1, -6.0)


func _hide() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = randi()
	who = NightGuard.hidden(first, dice)
	for place: String in who:
		var one: Dictionary = NightGuard.HIDERS[who[place]]
		var child := Hider.new(one["look"])
		child.position = MapView.center(WELL_SIDE) + Vector2(-40 + 26 * behind.size(), 14 if behind.size() % 2 else -12)
		child.set_meta("id", one["id"])
		world.actors.add_child(child)
		behind[place] = child
		if one["tell"] == "goose":
			goose = WorldArt.sprite("tale_den", "goose_stand")
			var side := 1.0 if child.position.x < 40 * 16 else -1.0
			goose.position = MapView.center(NightGuard.PLACES[place][0]) + Vector2(side * 30, 7)
			# Drawn looking right.
			goose.flip_h = side > 0
			goose.add_to_group("decor")
			world.actors.add_child(goose)


static func _behind(place: String) -> Vector2:
	return MapView.center(NightGuard.PLACES[place][0]) + NightGuard.PLACES[place][1]


func _physics_process(delta: float) -> void:
	if counting:
		_counted(delta)
		return
	var feet := world.player.position
	if _trail.is_empty() or _trail[0].distance_to(feet) > 1.0:
		_trail.push_front(feet)
		if _trail.size() > APART * (NightGuard.HIDERS.size() + 1) * 2:
			_trail.pop_back()
	for i in found.size():
		found[i].go(_trail[mini(APART * (i + 1), _trail.size() - 1)], delta)
	_tick += delta
	for place: String in behind.keys():
		if feet.distance_to(behind[place].position) < TOUCH:
			_find(place)
	for place: String in behind:
		var child: Hider = behind[place]
		var at := _behind(place)
		match NightGuard.HIDERS[who[place]]["tell"]:
			"peeks":
				var up := fmod(_tick, EVERY_S) < 0.7
				child.position = at + (Vector2(signf(NightGuard.PLACES[place][1].x) * 4, -4) if up else Vector2.ZERO)
			"giggles":
				if fmod(_tick, EVERY_S) < delta and feet.distance_to(at) < GIGGLES:
					world.fx.say(Guards.cry("giggle"), at + Vector2(0, -28))
	if goose != null and fmod(_tick, 1.7) < delta:
		goose.texture = WorldArt.texture("tale_den", "goose_stand", randi() % 2)
	_helps -= delta
	if _helps <= 0.0 and not found.is_empty() and not behind.is_empty():
		_helps = randf_range(5.0, 8.0)
		var helper: Hider = found[randi() % found.size()]
		world.fx.say(Guards.cry("help"), helper.position + Vector2(0, -34))


func prompt_at(cell: Vector2i) -> Variant:
	if counting or NightGuard.place_at(cell) == "":
		return null
	return world.interaction.things.as_drawn(cell)


func interact(cell: Vector2i) -> bool:
	if counting:
		return true
	var place := NightGuard.place_at(cell)
	if place == "":
		return false
	if behind.has(place):
		_find(place)
	else:
		world.fx.say(Guards.cry("nobody"), world.player.position + Player.OVER)
	return true


func _find(place: String) -> void:
	var child: Hider = behind[place]
	behind.erase(place)
	if goose != null and NightGuard.HIDERS[who[place]]["tell"] == "goose":
		world.fx.say(Guards.cry("freeze"), goose.position + Vector2(0, -28))
		Sound.play("goose", true, 1.0, -4.0)
	found.append(child)
	child.position = MapView.center(world.player_cell)
	_helps = maxf(_helps, 3.5)
	Sound.play("ring_hit")
	world.fx.say(Guards.cry("found", found.size() - 1), child.position + Vector2(0, -44))
	if behind.is_empty():
		_all_found()


func _all_found() -> void:
	var took := int(GameClock.played() - began)
	var best := int(Tales.kept(NightGuard.ID, "best", GameState, 0))
	var record := best == 0 or took < best
	if record:
		Tales.keep(NightGuard.ID, "best", took, GameState)
	Sound.play("ring_done")
	var says: String = Guards.cry("best") % NightGuard.said_time(took) if record else Guards.cry("time") % [NightGuard.said_time(took), NightGuard.said_time(best)]
	world.messages.flash(says)
	if not GameState.settings.reduce_motion:
		for child in found:
			var stood := child.sprite.position.y
			var up := child.sprite.create_tween()
			for time in 3:
				up.tween_property(child.sprite, "position:y", stood - RevealScreen.HOP, 0.12).set_ease(Tween.EASE_OUT)
				up.tween_property(child.sprite, "position:y", stood, 0.12).set_ease(Tween.EASE_IN)
	get_tree().create_timer(1.6, false).timeout.connect(_over)


## Pip and Nell go on as themselves from where they stand, the other two home.
func _over() -> void:
	if not is_inside_tree():
		return
	for i in found.size():
		var id: String = found[i].get_meta("id")
		var left := found[i].create_tween()
		left.tween_property(found[i], "modulate:a", 0.0, 0.4)
		left.tween_callback(found[i].queue_free)
		if id in [NightGuard.PIP, NightGuard.NELL]:
			var was := Guards.one(world, id)
			if was != null:
				was.queue_free()
			world.folk.walk_in(Npcs.by_id(id, []), Packs.cell_of(found[i].position))
	# What comes next, and Nell's rule to whoever looked.
	if first or peeked:
		Guards.cries(world, NightGuard.NELL, "next" if first else "wed", 1 if peeked else 0)
	if first:
		Tales.go_on(NightGuard.ID, GameState)
	queue_free()


func _hold(held: bool) -> void:
	world.player.velocity = Vector2.ZERO
	world.player.set_physics_process(not held)
	world.player.set_process_unhandled_input(not held)


func _exit_tree() -> void:
	if is_instance_valid(world) and is_instance_valid(world.player) and counting:
		_hold(false)
	for child: Variant in behind.values():
		if is_instance_valid(child):
			(child as Node).queue_free()
	if is_instance_valid(goose):
		goose.queue_free()


func describe() -> String:
	return "seek:%s found %d" % ["counts" if counting else ",".join(who.keys()), found.size()]


## The harness: a wrong place first when `badly`, then each of the four.
func played_by(how: String) -> void:
	if counting or behind.is_empty():
		return
	if how == "badly" and found.is_empty():
		interact(NightGuard.PLACES[NightGuard.PLACES.keys().filter(func(place: String) -> bool: return not who.has(place))[0]][0])
	interact(NightGuard.PLACES[behind.keys()[0]][0])

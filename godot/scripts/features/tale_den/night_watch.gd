class_name NightWatch
extends Node2D
## areas: story night rooms
## The watch, in the den: Pip lasts four minutes, Nell nine; a blanket over each,
## and the one left awake goes up for a minute and has the night to themselves.

enum { PIP_UP, PIP_OUT, NELL_UP, NELL_OUT, ALONE }
const UP_S := 3.4
## Where each lies, the foot of their picture.
const LIES := {"pip": Vector2(50, 84), "nell": Vector2(158, 84)}
const REACH := 26.0
const OUTSIDE := Vector2i(43, 21)
## The river by night, where the star goes by.
const RIVER := Vector2i(66, 31)
const LAMP := Vector2i(49, 30)

var world: World
var at := PIP_UP
var _left := UP_S
var _lying: AnimatedSprite2D


func _ready() -> void:
	Guards.cries(world, NightGuard.PIP, "pip_watch")


func _physics_process(delta: float) -> void:
	_left -= delta
	if _left > 0.0:
		return
	match at:
		PIP_UP:
			_sleeps(NightGuard.PIP, "pip")
		NELL_UP:
			_sleeps(NightGuard.NELL, "nell")
		ALONE:
			set_physics_process(false)
			_alone(world)


func _sleeps(id: String, who: String) -> void:
	at += 1
	var child := Guards.one(world, id)
	if child != null:
		child.data = child.data.merged({"hours": [0, 0]}, true)
		child.set_away(true)
	_lying = _asleep(who, false)
	world.messages.flash(Guards.cry(who + "_out"))


func _asleep(who: String, warm: bool) -> AnimatedSprite2D:
	var out := AnimatedSprite2D.new()
	out.sprite_frames = SpriteFrames.new()
	var piece := "asleep_%s%s" % [who, "_warm" if warm else ""]
	out.sprite_frames.set_animation_speed("default", 0.7)
	for i in 2:
		out.sprite_frames.add_frame("default", WorldArt.texture("indoors_den", piece, i))
	out.centered = false
	out.offset = -WorldArt.foot("indoors_den", piece)
	out.position = LIES[who]
	out.add_to_group("decor")
	world.actors.add_child(out)
	out.play("default")
	return out


func _who() -> String:
	return "pip" if at == PIP_OUT else "nell" if at == NELL_OUT else ""


func _in_reach() -> bool:
	return _who() != "" and world.player.position.distance_to(LIES[_who()] - Vector2(0, 6)) < REACH


func prompt_at(_cell: Vector2i) -> Variant:
	return Rect2(LIES[_who()] - Vector2(18, 20), Vector2(36, 20)) if _in_reach() else null


func interact(_cell: Vector2i) -> bool:
	if at == ALONE:
		return true
	if not _in_reach():
		return false
	var who := _who()
	_lying.queue_free()
	_lying = _asleep(who, true)
	world.player.drawing.reach()
	Sound.play("step_grass", false, 0.7)
	world.messages.flash(Guards.cry("blanket", 0 if who == "pip" else 1))
	at += 1
	_left = UP_S
	if at == NELL_UP:
		Guards.cries(world, NightGuard.NELL, "nell_watch")
	return true


## Out by the hatch: a lamp goes out, a star goes by in the river, and it is told.
static func _alone(world: World) -> void:
	if not await world.go(world.load_map("town"), OUTSIDE, Passage.CUT):
		return
	var screen: RevealScreen = preload("res://scripts/reveal_screen.gd").new()
	screen.world = world
	screen.stops.assign([
		{"at": MapView.center(LAMP), "line": Guards.cry("alone"), "detail": "", "play": _lamp_out.bind(world), "seconds": 2.2},
		{"at": MapView.center(RIVER), "line": Guards.cry("star"), "detail": "", "play": _star.bind(world), "seconds": 2.6},
	])
	screen.on_done = func() -> void: Tales.go_on(NightGuard.ID, GameState)
	world.add_child(screen)


static func _lamp_out(world: World) -> void:
	Sound.play("douse", true, 1.0, -6.0)
	for lamp: Dictionary in world.view.lamps:
		if (lamp["cell"] as Vector2i).distance_to(LAMP) < 2.0:
			lamp["lit"] = false
			if is_instance_valid(lamp["flame"]):
				lamp["flame"].hide()
			if is_instance_valid(lamp["glow"]):
				lamp["glow"].hide()
				var light: Variant = lamp["glow"].get_meta("light") if lamp["glow"].has_meta("light") else null
				if is_instance_valid(light):
					(light as Node).set_meta("unlit", true)


static func _star(world: World) -> void:
	var dice := RandomNumberGenerator.new()
	var from := FallingStar.over(world.view.data.grid, Rect2(MapView.center(RIVER) - Vector2(120, 90), Vector2(240, 140)), dice)
	if from != Vector2.INF:
		# The world is held while the camera tours.
		FallingStar.fall(world.view, from).process_mode = Node.PROCESS_MODE_ALWAYS


func describe() -> String:
	return "watch:%s" % ["pip", "pip_asleep", "nell", "nell_asleep", "alone"][at]


func played_by(_how: String) -> void:
	_left = minf(_left, 0.2)
	if _who() != "":
		world.player.position = LIES[_who()] + Vector2(0, 14)
		interact(Vector2i.ZERO)

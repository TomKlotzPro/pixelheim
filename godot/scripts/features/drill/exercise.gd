class_name Exercise
extends Node2D
## areas: travel
## One of Hortense's exercises (Drill), with the animal beside the hero: led
## from here while it lasts, as a lodger is at home (Lodger), never by itself. E
## is the exercise's own, pressed and let go, whatever the hero faces. Each pass
## teaches as it is done, read over the animal; walking off ends it, nothing lost.

## How it ended: "done", or "left".
signal ended(how: String)

const GROUP := &"exercise"
const TILE := MapView.TILE
## So far from where it began, the hero has walked off.
const LEFT := 7.0 * TILE
const HERO_PACE := 78.0
## What the view stands on meanwhile, wherever the hero is: the whole meadow, and
## Hortense. And how fast it goes there.
const VIEW := Vector2(29.5, 57.8) * TILE
const VIEW_EASE := 3.0
## The most a leap takes it off the ground, and for how long, up or down.
const LEAPS := 14.0
const LEAP_S := 0.24

static var _look: Tween

var world: World
var pet: Pet
## What the whole of it teaches, fixed as it begins; its passes, those done and
## those done well.
var whole := 0
var passes := 4
var done := 0
var clean := 0
var still := false
var _began_at := Vector2.ZERO
## The height its body is drawn at, standing; and how far over it, now.
var _rest := 0.0
var _up := 0.0
var _mouths := {}


## The view on the meadow for so many seconds more, then back on the hero.
static func look_on(world: World, seconds: float) -> void:
	var move := 0.0 if GameState.settings.reduce_motion else 0.7
	var on := VIEW - world.player.position if seconds > 0.0 else world.camera_rig.ahead
	var look := func(ahead: Vector2) -> void:
		# In the air it is the flight's (Ride).
		if not world.player.aloft:
			world.camera_rig.ahead = ahead
	_look = world.create_tween().set_trans(Tween.TRANS_SINE)
	if seconds > 0.0:
		_look.tween_method(look, world.camera_rig.ahead, on, move)
		_look.tween_interval(seconds)
	_look.tween_method(look, on, Vector2.ZERO, move)


static func of(world: World) -> Exercise:
	return world.get_tree().get_first_node_in_group(GROUP) as Exercise


func _ready() -> void:
	add_to_group(GROUP)
	if _look != null:
		_look.kill()
	still = GameState.settings.reduce_motion
	_began_at = world.player.global_position
	_rest = pet.sprite.position.y
	pet.set_physics_process(false)
	pet.gait.halt()
	# Busy: no hand on it meanwhile (Pet.in_reach).
	pet._held = INF


## Given back to itself as the exercise goes, its feet on the ground.
func _exit_tree() -> void:
	if is_instance_valid(pet):
		_lift(0.0)
		pet._held = 0.0
		pet.set_physics_process(true)
	if world.is_inside_tree() and (_look == null or not _look.is_running()):
		look_on(world, 0.0)
	_free_hero()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action("interact") or event.is_echo() or Screen.holds() > 0 or is_queued_for_deletion():
		return
	if event.is_action_released("interact"):
		let_go()
	elif event.is_action_pressed("interact") and not Screen.hushed(event):
		press()
	get_viewport().set_input_as_handled()


func press() -> void:
	pass


func let_go() -> void:
	pass


## A tick played by itself as `how` says, in the harness; true at the moment it
## asks to see.
func played(_how: String) -> bool:
	return false


## What the E cap stands over, in the map's pixels, or null while E does nothing.
func cap() -> Variant:
	return null


func _physics_process(delta: float) -> void:
	# Another taken along instead, on its page, or none.
	if not is_instance_valid(pet) or pet != world.pet:
		end("left")
		return
	var rig: CameraRig = world.camera_rig
	rig.ahead = rig.ahead.lerp(VIEW - world.player.position, 1.0 if still else 1.0 - exp(-VIEW_EASE * delta))
	if world.player.dead or pet.down() or world.foes.in_fight(Foes.CALM_S) or world.player.global_position.distance_to(_began_at) > LEFT:
		end("left")
	elif Screen.holds() == 0:
		_go_on(delta)


func _go_on(_delta: float) -> void:
	pass


func end(how: String) -> void:
	if is_queued_for_deletion():
		return
	queue_free()
	ended.emit(how)


## A pass done, `well` or not: what it teaches, over the animal's head. The first
## makes it one of the day's.
func _passed(well: bool) -> void:
	done += 1
	clean += int(well)
	if whole <= 0:
		return
	var town := GameState.settlement
	if done == 1:
		Drill.begin(town, pet.id, Gathering.day_of(GameState.world.steps))
	var gains := Gains.none()
	gains["xp"] = Drill.teach(town, pet.id, Drill.of_pass(whole, passes, well), GameState.hero.level)
	if gains["xp"] > 0:
		world.fx.show_gains(gains, pet.global_position + Vector2(0, pet.head_y() - _up - 4.0))


## The hero stands where they are, turned `way`, until let go.
func _hold_hero(way: Vector2) -> void:
	world.player.velocity = Vector2.ZERO
	world.player.set_physics_process(false)
	world.player.face(way)


## The hero a step nearer `at`, where they are out of the way; whether they stand
## there, turned `way`. Theirs again at any key that walks (`_walks_off`).
func _step_hero(at: Vector2, way: Vector2, delta: float) -> bool:
	var hero := world.player
	hero.velocity = Vector2.ZERO
	hero.set_physics_process(false)
	var was := hero.global_position
	hero.global_position = was.move_toward(at, HERO_PACE * delta)
	var moved := hero.global_position - was
	if moved.length() > 0.01:
		hero.face(moved)
		hero.gait.walk(hero.dir_name(), moved.length(), delta)
	elif hero.gait.walking:
		hero.face(way)
		hero.drawing.play("idle")
	return moved.length() <= 0.01


## A step of their own, once they stand there: they have had enough.
func _walks_off() -> bool:
	return Input.get_vector("move_left", "move_right", "move_up", "move_down") != Vector2.ZERO


## The E cap is the world's, which hides it from a hero held still.
func _process(delta: float) -> void:
	if not world.player.is_physics_processing() and Screen.holds() == 0 and cap() != null:
		world.interaction.prompt.update_prompt(delta)


func _free_hero() -> void:
	if is_instance_valid(world.player) and not world.player.is_physics_processing():
		world.player.drawing.play("idle")
		world.player.set_physics_process(true)


# --- The animal, led ------------------------------------------------------------

## A step towards `to`, straight, over whatever lies between; whether it is there.
func _step_pet(to: Vector2, speed: float, delta: float) -> bool:
	var was := pet.global_position
	pet.global_position = was.move_toward(to, speed * delta)
	var moved := pet.global_position - was
	if moved.length() > 0.01:
		pet.facing = Gait.steer(pet.facing, moved)
		if _up > 0.0:
			pet.play(_in_the_air())
		else:
			pet.gait.walk(pet.facing, moved.length(), delta)
	return pet.global_position.distance_to(to) < 0.5


## How it looks off the ground: on its wings, or in full stretch.
func _in_the_air() -> String:
	return "fly" if flies() else "attack"


func flies() -> bool:
	return pet.sprite.sprite_frames.has_animation("fly_right")


## Drawn `up` pixels off the ground; its shadow stays where it is.
func _lift(up: float) -> void:
	_up = maxf(0.0, up)
	if is_instance_valid(pet.sprite):
		pet.sprite.position.y = roundf(_rest - _up)


## Where its mouth is, from its feet on the ground: the end of its nose, the way
## it is turned; in the air, where its wings are out of the way of it.
func _mouth(in_the_air := flies() and _up > 0.0) -> Vector2:
	var side := "left" if pet.facing == "left" else "right"
	var frames := pet.sprite.sprite_frames
	var anim := Figures.pick(frames, "fly" if in_the_air else "walk" if pet.gait.walking else "idle", side)
	var frame := frames.get_frame_texture(anim, 0 if in_the_air else mini(pet.sprite.frame, frames.get_frame_count(anim) - 1))
	if not _mouths.has(frame):
		var drawn := Ink.pixels(frame)
		var box := Ink.used(frame)
		var nose := box.position.x if side == "left" else box.end.x - 1
		var low := box.position.y + drawn.get_region(Rect2i(nose, box.position.y, 1, box.size.y)).get_used_rect().end.y
		_mouths[frame] = Vector2(nose, low) - Vector2(frame.get_size()) / 2.0
	return Vector2(0, _rest - _up) + _mouths[frame]

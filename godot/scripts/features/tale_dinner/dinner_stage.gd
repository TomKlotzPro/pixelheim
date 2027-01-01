class_name DinnerStage
extends BanquetScene
## areas: town rooms story
## What Snikt's lessons and his dinner share (DinnerLesson, DinnerScene): a scene
## told beat after beat as the banquet's is, and what he does of his own in it
## (`!` beats), the same at his rock as at Sela's table. E moves on, Esc goes to
## the end; whatever was skipped has happened all the same.

const SNIKT := "snikt"
const FAMILY := "tale_dinner"
## Where a thing stands on the table: sorted over it, its foot up so far.
const SORTED := 126.7
const TABLE := 113.0

var _hat_off := false
## Where he hangs it, from his middle.
var _hat_at := Vector2(13, 6)
## The way he faces on his feet.
var _looks := "down"
## What he was given to hold or wear, by name, till the next thing.
var _held: Node2D


func _begin(everybody: Dictionary) -> void:
	layer = 4
	_put_hud_aside()
	add_child(UiStyle.plated_footer("{key:interact}  next      Esc  skip", Vector2(1256, 34)))
	_guests = everybody
	for guest: Npc in _guests.values():
		guest.process_mode = Node.PROCESS_MODE_ALWAYS
		guest.sync_to_physics = false
		guest.set_physics_process(false)
		guest.set_process(false)
		guest.unmarked = true
	world.camera_rig.follows = false
	world.camera_rig.camera.process_mode = Node.PROCESS_MODE_ALWAYS
	world.lights.process_mode = Node.PROCESS_MODE_ALWAYS


func _him() -> Npc:
	return _guests[SNIKT]


func _hero_goes(at: Vector2) -> void:
	var by := at - world.player.position
	world.player.position = at
	world.player.reset_physics_interpolation()
	if by.length() > 0.01:
		world.player.gait.walk(Gait.dir_of(by), by.length(), get_process_delta_time())


## The beats of `all`, one after the other.
func _tell(all: Array) -> void:
	for beat: Array in all:
		_beat(beat, null, [])


func _beat(beat: Array, _first: Npc, _near_by: Array) -> void:
	var who: String = beat[0]
	var does: String = beat[1]
	if who != "*all" and not _guests.has(who):
		return
	if does.begins_with("!"):
		_special(does.trim_prefix("!"))
		if beat[2] != "":
			_say_at(_guests[who].position, beat[2], _guests[who])
		return
	if who == "*all":
		_tour.tween_callback(_all.bind(does))
		if beat[2] == "":
			_tour.tween_interval(BEAT_S)
		else:
			_say_at(_guests.get("mayor", _him()).position, beat[2])
		return
	var guest: Npc = _guests[who]
	_tour.tween_callback(func() -> void: _act_out(guest, does))
	if beat[2] == "":
		_tour.tween_interval(BEAT_S)
	else:
		_say_at(guest.position, beat[2], guest)


## At table as the banquet's are; on their feet, glad or not.
func _act_out(guest: Npc, does: String) -> void:
	if guest.seated():
		guest.at_table(does)
	else:
		var mood := "glad" if does in ["talk", "laugh", "toast"] else "idle"
		guest.sprite.play(Figures.pick(guest.sprite.sprite_frames, mood, _looks if guest == _him() else "down"))


## What he does that nobody else would.
func _special(does: String) -> void:
	match does.get_slice(" ", 0):
		"knock":
			for i in 6:
				_tour.tween_callback(_raps.bind(i))
				_tour.tween_interval(TourScene.seconds(0.13))
			_tour.tween_interval(0.5)
		"wipe":
			for i in 8:
				_tour.tween_callback(func() -> void:
					_him().sprite.position.x = 2.0 if i % 2 == 0 else -2.0
					if i % 2 == 0:
						world.fx.dust(_him().position + Vector2(0, 12), true)
						Sound.play("bench_rest", false, 1.5, -10.0))
				_tour.tween_interval(TourScene.seconds(0.2))
			_tour.tween_callback(func() -> void: _him().sprite.position.x = 0.0)
			_tour.tween_interval(0.3)
		"hat":
			_tour.tween_interval(0.3)
			_tour.tween_callback(_takes_hat_off)
			_tour.tween_interval(BEAT_S)
		"napkin", "napkin_hat", "tuck":
			_tour.tween_callback(_wears.bind(does))
			_tour.tween_interval(BEAT_S)


## Three times, and his arm back between.
func _raps(i: int) -> void:
	_him().sprite.position.x = 2.0 if i % 2 == 0 else 0.0
	if i % 2 == 0:
		Sound.play("hit_blocked", false, 1.5 + 0.03 * (i % 4), -9.0)


## Off with it, and there was another: the same goblin under a smaller one.
func _takes_hat_off() -> void:
	_hat_off = true
	_dress_him("snikt-small")
	Sound.play("equip", false, 1.3, -8.0)
	_held = _prop("hat_hung", _him(), _hat_at)


func _dress_him(look: String) -> void:
	var him := _him()
	him.data["sprite"] = look
	him._dress("")
	if him.seated():
		him.at_table("rest")


## `thing` on him: a napkin under the chin, over the head, or held out.
func _wears(thing: String) -> void:
	_drop_held()
	var on: String = {"napkin": "napkin", "napkin_hat": "napkin_hat", "tuck": "napkin_tucked"}[thing]
	_held = _prop(on, _him(), {"napkin": Vector2(0, 7), "napkin_hat": over_head(_him()), "tuck": Vector2(0, 11)}[thing])
	Sound.play("equip", false, 1.4, -10.0)


func _drop_held() -> void:
	if is_instance_valid(_held):
		_held.queue_free()
	_held = null


## Where what sits on `guest`'s head has its foot, from their middle.
static func over_head(guest: Npc) -> Vector2:
	return Vector2(0, guest.figure().position.y - guest.position.y + (8.0 if guest.seated() else 7.0))


## `name` of the evening's own things, its foot `at` from `on`'s own place, over it.
func _prop(name: String, on: Node2D, at: Vector2) -> Node2D:
	var root := Node2D.new()
	root.name = name
	root.position = at
	root.z_index = 1
	on.add_child(root)
	var drawn := WorldArt.sprite(FAMILY, name)
	drawn.material = Npc.rim_material()
	root.add_child(drawn)
	return root


func _finish() -> bool:
	if _over:
		return false
	_over = true
	for tween: Tween in _walks + [_tour]:
		if tween != null:
			tween.kill()
	for one in _shown_now:
		if is_instance_valid(one):
			one.queue_free()
	_drop_held()
	for guest: Npc in _guests.values():
		guest.gait.halt()
		guest.sprite.position.x = 0.0
		guest.process_mode = Node.PROCESS_MODE_INHERIT
		guest.unmarked = false
		if guest.seated():
			guest.at_table("rest")
		else:
			guest.sync_to_physics = true
			guest.set_physics_process(true)
			guest.set_process(true)
		guest.force_update_transform()
	world.camera_rig.camera.process_mode = Node.PROCESS_MODE_INHERIT
	world.lights.process_mode = Node.PROCESS_MODE_INHERIT
	var camera := world.camera_rig.camera
	var seen := camera.global_position
	var stood := camera.zoom
	world.camera_rig.cut()
	if not GameState.settings.reduce_motion:
		camera.global_position = seen
		camera.zoom = stood
	world.camera_rig.take_back()
	return true


## Screen's own end, past the banquet's.
func _shut() -> void:
	_let_go()
	queue_free()

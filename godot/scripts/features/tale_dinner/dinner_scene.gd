class_name DinnerScene
extends DinnerStage
## areas: town rooms story
## The evening at Sela's long table: whose turn it is with the spoon, the silence,
## then what the hero taught him, one thing after the other, and how the table takes
## it; and at the end his sack. On an evening since, only how he comes in and the
## one thing he has learnt (SniktDinner.plays).

const VIEW_ALL := Vector2(208, 104)
const VIEW_TABLE := Vector2(264, 100)
## Where Sela stands for it, and where he stops on his way behind the chairs.
const SELA_AT := Vector2i(10, 7)
const BEHIND_ROW := 5
const LEFT_OF_ALL := Vector2i(9, 5)
## Where the spoons are poured, and how far from them his sack stands: not before his face.
const SACK := Vector2(262, TABLE)
const SACK_BY := Vector2(32, 0)
## How high he stands on his chair, to be seen over what he brought.
const ON_CHAIR := 15.0
## Where the hero's napkin goes, from their seat.
const HERO_HAT := Vector2(0, -33)
## Where what he brought stands once it has been looked at.
const BEFORE := Vector2(264, 152)

## The whole dinner, or a supper since.
var whole := true
var _put_down: Array[Node2D] = []
var _climbed := 0.0
## What they wear or hold of it.
var _hats: Array[Node2D] = []


func _open() -> void:
	whole = Tales.at(SniktDinner.ID, "dinner", GameState)
	var everybody := {}
	for node in get_tree().get_nodes_in_group("npcs"):
		var guest := node as Npc
		if guest.is_queued_for_deletion() or guest.away:
			continue
		if guest.data["id"] == "innkeeper":
			everybody["innkeeper"] = guest
		elif String(guest.data["id"]).begins_with(SniktDinner.GUEST):
			everybody[SNIKT if guest.data["who"] == SniktDinner.WHO else guest.data["who"]] = guest
	_begin(everybody)
	for flame in world.view.actors.find_children("*", "AnimatedSprite2D", true, false):
		if flame.process_mode == Node.PROCESS_MODE_INHERIT:
			flame.process_mode = Node.PROCESS_MODE_ALWAYS
			_flames.append(flame)
	_him().hide()
	var beats: Array = _words_of()["opens"]
	for lesson: Dictionary in _to_tell():
		beats = beats + SniktDinner.way(lesson, GameState)["dinner"]
		if lesson["id"] == "bring":
			beats = beats + [[SNIKT, "!aside", ""]]
		if lesson["id"] == "come_in":
			beats = beats + SniktDinner.words()["evening"]["sits"]
	if whole:
		beats = beats + _words_of()["spoons"]
	# A beat an act: E goes on by one.
	_acts = [_come_in]
	for beat: Array in beats:
		_acts.append(_tell.bind([beat]))
	_next()


func _words_of() -> Dictionary:
	return SniktDinner.words()["evening" if whole else "supper"]


## How he comes in, always; then all of it, or what is new.
func _to_tell() -> Array:
	return SniktDinner.lessons().filter(func(lesson: Dictionary) -> bool:
		return whole or lesson["id"] in ["come_in", Tales.kept(SniktDinner.ID, "new", GameState, "")])


## The hero to their chair, Sela to the table's end.
func _come_in() -> void:
	_look_at(VIEW_ALL, 1.0, 1.0)
	var takes := _lead(_way(world.player_cell, _chair_cell()), _hero_goes, _sit_hero)
	var sela: Npc = _guests.get("innkeeper")
	if sela != null:
		takes = maxf(takes, _lead(_way(sela.cell, SELA_AT), sela.walked, func() -> void:
			sela.gait.halt()
			_turn(sela, "right")))
	_tour.tween_interval(takes + 0.3)


static func _chair_cell() -> Vector2i:
	return Vector2i(int(SniktDinner.PLACES[""]) / 16, BEHIND_ROW)


func _sit_hero() -> void:
	if ThroneSeat.taken(world) != null:
		return
	world.player.position = MapView.center(_chair_cell())
	world.player.reset_physics_interpolation()
	world.player.gait.halt()
	world.player.face(Vector2.DOWN)
	world.player.drawing.play("idle")
	var seat := ThroneSeat.new()
	seat.hero = world.player
	seat.position = Vector2(SniktDinner.PLACES[""], SniktDinner.ROW + 7)
	world.view.actors.add_child(seat)
	Sound.play("bench_rest")


static func _turn(who: Npc, way: String) -> void:
	who.sprite.play(Figures.pick(who.sprite.sprite_frames, "idle", way))


func _special(does: String) -> void:
	match does.get_slice(" ", 0):
		"hush":
			_tour.tween_callback(_all.bind("rest"))
		"enter":
			_tour.tween_callback(func() -> void:
				var him := _him()
				him.position = MapView.center(SniktDinner.DOORSTEP)
				him.show()
				_turn(him, "up")
				_all("rest")
				Sound.play("door"))
			_tour.tween_interval(1.2)
		"beside":
			_goes(Vector2i(int(SniktDinner.PLACES["smith"]) / 16, BEHIND_ROW))
		"sit":
			_goes(Vector2i(int(SniktDinner.PLACES[SniktDinner.WHO]) / 16, BEHIND_ROW))
			_tour.tween_callback(_sit_him)
			_tour.tween_callback(_look_at.bind(VIEW_TABLE, CLOSER, TRAVEL))
			_tour.tween_interval(TourScene.seconds(TRAVEL) + 0.4)
		"scrape":
			for i in 4:
				_tour.tween_callback(func() -> void:
					Sound.play("bench_rest", false, 1.1 + i * 0.1, -6.0)
					for x in [201, 222, 243, 306, 327]:
						if x % 4 == i:
							world.fx.dust(Vector2(x, 132), true)
					_all("laugh" if i % 2 == 0 else "rest"))
				_tour.tween_interval(0.35)
		"put":
			_tour.tween_callback(func() -> void:
				_climb(ON_CHAIR)
				_set_on(does.get_slice(" ", 1), Vector2(264, TABLE + 3))
				Sound.play("cheese_thud", false, 1.0, -4.0))
			_tour.tween_interval(BEAT_S + 0.4)
		"aside":
			_tour.tween_callback(_climb.bind(0.0))
			_down_from_table()
			_tour.tween_interval(TourScene.seconds(0.5))
		"slide":
			_tour.tween_callback(_slides)
			_tour.tween_interval(1.1)
		"give":
			_tour.tween_callback(func() -> void:
				_held = _prop("napkin", _guests["mayor"], Vector2(4, 9))
				Sound.play("equip", false, 1.4, -10.0))
			_tour.tween_interval(BEAT_S)
		"hats":
			for id: String in _guests:
				if id == SNIKT:
					continue
				_tour.tween_callback(func() -> void:
					_hats.append(_prop("napkin_hat", _guests[id], over_head(_guests[id])))
					Sound.play("equip", false, 1.2 + _hats.size() * 0.05, -10.0))
				_tour.tween_interval(TourScene.seconds(0.28))
			# Nobody is let off, horns or no horns.
			_tour.tween_callback(func() -> void:
				_prop("napkin_hat", ThroneSeat.taken(world), HERO_HAT)
				Sound.play("equip", false, 1.6, -10.0))
			_tour.tween_interval(0.8)
		"bowls":
			_tour.tween_callback(func() -> void:
				_clear_table()
				for x: int in SniktDinner.PLACES.values():
					_set_on("bowl", Vector2(x + 1, TABLE - 5))
				Sound.play("equip", false, 0.9, -6.0))
			_tour.tween_interval(0.6)
		"sack":
			_tour.tween_callback(func() -> void:
				_clear_table()
				_set_on("sack_full", SACK + SACK_BY)
				Sound.play("cheese_thud", false, 0.8, -3.0))
			_tour.tween_interval(0.8)
		"spoons":
			for i in 4:
				_tour.tween_callback(func() -> void:
					_clear_table()
					_set_on("sack_empty" if i == 3 else "sack_full", SACK + SACK_BY)
					_set_on("spoons_%d" % i, SACK + Vector2(2, 2))
					for k in i + 1:
						Sound.play("coin_gain", false, 1.3 + 0.12 * k, -8.0))
				_tour.tween_interval(TourScene.seconds(0.45))
			_tour.tween_interval(0.5)
		"hers":
			_tour.tween_callback(func() -> void:
				_hats.append(_prop("spoon_up", _guests["innkeeper"], Vector2(9, 2)))
				Sound.play("equip", false, 1.5, -12.0))
			_tour.tween_interval(1.4)
		_:
			super._special(does)


## Him behind the chairs to `cell`, from wherever he is: a beat of its own.
func _goes(cell: Vector2i) -> void:
	var from := Packs.cell_of(_him().position)
	if _hat_off and is_instance_valid(_held):
		# By the door, as one does.
		var hat := _held
		hat.reparent(world.view.actors)
		_hats.append(hat)
		_held = null
	var line := Curve2D.new()
	for at: Vector2i in _way_cells(from, LEFT_OF_ALL) + _way_cells(LEFT_OF_ALL, cell) if from.y > BEHIND_ROW else _way_cells(from, cell):
		line.add_point(MapView.center(at))
	_tour.tween_interval(_lead(line, _him().walked, func() -> void:
		_him().gait.halt()
		_turn(_him(), "down"), 0.0, 0.75))


func _way_cells(from: Vector2i, to: Vector2i) -> Array:
	return FourGifts.way(world.map, from, to, [])


func _sit_him() -> void:
	var him := _him()
	if him.seated():
		return
	# The walk ends in this same frame, and its last step would stand him up again.
	_end_walks()
	him.sync_to_physics = false
	him.data.erase("outside")
	him.take_seat(BanquetHall.at_place(SniktDinner.place(SniktDinner.WHO)))
	him.at_table("rest")
	Sound.play("bench_rest", false, 1.2)


## `name` of the evening's things on the table, over whatever lies there.
func _set_on(name: String, at: Vector2) -> Node2D:
	var root := Node2D.new()
	root.name = name
	root.position = Vector2(at.x, SORTED)
	world.view.actors.add_child(root)
	var drawn := WorldArt.sprite(FAMILY, name)
	drawn.position.y = at.y - SORTED
	root.add_child(drawn)
	Relief.dress(root)
	_put_down.append(root)
	return root


## What he brought, off the table and before it, so that one sees who brought it.
func _down_from_table() -> void:
	for thing in _put_down:
		_hats.append(thing)
		var at := thing.position + Vector2(0, (thing.get_child(0) as Node2D).position.y)
		(thing.get_child(0) as Node2D).position.y = 0.0
		thing.position = at
		thing.z_index = 1
		var goes := create_tween()
		goes.tween_property(thing, "position", BEFORE, TourScene.seconds(0.45)).set_trans(Tween.TRANS_SINE)
		goes.tween_callback(func() -> void:
			thing.z_index = 0
			Sound.play("cheese_thud", false, 1.1, -8.0))
		_walks.append(goes)
	_put_down.clear()


func _climb(to: float) -> void:
	_him().sprite.position.y -= to - _climbed
	_climbed = to


func _clear_table() -> void:
	for thing in _put_down:
		if is_instance_valid(thing):
			thing.queue_free()
	_put_down.clear()


## The cloth is his napkin now: what stands on it comes along.
func _slides() -> void:
	Sound.play("bench_rest", false, 1.4)
	for thing in _put_down:
		var to := thing.position.x + clampf(264.0 - thing.position.x, -12.0, 12.0)
		create_tween().tween_property(thing, "position:x", to, TourScene.seconds(0.8)).set_trans(Tween.TRANS_SINE)
	for x: int in SniktDinner.PLACES.values():
		if absi(x - 264) > 20:
			var bowl := _set_on("bowl", Vector2(x, TABLE - 5))
			create_tween().tween_property(bowl, "position:x", x + signf(264 - x) * 10.0, TourScene.seconds(0.9)).set_trans(Tween.TRANS_SINE)


## Everybody stays as they are, a napkin on the head or not, till one leaves the room.
func close() -> void:
	if not _over and _act < _acts.size():
		# Left before its end: what is still to be worn, brought or poured is, the talk aside.
		var to_come := _acts.slice(_act + 1).filter(func(act: Callable) -> bool: return String(act.get_bound_arguments()[0][0][1]).begins_with("!"))
		_acts = _acts.slice(0, _act + 1) + to_come
		while not _over:
			_move_on()
		return
	_held = null
	if not _finish():
		return
	for flame in _flames:
		if is_instance_valid(flame):
			flame.process_mode = Node.PROCESS_MODE_INHERIT
	_him().show()
	_climb(0.0)
	_sit_him()
	_sit_hero()
	_him().force_update_transform()
	var sela: Npc = _guests.get("innkeeper")
	if sela != null:
		sela.home = SELA_AT
		sela.place_at(SELA_AT)
		sela.force_update_transform()
	_clear_table()
	for x: int in SniktDinner.PLACES.values():
		if x != 264 or not whole:
			_set_on("bowl", Vector2(x + 1, TABLE - 5))
	if whole:
		_set_on("spoons_3", SACK + Vector2(2, 2))
	var line: String = _words_of()["over"]
	_shut()
	if whole:
		Tales.go_on(SniktDinner.ID, GameState)
	Tales.keep(SniktDinner.ID, "new", "", GameState)
	world.messages.log_here(line)

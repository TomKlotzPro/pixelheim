class_name BanquetScene
extends Screen
## areas: town rooms story +town_house*
## The banquet as the hero walks in (BanquetHall): everybody up, the hero to
## their chair, the dishes in from the kitchen one after the other, the mayor's
## short toast, the hero's answer out of three, then a few small scenes at the
## tables, never those of the last banquet. The world is held meanwhile; E moves
## on, Esc goes to the end, and what was skipped has happened all the same
## (close).

## How fast they walk, in the world's pixels a second, and how long after the
## one before each dish comes in.
const PACE := 96.0
const APART_S := 0.55
## From over somebody's head to the table, over an arc so high.
const FLIGHT_S := 0.35
const RISE := 14.0
const CARRIED := Vector2(0, -21)
## What the camera looks at: the whole hall, and how much closer it comes for
## the small scenes.
const VIEW := Vector2(312, 182)
const CLOSER := 4.0 / 3.0
const TRAVEL := 0.9
## A beat without words lasts so long; words so many letters a second, and
## never less nor longer.
const BEAT_S := 0.9
const LETTERS := 17.0
const WORDS_S := Vector2(1.5, 3.6)
const WIDE := 32
## Over a head, seated and up.
const OVER := -36.0
const OVER_UP := -46.0
## How many sit near enough to join in a small scene.
const NEAR := 3
## The answers' foot, over the dock's place, and how far apart they stand.
const FOOT := 690.0
const ANSWERS_APART := 24.0
## As high as the camera looks when it is close, for the words over the high
## table's heads, and how far apart those of a small scene may sit for that.
const HIGHEST := 114.0
const LOWEST := 240.0
const TOGETHER := 90.0
## Who fell, so far down behind the table.
const FALLS := 15.0

var world: World
## The small scenes a run asked for, by id.
var asked: Array = []
## The answer given, by its id.
var given := ""
var _said := ""
var _guests := {}
var _table: FeastTable
var _acts: Array[Callable] = []
var _act := -1
var _tour: Tween
var _walks: Array[Tween] = []
var _shown_now: Array[Node] = []
var _flames: Array[Node] = []
var _answers: Array[Button] = []
var _lit := 0
var _over := false
var _pet_was := Vector2.INF


func _open() -> void:
	layer = 4
	_put_hud_aside()
	add_child(UiStyle.plated_footer("{key:interact}  next      Esc  skip", Vector2(1256, 34)))
	_table = FeastTable.of(world.view)
	_table.process_mode = Node.PROCESS_MODE_ALWAYS
	for node in get_tree().get_nodes_in_group("npcs"):
		var guest := node as Npc
		if BanquetHall.is_guest(guest.data) and not guest.is_queued_for_deletion():
			# Moved by hand, as those of a tour are.
			guest.process_mode = Node.PROCESS_MODE_ALWAYS
			guest.sync_to_physics = false
			guest.unmarked = true
			_guests[guest.data["who"] if guest.data["who"] != "" else guest.data["id"]] = guest
			if guest.data.has("bears"):
				give(guest, _dish(guest.data["bears"]))
	for flame in world.view.actors.find_children("*", "AnimatedSprite2D", true, false):
		if flame.process_mode == Node.PROCESS_MODE_INHERIT:
			flame.process_mode = Node.PROCESS_MODE_ALWAYS
			_flames.append(flame)
	world.camera_rig.follows = false
	world.camera_rig.camera.process_mode = Node.PROCESS_MODE_ALWAYS
	world.lights.process_mode = Node.PROCESS_MODE_ALWAYS
	var held := Banquet.held(GameState)
	Banquet.hold(GameState)
	_acts = [_come_in, _sit_down, _serve, _toast, _ask, _hear]
	for scene: Dictionary in _scenes(held):
		_acts.append(_play.bind(scene))
	_next()


## What is being said, or `asks` at the question (the harness reports it).
func now() -> String:
	return "asks" if not _answers.is_empty() else _said


func _is_scene() -> bool:
	return true


## The small scenes of this banquet, or those a run asked for.
func _scenes(held: int) -> Array:
	var here := _guests.keys()
	if world.pet != null:
		here.append("*pet")
	var on_table := BanquetHall.dishes(_table.menu, _table.season)
	if not asked.is_empty():
		return BanquetHall.words()["scenes"].filter(func(scene: Dictionary) -> bool: return scene["id"] in asked and BanquetHall.plays(scene, here, on_table))
	return BanquetHall.chosen(here, on_table, held)


func _dish(slot: int) -> String:
	var dishes := BanquetHall.dishes(_table.menu, _table.season)
	return "dish_" + String(dishes[slot % dishes.size()])


# --- One thing after the other ----------------------------------------------------

## What comes next, once all that was on its way is there.
func _next() -> void:
	_end_walks()
	for one in _shown_now:
		if is_instance_valid(one):
			one.queue_free()
	_shown_now.clear()
	_act += 1
	if _act >= _acts.size():
		close()
		return
	_tour = create_tween()
	_tour.tween_interval(0.0)
	_acts[_act].call()
	if _acts[_act] != _ask:
		_tour.tween_callback(_next)


func _move_on() -> void:
	_end_walks()
	_tour.custom_step(60.0)


func _end_walks() -> void:
	# One that is done may send somebody on another.
	while not _walks.is_empty():
		var walk: Tween = _walks.pop_front()
		if walk.is_valid():
			walk.custom_step(60.0)


func _command(event: InputEvent) -> Callable:
	if not _answers.is_empty():
		for index in _answers.size():
			if event.is_action_pressed("skill_%d" % (index + 1)):
				return _answer.bind(index)
		for step: Array in [["move_left", -1], ["move_right", 1]]:
			if event.is_action_pressed(step[0]):
				return _light.bind(posmod(_lit + int(step[1]), _answers.size()))
		if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
			return _answer.bind(_lit)
		return Callable()
	if event.is_action_pressed("interact") or event.is_action_pressed("attack"):
		return _move_on
	return Callable()


# --- What happens -------------------------------------------------------------------

## The hero up the carpet and round to their chair, everybody turned to them.
func _come_in() -> void:
	_look_at(VIEW, 1.0, 1.8)
	Sound.play("bench_rest")
	var line := _way(world.player_cell, BanquetHall.BEHIND)
	var takes := _lead(line, _hero_at, func() -> void:
		world.player.gait.halt()
		world.player.face(Vector2.DOWN)
		world.player.drawing.play("idle"))
	_tour.tween_interval(takes + TourScene.seconds(0.4))


func _hero_at(at: Vector2) -> void:
	var by := at - world.player.position
	world.player.position = at
	world.player.reset_physics_interpolation()
	if by.length() > 0.01:
		world.player.gait.walk(Gait.dir_of(by), by.length(), get_process_delta_time())
	for guest: Npc in _guests.values():
		if guest.data.get("up", false):
			guest.look_to(Vector2i(at - guest.position))


## Everybody down at once.
func _sit_down() -> void:
	_seat_hero()
	for guest: Npc in _guests.values():
		if guest.seated():
			guest.at_table("rest")
	Sound.play("bench_rest", false, 0.85)
	_tour.tween_interval(BEAT_S)


func _seat_hero() -> void:
	if ThroneSeat.taken(world) != null:
		return
	world.player.position = MapView.center(BanquetHall.BEHIND)
	world.player.reset_physics_interpolation()
	world.player.gait.halt()
	world.player.face(Vector2.DOWN)
	world.player.drawing.play("idle")
	BanquetHall.sit(world)


## The dishes, held high, from the kitchen's side to the tables; whoever has set
## theirs down goes and sits.
func _serve() -> void:
	Sound.play("fund", false, 0.9, -6.0)
	var takes := 0.0
	for guest: Npc in _guests.values():
		if not guest.data.has("bears"):
			continue
		var slot: int = guest.data["bears"]
		var there := BanquetHall.serves_from(FeastTable.SLOTS[slot])
		takes = maxf(takes, _lead(_way(guest.cell, there), guest.walked, _set_down.bind(guest, there), slot * APART_S))
	_tour.tween_interval(takes + TourScene.seconds(2.2))


func _set_down(guest: Npc, from: Vector2i) -> void:
	guest.gait.halt()
	var slot: String = FeastTable.SLOTS[guest.data["bears"]]
	var to := FeastTable.spot(slot)
	guest.look_to(Vector2i(to - guest.position))
	var dish := guest.get_node_or_null("load") as Node2D
	if dish != null:
		dish.reparent(world.view.actors)
		dish.z_index = 1
		var at := dish.position
		var flies := create_tween()
		flies.tween_method(func(gone: float) -> void: dish.position = (at.lerp(to, gone) - Vector2(0, sin(gone * PI) * RISE)).round(), 0.0, 1.0, TourScene.seconds(FLIGHT_S))
		flies.tween_callback(func() -> void:
			dish.queue_free()
			_table.set_on(slot, _dish(guest.data["bears"]))
			Sound.play("equip", false, 1.2, -8.0))
		_walks.append(flies)
	var place: Dictionary = BanquetHall.places()[guest.data["place"]]
	_lead(_way(from, BanquetHall.beside(guest.data["place"])), guest.walked, _take_place.bind(guest, place), FLIGHT_S)


func _take_place(guest: Npc, place: Dictionary) -> void:
	guest.gait.halt()
	guest.data.erase("bears")
	guest.take_seat(BanquetHall.at_place(place))
	guest.at_table("rest")


## The mayor's, short: it was going to be long.
func _toast() -> void:
	var mayor: Npc = _guests.get("mayor", _guests.values()[0])
	_look_at(Vector2(VIEW.x, HIGHEST), CLOSER, TRAVEL)
	_tour.tween_interval(TourScene.seconds(TRAVEL))
	_tour.tween_callback(func() -> void:
		mayor.at_table("rest", true)
		_raise(mayor.position, true))
	for line: String in _table.menu["toast"]:
		_words(mayor, line)
	_tour.tween_callback(func() -> void:
		mayor.at_table("toast")
		_all("toast")
		Sound.play("pickup", false, 0.8))
	_tour.tween_interval(BEAT_S)


## What the hero has to say to that: 1, 2, 3, or the one lit.
func _ask() -> void:
	_all("rest")
	_raise(BanquetHall.CHAIR)
	var wide := 0.0
	var all: Array = BanquetHall.words()["answers"]
	for i in all.size():
		var button := UiStyle.button("%d  %s" % [i + 1, all[i]["says"]], _answer.bind(i))
		add_child(button)
		_answers.append(button)
		button.reset_size()
		wide += button.size.x + (ANSWERS_APART if i > 0 else 0.0)
	var x := roundf(640 - wide / 2.0)
	for button in _answers:
		button.position = Vector2(x, FOOT - button.size.y)
		x += button.size.x + ANSWERS_APART
	_light(0)
	Screen.hush()


func _light(index: int) -> void:
	_lit = index
	for i in _answers.size():
		UiStyle.focus(_answers[i], i == _lit)


func _answer(index: int) -> void:
	for button in _answers:
		button.queue_free()
	_answers.clear()
	_lit = index
	given = BanquetHall.words()["answers"][index]["id"]
	_next()


## The hero's answer over their head, and the hall's, each in their own way.
func _hear() -> void:
	var answer: Dictionary = BanquetHall.words()["answers"][_lit]
	_raise(BanquetHall.CHAIR)
	_say_at(BanquetHall.CHAIR, answer["says"])
	_tour.tween_callback(func() -> void:
		_all(answer["does"])
		Sound.play("pickup", false, 1.0, -6.0))
	for back: Array in answer["back"]:
		if _guests.has(back[0]):
			_words(_guests[back[0]], back[1])
	_tour.tween_interval(BEAT_S)


## One of the small scenes: the camera to them, then beat after beat.
func _play(scene: Dictionary) -> void:
	_all("rest")
	var there: Array = scene["beats"].map(func(beat: Array) -> String: return beat[0]).filter(func(id: String) -> bool: return _guests.has(id))
	var first: Npc = _guests[there[0]]
	var round_them := Rect2(first.position, Vector2.ZERO)
	for id: String in there:
		round_them = round_them.expand(_guests[id].position)
	if scene["beats"][0][0] == "*dog":
		round_them = round_them.expand(FeastTable.spot(_roast()))
	var middle := round_them.get_center()
	var close_by := round_them.size.y < TOGETHER
	_look_at(Vector2(clampf(middle.x, 230, 394), clampf(middle.y - 10.0, HIGHEST if close_by else 140.0, LOWEST)), CLOSER if close_by else 1.0, TRAVEL)
	_tour.tween_interval(TourScene.seconds(TRAVEL))
	var near := _near(first, there)
	for beat: Array in scene["beats"]:
		_beat(beat, first, near)


func _beat(beat: Array, first: Npc, near: Array) -> void:
	var who: String = beat[0]
	var does: String = beat[1]
	match who:
		"*dog":
			_tour.tween_callback(_dog_takes)
			_tour.tween_interval(TourScene.seconds(2.6))
		"*pet":
			_tour.tween_callback(_pet_comes.bind(first))
			_tour.tween_property(world.pet, "position:x", first.position.x, TourScene.seconds(1.1))
			_tour.tween_callback(_pet_does.bind("sit", "down"))
			_tour.tween_interval(TourScene.seconds(1.2))
		"*all", "*near":
			var some := _guests.values() if who == "*all" else near
			_tour.tween_callback(func() -> void:
				for guest: Npc in some:
					if guest.seated():
						guest.at_table(does))
			if beat[2] != "":
				_say_at(some[0].position, beat[2], some[0])
			else:
				_tour.tween_interval(BEAT_S)
		_:
			if not _guests.has(who):
				return
			var guest: Npc = _guests[who]
			if does == "falls":
				_tour.tween_callback(_fall.bind(guest))
				_tour.tween_interval(BEAT_S)
				return
			_tour.tween_callback(func() -> void:
				_stand_up_again(guest)
				guest.at_table(does))
			if beat[2] == "":
				_tour.tween_interval(BEAT_S)
			else:
				_say_at(guest.position, beat[2], guest)


## Those who sit nearest to `first`, none of the scene's own (`there`).
func _near(first: Npc, there: Array) -> Array:
	var some := _guests.values().filter(func(guest: Npc) -> bool: return guest.data["who"] not in there and guest.seated())
	some.sort_custom(func(a: Npc, b: Npc) -> bool: return a.position.distance_squared_to(first.position) < b.position.distance_squared_to(first.position))
	return some.slice(0, NEAR)


## The chair gives way: down behind the table, in a little dust.
func _fall(guest: Npc) -> void:
	guest.set_meta("stood", guest.sprite.position)
	var falls := create_tween()
	falls.tween_property(guest.sprite, "position:y", guest.sprite.position.y + FALLS, TourScene.seconds(0.22)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	falls.tween_callback(func() -> void:
		Sound.play("cheese_thud", false, 0.8)
		world.fx.dust(guest.position + Vector2(0, 6), true))
	_walks.append(falls)


func _stand_up_again(guest: Npc) -> void:
	if guest.has_meta("stood"):
		guest.sprite.position = guest.get_meta("stood")
		guest.remove_meta("stood")


## Where the first of the roasts is.
func _roast() -> String:
	return FeastTable.SLOTS[maxi(0, range(FeastTable.SLOTS.size()).find_custom(func(slot: int) -> bool: return _dish(slot) == "dish_roast"))]


## In by the door, up to the table, and off with it.
func _dog_takes() -> void:
	var slot := _roast()
	var dog := AnimatedSprite2D.new()
	dog.sprite_frames = Figures.frames(Figures.villager("dog"))
	dog.position = MapView.center(BanquetHall.DOORSTEP)
	dog.process_mode = Node.PROCESS_MODE_ALWAYS
	dog.offset = Vector2(0, Figures.lift(Figures.villager("dog")))
	world.view.actors.add_child(dog)
	_shown_now.append(dog)
	var to := BanquetHall.serves_from(slot)
	var trots := func(at: Vector2) -> void:
		var way := Gait.dir_of(at - dog.position) if at != dog.position else "up"
		dog.play(Figures.pick(dog.sprite_frames, "walk", way))
		dog.position = at
	_lead(_way(BanquetHall.DOORSTEP, to), trots, func() -> void:
		_table.set_on(slot, "")
		var roast := Node2D.new()
		roast.position = Vector2(0, -4)
		FeastTable.draw(roast, "dish_roast")
		roast.scale = Vector2.ONE * 0.6
		dog.add_child(roast)
		Sound.play("wolf_hurt", false, 1.5, -10.0)
		_lead(_way(to, BanquetHall.DOORSTEP), trots, dog.hide, 0.0, 1.8), 0.0, 1.8)


## The hero's own, round the table's end to look at who feeds it; seen at once,
## for it may have come in with them and still be fading up.
func _pet_comes(to: Npc) -> void:
	_pet_was = world.pet.position
	world.pet.position = to.position + Vector2(-56, 34)
	world.pet.reset_physics_interpolation()
	world.pet.modulate.a = 1.0
	world.pet.sprite.process_mode = Node.PROCESS_MODE_ALWAYS
	_pet_does("walk", "right")


func _pet_does(act: String, way: String) -> void:
	world.pet.sprite.play(Figures.pick(world.pet.sprite.sprite_frames, act, way))


# --- Small things -------------------------------------------------------------------

func _all(does: String) -> void:
	for guest: Npc in _guests.values():
		if guest.seated():
			_stand_up_again(guest)
			guest.at_table(does)


## A cup held up over the hand of whoever is at `at`.
func _raise(at: Vector2, up := false) -> void:
	var cup := Node2D.new()
	cup.position = at + Vector2(9, -16 if up else -12)
	cup.z_index = 1
	FeastTable.draw(cup, "cup_up")
	world.view.actors.add_child(cup)
	_shown_now.append(cup)


## `guest` says `line`, then has said it.
func _words(guest: Npc, line: String) -> void:
	_tour.tween_callback(func() -> void:
		if guest.seated() and not guest.data.get("up", false):
			guest.at_table("talk"))
	_say_at(guest.position, line, guest)


func _say_at(at: Vector2, line: String, who: Npc = null) -> void:
	var takes := clampf(line.length() / LETTERS, WORDS_S.x, WORDS_S.y) * (1.5 if GameState.settings.large_text else 1.0)
	_tour.tween_callback(func() -> void:
		var up: bool = who != null and who.data.get("up", false)
		var label := world.fx.over(in_lines(line), at + Vector2(0, OVER_UP if up else OVER))
		label.process_mode = Node.PROCESS_MODE_ALWAYS
		_said = line
		_shown_now.append(label)
		var fades := label.create_tween()
		fades.tween_interval(takes - 0.2)
		fades.tween_property(label, "modulate:a", 0.0, 0.2))
	_tour.tween_interval(takes)


## `words` on as few lines as it takes, none much longer than WIDE letters.
static func in_lines(words: String) -> String:
	# Each break where that share of the whole is said: counted from the last one
	# instead, « au mur ! » had its « mur ! » on a line of its own.
	var share := words.length() / float(maxi(1, ceili(words.length() / float(WIDE))))
	var breaks := 1
	var out := ""
	var on := 0
	for word in words.split(" "):
		if on > 0 and on + word.length() / 2.0 > share * breaks:
			out += "\n"
			breaks += 1
		elif on > 0:
			out += " "
		out += word
		on += word.length() + 1
	return out


func _look_at(at: Vector2, close_by: float, takes: float) -> void:
	var camera := world.camera_rig.camera
	var moves := camera.create_tween().set_parallel()
	moves.tween_property(camera, "global_position", at, TourScene.seconds(takes)).set_trans(Tween.TRANS_SINE)
	moves.tween_property(camera, "zoom", world.camera_rig.near() * close_by, TourScene.seconds(takes)).set_trans(Tween.TRANS_SINE)
	_walks.append(moves)


func _way(from: Vector2i, to: Vector2i) -> Curve2D:
	var line := Curve2D.new()
	for cell in FourGifts.way(world.map, from, to, []):
		line.add_point(MapView.center(cell))
	if line.point_count == 0:
		line.add_point(MapView.center(to))
	return line


## Along `line`, `step` told each place on it, `arrives` at its end. How long
## that takes.
func _lead(line: Curve2D, step: Callable, arrives: Callable, after := 0.0, times := 1.0) -> float:
	var takes := TourScene.seconds(line.get_baked_length() / (PACE * times))
	var walk := create_tween()
	walk.tween_interval(TourScene.seconds(after))
	# Nor where they stand already: two points in one place are no way either.
	if line.get_baked_length() > 0.0:
		walk.tween_method(func(gone: float) -> void: step.call(line.sample_baked(gone)), 0.0, line.get_baked_length(), takes)
	walk.tween_callback(arrives)
	_walks.append(walk)
	return takes + TourScene.seconds(after)


## `name` of the furniture's sheet held up by `who`, till it is set down.
static func give(who: Npc, name: String) -> void:
	var held := Node2D.new()
	held.name = "load"
	held.position = CARRIED
	FeastTable.draw(held, name)
	who.add_child(held)


# --- The end ------------------------------------------------------------------------

## Everything as the scene leaves it, however much of it was seen: everybody
## seated, every dish on the tables, the hero in their chair.
func close() -> void:
	if _over:
		return
	_over = true
	for tween: Tween in _walks + [_tour]:
		if tween != null:
			tween.kill()
	for one in _shown_now:
		if is_instance_valid(one):
			one.queue_free()
	for guest: Npc in _guests.values():
		var held := guest.get_node_or_null("load")
		if held != null:
			held.queue_free()
		_stand_up_again(guest)
		guest.gait.halt()
		guest.process_mode = Node.PROCESS_MODE_INHERIT
		guest.unmarked = false
		if guest.data.has("bears"):
			_take_place(guest, BanquetHall.places()[guest.data["place"]])
		elif guest.seated():
			guest.at_table("rest")
		# Their body told at once: else it brings whoever just moved back.
		guest.force_update_transform()
	for flame in _flames:
		if is_instance_valid(flame):
			flame.process_mode = Node.PROCESS_MODE_INHERIT
	if world.pet != null and _pet_was != Vector2.INF:
		world.pet.position = _pet_was
		world.pet.sprite.process_mode = Node.PROCESS_MODE_INHERIT
	_table.process_mode = Node.PROCESS_MODE_INHERIT
	_table.serve()
	_table.linen("served")
	_seat_hero()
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
	super.close()
	world.messages.flash(_table.menu["gives"]["line"])

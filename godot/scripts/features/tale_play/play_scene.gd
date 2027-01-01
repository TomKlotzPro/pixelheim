class_name PlayScene
extends BanquetScene
## areas: town rooms story
## "The Courier, a Tragedy", played before the whole village (PlayNight): the
## hero to the good chair, the curtain, four acts by the people they cast, and
## three times somebody dries and it is the hero who says what comes next. What is
## played is play_evening.json's `play`, beat after beat; who walks where and how
## is here. E moves on by a beat, Esc goes to the end, and the play was given all
## the same (close).

## Where somebody stands on the boards, and the two wings, in the room's pixels.
const BOARDS := 82.0
const BEFORE := 97.0
const WINGS := Vector2(86, 314)
const ROYAL := Vector2(67, 135)
const ROYAL_CELL := Vector2i(5, 8)
const ALL := Vector2(200, 104)
const STAGE := Vector2(190, 96)
## Where words may stand: in sight (and clear of the keys' plate, _says).
const SAYS := Rect2(38, 10, 304, 150)
const PROMPTER_ENDS := 136.0
const PLAY_PACE := 62.0
const RUN := 2.3
## How often Auberon bows, and how long each takes.
const BOWS := 11
const BOW_S := 0.34
const MOON_FALLS := 28.0
const FAMILY := PlayStage.FAMILY
const PROMPTER := "home_play_prompter"
## What each of the cast wears over their own: [piece, how far under their eyes].
const WEARS := {
	"courier": [["scarf", 4]], "maren": [["wig", 0]], "dragon": [["dragon_tail", 21], ["dragon_head", 2]],
	"g1": [["goblin_hood", -3]], "g2": [["goblin_hood", -3]], "g3": [["goblin_hood", -3]],
}
## The row of their cell each of them has their eyes on; others, EYES_AT.
const EYES := {"child": 25, "crowd_kid": 25, "keeper": 21, "mayor": 18, "bram": 18, "osmund": 18, "auberon": 17, "crowd_carrier": 20}
const EYES_AT := 19
const GOBLINS := {"g1": "crowd_kid", "g2": "crowd_carrier", "g3": "crowd_draper"}

## The answers given, a letter for each prompt (a run's `--whisper`), then the first.
var whispers: Array = []
var stage: PlayStage
## Everybody on the boards, by their part.
var _cast := {}
## The whole house but the prompter, the nearest first.
var _house: Array[Npc] = []
var _props := {}
var _keys: Control
## The tin moon and, once the lamps are lit, its shine: each, and the height it hangs at.
var _moon: Dictionary[Sprite2D, float] = {}
var _asked := ""
var _offered: Array = []
var _last := ""
var _times := 0


func _open() -> void:
	layer = 4
	_put_hud_aside()
	_keys = UiStyle.plated_footer("{key:interact}  next      Esc  skip", Vector2(1256, 34))
	add_child(_keys)
	stage = PlayStage.of(world.view)
	_times = PlayNight.given(GameState)
	for node in get_tree().get_nodes_in_group("npcs"):
		var one := node as Npc
		if one.is_queued_for_deletion():
			continue
		one.process_mode = Node.PROCESS_MODE_ALWAYS
		one.sync_to_physics = false
		one.unmarked = true
		one.set_process(false)
		one.set_physics_process(false)
		var id: String = one.data.get("who", one.data["id"])
		_guests[id] = one
		if id == "auberon":
			_cast["auberon"] = one
		elif one.seated() and one.data["id"] != PROMPTER:
			_house.append(one)
	_wake_lights()
	world.camera_rig.follows = false
	world.camera_rig.camera.process_mode = Node.PROCESS_MODE_ALWAYS
	world.lights.process_mode = Node.PROCESS_MODE_ALWAYS
	_dress_up()
	_acts = [_come_in, _sit_down]
	for beat: Dictionary in PlayNight.words()["play"]:
		_queue(beat, _acts.size())
	_next()


## The footlights play on while the world is held.
func _wake_lights() -> void:
	for flame in world.view.actors.find_children("*", "AnimatedSprite2D", true, false):
		if flame.process_mode == Node.PROCESS_MODE_INHERIT and not flame.get_parent() is Npc:
			flame.process_mode = Node.PROCESS_MODE_ALWAYS
			_flames.append(flame)


## Puts `beat` in the acts at `at`, an actor's own beats in its place where it is a
## `part`; gives how many went in.
func _queue(beat: Dictionary, at: int) -> int:
	if beat.has("part"):
		var who: String = PlayNight.cast(GameState)[beat["part"]]
		var own: Array = PlayNight.words()["parts"][beat["part"]][who][beat["act"]]
		for i in own.size():
			_queue(own[i], at + i)
		return own.size()
	_acts.insert(at, _ask if beat.has("ask") else _beat_of.bind(beat))
	return 1


## The cast made ready behind the cloth, in what Auberon found to dress them in.
func _dress_up() -> void:
	var playing := PlayNight.cast(GameState)
	for part: String in playing:
		_cast[part] = _actor(part, Npcs.by_id(playing[part], GameState.settlement.settlers)["sprite"])
	_cast["tilly"] = _actor("tilly", "tilly")
	for part: String in GOBLINS:
		_cast[part] = _actor(part, GOBLINS[part])
	_moon.clear()
	var tin := WorldArt.texture("indoors_avenue", "play_moon")
	for node: Sprite2D in world.find_children("*", "Sprite2D", true, false):
		var cut := node.texture as AtlasTexture
		if cut != null and cut.region == tin.region and cut.atlas.resource_path.contains("indoors_avenue"):
			_moon[node] = node.position.y


func _actor(part: String, look: String) -> Npc:
	PlayNight.seats(look)
	var one := Npc.new()
	one.world = world
	one.data = {"id": "play_" + part, "x": 12, "y": 4, "sprite": look, "name": "", "wander": false, "line": "", "up": true}
	one.position = Vector2(WINGS.x, BOARDS)
	world.view.actors.add_child(one)
	one.add_to_group("decor")
	one.process_mode = Node.PROCESS_MODE_ALWAYS
	one.sync_to_physics = false
	one.unmarked = true
	one.body.disabled = true
	one.set_process(false)
	one.set_physics_process(false)
	for worn: Array in WEARS.get(part, []):
		_put_on(one, worn[0], worn[1])
	one.hide()
	return one


func _put_on(one: Npc, name: String, under: int) -> void:
	var piece := WorldArt.sprite(FAMILY, name)
	piece.name = name
	piece.position = Vector2(0, one.sprite.position.y + int(EYES.get(one.data["sprite"], EYES_AT)) - HeroArt.CELL / 2.0 + under)
	piece.material = Npc.rim_material()
	one.add_child(piece)
	if name == "dragon_tail":
		one.move_child(piece, 0)


# --- The hero comes in and sits -----------------------------------------------------

func _come_in() -> void:
	_look_at(ALL, 1.0, 1.2)
	Sound.play("bench_rest")
	var takes := _lead(_way(world.player_cell, ROYAL_CELL), _hero_at, func() -> void: world.player.gait.halt())
	_tour.tween_interval(takes)


func _hero_at(at: Vector2) -> void:
	var by := at - world.player.position
	world.player.position = at
	world.player.reset_physics_interpolation()
	if by.length() > 0.01:
		world.player.gait.walk(Gait.dir_of(by), by.length(), get_process_delta_time())


func _sit_down() -> void:
	_seat_hero()
	_look_at(STAGE, CLOSER, 1.6)
	Sound.play("bell_ring", false, 1.3, -6.0)
	_tour.tween_interval(TourScene.seconds(1.6))


func _seat_hero() -> void:
	if ThroneSeat.taken(world) != null:
		return
	world.player.position = MapView.center(ROYAL_CELL)
	world.player.reset_physics_interpolation()
	world.player.gait.halt()
	var seat := PlaySeat.new()
	seat.hero = world.player
	seat.position = ROYAL
	world.view.actors.add_child(seat)


# --- One beat -----------------------------------------------------------------------

func _beat_of(beat: Dictionary) -> void:
	var takes := float(beat.get("for", 0.0))
	for what: Array in beat.get("do", []):
		takes = maxf(takes, _do(what))
	if beat.has("say"):
		var who := _who(beat["say"][0])
		var after := minf(takes, 1.1) if beat.has("do") else 0.0
		if after > 0.0:
			_tour.tween_interval(TourScene.seconds(after))
		if who != null:
			_says(who, beat["say"][1])
			takes -= after + clampf(String(beat["say"][1]).length() / LETTERS, WORDS_S.x, WORDS_S.y)
	if takes > 0.0:
		_tour.tween_interval(takes if beat.has("for") else TourScene.seconds(takes))


## `line` over the head of `who`, wherever the beat has led them by then.
func _says(who: Npc, line: String) -> void:
	var takes := clampf(line.length() / LETTERS, WORDS_S.x, WORDS_S.y) * (1.5 if GameState.settings.large_text else 1.0)
	_tour.tween_callback(func() -> void:
		var label := world.fx.over(in_lines(line), who.position)
		var size := label.size * label.scale
		var over := Ink.crown(who.sprite.sprite_frames, ["idle_down"], who.sprite.position, who.sprite.scale) - (10.0 if WEARS.has(_cast.find_key(who)) else 3.0) if not who.has_meta("fell") else -24.0
		# The prompter sits before the left bench: no words of the house's over her face.
		var from := PROMPTER_ENDS if who.seated() else SAYS.position.x
		label.position = Vector2(clampf(who.position.x - size.x / 2.0, from, SAYS.end.x - size.x), clampf(who.position.y + over - size.y, SAYS.position.y, SAYS.end.y)).round()
		var keys := world.get_viewport().get_canvas_transform().affine_inverse() * _keys.get_global_rect().grow(6.0)
		if Rect2(label.position, size).intersects(keys):
			label.position.x = floorf(keys.position.x - size.x)
		label.process_mode = Node.PROCESS_MODE_ALWAYS
		_said = line
		_shown_now.append(label)
		var fades := label.create_tween()
		fades.tween_interval(takes - 0.2)
		fades.tween_property(label, "modulate:a", 0.0, 0.2))
	_tour.tween_interval(takes)


## Whoever says it: one of the cast, one of the house by their name or by where they
## sit, and for somebody who didn't come, whoever sits the nearest.
func _who(id: String) -> Npc:
	if _cast.has(id):
		return _cast[id]
	if id == "house2":
		return _house[mini(8, _house.size() - 1)] if not _house.is_empty() else null
	return _guests.get(id, _house[0] if not _house.is_empty() else null)


## What is done, and how long it takes.
func _do(what: Array) -> float:
	var who: String = what[0]
	var does: String = what[1]
	match who:
		"house":
			return _house_does(does)
		"curtain":
			Sound.play("ui_page", false, 0.5, -4.0)
			_go(func(at: float) -> void: stage.closed = at, stage.closed, 1.0 if does == "closes" else 0.0, 1.2)
			return 1.2
		"moon":
			for hangs: Sprite2D in _moon:
				_go(func(at: float) -> void: hangs.position.y = roundf(at), hangs.position.y, _moon[hangs] + (MOON_FALLS if does == "down" else 0.0), 0.8 if does == "down" else 1.2)
			return 1.0
		"fire", "sea", "mountain":
			return _scenery(who, does, float(what[2]) if what.size() > 2 else 0.0)
		"sign":
			return _sign_passes(what[2])
		"goose":
			return _goose_does(does)
		"goblins":
			return _goblins_do(does, what[2] if what.size() > 2 else 1)
		"all":
			return _all_do(does)
	return _one_does(_cast[who], does, what[2] if what.size() > 2 else 0, float(what[3]) if what.size() > 3 else 0.0)


## A tween of this beat's own, ended with it.
func _go(step: Callable, from: float, to: float, takes: float) -> Tween:
	var goes := create_tween()
	goes.tween_method(step, from, to, TourScene.seconds(takes))
	_walks.append(goes)
	return goes


func _one_does(one: Npc, does: String, arg: Variant, to := 0.0) -> float:
	match does:
		"enter":
			_get_up(one)
			one.position = Vector2(WINGS.x if int(arg) < 0 else WINGS.y, BOARDS)
			one.show()
			return _walk(one, to)
		"stand":
			one.position = Vector2(float(arg), BEFORE if one == _cast["auberon"] else BOARDS)
			one.show()
			_turn_to(one, "down")
		"go":
			return _walk(one, float(arg))
		"exit":
			_get_up(one)
			return _walk(one, WINGS.x if int(arg) < 0 else WINGS.y, one.hide)
		"face":
			_turn_to(one, arg)
		"give":
			_turn_to(one, arg)
			one.sprite.play(Figures.pick(one.sprite.sprite_frames, "give", arg))
		"hop":
			return _hop(one, int(arg))
		"sway":
			_tilt(one, 0.12, 0.7)
			return 0.7
		"rolls":
			var from := one.position.x
			Sound.play("cart_tips", false, 1.4, -8.0)
			one.set_meta("fell", true)
			_turn_to(one, "right")
			_go(func(at: float) -> void:
				one.position.x = roundf(from + (float(arg) - from) * at)
				_lay_down(one, at * TAU * 2.0 + at * PI / 2.0), 0.0, 1.0, 1.3)
			return 1.4
		"falls":
			one.set_meta("fell", true)
			_turn_to(one, "right" if one == _cast["auberon"] else "left")
			var goes := _go(func(at: float) -> void: _lay_down(one, at * PI / 2.0 * (-1.0 if one == _cast["auberon"] else 1.0)), 0.0, 1.0, 0.45)
			goes.tween_callback(func() -> void:
				Sound.play("cheese_thud", false, 0.9, -4.0)
				world.fx.dust(one.position + Vector2(0, 8), true))
			return 0.8
		"rises":
			_get_up(one)
			return 0.3
		"stars":
			_put_on(one, "scarf", 4)
		"bow":
			_bow(one)
			return 0.8
		"bows":
			return _bows(one)
	return 0.0


## Along the boards to `x`, a little round whoever stands there by nobody's help.
func _walk(one: Npc, x: float, then := Callable()) -> float:
	var takes := absf(x - one.position.x) / PLAY_PACE
	var goes := _go(func(at: float) -> void: one.walked(Vector2(at, one.position.y)), one.position.x, x, takes)
	goes.tween_callback(func() -> void:
		one.gait.halt()
		_turn_to(one, "down"))
	if then.is_valid():
		goes.tween_callback(then)
	return takes


func _turn_to(one: Npc, way: String) -> void:
	one.sprite.play(Figures.pick(one.sprite.sprite_frames, "idle", way))


func _hop(one: Npc, times: int) -> float:
	var stood := one.position.y
	var takes := times * 0.26
	var goes := _go(func(at: float) -> void: one.position.y = roundf(stood - absf(sin(at * PI * times)) * 5.0), 0.0, 1.0, takes)
	goes.tween_callback(func() -> void: one.position.y = stood)
	return takes


func _tilt(one: Npc, by: float, takes: float) -> void:
	var goes := _go(func(at: float) -> void: one.rotation = sin(at * TAU) * by, 0.0, 1.0, takes)
	goes.tween_callback(func() -> void: one.rotation = 0.0)


## `turned` about their feet, all of them: what they wear goes with them.
func _lay_down(one: Npc, turned: float) -> void:
	one.rotation = turned
	# Laid on the boards, not under them.
	one.position.y = BOARDS + 5.0 * absf(sin(turned))
	# The tail is a bed cover: it stays where it lay.
	var tail := one.get_node_or_null(^"dragon_tail") as Node2D
	if tail != null:
		tail.rotation = -turned
	# Their shadow lies under the whole of them, not up on end at their feet.
	var lies := absf(sin(turned))
	for part in one.get_children():
		if part is Sprite2D and part.material == EnemyDrawing.foot_shade():
			var stood: Vector2 = part.get_meta("stood", part.position)
			part.set_meta("stood", stood)
			part.position = stood.lerp(Vector2(sin(turned) * 11.0, 5.0), lies).rotated(-turned)
			part.rotation = -turned
			part.scale = Vector2(1.0 + 0.6 * lies, 1.0)


func _get_up(one: Npc) -> void:
	one.rotation = 0.0
	if one.has_meta("fell"):
		_lay_down(one, 0.0)
		one.remove_meta("fell")
		one.position.y = BOARDS
		_turn_to(one, "down")


func _bow(one: Npc) -> void:
	one.sprite.play(Figures.bow(one.sprite.sprite_frames, "down"))


## Eleven, counted over his head; the house had stopped after four.
func _bows(one: Npc) -> float:
	for i in BOWS:
		_walks.append(_later(i * BOW_S, func() -> void:
			_turn_to(one, "down")
			_bow(one)
			one.sprite.frame = 0
			_count(one, i + 1)))
	return BOWS * BOW_S + 0.4


func _later(after: float, does: Callable) -> Tween:
	var waits := create_tween()
	waits.tween_interval(TourScene.seconds(after))
	waits.tween_callback(does)
	return waits


func _count(one: Npc, number: int) -> void:
	var was := _props.get("count") as Node
	if was != null and is_instance_valid(was):
		was.queue_free()
	var label := world.fx.over(str(number), one.position + Vector2(0, OVER_UP))
	label.process_mode = Node.PROCESS_MODE_ALWAYS
	_props["count"] = label
	_shown_now.append(label)


# --- The scenery, the goose and the goblins -----------------------------------------

## A piece of scenery on the boards, its foot `y` in the room.
func _prop(name: String, x: float, y: float, family := FAMILY) -> Node2D:
	var root := Node2D.new()
	root.position = Vector2(x, y)
	root.process_mode = Node.PROCESS_MODE_ALWAYS
	if int(WorldArt.about(family, name)["frames"]) > 1:
		var moving := AnimatedSprite2D.new()
		moving.sprite_frames = WorldArt.frames(family, name, float(WorldArt.about(family, name).get("fps", 7.0)))
		moving.centered = false
		moving.offset = -WorldArt.foot(family, name)
		root.add_child(moving)
		if name != "goose" and not GameState.settings.reduce_motion:
			moving.play()
	else:
		root.add_child(WorldArt.sprite(family, name))
	world.view.actors.add_child(root)
	return root


func _scenery(which: String, does: String, x: float) -> float:
	match [which, does]:
		["fire", "on"]:
			_props["fire"] = _prop("fire", x, BOARDS + 9.0)
			var glow := Lights.make(Vector2(0, -12), 60.0, Lights.BLAZE, 0.5, true)
			_props["fire"].add_child(glow)
		["fire", "flares"]:
			Sound.play("cast_fire", false, 0.8, -8.0)
			if _props.has("fire"):
				var cloth: Node2D = _props["fire"]
				_go(func(at: float) -> void: cloth.scale.y = 1.0 + 0.4 * absf(sin(at * PI * 3.0)), 0.0, 1.0, 1.1)
			return 1.1
		["sea", "on"]:
			# Two boards, which go opposite ways: that is a storm.
			for side: int in [-1, 1]:
				var board := _prop("play_sea", 200.0 + side * 130.0, BOARDS + 8.0 + side * 4.0, "indoors_avenue")
				_props["sea%d" % side] = board
				var to := 200.0 + side * 34.0
				var goes := _go(func(at: float) -> void: board.position.x = roundf(at), board.position.x, to, 1.2)
				if not GameState.settings.reduce_motion:
					goes.tween_callback(func() -> void:
						var rocks := board.create_tween().set_loops()
						rocks.tween_property(board, "position:x", to - side * 22.0, 1.3).set_trans(Tween.TRANS_SINE)
						rocks.tween_property(board, "position:x", to, 1.3).set_trans(Tween.TRANS_SINE))
			return 1.2
		["mountain", "on"]:
			var rock := _prop("mountain", WINGS.y + 10.0, BOARDS + 2.0)
			_props["mountain"] = rock
			_go(func(at: float) -> void: rock.position.x = roundf(at), rock.position.x, 274.0, 1.2)
			return 1.2
		["mountain", "falls"]:
			if _props.has("mountain"):
				var rock: Node2D = _props["mountain"]
				var goes := _go(func(at: float) -> void:
					rock.rotation = at * at * PI / 2.0 * 0.94, 0.0, 1.0, 0.7)
				goes.tween_callback(func() -> void:
					Sound.play("ruin_falls", false, 1.3, -6.0)
					world.fx.dust(rock.position, true))
			return 1.0
		["fire", "off"], ["mountain", "off"]:
			_strike(which)
		["sea", "off"]:
			_strike("sea-1")
			_strike("sea1")
	return 0.0


## `which` off into the nearer wing, and gone.
func _strike(which: String) -> void:
	if not _props.has(which):
		return
	var piece: Node2D = _props[which]
	_props.erase(which)
	var goes := _go(func(at: float) -> void: piece.position.x = roundf(at), piece.position.x, WINGS.x - 30.0 if piece.position.x < 200.0 else WINGS.y + 30.0, 1.0)
	goes.tween_callback(piece.queue_free)


## Which act it is: a board over somebody small, from one wing to the other.
func _sign_passes(which: String) -> float:
	var board := _prop("sign_" + which, WINGS.x, BOARDS + 12.0)
	var under := AnimatedSprite2D.new()
	var look := Figures.villager("crowd_kid")
	under.sprite_frames = Figures.frames(look)
	under.position = Vector2(0, -9 + Figures.lift(look))
	under.material = Npc.rim_material()
	under.play("walk_right")
	board.add_child(under)
	board.get_child(0).position.y = -17.0
	board.move_child(under, 0)
	_shown_now.append(board)
	Sound.play("ui_page", false, 0.8, -6.0)
	_go(func(at: float) -> void: board.position.x = roundf(at), WINGS.x, WINGS.y, 1.5)
	return 1.5


func _goose_does(does: String) -> float:
	match does:
		"enters":
			_props["goose"] = _prop("goose", WINGS.x + 6.0, BOARDS + 12.0)
			return _waddle(198.0, 2.6)
		"peeps":
			# From behind the cloth, as far as her neck, at the word.
			_props["goose"] = _prop("goose", WINGS.x + 4.0, BOARDS + 12.0)
			var takes := _waddle(WINGS.x + 26.0, 0.7)
			_walks.append(_later(0.8, _honk))
			return takes + 1.0
		"honks":
			_honk()
			return 0.8
		"bows":
			_goose().frame = 5
			_roses()
			return 3.0
		"leaves":
			return _waddle(WINGS.y, 2.8)
	return 0.0


func _goose() -> AnimatedSprite2D:
	return (_props["goose"] as Node2D).get_child(0)


func _honk() -> void:
	if not _props.has("goose"):
		return
	_goose().frame = 4
	Sound.play("goose")
	_walks.append(_later(0.6, func() -> void:
		if _props.has("goose"):
			_goose().frame = 0))


func _waddle(to: float, takes: float) -> float:
	var goose: Node2D = _props["goose"]
	var bird := _goose()
	var goes := _go(func(at: float) -> void:
		goose.position.x = roundf(at)
		bird.frame = int(at / 4.0) % 4, goose.position.x, to, takes)
	goes.tween_callback(func() -> void:
		bird.frame = 0
		if to >= WINGS.y:
			goose.queue_free()
			_props.erase("goose"))
	return takes


## Thrown from the benches: what hadn't been thrown all evening.
func _roses() -> void:
	for i in 12:
		var to := Vector2(200.0 + (18.0 + i * 37 % 45) * (-1.0 if i % 2 == 0 else 1.0), BOARDS + 6.0 + i * 5 % 7)
		_throw("rose", _house[i % _house.size()].position if not _house.is_empty() else Vector2(200, 150), to, i * 0.13)


func _throw(what: String, from: Vector2, to: Vector2, after: float) -> void:
	var thing := _prop(what, from.x, from.y)
	thing.z_index = 2
	thing.hide()
	_props["%s%d" % [what, _props.size()]] = thing
	var goes := create_tween()
	goes.tween_interval(TourScene.seconds(after))
	goes.tween_callback(thing.show)
	goes.tween_method(func(at: float) -> void: thing.position = (from.lerp(to, at) - Vector2(0, sin(at * PI) * 30.0)).round(), 0.0, 1.0, TourScene.seconds(0.6))
	_walks.append(goes)


func _goblins_do(does: String, arg: Variant) -> float:
	var three: Array = GOBLINS.keys()
	var takes := 0.0
	for i in three.size():
		var one: Npc = _cast[three[i]]
		match does:
			"run":
				# Across, round behind the scenery, and on again from the same side.
				var side := int(arg)
				_get_up(one)
				one.show()
				one.position = Vector2(WINGS.x if side > 0 else WINGS.y, BOARDS + 3.0 - i * 3.0)
				var ends := WINGS.y if side > 0 else WINGS.x
				var from := one.position.x
				var goes := create_tween()
				goes.tween_interval(TourScene.seconds(i * 0.24))
				goes.tween_method(func(at: float) -> void: one.walked(Vector2(at, one.position.y)), from, ends, TourScene.seconds(absf(ends - from) / (PLAY_PACE * RUN)))
				goes.tween_callback(one.hide)
				_walks.append(goes)
				takes = 2.0
			"stop":
				one.show()
				one.position = Vector2(WINGS.y, BOARDS + 1.0)
				takes = maxf(takes, _walk(one, 222.0 + i * 25.0) * 1.0)
				_walks.append(_later(takes, _turn_to.bind(one, "left")))
			"queue":
				takes = maxf(takes, _walk(one, 200.0 + i * 19.0))
				_walks.append(_later(takes, _turn_to.bind(one, "left")))
			_:
				takes = maxf(takes, _one_does(one, does, arg))
	return takes


func _all_do(does: String) -> float:
	if does == "line":
		# She may still be peeping from the wing: one goose, and never two.
		if _props.has("goose"):
			_props["goose"].queue_free()
		_props["goose"] = _prop("goose", 200.0, BOARDS + 15.0)
	var takes := 0.0
	var places := {"g1": 112.0, "g2": 133.0, "courier": 158.0, "auberon": 186.0, "maren": 213.0, "g3": 237.0, "tilly": 255.0, "dragon": 274.0}
	for part: String in places:
		var one: Npc = _cast[part]
		match does:
			"line":
				_get_up(one)
				one.show()
				one.position = Vector2(places[part], BOARDS + (4.0 if part == "auberon" else 0.0))
				_turn_to(one, "down")
			"bow":
				_bow(one)
				takes = 1.0
			"left":
				_turn_to(one, "left")
	return takes


# --- The house ------------------------------------------------------------------------

func _house_does(does: String) -> float:
	match does:
		"still":
			_sit_all("up")
		"left":
			_sit_all("left")
		"laughs", "claps", "ovation":
			_sit_all("up")
			Sound.play("bench_rest", true, 1.2, -6.0)
			if GameState.settings.reduce_motion:
				return 0.8
			var long := {"laughs": 1.0, "claps": 1.3, "ovation": 2.8}[does] as float
			for i in _house.size():
				var one := _house[i]
				var stood := float(one.get_meta("rests", one.sprite.position.y))
				one.set_meta("rests", stood)
				if does == "ovation":
					# Up, and the benches hide their knees no longer.
					stood -= 5.0
					one.sprite.play(Figures.pick(one.sprite.sprite_frames, "idle", "up"))
				var times := (9.0 if does == "ovation" else 4.0) + i % 3
				var high := 1.0 if does == "laughs" else 2.0
				var goes := _go(func(at: float) -> void: one.sprite.position.y = stood - roundf(absf(sin(at * PI * times)) * high), 0.0, 1.0, long)
				goes.tween_callback(_sits.bind(one, "up"))
			for i in (6 if does == "ovation" else 2):
				_walks.append(_later(i * 0.4, func() -> void: Sound.play("ring_hit", true, 1.4, -14.0)))
			return long
		"buns":
			for i in _house.size():
				_throw("bun", _cast["dragon"].position + Vector2(0, -6), _house[i].position + Vector2(0, -10), i * 0.1)
			_walks.append(_later(_house.size() * 0.1 + 0.7, func() -> void:
				for name: String in _props.keys():
					if name.begins_with("bun") and is_instance_valid(_props[name]):
						_props[name].queue_free()
						_props.erase(name)))
			return 1.8
	return 0.0


func _sit_all(way: String) -> void:
	for one in _house:
		_sits(one, way)


func _sits(one: Npc, way: String) -> void:
	if one.has_meta("rests"):
		one.sprite.position.y = one.get_meta("rests")
	one.sprite.play("sit_" + way)


# --- The prompter ----------------------------------------------------------------------

## Somebody has dried: every face in the room turned to the good chair, and three
## lines to whisper.
func _ask() -> void:
	_asked = ["maren", "courier", "auberon"][clampi(_prompts_done(), 0, 2)]
	var prompt: Dictionary = PlayNight.words()["prompts"][_asked]
	_offered = prompt["lines"].slice(0, 3) if _times % 2 == 0 else prompt["lines"].slice(3)
	_sit_all("left")
	for part: String in _cast:
		if _cast[part].visible and not _cast[part].has_meta("fell"):
			_turn_to(_cast[part], "left")
	var box: Npc = _guests.get(PROMPTER)
	if box != null:
		var label := world.fx.over(in_lines(PlayNight.words()[prompt["hiss"]]), box.position + Vector2(0, OVER))
		# Beside the Courier's mark, not over it.
		label.position.x = minf(label.position.x, PROMPTER_ENDS + 10.0 - label.size.x * label.scale.x)
		label.process_mode = Node.PROCESS_MODE_ALWAYS
		_shown_now.append(label)
	Sound.play("ui_tick", false, 0.7)
	var wide := 0.0
	for i in _offered.size():
		var button := UiStyle.button("%d  %s" % [i + 1, _offered[i]["label"]], _answer.bind(i))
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
	if not whispers.is_empty():
		_answer.call_deferred(clampi(int(whispers.pop_front()) - 1, 0, 2))


func _prompts_done() -> int:
	return _acts.slice(0, _act).count(_ask)


## The line whispered: they say it, whatever it was, with conviction.
func _answer(index: int) -> void:
	if _answers.is_empty():
		return
	for button in _answers:
		button.queue_free()
	_answers.clear()
	var said: Dictionary = _offered[index]
	given = said["id"]
	if _asked == "auberon":
		_last = said["id"]
	var next: Array = [{"do": [["house", "still"], [_asked, "face" if _asked != "auberon" else "none", "down"]], "say": [_asked, said["said"]]}] + said["then"]
	for i in next.size():
		_queue(next[i], _act + 1 + i)
	_next()


# --- The end --------------------------------------------------------------------------

## As the play leaves the room, however much of it was seen: the cloth open, the
## cast gone to change, Auberon on his boards, the house in its seats; the bill is
## written and the hero has their share.
func close() -> void:
	if _over:
		return
	_over = true
	for tween: Tween in _walks + [_tour]:
		if tween != null:
			tween.kill()
	for one: Variant in _shown_now + _props.values():
		if is_instance_valid(one):
			(one as Node).queue_free()
	for part: String in _cast:
		if part != "auberon":
			_cast[part].queue_free()
	for hangs: Sprite2D in _moon:
		if is_instance_valid(hangs):
			hangs.position.y = _moon[hangs]
	stage.closed = 0.0
	_sit_all("up")
	var star: Npc = _cast.get("auberon")
	if star != null:
		star.rotation = 0.0
		star.show()
		var scarf := star.get_node_or_null("scarf")
		if scarf != null:
			scarf.queue_free()
		star.place_at(Vector2i(12, 5))
	for guest: Npc in _guests.values():
		guest.process_mode = Node.PROCESS_MODE_INHERIT
		guest.unmarked = false
		guest.force_update_transform()
	for flame in _flames:
		if is_instance_valid(flame):
			flame.process_mode = Node.PROCESS_MODE_INHERIT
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
	_leave()
	var share := PlayNight.played(_last, GameState)
	if share > 0:
		world.messages.flash(PlayNight.words()["takings"] % share)


## Screen's own close, past the banquet's.
func _leave() -> void:
	_let_go()
	queue_free()

class_name DuetScene
extends TourScene
## areas: town rooms story
## The three scenes of "One Coin Short" (Duet), each the `set` of a tour
## (RevealScreen): the avenue when the last word is delivered, the baths of a
## Thursday evening, and the playhouse's stage put straight.

const PACE := 84.0
## On the avenue: where the two meet, where they come from when nobody has seen
## them today, and who has come out on either side.
const STREET := Vector2(1544, 332)
const MEET := {"gudrun": Vector2(-17, 0), "auberon": Vector2(17, 0)}
const FROM := {"gudrun": Vector2(-120, -8), "auberon": Vector2(116, -8)}
const SIDES: Array[Vector2] = [Vector2(-62, -8), Vector2(62, -8), Vector2(-70, 20), Vector2(70, 20)]
## And the hero, who can't get out of it, on the side they stood on.
const WITNESS := Vector2(104, 10)
## At the baths: the pool seen whole, and Osmund with his eyes on it.
const POOL := Vector2(184, 104)
const KEEPER := Vector2i(16, 9)
## His shut eyes, from the middle of his feet: open, they are these.
const EYES: Array[Vector2] = [Vector2(-3, -18), Vector2(1, -18)]
## The stage: its middle, where the two stand on it and before it, its left foot.
const BOARDS := Vector2(192, 104)
const WEEPS := Vector2(220, 90)
const ROLLS := 58.0
const KNEELS := Vector2(184, 120)
const FOOT := Vector2(168, 116)
const LENDS_A_HAND := Vector2(200, 146)
## How near one is to the two of them, and to a pair of eyes.
const CLOSE := 1.5
const EYE_TO_EYE := 2.2

var _scene := ""
var _cast: Dictionary[String, Npc] = {}
var _was := {}
var _thing: Sprite2D


func _init(of: World, scene: String, at: Vector2) -> void:
	_scene = scene
	super(of, at)


## The one of `id` who is on the map, or a stand-in for the length of the scene.
func _player(id: String, at: Vector2, moved := true) -> Npc:
	var who: Npc = null
	for one: Npc in get_tree().get_nodes_in_group("npcs"):
		if one.data.get("id", "") == id and RevealScreen.comes(one):
			who = one
	if who == null:
		who = preload("res://scripts/npc.gd").new()
		who.world = world
		who.data = Npcs.by_id(id, []).merged({"mapId": world.map.id, "wander": false, "lines": []}, true)
		who.sync_to_physics = false
		who.add_to_group("decor")
		world.actors.add_child(who)
		_left.append(who)
	else:
		who.sync_to_physics = false
		_was[id] = who
	who.process_mode = Node.PROCESS_MODE_ALWAYS
	who.set_process(false)
	who.set_physics_process(false)
	who.unmarked = true
	if not _was.has(id) or moved:
		who.position = at
		who.reset_physics_interpolation()
	_cast[id] = who
	return who


func _walk(id: String, to: Vector2, looks: Vector2i) -> void:
	var who := _cast[id]
	var from := who.position
	var takes := seconds(from.distance_to(to) / PACE)
	_now.parallel().tween_method(func(way: float) -> void: who.walked(from.lerp(to, way)), 0.0, 1.0, takes)
	_now.parallel().tween_callback(func() -> void:
		who.gait.halt()
		who.look_to(looks)).set_delay(takes)


func _hero_walks(to: Vector2, looks: Vector2) -> void:
	var hero := world.player
	var from := hero.position
	var takes := seconds(from.distance_to(to) / PACE)
	_now.parallel().tween_method(func(way: float) -> void:
		var by := from.lerp(to, way) - hero.position
		hero.position += by
		hero.reset_physics_interpolation()
		if by.length() > 0.01:
			hero.gait.walk(Gait.dir_of(by), by.length(), get_process_delta_time()), 0.0, 1.0, takes)
	_now.parallel().tween_callback(func() -> void:
		hero.gait.halt()
		hero.face(looks)
		hero.drawing.play("idle")).set_delay(takes)


func _speaks(id: String) -> void:
	if _cast.has(id) and not GameState.settings.reduce_motion:
		RevealScreen.hop(_cast[id], 1)


## What `id` says, as the scene's note has it.
static func line(id: String, words: String) -> String:
	return words if id == "" else (Text.t("Gudrun: %s") if id == "gudrun" else Text.t("Auberon: %s")) % words


func stops() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	match _scene:
		"street": out = _street()
		"bath": out = _bath()
		"stage": out = _stage()
	out[0]["set"] = self
	return out


# --- The avenue -------------------------------------------------------------------

func _street() -> Array[Dictionary]:
	var ending := Duet.ending(GameState)
	var out: Array[Dictionary] = [{"at": middle, "line": "", "play": _come_out.bind(ending), "seconds": 2.2}]
	var said: Array = Duet.tale()["street"][ending]
	for i in said.size():
		var who: String = said[i][0]
		var words: String = said[i][1]
		if "%s" in words:
			words = words % Duet.untrue(who, GameState)
		out.append({"at": middle, "close": CLOSE, "line": line(who, words), "sound": "shutter" if ending == "cross" and i < 3 else "ui_page", "play": _in_the_road.bind(ending, i, who), "seconds": 0.35, "travel": 0.3})
	return out


func _come_out(ending: String) -> void:
	_begin()
	for id: String in Duet.TWO:
		_player(id, middle + FROM[id], false)
		_walk(id, middle + MEET[id], Vector2i.RIGHT if id == "gudrun" else Vector2i.LEFT)
	var from := signf(world.player.position.x - middle.x)
	_hero_walks(middle + WITNESS * Vector2(from, 1), Vector2(-from, 0))
	for side in get_tree().get_nodes_in_group("npcs"):
		if String(side.data["id"]).begins_with("duet_side_") and not side.is_queued_for_deletion():
			side.queue_free()
	for i in SIDES.size() if ending == "cross" else 0:
		var row: Dictionary = Duet.sides(SIDES.size())[i]
		row.erase("line")
		row["id"] = "duet_crowd_%d" % i
		var one: Npc = preload("res://scripts/npc.gd").new()
		one.world = world
		one.data = row
		one.sync_to_physics = false
		one.process_mode = Node.PROCESS_MODE_ALWAYS
		one.add_to_group("decor")
		world.actors.add_child(one)
		one.position = middle + SIDES[i]
		_left.append(one)
		one.modulate.a = 0.0
		one.create_tween().tween_property(one, "modulate:a", 1.0, seconds(0.5)).set_delay(seconds(0.4 * i))


func _in_the_road(ending: String, index: int, who: String) -> void:
	_speaks(who)
	if ending == "cross" and index in [0, 2]:
		for one in _left:
			if one is Npc:
				RevealScreen.hop(one, 1, 0.1 * _left.find(one))
	elif ending == "laugh" and index == 2:
		for id in _cast:
			_cast[id].look_to(Vector2i((world.player.position - _cast[id].position).sign()))
	elif ending == "laugh" and index == 3:
		for id in _cast:
			_cast[id].fete = true
			RevealScreen.hop(_cast[id], 4, 0.1 if id == "auberon" else 0.0)


# --- The baths --------------------------------------------------------------------

func _bath() -> Array[Dictionary]:
	var said: Dictionary = Duet.tale()["bath"]
	var song := Bather.NOTE_S * 4
	var pool := {"at": POOL, "close": 1.35, "low": true, "sound": "ui_page", "travel": 0.3}
	var keeper := MapView.center(KEEPER)
	# The words stand while it's sung: E on the way reads them, and skips no line.
	var out: Array[Dictionary] = [
		pool.merged({"line": said["opens"], "play": _all_still, "seconds": 0.6}),
		pool.merged({"line": said["hers"], "play": _sing.bind(["gudrun"]), "seconds": 0.4, "reads": maxf(song, 5.0)}),
		pool.merged({"line": said["comes"], "play": _slip_in, "seconds": 0.4, "reads": 4.5}),
		pool.merged({"line": said["his"], "play": _sing.bind(["auberon"]), "seconds": 0.4, "reads": maxf(song + 0.6, 4.0)}),
		pool.merged({"line": "", "play": _sing.bind(["gudrun", "auberon"]), "seconds": song + 0.8}),
		pool.merged({"at": keeper, "close": EYE_TO_EYE, "line": said["eyes"], "travel": 1.4, "play": _open_eyes, "seconds": 0.9}, true),
		pool.merged({"at": keeper, "close": EYE_TO_EYE, "line": said["sees"], "play": _sing.bind([]), "seconds": 0.0}, true),
		pool.merged({"line": said["flat"], "detail": said["moved"], "play": _sing.bind([]), "seconds": 0.0}),
	]
	return out


func _all_still() -> void:
	_player("osmund", MapView.center(KEEPER)).look_to(Vector2i.DOWN)
	var his := DuetLayer.bather(world, "auberon")
	if his != null:
		his.hide()


func _sing(who: Array) -> void:
	for id: String in Duet.TWO:
		var one := DuetLayer.bather(world, id)
		if one == null:
			continue
		one.show()
		one.position.x = DuetLayer.HEADS[id].x
		one.hush()
		if id in who:
			one.sing(0.0 if who.size() > 1 or id == "gudrun" else 0.5)


## In by the far edge, out of the steam, and she stops.
func _slip_in() -> void:
	_sing([])
	_begin()
	var his := DuetLayer.bather(world, "auberon")
	if his == null:
		return
	his.modulate.a = 0.0
	_now.tween_property(his, "modulate:a", 1.0, seconds(0.5))
	_now.parallel().tween_property(his, "position:x", DuetLayer.HEADS["auberon"].x, seconds(1.8)).from(DuetLayer.HEADS["auberon"].x + 14).set_trans(Tween.TRANS_SINE)
	Sound.play("bucket_fill", true, 0.9, -8.0)


func _open_eyes() -> void:
	_sing([])
	var him := _cast["osmund"]
	for at in EYES:
		var eye := Node2D.new()
		eye.position = at
		eye.z_index = 1
		eye.material = Lights.unshaded()
		eye.draw.connect(func() -> void:
			eye.draw_rect(Rect2(-1, 0, 3, 2), Color("f3ead6"))
			eye.draw_rect(Rect2(0, 0, 1, 2), Color("2b2135")))
		him.add_child(eye)
		_left.append(eye)
	_speaks("osmund")


# --- The playhouse ------------------------------------------------------------------

func _stage() -> Array[Dictionary]:
	var said: Dictionary = Duet.tale()["stage"]
	var at := {"at": BOARDS, "close": CLOSE, "low": true, "sound": "ui_page", "travel": 0.3}
	var out: Array[Dictionary] = [
		at.merged({"line": said["rolls"], "play": _weep.bind(true), "seconds": 2.6}),
		at.merged({"line": said["lifts"], "play": _speaks.bind("gudrun"), "seconds": 0.2,
			"asks": [{"label": said["pull"], "verb": Text.t("pull"), "then": func() -> Dictionary: return at.merged({"line": said["coin"], "sound": "coin_gain", "play": _pull, "seconds": 0.9})}]}),
		at.merged({"line": said["sets"], "play": _set_wedge, "seconds": 1.0}),
		at.merged({"line": said["stays"], "play": _weep.bind(false), "seconds": 1.4}),
		at.merged({"line": said["misses"], "play": _speaks.bind("auberon"), "seconds": 0.2}),
	]
	return out


## He weeps, and the stage does the rest: down the boards, over and over, and back
## up on foot. On the level he only weeps.
func _weep(rolls: bool) -> void:
	_begin()
	if _cast.is_empty():
		_player("gudrun", KNEELS).look_to(Vector2i.LEFT)
		_player("auberon", WEEPS).look_to(Vector2i.DOWN)
		_hero_walks(LENDS_A_HAND, Vector2.UP)
	var him := _cast["auberon"]
	him.position = WEEPS
	RevealScreen.hop(him, 2)
	if not rolls or GameState.settings.reduce_motion:
		return
	_now.tween_interval(0.6)
	_now.tween_callback(func() -> void: Sound.play("rumble", true, 1.5, -10.0))
	_now.tween_property(him, "position:x", WEEPS.x + ROLLS, 1.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_now.parallel().tween_property(him.sprite, "rotation", TAU * 2, 1.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_now.tween_callback(func() -> void:
		him.sprite.rotation = 0.0
		world.fx.dust(him.position + Vector2(6, 6), true)
		Sound.play("loot_drop"))


func _hold(piece: String, at: Vector2) -> void:
	if _thing == null:
		_thing = Sprite2D.new()
		_thing.z_index = 6
		_thing.material = Lights.unshaded()
		add_child(_thing)
	_thing.texture = WorldArt.texture(DuetLayer.FAMILY, piece)
	_thing.position = at


func _pull() -> void:
	_begin()
	_cast["auberon"].position = WEEPS
	_cast["auberon"].look_to(Vector2i.DOWN)
	_hold("coin_flat", FOOT)
	world.fx.dust(FOOT, true)
	_now.tween_property(_thing, "position", world.player.position + Vector2(0, -31), seconds(0.5)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _set_wedge() -> void:
	_begin()
	_hold("duet_wedge", KNEELS + Vector2(-7, -3))
	_now.tween_property(_thing, "position", FOOT, seconds(0.3))
	for knock in 2:
		_now.tween_callback(func() -> void:
			Sound.play("forge_strike", true, 0.8 + 0.1 * knock, -6.0)
			world.fx.dust(FOOT, true))
		_now.tween_interval(seconds(0.3))


# --- After ----------------------------------------------------------------------------

## Everybody back to what they were at, however much of it was seen.
func finish() -> void:
	_begin()
	for id: String in _was:
		var who: Npc = _was[id]
		who.sprite.rotation = 0.0
		who.fete = false
		who.unmarked = false
		who.process_mode = Node.PROCESS_MODE_INHERIT
		who.set_process(true)
		who.set_physics_process(true)
		# Back to their door on foot, under the avenue's eyes.
		if _scene == "street":
			who.head_back()
		else:
			who.place_at(who.cell)
		who.force_update_transform()
		who.sync_to_physics = true
	if _scene == "bath":
		_sing([])

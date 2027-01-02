class_name CollarMorning
extends SitStage
## areas: story town
## The morning after, on the square: the collar in the hero's hands, still warm, and he
## has come back down to look at it. Thrown away, he sees to it that it stays away; or it
## shuts on him again by itself, and he goes on ahead to where there is a ring in a wall.

const HIM := SitHome.HIM
const FROM := SitHome.FROM
const SEES := SitHome.SEES
## Where it is held, from the hero's middle; how far it gets when it is thrown, and
## where he has it as he goes, from his feet.
const HELD := Vector2(-4, 12)
const FALLS := Vector2(-34, -24)
const CLAWS := Vector2(-16, 6)
const COMES_S := 3.0
const GOES_S := 2.8
const GOES_UP := 330.0
## The way he looks on the square, of SitBeast's sixteen, and how far he walks.
const TO_US := 7
const WALK := 128.0
## How far the sight comes down for the question: the hero and what they hold stand
## above the box, not behind it.
const ASKS_LOW := 54.0

var _beast: SitBeast
var _iron := WorldArt.sprite("story", "collar_open")
var _close := 0.0
var _low := 0.0
var _nears: Tween
var _asked := false
## Asked, and the box not up yet.
var _settling := false
var _bowed := false
var _chosen := -1
var _held := true
var _has_it := false
var _over := false


func _ready() -> void:
	busy = true
	hold_hero(true)
	quiet_hud(true)
	world.camera_rig.follows = false
	world.player.face(Vector2.RIGHT)
	world.view.actors.add_child(_iron)
	_beast = await CollarFeature.loose(world, HIM)
	_beast.hide()
	words.strips(true)
	words.skipped.connect(_ask, CONNECT_ONE_SHOT)
	_arrives()


func _process(_delta: float) -> void:
	world.camera_rig.camera.global_position = SEES + Vector2(0, _low)
	world.camera_rig.camera.zoom = world.camera_rig.far().lerp(world.camera_rig.near(), _close)
	if _held:
		_iron.position = world.player.position + HELD
	elif _has_it:
		_iron.position = _beast.position + CLAWS
		_iron.offset.y = -WorldArt.foot("story", "collar_open").y - _beast.up


func _arrives() -> void:
	_looks(Vector2i.UP)
	_nears = create_tween()
	_nears.tween_property(self, "_close", 1.0, 0.0 if still() else 4.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await wait(0.8)
	if _asked:
		return
	_beast.show()
	await _beast.comes_down(FROM, 0.5 if still() else COMES_S)
	_lands()
	await _beast.plays_out("settles_free", true, 0.13)
	_beast.rests("watches_free", true, 0.34)
	await words.say(Leash.words()["morning"]["comes"][Finale.way(GameState.progression)], true)
	await _beast.plays_out("hears_free", true, 0.16)
	_bowed = true
	await words.say(Leash.words()["morning"]["bows"], true)
	_ask()


func _lands() -> void:
	Sound.play("rumble", false, 0.8, -8.0)
	if not still():
		world.camera_rig.shake(2.0, 0.3)
		for side in [-1, 1]:
			world.fx.dust(HIM + Vector2(side * 34, 4))


## The sight `low` by so much, and as near as it gets.
func _sees(low: float) -> void:
	_nears.kill()
	_nears = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	for to: Array in [["_close", 1.0], ["_low", low]]:
		_nears.tween_property(self, to[0], to[1], 0.0 if still() else SitWords.STRIPS_S)


## No key opens anything between the last word and the question.
func _input(_event: InputEvent) -> void:
	if _settling:
		get_viewport().set_input_as_handled()


## The two answers, and neither of them says what to think of it. Esc leaves it for
## another morning. The box holds the world: his neck is down, the strips are gone and
## the hero is in sight before it is up, however much was skipped.
func _ask() -> void:
	if _asked:
		return
	_asked = true
	_settling = true
	words.hush()
	words.strips_off()
	_beast.show()
	_beast.up = 0.0
	_beast.position = HIM
	if not _bowed:
		_beast.plays_out("hears_free", true, 0.1)
	_sees(ASKS_LOW)
	await wait(SitWords.STRIPS_S + 0.1)
	_settling = false
	var asks: Dictionary = Leash.words()["morning"]["asks"]
	var box := DialogueBox.new()
	box.npc = {"id": "collar", "name": asks["name"], "lines": asks["lines"]}
	box.choices = [asks["choices"][0], asks["choices"][1] if Leash.by_castle(GameState.settlement) else asks["no_castle"]]
	box.on_choice = func(index: int) -> void: _chosen = index
	box.tree_exited.connect(_answered, CONNECT_ONE_SHOT)
	world.add_child(box)


func _answered() -> void:
	if not is_inside_tree():
		return
	_sees(0.0)
	if _chosen >= 0:
		GameState.mark_seen(Finale.THROWN if _chosen == 0 else Finale.LEASH)
		GameState.save_now()
		words.strips(true)
		words.skipped.connect(_done, CONNECT_ONE_SHOT)
	match _chosen:
		0: _throws()
		1: _keeps()
		_: _goes_up()


func _goes_up() -> void:
	await _beast.plays_out("rises_free", true, 0.12)
	await _beast.flies_off(GOES_UP, 0.4 if still() else GOES_S)
	_done()


## Not far, on the stones; and then a good deal further.
func _throws() -> void:
	var said: Dictionary = Leash.words()["morning"]
	world.player.face(Vector2.LEFT)
	world.player.drawing.hold_out()
	Sound.play("whiff", false, 0.8, -6.0)
	var flies := create_tween()
	var from := _iron.position
	_held = false
	flies.tween_method(func(k: float) -> void:
		_iron.position = (from + FALLS * k).round()
		_iron.offset.y = -WorldArt.foot("story", "collar_open").y - roundf(30.0 * sin(PI * k)), 0.0, 1.0, 0.0 if still() else 0.55)
	await flies.finished
	Sound.play("forge_ring", false, 0.72, -3.0)
	_looks(Vector2i.DOWN)
	await words.say(said["thrown"], true)
	await _beast.plays_out("rises_free", true, 0.12)
	words.say(said["taken"], true)
	_has_it = true
	_looks(Vector2i.UP)
	await _beast.flies_off(GOES_UP, 0.4 if still() else GOES_S)
	_iron.hide()
	await wait(3.0)
	Sound.play("fish_cast", false, 0.55, -10.0)
	await words.say(said["splash"], true)
	await words.say(said["hilda"], true)
	_done()


## It shuts by itself, and he is up before anybody has said anything.
func _keeps() -> void:
	var said: Dictionary = Leash.words()["morning"]
	var him := CollarDragon.new()
	him.position = HIM
	world.view.actors.add_child(him)
	him.rests("worn")
	_beast.hide()
	_iron.hide()
	Sound.play("forge_ring", false, 0.6, -2.0)
	await words.say(said["closes"], true)
	await him.plays_out("gets_up", 0.17)
	him.hide()
	_beast.show()
	_beast.way = TO_US
	words.say(said["goes" if Leash.by_castle(GameState.settlement) else "goes_no_castle"], true)
	await _beast.turns(0)
	_looks(Vector2i.DOWN)
	var way := Curve2D.new()
	way.add_point(HIM)
	way.add_point(HIM + Vector2(WALK, 0))
	await _beast.walks(way)
	Sound.play("animal_hen", false, 1.0, -12.0)
	await words.say(said["hens"], true)
	_done()


func _done() -> void:
	if not _over:
		_over = true
		CollarFeature.over(world, _chosen == 1)


func _looks(side: Vector2i) -> void:
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		if not villager.is_queued_for_deletion() and not villager.away:
			villager.look_to(side)


func says() -> String:
	return "morning:" + ("asks" if _asked and _chosen < 0 else _beast.play)

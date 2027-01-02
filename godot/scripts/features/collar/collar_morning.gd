class_name CollarMorning
extends SitStage
## areas: story town
## The morning after, on the square: the collar in the hero's hands, still warm, and he
## has come back down to look at it. Thrown away, he sees to it that it stays away; or it
## shuts on him again by itself, and he goes on ahead to where there is a ring in a wall.

const HIM := SitHome.HIM
const FROM := SitHome.FROM
const HERO := SitHome.HERO
const SEES := SitHome.SEES
## Where it is held, from the hero's middle; where it gets to when it is thrown, and
## where he has it as he goes, from his feet.
const HELD := Vector2(9, 4)
const FALLS := Vector2(650, 486)
const CLAWS := Vector2(-16, 6)
const COMES_S := 3.0
const GOES_S := 2.8
const GOES_UP := 330.0
## The way he looks on the square, of SitBeast's sixteen, and how far he walks.
const TO_US := 7
const WALK := 128.0

var _beast := SitBeast.new()
var _iron := WorldArt.sprite("story", "collar_open")
var _close := 0.0
var _asked := false
var _chosen := -1
var _has_it := false
var _over := false


func _ready() -> void:
	busy = true
	hold_hero(true)
	quiet_hud(true)
	world.camera_rig.follows = false
	var hero := world.player
	hero.global_position = HERO
	hero.face(Vector2.RIGHT)
	_beast.tied = false
	_beast.position = HIM
	_beast.up = -FROM.y
	_beast.hide()
	world.view.actors.add_child(_beast)
	_iron.position = HERO + HELD
	world.view.actors.add_child(_iron)
	words.strips(true)
	words.skipped.connect(_ask, CONNECT_ONE_SHOT)
	_arrives()


func _process(_delta: float) -> void:
	world.camera_rig.camera.global_position = SEES
	world.camera_rig.camera.zoom = world.camera_rig.far().lerp(world.camera_rig.near(), _close)
	if _has_it and is_instance_valid(_iron):
		_iron.position = _beast.position + CLAWS
		_iron.offset.y = -WorldArt.foot("story", "collar_open").y - _beast.up


func _arrives() -> void:
	_looks(Vector2i.UP)
	var nears := create_tween()
	nears.tween_property(self, "_close", 1.0, 0.0 if still() else 4.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await wait(0.8)
	_beast.show()
	await _beast.comes_down(FROM, 0.5 if still() else COMES_S)
	_lands()
	await _beast.plays_out("settles_free", true, 0.13)
	_beast.rests("watches_free", true, 0.34)
	await words.say(Leash.words()["morning"]["comes"][Finale.way(GameState.progression)], true)
	await _beast.plays_out("hears_free", true, 0.16)
	await words.say(Leash.words()["morning"]["bows"], true)
	_ask()


func _lands() -> void:
	Sound.play("rumble", false, 0.8, -8.0)
	if not still():
		world.camera_rig.shake(2.0, 0.3)
		for side in [-1, 1]:
			world.fx.dust(HIM + Vector2(side * 34, 4))


## The two answers, and neither of them says what to think of it. Esc leaves it for
## another morning.
func _ask() -> void:
	if _asked:
		return
	_asked = true
	words.hush()
	words.strips_off()
	_beast.show()
	_beast.up = 0.0
	_beast.position = HIM
	if _beast.play != "hears_free":
		_beast.plays_out("hears_free", true, 0.1)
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
	world.player.drawing.hold_out()
	Sound.play("whiff", false, 0.8, -6.0)
	var flies := create_tween()
	flies.tween_method(func(k: float) -> void:
		_iron.position = (HERO + HELD).lerp(FALLS, k).round()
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

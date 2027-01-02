class_name SitHome
extends SitStage
## areas: story night town +town-age*
## He sets them down by the fountain. Everybody is out, in their slippers, and
## nobody dares speak. Somebody does. Then there is a lantern to blow out, and a
## sky he hasn't tried yet, and a clapper to put down; and the day after the night
## of bells begins, though no bell rang.

## Where he comes down and where from, where the hero gets off, and what one sees
## of the square.
const HIM := Vector2(704, 440)
const FROM := Vector2(170, -250)
const HERO := Vector2(624, 452)
const SEES := Vector2(648, 410)
const COMES_S := 3.2
const HUSH_S := 4.4
const GOES_S := 2.6
const GOES_UP := 330.0

var _beast: SitBeast
var _seen := SEES
var _close := 0.0
var _over := false


func _ready() -> void:
	_comes()
	_in_slippers()
	clapper()
	words.strips(true)
	words.skipped.connect(_day, CONNECT_ONE_SHOT)
	_plays()


## Him over the square with the hero on his back, and the view held there.
func _comes() -> void:
	busy = true
	hold_hero(true)
	quiet_hud(true)
	world.player.sprite.hide()
	world.player.drawing.show_shadow(false)
	world.camera_rig.follows = false
	_beast = SitBeast.new()
	_beast.tied = false
	_beast.position = HIM
	world.view.actors.add_child(_beast)
	_beast.turned = true
	_beast.takes(world.player)


## The view held on the square, whatever puts it back on the hero as they are
## placed there.
func _process(_delta: float) -> void:
	world.camera_rig.camera.global_position = _seen
	world.camera_rig.camera.zoom = world.camera_rig.far().lerp(world.camera_rig.near(), _close)


func _in_slippers() -> void:
	var which := 0
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		if not villager.is_queued_for_deletion() and not villager.away:
			SitSlippers.on(villager, which)
			which += 1


## Down on the stones.
func _lands() -> void:
	_all_look(Vector2i.UP)
	await _beast.comes_down(FROM, 0.5 if still() else COMES_S)
	Sound.play("rumble", false, 0.8, -8.0)
	if not still():
		world.camera_rig.shake(2.0, 0.3)
		for side in [-1, 1]:
			world.fx.dust(HIM + Vector2(side * 34, 4))


func _plays() -> void:
	await _lands()
	_nearer()
	await _beast.plays_out("settles_free", true, 0.13)
	_beast.rests("watches_free", true, 0.34)
	await _gets_off()
	await wait(HUSH_S)
	await _speaks()
	await wait(1.2)
	await words.say(Sit.doc()["home"]["last"], true)
	world.lights.lantern.set_meta("unlit", true)
	Sound.play("whiff", false, 1.3, -14.0)
	world.view.props.add_child(SitSmoke.new(HERO + Vector2(6, -16)))
	await wait(2.0)
	await _leaves()
	await wait(2.4)
	await _puts_it_down()
	_day()


## Once, whether it is played out or Esc goes past it.
func _day() -> void:
	if not _over:
		_over = true
		SitFeature.day(world)


## Down from his shoulder, on their own feet, in front of everybody.
func _gets_off() -> void:
	var hero := world.player
	hero.global_position = HIM + SitSummit.SHOULDER
	hero.face(Vector2.LEFT)
	hero.sprite.show()
	hero.drawing.show_shadow(true)
	var goes := create_tween()
	goes.tween_property(hero, "global_position", HERO, 0.0 if still() else 0.7)
	await goes.finished
	hero.face(Vector2.DOWN)


## Somebody speaks, and it is about the cheese. He has an answer to that.
func _speaks() -> void:
	var bram := person("villager_bram")
	if bram != null:
		bram.step_out(Vector2.RIGHT, false, false)
	await words.say(Sit.doc()["home"]["first"], true)
	await _beast.plays_out("hears_free", true, 0.16)
	await wait(1.1)
	_breathes_out()
	await _beast.plays_out("puffs_free", true, 0.19)
	_beast.rests("watches_free", true, 0.34)
	await words.say(Sit.doc()["home"]["answer"], true)


func _breathes_out() -> void:
	Sound.play("whiff", false, 0.34, -8.0)
	world.view.props.add_child(SitRing.new(HIM + Vector2(-72, -38)))
	_all_look(Vector2i.RIGHT, ["villager_bram", "kid_pip", "tilly", "greyhold_teo"])


## He gets up, and finds out how far up goes.
func _leaves() -> void:
	await _beast.plays_out("rises_free", true, 0.16)
	_beast.rests("stretch_free", true, 0.3)
	await wait(1.8)
	_all_look(Vector2i.UP)
	await _beast.flies_off(GOES_UP, 0.4 if still() else GOES_S)


## The clapper, at last, on the stones. They all look up, out of habit.
func _puts_it_down() -> void:
	var who := Sit.holder(GameState.settlement.settlers, GameState.town_tier())
	if who.is_empty():
		return
	var holder := person(who["who"])
	if holder != null:
		holder.look_to(Vector2i.DOWN)
		var iron := clapper()
		var falls := create_tween().set_parallel()
		falls.tween_property(iron, "position", Vector2(13, 5), 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		falls.tween_property(iron, "rotation", 0.0, 0.5)
	await wait(0.5)
	Sound.play("forge_ring", false, 0.82, -3.0)
	await wait(0.5)
	_all_look(Vector2i.UP)
	await words.say(Sit.doc()["home"]["down"][who["who"]], true)


func _all_look(side: Vector2i, who: Array = []) -> void:
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		if not villager.is_queued_for_deletion() and not villager.away and (who.is_empty() or villager.data["id"] in who):
			villager.look_to(side)


func _nearer() -> void:
	var goes := create_tween()
	goes.tween_property(self, "_close", 1.0, 0.0 if still() else 4.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func says() -> String:
	return "home:" + _beast.play

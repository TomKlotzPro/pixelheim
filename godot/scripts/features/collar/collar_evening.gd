class_name CollarEvening
extends SitStage
## areas: story night town
## Any evening, by the old tower: it comes off him in a moment, as it always would have,
## and the village hears of it by its hens.

## Where the hero stands to do it, from his feet; what one sees; and where it drops.
const HERO := Vector2(-74, 12)
const SEES := Vector2(-26, -40)
const DROPS := Vector2(-40, 6)
const GOES_S := 3.0
const GOES_UP := 360.0

var him: CollarDragon
var _over := false


func _ready() -> void:
	busy = true
	him = CollarLayer.dragon_of(world.view)
	GameState.mark_seen(Finale.OFF)
	GameState.save_now()
	hold_hero(true)
	quiet_hud(true)
	world.camera_rig.follows = false
	words.strips(true)
	words.skipped.connect(_done, CONNECT_ONE_SHOT)
	_plays()


func _process(_delta: float) -> void:
	world.camera_rig.camera.global_position = CollarLayer.FEET + SEES
	world.camera_rig.camera.zoom = world.camera_rig.near()


func _plays() -> void:
	var said: Dictionary = Leash.words()["evening"]
	var hero := world.player
	var goes := create_tween()
	goes.tween_property(hero, "global_position", CollarLayer.FEET + HERO, 0.0 if still() else 0.5)
	await goes.finished
	hero.face(Vector2.RIGHT)
	await him.plays_out("bows", 0.16)
	hero.drawing.hold_out()
	await wait(0.7)
	Sound.play("forge_ring", false, 0.8, -4.0)
	him.let_go()
	him.rests("bare")
	var iron := WorldArt.sprite("story", "collar_open")
	iron.position = CollarLayer.FEET + DROPS
	world.view.actors.add_child(iron)
	await words.say(said["opens"], true)
	words.say(said["rises"], true)
	await him.plays_out("rises", 0.15)
	him.rests("stretches")
	await wait(3.4)
	var beast := SitBeast.new()
	beast.tied = false
	beast.position = him.position
	world.view.actors.add_child(beast)
	beast.turned = him.left
	him.hide()
	Sound.play("dragon_roar", false, 1.3, -16.0)
	await beast.flies_off(GOES_UP, 0.4 if still() else GOES_S)
	await wait(0.8)
	await words.say(said["pip"], true)
	Sound.play("animal_hen", false, 1.0, -8.0)
	await words.say(said["hens"], true)
	_done()


func _done() -> void:
	if not _over:
		_over = true
		CollarFeature.over(world, false)


func says() -> String:
	return "evening:" + him.play

class_name SitHome
extends SitStage
## areas: story night town +town-age*
## He sets them down by the fountain. Everybody is out, in their slippers, and
## nobody dares speak. Somebody does. Then Maren has a lantern to blow out, and he
## has a sky to try; and the day after the night of bells begins, though no bell
## rang.

## Where he lies, where the hero stands by him, and how far off everybody keeps.
const HIM := Vector2(700, 436)
const HERO := Vector2(612, 446)
const SEES := Vector2(648, 400)
const HUSH_S := 4.6
const GOES_S := 3.4
const GOES_UP := 300.0

var _beast: SitBeast


func _ready() -> void:
	busy = true
	hold_hero(true)
	quiet_hud(true)
	_beast = SitBeast.new()
	_beast.tied = false
	_beast.position = HIM
	_beast.way = 7
	world.view.actors.add_child(_beast)
	_beast.rests("lain_free", true, 0.34)
	world.player.global_position = HERO
	world.player.face(Vector2.DOWN)
	world.camera_rig.follows = false
	world.camera_rig.camera.global_position = SEES
	world.camera_rig.camera.zoom = world.camera_rig.near()
	_in_slippers()
	_plays()


func _in_slippers() -> void:
	var which := 0
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		if not villager.is_queued_for_deletion() and not villager.away:
			SitSlippers.on(villager, which)
			which += 1


func _plays() -> void:
	await wait(HUSH_S)
	await _beast.plays_out("wakes_free", true, 0.2)
	await wait(2.2)
	var said: Dictionary = Sit.doc()["home"]
	await _speaks(said["first"])
	await wait(0.8)
	await _speaks(said["last"])
	Sound.play("whiff", false, 1.3, -16.0)
	await wait(1.6)
	await _leaves()
	_morning()


## One of them, in a box of their own: [who, what].
func _speaks(page: Array) -> void:
	var box := DialogueBox.new()
	box.npc = Npcs.by_id(page[0], GameState.settlement.settlers).merged({"id": "sit", "lines": page.slice(1)}, true)
	box.must_hear = true
	world.add_child(box)
	await GameState.dialogue_closed


## He gets up, and finds out how far up goes.
func _leaves() -> void:
	await _beast.plays_out("rises_free", true, 0.16)
	_beast.rests("stretch_free", true, 0.3)
	await wait(1.6)
	await _beast.flies_off(GOES_UP, 0.4 if still() else GOES_S)


## The night is over as the other one ends it: what it pays, the scale in the
## fountain, and the story on from there.
func _morning() -> void:
	GameState.questing.bells_dawn()
	var said := GameState.questing.bells_day()
	Sit.close(GameState)
	GameState.save_now()
	await world.hushed_build(true)
	await world.go(world.load_map("town"), Town.square() + Vector2i(0, 4), Passage.CUT)
	world.messages.log_lines(said)


func says() -> String:
	return "home:" + _beast.play

class_name SitClimb
extends SitStage
## areas: story night travel +mountain_road*
## Up the mountain road by the light of one lamp, and nothing on it: what was read
## on the way here comes back, a line at a place. At the top Morvax puts out the
## last lamp there is, and behind his forge the rock goes on up.

## How near its cell a word comes back; how near Morvax speaks; the row at which the
## road is done, past the forge.
const NEAR := 2.6
const SPEAKS := 2.4
const TOP := 3
## Where the forge is, and how far round it the lights stay.
const FORGE := Vector2(19, 5)
const KEEPS := 7.0
const NIGHT := 0.35

var _said: Array[int] = []
var _heard := false


func _ready() -> void:
	SitLoad.give(world.player)
	_darken()
	quiet_hud(true)
	world.lights.hush = NIGHT
	await wait(1.6)
	words.say(Sit.doc()["road"]["begins"], true)


## Nothing burns on the whole road but by the forge.
func _darken() -> void:
	for lamp: Dictionary in world.view.lamps:
		if Vector2(lamp["cell"]).distance_to(FORGE) > KEEPS:
			LightsLayer.put_out(world.view, lamp)
	for light: Node2D in get_tree().get_nodes_in_group("lights"):
		if light != world.lights.lantern and not world.player.is_ancestor_of(light) and light.global_position.distance_to(FORGE * MapView.TILE) > KEEPS * MapView.TILE:
			light.set_meta("unlit", true)


func stepped(cell: Vector2i) -> void:
	if busy:
		return
	var passing: Array = Sit.doc()["passing"]
	for i in passing.size():
		if i not in _said and Vector2(cell).distance_to(Vector2(passing[i]["at"][0], passing[i]["at"][1])) < NEAR:
			_said.append(i)
			words.say(passing[i]["line"], true)
	var him := person(Sit.doc()["lastLamp"]["who"])
	if not _heard and him != null and Vector2(cell).distance_to(Vector2(him.cell)) < SPEAKS:
		_hear(him)
	elif cell.y <= TOP:
		busy = true
		SitFeature.go(world, Sit.SUMMIT)


func interact(_cell: Vector2i) -> bool:
	if _heard and not busy and world.folk.beside().get("who") == person(Sit.doc()["lastLamp"]["who"]):
		words.say(Sit.doc()["lastLamp"]["after"], true)
		return true
	return busy


## Morvax, by the one lamp left up here: how the rivets go, and then it is dark.
func _hear(him: Npc) -> void:
	_heard = true
	busy = true
	hold_hero(true)
	words.hush()
	him.look_to(Vector2i(signi(roundi(world.player.global_position.x - him.position.x)), 0))
	world.player.face(him.position - world.player.global_position)
	await wait(0.5)
	var box := DialogueBox.new()
	box.npc = him.data.merged({"id": "sit"}, true)
	box.must_hear = true
	world.add_child(box)
	await GameState.dialogue_closed
	for lamp: Dictionary in world.view.lamps:
		if is_instance_valid(lamp["flame"]):
			world.view.props.add_child(SitSmoke.new(MapView.center(Vector2i(lamp["cell"])) - Vector2(0, 30)))
	for lit: Variant in world.view.lamps + world.view.panes:
		LightsLayer.put_out(world.view, lit)
	Sound.play("shutter", true, 0.9, -12.0)
	await wait(1.6)
	hold_hero(false)
	busy = false
	words.say(Sit.doc()["road"]["goes_on"], true)


func lead() -> Dictionary:
	return Bearing.at_place("", Sit.doc()["next"]["climb"], "mountain_road", Vector2i(22, TOP) if _heard else Vector2i(21, 7))


func says() -> String:
	return "climb:%d%s" % [_said.size(), ",dark" if _heard else ""]

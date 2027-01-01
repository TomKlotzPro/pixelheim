extends Feature
## areas: field travel story +overworld* +saltmere* +greyhold* +deepwood* +frostgate*
## Wayside moments in the world and the harness (PIX-625). E on the someone
## by the road asks the moment's question (a conversation with an answer for each key,
## as a side story's choice asks it), the answer paid by Questing.wayside;
## their layer (what stands beside them); `--wayside` and the report's
## wayside=, their rows beside this script, and their flows in
## tools/flows.d/wayside_moments.txt. The rules are WaysideMoments'; Folk
## stands the someone.


## After `--deed`, the village's other news.
func flags_after() -> String:
	return "--deed"


## `--wayside pip_frog:5` (PIX-625): moments the hero has done, and the day
## each was, before the first map; `--moment bridge_toll:0`, that one today.
func before_first_map(flags: HarnessFlags) -> void:
	var today := flags.value("--moment") if flags.has("--moment") else ""
	WaysideMoments.asked = today.get_slice(":", 0)
	WaysideMoments.asked_spot = int(today.get_slice(":", 1)) if ":" in today else 0
	for spec: String in flags.list("--wayside"):
		GameState.world.wayside[spec.get_slice(":", 0)] = int(spec.get_slice(":", 1))


func layers() -> Dictionary[String, MapLayer]:
	return {"wayside_moments": WaysideMoments.new()}


## E beside a moment's someone: while it waits, its lines and its question,
## the answer's line said back and what it pays on the plate as the talk
## closes; once done, their `after` (Folk's lines, the core's talk).
func interact(world: World, _cell: Vector2i) -> bool:
	var beside := world.folk.beside()
	if beside.is_empty() or not (beside["npc"] as Dictionary).has("wayside"):
		return false
	var npc: Dictionary = beside["npc"]
	var id := String(npc["wayside"])
	if GameState.world.wayside.has(id):
		return false
	world.player.face(Vector2(beside["side"]))
	var moment := WaysideMoments.moment(id)
	var options: Array = moment["options"]
	var box := DialogueBox.new()
	box.npc = npc.merged(npc.get("asks", {}), true).merged({"lines": moment["lines"]}, true)
	# Each row says what it pays, as a side story's (PIX-623); a postmark
	# only where the book has none yet, as Questing.wayside stamps.
	var stamped := GameState.post.stamps.has(Post.place_of(String(npc["mapId"])))
	box.choices = options.map(func(option: Dictionary) -> String:
		var reward: Dictionary = option["reward"]
		return Text.t("%s (%s)") % [option["label"], Choices.pay(reward.merged({"stamp": false}, true) if stamped else reward)])
	# And no stamp said where none comes (PIX-639: Ivo stamped nothing).
	box.replies = options.map(func(option: Dictionary) -> String: return String(option.get("stamped", option["line"]) if stamped else option["line"]))
	box.on_choice = func(index: int) -> void:
		var plate := GameState.questing.wayside(id, String(options[index]["id"]), String(npc["mapId"]))
		_answered(world, id, options[index])
		if plate != "":
			GameState.dialogue_closed.connect(func(_who: String) -> void: world.messages.flash(plate), CONNECT_ONE_SHOT)
	world.add_child(box)
	return true


## What they say from then on, and what stood beside them as the answer leaves it.
func _answered(world: World, id: String, option: Dictionary) -> void:
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if option.has("after") and villager.data["id"] == "wayside_" + id:
			villager.data["lines"] = [option["after"]]
	var at := WaysideMoments.restand(world.view)
	if at != Vector2.INF:
		world.fx.dust(at)
		Sound.play("item_drop")


# --- The report's fields, by name ---------------------------------------------

func field_wayside(report: HarnessReport) -> String:
	return WaysideMoments.describe(report.world)

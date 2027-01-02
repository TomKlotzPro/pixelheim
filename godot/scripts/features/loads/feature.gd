extends Feature
## areas: town quest travel
## Paid to carry what doesn't fit in the satchel (Loads): three loads by the post box
## each morning with the word of whoever sends them (LoadsLayer), one on the hero's back
## (OnBack) and felt on the way (LoadRoad), handed to whoever waits for it. E on open
## ground sets it down, and on it takes it up again.

## Where they have it put, beside them: behind their shoulder first, out of the way.
const BESIDE: Array[Vector2i] = [Vector2i(1, -1), Vector2i(-1, -1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(0, -1), Vector2i(0, 1)]

## How high over its foot the arrow stands, in pixels: clear of a goose's neck.
const OVER_IT := 20


func flags_after() -> String:
	return "--thanks"


func layers() -> Dictionary[String, MapLayer]:
	return {"loads": LoadsLayer.new()}


func needs(state: Node) -> Array[Dictionary]:
	return Loads.needs(state)


## What got down leads to itself till it is caught: with the basket empty the line went
## on about the hen, and nobody could tell her from the square's own.
func lead(world: World) -> Dictionary:
	var road := LoadRoad.of(world)
	if road == null or not OnBack.gone or not is_instance_valid(road.runaway):
		return {}
	var step := Text.t("It got down: walk into it")
	return Bearing.at_place(step, step, world.map.id, Packs.cell_of(road.runaway.position)).merged({"place": "", "over": OVER_IT}, true)


func every_second(world: World) -> void:
	if LoadRoad.of(world) == null:
		var road := LoadRoad.new()
		road.name = LoadRoad.NODE
		road.world = world
		world.add_child(road)
	_back_up(world)
	LoadsLayer.refresh(world.view)


func stepped(world: World) -> void:
	if LoadRoad.of(world) != null:
		LoadRoad.of(world).stepped()


## What was left on a floor of the deep, which is dug anew behind them, is on their
## back again, once it is free.
func _back_up(world: World) -> void:
	for id: String in Loads.out(GameState.post):
		var left := String(Loads.out(GameState.post)[id].get("at", {}).get("mapId", ""))
		if Depths.number(left) > 0 and left != world.map.id and Loads.on_back(GameState.post) == "":
			Loads.take_up(id, GameState)
			world.messages.flash(Loads.doc()["lost"])


func prompt_at(world: World, cell: Vector2i) -> Variant:
	var there := LoadsLayer.at(world.view, cell)
	return LoadsLayer.box(there["id"], cell, there["what"] == "waits") if there.get("what", "brought") != "brought" else null


func interact(world: World, cell: Vector2i) -> bool:
	if OnBack.gone and LoadRoad.of(world).runaway.position.distance_to(Runaway.feet(world.player)) < Runaway.SHY:
		LoadRoad.of(world).runaway.hold()
		return true
	var there := LoadsLayer.at(world.view, cell)
	match there.get("what", ""):
		"waits":
			_offer(world, there["id"])
			return true
		"down":
			_met_again(world, there["id"])
			return true
	var id := Loads.on_back(GameState.post)
	if id == "":
		return false
	var beside := world.folk.beside()
	if not beside.is_empty():
		var by: Dictionary = beside["npc"]
		# Nobody is woken for it.
		if Loads.kept(id, GameState.post) and by["id"] == Loads.FENCE:
			_fence(world, id, beside)
			return true
		if Loads.row(id)["to"] not in [by["id"], by.get("who", "")] or by.has("lies_in"):
			return false
		_bring(world, id, beside)
		return true
	if world.interaction.at_hand() != Things.NOWHERE or world.interaction.for_pet() or not _room(world, cell):
		return false
	Loads.set_down(id, world.map.id, cell, GameState)
	_moved(world, id, cell)
	return true


## Nothing and nobody on `cell`, nor tomorrow's loads, and room for a hero there.
static func _room(world: World, cell: Vector2i) -> bool:
	return Ways.open_ground(world.map, cell) and LoadsLayer.at(world.view, cell).is_empty() and cell != world.player_cell \
		and not (world.map.id == Post.box_map() and cell in Loads.spots()) \
		and not world.get_tree().get_nodes_in_group("npcs").any(func(villager: Npc) -> bool: return not villager.away and villager.cell == cell) \
		and not world.player.test_move(Transform2D(0.0, MapView.center(cell)), Vector2.ZERO)


## Seen and heard as it changes hands or comes down on `cell`.
static func _moved(world: World, id: String, cell: Vector2i) -> void:
	Sound.play(Loads.row(id)["sound"])
	LoadsLayer.refresh(world.view)
	(world.player.sprite.get_node("on_back") as OnBack).follow()
	world.fx.dust(LoadsLayer.foot(cell))
	world.interaction.prompt.look_again()


static func _says(who: String, line: String) -> DialogueBox:
	var box := DialogueBox.new()
	box.npc = Npcs.by_id(who, []).merged({"id": "load", "lines": [line]}, true)
	return box


## One of the day's: whom it is for, its sender's word, what it pays.
func _offer(world: World, id: String) -> void:
	var row := Loads.row(id)
	var to := Npcs.by_id(row["to"], [])
	var place := String(Post.spot(row["to"], GameState.progression, GameState.settlement).get("mapId", ""))
	var box := _says(row["from"], "%s\n%s" % [row["line"], Loads.doc()["waits"] % [Text.mid(to["name"]), Text.mid(Catalog.place_name(place)), Loads.pays(id, GameState)]])
	var full := Loads.on_back(GameState.post) != ""
	box.choices = [Text.t("Take it"), Text.t("Not now")]
	box.replies = [Loads.doc()["full"] if full else "", ""]
	box.on_choice = func(index: int) -> void:
		if index == 0 and not full:
			_take(world, id, Loads.take.bind(id, GameState))
	world.add_child(box)


## On their back by `how`, and told once what it asks of them.
static func _take(world: World, id: String, how: Callable) -> void:
	how.call()
	world.player.drawing.reach()
	_moved(world, id, world.interaction.facing_cell())
	world.messages.flash(Loads.kind(id)["how"])
	world.hud.hint("load")


## One set down, faced again: taken up; or, if it was not to be opened, a question, and
## another once it has been.
func _met_again(world: World, id: String) -> void:
	if Loads.on_back(GameState.post) != "":
		world.messages.flash(Loads.doc()["full"])
		return
	var row := Loads.row(id)
	if not row.has("inside") or Loads.kept(id, GameState.post):
		_take(world, id, Loads.take_up.bind(id, GameState))
		return
	var opened := Loads.hurt(id, GameState)
	var box := _says(row["from"], row["inside"] if opened else row["line"])
	box.choices = [Text.t("Take it up"), Text.t("Keep it") if opened else Text.t("Open it anyway"), Text.t("Leave it")]
	box.replies = ["", "" if opened else row["inside"], ""]
	box.on_choice = func(index: int) -> void:
		if index == 0:
			_take(world, id, Loads.take_up.bind(id, GameState))
		elif index == 1 and opened:
			_take(world, id, Loads.keep.bind(id, GameState))
			world.messages.flash(Loads.doc()["kept"])
		elif index == 1:
			Loads.mark(id, GameState)
			LoadsLayer.refresh(world.view)
			Sound.play(row["sound"])
	world.add_child(box)


## Handed to whoever waits for it, `beside` the hero: it stands there, they say what
## they think of it, and the purse is paid.
func _bring(world: World, id: String, beside: Dictionary) -> void:
	# Out and about while its basket is handed over: it hops back in, or there were two.
	if OnBack.gone:
		LoadRoad.of(world).runaway.hold()
	world.player.face(Vector2(beside["side"]))
	world.player.drawing.hold_out()
	var at: Vector2i = beside["cell"]
	for side in BESIDE:
		# Never so as to shut the hero in.
		if _room(world, at + side) and Npcs.SIDES.any(func(way: Vector2i) -> bool: return world.player_cell + way != at + side and Ways.open_ground(world.map, world.player_cell + way)):
			at += side
			break
	var hurt := Loads.hurt(id, GameState)
	var gold := Loads.bring(id, world.map.id, at, GameState)
	_went = "%s +%d" % [id, gold]
	_moved(world, id, at)
	var box := _says(Loads.row(id)["to"], Loads.row(id)["hurt" if hurt else "whole"])
	world.interaction.talks.paid(box, Loads.row(id)["to"], gold)
	world.add_child(box)


## One that isn't the hero's, to the one who doesn't ask.
func _fence(world: World, id: String, beside: Dictionary) -> void:
	world.player.face(Vector2(beside["side"]))
	var gold := Loads.pays(id, GameState)
	var box := _says(Loads.FENCE, Loads.row(id)["fence"])
	box.choices = [Text.t("Sell it (%s)") % Text.coins(gold), Text.t("Not now")]
	box.replies = ["", ""]
	box.on_choice = func(index: int) -> void:
		if index > 0:
			return
		world.player.drawing.hold_out()
		_went = "%s +%d" % [id, Loads.sell(id, GameState)]
		_moved(world, id, beside["cell"])
		Sound.play("coin_gain")
		world.fx.show_gains({"gold": gold}, world.player.global_position + WorldFx.OVER_HERO, true, true)
	world.add_child(box)


# --- The harness ------------------------------------------------------------------

## The last one brought and what it paid, for the report.
var _went := ""


## `--loads clock,hen_goose,ladder`: these on the square instead of the day's;
## `cake:carried`, on the hero's back, `cake:carried:hurt`, the worse for the road;
## `bet:kept`, opened and kept; `clock:brought`, handed over the day before.
func before_first_map(flags: HarnessFlags) -> void:
	_went = ""
	Loads.asked.clear()
	for said: String in flags.list("--loads"):
		var parts := said.split(":")
		if parts.size() == 1:
			Loads.asked.append(said)
			continue
		Loads.take(parts[0], GameState)
		if parts.size() > 2 or parts[1] == "kept":
			Loads.mark(parts[0], GameState)
		if parts[1] == "kept":
			Loads.keep(parts[0], GameState)
		if parts[1] == "brought":
			Loads.bring(parts[0], "", Vector2i.ZERO, GameState)
			GameState.post.loads["stands"][parts[0]]["day"] -= 1


# --- The report's fields, by name ---------------------------------------------

func field_loads(report: HarnessReport) -> String:
	if report.world.map == null:
		return ""
	var out: PackedStringArray = []
	if OnBack.gone:
		out.append("out of its basket")
	var id := Loads.on_back(GameState.post)
	if id != "":
		out.append("carried %s %d%s" % [id, Loads.pays(id, GameState), " kept" if Loads.kept(id, GameState.post) else " hurt" if Loads.hurt(id, GameState) else ""])
	var there := Loads.on_map(report.world.map.id, GameState)
	for cell in there:
		out.append("%s %s@%d,%d" % [there[cell]["what"], there[cell]["id"], cell.x, cell.y])
	if _went != "":
		out.append("paid " + _went)
	return ", ".join(out)

class_name SitFeature
extends Feature
## areas: story night town travel +town-age* +mountain_road* +summit*
## The evening nobody strikes a blow (Sit), in the world: Maren's question before
## the bell, then one stage for each part of it, stood on the part's own map as it
## is drawn (SitLamps, SitClimb, SitSummit, SitFlight, SitHome). A save made on the way takes
## up at the part it was in. `--sit` and the report's sit=; its flows are
## tools/flows.d/sit.txt.

## Where each part begins on its map.
const STARTS := {Sit.LAMPS: Vector2i(40, 26), Sit.CLIMB: Vector2i(17, 28), Sit.SUMMIT: Vector2i(20, 25), Sit.RIVETS: Vector2i(20, 20), Sit.FLIGHT: Vector2i(48, 10), Sit.HOME: Vector2i(38, 27)}
const STAGE := "sit"


func flags_after() -> String:
	return "--bells"


## `--sit <part>`: everything read, everybody home, and the evening at that part
## ("asked": Maren about to ask; "last": the one lamp left; "given": the lantern and
## the cheese in hand).
func before_first_map(flags: HarnessFlags) -> void:
	var part := flags.value("--sit")
	if part == "":
		return
	var progression := GameState.progression
	for id: String in [Letters.scene_id(), Letters.confession_id()]:
		GameState.mark_seen(id)
	for reading: Dictionary in Letters.readings():
		GameState.mark_seen(reading["sceneId"])
	for trace: Dictionary in Remembers.traces():
		GameState.mark_seen(Remembers.trace_id(trace))
	progression.quests[Relics.quest_id()] = {"progress": Relics.all().size(), "done": true}
	for letter: Dictionary in Letters.all() + [Letters.fifth_quest()]:
		progression.quests[letter["id"]] = {"progress": 1, "done": true}
	for relic: Dictionary in Relics.all():
		if relic["named"] not in progression.hunted:
			progression.hunted.append(relic["named"])
	if not flags.has("--town-tier"):
		GameState.settlement.town_tier = 3
	GameState.holdings.come_home(true)
	if part in ["last", "given"]:
		for row in Sit.doors(GameState.settlement.settlers, GameState.town_tier()):
			GameState.mark_seen(Sit.OUT + row["who"])
		if part == "given":
			GameState.mark_seen(Sit.GIVEN)
		part = Sit.LAMPS
	if part == "asked":
		GameState.world.steps = Bells.dusk(GameState.world.steps)
	if part in Sit.PARTS:
		GameState.world.steps = Sit.hour(part, GameState.world.steps)
		for name: String in Sit.PARTS.slice(0, Sit.PARTS.find(part) + 1):
			GameState.mark_seen(Sit.MARK + name)
		progression.bells = Bells.SIT


## Before the bell: whether Maren has the evening to ask for first, and asks.
static func asks(world: World) -> bool:
	if not Sit.may(GameState.progression):
		return false
	if Screen.holds() > 0:
		return true
	var asked: Dictionary = Sit.doc()["asked"]
	var box := DialogueBox.new()
	box.npc = Npcs.by_id("elder", []).merged({"id": STAGE, "lines": asked["lines"]}, true)
	box.choices = asked["choices"]
	box.replies = asked["replies"]
	box.must_hear = true
	box.on_choice = func(index: int) -> void:
		GameState.dialogue_closed.connect(func(_who: String) -> void:
			if index == 0:
				begin(world)
			else:
				GameState.mark_seen(Sit.RUNG)
				world.night.begin(), CONNECT_ONE_SHOT)
	world.add_child(box)
	return true


## The bells stay quiet: the evening begins where the hero stands.
static func begin(world: World) -> void:
	Sit.begin(GameState, Sit.LAMPS)
	world.folk.respawn()
	world.folk.keep_hours(true)
	tend(world)


## On to `part`, on its own map.
static func go(world: World, part: String) -> void:
	Sit.begin(GameState, part)
	await world.hushed_build(true)
	await world.go(world.load_map(Sit.PLACES[part]), STARTS[part], Passage.CUT)
	tend(world)


## The morning after: the night over as the other one ends it (Questing.bells_day:
## what it pays, the scale in the fountain), and the story on from there.
static func day(world: World) -> void:
	GameState.questing.bells_dawn()
	var said := GameState.questing.bells_day()
	var xp := int(Bells.fafnyr_spec()["xp"])
	said[0] = said[0].replace(Text.t("Pixelheim held: +%d XP.") % xp, String(Sit.doc()["home"]["pays"]) % xp)
	Sit.close(GameState)
	GameState.save_now()
	await world.hushed_build(true)
	await world.go(world.load_map("town"), Town.square() + Vector2i(0, 4), Passage.CUT)
	world.messages.log_lines(said)


## The evening's stage on the map the hero is on, null for none.
static func stage(world: World) -> SitStage:
	if world == null or world.view == null or not is_instance_valid(world.view.actors):
		return null
	for node in world.view.actors.get_children():
		if node is SitStage and not node.is_queued_for_deletion():
			return node
	return null


## The stage of the part the evening is at, stood on the map that is its own.
static func tend(world: World) -> void:
	var part := Sit.part(GameState.progression)
	if part == "" or world.view == null or Sit.PLACES[part] != world.map.id or stage(world) != null:
		return
	stand(world, {Sit.LAMPS: SitLamps, Sit.CLIMB: SitClimb, Sit.SUMMIT: SitSummit, Sit.RIVETS: SitSummit, Sit.FLIGHT: SitFlight, Sit.HOME: SitHome}[part].new())


static func stand(world: World, made: SitStage) -> void:
	made.name = STAGE
	made.world = world
	made.add_to_group("decor")
	world.view.actors.add_child(made)


## The Next line this evening: where its stage leads.
static func objective(world: World) -> String:
	return stage(world).lead().get("step", "") if stage(world) != null else ""


func placed(folk: Array, map_id: String) -> Array:
	if not Sit.on(GameState.progression):
		return folk
	if map_id == Sit.PLACES[Sit.CLIMB]:
		return Sit.at_the_top(GameState.settlement.settlers, GameState.town_tier())
	var part := Sit.part(GameState.progression)
	return Sit.folk(GameState.settlement.settlers, GameState.town_tier(), part == Sit.LAMPS and Sit.GIVEN in GameState.progression.story_seen, part == Sit.HOME) if map_id == "town" else []


func every_second(world: World) -> void:
	tend(world)
	if world.map.id == Sit.PLACES[Sit.SUMMIT] and SitAgain.may() and stage(world) == null:
		stand(world, SitAgain.new())
	stepped(world)


func stepped(world: World) -> void:
	if stage(world) != null:
		stage(world).stepped(world.player_cell)


func prompt_at(world: World, cell: Vector2i) -> Variant:
	return stage(world).prompt_at(cell) if stage(world) != null else null


func interact(world: World, cell: Vector2i) -> bool:
	return stage(world) != null and stage(world).interact(cell)


func lead(world: World) -> Dictionary:
	return stage(world).lead() if stage(world) != null else {}


## `--hands e:1.9,go.31.11:12,wait:2`: keys held for so many seconds, one after the
## other, as hands do it (the harness's own only tap them); `go.x.y` walks to that cell
## by the open ground, for so many seconds at most. Each says where the evening is then.
func step_hands(h: Harness) -> void:
	for said in h.flags.list("--hands"):
		var what := said.get_slice(":", 0)
		var seconds := float(said.get_slice(":", 1))
		if what.begins_with("go."):
			await _walked_to(h, Vector2i(int(what.get_slice(".", 1)), int(what.get_slice(".", 2))), seconds)
		else:
			var key := InputEventKey.new()
			key.keycode = {"e": KEY_E, "w": KEY_W, "a": KEY_A, "s": KEY_S, "d": KEY_D, "esc": KEY_ESCAPE, "wait": KEY_NONE}[what]
			key.physical_keycode = key.keycode
			key.pressed = true
			if key.keycode != KEY_NONE:
				Harness.land(h.get_viewport(), key)
			await h.get_tree().create_timer(seconds).timeout
			key = key.duplicate()
			key.pressed = false
			if key.keycode != KEY_NONE:
				Harness.land(h.get_viewport(), key)
		print("HAND %s %s at %s on %s" % [said, stage(h.world).says() if stage(h.world) != null else "-", h.world.player_cell, h.world.map.id])


func _walked_to(h: Harness, to: Vector2i, seconds: float) -> void:
	var hero := h.world.player
	var ground := HudArrow.ground_of(h.world.map)
	for _tick in int(seconds * Engine.physics_ticks_per_second):
		var route := ground.get_id_path(Packs.cell_of(hero.position), to, true)
		if route.is_empty() or (route.size() == 1 and hero.position.distance_to(MapView.center(to)) < 3.0):
			break
		hero.scripted_dir = (MapView.center(route[mini(1, route.size() - 1)]) - hero.position).normalized()
		await h.get_tree().physics_frame
	hero.scripted_dir = Vector2.ZERO


func field_sit(report: HarnessReport) -> String:
	return stage(report.world).says() if stage(report.world) != null else Sit.part(GameState.progression)

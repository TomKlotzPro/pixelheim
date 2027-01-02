extends Feature
## areas: town story quest travel field rooms
## The villagers' tales in the world (Tales): what moves one on besides a talk -
## a place reached, a thing looked at (E, its cap over it), mornings gone by, a
## scene - and the hero's log on the first one ever offered. `--tale` and the
## report's tale= are beside this script, their flows in tools/flows.d/tales.txt.

## Said once a hero, the first morning somebody has a tale to tell.
const SAID := "said:tale"


## After `--follow`, which follows one too (`--follow tale:last_bucket`).
func flags_after() -> String:
	return "--follow"


## `--tale last_bucket`: offered now; `last_bucket:spring`: at that beat, its
## mornings gone by; `last_bucket:ask=yes`: that answer given; `:told`: told.
func before_first_map(flags: HarnessFlags) -> void:
	var asked := flags.value("--tale", "" if flags.has("play") else Tales.NONE).split(":")
	Tales.held = asked[0]
	if asked.size() < 2:
		return
	var id := asked[0]
	if Tales.by_id(id).is_empty():
		push_error("--tale: no tale %s (assets/data/)" % id)
		return
	for spec in asked[1].split(","):
		if "=" in spec:
			Tales.choose(id, spec.get_slice("=", 0), spec.get_slice("=", 1), GameState)
		elif spec != "told":
			Tales.go_on(id, GameState, spec)
	# All of it days ago; one that is told was paid for then.
	var tale: Dictionary = GameState.settlement.tales.get_or_add(id, {})
	tale.merge({"day": -99, "begun": -99}, true)
	if asked[1].ends_with("told"):
		tale["beat"] = ""
		GameState.mark_seen(Tales.KEY + id + ":begun")
		GameState.mark_seen(Tales.KEY + id)
		var lifts: Dictionary = Tales.by_id(id).get("trade", {})
		if not lifts.is_empty():
			Trades.lift(lifts["id"], int(lifts["step"]), GameState.hero)


func every_second(world: World) -> void:
	_on(world)
	var fresh := Tales.offered(GameState)
	if fresh == "" or GameState.has_seen(SAID):
		return
	var teller := Npcs.by_id(Tales.by_id(fresh)["who"], GameState.settlement.settlers)
	if teller.get("mapId", "") == world.map.id:
		GameState.mark_seen(SAID)
		world.messages.log_here(Text.t("%s has something to tell you. It isn't an errand.") % teller["name"])


func stepped(world: World) -> void:
	_on(world)


## What is due and needs no key: the place reached, the mornings gone by, a scene.
func _on(world: World) -> void:
	for tale: Dictionary in Tales.all():
		var now := Tales.due(tale["id"], GameState)
		if now.is_empty() or now.has("at") and not _there(world, now):
			continue
		match String(now["do"]):
			"wait":
				Tales.go_on(tale["id"], GameState)
			"reach":
				_done(world, tale["id"], now)
			"scene":
				if not world.foes.in_fight():
					world.stage.play_story(now["scene"], func() -> void:
						if Tales.at(tale["id"], now["id"], GameState):
							Tales.go_on(tale["id"], GameState))


## The hero is at the beat's place, on their feet.
static func _there(world: World, beat: Dictionary) -> bool:
	var off := (world.player_cell - Tales.cell(beat)).abs()
	return world.map.id == beat["at"]["mapId"] and not world.player.aloft and maxi(off.x, off.y) <= int(beat["at"].get("within", 1))


static func _done(world: World, id: String, beat: Dictionary) -> void:
	for line: String in beat.get("lines", []):
		world.messages.flash(line)
	Tales.go_on(id, GameState)


func prompt_at(world: World, cell: Vector2i) -> Variant:
	var id := Tales.looked_at(world.map.id, cell, GameState)
	return null if id == "" else world.interaction.things.as_drawn(Tales.cell(Tales.beat(id, GameState)))


func interact(world: World, cell: Vector2i) -> bool:
	var id := Tales.looked_at(world.map.id, cell, GameState)
	if id != "":
		var now := Tales.beat(id, GameState)
		if now.has("says"):
			world.player.drawing.reach()
			world.fx.say(now["says"], world.player.position + Player.OVER)
		_done(world, id, now)
		# A scene of what is there begins at once.
		_on(world)
	return id != ""


# --- The report's fields, by name ---------------------------------------------

## The tale offered, and how each one begun stands.
func field_tale(report: HarnessReport) -> String:
	var said: PackedStringArray = []
	for tale: Dictionary in Tales.all():
		var id: String = tale["id"]
		if Tales.told(id, GameState):
			said.append(id + ":told")
		elif Tales.begun(id, GameState):
			said.append("%s:%s %s" % [id, Tales.beat(id, GameState)["id"], "due" if not Tales.due(id, GameState).is_empty() else "waits"])
		elif Tales.offered(GameState, tale["who"]) == id:
			said.append(id + ":offered")
	return "; ".join(said)

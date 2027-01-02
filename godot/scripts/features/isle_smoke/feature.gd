extends Feature
## areas: travel
## The glass island, off the coast (Offing's `smoke`): its place (SmokeLayer), what moves
## there (SmokingIsle), E at the mountain's mouth (GlassBenchScreen) and at the stone one reads
## to her from, and the hero's glass hung about the world (HungGlass).

const WORDS := "isle_smoke"


func layers() -> Dictionary[String, MapLayer]:
	return {"isle_smoke": SmokeLayer.new()}


func every_second(world: World) -> void:
	HungGlass.keep(world)


## What E meets on `cell`: "mouth", "stone" or "".
static func _faced(world: World, cell: Vector2i) -> String:
	if world.map.id != Offing.MAP or world.player.aloft:
		return ""
	var here := cell - SmokeLayer.at(Vector2i.ZERO)
	# The arch is three cells wide, the bench two.
	if (here.y == SmokeLayer.MOUTH.y and absi(here.x - SmokeLayer.MOUTH.x) < 2) or here in [Vector2i(20, 14), Vector2i(21, 14)]:
		return "mouth"
	return "stone" if here == SmokeLayer.STONE else ""


func prompt_at(world: World, cell: Vector2i) -> Variant:
	if _faced(world, cell) == "":
		return null
	return Rect2(Vector2(cell * MapView.TILE) - Vector2(0, 14), Vector2(16, 28))


func interact(world: World, cell: Vector2i) -> bool:
	match _faced(world, cell):
		"mouth":
			world.add_child(GlassBenchScreen.before(world))
		"stone":
			_read(world)
		_:
			return false
	return true


## Three things to read her, and what she would hear today told by how she grumbles. The
## right one and she is content till morning; after dark, she shows it.
func _read(world: World) -> void:
	var isle := SmokingIsle.of(world)
	if isle == null or isle.sparks >= 0.0:
		return
	var said := Text.doc(WORDS)
	var reads: Array = said["reads"]
	var likes := Glass.likes(SmokingIsle.day(), reads.size())
	var box := preload("res://scripts/dialogue_box.gd").new()
	box.npc = {"id": "smoke_stone", "name": Offing.name_of("smoke"), "lines": [said["hints"][likes] + "\n" + said["ask"]]}
	box.choices = reads.map(func(read: Dictionary) -> String: return read["label"])
	box.on_choice = func(index: int) -> void:
		var right := index == likes
		if right:
			GameState.settlement.glass["read"] = SmokingIsle.day()
			GameState.mark_dirty()
		world.messages.flash(reads[index]["right" if right else "wrong"])
		if right and DayNight.is_night(GameState.world.steps):
			isle.erupt()
		elif right and not GameState.has_seen("smoke:sparks"):
			world.messages.log_here(said["after_dark"])
	world.add_child(box)


# --- The harness ----------------------------------------------------------------

## `--blown have:mast`: a piece hung there already (have:tree, have:hat...), of the grain
## after it (have:mast:4).
func before_first_map(flags: HarnessFlags) -> void:
	for leg in flags.list("--blown"):
		if leg.begins_with("have:"):
			var place := leg.get_slice(":", 1)
			var row := {"c": leg.length() % 6, "r": 19, "l": 34, "d": 20, "b": 3}
			if leg.count(":") > 1:
				row["c"] = int(leg.get_slice(":", 2))
			if place == "hat":
				row = {"c": 5, "r": 30, "l": 36, "d": 0, "b": 2, "hat": 1}
			if place == "tree":
				row = {"c": 0, "r": 15, "l": 44, "d": 40, "b": 18}
			Glass.put(GameState.settlement.glass, row, "tree" if place == "hat" else place, 0)


## `--blown start,gather:0.8,grain:2,turn:4,breath+turn:2,down:3,up:1,cold,place:0`: those
## hands at the bench, so many seconds each; `read` the right thing at the stone;
## `sparks:5`, so long into them.
func step_blown(h: Harness) -> void:
	var bench: GlassBenchScreen = null
	for leg in h.flags.list("--blown"):
		var what := leg.get_slice(":", 0)
		var much := float(leg.get_slice(":", 1)) if ":" in leg else 1.0
		match what:
			"have":
				pass
			"start":
				bench = GlassBenchScreen.before(h.world)
				bench.hands = {"turn": 0.0}
				h.world.add_child(bench)
				await _held(h, 0.4)
			"gather":
				bench.hands = {"interact": true}
				await _held(h, much)
				bench.hands = {"interact": false, "turn": 0.0}
				await _held(h, 0.2)
			"grain":
				bench.pick(int(much))
			"cold":
				bench.hands = {"interact": false, "turn": 1.0}
				while bench.phase != GlassBenchScreen.COLD:
					await h.get_tree().process_frame
				await _held(h, 0.8)
			"place":
				bench.hang_up()
				await _held(h, 0.3)
			"read":
				_read(h.world)
			"sparks":
				SmokingIsle.of(h.world).erupt()
				await _held(h, much)
			_:
				bench.hands = {"interact": "breath" in what, "turn": 1.0 if "turn" in what else 0.0, "move_down": "down" in what, "move_up": "up" in what}
				await _held(h, much)


func _held(h: Harness, seconds: float) -> void:
	await h.get_tree().create_timer(seconds).timeout


## What the hero made: how many, where they hang, what the last kept on the tree is, and
## what she does: 2 at mast,door tree crooked rings.
func field_blown(report: HarnessReport) -> String:
	var shelf := GameState.settlement.glass
	if report.world.map.id != Offing.MAP and shelf.is_empty():
		return ""
	var kept: Array = shelf.get("kept", [])
	var isle := SmokingIsle.of(report.world)
	return "%d at %s tree %s %s" % [Glass.made(shelf), ",".join(shelf.get("at", {}).keys()) if shelf.has("at") else "-",
			Glass.kind(kept[-1]) if not kept.is_empty() else "-", "sparks" if isle != null and isle.sparks >= 0.0 else "rings" if SmokingIsle.content() else "coughs"]

extends Feature
## areas: travel
## The courier's boat (Boat) and the sea it sails (Offing), plugged in: she is brought
## to where she lies, E beside her gets in, and the harness's `--boat` and boat=.

const WAYS := {
	"l": Vector2(-1, 0), "r": Vector2(1, 0), "u": Vector2(0, -1), "d": Vector2(0, 1),
	"dl": Vector2(-1, 1), "dr": Vector2(1, 1), "ul": Vector2(-1, -1), "ur": Vector2(1, -1), "rest": Vector2.ZERO,
}


func every_second(world: World) -> void:
	Boat.keep(world)
	if is_instance_valid(Boat.here):
		Boat.here.dress()


func layers() -> Dictionary[String, MapLayer]:
	return {"haze": HazeLayer.new()}


func prompt_at(world: World, cell: Vector2i) -> Variant:
	return Boat.here.figure() if _gets_in(world, cell) else null


## Hers to take out now; with somebody waiting for a lesson, a word with them first
## (features/tale_boat). What the hero has turned to goes before her, moored as she may be
## anywhere: whoever stands there (Mute Bastien, by his jetty), and what an isle has there
## (the ground that itches, a crate a puffin may be in), and a line cast from the jetty's
## end, but when that is where one was sent to sit in her.
static func _gets_in(world: World, cell: Vector2i) -> bool:
	return is_instance_valid(Boat.here) and Boat.here.in_reach() and TaleBoat.boards(GameState) \
			and not Tales.at(TaleBoat.ID, "lesson", GameState) and world.folk.beside().get("cell") != cell \
			and (not world.interaction.fishing_here() or Tales.at(TaleBoat.ID, "sit", GameState)) \
			and not Features.all().any(func(isle: Feature) -> bool: return isle.folder.get_file().begins_with("isle_") \
				and isle.prompt_at(world, cell) != null and isle.prompt_at(world, Things.NOWHERE) == null)


func interact(world: World, cell: Vector2i) -> bool:
	if not _gets_in(world, cell):
		return false
	Boat.here.board()
	return true


# --- The harness ----------------------------------------------------------------

## `--boat`: the hero has her, her story told; unless `--tale boat` stands them in it.
func before_first_map(flags: HarnessFlags) -> void:
	if not flags.has("--boat") or flags.value("--tale").begins_with(TaleBoat.ID):
		return
	GameState.progression.hunted.append("tidecaller")
	GameState.mark_seen(Tales.KEY + TaleBoat.ID)


## `--boat at:86,4`: aboard her there, on the hero's map; `sail:r,r,d`: those keys, a
## second each (`dr:3` for three, `l:x70` till she is past that column and `d:y9` that row,
## `full` before one lets the sail out, `rest` lets go); `dolphins`: they come to race her;
## `land`: ashore by E. One after the other: `at:86,4,sail:d:3,land`.
func step_boat(h: Harness) -> void:
	var world := h.world
	var said := h.flags.list("--boat")
	var i := 0
	while i < said.size():
		var leg := said[i].trim_prefix("sail:")
		i += 1
		if leg.begins_with("at:"):
			await _aboard(h, Vector2i(int(leg.trim_prefix("at:")), int(said[i])))
			i += 1
			continue
		if not Boat.under_way():
			await _aboard(h, Offing.NOWHERE)
		if leg == "full":
			Boat.here.full_asked = true
		elif leg == "dolphins":
			Boat.here.dolphins.come()
		elif leg == "land":
			world.player.scripted_dir = Vector2.ZERO
			Boat.here.land()
			await _till(h, func() -> bool: return Boat.here.phase == Boat.MOORED)
		else:
			var to: Vector2 = WAYS[leg.get_slice(":", 0)]
			var till := leg.get_slice(":", 1) if ":" in leg else "1"
			world.player.scripted_dir = to.normalized()
			if till[0] in ["x", "y"]:
				var side := 0 if till[0] == "x" else 1
				await _till(h, func() -> bool: return (Packs.cell_of(Boat.here.position)[side] - int(till.substr(1))) * to[side] >= 0.0)
				continue
			for _tick in int(60.0 * float(till)):
				await h.get_tree().physics_frame
	world.player.scripted_dir = Vector2.ZERO


func _aboard(h: Harness, cell: Vector2i) -> void:
	var world := h.world
	Boat.keep(world)
	if not is_instance_valid(Boat.here):
		var boat := Boat.new()
		boat.world = world
		boat.set_meta("map", world.map.id)
		boat.position = Packs.middle(cell)
		world.actors.add_child(boat)
	if cell != Offing.NOWHERE:
		Boat.here.lie(cell)
	Boat.here.reset_physics_interpolation()
	world.player.position = Boat.here.position
	Boat.here.board()
	await _till(h, func() -> bool: return Boat.here.phase == Boat.SAILS)


func _till(h: Harness, there: Callable) -> void:
	for _tick in 600:
		if there.call():
			return
		await h.get_tree().physics_frame


## Her sail: rolled under its yard, falling from it, or down.
func field_sail(_report: HarnessReport) -> String:
	if not is_instance_valid(Boat.here) or not TaleBoat.rigged(GameState):
		return ""
	return "rolled" if Boat.here.sail_down <= 0.0 else "down" if Boat.here.sail_down >= 1.0 else "falls"


## Where she is, what she does, the way she points (0 right, 4 down, of 16), her
## speed and what the wind gives her, and who races her: offing:86,12:sails:4:158:1.00.
func field_boat(report: HarnessReport) -> String:
	if not is_instance_valid(Boat.here):
		return ""
	var boat := Boat.here
	var cell := Packs.cell_of(boat.position)
	return "%s:%d,%d:%s:%d:%d:%.2f%s" % [report.world.map.id, cell.x, cell.y, ["moored", "boards", "sails", "lands", "drifts"][boat.phase], boat.way,
			roundi(boat.velocity.length()), Boat.pace(Vector2.from_angle(boat.heading)) / Boat.SPEED, ":dolphins" if boat.dolphins.here() else ""]

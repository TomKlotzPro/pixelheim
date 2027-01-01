extends Feature
## areas: travel save +overworld*
## Hortense's meadow (Drill says what it teaches, DrillLayer draws it): E on a
## thing of hers with an animal beside them puts it to that exercise (Exercise),
## and her word when it has had enough, or knows all the hero knows. In the harness
## `--drill` plays one through, well or badly; its flows are in
## tools/flows.d/drill.txt.

const OVER_CART := Vector2(0, -74)
## How near the animal is beside them, to be put to anything.
const BESIDE := 7.0 * MapView.TILE


func layers() -> Dictionary[String, MapLayer]:
	return {"drill": DrillLayer.new()}


func prompt_at(world: World, cell: Vector2i) -> Variant:
	var on := Exercise.of(world)
	if on != null:
		return on.cap()
	var what := DrillLayer.at(world.map.id, cell)
	return DrillLayer.box(what) if what != "" and _by(world) else null


func interact(world: World, cell: Vector2i) -> bool:
	if Exercise.of(world) != null:
		return true
	var what := DrillLayer.at(world.map.id, cell)
	if what == "" or not _by(world):
		return false
	var why := _refuses(world)
	if why == Drill.TIRED:
		_say(world, why)
		return true
	var on: Exercise = StrawMan.begin(world) if what == "straw_man" else StickThrow.begin(world)
	if why == "":
		on.whole = Drill.worth(Pets.level(GameState.settlement, world.pet.id), GameState.hero.level)
	on.ended.connect(_over.bind(world, why))
	on.press()
	return true


static func _by(world: World) -> bool:
	return world.pet != null and not world.pet.down() and not world.pet.grows() and world.pet.global_position.distance_to(world.player.global_position) < BESIDE


static func _refuses(world: World) -> String:
	return Drill.refuses(GameState.settlement, world.pet.id, GameState.hero.level, Gathering.day_of(GameState.world.steps))


## Done: her word, the first time it has nothing more to learn there today.
func _over(how: String, world: World, why: String) -> void:
	if how == "done" and (_refuses(world) != "" or why != ""):
		_say(world, _refuses(world))


func _say(world: World, why: String) -> void:
	world.fx.say(Tracks.words()["drill"][why], HouseArt.foot_of(DrillLayer.CART) + OVER_CART)


# --- The harness -----------------------------------------------------------------

## `--drill stick[:well|badly|far|aim|runs|catch|back]`, `--drill
## straw_man[:well|badly|strikes|ducks|flour]`: the exercise played through from
## where the hero stands, or held at a moment for a picture.
func step_drill(h: Harness) -> void:
	var asked := String(h.flags.value("--drill")).split(":")
	await h.get_tree().create_timer(0.6).timeout
	interact(h.world, DrillLayer.THINGS[asked[0]])
	var on := Exercise.of(h.world)
	if on == null:
		h.report.note("drill", "refused")
		return
	on.ended.connect(func(how: String) -> void: h.report.note("drill", "%s %s %d of %d" % [asked[0], how, on.clean, on.done]))
	h.report.note("drill", asked[0] + " on")
	while is_instance_valid(on) and not on.is_queued_for_deletion():
		if on.played(asked[1] if asked.size() > 1 else "well"):
			on.set_physics_process(false)
			return
		await h.get_tree().physics_frame


## How the exercise went, and what the animal has learnt and been put to today.
func field_drill(report: HarnessReport) -> String:
	var said := report.noted("drill")
	var world := report.world
	if said == "" or world.pet == null:
		return said
	var id := world.pet.id
	return "%s, xp %d, today %d" % [said, int(Pets.kept(GameState.settlement, id)["xp"]), Drill.done(GameState.settlement, id, Gathering.day_of(GameState.world.steps))]

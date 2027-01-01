extends Feature
## areas: travel save +overworld*
## Hortense's meadow (Drill says what it teaches, DrillLayer draws it): E on a
## thing of hers with an animal beside them puts it to that exercise (Exercise),
## and her word when it has had enough, and lies down, or knows all the hero
## knows. She says where it is at her shop (npcs.json's `hortense`). In the harness
## `--drill` plays one through, well or badly; its flows are in
## tools/flows.d/drill.txt.

## How long her words stay, to be read while something runs about.
const SAYS_S := 3.6
const UNDER_HUD := 90.0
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
		_had_enough(world)
		return true
	var on: Exercise
	match what:
		"stick": on = StickThrow.begin(world)
		"straw_man": on = StrawMan.begin(world)
		"rope": on = RopePull.begin(world)
	if why == "":
		on.whole = Drill.worth(Pets.level(GameState.settlement, world.pet.id), GameState.hero.level)
	on.ended.connect(_over.bind(world, why))
	on.press()
	# How it is done, the first time.
	if not GameState.has_seen(Npcs.said_id("drill_" + what)):
		GameState.mark_seen(Npcs.said_id("drill_" + what))
		_say(world, what)
	return true


static func _by(world: World) -> bool:
	return world.pet != null and not world.pet.down() and not world.pet.grows() and world.pet.global_position.distance_to(world.player.global_position) < BESIDE


static func _refuses(world: World) -> String:
	return Drill.refuses(GameState.settlement, world.pet.id, GameState.hero.level, Gathering.day_of(GameState.world.steps))


## Done: whether it has had enough, or has just learnt the last of it there.
func _over(how: String, world: World, why: String) -> void:
	var now := _refuses(world)
	if how == "done" and now == Drill.TIRED:
		_had_enough(world)
	elif how == "done" and now != why:
		_say(world, now)


## Down where it is, till the hero walks on.
func _had_enough(world: World) -> void:
	world.pet.to_bed(Vector2i((world.pet.global_position / MapView.TILE).floor()))
	_say(world, Drill.TIRED)


## Over her head, or the hero's when she is away or up under the HUD.
func _say(world: World, what: String) -> void:
	var at := world.player.global_position + Vector2(0, -34)
	for who: Npc in world.get_tree().get_nodes_in_group("npcs"):
		var head := Vector2(who.figure().get_center().x, who.figure().position.y - 6.0) if who.data["id"] == "meadow_hortense" and not who.away else Vector2.ZERO
		if head != Vector2.ZERO and (world.get_viewport().get_canvas_transform() * head).y > UNDER_HUD:
			at = head
	var said := world.fx.over(Tracks.words()["drill"][what], at)
	var gone := said.create_tween()
	gone.tween_interval(SAYS_S)
	gone.tween_property(said, "modulate:a", 0.0, 0.3)
	gone.tween_callback(said.queue_free)


# --- The harness -----------------------------------------------------------------

## `--drill stick[:well|badly|far|aim|runs|catch|back]`, `--drill
## straw_man[:well|badly|strikes|ducks|flour]`, `--drill
## rope[:well|badly|leans|hauls|sits]`: the exercise played through from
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

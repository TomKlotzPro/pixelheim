extends Feature
## areas: town rooms story +town_house*
## The dragon's egg in the world (Brood has its rules): the basket by the great
## hearth (Basket), what one finds looking at it, and its last morning
## (Hatching). It is brought on the town's tour (EggScene, Stage.play_reveals).
## Its flows are in tools/flows.d/brood.txt.


func flags_after() -> String:
	return "crowning"


func before_first_map(flags: HarnessFlags) -> void:
	if flags.has("--egg"):
		GameState.settlement.pets["egg"] = int(flags.value("--egg"))


func layers() -> Dictionary[String, MapLayer]:
	return {"brood": Basket.new()}


## It hatches as the hero is up and about, not in a talk nor in their bed.
func every_second(world: World) -> void:
	if world.map.id != RoomArt.HOME or Screen.holds() > 0:
		return
	Basket.keep(world.view)
	if Brood.ripe(GameState.settlement):
		Hatching.begin(world)


func prompt_at(world: World, cell: Vector2i) -> Variant:
	var stands := Basket.of(world.view) if cell == Basket.CELL and world.map.id == RoomArt.HOME else null
	if stands == null:
		return null
	var piece: String = stands.get_meta("piece")
	return Rect2(Basket.foot() - WorldArt.foot("things", piece), WorldArt.size("things", piece))


func interact(world: World, cell: Vector2i) -> bool:
	if prompt_at(world, cell) == null:
		return false
	world.messages.flash(Brood.looked_at(GameState.settlement, Gathering.day_of(GameState.world.steps)))
	return true


## A crowned hero of an older save comes out of their castle.
func step_brought(h: Harness) -> void:
	h.world.stage.note_egg()
	h.world.stage.play_reveals()
	await h.get_tree().create_timer(1.6).timeout


# --- The report's fields, by name ---------------------------------------------

## The nights slept by it or the name it got, and what is in the basket.
func field_egg(report: HarnessReport) -> String:
	var town := GameState.settlement
	if Brood.piece(town) == "":
		return ""
	var stands := Basket.of(report.world.view)
	return "%s; basket %s" % [
		"%d nights" % Brood.nights(town) if Brood.sits(town) else "called %s" % Pets.kept(town, Brood.KIND)["name"],
		"elsewhere" if stands == null else String(stands.get_meta("piece"))]

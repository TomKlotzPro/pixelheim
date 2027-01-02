class_name CourierPostFeature
extends Feature
## areas: story town +town-age*
## The courier's own post (CourierPost), the morning after the endings: the sack at
## their door (CourierSack), the Next line that says so while they are in the village,
## and E on it, which empties it on their table (CourierPostScreen). `--sack` and the
## report's sack=, its flows in tools/flows.d/courier_post.txt.


func flags_after() -> String:
	return "--collar"


## `--sack home:march:off`: the story over since yesterday, with that answer to Morvax,
## that way and that end of the collar.
func before_first_map(flags: HarnessFlags) -> void:
	var said := flags.value("--sack").split(":")
	if said[0] == "":
		return
	for id: String in [Bells.dawn_id(), Bells.collar_id(), "ending_" + said[0]] + (Array(said.slice(1)).map(func(part: String) -> String: return (Finale.WAY if part in Finale.WAYS else "collar:") + part)):
		GameState.mark_seen(id)
	GameState.mark_seen(CourierPost.SENT + str(Gathering.day_of(GameState.world.steps) - 1))


func layers() -> Dictionary[String, MapLayer]:
	return {"courier_sack": CourierSack.new()}


## A harness run is sent none it didn't ask for.
func every_second(world: World) -> void:
	if not world.harness:
		CourierPost.send(GameState)
	CourierSack.lay(world.view)


func lead(world: World) -> Dictionary:
	if not CourierPost.waits(GameState) or Catalog.place_name(world.map.id) != Catalog.place_name("town"):
		return {}
	return Bearing.at_place(CourierPost.data()["title"], CourierPost.data()["lead"], "town", CourierSack.mat())


static func _by(world: World, cell: Vector2i) -> bool:
	return world.map.id == "town" and CourierPost.waits(GameState) and CourierSack.mat() in [cell, world.player_cell]


func prompt_at(world: World, cell: Vector2i) -> Variant:
	return Rect2(MapView.center(CourierSack.mat()) + CourierSack.ASIDE - Vector2(13, 27), Vector2(26, 28)) if _by(world, cell) else null


func interact(world: World, cell: Vector2i) -> bool:
	if not _by(world, cell):
		return false
	var table := CourierPostScreen.new()
	table.world = world
	table.cards = CourierPost.empty(GameState)
	GameState.save_now()
	CourierSack.lay(world.view)
	world.add_child(table)
	return true


# --- The report's fields, by name ---------------------------------------------

func field_sack(report: HarnessReport) -> String:
	for screen in report.world.get_children():
		if screen is CourierPostScreen:
			return "card %d/%d %s" % [screen.laid.size(), screen.cards.size(), screen.laid[-1].card["id"]]
	var kept := CourierPost.kept(GameState.progression)
	return "waits" if CourierPost.waits(GameState) else "read %d" % kept.size() if not kept.is_empty() else ""

extends Feature
## areas: trade screen
## Sewing (Trades), taught by Mira: one's own cloak (Tailoring), worn from then on.

## Her cutting table, and the stand beside it, in her house (homes_lane.json).
const ROOM := "town_bees"
const TABLE := Rect2i(13, 7, 3, 1)
const STAND := Rect2i(17, 7, 1, 1)
## Bram leans on his; Pip's is cut from the hero's own cloth, whichever that is.
const WORN := {"bram": ["tale:sewing_1", "bram_mended"], "child": ["tale:sewing_2", "child_cape"]}


func flags_after() -> String:
	return "--bench"


func prompt_at(world: World, cell: Vector2i) -> Variant:
	if world.map.id != ROOM:
		return null
	for place: Rect2i in [TABLE, STAND]:
		if place.has_point(cell):
			return Rect2(Vector2(place.position * MapView.TILE) - Vector2(0, 10), Vector2(place.size * MapView.TILE) + Vector2(0, 10))
	return null


func interact(world: World, cell: Vector2i) -> bool:
	if prompt_at(world, cell) == null:
		return false
	if TABLE.has_point(cell):
		world.screens.open_bench(["sewing"])
	elif not Tales.told("sewing_1", GameState):
		world.messages.flash(Text.doc("tailoring")["stand"])
	else:
		_try_on(world, Tailoring.has_cloak(GameState))
	return true


## At the stand: one's own cloak, cut and sewn the first time, another colour whenever one likes.
func _try_on(world: World, sewn: bool) -> SewingScreen:
	var screen := SewingScreen.new()
	screen.entry = {"itemId": Tailoring.OWN, "needs": {}}
	screen.only_fitted = sewn
	screen.on_done = func(_grade: int) -> void:
		# What they wear shows at once, and on whoever wears the same.
		world.player.drawing.dress()
	world.add_child(screen)
	return screen


func placed(folk: Array, _map_id: String) -> Array:
	return folk.map(func(npc: Dictionary) -> Dictionary:
		var wears: Array = WORN.get(npc.get("sprite", ""), [])
		if wears.is_empty() or not GameState.has_seen(wears[0]) or npc["sprite"] == "child" and npc.get("id", "") != "kid_pip":
			return npc
		return npc.merged({"sprite": Realm.clothed(wears[1], FigureArt.table("folk/folk.json"), GameState.settlement)}, true))


func step_own_cloak(h: Harness) -> void:
	var said := h.flags.value("--own-cloak").split(":")
	_try_on(h.world, said[0] == "fit").bot = said.size() > 1
	await h.get_tree().create_timer(0.3).timeout


func before_first_map(flags: HarnessFlags) -> void:
	if flags.has("--cloak"):
		var asked := flags.value("--cloak").split(",")
		GameState.hero.look.merge({"cloth": asked[0]}, true)
		if asked.size() > 1:
			GameState.hero.look.merge({"hem": asked[1], "emblem": asked[2]}, true)


## The cloak they wear, "none" till it's sewn.
func field_cloak(report: HarnessReport) -> String:
	if report.world.map == null:
		return ""
	return " ".join(Tailoring.cloak(GameState).values()) if Tailoring.has_cloak(GameState) else "none"

extends Feature
## areas: trade town
## What each place lacks (Wants): chalked on a slate by its counter, known for good to
## whoever has come near enough to see it, and listed among who needs the hero. The
## counter itself prices it (Trade, SellTab), the talk lets it slip (WorldTalks), the
## map keeps it by the place's name (MapNames).

## How near (cells) a slate is read from, across and down the screen.
const READ := Vector2i(8, 5)
## The most of them in the list of who needs the hero: the best paid.
const MOST := 3


func flags_after() -> String:
	return "--hand"


func layers() -> Dictionary[String, MapLayer]:
	return {"wants": Slates.new()}


func every_second(world: World) -> void:
	for slate: Slate in world.get_tree().get_nodes_in_group(Slates.GROUP):
		slate.look()
		var off := (Slates.cell_of(slate.place["slate"]) - world.player_cell).abs()
		if off.x > READ.x or off.y > READ.y:
			continue
		for row in Wants.lacks(slate.place["id"], GameState):
			if not Wants.is_heard(slate.place["id"], row["itemId"], GameState):
				Wants.hear(slate.place["id"], row["itemId"], GameState)
				world.hud.hint("slate")


func needs(state: Node) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for place: Dictionary in Wants.places():
		var rows := Wants.known(place["id"], state).filter(func(row: Dictionary) -> bool: return Wants.left(place["id"], row["itemId"], state) > 0)
		if rows.is_empty() or not Post.reachable(place["keeper"], state.progression, state.settlement, state.world.discovered):
			continue
		var names := rows.map(func(row: Dictionary) -> String: return Catalog.item_name(row["itemId"]))
		out.append({
			"id": "want:" + place["id"], "kind": "want", "who": place["keeper"], "says": Text.t("Bring %s what it lacks: %s") % [Text.mid(Catalog.place_name(place["of"])), ", ".join(names)],
			"pays": rows.reduce(func(sum: int, row: Dictionary) -> int: return sum + Wants.pays(row["itemId"]) * Wants.left(place["id"], row["itemId"], state), 0),
			"worth": Needs.worth("want"), "taken": rows.any(func(row: Dictionary) -> bool: return Catalog.held(state.pack.items, row["itemId"]) > 0),
		})
	out.sort_custom(func(one: Dictionary, other: Dictionary) -> bool: return one["pays"] > other["pays"])
	return out.slice(0, MOST)


# ---- E on the slate, and on the honey --------------------------------------------------

func prompt_at(world: World, cell: Vector2i) -> Variant:
	for place: Dictionary in Wants.places():
		if place["slate"]["mapId"] != world.map.id or GameState.progression.prologue != Prologue.DONE:
			continue
		if cell == Slates.cell_of(place["slate"]):
			return Rect2(Vector2(cell.x, cell.y - 1) * MapView.TILE, Vector2(1, 2) * MapView.TILE)
		if _on_stand(place, cell):
			return Rect2(Vector2(Slates.cell_of(place["stand"]) - Vector2i(0, 1)) * MapView.TILE, Vector2(2, 2) * MapView.TILE)
	return null


func interact(world: World, cell: Vector2i) -> bool:
	if prompt_at(world, cell) == null:
		return false
	for place: Dictionary in Wants.places():
		if place["slate"]["mapId"] != world.map.id:
			continue
		if _on_stand(place, cell):
			world.interaction.talks._open_stall(place["counter"])
			return true
		# Read out, for whoever can't tell a chalked fish from a chalked lemon.
		var rows := Wants.lacks(place["id"], GameState)
		for row in rows:
			Wants.hear(place["id"], row["itemId"], GameState)
		world.messages.flash(Text.t("Chalked up: %s and %s.") % rows.map(func(row: Dictionary) -> String: return Text.mid(Catalog.item_name(row["itemId"]))))
		return true
	return false


static func _on_stand(place: Dictionary, cell: Vector2i) -> bool:
	return place.has("stand") and cell - Slates.cell_of(place["stand"]) in [Vector2i.ZERO, Vector2i.RIGHT]


# --- The harness ------------------------------------------------------------------------

## `--wants all`: heard of everywhere; `--wants saltmere`: that place alone.
## `--goods trade_cheese:2`: in the pack.
func before_first_map(flags: HarnessFlags) -> void:
	for place: Dictionary in Wants.places():
		if flags.value("--wants") in ["all", place["id"]]:
			for row in Wants.lacks(place["id"], GameState):
				Wants.hear(place["id"], row["itemId"], GameState)
	for said: String in flags.list("--goods"):
		GameState.pack.add_item(said.get_slice(":", 0), int(said.get_slice(":", 1)))


func field_wants(report: HarnessReport) -> String:
	var out: PackedStringArray = []
	for place: Dictionary in Wants.places():
		for row in Wants.known(place["id"], GameState):
			out.append("%s.%s.%d" % [place["id"], row["itemId"], Wants.left(place["id"], row["itemId"], GameState)])
	return ",".join(out)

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
				# Not in Odo's room: the line would lie under the arrow to his door.
				if not RoomArt.is_room(world.map.id):
					world.hud.hint("slate")


func needs(state: Node) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for place: Dictionary in Wants.places():
		var rows := Wants.known(place["id"], state).filter(func(row: Dictionary) -> bool: return Wants.left(place["id"], row["itemId"], state) > 0)
		if rows.is_empty() or not Post.reachable(place["keeper"], state.progression, state.settlement, state.world.discovered):
			continue
		# One line a place: what the hero carries of it already, else the first.
		var carried := rows.filter(func(row: Dictionary) -> bool: return Catalog.held(state.pack.items, row["itemId"]) > 0)
		var row: Dictionary = (carried + rows)[0]
		var item_id: String = row["itemId"]
		var asks: bool = Post.reachable(row["who"], state.progression, state.settlement, state.world.discovered)
		var says := Text.t("Bring %s to %s") % [Catalog.item_name(item_id), Text.mid(Catalog.place_name(place["of"]))]
		out.append({
			"id": "want:" + place["id"], "kind": "want", "who": row["who"] if asks else place["keeper"],
			"says": says, "way": _way.bind(says, place, item_id, state),
			"pays": Wants.pays(item_id) * Wants.left(place["id"], item_id, state), "worth": Needs.worth("want"), "taken": not carried.is_empty(),
		})
	out.sort_custom(func(one: Dictionary, other: Dictionary) -> bool: return one["pays"] > other["pays"])
	return out.slice(0, MOST)


## To whoever makes `item_id` or where it is found; with some in the pack, to the
## counter that is short of it, whoever asked.
func _way(says: String, place: Dictionary, item_id: String, state: Node) -> Dictionary:
	if Catalog.held(state.pack.items, item_id) > 0:
		return Bearing.at_person(says, says, place["keeper"], state.progression, state.settlement)
	for maker: Dictionary in Wants.places():
		if item_id in Wants.makes(maker["counter"], state):
			var keeper := String(Npcs.by_id(maker["keeper"], state.settlement.settlers)["name"])
			var step := Text.t("%s: %s has some") % [Catalog.item_name(item_id), Text.mid(keeper)]
			if maker.has("stand"):
				return Bearing.at_place(says, step, maker["of"], Slates.cell_of(maker["stand"]))
			return Bearing.at_person(says, step, maker["keeper"], state.progression, state.settlement)
	return Bearing.at_goods(says, says, item_id, 1, state.progression, state.settlement, state.pack.items)


# ---- E on the slate, and on the honey --------------------------------------------------

func prompt_at(world: World, cell: Vector2i) -> Variant:
	for place: Dictionary in Slates.here(world.map.id) if GameState.progression.prologue == Prologue.DONE else []:
		if cell == Slates.cell_of(place["slate"]):
			return Rect2(Vector2(cell.x, cell.y - 1) * MapView.TILE, Vector2(1, 2) * MapView.TILE)
		if _on_stand(place, cell):
			return Rect2(Vector2(Slates.cell_of(place["stand"]) - Vector2i(0, 1)) * MapView.TILE, Vector2(2, 2) * MapView.TILE)
	return null


func interact(world: World, cell: Vector2i) -> bool:
	if prompt_at(world, cell) == null:
		return false
	for place: Dictionary in Slates.here(world.map.id):
		if _on_stand(place, cell):
			world.interaction.talks.open_stall(place["counter"])
			return true
		# Read out, for whoever can't tell a chalked fish from a chalked lemon.
		var names := []
		for row in Wants.lacks(place["id"], GameState):
			Wants.hear(place["id"], row["itemId"], GameState)
			if Wants.left(place["id"], row["itemId"], GameState) > 0:
				names.append(Catalog.item_name(row["itemId"]))
		world.messages.flash([Text.t("All rubbed out until morning."), Text.t("Chalked up: %s."), Text.t("Chalked up: %s and %s.")][names.size()] % names)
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

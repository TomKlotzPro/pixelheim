extends Feature
## areas: trade gathering travel
## The great fish (Angling) in the world: each goes round in its water at its hour (GreatSign), and E
## there, facing it, puts a line out for it (LineScreen), for whoever has Pike's rod; the small fry stay
## features/fishing's. Old Pike's three pieces are its tales (tale_fishing_1..3.json): Pip stands by for
## the first and is there every morning after it, and behind the last one a hook hangs on his stand.

const PIP := "kid_pip"
## Where Pip comes to look, by the river under the bridge; and the nail in the edge of Pike's stand (wants.json),
## a hair before its foot (px), and so high over it.
const BANK := Vector2i(66, 23)
const NAIL := Vector2(413, 433)
const HIGH := 10.0
const HOOK := "great_hook"


func flags_after() -> String:
	return "--hand"


func every_second(world: World) -> void:
	GreatSign.keep(world)
	_hang(world)
	for sign_of in GreatSign.here(world):
		var seen: String = Angling.SEEN + sign_of.row["id"]
		if not GameState.has_seen(seen) and sign_of.position.distance_to(world.player.position) < GreatSign.SEES * MapView.TILE and Screen.holds() == 0:
			GameState.mark_seen(seen)
			world.messages.flash(sign_of.row["sign"])


## Pike's hook, once it is out.
static func _hang(world: World) -> void:
	if world.map.id != "mirefen" or not Tales.told("fishing_3", GameState) or world.view.actors.has_node(HOOK):
		return
	var hook := WorldArt.sprite(LineScreen.ART, "hook")
	hook.name = HOOK
	hook.position = NAIL
	hook.offset.y -= HIGH
	hook.add_to_group("decor")
	world.view.actors.add_child(hook)


## Pip by the water for the first piece till he's told, and in the mornings ever after, with a crust.
func placed(folk: Array, map_id: String) -> Array:
	var now: String = Tales.beat("fishing_1", GameState).get("id", "")
	var mornings := Tales.told("fishing_1", GameState) and not Tales.wanted(GameState).has(PIP)
	if map_id != "town" or not (now == "tell" or (now == Angling.BEAT or mornings) and Angling.is_about(Angling.by_id("button"), GameState)):
		return folk
	return folk.map(func(who: Dictionary) -> Dictionary: return who if who["id"] != PIP else who.merged({"x": BANK.x, "y": BANK.y, "wander": false, "evening": {}}, true))


func prompt_at(world: World, cell: Vector2i) -> Variant:
	if cell == Things.NOWHERE or not Angling.taught(GameState):
		return null
	var sign_of := GreatSign.in_reach(world, cell)
	return sign_of.figure() if sign_of != null else null


func interact(world: World, cell: Vector2i) -> bool:
	if _brings(world):
		return true
	if not Angling.taught(GameState):
		return false
	var sign_of := GreatSign.in_reach(world, cell)
	if sign_of == null:
		return false
	LineScreen.play(world, sign_of.row["id"])
	return true


func out_at_sea(world: World) -> bool:
	return interact(world, world.player_cell)


func beside_boat(world: World) -> Rect2:
	var it: Variant = prompt_at(world, world.player_cell)
	return it if it != null else Rect2()


# --- Who would like one of the small fry ------------------------------------------

func needs(state: Node) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var row := Angling.order(state)
	if not row.is_empty():
		var says := Text.t("Bring %s to %s") % [Catalog.item_name(row["item"]), Text.mid(Npcs.by_id(row["who"], state.settlement.settlers)["name"])]
		out.append({"id": "fish:" + row["who"], "kind": "want", "who": row["who"], "says": says, "brief": row["says"], "way": _way.bind(says, row, state),
			"pays": Wants.pays(row["item"]), "worth": Needs.worth("want"), "taken": Catalog.held(state.pack.items, row["item"]) > 0, "trade": Angling.ID})
	return out


func _way(says: String, row: Dictionary, state: Node) -> Dictionary:
	if Catalog.held(state.pack.items, row["item"]) > 0:
		return Bearing.at_person(says, says, row["who"], state.progression, state.settlement)
	return Bearing.at_goods(says, says, row["item"], 1, state.progression, state.settlement, state.pack.items)


## E beside whoever asked, with it in the bag.
static func _brings(world: World) -> bool:
	var row := Angling.order(GameState)
	if row.is_empty() or Catalog.held(GameState.pack.items, row["item"]) == 0:
		return false
	var beside: Dictionary = world.folk.beside()
	if beside.is_empty() or beside["npc"]["id"] != row["who"]:
		return false
	var paid := Angling.bring(row, GameState)
	Sound.play("coin_gain")
	world.fx.float_text(Text.t("+%d gold") % paid, world.player.position + WorldFx.OVER_THING, UiStyle.GOLD)
	world.messages.flash(Text.t("%s: %s") % [beside["npc"]["name"], row["thanks"]])
	return true


# --- The harness ------------------------------------------------------------------

func before_first_map(_flags: HarnessFlags) -> void:
	LineScreen.went = ""


## `--great button:play`: that one, for the keys; `:bot`, played to its end by itself, `:bot:9` for its
## nine first seconds, `:bot:lost` with a hand that never gives; `:held`, held up at once.
func step_great(h: Harness) -> void:
	var said := h.flags.value("--great").split(":")
	var bait: Array = Angling.by_id(said[0])["fond"].slice(0, 1) + ["apple", "cheese_wheel", "old_boot", "fresh_fish", "dried_meat", "forest_herb"]
	for id: String in bait:
		GameState.pack.items[id] = maxi(3, int(GameState.pack.items.get(id, 0)))
	var how := said[1] if said.size() > 1 else "play"
	var till := said[2] if said.size() > 2 else ""
	var screen := LineScreen.play(h.world, said[0], how == "bot", Afternoons.MISSED if said[-1] == "lost" else Afternoons.SUPERB)
	if how == "held":
		await h.get_tree().create_timer(0.6).timeout
		screen.land()
		await h.get_tree().create_timer(float(till) if till != "" else 1.2).timeout
	if how != "bot":
		return
	var ends := GameClock.seconds() + (float(till) if till.is_valid_float() else 120.0)
	while is_instance_valid(screen) and GameClock.seconds() < ends:
		await h.get_tree().physics_frame


# --- The report's fields, by name ---------------------------------------------

func field_great(report: HarnessReport) -> String:
	var screen := LineScreen.playing(report.world)
	if screen != null:
		return screen.told()
	return " ".join(([LineScreen.went] + GreatSign.here(report.world).map(func(one: GreatSign) -> String: return "%s@%d,%d" % [one.row["id"], one.position.x / MapView.TILE, one.position.y / MapView.TILE])).filter(func(part: String) -> bool: return part != ""))

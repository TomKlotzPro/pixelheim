class_name HandOrders
extends RefCounted
## areas: trade quest town
## What people order of whoever knows herbs or the cauldron: by name, for a reason, one at
## a time for each trade, and paid well over the shop's price (`orders` in herbs.json and
## brewing.json). The next comes a few days after the last, to whoever has their first
## seal; nothing expires. The village's ledger keeps them (SettlementState.wants).

const GameStateScript := preload("res://scripts/state/game_state.gd")
const KEPT := {"foraging": "herbs", "alchemy": "brewing"}
## The ledger's keys, each followed by the trade: how many were brought, the day of the
## last, and which one was heard.
const BROUGHT := "order:"
const ON := "order_on:"
const HEARD := "order_heard:"
## Days from one to the next.
const REST := 2


## What is ordered of `trade` now: {who, itemId, count, pays, says, thanks}, {} for nothing.
static func now(trade: String, state: GameStateScript) -> Dictionary:
	var kept := state.settlement.wants
	if Trades.step(trade, state.hero) == Trades.UNTAUGHT or state.progression.prologue != Prologue.DONE:
		return {}
	if kept.has(ON + trade) and Gathering.day_of(state.world.steps) - int(kept[ON + trade]) < REST:
		return {}
	var rows: Array = Text.doc(KEPT[trade])["orders"]
	for i in rows.size():
		var row: Dictionary = rows[(int(kept.get(BROUGHT + trade, 0)) + i) % rows.size()]
		if Post.reachable(row["who"], state.progression, state.settlement, state.world.discovered):
			return row
	return {}


static func is_heard(trade: String, state: GameStateScript) -> bool:
	return int(state.settlement.wants.get(HEARD + trade, -1)) == int(state.settlement.wants.get(BROUGHT + trade, 0))


static func hear(trade: String, state: GameStateScript) -> void:
	state.settlement.wants[HEARD + trade] = int(state.settlement.wants.get(BROUGHT + trade, 0))
	state.mark_dirty()


static func is_had(row: Dictionary, state: GameStateScript) -> bool:
	return Catalog.held(state.pack.items, row["itemId"]) >= int(row["count"])


## Theirs: what they asked for goes out of the pack, the gold comes in and they say thank
## you. What was paid.
static func bring(trade: String, state: GameStateScript) -> int:
	var row := now(trade, state)
	if row.is_empty() or not is_had(row, state):
		return 0
	state.pack.spend(row["itemId"], int(row["count"]))
	var gold := state.pack.earn(int(row["pays"]))
	state.settlement.wants[BROUGHT + trade] = int(state.settlement.wants.get(BROUGHT + trade, 0)) + 1
	state.settlement.wants[ON + trade] = Gathering.day_of(state.world.steps)
	Thanks.give("want", state, 1, "%s:%s" % [row["who"], row["itemId"]])
	state.pack_changed()
	return gold


## Needs' form of it, for the trade's feature.
static func needs(trade: String, state: GameStateScript) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var row := now(trade, state)
	if not row.is_empty():
		var who: String = Npcs.by_id(row["who"], state.settlement.settlers)["name"]
		var what: String = Catalog.item_name(row["itemId"]) if int(row["count"]) == 1 else Text.count(int(row["count"]), Catalog.item_name(row["itemId"]))
		out.append({"id": "order:" + trade, "kind": "want", "who": row["who"], "says": Text.t("Bring %s to %s") % [what, Text.mid(who)], "pays": int(row["pays"]), "worth": Needs.worth("want"),
			"taken": is_heard(trade, state) or is_had(row, state), "trade": trade, "item": row["itemId"]})
	return out


# --- To their face ------------------------------------------------------------------

## E on whoever ordered something of `trade`, facing `cell`: why, the first time, and then
## what they say of it in their hands. False when they have nothing to do with it, when a
## tale or a quest of theirs goes first, or when what E faces is a thing some feature put there.
static func meets(world: World, trade: String, cell: Vector2i) -> bool:
	var beside: Dictionary = world.folk.beside()
	var row := now(trade, GameState) if not beside.is_empty() else {}
	if row.is_empty() or beside["npc"]["id"] != row["who"] or Tales.word(row["who"], GameState).get("kind", "") == "beat" or not GameState.questing.quest_to_hand_in(row["who"]).is_empty():
		return false
	var had := is_had(row, GameState)
	if is_heard(trade, GameState) and not had or Features.all().any(func(feature: Feature) -> bool: return feature.prompt_at(world, cell) != null):
		return false
	world.player.face(Vector2(beside["side"]))
	var box := DialogueBox.new()
	box.npc = (beside["npc"] as Dictionary).merged({"id": "order", "lines": [row["says"]] if not is_heard(trade, GameState) and not had else [row["thanks"]]}, true)
	if had:
		world.interaction.talks.paid(box, row["who"], bring(trade, GameState))
		Sound.play("gather")
		GameState.save_now()
	else:
		hear(trade, GameState)
	world.add_child(box)
	return true

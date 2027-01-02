class_name CraftTab
extends CounterTab
## areas: trade
## The hero's own work at this keeper's station: its trade's recipes, the
## smithy's at the forge and Vex's at the cauldron.


func offered() -> bool:
	return job() != ""


## The trade this station crafts, if any.
func job() -> String:
	for one: String in ["smithing", "alchemy"]:
		if GameState.trade.at_station(one) and Economy.station_shop(one) == counter.shop_id:
			return one
	return ""


## An open trade is worked at its bench, its hand on `recipe_id`: over the counter, which Esc comes
## back to on this tab. Whether it is. Vex's stall has its cauldron on it; in the brewery that stands
## behind her, and the bench has what is known.
func to_bench(recipe_id := "") -> bool:
	if not Trades.is_open(job()):
		return false
	var work: Screen
	if job() == "alchemy" and (GameState.world.map_id != "town_alchemist" or BenchScreen.hangs(["alchemy"]).is_empty()):
		var brew := BrewScreen.new()
		brew.on_done = func(_grade: int) -> void: pass
		work = brew
	else:
		var bench := BenchScreen.new()
		bench.trades = [job()]
		bench.first = recipe_id
		work = bench
	# What was made there, and what it took.
	work.tree_exited.connect(func() -> void:
		if counter.is_inside_tree():
			counter.refresh())
	counter.open_over(work)
	return true


func verb() -> String:
	return Text.t("craft it")


func look() -> Array[String]:
	if job() == "alchemy":
		return ["potions", "potion_hp"]
	return ["all", "keepsake_hammer"]


func in_gold() -> bool:
	return false


## This station's recipes, easiest first. A recipe can be made or not, where
## a price would stand (ShopScreen._fill_row).
func rows() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var at := job()
	var entries := Economy.recipes_in_order(GameState.progression.story_seen).filter(func(entry: Dictionary) -> bool: return entry["job"]["id"] == at)
	for entry: Dictionary in entries:
		var tag := Economy.twin_tag(entry, entries)
		out.append({
			"key": entry["id"], "recipe": entry,
			"label": Catalog.item_name(entry["itemId"]), "icon": entry["itemId"], "tag": tag,
			"note": "%s %d" % [Economy.job_name(at), entry["job"]["level"]] if tag == "" else "", "verb": verb(),
			"enabled": Economy.can_craft(entry, GameState.pack.items, GameState.hero.jobs),
			# What it still lacks, said when E is pressed on it.
			"why_of": func() -> String: return Economy.craft_refusal(entry, GameState.pack.items, GameState.hero.jobs),
			"action": _craft.bind(entry),
		})
	return out


## The recipe here that a quest taken still asks for, chosen as the counter
## opens; "" for none.
func wanted() -> String:
	for quest: Dictionary in Quests.all():
		var key := _asked_by(quest)
		if key != "":
			return key
	return ""


## Opens the counter here, on the bench if its makings are in the pack, while
## the keeper waits for a piece they asked for themselves: Hilda's « at my
## forge » sent one to the tab of that name, which makes nothing. The piece is
## chosen, unless the next E would make it there and then. Whether they wait.
func open_awaited() -> bool:
	for quest: Dictionary in Quests.all():
		var key := _asked_by(quest)
		if key != "" and Economy.shop_at(String(Npcs.by_id(quest["giver"], []).get("mapId", ""))) == counter.shop_id:
			counter.resting = Economy.can_craft(Economy.recipe(key), GameState.pack.items, GameState.hero.jobs) and not to_bench(key)
			return true
	return false


func _asked_by(quest: Dictionary) -> String:
	if BenchWall.waits(quest, GameState.progression):
		for row in rows():
			if row["recipe"]["itemId"] == quest["objective"]["itemId"]:
				return row["key"]
	return ""


## Where what is missing comes from, and the level the recipe takes.
func card(row: Dictionary, item: Dictionary, piece: Dictionary) -> Dictionary:
	var out := super(row, item, piece)
	out["line"] = InventoryScreen.stat_line(item, 0)
	var entry: Dictionary = row["recipe"]
	for need: String in entry["needs"]:
		if Catalog.held(GameState.pack.items, need) < int(entry["needs"][need]):
			var lead := Economy.where_to_find(need, GameState.town_tier(), GameState.trade.stock_stage())
			out["words"].append((lead if lead != "" else Catalog.item_name(need)) + ".")
	out["words"].append(Text.t("%s level %d") % [Economy.job_name(entry["job"]["id"]), entry["job"]["level"]] + ".")
	return out


func bench() -> String:
	return "shop/cauldron" if job() == "alchemy" else super()


## The recipe's makings, each with how many the pack holds.
func takes(row: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var needs: Dictionary = row["recipe"]["needs"]
	for need: String in needs:
		var have := Catalog.held(GameState.pack.items, need)
		out.append({"icon": need, "label": Catalog.item_name(need), "words": "%d/%d" % [have, needs[need]], "kind": "lack" if have < int(needs[need]) else ""})
	return out


## A craft, at its bench where it has one, unless it would take what a taken
## delivery needs: then it asks first, and the same craft again goes ahead.
func _craft(entry: Dictionary) -> void:
	if to_bench(entry["id"]):
		return
	var ask := GameState.questing.ask_before_dip("craft:" + String(entry["id"]), entry["needs"])
	if ask != "":
		counter.status.text = ask
		return
	var result := GameState.trade.craft(entry["id"])
	if not result["made"]:
		var why := Economy.craft_refusal(entry, GameState.pack.items, GameState.hero.jobs, GameState.trade.at_station(entry["job"]["id"]), Town.done_projects(GameState.settlement))
		counter.status.text = why if why != "" else "Not possible right now."
		return
	Sound.play("craft")
	counter.status.text = made_line(result, entry)


## What a craft made, at the counter and the workbench alike (HomeScreen),
## with what the trade learnt.
static func made_line(result: Dictionary, entry: Dictionary) -> String:
	var name := Catalog.item_name(entry["itemId"])
	if int(result["count"]) > 1:
		return (Text.t("A lucky brew: %s! %s") % [Text.count(int(result["count"]), name), result["level_line"]]).strip_edges()
	return (Text.t("Made %s. %s") % [name, result["level_line"]]).strip_edges()

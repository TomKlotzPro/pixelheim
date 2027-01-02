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
## behind her, and the bench has what is known: a brew still to be found for somebody is the cauldron's
## there too. Come for that piece `alone` and it made, the same Esc leaves the counter as well.
func to_bench(recipe_id := "", alone := false) -> bool:
	if not Trades.is_open(job()):
		return false
	var work: Screen
	var asked := recipe_id if recipe_id != "" else wanted()
	var to_find := asked != "" and Brewing.is_brew(Economy.recipe(asked)) and not Brewing.knows(asked, GameState.hero)
	if job() == "alchemy" and (to_find or GameState.world.map_id != "town_alchemist" or BenchScreen.hangs(["alchemy"]).is_empty()):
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
		if not counter.is_inside_tree():
			return
		if alone and GameState.pack.items.has(Economy.recipe(recipe_id)["itemId"]):
			counter.close()
		else:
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
## a price would stand (ShopScreen._fill_row). A brew is found, never listed:
## it is here once it is known, or while somebody waits for it.
func rows() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var at := job()
	var awaited := Quests.all().filter(func(quest: Dictionary) -> bool: return BenchWall.waits(quest, GameState.progression)).map(func(quest: Dictionary) -> String: return quest["objective"]["itemId"])
	var entries := Economy.recipes_in_order(GameState.progression.story_seen).filter(func(entry: Dictionary) -> bool:
		return entry["job"]["id"] == at and (not Brewing.is_brew(entry) or Brewing.knows(entry["id"], GameState.hero) or entry.has("lesson") or entry["itemId"] in awaited))
	for entry: Dictionary in entries:
		var tag := Economy.twin_tag(entry, entries)
		out.append({
			"key": entry["id"], "recipe": entry,
			"label": Catalog.item_name(entry["itemId"]), "icon": entry["itemId"], "tag": tag,
			"note": "" if tag != "" or BenchWall.knows(entry, GameState.hero) else Trades.step_name(BenchWall.step_of(entry)), "verb": verb(),
			"enabled": Economy.can_craft(entry, GameState.household.stock(), GameState.hero.jobs),
			# What it still lacks, said when E is pressed on it. Its card names
			# whose seal it takes: the keeper said it of themselves, by their name.
			"why_of": func() -> String: return Economy.craft_refusal(entry, GameState.household.stock(), GameState.hero.jobs).replace(BenchWall.brought_by(entry), Text.t("That one waits for a seal you haven't got.")),
			"action": _craft.bind(entry),
		})
	return out


## The recipe here that a lesson or a quest taken still asks for, chosen as the
## counter opens; "" for none.
func wanted() -> String:
	var key := _lesson()
	for quest: Dictionary in Quests.all():
		if key == "":
			key = _asked_by(quest)
	return key


## Opens the counter here, on the bench if its makings are in the pack, while
## the keeper waits for a piece they asked for themselves: Hilda's « at my
## forge » sent one to the tab of that name, which makes nothing. The piece is
## chosen, unless the next E would make it there and then. Whether they wait.
func open_awaited() -> bool:
	var key := _lesson()
	for quest: Dictionary in Quests.all():
		if key == "" and Economy.shop_at(String(Npcs.by_id(quest["giver"], []).get("mapId", ""))) == counter.shop_id:
			key = _asked_by(quest)
	if key == "":
		return false
	counter.resting = Economy.can_craft(Economy.recipe(key), GameState.household.stock(), GameState.hero.jobs) and not to_bench(key, true)
	return true


## The piece of a lesson under way, still to be made.
func _lesson() -> String:
	for row in rows():
		if row["recipe"].has("lesson") and not GameState.pack.items.has(row["recipe"]["itemId"]):
			return row["key"]
	return ""


func _asked_by(quest: Dictionary) -> String:
	if BenchWall.waits(quest, GameState.progression):
		for row in rows():
			if row["recipe"]["itemId"] == quest["objective"]["itemId"]:
				return row["key"]
	return ""


## Where what is missing comes from, and whose seal the recipe takes.
func card(row: Dictionary, item: Dictionary, piece: Dictionary) -> Dictionary:
	var out := super(row, item, piece)
	out["line"] = InventoryScreen.stat_line(item, 0)
	var entry: Dictionary = row["recipe"]
	for need: String in entry["needs"]:
		if Catalog.held(GameState.household.stock(), need) < int(entry["needs"][need]):
			var lead := Economy.where_to_find(need, GameState.town_tier(), GameState.trade.stock_stage())
			out["words"].append((lead if lead != "" else Catalog.item_name(need)) + ".")
	if not BenchWall.knows(entry, GameState.hero):
		out["words"].append(BenchWall.brought_by(entry))
	var short: Array = entry["needs"].keys().filter(func(need: String) -> bool: return Catalog.held(GameState.pack.items, need) < int(entry["needs"][need]))
	if not short.is_empty() and short.all(func(need: String) -> bool: return Catalog.held(GameState.household.stock(), need) >= int(entry["needs"][need])):
		out["words"].append(Text.t("What your pack lacks comes from your barrel at home."))
	return out


func bench() -> String:
	return "shop/cauldron" if job() == "alchemy" else super()


## The recipe's makings, each with how many the pack and the house hold.
func takes(row: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var needs: Dictionary = row["recipe"]["needs"]
	for need: String in needs:
		var have := Catalog.held(GameState.household.stock(), need)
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
		var why := Economy.craft_refusal(entry, GameState.household.stock(), GameState.hero.jobs, GameState.trade.at_station(entry["job"]["id"]), Town.done_projects(GameState.settlement))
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

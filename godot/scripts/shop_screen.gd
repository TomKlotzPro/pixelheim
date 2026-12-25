class_name ShopScreen
extends GoodsPage
## areas: trade
## A keeper's counter, a page of the courier's book (GoodsPage), for anyone
## who sells: their face over the counter and what they say, their goods on
## the shelves with their prices, the shop cat, and across the fold the pack
## and the chosen thing's card. The smithy adds the Forge and its like, the
## forge and the cauldron Craft (E at a forge, an anvil or a cauldron opens
## the counter on it, PIX-234), Odo the house: there the shelves are the
## bench, what the work takes on the first board and what it makes under it.
## The card has a thing's numbers against what's worn there, its price and
## the gold after (PIX-336). Junk is marked and sold in one go, a stack asks
## how many, and this visit's sales wait at the front of the shelves at what
## they fetched until the counter closes.
## The arrows walk the shelves, and over the fold from the last column into
## the pack, where Buy becomes Sell; elsewhere A/D switch tabs and W/S
## choose. E acts, Z sells a stack (how many asked), Esc closes; everything
## takes the mouse or a finger. Pauses the world while open.

## The room a list leaves its scrollbar (the home's fixtures).
const BAR := 16.0
## The tabs that lie open together: Buy the shelves, Sell the pack.
const PAIRED := ["Buy", "Sell"]
## Each tab's colour (tab_<kind>) and what is drawn on it.
const TAB_LOOKS := {
	"Buy": ["food", "gold_pile"], "Sell": ["misc", ""], "Forge": ["weapons", "war_hammer"],
	"Salvage": ["craft", "old_steel"], "Reforge": ["apparel", "iron_armor"], "Quench": ["potions", "potion_mp"],
	"Craft": ["all", "keepsake_hammer"], "Home": ["craft", "home_hearth"],
}
## What hangs beside each keeper, and their awning; the others' by what they sell.
const FRONTS := {
	"odo": ["herbs", "red"], "smith": ["shoe", "blue"], "alchemist": ["flask", "green"], "chandler": ["herbs", "ochre"],
	"quartermaster": ["shoe", "ochre"], "sutler": ["shoe", "green"], "caravan": ["shoe", "red"], "market_fish": ["herbs", "blue"],
	"market_caravan": ["flask", "ochre"], "market_curios": ["flask", "blue"], "market_spice": ["herbs", "ochre"],
}
## What stands two deep on a shelf.
const PILED := ["bread", "cheese_wheel", "dried_meat"]
## Where the hero stands on the last board, between its goods and the cat,
## and how far under the middle of their picture their feet are.
const TRIES := 134.0
const TRIES_LARGE := 146.0
const HERO_FEET := 8.0
## Where a bought thing flies: the satchel over the list, or with more tabs
## than leave it room, the Sell tab's.
const SATCHEL := Vector2(339, 10)
const SELL_TAB := Vector2(251, 6)
const CAT_S := 0.45
const BREW_S := 0.18

var shop_id := ""
var tabs: Array[String] = []
## The tab it opens on, by name: E at a forge or a cauldron opens the
## counter on its Craft tab (PIX-234). The first tab when it has none such.
var start_tab := ""
## Over the counter: a trader's word on what you've done (PIX-443), else the
## shop's own greeting.
var greeting := ""
## No row chosen yet, as the counter opens (PIX-486): the first E, or an
## arrow, only chooses one, as a question's answers wait (PIX-215), so the E
## that read a talk at any pace buys nothing.
var resting := true
## Where each tab's choice stood: Buy and Sell keep theirs across the fold.
var _chosen := {}
## What each tab's choice was, by its row's `key` (PIX-570): a sale shelves
## a buy-back row over the goods, and the place alone then lit another
## thing, which the next E bought. The place serves once the thing is gone.
var _kept := {}
## The goods on the shelves, and the shelves' page shown.
var wares: Array[Dictionary] = []
var shelf := 0
## The thread's way off the shelves: which board's, and from where across.
var _off_shelf := Vector2.ZERO
## How many of the chosen stack E sells while the counter asks (PIX-336);
## 0 when it isn't asking.
var amount := 0
## Whether E sells all the junk, asked once with its sum.
var asking_junk := false


func _open() -> void:
	shop_id = GameState.trade.active_shop()
	var shop := Economy.shop(shop_id)
	# The owner's till, emptied as they walk up (PIX-178).
	var owned := GameState.trade.owned_shop_map(shop_id)
	var collected := GameState.holdings.collect_till(owned) if owned != "" else 0
	tabs = ["Buy", "Sell"]
	if shop.get("forge", false):
		tabs.append("Forge")
		# Hilda breaks old gear down, and from Smithing 8 reforges it (PIX-182).
		tabs.append("Salvage")
		if int(GameState.hero.jobs["smithing"]["level"]) >= int(Economy.forge_rules("reforge")["smithing"]):
			tabs.append("Reforge")
		# Deep pieces can be quenched (PIX-218): the Vault's gold sink (PIX-257).
		if GameState.pack.gear.any(func(piece: Dictionary) -> bool: return int(piece.get("deep", 0)) > 0):
			tabs.append("Quench")
	if _craft_job() != "":
		tabs.append("Craft")
	# Odo's bigger deeds and home improvements (PIX-628), for a house owned.
	if shop_id == "odo" and GameState.household.owns_house():
		tabs.append("Home")
	tab = maxi(0, tabs.find(start_tab))
	# The buyback shelf is this visit's: leaving the counter empties it.
	tree_exiting.connect(func() -> void: GameState.trade.sold_here.clear())
	if greeting == "":
		greeting = shop["greeting"]

	open_goods("shop", shop["keeper"])
	_front(String(shop["sprite"]))
	sheet("says")
	sheet("stall").add_child(piece("shop/stall"))
	sheet("stall").add_child(piece("shop/money"))
	sheet("gold")
	sheet("shelves")
	var shelves := press(Rect2(18, 78, 188, 134), Callable())
	shelves.name = "shelves_hand"
	shelves.gui_input.connect(_on_shelves)
	sheet("head")
	open_list()
	var touch: Array = marks["card"]["touch"]
	press(Rect2(touch[0], touch[1], touch[2], touch[3]), _act).name = "act"
	press(Rect2(), func() -> void: _pick(amount - 1)).name = "fewer"
	press(Rect2(), func() -> void: _pick(amount + 1)).name = "more_of_it"
	press(Rect2(), _all).name = "all_of_it"
	if collected > 0:
		status.text = Text.t("%s hands you the till: +%d gold.") % [String(shop.get("keeper", "")), collected]
	# A keeper who sells their business explains deeds once (PIX-179).
	if Town.deeds().has(GameState.world.map_id) and get_tree().current_scene.has_method("hint"):
		get_tree().current_scene.hud.hint("deed")
	_refresh()


## The keeper under their awning.
func _front(sprite: String) -> void:
	var scene := sheet("scene")
	var front: Array = FRONTS.get(shop_id, ["herbs", "red"])
	scene.add_child(piece("shop/back"))
	scene.add_child(piece("shop/hung_" + String(front[0])))
	var face := Faces.shown(sprite, greeting, Book.PX)
	if face != null:
		face.position = Vector2(marks["face"][0], marks["face"][1]) * Book.PX
		face.size = Vector2(marks["face"][2], marks["face"][3]) * Book.PX
		face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		scene.add_child(face)
	scene.add_child(piece("shop/awning_" + String(front[1])))


func _command(event: InputEvent) -> Callable:
	# The card pages whatever it asks.
	var command := Layout.paging(reader, event)
	if command.is_valid():
		return command
	# A question asked (how many, all the junk): E answers, Esc puts it down.
	if amount > 0 or asking_junk:
		if event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu"):
			return _cancel
		if event.is_action_pressed("interact"):
			return _act
		if amount > 0 and (event.is_action_pressed("move_right", true) or event.is_action_pressed("move_up", true)):
			return _pick.bind(amount + 1)
		if amount > 0 and (event.is_action_pressed("move_left", true) or event.is_action_pressed("move_down", true)):
			return _pick.bind(amount - 1)
		if amount > 0 and event.is_action_pressed("drop_all"):
			return _all
		return Callable()
	if resting:
		# On the shelves every arrow first only chooses, as the footer says.
		for action: String in ["move_up", "move_down", "interact"] + (["move_left", "move_right"] if tabs[tab] == "Buy" else []):
			if event.is_action_pressed(action):
				return _select.bind(selected)
	for way: Array in [["move_left", Vector2i.LEFT], ["move_right", Vector2i.RIGHT], ["move_up", Vector2i.UP], ["move_down", Vector2i.DOWN]]:
		if event.is_action_pressed(way[0], true):
			return _walk.bind(way[1])
	if event.is_action_pressed("interact"):
		command = _act
	elif event.is_action_pressed("drop_all") and not rows.is_empty() and rows[selected].has("stack"):
		command = _ask.bind(_stack_count())
	return command


## A step `way`: over the shelves to the thing that lies that way, off their
## last column across the fold (Buy becomes Sell), off their first to the
## tab before; down past the last board, the shelves' next page. In a list,
## up and down its rows, and the tabs either side.
func _walk(way: Vector2i) -> void:
	if tabs[tab] != "Buy" or rows.is_empty() or resting:
		if way.x != 0:
			switch(tab + way.x)
		else:
			_select(selected + way.y)
		return
	var to := toward(selected, way, rows.size(), int(marks["shelves"]["goods"]), (marks["shelves"]["columns"] as Array).size())
	if to < 0:
		switch(tab + way.x)
	else:
		_select(to)


## The place `way` of `from` on shelves of `goods` things to a page, `wide`
## to a board, `count` in all; -1 where the step leaves them sideways. A
## shorter board is met at its last thing, and past the last page, or before
## the first, is the other.
static func toward(from: int, way: Vector2i, count: int, goods: int, wide: int) -> int:
	var page := from / goods
	var place := from % goods
	var column := place % wide
	var here := mini(goods, count - page * goods)
	if way.x != 0:
		var to := place + way.x
		return page * goods + to if column + way.x >= 0 and column + way.x < wide and to < here else -1
	var board := place / wide + way.y
	if board >= 0 and board * wide < here:
		return page * goods + mini(board * wide + column, here - 1)
	page = posmod(page + way.y, ceili(float(count) / goods))
	here = mini(goods, count - page * goods)
	board = 0 if way.y > 0 else (here - 1) / wide
	return page * goods + mini(board * wide + column, here - 1)


## Selling a stack asks how many first (PIX-336), from `count`.
func _ask(count: int) -> void:
	amount = Trade.stack_amount(count, _stack_count())
	status.text = ""
	_refresh()


func _pick(count: int) -> void:
	if amount > 0:
		amount = Trade.stack_amount(count, _stack_count())
		_refresh()


## The whole stack: as many as there are while the counter asks how many,
## else that question, asked of all of them.
func _all() -> void:
	if amount > 0:
		_pick(_stack_count())
	elif _stack_count() > 1:
		_ask(_stack_count())


## The chosen stack's size, 0 when the row isn't a stack.
func _stack_count() -> int:
	return int(GameState.pack.items.get(rows[selected].get("stack", ""), 0)) if not rows.is_empty() else 0


## The question put down, nothing sold.
func _cancel() -> void:
	amount = 0
	asking_junk = false
	status.text = ""
	_refresh()


func switch(index: int) -> void:
	_chosen[tabs[tab]] = selected
	var was := tabs[tab]
	tab = wrapi(index, 0, tabs.size())
	selected = int(_chosen.get(tabs[tab], 0))
	# Across the fold the list keeps its place.
	if not (was in PAIRED and _paired()):
		first = 0
	resting = false
	amount = 0
	asking_junk = false
	status.text = ""
	Sound.play("ui_tick")
	_refresh()
	draw_choice()


func _switch(index: int) -> void:
	if index != tab:
		switch(index)


## The footer (PIX-374): what E does on this tab, a verb (a tab's name is
## a noun in French: « Forge », « Artisanat »), and Z only on a stack that
## sells. While the counter asks (how many, all the junk) it names the
## question's keys alone (PIX-484: it went on offering the tabs and the
## rows, which do nothing then). The card's page keys come first while its
## words run past it, in the caps of the hands on the game (PIX-487). Only
## the keys that do something now (PIX-571): no E while no row is lit (the
## first E only chooses), no W/S or E on a tab with nothing in it.
func _set_footer() -> void:
	var line := "{key:interact}  sell      Esc  keep"
	if amount > 0:
		line = "{key:move_left}/{key:move_right}  how many      Z  all      " + line
	elif not asking_junk:
		var verb: String = {"Buy": Text.t("buy"), "Sell": Text.t("sell"), "Forge": Text.t("forge"), "Salvage": Text.t("salvage"),
			"Reforge": Text.t("reforge"), "Quench": Text.t("quench"), "Craft": Text.t("craft it"), "Home": Text.t("buy")}[tabs[tab]]
		var stack := not resting and not rows.is_empty() and rows[selected].has("stack") and _stack_count() > 1
		var acts := "" if resting or rows.is_empty() else "{key:interact}  " + verb + "      "
		if tabs[tab] == "Buy" and not rows.is_empty():
			line = "{key:move_up}/{key:move_left}/{key:move_down}/{key:move_right}  choose      " + acts + "Esc  close"
		else:
			line = ("" if rows.is_empty() else "{key:move_up}/{key:move_down}  choose      ") + acts + ("Z  sell a stack      " if stack else "") + "{key:move_left}/{key:move_right}  tabs      Esc  close"
	say_keys(Layout.footer_for(reader, line))


func _hands_changed() -> void:
	_set_footer()
	_show_choice()


## Past either end is the other (PIX-571), as the pack's Craft tab, Options
## and Saves turn. What was said of the row left goes with it ("Still
## missing: 1 × Marsh Reed." stood under the next recipe).
func _select(index: int) -> void:
	if rows.is_empty():
		return
	index = wrapi(index, 0, rows.size())
	if index != selected:
		status.text = ""
	selected = index
	resting = false
	amount = 0
	asking_junk = false
	_kept[tabs[tab]] = rows[selected]["key"]
	Sound.play("ui_tick")
	_show_choice()
	draw_choice()


## Whether Buy and Sell lie open: the shelves beside the pack.
func _paired() -> bool:
	return tabs[tab] in PAIRED


## The trade this station crafts, if any (the smithy forges, Vex brews).
func _craft_job() -> String:
	for job: String in ["smithing", "alchemy"]:
		if GameState.trade.at_station(job) and Economy.station_shop(job) == shop_id:
			return job
	return ""


## A stack's junk tag (PIX-374): "junk" when all of it goes, else how many
## of it the lot sells ("4 junk" on ten herbs), "" for none.
static func junk_tag(junk: int, count: int) -> String:
	if junk <= 0:
		return ""
	return Text.t("junk") if junk >= count else Text.t("%d junk") % junk


## Rows for a tab: {key, label, cost or price, detail or card words, action,
## enabled}; at Buy and Sell also the item and piece the card shows. `key`
## names the thing whatever its place in the list (PIX-570).
func _rows_for(tab_name: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var pack := GameState.pack
	var trade := GameState.trade
	match tab_name:
		"Buy":
			# This visit's sales first, at what they fetched (PIX-336).
			for index in trade.sold_here.size():
				var entry: Dictionary = trade.sold_here[index]
				var piece: Dictionary = entry.get("piece", {})
				var name: String = _gear_label(piece) if not piece.is_empty() else Catalog.item_name(entry["item_id"])
				var cost := int(entry["each"]) * int(entry["count"])
				out.append({
					"key": "sold:" + str(piece.get("uid", entry["item_id"])) + ":" + str(int(entry["each"])),
					"label": name, "count": int(entry["count"]), "cost": cost, "icon": entry["item_id"], "item_id": entry["item_id"],
					"piece": piece, "tag": Text.t("sold"), "verb": "Buy back", "enabled": pack.gold >= cost,
					"action": func() -> void: _after(trade.buy_back(index), Text.t("Bought back %s.") % name, "Not enough gold."),
				})
			var picked_here := trade.owned_shop_map(shop_id) != ""
			var stock: Array = Economy.shop_stock(shop_id, trade.stock_stage(), GameState.town_tier())
			for item_id: Variant in trade.shop_wares(shop_id):
				var price := trade.price_of(item_id)
				# What only Pixelheim sells, since the age that brought it (PIX-159).
				var signature: bool = Catalog.item(item_id).get("signature", false)
				var words := String(Catalog.item(item_id).get("description", ""))
				if signature:
					# Whole sentences, so each language can say the place its own way (PIX-196).
					var since: String = Text.t("\nThe shop's own, since Pixelheim became a %s.") if shop_id == "odo" else (
						Text.t("\nThe forge's own, since Pixelheim became a %s.") if shop_id == "smith" else Text.t("\nThe workshop's own, since Pixelheim became a %s."))
					words += since % String(Town.tier(Economy.age_of(shop_id, item_id))["name"]).to_lower()
				out.append({
					"key": "ware:" + str(item_id),
					"label": Catalog.item_name(item_id), "cost": price, "icon": item_id, "item_id": item_id,
					# What the card measures and draws: the piece as the shop sells it.
					"piece": {"itemId": item_id, "rarity": "common", "bonus": 0} if Catalog.item(item_id).has("slot") else {},
					"tag": "Pixelheim's own" if signature else ("Owner's pick" if picked_here and item_id not in stock else ""),
					"words": words, "verb": "Buy", "enabled": pack.gold >= price,
					"action": func() -> void: _after(trade.buy_item(item_id), Text.t("Bought %s.") % Catalog.item_name(item_id), "Not enough gold."),
				})
			# The business itself is for sale too (BUY_PROPERTY): rent after every victory.
			# After the goods, so the counter opens on something to buy, not a deed
			# few can pay yet (PIX-444).
			var map_id := GameState.world.map_id
			var deed: Dictionary = Town.deeds().get(map_id, {})
			if not deed.is_empty():
				var owned := map_id in GameState.settlement.properties
				var row := {
					"key": "deed:" + map_id,
					"label": Text.t("Deed: %s") % deed["name"], "icon": "deed",
					# The card's title names it already (PIX-614: the name twice, a
					# large line of it with Large text).
					"detail": Text.t("Own this business: its till fills with %d gold a day, and you pay a tenth less here.") % Town.daily_rent(map_id, false, GameState.town_tier()),
					"verb": "Buy the deed", "enabled": not owned and pack.gold >= int(deed["cost"]),
					"action": func() -> void: _after(GameState.holdings.buy_property(map_id), "The deed is yours.", "Not enough gold."),
				}
				if owned:
					row["price"] = Text.t("owned")
				else:
					row["cost"] = int(deed["cost"])
				out.append(row)
		"Sell":
			# All the junk at once (PIX-336), asked once with its sum.
			var lot := trade.junk()
			if int(lot["gold"]) > 0:
				out.append({
					"key": "junk",
					"label": Text.t("Sell all junk"), "cost": int(lot["gold"]), "lot": lot, "verb": "Sell all junk", "enabled": true,
					"action": func() -> void: asking_junk = true,
				})
			for item_id: String in pack.items:
				# What the story gave you isn't for sale (the letter, PIX-152).
				if Catalog.item(item_id).get("quest", false):
					continue
				var count: int = pack.items[item_id]
				var junk: int = lot["items"].get(item_id, 0)
				out.append({
					"key": "stack:" + item_id,
					"label": Catalog.item_name(item_id), "count": count, "cost": trade.item_pays(item_id), "icon": item_id, "item_id": item_id,
					"tag": junk_tag(junk, count),
					"junk": (Text.t("Junk: nothing needs it.") if junk == count else Text.t("Junk: %d more than crafting needs, safe to sell.") % junk) if junk > 0 else "",
					"words": String(Catalog.item(item_id).get("description", "")), "verb": "Sell", "enabled": true, "stack": item_id,
					# A stack asks how many (PIX-336); one alone goes.
					"action": func() -> void:
						if count > 1:
							_ask(1)
						else:
							_sold(trade.sell_item(item_id)),
				})
			for instance in pack.gear:
				if pack.is_equipped(instance["uid"]):
					continue
				var uid: String = instance["uid"]
				var junk := trade.junk_piece(instance)
				out.append({
					"key": uid,
					"label": _gear_label(instance), "cost": trade.gear_pays(instance), "icon": instance["itemId"], "item_id": instance["itemId"],
					"piece": instance, "tag": Text.t("junk") if junk else "", "junk": Text.t("Junk: worse than what you wear.") if junk else "",
					"words": String(Catalog.item(instance["itemId"]).get("description", "")), "verb": "Sell", "enabled": true,
					"action": func() -> void: _sold(trade.sell_gear(uid)),
				})
		"Forge":
			var smithing: int = GameState.hero.jobs["smithing"]["level"]
			for instance in pack.gear:
				var uid: String = instance["uid"]
				# Past the cap, masterwork from Smithing 8: a gem a step (PIX-180).
				var past: bool = instance["bonus"] >= Economy.forge_cap_for(smithing)
				var maxed: bool = past and not Economy.masterwork_open(smithing, instance["bonus"])
				var cost := trade.forge_price(instance, smithing, past)
				var row := {
					"key": uid,
					"label": _gear_label(instance), "tag": Text.t("  (worn)").strip_edges() if pack.is_equipped(uid) else "", "icon": instance["itemId"],
					"detail": _describe(instance["itemId"], instance) + ("" if maxed else _tempered(instance)), "verb": "Temper +1",
					"enabled": not maxed and pack.gold >= cost,
					"action": func() -> void: _after(trade.upgrade_gear(uid), "Hilda tempers it: +1.", "Not enough gold, or it can take no more."),
				}
				if maxed:
					row["price"] = Text.t("max")
					# Why E does nothing (PIX-657: « Not possible right now. »).
					var top := int(instance["bonus"]) >= Economy.masterwork_max()
					var said := Text.t("It has had its last temper: +%d is as far as any piece goes.") if top \
							else Text.t("It has had every temper Hilda can give it: +%d. More Smithing takes it further.")
					row["why_of"] = func() -> String: return said % int(instance["bonus"])
				else:
					row["cost"] = cost
					row["price"] = Text.t("+ gem") if past else ""
				out.append(row)
		"Quench":
			var gem := String(Economy.forge_rules("quench")["gem"])
			for instance in pack.gear:
				if int(instance.get("deep", 0)) <= 0:
					continue
				var uid: String = instance["uid"]
				var cost := Economy.quench_cost(instance)
				out.append({
					"key": uid,
					"label": _gear_label(instance), "tag": Text.t("  (worn)").strip_edges() if pack.is_equipped(uid) else "", "icon": instance["itemId"],
					"cost": cost, "price": Text.t("+ gem"),
					"detail": _describe(instance["itemId"], instance) + "\n\n" + Text.t("Quenching adds +1 %s, for gold and a gem; each time costs half again.") % Text.t(Skills.ABBR[Economy.quench_stat(instance)]),
					"verb": "Quench",
					"enabled": pack.gold >= cost and int(pack.items.get(gem, 0)) > 0,
					"action": func() -> void:
						var line := trade.quench_gear(uid)
						if line != "":
							Sound.play("quench")
						status.text = line if line != "" else Text.t("That takes %dg and a gem.") % cost,
				})
		"Salvage":
			for instance in pack.gear:
				if pack.is_equipped(instance["uid"]):
					continue
				var uid: String = instance["uid"]
				var back := Economy.salvage_yield(instance)
				var parts: Array[String] = []
				for item_id: String in back:
					parts.append(Text.count(int(back[item_id]), Catalog.item_name(item_id)))
				out.append({
					"key": uid,
					"label": _gear_label(instance), "icon": instance["itemId"], "price": ", ".join(parts),
					"detail": _describe(instance["itemId"], instance), "verb": "Salvage", "enabled": true,
					"action": func() -> void: status.text = trade.salvage_gear(uid),
				})
		"Reforge":
			for instance in pack.gear:
				var uid: String = instance["uid"]
				var cost := Economy.reforge_cost(instance)
				out.append({
					"key": uid,
					"label": _gear_label(instance), "tag": Text.t("  (worn)").strip_edges() if pack.is_equipped(uid) else "", "icon": instance["itemId"],
					"cost": cost, "detail": _describe(instance["itemId"], instance), "verb": "Reforge",
					"enabled": pack.gold >= cost,
					"action": func() -> void:
						var line := trade.reforge_gear(uid)
						status.text = line if line != "" else "Not enough gold.",
				})
		"Home":
			# Odo's for the hero's house (PIX-628): the bigger deed first
			# (BUY_HOUSE_UPGRADE), then each improvement's next step, those
			# a bigger house must hold saying which, those whole at the end.
			var bigger := Town.next_house_tier(GameState.household.owns_house(), int(GameState.settlement.house.get("tier", 1)))
			if not bigger.is_empty():
				out.append({
					"key": "house",
					"label": Text.t("Deed: %s") % bigger["name"], "icon": "deed", "cost": int(bigger["cost"]),
					"detail": Text.t("A bigger house: its new rooms wait the next time you walk in, your improvements in them."),
					"verb": "Sign the deed", "enabled": pack.gold >= int(bigger["cost"]),
					"why_of": func() -> String: return Text.t("Not enough gold."),
					"action": func() -> void:
						var text := GameState.household.buy_house_upgrade()
						status.text = text if text != "" else "Not enough gold.",
				})
			var whole: Array[Dictionary] = []
			for entry: Dictionary in Town.improvements():
				var id: String = entry["id"]
				var step := GameState.household.next_step(id)
				if step.is_empty():
					whole.append({
						"key": "home:" + id, "label": String(Town.improvement_step(id, GameState.household.improved(id))["name"]),
						"icon": "home_" + id, "price": Text.t("done"), "detail_of": _describe_improvement.bind(id), "verb": "Buy",
						"enabled": false, "why_of": GameState.household.refusal.bind(id),
					})
					continue
				var short := GameState.household.refusal(id) != ""
				out.append({
					"key": "home:" + id, "label": String(step["name"]), "icon": "home_" + id, "cost": int(step["cost"]),
					"tag": Text.t("%s first") % Town.house_tier_name(int(step["tier"])) if short else "",
					"detail_of": _describe_improvement.bind(id), "verb": "Buy",
					"enabled": not short and pack.gold >= int(step["cost"]),
					"why_of": func() -> String:
						var why := GameState.household.refusal(id)
						return why if why != "" else Text.t("Not enough gold."),
					"action": func() -> void:
						var text := GameState.household.buy_improvement(id)
						Sound.play("buy" if text != "" else "ui_deny")
						status.text = text if text != "" else "Not enough gold.",
				})
			out.append_array(whole)
		"Craft":
			# This station's recipes, easiest first.
			var entries := Economy.recipes_in_order().filter(func(entry: Dictionary) -> bool: return entry["job"]["id"] == _craft_job())
			for entry: Dictionary in entries:
				var recipe_id: String = entry["id"]
				out.append({
					"key": recipe_id,
					"label": Catalog.item_name(entry["itemId"]), "icon": entry["itemId"],
					"tag": Economy.twin_tag(entry, entries),
					"price": "%s %d" % [Economy.job_name(entry["job"]["id"]), entry["job"]["level"]],
					# Written when the row is chosen, not for every row each move (PIX-207).
					# The footer's verb, with its capital: the tab's name is a noun in French (PIX-484).
					"detail_of": describe_recipe.bind(entry), "verb": Text.t("craft").capitalize(),
					"enabled": Economy.can_craft(entry, pack.items, GameState.hero.jobs),
					# What it still lacks, said when E is pressed on it (PIX-234).
					"why_of": func() -> String: return Economy.craft_refusal(entry, GameState.pack.items, GameState.hero.jobs),
					"action": func() -> void: _craft(recipe_id, entry),
				})
	return out


## Everything, after what was bought, sold or made.
func _refresh() -> void:
	rows = _rows_for(tabs[tab])
	var kept := rows.find_custom(func(row: Dictionary) -> bool: return row["key"] == _kept.get(tabs[tab], ""))
	selected = kept if kept >= 0 else clampi(selected, 0, maxi(0, rows.size() - 1))
	if not resting and not rows.is_empty():
		_kept[tabs[tab]] = rows[selected]["key"]
	# Buy and Sell lie open together: the other's rows beside the chosen tab's.
	if _paired():
		var other := _rows_for("Sell" if tabs[tab] == "Buy" else "Buy")
		wares = rows if tabs[tab] == "Buy" else other
		listed = other if tabs[tab] == "Buy" else rows
	else:
		listed = rows
	var looks: Array[Dictionary] = []
	for name in tabs:
		var look: Array = TAB_LOOKS[name] if not (name == "Craft" and _craft_job() == "alchemy") else ["potions", "potion_hp"]
		looks.append({"word": Text.t(name), "kind": look[0], "count": -1, "icon": art("shared/satchel") if look[1] == "" else icon_of(look[1])})
	show_tabs(looks)
	_head()
	var on := sheet("gold")
	Layout.clear(on)
	word(on, marks["gold"], Text.thousands(GameState.pack.gold), UiStyle.INK, true)
	_show_choice()
	pull()


## What the choice changes: its good or row lit, its card, what's said.
func _show_choice() -> void:
	var row: Dictionary = {} if resting or rows.is_empty() else rows[selected]
	if listed.is_empty():
		show_nothing(Text.t(_empty_note("Sell" if _paired() else tabs[tab])))
	else:
		show_rows(listed, -1 if tabs[tab] == "Buy" or row.is_empty() else selected)
	if _paired():
		_shelves()
	else:
		_bench(row)
	# No row chosen yet (PIX-486): the card says so, not a blank page.
	show_card(_card(row) if not row.is_empty() else {"words": Text.t("Choose something to see what it is.")} if resting and not rows.is_empty() else {})
	_foot(row)
	_say()
	_set_footer()


## What the keeper says: what just happened, or their greeting.
func _tell(text: String) -> void:
	status.text = text
	_say()


## The words in the keeper's bubble, as big as they can stand there.
func _say() -> void:
	var on := sheet("says")
	Layout.clear(on)
	var says := Text.t("Sell all of it?") if asking_junk else Text.t(status.text if status.text != "" else greeting)
	var bubble: Dictionary = marks["bubble"]
	var mark: Dictionary = bubble["words"]
	var sizes: Array = (mark["size"] as Array).duplicate() if mark["size"] is Array else [mark["size"]]
	sizes.append_array([17, 16])
	var room := float(mark["box"][2]) * Book.PX
	var place: Array = paper["places"]["shop/bubble.png"]
	var px := 0
	var lines := 0
	var pitch := 0
	var tall := 0.0
	for one: int in sizes:
		px = one
		lines = lines_of(says, px, room)
		pitch = int(mark["pitch"]) if px == int(sizes[0]) else px + 2
		tall = float(bubble["pad"]) + roundf(maxf(lines, float(bubble["least"])) * pitch / Book.PX)
		# Over the purse's sum, however much there is to say.
		if float(place[1]) + tall <= float(marks["gold"]["box"][1]) + 2.0:
			break
	on.add_child(stretched("shop/bubble", Rect2(place[0], place[1], art("shop/bubble").get_width(), tall)))
	on.add_child(piece("shop/bubble_tail"))
	var label := word(on, {"box": mark["box"], "size": px, "align": mark["align"], "lines": maxi(lines, int(mark["lines"])), "pitch": pitch}, says, UiStyle.INK, false, Vector2(0, maxf(0.0, float(bubble["least"]) - lines) * pitch / 6.0))
	label.name = "said"


## Over the list: whose things they are, what the last column counts, and at
## a trade's tabs the hero's standing in it.
func _head() -> void:
	var on := sheet("head")
	Layout.clear(on)
	var yours: Dictionary = marks["yours"]
	if tabs.size() <= int(yours["most_tabs"]):
		var words := word(on, yours["words"], Text.t("Your pack"), UiStyle.INK, true)
		on.add_child(stamp("shop/satchel", span(words).x + float(yours["satchel"][0]), yours["satchel"][1]))
	var head: Dictionary = marks["head"]
	if _paired():
		word(on, head["pays"], Text.t("Pays"), UiStyle.FADED)
	elif tabs[tab] != "Home":
		word(on, head["words"], Text.t("You: %s") % Economy.job_line(GameState.hero.jobs, _craft_job() if tabs[tab] == "Craft" else "smithing"), UiStyle.FADED)
	if tabs[tab] not in ["Craft", "Salvage"]:
		on.add_child(stamp("shared/coin", head["coin"][0], head["coin"][1]))


# ---- the shelves -----------------------------------------------------------------------

## The goods, ten to a page (eight with Large reading text) and the cat in
## the last places; a good is two or three layers, so a page is all that is
## ever built.
func _shelves() -> void:
	var on := sheet("shelves")
	Layout.clear(on)
	var m: Dictionary = marks["shelves"]
	var goods := int(m["goods"])
	var columns: Array = m["columns"]
	var pages := maxi(1, ceili(float(wares.size()) / goods))
	if tabs[tab] == "Buy" and not rows.is_empty():
		shelf = selected / goods
	shelf = clampi(shelf, 0, pages - 1)
	for place in mini(goods, wares.size() - shelf * goods):
		var one := wares[shelf * goods + place]
		var board := place / columns.size()
		var at := Vector2(columns[place % columns.size()], m["boards"][board])
		var chosen := tabs[tab] == "Buy" and not resting and shelf * goods + place == selected
		var free := not one.has("cost")
		var lines := _good(on, {
			"icon": one["icon"], "label": String(one["label"]) + (" \u00d7%d" % one["count"] if int(one.get("count", 1)) > 1 else ""),
			"words": String(one.get("price", "")) if free else Text.thousands(int(one["cost"])), "coin": not free,
			"kind": "owned" if free else "" if one["enabled"] else "dear", "sign": _sign(one), "rarity": String(one.get("piece", {}).get("rarity", "")),
		}, at.x, at.y, chosen)
		if chosen:
			loop(on, "shop/loop_%s%d" % ["large_" if _large != "" else "", lines], at.x, at.y)
			_off_shelf = Vector2(at.x + float(m["good"]["edge"]), board + 1)
	if pages > 1:
		for page in pages:
			on.add_child(stamp("shop/pip_on" if page == shelf else "shop/pip", float(m["pips"]["middle"][0]) + roundf((page - (pages - 1) / 2.0) * float(m["pips"]["step"])), m["pips"]["middle"][1]))
	_cat(on)
	if not resting and not rows.is_empty() and rows[selected].has("piece"):
		_try_on(on, String(rows[selected].get("item_id", rows[selected]["icon"])))


## The hero on the last board, beside the cat, in the chosen piece.
func _try_on(on: Control, item_id: String) -> void:
	var slot := String(Catalog.item(item_id).get("slot", ""))
	if slot == "":
		return
	var look := GameState.upkeep.hero_art({slot: item_id})
	var at := Vector2(TRIES_LARGE if _large != "" else TRIES, marks["shelves"]["boards"][2])
	on.add_child(stamp("shop/shade", at.x, at.y))
	var hero := AnimatedSprite2D.new()
	hero.sprite_frames = PunyArt.frames(look)
	hero.self_modulate = look["tint"]
	hero.scale = Vector2(Book.PX, Book.PX)
	hero.position = (at - Vector2(0, HERO_FEET)) * Book.PX
	hero.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hero.animation = PunyArt.pick(hero.sprite_frames, "idle", "down")
	if not GameState.settings.reduce_motion:
		hero.play()
	on.add_child(hero)


## The cat asleep in the last places, whatever the shelves hold.
func _cat(on: Control) -> void:
	var cat := piece("shop/cat", 0)
	on.add_child(cat)
	flutter(cat, "shop/cat", CAT_S)


## A good's sign: the town's own, the owner's pick, or this visit's sale.
static func _sign(one: Dictionary) -> String:
	if String(one["key"]).begins_with("sold:"):
		return "again"
	match String(one.get("tag", "")):
		"Pixelheim's own":
			return "own"
		"Owner's pick":
			return "pick"
	return ""


## A thing standing on a board, `x` its middle and `y` the board's top: its
## "icon" (two deep where it comes in piles, pencilled when it can't be had:
## "kind" "dear" or "lack"), a tag with its "words" (after a coin, unless
## told), and its "label" on a strip under it, lit when `chosen`. Gives how
## many lines the strip took.
func _good(on: Control, one: Dictionary, x: float, y: float, chosen: bool) -> int:
	var g: Dictionary = marks["shelves"]["good"]
	var tag: Dictionary = g["tag"]
	var words := String(one.get("words", ""))
	var coin: bool = one.get("coin", false)
	var kind := String(one.get("kind", ""))
	var sketched := kind in ["dear", "lack"]
	var piled: bool = one["icon"] in PILED and not sketched
	var behind := Vector2(g["pile"][0], g["pile"][1]) if piled else Vector2.ZERO
	var long := roundf(Book.wide(words, int(tag["words"]["size"]), true) / Book.PX) + float(tag["paper"][0 if coin else 1])
	var full := 16.0 + (behind.x + float(tag["gap"]) + long if words != "" else 0.0)
	var left := maxf(float(g["least"]), roundf(x - full / 2.0))
	var picture := icon_of(one["icon"])
	if chosen:
		on.add_child(stamp("shop/light" + _large, x, y))
	if sketched:
		on.add_child(stamp("shop/sketch", left, y + float(g["sketch"])))
		on.add_child(icon(SkillsScreen.pencilled(picture, "far"), left + 8.0, y + float(g["sketch"]) + 8.0))
	else:
		on.add_child(stamp("shop/shade_pile" if piled else "shop/shade", left + 8.0, y))
		for deep: Vector2 in ([behind, Vector2.ZERO] if piled else [Vector2.ZERO]):
			var thing := icon(picture, left + 8.0 + deep.x, 8.0)
			thing.position.y = (y - _foot_of(picture) + deep.y) * Book.PX
			on.add_child(thing)
	if words != "":
		var at := Vector2(left + 16.0 + behind.x + float(tag["gap"]), y + float(tag["top"]))
		var stands: Array = paper["stamps"]["shop/tag.png"]
		on.add_child(stretched("shop/tag", Rect2(at.x - float(stands[0]), at.y - float(stands[1]), long + float(tag["picture"]), art("shop/tag").get_height())))
		if coin:
			on.add_child(stamp("shared/coin_small", at.x + float(tag["coin"][0]), at.y + float(tag["coin"][1])))
		word(on, tag["words"], words, UiStyle.LAMP if sketched else UiStyle.GAIN if kind == "owned" else UiStyle.INK, true, at - Vector2(0.0 if coin else float(tag["words"]["box"][0]) - float(tag["plain"]), 0))
	var name: Dictionary = g["name"]
	var strip: Dictionary = g["strip"]
	var lines := _on_strip(String(one["label"]), int(name["size"]), float(name["box"][2]) * Book.PX, chosen)
	var half := roundf(Book.widest(lines, int(name["size"]), chosen) / Book.PX / 2.0) + float(strip["wider"]) / 2.0 - 1.0
	on.add_child(stretched("shared/label_on" if chosen else "shared/label", Rect2(x - half, y + float(strip["top"]), half * 2.0 + 2.0, strip["tall"][lines.size() - 1])))
	word(on, name, "\n".join(lines), UiStyle.LAMP if chosen else tone(String(one.get("rarity", ""))), chosen, Vector2(x, y))
	if String(one.get("sign", "")) != "":
		on.add_child(stamp("shop/" + String(one["sign"]), x - half + float(g["sign"][0]), y + float(g["sign"][1])))
	return lines.size()


## How far down its picture an icon's lowest pixel is.
static var _feet := {}


static func _foot_of(picture: Texture2D) -> int:
	if picture == null:
		return 0
	if not _feet.has(picture.get_rid()):
		_feet[picture.get_rid()] = picture.get_image().get_used_rect().end.y
	return _feet[picture.get_rid()]


## `text` on a strip `room` wide: a line, or two, the second ending in an
## ellipsis when it runs longer (the card says it whole).
static func _on_strip(text: String, px: int, room: float, bold: bool) -> PackedStringArray:
	if Book.wide(text, px, bold) <= room:
		return [text]
	var halves := Book.broken(text, 2, px, bold)
	if Book.widest(halves, px, bold) <= room:
		return halves
	var words := text.split(" ")
	var line := words[0]
	var at := 1
	while at < words.size() and Book.wide(line + " " + words[at], px, bold) <= room:
		line += " " + words[at]
		at += 1
	return [_cut(line, px, room, bold), _cut(" ".join(words.slice(at)), px, room, bold)] if at < words.size() else [_cut(line, px, room, bold)]


static func _cut(text: String, px: int, room: float, bold: bool) -> String:
	if Book.wide(text, px, bold) <= room:
		return text
	while text != "" and Book.wide(text + "\u2026", px, bold) > room:
		text = text.left(-1)
	return text.strip_edges() + "\u2026"


## The shelves under the mouse or a finger: a tap chooses a good, another
## buys it, the wheel turns their page.
func _on_shelves(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click == null or not click.pressed or not _paired():
		return
	var m: Dictionary = marks["shelves"]
	var goods := int(m["goods"])
	if click.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		var to := shelf + (1 if click.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1)
		if tabs[tab] == "Buy" and to >= 0 and to * goods < rows.size():
			_select(to * goods)
		return
	if click.button_index != MOUSE_BUTTON_LEFT:
		return
	var at := (click.position / Book.PX) + Vector2(18, 78)
	var box: Array = m["good"]["box"]
	for place in mini(goods, wares.size() - shelf * goods):
		var columns: Array = m["columns"]
		if Rect2(float(columns[place % columns.size()]) + float(box[0]), float(m["boards"][place / columns.size()]) + float(box[1]), box[2], box[3]).has_point(at):
			var index := shelf * goods + place
			if tabs[tab] != "Buy":
				switch(tabs.find("Buy"))
				_select(index)
			elif index == selected and not resting:
				_act()
			else:
				_select(index)
			return


## A row of the pack pressed from the shelves' side: its tab first.
func _touched(index: int) -> void:
	if tabs[tab] == "Buy":
		switch(tabs.find("Sell"))
		_select(index)
	elif index == selected and not resting:
		_act()
	else:
		_select(index)


# ---- the bench -------------------------------------------------------------------------

## At the trades' tabs the shelves are the bench: what the chosen work takes,
## an arrow, and what it makes, lit; the anvil or the cauldron under it.
func _bench(row: Dictionary) -> void:
	var on := sheet("shelves")
	Layout.clear(on)
	var m: Dictionary = marks["bench"]
	var takes := _takes(row)
	for index in mini(takes.size(), (m["takes"] as Array).size()):
		_good(on, takes[index], float(m["takes"][index][0]), float(m["takes"][index][1]), false)
		if index > 0:
			on.add_child(stamp("shop/plus", m["plus"][index - 1][0], m["plus"][index - 1][1]))
	var makes := _makes(row)
	if not makes.is_empty():
		on.add_child(piece("shop/makes"))
	for index in mini(makes.size(), (m["makes"] as Array).size()):
		_good(on, makes[index], float(m["makes"][index][0]), float(m["makes"][index][1]), true)
	if tabs[tab] == "Craft" and _craft_job() == "alchemy":
		var brew := piece("shop/cauldron", 1)
		on.add_child(brew)
		flutter(brew, "shop/cauldron", BREW_S)
	elif tabs[tab] != "Home":
		on.add_child(piece("shop/anvil"))
	_cat(on)


## What the chosen work takes: the piece, a recipe's makings with how many
## the pack holds, the gold, the gem.
func _takes(row: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if row.is_empty():
		return out
	var pack := GameState.pack
	if tabs[tab] == "Craft":
		var needs: Dictionary = Economy.recipe(row["key"])["needs"]
		for need: String in needs:
			var have := mini(Catalog.held(pack.items, need), needs[need])
			out.append({"icon": need, "label": Catalog.item_name(need), "words": "%d/%d" % [have, needs[need]], "kind": "lack" if have < int(needs[need]) else ""})
		return out
	var piece := pack.gear_by_uid(row["key"])
	if not piece.is_empty():
		out.append({"icon": piece["itemId"], "label": _gear_label(piece), "rarity": piece["rarity"]})
	if row.has("cost"):
		out.append({"icon": "gold_pile", "label": Catalog.item_name("gold_pile"), "words": Text.thousands(int(row["cost"])), "coin": true, "kind": "" if pack.gold >= int(row["cost"]) else "lack"})
	if String(row.get("price", "")) == Text.t("+ gem"):
		var gem := String(Economy.forge_rules("quench" if tabs[tab] == "Quench" else "masterwork")["gem"])
		var have := mini(1, int(pack.items.get(gem, 0)))
		out.append({"icon": gem, "label": Catalog.item_name(gem), "words": "%d/1" % have, "kind": "" if have > 0 else "lack"})
	return out


## What it makes: the thing, the piece after, or what a broken one gives.
func _makes(row: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if row.is_empty():
		return out
	var piece := GameState.pack.gear_by_uid(row["key"])
	match tabs[tab]:
		"Craft", "Home":
			out.append({"icon": row["icon"], "label": row["label"]})
		"Salvage":
			var back := Economy.salvage_yield(piece)
			for item_id: String in back:
				out.append({"icon": item_id, "label": Catalog.item_name(item_id), "words": "\u00d7%d" % int(back[item_id])})
		"Forge":
			if row.has("cost"):
				var after := piece.duplicate()
				after["bonus"] = int(piece["bonus"]) + 1
				out.append({"icon": piece["itemId"], "label": _gear_label(after)})
		"Quench":
			out.append({"icon": piece["itemId"], "label": "+1 " + Text.t(Skills.ABBR[Economy.quench_stat(piece)])})
		"Reforge":
			out.append({"icon": piece["itemId"], "label": Catalog.item_name(piece["itemId"]), "words": "?"})
	return out


# ---- the list and the card -------------------------------------------------------------

func _fill_row(row: Control, one: Dictionary, chosen: bool) -> void:
	var m: Dictionary = marks["list"]
	var able: bool = one["enabled"]
	if one.has("lot"):
		row.add_child(stamp("shop/junk", m["icon"][0], m["icon"][1]))
	else:
		var picture := icon_of(one["icon"])
		row.add_child(icon(picture if able else SkillsScreen.pencilled(picture, "far"), m["icon"][0], m["icon"][1]))
	# Its note, and a price that isn't gold: worn, junk, a gem, a level.
	var crafts := tabs[tab] == "Craft"
	var price := String(one.get("price", ""))
	var notes: PackedStringArray = []
	for note: String in [String(one.get("tag", "")), price if one.has("cost") or tabs[tab] == "Salvage" or (crafts and String(one.get("tag", "")) == "") else ""]:
		if note != "":
			notes.append(note.trim_prefix("(").trim_suffix(")"))
	var note := "  ".join(notes)
	var down := Vector2(0, 0.0 if note != "" else float(m["alone"]))
	var mark: Dictionary = m["name" if note != "" else "name_free"]
	if note != "":
		var starts := span(word(row, m["tag"], note, UiStyle.FADED)).x
		# On one line the name goes as far as the note lets it.
		if float(m["tag"]["box"][1]) - float(mark["box"][1]) < 4.0:
			mark = mark.duplicate(true)
			mark["box"][2] = starts - float(mark["box"][0]) - (17.0 if int(one.get("count", 1)) > 1 else 2.0)
	var name := word(row, mark, String(one["label"]), tone(String(one.get("piece", {}).get("rarity", "")), UiStyle.LAMP if chosen else UiStyle.INK) if able else UiStyle.LAMP if chosen else UiStyle.FADED, chosen or one.has("lot"), down)
	if int(one.get("count", 1)) > 1:
		word(row, m["many"], "\u00d7%d" % one["count"], UiStyle.FADED, true, down + Vector2(span(name).y + 2.0 - float(m["many"]["box"][0]), 0))
	if one.has("cost"):
		word(row, m["worth"], Text.thousands(int(one["cost"])), UiStyle.INK if able else UiStyle.FADED, true)
	elif crafts:
		row.add_child(stamp("shared/can" if able else "shared/cannot", m["can"][0], m["can"][1]))
	elif tabs[tab] != "Salvage" and price != "":
		word(row, m["worth"], price, UiStyle.FADED, true)


## The card for the chosen thing: what it is, its numbers against what's
## worn or what the work would make of them, its price and the gold after
## (PIX-336), its set, its quirk, and why it is junk.
func _card(row: Dictionary) -> Dictionary:
	var item_id: String = row.get("item_id", row.get("icon", ""))
	var item := Catalog.item(item_id)
	var piece: Dictionary = row.get("piece", {})
	if not _paired():
		piece = GameState.pack.gear_by_uid(row["key"])
	var out := {
		"name": row["label"], "icon": art("shop/junk") if row.has("lot") else icon_of(item_id), "kind": item.get("category", "misc"),
		"rarity": String(piece.get("rarity", "common")), "enabled": row["enabled"], "verb": _verb(row),
	}
	var numbers: Array[Dictionary] = []
	var words: PackedStringArray = []
	var line := ""
	if row.has("cost"):
		out["worth"] = Text.thousands(int(row["cost"]))
	if _paired():
		var worn := GameState.trade.worn_against(item_id)
		line = String(row.get("tag", "")) if tabs[tab] == "Buy" else ""
		line = Text.t(line)
		if not piece.is_empty():
			line = _and(line, Text.t("Worn: %s") % InventoryState.gear_name(worn) if not worn.is_empty() else Text.t("Worn: nothing there"))
			numbers.append_array(changes(piece, worn, true))
		elif int(row.get("count", 1)) > 1 and tabs[tab] == "Sell":
			line = "%s %s   %s" % [Text.t("Pays each"), out["worth"], Text.t("Weight %d") % int(item["weight"])]
			words.append(InventoryScreen.stat_line(item, 0))
		else:
			line = _and(line, InventoryScreen.stat_line(item, 0))
		words.append(String(row.get("junk", "")))
		words.append(String(row.get("detail", row.get("words", item.get("description", "")))))
		if row.has("lot"):
			words.append(_lot_line(row["lot"]) + ".")
	else:
		line = InventoryScreen.row_line({"kind": "gear", "item_id": item_id, "piece": piece}) if not piece.is_empty() else InventoryScreen.stat_line(item, 0) if tabs[tab] == "Craft" else ""
		words.append(String(item.get("description", "")))
	match tabs[tab]:
		"Forge":
			if row.has("cost"):
				for key: String in ["damage", "armor"]:
					if item.has(key):
						var now := int(item[key]) + int(piece["bonus"]) + int(piece.get("deepBonus", 0))
						numbers.append({"label": number_name(key), "now": str(now), "then": str(now + 1), "better": true})
		"Quench":
			var stat := Economy.quench_stat(piece)
			words.append(Text.t("Quenching adds +1 %s, for gold and a gem; each time costs half again.") % Text.t(Skills.ABBR[stat]))
		"Salvage":
			line = row["price"]
		"Craft":
			var entry := Economy.recipe(row["key"])
			# Where a missing one comes from (PIX-143), and the level it takes.
			for need: String in entry["needs"]:
				if Catalog.held(GameState.pack.items, need) < int(entry["needs"][need]):
					var lead := Economy.where_to_find(need, GameState.town_tier(), GameState.trade.stock_stage())
					words.append((lead if lead != "" else Catalog.item_name(need)) + ".")
			words.append(Text.t("%s level %d") % [Economy.job_name(entry["job"]["id"]), entry["job"]["level"]] + ".")
		"Home":
			words.append(row["detail_of"].call() if row.has("detail_of") else row.get("detail", ""))
	words.append_array(_extras(item_id, piece))
	if row.has("cost") and tabs[tab] != "Craft" and not (tabs[tab] == "Sell" and _stack_count() > 1):
		var sum := int(row["cost"])
		var after := GameState.pack.gold + (sum if tabs[tab] == "Sell" else -sum)
		numbers.append({"label": Text.t("Short by") if after < 0 else Text.t("Gold after"), "now": Text.thousands(absi(after))})
	if not item.is_empty():
		numbers.append({"label": Text.t("Weight"), "now": str(int(item["weight"]))})
	if tabs[tab] == "Sell" and _stack_count() > 1:
		out["lines"] = int(marks["card"]["sell"]["lines"])
		numbers.clear()
	out["line"] = line
	out["numbers"] = numbers
	out["words"] = _flowing(words)
	return out


## What else a piece says of itself: the stat it hits with, its set, a City
## showpiece's rule of its own (PIX-376), its quirk (PIX-621).
static func _extras(item_id: String, piece: Dictionary) -> PackedStringArray:
	var item := Catalog.item(item_id)
	var out: PackedStringArray = []
	if item.has("damage"):
		out.append(Text.t("Scales with %s") % Text.t(Skills.ABBR.get(String(item.get("scaling", "strength")), "STR")) + ".")
	if item.has("set"):
		out.append(Catalog.set_line(item["set"], int(GameState.pack.set_counts().get(item["set"], 0))) + ".")
	if item.has("perk"):
		out.append(String(item["perk"]))
	var quirk := InventoryState.quirk_line(item_id, piece)
	if quirk != "":
		out.append(quirk + ".")
	return out


static func _and(one: String, other: String) -> String:
	return other if one == "" else one if other == "" else "%s. %s" % [one, other]


## Lines run on into one paragraph, a stop after each that has none.
static func _flowing(lines: PackedStringArray) -> String:
	var out: PackedStringArray = []
	for line in "\n".join(lines).split("\n", false):
		line = line.strip_edges()
		if line != "":
			out.append(line if line.right(1) in [".", "!", "?", "\u2026", ":", "\u00bb"] else line + ".")
	return " ".join(out)


## What E does to a row, in the card's few letters.
func _verb(row: Dictionary) -> String:
	if amount > 0:
		return Text.t("Sell %d") % amount
	if asking_junk:
		return Text.t("Yes")
	var short := {"Buy": Text.t("buy"), "Sell": Text.t("sell"), "Sell all junk": Text.t("sell"), "Salvage": Text.t("salvage"), "Reforge": Text.t("reforge"), "Quench": Text.t("quench")}
	return Text.t("craft it") if tabs[tab] == "Craft" else short.get(row["verb"], Text.t(row["verb"]))


## A stack's foot on the card: the gold after, and how many go, a key each
## way and one for all of them, while the counter asks; before it asks, the
## key that sells the lot.
func _foot(row: Dictionary) -> void:
	for name: String in ["fewer", "more_of_it", "all_of_it"]:
		(book.get_node(name) as Control).size = Vector2.ZERO
	if row.is_empty() or tabs[tab] != "Sell" or _stack_count() <= 1:
		return
	var on := sheet("card")
	var m: Dictionary = marks["card"]["sell"]
	var apart := float(m["apart"])
	var after: Dictionary = m["after"]
	var said := word(on, after, Text.t("Gold after"), UiStyle.FADED)
	word(on, _from(after, span(said).y + apart), Text.thousands(GameState.pack.gold + int(row["cost"]) * maxi(1, amount)), UiStyle.INK, true)
	var picker: Dictionary = m["picker"]
	var x := float(picker["box"][0])
	if amount > 0:
		x = _key(on, "Left", "fewer", x) + apart
		x = span(word(on, _from(picker, x), "%d / %d" % [amount, _stack_count()], UiStyle.INK, true)).y + apart
		x = _key(on, "Right", "more_of_it", x) + apart
	var all := Text.t("all") if amount > 0 else Text.t("sell all %d") % _stack_count()
	var ends := span(on.get_node("verb") as Label).x + float(marks["card"]["key"][0])
	var mark: Dictionary = marks["card"]["button"]
	var px := Book.fitting(all, (ends - x - 14.0) * Book.PX, [int(marks["card"]["number"]["size"]) - 3, 16])
	if x + 14.0 + Book.wide(all, px) / Book.PX <= ends:
		var at := x
		x = _key(on, "Z", "all_of_it", x) + apart
		x = span(word(on, {"box": [0, mark["box"][1], 60, mark["box"][3]], "size": px, "align": "left"}, all, UiStyle.FADED, false, Vector2(x, 0))).y
		var place := book.get_node("all_of_it") as Control
		place.size.x = (x - at + 3.0) * Book.PX


## `mark` begun at `x` instead, a sum's width across.
static func _from(mark: Dictionary, x: float) -> Dictionary:
	var out := mark.duplicate(true)
	out["box"][0] = x
	out["box"][2] = 50
	return out


## A key's cap on the card's foot from `x`, and its place `called` for a
## finger round it; gives where it ends.
func _key(on: Control, key: String, called: String, x: float) -> float:
	var y := float(marks["card"]["sell"]["keys"])
	var cap := _cap(key, Vector2(x, y))
	on.add_child(cap)
	var wide := cap.get_combined_minimum_size().x / Book.PX
	var place := book.get_node(called) as Control
	place.position = Vector2(x - 3.0, y - 3.0) * Book.PX
	place.size = Vector2(wide + 6.0, 17.0) * Book.PX
	return x + wide


## The thread from the shelves over the fold, or from the list's row.
func pull(out := 1.0) -> void:
	if tabs[tab] != "Buy" or resting or rows.is_empty():
		super(out)
		return
	var on := sheet("thread")
	Layout.clear(on)
	var layer := "shop/thread_%d" % int(_off_shelf.y)
	_thread(on, layer, Vector2(maxf(0.0, _off_shelf.x - float(paper["places"][layer + ".png"][0])), 0), out, Vector2.RIGHT)


# ---- what E does -----------------------------------------------------------------------

## What all the junk is, in a line: "12 × Forest Herb, Rusty Sword".
static func _lot_line(lot: Dictionary) -> String:
	var parts: Array[String] = []
	for item_id: String in lot["items"]:
		parts.append(Text.count(int(lot["items"][item_id]), Catalog.item_name(item_id)))
	for uid: String in lot["gear"]:
		parts.append(_gear_label(GameState.pack.gear_by_uid(uid)))
	return ", ".join(parts)


## The deal, and the thing on its way over the fold: into the pack, or onto
## the shelves, where this visit's sales wait first.
func _act() -> void:
	if rows.is_empty():
		return
	var gold := GameState.pack.gold
	var picture := icon_of(String(rows[selected].get("icon", "")))
	var buying := tabs[tab] == "Buy"
	var m: Dictionary = marks["shelves"]
	var place := selected % int(m["goods"])
	var columns: Array = m["columns"]
	var good := Vector2(columns[place % columns.size()], m["boards"][place / columns.size()]) if buying else Vector2(columns[0], m["boards"][0])
	var list: Dictionary = marks["list"]
	var row_at := Vector2(list["at"][0], float(list["at"][1]) + maxi(0, selected - first) * float(list["step"]))
	_deal()
	if not _paired() or GameState.pack.gold == gold or picture == null:
		return
	good -= Vector2(24, 16)
	if buying:
		fly(picture, good, SATCHEL if tabs.size() <= int(marks["yours"]["most_tabs"]) else SELL_TAB)
	else:
		fly(picture, row_at, good)


func _deal() -> void:
	var row := rows[selected]
	# The question answered: as many as asked, or all the junk (PIX-336).
	if amount > 0:
		var item_id: String = row["stack"]
		var sold := amount
		amount = 0
		var gold := GameState.trade.sell_item(item_id, sold)
		status.text = Text.t("Sold %s for %dg.") % [Text.count(sold, Catalog.item_name(item_id)), gold] if gold > 0 else "Not for sale."
		Sound.play("sell")
		_refresh()
		return
	if asking_junk:
		asking_junk = false
		status.text = Text.t("Sold the junk for %dg.") % GameState.trade.sell_junk()
		Sound.play("sell")
		_refresh()
		return
	if not row["enabled"]:
		# A recipe says what it lacks (PIX-234); anything else, only no.
		var why: String = row["why_of"].call() if row.has("why_of") else ""
		_tell(why if why != "" else "Not possible right now.")
		Sound.play("ui_deny")
		return
	row["action"].call()
	_refresh()


func _after(ok: bool, done: String, refused: String) -> void:
	status.text = done if ok else refused
	# Coin for a deal, a no for a refusal (PIX-212).
	if ok:
		Sound.play("buy")
	else:
		Sound.play("ui_deny")


func _sold(gold: int) -> void:
	status.text = Text.t("Sold for %dg.") % gold if gold > 0 else "Not for sale."
	if gold > 0:
		Sound.play("sell")


## A craft, unless it would take what a taken delivery needs: then it asks
## first, and the same craft again goes ahead (PIX-206).
func _craft(recipe_id: String, entry: Dictionary) -> void:
	var ask := GameState.questing.ask_before_dip("craft:" + recipe_id, entry["needs"])
	if ask != "":
		status.text = ask
		return
	_crafted(GameState.trade.craft(recipe_id), entry)


func _crafted(result: Dictionary, entry: Dictionary) -> void:
	if not result["made"]:
		var why := Economy.craft_refusal(entry, GameState.pack.items, GameState.hero.jobs, GameState.trade.at_station(entry["job"]["id"]), Town.done_projects(GameState.settlement))
		status.text = why if why != "" else "Not possible right now."
		return
	Sound.play("craft")
	status.text = made_line(result, entry)


## What a craft made, at the counter and the workbench alike (PIX-689: the
## workbench said « Made 1 × Greater Health Potion. », the counter « Made
## Antidote. »), with what the trade learnt.
static func made_line(result: Dictionary, entry: Dictionary) -> String:
	var name := Catalog.item_name(entry["itemId"])
	if int(result["count"]) > 1:
		return (Text.t("A lucky brew: %s! %s") % [Text.count(int(result["count"]), name), result["level_line"]]).strip_edges()
	return (Text.t("Made %s. %s") % [name, result["level_line"]]).strip_edges()


func _empty_note(tab_name: String) -> String:
	match tab_name:
		"Sell":
			return "Nothing to sell. Worn gear stays on your back."
		"Forge":
			return "Bring me steel to work with."
		"Salvage":
			return "Nothing to break down. Worn gear stays on your back."
		"Reforge":
			return "Bring me steel to work with."
	return "Nothing here yet."


static func _gear_label(instance: Dictionary) -> String:
	var bonus: int = instance["bonus"]
	return InventoryState.gear_name(instance) + (" +%d" % bonus if bonus > 0 else "")


## An improvement's card at the Home tab (PIX-628): its step and name, the
## house it needs, what it changes in the house and what it gives; once
## whole, the last step's.
static func _describe_improvement(id: String) -> String:
	var house := GameState.household
	var step := house.next_step(id)
	var whole := step.is_empty()
	if whole:
		step = Town.improvement_step(id, house.improved(id))
	var entry: Dictionary = Town.improvements().filter(func(each: Dictionary) -> bool: return each["id"] == id)[0]
	var lines: Array[String] = [
		Text.t("%s, step %d of %d") % [String(entry["name"]), int(step["step"]), entry["steps"].size()],
		Text.t("House: %s or bigger") % Town.house_tier_name(int(step["tier"])),
		Text.t("In the house: %s") % _lowered(String(step["changes"])),
		Text.t("Gives: %s") % _lowered(String(step["gives"])),
	]
	if whole:
		lines.append(Text.t("Done: there's nothing more to add there."))
	return "\n\n".join(lines)


## A sentence carried on after a label's colon: its first letter small.
static func _lowered(sentence: String) -> String:
	return sentence.left(1).to_lower() + sentence.substr(1)


## Name, flavor and the numbers that matter, for the card at the other tabs.
static func _describe(item_id: String, instance := {}) -> String:
	var item := Catalog.item(item_id)
	var lines: Array[String] = [
		_gear_label(instance) if not instance.is_empty() else String(item["name"]),
		String(item.get("description", "")),
	]
	lines.append_array(_lines(item_id, instance))
	return "\n".join(lines)


## What a tempering would make of the piece, under its words (PIX-543: the
## card said "Temper +1" and not of what), as the Stats sheet says "With a
## point:"; nothing for a piece with no number the forge raises.
static func _tempered(instance: Dictionary) -> String:
	var item := Catalog.item(instance["itemId"])
	var after: int = int(instance.get("bonus", 0)) + int(instance.get("deepBonus", 0)) + 1
	var parts: Array[String] = []
	if item.has("damage"):
		parts.append(Text.t("Damage %d") % (int(item["damage"]) + after))
	if item.has("armor"):
		parts.append(Text.t("Armour %d") % (int(item["armor"]) + after))
	return "" if parts.is_empty() else "\n\n" + Text.t("Tempered: %s") % ", ".join(parts)


## The numbers that matter, a line each.
static func _lines(item_id: String, instance := {}) -> Array[String]:
	var item := Catalog.item(item_id)
	var lines: Array[String] = []
	# The forge's bonus and the deep's (PIX-218).
	var bonus: int = int(instance.get("bonus", 0)) + int(instance.get("deepBonus", 0))
	if item.has("damage"):
		lines.append(Text.t("Damage %d") % (int(item["damage"]) + bonus))
		# What it hits with (PIX-183): the stat a swing of it adds.
		lines.append(Text.t("Scales with %s") % Text.t(Skills.ABBR.get(String(item.get("scaling", "strength")), "STR")))
	if item.has("armor"):
		lines.append(Text.t("Armour %d") % (int(item["armor"]) + bonus))
	for stat: String in item.get("grants", {}):
		lines.append("+%d %s" % [item["grants"][stat], Text.t(Skills.ABBR.get(stat, stat))])
	if not InventoryState.shown_affixes(instance).is_empty():
		lines.append(InventoryState.affix_line(instance))
	# A set piece says its set and what wearing more of it gives (PIX-166).
	if item.has("set"):
		lines.append(Catalog.set_line(item["set"], int(GameState.pack.set_counts().get(item["set"], 0))))
	# A City showpiece's rule of its own (PIX-376).
	if item.has("perk"):
		lines.append(String(item["perk"]))
	# What it changes in play (PIX-621): its quirk, in a line.
	if InventoryState.quirk_line(item_id, instance) != "":
		lines.append(InventoryState.quirk_line(item_id, instance))
	if item.has("restoreHp"):
		lines.append(Text.t("Restores %d HP") % GameState.upkeep.hp_restore(item))
	if item.has("restoreMp"):
		# The hero's own bar's name (PIX-689: a warrior's EN read MP).
		lines.append(Text.t("Restores %d %s") % [item["restoreMp"], Skills.resource_label(GameState.hero.role_id)])
	lines.append(Text.t("Weight %d") % item["weight"])
	return lines


## A recipe's card: what it makes, what it needs against what the pack
## holds, where a missing one comes from, the trade level it takes and the
## hero's. The counter's Craft tab and the workbench's (PIX-630) say it.
static func describe_recipe(entry: Dictionary) -> String:
	var lines: Array[String] = [_describe(entry["itemId"]), "", Text.t("Needs:")]
	for need: String in entry["needs"]:
		var have := Catalog.held(GameState.pack.items, need)
		# As the pack's Craft tab counts them, the count held to the name (PIX-484).
		lines.append("  %s" % Catalog.item_name(need) + char(0xa0) + "%d/%d" % [mini(have, entry["needs"][need]), entry["needs"][need]])
		# Where a missing one comes from (PIX-143).
		if have < int(entry["needs"][need]):
			var sources := Economy.material_sources(need, GameState.town_tier(), GameState.trade.stock_stage())
			if not sources.is_empty():
				lines.append("    " + String(sources[0]["text"]))
	var job: String = entry["job"]["id"]
	lines.append(Text.t("%s level %d") % [Economy.job_name(job), entry["job"]["level"]])
	lines.append(Text.t("You: %s") % Economy.job_line(GameState.hero.jobs, job))
	return "\n".join(lines)

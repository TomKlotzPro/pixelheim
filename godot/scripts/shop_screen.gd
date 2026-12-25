class_name ShopScreen
extends Screen
## areas: trade
## A keeper's counter (talk to anyone in a shop): Buy, Sell, the Forge at the
## smithy, and Craft at the forge and the cauldron. Crafting lives in the web
## game's pack screen; until the UI suite brings that screen (PIX-127) the
## stations offer it here, and E at a forge, an anvil or a cauldron opens the
## counter on Craft (PIX-234).
## Buy and Sell lie open side by side (PIX-336): the shop's goods on the
## left, the pack on the right, and between them the chosen thing's card -
## its numbers against what's worn there (green up, red down), the hero
## wearing it, its price and the gold after. Junk is marked and sold in one
## go, a stack asks how many, and this visit's sales wait on a buyback shelf
## at what they fetched until the counter closes. A/D switch tabs (Buy is
## the left list, Sell the right), W/S choose, E acts, Z sells a stack (how
## many asked), Esc closes; everything is clickable too. Pauses the world
## while open.

## Where things stand on the 1280x720 canvas (PIX-336). Buy and Sell: the
## goods, the card, the pack. The other tabs: their list across the left
## two, the card at the right. Between the title's margins, a gap apart
## (PIX-388: the screens' pages alike).
const GOODS := Rect2(80, 136, 368, 500)
const CARD := Rect2(464, 136, 352, 500)
const PACK := Rect2(832, 136, 368, 500)
const WIDE := Rect2(80, 136, 736, 500)
const SIDE := Rect2(832, 136, 368, 500)
## A page's margin round its list (the screens' inset, clear of the kit's
## frame: PIX-388), the heading's room over it, and the room a list leaves
## its scrollbar.
const INSET := UiStyle.INSET
const HEADED := INSET + 28
const BAR := 16.0
## The card's padding inside its frame.
const PADDING := UiStyle.INSET
## A tab, standing on the pages' top edge.
const TAB_HEIGHT := 36.0
const TAB_GAP := 4.0
## The most of a wide row a tag or a price takes before it wraps, so the
## name beside it keeps room.
const NOTE_SHARE := 0.4
## The tabs that lie open together: Buy the left list, Sell the right.
const PAIRED := ["Buy", "Sell"]

var shop_id := ""
var tabs: Array[String] = []
var tab := 0
## The tab it opens on, by name: E at a forge or a cauldron opens the
## counter on its Craft tab (PIX-234). The first tab when it has none such.
var start_tab := ""
## Over the counter: a trader's word on what you've done (PIX-443), else the
## shop's own greeting.
var greeting := ""
var selected := 0
## No row chosen yet, as the counter opens (PIX-486): the first E, or up or
## down, only chooses one, as a question's answers wait (PIX-215), so the E
## that read a talk at any pace buys nothing.
var resting := true
## Where each tab's choice stood: Buy and Sell keep theirs across A/D.
var _chosen := {}
## What each tab's choice was, by its row's `key` (PIX-570): a sale shelves
## a buy-back row over the goods, and the place alone then lit another
## thing, which the next E bought. The place serves once the thing is gone.
var _kept := {}
var rows: Array[Dictionary] = []
var tab_buttons: Array[Button] = []
var footer: HBoxContainer
## The left and right pages, their headings, scrolling windows and lists.
var pages: Array[Panel] = []
var headings: Array[Label] = []
var scrolls: Array[ScrollContainer] = []
## The card's window (PIX-214): while its words run past it the footer
## names the keys that page it (PIX-483).
var about: ScrollContainer
var lists: Array[VBoxContainer] = []
var card: PanelContainer
var card_head: HBoxContainer
var card_icon: TextureRect
var card_name: Label
## The hero wearing the chosen piece, beside its numbers against what's worn.
var card_body: BoxContainer
var card_doll: PanelContainer
var card_numbers: VBoxContainer
## What's worn there, the set, and the like, under the numbers.
var card_extra: Label
var detail: Label
var price_row: HBoxContainer
var after_row: HBoxContainer
var picker: HFlowContainer
var picked: Label
var act_button: Button
var other_button: Button
var purse: HBoxContainer
var status: Label
## How many of the chosen stack E sells while the counter asks (PIX-336);
## 0 when it isn't asking.
var amount := 0
## Whether E sells all the junk, asked once with its sum.
var asking_junk := false


func _open() -> void:
	layer = 5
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

	dim()
	if greeting == "":
		greeting = shop["greeting"]
	var title := UiStyle.title(shop["keeper"])
	var said := UiStyle.label(greeting, 14, UiStyle.DUSK, Vector2(80, 66))
	# The keeper stands behind their counter: the tabs and the page's edge,
	# drawn after, are before them.
	var face := Faces.shown(String(shop["sprite"]), greeting)
	if face != null:
		face.position = Vector2(GOODS.position.x, GOODS.position.y + 2 - face.custom_minimum_size.y)
		add_child(face)
		title.position.x += face.custom_minimum_size.x + 12
		said.position.x = title.position.x
	purse = UiStyle.purse(0, 18)
	purse.position = Vector2(1060, 20)
	# What runs past the pages (Vex's longest, in French) takes a second row,
	# short of the purse, the name and the words a row up for it.
	if said.position.x + Layout.words_width(said) > PACK.end.x:
		Layout.hugging(Layout.wrapped(said, purse.position.x - UiStyle.GAP - said.position.x))
		title.position.y -= 22
		said.position.y -= 25
	add_child(title)
	add_child(said)
	add_child(purse)

	# One strip from the first page's corner (PIX-565), where `_place` stands
	# them, the same on every tab.
	var tab_row := Control.new()
	tab_row.position.y = GOODS.position.y - TAB_HEIGHT
	tab_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for index in tabs.size():
		var button := UiStyle.button(tabs[index], switch.bind(index))
		tab_buttons.append(button)
		tab_row.add_child(button)
	add_child(tab_row)

	# Two pages: the goods (or a tab's list) and the pack. In a frame of their
	# own, which the entrance eases in (UiStyle.enter) while _place moves
	# what's in it: a tab changed as the screen rose left the card where it
	# rose to.
	var frame := Control.new()
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(frame)
	for side in 2:
		var page := UiStyle.page(GOODS)
		pages.append(page)
		frame.add_child(page)
		var heading := UiStyle.heading("In stock" if side == 0 else "Your pack", 14, UiStyle.INK)
		headings.append(heading)
		frame.add_child(heading)
		var scroll := ScrollContainer.new()
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scrolls.append(scroll)
		frame.add_child(scroll)
		var list := VBoxContainer.new()
		list.add_theme_constant_override("separation", 4)
		lists.append(list)
		scroll.add_child(list)

	# The card: what's chosen, then what just happened and what E does.
	card = PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiStyle.window(PADDING))
	frame.add_child(card)
	var inside := VBoxContainer.new()
	inside.add_theme_constant_override("separation", 8)
	card.add_child(inside)
	# What the card says scrolls when large text runs it long (PIX-214).
	about = ScrollContainer.new()
	about.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	about.size_flags_vertical = Control.SIZE_EXPAND_FILL
	about.get_v_scroll_bar().changed.connect(_set_footer)
	inside.add_child(Layout.lined(about))
	var info := VBoxContainer.new()
	info.add_theme_constant_override("separation", 8)
	about.add_child(Layout.beside_bar(info))
	card_head = HBoxContainer.new()
	card_head.add_theme_constant_override("separation", 10)
	info.add_child(card_head)
	card_icon = TextureRect.new()
	card_icon.custom_minimum_size = Vector2(48, 48)
	card_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	card_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	card_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	card_head.add_child(card_icon)
	# Reading size as its lines are (PIX-543: "Weight 1" stood larger than the name).
	card_name = UiStyle.strong("", UiStyle.reading(16), UiStyle.INK)
	card_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card_name.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	card_head.add_child(card_name)
	# Every word on the card is reading (PIX-484: only the flavour line grew
	# with Large reading text, twice the size of the lines round it); the
	# numbers then stand under the hero, having no room beside.
	card_body = BoxContainer.new()
	card_body.vertical = GameState.settings.large_text
	card_body.add_theme_constant_override("separation", 12)
	info.add_child(card_body)
	card_doll = PanelContainer.new()
	card_doll.custom_minimum_size = Vector2(104, 104)
	card_doll.add_theme_stylebox_override("panel", UiStyle.box(UiStyle.CARD, UiStyle.RIM, 4))
	card_doll.add_child(Control.new())
	card_body.add_child(card_doll)
	card_numbers = VBoxContainer.new()
	card_numbers.add_theme_constant_override("separation", 2)
	card_numbers.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card_numbers.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	card_body.add_child(card_numbers)
	card_extra = UiStyle.label("", UiStyle.reading(14), UiStyle.INK)
	card_extra.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(card_extra)
	# Large text reaches the counter's words too (PIX-214).
	detail = UiStyle.label("", UiStyle.reading(14), UiStyle.INK)
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(detail)
	price_row = HBoxContainer.new()
	after_row = HBoxContainer.new()
	for row: HBoxContainer in [price_row, after_row]:
		row.add_theme_constant_override("separation", 10)
		# Over the keys, out of what scrolls (PIX-543: in Large reading text
		# the price and the gold after were a page down, and E bought unseen).
		inside.add_child(row)
	# How many of a stack (PIX-336): a key and a plank each way, all of it.
	picker = Layout.flow(8)
	picker.add_child(UiStyle.button("-", func() -> void: _pick(amount - 1), "{key:move_left}"))
	picked = UiStyle.strong("", 16, UiStyle.INK)
	picked.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	picker.add_child(picked)
	picker.add_child(UiStyle.button("+", func() -> void: _pick(amount + 1), "{key:move_right}"))
	picker.add_child(UiStyle.button("All", func() -> void: _pick(_stack_count()), "Z"))
	inside.add_child(picker)
	# Two lines on the card when a recipe lacks a lot (PIX-234), not one
	# running off it; as big as the card's words with Large reading text
	# (PIX-639: it stayed small under them).
	status = UiStyle.label("", UiStyle.reading(14), UiStyle.LAMP)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inside.add_child(status)
	var actions := Layout.flow(10)
	inside.add_child(actions)
	act_button = UiStyle.button("", _act)
	actions.add_child(act_button)
	# A stack sells whole (Z) and a question is put down (Esc), for the
	# mouse too.
	other_button = UiStyle.button("", _other)
	actions.add_child(other_button)

	_set_footer()
	if collected > 0:
		status.text = Text.t("%s hands you the till: +%d gold.") % [String(shop.get("keeper", "")), collected]
	# A keeper who sells their business explains deeds once (PIX-179).
	if Town.deeds().has(GameState.world.map_id) and get_tree().current_scene.has_method("hint"):
		get_tree().current_scene.hud.hint("deed")
	_refresh()


func _command(event: InputEvent) -> Callable:
	# The card pages whatever it asks: the price stands over the keys, out of
	# what scrolls.
	var command := Layout.paging(about, event)
	if command.is_valid():
		return command
	# A question asked (how many, all the junk): E answers, Esc puts it down.
	if amount > 0 or asking_junk:
		if event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu"):
			return _cancel
		if event.is_action_pressed("interact"):
			return _act
		if amount > 0 and (event.is_action_pressed("move_right") or event.is_action_pressed("move_up")):
			return _pick.bind(amount + 1)
		if amount > 0 and (event.is_action_pressed("move_left") or event.is_action_pressed("move_down")):
			return _pick.bind(amount - 1)
		if amount > 0 and event.is_action_pressed("drop_all"):
			return _pick.bind(_stack_count())
		return Callable()
	if resting:
		for action: String in ["move_up", "move_down", "interact"]:
			if event.is_action_pressed(action):
				return _select.bind(selected)
	if event.is_action_pressed("move_left"):
		command = switch.bind(tab - 1)
	elif event.is_action_pressed("move_right"):
		command = switch.bind(tab + 1)
	elif event.is_action_pressed("move_up"):
		command = _select.bind(selected - 1)
	elif event.is_action_pressed("move_down"):
		command = _select.bind(selected + 1)
	elif event.is_action_pressed("interact"):
		command = _act
	elif event.is_action_pressed("drop_all") and not rows.is_empty() and rows[selected].has("stack"):
		command = _ask.bind(_stack_count())
	return command


## Selling a stack asks how many first (PIX-336), from `count`.
func _ask(count: int) -> void:
	amount = Trade.stack_amount(count, _stack_count())
	status.text = ""
	_refresh()


func _pick(count: int) -> void:
	if amount > 0:
		amount = Trade.stack_amount(count, _stack_count())
		_refresh()


## The chosen stack's size, 0 when the row isn't a stack.
func _stack_count() -> int:
	return int(GameState.pack.items.get(rows[selected].get("stack", ""), 0)) if not rows.is_empty() else 0


## The question put down, nothing sold.
func _cancel() -> void:
	amount = 0
	asking_junk = false
	status.text = ""
	_refresh()


## The second plank: put a question down, or ask for the whole stack.
func _other() -> void:
	if amount > 0 or asking_junk:
		_cancel()
	elif not rows.is_empty() and rows[selected].has("stack"):
		_ask(_stack_count())


func switch(index: int) -> void:
	_chosen[tabs[tab]] = selected
	tab = wrapi(index, 0, tabs.size())
	selected = int(_chosen.get(tabs[tab], 0))
	resting = false
	about.scroll_vertical = 0
	amount = 0
	asking_junk = false
	status.text = ""
	_set_footer()
	_refresh()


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
			"Reforge": Text.t("reforge"), "Quench": Text.t("quench"), "Craft": Text.t("craft"), "Home": Text.t("buy")}[tabs[tab]]
		var stack := not resting and not rows.is_empty() and rows[selected].has("stack")
		line = "{key:move_left}/{key:move_right}  tabs      " + ("" if rows.is_empty() else "{key:move_up}/{key:move_down}  choose      ") + ("" if resting or rows.is_empty() else "{key:interact}  " + verb + "      ") + ("Z  sell a stack      " if stack else "") + "Esc  close"
	footer = UiStyle.refooted(self, footer, Layout.footer_for(about, line))


func _hands_changed() -> void:
	_set_footer()


## Past either end is the other (PIX-571), as the pack's Craft tab, Options
## and Saves turn. What the card said of the row left goes with it ("Still
## missing: 1 × Marsh Reed." stood under the next recipe).
func _select(index: int) -> void:
	if rows.is_empty():
		return
	index = wrapi(index, 0, rows.size())
	if index != selected:
		status.text = ""
	selected = index
	_kept.erase(tabs[tab])
	resting = false
	about.scroll_vertical = 0
	amount = 0
	asking_junk = false
	_refresh()


## Whether Buy and Sell lie open: the goods beside the pack.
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


func _refresh() -> void:
	for index in tab_buttons.size():
		UiStyle.tab_button(tab_buttons[index], index == tab)
	UiStyle.purse_set(purse, GameState.pack.gold)
	_place()
	rows = _rows_for(tabs[tab])
	var kept := rows.find_custom(func(row: Dictionary) -> bool: return row["key"] == _kept.get(tabs[tab], ""))
	selected = kept if kept >= 0 else clampi(selected, 0, maxi(0, rows.size() - 1))
	if not resting and not rows.is_empty():
		_kept[tabs[tab]] = rows[selected]["key"]
	# The chosen tab's list, and at Buy and Sell the other beside it.
	var side := 1 if tabs[tab] == "Sell" else 0
	_fill(side, tabs[tab], rows, -1 if resting else selected)
	if _paired():
		var other: String = PAIRED[1 - side]
		_fill(1 - side, other, _rows_for(other), -1)
	# No row chosen yet (PIX-486): the card says so, not a blank page.
	_show({} if rows.is_empty() else {"detail": Text.t("Choose something to see what it is.")} if resting else rows[selected])
	if not rows.is_empty():
		# Deferred until layout. Old rows leave the list at once on refresh, so
		# looking the row up by index then always finds the current one.
		# Held by id (PIX-503's rule): a screen freed before the frame's end (a
		# test's autofree, a quick close) is skipped, not read after free.
		ShopScreen._reveal.bind(get_instance_id(), side, selected).call_deferred()
	_set_footer()


## Scrolls the chosen row into sight once laid out, if the screen still is.
static func _reveal(id: int, side: int, index: int) -> void:
	var screen := instance_from_id(id) as ShopScreen
	if screen == null or index >= screen.lists[side].get_child_count():
		return
	screen.scrolls[side].ensure_control_visible(screen.lists[side].get_child(index) as Control)


## The pages, lists and card where this tab has them: Buy and Sell three
## columns, the others a wide list and the card.
func _place() -> void:
	var paired := _paired()
	var rects := [GOODS, PACK] if paired else [WIDE, SIDE]
	# One strip, each tab touching the one before, whatever pages lie under
	# it (PIX-565: kept to a page's edge at Buy and Sell, PIX-543, Hilda's
	# five broke in two there and jumped sideways from tab to tab).
	var x := GOODS.position.x + INSET
	for button in tab_buttons:
		button.position = Vector2(x, 0)
		button.size = Vector2(button.get_combined_minimum_size().x, TAB_HEIGHT)
		x += button.size.x + TAB_GAP
	for side in 2:
		var rect: Rect2 = rects[side]
		pages[side].position = rect.position
		pages[side].size = rect.size
		headings[side].position = rect.position + Vector2(INSET, INSET - 6)
		var top := HEADED if paired else INSET
		var room := Vector2(rect.size.x - 2 * INSET, rect.size.y - top - INSET)
		scrolls[side].position = rect.position + Vector2(INSET, top)
		scrolls[side].custom_minimum_size = room
		scrolls[side].size = room
		lists[side].custom_minimum_size = Vector2(room.x - BAR, 0)
		pages[side].visible = paired or side == 0
		scrolls[side].visible = pages[side].visible
		headings[side].visible = paired
	# Without a pack beside it, the card stands where the pack would.
	var at := CARD if paired else SIDE
	card.position = at.position
	card.custom_minimum_size = at.size
	card.size = at.size
	var width := at.size.x - 2 * PADDING
	for words: Label in [card_extra, detail, status]:
		words.custom_minimum_size.x = width - BAR
	card_name.custom_minimum_size.x = width - BAR - 58
	headings[0].add_theme_color_override("font_color", UiStyle.INK if tabs[tab] == "Buy" else UiStyle.FADED)
	headings[1].add_theme_color_override("font_color", UiStyle.INK if tabs[tab] == "Sell" else UiStyle.FADED)


## A list's rows, `chosen` lit (-1: none, the list beside the chosen one).
func _fill(side: int, tab_name: String, list_rows: Array[Dictionary], chosen: int) -> void:
	var list := lists[side]
	Layout.clear(list)
	if list_rows.is_empty():
		list.add_child(Layout.wrapped(UiStyle.label(_empty_note(tab_name), 14, UiStyle.FADED), list.custom_minimum_size.x))
	for index in list_rows.size():
		list.add_child(_row(list_rows[index], index == chosen, tab_name, index))
	# The window ends on a whole row (PIX-571, as PIX-543 gave the pack): as
	# many rows as its page has room for, by the height the first one asks
	# for, so the last isn't cut through its name. Set here, before the
	# frame lays the list out: the chosen row is then scrolled into a
	# window of that height. A page that holds every row keeps its room.
	var room := scrolls[side].custom_minimum_size.y
	var gap := list.get_theme_constant("separation")
	var step := (list.get_child(0) as Control).get_combined_minimum_size().y + gap
	if list.get_combined_minimum_size().y > room:
		scrolls[side].custom_minimum_size.y = 0
		scrolls[side].size.y = maxf(1.0, floorf((room + gap) / step)) * step - gap


func _row(row: Dictionary, chosen: bool, tab_name: String, index: int) -> Control:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiStyle.box(
		UiStyle.CARD if chosen else Color(UiStyle.CARD, 0.5), UiStyle.LAMP if chosen else UiStyle.RIM, 8
	))
	panel.gui_input.connect(_on_row_input.bind(tab_name, index))
	var line := HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override("separation", 10)
	panel.add_child(line)
	# The item's own icon, as in the pack; a deed's is a paper (PIX-444).
	if row.has("icon"):
		var icon := TextureRect.new()
		icon.texture = ItemIcons.texture(row["icon"])
		icon.custom_minimum_size = Vector2(32, 32)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.modulate.a = 1.0 if row["enabled"] else 0.55
		line.add_child(icon)
	# The name gives way to an ellipsis (the card reads it whole); fine and
	# epic pieces in their ink, as in the pack.
	var name := UiStyle.label(row["label"], 16, _ink(row) if row["enabled"] else UiStyle.FADED)
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Layout.ellipsis(name)
	# A price you can't pay greyed (PIX-336), the coin as everywhere.
	var money: Array[Control] = []
	if row.has("cost"):
		var coins := UiStyle.purse(int(row["cost"]), 16, UiStyle.INK if row["enabled"] else UiStyle.FADED)
		coins.modulate.a = 1.0 if row["enabled"] else 0.55
		money.append(coins)
	if row.get("price", "") != "":
		# Payable in ink, never the red of "Short by" (PIX-614).
		money.append(UiStyle.label(row["price"], 16, UiStyle.INK if row["enabled"] else UiStyle.FADED))
	var marks: Array[Control] = []
	if int(row.get("count", 1)) > 1:
		marks.append(UiStyle.label("x%d" % row["count"], 16, UiStyle.INK))
	if row.get("tag", "") != "":
		marks.append(UiStyle.label(row["tag"], 16, UiStyle.FADED))
	if _paired():
		# Two lines in a narrow list: the name over its price and marks.
		var words := VBoxContainer.new()
		words.mouse_filter = Control.MOUSE_FILTER_IGNORE
		words.add_theme_constant_override("separation", 0)
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.add_child(name)
		var under := HBoxContainer.new()
		under.mouse_filter = Control.MOUSE_FILTER_IGNORE
		under.add_theme_constant_override("separation", 12)
		for note in money + marks:
			under.add_child(note)
		# The last mark gives way when the line runs long (French).
		var last: Control = (money + marks)[-1] if not (money + marks).is_empty() else null
		if last is Label:
			Layout.ellipsis(last as Label)
			last.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.add_child(under)
		line.add_child(words)
		return panel
	# One line in a wide list: the tag and the price keep their words,
	# wrapping when they'd take more than a share of the row: a deep piece's
	# French name with its price ran the Forge's rows 200 px past the page
	# (PIX-298).
	line.add_child(name)
	for note in marks + money:
		if note is Label:
			(note as Label).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			Layout.narrowed(note as Label, NOTE_SHARE * lists[0].custom_minimum_size.x)
		note.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_child(note)
	return panel


## Fine and epic pieces in their ink, the rest in ink.
static func _ink(row: Dictionary) -> Color:
	match String(row.get("piece", {}).get("rarity", "")):
		"fine":
			return UiStyle.FINE
		"epic":
			return UiStyle.EPIC
	return UiStyle.INK


## The card for the chosen row: at Buy and Sell what it is, the hero
## wearing it, its numbers against what's worn, its price and the gold
## after (PIX-336); at the other tabs what it is in a few lines.
func _show(row: Dictionary) -> void:
	var paired := _paired()
	var gold := GameState.pack.gold
	var item_id: String = row.get("item_id", "")
	var icon: String = row.get("icon", "")
	var piece: Dictionary = row.get("piece", {})
	card_head.visible = paired and row.has("label")
	card_icon.texture = ItemIcons.texture(icon) if icon != "" else null
	card_icon.visible = icon != ""
	card_name.text = String(row.get("label", ""))
	card_name.add_theme_color_override("font_color", _ink(row))
	card_body.visible = paired and not piece.is_empty()
	card_extra.visible = false
	price_row.visible = paired and row.has("cost")
	after_row.visible = price_row.visible
	picker.visible = amount > 0
	# At the other tabs the whole of it in ink; at Buy and Sell what it is, faded under its numbers.
	detail.add_theme_color_override("font_color", UiStyle.FADED if paired else UiStyle.INK)
	if not paired:
		detail.text = Layout.hanging(detail, row["detail_of"].call() if row.has("detail_of") else row.get("detail", ""))
	else:
		detail.text = row.get("detail", row.get("words", ""))
		var extra: Array[String] = []
		if not piece.is_empty():
			_dress(item_id)
			extra.append(_numbers(item_id, piece))
		elif item_id != "":
			Layout.clear(card_numbers)
			extra.append_array(_lines(item_id))
		if row.has("lot"):
			extra.append(_lot_line(row["lot"]))
		if row.get("junk", "") != "":
			extra.append(row["junk"])
		card_extra.text = "\n".join(extra)
		card_extra.visible = card_extra.text != ""
		if row.has("cost"):
			# What the counter pays, for as many as asked.
			var buying := tabs[tab] == "Buy"
			var each := int(row["cost"])
			var sum := each * maxi(1, amount)
			var short := sum - gold if buying else 0
			_coins(price_row, "Price" if buying else ("Pays each" if int(row.get("count", 1)) > 1 and amount == 0 else "Pays"), sum, UiStyle.INK if short <= 0 else UiStyle.FADED)
			if short > 0:
				_coins(after_row, "Short by", short, UiStyle.LAMP)
			else:
				_coins(after_row, "Gold after", gold - sum if buying else gold + sum, UiStyle.INK)
		picked.text = "%d / %d" % [amount, _stack_count()]
	detail.visible = detail.text != ""
	act_button.visible = row.has("label")
	var verb: String = Text.t(row.get("verb", ""))
	if amount > 0:
		verb = Text.t("Sell %d") % amount
	elif asking_junk:
		verb = Text.t("Yes")
	UiStyle.button_keyed(act_button, "{key:interact}", verb)
	act_button.disabled = not row.get("enabled", false)
	var stacked := _stack_count()
	other_button.visible = amount > 0 or asking_junk or stacked > 1
	if amount > 0 or asking_junk:
		UiStyle.button_keyed(other_button, "Esc", Text.t("Keep"))
	else:
		UiStyle.button_keyed(other_button, "Z", Text.t("Sell all %d") % stacked)
	if asking_junk:
		status.text = Text.t("Sell all of it?")
	status.visible = status.text != ""


## The hero wearing `item_id` on the card's plinth: the Inventory's paper
## doll, the piece put on (PIX-336).
func _dress(item_id: String) -> void:
	var holder: Control = card_doll.get_child(0)
	Layout.clear(holder)
	var art := GameState.upkeep.hero_art({String(Catalog.item(item_id).get("slot", "")): item_id})
	var figure := AnimatedSprite2D.new()
	figure.sprite_frames = PunyArt.frames(art)
	figure.self_modulate = art["tint"]
	figure.scale = Vector2(3, 3)
	# The plinth's middle, inside its 6 px rim.
	figure.position = card_doll.custom_minimum_size / 2.0 - Vector2(6, 6)
	figure.play(PunyArt.pick(figure.sprite_frames, "idle", "down"))
	holder.add_child(figure)


## The piece's numbers beside the doll, each against what wearing it would
## take off: a green arrow up, a red one down. Returns the line naming what
## it's set against, and what else the piece says (its stat, its set).
func _numbers(item_id: String, piece: Dictionary) -> String:
	Layout.clear(card_numbers)
	var worn := GameState.trade.worn_against(item_id)
	var mine := Trade.numbers(piece)
	var steps := Trade.compare(piece, worn)
	for key: String in steps:
		card_numbers.add_child(number_line(key, int(mine.get(key, 0)), int(steps[key])))
	var item := Catalog.item(item_id)
	var lines: Array[String] = [Text.t("Worn: %s") % InventoryState.gear_name(worn) if not worn.is_empty() else Text.t("Worn: nothing there")]
	if item.has("damage"):
		lines.append(Text.t("Scales with %s") % Text.t(Skills.ABBR.get(String(item.get("scaling", "strength")), "STR")))
	if item.has("set"):
		lines.append(Catalog.set_line(item["set"], int(GameState.pack.set_counts().get(item["set"], 0))))
	if item.has("perk"):
		lines.append(String(item["perk"]))
	if InventoryState.quirk_line(item_id) != "":
		lines.append(InventoryState.quirk_line(item_id))
	return "\n".join(lines)


## One of a piece's numbers (`key` of Trade.COMPARED) and how far up or down
## it goes from what's worn: the card's, and the pack's under its list.
static func number_line(key: String, value: int, step: int) -> HBoxContainer:
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 6)
	# Each number its stat's icon, as the pack's doll shows them (PIX-626).
	var art := StatBlock.icon({"damage": "attack"}.get(key, key))
	art.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(art)
	var said := Text.t("Damage %d") % value if key == "damage" else (Text.t("Armour %d") % value if key == "armor" else "+%d %s" % [value, Text.t(Skills.ABBR.get(key, key))])
	line.add_child(UiStyle.label(said, UiStyle.reading(14), UiStyle.INK))
	if step != 0:
		line.add_child(UiStyle.trend(step > 0))
		line.add_child(UiStyle.label("+%d" % step if step > 0 else str(step), UiStyle.reading(14), UiStyle.GAIN if step > 0 else UiStyle.LAMP))
	return line


## What all the junk is, in a line: "12 × Forest Herb, Rusty Sword".
static func _lot_line(lot: Dictionary) -> String:
	var parts: Array[String] = []
	for item_id: String in lot["items"]:
		parts.append(Text.count(int(lot["items"][item_id]), Catalog.item_name(item_id)))
	for uid: String in lot["gear"]:
		parts.append(_gear_label(GameState.pack.gear_by_uid(uid)))
	return ", ".join(parts)


## A price line on the card: its words, then the coin and the sum.
static func _coins(row: HBoxContainer, words: String, sum: int, color: Color) -> void:
	Layout.clear(row)
	var said := UiStyle.label(words, UiStyle.reading(14), UiStyle.FADED)
	said.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(said)
	row.add_child(UiStyle.purse(sum, UiStyle.reading(16), color))


func _on_row_input(event: InputEvent, tab_name: String, index: int) -> void:
	var click := event as InputEventMouseButton
	if click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
		# A row of the list beside the chosen one: its tab first.
		if tab_name != tabs[tab]:
			switch(tabs.find(tab_name))
			_select(index)
		elif click.double_click and index == selected:
			_act()
		else:
			_select(index)


func _act() -> void:
	if rows.is_empty():
		return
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
		status.text = why if why != "" else "Not possible right now."
		# Shown now, under the row it is about (PIX-571: unseen until the
		# next row was chosen, it then stood under that one's card).
		status.visible = true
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

class_name ShopScreen
extends GoodsPage
## areas: trade
## A keeper's counter, a page of the courier's book (GoodsPage), for anyone
## who sells: their face over the counter and what they say, their goods on
## the shelves (ShopShelves), and across the fold the pack and the chosen
## thing's card. What it deals in is its tabs, each a script of its own
## (`counters`): Buy and Sell lie open together, the shelves and the pack; at
## a trade's tab the shelves are the bench. This is the page they share: the
## list, the card, what the keeper says, the keys and the mouse.
## A/D turn the tabs, as on every page, and W/S choose: on the shelves down a
## column, then the next. E acts, Z sells a stack (how many asked), Esc closes; everything
## takes the mouse or a finger. Pauses the world while open.

## The tabs that lie open together: Buy the shelves, Sell the pack.
const PAIRED := ["Buy", "Sell"]
## What hangs beside each keeper, and their awning; the others' by what they sell.
const FRONTS := {
	"odo": ["herbs", "red"], "smith": ["shoe", "blue"], "alchemist": ["flask", "green"], "chandler": ["herbs", "ochre"],
	"quartermaster": ["shoe", "ochre"], "sutler": ["shoe", "green"], "caravan": ["shoe", "red"], "market_fish": ["herbs", "blue"],
	"market_caravan": ["flask", "ochre"], "market_curios": ["flask", "blue"], "market_spice": ["herbs", "ochre"],
	"night_oven": ["herbs", "ochre"], "back_room": ["flask", "ochre"],
}
## Where a bought thing flies: the satchel over the list, or with more tabs
## than leave it room, the Sell tab's.
const SATCHEL := Vector2(339, 10)
const SELL_TAB := Vector2(251, 6)
## A till counted out: from the keeper's hand, so many coins, each so long after the
## one before it.
const HAND := Vector2(150, 62)
const COINS := 6
const COIN_S := 0.08
## Where the shelves take the mouse or a finger, in the art's pixels.
const SHELVES := Rect2(18, 78, 188, 134)

## Every tab a counter can have, in the order they stand: a new one is its
## script in scripts/counters/ and its line here.
var counters: Dictionary[String, CounterTab] = {
	"Buy": BuyTab.new(self),
	"Sell": SellTab.new(self),
	"Forge": ForgeTab.new(self),
	"Salvage": SalvageTab.new(self),
	"Reforge": ReforgeTab.new(self),
	"Quench": QuenchTab.new(self),
	"Craft": CraftTab.new(self),
	"Home": HomeTab.new(self),
	"Lean": LeanTab.new(self),
}
## Sell's own, for the question it asks (how many, all the junk).
var selling: SellTab = counters["Sell"]
var shelves := ShopShelves.new(self)
var shop_id := ""
## The tabs this keeper has, by name.
var tabs: Array[String] = []
## The tab it opens on, by name: E at a forge or a cauldron opens the
## counter on its Craft tab. The first tab when it has none such.
var start_tab := ""
## Over the counter: a trader's word on what you've done, else the shop's
## own greeting.
var greeting := ""
## No row chosen yet, as the counter opens: the first E, or an arrow, only
## chooses one, as a question's answers wait, so the E that read a talk at
## any pace buys nothing.
var resting := true
## Where each tab's choice stood: Buy and Sell keep theirs across the fold.
var _chosen := {}
## What each tab's choice was, by its row's `key`: a sale shelves a buy-back
## row over the goods, and the place alone then lit another thing, which the
## next E bought. The place serves once the thing is gone.
var _kept := {}


func _open() -> void:
	shop_id = GameState.trade.active_shop()
	var shop := Economy.shop(shop_id)
	# The owner's till, emptied as they walk up.
	var owned := GameState.trade.owned_shop_map(shop_id)
	var collected := GameState.holdings.collect_till(owned) if owned != "" else 0
	for called in counters:
		if counters[called].offered():
			tabs.append(called)
	tab = maxi(0, tabs.find(start_tab))
	_kept["Craft"] = (counters["Craft"] as CraftTab).wanted()
	# This visit's deals can be undone: leaving the counter settles them.
	tree_exiting.connect(func() -> void:
		GameState.trade.sold_here.clear()
		GameState.trade.bought_here.clear())
	match Leaning.stands(shop_id, GameState):
		"down":
			greeting = Leaning.of(shop_id)["says"]
		"after":
			greeting = Leaning.of(shop_id)["after"]
	if greeting == "":
		greeting = shop["greeting"]

	open_goods("shop", shop["keeper"])
	_front(String(shop["sprite"]))
	sheet("says")
	sheet("stall").add_child(piece("shop/stall"))
	sheet("stall").add_child(piece("shop/money"))
	sheet("gold")
	sheet("shelves")
	var hand := press(SHELVES, Callable())
	hand.name = "shelves_hand"
	hand.gui_input.connect(_on_shelves)
	sheet("head")
	open_list()
	var touch: Array = marks["card"]["touch"]
	press(Rect2(touch[0], touch[1], touch[2], touch[3]), _act).name = "act"
	selling.lay_touches()
	if collected > 0:
		status.text = Text.t("%s hands you the till: +%d gold.") % [String(shop.get("keeper", "")), collected]
	# A keeper who sells their business explains deeds once.
	if Town.deeds().has(GameState.world.map_id) and get_tree().current_scene.has_method("hint"):
		get_tree().current_scene.hud.hint("deed")
	# A piece they wait for, its makings in the pack: their bench before their shelves.
	var craft: CraftTab = counters["Craft"]
	if start_tab == "" and craft.awaited() and not craft.to_bench():
		tab = tabs.find("Craft")
	refresh()
	if collected > 0:
		_count_out(collected)


## The till from the keeper's hand into the purse, a coin after another, and what it
## held by the sum until the next deal: told in their bubble alone, it passed for the
## greeting that is there every day.
func _count_out(gold: int) -> void:
	Sound.play("coin_gain")
	var on := sheet("gold")
	var purse: Array = marks["gold"]["box"]
	var ends := span(on.get_child(0) as Label).y
	word(on, marks["gold"], "+" + Text.thousands(gold), UiStyle.GAIN, true, Vector2(ends + 4.0 - float(purse[0]), 0)).name = "counted"
	var coins := create_tween()
	for coin in COINS:
		coins.tween_callback(fly.bind(art("shared/coin"), HAND, Vector2(float(purse[0]) - 10.0, float(purse[1]) + 4.0))).set_delay(COIN_S)


## The tab that is open.
func _open_tab() -> CounterTab:
	return counters[tabs[tab]]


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
		face.name = "face"
		scene.add_child(face)
	scene.add_child(piece("shop/awning_" + String(front[1])))


## The stall as it is leaned on, with everything on it.
func leaned() -> void:
	Sound.play("cart_tips")
	_say()
	if GameState.settings.reduce_motion:
		return
	for of: String in ["scene", "stall", "shelves"]:
		var on := sheet(of)
		var tween := on.create_tween()
		for by: float in [3.0, -2.0, 1.0, 0.0]:
			tween.tween_property(on, "position:y", by * Book.PX, 0.06)


## The keeper's face at the sight of what their place was short of.
func please() -> void:
	(sheet("scene").get_node("face") as TextureRect).texture = Faces.of(String(Economy.shop(shop_id)["sprite"]), "!")


func _command(event: InputEvent) -> Callable:
	# The card pages whatever it asks.
	var command := Layout.paging(reader, event)
	if command.is_valid():
		return command
	if selling.asks():
		command = selling.command(event)
		return _act if not command.is_valid() and event.is_action_pressed("interact") else command
	if resting:
		for action: String in ["move_up", "move_down", "interact"]:
			if event.is_action_pressed(action):
				return _select.bind(selected)
	for by: int in [-1, 1]:
		if event.is_action_pressed("move_left" if by < 0 else "move_right", true):
			return switch.bind(tab + by)
		if event.is_action_pressed("move_up" if by < 0 else "move_down", true):
			return _walk.bind(by)
	if event.is_action_pressed("interact"):
		command = _act
	elif event.is_action_pressed("drop_all") and not rows.is_empty() and rows[selected].has("stack"):
		command = selling.ask.bind(selling.stack_count())
	return command


## A step `by` through what the open tab holds: down the shelves, or its rows.
func _walk(by: int) -> void:
	if tabs[tab] == "Buy" and not rows.is_empty() and not resting:
		_select(along(selected, by, rows.size(), int(marks["shelves"]["goods"]), (marks["shelves"]["columns"] as Array).size()))
	else:
		_select(selected + by)


## The place `by` after `from` on shelves of `goods` things to a page, `wide`
## to a board, `count` in all: down a column, then the next one from its top,
## then the next page, and past the last the first.
static func along(from: int, by: int, count: int, goods: int, wide: int) -> int:
	var page := from / goods
	var order := _columns(mini(goods, count - page * goods), wide)
	var at := order.find(from % goods) + by
	if at < 0 or at >= order.size():
		page = posmod(page + by, ceili(float(count) / goods))
		order = _columns(mini(goods, count - page * goods), wide)
		at = 0 if by > 0 else order.size() - 1
	return page * goods + order[at]


## The places of a page of `here` things, column after column.
static func _columns(here: int, wide: int) -> Array[int]:
	var out: Array[int] = []
	for column in wide:
		out.append_array(range(column, here, wide))
	return out


func switch(index: int) -> void:
	index = wrapi(index, 0, tabs.size())
	# Under the bench the counter stands as it opened: Esc came back to the tab
	# walked past on the way, « Nothing to salvage » under bare shelves.
	if tabs[index] == "Craft" and (counters["Craft"] as CraftTab).to_bench():
		index = 0
	if index == tab:
		return
	_chosen[tabs[tab]] = selected
	var was := tabs[tab]
	tab = index
	selected = int(_chosen.get(tabs[tab], 0))
	# Across the fold the list keeps its place.
	if not (was in PAIRED and _paired()):
		first = 0
	resting = false
	selling.forget()
	_clicked = []
	status.text = ""
	Sound.play("ui_tick")
	refresh()
	draw_choice()


func _switch(index: int) -> void:
	if index != tab:
		switch(index)


## The footer: what E does on this tab, a verb, and Z only on a stack that
## sells. While Sell asks it names the question's keys alone. The card's
## page keys come first while its words run past it, in the caps of the hands
## on the game. Only the keys that do something now: no E while no row is lit
## (the first E only chooses), no W/S or E on a tab with nothing in it.
func _set_footer() -> void:
	var line := ""
	if selling.asks():
		line = selling.keys()
	else:
		var stack := not resting and not rows.is_empty() and rows[selected].has("stack") and selling.stack_count() > 1
		# On the shelves the row's own verb: buy, buy back, put it on.
		var verb := "" if resting or rows.is_empty() else String(rows[selected]["verb"]).to_lower() if tabs[tab] == "Buy" else _open_tab().verb()
		var acts := "" if verb == "" else "{key:interact}  " + verb + "      "
		line = ("" if rows.is_empty() else "{key:move_up}/{key:move_down}  choose      ") + acts + ("Z  sell a stack      " if stack else "") + "{key:move_left}/{key:move_right}  tabs      Esc  close"
	say_keys(Layout.footer_for(reader, line))


func _hands_changed() -> void:
	_set_footer()
	_show_choice()


## Past either end is the other, as the pack's Craft tab, Options and Saves
## turn. What was said of the row left goes with it ("Still missing: 1 ×
## Marsh Reed." stood under the next recipe).
func _select(index: int) -> void:
	if rows.is_empty():
		return
	index = wrapi(index, 0, rows.size())
	if index != selected:
		status.text = ""
	selected = index
	resting = false
	selling.forget()
	_kept[tabs[tab]] = rows[selected]["key"]
	Sound.play("ui_tick")
	_show_choice()
	draw_choice()


## Whether Buy and Sell lie open: the shelves beside the pack.
func _paired() -> bool:
	return tabs[tab] in PAIRED


## Everything, after what was bought, sold or made.
func refresh() -> void:
	rows = _open_tab().rows()
	var kept := rows.find_custom(func(row: Dictionary) -> bool: return row["key"] == _kept.get(tabs[tab], ""))
	selected = kept if kept >= 0 else clampi(selected, 0, maxi(0, rows.size() - 1))
	if not resting and not rows.is_empty():
		_kept[tabs[tab]] = rows[selected]["key"]
	# Buy and Sell lie open together: the other's rows beside the chosen tab's.
	if tabs[tab] == "Buy":
		shelves.wares = rows
		listed = selling.rows()
	else:
		listed = rows
		if _paired():
			shelves.wares = counters["Buy"].rows()
	var looks: Array[Dictionary] = []
	for name in tabs:
		var look := counters[name].look()
		looks.append({"word": Text.t(name), "kind": look[0], "count": -1, "icon": art("shared/satchel") if look[1] == "" else ItemIcons.texture(look[1])})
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
		show_nothing(Text.t((selling if _paired() else _open_tab()).nothing()))
	else:
		show_rows(listed, -1 if tabs[tab] == "Buy" or row.is_empty() else selected)
	if _paired():
		shelves.lay()
	else:
		shelves.lay_bench(_open_tab(), row)
	# No row chosen yet: the card says so, not a blank page.
	show_card(_card(row) if not row.is_empty() else {"words": Text.t("Choose something to see what it is.")} if resting and not rows.is_empty() else {})
	selling.foot(row)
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
	var says := Text.t("Sell all the junk?") if selling.asking_junk else Text.t(status.text if status.text != "" else greeting)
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
	var job := _open_tab().job()
	if _paired():
		word(on, head["pays"], Text.t("Pays"), UiStyle.FADED)
		# Why a pelt fetches more than it did, here as at every counter.
		var more := roundi((Economy.sell_multiplier(GameState.town_tier()) - 1.0) * 100.0)
		if more > 0:
			word(on, head["words"], Text.t("Pixelheim is a City: %d%% more") % more, UiStyle.FADED)
	elif job != "":
		word(on, head["words"], Text.t("You: %s") % Economy.job_line(GameState.hero.jobs, job), UiStyle.FADED)
	if _open_tab().in_gold():
		on.add_child(stamp("shared/coin", head["coin"][0], head["coin"][1]))


# ---- the mouse on the shelves ----------------------------------------------------------

## The shelves under the mouse or a finger: a tap chooses a good, another
## buys it, the wheel turns their page.
func _on_shelves(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click == null or not click.pressed or not _paired():
		return
	var goods := int(marks["shelves"]["goods"])
	if click.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		var to := shelves.shelf + (1 if click.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1)
		if tabs[tab] == "Buy" and to >= 0 and to * goods < rows.size():
			_select(to * goods)
		return
	if click.button_index != MOUSE_BUTTON_LEFT:
		return
	var at := click.position / Book.PX + SHELVES.position
	var index := shelves.good_at(at)
	if index < 0 and not shelves.on_dots(at):
		return
	if tabs[tab] != "Buy":
		switch(tabs.find("Buy"))
	if index < 0:
		_select((shelves.shelf + 1) * goods if (shelves.shelf + 1) * goods < rows.size() else 0)
	else:
		_pressed_on(index)


## A row of the pack pressed from the shelves' side: its tab first.
func _touched(index: int) -> void:
	if tabs[tab] == "Buy":
		switch(tabs.find("Sell"))
	_pressed_on(index)


## A press on a thing chooses it, the next on it deals.
func _pressed_on(index: int) -> void:
	if clicked_again(rows[index]["key"]) and index == selected and not resting:
		_act()
	else:
		_select(index)


# ---- the list and the card -------------------------------------------------------------

func _fill_row(row: Control, one: Dictionary, chosen: bool) -> void:
	var m: Dictionary = marks["list"]
	var able: bool = one["enabled"]
	if one.has("lot"):
		row.add_child(stamp("shop/junk", m["icon"][0], m["icon"][1]))
	else:
		var picture := ItemIcons.texture(one["icon"])
		row.add_child(icon(picture if able else SkillsScreen.pencilled(picture, "far"), m["icon"][0], m["icon"][1]))
	var notes: PackedStringArray = []
	# What this place is short of has its slate there in place of a note.
	if one.has("missed"):
		var slate := Slate.tag(one["missed"])
		row.add_child(Book.drawn(slate, Vector2(float(m["worth"]["box"][0]), m["icon"][1]) - Vector2(slate.get_width(), slate.get_height() / 2.0).round()))
	for note: String in [one.get("tag", ""), one.get("note", "")]:
		if note != "" and not one.has("missed"):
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
	var name := word(row, mark, String(one["label"]), tone(InventoryState.rank(one.get("piece", {})), UiStyle.LAMP if chosen else UiStyle.INK) if able else UiStyle.LAMP if chosen else UiStyle.FADED, chosen or one.has("lot"), down)
	if int(one.get("count", 1)) > 1:
		word(row, m["many"], "\u00d7%d" % one["count"], UiStyle.FADED, true, down + Vector2(span(name).y + 2.0 - float(m["many"]["box"][0]), 0))
	if int(one.get("cost", 0)) > 0:
		word(row, m["worth"], Text.thousands(int(one["cost"])), UiStyle.INK if able else UiStyle.FADED, true)
	elif one.has("recipe"):
		row.add_child(stamp("shared/can" if able else "shared/cannot", m["can"][0], m["can"][1]))
	elif one.has("price"):
		word(row, m["worth"], one["price"], UiStyle.FADED, true)


## The card for the chosen thing: what it is, what its tab says of it, what
## a piece says of itself anywhere, its price and the gold after.
func _card(row: Dictionary) -> Dictionary:
	var item_id: String = row.get("item_id", row.get("icon", ""))
	var item := Catalog.item(item_id)
	var piece := _open_tab().piece_of(row)
	var out := {
		"name": row["label"], "icon": art("shop/junk") if row.has("lot") else ItemIcons.large(item_id), "kind": item.get("category", "misc"),
		"rarity": InventoryState.rank(piece), "enabled": row["enabled"], "verb": row["verb"],
	}
	if row.has("cost"):
		out["worth"] = Text.thousands(int(row["cost"]))
	out.merge(_open_tab().card(row, item, piece), true)
	var words: PackedStringArray = out["words"]
	words.append_array(_extras(item_id, piece))
	# One of a kind says what it does (its quirk, the last of these) first, and
	# who it is for.
	if Catalog.is_unique(item_id):
		var power := words[-1]
		words.remove_at(words.size() - 1)
		words.insert(0, Uniques.suits(item_id))
		words.insert(0, power)
		out["line"] = InventoryScreen.ranked(item_id, String(out.get("line", "")))
	out["words"] = _flowing(words)
	var numbers: Array[Dictionary] = out["numbers"]
	if out.has("lines"):
		numbers.clear()
		return out
	if row.has("cost"):
		var sum := int(row["cost"])
		var after := GameState.pack.gold + (sum if tabs[tab] == "Sell" else -sum)
		numbers.append({"label": Text.t("Short by") if after < 0 else Text.t("Gold after"), "now": Text.thousands(absi(after))})
	if not item.is_empty() and not row.has("no_thing"):
		numbers.append({"label": Text.t("Weight"), "now": str(int(item["weight"]))})
	return out


## What else a piece says of itself: the stat it hits with, its set, a City
## showpiece's rule of its own, its quirk.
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


## Lines run on into one paragraph, a stop after each that has none.
static func _flowing(lines: PackedStringArray) -> String:
	var out: PackedStringArray = []
	for line in "\n".join(lines).split("\n", false):
		line = line.strip_edges()
		if line != "":
			out.append(line if line.right(1) in [".", "!", "?", "\u2026", ":", "\u00bb"] else line + ".")
	return " ".join(out)


## The thread from the shelves over the fold, or from the list's row.
func pull(out := 1.0) -> void:
	if tabs[tab] != "Buy" or resting or rows.is_empty():
		super(out)
		return
	var on := sheet("thread")
	Layout.clear(on)
	var layer := "shop/thread_%d" % int(shelves.off_shelf.y)
	_thread(on, layer, Vector2(maxf(0.0, shelves.off_shelf.x - float(paper["places"][layer + ".png"][0])), 0), out, Vector2.RIGHT)


# ---- what E does -----------------------------------------------------------------------

## The deal, and the thing on its way over the fold: into the pack, or onto
## the shelves, where this visit's sales wait first.
func _act() -> void:
	if rows.is_empty():
		return
	var gold := GameState.pack.gold
	var picture := ItemIcons.texture(String(rows[selected].get("icon", "")))
	var buying := tabs[tab] == "Buy"
	var good := shelves.place_of(selected % int(marks["shelves"]["goods"]) if buying else 0) - Vector2(24, 16)
	var list: Dictionary = marks["list"]
	var row_at := Vector2(list["at"][0], float(list["at"][1]) + maxi(0, selected - first) * float(list["step"]))
	_deal()
	if not _paired() or GameState.pack.gold == gold or picture == null:
		return
	if buying:
		fly(picture, good, SATCHEL if tabs.size() <= int(marks["yours"]["most_tabs"]) else SELL_TAB)
	else:
		fly(picture, row_at, good)


func _deal() -> void:
	var row := rows[selected]
	if selling.asks():
		selling.answer()
	elif row["enabled"]:
		row["action"].call()
	else:
		# What it lacks, where the tab says, or the gold; anything else, only no.
		var why: String = row["why_of"].call() if row.has("why_of") else ""
		if why == "":
			why = "Not enough gold." if int(row.get("cost", 0)) > GameState.pack.gold else "Not possible right now."
		_tell(why)
		Sound.play("ui_deny")
		return
	refresh()

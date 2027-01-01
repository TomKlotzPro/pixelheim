class_name SellTab
extends CounterTab
## areas: trade
## What the keeper buys: the pack, over the fold from the shelves, each
## thing at what it fetches here. All the junk goes in one row, asked once
## with its sum; a stack asks how many first, the picker on its card's foot.
## What the keeper's place is short of comes first, its slate by its price (Wants).

## How many of the chosen stack E sells while the counter asks; 0 when it
## isn't asking.
var amount := 0
## Whether E sells all the junk, asked once with its sum.
var asking_junk := false


func verb() -> String:
	return Text.t("sell")


func look() -> Array[String]:
	return ["misc", ""]


func nothing() -> String:
	return "Nothing to sell. Worn gear stays on your back."


func rows() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var pack := GameState.pack
	var trade := GameState.trade
	var lot := trade.junk()
	if int(lot["gold"]) > 0:
		out.append({
			"key": "junk",
			"label": Text.t("Sell all junk"), "cost": int(lot["gold"]), "lot": lot, "verb": verb(), "enabled": true,
			"action": func() -> void: asking_junk = true,
		})
	# How many rows of what this place is short of stand over everything else: the very
	# thing, then what stands for it (the cheese every hero sets out with).
	var itself := 0
	var missed := 0
	for item_id: String in pack.items:
		# What the story gave you isn't for sale (the letter).
		if Catalog.item(item_id).get("quest", false):
			continue
		var count: int = pack.items[item_id]
		var junk: int = lot["items"].get(item_id, 0)
		var asked := not GameState.questing.delivery_dip({item_id: count}).is_empty()
		var row := {
			"key": "stack:" + item_id,
			"label": Catalog.item_name(item_id), "count": count, "cost": trade.item_pays(item_id), "icon": item_id, "item_id": item_id,
			"tag": Text.t("for a quest") if asked else junk_tag(junk, count),
			"junk": (Text.t("Junk: nothing needs it.") if junk == count else Text.t("Junk: %d more than crafting needs, safe to sell.") % junk) if junk > 0 else "",
			"words": String(Catalog.item(item_id).get("description", "")), "verb": verb(), "enabled": true, "stack": item_id,
			# One alone goes at once, unless a quest waits for it.
			"action": func() -> void:
				if count > 1:
					ask(maxi(1, mini(count, trade.missed_here(item_id))))
				elif not _wanted(item_id, 1):
					_sell(item_id, 1),
		}
		if trade.missed_here(item_id) > 0:
			row["missed"] = trade.missed_as(item_id)
			out.insert(itself if row["missed"] == item_id else missed, row)
			itself += int(row["missed"] == item_id)
			missed += 1
		else:
			out.append(row)
	for instance in pack.gear:
		if pack.is_equipped(instance["uid"]):
			continue
		var uid: String = instance["uid"]
		var junk := trade.junk_piece(instance)
		out.append({
			"key": uid,
			"label": gear_label(instance), "cost": trade.gear_pays(instance), "icon": instance["itemId"], "item_id": instance["itemId"],
			"piece": instance, "tag": Text.t("junk") if junk else "", "junk": Text.t("Junk: worse than what you wear.") if junk else "",
			"words": String(Catalog.item(instance["itemId"]).get("description", "")), "verb": verb(), "enabled": true,
			"action": _sell_piece.bind(instance),
		})
	return out


## A stack's junk tag: "junk" when all of it goes, else how many of it the
## lot sells ("4 junk" on ten herbs), "" for none.
static func junk_tag(junk: int, count: int) -> String:
	if junk <= 0:
		return ""
	return Text.t("junk") if junk >= count else Text.t("%d junk") % junk


## What all the junk is, in a line: "12 × Forest Herb, Rusty Sword".
static func _lot_line(lot: Dictionary) -> String:
	var parts: Array[String] = []
	for item_id: String in lot["items"]:
		parts.append(Text.count(int(lot["items"][item_id]), Catalog.item_name(item_id)))
	for uid: String in lot["gear"]:
		parts.append(gear_label(GameState.pack.gear_by_uid(uid)))
	return ", ".join(parts)


## A piece sold; one of a kind only when E is pressed again.
func _sell_piece(instance: Dictionary) -> void:
	var question := Text.t("There's only one %s. Do it again to sell it.") % InventoryState.gear_name(instance)
	if Catalog.is_unique(instance["itemId"]) and counter.status.text != question:
		counter.status.text = question
		Sound.play("ui_deny")
		return
	_sold(GameState.trade.sell_gear(instance["uid"]))


## Whether somebody waits for what is about to go: the keeper says who, and the
## same again sells it (Wren's pelt went for 20 gold with the first E).
func _wanted(item_id: String, count: int) -> bool:
	var question := GameState.questing.ask_before_dip("sell:" + item_id, {item_id: count})
	if question != "":
		counter.status.text = question
		Sound.play("ui_deny")
	return question != ""


func _sold(gold: int) -> void:
	counter.status.text = Text.sum(Text.t("Sold for %dg."), gold) if gold > 0 else "Not for sale."
	if gold > 0:
		Sound.play("sell")


## `count` of a stack sold. Of what the place was short of, its keeper is glad, and has
## a word for the first ever and for the last one wanted today.
func _sell(item_id: String, count: int) -> void:
	var trade := GameState.trade
	var at := Wants.of_shop(counter.shop_id) if trade.missed_here(item_id) > 0 else {}
	var first := not at.is_empty() and not Wants.known_to(at["id"], GameState)
	var gold := trade.sell_item(item_id, count)
	if count > 1 and gold > 0:
		counter.status.text = Text.t("Sold %s for %dg.") % [Text.count(count, Catalog.item_name(item_id)), gold]
		Sound.play("sell")
	else:
		_sold(gold)
	if at.is_empty():
		return
	counter.please()
	if first or trade.missed_here(item_id) == 0:
		counter.status.text = at["first" if first else "enough"]


func piece_of(row: Dictionary) -> Dictionary:
	return row.get("piece", {})


## A piece's numbers against what's worn in its place, a stack's price for
## each; why it is junk, and what all of the junk is. While it asks, the
## card's verb is the answer E gives. A stack's foot takes a line of the
## words and the numbers' place (foot): "lines" says how many are left.
func card(row: Dictionary, item: Dictionary, piece: Dictionary) -> Dictionary:
	var line := ""
	var numbers: Array[Dictionary] = []
	var words: PackedStringArray = []
	if not piece.is_empty():
		var worn := GameState.trade.worn_against(row["item_id"])
		line = worn_line(worn)
		numbers = GoodsPage.changes(piece, worn, true)
	elif int(row.get("count", 1)) > 1:
		line = _short_line(row) if row.has("missed") else "%s %s   %s" % [Text.t("Pays each"), Text.thousands(int(row["cost"])), Text.t("Weight %d") % int(item["weight"])]
		words.append(InventoryScreen.stat_line(item, 0))
	else:
		line = _short_line(row) if row.has("missed") else InventoryScreen.stat_line(item, 0)
	words.append(String(row.get("junk", "")))
	words.append(String(row.get("words", item.get("description", ""))))
	if row.has("lot"):
		words.append(_lot_line(row["lot"]) + ".")
	var out := {"line": line, "numbers": numbers, "words": words}
	if amount > 0:
		out["verb"] = Text.t("Sell %d") % amount
	elif asking_junk:
		out["verb"] = Text.t("Yes")
	if stack_count() > 1:
		out["lines"] = int(counter.marks["card"]["sell"]["lines"])
	return out


## For how many of them the place pays what its row says.
func _short_line(row: Dictionary) -> String:
	return Text.t("Missed here: %d more at this price") % GameState.trade.missed_here(row["item_id"])


# ---- the question: how many, or all the junk -------------------------------------------

## Whether the counter waits for an answer: E gives it, Esc puts it down.
func asks() -> bool:
	return amount > 0 or asking_junk


## Selling a stack asks how many first, from `count`.
func ask(count: int) -> void:
	amount = Trade.stack_amount(count, stack_count())
	counter.status.text = ""
	counter.refresh()


func pick(count: int) -> void:
	if amount > 0:
		amount = Trade.stack_amount(count, stack_count())
		counter.refresh()


## The whole stack: as many as there are while the counter asks how many,
## else that question, asked of all of them.
func all() -> void:
	if amount > 0:
		pick(stack_count())
	elif stack_count() > 1:
		ask(stack_count())


## The chosen stack's size, 0 when the row isn't a stack.
func stack_count() -> int:
	return int(GameState.pack.items.get(counter.rows[counter.selected].get("stack", ""), 0)) if not counter.rows.is_empty() else 0


## The question gone with the row or the tab it was asked on.
func forget() -> void:
	amount = 0
	asking_junk = false


## The question put down, nothing sold.
func cancel() -> void:
	forget()
	counter.status.text = ""
	counter.refresh()


## What a key does to the question, E aside (ShopScreen._act).
func command(event: InputEvent) -> Callable:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu"):
		return cancel
	if amount > 0 and (event.is_action_pressed("move_right", true) or event.is_action_pressed("move_up", true)):
		return pick.bind(amount + 1)
	if amount > 0 and (event.is_action_pressed("move_left", true) or event.is_action_pressed("move_down", true)):
		return pick.bind(amount - 1)
	if amount > 0 and event.is_action_pressed("drop_all"):
		return all
	return Callable()


## The question's keys alone, for the footer.
func keys() -> String:
	return ("{key:move_left}/{key:move_right}  how many      Z  all      " if amount > 0 else "") + "{key:interact}  sell      Esc  keep"


## The question answered: as many as asked, or all the junk.
func answer() -> void:
	if amount > 0:
		var item_id: String = counter.rows[counter.selected]["stack"]
		var sold := amount
		if _wanted(item_id, sold):
			return
		amount = 0
		_sell(item_id, sold)
	else:
		asking_junk = false
		counter.status.text = Text.sum(Text.t("Sold the junk for %dg."), GameState.trade.sell_junk())
		Sound.play("sell")


# ---- the picker on the card's foot -----------------------------------------------------

## The places a finger presses for it, laid empty as the counter opens.
func lay_touches() -> void:
	counter.press(Rect2(), func() -> void: pick(amount - 1)).name = "fewer"
	counter.press(Rect2(), func() -> void: pick(amount + 1)).name = "more_of_it"
	counter.press(Rect2(), all).name = "all_of_it"


## A stack's foot on the card: the gold after, and how many go, a key each
## way and one for all of them, while the counter asks; before it asks, the
## key that sells the lot.
func foot(row: Dictionary) -> void:
	for name: String in ["fewer", "more_of_it", "all_of_it"]:
		(counter.book.get_node(name) as Control).size = Vector2.ZERO
	if row.is_empty() or stack_count() <= 1:
		return
	var on := counter.sheet("card")
	var m: Dictionary = counter.marks["card"]["sell"]
	var apart := float(m["apart"])
	var after: Dictionary = m["after"]
	var said := counter.word(on, after, Text.t("Gold after"), UiStyle.FADED)
	counter.word(on, _from(after, GoodsPage.span(said).y + apart), Text.thousands(GameState.pack.gold + GameState.trade.stack_pays(row["item_id"], maxi(1, amount))), UiStyle.INK, true)
	var picker: Dictionary = m["picker"]
	var x := float(picker["box"][0])
	if amount > 0:
		x = _key(on, "Left", "fewer", x) + apart
		x = GoodsPage.span(counter.word(on, _from(picker, x), "%d / %d" % [amount, stack_count()], UiStyle.INK, true)).y + apart
		x = _key(on, "Right", "more_of_it", x) + apart
	var every := Text.t("all") if amount > 0 else Text.t("sell all %d") % stack_count()
	var ends := GoodsPage.span(on.get_node("verb") as Label).x + float(counter.marks["card"]["key"][0])
	var mark: Dictionary = counter.marks["card"]["button"]
	var px := Book.fitting(every, (ends - x - 14.0) * Book.PX, [int(counter.marks["card"]["number"]["size"]) - 3, 16])
	if x + 14.0 + Book.wide(every, px) / Book.PX <= ends:
		var at := x
		x = _key(on, "Z", "all_of_it", x) + apart
		x = GoodsPage.span(counter.word(on, {"box": [0, mark["box"][1], 60, mark["box"][3]], "size": px, "align": "left"}, every, UiStyle.FADED, false, Vector2(x, 0))).y
		(counter.book.get_node("all_of_it") as Control).size.x = (x - at + 3.0) * Book.PX


## `mark` begun at `x` instead, a sum's width across.
static func _from(mark: Dictionary, x: float) -> Dictionary:
	var out := mark.duplicate(true)
	out["box"][0] = x
	out["box"][2] = 50
	return out


## A key's cap on the card's foot from `x`, and its place `called` for a
## finger round it; gives where it ends.
func _key(on: Control, key: String, called: String, x: float) -> float:
	var y := float(counter.marks["card"]["sell"]["keys"])
	var cap := UiStyle.keys(key)
	cap.position = Vector2(x, y) * Book.PX
	on.add_child(cap)
	var wide := cap.get_combined_minimum_size().x / Book.PX
	var place := counter.book.get_node(called) as Control
	place.position = Vector2(x - 3.0, y - 3.0) * Book.PX
	place.size = Vector2(wide + 6.0, 17.0) * Book.PX
	return x + wide

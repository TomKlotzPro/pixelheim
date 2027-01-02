class_name StandScreen
extends InventoryScreen
## areas: rooms screen +town_house*
## An armour stand of the hero's home (Household.stands), a page of the
## courier's book made as the pack's is: the stand on a stamp of its own, by
## the armoury's candles, its six places round it with what hangs in each, and
## two slips under it for the whole outfit; across the fold, the arms and the
## clothes of the pack and the card of what is chosen. A piece is carried from
## the list onto the stand, or off it onto the list (Carry), or chosen and sent
## over with E. A/D cross the fold, W/S choose, Esc closes; the room behind
## changes at once.

## What is done with the whole outfit.
const WHOLE: Array[String] = ["change", "down"]

## Which stand, the first 0.
var stand := 0
## What is chosen on the stand's side of the fold: a place, or one of WHOLE;
## "" once it is a row of the list. A page opens with nothing chosen, and the
## first E only chooses (LedgerScreen).
var spot := "change"
var resting := true
## What was chosen on the stand's side when the list was last gone to.
var _crossed := "change"
## What the big stand is drawn in.
var _shows := {}


func _open() -> void:
	open_goods("stand", "Outfit")
	sheet("scene").add_child(piece("stand/armoury"))
	word(sheet("scene"), marks["head"], Text.t("Arms and clothes in your pack"), UiStyle.FADED)
	doll = HeroDoll.new()
	doll.on_stand = true
	doll.position = HeroDoll.ROOM.position * Book.PX
	book.add_child(doll)
	book.move_child(book.get_node("title"), -1)
	_lay_places()
	sheet("whole")
	for what in WHOLE:
		press(Rect2(), _reach.bind(what)).name = what
	_lay_pack()


## The other side of the fold, and everything on both as it is now.
func _lay_pack() -> void:
	sheet("news")
	sheet("order")
	var sorts: Array = marks["order"]["touch"]
	press(Rect2(sorts[0], sorts[1], sorts[2], sorts[3]), _sort).name = "sort"
	open_list()
	var touch: Array = marks["card"]["touch"]
	press(Rect2(touch[0], touch[1], touch[2], touch[3]), _primary)
	_refresh()


func _refresh() -> void:
	rows = _rows()
	selected = clampi(selected, 0, maxi(0, rows.size() - 1))
	if not spot in _spots() and (spot != "" or rows.is_empty()):
		# Down: the next piece is chosen, or nothing once the stand is bare,
		# where an E too many would undress the hero.
		spot = _spots()[0]
		resting = spot == "change"
	_places()
	_order()
	_tell(status.text)
	_show_choice()
	pull()


func _show_choice() -> void:
	if rows.is_empty():
		show_nothing(_bare())
	else:
		show_rows(rows, selected if spot == "" else -1)
	show_card(_chosen_card())
	_whole()
	_dress()


## Said where the pack has nothing for it.
func _bare() -> String:
	return Text.t("No arms and no clothes in your pack.")


# ---- the stand's side ------------------------------------------------------------------

## Where `piece` goes on it, "" for nowhere.
func _goes(piece: Dictionary) -> String:
	return Household.hangs_at(piece)


func _hung() -> Dictionary:
	return GameState.household.on_stand(stand)


func _in_place(slot: String) -> Dictionary:
	return _hung().get(slot, {})


## What can be chosen on the stand's side, from the top down.
func _spots() -> Array[String]:
	var out: Array[String] = []
	out.assign(marks["places"].keys().filter(func(slot: String) -> bool: return _hung().has(slot)))
	out.append("change")
	if not _hung().is_empty():
		out.append("down")
	return out


## The stand in what hangs there: without what the hand has lifted off it, and
## in what the hand holds over it.
func _dress() -> void:
	var outfit := {}
	for slot: String in _hung():
		if carry.landing or not carry.holds(_hung()[slot]["uid"]):
			outfit[slot] = _hung()[slot]
	var held: Dictionary = carry.aloft.get("piece", {})
	if carry.over and _row_of(held) >= 0:
		outfit[Household.hangs_at(held)] = held
	var shows := ArmourStands.worn(outfit)
	if shows != _shows or doll.get_child_count() == 0:
		_shows = shows
		doll.wear(shows.merged({"cloth": GameState.hero.look.get("cloth", "")}))


## The two slips under the stand, the chosen one lit, or a pen's ring round the
## chosen place.
func _whole() -> void:
	var on := sheet("whole")
	Layout.clear(on)
	var m: Dictionary = marks["whole"]
	var says := {"change": _change_label()}.merged({} if _hung().is_empty() else {"down": Text.t("Take it all down")})
	var px := 0
	var sum := INF
	for one: int in m["words"]["size"]:
		if sum > float(m["room"]):
			px = one
			sum = float(m["apart"]) * (says.size() - 1)
			for what: String in says:
				sum += ceilf(Book.wide(says[what], px) / Book.PX) + 2.0 * float(m["pad"])
	var x := roundf(float(m["middle"]) - sum / 2.0)
	for what in WHOLE:
		(book.get_node(what) as Control).visible = says.has(what)
		if not says.has(what):
			continue
		var wide := ceilf(Book.wide(says[what], px) / Book.PX) + 2.0 * float(m["pad"])
		var room := Rect2(x, m["top"], wide, m["tall"])
		var chosen := spot == what and not resting
		on.add_child(stretched("shared/label_on" if chosen else "shared/label", room))
		var box: Array = m["words"]["box"]
		var ink := UiStyle.LAMP if chosen else UiStyle.FADED if _nothing_for(what) else UiStyle.INK
		word(on, {"box": [x, box[1], wide, box[3]], "size": px, "align": "center"}, says[what], ink)
		var hand := book.get_node(what) as Control
		hand.position = room.position * Book.PX
		hand.size = room.size * Book.PX
		x += wide + float(m["apart"])
	if marks["places"].has(spot) and not resting and not carry.going():
		on.add_child(ring(_place_room(spot).grow(-1)))


func _change_label() -> String:
	if _hung().is_empty():
		return Text.t("Hang all I'm wearing")
	return Text.t("Wear it") if GameState.household.hangable().is_empty() else Text.t("Change with mine")


func _nothing_for(what: String) -> bool:
	return what == "change" and _hung().is_empty() and GameState.household.hangable().is_empty()


# ---- the list's side -------------------------------------------------------------------

## The pack's gear that a stand takes, what the hero wears with it.
func _rows() -> Array[Dictionary]:
	return super().filter(func(row: Dictionary) -> bool: return _goes(row.get("piece", {})) != "")


func verdict_mark(row: Dictionary) -> String:
	return "postmark" if GameState.pack.is_equipped(row["piece"]["uid"]) else ""


func _chosen_card() -> Dictionary:
	if resting:
		return {"words": "%s %s" % [Text.t("An outfit kept ready, weightless till you wear it."), Text.t("Drag pieces on and off.")]}
	if spot == "":
		var row := rows[selected]
		var there := _in_place(Household.hangs_at(row["piece"]))
		return _piece_card(row["piece"], Text.t("hang it up"), "" if there.is_empty() else "%s %s" % [Text.t("On the stand:"), InventoryState.gear_name(there)])
	if spot in WHOLE:
		return _whole_card()
	return _piece_card(_in_place(spot), Text.t("take down"), "")


## A piece's card: what it is, or `line` instead, and what E does with it.
func _piece_card(piece: Dictionary, verb: String, line: String) -> Dictionary:
	var row := {"kind": "gear", "item_id": piece["itemId"], "piece": piece}
	var item := Catalog.item(piece["itemId"])
	return {
		"name": InventoryState.gear_name(piece), "kind": item["category"], "icon": ItemIcons.large(piece["itemId"]), "rarity": InventoryState.rank(piece),
		"line": ranked(piece["itemId"], row_line(row) if line == "" else line), "words": _about(row), "worth": Text.thousands(_worth(row)),
		"worn": GameState.pack.is_equipped(piece["uid"]), "numbers": [{"label": Text.t("Weight"), "now": str(int(item["weight"]))}], "verb": verb,
	}


## What either slip does, in the picture of the largest piece it moves, and
## what the hero's numbers make of it.
func _whole_card() -> Dictionary:
	var house := GameState.household
	var mine := house.hangable()
	var bare := _hung().is_empty()
	var outfit := mine if bare else _hung()
	var shown: Dictionary = outfit.get("body", {} if outfit.is_empty() else outfit.values()[0])
	var out := {"kind": "apparel", "icon": ItemIcons.large(String(shown.get("itemId", "leather_armor")))}
	if spot == "down":
		return out.merged({"name": Text.t("Take it all down"), "words": Text.t("All of it into your pack, and the stand is bare."), "verb": Text.t("take down")})
	var hero := GameState.hero
	var after := house.changed(stand)
	return out.merged({
		"name": _change_label(), "verb": Text.t("hang it up") if bare else Text.t("wear it"), "enabled": not _nothing_for("change"),
		"words": Text.t("All you're wearing but your jewels. What a quest gave you stays on you.") if bare else Text.t("The whole of it at once.") if mine.is_empty() else Text.t("The whole of it at once, and what you have on hangs here in its place."),
		"numbers": [
			_number(Text.t("attack").capitalize(), HeroRules.attack(hero, GameState.pack), HeroRules.attack(hero, after)),
			_number(Text.t("Armour"), HeroRules.total_defense(hero, GameState.pack), HeroRules.total_defense(hero, after)),
		],
	})


static func _number(label: String, now: int, then: int) -> Dictionary:
	return {"label": label, "now": str(now)}.merged({} if then == now else {"then": str(then), "better": then > now})


# ---- by the hand -----------------------------------------------------------------------

func _lifts(index: int) -> Dictionary:
	var piece: Dictionary = listed[index]["piece"]
	return _carried(piece, "figure", _place_room(_goes(piece)), _select.bind(index), _hang_up.bind(piece))


func _worn_at(_at: Vector2, slot: String) -> Dictionary:
	var piece := _in_place(slot)
	if piece.is_empty():
		return {}
	return _carried(piece, "list", _list_room(), _choose.bind(slot), _take_off.bind(slot)).merged({"at": _place(slot)})


# ---- what is done ----------------------------------------------------------------------

## `piece` onto the stand, what hung there flying back to the list; where its
## picture comes to rest.
func _hang_up(piece: Dictionary) -> Vector2:
	var slot := Household.hangs_at(piece)
	var was := _in_place(slot)
	if not GameState.household.hang(stand, piece["uid"]):
		return row_icon(_row_of(piece))
	Sound.play("equip")
	_done("%s %s" % [Text.t("On the stand:"), InventoryState.gear_name(piece)])
	if not was.is_empty():
		fly(ItemIcons.texture(was["itemId"]), _place(slot), row_icon(clampi(_row_of(was), first, first + int(marks["list"]["rows"]) - 1)))
	return _place(slot)


## What hangs in the place `slot` into the pack, its row brought into sight.
func _take_off(slot: String) -> Vector2:
	var piece := _in_place(slot)
	if not _unhang(slot):
		return _place(slot)
	Sound.play("unequip")
	_done(Text.t("%s goes back in the pack.") % InventoryState.gear_name(piece))
	var index := _row_of(piece)
	first = clampi(first, index - int(marks["list"]["rows"]) + 1, index)
	_show_choice()
	return row_icon(index)


func _unhang(slot: String) -> bool:
	return GameState.household.unhang(stand, slot)


func _all(what: String) -> void:
	var house := GameState.household
	var bare := _hung().is_empty()
	if _nothing_for(what):
		Sound.play("ui_deny")
		_tell(Text.t("You're down to your shirt. There's nothing to hang."))
	elif what == "down" and house.take_down(stand):
		Sound.play("unequip")
		_done(Text.t("In your pack, all of it."))
	elif bare and house.hang_outfit(stand):
		Sound.play("equip")
		_done(Text.t("Hung up. It suits the wood."))
	elif house.swap_outfit(stand):
		Sound.play("equip")
		_done(Text.t("Changed, from head to foot."))


## Said, shown, and the room behind the page dressed again.
func _done(says: String) -> void:
	status.text = says
	_refresh()
	if world != null:
		_redress()


func _redress() -> void:
	ArmourStands.dress(world.view)


# ---- the hands -------------------------------------------------------------------------

func _command(event: InputEvent) -> Callable:
	var command := Layout.paging(reader, event)
	if command.is_valid():
		return command
	if event.is_action_pressed("move_left"):
		return _choose.bind(spot if spot != "" else _crossed)
	if event.is_action_pressed("move_right"):
		return _select.bind(selected)
	if event.is_action_pressed("move_up", true):
		return _step.bind(-1)
	if event.is_action_pressed("move_down", true):
		return _step.bind(1)
	if event.is_action_pressed("interact"):
		return _primary
	return _sort if Controls.own_pressed(event, "sort") else Callable()


func _step(by: int) -> void:
	if spot == "":
		_select(selected + by)
	elif resting:
		_choose(spot)
	else:
		var all := _spots()
		_choose(all[wrapi(all.find(spot) + by, 0, all.size())])


func _choose(what: String) -> void:
	if not what in _spots():
		what = "change"
	_chose(spot != what or resting)
	spot = what
	_show_choice()
	pull()


func _select(index: int) -> void:
	if rows.is_empty():
		return
	var to := wrapi(index, 0, rows.size())
	_chose(spot != "" or to != selected)
	if spot != "":
		_crossed = spot
	spot = ""
	selected = to
	_show_choice()
	draw_choice()


## Another thing chosen: heard, and what was said of the last is gone.
func _chose(another: bool) -> void:
	resting = false
	if another:
		Sound.play("ui_tick")
		if status.text != "":
			_tell("")


## A place or a slip pressed: chosen, and done by a second press on it.
func _reach(what: String) -> void:
	if not what in _spots():
		return
	if clicked_again(what) and spot == what and not resting:
		_primary()
	else:
		_choose(what)


func _touched(index: int) -> void:
	if clicked_again(_thing(index)) and index == selected and spot == "":
		_primary()
	else:
		_select(index)


func _primary() -> void:
	if resting:
		_choose(spot)
	elif spot == "":
		var piece: Dictionary = rows[selected]["piece"]
		var from := row_icon(selected)
		var to := _hang_up(piece)
		fly(ItemIcons.texture(piece["itemId"]), from, to)
	elif spot in WHOLE:
		_all(spot)
	else:
		var piece := _in_place(spot)
		fly(ItemIcons.texture(piece["itemId"]), _place(spot), _take_off(spot))


func _sort() -> void:
	first = 0
	super()


func _tap_actions() -> Array[Dictionary]:
	return [{"label": "Sort", "call": _sort}]


func _set_footer() -> void:
	var head := "{key:move_left}/{key:move_right}  stand or pack      {key:move_up}/{key:move_down}  choose      {key:interact}  "
	say_keys(Layout.footer_for(reader, head + String(_chosen_card().get("verb", "choose")) + "      " + "Esc  close"))

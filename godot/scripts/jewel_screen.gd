class_name JewelScreen
extends StandScreen
## areas: rooms screen +town_house*
## The hero's jewel case (Household.jewels), a page of the courier's book made
## as an armour stand's is: the casket open before one, a cushion in it for
## every jewel there is, five to a row (Jewels). What is laid lies there as
## large as it is drawn, what the hero has on them is a shade of itself, and
## what is still to find has left the velvet its hollow. Across the fold, the
## rings and necklaces of the pack. E lays one down, or puts on the one that
## lies there; the keys walk the cushions, and past a row's end is the pack.

## Round the chosen one: the pen's red is lost on the velvet.
const CHOSEN := Color("ffe07a")
## A jewel that is out with the hero, in its bed.
const OUT := Color(1, 1, 1, 0.22)
const ACROSS := 5


func _open() -> void:
	open_goods("jewels", "Jewels")
	sheet("scene").add_child(piece("jewels/case"))
	word(sheet("scene"), marks["head"], Text.t("Rings and necklaces in your pack"), UiStyle.FADED)
	_lay_places()
	sheet("whole")
	spot = _first()
	_crossed = spot
	_lay_pack()


func _bare() -> String:
	return Text.t("No rings and no necklaces in your pack.")


# ---- the case --------------------------------------------------------------------------

func _goes(piece: Dictionary) -> String:
	return String(piece["itemId"]) if Jewels.is_one(piece) else ""


func _hung() -> Dictionary:
	return GameState.household.jewels()


func _spots() -> Array[String]:
	return Jewels.all()


func _place_room(slot: String) -> Rect2:
	var at: Array = marks["places"][slot]
	return Rect2(at[2], at[3], at[4], at[5])


## The jewel `id` the hero has with them, the one they wear before its twin; {}
## for none.
func _with_hero(id: String) -> Dictionary:
	var own := GameState.pack.gear.filter(func(one: Dictionary) -> bool: return one["itemId"] == id)
	return (own.filter(func(one: Dictionary) -> bool: return GameState.pack.is_equipped(one["uid"])) + own + [{}])[0]


## What the first E chooses: a jewel of the hero's whose bed waits for it, or
## the first that lies there.
func _first() -> String:
	var all := _spots()
	var waits := all.filter(func(id: String) -> bool: return not _hung().has(id) and not _with_hero(id).is_empty())
	return (waits + all.filter(func(id: String) -> bool: return _hung().has(id)) + all)[0]


func _places() -> void:
	var on := sheet("places")
	Layout.clear(on)
	for id in _spots():
		var laid := _in_place(id)
		var seen := laid if not laid.is_empty() else _with_hero(id)
		(book.get_node(id) as Control).tooltip_text = "" if seen.is_empty() else InventoryState.gear_name(seen)
		if seen.is_empty() or carry.holds(laid.get("uid", "-")):
			continue
		var picture := ItemIcons.large(id)
		var jewel := Book.drawn(picture, _place(id) - (picture.get_size() / 2.0).round())
		jewel.modulate = Color.WHITE if not laid.is_empty() else OUT
		on.add_child(jewel)


## The ring of light round the chosen bed: this page has no slips.
func _whole() -> void:
	var on := sheet("whole")
	Layout.clear(on)
	if spot != "" and not resting and not carry.going():
		on.add_child(ring(_place_room(spot), CHOSEN))


func _dress() -> void:
	pass


## Without what it weighs: no jewel weighs anything.
func _piece_card(piece: Dictionary, verb: String, line: String) -> Dictionary:
	return super(piece, verb, line).merged({"numbers": []}, true)


func _chosen_card() -> Dictionary:
	if resting:
		return {"words": "%s %s" % [Text.t("A bed for every jewel there is, and nobody sells one by mistake."), Text.t("Drag jewels in and out.")]}
	if spot == "":
		return _piece_card(rows[selected]["piece"], Text.t("lay it down"), "")
	if _hung().has(spot):
		return _piece_card(_in_place(spot), Text.t("put it on"), "")
	if not _with_hero(spot).is_empty():
		return _piece_card(_with_hero(spot), Text.t("lay it down"), "")
	if GameState.household.all_gear().any(func(one: Dictionary) -> bool: return one["itemId"] == spot):
		return {"words": Text.t("It's in your barrel, under everything else.")}
	return {"words": Jewels.hint(spot)}


# ---- what is done ----------------------------------------------------------------------

## `piece` into its bed, its twin flying back to the list if one lay there.
func _hang_up(piece: Dictionary) -> Vector2:
	var id := String(piece["itemId"])
	var twin := _in_place(id)
	if not GameState.household.lay_jewel(piece["uid"]):
		return _row_seen(piece)
	Sound.play("unequip")
	_crossed = id
	# The pack's last: one is back at the case, not at the first bed in it.
	if spot == "" and rows.size() == 1:
		spot = id
	_done(_laid(id))
	if not twin.is_empty():
		fly(ItemIcons.texture(id), _place(id), _row_seen(twin))
	return _place(id)


## Said of the jewel `id` just laid: its row's name too, once that is whole.
func _laid(id: String) -> String:
	var row := Jewels.row_of(id)
	if GameState.household.row_whole(row):
		return Text.t("%s: all five.") % row["name"]
	return Text.t("%s, in its own bed.") % InventoryState.gear_name(_in_place(id))


func _wear(id: String) -> void:
	var piece := _in_place(id)
	GameState.household.wear_jewel(id)
	Sound.play("equip")
	_done(Text.t("You put on %s.") % InventoryState.gear_name(piece))
	fly(ItemIcons.texture(id), _place(id), _row_seen(piece))


func _unhang(slot: String) -> bool:
	return GameState.household.take_jewel(slot)


func _redress() -> void:
	JewelCase.dress(world.view)


## The row of `piece`, or the end of the list it is past.
func _row_seen(piece: Dictionary) -> Vector2:
	return row_icon(clampi(_row_of(piece), first, first + int(marks["list"]["rows"]) - 1))


# ---- the hands -------------------------------------------------------------------------

func _command(event: InputEvent) -> Callable:
	if event.is_action_pressed("move_left", true):
		return _across.bind(-1)
	if event.is_action_pressed("move_right", true):
		return _across.bind(1)
	if event.is_action_pressed("drop"):
		return _into_pack
	return super(event)


## A cushion along its row; past either end of it, the pack.
func _across(by: int) -> void:
	if resting:
		_choose(spot)
		return
	var all := _spots()
	var at := all.find(_crossed if spot == "" else spot)
	var to := wrapi((ACROSS if spot == "" else at % ACROSS) + by, 0, ACROSS + 1)
	if to == ACROSS and rows.is_empty():
		to = 0 if by > 0 else ACROSS - 1
	if to == ACROSS:
		_select(selected)
	else:
		_choose(all[at - at % ACROSS + to])


func _step(by: int) -> void:
	if spot == "" or resting:
		super(by)
		return
	var all := _spots()
	_choose(all[wrapi(all.find(spot) + by * ACROSS, 0, all.size())])


func _primary() -> void:
	if resting:
		_choose(spot)
		return
	if spot != "" and _hung().has(spot):
		_wear(spot)
		return
	var piece: Dictionary = rows[selected]["piece"] if spot == "" else _with_hero(spot)
	if piece.is_empty():
		Sound.play("ui_deny")
		return
	var from := _row_seen(piece)
	var to := _hang_up(piece)
	fly(ItemIcons.texture(piece["itemId"]), from, to)


## X: the chosen one out of its bed, into the pack and on nobody.
func _into_pack() -> void:
	if spot != "" and not resting and _hung().has(spot):
		var id := spot
		fly(ItemIcons.texture(id), _place(id), _take_off(id))


func _tap_actions() -> Array[Dictionary]:
	return [{"label": "Into the pack", "call": _into_pack}, {"label": "Sort", "call": _sort}]


func _set_footer() -> void:
	var verb := String(_chosen_card().get("verb", ""))
	var acts := "{key:interact}  choose      " if resting else "" if verb == "" else "{key:interact}  " + verb + "      "
	if not resting and _hung().has(spot):
		acts += "X  into the pack      "
	say_keys(Layout.footer_for(reader, "{key:move_left}/{key:move_right}  case or pack      {key:move_up}/{key:move_down}  choose      " + acts + "Esc  close"))

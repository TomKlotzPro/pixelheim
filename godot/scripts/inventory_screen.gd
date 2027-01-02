class_name InventoryScreen
extends GoodsPage
## areas: screen
## The pack, a page of the courier's book (GoodsPage): the hero on a stamp in
## what they wear and in the chosen piece as well, tried on; the nine places
## round them, the numbers that gear makes, and a beam that weighs the
## satchel against what they can carry. Across the fold everything carried,
## by category, a piece of gear marked worn, better, worse or mixed
## (Trade.verdict). E equips, takes off, drinks or places; X drops one, Z the
## whole stack. A/D switch tabs, W/S choose, I or Esc closes, and every row
## and place takes the mouse or a finger, which carry a piece onto the hero or
## off them (Carry). The world holds still.
## The Craft tab is the guide to crafting (the web's craft tab): every recipe
## with its bill of materials and its station, crafted here with E at the
## forge, the cauldron or the home workbench, and away from them a first row
## that says where to go (and travels to the town gate once it's known).

const TABS := [
	["all", "All"], ["weapons", "Weapons"], ["apparel", "Apparel"], ["potions", "Potions"],
	["food", "Food"], ["misc", "Misc"], ["quest", "Quest"], ["craft", "Craft"],
]
## What each tab is drawn with (the first, the satchel).
const TAB_ICONS := {
	"weapons": "iron_sword", "apparel": "leather_armor", "potions": "potion_hp",
	"food": "dried_meat", "misc": "ember_shard", "quest": "chancellors_letter", "craft": "keepsake_hammer",
}
## Who keeps each trade's station, for the Craft tab.
const STATIONS := {"smithing": "Hilda's forge", "alchemy": "Vex's cauldron"}
## The places round the hero, and what each is called.
const PLACES := {
	"head": "Head", "neck": "Neck", "body": "Body", "hands": "Hands", "feet": "Feet",
	"weapon": "Weapon", "offhand": "Off-hand", "ring1": "Ring", "ring2": "Ring",
}
## From a key's cap's corner to its middle.
const CAP_MIDDLE := Vector2(5, 5.667)
## The level's number, printed on the stamp.
const PRINTED := Color("35504a")
## The satchel along its beam as the load changes.
const SLIDE_S := 0.3

## The world: for curing live ailments.
var world: World
var doll: HeroDoll
var _wears: Array[Dictionary] = []
var _share := -1.0
## The piece just carried off the hero: not tried on again until it's chosen.
var _off := ""


func _open() -> void:
	closing_actions = [&"inventory"]
	open_goods("pack", "Pack")
	var scene := sheet("scene")
	scene.add_child(piece("pack/country"))
	word(scene, marks["level"], str(GameState.hero.level), PRINTED, true)
	doll = HeroDoll.new()
	doll.position = HeroDoll.ROOM.position * Book.PX
	book.add_child(doll)
	# The title over the horns' tips, not under them.
	book.move_child(book.get_node("title"), -1)
	sheet("purse")
	_lay_places()
	sheet("numbers")
	_tips()
	sheet("beam")
	sheet("news")
	sheet("order")
	press(Rect2(marks["order"]["touch"][0], marks["order"]["touch"][1], marks["order"]["touch"][2], marks["order"]["touch"][3]), _sort).name = "sort"
	open_list()
	var touch: Array = marks["card"]["touch"]
	press(Rect2(touch[0], touch[1], touch[2], touch[3]), _primary)
	# Hurt on the first night, the pack opens on a potion
	# (PIX-508: I then E took the sword in hand off mid-fight).
	if Prologue.hurt(GameState.progression.prologue, GameState.hero.hp, int(GameState.hero.stats["maxHp"])):
		selected = Prologue.pack_row(_rows())
	elif GameState.progression.prologue == Prologue.CAP:
		selected = Prologue.cap_row(_rows())
	else:
		_to_better()
	_refresh()
	doll.breathe()


## The choice on the next piece better than what is worn, when one waits: the
## pack opens on it and E wears it.
func _to_better() -> void:
	var waiting := GameState.trade.better_waiting()
	if waiting.is_empty():
		return
	var all := _rows()
	for index in all.size():
		if all[index].has("piece") and all[index]["piece"]["uid"] == waiting[0]:
			selected = index
			return


## `status` is what the screen last said; the news slip under the hero is
## where it's read, and that the pack is too heavy when nothing newer is.
func _tell(text: String) -> void:
	status.text = text
	var on := sheet("news")
	Layout.clear(on)
	var over := GameState.pack.carried_weight() > Skills.carry_capacity(GameState.hero, GameState.pack)
	var says := Text.t(text) if text != "" else Text.t("Too heavy: slower") if over else ""
	if says != "":
		var mark: Dictionary = marks["news"]
		slip(on, "shared/label_on", mark["words"], mark["strip"], says, float(mark["words"]["box"][0]) + float(mark["words"]["box"][2]) / 2.0, UiStyle.LAMP)


## The keys along the bottom, only those that act on the chosen row
## (PIX-484: the Craft tab offered to equip, drop and sort its recipes): a
## recipe is crafted where its row says E crafts it (at its station, with
## what it takes: elsewhere E only says where), the guide travels home when
## a gate is open, and only what the pack holds is used or dropped. The
## sort's key stands over the list it orders.
func _set_footer() -> void:
	if rows.is_empty():
		say_keys("{key:move_left}/{key:move_right}  tabs      {key:inventory} / Esc  close")
		return
	var row := rows[selected]
	var acts := ""
	var verb := _verb(row)
	if verb != "" and not (row["kind"] == "guide" and world == null):
		acts = "{key:interact}  " + verb + "      "
	if not row["kind"] in ["guide", "recipe"] and not Catalog.item(row["item_id"]).get("quest", false):
		acts += "X  drop      "
		if int(row.get("count", 1)) > 1:
			acts += "Z  drop all      "
	var head := "{key:move_left}/{key:move_right}  tabs      {key:move_up}/{key:move_down}  choose      " + acts
	say_keys(Layout.footer_for(reader, head + "{key:inventory} / Esc  close"))


func _hands_changed() -> void:
	_set_footer()
	_order()


## Everything, after what the pack holds or wears has changed.
func _refresh() -> void:
	rows = _rows()
	selected = clampi(selected, 0, maxi(0, rows.size() - 1))
	var tabs: Array[Dictionary] = []
	for index in TABS.size():
		var kind: String = TABS[index][0]
		tabs.append({
			"word": Text.t(TABS[index][1]), "kind": kind, "count": _tab_count(kind) if index > 0 else -1,
			"icon": art("shared/satchel") if index == 0 else ItemIcons.texture(TAB_ICONS[kind]),
		})
	show_tabs(tabs)
	_purse()
	_places()
	_figures()
	_weigh()
	_order()
	_tell(status.text)
	_show_choice()
	pull()


## What the choice changes: the rows in sight, the card, the hero's clothes.
func _show_choice() -> void:
	if rows.is_empty():
		show_nothing(Text.t("Nothing here. Go hit some monsters."))
		show_card({})
	else:
		show_rows(rows, selected)
		show_card(_card(rows[selected]))
	_dress()


# ---- the hero's side -------------------------------------------------------------------

## The hero in what they wear, the chosen piece tried on over it.
func _dress() -> void:
	var trying := {}
	var row: Dictionary = rows[selected] if not rows.is_empty() else {}
	if row.has("piece") and row["piece"]["uid"] != _off:
		var slot := String(Catalog.item(row["item_id"]).get("slot", ""))
		# Lifted off them, they are without it.
		if slot != "":
			trying[slot] = "" if carry.holds(row["piece"]["uid"]) and GameState.pack.is_equipped(row["piece"]["uid"]) else row["item_id"]
	var worn := GameState.upkeep.hero_clad(trying)
	var layers := HeroDoll.layers(worn)
	if layers != _wears:
		_wears = layers
		doll.wear(worn)


func _purse() -> void:
	var on := sheet("purse")
	Layout.clear(on)
	var mark: Dictionary = marks["purse"]
	var sum := word(on, mark["number"], Text.thousands(GameState.pack.gold), UiStyle.INK, true)
	on.add_child(stamp("shared/purse", span(sum).x + float(mark["bag"][0]), mark["bag"][1]))


## The places round the figure, each to be pressed or carried from, and under
## them what lights up while something is carried.
func _lay_places() -> void:
	sheet("light")
	sheet("places")
	for slot: String in marks["places"]:
		var place := press(_place_room(slot).grow(-2), Callable())
		place.name = slot
		place.gui_input.connect(_on_place.bind(slot))


func _on_place(event: InputEvent, slot: String) -> void:
	if carry.took(event, (book.get_node(slot) as Control).position, _worn_at.bind(slot)):
		return
	var click := event as InputEventMouseButton
	if click != null and click.button_index == MOUSE_BUTTON_LEFT and not click.pressed:
		_reach(slot)


## The middle of the place `slot`, in the art's pixels, and the room of it.
func _place(slot: String) -> Vector2:
	return Vector2(marks["places"][slot][0], marks["places"][slot][1])


func _place_room(slot: String) -> Rect2:
	return Rect2(_place(slot) - Vector2(14, 14), Vector2(28, 28))


## What is in the place `slot`, {} for nothing.
func _in_place(slot: String) -> Dictionary:
	return GameState.pack.gear_by_uid(GameState.pack.equipped.get(slot, ""))


## The nine places: what is worn there on its stamp, its rim the piece's
## rarity (PIX-385), or a pencilled one of what goes there.
func _places() -> void:
	var on := sheet("places")
	Layout.clear(on)
	for slot: String in marks["places"]:
		var at: Array = marks["places"][slot]
		var worn := _in_place(slot)
		(book.get_node(slot) as Control).tooltip_text = Text.t(PLACES[slot]) if worn.is_empty() else InventoryState.gear_name(worn)
		if worn.is_empty() or carry.holds(worn["uid"]):
			on.add_child(stamp("pack/bare_" + slot.rstrip("12"), at[0], at[1]))
			continue
		on.add_child(stamp("pack/place_" + ("weapons" if slot == "weapon" else "apparel"), at[0], at[1]))
		var rarity := InventoryState.rank(worn)
		if rarity in ["fine", "epic", "unique"]:
			var rim := Panel.new()
			var style := StyleBoxFlat.new()
			style.draw_center = false
			style.border_color = tone(rarity)
			style.set_border_width_all(Book.PX)
			style.anti_aliasing = false
			rim.add_theme_stylebox_override("panel", style)
			rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
			rim.position = Vector2(int(at[0]) - 9, int(at[1]) - 9) * Book.PX
			rim.size = Vector2(18, 18) * Book.PX
			on.add_child(rim)
		on.add_child(icon(ItemIcons.texture(worn["itemId"]), at[0], at[1]))


# ---- by the hand -----------------------------------------------------------------------

## A piece as Carry takes it: let go on the "figure" or on the "list" it lands,
## and `lights` is where; carried off its place it is chosen, so its card says
## what it is.
func _carried(piece: Dictionary, onto: String, lights: Rect2, choose: Callable, lands: Callable) -> Dictionary:
	var over: Array = marks["over"][onto]
	return {
		"id": piece["uid"], "piece": piece, "picture": ItemIcons.texture(piece["itemId"]),
		"over": Rect2(over[0], over[1], over[2], over[3]), "lights": lights, "lands": lands,
		"lifted": func() -> void:
			_clicked = []
			Sound.play("ui_tick")
			choose.call(),
	}


## A piece nobody wears, from its row onto the hero.
func _lifts(index: int) -> Dictionary:
	var piece: Dictionary = listed[index].get("piece", {})
	if piece.is_empty() or GameState.pack.is_equipped(piece["uid"]):
		return {}
	var slot := String(Catalog.item(piece["itemId"])["slot"])
	if slot == "ring":
		slot = "ring2" if GameState.pack.equipped.has("ring1") and not GameState.pack.equipped.has("ring2") else "ring1"
	return _carried(piece, "figure", _place_room(slot), _select.bind(index), _changed_by_hand.bind(piece, slot))


## What the hero wears in the place `slot`, off them.
func _worn_at(_at: Vector2, slot: String) -> Dictionary:
	var piece := _in_place(slot)
	if piece.is_empty():
		return {}
	return _carried(piece, "list", _list_room(), _show_piece.bind(piece), _changed_by_hand.bind(piece, "")).merged({"at": _place(slot)})


## Let go where it goes, the carried piece, which is the chosen one, does what
## E does; where its picture comes to rest: the place `slot`, or its row.
func _changed_by_hand(piece: Dictionary, slot: String) -> Vector2:
	_off = String(piece["uid"]) if slot == "" else ""
	_primary()
	return _place(slot) if slot != "" else row_icon(_row_of(piece))


## Where `piece` is in the list, -1 for not there.
func _row_of(piece: Dictionary) -> int:
	return rows.find_custom(func(row: Dictionary) -> bool: return row.get("piece", {}).get("uid", "") == piece["uid"])


func _list_room() -> Rect2:
	var m: Dictionary = marks["list"]
	return Rect2(m["at"][0], m["at"][1], m["wide"], int(m["step"]) * int(m["rows"]))


func _aloft() -> void:
	_places()
	_show_choice()
	_light()


## Where what is carried goes, in lamplight, brighter once it is over it.
func _light() -> void:
	var on := sheet("light")
	Layout.clear(on)
	if not carry.going():
		return
	var room: Rect2 = carry.aloft["lights"]
	var out := ring(room)
	var light := out.get_theme_stylebox("panel") as StyleBoxFlat
	light.draw_center = true
	# Softer over the whole of the list, for its words to be read.
	light.bg_color = Color("f6dc8a", (0.9 if carry.over else 0.45) * (0.4 if room == _list_room() else 1.0))
	on.add_child(out)


## A place pressed: what is worn there chosen, and taken off by a second.
func _reach(slot: String) -> void:
	var piece := _in_place(slot)
	if piece.is_empty():
		return
	if not rows.is_empty() and rows[selected].get("piece", {}).get("uid", "") == piece["uid"]:
		_primary()
	else:
		_show_piece(piece)


## `piece` chosen in the list of everything.
func _show_piece(piece: Dictionary) -> void:
	if TABS[tab][0] != "all":
		_switch(0)
	_select(_row_of(piece))


## Attack, armour and the three stats gear adds to, the gear's share in
## green after each.
func _figures() -> void:
	var on := sheet("numbers")
	Layout.clear(on)
	var hero := GameState.hero
	for one: Array in [["attack", Text.t("attack").capitalize(), HeroRules.attack(hero, GameState.pack)], ["armor", Text.t("Armour"), HeroRules.total_defense(hero, GameState.pack)]]:
		var mark: Dictionary = marks[one[0]]
		on.add_child(icon(ItemIcons.stat(one[0]), mark["icon"][0], mark["icon"][1]))
		word(on, mark["words"], one[1], UiStyle.FADED)
		word(on, mark["number"], str(one[2]), UiStyle.INK, true)
	for stat: String in marks["stats"]:
		var mark: Dictionary = marks["stats"][stat]
		word(on, mark["words"], Text.t(Skills.ABBR[stat]), UiStyle.FADED)
		var number := word(on, mark["number"], str(hero.stats[stat]), UiStyle.INK, true)
		var granted := GameState.pack.granted_stat(stat)
		if granted > 0:
			word(on, mark["plus"], "+%d" % granted, UiStyle.GAIN, true, Vector2(span(number).y + 1.5 - float(mark["plus"]["box"][0]), 0))


## What each number means, under the mouse.
func _tips() -> void:
	for stat: String in marks["stats"]:
		var box: Array = marks["stats"][stat]["words"]["box"]
		var tip := press(Rect2(box[0], box[1], box[2], 16), Callable(), Text.t(CreateScreen.STAT_NAMES[stat]) + "\n" + Text.t(Skills.BLURBS[stat]))
		tip.mouse_default_cursor_shape = Control.CURSOR_ARROW
	var beam := press(Rect2(114, 161, 92, 47), Callable())
	beam.name = "beam"
	beam.mouse_default_cursor_shape = Control.CURSOR_ARROW


## What the pack weighs against what the hero can carry (Skills.load_pace):
## the satchel slides out along the beam to its new place.
func _weigh() -> void:
	var carried := GameState.pack.carried_weight()
	var most := Skills.carry_capacity(GameState.hero, GameState.pack)
	(book.get_node("beam") as Control).tooltip_text = Text.t("Too heavy: you walk slower, and a chest with something in it won't open until the pack is lighter. Each point of strength carries 3 more.") if carried > most else Text.t("What the pack weighs, and what you can carry: each point of strength carries 3 more.")
	var share := float(carried) / maxi(1, most)
	var was := _share
	_share = share
	_hang(share, carried, most)
	if was >= 0.0 and was != share and share <= 1.0 and not GameState.settings.reduce_motion:
		_hang(was, carried, most)
		create_tween().tween_method(_hang.bind(carried, most), minf(was, 1.0), share, SLIDE_S).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)


## The satchel on the beam at `share` of a full load, fuller as it goes; over
## it the beam tips.
func _hang(share: float, carried: int, most: int) -> void:
	var on := sheet("beam")
	Layout.clear(on)
	var mark: Dictionary = marks["load"]
	var over := share > 1.0
	var x := float(mark["over"][0])
	var y := float(mark["over"][1])
	var fullness: Array = mark["fullness"]
	var size := fullness.size() + 1
	if over:
		on.add_child(piece("pack/beam_over"))
	else:
		x = roundf(lerpf(mark["run"][0], mark["run"][1], share))
		y = float(mark["beam"][1])
		size = 1 + fullness.filter(func(full: float) -> bool: return share > full).size()
		on.add_child(piece("pack/beam"))
		var full := piece("pack/beam_full")
		full.texture = Ink.part(full.texture, Rect2(0, 0, clampf(x + 1.0 - full.position.x / Book.PX, 0.0, full.texture.get_width()), full.texture.get_height()))
		full.size = (full.texture as AtlasTexture).region.size * Book.PX
		on.add_child(full)
	on.add_child(stamp("pack/satchel_%d" % size, x, y + float(mark["satchel"])))
	on.add_child(stamp("pack/runner", x, y))
	var side := "" if share >= 0.5 else "_light"
	word(on, mark["words" + side], Text.t("Load"), UiStyle.LAMP if over else UiStyle.FADED)
	var number := word(on, mark["number" + side], "%d/%d" % [carried, most], UiStyle.LAMP if over else UiStyle.INK, true)
	number.name = "carry"
	number.set_meta("said", "%d/%d%s" % [carried, most, " over" if over else ""])


# ---- the list --------------------------------------------------------------------------

## Over the list: how it's sorted, its key beside it, and what the columns
## hold; in the Craft tab, the hero's standing in the chosen recipe's trade.
func _order() -> void:
	var on := sheet("order")
	Layout.clear(on)
	var mark: Dictionary = marks["order"]
	var crafts: bool = TABS[tab][0] == "craft"
	(book.get_node("sort") as Control).visible = not crafts
	if crafts:
		var job := "smithing"
		if not rows.is_empty() and rows[selected]["kind"] == "recipe":
			job = rows[selected]["entry"]["job"]["id"]
		word(on, mark["words"], Text.t("You: %s") % Economy.job_line(GameState.hero.jobs, job), UiStyle.FADED)
		return
	on.add_child(_cap("{key:sort}", Vector2(mark["key"][0], mark["key"][1])))
	word(on, mark["words"], Text.t("Sorted by %s") % sort_name(GameState.settings.pack_sort), UiStyle.FADED)
	if TABS[tab][0] == "quest":
		return
	on.add_child(stamp("shared/weight", marks["heads"]["weight"][0], marks["heads"]["weight"][1]))
	on.add_child(stamp("shared/coin", marks["heads"]["worth"][0], marks["heads"]["worth"][1]))


## Gear first, then stacks, each by category then name; the tab filters.
func _rows() -> Array[Dictionary]:
	var category: String = TABS[tab][0]
	if category == "craft":
		return _craft_rows()
	return GameState.pack.listing(category, GameState.settings.pack_sort)


## The Craft tab: where to craft, then every recipe by trade and level.
func _craft_rows() -> Array[Dictionary]:
	var out: Array[Dictionary] = [{"kind": "guide", "item_id": ""}]
	var here := _jobs_here()
	var entries := Economy.recipes_in_order(GameState.progression.story_seen)
	# What can be made here first, then each trade by level and name.
	for made_here: bool in [true, false]:
		for entry: Dictionary in entries:
			if (entry["job"]["id"] in here) == made_here:
				out.append({"kind": "recipe", "item_id": entry["itemId"], "entry": entry})
	return out


## The trades that craft where the hero stands.
func _jobs_here() -> Array[String]:
	return Economy.jobs_here(GameState.world.map_id, GameState.settlement.house.get("workbench", false))


## The town gate, when it's known and the hero is away from town, and in no
## dungeon: where the guide row travels.
func _town_gate() -> Dictionary:
	if GameState.world.map_id.begins_with("town") or Waypoints.shut(GameState.world.map_id):
		return {}
	for waypoint: Dictionary in Interactables.waypoints():
		if waypoint["id"] == "town_gate" and Interactables.waypoint_usable(waypoint, GameState.world.discovered, GameState.settlement.settlers):
			return waypoint
	return {}


## The guide: at a station it says so; away from them it says where they are.
func _guide_lines() -> Array[String]:
	var here := _jobs_here()
	if not here.is_empty():
		var where: String = Text.t("your workbench") if RoomArt.at_home(GameState.world.map_id) else Text.mid(Text.t(STATIONS[here[0]]))
		return [Text.t("At %s") % where, Text.t("E crafts any recipe below you have the makings for.")]
	# Where each stands today: a stall on the square until its house is up.
	var done := Town.done_projects(GameState.settlement)
	var away := "%s. %s. %s" % [Economy.station_hint("smithing", done), Economy.station_hint("alchemy", done), Text.t("A bought house can fit a workbench.")]
	if not _town_gate().is_empty():
		return [Text.t("The stations are in town"), away + Text.t(" E travels to the gate.")]
	return [Text.t("The stations are in town"), away]

func _fill_row(row: Control, one: Dictionary, chosen: bool) -> void:
	var m: Dictionary = marks["list"]
	var kind := String(one["kind"])
	var ink := tone(InventoryState.rank(one.get("piece", {})), UiStyle.LAMP if chosen else UiStyle.INK)
	var picture := ItemIcons.texture(one["item_id"]) if kind != "guide" else ItemIcons.texture("keepsake_hammer")
	if kind in ["guide", "recipe"]:
		# Each material with how many are carried; the guide, the trades'
		# standing, always in view (PIX-143).
		var line := "%s   %s" % [Economy.job_line(GameState.hero.jobs, "smithing"), Economy.job_line(GameState.hero.jobs, "alchemy")]
		if kind == "recipe":
			var entry: Dictionary = one["entry"]
			var can := Economy.can_craft(entry, GameState.pack.items, GameState.hero.jobs)
			var needs: PackedStringArray = []
			for need: String in entry["needs"]:
				needs.append("%s %d/%d" % [Catalog.item_name(need), mini(Catalog.held(GameState.pack.items, need), entry["needs"][need]), entry["needs"][need]])
			line = "   ".join(needs)
			if not can:
				picture = SkillsScreen.pencilled(picture, "far")
				ink = UiStyle.LAMP if chosen else UiStyle.FADED
			row.add_child(stamp("shared/can" if can else "shared/cannot", m["can"][0], m["can"][1]))
		row.add_child(icon(picture, m["icon"][0], m["icon"][1]))
		word(row, m["name_free"], _row_name(one), ink, true)
		word(row, m["needs"], line, UiStyle.FADED)
		return
	row.add_child(icon(picture, m["icon"][0], m["icon"][1]))
	var item := Catalog.item(one["item_id"])
	var line := row_line(one)
	var mark := verdict_mark(one) if kind == "gear" else ""
	var down := Vector2(0, 0.0 if line != "" else float(m["alone"]))
	var name := word(row, m["name" if mark != "" else "name_free"], _row_name(one), ink, true, down)
	if int(one.get("count", 1)) > 1:
		word(row, m["many"], "\u00d7%d" % one["count"], UiStyle.FADED, true, down + Vector2(span(name).y + 2.0 - float(m["many"]["box"][0]), 0))
	word(row, m["line"], line, UiStyle.FADED)
	if mark != "":
		row.add_child(stamp("shared/" + mark, m["mark"][0], m["mark"][1]))
	# In a quick slot: its key, where a worn piece has its postmark.
	var slot := GameState.upkeep.quick_slot(one["item_id"]) if _drinks(one) else -1
	if slot >= 0:
		row.add_child(_cap("{key:%s}" % Controls.QUICK[slot], Vector2(m["mark"][0], m["mark"][1]) - CAP_MIDDLE))
	if not item.get("quest", false):
		word(row, m["weight"], str(int(item["weight"])), UiStyle.FADED)
		word(row, m["worth"], Text.thousands(_worth(one)), UiStyle.INK, true)


## What a piece's row is stamped with, told apart by its shape, never by
## colour alone: worn, or better, worse, mixed or the same (Trade.verdict).
func verdict_mark(row: Dictionary) -> String:
	return "postmark" if GameState.pack.is_equipped(row["piece"]["uid"]) else GameState.trade.verdict(row["piece"])


## Whether a row is something one drinks or eats: what a quick slot takes.
func _drinks(row: Dictionary) -> bool:
	return row["kind"] == "stack" and Upkeep.is_taken(Catalog.item(row["item_id"]))


## A row's name as the list writes it: a piece's whole title (its rarity,
## depth and best affix), a stack's name.
func _row_name(row: Dictionary) -> String:
	if row["kind"] == "gear":
		return InventoryState.gear_name(row["piece"])
	if row["kind"] == "guide":
		return _guide_lines()[0]
	return Catalog.item_name(row["item_id"])


static func _worth(row: Dictionary) -> int:
	return Economy.gear_value(row["piece"]) if row["kind"] == "gear" else int(Catalog.item(row["item_id"])["value"])


## What a tab holds: rows of the pack, or for Craft what can be made now.
func _tab_count(category: String) -> int:
	if category == "craft":
		return Economy.recipes().filter(func(entry: Dictionary) -> bool:
			return Economy.offered(entry, GameState.progression.story_seen) and Economy.can_craft(entry, GameState.pack.items, GameState.hero.jobs)
		).size()
	return GameState.pack.listing(category).size()


## A sort's name for the "Sorted by" line: the SORTS are ids.
static func sort_name(sort: String) -> String:
	match sort:
		"kind":
			return Text.t("kind")
		"value":
			return Text.t("value")
		"weight":
			return Text.t("weight")
		"name":
			return Text.t("name")
	return sort


## On a phone, the tap bar's own buttons (PIX-214): X, Z and R by touch.
func _tap_actions() -> Array[Dictionary]:
	return [
		{"label": "Drop", "call": _drop.bind(false)},
		{"label": "Drop all", "call": _drop.bind(true)},
		{"label": "Set key", "call": _put_next},
		{"label": "Sort", "call": _sort},
	]


## R: the next order (InventoryState.SORTS), remembered between sessions.
func _sort() -> void:
	var sorts := InventoryState.SORTS
	var settings := GameState.settings
	settings.pack_sort = sorts[(sorts.find(settings.pack_sort) + 1) % sorts.size()]
	settings.save_file()
	selected = 0
	_refresh()

## The chosen row's card: what it is, what wearing it would change, what E
## does to it.
func _card(row: Dictionary) -> Dictionary:
	var out := {"name": _row_name(row), "verb": _verb(row), "words": _about(row), "kind": "craft"}
	if row["kind"] == "guide":
		out["icon"] = ItemIcons.large("keepsake_hammer")
		return out
	var item := Catalog.item(row["item_id"])
	out["icon"] = ItemIcons.large(row["item_id"])
	out["kind"] = item["category"]
	# What a quest gives is neither weighed nor sold.
	var kept: bool = item.get("quest", false)
	out["worth"] = "" if kept else Text.thousands(_worth(row))
	if row["kind"] == "recipe":
		# The words say its trade and where; the line, what it gives.
		out["line"] = stat_line(item, 0)
		return out
	var weighs := {"label": Text.t("Weight"), "now": str(int(item["weight"]))}
	if row["kind"] != "gear":
		out["line"] = row_line(row)
		out["numbers"] = [weighs] if not (_drinks(row) or kept) else []
		out["puts"] = _drinks(row)
		out["spare"] = kept
		return out
	var piece: Dictionary = row["piece"]
	out["rarity"] = InventoryState.rank(piece)
	out["worn"] = GameState.pack.is_equipped(piece["uid"])
	out["line"] = ranked(piece["itemId"], row_line(row))
	if GameState.trade.verdict(piece) == "":
		out["numbers"] = [weighs]
		return out
	# Not worn: number by number against what it would replace, and the stat
	# it scales with when the weapon in hand scales with another.
	var worn := GameState.trade.worn_against(piece["itemId"])
	out["line"] = ranked(piece["itemId"], Text.t("Worn: %s") % InventoryState.gear_name(worn) if not worn.is_empty() else Text.t("Worn: nothing there"))
	out["numbers"] = changes(piece, worn)
	if not worn.is_empty():
		var was := int(Catalog.item(worn["itemId"])["weight"])
		if was != int(item["weight"]):
			(out["numbers"] as Array).append({"label": weighs["label"], "now": str(was), "then": weighs["now"], "better": int(item["weight"]) < was})
		if not Trade.same_scaling(piece, worn):
			out["words"] = "%s. %s" % [Text.t("Scales with %s") % Text.t(Skills.ABBR.get(String(item.get("scaling", "strength")), "STR")), out["words"]]
	if GameState.trade.spare(piece):
		out["words"] = "%s %s" % [Text.t("Hilda's forge pays best for it, or salvages it for parts."), out["words"]]
	return out


## On what one drinks or eats, across the card's foot from what E does: the
## keys that put it in a quick slot, for the mouse too.
func show_card(says: Dictionary) -> void:
	super(says)
	if not says.get("puts", false):
		return
	var on := sheet("card")
	var m: Dictionary = marks["card"]
	var caps := UiStyle.keys("/".join(range(Controls.QUICK.size()).map(Controls.puts)), false, true)
	on.add_child(caps)
	caps.position = Vector2(m["label"]["box"][0], m["key"][1]) * Book.PX
	var box: Array = (m["button"]["box"] as Array).duplicate()
	box[0] = m["label"]["box"][0] + caps.get_combined_minimum_size().x / Book.PX + 2.5
	word(on, (m["button"] as Dictionary).merged({"box": box, "align": "left"}, true), Text.t("set key"), UiStyle.FADED, true)


## The chosen row in full, under the list: what an item is, where a recipe
## is made and what it makes, or the craft guide's whole advice.
func _about(row: Dictionary) -> String:
	match String(row["kind"]):
		"guide":
			return _guide_lines()[1]
		"recipe":
			var entry: Dictionary = row["entry"]
			var job: String = entry["job"]["id"]
			var about := Text.t("%s %d, at %s.") % [Economy.job_name(job), entry["job"]["level"], Text.mid(Text.t(STATIONS[job]))]
			if int(GameState.hero.jobs[job]["level"]) < int(entry["job"]["level"]):
				about += Text.t(" You are %s.") % Economy.job_line(GameState.hero.jobs, job)
			# What's missing and where it comes from (PIX-143), else what it is.
			var missing: Array[String] = []
			for need: String in entry["needs"]:
				if Catalog.held(GameState.pack.items, need) < entry["needs"][need]:
					# The nearest lead true now (PIX-184), or at least its name.
					var lead := Economy.where_to_find(need, GameState.town_tier(), GameState.trade.stock_stage())
					missing.append(lead if lead != "" else Catalog.item_name(need))
			if missing.is_empty():
				return about + " " + String(Catalog.item(row["item_id"]).get("description", ""))
			return about + " " + Text.listed(missing) + "."
	var item := Catalog.item(row["item_id"])
	var said := String(item.get("description", ""))
	if item.has("set"):
		said = "%s %s." % [said, Catalog.set_line(item["set"], int(GameState.pack.set_counts().get(item["set"], 0)))]
	# A trophy says where it goes and what it gives there (PIX-657: the
	# Last Biscuit's card never said, and a notice had promised one).
	if Town.trophy_buffs().has(row["item_id"]):
		said = "%s %s %s." % [said, Text.t("A trophy for the shelf at home."), Town.trophy_buffs()[row["item_id"]]["label"]]
	# A piece's quirk (PIX-621), in a line after what it is; a unique's before
	# it, with who it is for.
	var quirk := InventoryState.quirk_line(row["item_id"], row.get("piece", {}))
	if Catalog.is_unique(row["item_id"]):
		return "%s. %s %s" % [quirk, Uniques.suits(row["item_id"]), said]
	return said if quirk == "" else "%s %s." % [said, quirk]

## What a thing does, in its row: a piece's damage or armour with the forge's
## and the deep's bonus, its affixes and what was quenched (PIX-218); what a
## stack gives.
static func row_line(row: Dictionary) -> String:
	var item := Catalog.item(row["item_id"])
	if row["kind"] != "gear":
		return stat_line(item, 0)
	var piece: Dictionary = row["piece"]
	return stat_line(item, int(piece["bonus"]) + int(piece.get("deepBonus", 0)), InventoryState.shown_affixes(piece))


## A card's line about `item_id`, begun with its rank when it is one of a kind.
static func ranked(item_id: String, line: String) -> String:
	return "%s   %s" % [Text.t("Unique"), line] if Catalog.is_unique(item_id) else line


## An item's numbers on one line (itemStatLine), a piece's affixes with
## them (PIX-191).
static func stat_line(item: Dictionary, bonus: int, affixes := {}) -> String:
	var parts: PackedStringArray = []
	for key: String in ["damage", "armor"]:
		if item.has(key):
			var sum := (Text.t("Damage %d") if key == "damage" else Text.t("Armour %d")) % (int(item[key]) + bonus)
			if bonus > 0:
				sum += " (%d+%d)" % [item[key], bonus]
			parts.append(sum + (" " + Text.t(Skills.ABBR[item.get("scaling", "strength")]) if key == "damage" else ""))
	for given: Dictionary in [item.get("grants", {}), affixes]:
		for stat: String in given:
			parts.append("+%d %s" % [int(given[stat]), Text.t(stat.substr(0, 3).to_upper())])
	if item.has("restoreHp"):
		parts.append(Text.t("+%d HP") % GameState.upkeep.hp_restore(item))
	if item.has("restoreMp"):
		parts.append("+%d %s" % [item["restoreMp"], Skills.resource_label(GameState.hero.role_id)])
	if item.has("cures"):
		parts.append(Text.t("cures %s") % Ailments.label(item["cures"]))
	return "   ".join(parts)


## What E does to a row, in words: equip or take off gear, use a drinkable
## or edible; nothing when it does nothing.
func _verb(row: Dictionary) -> String:
	match String(row["kind"]):
		"guide":
			return Text.t("travel") if not _town_gate().is_empty() else ""
		"recipe":
			var entry: Dictionary = row["entry"]
			return Text.t("craft it") if String(entry["job"]["id"]) in _jobs_here() and Economy.can_craft(entry, GameState.pack.items, GameState.hero.jobs) else ""
		"gear":
			return Text.t("take it off") if GameState.pack.is_equipped(row["piece"]["uid"]) else Text.t("put it on")
	if row.get("item_id", "") == Garrison.doc()["item"]:
		return Text.t("read it")
	return Text.t("use") if _drinks(row) else ""


# ---- the hands -------------------------------------------------------------------------

func _command(event: InputEvent) -> Callable:
	var command := Layout.paging(reader, event)
	if command.is_valid():
		return command
	if event.is_action_pressed("move_left"):
		command = _switch.bind(tab - 1)
	elif event.is_action_pressed("move_right"):
		command = _switch.bind(tab + 1)
	elif event.is_action_pressed("move_up", true):
		command = _select.bind(selected - 1)
	elif event.is_action_pressed("move_down", true):
		command = _select.bind(selected + 1)
	elif event.is_action_pressed("interact"):
		command = _primary
	elif event.is_action_pressed("drop"):
		command = _drop.bind(false)
	elif event.is_action_pressed("drop_all"):
		command = _drop.bind(true)
	elif Controls.own_pressed(event, "sort"):
		command = _sort
	else:
		for slot in Controls.QUICK.size():
			if event.is_action_pressed(Controls.QUICK[slot]) or event.is_action_pressed("skill_%d" % (slot + 1)):
				command = _put.bind(slot)
	return command


func _switch(index: int) -> void:
	tab = wrapi(index, 0, TABS.size())
	selected = 0
	first = 0
	status.text = ""
	Sound.play("ui_tick")
	_refresh()


func _select(index: int) -> void:
	if rows.is_empty():
		return
	var to := wrapi(index, 0, rows.size())
	if to != selected:
		Sound.play("ui_tick")
	# A line said of one row isn't left under the next (PIX-472's refusals).
	if to != selected and status.text != "":
		_tell("")
	_off = ""
	selected = to
	_show_choice()
	if TABS[tab][0] == "craft":
		_order()
	draw_choice()


func _thing(index: int) -> Variant:
	var row: Dictionary = rows[index]
	return [tab, row["piece"]["uid"] if row.has("piece") else row.get("item_id", index)]


func _primary() -> void:
	if rows.is_empty():
		return
	var row: Dictionary = rows[selected]
	if row["kind"] == "guide":
		var gate := _town_gate()
		if not gate.is_empty() and world != null:
			close()
			world.departure.travel_to(gate)
			world.messages.flash(Text.t("You travel to %s.") % gate["name"])
		return
	if row["kind"] == "recipe":
		_craft(row["entry"])
		_refresh()
		return
	if row["kind"] == "gear":
		var piece: Dictionary = row["piece"]
		if GameState.pack.is_equipped(piece["uid"]):
			for slot: String in GameState.pack.equipped:
				if GameState.pack.equipped[slot] == piece["uid"]:
					GameState.upkeep.unequip(slot)
					break
			status.text = Text.t("%s goes back in the pack.") % InventoryState.gear_name(piece)
			Sound.play("unequip")
		elif GameState.upkeep.equip(piece["uid"]):
			status.text = Text.t("You put on %s.") % InventoryState.gear_name(piece)
			Sound.play("equip")
		else:
			status.text = "That can't be worn."
	else:
		var item_id: String = row["item_id"]
		if item_id == Garrison.doc()["item"]:
			(world if world != null else get_parent()).add_child(RegisterScreen.new())
			close()
			return
		# In a fight a drink that mends takes its moment out there, on the
		# heal key's cooldown (PIX-694): opening the pack is no quicker.
		if world != null and world.foes.in_fight() and Upkeep.is_mending(Catalog.item(item_id)) and GameState.hero.hp < int(GameState.hero.stats["maxHp"]):
			if world.player.health.may_drink():
				close()
				world.player.health.press_drink(item_id)
			else:
				_tell("You've only just had one.")
			return
		var used := GameState.upkeep.use_item(item_id, world.player.ailments.kinds() if world != null else [])
		if not used["used"]:
			# Kept, and why (PIX-472), when it would have done nothing.
			status.text = used["text"] if used["text"] != "" else "Nothing to do with that here."
		else:
			Sound.play("item_use")
			status.text = used["text"]
			if used["cures"] != "" and world != null and world.player.ailments.cure(used["cures"]):
				status.text += Text.t(" Cured %s.") % Ailments.label(used["cures"])
	_refresh()


## A quick slot's key: the chosen potion or food goes in it, or out again if
## it was put there already.
func _put(slot: int) -> void:
	if rows.is_empty():
		return
	var row: Dictionary = rows[selected]
	if not _drinks(row):
		_tell("Only what you drink or eat goes in a quick slot.")
		return
	var key := Controls.say("{key:%s}" % Controls.QUICK[slot])
	var stays := GameState.upkeep.put_quick(row["item_id"], slot)
	Sound.play("skill_docked")
	status.text = Text.t("%s is on key %s.") % [_row_name(row), key] if stays else Text.t("%s comes off key %s.") % [_row_name(row), key]
	_refresh()


## A finger's way: the slot after the one the chosen thing is in, the first
## if it is in none.
func _put_next() -> void:
	if not rows.is_empty():
		_put((GameState.upkeep.quick_slot(rows[selected]["item_id"]) + 1) % Controls.QUICK.size())


## A recipe crafted where the hero stands, or why it can't be.
func _craft(entry: Dictionary) -> void:
	var why := Economy.craft_refusal(entry, GameState.pack.items, GameState.hero.jobs, String(entry["job"]["id"]) in _jobs_here(), Town.done_projects(GameState.settlement))
	if why != "":
		_tell(why)
		return
	# Not with what a taken delivery needs, unless asked twice (PIX-206).
	var ask := GameState.questing.ask_before_dip("craft:" + String(entry["id"]), entry["needs"])
	if ask != "":
		_tell(ask)
		return
	var made := GameState.trade.craft(entry["id"])
	if made["made"]:
		Sound.play("craft")
		status.text = Text.t("You craft %s%s. %s") % [Catalog.item_name(entry["itemId"]), Text.t(" (two!)") if made["count"] > 1 else "", made["level_line"]]


## A drop can't be undone: it waits for the same key again (PIX-201: on
## another keyboard the key under a finger may not be the one it seems),
## unless all that goes is junk.
var _drop_armed := ""
var _drop_armed_at := -10.0
const DROP_CONFIRM_SECONDS := 3.0


func _drop(whole_stack: bool) -> void:
	if rows.is_empty():
		return
	var row: Dictionary = rows[selected]
	if row["kind"] in ["guide", "recipe"]:
		return
	# What can't go says so on the first key, never after asking (PIX-348).
	var kept := keeps(row, GameState.pack, GameState.progression)
	if kept != "":
		_tell(kept)
		return
	var count := int(row.get("count", 1)) if whole_stack else 1
	if row["kind"] == "gear" or Trade.junk_count(row["item_id"], int(row["count"])) < count:
		var which := "%s|%s|%s" % [row["kind"], row.get("item_id", ""), String(row.get("piece", {}).get("uid", ""))]
		var now := GameClock.seconds()
		var what: String = InventoryState.gear_name(row["piece"]) if row["kind"] == "gear" else Text.count(count, Catalog.item_name(row["item_id"]))
		var question := Text.t("Drop %s for good? Press %s again.") % [what, Controls.shown("Z" if whole_stack else "X")]
		# Only the key it named answers, and only while it still shows (PIX-612:
		# Z took X's question, and so did a question cleared by a step off the row).
		if _drop_armed != which or status.text != question or now - _drop_armed_at > DROP_CONFIRM_SECONDS:
			_drop_armed = which
			_drop_armed_at = now
			_tell(question)
			return
		_drop_armed = ""
	if row["kind"] == "gear":
		var piece: Dictionary = row["piece"]
		GameState.upkeep.drop_gear(piece["uid"])
		Sound.play("item_drop")
		status.text = Text.t("You leave %s behind.") % InventoryState.gear_name(piece)
	else:
		GameState.upkeep.drop_item(row["item_id"], count)
		Sound.play("item_drop")
		status.text = Text.t("You drop %s.") % Text.count(count, Catalog.item_name(row["item_id"]))
	_refresh()


## Why a row can't be dropped, "" when it can: worn, the only one there is, a
## quest's, or Sela's cap while the Night of Ash waits on it (PIX-344).
static func keeps(row: Dictionary, pack: InventoryState, progression: ProgressionState) -> String:
	if row["kind"] == "gear" and pack.is_equipped(row["piece"]["uid"]):
		return "Take it off before you drop it."
	var item_id: String = row["piece"]["itemId"] if row["kind"] == "gear" else row["item_id"]
	if Catalog.item(item_id).get("quest", false) or Catalog.is_unique(item_id) or Prologue.keeps(progression.prologue, item_id):
		return "You'd better hold on to that."
	return ""

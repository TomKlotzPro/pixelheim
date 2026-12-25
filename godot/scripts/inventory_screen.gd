class_name InventoryScreen
extends Screen
## areas: screen
## The pack and the paperdoll (Inventory.tsx): the hero dressed in what they
## wear, nine slots around them and the numbers that gear makes; beside it
## everything carried, by category, a piece of gear marked better, worse or
## mixed against what's worn (Trade.verdict). E equips, takes off, drinks or places;
## X drops one, Z the whole stack. A/D switch tabs, W/S choose, I or Esc
## closes, and every row and slot is clickable. The world holds still.
## The Craft tab is the guide to crafting (the web's craft tab): every recipe
## with its bill of materials and its station, crafted here with E at the
## forge, the cauldron or the home workbench, and away from them a first row
## that says where to go (and travels to the town gate once it's known).

const TABS := [
	["all", "All"], ["weapons", "Weapons"], ["apparel", "Apparel"], ["potions", "Potions"],
	["food", "Food"], ["misc", "Misc"], ["craft", "Craft"],
]
## Who keeps each trade's station, for the Craft tab.
const STATIONS := {"smithing": "Hilda's forge", "alchemy": "Vex's cauldron"}
## Slots down the doll's left, then its right.
const DOLL_LEFT := [["head", "Head"], ["neck", "Neck"], ["body", "Body"], ["hands", "Hands"], ["feet", "Feet"]]
const DOLL_RIGHT := [["weapon", "Weapon"], ["offhand", "Off-hand"], ["ring1", "Ring"], ["ring2", "Ring"]]
## The paperdoll's card and the pack's page beside it (PIX-388): a gap
## apart, each the screen's page, the tabs standing on the page's top edge.
const DOLL := Rect2(80, 96, 320, 536)
## Where the doll's numbers start (StatBlock, PIX-626): the slots' own gap
## under the left column's last slot (five at 62 apart from the inset, 56
## tall), so that overloaded they end the page's inset over its foot.
const STATS_TOP := UiStyle.INSET + 4 * 62 + 56 + 6
const PAGE := Rect2(416, 96, 784, 536)
## The list's window, the page's inset in: six whole rows (PIX-576: 390 cut
## the seventh through its name), leaving the strip under it room for a
## whole name, three lines about it and the news.
const LIST := Vector2(PAGE.size.x - 2 * UiStyle.INSET, 6 * ROW_HEIGHT + 5 * 4)
## What the list gives the strip under it with Large reading text (PIX-484):
## five whole rows (PIX-543: 294 cut the fifth's foot, which read as a list
## stopped mid-row), and three lines of the big type about the chosen one.
const LIST_LARGE := 5 * ROW_HEIGHT + 4 * 4
## The most lines about the chosen row before they page.
const ABOUT_LINES := 3
const LIST_TOP := PAGE.position.y + UiStyle.INSET
## A row: two lines of type in its frame (the list scrolls by it).
const ROW_HEIGHT := 56
const LIST_LEFT := PAGE.position.x + UiStyle.INSET
## A tab, the kit's.
const TAB_HEIGHT := 36.0
## Between a row's icon, its words and the right-hand column.
const ROW_GAP := 10
## What an empty slot shows, faintly: the kind of thing that goes there.
const GHOSTS := {
	"head": "leather_cap", "neck": "bone_charm", "body": "leather_armor", "hands": "wool_gloves",
	"feet": "worn_boots", "weapon": "rusty_sword", "offhand": "tower_shield", "ring1": "band_of_grit",
	"ring2": "band_of_grit",
}

## The world: for curing live ailments.
var world: World
var tab := 0
var selected := 0
var rows: Array[Dictionary] = []
var doll: Control
var tab_row: HBoxContainer
var list: VBoxContainer
var scroll: ScrollContainer
var sort_label: Label
var purse: HBoxContainer
## The chosen row in full: an item's description, a recipe's station; in
## the reading size, in a window that pages when it runs long (PIX-484).
var about: Label
var reader: ScrollContainer
## The list's height: LIST.y, or LIST_LARGE.
var list_tall := LIST.y
var footer: HBoxContainer
## The chosen row's whole name, over `about`, when the row shortened it.
var about_name: Label
## A piece not worn, number by number against what it would replace, in the
## counter's look, over `about`.
var against: HFlowContainer
## Which rows shortened their names to fit (PIX-298), by index.
var cut: Array[bool] = []
var status: Label


func _open() -> void:
	closing_actions = [&"inventory"]
	layer = 5
	dim()
	# The pack's ledger: a page under the tabs and the list.
	add_child(UiStyle.page(PAGE))
	add_child(UiStyle.title("Inventory"))
	# The weight is the doll's, with its numbers (PIX-626: a second, plain
	# one stood up here).
	sort_label = UiStyle.label("", 16, UiStyle.DUSK, Vector2(740, 22))
	sort_label.custom_minimum_size = Vector2(300, 0)
	sort_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(sort_label)
	# The gold, shown as everywhere else (PIX-213).
	purse = UiStyle.purse(0, 18)
	purse.position = Vector2(1060, 20)
	add_child(purse)

	# The doll on a page like the pack's (PIX-388: it wore the kit's small panel).
	add_child(UiStyle.page(DOLL))
	doll = Control.new()
	doll.position = DOLL.position
	doll.size = DOLL.size
	add_child(doll)

	# The tabs on the page's top edge, their feet on its frame, clear of its
	# corners; touching, never overlapping (PIX-388: eight in French ran
	# onto each other and onto the page's corner). The row starts the kit
	# tab's clear left shoulder (4) early, so the first tab's frame stands
	# INSET in and the eight in French keep clear of the right corner.
	tab_row = HBoxContainer.new()
	tab_row.position = Vector2(LIST_LEFT - 4, PAGE.position.y - TAB_HEIGHT)
	tab_row.custom_minimum_size.y = TAB_HEIGHT
	tab_row.add_theme_constant_override("separation", 0)
	add_child(tab_row)
	list_tall = LIST_LARGE if GameState.settings.large_text else LIST.y
	scroll = ScrollContainer.new()
	scroll.position = Vector2(LIST_LEFT, LIST_TOP)
	scroll.custom_minimum_size = Vector2(LIST.x, list_tall)
	scroll.size = scroll.custom_minimum_size
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	list = VBoxContainer.new()
	list.custom_minimum_size = Vector2(LIST.x - 14, 0)
	list.add_theme_constant_override("separation", 4)
	scroll.add_child(list)
	var rule := ColorRect.new()
	rule.color = UiStyle.RIM
	rule.position = Vector2(LIST_LEFT, LIST_TOP + list_tall + 4)
	rule.size = Vector2(LIST.x, 2)
	add_child(rule)
	# Under the list, one after the other: the chosen row's whole name when
	# its row had to shorten it, what it is, then what just happened.
	var notes := Layout.hugging(VBoxContainer.new())
	notes.position = Vector2(LIST_LEFT, LIST_TOP + list_tall + 10)
	notes.add_theme_constant_override("separation", 0)
	add_child(notes)
	about_name = Layout.wrapped(UiStyle.strong("", 14, UiStyle.INK), LIST.x)
	notes.add_child(about_name)
	against = HFlowContainer.new()
	against.custom_minimum_size.x = LIST.x
	against.add_theme_constant_override("h_separation", 18)
	against.add_theme_constant_override("v_separation", 0)
	notes.add_child(against)
	about = UiStyle.label("", UiStyle.reading(14), UiStyle.FADED)
	reader = Layout.reader(about, LIST.x)
	reader.get_v_scroll_bar().changed.connect(_set_footer)
	notes.add_child(reader)
	status = Layout.wrapped(UiStyle.label("", 14, UiStyle.LAMP), LIST.x)
	notes.add_child(status)
	# Hurt on the first night, the pack opens on a potion
	# (PIX-508: I then E took the sword in hand off mid-fight).
	if Prologue.hurt(GameState.progression.prologue, GameState.hero.hp, int(GameState.hero.stats["maxHp"])):
		selected = Prologue.pack_row(_rows())
	_refresh()


## The keys along the bottom, only those that act on the chosen row
## (PIX-484: the Craft tab offered to equip, drop and sort its recipes): a
## recipe is crafted where its row says E crafts it (at its station, with
## what it takes: elsewhere E only says where), the guide travels home when
## a gate is open, and only what the pack holds is used, dropped or sorted.
## While the description pages, R's sort gives its place to the page keys:
## all of them and the pack's eight ran past the canvas in French.
func _set_footer() -> void:
	var kind := String(rows[selected]["kind"]) if not rows.is_empty() else ""
	var acts := ""
	match kind:
		"":
			pass
		"guide":
			if not _town_gate().is_empty() and world != null:
				acts = "{key:interact}  travel      "
		"recipe":
			if _primary_label(rows[selected]) != "":
				acts = "{key:interact}  craft      "
		_:
			acts = "{key:interact}  equip / use      X  drop      Z  drop all      "
	var sort := "{key:sort}  sort      " if TABS[tab][0] != "craft" else ""
	var head := "{key:move_left}/{key:move_right}  tabs      {key:move_up}/{key:move_down}  choose      " + acts
	var close := "{key:inventory} / Esc  close"
	footer = UiStyle.refooted(self, footer, Layout.footer_for(reader, head + sort + close, head + close))


func _hands_changed() -> void:
	_set_footer()


func _refresh() -> void:
	var pack := GameState.pack
	sort_label.text = Text.t("Sorted by %s") % sort_name(GameState.settings.pack_sort)
	UiStyle.purse_set(purse, pack.gold)
	_build_doll()
	Layout.clear(tab_row)
	for index in TABS.size():
		var button := UiStyle.button(TABS[index][1], _switch.bind(index))
		UiStyle.tab_button(button, index == tab)
		var count := _tab_count(TABS[index][0])
		if count > 0 and index > 0:
			button.add_child(_count_badge(count))
		elif count == 0:
			button.modulate.a = 0.55
		tab_row.add_child(button)
	rows = _rows()
	selected = clampi(selected, 0, maxi(0, rows.size() - 1))
	for child in list.get_children():
		list.remove_child(child)
		child.queue_free()
	if rows.is_empty():
		list.add_child(UiStyle.label("Nothing here. Go hit some monsters.", 15, UiStyle.FADED))
	cut.resize(rows.size())
	for index in rows.size():
		list.add_child(_row(index))
	_fill_against()
	# The numbers take a line of the strip from the description, which pages.
	Layout.read(reader, _about(rows[selected]) if not rows.is_empty() else "", ABOUT_LINES - (1 if against.visible else 0))
	# A name its row cut short is read whole here (PIX-298).
	about_name.text = _row_name(rows[selected]) if not rows.is_empty() and cut[selected] else ""
	about_name.add_theme_color_override("font_color", _rarity_color(rows[selected]) if not rows.is_empty() else UiStyle.INK)
	about_name.visible = about_name.text != ""
	if not rows.is_empty():
		# The chosen row in the window, by the rows' real height: two lines
		# of type and the frame stand taller than ROW_HEIGHT, so counting by
		# it let a row far down the list be chosen out of sight.
		# The window is whole rows less the gap after the last (PIX-576):
		# with the gap taken off, it settles on a row's top, never 4 px in.
		var gap := list.get_theme_constant("separation")
		var pitch := int((list.get_child(0) as Control).get_combined_minimum_size().y) + gap
		scroll.scroll_vertical = clampi(scroll.scroll_vertical, (selected + 1) * pitch - gap - int(list_tall), selected * pitch)
	_set_footer()


## The chosen piece's numbers that change if it's worn, and the stat it
## scales with when the weapon in hand scales with another.
func _fill_against() -> void:
	Layout.clear(against)
	var piece: Dictionary = rows[selected].get("piece", {}) if not rows.is_empty() else {}
	if not piece.is_empty() and GameState.trade.verdict(piece) != "":
		var worn := GameState.trade.worn_against(piece["itemId"])
		var mine := Trade.numbers(piece)
		var steps := Trade.compare(piece, worn)
		for key: String in steps:
			if steps[key] != 0:
				against.add_child(ShopScreen.number_line(key, int(mine.get(key, 0)), int(steps[key])))
		if not worn.is_empty() and not Trade.same_scaling(piece, worn):
			against.add_child(UiStyle.label(Text.t("Scales with %s") % Text.t(Skills.ABBR.get(String(Catalog.item(piece["itemId"]).get("scaling", "strength")), "STR")), UiStyle.reading(14), UiStyle.INK))
	against.visible = against.get_child_count() > 0


## A piece's verdict (Trade.verdict) as its row shows it: the counter's arrows
## and a word, so never by colour alone; null for a piece with none.
static func _verdict_mark(verdict: String) -> Control:
	if verdict == "":
		return null
	var mark := HBoxContainer.new()
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.add_theme_constant_override("separation", 6)
	mark.set_meta("verdict", verdict)
	if verdict in ["better", "mixed"]:
		mark.add_child(UiStyle.trend(true))
	if verdict in ["worse", "mixed"]:
		mark.add_child(UiStyle.trend(false))
	match verdict:
		"better":
			mark.add_child(UiStyle.strong(Text.t("BETTER"), 15, UiStyle.GAIN))
		"worse":
			mark.add_child(UiStyle.strong(Text.t("WORSE"), 15, UiStyle.LAMP))
		"mixed":
			mark.add_child(UiStyle.strong(Text.t("MIXED"), 15, UiStyle.INK))
		"same":
			mark.add_child(UiStyle.strong(Text.t("AS GOOD"), 15, UiStyle.FADED))
	return mark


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
	var entries := Economy.recipes_in_order()
	# What can be made here first, then each trade by level and name.
	for made_here: bool in [true, false]:
		for entry: Dictionary in entries:
			if (entry["job"]["id"] in here) == made_here:
				out.append({"kind": "recipe", "item_id": entry["itemId"], "entry": entry})
	return out


## The trades that craft where the hero stands.
func _jobs_here() -> Array[String]:
	return Economy.jobs_here(GameState.world.map_id, GameState.settlement.house.get("workbench", false))


## The town gate, when it's known and the hero is away from town: where the
## guide row travels.
func _town_gate() -> Dictionary:
	if GameState.world.map_id.begins_with("town"):
		return {}
	for waypoint: Dictionary in Interactables.waypoints():
		if waypoint["id"] == "town_gate" and Interactables.waypoint_usable(waypoint, GameState.world.discovered, GameState.settlement.settlers):
			return waypoint
	return {}


## The guide: at a station it says so; away from them it says where they are.
func _guide_lines() -> Array[String]:
	var here := _jobs_here()
	if not here.is_empty():
		var where: String = Text.t("your workbench") if GameState.world.map_id == "town_house" else Text.mid(Text.t(STATIONS[here[0]]))
		return [Text.t("At %s") % where, Text.t("E crafts any recipe below you have the makings for.")]
	var away := Text.t("Hilda forges behind the FORGE door, Vex brews behind BREWS; a bought house can fit a workbench.")
	if not _town_gate().is_empty():
		return [Text.t("The stations are in town"), away + Text.t(" E travels to the gate.")]
	return [Text.t("The stations are in town"), away]


func _row(index: int) -> Control:
	var row: Dictionary = rows[index]
	if row["kind"] in ["guide", "recipe"]:
		return _craft_row(index)
	var item := Catalog.item(row["item_id"])
	var panel := _row_panel(index)
	var line := panel.get_child(0) as HBoxContainer
	line.add_child(_icon(row["item_id"]))
	var stats := ""
	var tag := ""
	if row["kind"] == "gear":
		var piece: Dictionary = row["piece"]
		tag = Text.t("EQUIPPED") if GameState.pack.is_equipped(piece["uid"]) else ""
		# The forge's and the deep's bonus, the affixes and what was quenched (PIX-218).
		stats = stat_line(item, int(piece["bonus"]) + int(piece.get("deepBonus", 0)), Economy.gear_value(piece), InventoryState.shown_affixes(piece))
	else:
		stats = stat_line(item, 0, int(item["value"]))
	_row_words(index, panel, _row_name(row), _rarity_color(row), stats, tag, _verdict_mark(GameState.trade.verdict(row["piece"])) if row["kind"] == "gear" else null)
	return panel


## A row's name as the list writes it: a piece's whole title (its rarity,
## depth and best affix), a stack's name and count.
func _row_name(row: Dictionary) -> String:
	if row["kind"] == "gear":
		return InventoryState.gear_name(row["piece"])
	if row["kind"] == "guide":
		return _guide_lines()[0]
	if row["kind"] == "recipe":
		return Catalog.item_name(row["item_id"])
	return Catalog.item_name(row["item_id"]) + ("  x%d" % row["count"] if row["count"] > 1 else "")


## A row's page: inked on the list, lit when chosen, clickable.
func _row_panel(index: int) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(LIST.x - 14, ROW_HEIGHT)
	panel.add_theme_stylebox_override("panel", UiStyle.box(
		UiStyle.CARD if index == selected else Color(UiStyle.CARD, 0.5), UiStyle.LAMP if index == selected else UiStyle.RIM, 6
	))
	panel.gui_input.connect(func(event: InputEvent) -> void:
		var click := event as InputEventMouseButton
		if click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
			if click.double_click and index == selected:
				_primary()
			else:
				_select(index)
	)
	var line := HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override("separation", ROW_GAP)
	panel.add_child(line)
	return panel


## A row's words (PIX-298): the name over its numbers, and on the right the
## tag (EQUIPPED) level with the name and what E does level with the
## numbers. Those keep their words whole and the name gives way, shortened
## to an ellipsis when it would run longer (the strip under the list reads
## it whole), so no row is wider than the list: the longest French names
## ("Grande hache d'acier cendré des forges profondes de perspicacité")
## with ÉQUIPÉ after them pushed every row past the page, and "E retirer"
## under the scrollbar.
func _row_words(index: int, panel: PanelContainer, name: String, ink: Color, small: String, tag: String, mark: Control = null) -> void:
	var line := panel.get_child(0) as HBoxContainer
	# What the words may take: the row less its frame and what stands before them.
	var room := panel.custom_minimum_size.x - panel.get_theme_stylebox("panel").get_minimum_size().x
	for before in line.get_children():
		room -= (before as Control).custom_minimum_size.x + ROW_GAP
	var text := VBoxContainer.new()
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text.add_theme_constant_override("separation", 0)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(text)
	var title := UiStyle.strong(name, 15, ink)
	cut[index] = _beside(text, title, mark if mark != null else UiStyle.strong(tag, 15, ink), room)
	_beside(text, UiStyle.label(small, 12, UiStyle.FADED), UiStyle.label(_primary_label(rows[index]), 13, UiStyle.LAMP if index == selected else UiStyle.FADED), room)


## One line of a row: `words` filling it, shortened to fit `room` beside
## `right` (kept whole at its end, when it says anything: words, or a
## piece's verdict). True when the words were cut.
static func _beside(column: VBoxContainer, words: Label, right: Control, room: float) -> bool:
	var line := HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override("separation", ROW_GAP)
	column.add_child(line)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(words)
	var said := right as Label
	if said == null or said.text != "":
		line.add_child(right)
		room -= (right.get_combined_minimum_size().x if said == null else Layout.words_width(said)) + ROW_GAP
	else:
		right.free()
	return Layout.shortened(words, room)


## A Craft tab row: the guide, or a recipe with its materials (each with
## how many are carried), its trade and level, and where it's made.
func _craft_row(index: int) -> Control:
	var row: Dictionary = rows[index]
	var panel := _row_panel(index)
	var line := panel.get_child(0) as HBoxContainer
	var detail := ""
	var ink := UiStyle.INK
	if row["kind"] == "guide":
		# The trades' standing, always in view (PIX-143).
		detail = "%s    %s" % [Economy.job_line(GameState.hero.jobs, "smithing"), Economy.job_line(GameState.hero.jobs, "alchemy")]
		ink = UiStyle.LAMP
	else:
		var entry: Dictionary = row["entry"]
		line.add_child(_icon(row["item_id"]))
		var pack := GameState.pack
		var needs: Array[String] = []
		for need: String in entry["needs"]:
			needs.append("%s %d/%d" % [Catalog.item_name(need), mini(Catalog.held(pack.items, need), entry["needs"][need]), entry["needs"][need]])
		detail = ", ".join(needs)
		ink = UiStyle.INK if Economy.can_craft(entry, pack.items, GameState.hero.jobs) else UiStyle.FADED
	_row_words(index, panel, _row_name(row), ink, detail, "")
	return panel


## What a tab holds: rows of the pack, or for Craft what can be made now.
func _tab_count(category: String) -> int:
	if category == "craft":
		return Economy.recipes().filter(func(entry: Dictionary) -> bool:
			return Economy.can_craft(entry, GameState.pack.items, GameState.hero.jobs)
		).size()
	return GameState.pack.listing(category).size()


## A tab's count on a dark tag astride its top edge at its right end, clear
## of its name, outside the tab's own layout: the dock's keys' tag (PIX-388).
func _count_badge(count: int) -> Control:
	var badge := UiStyle.tag(str(count))
	badge.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	badge.offset_right = -4
	badge.offset_left = badge.offset_right - badge.custom_minimum_size.x
	badge.offset_top = -badge.custom_minimum_size.y / 2.0
	badge.offset_bottom = badge.custom_minimum_size.y / 2.0
	return badge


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
	# A piece's quirk (PIX-621), in a line after what it is.
	var quirk := InventoryState.quirk_line(row["item_id"], row.get("piece", {}))
	return said if quirk == "" else "%s %s." % [said, quirk]


## Fine and epic pieces wear their rarity in the name's colour.
func _rarity_color(row: Dictionary) -> Color:
	if row["kind"] != "gear":
		return UiStyle.INK
	match String(row["piece"]["rarity"]):
		"fine":
			return UiStyle.FINE
		"epic":
			return UiStyle.EPIC
	return UiStyle.INK


## An item's icon (Shade's, ItemIcons), twice life size.
static func _icon(item_id: String) -> TextureRect:
	var icon := TextureRect.new()
	icon.texture = ItemIcons.texture(item_id)
	icon.custom_minimum_size = Vector2(32, 32)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon


## An item's numbers on one line (itemStatLine), a piece's affixes with
## them (PIX-191).
static func stat_line(item: Dictionary, bonus: int, value: int, affixes := {}) -> String:
	var parts: Array[String] = []
	var plus := "+%d" % bonus if bonus > 0 else ""
	if item.has("damage"):
		var scaling: String = item.get("scaling", "strength")
		parts.append(Text.t("DMG %d%s %s") % [int(item["damage"]) + bonus, " (%d%s)" % [item["damage"], plus] if plus != "" else "", Text.t(scaling.substr(0, 3).to_upper())])
	if item.has("armor"):
		parts.append(Text.t("ARMOUR %d%s") % [int(item["armor"]) + bonus, " (%d%s)" % [item["armor"], plus] if plus != "" else ""])
	for stat: String in item.get("grants", {}):
		parts.append("+%d %s" % [item["grants"][stat], Text.t(stat.substr(0, 3).to_upper())])
	for stat: String in affixes:
		parts.append("+%d %s" % [int(affixes[stat]), Text.t(stat.substr(0, 3).to_upper())])
	if item.has("restoreHp"):
		parts.append(Text.t("+%d HP") % GameState.upkeep.hp_restore(item))
	if item.has("restoreMp"):
		parts.append("+%d %s" % [item["restoreMp"], Skills.resource_label(GameState.hero.role_id)])
	if item.has("cures"):
		parts.append(Text.t("cures %s") % Ailments.label(item["cures"]))
	parts.append(Text.t("%d wt") % item["weight"])
	parts.append(Text.coins(value))
	return "  ".join(parts)


## What E does to a row: equip or take off gear, use a drinkable or edible.
func _primary_label(row: Dictionary) -> String:
	if row["kind"] == "guide":
		return UiStyle.keyed("{key:interact}", Text.t("travel")) if not _town_gate().is_empty() else ""
	if row["kind"] == "recipe":
		var entry: Dictionary = row["entry"]
		var here := String(entry["job"]["id"]) in _jobs_here()
		return UiStyle.keyed("{key:interact}", Text.t("craft")) if here and Economy.can_craft(entry, GameState.pack.items, GameState.hero.jobs) else ""
	if row["kind"] == "gear":
		return UiStyle.keyed("{key:interact}", Text.t("take off")) if GameState.pack.is_equipped(row["piece"]["uid"]) else UiStyle.keyed("{key:interact}", Text.t("equip"))
	var item := Catalog.item(row["item_id"])
	if item.has("restoreHp") or item.has("restoreMp") or item.has("cures"):
		return UiStyle.keyed("{key:interact}", Text.t("use"))
	return ""


func _build_doll() -> void:
	Layout.clear(doll)
	var hero := GameState.hero
	var art := GameState.upkeep.hero_art()
	var figure := AnimatedSprite2D.new()
	figure.sprite_frames = PunyArt.frames(art)
	figure.self_modulate = art["tint"]
	figure.scale = Vector2(5, 5)
	figure.position = Vector2(DOLL.size.x / 2.0, 170)
	figure.play(PunyArt.pick(figure.sprite_frames, "idle", "down"))
	doll.add_child(figure)
	# The slots the page's inset in, the kit's slot at its widest (56).
	for column: Array in [[DOLL_LEFT, UiStyle.INSET], [DOLL_RIGHT, DOLL.size.x - UiStyle.INSET - 56]]:
		var y := float(UiStyle.INSET)
		for slot: Array in column[0]:
			var box := _slot(slot[0], slot[1])
			box.position = Vector2(column[1], y)
			doll.add_child(box)
			y += 62.0
	# The numbers in the kit's look under the slots (PIX-626), the page's
	# inset in, clear of the last slot's frame.
	var numbers := StatBlock.whole(hero, GameState.pack, DOLL.size.x - 2 * UiStyle.INSET)
	numbers.position = Vector2(UiStyle.INSET, STATS_TOP)
	doll.add_child(numbers)


## One slot: the worn piece's icon (click to take it off), or a faint one of
## what goes there, its name on hover.
func _slot(slot: String, label: String) -> Control:
	var instance := GameState.pack.gear_by_uid(GameState.pack.equipped.get(slot, ""))
	var box := PanelContainer.new()
	box.custom_minimum_size = Vector2(52, 52)
	# Its tooltip is a window that samples as its owner does: crisp (PIX-384).
	box.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# Worn, the kit's slot wears the piece's rarity (PIX-385), as its name does.
	var colourway := ""
	if not instance.is_empty():
		var rarity := String(instance.get("rarity", ""))
		colourway = rarity if rarity in ["fine", "epic"] else "focus"
	box.add_theme_stylebox_override("panel", UiStyle.slot(colourway))
	if instance.is_empty():
		var ghost := _icon(GHOSTS[slot])
		ghost.modulate = Color(UiStyle.INK, 0.28)
		box.add_child(ghost)
		box.tooltip_text = Text.t(label)
	else:
		box.add_child(_icon(instance["itemId"]))
		box.tooltip_text = Text.t("%s - click to take off") % InventoryState.gear_name(instance)
		box.gui_input.connect(func(event: InputEvent) -> void:
			var click := event as InputEventMouseButton
			if click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
				GameState.upkeep.unequip(slot)
				Sound.play("unequip")
				_refresh()
		)
	return box


func _command(event: InputEvent) -> Callable:
	var command := Layout.paging(reader, event)
	if command.is_valid():
		return command
	if event.is_action_pressed("move_left"):
		command = _switch.bind(tab - 1)
	elif event.is_action_pressed("move_right"):
		command = _switch.bind(tab + 1)
	elif event.is_action_pressed("move_up"):
		command = _select.bind(selected - 1)
	elif event.is_action_pressed("move_down"):
		command = _select.bind(selected + 1)
	elif event.is_action_pressed("interact"):
		command = _primary
	elif event.is_action_pressed("drop"):
		command = _drop.bind(false)
	elif event.is_action_pressed("drop_all"):
		command = _drop.bind(true)
	elif Controls.own_pressed(event, "sort"):
		command = _sort
	return command


func _switch(index: int) -> void:
	tab = wrapi(index, 0, TABS.size())
	selected = 0
	status.text = ""
	_refresh()


func _select(index: int) -> void:
	if rows.is_empty():
		return
	var to := wrapi(index, 0, rows.size())
	# A line said of one row isn't left under the next (PIX-472's refusals).
	if to != selected:
		status.text = ""
	selected = to
	_refresh()


func _primary() -> void:
	if rows.is_empty():
		return
	var row: Dictionary = rows[selected]
	if row["kind"] == "guide":
		var gate := _town_gate()
		if not gate.is_empty() and world != null:
			close()
			world.travel_to(gate)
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
		# In a fight a drink that mends takes its moment out there, on the
		# heal key's cooldown (PIX-694): opening the pack is no quicker.
		if world != null and world.foes.in_fight() and Upkeep.is_mending(Catalog.item(item_id)) and GameState.hero.hp < int(GameState.hero.stats["maxHp"]):
			if world.player.may_drink():
				close()
				world.player.press_drink(item_id)
			else:
				status.text = "You can't drink again yet."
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


## A recipe crafted where the hero stands, or why it can't be.
func _craft(entry: Dictionary) -> void:
	var why := Economy.craft_refusal(entry, GameState.pack.items, GameState.hero.jobs, String(entry["job"]["id"]) in _jobs_here(), Town.done_projects(GameState.settlement))
	if why != "":
		status.text = why
		return
	# Not with what a taken delivery needs, unless asked twice (PIX-206).
	var ask := GameState.questing.ask_before_dip("craft:" + String(entry["id"]), entry["needs"])
	if ask != "":
		status.text = ask
		return
	var made := GameState.trade.craft(entry["id"])
	if made["made"]:
		Sound.play("craft")
		status.text = Text.t("You craft %s%s. %s") % [Catalog.item_name(entry["itemId"]), Text.t(" (two!)") if made["count"] > 1 else "", made["level_line"]]


## A drop that can't be undone - a piece of gear, a whole stack - waits for
## the same key again (PIX-201: on another keyboard the key under a finger
## may not be the one it seems).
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
		status.text = kept
		return
	var lasting: bool = row["kind"] == "gear" or (whole_stack and int(row.get("count", 1)) > 1)
	if lasting:
		var which := "%s|%s|%s" % [row["kind"], row.get("item_id", ""), String(row.get("piece", {}).get("uid", ""))]
		var now := GameClock.seconds()
		var what: String = InventoryState.gear_name(row["piece"]) if row["kind"] == "gear" else Text.count(int(row["count"]), Catalog.item_name(row["item_id"]))
		var question := Text.t("Drop %s for good? Press %s again.") % [what, Controls.shown("Z" if whole_stack else "X")]
		# Only the key it named answers, and only while it still shows (PIX-612:
		# Z took X's question, and so did a question cleared by a step off the row).
		if _drop_armed != which or status.text != question or now - _drop_armed_at > DROP_CONFIRM_SECONDS:
			_drop_armed = which
			_drop_armed_at = now
			status.text = question
			return
		_drop_armed = ""
	if row["kind"] == "gear":
		var piece: Dictionary = row["piece"]
		GameState.upkeep.drop_gear(piece["uid"])
		Sound.play("item_drop")
		status.text = Text.t("You leave %s behind.") % InventoryState.gear_name(piece)
	else:
		var count: int = row["count"] if whole_stack else 1
		GameState.upkeep.drop_item(row["item_id"], count)
		Sound.play("item_drop")
		status.text = Text.t("You drop %s.") % Text.count(count, Catalog.item_name(row["item_id"]))
	_refresh()


## Why a row can't be dropped, "" when it can: worn, a quest's, or Sela's
## cap while the Night of Ash waits on it (PIX-344).
static func keeps(row: Dictionary, pack: InventoryState, progression: ProgressionState) -> String:
	if row["kind"] == "gear" and pack.is_equipped(row["piece"]["uid"]):
		return "Take it off before you drop it."
	var item_id: String = row["piece"]["itemId"] if row["kind"] == "gear" else row["item_id"]
	if Catalog.item(item_id).get("quest", false) or Prologue.keeps(progression.prologue, item_id):
		return "You'd better hold on to that."
	return ""

extends HarnessFields
## areas: all
## What the report line says of the screens: which are open, and what each one
## shows, the title's and the map's pages among them.


## The menus and conversations still open over the world, by script name.
func screens() -> PackedStringArray:
	var out: PackedStringArray = []
	for node in world.get_children():
		if node is CanvasLayer and node.get_script() != null:
			var path: String = node.get_script().resource_path
			if path.ends_with("_screen.gd") or path.ends_with("dialogue_box.gd"):
				out.append(path.get_file().get_basename())
	return out


func field_open() -> String:
	var open := screens()
	return ",".join(open) if not open.is_empty() else "none"


func field_ascension() -> String:
	if not flags.has("rankup"):
		return ""
	var screen := harness.ascension()
	return screen.phase if screen != null else "closed"


func field_cards() -> String:
	if not flags.has("--slots"):
		return ""
	var kinds: PackedStringArray = []
	for slot in range(1, SaveSlots.SLOT_COUNT + 1):
		var summary := GameState.slots.summary(slot)
		kinds.append("backup" if summary.get("backup", false) else String(summary["kind"]))
	return ",".join(kinds)


func field_carry() -> String:
	# What the page's beam says, as drawn.
	for node in world.get_children():
		if node is InventoryScreen:
			var bar := (node as InventoryScreen).book.find_child("carry", true, false)
			return String(bar.get_meta("said")) if bar != null else ""
	return ""


func field_creation() -> String:
	for node in world.get_children():
		var creation := node as CreateScreen
		if creation != null:
			var said := "%s skill %d/%d" % [creation._role(), creation.skill_index + 1, creation.skill_chips.size()]
			return "%s %s" % [said, " ".join(creation.look.values())] if not creation.look.is_empty() else said
	return ""


func field_dest() -> String:
	var screen := _map_screen()
	if screen == null:
		return ""
	var chosen: String = screen.destination_id()
	return chosen if chosen != "" else "none"


func field_firstnight() -> String:
	for node in world.get_children():
		var creation := node as CreateScreen
		if creation != null:
			return "play" if creation.play_night else "skip"
	return ""


## Every screen shown under `node`, those opened over another screen included.
func _screens_in(node: Node, out: Array[CanvasLayer]) -> void:
	for child in node.get_children():
		var layer := child as CanvasLayer
		if layer != null and layer.get_script() != null and layer.visible and String(layer.get_script().resource_path).ends_with("_screen.gd"):
			out.append(layer)
		_screens_in(child, out)


func field_help() -> String:
	var shown: Array[CanvasLayer] = []
	_screens_in(world, shown)
	for layer in shown:
		var options := layer as OptionsScreen
		if options != null:
			return options.help.text
	return ""


func field_maps() -> String:
	var screen := _map_screen()
	return str(screen.painting.sheets.size()) if screen != null else ""


func field_motes() -> String:
	if not flags.has("rankup"):
		return ""
	var screen := harness.ascension()
	var flying := 0
	if screen != null:
		for node in screen.find_children("*", "CPUParticles2D", true, false):
			if (node as CPUParticles2D).emitting:
				flying += 1
	return str(flying)


func field_page() -> String:
	var screen := _map_screen()
	return String(screen.page_id()) if screen != null else ""


func field_pauseline() -> String:
	for node in world.get_children():
		var pause := node as PauseScreen
		if pause != null and pause.saved_line != null and pause.saved_line.visible:
			return pause.saved_line.text
	return ""


func field_reading() -> String:
	var shown: Array[CanvasLayer] = []
	_screens_in(world, shown)
	for screen in shown:
		var card: ScrollContainer = null
		for name: String in ["info_scroll", "about", "reader"]:
			if is_instance_valid(screen.get(name)) and screen.get(name) is ScrollContainer:
				card = screen.get(name)
				break
		if card == null or not Layout.runs_long(card):
			continue
		var bar := card.get_v_scroll_bar()
		# The cap of the hands on the game: PgDn, or the pad's R↓.
		var cap := Controls.shown("{key:page_down}")
		var keyed := screen.find_children("*", "Label", true, false).any(
			func(label: Label) -> bool: return label.text == cap and label.is_visible_in_tree()
		)
		return "%d/%d%s%s" % [card.scroll_vertical, bar.max_value - bar.page, " keyed" if keyed else "", " pad" if keyed and Controls.pad else ""]
	return ""


func field_status() -> String:
	for node in world.get_children():
		if node is TownHallScreen or node is ShopScreen:
			return (node as GoodsPage).status.text
	return ""


func field_story() -> String:
	var screen := _map_screen()
	if screen == null:
		return ""
	var story: Vector2i = screen.painting.places.story_cell()
	return "%d,%d" % [story.x, story.y] if story != Bearing.NOWHERE else ""


func field_tab() -> String:
	var shown: Array[CanvasLayer] = []
	_screens_in(world, shown)
	for layer in shown:
		var options := layer as OptionsScreen
		if options != null:
			return str(OptionsScreen.TABS[options.tab]).to_lower() + ("" if options.on_tabs else " row %s" % options.rows[options.selected]["label"])
	return report.noted("tab")


func field_titlebeat() -> String:
	if not flags.has("--title-at"):
		return ""
	for child in world.get_children():
		var title := child as TitleScreen
		if title != null:
			return title.beat()
	return ""


func field_titleline() -> String:
	for child in world.get_children():
		var title := child as TitleScreen
		if title != null:
			return title.said
	return ""


func field_titlescene() -> String:
	for child in world.get_children():
		var title := child as TitleScreen
		if title != null:
			var turn := title.picture.between()
			var hour := lerpf(turn.x, turn.y, turn.z)
			var rockets := title.picture.rockets
			return "%s %.2f lamps %d/%d%s" % [TitlePicture.HOURS[roundi(hour)], hour, title.picture.lit(), title.picture.places["lamps"].size(), " rockets %d" % rockets.seen() if rockets != null else ""]
	return ""


func field_top() -> String:
	var shown: Array[CanvasLayer] = []
	_screens_in(world, shown)
	if shown.size() < 2:
		return ""
	var most := -1000
	for layer in shown:
		most = maxi(most, layer.layer)
	var names: PackedStringArray = []
	for layer in shown:
		if layer.layer == most:
			names.append(layer.get_script().resource_path.get_file().get_basename())
	return "=".join(names)


func field_tracked() -> String:
	var tracked := GameState.progression.tracked
	if not screens().has("journal_screen") and tracked == "":
		return ""
	return tracked if tracked != "" else "none"


func field_verdict() -> String:
	var pack: InventoryScreen = null
	for node in world.get_children():
		if node is InventoryScreen:
			pack = node
	if pack == null:
		return ""
	# Every row's, not only those the page has room for.
	var marks := pack.rows.filter(func(row: Dictionary) -> bool: return row.has("piece")).map(func(row: Dictionary) -> String: return pack.verdict_mark(row))
	var said: PackedStringArray = []
	for verdict: String in ["better", "mixed", "same", "worse"]:
		var count := marks.count(verdict)
		if count > 0:
			said.append("%s %d" % [verdict, count])
	return " ".join(said)


func field_works() -> String:
	for node in world.get_children():
		var hall := node as TownHallScreen
		if hall != null:
			var offered: PackedStringArray = []
			for row: Dictionary in hall.rows:
				# The townsfolk's wishes are wishes=.
				var work := Town.work(String(row.get("project", "")))
				if not work.is_empty() and not work.has("wish"):
					offered.append(String(row["project"]))
			return ",".join(offered) if not offered.is_empty() else "none"
	return ""

class_name JournalFinds
extends RefCounted
## areas: quest loot
## The journal's Finds: the things there is only one of (Uniques), each in its
## place as the feats are in theirs. One the hero has had is in colour, named,
## with what it does; the rest are in pencil, with a riddle that says where to
## look and never the place.

var journal: JournalScreen


func _init(of: JournalScreen) -> void:
	journal = of


func fill() -> void:
	for item_id in Uniques.all():
		journal.pages.append({"itemId": item_id, "found": Uniques.found(item_id, GameState)})
	var found := journal.pages.filter(func(entry: Dictionary) -> bool: return entry["found"])
	journal.count_line(Text.t("%d of %d found") % [found.size(), journal.pages.size()], journal.art.marks["postmarks"]["count"])
	show_leaf()


func show_leaf() -> void:
	Layout.clear(journal.listed)
	var mark := journal.ruled("feats")
	var rows := int(mark["rows"])
	var leaves := journal._leaves()
	# A page pressed turns to what lies on its side.
	for side in 2:
		if journal.leaf + side * 2 - 1 in range(leaves):
			var page: Array = mark["columns"][side]
			journal.press_on(journal.listed, [page[0], page[1], mark["size"][0], rows * mark["size"][1]], journal.turn.bind(side * 2 - 1))
	for spot in mini(2 * rows, journal.pages.size() - journal.leaf * 2 * rows):
		var entry := journal.pages[journal.leaf * 2 * rows + spot]
		var item_id: String = entry["itemId"]
		var corner: Array = mark["columns"][spot / rows]
		var x: float = corner[0]
		var y: float = corner[1] + (spot % rows) * mark["size"][1]
		var icon := ItemIcons.large(item_id)
		journal.listed.add_child(Book.drawn(icon if entry["found"] else SkillsScreen.pencilled(icon, "far"), Vector2(x + mark["medal"][0], y + mark["medal"][1])))
		var wide: float = (JournalScreen.LEFT_ENDS if spot < rows else JournalScreen.RIGHT_ENDS) - x - mark["line"][0]
		var room := [x + mark["line"][0], y + mark["name"][1], wide, mark["name"][3]]
		if entry["found"]:
			BookSheet.write(journal.listed, Catalog.item_name(item_id), room, journal.sizes([20, 19, 18, 17, 16]), UiStyle.UNIQUE, true)
			room[1] = y + mark["line"][1]
		BookSheet.write(journal.listed, InventoryState.quirk_line(item_id) if entry["found"] else String(Catalog.item(item_id)["riddle"]), room, journal.sizes([18, 17, 16]), UiStyle.INK if entry["found"] else UiStyle.FADED, false, "left", 2 if entry["found"] else 3)

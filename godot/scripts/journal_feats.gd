class_name JournalFeats
extends JournalPage
## areas: quest
## The journal's Feats (Deeds in the code): every long goal, done or how far along,
## and its medal; two columns, a leaf turned with W/S once they fill more.

## A medal still to win, on its page.
const TO_WIN := Color(0.75, 0.6, 0.42, 0.4)


func goes_to(_by: int, _held: bool) -> int:
	return -1


func leaves() -> int:
	return ceili(count() / (2.0 * int(journal.ruled("feats")["rows"])))


func fill() -> void:
	for deed: Dictionary in Deeds.all():
		journal.pages.append(deed)
	show_leaf()


func show_leaf() -> void:
	Layout.clear(journal.listed)
	var state := GameState
	var mark := journal.ruled("feats")
	var in_column := int(mark["rows"])
	for spot in mini(2 * in_column, journal.pages.size() - journal.leaf * 2 * in_column):
		var deed := journal.pages[journal.leaf * 2 * in_column + spot]
		var corner: Array = mark["columns"][spot / in_column]
		var x: float = corner[0]
		var y: float = corner[1] + (spot % in_column) * mark["size"][1]
		var done: bool = deed["id"] in state.progression.deeds
		var medal := Book.drawn(ItemIcons.large(deed["itemId"]), Vector2(x + mark["medal"][0], y + mark["medal"][1]))
		medal.modulate = Color.WHITE if done else TO_WIN
		journal.listed.add_child(medal)
		var counted := Deeds.count(deed, state.hero, state.pack, state.progression, state.settlement, state.post)
		var name: Array = mark["name"]
		var counts: Array = mark["count"]
		BookSheet.write(journal.listed, Text.t(deed["name"]), [x + name[0], y + name[1], name[2], name[3]], journal.sizes([20, 19, 18, 17, 16]), UiStyle.LAMP if done else UiStyle.INK, true)
		var ends := JournalScreen.LEFT_ENDS if spot < in_column else JournalScreen.RIGHT_ENDS
		BookSheet.write(journal.listed, Text.t("Done") if done else "%d/%d" % [counted[0], counted[1]], [ends - counts[2], y + counts[1], counts[2], counts[3]], journal.sizes([18, 17, 16]) if not journal.large else [24, 22, 20, 18], UiStyle.GAIN if done else UiStyle.FADED, done, "right")
		var wide: float = ends - x - mark["line"][0]
		var next := BookSheet.write(journal.listed, Deeds.line(deed, state.progression), [x + mark["line"][0], y + (12.0 if journal.large else 10.5), wide, 0], journal.sizes([18, 17, 16]), UiStyle.INK, false, "left", 2, 0.0 if journal.large else 6.8)
		BookSheet.write(journal.listed, Text.t("Brings home: %s") % Catalog.item_name(deed["itemId"]), [x + mark["line"][0], next, wide, 0], journal.sizes([18, 17, 16]), UiStyle.FADED, false, "left", 1, 0.0 if journal.large else 6.8)

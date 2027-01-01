class_name JournalReign
extends JournalPage
## areas: quest story
## The journal's Reign, for whoever wears the crown: what it came to, a line
## and a stamp each, by the day: the crowning, the first answer at court, the
## camps freed, the places that joined and the country they became (Realm); then
## who serves and what was built, which no day was kept of.


## Its lines, the oldest first: [{stamp, day (-1 when nobody wrote it down),
## name, line}].
static func entries(settlement: SettlementState, seen: Array[String]) -> Array[Dictionary]:
	var realm := settlement.realm
	var out: Array[Dictionary] = []
	if Crowning.CROWNED not in seen:
		return out
	out.append({"stamp": "crowned", "day": int(realm.get("crowned", -1)), "name": Crowning.answer(seen).get("line", ""), "line": Text.t("Crowned before everybody. The goat came second.")})
	var ruled := seen.filter(func(id: String) -> bool: return Court.answers().has(id))
	if not ruled.is_empty():
		out.append({"stamp": "court", "day": int(realm.get("court", -1)), "name": Text.t("The first answer at court"), "line": Court.answers()[ruled[0]]["option"]["label"]})
	for entry: Dictionary in Realm.camps():
		if Realm.is_free(entry["id"], settlement):
			var front := Text.t("At the front: %s") if entry["alone"] and Realm.LENT + entry["id"] not in seen else Text.t("At the front: you and %s")
			out.append({"stamp": "camp", "day": int(realm["freed"][entry["id"]]), "name": Text.t("Free: %s") % Text.mid(entry["land"]), "line": front % Text.mid(Guard.one(entry["lead"])["name"])})
	for entry: Dictionary in Realm.joined(settlement):
		var owed := Realm.owed(entry["id"], settlement)
		out.append({
			"stamp": entry["id"], "day": int(realm["joined"][entry["id"]]["day"]), "name": Text.t("Joined: %s") % Text.mid(entry["name"]),
			"line": (Text.t("Still owed: %s.") if owed else Text.t("Asked for, and given: %s.")) % entry["promise"]["thing"],
		})
	if not Realm.country(settlement).is_empty():
		out.append({"stamp": "country", "day": int(Realm.country(settlement)["day"]), "name": Country.born(settlement)["line"], "line": Realm.birth()["gather"]["line"]})
	# As they were written where two fell on one day.
	var order := out.duplicate()
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["day"] < b["day"] or a["day"] == b["day"] and order.find(a) < order.find(b))
	var serving := Guard.serving(seen)
	if not serving.is_empty():
		out.append({"stamp": "guard", "day": -1, "name": Text.t("The crown's guard: %d of %d") % [serving.size(), Town.guard()["hires"].size()], "line": Text.t("Each at their post, and paid in writing.")})
	for work: Dictionary in Town.royal()["works"]:
		if Royal.stands(work["id"], settlement):
			out.append({"stamp": "work", "day": -1, "name": Text.t("Built: %s") % Text.mid(work["name"]), "line": Text.t("Ordered at the council table.")})
	return out


func there() -> bool:
	return GameState.has_seen(Crowning.CROWNED)


func goes_to(_by: int, _held: bool) -> int:
	return -1


func leaves() -> int:
	return ceili(journal.pages.size() / (2.0 * int(journal.ruled("reign")["rows"])))


func fill() -> void:
	journal.pages = entries(GameState.settlement, GameState.progression.story_seen)
	show_leaf()


func show_leaf() -> void:
	Layout.clear(journal.listed)
	var mark := journal.ruled("reign")
	var rows := int(mark["rows"])
	# In Large text as large as keeps a line to its row: over on a second, it lay on the next one's name.
	var smaller: Array = [20, 18, 17, 16] if journal.large else []
	for spot in mini(2 * rows, journal.pages.size() - journal.leaf * 2 * rows):
		var entry := journal.pages[journal.leaf * 2 * rows + spot]
		var corner: Array = mark["columns"][spot / rows]
		var x: float = corner[0]
		var y: float = corner[1] + (spot % rows) * mark["size"][1]
		journal.art.stamp(journal.listed, "journal/reign_" + String(entry["stamp"]), [x + mark["stamp"][0], y + mark["stamp"][1]])
		var name: Array = mark["name"]
		BookSheet.write(journal.listed, entry["name"], [x + name[0], y + name[1], name[2], name[3]], journal.sizes([20, 19, 18, 17, 16]) + smaller, UiStyle.INK, true)
		if entry["day"] >= 0:
			var day: Array = mark["day"]
			var ends := JournalScreen.LEFT_ENDS if spot < rows else JournalScreen.RIGHT_ENDS
			BookSheet.write(journal.listed, Text.t("Day %d") % (int(entry["day"]) + 1), [ends - day[2], y + day[1], day[2], day[3]], journal.sizes([17, 16]), UiStyle.FADED, false, "right")
		var line: Array = mark["line"]
		BookSheet.write(journal.listed, entry["line"], [x + line[0], y + line[1], line[2], line[3]], journal.sizes([18, 17, 16]) + smaller, UiStyle.FADED)

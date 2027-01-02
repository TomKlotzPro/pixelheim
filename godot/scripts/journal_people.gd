class_name JournalPeople
extends JournalPage
## areas: quest town
## The journal's People: who could use the hero today (Needs), a page's worth at a
## time. Each has their face on a stamp of where they live, what they'd like in a
## line, what it pays and how many notes of thanks it is worth; they stand by place,
## the nearest first, and what is under way before them all. An invitation: nothing
## is counted, nothing is ticked. E follows one, and the Next line leads there.

## What lies on each leaf: [{head} or {need, index}, with where it stands: x, y].
var lying: Array[Array] = []
## The leaf laid out now.
var _laid := 0


## Once the Night of Ash is over.
func there() -> bool:
	return GameState.progression.prologue == Prologue.DONE


func leaves() -> int:
	return lying.size()


func turn(by: int) -> void:
	journal.choose(first_of(by))


func use() -> Array:
	return ["{key:interact}  follow", follow] if can_follow() else []


func fill() -> void:
	lying = laid(Needs.ranked(GameState), journal.ruled("people"))
	# As they lie on the page, so the keys run down it.
	for spots in lying:
		for spot: Dictionary in spots:
			if spot.has("need"):
				spot["index"] = journal.pages.size()
				journal.pages.append(spot["need"])
	journal.count_line(Text.t("Who could use you today"), journal.art.marks["postmarks"]["count"])
	if journal.pages.is_empty():
		var empty: Dictionary = journal.art.marks["people"]["empty"]
		journal.art.stamp(journal.content, "journal/satchel", empty["satchel"], 0)
		BookSheet.write(journal.content, Text.t("Nobody needs anything today. Enjoy it. It never lasts."), empty["words"], journal.sizes([20, 19, 18]), UiStyle.FADED, false, "center", 4)
		return
	journal.selected = maxi(0, journal.pages.find_custom(func(need: Dictionary) -> bool: return Needs.KEY + need["id"] == GameState.progression.tracked))
	show_leaf()


## `needs`, in the order they come, a leaf at a time: as many as its two pages hold
## once they stand by place under their headings.
static func laid(needs: Array[Dictionary], mark: Dictionary) -> Array[Array]:
	var out: Array[Array] = []
	var left := needs.duplicate()
	while not left.is_empty():
		var some := mini(left.size(), 2 * floori((float(mark["foot"]) - float(mark["columns"][0][1])) / float(mark["row"])))
		var leaf := _leaf(left.slice(0, some), mark)
		while leaf.is_empty():
			some -= 1
			leaf = _leaf(left.slice(0, some), mark)
		out.append(leaf)
		left = left.slice(some)
	return out


## Those under way, then the others by place, the nearest first, down one page and
## the next; [] when they are too many.
static func _leaf(those: Array[Dictionary], mark: Dictionary) -> Array:
	var groups := {}
	for need in those:
		var head := Text.t("Under way") if need["taken"] else Catalog.place_name(need["at"])
		groups.get_or_add(head, []).append(need)
	var heads := groups.keys()
	heads.sort_custom(func(one: String, other: String) -> bool: return _far(groups[one]) < _far(groups[other]))
	var out := []
	var side := 0
	var y := float(mark["columns"][0][1])
	for head: String in heads:
		for need: Dictionary in groups[head]:
			var first: bool = need == groups[head][0]
			# A breath under the stamps above it.
			if first and y > float(mark["columns"][side][1]):
				y += float(mark["gap"])
			if y + (float(mark["heading"]) if first else 0.0) + float(mark["row"]) > float(mark["foot"]) + 1.0:
				side += 1
				if side > 1:
					return []
				y = float(mark["columns"][1][1])
			if first:
				out.append({"head": head, "x": float(mark["columns"][side][0]), "y": y})
				y += float(mark["heading"])
			out.append({"need": need, "x": float(mark["columns"][side][0]), "y": y})
			y += float(mark["row"])
	return out


static func _far(group: Array) -> int:
	return -1 if group[0]["taken"] else group.map(func(need: Dictionary) -> int: return need["far"]).min()


## The leaf the chosen one is on.
func leaf() -> int:
	return maxi(0, lying.find_custom(func(spots: Array) -> bool: return spots.any(func(spot: Dictionary) -> bool: return spot.get("index", -1) == journal.selected)))


func show_leaf() -> void:
	_laid = leaf()
	journal.leaf = _laid
	Layout.clear(journal.listed)
	var mark := journal.ruled("people")
	for spot: Dictionary in lying[journal.leaf]:
		if spot.has("head"):
			journal.heading(journal.listed, spot["head"], Vector2(spot["x"] + 1, spot["y"] + float(mark["heading"]) * 0.48))
		else:
			_person(spot, mark)
	for by: int in [-1, 1]:
		if journal.leaf + by in range(leaves()):
			journal.over_page(Text.t("%s, over the page") % Text.t("others") if by > 0 else Text.t("back"), by, journal.turn.bind(by))
	# What the folded notes beside the coins are, at the first leaf's foot.
	if journal.leaf == 0:
		var px: int = journal.sizes([17])[0]
		var said := Text.t("one more thanks on the Ladder")
		BookSheet.say(journal.listed, said, Vector2(JournalScreen.LEFT_ENDS, mark["legend"]), px, UiStyle.FADED, false, "right")
		journal.art.stamp(journal.listed, "journal/thanks", [JournalScreen.LEFT_ENDS - Book.wide(said, px, false) / Book.PX - 15.0, mark["legend"]], 0)
	show_chosen()


func _person(spot: Dictionary, mark: Dictionary) -> void:
	var need: Dictionary = spot["need"]
	var listed := journal.listed
	var x: float = spot["x"]
	var y: float = spot["y"]
	var who: Dictionary = Npcs.by_id(need["who"], GameState.settlement.settlers)
	journal.face_on(listed, need["who"], [x + mark["pane"][0], y + mark["pane"][1]], _sky(need["at"], mark["skies"]))
	# What it pays, from the page's edge: the notes of thanks, then the coins.
	var ends := JournalScreen.ends_at(x)
	var mid: float = y + mark["pays"]
	var notes := mini(need["worth"], 3)
	if notes > 0:
		ends -= 11.0 + 5.0 * (notes - 1)
		journal.art.stamp(listed, "journal/thanks", [ends + 1, mid], notes - 1)
	if need["pays"] > 0:
		var px: int = journal.sizes([18])[0]
		var said := Text.thousands(need["pays"])
		ends -= 4.0
		BookSheet.say(listed, said, Vector2(ends, mid), px, UiStyle.INK, true, "right")
		ends -= Book.wide(said, px, true) / Book.PX + 9.0
		journal.art.stamp(listed, "journal/coin", [ends, mid])
	var name: Array = mark["name"]
	var from: float = x + name[0]
	var called := String(who.get("name", ""))
	var sizes := journal.sizes([20, 19, 18, 17, 16])
	var room := (ends - 4.0 - from) * Book.PX
	BookSheet.say(listed, called, Vector2(from, y + name[1]), Book.fitting(called, room, sizes, true), UiStyle.INK, true)
	var says: Array = mark["says"]
	BookSheet.write(listed, need["says"], [x + says[0], y + says[1], JournalScreen.ends_at(x) - x - says[0], 0], journal.sizes([18, 17, 16]), UiStyle.INK, false, "left", 3 if journal.large else 2)
	var press := journal.press_on(listed, [x, y, JournalScreen.ends_at(x) - x, mark["row"]], take.bind(spot["index"]))
	press.mouse_entered.connect(func() -> void:
		if not Touch.enabled() and journal.selected != spot["index"]:
			journal.choose(spot["index"]))


## The stamp of where they live: of the nearest place that has its own.
static func _sky(map_id: String, skies: Dictionary) -> String:
	for near: String in Bearing.doors_from(map_id):
		if skies.has(near):
			return skies[near]
	return "overworld"


## The first one of the leaf that lies `by` from this one, for a page turned.
func first_of(by: int) -> int:
	return lying[clampi(journal.leaf + by, 0, leaves() - 1)].filter(func(spot: Dictionary) -> bool: return spot.has("need"))[0]["index"]


## The light and the pen's ring on the chosen one, the bow on the one followed.
func show_chosen() -> void:
	if leaf() != _laid:
		show_leaf()
		return
	journal.leaf = _laid
	Layout.clear(journal.lit)
	Layout.clear(journal.over)
	var mark := journal.ruled("people")
	for spot: Dictionary in lying[journal.leaf]:
		if not spot.has("need"):
			continue
		if spot["index"] == journal.selected:
			journal.art.stretch(journal.lit, "journal/person_lit", Vector2(spot["x"], spot["y"]), 190.0, mark["row"])
			var called := String(Npcs.by_id(spot["need"]["who"], GameState.settlement.settlers).get("name", ""))
			var wide := Book.wide(called, journal.sizes([20])[0], true) / Book.PX
			journal.art.stretch(journal.lit, "shared/pen_ring", Vector2(spot["x"] + mark["ring"][0], spot["y"] + mark["ring"][1]), maxf(56.0, wide + 17.0))
		if Needs.KEY + spot["need"]["id"] == GameState.progression.tracked:
			journal.art.stamp(journal.over, "shared/bow", [spot["x"] + mark["bow"][0], spot["y"] + mark["bow"][1]])


## A click: follows it, as on a thread of the quests' page; a finger chooses first.
func take(index: int) -> void:
	if journal.selected != index:
		journal.choose(index)
		if Touch.enabled():
			return
	follow()


func can_follow() -> bool:
	return journal.selected < journal.pages.size() and Needs.KEY + journal.pages[journal.selected]["id"] != GameState.progression.tracked


## Followed, as a thread of the quests' page is (JournalQuests.follow).
func follow() -> void:
	if not Journal.follow(GameState.progression, Needs.KEY + journal.pages[journal.selected]["id"]):
		return
	GameState.mark_dirty()
	journal.quests.tell_hud()
	Sound.play("ui_open")
	show_chosen()
	journal.set_footer()

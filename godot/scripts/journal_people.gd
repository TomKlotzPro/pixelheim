class_name JournalPeople
extends RefCounted
## areas: quest town
## The journal's People: who could use the hero today (Needs), a page's worth at a
## time. Each has their face on a stamp of where they live, what they'd like in a
## line, what it pays and how many notes of thanks it is worth; they stand by place,
## the nearest first, and what is under way before them all. An invitation: nothing
## is counted, nothing is ticked. E follows one, and the Next line leads there.

var journal: JournalScreen
## The leaves, each [{head} or {need, index}, with where it stands: x, y].
var leaves: Array[Array] = []


func _init(of: JournalScreen) -> void:
	journal = of


func fill() -> void:
	journal.pages = Needs.ranked(GameState)
	leaves = laid(journal.pages, journal.ruled("people"))
	# As they lie on the page, so the keys run down it.
	var lying: Array[Dictionary] = []
	for leaf in leaves:
		for spot: Dictionary in leaf:
			if spot.has("need"):
				spot["index"] = lying.size()
				lying.append(spot["need"])
	journal.pages = lying
	journal.count_line(Text.t("Who could use you today"), journal.art.marks["postmarks"]["count"])
	if lying.is_empty():
		BookSheet.write(journal.content, Text.t("Nobody needs anything today. Enjoy it. It never lasts."), journal.art.marks["people"]["empty"], journal.sizes([20, 19, 18]), UiStyle.FADED, false, "center", 4)
		return
	journal.selected = maxi(0, lying.find_custom(func(need: Dictionary) -> bool: return Needs.KEY + need["id"] == GameState.progression.tracked))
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
	return maxi(0, leaves.find_custom(func(spots: Array) -> bool: return spots.any(func(spot: Dictionary) -> bool: return spot.get("index", -1) == journal.selected)))


func show_leaf() -> void:
	journal.leaf = leaf()
	Layout.clear(journal.listed)
	var mark := journal.ruled("people")
	for spot: Dictionary in leaves[journal.leaf]:
		if spot.has("head"):
			_head(spot, mark)
		else:
			_person(spot, mark)
	for by: int in [-1, 1]:
		if journal.leaf + by in range(leaves.size()):
			_others(by, mark)
	show_chosen()


func _head(spot: Dictionary, mark: Dictionary) -> void:
	var px: int = journal.sizes([18])[0]
	var mid: float = spot["y"] + float(mark["heading"]) * 0.42
	BookSheet.say(journal.listed, spot["head"], Vector2(spot["x"] + 1, mid), px, UiStyle.LAMP, true)
	var from: float = spot["x"] + 5 + Book.wide(spot["head"], px, true) / Book.PX
	journal.art.stretch(journal.listed, "shared/heading_rule", Vector2(from, roundf(mid) + 1), _ends(spot) - from)


## Where the words of the page `spot` is on end.
static func _ends(spot: Dictionary) -> float:
	return JournalScreen.LEFT_ENDS if spot["x"] < JournalScreen.LEFT_ENDS else JournalScreen.RIGHT_ENDS


func _person(spot: Dictionary, mark: Dictionary) -> void:
	var need: Dictionary = spot["need"]
	var listed := journal.listed
	var x: float = spot["x"]
	var y: float = spot["y"]
	var who: Dictionary = Npcs.by_id(need["who"], GameState.settlement.settlers)
	journal.art.stamp(listed, "journal/face_" + _sky(need["at"], mark["skies"]), [x + mark["pane"][0], y + mark["pane"][1]])
	var face := Faces.of(String(who.get("sprite", "")))
	if face != null:
		var part: Array = mark["face"]
		listed.add_child(Book.drawn(Ink.part(face, Rect2(part[0], part[1], part[2], part[3])), Vector2(x + mark["pane"][0], y + mark["pane"][1])))
	# What it pays, from the page's edge: the notes of thanks, then the coins.
	var ends := _ends(spot)
	var mid: float = y + mark["pays"]
	var notes := clampi(need["worth"], 1, 3)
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
	BookSheet.write(listed, need["says"], [x + says[0], y + says[1], _ends(spot) - x - says[0], 0], journal.sizes([18, 17, 16]), UiStyle.INK, false, "left", 3 if journal.large else 2)
	var press := journal.press_on(listed, [x, y, _ends(spot) - x, mark["row"]], take.bind(spot["index"]))
	press.mouse_entered.connect(func() -> void:
		if not Touch.enabled() and journal.selected != spot["index"]:
			journal.choose(spot["index"]))


## The stamp of where they live: of the nearest place that has its own.
static func _sky(map_id: String, skies: Dictionary) -> String:
	for near: String in Bearing.doors_from(map_id):
		if skies.has(near):
			return skies[near]
	return "overworld"


func _others(by: int, mark: Dictionary) -> void:
	var at: Array = mark["over" if by > 0 else "back"]
	var px: int = journal.sizes([18])[0]
	var said := Text.t("others, over the page") if by > 0 else Text.t("back")
	journal.art.stamp(journal.listed, "journal/over_leaf" if by > 0 else "journal/back_leaf", at)
	BookSheet.say(journal.listed, said, Vector2(at[0] - 7.0 * by, at[1]), px, UiStyle.FADED, false, "right" if by > 0 else "left")
	var wide := Book.wide(said, px) / Book.PX + 10.0
	journal.press_on(journal.listed, [at[0] - wide if by > 0 else at[0], at[1] - 6.0, wide, 12], journal.turn.bind(by))


## The first one of the leaf that lies `by` from this one, for a page turned.
func first_of(by: int) -> int:
	return leaves[clampi(journal.leaf + by, 0, leaves.size() - 1)].filter(func(spot: Dictionary) -> bool: return spot.has("need"))[0]["index"]


## The light and the pen's ring on the chosen one, the bow on the one followed.
func show_chosen() -> void:
	journal.leaf = leaf()
	Layout.clear(journal.lit)
	Layout.clear(journal.over)
	var mark := journal.ruled("people")
	for spot: Dictionary in leaves[journal.leaf]:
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

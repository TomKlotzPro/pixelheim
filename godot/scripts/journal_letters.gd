class_name JournalLetters
extends JournalPage
## areas: quest
## The journal's Letters: Maren's five in her biscuit tin on the left, in the
## satchel's order, the chosen one pulled out, and its words on the right. One
## delivered is read beside the answer that came back; a sealed one isn't - a
## courier never reads the post.

## The one that was never meant for the post: no stamp on it.
const FIFTH := "letter_morvax"
const PRICE := Color("fffaea")
const PLATE := Color("ffe2ae")
const LIFT_S := 0.12
const RIGHT_BEGINS := JournalScreen.RIGHT_BEGINS
const RIGHT_ENDS := JournalScreen.RIGHT_ENDS


## Whom one of Maren's letters is for, and where they live.
static func whose(quest_id: String) -> Array[String]:
	match quest_id:
		"letter_wenna":
			return [Text.t("Old Wenna"), Text.t("Saltmere")]
		"letter_pell":
			return [Text.t("Old Pell"), Text.t("Blackiron")]
		"letter_hale":
			return [Text.t("Captain Hale"), Text.t("Greyhold")]
		"letter_aske":
			return [Text.t("Aske"), Text.t("The Frostgate")]
	return [Text.t("Morvax"), Text.t("The mountain")]


## With Large reading text a letter delivered is two leaves, its words then the answer.
func leaves() -> int:
	return 2 if journal.large and journal.selected < count() and journal.pages[journal.selected]["delivered"] else 1


func turn(by: int) -> void:
	journal.leaf = wrapi(journal.leaf + by, 0, leaves())
	show_letter()


## From the answer, on to what lies over the page.
func use() -> Array:
	return ["{key:interact}  turn", journal.turn.bind(1)] if leaves() > 1 and (journal.leaf == 0 or not journal.has("nights")) else []


func fill() -> void:
	var pages := journal.pages
	var tin := journal.tin
	for carried: Dictionary in Letters.satchel(GameState.progression):
		pages.append(carried)
	if pages.is_empty():
		# The Chancellor's letter rides in the pack till Maren has it:
		# "nothing" was untrue with it listed there.
		var empty := Text.t("Only the Chancellor's letter so far, and it isn't yours to read.") if GameState.pack.items.has("chancellors_letter") else Text.t("Nothing in your satchel yet but the dust of the road.")
		journal.art.stamp(journal.content, "journal/satchel", tin.marks["empty"]["satchel"])
		BookSheet.write(journal.content, empty, tin.marks["empty"]["words"], journal.sizes([20, 19, 18]), UiStyle.FADED, false, "center", 3)
		return
	# The fifth, while Maren keeps it (she gives it at the shrine once she's
	# told it all). It's listed, so it's counted.
	if Letters.fifth_kept(GameState.progression):
		pages.append({"quest": Letters.fifth_quest(), "delivered": false, "note": Letters.fifth()["note"]})
	var delivered := pages.filter(func(letter: Dictionary) -> bool: return letter["delivered"]).size()
	var told := Text.t("Maren's letters - %d of %d delivered") % [delivered, pages.size()]
	var roads := Sit.on_the_roads(GameState.progression)
	if roads > 0:
		told += "\n" + Text.t("Still to read, on the road: %d") % roads
	journal.count_line(told, tin.marks["count"])
	for i in pages.size():
		journal.press_on(journal.content, tin.marks["letters"][i]["touch"], journal.choose.bind(i))
	# The first still to deliver, wherever it stands among them.
	var first_left := pages.find_custom(func(letter: Dictionary) -> bool: return not letter["delivered"] and not letter.has("note"))
	journal.choose(first_left if first_left >= 0 else (pages.size() - 1 if not pages[-1].has("note") else pages.size() - 2))


func show_chosen() -> void:
	show_tin()
	show_letter()


## The five envelopes, the chosen one a little out of the row: whose each
## is, whether it's delivered (its stamp struck) or sealed (its wax whole),
## and the thread to its words.
func show_tin() -> void:
	var tin := journal.tin
	var pages := journal.pages
	Layout.clear(journal.listed)
	Layout.clear(journal.over)
	for i in pages.size():
		var letter := pages[i]
		var quest: Dictionary = letter["quest"]
		var mark: Dictionary = tin.marks["letters"][i]
		var on := i == journal.selected
		var layer := Control.new()
		layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		journal.listed.add_child(layer)
		tin.lay(layer, "letters/letter_%d%s" % [i + 1, "_lit" if on else ""])
		var who := whose(quest["id"])
		var called := who[0] if journal.large or quest["id"] == FIFTH else "%s, %s" % [who[0], Text.mid(who[1])]
		BookSheet.write(layer, called, mark["name"], journal.sizes([20, 19, 18, 17, 16]), UiStyle.INK, true)
		var state: Array = mark["state"]
		if letter["delivered"]:
			tin.stamp(layer, "shared/tick", mark["tick"])
		if letter.has("note") and not journal.large:
			BookSheet.write(layer, letter["note"], [state[0], state[1], 140, state[3]], [18, 17, 16], UiStyle.FADED)
		elif not journal.large:
			var kept := 9 if letter["delivered"] else 0
			BookSheet.write(layer, (Text.t("DELIVERED") if letter["delivered"] else Text.t("SEALED")).to_lower(), [state[0] + kept, state[1], state[2], state[3]], [18], UiStyle.GAIN if letter["delivered"] else UiStyle.FADED, letter["delivered"])
		var gold := int(quest["reward"].get("gold", 0))
		if gold > 0 and quest["id"] != FIFTH:
			tin.stamp(layer, "shared/postage", mark["postage"])
			BookSheet.say(layer, str(gold), Vector2(mark["price"][0], mark["price"][1]), 18, PRICE, true, "center")
		if letter["delivered"]:
			tin.stamp(layer, "letters/cancel_%d" % (i + 1), mark["postage"])
		elif not letter.has("note"):
			tin.stamp(layer, "letters/wax", mark["seal"])
		if on:
			var up: float = tin.marks["pulls"] * Book.PX
			layer.position.y = -up
			if not GameState.settings.reduce_motion:
				layer.position.y = 0.0
				layer.create_tween().tween_property(layer, "position:y", -up, LIFT_S)
	# The tin stands before them.
	tin.lay(journal.listed, "letters/tin")
	var plate: Array = tin.marks["tin_plate"]
	BookSheet.say(journal.listed, Text.t("Biscuits"), Vector2(plate[0] + plate[2] / 2.0, plate[1] + plate[3] / 2.0), 26, PLATE, true, "center")
	# The last night's pictures, over the page: one leans against the tin, and is pressed to go there.
	if journal.has("nights"):
		var at: Array = journal.art.marks["nights"]["on_the_tin"]
		JournalNights.stamp(journal, Finale.way(GameState.progression), at)
		journal.press_on(journal.listed, [at[0] - 5, at[1] - 5, 42, 42], journal.switch_to.bind("nights"))
	tin.lay(journal.over, "letters/thread_%d" % (journal.selected + 1))
	journal.over.add_child(Book.stamp("pin", tin.marks["letters"][journal.selected]["pin"]))
	journal.over.add_child(Book.stamp("pin", [222, 32]))


## The chosen letter: sealed, its envelope and the courier's rule; once
## delivered Maren's words on their sheet and, under them, the answer that
## came back, round the face of who sent it. With Large reading text these
## are two leaves, turned with E.
func show_letter() -> void:
	var about := journal.about
	var tin := journal.tin
	var large := journal.large
	Layout.clear(about)
	var letter := journal.pages[journal.selected]
	var quest: Dictionary = letter["quest"]
	var marks := tin.marks
	var big: Dictionary = marks["large"]
	if not letter["delivered"]:
		tin.lay(about, "letters/sealed")
		var sealed: Dictionary = marks["sealed"]
		var wide := RIGHT_ENDS - RIGHT_BEGINS
		var down := BookSheet.write(about, String(quest["addressed"]), [RIGHT_BEGINS, sealed["heading"][1], wide, 0], [30, 27, 24] if large else [24, 22, 20], UiStyle.INK, true, "left", 2)
		if not letter.has("note"):
			down = BookSheet.write(about, String(quest["brief"]), [RIGHT_BEGINS, down + 2, wide, 0], journal.sizes([20, 19, 18]), UiStyle.INK, false, "left", 5)
		BookSheet.write(about, String(letter.get("note", Text.t("A courier never reads the post."))), [RIGHT_BEGINS, down + 3, wide, 0], journal.sizes([18]), UiStyle.FADED, false, "left", 2)
		return
	var hers := "\n".join(quest["letter"])
	# How she signs: « - Maren », or a hurried « - M. ».
	var signed := "M." if hers.ends_with("M.") else "Maren"
	hers = hers.trim_suffix(signed).strip_edges().trim_suffix("-").trim_suffix("\u00a0").strip_edges()
	if journal.leaf == 0:
		var sheet: Array = big["sheet"] if large else marks["sheet"]
		var room: Array = big["sheet_words"] if large else marks["sheet_words"]
		var lead: float = big["line"] if large else marks["line"]
		var sizes := journal.sizes([20, 19, 18, 17, 16])
		var most := 180.0 if large else 96.0
		var fit := sizes.find_custom(func(px: int) -> bool: return BookSheet.wrapped(hers, room[2] * Book.PX, px).size() * lead + 22.0 <= most)
		var px: int = sizes[fit]
		var words := BookSheet.wrapped(hers, room[2] * Book.PX, px)
		var tall := maxf(68.0, words.size() * lead + 22.0)
		tin.stretch(about, "letters/sheet", Vector2(sheet[0], sheet[1]), 0.0, tall + 3.0)
		BookSheet.say(about, "\n".join(words), Vector2(room[0], room[1] + 4), px, UiStyle.INK, false, "left", lead)
		var sign := Vector2(marks["signature"][0], room[1] + words.size() * lead + marks["signature"][1])
		BookSheet.say(about, signed, sign, 26, UiStyle.LAMP, true, "right")
		tin.stamp(about, "letters/flourish", [sign.x, sign.y])
		journal.portrait("maren", marks["maren"], "letters/frame_lilac")
		if large:
			journal.press_on(about, [222, 25, 188, 184], journal.turn.bind(1))
			return
		_answer(quest, maxf(sheet[1] + tall, 95.0) + 6.0, [RIGHT_BEGINS, 0, RIGHT_ENDS - RIGHT_BEGINS], marks["answerer"], [[19, 7.2], [18, 6.9], [17, 6.6], [16, 6.2]], func(_top: float, foot: float) -> Array:
			return [RIGHT_BEGINS, (marks["answerer"][0] - 5.0 if foot > marks["answerer"][1] - 1 else RIGHT_ENDS) - RIGHT_BEGINS])
		return
	var beside: Array = big["answer_beside"]
	var under: Array = big["answer"]
	_answer(quest, big["answered"][1], big["answered"], big["answerer"], [[24, big["answer_line"]], [22, 8.4], [20, 7.7]], func(top: float, _foot: float) -> Array:
		return [float(beside[0]), float(beside[1])] if top < under[1] else [RIGHT_BEGINS, RIGHT_ENDS - RIGHT_BEGINS])
	journal.press_on(about, [222, 25, 188, 184], journal.turn.bind(1))


## What came back, from `y` down: who answered, then their words beside or
## round their face, in the first of `sizes` ([px, lead]) that holds them.
## Words too long for that take the whole page, and the face gives way.
func _answer(quest: Dictionary, y: float, heading: Array, face: Array, sizes: Array, room: Callable) -> void:
	var about := journal.about
	var from := BookSheet.write(about, Homecoming.answered(quest, GameState.progression), [heading[0], y, heading[2], 0], journal.sizes([18]), UiStyle.LAMP, true, "left", 6) + 1.0
	var whole := func(_top: float, _foot: float) -> Array: return [RIGHT_BEGINS, RIGHT_ENDS - RIGHT_BEGINS]
	for around: Callable in [room, whole]:
		for size: Array in sizes:
			var runs := _flowed(Letters.answer(quest), from, 209.0, around, size[0], size[1])
			if runs.is_empty():
				continue
			for run: Dictionary in runs:
				BookSheet.say(about, run["text"], Vector2(run["x"], run["y"]), size[0], UiStyle.INK, false, "left", size[1])
			if around == room:
				journal.portrait(String(Npcs.by_id(quest["objective"]["to"], []).get("sprite", "")), face)
			return


## `texts` down the page from `y`, each line where `room` puts it (from its
## top and its foot: [x, wide]): [{text, x, y}], lines that begin alike in
## one; empty when they run past `foot`.
func _flowed(texts: Array, y: float, foot: float, room: Callable, px: int, lead: float) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for text: String in texts:
		var left := text
		var fresh := true
		while left != "":
			if y + lead > foot + 1.0:
				return []
			var at: Array = room.call(y, y + lead)
			var line := BookSheet.wrapped(left, at[1] * Book.PX, px)[0]
			if not fresh and out[-1]["x"] == at[0]:
				out[-1]["text"] += "\n" + line
			else:
				out.append({"text": line, "x": at[0], "y": y + lead / 2.0})
			fresh = false
			left = left.substr(line.length()).strip_edges()
			y += lead
		y += 1.6
	return out

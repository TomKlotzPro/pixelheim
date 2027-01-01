class_name JournalMap
extends RefCounted
## areas: quest
## The hero's map of the story on the journal's Quests page, and pinned over it
## the slip that says what to do next. A chapter reached is painted, one to come
## is in pencil, and Maren's letters lie where they go. The slip has the step,
## where, and how far along (Bearing, the words of the Next line); a red thread
## runs from it to the place, or to the row followed. JournalQuests is the page
## facing it.

## Which thread the slip is about, said plainly.
const KINDS := {"main": "Main story", "quest": "Quest you follow", "bounty": "Bounty you follow", "need": "Somebody needs you", "after": "Still to do"}
const FADE_S := 0.3
const SNORE_S := 0.7

var journal: JournalScreen
## The slip's step - the words of the Next line - and where to go (null once
## the story is told and nothing is followed), and how far along it is.
var now_step: Label
var now_place: Label
var now_count: Label


func _init(of: JournalScreen) -> void:
	journal = of


## The chapter the story is at, told by the map's marks: 9 once it's all
## told, 1 while Pixelheim burns.
func _chapter() -> int:
	if GameState.progression.prologue != Prologue.DONE:
		return 1
	var step := MainQuest.next_step(GameState.progression, GameState.settlement)
	return 9 if step.is_empty() else int(step["chapter_number"])


func _told() -> bool:
	return GameState.progression.prologue == Prologue.DONE and MainQuest.next_step(GameState.progression, GameState.settlement).is_empty()


## The map as far as the story has filled it: the places, the letters still
## to deliver where they go, the satchel as full as it is, the dragon, the
## courier where the chapter plays.
func fill() -> void:
	var marks := journal.art.marks
	var chapter: Dictionary = marks["chapters"][str(_chapter())]
	var done: Dictionary = marks["chapter_9_done"] if _told() else {}
	for layer: String in chapter["layers"] + chapter["marks"]:
		journal.art.lay(journal.content, String(done.get("swap", {}).get(layer, layer)).trim_suffix(".png"))
	var carried := Letters.satchel(GameState.progression).filter(func(letter: Dictionary) -> bool: return not letter["delivered"])
	for letter: Dictionary in carried:
		_envelope(letter["quest"])
	journal.art.stamp(journal.content, "journal/satchel", marks["satchel"], mini(carried.size(), 4))
	var far: bool = journal.large and _chapter() < 7
	journal.art.stamp(journal.content, String(chapter["dragon"][0]).trim_suffix(".png"), marks["large"]["dragon"] if far else chapter["dragon"][1])
	if chapter["zzz"] != null:
		_snores(journal.art.stamp(journal.content, "journal/zzz", marks["large"]["dragon"] if far else chapter["zzz"], 1))
	journal.content.add_child(Book.stamp("courier", done["courier"] if not done.is_empty() else marks["stops"][chapter["stop"]]["courier"]))
	if journal.large:
		return
	# The chapter's name, on a slip of the page's own paper.
	var rows := journal.quests.rows
	var title: String = rows[0]["title"] if not rows.is_empty() and rows[0]["id"] == Journal.STORY else MainQuest.title_of(_chapter())
	var box: Array = marks["label"]
	# It ends short of Wenna's envelope, while that lies there.
	var room: float = box[2] - 2
	if carried.any(func(letter: Dictionary) -> bool: return letter["quest"]["id"] == "letter_wenna"):
		room = marks["letters"]["at"]["letter_wenna"][0] - box[0] - 2
	var px := Book.fitting(title, room * Book.PX, [18, 17, 16], true)
	_paper(journal.content, Rect2(box[0] - 2, box[1], minf(box[2], Book.wide(title, px, true) / Book.PX + 4.0), box[3]))
	BookSheet.write(journal.content, title, box, [px], UiStyle.INK, true, "left", 1, box[3])
	# And the date over it, once there are days to count.
	if Almanac.out(GameState.progression, GameState.settlement):
		var date := Almanac.date(Gathering.day_of(GameState.world.steps))
		_paper(journal.content, Rect2(box[0] - 2, box[1] - box[3], Book.wide(date, 16) / Book.PX + 4.0, box[3]))
		BookSheet.write(journal.content, date, [box[0], box[1] - box[3], box[2], box[3]], [16], UiStyle.INK, false, "left", 1, box[3])


func _paper(on: Control, room: Rect2) -> void:
	var gap := NinePatchRect.new()
	gap.texture = Book.texture("name_gap")
	for side: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		gap.set_patch_margin(side, 4)
	gap.axis_stretch_horizontal = NinePatchRect.AXIS_STRETCH_MODE_TILE
	gap.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gap.position = room.position.round() * Book.PX
	gap.size = room.size.round()
	gap.scale = Vector2.ONE * Book.PX
	on.add_child(gap)


## The dragon's sleep, a puff at a time.
func _snores(puffs: TextureRect) -> void:
	if GameState.settings.reduce_motion:
		return
	var tween := puffs.create_tween().set_loops()
	for frame: int in [2, 0, 1]:
		tween.tween_interval(SNORE_S)
		tween.tween_callback(func() -> void: puffs.texture = journal.art.picture("journal/zzz", frame))


## A letter still to deliver, on the map where it goes: whose, where, and
## what it pays on its stamp.
func _envelope(quest: Dictionary) -> void:
	var mark := journal.art.marked("letters")
	var at: Array = mark["at"].get(quest["id"], [])
	if at.is_empty():
		return
	journal.art.stretch(journal.content, "journal/envelope", Vector2(at[0], at[1]), mark["envelope"][0] + 4, mark["envelope"][1] + 4)
	var gold := int(quest["reward"].get("gold", 0))
	if gold > 0 and quest["id"] != JournalLetters.FIFTH:
		journal.art.stamp(journal.content, "shared/postage", [at[0] + mark["postage"][0], at[1] + mark["postage"][1]])
		BookSheet.say(journal.content, str(gold), Vector2(at[0] + mark["price"][0], at[1] + mark["price"][1]), 18, JournalLetters.PRICE, true, "center")
	var who := JournalLetters.whose(quest["id"])
	var name: Array = mark["name"]
	var sizes := journal.sizes([18, 17, 16])
	# « La vieille Wenna » is wider than her envelope.
	var called := who[0]
	if Book.wide(called, sizes[-1], true) > name[2] * Book.PX:
		called = called.get_slice(" ", called.get_slice_count(" ") - 1)
	BookSheet.write(journal.content, called, [at[0] + name[0], at[1] + name[1], name[2], name[3]], sizes, UiStyle.INK, true)
	if mark["place"] != null:
		var place: Array = mark["place"]
		BookSheet.write(journal.content, who[1], [at[0] + place[0], at[1] + place[1], place[2], place[3]], sizes, UiStyle.FADED)


# --- The slip ------------------------------------------------------------------

## The slip: what to do next, as the Next line says it - whose thread it is,
## the step, where, and how far along. It grows with its words.
func fill_slip() -> void:
	Layout.clear(journal.slip)
	now_step = null
	now_place = null
	now_count = null
	var progression := GameState.progression
	var items := GameState.pack.items
	var lead := Bearing.active(progression, GameState.settlement, items, GameState.world.discovered, GameState.post, CrownDay.lead(GameState))
	if lead.is_empty():
		_write_slip(Text.t("The story is told"), "", MainQuest.hint(progression, GameState.settlement), "", "", false)
		return
	# A thread that carries the story (a letter in the satchel, Maren's
	# relics) is the main story's too, as the arrow's gold says.
	# Nothing followed and no story left: what's still open (Bearing.after).
	var kind := "main" if Bearing.tells_story(lead) else ("after" if progression.tracked == "" else ("bounty" if String(lead["named"]) != "" else ("need" if progression.tracked.begins_with(Needs.KEY) else "quest")))
	# A step that's a sentence loses its full stop, as on the Next line.
	var step := String(lead["step"]).trim_suffix(".")
	var place := String(lead["place"])
	var progress := String(lead["progress"])
	# On the night of the fire the Next line is the night's.
	if progression.prologue != Prologue.DONE:
		# A bucket in hand says so here too, as the Next line does.
		var world := journal.get_parent() as World
		var bucket: bool = world != null and world.interaction != null and world.interaction.prologue_bucket
		step = Prologue.objective(progression.prologue, progression.prologue_doused.size(), GameState.questing.first_skill_heals(), bucket)
		place = ""
		progress = ""
	var quest := Quests.by_id(String(lead["quest_id"]))
	var ready := not quest.is_empty() and Quests.is_ready(quest, progression.quests, items)
	# Where to go: the place, or for a quest that roams, where it's found.
	if place == "" and not quest.is_empty() and progression.prologue == Prologue.DONE:
		place = Quests.where(quest, Town.done_projects(GameState.settlement))
	_write_slip(Text.t("Next"), Text.t(KINDS[kind]), step, place, Text.t("READY") if ready else progress, ready)


func _write_slip(word: String, kind: String, step: String, place: String, count: String, ready: bool) -> void:
	var mark := journal.art.marked("slip")
	var box: Array = mark["box"]
	var line: float = mark["line"]
	var px: int = journal.sizes([18])[0]
	# Two lines for the step, three when that would make them small.
	var sizes := journal.sizes([20, 19, 18, 17, 16])
	var fit := sizes.find_custom(func(size: int) -> bool: return BookSheet.wrapped(step, (JournalScreen.LEFT_ENDS - mark["step"][0]) * Book.PX, size, true).size() <= 2)
	var size: int = sizes[fit] if fit >= 0 else sizes[2]
	var words := BookSheet.wrapped(step, (JournalScreen.LEFT_ENDS - mark["step"][0]) * Book.PX, size, true)
	var first_line: float = mark.get("kind_line", line)
	var top: float = box[1] + 3.0 + first_line / 2.0
	var from: float = box[1] + 3.0 + first_line + line / 2.0
	var told := now_told(word)
	var beside: float = JournalScreen.LEFT_ENDS - mark["place"][0] - (Book.wide(count, px, true) / Book.PX + 4.0 if count != "" else 0.0)
	var spots := journal.sizes([18, 17, 16])
	var whereabouts := BookSheet.wrapped(place, beside * Book.PX, Book.fitting(place, beside * Book.PX, spots))
	var tall: float = first_line + line * (words.size() + (0 if place == "" and count == "" else whereabouts.size())) + 4.0
	# The paper first, then what it says.
	journal.art.stretch(journal.slip, "shared/slip", Vector2(box[0], box[1]), box[2] + 3, tall + 3)
	BookSheet.say(journal.slip, word, Vector2(mark["kind"][0], top), px, UiStyle.LAMP, true)
	var after: float = mark["kind"][0] + Book.wide(word, px, true) / Book.PX + 4.0
	if kind != "":
		BookSheet.say(journal.slip, kind, Vector2(after, top), px, UiStyle.FADED)
		after += Book.wide(kind, px) / Book.PX
	var following := Text.t("FOLLOWING").to_lower()
	var edge := JournalScreen.LEFT_ENDS
	if not told and not journal.large and GameState.progression.tracked == "" and after + 6.0 + Book.wide(following, px, true) / Book.PX <= edge:
		BookSheet.say(journal.slip, following, Vector2(edge, top), px, UiStyle.LAMP, true, "right")
	var said := BookSheet.say(journal.slip, "\n".join(words), Vector2(mark["step"][0], from), size, UiStyle.INK, true, "left", line)
	if told:
		return
	now_step = said
	var y := from + line * words.size()
	if place != "":
		journal.art.stamp(journal.slip, "journal/place", [mark["diamond"][0], roundf(y)])
		now_place = BookSheet.say(journal.slip, "\n".join(whereabouts), Vector2(mark["place"][0], y), Book.fitting(place, beside * Book.PX, spots), UiStyle.FADED, false, "left", line)
	if count != "":
		now_count = BookSheet.say(journal.slip, count, Vector2(edge, y), px, UiStyle.GAIN if ready else UiStyle.INK, true, "right")


## Whether the slip says there is nothing next.
func now_told(word: String) -> bool:
	return word == Text.t("The story is told")


## The red thread, from the slip's pin to the place on the map the story is
## at, or down the fold to the row followed, tied there with a bow.
func tie_thread() -> void:
	var over := journal.over
	var rows := journal.quests.rows
	var followed := journal.quests.followed
	var standing := journal.list.standing
	var fresh := over.get_child_count() == 0
	Layout.clear(over)
	if now_step == null:
		return
	var mark := journal.art.marks["slip"] as Dictionary
	var at: float = journal.art.marks["list"]["thread_x"]
	var row := standing.find_custom(func(shown: Dictionary) -> bool: return rows[shown["index"]]["id"] == followed)
	if followed == Journal.STORY:
		var stop: String = "pixelheim" if _told() else journal.art.marks["chapters"][str(_chapter())]["stop"]
		journal.art.lay(over, "journal/thread_" + stop)
		journal.art.stamp(over, "shared/bow", journal.art.marks["stops"][stop]["bow"])
		over.add_child(Book.stamp("pin", mark["pin_left"] if stop in ["pixelheim", "blackiron", "frostgate"] else mark["pin_right"]))
		if row >= 0:
			journal.art.stamp(over, "shared/bow", [at, standing[row]["mid"]])
	elif rows.any(func(thread: Dictionary) -> bool: return thread["id"] == followed):
		# Run out of the window, the thread goes over the edge it left by, its
		# bow with it (tied there, it was read as the next row's).
		var window: Array = journal.list.marks["window"]
		var order := rows.find_custom(func(thread: Dictionary) -> bool: return thread["id"] == followed)
		var y: float = standing[row]["mid"] if row >= 0 else (float(window[1]) + 3.0 if standing.is_empty() or order < standing[0]["index"] else float(window[1] + window[3]))
		journal.art.lay(over, "journal/thread_rows")
		journal.art.stretch(over, "journal/thread_fall", Vector2(at, 33), 0.0, maxf(2.0, y - 33.0))
		if row >= 0:
			journal.art.stamp(over, "shared/bow", [at, y])
		over.add_child(Book.stamp("pin", mark["pin_right"]))
	if fresh and not GameState.settings.reduce_motion:
		over.modulate.a = 0.0
		over.create_tween().tween_property(over, "modulate:a", 1.0, FADE_S)

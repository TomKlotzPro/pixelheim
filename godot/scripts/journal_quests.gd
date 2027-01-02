class_name JournalQuests
extends JournalPage
## areas: quest
## The open threads on the journal's Quests page, by their groups
## (Journal.rows), and the chosen one's card: who asks, what, where and what it
## pays. E, the pad's A or a click follows it: the slip, the Next line, the
## arrow at the view's edge and the map's goal all turn to it. JournalMap is the
## page facing it.

## The threads (Journal.rows) and the one followed (Journal.STORY for the
## main story).
var rows: Array[Dictionary] = []
var followed := Journal.STORY
## The chosen thread's longer word, in a window (JournalScreen.reader) that
## pages when it runs long.
var detail: Label


func count() -> int:
	return rows.size()


## Round from the last to the first, unless the key is held.
func goes_to(by: int, held: bool) -> int:
	return super(by, held) if held else wrapi(journal.selected + by, 0, maxi(1, count()))


func use() -> Array:
	return ["{key:interact}  follow", _follow_chosen] if can_follow() else []


func fill() -> void:
	var progression := GameState.progression
	rows = Journal.rows(progression, GameState.settlement, GameState.pack.items, GameState.world.discovered, GameState.questing.first_skill_heals(), Gathering.day_of(GameState.world.steps), CrownDay.waiting(GameState), Tales.leads(GameState))
	followed = Journal.followed(progression, GameState.settlement, GameState.pack.items, CrownDay.lead(GameState))
	# The choice starts on the thread followed.
	journal.selected = maxi(0, rows.find_custom(func(row: Dictionary) -> bool: return row["id"] == followed))
	journal.map.fill()
	journal.map.fill_slip()
	journal.list.start(_threads(), _thread_row)
	if rows.is_empty():
		journal.art.lay(journal.about, journal.art.marked("card").get("picture", "journal/card.png").trim_suffix(".png"))
		return
	journal.choose(journal.selected)


## The list's lines: every open thread by its group, what each group says
## besides, and last what is done.
func _threads() -> Array[Dictionary]:
	var list := journal.list
	var out: Array[Dictionary] = []
	var index := 0
	for group: String in Journal.GROUPS:
		var members := rows.filter(func(row: Dictionary) -> bool: return row["group"] == group)
		var notes := _notes(group, members.is_empty())
		var firsts := _board_firsts() if group == "bounties" else ""
		if members.is_empty() and notes.is_empty() and firsts == "":
			continue
		out.append(list.head(Text.t(Journal.GROUP_NAMES[group])))
		if firsts != "":
			out.append(list.note(firsts))
		for at in members.size():
			# The courier's satchel, named over the first letter.
			if members[at]["letter"] and (at == 0 or not members[at - 1]["letter"]):
				out.append(list.head(Text.t("The courier's satchel"), true))
			out.append(list.row(index))
			index += 1
		for note in notes:
			out.append(list.note(note))
	var kept := Journal.kept(GameState.progression)
	if not kept.is_empty():
		var last: Array[String] = []
		for quest: Dictionary in kept.slice(maxi(0, kept.size() - 3)):
			last.append(quest["name"])
		# One quest is no "1 quests"; a plain list, in the book's order, and
		# past three only some, said so ("the latest First Catch, The Saltmere
		# Mermaid" named the book's first as the latest).
		out.append(list.note(Text.t("Done: 1 quest: %s.") % last[0] if kept.size() == 1 \
				else (Text.t("Done: %d quests: %s.") if kept.size() <= 3 else Text.t("Done: %d quests, among them %s.")) % [kept.size(), ", ".join(last)]))
	# What stays of each story told.
	for tale in Tales.all():
		if Tales.told(tale["id"], GameState):
			out.append(list.note(tale["kept"]))
	return out


## What a group says besides its rows: why it's empty, what's coming.
func _notes(group: String, empty: bool) -> Array[String]:
	var out: Array[String] = []
	match group:
		"story":
			if empty:
				out.append(Text.t("The story is told"))
			# The letters behind them are a line, read on their own page.
			var delivered := Letters.satchel(GameState.progression).filter(func(carried: Dictionary) -> bool: return carried["delivered"]).size()
			if delivered > 0:
				out.append(Text.t("Maren's letters delivered: %d. They're kept on the Letters page.") % delivered)
		"people":
			# None open now, though some may be done ("No quests taken yet" stood
			# two lines over "Done: 1 quest").
			if empty:
				out.append(Text.t("No quests open now. Someone with a ! over their head has one for you."))
		"bounties":
			var floors := Bearing.board_floors(GameState.progression, GameState.settlement)
			var next := Hunts.next_notice(floors)
			var when := BountyScreen.goes_up_when(next)
			# Not bare under the board's own two.
			if Hunts.notices(floors, GameState.progression.hunted).is_empty() and _board_firsts() == "":
				if when != "":
					out.append(Text.t("No notices on the bounty board now. The next goes up when %s.") % when)
				elif not next.is_empty():
					out.append(Text.t("No notices on the bounty board now."))
			elif when != "":
				out.append(Text.t("Another notice goes up when %s.") % when)
	return out


## The bounty board's own two, which are no hunts, first under the Bounties:
## the foe keeping the hero's gold and the week's legend, or "".
static func _board_firsts() -> String:
	var firsts: PackedStringArray = []
	var held := GameState.spoils.grudge()
	if not held.is_empty():
		firsts.append(Text.t("%s, who has your gold") % held["name"])
	var legend := GameState.spoils.legend()
	if not legend.is_empty():
		firsts.append(Text.t("%s, this week's legend") % legend["name"])
	return "" if firsts.is_empty() else Text.t("On the bounty board: %s.") % Text.listed(firsts)


## One thread's row: its name, how far along it is (a tally of pen strokes,
## or "ready"), and what it pays. A letter wears its envelope, a bounty its
## skull.
func _thread_row(index: int, x: float, mid: float) -> float:
	var row := rows[index]
	var marks := journal.list.marks
	var listed := journal.listed
	var count: float = x + marks["count"][0]
	var px: int = journal.sizes([18])[0]
	var progress: String = row["progress"]
	var bare: bool = progress == "" and not row["ready"] and int(row["bounty"]) == 0 and not row["letter"]
	var name: Array = marks["name"]
	# The ring round it stops short of the tally.
	# A letter has no tally: its envelope leaves a long name more room.
	var aside: float = 13.0 if row["letter"] and progress == "" and not row["ready"] and not journal.large else 0.0
	var wide := journal.list.write_name(row["title"], x + name[0], mid, marks["window"][2] - 16.0 if bare else name[2] - (8.0 if journal.large else 0.0) + maxf(0.0, aside - 4.0))
	var end := count + aside
	if row["ready"]:
		journal.art.stamp(listed, "shared/tick", [count, mid + 1])
		var said := Text.t("READY").to_lower()
		BookSheet.say(listed, said, Vector2(count + 11, mid), px, UiStyle.GAIN, true)
		end += 11 + Book.wide(said, px, true) / Book.PX
	elif progress != "":
		var have := int(progress.get_slice("/", 0))
		var need := int(progress.get_slice("/", 1))
		var at: float = x + marks["tally"][0]
		if need <= marks["tally_most"]:
			for i in need:
				journal.art.stamp(listed, "journal/tally_ink" if i < have else "journal/tally_pencil", [at + i * marks["tally_step"], mid], i)
			at += need * marks["tally_step"] + 3
		BookSheet.say(listed, progress, Vector2(at, mid), px, UiStyle.INK, true)
		end = at + Book.wide(progress, px, true) / Book.PX
	elif row["letter"]:
		journal.art.stamp(listed, "journal/post_letter", [end + 6, mid])
		end += 14
	elif int(row["bounty"]) > 0:
		journal.art.stamp(listed, "journal/bounty", [count + 6, mid])
		end += 12
	if marks["pay"] != null:
		var pays := _pays(row)
		var edge: float = x + marks["window"][2] - 3
		px = Book.fitting(pays, (edge - end - 3) * Book.PX, [18, 17, 16])
		if pays != "" and Book.wide(pays, px) <= (edge - end - 3) * Book.PX:
			BookSheet.say(listed, pays, Vector2(edge, mid), px, UiStyle.FADED, false, "right")
	return wide


## What a thread pays in money, for its row: its card says the rest.
static func _pays(row: Dictionary) -> String:
	if int(row["bounty"]) > 0:
		return Text.t("%d gold") % int(row["bounty"])
	if row["pay"] == "":
		return ""
	var quest := Quests.by_id(row["id"])
	var parts: PackedStringArray = []
	for part: Array in [["gold", Text.t("%d gold")], ["xp", Text.t("%d XP")]]:
		if int(quest.get("reward", {}).get(part[0], 0)) > 0 and not quest.has("choice"):
			parts.append(part[1] % int(quest["reward"][part[0]]))
	return ", ".join(parts)


# --- The chosen one's card -----------------------------------------------------

## The chosen thread's card: who asks, with their face when the words leave
## it room, what they ask and where, what it pays, and what E does.
func show_chosen() -> void:
	var about := journal.about
	var large := journal.large
	Layout.clear(about)
	var row := rows[journal.selected]
	var mark := journal.art.marked("card")
	journal.art.lay(about, String(mark.get("picture", "journal/card.png")).trim_suffix(".png"))
	# The step is the card's when it isn't the row's tally: said first.
	var step: String = row["line"] if row["progress"] == "" else ""
	var asked := String(row["detail"]).replace(" (%s)" % row["from"], "") if row["from"] != "" else String(row["detail"])
	var pay: String = row["pay"]
	var face: Texture2D = null
	if row["who"] != "" and mark["face"] != null:
		face = Faces.of(String(Npcs.by_id(row["who"], GameState.settlement.settlers).get("sprite", "")))
	var foot: float = mark["key"][1] - 0.5
	var bare: Dictionary = mark["without_face"]
	# Beside the face while its words keep to 18 px, else over the whole card,
	# else in a window that pages.
	var tries: Array = [[true, 18]] if face != null else []
	for px: int in ([UiStyle.BIG, 27, 24] if large else [20, 18, 17, 16]):
		tries.append([false, px])
	var layer := Control.new()
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	about.add_child(layer)
	var x := 0.0
	for attempt: Array in tries:
		Layout.clear(layer)
		var faced: bool = attempt[0]
		var px: int = attempt[1]
		var last: bool = attempt == tries[-1]
		x = mark["words"][0] if faced or large else bare["x"]
		var wide: float = mark["words"][2] if faced or large else bare["w"]
		var small := journal.sizes([18])[0] as int
		var y := BookSheet.write(layer, row["title"], [x, mark["title"][1], wide - (0 if faced else 6), 0], journal.sizes([24, 22, 20, 18]), UiStyle.INK, true, "left", 1)
		if row["from"] != "":
			y = BookSheet.write(layer, row["from"], [x, y, wide, 0], journal.sizes([18, 17, 16]), UiStyle.FADED, false, "left", 1)
		if step != "":
			y = BookSheet.write(layer, step, [x, y, wide, 0], [mini(px, 24)], UiStyle.INK, true, "left", 1)
		# Two a line, those found lit.
		var names: Array = row.get("names", [])
		for i in names.size():
			var lit: bool = names[i][1]
			var below := BookSheet.write(layer, names[i][0], [x + i % 2 * wide / 2.0, y, wide / 2.0 - 2, 0], journal.sizes([18, 17, 16]), UiStyle.LAMP if lit else UiStyle.FADED, lit, "left", 1)
			y = below if i % 2 == 1 or i == names.size() - 1 else y
		var said := BookSheet.wrapped(asked, wide * Book.PX, px)
		var after := y + BookSheet.leading(px) * said.size()
		# What it pays under the words, or on E's line where that has room.
		var under := pay != "" and after + BookSheet.leading(small) <= foot + 0.5
		var free := _act_line(layer, x, mark) + 4.0
		var beside: float = bare["pays_right"][0] - free
		if after > foot + 0.5 or (pay != "" and not under and Book.wide(pay, small - 2) > beside * Book.PX):
			if not last:
				continue
		# Words that fit stand broken as counted, so no line more stands on the
		# pay; only words that run past the card break beside a bar.
		var runs_over := after > foot + 0.5
		var words := asked if runs_over else "\n".join(said)
		detail = BookSheet.say(layer, words, Vector2(x, y + BookSheet.leading(px) / 2.0), px, UiStyle.INK, false, "left", BookSheet.leading(px))
		var top := detail.position.y
		layer.remove_child(detail)
		var reader := Layout.reader(detail, wide * Book.PX)
		journal.reader = reader
		if not runs_over:
			reader.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
			detail.autowrap_mode = TextServer.AUTOWRAP_OFF
		layer.add_child(reader)
		reader.position = Vector2(x * Book.PX, top)
		var room := maxi(1, Book.lines_in(detail, foot * Book.PX - top + 3.0))
		Layout.read(reader, words, room, 1)
		if not reader.get_v_scroll_bar().changed.is_connected(journal.set_footer):
			reader.get_v_scroll_bar().changed.connect(journal.set_footer)
		if pay != "":
			var paid: float = after if under else mark["act"][1] + 1.0
			if under:
				BookSheet.write(layer, pay, [x, paid, wide, 0], [small, small - 1, small - 2], UiStyle.FADED)
			else:
				BookSheet.write(layer, pay, [free, paid, beside, 0], [small, small - 1, small - 2], UiStyle.FADED, false, "right")
		if faced:
			journal.art.stamp(layer, "shared/frame", mark["face"])
			layer.add_child(Book.drawn(face, Vector2(mark["face"][0], mark["face"][1])))
		break


## What E does with the thread chosen, its key beside it; on the one
## followed, that it is. Returns where the line ends.
func _act_line(layer: Control, x: float, mark: Dictionary) -> float:
	var row := rows[journal.selected]
	if not row["follows"]:
		return x
	var px: int = journal.sizes([20])[0]
	var y: float = mark["key"][1] + mark["key"][3] / 2.0
	if not can_follow():
		journal.art.stamp(layer, "shared/bow", [x + 6, y])
		return x + 15.0 + BookSheet.say(layer, Text.t("FOLLOWING").to_lower(), Vector2(x + 15, y), px, UiStyle.LAMP, true).size.x / Book.PX
	var from := x
	if not Touch.enabled():
		var cap := UiStyle.keys("{key:interact}")
		layer.add_child(cap)
		cap.position = Vector2(x * Book.PX, y * Book.PX - cap.get_combined_minimum_size().y / 2.0).round()
		from += cap.get_combined_minimum_size().x / Book.PX + 3.0
	var said := BookSheet.say(layer, Text.t("follow it"), Vector2(from, y), px, UiStyle.LAMP, true)
	journal.press_on(layer, [x, y - 8, said.size.x / Book.PX + from - x + 4, 16], _follow_chosen)
	return from + said.size.x / Book.PX


func can_follow() -> bool:
	return journal.selected < rows.size() and rows[journal.selected]["follows"] and rows[journal.selected]["id"] != followed


func _follow_chosen() -> void:
	follow(journal.selected)


## Follows a row (E, the pad's A, a click): the slip, the thread and the HUD
## turn to it, and the save keeps it. A row that leads nowhere (market day,
## the house) is only chosen.
func follow(index: int) -> void:
	if index < 0 or index >= rows.size():
		return
	journal.selected = index
	if rows[index]["follows"] and Journal.follow(GameState.progression, rows[index]["id"]):
		GameState.mark_dirty()
		followed = Journal.followed(GameState.progression, GameState.settlement, GameState.pack.items, CrownDay.lead(GameState))
		journal.map.fill_slip()
		tell_hud()
		Sound.play("ui_open")
	journal.choose(index, false)


## The HUD looks again now - the Next line, the arrow, the map's
## goal - rather than at its next half-second. A test's stand-in has none.
func tell_hud() -> void:
	var world := journal.get_parent() as World
	if world != null and world.hud != null:
		world.hud.next.look_again()

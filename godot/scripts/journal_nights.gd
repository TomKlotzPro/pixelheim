class_name JournalNights
extends JournalPage
## areas: quest story
## The journal's last night, over the Letters' page once the story is over: each way it
## can be told (Finale.WAYS), the lived one first, then as Maren asks them (Retell). A
## stamp a way, and the chosen one's picture (tools/plates/told.py) with the line under
## it; one nobody has told is in pencil, and says where it is asked for.


func there() -> bool:
	return Homecoming.chosen(GameState.progression) != ""


func fill() -> void:
	var lived := Finale.way(GameState.progression)
	for way: String in [lived] + Retell.ASKED.filter(func(way: String) -> bool: return way != lived):
		journal.pages.append({"way": way})
	var mark: Dictionary = journal.art.marks["nights"]
	var words: Dictionary = Retell.doc()["page"]
	var told := Retell.ASKED.filter(func(way: String) -> bool: return Retell.has(way, GameState.progression)).size()
	journal.count_line(Text.t("%d of %d told") % [told, count()], journal.art.marks["postmarks"]["count"])
	journal.heading(journal.listed, words["title"], Vector2(mark["heading"][0], mark["heading"][1]))
	for i in count():
		var way: String = journal.pages[i]["way"]
		var at := _row(i)
		stamp(journal, way, [at.x + mark["stamp"][0], at.y + mark["stamp"][1]])
		var name: Array = mark["name"]
		var under := BookSheet.write(journal.listed, Retell.of(way)["name"], [at.x + name[0], at.y + name[1], name[2], 0], journal.sizes([22, 20, 19, 18]), UiStyle.INK, true, "left", 2 if journal.large else 1)
		var said: String = words["lived" if way == lived else ("told" if Retell.has(way, GameState.progression) else "untold")]
		BookSheet.write(journal.listed, said, [at.x + name[0], under + 2.0, name[2], 0], journal.sizes([18, 17, 16]), UiStyle.FADED, false, "left", 2)
		journal.press_on(journal.listed, [at.x, at.y, JournalScreen.LEFT_ENDS - at.x, mark["row"]], journal.choose.bind(i))
	journal.next_over()
	show_chosen()


func show_chosen() -> void:
	Layout.clear(journal.lit)
	Layout.clear(journal.about)
	var mark: Dictionary = journal.art.marks["nights"]
	var at := _row(journal.selected)
	journal.art.stretch(journal.lit, "journal/person_lit", at, JournalScreen.LEFT_ENDS - at.x + 3.0, mark["row"] - 4.0)
	var way: String = journal.pages[journal.selected]["way"]
	journal.about.add_child(Book.drawn(_shown(way, _picture(way)), Vector2(mark["picture"][0], mark["picture"][1])))
	var said: String = Retell.of(way)["picture"] if Retell.has(way, GameState.progression) else Retell.doc()["page"]["where"]
	BookSheet.write(journal.about, said, mark["under"], journal.sizes([22, 20, 19, 18]), UiStyle.INK, false, "center", 3)


## A stamp of `way`, cut from its picture, its corner on `at`.
static func stamp(journal: JournalScreen, way: String, at: Array) -> void:
	var cut: Array = journal.art.marks["nights"]["cut"][way]
	journal.art.stamp(journal.listed, "journal/face_town", at)
	journal.listed.add_child(Book.drawn(_shown(way, Ink.part(_picture(way), Rect2(cut[0], cut[1], 32, 32))), Vector2(at[0], at[1])))


static func _picture(way: String) -> Texture2D:
	return Book.texture("told/" + way)


## `art` of `way` in colour, or in pencil while nobody has told it.
static func _shown(way: String, art: Texture2D) -> Texture2D:
	return art if Retell.has(way, GameState.progression) else SkillsScreen.pencilled(art, "far")


func _row(i: int) -> Vector2:
	var mark: Dictionary = journal.art.marks["nights"]
	return Vector2(mark["first"][0], mark["first"][1] + i * mark["row"])

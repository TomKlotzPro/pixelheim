class_name JournalScreen
extends BookPage
## areas: quest
## The journal, nine pages of the courier's book, a ribbon each. The ribbons,
## the keys, the choice and the page's layers are here; each page fills them:
## - Quests: the hero's map of the story and what to do next (JournalMap), the
##   open threads and the chosen one's card (JournalQuests);
## - People: who could use the hero today (JournalPeople);
## - Letters: Maren's five (JournalLetters);
## - Post: the box on the square and the pieces carried and delivered
##   (JournalPost);
## - Postmarks: a page a place, stamped (JournalPostmarks);
## - Ladder: what Pixelheim calls the hero, name by name, and the thanks that carry
##   them up (JournalLadder); over the page, once they wear the crown, their reign:
##   what came of it, a stamp a line (JournalReign);
## - Finds: what there is only one of, drawn once found (JournalFinds);
## - Feats: every long goal, done or how far along, its medal (here).
## A list down a page, the threads' or the post's, is JournalList. The words
## are the size the drawn pages leave them (assets/ui/book/journal.json,
## letters.json); Large reading text has marks of its own.

const TABS := ["quests", "people", "letters", "post", "book", "ladder", "reign", "finds", "feats"]
const TAB_NAMES := {"quests": "Quests", "people": "People", "letters": "Letters", "post": "Post", "book": "Postmarks", "ladder": "Ladder", "finds": "Finds", "feats": "Feats"}
## The pages the journal had before, as the harness's --tab still names them.
const OLD_TABS := {"main": "quests", "side": "quests", "bounties": "quests", "story": "letters", "pages": "letters", "deeds": "feats"}
const CREAM := Color("fff6df")
const TAB_INK := Color("5a4024")
## A medal still to win, on its page.
const TO_WIN := Color(0.75, 0.6, 0.42, 0.4)
## Where the left page's lines end, before the fold's shade, and where words
## begin on the right one after it, in the art's pixels.
const LEFT_ENDS := 203.0
const RIGHT_BEGINS := 234.0
const RIGHT_ENDS := 408.0

var tab := "quests"
var map := JournalMap.new(self)
var quests := JournalQuests.new(self)
var people := JournalPeople.new(self)
var letters := JournalLetters.new(self)
var post := JournalPost.new(self)
var postmarks := JournalPostmarks.new(self)
var ladder := JournalLadder.new(self)
var reign := JournalReign.new(self)
var finds := JournalFinds.new(self)
var list := JournalList.new(self)
## What the open page chooses among: threads, letters, pieces of post,
## places; and the one chosen.
var selected := 0
var tabs_row: Control
## The page's layers, back to front: what never changes on it, the slip, the
## mark of the chosen row, the list, the chosen one's card, the thread.
var content: Control
var slip: Control
var lit: Control
var listed: Control
var about: Control
var over: Control
## The window the chosen thread's words page in when they run long.
var reader: ScrollContainer
## The letters ({quest, delivered}), pieces of post ({entry, delivered}), lines
## of the reign or feats of the open page.
var pages: Array[Dictionary] = []
## The leaf open of a letter, of the reign or of the feats, with Large reading
## text.
var leaf := 0
## The art of the journal's pages, and of the tin of letters.
var art: BookSheet
var tin: BookSheet
## Large reading text, as it was when the journal opened.
var large := false


func _open() -> void:
	closing_actions = [&"journal"]
	art = BookSheet.of("journal")
	tin = BookSheet.of("letters")
	large = GameState.settings.large_text
	open_book("Journal", art.marks["title"])
	content = sheet("content")
	slip = sheet("slip")
	lit = sheet("lit")
	listed = sheet("listed")
	about = sheet("about")
	tabs_row = sheet("tabs")
	book.add_child(Book.piece("fold"))
	over = sheet("over")
	tab = OLD_TABS.get(tab, tab)
	if not has(tab):
		tab = TABS[0]
	_show()


func _command(event: InputEvent) -> Callable:
	if is_instance_valid(reader):
		var page := Layout.paging(reader, event)
		if page.is_valid():
			return page
	if event.is_action_pressed("move_left") or event.is_action_pressed("move_right"):
		var side := -1 if event.is_action_pressed("move_left") else 1
		# The postmarks lie in rows: across one first, then the next tab.
		var beside := postmarks.place_beside(side) if tab == "book" else -1
		return choose.bind(beside) if beside >= 0 else _switch.bind(side)
	# A held key runs down a list, and stops at its end.
	var held := event.is_echo()
	var by := -1 if event.is_action_pressed("move_up", true) else (1 if event.is_action_pressed("move_down", true) else 0)
	if by != 0:
		match tab:
			"quests", "post":
				if count() > 1:
					return choose.bind(clampi(selected + by, 0, count() - 1) if held or tab == "post" else wrapi(selected + by, 0, count()))
			"letters", "people":
				if count() > 1:
					return choose.bind(clampi(selected + by, 0, count() - 1))
			"ladder":
				return choose.bind(clampi(selected - by, 0, count() - 1))
			"book":
				if count() > 1:
					return choose.bind(postmarks.place_by(by))
			"feats", "finds", "reign":
				if leaves() > 1:
					return turn.bind(by)
	if event.is_action_pressed("interact"):
		if tab == "quests" and quests.can_follow():
			return quests.follow.bind(selected)
		if tab == "people" and people.can_follow():
			return people.follow
		if tab == "letters" and leaves() > 1:
			return turn.bind(1)
		if tab == "ladder" and has("reign") or tab == "reign":
			return switch_to.bind("ladder" if tab == "reign" else "reign")
		if tab == "post" and not Postcards.kept().is_empty():
			return post.show_cards
	return Callable()


## How many the open page chooses among.
func count() -> int:
	match tab:
		"quests":
			return quests.rows.size()
		"book":
			return postmarks.places.size()
	return pages.size()


func _switch(by: int) -> void:
	var shown := _tabs()
	switch_to(shown[wrapi(shown.find(_ribbon()) + by, 0, shown.size())])


## Whether this hero has a page: the people's and the ladder once the Night of Ash is
## over, the Post's and the courier's book's once it's open, the reign's once crowned.
func has(id: String) -> bool:
	match id:
		"people", "ladder":
			return GameState.progression.prologue == Prologue.DONE
		"post", "book":
			return GameState.posting.is_open()
		"reign":
			return GameState.has_seen(Crowning.CROWNED)
	return true


## The pages with a ribbon of their own: all but the reign, which is over the ladder's.
func _tabs() -> Array:
	return TABS.filter(func(id: String) -> bool: return TAB_NAMES.has(id) and has(id))


## The open page's ribbon.
func _ribbon() -> String:
	return "ladder" if tab == "reign" else tab


func switch_to(id: String) -> void:
	tab = id
	_show()
	Sound.play("ui_page")


## The ribbons, the page shown and its keys.
func _show() -> void:
	for layer: Control in [content, slip, lit, listed, about, over]:
		Layout.clear(layer)
	quests.rows.clear()
	pages.clear()
	postmarks.places.clear()
	list.lines.clear()
	list.standing.clear()
	map.now_step = null
	map.now_place = null
	map.now_count = null
	quests.detail = null
	reader = null
	selected = 0
	list.first = 0
	leaf = 0
	_ribbons()
	match tab:
		"quests":
			quests.fill()
		"people":
			people.fill()
		"letters":
			letters.fill()
		"post":
			post.fill()
		"book":
			postmarks.fill()
		"ladder":
			ladder.fill()
		"reign":
			reign.fill()
		"finds":
			finds.fill()
		"feats":
			_feats()
	set_footer()


## The ribbons, the open one's red: as wide as their words, up to the
## page's right edge.
func _ribbons() -> void:
	Layout.clear(tabs_row)
	var mark := art.marked("tabs")
	var shown := _tabs()
	var x: float = mark["right"] + mark["gap"]
	# As big as leaves them all on the right page.
	var room_of := func(id: String, size: int, pad: float) -> float: return roundf(Book.wide(Text.t(TAB_NAMES[id]), size, id == _ribbon()) / Book.PX + 2.0 * pad)
	var rooms := func(size: int) -> float: return shown.reduce(func(sum: float, id: String) -> float: return sum + room_of.call(id, size, mark["pad"]) + mark["gap"], 0.0)
	var room_sizes := range(int(mark["size"]), 15, -1)
	var fits := room_sizes.find_custom(func(size: int) -> bool: return rooms.call(size) <= x - 214.0)
	var px: int = room_sizes[fits]
	# Where the smallest still runs over the fold, each ribbon's ends give their share.
	var pad: float = mark["pad"] - maxf(0.0, ceilf((rooms.call(px) - (x - 214.0)) / shown.size()) / 2.0)
	for back in range(shown.size() - 1, -1, -1):
		var id: String = shown[back]
		var open := id == _ribbon()
		var called := Text.t(TAB_NAMES[id])
		var room: float = room_of.call(id, px, pad)
		x -= room + mark["gap"]
		var chip := Control.new()
		chip.name = id
		chip.position = Vector2(x, 0) * Book.PX
		chip.size = Vector2(room, mark["touch"] + 1) * Book.PX
		chip.set_meta("chosen", open)  # what play.py's `focus` reads (PlayBridge.chosen)
		tabs_row.add_child(chip)
		tabs_row.move_child(chip, 0)
		art.stretch(chip, "shared/ribbon_tab_open" if open else "shared/ribbon_tab", Vector2(0, mark["top"]), room + 4)
		BookSheet.say(chip, called, Vector2(room / 2.0, mark["middle_open" if open else "middle"]), px, CREAM if open else TAB_INK, open, "center")
		UiStyle.clicks(chip, switch_to.bind(id))


## Only the keys that do something now: no choosing among one row or none, no
## E on the thread already followed (the only quest's), no turning a single
## leaf.
func set_footer() -> void:
	var line := "{key:move_left}/{key:move_right}  tabs      {key:journal} / Esc  close"
	match tab:
		"quests", "people":
			if quests.can_follow() if tab == "quests" else people.can_follow():
				line = "{key:interact}  follow      " + line
			if count() > 1:
				line = "{key:move_up}/{key:move_down}  choose      " + line
		"ladder":
			if has("reign"):
				line = "{key:interact}  your reign      " + line
			line = "{key:move_up}/{key:move_down}  choose      " + line
		"feats", "finds", "reign":
			if tab == "reign":
				line = "{key:interact}  the ladder      " + line
			if leaves() > 1:
				line = "{key:move_up}/{key:move_down}  turn      " + line
		_:
			if tab == "letters" and leaves() > 1:
				line = "{key:interact}  turn      " + line
			if tab == "post" and not Postcards.kept().is_empty():
				line = "{key:interact}  your postcards      " + line
			if count() > 1:
				line = "{key:move_up}/{key:move_down}  choose      " + line
	# The chosen one's words page when they run long.
	if is_instance_valid(reader):
		line = Layout.footer_for(reader, line)
	say_keys(line)


func _hands_changed() -> void:
	set_footer()
	if tab == "quests" and not quests.rows.is_empty():
		quests.show_card()


## What's chosen: its mark, its card, its keys; by the keys the list brings
## it into view.
func choose(index: int, reveal := true) -> void:
	if index < 0 or index >= count():
		return
	var leaf_was := leaf
	selected = index
	leaf = 0
	match tab:
		"quests", "post":
			if reveal:
				list.reveal()
			list.mark_chosen()
			if tab == "quests":
				quests.show_card()
			else:
				post.show_piece()
		"people":
			if people.leaf() != leaf_was:
				people.show_leaf()
			else:
				people.show_chosen()
		"ladder":
			ladder.show_chosen()
		"letters":
			letters.show_tin()
			letters.show_letter()
		"book":
			postmarks.show_place()
	set_footer()


## How many leaves the open page has: a letter delivered has two with Large
## reading text, the feats as many as they fill.
func leaves() -> int:
	match tab:
		"letters":
			return 2 if large and selected < pages.size() and pages[selected]["delivered"] else 1
		"people":
			return people.leaves.size()
		"reign":
			return ceili(float(pages.size()) / reign.room())
		"feats", "finds":
			return ceili(float(pages.size()) / (2 * _feat_rows()))
	return 1


func turn(by: int) -> void:
	if tab == "people":
		Sound.play("ui_page")
		choose(people.first_of(by))
		return
	leaf = wrapi(leaf + by, 0, leaves()) if tab == "letters" else clampi(leaf + by, 0, leaves() - 1)
	Sound.play("ui_page")
	if tab == "letters":
		letters.show_letter()
	elif tab == "reign":
		reign.show_leaf()
	elif tab == "finds":
		finds.show_leaf()
	else:
		_medals()
	set_footer()


# --- What its pages share ------------------------------------------------------

## A room on the page to press, in the art's pixels.
func press_on(layer: Control, box: Array, does: Callable) -> Control:
	var room := Control.new()
	room.position = Book.box(box).position
	room.size = Book.box(box).size
	layer.add_child(room)
	UiStyle.clicks(room, does)
	return room


## A heading in the red ink, its rule to where the page's words end.
func heading(on: Control, said: String, at: Vector2) -> void:
	var px: int = sizes([18])[0]
	BookSheet.say(on, said, at, px, UiStyle.LAMP, true)
	var from := at.x + 4.0 + Book.wide(said, px, true) / Book.PX
	art.stretch(on, "shared/heading_rule", Vector2(from, roundf(at.y) + 1), ends_at(at.x) - from)


## Where the words of the page `x` is on end.
static func ends_at(x: float) -> float:
	return LEFT_ENDS if x < LEFT_ENDS else RIGHT_ENDS


## What lies over the page, said at its foot beside a chevron, and pressed there: on
## the right one for the next (`by` 1), on the left for what came before (-1).
func over_page(said: String, by: int, does: Callable) -> void:
	var at: Array = art.marks["people"]["over" if by > 0 else "back"]
	var px: int = sizes([18])[0]
	art.stamp(listed, "journal/over_leaf" if by > 0 else "journal/back_leaf", at)
	BookSheet.say(listed, said, Vector2(at[0] - 7.0 * by, at[1]), px, UiStyle.FADED, false, "right" if by > 0 else "left")
	var wide := Book.wide(said, px) / Book.PX + 10.0
	press_on(listed, [at[0] - wide if by > 0 else at[0], at[1] - 6.0, wide, 12], does)


## Somebody's face on a stamp of `place` (Pixelheim's unless said), its corner on `at`.
func face_on(on: Control, npc_id: String, at: Array, place := "town") -> void:
	art.stamp(on, "journal/face_" + place, at)
	var sprite := String(Npcs.by_id(npc_id, GameState.settlement.settlers).get("sprite", ""))
	var face := Faces.of(sprite)
	if face != null:
		var room: Array = art.marks["people"]["face"]
		# Lower down for a tall hat, which hid its wearer's eyes.
		on.add_child(Book.drawn(Ink.part(face, Rect2(room[0], art.marks["people"]["hats"].get(sprite, room[1]), room[2], room[3])), Vector2(at[0], at[1])))


## A page of rows' marks, with Large reading text its own.
func ruled(page: String) -> Dictionary:
	var mark: Dictionary = art.marks[page]
	return mark.merged(mark["large"], true) if large else mark


## The sizes a line may take: the drawn page's own, a third bigger with
## Large reading text.
func sizes(drawn: Array) -> Array:
	return drawn.map(func(px: int) -> int: return roundi(px * 1.35)) if large else drawn


## How many of them, at the left page's head beside its title: on one line, or
## two where a language says it at length, and never over the fold.
func count_line(said: String, mark: Array) -> void:
	var room := [mark[0], mark[1], LEFT_ENDS - mark[0], mark[3]]
	var line_sizes := [24, 22, 20, 18, 17, 16] if large else [18, 17, 16]
	if Book.wide(said, line_sizes[-1]) > room[2] * Book.PX:
		room[1] -= 3.0
	BookSheet.write(content, said, room, line_sizes, UiStyle.FADED, false, "right")


## A face in its frame, its corner on `mark`; nothing for one nobody drew.
func portrait(sprite: String, mark: Array, frame := "shared/frame") -> void:
	var face := Faces.of(sprite)
	if face == null:
		return
	tin.stamp(about, frame, mark)
	about.add_child(Book.drawn(face, Vector2(mark[0], mark[1])))


# --- The feats -----------------------------------------------------------------

## Feats (Deeds in the code): every long goal, done or how far along, and
## its medal; two columns, a leaf turned with W/S once they fill more.
func _feats() -> void:
	for deed: Dictionary in Deeds.all():
		pages.append(deed)
	_medals()


func _feat_rows() -> int:
	return int(ruled("feats")["rows"])


func _medals() -> void:
	Layout.clear(listed)
	var state := GameState
	var mark := ruled("feats")
	var in_column := _feat_rows()
	for spot in mini(2 * in_column, pages.size() - leaf * 2 * in_column):
		var deed := pages[leaf * 2 * in_column + spot]
		var corner: Array = mark["columns"][spot / in_column]
		var x: float = corner[0]
		var y: float = corner[1] + (spot % in_column) * mark["size"][1]
		var done: bool = deed["id"] in state.progression.deeds
		var medal := Book.drawn(ItemIcons.large(deed["itemId"]), Vector2(x + mark["medal"][0], y + mark["medal"][1]))
		medal.modulate = Color.WHITE if done else TO_WIN
		listed.add_child(medal)
		var counted := Deeds.count(deed, state.hero, state.pack, state.progression, state.settlement, state.post)
		var name: Array = mark["name"]
		var counts: Array = mark["count"]
		BookSheet.write(listed, Text.t(deed["name"]), [x + name[0], y + name[1], name[2], name[3]], sizes([20, 19, 18, 17, 16]), UiStyle.LAMP if done else UiStyle.INK, true)
		var ends := LEFT_ENDS if spot < in_column else RIGHT_ENDS
		BookSheet.write(listed, Text.t("Done") if done else "%d/%d" % [counted[0], counted[1]], [ends - counts[2], y + counts[1], counts[2], counts[3]], sizes([18, 17, 16]) if not large else [24, 22, 20, 18], UiStyle.GAIN if done else UiStyle.FADED, done, "right")
		var wide: float = ends - x - mark["line"][0]
		var next := BookSheet.write(listed, Deeds.line(deed, state.progression), [x + mark["line"][0], y + (12.0 if large else 10.5), wide, 0], sizes([18, 17, 16]), UiStyle.INK, false, "left", 2, 0.0 if large else 6.8)
		BookSheet.write(listed, Text.t("Brings home: %s") % Catalog.item_name(deed["itemId"]), [x + mark["line"][0], next, wide, 0], sizes([18, 17, 16]), UiStyle.FADED, false, "left", 1, 0.0 if large else 6.8)

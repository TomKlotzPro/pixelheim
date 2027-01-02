class_name JournalScreen
extends BookPage
## areas: quest
## The journal, pages of the courier's book, a ribbon each. The ribbons, the keys,
## the choice and the layers are here; each page is a JournalPage and fills them:
## - Quests: the hero's map of the story and what to do next (JournalMap), the
##   open threads and the chosen one's card (JournalQuests);
## - People: who could use the hero today (JournalPeople);
## - Letters: Maren's five (JournalLetters); over the page, once the story is over, its
##   last night and every way it was told (JournalNights);
## - Post: the box on the square and the pieces carried and delivered
##   (JournalPost);
## - Postmarks: a page a place, stamped (JournalPostmarks);
## - Ladder: what Pixelheim calls the hero, name by name, and the thanks that carry
##   them up (JournalLadder); over the page, from the first pebble on, the jar on Sela's
##   counter and what each in it says of them (JournalJar), and once they wear the
##   crown, their reign: what came of it, a stamp a line (JournalReign);
## - Finds: what there is only one of, drawn once found (JournalFinds);
## - Feats: every long goal, done or how far along, its medal (JournalFeats).
## A list down a page, the threads' or the post's, is JournalList. The words
## are the size the drawn pages leave them (assets/ui/book/journal.json,
## letters.json); Large reading text has marks of its own.

const TABS := ["quests", "people", "letters", "nights", "post", "book", "ladder", "jar", "reign", "finds", "feats"]
const TAB_NAMES := {"quests": "Quests", "people": "People", "letters": "Letters", "post": "Post", "book": "Postmarks", "ladder": "Ladder", "finds": "Finds", "feats": "Feats"}
## The pages with no ribbon of their own (the row is full: French has no room for a
## ninth), and the one whose ribbon they are under. E turns from each to the next.
const OVER := {"nights": "letters", "jar": "ladder", "reign": "ladder"}
## What E says on the way to them, and back.
const TURNS_TO := {"letters": "{key:interact}  Maren's letters", "nights": "{key:interact}  the dragon's night", "ladder": "{key:interact}  the ladder", "jar": "{key:interact}  what they say of you", "reign": "{key:interact}  your reign"}
## The pages the journal had before, as the harness's --tab still names them.
const OLD_TABS := {"main": "quests", "side": "quests", "bounties": "quests", "story": "letters", "pages": "letters", "deeds": "feats"}
const CREAM := Color("fff6df")
const TAB_INK := Color("5a4024")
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
## Every page, by its id.
var made: Dictionary[String, JournalPage] = {
	"quests": quests, "people": people, "letters": letters, "nights": JournalNights.new(self), "post": post, "book": postmarks, "ladder": ladder,
	"jar": JournalJar.new(self), "reign": JournalReign.new(self), "finds": JournalFinds.new(self), "feats": JournalFeats.new(self),
}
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
	var by := -1 if event.is_action_pressed("move_up", true) else (1 if event.is_action_pressed("move_down", true) else 0)
	if by != 0:
		var to := made[tab].goes_to(by, event.is_echo())
		if to < 0:
			return turn.bind(by) if leaves() > 1 else Callable()
		return choose.bind(to) if count() > 1 else Callable()
	var use := _use() if event.is_action_pressed("interact") else []
	return use[1] if not use.is_empty() else Callable()


## How many the open page chooses among.
func count() -> int:
	return made[tab].count()


func _switch(by: int) -> void:
	var shown := _tabs()
	switch_to(shown[wrapi(shown.find(_ribbon()) + by, 0, shown.size())])


## Whether this hero has a page.
func has(id: String) -> bool:
	return made[id].there()


## The pages with a ribbon.
func _tabs() -> Array:
	return TABS.filter(func(id: String) -> bool: return not OVER.has(id) and has(id))


## The open page's ribbon.
func _ribbon() -> String:
	return OVER.get(tab, tab)


## The page after the open one under the same ribbon, and round; itself where it is alone.
func _next() -> String:
	var under := TABS.filter(func(id: String) -> bool: return OVER.get(id, id) == _ribbon() and has(id))
	return under[(under.find(tab) + 1) % under.size()]


## What E does on the open page: the page's own (JournalPage.use), else on to the next.
func _use() -> Array:
	var use := made[tab].use()
	return use if not use.is_empty() or _next() == tab else [TURNS_TO[_next()], switch_to.bind(_next())]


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
	made[tab].fill()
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
	var use := _use()
	if not use.is_empty():
		line = use[0] + "      " + line
	if made[tab].goes_to(1, false) < 0:
		if leaves() > 1:
			line = "{key:move_up}/{key:move_down}  turn      " + line
	elif count() > 1:
		line = "{key:move_up}/{key:move_down}  choose      " + line
	# The chosen one's words page when they run long.
	if is_instance_valid(reader):
		line = Layout.footer_for(reader, line)
	say_keys(line)


func _hands_changed() -> void:
	set_footer()
	if tab == "quests" and not quests.rows.is_empty():
		quests.show_chosen()


## What's chosen: its mark, its card, its keys; by the keys the list brings
## it into view.
func choose(index: int, reveal := true) -> void:
	if index < 0 or index >= count():
		return
	selected = index
	leaf = 0
	if not list.lines.is_empty():
		if reveal:
			list.reveal()
		list.mark_chosen()
	made[tab].show_chosen()
	set_footer()


func leaves() -> int:
	return made[tab].leaves()


func turn(by: int) -> void:
	Sound.play("ui_page")
	made[tab].turn(by)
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


## The next page under the same ribbon, said at the foot of this one.
func next_over() -> void:
	if _next() == tab:
		return
	var jar := _next() == "jar"
	var at := over_page(Text.t("%s, over the page") % Text.t(TURNS_TO[_next()].get_slice("  ", 1)), 1, switch_to.bind(_next()), jar)
	if jar:
		# Before the words, the stone: nobody looked for a whole jar under a faint line.
		JournalJar.sides_stone(listed, [at.x - JournalJar.STONE_BEFORE, at.y - 4.0])


## What lies over the page, said at its foot beside a chevron, and pressed there: on
## the right one for the next (`by` 1), on the left for what came before (-1). `loud`,
## in full ink. Where its words begin.
func over_page(said: String, by: int, does: Callable, loud := false) -> Vector2:
	var at: Array = art.marks["people"]["over" if by > 0 else "back"]
	var px: int = sizes([18])[0]
	art.stamp(listed, "journal/over_leaf" if by > 0 else "journal/back_leaf", at)
	BookSheet.say(listed, said, Vector2(at[0] - 7.0 * by, at[1]), px, UiStyle.INK if loud else UiStyle.FADED, loud, "right" if by > 0 else "left")
	var wide := Book.wide(said, px, loud) / Book.PX + 10.0
	press_on(listed, [at[0] - wide if by > 0 else at[0], at[1] - 6.0, wide, 12], does)
	return Vector2(at[0] + 3.0 - wide, at[1])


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
	BookSheet.write(content, said, room, line_sizes, UiStyle.FADED, false, "right", said.count("\n") + 1)


## A face in its frame, its corner on `mark`; nothing for one nobody drew.
func portrait(sprite: String, mark: Array, frame := "shared/frame") -> void:
	var face := Faces.of(sprite)
	if face == null:
		return
	tin.stamp(about, frame, mark)
	about.add_child(Book.drawn(face, Vector2(mark[0], mark[1])))

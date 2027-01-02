class_name JournalLadder
extends JournalPage
## areas: quest town story
## The journal's Ladder: what Pixelheim calls the hero, one name above the other
## (Standing.names), in ink as far as they have climbed and in pencil from there up.
## On each rung hang its thing and, in little pictures, what it lets them do. Beside
## it, the chosen one's page: what it asks, said plainly, and what it gives; and under
## that the thanks that carry them up, with the last few who said it. Once they wear
## the crown, what came of it is over the page (JournalReign).


## Once the Night of Ash is over.
func there() -> bool:
	return GameState.progression.prologue == Prologue.DONE


## Up is a rung higher.
func goes_to(by: int, held: bool) -> int:
	return super(-by, held)


func fill() -> void:
	var now := Standing.rank(GameState.progression, GameState.settlement)
	for name in Standing.names(GameState):
		journal.pages.append({"name": name.left(1).to_upper() + name.substr(1)})
	journal.selected = mini(now + 1, journal.pages.size() - 1)
	journal.count_line(Text.t("What Pixelheim calls you"), journal.art.marks["postmarks"]["count"])
	_climbed(now)
	for step in journal.pages.size():
		_rung(step, step <= now)
	_thanks()
	journal.next_over()
	show_chosen()


## Where the rung of a name lies across the page.
func _rung_at(step: int) -> float:
	var mark := journal.ruled("ladder")
	return mark["rung"][1] - step * mark["row"]


## The ladder: in pencil, then in ink up to the hero's rung, and the courier on it.
func _climbed(now: int) -> void:
	journal.art.lay(journal.content, "journal/ladder_pencil")
	var inked := Control.new()
	inked.clip_contents = true
	inked.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inked.position.y = (_rung_at(now) - 4.0) * Book.PX
	inked.size = Touch.DESIGN - inked.position
	journal.content.add_child(inked)
	journal.art.lay(inked, "journal/ladder").position.y -= inked.position.y
	journal.content.add_child(Book.stamp("courier", [journal.art.marks["ladder"]["rung"][0], _rung_at(now) - 1.0]))


func _rung(step: int, reached: bool) -> void:
	var mark := journal.ruled("ladder")
	var y := _rung_at(step)
	var drawn := "" if reached else "_pencil"
	var ink := UiStyle.INK if reached else UiStyle.FADED
	journal.art.stamp(journal.listed, "journal/hung" + drawn, [mark["hung"][0], y + mark["hung"][1]], step)
	var x: float = mark["name"][0]
	var room := (JournalScreen.LEFT_ENDS - x) * Book.PX
	var called: String = journal.pages[step]["name"]
	BookSheet.say(journal.listed, called, Vector2(x, y + mark["name"][1]), _name_px(called), ink, true)
	var lets := _lets(step)
	var words: Array = lets.map(func(power: Dictionary) -> String: return power["word"])
	# A picture and its word each, closer together where a language says them at length.
	var rooms := func(px: int) -> float: return words.reduce(func(sum: float, word: String) -> float: return sum + Book.wide(word, px) + 15.0 * Book.PX, 0.0)
	var gaps := maxf(1.0, lets.size() - 1.0) * Book.PX
	var fits := journal.sizes([16]) + [20, 19, 18, 17, 16]
	var fit := fits.find_custom(func(size: int) -> bool: return rooms.call(size) + 6.0 * gaps <= room)
	var px: int = fits[fit]
	var gap := clampf((room - rooms.call(px)) / gaps, 2.0, 6.0)
	if step == 0:
		_passing_through(x, y + mark["may"] - 1.0)
	for power: Dictionary in lets:
		journal.art.stamp(journal.listed, "journal/may" + drawn, [x + 6.0, y + mark["may"]], Standing.powers().find(power))
		BookSheet.say(journal.listed, power["word"], Vector2(x + 15.0, y + mark["may"]), px, ink)
		x += 15.0 + gap + Book.wide(power["word"], px) / Book.PX
	var press := journal.press_on(journal.listed, [mark["hung"][0] - 10.0, y - 17.0, JournalScreen.LEFT_ENDS - mark["hung"][0] + 10.0, mark["row"]], journal.choose.bind(step))
	press.mouse_entered.connect(func() -> void:
		if not Touch.enabled() and journal.selected != step:
			journal.choose(step))


## The size a name is written in on its rung.
func _name_px(called: String) -> int:
	return Book.fitting(called, (JournalScreen.LEFT_ENDS - journal.ruled("ladder")["name"][0]) * Book.PX, journal.sizes([20, 19, 18, 17, 16]), true)


## What the ledger said of the courier, and, from the first name on, the mayor's pen
## through it.
func _passing_through(x: float, y: float) -> void:
	var said := Text.t("passing through, says the ledger")
	var px: int = Book.fitting(said, (JournalScreen.LEFT_ENDS - x) * Book.PX, journal.sizes([16]) + [20, 18, 17, 16])
	BookSheet.say(journal.listed, said, Vector2(x, y), px, UiStyle.FADED)
	if Standing.told(GameState.progression.story_seen) > 0:
		_pen(journal.listed, Vector2(x - 1.0, y), Book.wide(said, px) / Book.PX + 2.0)


## A line of the red pen, over what it crosses or under what is chosen.
func _pen(on: Control, at: Vector2, wide: float) -> void:
	var line := ColorRect.new()
	line.color = UiStyle.LAMP
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.position = at.round() * Book.PX
	line.size = Vector2(roundf(wide), 1.0) * Book.PX
	on.add_child(line)


## What the name at `step` lets them do.
static func _lets(step: int) -> Array:
	return Standing.powers().filter(func(power: Dictionary) -> bool: return int(power["rank"]) == step)


## The light on the chosen name, the pen's line under it, and its page.
func show_chosen() -> void:
	for layer: Control in [journal.lit, journal.about]:
		Layout.clear(layer)
	var step := journal.selected
	var now := Standing.rank(GameState.progression, GameState.settlement)
	var mark := journal.ruled("ladder")
	var called: String = journal.pages[step]["name"]
	var x: float = mark["name"][0]
	journal.art.stretch(journal.lit, "journal/person_lit", Vector2(mark["hung"][0] - 11.0, _rung_at(step) - 18.0), 155.0, mark["row"])
	_pen(journal.lit, Vector2(x, _rung_at(step) + mark["name"][1] + mark["under"]), Book.wide(called, _name_px(called), true) / Book.PX)
	var from: float = mark["card"][0]
	var room := JournalScreen.RIGHT_ENDS - from
	var y: float = mark["card"][1]
	journal.heading(journal.about, Text.t("Today") if step == now else Text.t("The next rung") if step == now + 1 else Text.t("One day") if step > now else Text.t("Before that"), Vector2(from, y))
	y = BookSheet.write(journal.about, called, [from, y + mark["line"] * 0.6, room, 0], journal.sizes([24, 22, 20]), UiStyle.INK, true) + 2.0
	var asks := Standing.asks(step, GameState) if step > now else ([] as Array[Dictionary])
	for ask in asks:
		_ask(ask, from, y + mark["line"] / 2.0)
		y += mark["line"]
	# Nothing but ticks, and not theirs yet: it is told on the square.
	if step == now + 1 and asks.all(func(ask: Dictionary) -> bool: return ask["left"] == ""):
		y = BookSheet.write(journal.about, Text.t("It's yours. They're waiting for daylight to tell you."), [from, y, room, 0], journal.sizes([18, 17, 16]), UiStyle.INK, false, "left", 2)
	if step <= now and Standing.kept(step, GameState) != "":
		y = BookSheet.write(journal.about, Standing.kept(step, GameState), [from, y, room, 0], journal.sizes([18, 17, 16]), UiStyle.FADED, false, "left", 2)
	y += 3.0
	var sizes := journal.sizes([18, 17, 16])
	for power: Dictionary in _lets(step):
		journal.art.stamp(journal.about, "journal/may", [from + 6.0, y + 6.0], Standing.powers().find(power))
		# Beside the middle of its picture where it is a single line.
		var single := BookSheet.wrapped(power["gives"], (room - 17.0) * Book.PX, sizes[0]).size() == 1
		y = maxf(y + 13.0, BookSheet.write(journal.about, power["gives"], [from + 17.0, y + 6.5 - BookSheet.leading(sizes[0]) / 2.0 if single else y - 0.5, room - 17.0, 0], sizes, UiStyle.INK, false, "left", 2)) + 3.0


## One thing the name asks: what, and at the line's end what is missing, or the pen's tick.
func _ask(ask: Dictionary, x: float, y: float) -> void:
	var px: int = journal.sizes([18])[0]
	if ask["left"] == "":
		journal.art.stamp(journal.about, "shared/tick", [JournalScreen.RIGHT_ENDS - 10.0, y])
	else:
		BookSheet.say(journal.about, ask["left"], Vector2(JournalScreen.RIGHT_ENDS, y), px, UiStyle.LAMP, true, "right")
	BookSheet.say(journal.about, ask["what"], Vector2(x, y), px, UiStyle.FADED if ask["left"] == "" else UiStyle.INK)


## How many thanks, and the last few: whose, and what for, the newest in ink beside
## their face.
func _thanks() -> void:
	var mark := journal.ruled("ladder")
	var at: Array = mark["thanks"]
	var count := Thanks.count(GameState.progression, GameState.settlement)
	journal.art.stamp(journal.listed, "journal/thanks", [at[0], at[1]], clampi(count, 1, 3) - 1)
	journal.heading(journal.listed, Text.t("%d thanks") % count if count > 0 else Text.t("No thanks yet"), Vector2(at[0] + 26.0, at[1]))
	var notes := Thanks.last(GameState).slice(0, int(mark["notes"]))
	var facing := notes.find_custom(func(told: Dictionary) -> bool: return told["who"] != "")
	var x: float = at[0]
	if facing >= 0:
		journal.face_on(journal.listed, notes[facing]["who"], [x, at[1] + mark["line"] * 0.5 + 3.0])
		x += 41.0
	var names := notes.map(signed)
	var fits := func(size: int) -> bool: return range(notes.size()).all(func(at: int) -> bool: return Book.wide(names[at], size, true) + Book.wide(notes[at]["what"], size) + 24.0 <= (JournalScreen.RIGHT_ENDS - x) * Book.PX)
	var sizes := journal.sizes([18, 17, 16]) + [20, 18, 17, 16]
	var px: int = sizes[sizes.find_custom(fits)]
	for note in notes.size():
		var y: float = mark["thanks"][1] + mark["line"] * (1.2 + 0.85 * note)
		var ink := UiStyle.INK if note == 0 else UiStyle.FADED
		BookSheet.say(journal.listed, names[note], Vector2(x, y), px, ink, true)
		BookSheet.say(journal.listed, notes[note]["what"], Vector2(JournalScreen.RIGHT_ENDS, y), px, ink, false, "right")


## Whose a note of thanks is: everybody's where it is no villager's.
static func signed(told: Dictionary) -> String:
	var who := Npcs.by_id(told["who"], GameState.settlement.settlers)
	# (Tove is at the market alone.)
	return (who if not who.is_empty() else Catalog.one(Town.market("keepers"), told["who"])).get("name", Text.t("Everybody"))

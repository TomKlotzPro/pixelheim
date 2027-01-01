class_name SavesScreen
extends FirstPage
## areas: save
## The saves screen (Esc, and Saves on the title): the first page of each
## courier's book (FirstPage). On the left the chosen hero's own: their name
## in ink, the marks of the chapters behind them, themselves dressed as they
## left by their class's tree, grown with them; at its foot the keys that act
## on them. On the right the three pages, a bookmark in the hero last played:
## class and level, chapter, place, how long they've played and when they
## were last saved (SlotCard). A new hero starts from the title's New Game
## alone (PIX-316). On the chosen page:
## - Continue (E, the ribbon) plays the hero;
## - Duplicate (D) copies them into the first empty slot, or says there's none;
## - Delete (X) asks with their name, level and hours, a second X deletes,
##   and R brings them back until another hero takes the slot, which asks too
##   (Duplicate, Paste, New Game: `last_room`);
## - Copy (C) puts them on the clipboard as a `PXH2.` save code, and Paste
##   (V) brings one in, asking first before it replaces a hero.
## Keyboard first, the same key twice confirms anything that loses a hero
## and Esc keeps them; every key drawn is clickable too, a page chosen with a
## click and played with a double click. Pauses the world while open;
## switching heroes reloads the world scene. A save the game can't read
## (damaged, a newer version's, or one from before this version's format)
## has its own page and takes nothing written over it; clearing it asks
## three times (PIX-303).

## A browser hands its clipboard over a moment after it's asked (Godot's web
## clipboard answers with what it last heard, and asks again): Paste waits
## this long (s) for it.
const PASTE_WAIT := 0.25
## What a page's words may run to where it has no picture, in the art's
## pixels.
const BARE_WIDE := 155.0
## What has no picture in the book, a hero no longer there, faintly.
const UNREAD := [SaveSlots.DAMAGED, SaveSlots.NEWER, SaveSlots.OLDER]
## The leaves behind a hero still in the first night.
const MOONLIT := Color(0.3, 0.36, 0.62)
const MOONLIT_TREE := Color(0.5, 0.56, 0.86)

var selected := 0
var cards: Array[Control] = []
## The planks by what they do: continue (the ribbon), duplicate, delete,
## copy, paste, restore, and keep while a question waits.
var planks := {}
## The question waiting for its key a second time ("delete", "paste",
## "duplicate", "clear-unread", "clear-sure"), or "".
var pending := ""
## What the slip last said, by kind (the tests read it): copied, full,
## deleted, back, pasted, code, ask, or "".
var said := ""
## What playing the hero already in hand means here: just closing (over the
## world), or the title's Continue (over the title).
var on_play_current: Callable
## Each slot as last read: its summary (SaveSlots.summary) and the hero
## deleted from it, waiting (`deleted`, {} when none).
var _slots: Array[Dictionary] = []
## The hero a pasted code holds, while Paste asks before replacing one.
var _pasting := {}
var _own: Control
var _owner: Control
var _acts: Control
## What the bookmark means, over the pages.
var _legend: Label
## The page the red pen last went round.
var _ringed := -1


func _open() -> void:
	selected = clampi(GameState.slot - 1, 0, SaveSlots.SLOT_COUNT - 1)
	open_first("saves")
	_own = sheet("own")
	book.add_child(Book.piece("fold"))
	book.add_child(Book.piece("first/rule"))
	_owner = sheet("owner")
	_acts = sheet("acts")
	_heads()
	var mark: Dictionary = marks["pages"]
	for index in SaveSlots.SLOT_COUNT:
		var card := Control.new()
		card.position = _corner(index) * Book.PX
		card.size = Vector2(mark["box"][2], mark["box"][3]) * Book.PX
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		card.gui_input.connect(_on_card_input.bind(index))
		book.add_child(card)
		cards.append(card)
	lay_slip()
	_refresh()


## The right page's title, and what the bookmark in it means.
func _heads() -> void:
	var title: Array = marks["title"]
	book.add_child(Book.line(Text.t("Saves"), Vector2(title[0], title[1] + 5.0), px("title"), UiStyle.INK, true))
	if GameState.slot == GameState.NO_SLOT:
		return
	# Over the title no one plays yet: it's the hero Continue would take up.
	var legend: Array = marks["legend"]
	_legend = Book.line(Text.t("bookmark: last played") if _over_title() else Text.t("bookmark: playing"),
		Vector2(legend[0] + legend[2], legend[1] + 4.0), px("legend"), UiStyle.FADED, false, "right")
	book.add_child(_legend)


## A page's top left corner, in the art's pixels.
func _corner(index: int) -> Vector2:
	var mark: Dictionary = marks["pages"]
	return Vector2(mark["first"][0], mark["first"][1] + index * mark["step"])


## Whether Saves stand over the title: no hero is being played yet.
static func _over_title() -> bool:
	return not GameState.title_seen


## What the chosen page can do, in its foot's order (PIX-484: an empty slot
## listed keys that only say there's no one there, and never R while a
## deleted hero waited): a hero's four, an empty slot's Paste and the hero R
## brings back, X on a save the game can't read. While a question waits, its
## two answers (PIX-689).
func _offered() -> Array:
	if pending != "":
		return [pending if pending in ["paste", "duplicate"] else "delete", "keep"]
	match _kind():
		SaveSlots.HERO:
			return ["duplicate", "copy", "paste", "delete"]
		SaveSlots.EMPTY:
			return ["paste"] if _slots[selected]["deleted"].is_empty() else ["restore", "paste"]
	return ["delete"]


## The keys that act now: at the page's foot, on the ribbon and on the desk.
func _set_keys() -> void:
	Layout.clear(_acts)
	var acts := {
		"duplicate": ["{key:duplicate}", Text.t("duplicate"), _duplicate],
		"copy": ["{key:copy}", Text.t("copy"), _copy],
		"paste": ["{key:paste}", Text.t("paste"), _paste],
		"restore": ["{key:restore}", Text.t("bring back"), _restore],
		"delete": ["X", Text.t("delete") if _kind() == SaveSlots.HERO else Text.t("clear"), _delete],
		"keep": ["Esc", Text.t("keep"), _keep],
	}
	var offered := _offered()
	var mark: Dictionary = marks["acts"]
	var caps := {}
	var taken := 0.0
	for act: String in acts:
		var plank := Button.new()
		plank.flat = true
		plank.focus_mode = Control.FOCUS_NONE
		plank.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		plank.pressed.connect(acts[act][2])
		plank.visible = act in offered
		plank.disabled = not plank.visible
		_acts.add_child(plank)
		planks[act] = plank
		if plank.visible:
			caps[act] = UiStyle.keycap(Controls.shown(acts[act][0]), true)
			plank.add_child(caps[act])
			caps[act].size = caps[act].get_combined_minimum_size()
			taken += caps[act].size.x + 3.0 * Book.PX
	# In the largest type at which they stand side by side.
	var room: float = (mark["right"] - mark["at"][0]) * Book.PX
	var said_in := func(size: int) -> float: return offered.reduce(func(sum: float, act: String) -> float: return sum + Book.wide(acts[act][1], size), taken)
	var fits: Array = down(px("act")).filter(func(size: int) -> bool: return said_in.call(size) + 9.0 * Book.PX <= room)
	var size: int = fits[0] if not fits.is_empty() else 16
	var gap: float = minf(mark["gap"] * Book.PX, (room - said_in.call(size)) / maxi(1, offered.size() - 1))
	var x: float = mark["at"][0] * Book.PX
	for act: String in offered:
		var plank: Button = planks[act]
		var cap: Control = caps[act]
		plank.position = Vector2(roundf(x), (mark["at"][1] - 1.0) * Book.PX)
		cap.position.y = Book.PX
		var words := Book.line(acts[act][1], Vector2((plank.position.x + cap.size.x) / Book.PX + 3.0, mark["words"]), size, UiStyle.LAMP if act == "delete" else UiStyle.INK)
		plank.size = Vector2(cap.size.x + 3.0 * Book.PX + Book.wide(acts[act][1], size), mark["finger"] * Book.PX)
		put(plank, words)
		x += plank.size.x + gap
	begin.visible = _kind() == SaveSlots.HERO
	begin.disabled = not begin.visible
	planks["continue"] = begin
	say_keys("Up/Down  choose      Esc  keep" if pending != "" else "Up/Down  choose      Esc  close")


func _hands_changed() -> void:
	_tie_ribbon()
	_set_keys()


func _tie_ribbon() -> void:
	if begin != null:
		book.remove_child(begin)
		begin.queue_free()
	begin = ribbon(Text.t("Continue"), "{key:interact}", _continue)


func _command(event: InputEvent) -> Callable:
	if event.is_action_pressed("move_up", true):
		return _select.bind(selected - 1)
	if event.is_action_pressed("move_down", true):
		return _select.bind(selected + 1)
	if event.is_action_pressed("interact"):
		return _continue
	# Esc (or the pad's B) keeps the hero a question is about; asked
	# nothing, it closes.
	if pending != "" and _closes_on(event):
		return _keep
	# X is Drop's on every screen, fixed; the others move when a rebind
	# takes their key (PIX-569).
	if event.is_action_pressed("drop"):
		return _delete
	var own := {"duplicate": _duplicate, "restore": _restore, "copy": _copy, "paste": _paste}
	for name: String in own:
		if Controls.own_pressed(event, name):
			return own[name]
	return Callable()


func _select(index: int) -> void:
	selected = wrapi(index, 0, SaveSlots.SLOT_COUNT)
	_say("", "")
	_draw()


func _on_card_input(event: InputEvent, index: int) -> void:
	var click := event as InputEventMouseButton
	if click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
		if click.double_click and index == selected:
			_continue()
		else:
			_select(index)


## Slot number shown to players: 1-based.
func _target() -> int:
	return selected + 1


## What the chosen slot holds (SaveSlots: empty, hero, damaged, newer, older).
func _kind() -> String:
	return _slots[selected]["kind"]


## Whether the chosen slot is the hero in hand (not a stand-in's slot).
func _in_hand() -> bool:
	return _target() == GameState.slot and not GameState.standing_in


## The chosen hero as a save holds them: the one in hand as they are now,
## their last steps too; another from their slot. {} when there's none.
func _hero() -> Dictionary:
	if _kind() != SaveSlots.HERO:
		return {}
	return GameState.to_dict() if _in_hand() else GameState.slots.read(_target())


func _continue() -> void:
	var kind := _kind()
	# An empty slot has no one to play, and makes no one here: a hero starts
	# from the title's New Game alone (PIX-316), as its card says.
	if kind == SaveSlots.EMPTY:
		return
	# Nor has a save this version can't read.
	if kind == SaveSlots.DAMAGED:
		_say("", Text.t("Slot %d's save can't be read, so there's no one to play. It's kept as it is.") % _target())
		return
	if kind == SaveSlots.NEWER:
		_say("", Text.t("Slot %d was saved by a newer version. Update Pixelheim to play this hero.") % _target())
		return
	if kind == SaveSlots.OLDER:
		_say("", Text.t("Slot %d was saved by an older version of Pixelheim, so there's no one to play. It's kept as it is.") % _target())
		return
	if _in_hand():
		close()
		if on_play_current.is_valid():
			on_play_current.call()
		return
	if GameState.play_slot(_target()):
		# From the title too, the hero is played at once, as from the pause
		# menu (PIX-484: it came back to the title, Continue to press again).
		GameState.title_seen = true
		reload_world()


## A copy of the chosen hero in the first empty slot, asked first where a
## deleted hero still waits there, or a polite word that there's none.
func _duplicate() -> void:
	var state := _hero()
	if state.is_empty():
		_no_one()
		return
	var hero_name: String = _slots[selected]["name"]
	var room := GameState.slots.room()
	if room == 0:
		_say("full", Text.t("Sorry, there's no empty slot for a copy of %s. Delete a hero to make room.") % hero_name)
		return
	var waiting := GameState.slots.deleted(room)
	if not waiting.is_empty() and not _confirm("duplicate", "%s\n%s" % [last_room(waiting["name"]), _again(Controls.shown("{key:duplicate}"))]):
		return
	if not GameState.slots.write(room, state):
		_say("", Text.t("The save couldn't be written, so slot %d is as it was.") % room)
		return
	_refresh()
	_say("copied", Text.t("A copy of %s is in slot %d now.") % [hero_name, room])


## What is lost if another hero takes the one slot left.
static func last_room(hero_name: String) -> String:
	return Text.t("Every empty slot still keeps a deleted hero. Another there would erase %s for good.") % hero_name


## The hero asks first, by name, class, level and hours; the second X
## deletes them, kept aside until another hero takes the slot (R).
func _delete() -> void:
	var slot := _slots[selected]
	match slot["kind"]:
		SaveSlots.EMPTY:
			_say("", Text.t("Slot %d is already empty.") % _target())
		SaveSlots.HERO:
			var in_hand := _in_hand()
			# Over the title no one is being played, and there is nowhere to go
			# back to (PIX-484).
			var playing := in_hand and not _over_title()
			var question := SlotCard.asking(slot, playing)
			if playing:
				question += " " + Text.t("You'll go back to the title.")
			if not _confirm("delete", "%s\n%s" % [question, Text.t("Press X again to delete. Esc: keep.")]):
				return
			if in_hand:
				# Their last steps go aside with them: R brings back the hero
				# as they left.
				GameState.save_now()
			GameState.clear_slot(_target())
			if playing:
				# No one in hand now: back to the title, which says how they
				# can come back.
				GameState.title_seen = false
				GameState.slot_note = Text.t("You deleted %s. Saves can bring them back, until another hero takes slot %d.") % [slot["name"], _target()]
				reload_world()
				return
			# Their card says it, and that R brings them back.
			_refresh()
			_say("deleted", "")
		_:
			_clear_unread(slot["kind"])


## "You deleted Hrafna. Press R to bring them back, until another hero takes
## this slot.", R being wherever Bring back's key stands (PIX-569).
static func _deleted_line(hero_name: String) -> String:
	return Text.t("You deleted %s. Press %s to bring them back, until another hero takes this slot.") % [hero_name, Controls.shown("{key:restore}")]


## A save this version can't read asks twice before it goes (PIX-303): a
## newer Pixelheim may still play it, and nothing brings it back.
func _clear_unread(kind: String) -> void:
	if pending == "clear-sure":
		GameState.clear_slot(_target())
		_refresh()
		_say("cleared", Text.t("Slot %d is empty now.") % _target())
	elif pending == "clear-unread":
		pending = "clear-sure"
		tell(Text.t("Once cleared, it's gone for good: nothing brings it back. Press X once more to clear slot %d.") % _target())
	else:
		var question := Text.t("Clear slot %d's save from a newer version for good?")
		if kind == SaveSlots.DAMAGED:
			question = Text.t("Clear slot %d's damaged save for good?")
		elif kind == SaveSlots.OLDER:
			question = Text.t("Clear slot %d's save from an older version for good?")
		_confirm("clear-unread", "%s\n%s" % [question % _target(), _again("X")])


## The hero deleted from the chosen slot, back in it; chosen another, the one
## whose card says R.
func _restore() -> void:
	var waits := _slots.find_custom(func(slot: Dictionary) -> bool: return not slot["deleted"].is_empty())
	if _slots[selected]["deleted"].is_empty() and waits >= 0:
		_select(waits)
	var kept: Dictionary = _slots[selected]["deleted"]
	if kept.is_empty():
		_say("", Text.t("There's no deleted hero in slot %d to bring back.") % _target())
		return
	if GameState.slots.restore(_target()):
		_refresh()
		_say("back", Text.t("%s is back.") % kept["name"])


func _copy() -> void:
	var state := _hero()
	if state.is_empty():
		_no_one()
		return
	DisplayServer.clipboard_set(SaveCodec.encode_code(state))
	_say("code", Text.t("%s's save code is copied. On the other machine, choose a slot in Saves and press %s.") % [_slots[selected]["name"], Controls.shown("{key:paste}")])


## Why there's no one to copy in the chosen slot.
func _no_one() -> void:
	if _kind() == SaveSlots.EMPTY:
		_say("", Text.t("Slot %d is empty: there's no one to copy.") % _target())
	else:
		_say("", Text.t("Slot %d holds no hero this version can play, so there's no one to copy.") % _target())


func _paste() -> void:
	if OS.has_feature("web"):
		DisplayServer.clipboard_get()
		await get_tree().create_timer(PASTE_WAIT).timeout
		if not is_inside_tree():
			return
	paste_text(DisplayServer.clipboard_get())


## What Paste found on the clipboard, brought into the chosen slot: an empty
## one takes it at once, a hero's (or a deleted one's, till then) asks first
## (the same key again replaces them, Esc keeps them), and a save this version
## can't read takes nothing.
func paste_text(text: String) -> void:
	if pending == "paste" and not _pasting.is_empty():
		var asked := _pasting
		_say("", "")
		_bring(asked)
		return
	var read := SaveCodec.pasted(text)
	match read["problem"]:
		SaveCodec.OLDER:
			_say("", Text.t("That code is from an older version of Pixelheim: heroes from before this update can't be brought in."))
			return
		SaveCodec.NEWER:
			_say("", Text.t("That code is from a newer version of Pixelheim. Update the game to bring this hero in."))
			return
		SaveCodec.DAMAGED:
			_say("", Text.t("That code is cut short or changed. Copy it again on the other machine (%s in Saves), then press %s here.") % [Controls.shown("{key:copy}"), Controls.shown("{key:paste}")])
			return
	var state: Dictionary = read["state"]
	if state.is_empty():
		_say("", Text.t("There's no save code to paste. On the other machine, choose the hero in Saves and press %s, then press %s here.") % [Controls.shown("{key:copy}"), Controls.shown("{key:paste}")])
		return
	var slot := _slots[selected]
	if slot["kind"] in [SaveSlots.DAMAGED, SaveSlots.NEWER, SaveSlots.OLDER]:
		_say("", Text.t("Slot %d holds a save this version can't read, so nothing is written there. X clears it, if you mean to.") % _target())
		return
	# The hero there, or one deleted who can still come back.
	var there: Dictionary = slot if slot["kind"] == SaveSlots.HERO else slot["deleted"]
	if not there.is_empty():
		var question := Text.t("Replace %s in slot %d with %s %s? Their progress here would be lost.") % [
			there["name"], _target(), describe(state), Text.t("from the code"),
		]
		_confirm("paste", "%s\n%s" % [question, _again(Controls.shown("{key:paste}"))])
		_pasting = state
		return
	_bring(state)


## A pasted hero into the chosen slot: in hand, they're played at once (the
## autosave would write the one before back over them); elsewhere they wait
## in the slot.
func _bring(state: Dictionary) -> void:
	if _in_hand():
		GameState.import_into(_target(), state)
		reload_world()
		return
	if not GameState.slots.write(_target(), state):
		_say("", Text.t("The save couldn't be written, so slot %d is as it was.") % _target())
		return
	_refresh()
	_say("pasted", Text.t("%s is in slot %d now.") % [state["hero"]["name"], _target()])


## "Brann, level 7 ranger"
static func describe(state: Dictionary) -> String:
	var hero: Dictionary = state["hero"]
	var role: String = Catalog.role(hero["roleId"]).get("name", hero["roleId"]).to_lower()
	return Text.t("%s, level %d %s") % [hero["name"], hero["level"], role]


## "Press V again to confirm. Esc: keep."
static func _again(key: String) -> String:
	return Text.t("Press %s again to confirm. Esc: keep.") % key


## Destructive actions take the same key twice: the first press asks
## (`question`, its key said in it), the second says true.
func _confirm(action: String, question: String) -> bool:
	if pending == action:
		pending = ""
		_pasting = {}
		return true
	pending = action
	said = "ask"
	tell(question)
	_set_keys()
	return false


## Esc on a question: nothing goes.
func _keep() -> void:
	_say("", "")


## A word on the slip (`kind` for the tests), any question dropped;
## heard as a yes when it was done, a no when a word says why not.
func _say(kind: String, text: String) -> void:
	pending = ""
	_pasting = {}
	said = kind
	tell(text)
	_set_keys()
	if kind in ["copied", "deleted", "back", "code", "pasted", "cleared"]:
		Sound.play("ui_confirm")
	elif text != "":
		Sound.play("ui_deny")


## Under the slip the picture stops at its middle: the tree's foot came out below.
func tell(text: String) -> void:
	super(text)
	var note := _slip.get_child(0) as Control
	_own.clip_contents = text != ""
	_own.size = Vector2(note.position.x * 2.0 + note.size.x, note.position.y + note.size.y / 2.0)


## Every slot read again, then drawn.
func _refresh() -> void:
	_slots.clear()
	for index in SaveSlots.SLOT_COUNT:
		var slot := GameState.slots.summary(index + 1)
		slot["deleted"] = GameState.slots.deleted(index + 1) if slot["kind"] == SaveSlots.EMPTY else {}
		_slots.append(slot)
	_draw()


func _draw() -> void:
	if _legend != null:
		_legend.visible = not GameState.standing_in
	_draw_own()
	for index in cards.size():
		_fill_card(cards[index], index)
	_ringed = selected
	_hands_changed()


# ---- the left page: whose book it is -------------------------------------------------------

func _draw_own() -> void:
	Layout.clear(_own)
	Layout.clear(_owner)
	var slot := _slots[selected]
	var kept: Dictionary = slot["deleted"]
	var alive := _kind() == SaveSlots.HERO
	if alive:
		var role: String = slot["roleId"]
		var grown: bool = slot["level"] >= marks["grown_from"]
		var ash: bool = slot["chapter"] <= 0
		_own.add_child(sky(ash, grown))
		_own.add_child(Book.piece("first/turf_" + role))
		var tree := Book.piece("first/%s_%s" % ["grown" if grown else "young", role])
		if ash:
			tree.modulate = MOONLIT_TREE
		_own.add_child(tree)
		stand(_own, _clad(slot))
		_own.add_child(animal(role, Vector2(marks["animal"][0], marks["animal"][1])))
	elif not kept.is_empty():
		var gone := _faintly(_own)
		var doll := HeroDoll.new()
		doll.position = doll_at()
		doll.wear(_clad(kept))
		gone.add_child(doll)
	else:
		_own.add_child(Book.piece("first/nobody_page"))
	var at: Array = marks["sentence"]
	_owner.add_child(Book.line(Text.t("This book belongs to"), Vector2(at[0], at[1] + (3.5 if GameState.settings.large_text else 4.5)),
		px("sentence"), UiStyle.INK if alive else UiStyle.FADED))
	# A mark for each chapter behind them, closer as they are more.
	var post: Dictionary = marks["postmarks"]
	var done: int = clampi(slot["chapter"] - 1, 0, 5) if alive else 0
	var step: float = minf(post["step"], post["span"] / float(maxi(1, done - 1)))
	for index in done:
		var stamped := Book.stamp("first/mark_%d" % (index + 1), [roundf(post["last"][0] - (done - 1 - index) * step), post["last"][1] - index % 2])
		# The game blends in linear light, where ink half through comes out paler.
		stamped.modulate.a = 1.2
		_owner.add_child(stamped)
	var owner_name: String = slot["name"] if alive else kept.get("name", "")
	var room: float = marks["name"][2] if done == 0 else post["last"][0] - (done - 1) * step - post["half"] - marks["name"][0] - 3.0
	var sizes: Array = marks["name_sizes"].map(func(size: float) -> int: return int(size))
	_owner.add_child(_kept(owner_name, Vector2(marks["name"][0], marks["name"][1] + 10.0), room * Book.PX, sizes + down(23), UiStyle.INK if alive else PENCIL, true))


## A place on `on` where a hero no longer there is drawn, as one picture.
func _faintly(on: Control) -> CanvasGroup:
	var gone := CanvasGroup.new()
	# A little more than drawn: the game blends in linear light, paler.
	gone.self_modulate.a = marks["pages"]["faint"] * 1.3
	on.add_child(gone)
	return gone


# ---- the right page: the three ---------------------------------------------------------------

func _fill_card(card: Control, index: int) -> void:
	Layout.clear(card)
	var slot := _slots[index]
	var kind: String = slot["kind"]
	var alive := kind == SaveSlots.HERO
	var kept: Dictionary = slot["deleted"]
	var large: bool = GameState.settings.large_text
	var mark: Dictionary = marks["pages"]
	var corner := _corner(index)
	card.set_meta("chosen", index == selected)  # What play.py's `focus` reads.
	put(card, Book.stamp("first/page" if alive else "first/page_empty", [corner.x, corner.y]))
	# No picture where what has to be said needs the whole page.
	var bare: bool = kind in UNREAD or slot.get("backup", false) or (large and not kept.is_empty())
	if not bare:
		var window := corner + Vector2(mark["window"][0], mark["window"][1])
		put(card, Book.stamp("first/photo" if alive else "first/photo_empty", [window.x, window.y]))
		put(card, _portrait(slot, window))
	if index == selected:
		_go_round(card, corner, index != _ringed)
	var left: float = mark["bare"] if bare else mark["name"][0]
	var card_name := _card_name(slot)
	var name_room: float = (BARE_WIDE if bare else mark["name"][2]) * Book.PX
	put(card, _kept(card_name, corner + Vector2(left, mark["name"][1] + (4.6 if alive and large else 6.0)),
		name_room, down(px("hero" if alive else "empty")), UiStyle.INK if alive else UiStyle.FADED, true))
	if alive:
		_say_hero(card, slot, corner + Vector2(left, mark["words"][1]), bare)
	else:
		var text := _why(kind)
		if not kept.is_empty():
			text = _deleted_line(kept["name"]) + " " + text
		var words: Array = [corner.x + left, corner.y + mark["words"][1], mark["words"][2] + mark["words"][0] - left, mark["words"][3]]
		# Its words once it wraps: before, they'd make it as wide as their line.
		var label := Book.write(Book.ink("", px("line"), UiStyle.FADED if kept.is_empty() else UiStyle.LAMP), words)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.text = text
		var room := Book.box(words).size
		Book.fitted(label, text, room, down(px("line")))
		# Two lines share their words evenly: none left alone on the second.
		var size := label.get_theme_font_size("font_size")
		var halves := Book.broken(text, 2, size)
		if Book.wide(text, size) > room.x and Book.widest(halves, size) <= room.x:
			label.text = "\n".join(halves)
		label.size = room
		put(card, label)
	# The hero in hand has the bookmark; a stand-in (no hero yet, or the slot
	# a launch couldn't read) plays no one's slot.
	if index + 1 == GameState.slot and not GameState.standing_in:
		put(card, Book.stamp("first/bookmark", [corner.x + mark["bookmark"][0], corner.y + mark["bookmark"][1]]))
	else:
		var number: Array = mark["number"]
		put(card, Book.line(str(index + 1), corner + Vector2(number[0] + number[2], number[1] + 4.0), px("number"), UiStyle.FADED, false, "right"))


## The red pen round the page chosen.
func _go_round(card: Control, corner: Vector2, drawn: bool) -> void:
	var stands: Array = Book.doc()["stamps"]["first/page_chosen.png"]
	var ring := Book.cut("first/page_chosen", Book.frame("first/page_chosen", 3), corner - Vector2(stands[0], stands[1]))
	put(card, ring)
	if drawn and not still():
		ring.create_tween().tween_method(func(step: int) -> void: turn(ring, "first/page_chosen", step), 0, 3, PEN_S)


## A hero's lines from `at` down: who, how far into the story, where, how
## long; and, said, never silent (PIX-303), that this is the save before.
func _say_hero(card: Control, slot: Dictionary, at: Vector2, bare: bool) -> void:
	var large: bool = GameState.settings.large_text
	var room: float = (BARE_WIDE + 10.0 if bare else marks["pages"]["words"][2] - 2.0) * Book.PX
	var number: int = slot["chapter"]
	var chapter := SlotCard.chapter(number, slot["told"])
	# Its number alone where the word before it would make it small.
	if number in range(1, MainQuest.chapters().size() + 1) and Book.wide(chapter, 20 if large else 16) > room:
		chapter = "%d. %s" % [slot["told"], MainQuest.title_of(number)]
	var lines := [
		[SlotCard.who(slot), UiStyle.INK],
		[chapter, UiStyle.INK],
		[Catalog.place_name(slot["mapId"]), UiStyle.FADED],
		[SlotCard.when(slot, int(Time.get_unix_time_from_system())), UiStyle.FADED],
	]
	if slot["backup"]:
		lines.append([Text.t("Its last save couldn't be read: this is the one before it."), UiStyle.LAMP])
	var lead: float = 34.0 / lines.size() if bare else 9.2 if large else marks["pages"]["lead"]
	var top: int = mini(px("line"), 20) if bare else px("line")
	for row in lines.size():
		put(card, _kept(lines[row][0], at + Vector2(0, (3.0 if large or bare else 4.4) + row * lead), room, down(top), lines[row][1]))


## A line in the first of `sizes` that keeps it to `room`; past the last it
## ends in three dots (a name brought in by a code may run on).
static func _kept(text: String, at: Vector2, room: float, sizes: Array, color: Color, bold := false) -> Label:
	var size := Book.fitting(text, room, sizes, bold)
	if Book.wide(text, size, bold) <= room:
		return Book.line(text, at, size, color, bold)
	var label := Book.line(text, at, size, color, bold)
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.custom_minimum_size.x = room
	return label


## The slot's own hero as they left, dressed (PIX-175), before their class's
## leaves; a deleted hero, waiting, faintly; no one yet, in pencil.
func _portrait(slot: Dictionary, corner: Vector2) -> Control:
	var alive: bool = slot["kind"] == SaveSlots.HERO
	var kept: Dictionary = slot["deleted"]
	if not alive and kept.is_empty():
		return Book.drawn(Book.texture("first/nobody"), corner)
	var mark: Dictionary = marks["pages"]
	var out := Control.new()
	out.position = corner * Book.PX
	out.size = Vector2(mark["window"][2], mark["window"][3]) * Book.PX
	out.clip_contents = true
	out.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var under: Array[Node] = []
	if alive:
		var leaves := Book.drawn(Book.texture("first/leaves_" + slot["roleId"]), Vector2.ZERO)
		# Still in the first night, as behind them on their own page.
		if slot["chapter"] <= 0:
			leaves.modulate = MOONLIT
		out.add_child(leaves)
		var shadow := CanvasGroup.new()
		shadow.self_modulate = SHADOW
		shadow.position = Vector2.ONE * Book.PX
		out.add_child(shadow)
		under = [shadow, out]
	else:
		under = [_faintly(out)]
	var worn := _clad(slot if alive else kept)
	for on in under:
		for layer in HeroDoll.layers(worn):
			var at: Array = Book.doc()["small_hero"][layer["name"]]
			var art := HeroDoll.own(Book.texture("first/hero/" + layer["name"]), layer["name"], worn, Book.doc()["small_dyes"])
			var piece := Book.drawn(art, Vector2(at[0] + mark["hero"][0], at[1] + mark["hero"][1]))
			piece.modulate = layer["tint"]
			on.add_child(piece)
	return out


## What the hero of `slot` wears, whose clothes those are, and their look.
static func _clad(slot: Dictionary) -> Dictionary:
	return Figures.clad(slot.get("roleId", ""), slot.get("worn", {}), slot.get("look", {}))


## Why no one can be played from a page.
static func _why(kind: String) -> String:
	match kind:
		SaveSlots.DAMAGED:
			return Text.t("The game can't read this save, so it's kept as it is. X clears it, if you mean to.")
		SaveSlots.NEWER:
			return Text.t("A newer Pixelheim wrote it: update the game to play this hero. It's kept as it is.")
		SaveSlots.OLDER:
			return Text.t("An older Pixelheim wrote it, before saves changed, and this version can't play it. It's kept as it is. X clears it, if you mean to.")
	return Text.t("New Game, on the title screen, starts a hero.")


## The page's first line: the hero's name, or what the slot holds instead.
static func _card_name(summary: Dictionary) -> String:
	match summary["kind"]:
		SaveSlots.EMPTY:
			return Text.t("An empty page")
		SaveSlots.DAMAGED:
			return Text.t("Damaged save")
		SaveSlots.NEWER:
			return Text.t("Saved by a newer version")
		SaveSlots.OLDER:
			return Text.t("Saved by an older version")
	return summary["name"]

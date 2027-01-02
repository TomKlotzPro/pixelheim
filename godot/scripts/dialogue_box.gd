class_name DialogueBox
extends Screen
## areas: town story
## A conversation: the speaker's face (Faces) in the window's left and a gold
## name tab on its edge, one line at a time in the body type, and the keys
## that move it on (ADVANCE_DIALOGUE). The world holds still while it is open,
## like the web game's modal dialogue; closing tells GameState so settlers and
## quests can answer (PIX-124/125 hook dialogue_closed).

## Where the window stands and its size, against the kit's frame (PIX-388):
## three lines of a speech and the keys under them fit inside it without it
## growing, its foot where it always stood; a longer speech (Large reading
## text, French) grows it upward.
const AT := Vector2(150, 512)
const SIZE := Vector2(980, 192)
const PORTRAIT := 112
## Between whoever speaks and their words.
const APART := 18
## A face's art pixel in canvas pixels, and the face's side: at three times
## its drawing it reads across the room.
const FACE_PX := 3
const FACE := 64 * FACE_PX
## The foot of the window's parchment, up from the window's own: the line of
## its frame that a face's cut foot stands behind.
const FRAME := 11
## How far down a face starts as the talk opens, before it rises.
const RISE := 48.0
## How far off whoever speaks may stand, in world pixels.
const EARSHOT := 80.0
## How high an answer hops when E comes with none lit (_beckon).
const HOP := 6.0

var npc: Dictionary
## A question at the end (PIX-192): the answers' labels, and what picks one.
var choices: Array = []
var on_choice := Callable()
## What the speaker says back to each answer, if anything (PIX-600): their
## last line, in this same box, closed with E. It stood only in the "Quest
## complete" plate, three to five lines of it over the field.
var replies: Array = []
## A talk nobody can tell again (PIX-671: a foe standing down, the
## mountain's quake after Morvax's letter): Esc and a step don't leave it
## and the footer names E alone, so the story in it is heard to its end. A
## villager's story talk is left instead, and told again at the next E.
var must_hear := false
var page := 0
## A page turned to the next (PIX-515: Bram's beam comes off as the line
## that shifts it is read).
signal turned
var text: Label
var counter: Label
var hints: HBoxContainer
## The answers to a question, one under another (PIX-331: the shrine's
## keeper's three, each saying what it costs, ran off a row in French); four
## short ones stand two by two, and the room is seen over them.
var answers: GridContainer
var more: TextureRect
var panel: PanelContainer
var tab: PanelContainer
## The speaker's face, null for a narrator or someone not drawn yet.
var face: TextureRect
var _move: Tween
var _hop: Tween
## The dock stands under the window and is put aside while a talk is open
## (PIX-669: a French rank's long line made it wider than the window, its
## ends out either side of the Kings' Deep stair's question): see-through,
## so whatever shows or hides it (the dawn) keeps its say. Counted, as a
## talk's close may open the next before it goes.
static var _talks := 0
var _docked := false


func _open() -> void:
	layer = 4
	_put_dock_aside()
	if get_parent() is World and (get_parent() as World).camera_rig != null:
		(get_parent() as World).camera_rig.come_down()

	# Beside the words stands the speaker's face, the slot while they have
	# none, or nothing for a narrator (the victory). The window is as much
	# wider as the face takes: the words keep their width, so no line takes a
	# row more for it.
	var drawn := Faces.of(_speaker()) != null
	var slot := PORTRAIT + APART if npc.has("sprite") or npc.has("head") else 0
	var beside := FACE + APART if drawn else slot
	var wider := Vector2(beside - slot, 0)

	# The window hangs by its foot in a frame that keeps AT and SIZE: the
	# screen's entrance moves the frame (UiStyle.enter settles what it finds
	# where it stood at opening, which put a window that had grown back
	# down, its foot off the canvas), the window grows upward inside it.
	var frame := Control.new()
	frame.position = AT - wider / 2.0
	frame.size = SIZE + wider
	add_child(frame)
	panel = PanelContainer.new()
	panel.custom_minimum_size = frame.size
	panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	panel.add_theme_stylebox_override("panel", UiStyle.window(18))
	frame.add_child(panel)
	# As tall as its page needs and no taller: a free window never shrinks
	# on its own, and a wrapped speech measures itself tall for a frame.
	panel.minimum_size_changed.connect(func() -> void: panel.offset_top = -SIZE.y)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", APART)
	panel.add_child(row)
	if drawn:
		var room := Control.new()
		room.custom_minimum_size = Vector2(FACE, 0)
		row.add_child(room)
		frame.add_child(_face())
	elif npc.has("sprite"):
		row.add_child(_portrait(npc["sprite"]))
	elif npc.has("head"):
		row.add_child(_head(npc["head"]))
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 10)
	row.add_child(column)
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 8)
	column.add_child(spacer)
	text = UiStyle.label("", UiStyle.reading(16), UiStyle.INK)
	text.add_theme_constant_override("line_spacing", 6)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(text)
	answers = GridContainer.new()
	answers.add_theme_constant_override("h_separation", 12)
	answers.add_theme_constant_override("v_separation", 6)
	column.add_child(answers)
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 14)
	column.add_child(footer)
	counter = UiStyle.label("", 12, UiStyle.FADED)
	counter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(counter)
	hints = HBoxContainer.new()
	footer.add_child(hints)
	more = UiStyle.arrow()
	footer.add_child(more)
	if not GameState.settings.reduce_motion:
		var blink := create_tween().set_loops()
		blink.tween_property(more, "modulate:a", 0.2, 0.45)
		blink.tween_property(more, "modulate:a", 1.0, 0.45)

	# The name tab sits on the window's top edge, over the frame.
	tab = PanelContainer.new()
	tab.add_theme_stylebox_override("panel", UiStyle.tab(true, 8))
	tab.position = Vector2(beside + 18 if beside > 0 else 24, -22)
	tab.add_child(UiStyle.strong(npc["name"], 16, UiStyle.plank_ink(true)))
	# What is read off a sill is said by nobody.
	tab.visible = npc["name"] != ""
	frame.add_child(tab)
	panel.resized.connect(func() -> void: tab.position.y = panel.position.y - 22)
	_show()
	_stir(RISE, Tween.EASE_OUT)


## Whose face this is: a villager's sprite, or the id of someone who speaks
## without one (the Hollow Captain standing down).
func _speaker() -> String:
	return String(npc.get("sprite", npc["id"]))


## The face on the window, not in its layout: its foot behind the frame and
## its head over the upper edge, there however tall the words make the
## window, and nothing it does moves them.
func _face() -> Control:
	var stage := Control.new()
	stage.clip_contents = true
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# An art pixel more than the face over its head, for the hop.
	stage.size = Vector2(FACE, FACE + FACE_PX)
	stage.position = Vector2(panel.get_theme_stylebox("panel").content_margin_left, SIZE.y - FRAME - stage.size.y)
	face = Faces.shown(_speaker(), "", FACE_PX)
	face.position.y = FACE_PX
	stage.add_child(face)
	return stage


## The face comes to its place from `off` canvas pixels away, once: up from
## behind the frame as a talk opens, down from a hop as a page turns.
func _stir(off: float, ease_type: Tween.EaseType) -> void:
	if face == null or GameState.settings.reduce_motion:
		return
	if _move != null:
		_move.kill()
	_move = create_tween()
	_move.tween_property(face, "position:y", float(FACE_PX), 0.15).from(FACE_PX + off).set_ease(ease_type).set_trans(Tween.TRANS_QUAD)


## The speaker's head and shoulders (PIX-405: the whole figure stood small
## in it) in the kit's slot, idling, a whole number of times life size.
func _portrait(sprite: String) -> Control:
	var slot := PanelContainer.new()
	slot.custom_minimum_size = Vector2(PORTRAIT, PORTRAIT)
	slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	# The kit's wooden slot (PIX-388).
	var frame := UiStyle.slot()
	slot.add_theme_stylebox_override("panel", frame)
	var inner := PORTRAIT - frame.get_minimum_size().x
	var stage := Control.new()
	stage.clip_contents = true
	stage.custom_minimum_size = Vector2(inner, inner)
	slot.add_child(stage)
	var art := Figures.villager(sprite)
	var figure := AnimatedSprite2D.new()
	figure.sprite_frames = Figures.frames(art)
	figure.play(Figures.pick(figure.sprite_frames, "idle", "down"))
	var crop := bust(art)
	var zoom := floorf(inner / crop.size.x)
	figure.scale = Vector2(zoom, zoom)
	# The bust's corner where it stands centred in the slot: the frame's
	# middle is the sprite's position.
	figure.position = Vector2.ONE * floorf((inner - crop.size.x * zoom) / 2.0) - crop.position * zoom
	stage.add_child(figure)
	return slot


## An animal's head in the same slot, a whole number of times life size.
func _head(picture: Texture2D) -> Control:
	var slot := PanelContainer.new()
	slot.custom_minimum_size = Vector2(PORTRAIT, PORTRAIT)
	slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slot.add_theme_stylebox_override("panel", UiStyle.slot())
	var head := TextureRect.new()
	head.texture = picture
	head.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	head.custom_minimum_size = picture.get_size() * floorf((PORTRAIT - UiStyle.slot().get_minimum_size().x) / maxf(picture.get_width(), picture.get_height()))
	head.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	head.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slot.add_child(head)
	return slot


## The rows the portrait shows, from the frame's middle in the sheet's
## pixels: a square BUST rows deep from a pixel over the head, centred on it.
const BUST := 22

## The most rows a bust stops above the feet: a bare head's ends there, and
## a taller one (a plumed helmet, a hat) lowers it to here rather than cut
## the face off (PIX-639: Hilda's and the mayor's were all helmet).
const SHOULDERS := 6


## What of `art`'s idle the portrait shows: a person's head and shoulders
## (BUST), a beast whole and square round its middle. A pet is 16-18 rows
## deep and its head the whole front of it: a bust cut the dog through its
## eyes (the ticket kept the dog and cat as they were, v0.304).
static func bust(art: Dictionary) -> Rect2:
	var frames := Figures.frames(art)
	var idle := Figures.pick(frames, "idle", "down")
	if not String(art["sheet"]).begins_with("beasts/"):
		var head := Ink.head(frames, idle)
		var frame := frames.get_frame_texture(idle, 0)
		var feet := Ink.used(frame).end.y - frame.get_size().y / 2.0
		return Rect2(floorf(head.get_center().x - BUST / 2.0), maxf(head.position.y - 1, feet - SHOULDERS - BUST), BUST, BUST)
	var drawn := Rect2()
	for index in frames.get_frame_count(idle):
		var used := Rect2(frames.get_frame_texture(idle, index).get_image().get_used_rect())
		drawn = used if index == 0 else drawn.merge(used)
	var side := maxf(drawn.size.x, drawn.size.y)
	var middle := drawn.get_center() - frames.get_frame_texture(idle, 0).get_size() / 2.0
	return Rect2((middle - Vector2.ONE * side / 2.0).floor(), Vector2.ONE * side)


## A click on the window itself turns the page as one beside it does
## (PIX-504): its panels stop the mouse, so it never came to
## `_unhandled_input`. At a question the answers' buttons keep their clicks.
func _input(event: InputEvent) -> void:
	super(event)
	if event is InputEventMouseButton and event.pressed and not _asking() and UiStyle.key_at(hints, event.position) == KEY_NONE:
		_unhandled_input(event)


## E, Enter, Space or a click turns the page (and closes after the last);
## Esc or a step in any direction leaves at any line, but one that
## `must_hear`: on the last line, all of it read, as heard out as E
## (PIX-676), before it unheard. At a question, 1, 2... answer it (or a
## click on the answer); E waits for one, and Esc is "not yet", unheard.
func _command(event: InputEvent) -> Callable:
	var mouse := event as InputEventMouseButton
	var click: bool = mouse != null and mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT
	var leave: bool = event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu")
	for move: String in ["move_up", "move_down", "move_left", "move_right"]:
		leave = leave or event.is_action_pressed(move)
	if _asking():
		for index in choices.size():
			if event.is_action_pressed("skill_%d" % (index + 1)):
				return _pick.bind(index)
		# Up and down choose an answer, A or E gives it (PIX-215: a pad
		# had no number keys).
		for step: Array in [["move_up", -answers.columns], ["move_left", -1], ["move_down", answers.columns], ["move_right", 1]]:
			if event.is_action_pressed(step[0]):
				return _choose.bind(int(step[1]))
		# E or A gives the answer chosen; with none chosen yet it only shows
		# them, so a page-turning thumb never answers by accident.
		if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
			return _pick.bind(choice_focus) if choice_focus >= 0 else _beckon
		if event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu"):
			return _close
		return Callable()
	if click or event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		return _advance
	if leave and not must_hear:
		# The footer there says « E close » alone: Esc does the same (PIX-676:
		# a quest asked on the last line wasn't taken).
		return _close.bind(page >= npc["lines"].size() - 1)
	return Callable()


## Nor does Screen close one that must be heard on Esc, behind `_command`.
func _closes_on(event: InputEvent) -> bool:
	return not must_hear and super(event)


func _advance() -> void:
	if page >= npc["lines"].size() - 1:
		_close(true)
		return
	page += 1
	turned.emit()
	Sound.play("ui_page")
	_show()


## The answer chosen with up and down (PIX-215), lit among the rest.
var choice_focus := -1
var choice_buttons: Array[Button] = []


func _choose(step: int) -> void:
	if choice_focus < 0:
		choice_focus = 0 if step > 0 else choices.size() - 1
	else:
		choice_focus = posmod(choice_focus + step, choices.size())
	Sound.play("ui_tick")
	for index in choice_buttons.size():
		UiStyle.focus(choice_buttons[index], index == choice_focus)
	_ask_hints()


## E with no answer lit: they hop one after another, there to be chosen from.
func _beckon() -> void:
	Sound.play("ui_tick")
	if GameState.settings.reduce_motion or _hop != null and _hop.is_running():
		return
	_hop = create_tween().set_parallel()
	for index in choice_buttons.size():
		var at := choice_buttons[index].position.y
		_hop.tween_property(choice_buttons[index], "position:y", at - HOP, 0.08).set_delay(index * 0.07).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		_hop.tween_property(choice_buttons[index], "position:y", at, 0.12).set_delay(index * 0.07 + 0.08).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)


## The keys that answer too, as a ledger names its own (PIX-614: "Esc not yet"
## alone); E only once an answer is lit, for till then it gives none.
func _ask_hints() -> void:
	Layout.clear(hints)
	hints.add_child(UiStyle.hints(["{key:move_up}/{key:move_down}", "choose", "{key:interact}", "answer", "Esc", "not yet"] if choice_focus >= 0 else ["{key:move_up}/{key:move_down}", "choose", "Esc", "not yet"]))


func _asking() -> bool:
	return not choices.is_empty() and page >= npc["lines"].size() - 1


func _pick(index: int) -> void:
	var reply := String(replies[index]) if index < replies.size() else ""
	if reply == "":
		close()
		on_choice.call(index)
		GameState.questing.finish_dialogue(npc["id"])
		return
	# Answered: the question's buttons go and the reply is the talk's one
	# line left, ended as any talk is.
	on_choice.call(index)
	choices = []
	choice_buttons.clear()
	Layout.clear(answers)
	npc = npc.duplicate()
	npc["lines"] = [reply]
	page = 0
	Sound.play("ui_page")
	_show()


func _show() -> void:
	text.text = Standing.addressed(npc["lines"][page])
	# A quarrel (Desk): who says each line, their name and face with it.
	if npc.has("turns"):
		npc.merge(npc["turns"][page], true)
		(tab.get_child(0) as Label).text = npc["name"]
		tab.reset_size()
	if face != null:
		face.texture = Faces.of(_speaker(), text.text, npc.get("smiles", []), npc.get("grave", []))
		_stir(-FACE_PX, Tween.EASE_IN)
	var last: bool = page >= npc["lines"].size() - 1
	counter.text = "" if npc["lines"].size() == 1 else "%d / %d" % [page + 1, npc["lines"].size()]
	for child in hints.get_children():
		child.queue_free()
	if _asking():
		# The answers, a key and a click each, and leaving without one.
		Layout.clear(answers)
		choice_buttons.clear()
		for index in choices.size():
			var answer := UiStyle.button(Text.t("%d  %s") % [index + 1, choices[index]], _pick.bind(index))
			answer.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			UiStyle.focus(answer, index == choice_focus)
			choice_buttons.append(answer)
			answers.add_child(answer)
		var short := choice_buttons.all(func(one: Button) -> bool: return one.get_combined_minimum_size().x < SIZE.x * 0.4)
		answers.columns = 2 if choices.size() > 3 and short else 1
		_ask_hints()
	elif last:
		# Each list in its own call, so the catalogue finds every word (the
		# second list's "leave" went untranslated).
		hints.add_child(UiStyle.hints(["{key:interact}", "close"]))
	elif must_hear:
		hints.add_child(UiStyle.hints(["{key:interact}", "next"]))
	else:
		hints.add_child(UiStyle.hints(["{key:interact}", "next", "Esc", "leave"]))
	more.visible = not last
	# As tall as its page needs by the next frame.
	if not get_tree().process_frame.is_connected(_make_room):
		get_tree().process_frame.connect(_make_room, CONNECT_ONE_SHOT)


## Who speaks, and what the hero looks at, seen over the window however tall its answers
## make it: the view goes down for them.
func _make_room() -> void:
	var world := get_parent() as World
	if world == null or world.player == null or world.camera_rig == null:
		return
	var feet := world.player.position.y + maxf(0.0, world.player.facing.y) * World.TILE
	for who: Npc in get_tree().get_nodes_in_group("npcs"):
		if who.data.get("name") == npc["name"] and who.position.distance_to(world.player.position) < EARSHOT:
			feet = maxf(feet, who.position.y)
	world.camera_rig.make_room(offset.y + AT.y + tab.position.y, feet)


## The talk over: heard to its end (E, Esc or a step on the last line), or
## left before (Esc, a step away). Only one heard out takes the quest its
## last line asks (PIX-486: Esc on Vex's first line took hers).
func _close(heard := false) -> void:
	close()
	# Thanks on a last line never shown weren't said: the plate has them
	# (PIX-571). Shown, they aren't repeated, even left with Esc.
	if page < npc["lines"].size() - 1:
		GameState.questing.thanked = ""
	GameState.questing.finish_dialogue(npc["id"], heard)


## The E that ends a talk isn't the next thing's E (PIX-486).
func close() -> void:
	Screen.hush()
	super()


func _put_dock_aside() -> void:
	var dock := _dock()
	if dock == null:
		return
	_docked = true
	_talks += 1
	dock.modulate.a = 0.0
	(get_parent() as World).hud.cards.give_way()
	(get_parent() as World).hud.cards.step_aside(true)


func _exit_tree() -> void:
	if _docked:
		_docked = false
		_talks -= 1
		var dock := _dock()
		if _talks == 0 and dock != null:
			dock.modulate.a = 1.0
			(get_parent() as World).hud.cards.step_aside(false)
			var rig: CameraRig = (get_parent() as World).camera_rig
			if rig != null:
				rig.take_room_back()
	super()


## The world's dock, when the talk is held in a world with one.
func _dock() -> HudDock:
	var world := get_parent() as World
	return world.hud.dock if world != null and is_instance_valid(world.hud) and is_instance_valid(world.hud.dock) else null


func _reads_at_once() -> bool:
	return true

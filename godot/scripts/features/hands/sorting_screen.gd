class_name SortingScreen
extends Screen
## areas: screen town quest
## A sack of post with no name in it, sorted at Pip's table (the hand lent there): ten pigeonholes
## with somebody in each, and one letter at a time in its writer's own hand (Scrawl), with what it
## was written beside still on it. Sorting says whose it is; the picture is
## tools/hand/hands_post.py's, laid on its own pixels. A wrong one comes back with a word on it,
## and Pip says what he knows of whoever it is for. Left with Esc, nothing of it is kept.

const ROOM := preload("res://assets/world/hands_post_room.png")
const ART := "hands_post"
const PX := Book.PX
## The rack's first hole, how far the next, how big one is: the painter's own numbers.
const HOLE := Vector2(99, 10)
const STEP := Vector2(65, 69)
const INNER := Vector2(60, 58)
const ACROSS := 5
## Where the letter lies, where it comes from, and the room its words have on it, and a word back.
const LIES := Vector2(88, 153)
const SACK := Vector2(-8, 239)
const WORDS := Rect2(12, 8, 132, 50)
const BACK := Rect2(40, 58, 108, 20)
const HIM := Vector2(12, 150)
const STEVE := Vector2(326, 181)
const OTHERS := Color(0.78, 0.72, 0.84)
const OUT_OF_IT := Color(0.42, 0.38, 0.52)
## A letter's way to its hole or back, how long it is looked at there, and how long a word lasts.
const WAY_S := 0.3
const LOOK_S := 0.45
const SAID_S := 2.2
## Pip's faces: at you, at the rack, delighted, a wince, thinking.
enum { CALM, LOOKING, GLAD, WINCE, THINKING }
enum { COMING, READING, GOING, TAKEN }
const SCALE := [1.0, 1.125, 1.25, 1.333, 1.5, 1.667, 1.875, 2.0]

## Told how it went (Afternoons' grades), MISSED when it was left.
var on_done: Callable
var row: Dictionary
var post: Sorting
## The harness plays it.
var bot := false
var doing := COMING
var still := false
var chosen := 2
## What lies in each hole by now: each letter's paper.
var held: Array[Array] = []
var said := ""
var since := 0.0
var him := LOOKING
var table: Table
var paper: Paper
var word: Label
var footer: Control
var _word_left := 0.0
var _keys := ""
var _told := false
var _run := 0


func _open() -> void:
	layer = 6
	still = GameState.settings.reduce_motion
	_put_hud_aside()
	_show_floats(false)
	for i in Sorting.HOLES:
		held.append([])
	var behind := ColorRect.new()
	behind.color = UiStyle.NIGHT
	behind.position = -offset
	behind.size = Touch.view_size(self)
	add_child(behind)
	table = Table.new()
	table.of = self
	table.scale = Vector2.ONE * PX
	table.size = ROOM.get_size()
	table.clip_contents = true
	table.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	table.gui_input.connect(_pointed)
	add_child(table)
	for i in Sorting.HOLES:
		var name := Book.ink(Text.t(row["people"][post.faces[i]]["name"]), 18, UiStyle.INK)
		name.position = (hole(i) + Vector2(3, INNER.y + 1)) * PX
		name.size = Vector2(54, 9) * PX
		name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		name.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(name)
	paper = Paper.new()
	paper.of = self
	paper.size = Vector2(208, 84) * PX
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(paper)
	word = TitleScreen.written(UiStyle.label("", UiStyle.reading(22), UiStyle.CREAM))
	word.position = Vector2(4, 4) * PX
	word.size = Vector2(84, 82) * PX
	word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	word.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	word.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	word.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(word)
	say(row["how"], 4.0)
	_comes()


static func hole(i: int) -> Vector2:
	return HOLE + Vector2(i % ACROSS, i / ACROSS) * STEP


## A word of his, over his head.
func say(text: String, seconds := SAID_S) -> void:
	word.text = Text.t(text)
	_word_left = maxf(seconds, UiStyle.reading_seconds(word.text))


# --- The hands ------------------------------------------------------------------

func _command(event: InputEvent) -> Callable:
	if event.is_action_pressed("interact") or event.is_action_pressed("attack"):
		return _post_it
	for way: String in ["move_left", "move_right", "move_up", "move_down"]:
		if event.is_action_pressed(way):
			return _reach.bind({"move_left": Vector2i.LEFT, "move_right": Vector2i.RIGHT, "move_up": Vector2i.UP, "move_down": Vector2i.DOWN}[way])
	return Callable()


func _reads_at_once() -> bool:
	return true


func _reach(by: Vector2i) -> void:
	var at := Vector2i(chosen % ACROSS, chosen / ACROSS) + by
	_choose(posmod(at.y, Sorting.HOLES / ACROSS) * ACROSS + posmod(at.x, ACROSS))


func _choose(i: int) -> void:
	if i != chosen:
		chosen = i
		Sound.play("ui_tick", true, 1.0, -12.0)


## The mouse looks where it goes, and a click or a finger posts there.
func _pointed(event: InputEvent) -> void:
	if not event is InputEventMouse:
		return
	for i in Sorting.HOLES:
		if Rect2(hole(i), STEP).has_point(event.position):
			_choose(i)
			var click := event as InputEventMouseButton
			if click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
				_post_it()


func _post_it() -> void:
	if doing != READING:
		return
	if chosen in post.wrong:
		Sound.play("ui_deny", true, 1.0, -8.0)
		return
	doing = GOING
	paper.hide()
	Sound.play("whiff", true, 1.2, -8.0)
	_fly(chosen, false, _arrives)


## The letter as it is from afar, over the table to hole `i` or back from it.
func _fly(i: int, back: bool, then: Callable) -> void:
	var from := LIES + Vector2(104, 30)
	var to := hole(i) + Vector2(INNER.x / 2.0, INNER.y - 4.0)
	var way := create_tween()
	way.tween_method(func(far: float) -> void:
		table.flying = from.lerp(to, 1.0 - far if back else far) - Vector2(0, 0.0 if still else sin(far * PI) * 16.0), 0.0, 1.0, WAY_S).set_trans(Tween.TRANS_SINE)
	way.tween_callback(then)


func _arrives() -> void:
	var letter := post.letter()
	if post.post(chosen):
		table.flying = Vector2.INF
		held[chosen].append(papers_of(letter))
		table.hop(chosen)
		_run = _run + 1 if post.worth[-1] == 1.0 else 0
		Sound.play("postmark", true, 1.0, -4.0)
		if _run > 0:
			Sound.play("crystal", false, SCALE[(_run - 1) % SCALE.size()], -12.0)
		him = GLAD
		said = ""
		if letter["to"] == Sorting.YOU:
			say(row["words"]["mine"])
		elif _word_left > 0.0:
			_word_left = minf(_word_left, 0.4)
		_wait(0.35, _comes)
		return
	# They look at it, and they look away.
	_run = 0
	him = WINCE
	Sound.play("ui_deny", true, 0.9, -8.0)
	said = row["people"][post.faces[chosen]]["no"]
	_wait(LOOK_S, func() -> void:
		_fly(chosen, true, func() -> void:
			table.flying = Vector2.INF
			paper.show()
			paper.queue_redraw()
			him = THINKING
			Sound.play("letter_read", true, 1.0, -8.0)
			say(row["people"][letter["to"]]["known"], 5.0)
			doing = READING))


func _wait(seconds: float, then: Callable) -> void:
	var wait := create_tween()
	wait.tween_interval(seconds)
	wait.tween_callback(then)


## The next one out of the sack, or the sack is empty.
func _comes() -> void:
	if post.sorted():
		_all_taken()
		return
	doing = COMING
	since = 0.0
	said = ""
	him = LOOKING
	paper.show()
	paper.queue_redraw()
	Sound.play("letter_read")
	if post.worth.size() == post.letters.size() - 1:
		say(row["words"]["last"])
	var way := create_tween()
	way.tween_method(func(far: float) -> void: paper.position = (Vector2(-230, LIES.y + 20).lerp(LIES, far) if not still else LIES).round() * PX, 0.0, 1.0, 0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	way.tween_callback(func() -> void: doing = READING)


## Nothing left in the sack: each takes theirs.
func _all_taken() -> void:
	doing = TAKEN
	paper.hide()
	him = GLAD
	var out := create_tween()
	out.tween_interval(0.4)
	for i in Sorting.HOLES:
		if not held[i].is_empty():
			out.tween_callback(func() -> void:
				held[i].clear()
				table.hop(i)
				Sound.play("crystal", false, SCALE[mini(i, SCALE.size() - 1)], -12.0))
			out.tween_interval(0.11)
	out.tween_interval(0.7)
	out.tween_callback(close)


func close() -> void:
	super()
	if not _told:
		_told = true
		on_done.call(post.grade() if post.sorted() else Afternoons.MISSED)


func _process(delta: float) -> void:
	if _told:
		return
	since += delta
	if _word_left > 0.0:
		_word_left -= delta
		if _word_left <= 0.0:
			word.text = ""
	if bot and doing == READING and since > 0.7:
		chosen = post.home()
		_post_it()
	_say_keys()
	table.queue_redraw()


func _say_keys() -> void:
	# Esc on a strip of its own: all on one, in French, it lay over the letter's corner.
	var says: Array = ["{key:move_left}/{key:move_right}  whose      {key:interact}  post it", "Esc  leave"] if doing != TAKEN else []
	if str(says) == _keys:
		return
	_keys = str(says)
	if footer != null:
		footer.queue_free()
		footer = null
	if not says.is_empty():
		footer = Control.new()
		footer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for i in says.size():
			footer.add_child(UiStyle.plated_footer(says[i], Vector2(1264, 612 + 48 * i)))
		add_child(footer)


func _hands_changed() -> void:
	_keys = ""


## The paper somebody writes on: always the same.
static func papers_of(letter: Dictionary) -> String:
	return {"neat": "cream", "old": "cream", "bold": "brown", "round": "blue", "clerk": "blue", "scratch": "brown", "sleepy": "cream", "grand": "cream", "child": "brown"}[letter["hand"]]


static func put(onto: CanvasItem, what: String, frame: int, foot: Vector2, tint := Color.WHITE) -> void:
	onto.draw_texture(WorldArt.texture(ART, what, frame), (foot - WorldArt.foot(ART, what)).round(), tint)


## The rack and who is in it, Pip, the sack, the dove.
class Table:
	extends Control

	## Where the letter is between the table and its hole, INF for nowhere.
	var flying := Vector2.INF
	var of: SortingScreen
	var _t := 0.0
	var _hops := {}
	var _faces: Array[Texture2D] = []


	func _ready() -> void:
		for id in of.post.faces:
			_faces.append(WorldArt.texture(SortingScreen.ART, "you") if id == Sorting.YOU else load(Faces.ART % Npcs.by_id(id, GameState.settlement.settlers)["sprite"]))


	## Whoever is in hole `i` is pleased.
	func hop(i: int) -> void:
		_hops[i] = _t


	func _process(delta: float) -> void:
		_t += delta


	func _draw() -> void:
		draw_texture(SortingScreen.ROOM, Vector2.ZERO)
		for i in Sorting.HOLES:
			_hole(i)
		var on := SortingScreen.hole(of.chosen)
		if of.doing != SortingScreen.TAKEN:
			SortingScreen.put(self, "chosen", 0, on)
		SortingScreen.put(self, "pip", of.him, SortingScreen.HIM)
		var left: int = of.post.letters.size() - of.post.worth.size()
		SortingScreen.put(self, "sack", mini(left / 3, 3) if left > 1 else 0, SortingScreen.SACK)
		SortingScreen.put(self, "dove", _steve(), SortingScreen.STEVE)
		if flying != Vector2.INF:
			SortingScreen.put(self, "small_" + SortingScreen.papers_of(of.post.letter()) if not of.post.sorted() else "small_cream", 2, flying)


	func _hole(i: int) -> void:
		var at := SortingScreen.hole(i)
		var up := 0.0
		if _hops.has(i) and not of.still:
			up = roundf(sin(clampf((_t - _hops[i]) / 0.28, 0.0, 1.0) * PI) * 3.0)
		var away: bool = i in of.post.wrong
		# Whoever it is for, once it has been to two others: they can't keep still.
		if of.doing == SortingScreen.READING and of.post.wrong.size() > 1 and i == of.post.home() and fmod(_t, 1.6) < 0.3:
			up = 1.0 if of.still else 2.0
		var tint := SortingScreen.OUT_OF_IT if away else Color.WHITE if i == of.chosen else SortingScreen.OTHERS
		var seen := Rect2(2, 0, SortingScreen.INNER.x, SortingScreen.INNER.y - up)
		# They turn away from what isn't theirs.
		draw_texture_rect_region(_faces[i], Rect2(at + Vector2(0, up), Vector2(-seen.size.x if away else seen.size.x, seen.size.y)), seen, tint)
		for n in of.held[i].size():
			var letter := WorldArt.texture(SortingScreen.ART, "small_" + of.held[i][n], n % 3)
			draw_texture_rect_region(letter, Rect2(at + Vector2(1 + n * 25, SortingScreen.INNER.y - 12), Vector2(34, 12)), Rect2(0, 0, 34, 12))


	## Steve has a life of his own.
	func _steve() -> int:
		if of.still:
			return 0
		var now := fmod(_t, 7.0)
		return 2 if now > 3.0 and now < 3.25 or now > 3.5 and now < 3.75 else 1 if now > 5.2 and now < 6.0 else 0


## The letter in hand.
class Paper:
	extends Control

	var of: SortingScreen


	func _draw() -> void:
		var letter := of.post.letter()
		if letter.is_empty():
			return
		var sheet := WorldArt.texture(SortingScreen.ART, "paper_" + SortingScreen.papers_of(letter))
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * SortingScreen.PX)
		draw_texture(sheet, Vector2(3, 4), Color(0.0, 0.0, 0.0, 0.42))
		draw_texture(sheet, Vector2.ZERO)
		if letter.has("mark"):
			SortingScreen.put(self, "mark_" + letter["mark"], 0, Vector2.ZERO)
		if letter.has("stamp"):
			SortingScreen.put(self, "stamp_" + letter["stamp"], 0, Vector2(176, 6))
			if letter["stamp"] != "goose":
				SortingScreen.put(self, "postmark", 0, Vector2(144, 8))
		draw_set_transform_matrix(Transform2D.IDENTITY)
		Scrawl.write(self, Text.t(letter["says"]), letter["hand"], Rect2(SortingScreen.WORDS.position * SortingScreen.PX, SortingScreen.WORDS.size * SortingScreen.PX))
		if of.said != "":
			Scrawl.write(self, Text.t(of.said), "back", Rect2(SortingScreen.BACK.position * SortingScreen.PX, SortingScreen.BACK.size * SortingScreen.PX))

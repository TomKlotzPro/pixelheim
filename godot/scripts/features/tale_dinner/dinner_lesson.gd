class_name DinnerLesson
extends DinnerStage
## areas: story
## Snikt is taught his manners: he asks, the hero answers one of three, he tries it
## at once and writes it on his slate, in his spelling. Each is kept as it is given
## (SniktDinner.teach), so a lesson left is taken up where it was.

## The slate on the screen, three of its pixels a pixel of the page's, and where
## his lines go on it.
const SLATE_AT := Vector2(908, 96)
const LINES_AT := Vector2(40, 42)
const LINE_H := 42.0
const CHALK := Color("e9e4d6")
const LINE_WIDE := 258.0
## Where the camera looks from him: he stands left of his slate.
const ASIDE := Vector2(32, -6)
## Where the hero stands for it, on his left.
const HERO_AT := Vector2(-26, 4)
## The ways he tries on somebody: on his rock, at his right, or on the hero.
const TRIED_ON := {"knock": "right", "best": "right", "recipe": "right", "more": "right", "knees": "left", "who": "left"}

var _lesson: Dictionary
var _slate: Control


func _open() -> void:
	_begin({SNIKT: get_tree().get_nodes_in_group("npcs").filter(func(one: Npc) -> bool: return one.data["id"] == SniktDinner.WHO)[0]})
	# On top of the rock, as on a peg.
	_hat_at = Vector2(17, -17)
	world.player.gait.halt()
	_lesson = SniktDinner.asks(GameState)
	_draw_slate()
	_acts = [_greet, _ask, _try, _leave]
	_next()


func _school() -> Dictionary:
	return SniktDinner.words()["school"]


func _greet() -> void:
	_look_at(_him().position + ASIDE, CLOSER, TRAVEL)
	# A step aside, or the hero stands before all he does.
	var line := Curve2D.new()
	line.add_point(world.player.position)
	line.add_point(_him().position + HERO_AT)
	_lead(line, _hero_goes, func() -> void:
		world.player.gait.halt()
		world.player.face(Vector2.RIGHT)
		world.player.drawing.play("idle"))
	_tour.tween_interval(TourScene.seconds(TRAVEL))
	_say_at(_him().position, _school()["again" if Tales.told(SniktDinner.ID, GameState) else "begins"], _him())


func _ask() -> void:
	_tell_all_idle()
	var label := world.fx.over(in_lines(_lesson["asks"]), _him().position + Vector2(0, OVER_UP + 10))
	label.process_mode = Node.PROCESS_MODE_ALWAYS
	_shown_now.append(label)
	var wide := 0.0
	var ways: Array = _lesson["ways"]
	for i in ways.size():
		var button := UiStyle.button("%d  %s" % [i + 1, ways[i]["says"]], _answer.bind(i))
		add_child(button)
		_answers.append(button)
		button.reset_size()
		wide += button.size.x + (ANSWERS_APART if i > 0 else 0.0)
	var x := roundf(640 - wide / 2.0)
	for button in _answers:
		button.position = Vector2(x, FOOT - button.size.y)
		x += button.size.x + ANSWERS_APART
	_light(0)
	Screen.hush()


func _tell_all_idle() -> void:
	_looks = "down"
	_drop_held()
	if _hat_off:
		_hat_off = false
		_dress_him("snikt")
	_act_out(_him(), "rest")


func _answer(index: int) -> void:
	for button in _answers:
		button.queue_free()
	_answers.clear()
	given = _lesson["ways"][index]["id"]
	SniktDinner.teach(_lesson, given, GameState)
	_next()


## He writes it down, then does it.
func _try() -> void:
	var way := SniktDinner.way(_lesson, GameState)
	_tour.tween_callback(func() -> void:
		_write()
		Sound.play("letter_read", false, 1.3, -10.0))
	_tour.tween_interval(0.5)
	_looks = TRIED_ON.get(way["id"], "down")
	_tour.tween_callback(_act_out.bind(_him(), "rest"))
	_tell(way["tries"])
	var more := SniktDinner.asks(GameState)
	if not more.is_empty():
		_lesson = more
		_acts.pop_back()
		_acts.append_array([_ask, _try, _leave])


func _leave() -> void:
	_tell_all_idle()
	var said: Variant = _school()["ends_again"] if Tales.told(SniktDinner.ID, GameState) else _school()["ends"]
	for line: String in said if said is Array else [said]:
		_say_at(_him().position, line, _him())


# --- The slate ------------------------------------------------------------------------

func _draw_slate() -> void:
	_slate = Control.new()
	_slate.position = SLATE_AT
	add_child(_slate)
	var picture := TextureRect.new()
	picture.texture = WorldArt.texture(FAMILY, "slate")
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	picture.scale = Vector2.ONE * 3
	_slate.add_child(picture)
	_slate.add_child(UiStyle.label(_school()["title"], 26, CHALK, LINES_AT))
	_write()


## Every line he has, the newest last to come.
func _write() -> void:
	for old in _slate.get_children().slice(2):
		old.queue_free()
	var row := 1
	for lesson: Dictionary in SniktDinner.lessons():
		if SniktDinner.taught(GameState).has(lesson["id"]):
			var line := UiStyle.label("%d. %s" % [row, SniktDinner.way(lesson, GameState)["slate"]], 22, CHALK, LINES_AT + Vector2(0, 12 + LINE_H * row))
			Book.fitted(line, line.text, Vector2(LINE_WIDE, LINE_H), [22, 20, 18, 16])
			# Nobody showed him how to keep a line level.
			line.rotation = [0.0, -0.012, 0.016, -0.02, 0.01, 0.022][row]
			_slate.add_child(line)
			row += 1


func close() -> void:
	if _finish():
		_tell_all_idle()
		_him()._idle(_him().rest_face)
		_shut()

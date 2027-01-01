class_name EnvelopesScreen
extends Screen
## areas: screen story rooms
## The seven envelopes, held like a hand of cards before the thing on somebody's wall
## (BackPay): what it says of itself on a slip of paper, Fenwick's list with those handed
## over crossed out, and one envelope held out with E. A wrong one is told so kindly and
## goes back in the hand; the right one shuts this and somebody comes (EnvelopeTaken).

const PX := Book.PX
## Where the chosen envelope's middle is, how far apart the others lie, how much
## lower each is than the one nearer the middle, and how far the chosen one is up.
const HAND := Vector2(640, 560)
const APART := 132.0
const DROPS := 10.0
const UP := 54.0
const MOVES_S := 0.14
const SLIP_AT := Vector2(355, 36)
const LIST_AT := Vector2(30, 36)
## The list's first line and the next, in its own pixels; the nickname's room on an
## envelope, under the seal.
const FIRST := 62.0
const LINE := 40.0
const NAME := Rect2(18, 96, 210, 56)
## On the slip: the thing itself, and what is written beside it.
const THING := Rect2(22, 14, 172, 166)
const WORDS := Rect2(204, 14, 344, 166)

## The house's letter, and told that its envelope was held out.
var one := {}
var on_right: Callable
var bag: Array = []
var at := 0
var said: Label
var _cards: Array[Control] = []
var _lines := {}
var _moves: Tween


func _open() -> void:
	layer = 5
	_put_hud_aside()
	bag = BackPay.bag(GameState)
	var dusk := ColorRect.new()
	dusk.color = Color(UiStyle.NIGHT, 0.45)
	dusk.position = -offset
	dusk.size = Touch.view_size(self)
	add_child(dusk)
	var slip := _paper("slip", SLIP_AT)
	var thing := _paper(one["piece"], Vector2.ZERO, slip)
	thing.position = (THING.get_center() - thing.size / 2.0).round()
	said = _written(slip, one["read"], WORDS, 26)
	_list()
	for i in bag.size():
		var card := Control.new()
		card.size = Vector2(WorldArt.size(KeptThings.FAMILY, "envelope")) * PX
		_paper("envelope", Vector2.ZERO, card)
		_written(card, bag[i]["nick"], NAME, 26).name = "nick"
		UiStyle.clicks(card, _clicked_card.bind(i))
		add_child(card)
		_cards.append(card)
	add_child(UiStyle.plated_footer("{key:move_left}/{key:move_right}  choose      {key:interact}  hold it out      Esc  put them away", Vector2(1256, 676)))
	_fan(false)


## `piece` of the tale's papers with its corner `at_px`.
func _paper(piece: String, at_px: Vector2, under: Node = self) -> TextureRect:
	var out := TextureRect.new()
	out.texture = WorldArt.texture(KeptThings.FAMILY, piece)
	out.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	out.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	out.size = out.texture.get_size() * PX
	out.position = at_px
	out.mouse_filter = Control.MOUSE_FILTER_IGNORE
	under.add_child(out)
	return out


static func _written(on: Control, text: String, room: Rect2, px: int) -> Label:
	var out := UiStyle.label(text, px, UiStyle.INK)
	out.add_theme_font_override("font", Book.hand())
	out.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	out.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	out.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	out.mouse_filter = Control.MOUSE_FILTER_IGNORE
	on.add_child(out)
	out.position = room.position
	out.size = room.size
	Book.fitted(out, text, room.size, [UiStyle.reading(px), px, px - 2, px - 4, px - 6, px - 8])
	out.size = room.size
	return out


func _tell(line: String) -> void:
	said.text = line
	Book.fitted(said, line, WORDS.size, [UiStyle.reading(26), 26, 24, 22, 20, 18])
	said.size = WORDS.size


## Fenwick's list: the seven, and a stroke of his pen through those who have theirs.
func _list() -> void:
	var paper := _paper("list", LIST_AT)
	_written(paper, Text.t("Owed"), Rect2(20, 14, 236, 40), 26)
	var letters := BackPay.letters()
	for i in letters.size():
		var line := _written(paper, letters[i]["nick"], Rect2(16, FIRST + LINE * i, 244, LINE), 20)
		_lines[letters[i]["id"]] = line
		if BackPay.delivered(letters[i]["id"], GameState):
			line.modulate.a = 0.55
			var stroke := ColorRect.new()
			stroke.color = Color("99403a")
			stroke.size = Vector2(200, 3)
			stroke.position = Vector2(38, FIRST + LINE * (i + 0.5))
			stroke.rotation = [-0.02, 0.03, -0.035, 0.015][i % 4]
			stroke.mouse_filter = Control.MOUSE_FILTER_IGNORE
			paper.add_child(stroke)


## Every envelope to its place in the hand, the chosen one up and over the rest.
func _fan(moves := true) -> void:
	if _moves != null:
		_moves.kill()
	_moves = create_tween().set_parallel()
	for i in _cards.size():
		(_lines[bag[i]["id"]] as Label).add_theme_color_override("font_color", UiStyle.INK if i == at else UiStyle.FADED)
		var off := i - (_cards.size() - 1) / 2.0
		var to := (HAND + Vector2(off * APART, absf(off) * DROPS - (UP if i == at else 0.0)) - _cards[i].size / 2.0).round()
		_cards[i].z_index = 10 if i == at else 9 - absi(i - at)
		# The others keep their names to themselves: they'd be cut by whoever lies on them.
		(_cards[i].get_node("nick") as Label).visible = i == at
		_cards[i].modulate = Color.WHITE if i == at else Color(0.8, 0.76, 0.78)
		if moves and not GameState.settings.reduce_motion:
			_moves.tween_property(_cards[i], "position", to, MOVES_S).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		else:
			_cards[i].position = to
	if not _moves.is_valid() or not moves or GameState.settings.reduce_motion:
		_moves.kill()


func _command(event: InputEvent) -> Callable:
	if event.is_action_pressed("interact") or event.is_action_pressed("attack") or event.is_action_pressed("ui_accept"):
		return _hold_out
	for step: Array in [["move_left", -1], ["move_right", 1]]:
		if event.is_action_pressed(step[0]):
			return _turn_to.bind(posmod(at + int(step[1]), bag.size()))
	return Callable()


func _clicked_card(i: int) -> void:
	if i == at:
		_hold_out()
	else:
		_turn_to(i)


func _turn_to(i: int) -> void:
	at = i
	Sound.play("ui_tick", false, 1.0, -4.0)
	_tell(one["read"])
	_fan()


func _hold_out() -> void:
	if bag[at]["id"] == one["id"]:
		close()
		on_right.call()
		return
	Sound.play("ui_deny", false, 0.8, -6.0)
	_tell(one["other"])
	if not GameState.settings.reduce_motion:
		# A shake of the head.
		var card := _cards[at]
		var x := card.position.x
		var no := create_tween()
		for by: float in [-9.0, 9.0, -5.0, 0.0]:
			no.tween_property(card, "position:x", x + by, 0.06)

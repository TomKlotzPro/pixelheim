class_name CourierPostScreen
extends Screen
## areas: quest story screen +town*
## The courier's own post, out of its sack a card at a time (CourierPost): E puts the one
## just read on the heap and takes the next, Maren's the last; then the sack is empty,
## and there is the village from its hill, as it is this morning (HillScreen). Esc leaves
## it all for the journal, where every card already is.

const AT := Vector2(384, 60)
const SACK := Rect2(14, 444, 318, 282)
const MOUTH := Vector2(170, 490)
const HEAP := Vector2(44, 96)
## A card on the heap: a pixel of its own to one of the screen's.
const READ := 1.0 / 3.0
const FLIGHT := 0.45

var world: World
var cards: Array[Dictionary] = []
var laid: Array[CourierCard] = []
var _sack: TextureRect
var _footer: Control
var _out := false


func _eases_in() -> bool:
	return false


func _open() -> void:
	var ground := dim()
	ground.mouse_filter = Control.MOUSE_FILTER_STOP
	UiStyle.clicks(ground, next)
	add_child(UiStyle.title(CourierPost.data()["title"]))
	_sack = TextureRect.new()
	_sack.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_sack.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sack.position = SACK.position
	_sack.size = SACK.size
	add_child(_sack)
	next()


func next() -> void:
	if _out:
		return
	if laid.size() == cards.size():
		_look_out()
		return
	if not laid.is_empty():
		_flies(laid[-1], HEAP + Vector2(laid.size() % 4 * 9, laid.size() * 7), READ, 0.05 * sin(laid.size() * 2.4))
	var card := CourierCard.new(cards[laid.size()])
	laid.append(card)
	add_child(card)
	_sack.texture = WorldArt.texture("hands_post", "sack", ceili(3.0 * (cards.size() - laid.size()) / cards.size()))
	card.position = MOUTH
	card.scale = Vector2.ONE * 0.1
	_flies(card, AT, 1.0, 0.0)
	Sound.play("ui_page")
	_hands_changed()


func _flies(card: CourierCard, to: Vector2, by: float, turned: float) -> void:
	var still := GameState.settings.reduce_motion
	var flight := card.create_tween().set_parallel().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	for what: Array in [["position", to], ["scale", Vector2.ONE * by], ["rotation", turned]]:
		flight.tween_property(card, NodePath(what[0]), what[1], 0.0 if still else FLIGHT)


## The title's picture comes up over the table, and the table goes from under it.
func _look_out() -> void:
	_out = true
	var hill := HillScreen.new()
	hill.world = world
	world.add_child(hill)
	get_tree().create_timer(HillScreen.OPEN_S).timeout.connect(queue_free)


func _hands_changed() -> void:
	_footer = UiStyle.refooted(self, _footer, "{key:interact}  next card      Esc  close" if laid.size() < cards.size() else "{key:interact}  look outside      Esc  close")


func _command(event: InputEvent) -> Callable:
	return next if event.is_action_pressed("interact") else Callable()

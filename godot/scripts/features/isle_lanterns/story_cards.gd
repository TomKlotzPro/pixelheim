class_name StoryCards
extends Screen
## areas: travel trade story screen
## A word with a seller of the night market: what they ask for over the water,
## and the hero's own deeds held like a hand of cards. Left and right go through
## them, E tells the one held up: it goes across, the seller answers that very
## deed, and two paper lamps by their name say how far it paid. The market
## stays in sight behind, and a great one brings listeners.

## A card, and how many lie side by side, each whole; written large, fewer and wider.
const CARD := Vector2(236, 276)
const SHOWN := 5
const CARD_BIG := Vector2(392, 306)
const SHOWN_BIG := 3
const GAP := 10.0
## The middle of the hand's top edge, and how far the chosen one is held up out of it.
const HELD := Vector2(640, 364)
const LIFT := 26.0
const WINDOW := Rect2(150, 36, 980, 176)
const PX := 4
## The sheet of what is held out, seen close.
const CLOSE := "market_goods"

var world: World
var who := ""
var cards: Array[Dictionary] = []
var at := 0
## "choose", then "said" while an answer stands, then "given" with the thing.
var beat := "choose"
var _rows: Array[Panel] = []
var _words: Label
var _lamps: Array[TextureRect] = []
var _hand := Control.new()
var _keys: PanelContainer
var _after: Array[Dictionary] = []
var _ware: Control
var _glide := 0.0
## The card at the hand's left end, on its way to where `_first` has it.
var _slid := 0.0
var _more: Array[TextureRect] = []


static func before(in_world: World, seller: String) -> StoryCards:
	var out := StoryCards.new()
	out.world = in_world
	out.who = seller
	return out


func _open() -> void:
	layer = 4
	_put_hud_aside()
	var seller := NightMarket.seller(who)
	var panel := PanelContainer.new()
	panel.position = WINDOW.position
	panel.custom_minimum_size = WINDOW.size
	panel.add_theme_stylebox_override("panel", UiStyle.window(18))
	add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	panel.add_child(row)
	row.add_child(_bust(seller["sprite"]))
	_words = UiStyle.label("", UiStyle.reading(20), UiStyle.INK)
	_words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_words.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(_words)
	for i in NightMarket.COSTS:
		var lamp := TextureRect.new()
		lamp.texture = WorldArt.texture(MarketBoats.FAMILY, "lamp")
		lamp.custom_minimum_size = Vector2(WorldArt.size(MarketBoats.FAMILY, "lamp")) * PX
		lamp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lamp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(lamp)
		_lamps.append(lamp)
	var tab := PanelContainer.new()
	tab.add_theme_stylebox_override("panel", UiStyle.tab(true, 8))
	tab.position = WINDOW.position + Vector2(150, -22)
	tab.add_child(UiStyle.strong(seller["name"], 16, UiStyle.plank_ink(true)))
	add_child(tab)
	_hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hand)
	for side: int in 2:
		var arrow := UiStyle.arrow()
		arrow.rotation = PI / 2.0 if side == 0 else -PI / 2.0
		arrow.scale = Vector2.ONE * PX
		arrow.z_index = 30
		_hand.add_child(arrow)
		_more.append(arrow)
	_deal()
	# Their hail the first time; what they ask for always.
	var first := not GameState.has_seen("lanterns:met:" + who)
	GameState.mark_seen("lanterns:met:" + who)
	_say((String(seller["hail"]) + "\n" if first else "") + Text.t("\"%s\"") % seller["ask"] if not cards.is_empty() else NightMarket.word("none"))


## Whoever it is, head and shoulders, as the talk box has them (DialogueBox.bust).
func _bust(sprite: String) -> Control:
	var slot := PanelContainer.new()
	slot.custom_minimum_size = Vector2.ONE * 128
	slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slot.add_theme_stylebox_override("panel", UiStyle.slot())
	var stage := Control.new()
	stage.clip_contents = true
	slot.add_child(stage)
	var art := Figures.villager(sprite)
	var figure := AnimatedSprite2D.new()
	figure.sprite_frames = Figures.frames(art)
	figure.play(Figures.pick(figure.sprite_frames, "idle", "down"))
	var crop := DialogueBox.bust(art)
	figure.scale = Vector2.ONE * 5
	figure.position = Vector2.ONE * 2 - crop.position * 5
	stage.add_child(figure)
	return slot


func _deal() -> void:
	for row in _rows:
		row.queue_free()
	_rows.clear()
	cards.clear()
	for good: String in NightMarket.spare(who, GameState):
		cards.append({"id": good, "ware": true, "card": NightMarket.data()["goods"][good]["name"]})
	cards.append_array(NightMarket.hand(who, GameState))
	at = clampi(at, 0, maxi(0, cards.size() - 1))
	for i in cards.size():
		_rows.append(_card(cards[i]))
		_hand.add_child(_rows[i])
		UiStyle.clicks(_rows[i], _clicked_on.bind(i))
	_glide = at
	_slid = _first()
	_lay()
	_burn(NightMarket.paid(who, GameState) % NightMarket.COSTS)
	_foot()


static func shown() -> int:
	return SHOWN_BIG if GameState.settings.large_text else SHOWN


static func card_size() -> Vector2:
	return CARD_BIG if GameState.settings.large_text else CARD


func _card(deed: Dictionary) -> Panel:
	var size := card_size()
	var card := Panel.new()
	card.size = size
	card.add_theme_stylebox_override("panel", UiStyle.window(14))
	card.add_child(_picture(_ware_art(deed["id"]) if deed.has("ware") else ItemIcons.texture(deed["icon"]),
			Rect2(18, 20, size.x - 36, 64)))
	var line := UiStyle.label(deed["card"], UiStyle.reading(18), UiStyle.INK)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	line.position = Vector2(18, 88)
	card.add_child(line)
	# Once it knows it wraps: before, it is as wide as its whole line.
	line.set_deferred("size", size - Vector2(36, 102))
	return card


static func _picture(art: Texture2D, box: Rect2) -> TextureRect:
	var out := TextureRect.new()
	out.mouse_filter = Control.MOUSE_FILTER_IGNORE
	out.texture = art
	out.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	# Small things stay small: a hat filling the card is a handful of squares.
	var px := clampf(floorf(minf(box.size.x / art.get_width(), box.size.y / art.get_height())), 1.0, 4.0)
	out.size = art.get_size() * px
	out.position = (box.get_center() - out.size / 2.0).round()
	return out


## `good` as it lies on its stall; CLOSE has it as it is held out (tools/hand/market_goods.py),
## but for the carpet, which is big enough already.
static func _ware_art(good: String) -> Texture2D:
	var piece: String = {"moon_tea": "flask", "jar": "jar_storm", "rumour": "scroll"}.get(good, good)
	return WorldArt.texture(MarketBoats.FAMILY, piece)


## The card the hand begins with: the chosen one in its middle, but at either end.
func _first() -> int:
	return clampi(at - shown() / 2, 0, maxi(0, cards.size() - shown()))


## The hand as it is held, every card of it whole: the one chosen up and bright, those
## that don't fit gone past either end, where an arrow says there are more.
func _lay() -> void:
	var size := card_size()
	var ends := (mini(cards.size(), shown()) - 1) / 2.0
	for i in _rows.size():
		var off := i - _slid - ends
		var near := clampf(1.0 - absf(i - _glide), 0.0, 1.0)
		_rows[i].position = (HELD + Vector2(off * (size.x + GAP) - size.x / 2.0, off * off * 3.0 - LIFT * near)).round()
		_rows[i].modulate = Color(0.72, 0.68, 0.74).lerp(Color.WHITE, near)
		_rows[i].modulate.a = clampf(1.0 - (absf(off) - ends) * 3.0, 0.0, 1.0)
		_rows[i].visible = _rows[i].modulate.a > 0.0
	for side in _more.size():
		_more[side].visible = _first() > 0 if side == 0 else _first() + shown() < cards.size()
		# Turned about its top left corner, on the edge of the last card.
		_more[side].position = Vector2(31 if side == 0 else 1249, HELD.y + size.y / 2.0 + (-14 if side == 0 else 14))


func _process(_delta: float) -> void:
	if is_equal_approx(_glide, at) and is_equal_approx(_slid, _first()):
		return
	var still: bool = GameState.settings.reduce_motion
	_glide = float(at) if still else move_toward(lerpf(_glide, at, 0.25), at, 0.01)
	_slid = float(_first()) if still else move_toward(lerpf(_slid, _first(), 0.25), _first(), 0.01)
	_lay()


func _burn(lit: int) -> void:
	for i in _lamps.size():
		_lamps[i].texture = WorldArt.texture(MarketBoats.FAMILY, "lamp", 1 if i < lit else 0)


func _say(words: String) -> void:
	_words.text = words


func _foot() -> void:
	if _keys != null:
		_keys.queue_free()
	_keys = UiStyle.plated_footer("{key:move_left}/{key:move_right}  choose      {key:interact}  tell it      Esc  leave" if beat == "choose" and not cards.is_empty() else "{key:interact}  go on", Vector2(1256, 674))
	_keys.z_index = 40
	add_child(_keys)


func _reads_at_once() -> bool:
	return beat != "choose"


func _command(event: InputEvent) -> Callable:
	var go := event.is_action_pressed("interact") or event.is_action_pressed("ui_accept")
	if beat != "choose":
		var click := event as InputEventMouseButton
		return _go_on if go or (click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT) else Callable()
	if cards.is_empty():
		return close if go else Callable()
	for step: Array in [["move_left", -1], ["move_right", 1]]:
		if event.is_action_pressed(step[0], true):
			return _turn.bind(at + int(step[1]))
	return _tell if go else Callable()


func _turn(to: int) -> void:
	at = posmod(to, cards.size())
	Sound.play("ui_tick")


func _clicked_on(i: int) -> void:
	if beat != "choose":
		_go_on()
	elif i == at:
		_tell()
	else:
		_turn(i)


## The card held up goes across to them.
func _tell() -> void:
	var deed := cards[at]
	if deed.has("ware"):
		NightMarket.put_on(deed["id"], GameState)
		_say(NightMarket.word("again"))
		_deal()
		return
	beat = "said"
	var seller := NightMarket.seller(who)
	var before := NightMarket.paid(who, GameState) % NightMarket.COSTS
	var goods_left := not NightMarket.left(who, GameState).is_empty()
	var good := NightMarket.tell(who, deed, GameState)
	_say(Text.t("\"%s\"") % deed["said"])
	_after.clear()
	if deed.get("lie", false):
		MarketCrowd.laugh(world)
	else:
		if deed.get("great", false):
			MarketCrowd.gather(world)
		var whole := NightMarket.worth(who, deed) == NightMarket.COSTS
		_burn(mini(NightMarket.COSTS, before + NightMarket.worth(who, deed)))
		if goods_left:
			_after.append({"say": Text.t("\"%s\"") % seller["match" if whole else "half"]})
		else:
			_after.append({"say": Text.t("\"%s\"") % NightMarket.word("sold_out")})
		if good != "":
			_after.append({"good": good})
	Sound.play("ui_page")
	var card := _rows[at]
	card.z_index = 30
	if GameState.settings.reduce_motion:
		card.hide()
	else:
		var tween := card.create_tween().set_parallel()
		tween.tween_property(card, "position", Vector2(card.position.x, WINDOW.end.y - 60),
				0.35).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		tween.tween_property(card, "modulate:a", 0.0, 0.3).set_delay(0.12)
	_foot()


func _go_on() -> void:
	if _ware != null:
		_ware.queue_free()
		_ware = null
	_hand.show()
	if _after.is_empty():
		beat = "choose"
		_deal()
		_say(Text.t("\"%s\"") % NightMarket.seller(who)["ask"] if not cards.is_empty() else NightMarket.word("none"))
		return
	var next: Dictionary = _after.pop_front()
	if next.has("say"):
		_say(next["say"])
		return
	# The thing itself, held out over the water.
	var good: String = next["good"]
	var said: Dictionary = NightMarket.data()["goods"][good]
	_say("%s\n%s" % [said["name"], NightMarket.rumour(GameState) if good == "rumour" else said["line"]])
	_hand.hide()
	_ware = Panel.new()
	_ware.size = Vector2(240, 210)
	_ware.position = Vector2(520, 392)
	_ware.add_theme_stylebox_override("panel", UiStyle.window(14))
	_ware.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ware.add_child(_picture(_ware_art(good) if good == "carpet" else WorldArt.texture(CLOSE, good), Rect2(20, 24, 200, 164)))
	add_child(_ware)
	Sound.play("quest_done")
	_burn(NightMarket.COSTS)

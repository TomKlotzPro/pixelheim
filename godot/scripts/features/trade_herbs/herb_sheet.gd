class_name HerbSheet
extends Screen
## areas: trade screen
## Old Hessa's herbarium, a sheet at a time: the plant pressed on her paper with a strip
## across its stem, and under it, in her own hand, what it is, where and when, and her word
## on it. It opens by itself over the field as one is picked, and from the trade's page of
## the notebook. Drawn by tools/hand/herbs.py.

const ART := "herbarium"
const INK := Color("5b3a2e")
## Where her lines go on the sheet, in the art's pixels: one under the other.
const NAME_Y := 135.0
const WORDS := Rect2(9, 141, 114, 26)

var at := ""
## Just pressed: the strip is glued as one looks.
var fresh := false
var _paper: Control
var _footer: Control


func _open() -> void:
	layer = maxi(layer, 4)
	dim(0.66)
	# Whoever was pulling a root in time presses once more.
	if fresh:
		hush()
	_lay()


func _pages() -> Array:
	return Herbs.all().map(func(row: Dictionary) -> String: return row["id"]).filter(func(id: String) -> bool: return Herbs.is_pressed(id, GameState.hero))


func _lay() -> void:
	if _paper != null:
		_paper.queue_free()
	_paper = Control.new()
	var size := Vector2(WorldArt.size(ART, at)) * Book.PX
	_paper.position = ((Vector2(1280, 690) - size) / 2.0).round()
	_paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_paper)
	var under := ColorRect.new()
	under.color = Color(UiStyle.NIGHT, 0.45)
	under.position = Vector2(6, 8)
	under.size = size - Vector2(4, 4)
	_paper.add_child(under)
	_paper.add_child(Book.drawn(WorldArt.texture(ART, at), Vector2.ZERO))
	var find := Catalog.one(Trades.by_id(Herbs.TRADE)["finds"], at)
	var row := Herbs.by_id(at)
	var room := WORDS.size.x * Book.PX
	_paper.add_child(Book.line(find["name"], Vector2(WORDS.get_center().x, NAME_Y), Book.fitting(find["name"], room, [26, 24, 22, 20, 18], true), INK, true, "center"))
	var on := Herbs.pressed_on(at, GameState.hero)
	var large := GameState.settings.large_text
	var words := Book.ink("", 18, INK)
	var said: String = row["where"] + ("" if on < 0 else Text.t(", day %d") % (on + 1)) + ".\n" + find["line"]
	words.add_theme_constant_override("line_spacing", 1)
	_paper.add_child(words)
	Book.fitted(words, said, WORDS.size * Book.PX, [20, 18, 17, 16] if large else [18, 17, 16])
	Book.write(words, [WORDS.position.x, WORDS.position.y, WORDS.size.x, WORDS.size.y], "center")
	words.text = said
	_say_keys()
	if fresh and not GameState.settings.reduce_motion:
		_paper.pivot_offset = size / 2.0
		_paper.scale = Vector2.ONE * 1.12
		_paper.rotation = 0.05
		var down := _paper.create_tween().set_parallel()
		down.tween_property(_paper, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		down.tween_property(_paper, "rotation", 0.0, 0.22)
		down.chain().tween_callback(Sound.play.bind("postmark", true, 1.3, -6.0))
	fresh = false


func _say_keys() -> void:
	if _footer != null:
		_footer.queue_free()
	_footer = UiStyle.screen_footer(("{key:move_left}/{key:move_right}  leaf through      " if _pages().size() > 1 else "") + "Esc  close")
	add_child(_footer)


func _hands_changed() -> void:
	_say_keys()


func _command(event: InputEvent) -> Callable:
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		return close
	for way: Array in [["move_left", -1], ["move_right", 1]]:
		if event.is_action_pressed(way[0]) and _pages().size() > 1:
			return _leaf.bind(way[1])
	return Callable()


func _leaf(by: int) -> void:
	var pages := _pages()
	at = pages[wrapi(pages.find(at) + by, 0, pages.size())]
	Sound.play("ui_page")
	_lay()

class_name PostcardScreen
extends Screen
## areas: screen
## A picture just taken, on the courier's table, made a postcard (Postcard): the frame chosen with left and right and
## kept for the next one, a line written by hand on its foot, and E hands it to the player as a picture to send
## (Postcards.send). The game itself sends nothing anywhere. After the last of the five places, the Post's own card.

## The card on the table: half the size it is saved in.
const CARD := Rect2(190, 24, 900, 600)
const SAID_Y := 634.0
const FLIGHT := 0.45

var picture: Image
## Where it stood in the viewfinder.
var from := Rect2()
## The Post's thank-you card, not the hero's own.
var thanks := false
var card: Postcard
var frames: Array[String] = []
## What is written on it by hand, "" for the line that comes by itself.
var words := ""
var field: LineEdit
var status: Label
## The file it was handed over as, "" until then and once it is changed.
var sent := ""
var map_id := ""
var day := 0
var _view: SubViewport
var _laid: TextureRect
var _shadow: ColorRect
var _footer: Control
var _thanked := false


func _eases_in() -> bool:
	return false


func _open() -> void:
	layer = 5
	dim()
	map_id = GameState.world.map_id
	day = Gathering.day_of(GameState.world.steps) + 1
	frames = Postcards.frames(GameState.has_seen(Crowning.CROWNED))
	card = Postcard.new()
	card.picture = ImageTexture.create_from_image(picture)
	card.greeting = Text.t("Greetings from")
	card.frame = GameState.settings.postcard_frame if GameState.settings.postcard_frame in frames else frames[0]
	card.place = Catalog.place_name(map_id)
	card.country = Country.over(map_id, GameState.settlement)
	card.stamp = Postcards.stamp(GameState.settlement)
	var time := DayNight.clock(GameState.world.steps)
	card.struck = [Text.t("Day %d") % day, "%02d:%02d" % [time.x, time.y]]
	card.line = Postcards.line(map_id, day, time.x)
	if thanks:
		card.frame = "plain"
		card.place = Postcards.thanks()["name"]
		card.country = Postcards.thanks()["sender"]
		card.line = Postcards.thanks()["say"]
		card.stamp = Vector2i.ZERO
	# In a view of its own, larger than the screen: what must fit there is `_laid`.
	card.set_meta(Layout.DECOR, true)
	_view = SubViewport.new()
	_view.size = Postcards.SIZE
	_view.transparent_bg = true
	_view.disable_3d = true
	_view.add_child(card)
	add_child(_view)
	_shadow = ColorRect.new()
	_shadow.color = Color(UiStyle.NIGHT, 0.45)
	add_child(_shadow)
	_laid = TextureRect.new()
	_laid.texture = _view.get_texture()
	_laid.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_laid.size = CARD.size
	_laid.pivot_offset = CARD.size / 2.0
	_laid.gui_input.connect(_touched)
	add_child(_laid)
	status = UiStyle.label("", 16, UiStyle.CREAM, Vector2(0, SAID_Y))
	status.size.x = 1280
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(status)
	_say_keys()
	_redraw()
	_land()
	if thanks:
		Postcards.keep(await _whole(), Postcards.THANKS)


func _redraw() -> void:
	sent = ""
	status.text = ""
	card.restyle()
	_view.render_target_update_mode = SubViewport.UPDATE_ONCE


## From where the picture was in the viewfinder, up, over and down on the table; a blink of white first.
func _land() -> void:
	_lie(1.0)
	if from.has_area() and not GameState.settings.reduce_motion:
		_lie(0.0)
		create_tween().tween_method(_lie, 0.0, 1.0, FLIGHT).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	if from.has_area() and GameState.settings.flashes and not GameState.settings.reduce_motion:
		var blink := ColorRect.new()
		blink.color = Color(1, 1, 1, 0.85)
		blink.position = -offset
		blink.size = Touch.view_size(self)
		blink.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(blink)
		var out := create_tween()
		out.tween_property(blink, "color:a", 0.0, 0.28)
		out.tween_callback(blink.queue_free)


func _lie(along: float) -> void:
	var up := sin(along * PI)
	var start := from.get_center() - CARD.size / 2.0
	_laid.position = start.lerp(CARD.position, along) - Vector2(0, 26.0 * up)
	_laid.rotation = -0.05 * up
	_laid.scale = Vector2.ONE * (1.0 + 0.05 * up)
	_shadow.position = CARD.position + Vector2(8, 10) + Vector2(16, 30) * up
	_shadow.size = CARD.size


func _say_keys() -> void:
	if _footer != null:
		_footer.queue_free()
	var turning := "" if thanks else "{key:move_left}/{key:move_right}  border      {key:write}  write a line      "
	_footer = UiStyle.screen_footer("Enter  done" if field != null else turning + "{key:interact}  save it      Esc  close")
	add_child(_footer)


func _hands_changed() -> void:
	_say_keys()


func _tap_actions() -> Array[Dictionary]:
	return [] if thanks else [{"label": "Write", "call": write}]


func _command(event: InputEvent) -> Callable:
	if field != null:
		# The keys write; what comes here (a pad's A, Esc) is the end of it.
		return _written if event.is_action_pressed("interact") or _closes_on(event) else Callable()
	if event.is_action_pressed("interact"):
		return send
	if thanks:
		return Callable()
	for by: int in [-1, 1]:
		if event.is_action_pressed("move_left" if by < 0 else "move_right"):
			return turn.bind(by)
	return write if Controls.own_pressed(event, "write") else Callable()


## A click on its foot writes there; on its left or right half, another frame.
func _touched(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click == null or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT or thanks or field != null:
		return
	if click.position.y > (Postcard.window().end.y) * 2.0:
		write()
	else:
		turn(-1 if click.position.x < CARD.size.x / 2.0 else 1)


func turn(by: int) -> void:
	card.frame = frames[wrapi(frames.find(card.frame) + by, 0, frames.size())]
	GameState.settings.postcard_frame = card.frame
	GameState.settings.save_file()
	Sound.play("ui_page")
	_redraw()


# ---- its line ----------------------------------------------------------------------------

func write() -> void:
	field = LineEdit.new()
	field.max_length = Postcards.LINE_MOST
	field.text = words
	field.placeholder_text = card.line
	field.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	field.context_menu_enabled = false
	for state: String in ["normal", "focus", "read_only"]:
		field.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	var ink: Color = Postcard.INKS[card.frame]
	field.add_theme_font_override("font", Book.hand())
	for color: String in ["font_color", "font_selected_color", "caret_color"]:
		field.add_theme_color_override(color, ink)
	field.add_theme_color_override("font_placeholder_color", Color(ink, 0.5))
	field.add_theme_color_override("selection_color", Color(ink, 0.18))
	field.text_changed.connect(func(_text: String) -> void: _fit_field())
	field.text_submitted.connect(func(_text: String) -> void: _written())
	field.focus_exited.connect(_written)
	_fit_field()
	add_child(field)
	card.line = ""
	field.grab_focus()
	_say_keys()
	_redraw()


## As its words will stand on the card.
func _fit_field() -> void:
	var px := Postcard.line_size(field.text if field.text != "" else field.placeholder_text) / 2
	field.add_theme_font_size_override("font_size", px)
	var line := Postcard.LINE
	field.position = CARD.position + line.position * 2.0
	field.size = line.size * 2.0


func _written() -> void:
	if field == null:
		return
	var over := field
	field = null
	words = over.text.strip_edges()
	card.line = words if words != "" else over.placeholder_text
	over.queue_free()
	Sound.play("ui_page")
	_say_keys()
	_redraw()


# ---- sent --------------------------------------------------------------------------------

## The card as it is, all of its pixels (blank where nothing is drawn, in a quiet run).
func _whole() -> Image:
	await DesktopLook.drawn(self)
	var whole: Image = null if DisplayServer.get_name() == "headless" else _view.get_texture().get_image()
	if whole == null:
		return Image.create_empty(Postcards.SIZE.x, Postcards.SIZE.y, false, Image.FORMAT_RGB8)
	whole.convert(Image.FORMAT_RGB8)
	return whole


## E: a picture in the player's hands, and kept on the board; pressed again on the same card, nothing more.
func send() -> void:
	if sent != "":
		return
	var file := "pixelheim-the-post.png" if thanks else Postcards.file_name(map_id, day)
	sent = file
	var whole := await _whole()
	sent = Postcards.send(whole, file)
	if sent == "":
		status.text = Text.t("It couldn't be saved here.")
	elif OS.has_feature("web"):
		status.text = Text.t("Downloaded: %s") % sent
	else:
		status.text = Text.t("In your Pictures, in the Pixelheim folder: %s") % sent
	Sound.play("postmark" if sent != "" else "ui_deny")
	if not thanks:
		Postcards.keep(whole)
		_thanked = Postcards.thanked(GameState, map_id) or _thanked


func close() -> void:
	if _thanked:
		var word := PostcardScreen.new()
		word.thanks = true
		word.picture = Postcard.art("painting").get_image()
		get_parent().add_child(word)
	super()

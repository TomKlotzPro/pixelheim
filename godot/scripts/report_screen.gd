class_name ReportScreen
extends Screen
## areas: screen
## A word to whoever makes the game, from the pause menu: on the courier's own
## paper, signed by the hero. The browser posts it to a mail service (KEY) with
## the note that brings the moment back (ProblemNote); where it can't, the
## whole of it is copied, to paste in a message. Nothing leaves before Enter.

const URL := "https://api.web3forms.com/submit"
## Our letter box at that service. It is made to be public: all it can do is
## write to the one who asked for it. Without one nothing is sent, all is copied.
# shortcut: the installed game copies too, the service takes browsers alone;
# give it an answer of its own once people play that one.
const KEY := "d3d0ddc8-3370-4229-b70a-e5e2caa1d0b2"
const SHEET := Rect2(100, 40, 226, 132)
## The burnt corner of the sheet, kept out of what repeats along its foot.
const BURN := 20
const LEFT := 114.0
const RIGHT := 312.0
const WAIT_MS := 15000

var paper := BookSheet.of("letters")
var page: Control
var field: TextEdit
var send: Button
var word: Label
## How the letter leaves: called with its body, it ends on `answered`.
var post := _post
var _posted: JavaScriptObject
var _on_its_way := false


func _open() -> void:
	layer = 6
	dim(0.85)
	page = Control.new()
	add_child(page)
	paper.stretch(page, "letters/sheet", SHEET.position, SHEET.size.x, SHEET.size.y).set_patch_margin(SIDE_RIGHT, BURN)
	BookSheet.say(page, Text.t("Tell us everything"), Vector2(LEFT, 55), 28, UiStyle.INK, true)
	paper.stamp(page, "shared/postage", [RIGHT - 24, 46])
	field = TextEdit.new()
	field.position = Vector2(LEFT - 1, 67) * Book.PX
	field.size = Vector2(RIGHT - LEFT, 72) * Book.PX
	field.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	field.placeholder_text = Text.t("What is stuck, what is odd, what you loved...")
	field.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	field.context_menu_enabled = false
	field.add_theme_font_override("font", Book.hand())
	field.add_theme_font_size_override("font_size", 24)
	for state: String in ["normal", "focus", "read_only"]:
		field.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	for ink: String in ["font_color", "font_readonly_color"]:
		field.add_theme_color_override(ink, UiStyle.INK)
	field.add_theme_color_override("font_placeholder_color", UiStyle.FADED)
	field.add_theme_color_override("caret_color", UiStyle.LAMP)
	page.add_child(field)
	field.grab_focus.call_deferred()
	BookSheet.say(page, GameState.hero.hero_name, Vector2(RIGHT, 142), 26, UiStyle.LAMP, true, "right")
	paper.stamp(page, "letters/flourish", [RIGHT, 143])
	word = Book.ink("", 18, UiStyle.FADED)
	word.position = Vector2(LEFT, 152) * Book.PX
	word.size = Vector2(RIGHT - LEFT - 20, 14) * Book.PX
	word.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(word)
	_say("Your place in the game and your hero go with it.", UiStyle.FADED)
	_offer("Send", "Enter", leave)
	add_child(UiStyle.screen_footer("Esc  close"))


## The one thing to press now, under the sheet.
func _offer(text: String, key: String, act: Callable) -> void:
	if send != null:
		send.queue_free()
	send = UiStyle.button(Text.t(text), act, key)
	send.resized.connect(func() -> void: send.position = Vector2(roundf(640.0 - send.size.x / 2.0), SHEET.end.y * Book.PX + 20))
	add_child(send)


func _say(text: String, color: Color) -> void:
	word.text = Text.t(text)
	word.add_theme_color_override("font_color", color)


## Enter sends (Shift+Enter is a new line): the field would keep it.
func _input(event: InputEvent) -> void:
	super(event)
	var key := event as InputEventKey
	if key != null and on_top() and key.keycode in [KEY_ENTER, KEY_KP_ENTER] and not key.shift_pressed:
		get_viewport().set_input_as_handled()
		if key.pressed and not key.echo:
			send.pressed.emit()


func leave() -> void:
	if _on_its_way:
		return
	if field.text.strip_edges() == "":
		_say("Write a word first.", UiStyle.LAMP)
		return
	_on_its_way = true
	field.editable = false
	_say("On its way...", UiStyle.FADED)
	post.call(JSON.stringify({
		"access_key": KEY,
		"from_name": "Pixelheim",
		"subject": " ".join(["Pixelheim", SaveCodec.game_version(), GameState.hero.hero_name]),
		"message": ProblemNote.text(field.text.strip_edges()),
	}))


func _post(body: String) -> void:
	if KEY == "" or not OS.has_feature("web"):
		answered(false)
		return
	_posted = JavaScriptBridge.create_callback(func(args: Array) -> void: answered(bool(args[0])))
	JavaScriptBridge.get_interface("window").pixelheimPosted = _posted
	JavaScriptBridge.eval("""(async () => {
		let went = false;
		try {
			const kind = {'Content-Type': 'application/json', 'Accept': 'application/json'};
			went = (await fetch(%s, {method: 'POST', headers: kind, body: %s, signal: AbortSignal.timeout(%d)})).ok;
		} catch (error) {}
		window.pixelheimPosted(went);
	})()""" % [JSON.stringify(URL), JSON.stringify(body), WAIT_MS], true)


## Whether the letter `went`: its stamp is struck, or it is copied for the
## player to send themselves.
func answered(went: bool) -> void:
	if went:
		paper.stamp(page, "letters/cancel_1", [RIGHT - 24, 46])
		_say("It's gone. Thank you!", UiStyle.GAIN)
	else:
		DisplayServer.clipboard_set(ProblemNote.text(field.text.strip_edges()))
		_say("Copied, your hero inside. Paste it in a message to whoever gave you the game.", UiStyle.LAMP)
	Sound.play("ui_confirm" if went else "ui_page")
	_offer("Close", "Enter", close)

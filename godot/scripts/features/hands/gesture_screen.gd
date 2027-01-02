class_name GestureScreen
extends Screen
## areas: screen town quest
## One gesture of a trade, seen from close by: a picture drawn on its own pixels (`stage`),
## the word of whoever stands there (`say`), the keys that serve at that moment (`_keys_now`),
## the mouse or a finger on the picture itself (`_touched`), and the harness's hand (`bot`).
## What it came to (`_grade`, in Afternoons' grades) is told once, as it closes: MISSED when
## it was left with Esc, and then nothing of it is kept. ForgeScreen was the first of them.

const PX := Book.PX
const ARM_SHADER := preload("res://shaders/worn.gdshader")
## The tones an arm is drawn in, dark to light (reaping.py's CLOTH and SKIN): nothing else is painted in them.
const ARM_TONES: Array[String] = ["571b3f", "8b354d", "c35056", "e1796a", "f8ac8d", "7a3845", "b0624c", "dc9566", "f6c495", "ffe3c2"]
## How long a word stays that is soon read.
const SAID_S := 1.8

## Told how it went, as it closes.
var on_done: Callable
## The harness plays it.
var bot := false
## At the bench (BenchScreen): the recipe this makes, and what was chosen for it (Trades.picks).
var entry := {}
var picks := {}
## Reduce motion.
var still := false
## The picture, in its own pixels: what it is made of are its children.
var stage: Control
var word: Label
var footer: Control
var _word_left := 0.0
var _keys := ""
var _told := false


## The picture's ground laid, `of` its own pixels; the word goes on `said`, in those too.
func _lay(of: Vector2, said: Rect2) -> void:
	layer = 6
	still = GameState.settings.reduce_motion
	_put_hud_aside()
	_show_floats(false)
	var behind := ColorRect.new()
	behind.color = UiStyle.NIGHT
	behind.position = -offset
	behind.size = Touch.view_size(self)
	add_child(behind)
	stage = Control.new()
	stage.scale = Vector2.ONE * PX
	stage.size = of
	stage.clip_contents = true
	stage.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stage.gui_input.connect(_clicked_on)
	add_child(stage)
	word = TitleScreen.written(UiStyle.label("", UiStyle.reading(24), UiStyle.CREAM))
	word.position = said.position * PX
	word.size = said.size * PX
	word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	word.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	word.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	word.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(word)


## One more piece of the picture, over those before it.
func _put_on(part: CanvasItem) -> void:
	if part is Control:
		part.mouse_filter = Control.MOUSE_FILTER_IGNORE
		part.size = stage.size
	stage.add_child(part)


## The arms of whoever plays, in what they wear (HeroArt.arm): for the part that draws them, with whatever
## else is in it. `dusk`, 0 to 1: how little light there is.
static func arms(dusk := 0.0) -> ShaderMaterial:
	var shade := ShaderMaterial.new()
	shade.shader = ARM_SHADER
	shade.set_shader_parameter("drawn", _as_shown(ARM_TONES))
	shade.set_shader_parameter("worn", _as_shown(Array(HeroArt.arm(GameState.upkeep.hero_clad())).map(func(tone: Color) -> Color: return tone.lerp(UiStyle.NIGHT, dusk))))
	return shade


## As the screen shows them, whatever canvas they are drawn on (linear.gdshaderinc).
static func _as_shown(of: Array) -> PackedVector3Array:
	return PackedVector3Array(of.map(func(tone: Variant) -> Vector3: return Vector3(Color(tone).r, Color(tone).g, Color(tone).b)))


## A word of theirs, by their side.
func say(text: String, seconds := SAID_S) -> void:
	word.text = text
	_word_left = maxf(seconds, UiStyle.reading_seconds(text))


## `what` of the sheet `art`, its `frame` drawn on `onto` with its foot on `foot`.
static func piece_on(onto: CanvasItem, art: String, what: String, frame: int, foot: Vector2, tint := Color.WHITE) -> void:
	onto.draw_texture(WorldArt.texture(art, what, frame), (foot - WorldArt.foot(art, what)).round(), tint)


## Where a row that shows `places` of its `many` begins, and did at `first`: it goes along with the keys,
## `ahead` of the hand, and stays still under a finger, which would have the neighbour the second time.
static func row_from(first: int, under: int, many: int, places: int, ahead: int) -> int:
	return clampi(clampi(first, under + ahead - places + 1, under - ahead), 0, maxi(0, many - places))


## At an end of a row there is more of: a small mark, its point at `at`.
static func more_on(onto: CanvasItem, at: Vector2, way: int) -> void:
	for i in 3:
		onto.draw_rect(Rect2(at + Vector2(-i * way, -i - 1), Vector2(1, i * 2 + 3)), Color("3a2230"))
		onto.draw_rect(Rect2(at + Vector2(-i * way, -i), Vector2(1, i * 2 + 1)), Color("ffe08a"))


# --- What each gesture says of itself -------------------------------------------

## The picture by itself, `delta` seconds on: what moves, what is waited for.
func _going(_delta: float) -> void:
	pass


## The keys that serve now, as a footer says them.
func _keys_now() -> String:
	return "Esc  leave"


## The mouse or a finger at `at`, in the picture's pixels.
func _touched(_at: Vector2) -> void:
	pass


## What it came to, in Afternoons' grades; MISSED while it isn't done.
func _grade() -> int:
	return Afternoons.MISSED


# --- The frame ------------------------------------------------------------------

## A gesture falls as its key does.
func _reads_at_once() -> bool:
	return true


func _clicked_on(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
		_touched(click.position)


func _process(delta: float) -> void:
	if _told:
		return
	if _word_left > 0.0:
		_word_left -= delta
		if _word_left <= 0.0:
			word.text = ""
	_going(delta)
	var says := _keys_now()
	if says == _keys:
		return
	_keys = says
	if footer != null:
		footer.queue_free()
	footer = UiStyle.plated_footer(says, Vector2(1264, 660)) if says != "" else null
	if footer != null:
		add_child(footer)


func _hands_changed() -> void:
	_keys = ""


func close() -> void:
	super()
	if not _told:
		_told = true
		on_done.call(_grade())

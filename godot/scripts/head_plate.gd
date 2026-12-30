class_name HeadPlate
extends PanelContainer
## areas: story field screen
## A line on a small plate over somebody's head: no box and no key, the hero
## walks on under it. Bram talks so on the way (CompanionTalk), and whoever is
## on the crown's roads (SafeRoads).

## The plate's widest, and how far over their head its foot stands.
const WIDE := 300.0
const OVER := 8.0

var world: World
var _words: Label
var _left := 0.0


func _ready() -> void:
	add_theme_stylebox_override("panel", UiStyle.plate(10))
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_words = UiStyle.plate_text("")
	_words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_words)
	visible = false


## `line` over `head` (somebody's figure, in the world), for as long as it
## takes to read.
func put(line: String, head: Rect2) -> void:
	_left = UiStyle.reading_seconds(line)
	UiStyle.sized(_words, UiStyle.reading(16))
	_words.text = line
	var wide := _words.get_theme_font("font").get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, _words.get_theme_font_size("font_size")).x
	# As many lines as it needs, about as long as each other: no last word alone.
	var most := WIDE * (1.4 if GameState.settings.large_text else 1.0)
	var lines := ceilf(wide / (most * 0.9))
	_words.custom_minimum_size.x = ceilf(wide) + 2.0 if lines <= 1.0 else minf(ceilf(wide / lines * 1.2), most)
	visible = true
	stand(head)


## Over `head`, or under their feet when the hero stands there; on the screen.
func stand(head: Rect2) -> void:
	# Free to shrink: a wrapped label measures itself tall for a frame.
	reset_size()
	var them := world.hud.to_screen(head)
	var at := Vector2(them.get_center().x - size.x / 2.0, them.position.y - OVER - size.y)
	if Rect2(at, size).intersects(world.hud.hero_on_screen()):
		at.y = them.end.y + OVER
	at.x = clampf(at.x, 8.0, 1272.0 - size.x)
	at.y = clampf(at.y, 8.0, world.hud.dock.top() - size.y - 8.0)
	# Never over the quest's line: past its end while that is over them still,
	# else under it.
	var quest := world.hud.next_rect()
	if Rect2(at, size).intersects(quest):
		if quest.end.x + OVER < them.get_center().x:
			at.x = quest.end.x + OVER
		else:
			at.y = quest.end.y + OVER
	position = at.round()


## `delta` seconds more of it read: whether its time is up.
func run_out(delta: float) -> bool:
	_left -= delta
	return _left <= 0.0

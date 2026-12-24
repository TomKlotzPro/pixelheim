class_name CompanionPlate
extends PanelContainer
## areas: screen combat
## The companion's plate at the top left of the HUD: his name and a small
## bar, red as the hero's own is; grey and filling while he sits a knock
## out. Small on purpose: he never dies, so it is a glance, not a worry.

const BAR := Vector2(72, 8)
const SITTING: Array[Color] = [Color("8a8496"), Color("b9b3c6")]

var _name: Label
var _trough: ColorRect
var _fill: ColorRect
var _shine: ColorRect
## What it shows now, so a frame that changes nothing lays nothing out.
var _shown := []


func _ready() -> void:
	add_theme_stylebox_override("panel", UiStyle.plate(10))
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(row)
	_name = UiStyle.strong("", 12, UiStyle.CREAM)
	row.add_child(_name)
	_trough = _rect(BAR, UiStyle.NIGHT)
	_trough.custom_minimum_size = BAR
	_trough.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_trough)
	_fill = _rect(BAR - Vector2(2, 2), Color.WHITE)
	_fill.position = Vector2.ONE
	_trough.add_child(_fill)
	_shine = _rect(Vector2(BAR.x, 2), Color.WHITE)
	_fill.add_child(_shine)


static func _rect(size_of: Vector2, color: Color) -> ColorRect:
	var rect := ColorRect.new()
	rect.size = size_of
	rect.color = color
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect


## `who` as they are now: the name in the reading size (Large reading text
## may change under it), the bar at their health or at how long they sit yet.
func show_of(who: Companion) -> void:
	var fill := roundf((BAR.x - 2.0) * who.share())
	var now := [who.called, UiStyle.reading(12), who.down(), fill]
	if now == _shown:
		return
	_shown = now
	_name.text = who.called
	UiStyle.sized(_name, UiStyle.reading(12), true)
	var colors: Array = SITTING if who.down() else HudDock.BARS["hp"]
	_fill.size.x = fill
	_shine.size.x = fill
	_fill.color = colors[0]
	_shine.color = colors[1]
	reset_size()

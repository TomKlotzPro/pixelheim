class_name CompanionPlate
extends HBoxContainer
## areas: screen combat
## The companion's line over the hero's tubes (HudCorner.company): his name and
## a small tube, red as the hero's own is; grey and filling while he sits a
## knock out. Their animal's has its head before its name, and its level.
## Small on purpose: neither ever dies, so it is a glance, not a worry.

## About how tall a head stands before its name, in whole pixels of the art.
const HEAD := 24.0

var _head: TextureRect
var _name: Label
var _tube: HudArt.Tube
## What it shows now, so a frame that changes nothing lays nothing out.
var _shown := []


func _ready() -> void:
	add_theme_constant_override("separation", 6)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_head = TextureRect.new()
	_head.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_head.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_head.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_head.hide()
	add_child(_head)
	_name = HudArt.figure(Rect2(), HudArt.ON_BRASS, HudDock.PRINT)
	add_child(_name)
	_tube = HudArt.Tube.new("friend", "hp_friend")
	_tube.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	add_child(_tube)


## `who` as they are now: the name in the reading size (Large reading text
## may change under it), the tube at their health or at how long they sit yet.
func show_of(who: Companion) -> void:
	var filled := HudArt.Tube.level(who.share(), _tube.room.size.x)
	var now := [who.title(), who.head(), GameState.settings.large_text, who.down(), filled]
	if now == _shown:
		return
	_shown = now
	_name.text = who.title()
	_head.texture = who.head()
	_head.visible = _head.texture != null
	if _head.visible:
		_head.custom_minimum_size = _head.texture.get_size() * maxf(1.0, roundf(HEAD / _head.texture.get_height()))
	_name.add_theme_font_size_override("font_size", UiStyle.TEXT if GameState.settings.large_text else HudArt.FIGURE)
	_tube.hold("rest_friend" if who.down() else "hp_friend")
	_tube.show_share(who.share())

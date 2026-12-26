class_name CompanionPlate
extends HBoxContainer
## areas: screen combat
## The companion's line over the hero's tubes (HudCorner.company): his name and
## a small tube, red as the hero's own is; grey and filling while he sits a
## knock out. Small on purpose: he never dies, so it is a glance, not a worry.

var _name: Label
var _tube: HudArt.Tube
## What it shows now, so a frame that changes nothing lays nothing out.
var _shown := []


func _ready() -> void:
	add_theme_constant_override("separation", 6)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_name = HudArt.figure(Rect2(), HudArt.ON_BRASS, HudDock.PRINT)
	add_child(_name)
	_tube = HudArt.Tube.new("friend", "hp_friend")
	_tube.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	add_child(_tube)


## `who` as they are now: the name in the reading size (Large reading text
## may change under it), the tube at their health or at how long they sit yet.
func show_of(who: Companion) -> void:
	var filled := HudArt.Tube.level(who.share(), _tube.room.size.x)
	var now := [who.called, GameState.settings.large_text, who.down(), filled]
	if now == _shown:
		return
	_shown = now
	_name.text = who.called
	_name.add_theme_font_size_override("font_size", UiStyle.TEXT if GameState.settings.large_text else HudArt.FIGURE)
	_tube.hold("rest_friend" if who.down() else "hp_friend")
	_tube.show_share(who.share())

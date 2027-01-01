class_name HudAnimal
extends TextureButton
## areas: screen town combat
## The animal beside the hero, in a small medallion of its own at the right of
## their tubes (HudCorner): its face, its health in the groove round it, grey
## while it lies there and filling till it is up, and its level in red wax. A
## click or a tap opens its page (AnimalScreen).

## Where it stands by the hero's corner, over the screen's foot; how wide it is
## and how many of its own pixels show of its face, in the art's own, two of the
## canvas's each.
const AT := Vector2(8, 74)
const ACROSS := 34
const FACE := 23
const PX := 2.0
const LIES := Color(0.72, 0.7, 0.74)

var dock: HudDock
var _face: TextureRect
var _groove: TextureRect
var _level: Label
## What it shows now, so a frame that changes nothing lays nothing out.
var _shown := []


func _init(of: HudDock) -> void:
	dock = of
	size = Vector2.ONE * ACROSS * PX
	hide()


func _ready() -> void:
	dock.speaks(self)
	focus_mode = FOCUS_NONE
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	# As it is let go: opened at the press, the page took the same finger for a
	# press of its own, on whatever was sliding in under it.
	pressed.connect(func() -> void: dock.world.screens.open_screen("animal"))
	add_child(HudArt.piece("animal_well"))
	_face = TextureRect.new()
	_face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_face.position = Vector2.ONE * (ACROSS - FACE) * PX / 2.0
	_face.scale = Vector2.ONE * PX
	add_child(_face)
	var medal := HudArt.piece("animal_medal")
	add_child(medal)
	mouse_entered.connect(func() -> void: medal.modulate = Color(1.2, 1.15, 1.0))
	mouse_exited.connect(func() -> void: medal.modulate = Color.WHITE)
	_groove = HudArt.piece("animal_hp")
	var fills := ShaderMaterial.new()
	fills.shader = preload("res://shaders/groove.gdshader")
	fills.set_shader_parameter("across", float(ACROSS))
	_groove.material = fills
	add_child(_groove)
	add_child(HudArt.piece("animal_seal", Vector2(-6, 42)))
	_level = HudArt.figure(Rect2(-6, 41, 28, 28), HudArt.ON_BRASS, Color("5a180e"))
	add_child(_level)


## `who` as it is now, or nobody.
func show_of(who: Pet) -> void:
	var now := []
	if who != null:
		var mine := Pets.kept(GameState.settlement, who.id)
		now = [who.id, who.age, mine["coat"], who.called, int(mine["xp"]), who.down(), snappedf(who.share(), 0.01)]
	if now == _shown:
		return
	_shown = now
	visible = who != null
	if who == null:
		return
	var learnt := Pets.learnt(now[4])
	_face.texture = AnimalScreen.face(who.id, who.age, now[2], FACE)
	_face.modulate = LIES if who.down() else Color.WHITE
	_groove.texture = HudArt.texture("animal_rest" if who.down() else "animal_hp")
	(_groove.material as ShaderMaterial).set_shader_parameter("share", now[6])
	_level.text = str(learnt["level"])
	set_meta("slip", [who.called, "%s · %s" % [Text.t("Lv %d") % learnt["level"], Text.t("XP %d/%d") % [learnt["has"], learnt["of"]]]])

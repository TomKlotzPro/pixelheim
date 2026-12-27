class_name Fall
extends ColorRect
## areas: combat screen
## The moment a hero falls (Departure.on_player_died): the words over the
## world go, its colours run out of it but for the red of their scarf, it comes
## a little nearer and its edges darken; then the dark closes, and opens again
## softly on where they wake. Over the world only, under the HUD's own pieces
## (shaders/fall.gdshader); the defeat's jingle already steps the music back.

## How long the hero lies there, then how long the dark takes to close: short,
## it can happen often. Then how long it takes to open.
const LIES_S := 1.2
const CLOSES_S := 0.4
const OPENS_S := 0.8
## How far in the dark stands while they lie there, 0 to 1.
const EDGES := 0.6

var world: World
var _ease: Tween


static func over(of: World) -> Fall:
	var fall := Fall.new()
	fall.world = of
	of.hud.root.add_child(fall)
	of.hud.root.move_child(fall, of.hud.hurt_edge.get_index() + 1)
	return fall


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_meta(Layout.DECOR, true)
	material = ShaderMaterial.new()
	(material as ShaderMaterial).shader = preload("res://shaders/fall.gdshader")
	for what: String in ["gone", "dark", "nearer"]:
		(material as ShaderMaterial).set_shader_parameter(what, 0.0)
	(material as ShaderMaterial).set_shader_parameter("night", Vector3(UiStyle.NIGHT.r, UiStyle.NIGHT.g, UiStyle.NIGHT.b))
	# Their own update shows them again, once the hero is on their feet.
	for words: Control in [world.messages.log_box, world.messages.message_box, world.hud.nameplate, world.hud.arrow, world.interaction.prompt.prompt_label]:
		if words != null:
			words.hide()
	_process(0.0)
	_go({"gone": 1.0, "dark": EDGES, "nearer": 0.0 if GameState.settings.reduce_motion else 1.0}, LIES_S)


func _process(_delta: float) -> void:
	position = world.hud.sky_overlay.position
	size = world.hud.sky_overlay.size
	var whole := get_viewport_rect().size
	(material as ShaderMaterial).set_shader_parameter("hero", world.player.get_global_transform_with_canvas().origin / whole)
	(material as ShaderMaterial).set_shader_parameter("wide", whole.x / whole.y)


## The dark whole, for the place to change under it.
func close() -> void:
	_go({"dark": 1.0}, CLOSES_S)
	await get_tree().create_timer(CLOSES_S, false).timeout
	_hear()


## The colours back, out of whatever dark there is.
func open() -> void:
	_hear()
	# A harness run's picture is taken at once (Crossing._fades).
	if world.harness and not HarnessFlags.given().has("fades"):
		queue_free()
		return
	_go({"gone": 0.0, "dark": 0.0, "nearer": 0.0}, OPENS_S)
	_ease.chain().tween_callback(queue_free)


## The log and the plate shown before the waking's line is written on them:
## written on while hidden, they were drawn a frame at no size of theirs.
func _hear() -> void:
	world.messages.log_box.show()
	world.messages.message_box.show()


func _go(to: Dictionary, seconds: float) -> void:
	if _ease != null:
		_ease.kill()
	_ease = create_tween().set_parallel().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	for what: String in to:
		_ease.tween_property(material, "shader_parameter/" + what, to[what], seconds)

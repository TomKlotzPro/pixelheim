class_name SeasonLook
extends Node
## areas: town field
## A season's first morning, as the hero first stands outside in it: the view
## goes up over the land for a couple of seconds while somebody of the village
## has a word for it on the season's card. A step or a key gives it back at once.

## How far up, in world pixels, how fast and for how long.
const LIFT := 44.0
const RISES_S := 1.1
const STAYS_S := 1.5

var world: World
var card: PanelContainer
var _from: Vector2


func _init(of: World, season: String) -> void:
	world = of
	name = "season_look"
	var turn: Dictionary = Almanac.data()["seasons"][season]["turn"]
	var words := Text.t("%s: \"%s\"") % [Npcs.by_id(turn["who"], [])["name"], turn["line"]]
	Sound.play("chapter")
	card = world.hud.cards.title_card(Almanac.data()["seasons"][season]["name"], HudCards.in_two(words), UiStyle.reading_seconds(words))


func _ready() -> void:
	if GameState.settings.reduce_motion or not world.camera_rig.follows:
		queue_free()
		return
	world.camera_rig.follows = false
	_from = world.camera_rig.camera.global_position
	var up := create_tween()
	up.tween_method(_stand, 0.0, LIFT, RISES_S).set_trans(Tween.TRANS_SINE)
	up.tween_interval(STAYS_S)
	up.tween_callback(end)


## The view so far up, on a whole screen pixel.
func _stand(up: float) -> void:
	var camera := world.camera_rig.camera
	camera.global_position = (_from - Vector2(0, up)).snapped(Vector2.ONE / camera.zoom.x)


func _process(_delta: float) -> void:
	if world.player.velocity != Vector2.ZERO or Screen.holds() > 0:
		end()


func _input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo():
		if is_instance_valid(card):
			card.queue_free()
		end()


## The view the hero's again.
func end() -> void:
	if is_queued_for_deletion():
		return
	world.camera_rig.take_back()
	queue_free()

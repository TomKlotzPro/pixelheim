class_name March
extends Node2D
## areas: story combat town travel +summit*
## The crown's march (Ascent) where the hero is: the column behind them and what
## befalls it there. One is set out with each map it goes over (SummitLayer), so
## a save made on the way wakes with everybody round them.

## When they are home: the kettles are on (the scene march_home).
const HOME_MINUTE := 6 * 60 + 20

var world: World
var view: MapView
var column: Column
var _out := false


## On `on_view`'s map, if the march is there tonight.
static func set_out(on_view: MapView) -> void:
	if not Ascent.running(GameState.progression) or not Ascent.COMES_TO.has(on_view.data.id):
		return
	var here: March = SummitFight.new() if on_view.data.id == Ascent.SUMMIT else MarchRoad.new()
	here.view = on_view
	here.name = "march"
	here.y_sort_enabled = true
	on_view.stand.add_child(here)


static func on(of: World) -> March:
	return of.view.stand.get_node_or_null("march") as March if of != null and of.view != null and is_instance_valid(of.view.stand) else null


static func tell(of: World, scene_id: String, then: Callable) -> void:
	var scene := Cutscene.new()
	scene.scene_id = scene_id
	scene.on_done = then
	of.add_child(scene)


## The day after, on the square, as the night there leaves it (Night._day).
static func morning(of: World) -> void:
	var said := GameState.questing.bells_day()
	GameState.world.steps = Ascent.at_minute(HOME_MINUTE, GameState.world.steps + 120.0)
	of.camera_rig.follows = true
	await of.hushed_build(true)
	of.go(of.load_map(Ascent.TOWN), Town.square() + Vector2i(0, 4), Passage.CUT)
	of.messages.log_lines(said)
	of.hud.next.look_again()


## Whoever speaks for the army, before the great map: what it means, once, and
## the word.
static func ask(of: World) -> void:
	var said := Ascent.words()
	var box := DialogueBox.new()
	box.npc = Ascent.speaker(GameState).merged({"id": "march", "lines": said["ask"]})
	box.choices = [said["yes"], said["no"]]
	box.replies = ["", said["later"]]
	box.on_choice = func(index: int) -> void:
		if index == 0:
			Ascent.order(GameState)
			go.call_deferred(of, Ascent.TOWN)
	of.add_child(box)


## The march comes to `map_id`.
static func go(of: World, map_id: String) -> void:
	Ascent.comes_to(map_id, GameState)
	of.arrival.drop_ahead()
	var faces := Vector2.LEFT if map_id == Ascent.TOWN else Vector2.UP
	await of.go(of.load_map(map_id), Ascent.COMES_TO[map_id], Passage.DARK, func() -> void: of.player.face(faces))


## A way out of the hero's map stepped on while they march: only the next piece
## of the way is one.
static func take(of: World, target: Dictionary) -> void:
	var to := String(target.get("mapId", ""))
	match of.map.id:
		Ascent.TOWN when to == "overworld":
			go(of, Ascent.ROAD)
			return
		Ascent.ROAD when to in ["morvax_forge", Ascent.SUMMIT] and Ascent.letter_read(GameState):
			go(of, Ascent.SUMMIT)
			return
	of.departure.step_back()
	of.messages.flash(Ascent.words()["down" if of.map.id == Ascent.SUMMIT else "barred"])


func _ready() -> void:
	world = get_tree().current_scene as World


## Once the hero is there: a map is drawn before they come to it.
func _process(delta: float) -> void:
	if world == null or world.player == null or world.view != view:
		return
	if not _out:
		_out = true
		_sets_out()
	_goes(delta)


## Overridden: what there is of it on this map, and each frame of it.
func _sets_out() -> void:
	pass


func _goes(_delta: float) -> void:
	pass


## Where the Next line points now: {} for nowhere.
func leads() -> Dictionary:
	return {}


## What E does `near` the hero, and the pixels its cap stands over.
func prompt() -> Variant:
	return null


func presses() -> bool:
	return false


## The hero's blow went off (Feature.struck).
func struck(_finds: Callable) -> void:
	pass


func says() -> String:
	return "%d there" % column.people.size() if column != null else ""


## Off the hero's own way `by` px, where the ground lets them.
func _push(by: Vector2) -> void:
	world.player.move_and_collide(by)

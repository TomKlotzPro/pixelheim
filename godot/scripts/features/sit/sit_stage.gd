class_name SitStage
extends Node2D
## areas: story night town travel +town-age* +mountain_road* +summit*
## One part of the quiet evening, on its own map: what it lays there, what E does,
## where it leads, and the few words it has (SitWords).

## Where it is held, from the holder's middle.
const IN_ARMS := Vector2(0, -7)

var world: World
var words := SitWords.new()
## Something is being played: E and the map's ways wait for it.
var busy := false


func _enter_tree() -> void:
	_puts_back()
	add_child(words)


## Whatever it changed of the world goes back with it, unless the next part is on
## already (its map is drawn before this one is gone).
func _exit_tree() -> void:
	if SitFeature.stage(world) == null:
		_puts_back()


func _puts_back() -> void:
	world.lights.hush = 0.0
	if is_instance_valid(world.lights.lantern):
		world.lights.lantern.set_meta("unlit", false)
	if world.camera_rig.is_inside_tree() and not world.camera_rig.follows:
		world.camera_rig.take_back()
	if is_instance_valid(world.hud) and world.hud.root != null:
		quiet_hud(false)


## The hero come onto another cell.
func stepped(_cell: Vector2i) -> void:
	pass


## What E would meet facing `cell`, as Feature.prompt_at says it.
func prompt_at(_cell: Vector2i) -> Variant:
	return null


func interact(_cell: Vector2i) -> bool:
	return false


## Where it leads, as Feature.lead does.
func lead() -> Dictionary:
	return {}


## The evening as the harness reports it.
func says() -> String:
	return ""


static func still() -> bool:
	return GameState.settings.reduce_motion


## So many seconds of play.
func wait(seconds: float) -> void:
	var goes := create_tween()
	goes.tween_interval(seconds)
	await goes.finished


## The villager `who` on this map, null for nobody.
func person(who: String) -> Npc:
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		if villager.data["id"] == who and not villager.is_queued_for_deletion():
			return villager
	return null


## The bell's clapper in the arms of whoever holds it tonight, for as long as they
## stand there; null for nobody.
func clapper() -> Sprite2D:
	var holder := person(Sit.holder(GameState.settlement.settlers, GameState.town_tier()).get("who", ""))
	if holder == null:
		return null
	var iron := holder.get_node_or_null("clapper") as Sprite2D
	if iron == null:
		iron = WorldArt.sprite("hands_forge", "clapper_small")
		iron.name = "clapper"
		iron.position = IN_ARMS
		iron.rotation = -0.4
		holder.add_child(iron)
	return iron


## The HUD put away, or back.
func quiet_hud(away: bool) -> void:
	world.hud.root.visible = not away


## The hero held where they stand, or let go.
func hold_hero(held: bool) -> void:
	world.player.set_physics_process(not held)
	world.player.set_process_unhandled_input(not held)
	if held:
		world.player.velocity = Vector2.ZERO
		world.player.drawing.play("idle")

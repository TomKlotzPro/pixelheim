extends GutTest
## Rimefang's hall and its fire by the lake (features/sledge): heard before it
## stirs, never fought, and asleep in the open air for good once it has been
## followed home, for whoever beat it before there was a sledge too.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const FLOOR := "icecave_glass"

var _lent: Node
var _kept: ProgressionState
var _world: StubWorld


class StubWorld extends "res://test/bare_world.gd":
	func _init() -> void:
		fx = WorldFx.new()
		messages = Messages.new()
		foes = Foes.new()
		camera_rig = CameraRig.new()
		player = preload("res://test/bare_hero.gd").new()
		add_child(player)

	func stands_on(map_id: String) -> void:
		map = MapData.load_by_id(map_id)
		view = MapView.new(map, null)
		view.actors = Node2D.new()
		view.under = Node2D.new()
		view.props = Node2D.new()
		for at: Node2D in [view.actors, view.under, view.props]:
			add_child(at)


func before_each() -> void:
	_kept = GameState.progression
	_lent = GameStateScript.new()
	_lent.new_game("Robin", "warrior")
	GameState.progression = _lent.progression
	_world = add_child_autofree(StubWorld.new())


func after_each() -> void:
	GameState.progression = _kept
	_lent.free()


func _hall() -> SledgeHall:
	_world.stands_on(FLOOR)
	var hall := SledgeHall.new(_world.view)
	hall.world = _world
	_world.view.under.add_child(hall)
	hall.set_physics_process(false)
	return hall


## Walked at `pace` of a walk for `seconds`, beside it.
func _walked(hall: SledgeHall, pace: float, seconds: float) -> void:
	for i in roundi(seconds * 60.0):
		if not hall._busy:
			hall._listen(SledgeHall.NEST + Vector2(0, 40), pace, 1.0 / 60.0)


func test_it_hears_a_walk_and_forgets_whoever_stands_still() -> void:
	var hall := _hall()
	_walked(hall, 1.0, 0.5)
	assert_between(hall.heard, SledgeHall.STIRS, 0.99, "its ears, before anything else")
	_walked(hall, 0.0, 1.2)
	assert_eq(hall.heard, 0.0, "nothing after all")
	_walked(hall, 1.0, 0.5)
	hall._listen(SledgeHall.NEST + Vector2(0, 200), 1.0, 0.5)
	assert_lt(hall.heard, SledgeHall.STIRS, "nor from the hall's other end")
	_walked(hall, 1.0, 0.55)
	assert_between(hall.heard, SledgeHall.LOOKS, 0.99, "an eye, walked straight up to")
	assert_eq(hall.stage, "asleep", "and it sleeps on")


func test_the_lantern_is_in_reach_and_the_sledge_waits_by_the_way_in() -> void:
	var hall := _hall()
	_world.player.global_position = SledgeHall.NEST + Vector2(0, 26)
	assert_not_null(hall.prompt(), "the lantern between its paws")
	_world.player.global_position = SledgeHall.SLEDGE + Vector2(0, 20)
	assert_not_null(hall.prompt())
	for cell: Vector2i in [Vector2i(26, 15), Vector2i(19, 15)]:
		assert_true(_world.map.is_walkable(cell), "stood on at %s" % cell)
	var way := Curve2D.new()
	for at in SledgeHall.WAY_OUT:
		way.add_point(at)
	for by in 40:
		var cell := Vector2i((way.sample_baked(way.get_baked_length() * by / 39.0) / MapView.TILE).floor())
		assert_true(_world.map.tile_at(cell) in ["ice", "floor", "door"] or cell == Vector2i(Depths.shortcut_on(FLOOR)["cell"]), "the sledge's way out goes through %s at %s" % [_world.map.tile_at(cell), cell])


func test_it_is_met_and_never_fought() -> void:
	assert_true(Hunts.named(SledgeWay.WHO).get("unfought", false), "nothing in its lair for the hero to hit")
	assert_eq(Hunts.living_on(FLOOR, [], []).size(), 1, "though it is there till it is followed home")


func test_followed_home_it_sleeps_by_its_fire_for_good() -> void:
	_lent.progression.hunted.append(SledgeWay.WHO)
	assert_eq(_hall().stage, "empty")
	_world.stands_on(SledgeWay.FOOT)
	var fire := SledgeFire.new(_world.view)
	_world.view.under.add_child(fire)
	assert_eq(fire.stage, "asleep")
	assert_false(_world.map.is_walkable(SledgeFire.FIRE), "nobody walks through its fire")
	assert_true(_world.map.is_walkable(SledgeFire.ARRIVES))
	_world.player.global_position = MapView.center(SledgeFire.TOP + Vector2i.DOWN)
	assert_not_null(fire.prompt(_world, SledgeFire.TOP), "and the sledge at the top of the pass")


## A save made between the drift and the fire: it lies there and waits.
func test_a_save_made_before_its_fire_is_lit_finds_it_waiting() -> void:
	_lent.progression.story_seen.append(SledgeFire.FOLLOWED)
	_world.stands_on(SledgeWay.FOOT)
	var fire := SledgeFire.new(_world.view)
	_world.view.under.add_child(fire)
	assert_eq(fire.stage, "waits")
	_world.player.global_position = MapView.center(SledgeFire.ARRIVES)
	assert_not_null(fire.prompt(_world, SledgeFire.FIRE))


## The stair out never rises through its bed.
func test_the_way_out_keeps_off_its_bed() -> void:
	var bed: Dictionary = Depths.floor_of(FLOOR)["bed"]
	var slept_on := Rect2i(int(bed["x"]), int(bed["y"]), int(bed["w"]), int(bed["h"]))
	assert_true(slept_on.has_point(Vector2i((SledgeHall.NEST / MapView.TILE).floor())))


## The town never says it was killed, though whoever has words of their own
## for any other hunt says them.
func test_the_town_talks_of_the_fire() -> void:
	var said: Array = Npcs._data()["reactions"]["hunt:rimefang"].map(func(line: String) -> String: return line.replace("{beast}", "Rimefang"))
	var bram: Dictionary = Npcs.by_id("villager_bram", [])
	assert_has(said, Npcs.reaction(bram, {"kind": "hunt", "of": "rimefang", "beast": "Rimefang"}))
	assert_string_contains(Npcs.reaction(bram, {"kind": "hunt", "of": "tidecaller", "beast": "The Tidecaller"}), "They say you felled The Tidecaller")
	assert_string_contains(Npcs.reaction(bram, {"kind": "hunt", "of": "seam_warden", "beast": "the Seam Warden", "with": "villager_bram"}), "three walls, you and me", "he was there, and nobody felled it")

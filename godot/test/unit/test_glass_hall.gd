extends GutTest
## Rimefang's hall (features/black_ice/glass_hall.gd): its bands told, then
## black, then firm again however the fight ends; and Rimefang asleep round
## its candle on every visit after.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const FLOOR := "icecave_glass"

var _lent: Node
var _kept: Array
var _world: StubWorld
var _drake: Enemy
var _hall: GlassHall


class StubWorld extends "res://test/bare_world.gd":
	func _init() -> void:
		fx = WorldFx.new()
		messages = Messages.new()
		foes = Foes.new()
		camera_rig = CameraRig.new()
		player = preload("res://test/bare_hero.gd").new()
		add_child(player)
		map = MapData.load_by_id(FLOOR)
		view = MapView.new(map, null)
		view.frozen = ShaderMaterial.new()


func before_each() -> void:
	_kept = [GameState.progression, GameState.settings.reduce_motion]
	_lent = GameStateScript.new()
	_lent.new_game("Robin", "warrior")
	GameState.progression = _lent.progression
	GameState.settings.reduce_motion = true
	_world = add_child_autofree(StubWorld.new())


func after_each() -> void:
	GameState.progression = _kept[0]
	GameState.settings.reduce_motion = _kept[1]
	_lent.free()


func _meet() -> void:
	_drake = Enemy.new()
	_drake.world = _world
	_drake.fighter = Hunts.fighter("rimefang")
	_drake.position = MapView.center(Vector2i(28, 12))
	_world.add_child(_drake)
	_drake.set_physics_process(false)
	_drake.brain.set_physics_process(false)
	_drake.hunting = true
	_hall = GlassHall.new(_world.view)
	_hall.world = _world
	_hall.foe = _drake
	_world.add_child(_hall)
	_hall.set_physics_process(false)


func _black() -> int:
	return Tide.cells_of(_world.map, BlackIce.TILE_ID).size()


func test_the_bands_are_told_then_black_then_firm_again() -> void:
	_meet()
	assert_gte(float(Depths.floor_of(FLOOR)["bandsTell"]), 1.2, "told in time to step off")
	_hall._physics_process(0.0)
	assert_eq(_hall.stands, "", "nothing before its roar")
	(_drake.brain as EliteBrain).acted = true
	_hall._physics_process(0.0)
	assert_eq(_hall.stands, "told")
	assert_eq(_black(), 0, "only told yet")
	for mark in _hall._marks:
		assert_false(mark.is_in_group(Telegraph.TOLD), "nobody rolls from a mark that strikes nobody")
	_hall._freeze()
	assert_eq(_black(), _hall.cells.size())
	# The hero down or gone: it heads home.
	_drake.hunting = false
	_hall._physics_process(0.0)
	assert_eq(_black(), 0)
	_drake.hunting = true
	_hall._physics_process(0.0)
	assert_eq(_hall.stands, "told", "told again the next time")


func test_it_stands_down_and_sleeps_round_a_candle_ever_after() -> void:
	var foe := Hunts.fighter("rimefang")
	foe["hp"] = ceili(int(foe["maxHp"]) * 0.1)
	assert_true(Hunts.yields(foe))
	assert_string_contains(" ".join(Hunts.standing_down("rimefang")["lines"]), "candle")
	_lent.progression.hunted.append("rimefang")
	var hall: GlassHall = autofree(GlassHall.new(_world.view))
	assert_eq(hall.describe(), "asleep")
	assert_eq(hall.find_children("*", "CollisionObject2D", true, false).size(), 0, "in nobody's way")
	assert_eq(hall.find_children("*", "AnimatedSprite2D", true, false).filter(func(node: Node) -> bool: return node.get_parent() is not AnimatedSprite2D).size(), 1, "one sleeper (what shines of it lies over it)")
	assert_eq(hall.find_children("*", "PointLight2D", true, false).size(), 2, "the candle's light, and its own cold one")
	for shine: AnimatedSprite2D in hall.find_children("*", "AnimatedSprite2D", true, false):
		if shine.get_parent() is AnimatedSprite2D:
			assert_eq(shine.position + shine.offset, (shine.get_parent() as AnimatedSprite2D).offset, "its lantern's pane on it, not on the ice below")


func test_it_walks_to_its_bed_and_curls_up_there() -> void:
	_meet()
	_hall._lay = Vector2(28, 6) * MapView.TILE
	_hall._sleep(true)
	var home: Tween = get_tree().get_processed_tweens()[-1]
	home.pause()
	var wyrm: AnimatedSprite2D = _hall.find_children("*", "AnimatedSprite2D", true, false).filter(func(node: Node) -> bool: return node.get_parent() is not AnimatedSprite2D)[0]
	assert_eq([wyrm.global_position, wyrm.animation], [_hall._lay, &"walk_left"], "on its feet from where it stood down")
	home.custom_step(10.0)
	assert_eq([wyrm.global_position, wyrm.animation], [GlassHall.NEST, &"death_left"])


## The stair out never rises through its bed.
func test_the_way_out_keeps_off_its_bed() -> void:
	var bed: Dictionary = Depths.floor_of(FLOOR)["bed"]
	var slept_on := Rect2i(int(bed["x"]), int(bed["y"]), int(bed["w"]), int(bed["h"]))
	assert_true(slept_on.has_point(Vector2i((GlassHall.NEST / MapView.TILE).floor())))
	for cell: Vector2i in _world.map.grid:
		if _world.map.tile_at(cell) == "ice" and cell.y > 7:
			var out := Depths.way_out_cell(_world.map, cell)
			assert_ne(out, Depths.NOWHERE, "from %s" % cell)
			assert_false(slept_on.has_point(out), "from %s" % cell)


## The town never says it was killed, though whoever has words of their own
## for any other hunt says them.
func test_the_town_talks_of_the_candle() -> void:
	var said: Array = Npcs._data()["reactions"]["hunt:rimefang"].map(func(line: String) -> String: return line.replace("{beast}", "Rimefang"))
	var bram: Dictionary = Npcs.by_id("villager_bram", [])
	assert_has(said, Npcs.reaction(bram, {"kind": "hunt", "of": "rimefang", "beast": "Rimefang"}))
	assert_string_contains(Npcs.reaction(bram, {"kind": "hunt", "of": "tidecaller", "beast": "The Tidecaller"}), "They say you felled The Tidecaller")
	assert_string_contains(Npcs.reaction(bram, {"kind": "hunt", "of": "seam_warden", "beast": "the Seam Warden", "with": "villager_bram"}), "three walls, you and me", "he was there, and nobody felled it")

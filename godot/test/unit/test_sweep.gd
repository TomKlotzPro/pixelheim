extends GutTest
## A weapon's blows as they are drawn: the chain's cut, backhand and leap, the
## crescent a blade leaves (Sweep) and the shot that goes as its string does.

## How far, in degrees, a crescent may end from the drawn blade's tip.
const NEAR := 25.0
## A blade, from the fist to its tip.
const BLADE := 16.0
const PlayerScript := preload("res://scripts/player.gd")


func after_each() -> void:
	GameState.settings.reduce_motion = false


## The crescent goes where the blade does: whoever moves a pose moves its turn.
func test_a_sweep_ends_where_the_drawn_blade_does() -> void:
	var rig := FigureArt.table(FigureArt.RIG)
	var chest := Vector2(HeroArt.CELL / 2.0, float(rig["ground"])) + Sweep.CHEST
	for blow in PlayerSwing.CHAIN:
		var column := FigureArt.drawn(blow, int(PlayerSwing.STRIKE_FRAMES[blow][1]))
		for i in 3:
			var facing: String = rig["facings"][i]
			var way: String = ["down", "right", "up"][i]
			var fist: Array = rig["hand"][facing][column]
			var points := deg_to_rad(float(rig["angle"][facing][column]))
			var tip := Vector2(float(fist[0]) + 1.0, float(fist[1]) + 1.0) + BLADE * Vector2(cos(points), -sin(points)) - chest
			var off := angle_difference(deg_to_rad(float(Sweep.TURNS[blow][way][1])), atan2(-tip.y, tip.x))
			assert_lt(absf(rad_to_deg(off)), NEAR, "%s %s" % [blow, way])


## One way, back the other, then the leap; and every one of them strikes on
## frames it has.
func test_a_chain_cuts_comes_back_and_leaps() -> void:
	GameState.new_game("Robin", "warrior")
	var hero: Player = PlayerScript.new()
	# Never run: its steps reach for a world the test has none of.
	hero.process_mode = Node.PROCESS_MODE_DISABLED
	add_child_autofree(hero)
	for blow: String in ["sword", "backhand", "slam", "sword"]:
		hero.swing.attack_ready = true
		hero.swing.attack()
		assert_eq(String(hero.sprite.animation), "%s_down" % blow)
		hero.swing.end_swing()
	for drawn: String in PlayerSwing.STRIKE_FRAMES:
		var strike: Array = PlayerSwing.STRIKE_FRAMES[drawn]
		assert_gt(int(strike[0]), 0, "%s: a frame to wind up, or for its shot to fly" % drawn)
		assert_lt(int(strike[1]), (FigureArt.BLOWS[drawn] as Array).size(), drawn)


## The finisher's leap is one of its own drawings, in the air and then down.
func test_the_backhand_goes_back_over_the_cuts_drawings() -> void:
	var down := range(4).map(func(frame: int) -> int: return FigureArt.drawn("sword", frame))
	var back := range(4).map(func(frame: int) -> int: return FigureArt.drawn("backhand", frame))
	back.reverse()
	assert_eq(back, down, "the same pictures, the other way")
	assert_false(FigureArt.drawn("slam", 0) in down, "a leap of its own")


## The arrow is on the string in the drawn frames, and gone from the one it
## leaves on: the bow is let go as it flies.
func test_the_arrow_leaves_as_the_string_is_let_go() -> void:
	var strike: Array = PlayerSwing.STRIKE_FRAMES["bow"]
	var loosed := FigureArt.drawn("bow", int(strike[0]) - 1)
	assert_ne(loosed, FigureArt.drawn("bow", int(strike[0]) - 2), "another drawing than the full draw")
	assert_eq(loosed, FigureArt.drawn("bow", int(strike[0])), "held let go while the arrow lands")


func test_a_blade_leaves_its_own_colour() -> void:
	var plain := Sweep.paint_of("")
	assert_eq(plain, Sweep.STEEL, "bare steel")
	assert_eq(Sweep.paint_of("fine"), Sweep.FINE)
	assert_eq(Sweep.paint_of("epic"), Sweep.EPIC)
	var red := Sweep.paint_of("", Color(1.0, 0.5, 0.4))
	assert_eq(red[0], plain[0], "its edge stays white-hot")
	assert_gt(red[2].r - red[2].b, plain[2].r - plain[2].b + 0.1, "warmer below it")
	# How dark a tint is says nothing: black iron leaves steel, not soot.
	assert_almost_eq(Sweep.paint_of("", Color(0.4, 0.4, 0.4))[2].r, plain[2].r, 0.01)


func test_a_sweep_goes_by_itself_and_keeps_still_when_asked() -> void:
	var who: Node2D = add_child_autofree(Node2D.new())
	for still: bool in [false, true]:
		GameState.settings.reduce_motion = still
		var sweep := Sweep.swing(who, "slam", "left", "sword", Sweep.STEEL, true)
		assert_lt(sweep.scale.x, 0.0, "to the left, the right's mirrored")
		assert_eq((sweep.material as ShaderMaterial).get_shader_parameter("age"), 0.3 if still else null, "whole at once with motion reduced, else it sets off")
		await wait_seconds(Sweep.HEAVY_SECONDS + 0.1)
		assert_eq(who.get_child_count(), 0, "gone by itself")


func test_a_blow_up_the_screen_passes_behind_whoever_strikes() -> void:
	var who: Node2D = add_child_autofree(Node2D.new())
	assert_true(Sweep.swing(who, "sword", "up", "axe", Sweep.STEEL).show_behind_parent)
	assert_gt(Sweep.swing(who, "sword", "down", "axe", Sweep.STEEL).z_index, 0)

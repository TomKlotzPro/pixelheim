extends GutTest
## The walk (PIX-243): its frames step with the ground covered, not the
## clock; the motion check's still frame holds; a walk carries on through a
## turn and shows its side turning right round; a diagonal holds the facing;
## a stop holds the last step a breath; and Reduce motion walks level. And
## where a sheet draws eight ways (PIX-293), as the hero's does, a diagonal
## walks facing it, a quarter turn passes the way between, and a stick near a
## line between two ways doesn't flicker.

const TICK := 1.0 / 60.0

var _reduce_motion := false


func before_each() -> void:
	_reduce_motion = GameState.settings.reduce_motion
	GameState.settings.reduce_motion = false


func after_each() -> void:
	GameState.settings.reduce_motion = _reduce_motion


func _hero() -> AnimatedSprite2D:
	var sprite: AnimatedSprite2D = autofree(AnimatedSprite2D.new())
	sprite.sprite_frames = Figures.frames(Figures.plain("warrior"))
	return sprite


## A walker made here: it rises a pixel as its feet pass (its first and third
## frames).
func _bobbing() -> AnimatedSprite2D:
	var sheet := Image.create(32, 16, false, Image.FORMAT_RGBA8)
	sheet.fill_rect(Rect2i(4, 3, 8, 12), Color.WHITE)
	sheet.fill_rect(Rect2i(20, 4, 8, 12), Color.WHITE)
	var atlas := ImageTexture.create_from_image(sheet)
	var sprite: AnimatedSprite2D = autofree(AnimatedSprite2D.new())
	sprite.sprite_frames = SpriteFrames.new()
	sprite.sprite_frames.add_animation("walk_right")
	for i in 4:
		var frame := AtlasTexture.new()
		frame.atlas = atlas
		frame.region = Rect2(16 * (i % 2), 0, 16, 16)
		sprite.sprite_frames.add_frame("walk_right", frame)
	return sprite


func test_frames_follow_the_ground_covered() -> void:
	# The hero's 95 px a second at a 6 px stride: about 16 frames a second.
	assert_almost_eq(Gait.frames_for(95.0 * TICK, 6.0, TICK) / TICK, 95.0 / 6.0, 0.01)
	assert_almost_eq(Gait.frames_for(0.0, 6.0, TICK) / TICK, Gait.MIN_FPS, 0.001, "against a wall it still walks, slowly")
	assert_almost_eq(Gait.frames_for(250.0 * TICK, 6.0, TICK) / TICK, Gait.MAX_FPS, 0.001, "a dodge's burst doesn't blur")


func test_a_walk_steps_by_the_ground_not_the_clock() -> void:
	var sprite := _hero()
	var gait := Gait.new(sprite, Figures.plain("warrior"))
	assert_eq(gait.stride, 6.0)
	gait.face("right")
	gait.walk("right", 0.0, 0.0)
	assert_eq(sprite.animation, &"walk_right")
	assert_eq(sprite.frame, 0, "it sets off on its first step")
	assert_false(sprite.is_playing(), "the gait steps it, not the sprite's clock")
	gait.walk("right", 6.0, 0.1)
	assert_eq(sprite.frame, 1, "a stride's ground, a frame")
	gait.walk("right", 3.0, 0.1)
	assert_eq(sprite.frame, 1, "half a stride, half a frame")
	gait.walk("right", 3.0, 0.1)
	assert_eq(sprite.frame, 2)


func test_a_held_clock_holds_the_walk() -> void:
	# The motion check (PIX-135) freezes the hero's frame with speed_scale 0
	# so only motion moves the shirt it measures.
	var sprite := _hero()
	var gait := Gait.new(sprite, Figures.plain("warrior"))
	sprite.speed_scale = 0.0
	for tick in 30:
		gait.walk("right", 95.0 * TICK, TICK)
	assert_eq(sprite.frame, 0)
	assert_eq(gait.phase, 0.0)


func test_a_bigger_walker_strides_further() -> void:
	var troll := Figures.monster("troll")
	var sprite: AnimatedSprite2D = autofree(AnimatedSprite2D.new())
	sprite.sprite_frames = Figures.frames(troll)
	var stride: float = Figures.walk_of(troll)["stride"]
	assert_gt(stride, float(Figures.walk_of(Figures.monster("goblin"))["stride"]), "a troll's step is longer than a goblin's")
	assert_almost_eq(Gait.new(sprite, troll, 1.25).stride, stride * 1.25, 0.001, "and longer again drawn bigger")
	var wyvern := Figures.monster("wyvern")
	sprite.sprite_frames = Figures.frames(wyvern)
	assert_eq(Gait.new(sprite, wyvern).stride, 2.0 * Gait.new(_hero(), Figures.plain("warrior")).stride, "a wyvern's 96 px cell strides twice as far as the hero's 48")


func test_the_walk_carries_on_through_a_turn() -> void:
	# A four-way sheet: a quarter turn is at once.
	var spec := Figures.villager("wat")
	var sprite: AnimatedSprite2D = autofree(AnimatedSprite2D.new())
	sprite.sprite_frames = Figures.frames(spec)
	var gait := Gait.new(sprite, spec)
	gait.walk("right", 0.0, 0.0)
	gait.walk("right", 6.0, 0.1)
	var phase := gait.phase
	gait.walk("down", 0.0, 0.0)
	assert_eq(sprite.animation, &"walk_down", "a quarter turn is at once")
	assert_eq(gait.phase, phase, "and the stride goes on")
	assert_eq(sprite.frame, 1)


## PIX-293: Tom found the hero turning a quarter in one frame, down to right
## as he let go of a key. The hero is drawn the ways between, so the turn
## passes through one: down, down and right a moment, right - one smooth step,
## the stride carrying on through all three.
func test_a_quarter_turn_passes_the_way_between() -> void:
	var sprite := _hero()
	var gait := Gait.new(sprite, Figures.plain("warrior"))
	assert_true(gait.eight_ways(), "the hero is drawn eight ways")
	gait.walk("down", 0.0, 0.0)
	gait.walk("down", 9.0, 0.1)
	var phase := gait.phase
	gait.walk("right", 0.0, 0.0)
	assert_eq(sprite.animation, &"walk_down_right", "down to right shows the way between first")
	assert_eq(gait.phase, phase, "the stride goes on")
	assert_eq(sprite.frame, 1, "on the same foot")
	for tick in ceili(Gait.TURN_SECONDS / TICK):
		gait.walk("right", 1.5, TICK)
	assert_eq(sprite.animation, &"walk_right", "then the new way")
	assert_eq(gait.heading, "right")


func test_a_diagonal_is_walked_facing_it() -> void:
	var sprite := _hero()
	var gait := Gait.new(sprite, Figures.plain("warrior"))
	gait.face("up")
	gait.walk("up", 0.0, 0.0)
	# Up, then left held too: an eighth of a turn, at once.
	gait.walk(gait.drawn_way(Vector2(-1, -1), "up"), 1.5, TICK)
	assert_eq(sprite.animation, &"walk_up_left")


func test_the_eight_ways_hold_near_a_line() -> void:
	assert_eq(Gait.steer_eight("down", Vector2(1, 1)), "down_right", "two keys are a diagonal")
	assert_eq(Gait.steer_eight("down_right", Vector2.RIGHT), "right", "one let go, the other way")
	assert_eq(Gait.steer_eight("up", Vector2(-1, -1)), "up_left")
	assert_eq(Gait.steer_eight("left", Vector2(-1, 1)), "down_left")
	assert_eq(Gait.steer_eight("up", Vector2.ZERO), "up", "standing keeps the way")
	# A stick either side of the line between down and down-right (22.5
	# degrees off down) stays on the way it was drawn, either way.
	var past := Vector2.from_angle(PI / 2.0 - deg_to_rad(25.0))
	var short := Vector2.from_angle(PI / 2.0 - deg_to_rad(20.0))
	assert_eq(Gait.steer_eight("down", past), "down", "a little past the line holds")
	assert_eq(Gait.steer_eight("down_right", short), "down_right", "and back the other way")
	assert_eq(Gait.steer_eight("up", past), "down_right", "from afar, the nearest")
	assert_eq(Gait.steer_eight("down", Vector2.from_angle(PI / 2.0 - deg_to_rad(35.0))), "down_right", "past the hold it turns")
	for index in Gait.EIGHT.size():
		assert_eq(Gait.steer_eight("", Gait.eight_vector(index)), Gait.EIGHT[index], "eight_vector points %s" % Gait.EIGHT[index])


func test_what_a_turn_passes_through() -> void:
	assert_eq(Gait.between("down", "right"), "down_right", "a quarter turn, the way between")
	assert_eq(Gait.between("up", "left"), "up_left")
	assert_eq(Gait.between("left", "down"), "down_left")
	assert_eq(Gait.between("right", "up"), "up_right")
	assert_eq(Gait.between("down", "down_right"), "", "an eighth, at once")
	assert_eq(Gait.between("down_right", "right"), "")
	assert_eq(Gait.between("down", "down"), "")
	assert_eq(Gait.between("down_right", "up_right"), "right", "a diagonal's quarter turn too")
	assert_eq(Gait.between("right", "down_left"), "down", "three eighths: the quarter round, facing the viewer")
	# Right round, as `through` turns a four-way walker.
	for from: String in Gait.OPPOSITE:
		assert_eq(Gait.between(from, Gait.OPPOSITE[from]), Gait.through(from, Gait.OPPOSITE[from]), "%s right round" % from)
	assert_eq(Gait.between("down_right", "up_left"), "down_left", "a diagonal right round shows the face")


## Of a diagonal's two keys one is always let go first: whoever stops there
## stands as they walked, not turned an eighth by the last key up; walking on
## along one of its ways, they turn.
func test_a_diagonal_outlasts_the_first_key_let_go() -> void:
	for motion: Vector2 in [Vector2.RIGHT, Vector2.DOWN]:
		var sprite := _hero()
		var gait := Gait.new(sprite, Figures.plain("warrior"))
		gait.walk("down_right", 0.0, 0.0)
		for tick in 3:
			gait.walk(gait.drawn_way(motion, "down"), 1.5, TICK)
			assert_eq(sprite.animation, &"walk_down_right", "the other key may follow")
		assert_true(gait.rest(1.0))
		assert_eq(gait.shown, "down_right", "stopped, they stand as they walked")
		gait.walk("down_right", 0.0, 0.0)
		for tick in 6:
			gait.walk(gait.drawn_way(motion, "down"), 1.5, TICK)
		assert_eq(sprite.animation, StringName("walk_" + Gait.dir_of(motion)), "walking on, they turn")


## Nor do two keys come down at once: setting off on a diagonal, the first key
## alone a tick or two never flicks the hero to its own way and back.
func test_the_first_key_down_flicks_nobody() -> void:
	for stood: String in ["right", "down", "down_right"]:
		for first: Vector2 in [Vector2.RIGHT, Vector2.DOWN]:
			var gait := Gait.new(_hero(), Figures.plain("warrior"))
			gait.face(stood)
			var drawn := [stood]
			for motion: Vector2 in [first, first, Vector2.ONE, Vector2.ONE]:
				gait.walk(gait.drawn_way(motion, stood), 1.5, TICK)
				if drawn[-1] != gait.shown:
					drawn.append(gait.shown)
			assert_eq(drawn, [stood] if stood == "down_right" else [stood, "down_right"], "%s, %s first" % [stood, first])


func test_a_hand_turn_and_a_stop_settle_the_way() -> void:
	var sprite := _hero()
	var gait := Gait.new(sprite, Figures.plain("warrior"))
	gait.walk("down", 0.0, 0.0)
	gait.walk("right", 1.5, TICK)
	assert_eq(gait.shown, "down_right", "mid-turn")
	gait.halt()
	assert_eq(gait.shown, "right", "a stop mid-turn finishes it: he stands the way he went")
	gait.face("up")
	assert_eq([gait.shown, gait.heading], ["up", "up"], "turned by hand, drawn that way")
	assert_eq(gait.drawn_way(Vector2(1, -1), "up"), "up_right", "and walks off from there")


func test_turning_right_round_shows_the_side_first() -> void:
	var sprite := _hero()
	var gait := Gait.new(sprite, Figures.plain("warrior"))
	gait.face("right")
	gait.walk("right", 0.0, 0.0)
	gait.walk("left", 1.5, TICK)
	assert_eq(sprite.animation, &"walk_down", "right to left faces down on the way")
	for tick in ceili(Gait.TURN_SECONDS / TICK) + 1:
		gait.walk("left", 1.5, TICK)
	assert_eq(sprite.animation, &"walk_left")
	assert_eq(Gait.through("up", "down"), "right", "front to back by the right side")
	assert_eq(Gait.through("right", "down"), "", "nothing between a quarter turn")


func test_a_diagonal_holds_the_facing() -> void:
	assert_eq(Gait.steer("right", Vector2(1, 1)), "right")
	assert_eq(Gait.steer("down", Vector2(1, 1)), "down")
	assert_eq(Gait.steer("down", Vector2(1, 0.3)), "right", "past the hold it turns")
	assert_eq(Gait.steer("up", Vector2(-1, -1)), "up")
	assert_eq(Gait.steer("left", Vector2(1, 1)), "right", "a tie still goes sideways, as before")
	assert_eq(Gait.steer("up", Vector2.ZERO), "up")


func test_a_stop_holds_the_last_step_a_breath() -> void:
	var sprite := _hero()
	var gait := Gait.new(sprite, Figures.plain("warrior"))
	gait.face("up")
	gait.walk("up", 0.0, 0.0)
	assert_false(gait.rest(Gait.SETTLE_SECONDS / 2.0), "a hitch in the input isn't a stop")
	assert_true(gait.walking)
	assert_eq(sprite.animation, &"walk_up")
	gait.walk("up", 1.0, TICK)
	assert_false(gait.rest(Gait.SETTLE_SECONDS / 2.0), "walking again starts the hold over")
	assert_true(gait.rest(Gait.SETTLE_SECONDS), "then it settles")
	assert_false(gait.walking)
	assert_false(gait.rest(TICK), "once")


func test_a_walk_rises_as_the_feet_pass() -> void:
	# A four-beat walk: rise, step, rise, the other step, a pixel's bob.
	assert_eq(Figures.rises(_bobbing().sprite_frames, "walk_right"), PackedInt32Array([1, 0, 1, 0]))


## Our people keep a foot on the ground line in every step, whoever walks and
## whichever way. The hero runs: each foot lands on it, stands there a second
## frame, and both are off it on the third, levelled with Reduce motion on.
func test_our_people_walk_on_their_ground_line() -> void:
	var hero := Figures.plain("warrior")
	var specs: Array = [hero] + FigureArt.table("folk/folk.json").keys().map(Figures.villager)
	for spec: Dictionary in specs:
		var frames := Figures.frames(spec)
		for way: String in Figures.DIRS:
			var walk := "walk_" + way
			for i in frames.get_frame_count(walk):
				var bottom := frames.get_frame_texture(walk, i).get_image().get_used_rect().end.y
				var off := 1 if spec == hero and i % 3 == 2 else 0
				assert_eq(bottom, int(FigureArt.about(spec["sheet"])["foot"][1]) - off, "%s %s frame %d" % [spec["sheet"], walk, i])
	assert_true(Figures.walk_of(hero)["level"], "the hero's hop is set down with Reduce motion")


## On a diagonal one foot goes before the other down the picture too: a run
## that hops as it does seen from the side, and is levelled by as much.
func test_a_diagonal_hops_as_the_side_does() -> void:
	var sprite := _hero()
	var gait := Gait.new(sprite, Figures.plain("warrior"))
	GameState.settings.reduce_motion = true
	for way: String in ["right", "down_right", "up_right", "down_left", "up_left"]:
		gait.halt()
		gait.walk(way, 0.0, 0.0)
		var down: Array[float] = []
		for step in 6:
			down.append(sprite.offset.y)
			gait.walk(way, gait.stride, 0.1)
		assert_eq(sprite.animation, StringName("walk_" + way))
		assert_eq(down, [0.0, 0.0, 1.0, 0.0, 0.0, 1.0] as Array[float], way)


func test_reduce_motion_walks_level() -> void:
	var sprite := _bobbing()
	var gait := Gait.new(sprite, Figures.plain("warrior"))
	gait.level = true
	gait.walk("right", 0.0, 0.0)
	assert_eq(sprite.offset.y, 0.0, "the rise shows")
	GameState.settings.reduce_motion = true
	gait.walk("right", 0.0, 0.0)
	assert_eq(sprite.frame, 0)
	assert_eq(sprite.offset.y, 1.0, "set down a whole pixel onto the steps' line")
	gait.walk("right", 6.0, 0.1)
	assert_eq(sprite.offset.y, 0.0, "a step stands where it is")
	gait.halt()
	assert_eq(sprite.offset.y, 0.0)

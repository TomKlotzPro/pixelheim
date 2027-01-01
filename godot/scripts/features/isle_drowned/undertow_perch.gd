class_name UndertowPerch
extends Node2D
## areas: travel
## The finest seat there is: the hero on the belfry's ledge, their legs over it, while
## the sea closes on the roofs of Undertow. Their node waits up there unseen, as in a
## boat (`Player.aloft`); any step, or E, brings them down.

## How long before a step is meant: the one that brought them up may still be held.
const SETTLES_S := 0.8
## The view looks out over the village.
const LOOKS := Vector2(-150, 74)
## The evening's hour it is at its best, in steps; from when one may wait for it, and
## what that takes.
const SUNSET := 790.0
const AFTERNOON := 560.0
const WAITS_S := 7.0
## How much faster the sea seems to come, watched from up there.
const HURRIES := 9.0

static var taken: UndertowPerch

var world: World
var _since := 0.0
var _layer := 0


static func climb(in_world: World) -> void:
	var perch := UndertowPerch.new()
	perch.world = in_world
	var seat: Array = WorldArt.about(UndertowLayer.FAMILY, "belfry")["seat"]
	perch.position = UndertowLayer.foot_of(Undertow.BELFRY) + Vector2(seat[0], seat[1]) - WorldArt.foot(UndertowLayer.FAMILY, "belfry")
	in_world.view.actors.add_child(perch)


func _ready() -> void:
	taken = self
	z_index = 1
	var hero := world.player
	hero.aloft = true
	hero.visible = false
	_layer = hero.collision_layer
	hero.collision_layer = 0
	hero.gait.halt()
	hero.position = position
	hero.reset_physics_interpolation()
	_hold_friends(true)
	Sound.play("stairs")
	for half: Vector2i in [Vector2i(ThroneSeat.HIPS + ThroneSeat.THIGHS, HeroArt.CELL), Vector2i(0, ThroneSeat.HIPS)]:
		var part := Sprite2D.new()
		part.texture = HeroArt.texture(GameState.upkeep.hero_clad())
		part.region_enabled = true
		part.region_rect = Rect2(0, half.x, HeroArt.CELL, half.y - half.x)
		part.centered = false
		part.position = Vector2(-HeroArt.CELL / 2.0, half.x - ThroneSeat.HIPS - 2 + (ThroneSeat.THIGHS if half.x == 0 else 0))
		part.material = Npc.rim_material()
		add_child(part)
	# The evening is waited for up there: the light goes as one watches.
	var hour := fposmod(GameState.world.steps, DayNight.DAY_CYCLE_STEPS)
	if hour >= AFTERNOON and hour < SUNSET:
		var to := GameState.world.steps + SUNSET - hour
		if GameState.settings.reduce_motion:
			GameState.world.steps = to
		else:
			create_tween().tween_property(GameState.world, "steps", to, WAITS_S)


func _hold_friends(held: bool) -> void:
	for friend in world.friends():
		friend.visible = not held
		friend.process_mode = Node.PROCESS_MODE_DISABLED if held else Node.PROCESS_MODE_INHERIT
		if not held:
			friend.come_up()


func _physics_process(delta: float) -> void:
	_since += delta
	var hero := world.player
	if not hero.position.is_equal_approx(position):
		queue_free()
		return
	world.camera_rig.ahead = LOOKS
	if _since > SETTLES_S and hero.heading() != Vector2.ZERO and Screen.holds() == 0:
		come_down()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and _since > SETTLES_S and Screen.holds() == 0:
		get_viewport().set_input_as_handled()
		come_down()


func come_down() -> void:
	var hero := world.player
	var foot := Undertow.at(Undertow.BELFRY.end - Vector2i(2, 0))
	hero.position = Packs.middle(foot)
	hero.face(Vector2.DOWN)
	hero.reset_physics_interpolation()
	world.player_cell = foot
	world.last_player_position = hero.position
	GameState.move_to(world.map, foot, hero.facing)
	queue_free()


func _exit_tree() -> void:
	if taken == self:
		taken = null
	if not is_instance_valid(world) or not is_instance_valid(world.player):
		return
	var hero := world.player
	hero.aloft = false
	hero.visible = true
	hero.collision_layer = _layer
	world.camera_rig.ahead = Vector2.ZERO
	_hold_friends(false)

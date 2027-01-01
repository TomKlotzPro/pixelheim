class_name Blizzard
extends Node2D
## areas: field travel story night combat +frostgate*
## The storm on the way up to the Frostgate, frame by frame, for as long as the
## map drawn with it stands (ClimbLayer): how hard it blows, the gusts told and
## then blown, the hero carried back down the road by one unless they stand in
## the lee, the flame in their lantern eaten by the wind, the cold and what it
## takes, their breath; and the pass that draws it over the world
## (shaders/blizzard.gdshader). At the sixth fire it drops in two seconds, and
## the sky opens. The rules are Climb's; what else of the game asks how hard it
## blows reads the numbers here.

## Seconds the storm takes to close in on whoever walks up into it, and to drop.
const COMES_S := 3.0
const DROPS_S := 2.0
## A fire warms them through, and a flame is taken from it, in this long.
const FIRE_WARMS_S := 0.6
## How far they see, in pixels: with no flame, with a whole one, and in a gust.
const SIGHT := 92.0
const FLAME_SIGHT := 26.0
const GUST_SIGHT := 26.0
## From how near a cairn, in pixels, the storm stands back from its fire whole,
## and from how far no more than a little.
const NEAR := Vector2(110, 210)
const FAR_HOLDS := 0.35
## The gust's way over the ground against its side: more down the road than
## across it. And the row nobody is blown past, the road out under it.
const DOWN := 1.6
const LAST_ROW := 44
## Reduce motion: the storm's clock this much slower, in one sheet of snow.
const CALMER := 0.45
## The hero's breath: how often, how long one hangs, from where over their feet.
const BREATH_S := 2.3
const HANGS_S := 1.3
const MOUTH := Vector2(0, -15)
const BREATH := Color(0.93, 0.96, 1.0)

## How hard it blows here (0 off the climb), for the light, the trees and the
## lamps (LightRig).
static var blows := 0.0
## The flame in the hero's lantern, 1 whole to 0 out; -1 off the climb, where a
## lantern is a lantern.
static var flame := -1.0
## The share of their pace the hero keeps.
static var pace := 1.0
## How far the clouds have opened since it dropped.
static var open_sky := 0.0

var view: MapView
var world: World
var strength := 0.0
var cold := 0.0
## The gust: told and blowing (0..1, eased), its side, whether the hero is out
## of the wind, and how far the last one carried them, in cells.
var told := 0.0
var gust := 0.0
var from := -1.0
var sheltered := false
var carried := 0.0
## Over: the last fire is lit.
var dropped := false
## The harness's: no gust but the ones it asks for (`--gust`).
var tame := false
var _n := 0
var _phase := "lull"
var _left := 0.0
var _calm := 0.0
var _now := 0.0
var _bite := 0.0
var _breath := 0.0
var _puffs: Array[Vector3] = []
var _pass: CanvasLayer
var _veil: ColorRect
var _flame: Sprite2D
## The ground as it is walked in the storm, for the lead.
var _ground: AStarGrid2D


## The storm over the map the hero is on, null for none.
static func here(of: World) -> Blizzard:
	if of == null or of.view == null or of.map == null or of.map.id != Climb.MAP or not is_instance_valid(of.view.actors):
		return null
	return of.view.actors.get_node_or_null("blizzard") as Blizzard


func _init() -> void:
	name = "blizzard"
	z_index = 6


func _ready() -> void:
	world = get_tree().current_scene as World
	_left = float(Climb.gust(0)["lull"])
	# Over the glow and under the HUD, on a layer of its own after the light's
	# (LightRig's wide glow does the same).
	_pass = CanvasLayer.new()
	_pass.layer = LightRig.GLOW_LAYER
	_pass.visible = false
	add_child(_pass)
	var copy := BackBufferCopy.new()
	copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	_pass.add_child(copy)
	_veil = ColorRect.new()
	_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material_ := ShaderMaterial.new()
	material_.shader = preload("res://shaders/blizzard.gdshader")
	_veil.material = material_
	_pass.add_child(_veil)


func _exit_tree() -> void:
	blows = 0.0
	flame = -1.0
	pace = 1.0
	open_sky = 0.0
	if is_instance_valid(_flame):
		_flame.queue_free()


## Whether the hero is in it: on this map, the map theirs.
func _here() -> bool:
	return world != null and world.view == view and world.map == view.data and is_instance_valid(world.player)


func _process(delta: float) -> void:
	if not _here():
		_pass.visible = false
		blows = 0.0
		flame = -1.0
		pace = 1.0
		return
	strength = move_toward(strength, 0.0 if dropped else 1.0, delta / (DROPS_S if dropped else COMES_S))
	blows = strength
	open_sky = 1.0 - strength if dropped else 0.0
	_now += delta * (CALMER if GameState.settings.reduce_motion else 1.0)
	if not dropped:
		sheltered = by_fire() or Climb.sheltered(view.data, world.player_cell)
		_blow(delta)
		_keep(delta)
	else:
		told = 0.0
		gust = 0.0
		cold = move_toward(cold, 0.0, delta / FIRE_WARMS_S)
	pace = lerpf(1.0, Climb.PACE, strength) * (1.0 - Climb.COLD_PACE * cold)
	_calm = move_toward(_calm, 1.0 if sheltered else 0.0, delta / 0.5)
	_breathe(delta)
	_show_flame()
	_draw_storm()


func _physics_process(delta: float) -> void:
	if gust <= 0.0 or not _here() or world.player.dead or world.player.stepping or sheltered:
		return
	# Across, then down: what stops one never stops the other. Never out by the
	# road they came up.
	var way := Vector2(-from, DOWN).normalized() * Climb.CARRIES * MapView.TILE / Climb.BLOWS_S * gust * delta
	var was := world.player.global_position
	world.player.move_and_collide(Vector2(way.x, 0))
	if world.player_cell.y < LAST_ROW:
		world.player.move_and_collide(Vector2(0, way.y))
	carried += was.distance_to(world.player.global_position) / MapView.TILE


## The wind's turns: a lull, a gust told, a gust.
func _blow(delta: float) -> void:
	_left -= delta
	if _left <= 0.0:
		match _phase:
			"lull":
				if tame:
					_left = INF
				else:
					tell(float(Climb.gust(_n)["from"]))
			"told":
				_phase = "blows"
				_left = Climb.BLOWS_S
				carried = 0.0
				Sound.play("dodge", false, 0.42, 7.0)
				world.camera_rig.shake(1.6, Climb.BLOWS_S, Vector2(-from, 0.4))
			_:
				_phase = "lull"
				_n += 1
				_left = INF if tame else float(Climb.gust(_n)["lull"])
	told = move_toward(told, 1.0 if _phase == "told" else 0.0, delta / (Climb.TOLD_S if _phase == "told" else 0.5))
	gust = move_toward(gust, 1.0 if _phase == "blows" else 0.0, delta / (0.18 if _phase == "blows" else 0.45))


## A gust is on its way from `side` (-1 the west): a wall of snow comes in from
## there, the rest of the air holds its breath, and it whistles.
func tell(side: float) -> void:
	from = side
	_phase = "told"
	_left = Climb.TOLD_S
	Sound.play("dodge", false, 0.72, 2.0)


## The flame and the cold, by a fire, in the lee and in the open.
func _keep(delta: float) -> void:
	var progression := GameState.progression
	if by_fire():
		if flame < 1.0 and Climb.FIRE_GIVEN in progression.story_seen:
			if flame <= 0.0:
				Sound.play("lantern_lit")
			flame = move_toward(maxf(flame, 0.0), 1.0, delta / FIRE_WARMS_S)
		cold = move_toward(cold, 0.0, delta / FIRE_WARMS_S)
	else:
		if flame < 0.0:
			flame = 1.0 if Climb.FIRE_GIVEN in progression.story_seen else 0.0
		var was := flame
		flame = Climb.burn(flame, delta, sheltered, gust > 0.0)
		if was > 0.0 and flame <= 0.0:
			Sound.play("douse")
			world.messages.flash(Text.t("The wind has your flame. The last fire will give you another."))
			world.hud.next.look_again()
		cold = Climb.chill(cold, delta, sheltered, flame > 0.0)
	_bite = _bite + delta if cold >= 1.0 and not world.player.dead else 0.0
	if _bite >= 1.0:
		_bite = 0.0
		var hero := world.player
		GameState.upkeep.hurt(ceili(float(GameState.hero.stats["maxHp"]) * Climb.COLD_BITES))
		hero.health.hp = GameState.hero.hp
		if hero.health.hp == 0:
			hero.die()


## Whether the hero stands by a fire: a cairn's that burns, or Gunnar's stove
## before the first does.
func by_fire() -> bool:
	var at := world.player.global_position
	var lit := GameState.progression.cairns
	for i in lit:
		if at.distance_to(ClimbLayer.foot(i)) < Climb.WARMTH * MapView.TILE:
			return true
	return lit == 0 and at.distance_to(MapView.center(Climb.GUNNAR)) < Climb.WARMTH * MapView.TILE


## The next cairn's fire takes: the storm stands back from it, for good.
func light(i: int) -> void:
	var progression := GameState.progression
	progression.cairns = maxi(progression.cairns, i + 1)
	for root in ClimbLayer.cairns(view):
		if int(root.get_meta(&"n")) <= i and not root.has_node("fire"):
			ClimbLayer.show_lit(root, true)
			var fire := root.get_node("fire") as Node2D
			fire.scale = Vector2.ONE * 0.2
			fire.create_tween().tween_property(fire, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	flame = 1.0
	cold = 0.0
	Sound.play("lamp_lit")
	GameState.save_now()
	world.hud.next.look_again()
	if progression.cairns >= Climb.CAIRNS.size():
		drop()


## The wind falls. What the storm threw across the pass sinks with it.
func drop() -> void:
	dropped = true
	_phase = "lull"
	Sound.duck(9.0)
	for cell in Climb.banked():
		view.data.shut.erase(cell)
	for node: Node2D in get_tree().get_nodes_in_group(ClimbLayer.LEFT):
		var sinks := node.create_tween()
		sinks.tween_property(node, "modulate:a", 0.0, DROPS_S)
		sinks.tween_callback(node.queue_free)
	for foe: Node in get_tree().get_nodes_in_group("mobs"):
		if foe is Enemy:
			(foe as Enemy).route.ground_changed()


## The hero comes to under the last fire they lit, whole, with nothing lost.
func hero_fell() -> void:
	var at := Climb.waking(GameState.progression)
	GameState.make_whole()
	cold = 0.0
	flame = 1.0
	_phase = "lull"
	_left = Climb.LULL.y
	gust = 0.0
	told = 0.0
	world.player.respawn(MapView.center(at))
	world.last_player_position = world.player.position
	world.camera_rig.cut()
	world.player.drawing.rise()
	GameState.save_now()
	world.messages.flash(Text.t("You wake by the fire. It kept some for you."))


## A step along the way to where the hero must go now: the next cairn with a
## flame in hand, back to the last fire without.
func next_step() -> Vector2i:
	var lit := GameState.progression.cairns
	var to := Climb.CAIRNS[mini(lit, Climb.CAIRNS.size() - 1)] if flame > 0.0 else Climb.waking(GameState.progression) + Vector2i.UP
	if flame <= 0.0 and lit == 0:
		return Climb.GUNNAR
	if _ground == null:
		_ground = Climb.ground(view.data)
	var way := _ground.get_id_path(world.player_cell, to + Vector2i.DOWN)
	return way[AHEAD] if way.size() > AHEAD + 1 else to


const AHEAD := 7


# --- What is seen of it ---------------------------------------------------------

func _show_flame() -> void:
	var drawing := world.player.drawing
	if drawing.held == null:
		return
	if not is_instance_valid(_flame):
		_flame = Sprite2D.new()
		_flame.centered = false
		_flame.material = Lights.unshaded()
		_flame.light_mask = 0
		_flame.position = Vector2(1, -1)
		drawing.held.add_child(_flame)
	_flame.visible = flame > 0.0
	if _flame.visible:
		var size := clampi(ceili(flame * 4.0), 1, 4)
		_flame.texture = WorldArt.texture(ClimbLayer.ART, "flame_%d" % size, 0 if GameState.settings.reduce_motion else int(_now * 8.0) % 3)


func _breathe(delta: float) -> void:
	_breath += delta * (1.0 + 0.6 * cold)
	if _breath >= BREATH_S and not world.player.dead:
		_breath = 0.0
		var at := world.player.global_position + MOUTH + world.player.facing * 4.0
		_puffs.append(Vector3(at.x, at.y, 0.0))
	for i in range(_puffs.size() - 1, -1, -1):
		_puffs[i] += Vector3(9.0 + 34.0 * strength * (1.0 - _calm), -5.0, 1.0) * delta
		if _puffs[i].z >= HANGS_S:
			_puffs.remove_at(i)
	queue_redraw()


func _draw() -> void:
	for puff in _puffs:
		var age := puff.z / HANGS_S
		var at := (Vector2(puff.x, puff.y) - global_position).floor()
		var tone := Color(BREATH, 0.62 * (1.0 - age))
		draw_rect(Rect2(at, Vector2(3, 2) + Vector2.ONE * floorf(age * 3.0)), tone)
		draw_rect(Rect2(at + Vector2(2 + floorf(age * 4.0), -1 - floorf(age * 2.0)), Vector2(2, 2)), tone)


func _draw_storm() -> void:
	_pass.visible = strength > 0.0 or cold > 0.0
	if not _pass.visible:
		return
	var look := _veil.material as ShaderMaterial
	var hero := world.player.global_position + Vector2(0, -8)
	var over := world.lights.world_view()
	var still: bool = GameState.settings.reduce_motion
	if look.get_shader_parameter("noise") == null:
		look.set_shader_parameter("noise", world.lights.noise)
	var fires := PackedVector4Array()
	var lit := GameState.progression.cairns
	for i in Climb.CAIRNS.size():
		var at := ClimbLayer.foot(i) + ClimbLayer.COALS
		var near := 1.0 - smoothstep(NEAR.x, NEAR.y, at.distance_to(hero))
		fires.append(Vector4(at.x, at.y + 12.0, 1.0 if i < lit else 0.0, lerpf(FAR_HOLDS, 1.0, near)))
	var light_ := world.lights.light
	for said: Array in [["view_origin", over[0]], ["view_size", over[1]], ["hero", hero], ["now", _now], ["strength", strength],
			["told", told], ["gust", gust], ["side", from], ["calm", _calm], ["cold", cold], ["fires", fires], ["sheets", 1.0 if still else 3.0],
			["sight", SIGHT + FLAME_SIGHT * maxf(flame, 0.0) - GUST_SIGHT * gust], ["light", Vector3(light_.r, light_.g, light_.b)]]:
		look.set_shader_parameter(said[0], said[1])

class_name PitCart
extends Node2D
## areas: travel field +blackiron*
## What the great wheel is for: by day, now and then, a cart of ore comes up out
## of the mine with a miner behind it, down the rails to their end, is emptied
## there and goes back down. It stops for whoever stands on the rails.

## The rails, down the screen: under the gate's lintel, their end, and how near
## the gate they are in its dark.
const RAIL := 424.0
const MOUTH := 80.0
const END := 119.0
const SILL := 12.0
const PACE := 12.0
## Seconds before the first cart, for whoever has just come, and between two; and
## how long each of its three loads is seen.
const FIRST := 4.0
const RESTS := Vector2(24, 50)
const TIPS := 1.1
const LOADS := ["tub_full", "tub_half", "tub_empty"]
## Where the ore is tipped: the foot of its heap, and the cells it stands on.
const HEAP := Vector2(397, 122)
const HEAP_ON: Array[Vector2i] = [Vector2i(24, 7), Vector2i(25, 7)]
## The miner's feet from the cart's: behind it coming up, round it, behind it
## going back.
const ROUND: Array[Vector2] = [Vector2(0, -9), Vector2(17, -6), Vector2(17, 9), Vector2(0, 11)]
const WALKS := 20.0
## Whoever stands this near ahead, in pixels, stops it.
const CLEAR := Vector2(18, 20)
## How far the cart reaches up the rails from its foot.
const DEEP := 8.0
## How much softer its ore falls for each pixel the hero is off, in dB.
const FAR_DB := -0.07
## No cart so many minutes before the shift comes up: it has the rails to itself.
const LAST := 45

var world: World
## "" (down below), "up", "tips" or "back": what the report's orecart= says.
var doing := ""
## Whether its wheels turn now, and are heard.
var rolls := false
var _miner := PitMiner.new("pit_tall", 1.0, false)
var _falls := Motes.burst(16, 0.42, 16.0, Vector2(38, 60), Vector2(0, 270))
var _tub: Sprite2D
var _wait := FIRST
var _side := Curve2D.new()
var _went := 0.0
var _emptied := 0
var _dice := RandomNumberGenerator.new()


func _init(view: MapView) -> void:
	add_to_group("decor")
	_tub = WorldArt.sprite(GreatWheel.FAMILY, LOADS[0])
	_tub.material = Npc.rim_material()
	var shadow := Sprite2D.new()
	shadow.texture = EnemyDrawing.shadow_texture(20)
	shadow.material = EnemyDrawing.foot_shade()
	shadow.position.y = -1.0
	add_child(shadow)
	add_child(_tub)
	_falls.position = Vector2(-8, -15)
	_falls.direction = Vector2(-0.8, -0.6)
	_falls.explosiveness = 0.4
	_falls.scale_amount_min = 1.0
	_falls.scale_amount_max = 2.0
	_falls.color = Color(0.45, 0.5, 0.62)
	add_child(_falls)
	position = Vector2(RAIL, MOUTH)
	visible = false
	view.actors.add_child(_miner)
	for at in ROUND:
		_side.add_point(at)


## Each second: the wait for the next one, while the wheel turns and somebody is
## near enough to see it come.
func keep_hours(steps: float) -> void:
	if doing != "" or not PitShift.turns(steps + LAST) or not GreatWheel.near_screen(self):
		return
	_wait -= 1.0
	if _wait <= 0.0:
		_begin("up", 0)


func _physics_process(delta: float) -> void:
	match doing:
		"":
			set_physics_process(false)
		"up":
			if _roll(1.0, ROUND[0], delta) and position.y >= END:
				_begin("tips", 0)
				_wait = TIPS * LOADS.size()
				_went = 0.0
		"tips":
			_wait -= delta
			_load(clampi(LOADS.size() - ceili(_wait / TIPS), 0, LOADS.size() - 1))
			_went = minf(_went + WALKS * delta, _side.get_baked_length())
			var at := _side.sample_baked(_went)
			_miner.walk(position + at, PitCrew.facing(_side.sample_baked(_went + 2.0) - at) if _went < _side.get_baked_length() - 2.0 else "up", delta)
			if _wait <= 0.0 and _went == _side.get_baked_length():
				_begin("back", 2)
		"back":
			if _roll(-1.0, ROUND[3], delta) and position.y <= MOUTH:
				_begin("", 2)
				_wait = _dice.randf_range(RESTS.x, RESTS.y)


func _begin(what: String, load: int) -> void:
	doing = what
	rolls = false
	set_physics_process(true)
	visible = what != ""
	_miner.appear(visible)
	_load(load)
	if what == "up":
		position.y = MOUTH
		_miner.position = position + ROUND[0]
		_shade(ROUND[0])
		for one: Node2D in [self, _miner]:
			one.reset_physics_interpolation()


func _load(load: int) -> void:
	if doing == "tips" and load != _emptied and world.player != null:
		Sound.play("cart_tips", true, 1.0, FAR_DB * world.player.global_position.distance_to(global_position))
		if not GameState.settings.reduce_motion:
			_falls.restart()
	_emptied = load
	_tub.texture = WorldArt.texture(GreatWheel.FAMILY, LOADS[load])
	_tub.offset = -WorldArt.foot(GreatWheel.FAMILY, LOADS[load])


## A tick along the rails, `way` down or up them, the miner's feet `behind` the
## cart's; false while somebody stands before it.
func _roll(way: float, behind: Vector2, delta: float) -> bool:
	var hero := world.player.global_position - (get_parent() as Node2D).global_position if world.player != null else Vector2.INF
	var ahead := (hero.y - position.y) * way - (DEEP if way < 0.0 else 0.0)
	var clear := absf(hero.x - RAIL) > CLEAR.x or ahead < -4.0 or ahead > CLEAR.y
	rolls = clear
	if clear:
		position.y += way * PACE * delta
	_miner.walk(position + behind, "down" if way > 0.0 else "up", delta)
	_shade(behind)
	return clear


## Both in the dark of the mine until they are out of its mouth.
func _shade(behind: Vector2) -> void:
	var out := (position.y - MOUTH) / SILL
	_tub.self_modulate = PitMiner.IN_ROCK.lerp(Color.WHITE, snappedf(clampf(out, 0.0, 1.0), 0.25))
	_miner.shade(PitMiner.IN_ROCK, out + behind.y / SILL)

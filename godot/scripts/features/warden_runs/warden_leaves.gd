class_name WardenLeaves
extends Node
## areas: combat dungeon +shafts*
## The Seam Warden's last wall gone: the day comes in, and for once it stops by
## itself. It sniffs, and walks out, slowly, its head down under the edge, over
## the grass and up the hill. Then it is paid as a fight won is, and what it
## slept on lies where it slept.

## Seconds it stands dead still, and sniffs; how it walks, in pixels a second,
## and the last of its way it is gone from sight over, in pixels.
const STILL := 1.2
const SNIFFS := 2.2
const WALKS := 38.0
const GOES := 40.0
## How low it goes under the edge, for how far.
const DUCKS := 0.82
const EDGE := 52.0
## The view goes over to it, that share of the way from the hero, and home as
## it is out from under the rock.
const LOOKS := 0.55
const LOOKS_EASE := 2.2

var brain: WardenBrain
var enemy: Enemy
var world: World
var _at := 0.0
var _gone := 0.0
var _sniffed := 0
var _way := PackedVector2Array()


func _init(of: WardenBrain) -> void:
	brain = of
	enemy = of.enemy
	world = of.world
	name = "warden_leaves"
	_way.append(enemy.global_position)
	for cell: Vector2 in [Vector2(41.5, 11.5), Vector2(47, 11), Vector2(52, 9), Vector2(57.5, 8.5)]:
		_way.append(cell * MapView.TILE)


func _ready() -> void:
	enemy.hunting = false
	enemy.collision_layer = 0
	enemy.collision_mask = 0
	enemy.facing = "right"
	enemy.play("idle")
	Sound.stop_music()
	world.soundscape.hush(Foes.BOSS_HUSH_S)
	world.camera_rig.follows = GameState.settings.reduce_motion


func _physics_process(delta: float) -> void:
	_at += delta
	# Nobody picks a fight with the hero while they watch it go (Foes.can_notice).
	world.foes.arrived_at = GameClock.played()
	if _at < STILL + SNIFFS:
		if _at > STILL + _sniffed * 0.7:
			_sniffed += 1
			world.fx.dust(enemy.global_position + Vector2(16, -26))
			Sound.play("whiff")
		return
	var far := 0.0
	for i in _way.size() - 1:
		far += _way[i].distance_to(_way[i + 1])
	var by := WALKS * delta
	_gone += by
	var left := _gone
	for i in _way.size() - 1:
		var leg := _way[i].distance_to(_way[i + 1])
		if left <= leg or i == _way.size() - 2:
			enemy.global_position = _way[i].move_toward(_way[i + 1], left)
			enemy.facing = Gait.dir_of(_way[i + 1] - _way[i])
			break
		left -= leg
	enemy.gait.walk(enemy.facing, by, delta)
	enemy.sprite.scale.y = enemy.rest_scale.y * (DUCKS if _gone < EDGE else minf(1.0, DUCKS + (_gone - EDGE) / 60.0))
	enemy.sprite.position.y = enemy.rest_at.y + enemy.feet * (1.0 - enemy.sprite.scale.y / enemy.rest_scale.y)
	enemy.modulate.a = clampf((far - _gone) / GOES, 0.0, 1.0)
	if _gone >= far:
		set_physics_process(false)
		_pay()


func _process(delta: float) -> void:
	var rig := world.camera_rig
	if rig.follows:
		return
	if _gone > EDGE * 2.5 or world.player.dead:
		rig.take_back()
		return
	var mid := world.player.global_position.lerp(enemy.global_position, LOOKS) + Vector2(0, rig.frame_lift())
	rig.camera.global_position = rig.camera.global_position.lerp(mid, 1.0 - exp(-LOOKS_EASE * delta))


## The hero off elsewhere in the middle of it: the view is theirs again.
func _exit_tree() -> void:
	if not world.camera_rig.follows and world.camera_rig.is_inside_tree():
		world.camera_rig.take_back()


## Gone: what the fight always gave, from where it slept.
func _pay() -> void:
	enemy.dying = true
	enemy.stood_down = true
	enemy.global_position = enemy.home
	enemy.fighter["spared"] = true
	world.foes.stood += 1
	world.foes.on_enemy_died(enemy)
	WardenOutside.lead(world.map)
	WardenHall.of(world.view).told = brain.describe()
	world.hud.cards.title_card(Text.t("Out at last"), Text.t("The Seam Warden has gone up the hill."))
	world.messages.make_way()
	Sound.play("stood_down")
	enemy.queue_free()

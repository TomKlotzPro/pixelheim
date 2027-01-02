class_name PitMiner
extends Node2D
## areas: travel field night +blackiron*
## One of Blackiron's shift on the road (PitCrew): the feet on the node's spot as
## a villager's, a step of their own, and a lamp that lights in the hand or on
## the cap. Nobody to talk to, and nothing to bump into.

const HALO := 10
const GLOW := 0.28
const REACH := 44.0
## How dark they are in the mouth of the mine and in a lit door.
const IN_ROCK := Color(0.3, 0.2, 0.32)
const IN_DOOR := Color(0.42, 0.26, 0.2)

## How far they are along the way, under 0 before they are out, and how far to
## the side of it, round whoever stands there.
var went := 0.0
var aside := 0.0
var _sprite := AnimatedSprite2D.new()
var _lit := AnimatedSprite2D.new()
var _halo := Sprite2D.new()
var _light: PointLight2D
var _gait: Gait


func _init(look: String, step: float, lights: bool) -> void:
	add_to_group("decor")
	var worn := Figures.villager(look)
	_sprite.sprite_frames = Figures.frames(worn)
	_sprite.position.y = Figures.lift(worn)
	_sprite.material = Npc.rim_material()
	_lit.sprite_frames = FigureArt.lit(worn)
	_lit.visible = _lit.sprite_frames != null
	_lit.position = _sprite.position
	_lit.material = Lights.unshaded()
	_halo.texture = Lights.glow_texture(HALO, Lights.LAMP, GLOW, 4)
	_halo.material = Lights.glow()
	_halo.z_index = 5
	add_child(EnemyDrawing.ground_shadow(_sprite, 1.0, _sprite.position.y))
	for part: Node2D in [_sprite, _lit, _halo]:
		add_child(part)
	if lights:
		_light = Lights.make(Vector2.ZERO, REACH, Lights.LAMP, SettlementsLayer.LANTERN_ENERGY, true)
		add_child(_light)
	_gait = Gait.new(_sprite, worn, step)
	appear(false)


func appear(on: bool) -> void:
	visible = on
	if _light != null:
		_light.set_meta("unlit", not on)


## Drawn at `at`, heading `dir`, having come there from where they stood.
func walk(at: Vector2, dir: String, delta: float) -> void:
	var moved := position.distance_to(at)
	position = at
	if moved > 0.01:
		_gait.walk(dir, moved, delta)
	elif _gait.rest(delta):
		_sprite.play(Figures.pick(_sprite.sprite_frames, "idle", dir))
	# A lamp on the cap isn't seen from behind: only what it lights, before them.
	_lit.visible = _lit.sprite_frames != null and _lit.sprite_frames.has_animation(_sprite.animation)
	_halo.visible = _lit.visible
	if _lit.visible:
		_lit.animation = _sprite.animation
		_lit.frame = _sprite.frame
		_lit.offset = _sprite.offset
		var frame := _lit.sprite_frames.get_frame_texture(_lit.animation, _lit.frame)
		var flame := Ink.used(frame)
		_halo.position = (Vector2(flame.position) + flame.size / 2.0 - frame.get_size() / 2.0 + _lit.position + _lit.offset).round()
	if _light != null:
		_light.position = Vector2(0, -4) + Vector2(Gait.VECTORS[dir]) * 6.0


## In the dark of the mine or the light of the door, all of them but the lamp:
## `share` of the way out of it.
func shade(dark: Color, share: float) -> void:
	_sprite.self_modulate = dark.lerp(Color.WHITE, snappedf(clampf(share, 0.0, 1.0), 0.25))

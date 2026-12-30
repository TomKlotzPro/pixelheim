class_name LittleOne
extends Node2D
## areas: town travel story +overworld*
## One of the two who take the sausages: a pair of eyes under Hortense's cart, who
## bolts behind her skirts as somebody comes near, and back under once they have
## gone. Fed, it comes out and stays out, and sleeps there at night.

## How near the cart sends it to her, how far lets it back under, and how fast it
## goes, in pixels and pixels a second.
const NEAR := 76.0
const FAR := 120.0
const BOLTS := 120.0
## Its eyes over the ground, in the cart's dark; shut once in a while, so long.
const EYES := -6.0
const BLINKS_S := 0.14
const LOOKS_S := 2.6

var kind := ""
## Who it is shy of (the feature sets it), and whether it still is.
var hero: Node2D
var fed := false
var sprite: AnimatedSprite2D
var eyes: Sprite2D
var _scared := false
## Out for the first time, it says so once.
var _glad := false


func _init(of_kind := "dog") -> void:
	kind = of_kind
	fed = GameState.has_seen(Tracks.MET)
	var spec := Pets.sheet(kind, 0, TracksLayer.KINDS[kind])
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = Figures.frames(spec)
	sprite.offset.y = -FigureArt.feet(spec)
	sprite.material = Npc.rim_material()
	sprite.play("idle_right")
	var shadow := EnemyDrawing.ground_shadow(sprite, 1.0, sprite.offset.y)
	shadow.show_behind_parent = true
	sprite.add_child(shadow)
	sprite.visible = fed
	add_child(sprite)
	eyes = WorldArt.sprite(TracksLayer.ART, "eyes_" + kind)
	eyes.position.y = EYES
	eyes.material = Lights.unshaded()
	eyes.visible = not fed
	add_child(eyes)
	position = TracksLayer.OUT[kind] if fed else TracksLayer.UNDER[kind]


func _ready() -> void:
	if GameState.settings.reduce_motion:
		return
	var blink := eyes.create_tween().set_loops()
	blink.tween_interval(LOOKS_S * (1.0 if kind == "dog" else 1.37))
	blink.tween_property(eyes, "modulate:a", 0.0, 0.0)
	blink.tween_interval(BLINKS_S)
	blink.tween_property(eyes, "modulate:a", 1.0, 0.0)


## Where it is: under the cart, behind her, or out (the report's).
func place() -> String:
	return "out" if fed else "behind" if _scared else "under"


func _physics_process(delta: float) -> void:
	if is_instance_valid(hero):
		var off := hero.position.distance_to(TracksLayer.UNDER[kind])
		_scared = off < (FAR if _scared else NEAR)
	var to: Vector2 = TracksLayer.OUT[kind] if fed else TracksLayer.BEHIND[kind] if _scared else TracksLayer.UNDER[kind]
	var hidden := not fed and not _scared and position == to
	sprite.visible = not hidden
	eyes.visible = hidden
	if position != to:
		_play("walk", to.x - position.x)
		position = position.move_toward(to, BOLTS * delta)
		_glad = fed
	elif _glad:
		_glad = false
		sprite.play("joy_right")
	elif not hidden and not (sprite.is_playing() and sprite.animation == &"joy_right"):
		var looks := hero.position.x - position.x if is_instance_valid(hero) else 1.0
		if not fed:
			# Behind her, each peeps out on its own side.
			looks = -1.0 if kind == "dog" else 1.0
		_play("sleep" if fed and DayNight.is_night(GameState.world.steps) else "sit" if fed else "idle", looks)


func _play(act: String, way: float) -> void:
	var anim := act + ("_left" if way < 0.0 else "_right")
	if sprite.animation != anim:
		sprite.play(anim)

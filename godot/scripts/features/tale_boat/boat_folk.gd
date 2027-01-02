class_name BoatFolk
extends Node2D
## areas: travel story
## Somebody of Saltmere for as long as the boat's tale needs them, by their own sheet:
## they stand, walk where `walk_to` says, hop and say a word. Whoever they are is out
## of the street meanwhile (MastScene).

const WAITS := "waits"
## How near the hero has a word with who waits for one, in pixels.
const REACH := 40.0

var frames: SpriteFrames
var figure := AnimatedSprite2D.new()
var _gait: Gait
var _faces := "down"
var _mark: Sprite2D
var _said: Label


static func stands(on: Node2D, sprite: String, at: Vector2, face: String) -> BoatFolk:
	var out := BoatFolk.new()
	var art := Figures.villager(Faces.drawn_as(sprite))
	out.position = at
	out.frames = Figures.frames(art)
	out.figure.sprite_frames = out.frames
	out.figure.material = Npc.rim_material()
	out.figure.position.y = rise(sprite)
	out.add_child(EnemyDrawing.ground_shadow(out.figure, 1.0, out.figure.position.y))
	out.add_child(out.figure)
	out._gait = Gait.new(out.figure, art, 1.0)
	out.add_to_group("decor")
	on.add_child(out)
	out.face(face)
	return out


## Here for a word: walked round as a villager is, and asked before the fish are
## (Interaction.fishing_here).
func waits() -> BoatFolk:
	add_to_group(WAITS)
	var box := Npc.body_of(-28.0 + FigureArt.GROUND)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = box.size
	shape.shape = rect
	shape.position = box.get_center() - Vector2(0, FigureArt.GROUND)
	var body := StaticBody2D.new()
	body.add_child(shape)
	add_child(body)
	return self


## Whether somebody here for a word is at `hero`'s elbow.
static func waits_by(hero: Node2D) -> bool:
	return hero.get_tree().get_nodes_in_group(WAITS).any(func(who: Node2D) -> bool:
		return not who.is_queued_for_deletion() and who.position.distance_to(hero.position) < REACH)


## How high over their feet `sprite` is drawn.
static func rise(sprite: String) -> float:
	return Figures.lift(Figures.villager(Faces.drawn_as(sprite))) - FigureArt.GROUND


func face(way: String) -> void:
	_faces = way
	figure.play(Figures.pick(frames, "idle", way))


## On to `at`, drawn walking there.
func walk_to(at: Vector2, delta: float) -> void:
	var by := at - position
	position = at
	if by.length() > 0.01:
		_faces = Gait.dir_of(by)
		_gait.walk(_faces, by.length(), delta)


func hop(high := 7.0) -> void:
	if GameState.settings.reduce_motion or figure.has_meta("hops"):
		return
	figure.set_meta("hops", true)
	var at := figure.position.y
	var tween := create_tween()
	tween.tween_property(figure, "position:y", at - high, 0.12).set_ease(Tween.EASE_OUT)
	tween.tween_property(figure, "position:y", at, 0.16).set_ease(Tween.EASE_IN)
	tween.tween_callback(figure.remove_meta.bind("hops"))


## The pixels they are drawn in, for E to stand over.
func drawn() -> Rect2:
	return Rect2(position + Vector2(-8, -28), Vector2(16, 28))


## Their mark over them (a word still to have with them), or none.
func marked(on: bool) -> void:
	if on == (_mark != null):
		return
	if not on:
		_mark.queue_free()
		_mark = null
		return
	_mark = Npc.mark_sprite("offer", false)
	_mark.position = Vector2(-_mark.texture.get_width() / 2.0, -31.0 - _mark.texture.get_height()).round()
	add_child(_mark)


## Sat down where the mast left them; the head bowed, for who is not drawn sitting.
func felled() -> void:
	figure.play(Figures.pick(frames, "sit" if frames.has_animation("sit_down") else "grave", "down"))


## One word at a time: the last is taken back as the next is said.
func say(world: World, text: String) -> void:
	if is_instance_valid(_said):
		_said.queue_free()
	_said = world.fx.say(text, position + Vector2(0, -42))

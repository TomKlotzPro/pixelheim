class_name CheeseFolk
extends Node2D
## areas: town story quest
## Somebody of the village (or the goose) for as long as the cheese needs them:
## their own sheet, walking where `goal` says, free to run and to jump as no Npc
## is. Whoever they are is out of the street meanwhile (CheeseStage.keep).

## Their feet under their middle, as an Npc's.
const FOOT := FigureArt.GROUND

var who := ""
var goal := Vector2.INF
var pace := 90.0
## The way they turn once there, if it matters.
var then_face := ""
var is_goose := false
var _body: Node2D
var _gait: Gait
var _faces := "down"
var _ran := 0.0


## `sprite` ("goose" for her) standing with their feet `at`.
static func stands(stage: Node2D, sprite: String, at: Vector2, face := "down", who_id := "") -> CheeseFolk:
	var out := CheeseFolk.new()
	out.who = who_id
	out.is_goose = sprite == "goose"
	out.position = at
	if out.is_goose:
		var bird := WorldArt.sprite(CheeseWheel.ART, "goose")
		bird.material = Juice.fighter_material()
		out._body = bird
		out.add_child(bird)
	else:
		var art := Figures.villager(Faces.drawn_as(sprite))
		var size: float = art.get("scale", 1.0)
		var figure := AnimatedSprite2D.new()
		figure.sprite_frames = Figures.frames(art)
		figure.scale = Vector2.ONE * size
		figure.material = Npc.rim_material()
		figure.position.y = Figures.lift(art) * size - FOOT
		out.add_child(EnemyDrawing.ground_shadow(figure, size, figure.position.y))
		out.add_child(figure)
		out._body = figure
		out._gait = Gait.new(figure, art, size)
	stage.add_child(out)
	out.face(face)
	return out


func face(dir: String) -> void:
	_faces = dir
	if is_goose:
		(_body as Sprite2D).flip_h = dir == "left"
		(_body as Sprite2D).offset.x = -WorldArt.foot(CheeseWheel.ART, "goose").x if dir != "left" else WorldArt.foot(CheeseWheel.ART, "goose").x - WorldArt.size(CheeseWheel.ART, "goose").x
	else:
		act("idle")


## What they do on the spot ("give", "glad", "idle").
func act(anim: String) -> void:
	if not is_goose:
		var figure := _body as AnimatedSprite2D
		figure.play(Figures.pick(figure.sprite_frames, anim, _faces))


func look_at_spot(at: Vector2) -> void:
	face(Gait.dir_of(at - position) if not is_goose else "left" if at.x < position.x else "right")


func _process(delta: float) -> void:
	if goal == Vector2.INF:
		return
	var from := position
	position = position.move_toward(goal, pace * delta)
	var moved := position - from
	if is_goose:
		_ran += moved.length()
		if absf(moved.x) > 0.05:
			face("left" if moved.x < 0.0 else "right")
		(_body as Sprite2D).texture = WorldArt.texture(CheeseWheel.ART, "goose", int(_ran / 6.0) % 4)
	elif moved.length() > 0.01:
		_faces = Gait.dir_of(moved)
		_gait.walk(_faces, moved.length(), delta)
	elif _gait.rest(delta):
		if then_face != "":
			_faces = then_face
			goal = Vector2.INF
		act("idle")


func hop(high := 8.0) -> void:
	hops(_body, high)


## `body` up and down again, feet and all.
static func hops(body: Node2D, high := 8.0) -> void:
	if GameState.settings.reduce_motion or body.has_meta("hops"):
		return
	body.set_meta("hops", true)
	var at := body.position.y
	var tween := body.create_tween()
	tween.tween_property(body, "position:y", at - high, 0.13).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(body, "position:y", at, 0.16).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(body.remove_meta.bind("hops"))


func say(world: World, text: String) -> void:
	world.fx.say(text, position + Vector2(0, -40))

class_name AfternoonHerd
extends AfternoonPlay
## areas: town story
## The goose off the square, or the hen home by the new gate: it walks away
## from whoever comes near, and looks for a way round them. The closer, the
## faster; run at it and it scatters, a second of its own.

const SEES := 46.0
const TOO_NEAR := 17.0
## The goose's numbers and the hen's: where each starts and is wanted (a box,
## in cells), what it keeps to, its walk, and how long superb and good take.
const GOOSE := {"from": Vector2(40, 29), "to": Rect2(31, 34.6, 19, 1.6), "in": Rect2(31, 21, 19, 15.2), "pace": 44.0, "best": 30.0, "good": 60.0}
const HEN := {"from": Vector2(7.4, 11), "to": Rect2(11.7, 12.9, 1.6, 1.6), "in": Rect2(6.6, 11, 21.4, 3), "pace": 36.0, "best": 25.0, "good": 55.0}

var it: Dictionary
var who: AnimatedSprite2D
var goose := true
var _way := Vector2.DOWN
var _scared := 0.0
var _scares := 0
var _left := false
var _voice := 0.0


func _set_out() -> void:
	goose = row["do"] == "herd"
	it = GOOSE if goose else HEN
	var start := at(it["from"].x, it["from"].y)
	if goose:
		who = beast(["goose_stand", "goose_walk", "goose_honk", "goose_low"], start)
	else:
		who = FarmAnimals.stand("hen_brown", "right")
		who.position = start
		stand(who)


func _tick(delta: float) -> void:
	_scared -= delta
	_voice -= delta
	var off := who.position - hero()
	var near := off.length()
	var goal := Rect2(it["to"].position * TILE, it["to"].size * TILE)
	if goal.has_point(who.position):
		_home()
		return
	if near < TOO_NEAR and _scared <= 0.0:
		# Run at: it goes where it likes, over their feet if need be.
		_scared = 0.9
		_scares += 1
		_way = off.normalized().rotated(0.9 if _scares % 2 == 0 else -0.9)
		_speaks()
		cheer()
	if near > SEES and _scared <= 0.0:
		_look(Vector2.ZERO)
		return
	var wanted := off.normalized()
	if _scared <= 0.0:
		_way = _way.slerp(wanted, minf(1.0, 7.0 * delta)) if absf(_way.angle_to(wanted)) < 3.0 else wanted
	var pace: float = it["pace"] * (2.0 if _scared > 0.0 else remap(clampf(near, TOO_NEAR, SEES), TOO_NEAR, SEES, 1.35, 0.45))
	var went := _step(_way * pace * delta)
	if went == Vector2.ZERO:
		# In a corner: along the wall, the way that leads from them.
		for turn: float in [1.2, -1.2, 2.2, -2.2]:
			went = _step(_way.rotated(turn) * pace * delta)
			if went != Vector2.ZERO:
				_way = _way.rotated(turn)
				break
	_look(went)
	if near < SEES * 0.7:
		cheer()


func _step(by: Vector2) -> Vector2:
	var to := slid(who.position, by)
	if not Rect2(it["in"].position * TILE, it["in"].size * TILE).has_point(to):
		to = slid(who.position, Vector2(by.x, 0.0))
		if not Rect2(it["in"].position * TILE, it["in"].size * TILE).has_point(to):
			to = slid(who.position, Vector2(0.0, by.y))
			if not Rect2(it["in"].position * TILE, it["in"].size * TILE).has_point(to):
				return Vector2.ZERO
	var went := to - who.position
	who.position = to
	return went


func _look(went: Vector2) -> void:
	if absf(went.x) > 0.05:
		_left = went.x < 0.0
	if goose:
		show_as(who, "goose_honk" if _scared > 0.5 else "goose_stand" if went == Vector2.ZERO else "goose_walk", _left)
	else:
		who.play(("idle_" if went == Vector2.ZERO else "walk_") + ("left" if _left else "right"))


func _speaks() -> void:
	if _voice <= 0.0:
		_voice = 0.8
		Sound.play("goose" if goose else "animal_hen", true, 0.8 if goose else 1.0)


func _home() -> void:
	_speaks()
	var late := clock + _scares * 4.0
	var grade := Afternoons.SUPERB if late < it["best"] else Afternoons.GOOD if late < it["good"] else Afternoons.POOR
	if goose:
		# She bows to whoever never ran.
		show_as(who, "goose_low" if grade == Afternoons.SUPERB else "goose_honk", _left)
	else:
		who.play("idle_right")
	Sound.play("gather")
	hurrah()
	end(grade)


## The goose goes on into the river, as if it had been her idea.
func _go_off(node: Node2D) -> void:
	if not goose or not over:
		super(node)
		return
	show_as(who, "goose_walk", _left)
	var tween := who.create_tween()
	tween.tween_property(who, "position:y", who.position.y + 30.0, 1.5)
	tween.tween_callback(_fade.bind(who))


func _bot() -> void:
	var goal: Vector2 = (it["to"].position + it["to"].size / 2.0) * TILE
	if goose:
		goal.x = who.position.x
	var behind := who.position + goal.direction_to(who.position) * 30.0
	# Round it, never through it.
	if hero().distance_to(behind) > 30.0 and hero().distance_to(who.position) < 40.0:
		world.player.scripted_dir = who.position.direction_to(hero()).rotated(1.3 if (hero() - who.position).cross(behind - who.position) > 0.0 else -1.3)
	else:
		walk_to(behind, 4.0)

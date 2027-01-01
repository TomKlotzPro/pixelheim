class_name AfternoonBetween
extends AfternoonPlay
## areas: town story
## The goose on guard before the castle: visitors come along, one after the
## other, she puts her neck down (one sees whom she means), and runs at them.
## Stood in her way, she stops short, and salutes.

const POST := Vector2(121.5, 24.6)
const COMES := [Vector2(112, 26.6), Vector2(121.5, 30.5), Vector2(112, 28.2), Vector2(127, 29.3), Vector2(112, 26.6)]
const WHO := ["crowd_reader", "crowd_shawl", "crowd_carrier", "crowd_elder", "crowd_grey"]
const BELL := Vector2(121.5, 21.4)
const WARNS := 1.5
const RUNS := 118.0
const REACH := 15.0

var goose: AnimatedSprite2D
var visitor: Visitor
var saved := 0
var bitten := 0
var _turn := 0
var _state := "wait"
var _since := 0.0
var _from := Vector2.ZERO


func _set_out() -> void:
	# She has left her post by the door for the day.
	for posted: Node in world.view.actors.get_children():
		if posted is Node2D and not posted is Npc and posted != world.player and posted.position.distance_to(at(122, 19) + Vector2(0, 8)) < 14.0:
			posted.hide()
			tree_exiting.connect(posted.show)
	goose = beast(["goose_stand", "goose_walk", "goose_honk", "goose_low"], at(POST.x, POST.y), 9.0)


func _begin() -> void:
	# A goose's neck is a small thing: the view comes down to it.
	world.camera_rig.close = true
	_next()


func _leave() -> void:
	super()
	world.camera_rig.close = false


func _next() -> void:
	if _turn >= WHO.size():
		hurrah()
		end([Afternoons.POOR, Afternoons.POOR, Afternoons.POOR, Afternoons.POOR, Afternoons.GOOD, Afternoons.SUPERB][saved])
		return
	visitor = Visitor.new(WHO[_turn], at(COMES[_turn].x, COMES[_turn].y))
	stand(visitor)
	visitor.modulate.a = 0.0
	visitor.create_tween().tween_property(visitor, "modulate:a", 1.0, 0.4)
	_turn += 1
	_go("comes")
	# A breath, and time to read how, the first time.
	_since = -2.2 if _turn == 1 else -0.7


func _go(state: String) -> void:
	_state = state
	_since = 0.0


func _tick(delta: float) -> void:
	_since += delta
	var mine := at(POST.x, POST.y)
	var to := visitor.position - goose.position
	match _state:
		"comes":
			_home(mine, delta)
			if _since < 0.0:
				visitor.halt(delta)
				return
			visitor.go(mine, 46.0, delta)
			if visitor.position.distance_to(mine) < 92.0 and goose.position.distance_to(mine) < 4.0 and _since > 1.0:
				Sound.play("goose", false, 0.8)
				say("!", visitor.position + Vector2(0, -36))
				if _turn < 3:
					cheer(_turn - 1)
				_go("warns")
		"warns":
			visitor.halt(delta)
			show_as(goose, "goose_low", to.x < 0.0)
			if _since > maxf(0.9, WARNS - _turn * 0.12):
				_from = goose.position
				_go("runs")
		"runs":
			visitor.halt(delta)
			goose.position += to.limit_length(RUNS * delta)
			show_as(goose, "goose_low", to.x < 0.0)
			if goose.position.distance_to(hero()) < REACH:
				saved += 1
				Sound.play("goose", false, 1.1)
				show_as(goose, "goose_honk", to.x < 0.0)
				say([Text.t("...Majesty."), Text.t("Honk."), Text.t("Honk?"), Text.t("(She salutes.)"), Text.t("Honk, honk.")][_turn - 1], goose.position + Vector2(0, -38))
				get_tree().create_timer(1.0, false).timeout.connect(cheer.bind(2))
				_go("leaves")
			elif to.length() < 11.0:
				bitten += 1
				Sound.play("foe_bite")
				Sound.play("goose", false, 0.7)
				say(Text.t("OW!"), visitor.position + Vector2(0, -36))
				get_tree().create_timer(1.0, false).timeout.connect(cheer.bind(3))
				_go("bitten")
		"leaves":
			if _since > 0.8:
				_home(mine, delta)
			if _walks(at(BELL.x, BELL.y), 46.0, delta):
				Sound.play("bell_ring", false)
				_off()
		"bitten":
			_home(mine, delta)
			if visitor.go(at(COMES[_turn - 1].x, COMES[_turn - 1].y), 95.0, delta):
				_off()


## The visitor on towards `to`, round whoever stands in the way.
func _walks(to: Vector2, pace: float, delta: float) -> bool:
	var way := visitor.position.direction_to(to)
	for body: Vector2 in [hero(), goose.position]:
		var off := body - visitor.position
		if off.length() < 20.0 and off.dot(way) > 0.0 and visitor.position.distance_to(to) > 20.0:
			visitor.go(visitor.position + way.rotated(-1.3 if way.cross(off) > 0.0 else 1.3) * 16.0, pace, delta)
			return false
	return visitor.go(to, pace, delta)


func _off() -> void:
	var gone := visitor
	gone.create_tween().tween_property(gone, "modulate:a", 0.0, 0.3)
	_next()


func _home(mine: Vector2, delta: float) -> void:
	var by := (mine - goose.position).limit_length(44.0 * delta)
	goose.position += by
	show_as(goose, "goose_walk" if by.length() > 0.05 else "goose_stand", by.x < -0.05 or (by.length() <= 0.05 and visitor.position.x < goose.position.x))


func _bot() -> void:
	walk_to(goose.position.lerp(visitor.position, 0.5) if _state in ["warns", "runs"] else at(POST.x - 1.5, POST.y + 1.5), 5.0)

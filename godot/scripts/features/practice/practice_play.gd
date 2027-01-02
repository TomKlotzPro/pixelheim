class_name PracticePlay
extends AfternoonPlay
## areas: town combat
## One exercise on the practice ground (Practice), with the hero's own keys: what its kinds
## share. Whoever teaches comes over, has a word and goes home; what is aimed at there is the
## swing's `mark`, and each blow, shot or spell of the hero's comes to `struck`, for nothing.
## Walking off ends it, and nothing is lost by it.

const MIDDLE := Vector2(1034, 404)
## Further than this from the middle they have walked off.
const OFF := 6.0 * TILE
## What is set out is solid only once the hero is this far off it: a candle that rose on their
## toes held them there for good, between it, the stone they had pressed E on and the river.
const CLEAR := 16.0
## Where whoever teaches stands, some grass between them and the wall of Mirelle's bank, where their words
## are from there, off the candles, and where they come from and go back to.
const STANDS := Vector2(990, 428)
const WORDS := Vector2(-40, -34)
const COMES := Vector2(806, 428)
## Where the hero's animal waits meanwhile, by the road: a grown one stood before the candles.
const PET_WAITS := Vector2i(61, 21)
## By night a lantern hangs on each end post of the ropes (from ROPES), and how far they shine:
## an arm coming round, or a target, was dark on the dark. The candles are their own light.
const LANTERNS: Array[Vector2] = [Vector2(-30, -17), Vector2(27, -17)]
const LANTERN_REACH := 104.0
## How long the village's ways have them walk, and what is said stays up.
const WALK := 74.0
const SAID_S := 2.0

## The harness's plays it badly.
var badly := false
var teacher: Teacher
## Their words for this exercise, {} with nobody about.
var words := {}
var _queue: Array[String] = []
var _quiet := 0.0
var _slipped := 0


func centre() -> Vector2:
	return MIDDLE


## The day's first, or one after it.
func _begin() -> void:
	_clear(true)
	if row["kind"] != "candles" and Weather.lamps_lit(world.map, GameState.world.steps):
		_hang_lanterns()
	for row_: Dictionary in Practice.rules()["teachers"]:
		teacher = _come(row_)
		if teacher != null:
			words = row_
			break
	var first := Practice.done(GameState) == 0
	if teacher == null:
		world.messages.flash(Practice.rules()["alone"][row["kind"]])
	else:
		tell(words[row["kind"]]["how" if first else "again"])


func _hang_lanterns() -> void:
	var posts := Node2D.new()
	posts.position = PracticeGround.ROPES + Vector2.DOWN
	for at in LANTERNS:
		KeptThings.lamp(posts, at).add_child(Lights.make(Vector2(0, 8), LANTERN_REACH, Lights.LAMP, Lights.LAMP_ENERGY, true))
	world.actors.add_child(posts)
	_things.append(posts)


## Nothing stands before what has to be seen: the hero's animal, nor the candle on its stone.
func _clear(on: bool) -> void:
	if world.pet != null:
		world.pet.waits_at = PET_WAITS if on else Pet.NO_CELL
	var candle := world.view.actors.get_node_or_null("practice_" + PracticeGround.CANDLE) as Node2D
	if candle != null:
		candle.visible = not on


## Whoever it is of `teachers`, over from their wall, or back from the way home; null when
## they are not about.
func _come(row_: Dictionary) -> Teacher:
	for one: Node in world.actors.get_children():
		if one is Teacher and is_instance_valid(one.who) and one.who.data["id"] == row_["who"]:
			one.come()
			return one
	for who: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if who.data["id"] == row_["who"] and not who.away:
			var out := Teacher.new(row_["look"], COMES)
			out.who = who
			out.come()
			who.set_away(true)
			world.actors.add_child(out)
			return out
	return null


## Whoever teaches has come over, and what they say has had its time: nobody reads and watches.
func told() -> bool:
	return teacher == null or clock > 6.0 or teacher.there and _queue.is_empty() and _quiet <= 0.0


## A line of whoever teaches, one at a time, once they are there.
func tell(line: String) -> void:
	if teacher != null and line not in _queue:
		_queue.append(line)


func _process(delta: float) -> void:
	_quiet -= delta
	if _quiet > 0.0 or _queue.is_empty() or teacher == null or not teacher.there:
		return
	say(_queue.pop_front(), teacher.position + WORDS)
	_quiet = SAID_S


## Something missed: a word of it now and then, not at each.
func slip() -> void:
	_slipped += 1
	if _slipped % 3 == 1 and words.has(row["kind"]) and _queue.is_empty():
		tell(words[row["kind"]]["slip"])


func _physics_process(delta: float) -> void:
	super(delta)
	for node in _things:
		if is_instance_valid(node) and node is StaticBody2D and hero().distance_to(node.position) > CLEAR:
			(node as StaticBody2D).collision_layer = 1
	if not over and hero().distance_to(MIDDLE) > OFF:
		end(Afternoons.MISSED)


func end(grade: int) -> void:
	world.player.swing.mark = null
	super(grade)


func _leave() -> void:
	world.player.swing.mark = null
	_clear(false)
	if teacher != null and is_instance_valid(teacher):
		teacher.go_home()
	super()


## The hero's blow, shot or spell has gone off; `finds(at, radius)` is whether it reaches
## what stands there (Feature.struck).
func struck(_finds: Callable) -> void:
	pass


## Whoever teaches, walking over from their wall or their gate and back.
class Teacher extends AfternoonPlay.Visitor:
	var who: Npc
	var bound: Vector2
	var there := false
	var _home := false

	func _physics_process(delta: float) -> void:
		there = go(bound, WALK, delta) and not _home
		if _home and position == bound:
			queue_free()

	func come() -> void:
		_home = false
		bound = STANDS

	func go_home() -> void:
		_home = true
		bound = COMES

	func _exit_tree() -> void:
		if is_instance_valid(who):
			who.set_away(false)

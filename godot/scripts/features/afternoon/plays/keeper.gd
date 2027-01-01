class_name AfternoonKeeper
extends AfternoonPlay
## areas: town story
## The shrine's gate: people come up to it with something over their heads.
## Furniture is sent home by whoever stands in the gap; a burden is let by, by
## whoever steps out of it.

const GATE := Vector2(10, 10)
const FROM := Vector2(24, 11.5)
const TURN := Vector2(10, 11.5)
const IN := Vector2(9, 8.5)
const HEAP := [Vector2(6.2, 8.6), Vector2(7.2, 9.2), Vector2(6.2, 9.6), Vector2(13.6, 9.2)]
## Who comes, with what, whether it weighs on the heart, and what they say of it.
const WHO := [
	["crowd_carrier", "barrel", false, "It's a very sad barrel."],
	["crowd_shawl", "letter", true, "I never sent it."],
	["crowd_baker", "oak_bench", false, "It was my aunt's. She's fine."],
	["crowd_elder", "find_old_boot", true, "It was my husband's. The left one."],
	["crowd_draper", "tubs", false, "They weigh on me. Feel them!"],
	["crowd_grey", "toy_boat", true, "He's a captain now. He doesn't write."],
	["crowd_fisher", "grindstone", false, "It's... a grudge. A round one."],
]
const PACE := 52.0

var right := 0
var _turn := -1
var who: Visitor
var _state := "off"
var _stood := 0.0
var _heap := 0


func _begin() -> void:
	_next()


func _next() -> void:
	_turn += 1
	if _turn >= WHO.size():
		hurrah()
		end(Afternoons.SUPERB if right == WHO.size() else Afternoons.GOOD if right >= WHO.size() - 2 else Afternoons.POOR)
		return
	who = Visitor.new(WHO[_turn][0], at(FROM.x, FROM.y))
	stand(who)
	who.carry(WHO[_turn][1])
	_state = "street"
	_stood = 0.0


func _tick(delta: float) -> void:
	var burden: bool = WHO[_turn][2]
	match _state:
		"street":
			if who.go(at(TURN.x, TURN.y), PACE, delta):
				say(Text.t(WHO[_turn][3]), who.position + Vector2(0, -48))
				_state = "gate"
				_stood = -1.3
		"gate":
			_stood += delta
			if _stood < 0.0:
				who.halt(delta)
			elif _kept():
				who.halt(delta)
				# Stood before for as long as it takes to understand.
				if _stood > 1.1:
					right += 0 if burden else 1
					say(Text.t("Oh.") if burden else Text.t("Worth a try."), who.position + Vector2(0, -48))
					Sound.play("ui_deny" if burden else "gather")
					_hessa_and_maren(1 if burden else 0)
					_state = "home"
			elif who.go(at(IN.x, IN.y), PACE * 0.7, delta):
				right += 1 if burden else 0
				_put_down()
				Sound.play("heal" if burden else "item_drop", true, 1.0, -6.0)
				if burden:
					_hessa_and_maren(2)
				_state = "light"
				_stood = 0.0
		"light":
			_stood += delta
			who.halt(delta)
			if _stood > 0.7:
				_state = "out"
		"out":
			if who.go(at(GATE.x, GATE.y + 1.5), PACE, delta):
				_state = "home"
		"home":
			if who.go(at(FROM.x, FROM.y), PACE * 1.7, delta) or who.position.x > 21 * TILE:
				var gone := who
				gone.create_tween().tween_property(gone, "modulate:a", 0.0, 0.3)
				_next()


## What the two of them have to say of it, once the visitor has had their word:
## that a barrel is a barrel only of the barrel.
func _hessa_and_maren(which: int) -> void:
	if which > 0 or WHO[_turn][1] == "barrel":
		get_tree().create_timer(1.1, false).timeout.connect(cheer.bind(which))


## Somebody stands in the gap, or right before them.
func _kept() -> bool:
	return who.position.y > GATE.y * TILE and hero().distance_to(at(GATE.x, GATE.y)) < 17.0 or hero().distance_to(who.position) < 20.0 and hero().y < who.position.y


## Furniture stays, in a heap, to the evening; a burden is no weight at all.
func _put_down() -> void:
	var load_ := who.load_
	if load_ == null:
		return
	if not WHO[_turn][2]:
		var spot: Vector2 = HEAP[_heap % HEAP.size()]
		thing(WHO[_turn][1], at(spot.x, spot.y) + Vector2(0, 6), "things")
		_heap += 1
	load_.create_tween().tween_property(load_, "modulate:a", 0.0, 0.3 if WHO[_turn][2] else 0.01)


func _bot() -> void:
	walk_to(at(13.0, 11.0) if _turn < WHO.size() and WHO[_turn][2] and _state in ["street", "gate"] else at(GATE.x, GATE.y), 3.0)

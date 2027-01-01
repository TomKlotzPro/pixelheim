class_name AfternoonBeat
extends AfternoonPlay
## areas: town story
## Two hammers on one horseshoe: Hilda strikes, strikes, and the third is the
## hero's. Each round comes a little quicker. Heard, and seen: the iron leaps
## under each blow.

const ROUNDS := 7
const SLOW := 0.72
const QUICK := 0.46
const ANVIL := Vector2(62, 16)
const ON_TIME := 0.13
const NEARLY := 0.24

var hits := 0
var _round := 0
var _since := -0.9
var _struck := 0
var _mine := false
var _shoe: Node2D


func _begin() -> void:
	_shoe = Node2D.new()
	_shoe.position = at(ANVIL.x, ANVIL.y) + Vector2(0, 9)
	stand(_shoe)


func beat() -> float:
	return lerpf(SLOW, QUICK, float(_round) / (ROUNDS - 1))


func _tick(delta: float) -> void:
	_since += delta
	if _struck < 2 and _since >= beat() * _struck:
		_struck += 1
		Sound.play("forge_strike", false, 0.95, -4.0)
		_spark(0.6)
		var hilda := one("smith")
		if hilda != null:
			hop(hilda)
			say(Text.t("One.") if _struck == 1 else Text.t("Two."), Vector2(hilda.position.x, hilda.figure().position.y - 12.0))
	elif _struck == 2 and not _mine and _since > beat() * 2.0 + NEARLY:
		say(Text.t("...Yours."), _shoe.position + Vector2(0, -44))
		_after()


func target() -> Rect2:
	return Rect2(at(ANVIL.x, ANVIL.y) - Vector2(8, 24), Vector2(16, 24)) if hero().distance_to(at(ANVIL.x, ANVIL.y)) < 40.0 else Rect2()


func press() -> bool:
	if not target().has_area() or _mine or _since < 0.0:
		return target().has_area()
	_mine = true
	world.player.face(hero().direction_to(at(ANVIL.x, ANVIL.y)))
	world.player.drawing.fling()
	var off := _since - beat() * 2.0
	if absf(off) <= ON_TIME:
		hits += 1
		Sound.play("forge_strike", false, 1.25)
		_spark(1.0)
		say(Text.t("THERE."), _shoe.position + Vector2(0, -44))
		cheer()
	else:
		Sound.play("hit_blunt", false, 0.8, -5.0)
		say(Text.t("Early.") if off < 0.0 else Text.t("Late."), _shoe.position + Vector2(0, -44))
	_after()
	return true


func _after() -> void:
	_round += 1
	_struck = 3
	if _round >= ROUNDS:
		hurrah()
		get_tree().create_timer(0.8, false).timeout.connect(end.bind(Afternoons.SUPERB if hits >= ROUNDS - 1 else Afternoons.GOOD if hits >= 4 else Afternoons.POOR))
		return
	get_tree().create_timer(0.75, false).timeout.connect(func() -> void:
		_since = -0.25
		_struck = 0
		_mine = false)


## Sparks off the iron: a few, and gone.
func _spark(how: float) -> void:
	if GameState.settings.reduce_motion:
		return
	for i in int(7 * how):
		var spark := Polygon2D.new()
		spark.polygon = PackedVector2Array([Vector2.ZERO, Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
		spark.color = Color("ffd27a") if i % 2 == 0 else Color("f08a3c")
		spark.material = Lights.unshaded()
		spark.position = Vector2(0, -26)
		_shoe.add_child(spark)
		var tween := spark.create_tween().set_parallel()
		var way := Vector2.from_angle(-PI * (0.15 + 0.7 * i / maxf(1.0, 7 * how - 1))) * (16.0 + i % 3 * 5)
		tween.tween_property(spark, "position", spark.position + way + Vector2(0, 8), 0.35).set_ease(Tween.EASE_OUT)
		tween.tween_property(spark, "modulate:a", 0.0, 0.12).set_delay(0.23)
		tween.chain().tween_callback(spark.queue_free)


func _bot() -> void:
	if walk_to(at(ANVIL.x - 1, ANVIL.y + 1), 3.0) and not _mine and _struck == 2 and _since >= beat() * 2.0:
		press()

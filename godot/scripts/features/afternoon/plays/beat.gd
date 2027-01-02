class_name AfternoonBeat
extends AfternoonPlay
## areas: town story
## Two hammers on one horseshoe, side by side before the anvil: Hilda's comes
## down, comes down, and the third is the hero's, which rises by itself and
## falls on E. Each round comes a little quicker. Heard, and seen: the iron
## flares and throws sparks under each blow.

const ROUNDS := 7
const SLOW := 0.72
const QUICK := 0.46
const ANVIL := Vector2(64.5, 16)
## Where the hero strikes from, by Hilda.
const BY := Vector2(65, 17)
const ON_TIME := 0.13
const NEARLY := 0.24
## How high the hammers go over the iron, in the world's pixels.
const HIGH := 15.0

var hits := 0
var _round := 0
var _since := -2.0
var _struck := 0
var _mine := false
var _fell := 1.0
var _heat := 0.0
var _top := Vector2.ZERO
var _iron: Polygon2D
var _hers: Node2D
var _ours: Node2D


func _begin() -> void:
	_top = at(ANVIL.x, ANVIL.y) + Vector2(0, -17)
	_iron = Polygon2D.new()
	_iron.polygon = PackedVector2Array([Vector2(-6, 0), Vector2(6, 0), Vector2(6, 2), Vector2(-6, 2)])
	_iron.material = Lights.unshaded()
	# Before the anvil, behind whoever strikes it.
	var iron := Node2D.new()
	iron.position = Vector2(_top.x, at(0, ANVIL.y).y + 7.0)
	iron.add_child(_iron)
	_iron.position = _top - iron.position
	stand(iron)
	_hers = thing("hammer", iron.position + Vector2(-14, 1))
	_ours = thing("hammer", iron.position + Vector2(14, 1))
	# Hers from the other side.
	var sprite := _hers.get_node("sprite") as Sprite2D
	sprite.flip_h = true
	sprite.offset.x = WorldArt.foot("afternoon", "hammer").x - WorldArt.size("afternoon", "hammer").x


func beat() -> float:
	return lerpf(SLOW, QUICK, float(_round) / (ROUNDS - 1))


## Whether the hero is at the anvil: nobody strikes without them.
func _here() -> bool:
	return hero().distance_to(at(ANVIL.x, ANVIL.y)) < 40.0


func _tick(delta: float) -> void:
	_heat = move_toward(_heat, 0.0, 1.6 * delta)
	_iron.color = Color("b8402c").lerp(Color("ffe9a8"), _heat)
	# To their place by her, as the first round waits.
	if _round == 0 and clock < 1.6:
		walk_to(at(BY.x, BY.y), 3.0)
	elif clock - delta < 1.6:
		world.player.scripted_dir = Vector2.ZERO
		world.player.face(Vector2.UP)
	if not _here() and _round < ROUNDS:
		if _struck < 3:
			_since = -0.9
			_struck = 0
		_lift(0.0, 0.0)
		return
	_since += delta
	_fell += delta
	if _struck < 2 and _since >= beat() * _struck:
		_struck += 1
		_blow(0.6, 0.95, -4.0)
		var hilda := one("smith")
		if hilda != null and _round < 2:
			say(Text.t("One.") if _struck == 1 else Text.t("Two."), over_head(hilda) + Vector2(-44, -6 if _struck == 1 else 8))
	elif _struck == 2 and not _mine and _since > beat() * 2.0 + NEARLY:
		say(Text.t("...Yours."), _top + Vector2(0, -30))
		_after()
	var left := beat() * mini(_struck, 1) - _since
	var hers := 0.0 if _struck >= 2 else sin(PI * clampf(1.0 - left / (beat() * 0.8), 0.0, 1.0)) if left > 0.0 else 0.0
	var ours := 0.0
	if _struck == 2 and not _mine:
		ours = sin(PI / 2.0 * clampf((_since - beat()) / beat(), 0.0, 1.0))
	elif _mine:
		ours = clampf(1.0 - _fell / 0.06, 0.0, 1.0)
	_lift(hers, ours)


func _lift(hers: float, ours: float) -> void:
	(_hers.get_node("sprite") as Sprite2D).position = Vector2(-5.0 * hers, -7.0 - HIGH * hers)
	(_ours.get_node("sprite") as Sprite2D).position = Vector2(5.0 * ours, -7.0 - HIGH * ours)


func _blow(how: float, pitch: float, loud: float) -> void:
	_heat = 1.0
	Sound.play("forge_strike", false, pitch, loud)
	_spark(how)


func target() -> Rect2:
	return Rect2(_top - Vector2(8, 30), Vector2(16, 30)) if _here() and _struck == 2 and not _mine else Rect2()


func press() -> bool:
	if not _here() or _mine or _since < 0.0 or _struck > 2:
		return _here()
	_mine = true
	_fell = 0.0
	var off := _since - beat() * 2.0
	if absf(off) <= ON_TIME:
		hits += 1
		_blow(1.0, 1.25, 0.0)
		say(Text.t("THERE."), _top + Vector2(0, -30))
		if hits in [1, 3]:
			cheer(1 if hits == 1 else 2)
	else:
		Sound.play("hit_blunt", false, 0.8, -5.0)
		say(Text.t("Early.") if off < 0.0 else Text.t("Late."), _top + Vector2(0, -30))
		cheer(0)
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
		_since = -0.45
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
		spark.position = _iron.position
		_iron.get_parent().add_child(spark)
		var tween := spark.create_tween().set_parallel()
		var way := Vector2.from_angle(-PI * (0.15 + 0.7 * i / maxf(1.0, 7 * how - 1))) * (16.0 + i % 3 * 5)
		tween.tween_property(spark, "position", spark.position + way + Vector2(0, 8), 0.35).set_ease(Tween.EASE_OUT)
		tween.tween_property(spark, "modulate:a", 0.0, 0.12).set_delay(0.23)
		tween.chain().tween_callback(spark.queue_free)


func _bot() -> void:
	if _here() and clock > 1.6 and not _mine and _struck == 2 and _since >= beat() * 2.0:
		press()

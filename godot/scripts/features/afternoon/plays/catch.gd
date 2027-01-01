class_name AfternoonCatch
extends AfternoonPlay
## areas: town story
## The tax in cheeses, down the avenue: each rolls along one of its rows, one
## after the other and then by twos, and whoever stands in its way has stopped
## it. Those that get by are Bram's.

const EAST := 111.0
const WEST := 92.0
## Further apart than one pair of knees is wide (a hero between two would stop both).
const ROWS := [19.3, 20.6, 21.9]
## When each comes and along which row.
const COMES := [[0.6, 1], [2.9, 0], [5.0, 2], [7.0, 1], [8.9, 0], [10.6, 2], [11.5, 0], [13.6, 1], [14.5, 2], [16.4, 0], [17.6, 2], [19.4, 1]]
const FIRST := 62.0
const LAST := 104.0
const PILE := Vector2(94.4, 23.0)

var stopped := 0
var gone := 0
var _sent := 0
var wheels: Array[AnimatedSprite2D] = []


func _begin() -> void:
	cheer()


func _tick(delta: float) -> void:
	while _sent < COMES.size() and clock > COMES[_sent][0]:
		var wheel := beast(["wheel"], at(EAST, ROWS[COMES[_sent][1]]), 12.0)
		wheel.set_meta("pace", lerpf(FIRST, LAST, float(_sent) / COMES.size()))
		wheels.append(wheel)
		_sent += 1
		if _sent == COMES.size():
			say(Text.t("That's the last of it!"), at(EAST - 7.0, 18.0))
	for wheel: AnimatedSprite2D in wheels.duplicate():
		wheel.position.x -= float(wheel.get_meta("pace")) * delta
		wheel.offset.y = -WorldArt.foot("afternoon", "wheel").y - absf(sin(wheel.position.x * 0.09)) * 3.0
		var off := wheel.position - hero()
		if off.x < 12.0 and off.x > -8.0 and absf(off.y) < 9.5:
			stopped += 1
			wheels.erase(wheel)
			Sound.play("cheese_thud")
			_to_pile(wheel)
			cheer()
		elif wheel.position.x < WEST * TILE:
			gone += 1
			wheels.erase(wheel)
			wheel.create_tween().tween_property(wheel, "modulate:a", 0.0, 0.25)
			var bram := one("villager_bram")
			if bram != null:
				hop(bram)
	if _sent == COMES.size() and wheels.is_empty():
		hurrah()
		end(Afternoons.SUPERB if gone == 0 else Afternoons.GOOD if stopped >= 8 else Afternoons.POOR)


## Stopped: over onto the heap by the kerb, in rows of four.
func _to_pile(wheel: AnimatedSprite2D) -> void:
	wheel.stop()
	wheel.offset.y = -WorldArt.foot("afternoon", "wheel").y
	var place := stopped - 1
	var spot := at(PILE.x, PILE.y) + Vector2(place % 5 * 13 + (place / 5) * 6, 0)
	var up := (place / 5) * 11.0
	if GameState.settings.reduce_motion:
		wheel.position = spot
		wheel.offset.y -= up
		return
	var tween := wheel.create_tween().set_parallel()
	tween.tween_property(wheel, "position", spot, 0.45)
	tween.tween_property(wheel, "offset:y", wheel.offset.y - 26.0, 0.22).set_ease(Tween.EASE_OUT)
	tween.tween_property(wheel, "offset:y", wheel.offset.y - up, 0.23).set_delay(0.22).set_ease(Tween.EASE_IN)


func _bot() -> void:
	var first: AnimatedSprite2D = null
	for wheel in wheels:
		if wheel.position.x > hero().x and (first == null or wheel.position.x < first.position.x):
			first = wheel
	if first != null:
		walk_to(Vector2(at(97, 0).x, first.position.y), 3.0)

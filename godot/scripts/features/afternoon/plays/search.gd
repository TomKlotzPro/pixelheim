class_name AfternoonSearch
extends AfternoonPlay
## areas: town story
## Five eggs in Ana's flowers: what shows of each is little and white, the hen
## clucks the quicker the nearer one is, and E picks it up.

const WHERE := [Vector2(13, 16), Vector2(15, 17), Vector2(16, 14), Vector2(14, 14.6), Vector2(17, 16), Vector2(8, 16), Vector2(13, 18), Vector2(9, 12), Vector2(17, 12), Vector2(16, 18)]
const EGGS := 5
const REACH := 20.0
const WARM := 56.0

var eggs: Array[Node2D] = []
var found := 0
var _cluck := 0.0


func _begin() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = Gathering.day_of(GameState.world.steps)
	var spots := WHERE.filter(func(spot: Vector2) -> bool: return open(at(spot.x, spot.y)))
	while eggs.size() < EGGS and not spots.is_empty():
		var spot: Vector2 = spots.pop_at(dice.randi() % spots.size())
		eggs.append(thing("egg", at(spot.x, spot.y) + Vector2(dice.randi_range(-4, 4), dice.randi_range(0, 6))))


func _near() -> Node2D:
	var best: Node2D = null
	for egg in eggs:
		if best == null or hero().distance_to(egg.position) < hero().distance_to(best.position):
			best = egg
	return best


func _tick(delta: float) -> void:
	_cluck -= delta
	var near := _near()
	var far := hero().distance_to(near.position) if near != null else INF
	if far < WARM and _cluck <= 0.0:
		_cluck = lerpf(0.5, 1.9, far / WARM)
		Sound.play("animal_hen", true, lerpf(1.25, 0.9, far / WARM), lerpf(-5.0, -14.0, far / WARM))


func target() -> Rect2:
	var near := _near()
	return Rect2(near.position - Vector2(6, 10), Vector2(12, 11)) if near != null and hero().distance_to(near.position) < REACH else Rect2()


func press() -> bool:
	if not target().has_area():
		return false
	var egg := _near()
	eggs.erase(egg)
	found += 1
	(egg.get_node("sprite") as Sprite2D).texture = WorldArt.texture("afternoon", "egg", 1)
	Sound.play("pickup")
	var counts := [Text.t("One."), Text.t("Two."), Text.t("Three."), Text.t("Four."), Text.t("FIVE!")]
	say(counts[found - 1], egg.position + Vector2(0, -34))
	var tween := egg.create_tween()
	tween.tween_property(egg, "position:y", egg.position.y - 14.0, 0.25).set_ease(Tween.EASE_OUT)
	tween.tween_property(egg, "modulate:a", 0.0, 0.25)
	if found == 1:
		cheer(0)
	elif found % 2 == 1:
		cheer((found + 1) / 2 - 1)
	if eggs.is_empty():
		hurrah()
		end(Afternoons.SUPERB if clock < 40.0 else Afternoons.GOOD if clock < 90.0 else Afternoons.POOR)
	return true


func _bot() -> void:
	var near := _near()
	if near != null and walk_to(near.position, REACH - 4.0):
		press()

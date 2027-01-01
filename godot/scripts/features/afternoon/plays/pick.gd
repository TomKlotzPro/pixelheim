class_name AfternoonPick
extends AfternoonPlay
## areas: town story
## Three cheeses on the square: E by one and Bram comes to taste it, his face
## and what he does say which is which; all three tasted, E crowns one. Which is
## the masterpiece changes with the day.

const STANDS := [Vector2(38, 30), Vector2(40, 30), Vector2(42, 30)]
const TASTES := 1.8

var best := 0
var _tasted: Array[int] = []
var tastings := 0
var _bram: Npc
var _tasting := -1
## Pointed at while he was still chewing: the next he goes to.
var _after := -1
var _since := 0.0
var _crowned := false


func _set_out() -> void:
	best = posmod(Gathering.day_of(GameState.world.steps) * 7 + 2, 3)
	for i in STANDS.size():
		var spot: Vector2 = STANDS[i]
		var barrel := thing("barrel", at(spot.x, spot.y) + Vector2(0, 6), "things")
		var cheese := WorldArt.sprite("afternoon", "cheese_%d" % i)
		cheese.position = Vector2(0, -16)
		barrel.add_child(cheese)
		var body := StaticBody2D.new()
		var shape := CollisionShape2D.new()
		shape.shape = RectangleShape2D.new()
		(shape.shape as RectangleShape2D).size = Vector2(12, 8)
		shape.position = Vector2(0, -3)
		body.add_child(shape)
		barrel.add_child(body)
		world.map.covered[Vector2i(spot)] = true
	# Bram goes round them.
	world.folk._ground_of = null
	tree_exiting.connect(func() -> void:
		for spot: Vector2 in STANDS:
			world.map.covered.erase(Vector2i(spot))
		world.folk._ground_of = null)


func _begin() -> void:
	_bram = one("villager_bram")


## The cheese the hero is before, -1 for none.
func _near() -> int:
	var nearest := -1
	var away := 32.0
	for i in STANDS.size():
		var far := hero().distance_to(at(STANDS[i].x, STANDS[i].y))
		if far < away:
			nearest = i
			away = far
	return nearest


func target() -> Rect2:
	var i := _near()
	return Rect2() if i < 0 or i == _tasting or _crowned else Rect2(at(STANDS[i].x, STANDS[i].y) - Vector2(8, 26), Vector2(16, 30))


func press() -> bool:
	var i := _near()
	if _tasting >= 0:
		_after = i if i != _tasting else -1
	if _crowned or _tasting >= 0:
		return true
	if i < 0:
		return false
	if _tasted.size() == STANDS.size():
		_crown(i)
	else:
		_taste(i)
	return true


func _taste(i: int) -> void:
	_tasting = i
	_after = -1
	_since = 0.0
	tastings += 1
	if _bram != null:
		_bram.gather_at = Vector2i(STANDS[i]) + Vector2i(0, -1)


func _tick(delta: float) -> void:
	if _tasting < 0:
		return
	_since += delta
	var there := _bram == null or _bram.cell == Vector2i(STANDS[_tasting]) + Vector2i(0, -1)
	if not there and _since < 6.0:
		return
	if there and not has_meta("ate"):
		set_meta("ate", true)
		_since = 0.0
		Sound.play("item_use", true, 0.9, -4.0)
		_face(Text.t("(He chews.)"))
		cheer(0)
	if _since < TASTES:
		return
	remove_meta("ate")
	if _tasting == best:
		_face(Text.t("(He sits down. He gets up. He looks at the sky.)"))
		get_tree().create_timer(2.0, false).timeout.connect(cheer.bind(1 if _tasted.size() < 2 else 2))
		if _bram != null:
			hop(_bram, 3)
	else:
		_face([Text.t("Mm. Yes. It's... round."), Text.t("(He smiles with his mouth only.)"), Text.t("That's a cheese, all right.")][(_tasting + best) % 3])
	if _tasting not in _tasted:
		_tasted.append(_tasting)
		if _tasted.size() == STANDS.size():
			world.messages.flash(Text.t("Which of the three gets the crown?"))
	_tasting = -1
	if _after >= 0 and _tasted.size() < STANDS.size():
		_taste(_after)


func _face(words: String) -> void:
	if _bram != null:
		say(words, Vector2(_bram.position.x, _bram.figure().position.y - 12.0))


func _crown(i: int) -> void:
	_crowned = true
	world.fx.skill_flash(at(STANDS[i].x, STANDS[i].y) + Vector2(0, -14), Color(1.0, 0.82, 0.4))
	Sound.play("ring_prize" if i == best else "ring_miss")
	if i == best:
		hurrah()
	get_tree().create_timer(1.2, false).timeout.connect(end.bind(Afternoons.POOR if i != best else Afternoons.SUPERB if tastings <= 3 else Afternoons.GOOD))


func _bot() -> void:
	if _crowned or _tasting >= 0:
		return
	var i := best if _tasted.size() == STANDS.size() else _tasted.size()
	if walk_to(at(STANDS[i].x, STANDS[i].y + 1.0), 3.0):
		press()

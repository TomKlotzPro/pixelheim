class_name AfternoonCarry
extends AfternoonPlay
## areas: town story
## A bowl of soup, full to the brim, from the inn to the square: it sways the
## way the hero's walk changes, and spills when it has swayed enough. What is
## left when Bram has it is what he tastes.

const TO := Vector2(39, 31)
const FULL := 9
const SWAY := 1.0

var left := FULL
var sway := 0.0
var bowl: Node2D
var _was := Vector2.ZERO
var _last := Vector2.ZERO
var _given := false


func _begin() -> void:
	# Over their head: carried before them, a lane's people hid it.
	bowl = Node2D.new()
	var sprite := WorldArt.sprite("afternoon", "soup")
	sprite.name = "sprite"
	bowl.add_child(sprite)
	bowl.z_index = 20
	world.player.add_child(bowl)
	_last = hero()
	world.player.carrying = bowl
	world.player.carry_pace = 0.82
	tree_exiting.connect(_hands_free)


func _hands_free() -> void:
	if not is_instance_valid(bowl):
		return
	bowl.queue_free()
	world.player.carrying = null
	world.player.carry_pace = 1.0


func lead() -> Dictionary:
	return Bearing.at_place(row["title"], Text.t("Bring Bram his soup, on the square"), "town", Vector2i(TO))


func centre() -> Vector2:
	return hero() if not over else super()


func _tick(delta: float) -> void:
	# (Over the door's step, or back in at it: the soup stays in the village.)
	var now := (hero() - _last) / delta
	_last = hero()
	sway = maxf(0.0, sway - 1.15 * delta) + (now - _was).length() / 150.0
	_was = now
	var sprite := bowl.get_node("sprite") as Sprite2D
	sprite.position = Vector2(roundf(sin(clock * 11.0) * minf(sway, 1.0) * 2.0), -25)
	sprite.texture = WorldArt.texture("afternoon", "soup", ceili(left / 3.0))
	if sway > SWAY and left > 0:
		sway = 0.35
		left -= 1
		_spill()
	# From whichever side they come to him.
	var bram := one("villager_bram")
	if not _given and hero().distance_to(at(TO.x, TO.y) if bram == null else bram.position) < 38.0:
		_given = true
		_hands_free()
		Sound.play("item_use")
		hurrah()
		end(Afternoons.SUPERB if left == FULL else Afternoons.GOOD if left >= 4 else Afternoons.POOR)


func _spill() -> void:
	Sound.play("douse", true, 1.5, -12.0)
	cheer()
	var drop := Polygon2D.new()
	drop.polygon = PackedVector2Array([Vector2(-3, 0), Vector2(-1, -1), Vector2(3, -1), Vector2(4, 0), Vector2(2, 1), Vector2(-2, 1)])
	drop.color = Color("c9863a")
	drop.position = hero() + Vector2(5, 7)
	world.view.ground.add_child(drop)
	tree_exiting.connect(drop.queue_free)


func _bot() -> void:
	# Down the east of the square, clear of whoever stands by the fountain.
	if hero().y < at(0, 30).y and not has_meta("round"):
		if walk_to(at(45, 31), 20.0):
			set_meta("round", true)
	else:
		walk_to(at(TO.x, TO.y), 4.0)

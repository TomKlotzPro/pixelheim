extends HandJob
## areas: town quest
## A hand lent to Bram: his sheep all over the meadow, a pen against the river with its gate open,
## and a minute of walking well (Flock: how they go and how it is judged). One of them is Clover,
## who never follows anyone and follows you (the wayside's sheep_loose): she is led in. E on the
## gate shuts it. The village's dog comes one day in two and helps as he can; once it is known
## what he knows (his tale), he rounds up like one who was born to it.

const FIELD := Rect2(804, 420, 216, 154)
const PEN := Rect2(920, 528, 104, 48)
const GATE := Vector2(920, 560)
const GAP := 30.0
const CROOK := Vector2i(55, 33)
## Where they are as one comes: in twos and threes, Clover by herself.
const SPOTS: Array[Vector2] = [Vector2(868, 500), Vector2(828, 448), Vector2(842, 462), Vector2(848, 440), Vector2(930, 440), Vector2(946, 454), Vector2(984, 486), Vector2(1000, 472), Vector2(880, 436)]
## How many of them there are, by the village's age.
const COUNT := [6, 7, 8, 9]
const WATCHES := Vector2i(56, 31)
const SCALE := [1.0, 1.125, 1.25, 1.333, 1.5, 1.667, 1.875, 2.0, 2.25]
const DOG_COMES_S := 9.0
const DOG_RUNS := 118.0
const DOG_WALKS := 80.0
const BRAM := "villager_bram"
const DOG := "town_dog"

enum { NONE, BADLY, WELL }

var flock: Flock
var sheep: Array[AnimatedSprite2D] = []
var dog: Npc
var helps := NONE
var _gate: Node2D
var _walls: StaticBody2D
var _in := 0
var _asked := -1
var _through := 0
var _dog_to := Vector2.INF
var _bleats := 2.0


static func spot(map: MapData) -> Vector2i:
	return CROOK if map.id == "town" else NOWHERE


static func lies() -> Array:
	return ["things", "cart_straw"]


func _set_out() -> void:
	_pens()
	var spots := PackedVector2Array(SPOTS.slice(0, COUNT[clampi(GameState.settlement.town_tier, 1, 4) - 1]))
	flock = Flock.new(spots, 0, FIELD, PEN, GATE, GAP, open, Gathering.day_of(GameState.world.steps) + 1)
	flock.went_in.connect(_went_in)
	flock.bolted.connect(_bolted)
	_grazing(false)
	for i in spots.size():
		var one_ := FarmAnimals.stand("sheep", "right" if i % 2 == 0 else "left")
		one_.position = spots[i]
		one_.speed_scale = 0.85 + 0.07 * (i % 5)
		stand(one_)
		sheep.append(one_)


## The village's own sheep are these: none stands in the meadow twice.
func _grazing(shown: bool) -> void:
	for node in world.get_tree().get_nodes_in_group("decor"):
		if node is Herd:
			for animal: Dictionary in (node as Herd).animals:
				if animal["kind"] == "sheep":
					animal["sprite"].visible = shown
					(animal["body"] as Node).process_mode = Node.PROCESS_MODE_INHERIT if shown else Node.PROCESS_MODE_DISABLED


func _pens() -> void:
	for x in range(57, 65):
		thing("fence_%d" % (10 if x not in [57, 64] else 6 if x == 57 else 8), Vector2(x * TILE + 8, 33 * TILE), "things")
	_gate = thing("fence_5", Vector2(GATE.x, GATE.y - GAP / 2.0 + 2.0), "things")
	_walls = StaticBody2D.new()
	for wall: Rect2 in [Rect2(PEN.position - Vector2(0, 5), Vector2(PEN.size.x, 5)), Rect2(PEN.position.x - 2, PEN.position.y, 4, GATE.y - GAP / 2.0 - PEN.position.y)]:
		_wall(wall)
	stand(_walls)


func _wall(where: Rect2) -> void:
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = where.size
	shape.shape = box
	shape.position = where.get_center()
	_walls.add_child(shape)


func _begin() -> void:
	_crook(false)
	var bram := one(BRAM)
	if bram != null:
		bram.gather_at = WATCHES
	dog = one(DOG)
	if dog != null:
		helps = WELL if Tales.told("dog", GameState) else BADLY if Gathering.day_of(GameState.world.steps) % 2 == 0 else NONE


func _crook(shown: bool) -> void:
	var lying := world.actors.get_node_or_null(HandsThings.NAMED % row["id"]) as Node2D
	if lying != null:
		lying.visible = shown


func _leave() -> void:
	super()
	_crook(true)
	for who: Npc in [one(BRAM), dog]:
		if who != null and is_instance_valid(who):
			who.gather_at = Npc.NOWHERE
	if not over or not flock.all_in():
		_grazing(true)


func _tick(delta: float) -> void:
	flock.step(delta, hero(), dog.position if helps != NONE and clock > DOG_COMES_S else Vector2.INF)
	for i in sheep.size():
		_show(i, delta)
	if helps != NONE and clock > DOG_COMES_S:
		_dogs(delta)
	_bleats -= delta
	if _bleats <= 0.0:
		_bleats = randf_range(2.5, 6.0)
		Sound.play("animal_sheep", true, randf_range(0.9, 1.15), -14.0)
	# She is all that is left, and they haven't seen what she wants.
	if flock.loose().is_empty() and not flock.home[flock.odd]:
		cheer(4)
	elif flock.at[flock.odd].distance_to(hero()) < Flock.HEEL + 4.0 and clock > 6.0:
		cheer(0)


func _show(i: int, delta: float) -> void:
	var one_ := sheep[i]
	var went := flock.at[i] - one_.position
	one_.position = flock.at[i]
	var pace := went.length() / delta
	if absf(went.x) > 0.12:
		one_.set_meta("left", went.x < 0.0)
	var looks: String = "left" if one_.get_meta("left", i % 2 == 1) else "right"
	var plays := ("walk_" if pace > 4.0 else "idle_") + looks
	if one_.animation != plays:
		one_.play(plays)
	one_.speed_scale = clampf(pace / Herd.SPEED["sheep"], 0.85, 2.6) if pace > 4.0 else 0.85 + 0.07 * (i % 5)


func _went_in(i: int) -> void:
	_in += 1
	world.fx.float_text(str(_in), flock.at[i] + Vector2(0, -18), UiStyle.CREAM)
	Sound.play("crystal", false, SCALE[mini(_in - 1, SCALE.size() - 1)], -10.0)
	if _in == flock.at.size() / 2:
		cheer(2)
	if flock.all_in():
		cheer(5)


func _bolted(i: int) -> void:
	Sound.play("animal_sheep", true, 1.25, -6.0)
	world.fx.dust(flock.at[i])
	if flock.ran > 0:
		cheer(1)


# --- The dog ------------------------------------------------------------------

## Badly: through the middle of them, twice, and sits by the gate as if that had been it.
## Well: behind whoever strays, as near as moves them and no nearer.
func _dogs(delta: float) -> void:
	if not is_instance_valid(dog) or dog.away:
		helps = NONE
		return
	var to := dog.position
	if helps == WELL:
		to += flock.shepherded(dog.position) * DOG_WALKS * delta if not flock.loose().is_empty() else Vector2.ZERO
		if _in >= 2:
			cheer(3)
	elif _through < 2 and not flock.loose().is_empty():
		if _dog_to == Vector2.INF:
			var mid := Vector2.ZERO
			var out := flock.loose()
			for i in out:
				mid += flock.at[i] / out.size()
			_dog_to = mid + dog.position.direction_to(mid) * 40.0
			Sound.play("animal_dog", true, 1.0, -6.0)
		to = dog.position.move_toward(_dog_to, DOG_RUNS * delta)
		if to.distance_to(_dog_to) < 2.0:
			_dog_to = Vector2.INF
			_through += 1
			cheer(6)
	else:
		to = dog.position.move_toward(GATE + Vector2(-26, -40), DOG_WALKS * delta)
	dog.led(slid(dog.position, to - dog.position), delta)
	dog.gather_at = dog.cell


# --- The gate -----------------------------------------------------------------

func target() -> Rect2:
	return Rect2(GATE - Vector2(8, 14), Vector2(16, 20)) if _in > 0 and hero().distance_to(GATE) < 34.0 and hero().x < GATE.x - 2.0 else Rect2()


func press() -> bool:
	if not target().has_area():
		return false
	if not flock.all_in() and _asked != _in:
		_asked = _in
		say(Text.t("%d in. There were %d.") % [_in, flock.at.size()], GATE + Vector2(0, -20))
		return true
	Sound.play("door_close", true, 1.0, -4.0)
	_wall(Rect2(GATE - Vector2(2, GAP / 2.0), Vector2(4, GAP)))
	if flock.grade() != Afternoons.POOR:
		hurrah()
	end(flock.grade())
	return true


func _bot() -> void:
	if target().has_area() and flock.all_in():
		press()
	elif flock.all_in():
		walk_to(GATE + Vector2(-18, 0))
	else:
		world.player.scripted_dir = flock.shepherded(hero())

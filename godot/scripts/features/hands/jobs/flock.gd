extends HandJob
## areas: town quest
## A hand lent to Bram: his sheep all over the meadow, a pen against the river with its gate open,
## and a minute of walking well (Flock: how they go and how it is judged). One of them is Clover,
## who never follows anyone and follows you (the wayside's sheep_loose): she is led in. E on the
## gate shuts it. The village's dog comes one day in two and helps as he can; once it is known
## what he knows (his tale), he rounds up like one who was born to it.

const FIELD := Rect2(804, 420, 216, 154)
const PEN := Rect2(920, 530, 104, 46)
const GATE := Vector2(920, 560)
const GAP := 30.0
## On the green's edge, not in the street.
const CROOK := Vector2i(55, 32)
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
var _next_bark := 0.0
## The village's roads from wherever he was, still to go.
var _road: Array[Vector2i] = []
## Bram and the dog, and where each was bound before: {villager: cell}.
var _called := {}
var _dog_to := Vector2.INF
var _bleats := 2.0
## What stands in the meadow and the map doesn't know of (the scarecrow, the dog's last hole).
var _blocks: Array[Rect2] = []
## The herd's own sheep, out of it meanwhile: each [herd, animal].
var _aside: Array[Array] = []
## Which way round it went last, for whoever walks by himself.
var _round := 1.0
var _stuck := 0.0
var _was := Vector2.ZERO
var _tried := 0


static func spot(map_id: String) -> Vector2i:
	return CROOK if map_id == "town" else NOWHERE


static func lies() -> Array:
	return ["hands_flock", "ready"]


func _set_out() -> void:
	for node in world.get_tree().get_nodes_in_group("decor"):
		var shape := node.get_child(0) as CollisionShape2D if node is StaticBody2D and node.get_child_count() > 0 else null
		# (As MapLayer.block makes them: an animal's is smaller, and walks off.)
		if shape == null or not FIELD.has_point(shape.global_position) or shape.shape.get_rect().size != MapView.HAMLET_FOOT.size:
			continue
		var box := Rect2(shape.global_position + shape.shape.get_rect().position, shape.shape.get_rect().size).grow(3.0)
		# No sheep gets in behind it, where none could turn.
		if box.position.y - FIELD.position.y < 24.0:
			box = box.expand(Vector2(box.position.x, FIELD.position.y))
		if box.position.x - FIELD.position.x < 30.0:
			box = box.expand(Vector2(FIELD.position.x, box.position.y))
		_blocks.append(box)
	_pens()
	var spots := PackedVector2Array()
	for where in SPOTS.slice(0, COUNT[clampi(GameState.settlement.town_tier, 1, 4) - 1]):
		spots.append(_free(where))
	flock = Flock.new(spots, 0, FIELD, PEN, GATE, GAP, open, Gathering.day_of(GameState.world.steps) + 1)
	flock.went_in.connect(_went_in)
	flock.bolted.connect(_bolted)
	_graze(false)
	for i in spots.size():
		var one_ := FarmAnimals.stand("sheep", "right" if i % 2 == 0 else "left")
		one_.position = spots[i]
		one_.speed_scale = 0.85 + 0.07 * (i % 5)
		if i == flock.odd:
			var bell := WorldArt.sprite("hands_flock", "bell")
			bell.name = "bell"
			bell.use_parent_material = true
			one_.add_child(bell)
		stand(one_)
		sheep.append(one_)


func open(where: Vector2) -> bool:
	return super(where) and not _blocks.any(func(box: Rect2) -> bool: return box.has_point(where))


## `where`, or the open ground nearest it: what stands in the meadow changes with the village's age.
func _free(where: Vector2) -> Vector2:
	for far in 5:
		for turn in 8:
			var spot := where + Vector2.RIGHT.rotated(turn * PI / 4.0) * far * 12.0
			if open(spot) and FIELD.has_point(spot):
				return spot
	return where


## The village's own sheep are these: none stands in the meadow twice. (No cow among them either.)
func _graze(shown: bool) -> void:
	if not shown:
		for node in world.get_tree().get_nodes_in_group("decor"):
			if node is Herd:
				for animal: Dictionary in (node as Herd).animals.filter(func(each: Dictionary) -> bool: return each["kind"] == "sheep" or FIELD.has_point(each["cell"] * TILE)):
					(node as Herd).animals.erase(animal)
					_aside.append([node, animal])
	for pair in _aside:
		var animal: Dictionary = pair[1]
		if is_instance_valid(pair[0]) and is_instance_valid(animal["sprite"]):
			animal["sprite"].visible = shown
			((animal["body"] as Node).get_child(0) as CollisionShape2D).set_deferred("disabled", not shown)
			if shown:
				(pair[0] as Herd).animals.append(animal)
	if shown:
		_aside.clear()


## What is set out takes a lamp's light as the village does (bare, it would turn black in it).
func thing(piece: String, where: Vector2, family := "hands_flock") -> Node2D:
	var out := super(piece, where, family)
	Relief.dress(out, piece != "straw")
	return out


## The village's own fence, from the corner to the river, and the gate swung back along the bank.
func _pens() -> void:
	thing("straw", Vector2(PEN.get_center().x, PEN.position.y + 1.0))
	for x in range(57, 66):
		thing("fence_%d" % (6 if x == 57 else 8 if x == 65 else 10), Vector2(x * TILE + 8, PEN.position.y - 1.0), "things")
	var lit := thing("post_lit", Vector2(GATE.x, GATE.y - GAP / 2.0))
	var flame := WorldArt.sprite("hands_flock", "flame")
	flame.position = Vector2(7, -14)
	flame.material = Lights.unshaded()
	lit.add_child(flame)
	lit.add_child(Lights.make(Vector2(7, -12), 58.0, Lights.LAMP, Lights.LAMP_ENERGY * 0.8, true))
	thing("post", Vector2(GATE.x, GATE.y + GAP / 2.0 + 1.0))
	_gate = thing("gate_open", Vector2(GATE.x - 1.0, GATE.y + GAP / 2.0))
	_walls = StaticBody2D.new()
	_wall(Rect2(PEN.position.x, PEN.position.y - 3.0, 136, 3))
	_wall(Rect2(PEN.position.x - 2, PEN.position.y, 4, GATE.y - GAP / 2.0 - PEN.position.y))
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
		_called[bram] = bram.gather_at
		bram.gather_at = WATCHES
	dog = one(DOG)
	if dog != null and Tales.told("dog", GameState):
		helps = WELL
	# (While his tale goes on he has work of his own.)
	elif dog != null and not Tales.begun("dog", GameState) and Gathering.day_of(GameState.world.steps) % 2 == 0:
		helps = BADLY
	if helps == NONE:
		return
	_road = Packs.route(Packs.route_grid(world.map, Rect2i(Vector2i.ZERO, world.map.size)), dog.cell, Packs.cell_of(_free(FIELD.position + Vector2(24, 96))))
	if _road.is_empty():
		helps = NONE
		return
	_called[dog] = dog.gather_at
	# The hero turns back among them, and walks through him.
	dog.body.set_deferred("disabled", true)


func _crook(shown: bool) -> void:
	var lying := world.view.actors.get_node_or_null(HandsThings.NAMED % row["id"]) as Node2D
	if lying != null:
		lying.visible = shown


## All in: they stay in, behind the shut gate, for as long as the hero is about.
func done() -> void:
	if not flock.all_in():
		super()
		return
	_let_go()
	world.view.actors.tree_exiting.connect(queue_free)


func _physics_process(delta: float) -> void:
	super(delta)
	if over and flock.all_in():
		flock.step(delta, hero())
		for i in sheep.size():
			_show(i, delta)


func _leave() -> void:
	super()
	_let_go()
	if not over or not flock.all_in():
		_graze(true)


## The crook back by the river, Bram and the dog to what they were at.
func _let_go() -> void:
	_crook(true)
	for who in _called:
		if is_instance_valid(who) and who.is_inside_tree() and not who.is_queued_for_deletion():
			who.body.set_deferred("disabled", who.away)
			who.gather_at = _called[who]
			who.head_back()
	_called.clear()


func _tick(delta: float) -> void:
	var with_dog := helps != NONE and _road.is_empty() and clock > DOG_COMES_S
	flock.step(delta, hero(), dog.position if with_dog else Vector2.INF)
	for i in sheep.size():
		_show(i, delta)
	if with_dog or not _road.is_empty():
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
	if i == flock.odd:
		var bell := one_.get_node("bell") as Sprite2D
		bell.position = Vector2(-5.0 if looks == "left" else 5.0, one_.offset.y - 3.0)
		bell.flip_h = looks == "left"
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


## To the nearest still out, then to the gate.
func lead() -> Dictionary:
	var out := flock.loose()
	out.sort_custom(func(one_: int, other: int) -> bool: return flock.at[one_].distance_to(hero()) < flock.at[other].distance_to(hero()))
	var to := GATE if out.is_empty() else flock.at[out[0]]
	return super().merged({"cell": Packs.cell_of(to), "progress": "%d/%d" % [_in, sheep.size()]}, true)


# --- The dog ------------------------------------------------------------------

## Badly: through the middle of them, twice, and sits by the gate as if that had been it.
## Well: behind whoever strays, as near as moves them and no nearer.
func _dogs(delta: float) -> void:
	if not is_instance_valid(dog) or dog.away:
		helps = NONE
		return
	var to := dog.position
	if not _road.is_empty():
		to = to.move_toward(Packs.middle(_road[0]), DOG_RUNS * delta)
		if to == Packs.middle(_road[0]):
			_road.remove_at(0)
		dog.led(to, delta)
		dog.gather_at = dog.cell
		return
	if helps == WELL:
		to += _clear(dog.position, flock.shepherded(dog.position)) * DOG_WALKS * delta if not flock.loose().is_empty() else Vector2.ZERO
		if _in >= 2:
			cheer(3)
		if clock > _next_bark and not flock.loose().is_empty():
			_barks()
	elif _through < 2 and not flock.loose().is_empty():
		if _dog_to == Vector2.INF:
			var mid := Vector2.ZERO
			var out := flock.loose()
			for i in out:
				mid += flock.at[i] / out.size()
			_dog_to = mid + dog.position.direction_to(mid) * 40.0
			_barks()
		to = dog.position.move_toward(_dog_to, DOG_RUNS * delta)
		if to.distance_to(_dog_to) < 2.0:
			_dog_to = Vector2.INF
			_through += 1
			cheer(6)
	else:
		to = dog.position.move_toward(GATE + Vector2(-26, -40), DOG_WALKS * delta)
	dog.led(slid(dog.position, to - dog.position), delta)
	dog.gather_at = dog.cell


## As the hero's own grown dog does (Pet), a word at a time.
func _barks() -> void:
	_next_bark = clock + randf_range(3.5, 6.5)
	var bark := Sound.voice_for("dog", "attack", "whiff")
	Sound.play(bark, true, Pet.VOICE[2], Pet.VOICE_DB)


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
	Sound.play("door", true, 1.15, -4.0)
	_gate.queue_free()
	_things.erase(_gate)
	_gate = thing("gate_shut", Vector2(GATE.x, GATE.y + GAP / 2.0 + 0.5))
	_wall(Rect2(GATE - Vector2(2, GAP / 2.0), Vector2(4, GAP)))
	if flock.grade() != Afternoons.POOR:
		hurrah()
	end(flock.grade())
	return true


## `way` as it can be walked from `from`: round whatever stands there, the side it took before.
func _clear(from: Vector2, way: Vector2) -> Vector2:
	for turn: float in [0.0, 0.5, 1.0, 1.5, -0.5, -1.0, -1.5, 2.2, -2.2]:
		var goes := way.rotated(turn * _round)
		if open(from + goes.normalized() * 13.0) and flock.passes(from, from + goes.normalized() * 13.0):
			if turn < 0.0:
				_round = -_round
			return goes
	return Vector2.ZERO


## Against something that walks about (a cow), it takes a step aside.
func _bot() -> void:
	if target().has_area() and flock.all_in():
		press()
		return
	_stuck -= 1.0 / 60.0
	_tried += 1 if world.player.scripted_dir.length() > 0.5 else 0
	if Engine.get_physics_frames() % 60 == 0:
		if _tried > 50 and hero().distance_to(_was) < 14.0:
			_stuck = 0.7
			_round = -_round
		_tried = 0
		_was = hero()
	var goes := flock.shepherded(hero())
	if flock.all_in():
		walk_to(GATE + Vector2(-18, 0))
	elif not open(hero()):
		walk_to(_free(flock.wanted.clamp(FIELD.position, FIELD.end - Vector2.ONE)), 12.0)
	elif _stuck > 0.0:
		world.player.scripted_dir = _clear(hero(), goes.rotated(PI / 2.0 * _round))
	else:
		world.player.scripted_dir = _clear(hero(), goes)

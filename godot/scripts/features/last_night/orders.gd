class_name MusterOrders
extends RefCounted
## areas: story night combat town
## The seven things Fafnyr tries on the square and the seven answers to them, as they
## are drawn (Muster keeps their time): each is told by his pose and by the ground,
## and each order is its own picture.

const TILE := MapView.TILE
## His wing and his mouth from his feet, as he stands.
const WING := Vector2(-30, -58)
const MOUTH := {"down": Vector2(46, -58), "right": Vector2(50, -60), "left": Vector2(-50, -60), "up": Vector2(-20, -74)}
## The steps of the hall, where the old and the unarmed stand.
const STEPS: Array[Vector2i] = [Vector2i(37, 20), Vector2i(40, 20), Vector2i(43, 20)]
const WELL := Vector2i(34, 30)
## The roofs he spits at, of Bells.roofs().
const ROOFS := [0, 1]


## What he does before `does` answers it: {pose, shapes: the ground it will strike,
## sound}.
static func tells(muster: Muster, does: String) -> Dictionary:
	var him := muster.him.global_position
	var hero := muster.world.player.global_position
	var shapes: Array[PackedVector2Array] = []
	match does:
		"nets":
			muster.world.fx.skills.ring("gust", "", him, 3.0 * TILE)
			shapes = [Telegraph.circle(him, 4.0 * TILE)]
			return {"pose": "opens", "shapes": shapes, "sound": "cast_martial"}
		"chains":
			shapes = [Telegraph.circle(him + him.direction_to(hero) * 2.6 * TILE, 2.6 * TILE)]
			return {"pose": "roar", "shapes": shapes, "sound": "dragon_roar"}
		"wall":
			shapes = [Telegraph.band(him, hero, 9.0 * TILE, 4.0 * TILE)]
			return {"pose": "windup", "shapes": shapes, "sound": "dragon_breath"}
		"snow":
			for i in 6:
				shapes.append(Telegraph.circle(him + Vector2.from_angle(TAU * i / 6.0 + 0.4) * Vector2(3.6, 2.6) * TILE, 1.5 * TILE))
			return {"pose": "windup", "shapes": shapes, "sound": "dragon_embers"}
		"smoke":
			shapes = [Telegraph.band(him, hero, 8.0 * TILE, 2.6 * TILE)]
			return {"pose": "windup", "shapes": shapes, "sound": "distant_roar"}
		"shields":
			for cell in STEPS:
				shapes.append(Telegraph.circle(MapView.center(cell), 1.5 * TILE))
			return {"pose": "roar", "shapes": shapes, "sound": "dragon_embers"}
	var roofs := Bells.roofs()
	for i: int in ROOFS:
		muster.burning.append(CampsLayer.burn(muster.world.view, roofs[i]))
		muster.world.fx.skills.fly("fireball", him + MOUTH[muster.him.facing], null, Vector2(roofs[i].get_center() * TILE), 0.6)
	return {"pose": "windup", "shapes": shapes, "sound": "dragon_breath"}


## Nobody answered: what he tried comes about, and no more.
static func lands(muster: Muster, does: String) -> void:
	match does:
		"water":
			roofs_out(muster, 6.0)
		"nets":
			muster.world.fx.dust(muster.him.global_position)
		"wall":
			_flames(muster, Vector2.ZERO)


## An order that answers nothing: whoever it was for does it all the same.
static func wasted(muster: Muster, does: String) -> void:
	var group := muster.group_that(does)
	for who: Mustered in muster.people[group["id"]]:
		who.work(muster.him.global_position, 0.8)
	var from: Vector2 = muster.people[group["id"]].front().position + Vector2(0, -18)
	match does:
		"nets":
			muster.toss("net_thrown", from, MapView.center(Vector2i(40, 23)) + Vector2(0, -20), 0.7, 40.0)
		"snow":
			muster.toss("heap_3", from, MapView.center(Vector2i(44, 30)), 0.6, 30.0, func() -> void: _melts(muster, MapView.center(Vector2i(44, 30))))
		"smoke":
			muster.world.fx.skills.play("smoke", null, from + Vector2(0, -12))
		"water":
			muster.world.fx.skills.play("splash", null, from + Vector2(6, 16))


static func works(muster: Muster, does: String) -> void:
	var group := muster.group_that(does)
	var who: Array = muster.people[group["id"]]
	for one: Mustered in who:
		one.work(muster.him.global_position, 1.2)
	match does:
		"nets":
			_nets(muster, who)
		"chains":
			_chains(muster)
		"wall":
			_wall(muster, who)
		"snow":
			_snow(muster, who)
		"smoke":
			_smoke(muster, who)
		"shields":
			_shields(muster, who)
		"water":
			_water(muster, who)


## In so many seconds, if he is still at the same move.
static func _in(muster: Muster, seconds: float, then: Callable) -> void:
	var turn := muster.turn
	var wait := muster.create_tween()
	wait.tween_interval(seconds)
	wait.tween_callback(func() -> void:
		if muster.turn == turn:
			then.call())


## Thrown from the river side over a wing, which comes down with them.
static func _nets(muster: Muster, who: Array) -> void:
	var him := muster.him.global_position
	Sound.play("swing")
	for i in 2:
		muster.toss("net_thrown", who[i % who.size()].position + Vector2(0, -20), him + WING + Vector2(26 * i, 8 * i), 0.55 + 0.15 * i, 46.0)
	_in(muster, 0.62, func() -> void:
		muster.lay("net_open", him + Vector2(0, 1), WING + Vector2(4, 48))
		Sound.play("strike")
		muster.world.camera_rig.shake(3.0, 0.25)
		muster.pose("held"))


## The winch takes up the slack, and his head comes down with the chain.
static func _chains(muster: Muster) -> void:
	Sound.play("cart_tips")
	_in(muster, 0.35, func() -> void:
		Sound.play("forge_ring")
		muster.world.camera_rig.shake(4.0, 0.6)
		muster.pose("held")
		muster.ropes.tie(muster, ["chains"]))


## They run between him and the hero, and his breath breaks on them.
static func _wall(muster: Muster, who: Array) -> void:
	var him := muster.him.global_position
	var hero := muster.world.player.global_position
	var toward := him.direction_to(hero)
	var middle := hero - toward * 26.0
	for i in who.size():
		var one: Mustered = who[i]
		var place := middle + toward.orthogonal() * 15.0 * (i - (who.size() - 1) / 2.0)
		one.position = one.position.move_toward(place, maxf(0.0, one.position.distance_to(place) - 60.0))
		one.reset_physics_interpolation()
		one.go([place] as Array[Vector2], Mustered.HURRY * 1.6)
		var shield := muster.lay("tower_shield", place + Vector2(0, 5))
		shield.hide()
		_in(muster, 0.35, shield.show)
	_in(muster, 0.35, func() -> void:
		Sound.play("hit_blocked")
		_flames(muster, middle))
	_in(muster, 1.3, func() -> void: muster.pose("held"))


## His breath down the band he told; broken at `on`, it goes by on both sides.
static func _flames(muster: Muster, on: Vector2) -> void:
	var him := muster.him.global_position
	var mouth: Vector2 = him + MOUTH[muster.him.facing]
	var skills: SkillFx = muster.world.fx.skills
	var toward := him.direction_to(muster.world.player.global_position)
	for i in 8:
		_in(muster, 0.07 * i, func() -> void:
			if on == Vector2.ZERO:
				skills.fly("fireball", mouth, null, him + toward * 9.0 * TILE + toward.orthogonal() * (i % 3 - 1) * 14.0, 0.35)
				return
			skills.fly("fireball", mouth, null, on, 0.25)
			_in(muster, 0.25, func() -> void:
				skills.play("spark_burst", null, on)
				skills.fly("fireball", on, null, on + (toward * 0.8 + toward.orthogonal() * (1.0 if i % 2 == 0 else -1.0)) * 62.0, 0.3)))


## The sledges emptied on the stones that glow.
static func _snow(muster: Muster, who: Array) -> void:
	var him := muster.him.global_position
	Sound.play("whiff")
	for i in 6:
		var at := him + Vector2.from_angle(TAU * i / 6.0 + 0.4) * Vector2(3.6, 2.6) * TILE
		muster.toss("heap_3", who[i % who.size()].position + Vector2(0, -16), at, 0.45 + 0.07 * i, 40.0, func() -> void:
			muster.lay("heap_%d" % (1 + i % 3), at)
			muster.world.fx.skills.play("steam", null, at))
	_in(muster, 0.5, func() -> void: Sound.play("quench"))
	_in(muster, 1.1, func() -> void: muster.pose("held"))


static func _melts(muster: Muster, at: Vector2) -> void:
	muster.world.fx.skills.play("splash", null, at)


## Pots under his nose: he takes a breath to say something about it, and sneezes.
static func _smoke(muster: Muster, who: Array) -> void:
	var him := muster.him.global_position
	for i in 3:
		var at := him + Vector2(26 + 20 * i, 8 - 7 * (i % 2))
		muster.toss("smoke_pot", who[i % who.size()].position + Vector2(0, -16), at, 0.4 + 0.08 * i, 34.0, func() -> void:
			muster.lay("smoke_pot", at)
			for puff in 3:
				_in(muster, 0.18 * puff, func() -> void: muster.world.fx.skills.play("smoke", null, at + Vector2(6 * puff - 6, -14 - 12 * puff))))
	_in(muster, 0.5, func() -> void: muster.pose("sneezes"))
	_in(muster, 0.5 + 1.0 / Muster.POSE_FPS["sneezes"], func() -> void:
		Sound.play("dragon_hurt")
		muster.world.fx.skills.play("spark_burst", null, him + Vector2(78, -4))
		muster.world.camera_rig.shake(5.0, 0.3))


## Shields over the people on the steps, and the embers off them.
static func _shields(muster: Muster, who: Array) -> void:
	for i in who.size():
		var one: Mustered = who[i]
		var place := MapView.center(STEPS[i % STEPS.size()]) + Vector2(10 - 20 * (i / STEPS.size()), 8)
		one.position = one.position.move_toward(place, maxf(0.0, one.position.distance_to(place) - 60.0))
		one.reset_physics_interpolation()
		one.go([place] as Array[Vector2], Mustered.HURRY * 1.6)
	for i in STEPS.size():
		var over := MapView.center(STEPS[i]) + Vector2(0, -20)
		_in(muster, 0.4, func() -> void: muster.world.fx.skills.play("iron_shield", null, over))
		for ember in 2:
			_in(muster, 0.5 + 0.16 * (i + ember), func() -> void:
				muster.world.fx.skills.fly("fireball", over + Vector2(40 * ember - 20, -90), null, over, 0.3)
				_in(muster, 0.3, func() -> void:
					Sound.play("hit_blocked")
					muster.world.fx.skills.play("spark_burst", null, over)))
	_in(muster, 1.3, func() -> void: muster.pose("held"))


## Hand to hand from the well to the roofs.
static func _water(muster: Muster, who: Array) -> void:
	for i in who.size():
		who[i].go([MapView.center(WELL) + Vector2(-14 - 20 * i, -4)] as Array[Vector2], Mustered.HURRY * 1.5)
	passes_buckets(muster, ROOFS.map(func(i: int) -> Rect2i: return Bells.roofs()[i]))
	_in(muster, 0.9, roofs_out.bind(muster, 0.8))
	_in(muster, 1.2, func() -> void: muster.pose("held"))


## Six buckets from the well, on `roofs` by turns.
static func passes_buckets(muster: Muster, roofs: Array) -> void:
	var well := MapView.center(WELL)
	Sound.play("bucket_fill")
	for i in 6:
		var roof := Vector2(roofs[i % roofs.size()].get_center() * TILE) + Vector2(18 * (i % 3) - 18, 0)
		_in(muster, 0.12 * i, func() -> void:
			muster.toss("bucket", well + Vector2(-20, -16), roof, 0.6, 60.0, func() -> void: muster.world.fx.skills.play("splash", null, roof), "things"))


## The roofs he lit are out in so many seconds, whoever put them out.
static func roofs_out(muster: Muster, seconds: float) -> void:
	if muster.burning.is_empty():
		return
	for fire in muster.burning:
		CampsLayer.douse(muster.world.view, fire, seconds)
	muster.burning.clear()
	Sound.play("douse")

class_name Muster
extends Node2D
## areas: story night combat town
## Everybody the hero brought together, on the square for the Night of Bells
## (LastNight holds who and what, Night asks for them as it sets the night out): a
## banner for each, its people by it, and the hero who conducts. Fafnyr fights, then
## shows what he means to do; the banners of those who can answer glow, and E by the
## right one brings his neck down (MusterOrders draws it). While they hold him his
## collar is in reach, and E strikes one of its five rivets off: a fifth of his fury
## with each, and at the fifth he stands down. Any other order only wastes its turn,
## and whoever does nothing is no worse off than alone.

enum { WAITS, LOOSE, TELLS, WORKS, HELD, BREAKS }
const NAMES := ["waits", "loose", "tells", "works", "held", "breaks"]
const ART := "last_night"
## Him as they hold him, in frames of his own sheet's cell (tools/hand/last_night.py).
const POSES := "last_night_fafnyr"
const POSE_FPS := {"held": 5.0, "opens": 7.0, "sneezes": 3.0}
## How near a banner, and his collar, E is for them (px).
const BY_BANNER := 34.0
const BY_COLLAR := 40.0
const BANNER_FOOT := Vector2(0, 4)
const GLOW := Color("ffcf6a")
## The Five's notes, one a rivet (JewelLight rings them too).
const NOTES := JewelLight.NOTES

var world: World
var came: Array[Dictionary] = []
var doing := WAITS
## The last order given, and how many were wasted: the harness's.
var called := ""
var wasted := 0
var people: Dictionary[String, Array] = {}
var things: Dictionary[String, Array] = {}
var banners: Dictionary[String, AnimatedSprite2D] = {}
var him: Enemy
## What he still has to try before this rivet, whose banners glow, and what an
## order left on the square until he breaks loose.
var moves: Array = []
var ready_now: Array = []
var laid: Array[Node2D] = []
var burning: Array[int] = []
var _left := 0.0
var _since := 0.0
var _marks: Array[Polygon2D] = []
var _pose := ""
var _ropes: MusterRopes
var _glow: Tween


## Those who came for this hero, set out on the square; null with nobody.
static func gather(on: World) -> Muster:
	var who := LastNight.groups(GameState.progression, GameState.settlement)
	if who.is_empty():
		return null
	var out := Muster.new()
	out.world = on
	out.came = who
	out.y_sort_enabled = true
	out.add_to_group("decor")
	on.actors.add_child(out)
	return out


func _ready() -> void:
	var heart := MapView.center(Town.square())
	for group in came:
		var id: String = group["id"]
		var cell := Bells.cell(group["at"])
		var banner := stood("things" if group["banner"] == "standard_crown" else ART, group["banner"], MapView.center(cell) + BANNER_FOOT)
		banner.material = Juice.fighter_material()
		banners[id] = banner
		world.map.covered[cell] = true
		banner.tree_exiting.connect(MapLayer.block(world.view, cell).queue_free)
		things[id] = []
		for thing: Dictionary in group["things"]:
			things[id].append(stood(thing["family"], thing["piece"], spot(thing["at"])))
		people[id] = []
		for one: Dictionary in LastNight.people(group, GameState.progression.story_seen):
			var who := Mustered.new()
			who.world = world
			who.sheet = one["sheet"]
			who.home = spot(one["at"])
			who.looks = Gait.dir_of(heart - who.home)
			add_child(who)
			people[id].append(who)
	_ropes = MusterRopes.new()
	add_child(_ropes)


static func spot(at: Array) -> Vector2:
	return Vector2(float(at[0]) + 0.5, float(at[1]) + 0.5) * MapView.TILE


## A piece stood on the square, moving if it has frames to.
func stood(family: String, piece: String, at: Vector2) -> AnimatedSprite2D:
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = WorldArt.frames(family, piece, 5.0)
	sprite.centered = false
	sprite.offset = -WorldArt.foot(family, piece)
	sprite.position = at
	if not GameState.settings.reduce_motion:
		sprite.play()
		sprite.frame = randi() % sprite.sprite_frames.get_frame_count("default")
	add_child(sprite)
	return sprite


func group_that(does: String) -> Dictionary:
	return Catalog.one(came, does, "does")


func rivets() -> int:
	return world.night.rivets


## What is left of the night, as his rivets come off.
func left() -> float:
	return LastNight.left(rivets())


## While they are at him nobody else's turn comes (Night's jobs).
func busy() -> bool:
	return doing not in [WAITS, LOOSE]


# --- He comes down -----------------------------------------------------------

func meets(dragon: Enemy) -> void:
	him = dragon
	him.fighter.erase("yieldsAt")
	him.fighter["hp"] = _fury(rivets())
	# His ground is the square's middle: everybody stands round it.
	him.hall = Rect2(Vector2(38, 26) * MapView.TILE, Vector2(4, 4) * MapView.TILE)
	_teach(him.sprite.sprite_frames)
	_loose(LastNight.number("first"))
	world.messages.log_lines([String(LastNight.data()["first"])])


func _fury(off: int) -> int:
	return maxi(1, roundi(int(him.fighter["maxHp"]) * LastNight.left(off)))


## The poses his own sheet hasn't, beside the rest of his.
static func _teach(frames: SpriteFrames) -> void:
	for pose: String in POSE_FPS:
		if frames.has_animation(pose):
			continue
		frames.add_animation(pose)
		frames.set_animation_speed(pose, POSE_FPS[pose])
		frames.set_animation_loop(pose, pose == "held")
		for i in int(WorldArt.about(POSES, pose)["frames"]):
			frames.add_frame(pose, WorldArt.texture(POSES, pose, i))


func _physics_process(delta: float) -> void:
	if not is_instance_valid(him) or him.dying or world.player.dead:
		return
	_left -= delta
	_since += delta
	match doing:
		LOOSE:
			# Worn down to the next rivet, he tries his next move sooner.
			if int(him.fighter["hp"]) <= int(him.fighter["keeps"]) and _since > LastNight.number("least"):
				_left = 0.0
			if _left <= 0.0 and _can_tell():
				_tell(LastNight.number("tells"))
		TELLS:
			_stay()
			if _left <= 0.0:
				_lands()
		WORKS:
			_stay()
			if _left <= 0.0:
				moves.pop_front()
				if moves.is_empty():
					_hold()
				else:
					_tell(LastNight.number("again"))
		HELD:
			_stay()
			_ropes.queue_redraw()
			if _left <= 0.0:
				world.messages.flash(String(LastNight.data()["late"]))
				_break_loose()
		BREAKS:
			_stay()
			if _left <= 0.0:
				_let_go()
				_loose(LastNight.number("loose"))


func _can_tell() -> bool:
	return not him.ailments.is_stunned() and (him.brain as BossBrain).pending == 0 and him.state in [EnemyState.CHASE, EnemyState.IDLE, EnemyState.HOMEWARD, EnemyState.CAST]


func _loose(seconds: float) -> void:
	doing = LOOSE
	_left = seconds
	_since = 0.0
	_marks.clear()
	_shine([])
	moves = LastNight.asks(came)[mini(rivets(), LastNight.RIVETS - 1)].duplicate()
	# The hero's blows wear him down to the next rivet and no further.
	him.fighter["keeps"] = maxi(1, _fury(rivets() + 1))


# --- He shows what he means to do ----------------------------------------------

## Stood where he is, in the pose of it: his own legs and temper wait (`_let_go`).
func _stay() -> void:
	if him.state != EnemyState.CAST:
		him.begin_cast()
	him.set_physics_process(false)
	him.velocity = Vector2.ZERO
	var frames := him.sprite.sprite_frames
	var wanted := _pose if frames.has_animation(_pose) else Figures.pick(frames, _pose, him.facing)
	if him.sprite.animation != wanted:
		him.sprite.play(wanted)


func _let_go() -> void:
	him.set_physics_process(true)
	him.end_cast()


func _tell(seconds: float) -> void:
	doing = TELLS
	_left = seconds
	var does: String = moves[0]
	him.face(world.player.global_position - him.global_position)
	_shine(LastNight.glowing(moves, came, rivets()))
	var shown := MusterOrders.tells(self, does)
	_pose = shown["pose"]
	_stay()
	if shown.has("sound"):
		Sound.play(shown["sound"])
	for shape: PackedVector2Array in shown["shapes"]:
		var mark := Telegraph.mark(world, shape, seconds, _strikes)
		Telegraph.over(mark, him)
		_marks.append(mark)
	world.messages.log_fight(group_that(does)["told"])


## What he meant to do, done: it strikes whoever still stands in it.
func _strikes(shape: PackedVector2Array) -> void:
	if not is_instance_valid(him) or him.dying:
		return
	world.camera_rig.shake(5.0, 0.3)
	for who in Fought.caught(world, Fought.inside(shape), [him.get_instance_id(), rivets() * 10 + wasted]):
		Fought.hurt(world, who, him.fighter, LastNight.number("power"), him.global_position)


## Nobody answered him: he goes back to the fight, and tries it again in a while.
func _lands() -> void:
	MusterOrders.lands(self, moves[0])
	_let_go()
	_loose(LastNight.number("loose"))


# --- The hero conducts ---------------------------------------------------------

func _shine(whose: Array) -> void:
	ready_now = whose
	if _glow != null:
		_glow.kill()
		_glow = null
	for id: String in banners:
		var banner := banners[id]
		var on: bool = Catalog.one(came, id)["does"] in whose
		for light: Node in banner.get_children():
			light.queue_free()
		Juice.sheens(banner, GLOW).call(1.0 if on else 0.0)
		if on:
			var light := Lights.make(Vector2(0, -34), 58.0, Lights.LAMP, Lights.LAMP_ENERGY, true)
			banner.add_child(light)
			var halo := Sprite2D.new()
			halo.texture = Lights.soft()
			halo.scale = Vector2.ONE * 72.0 / halo.texture.get_width()
			halo.self_modulate = Color(GLOW, 0.3)
			halo.material = Lights.glow()
			halo.position = Vector2(0, -32)
			banner.add_child(halo)
	if whose.is_empty() or GameState.settings.reduce_motion:
		return
	_glow = create_tween().set_loops()
	for to: float in [0.35, 1.0]:
		_glow.tween_method(func(much: float) -> void:
			for id: String in banners:
				if Catalog.one(came, id)["does"] in ready_now:
					Juice.sheens(banners[id], GLOW).call(much), 1.35 - to, to, 0.5)


## The glowing banner at the hero's hand, {} for none.
func _at_banner() -> Dictionary:
	var best := BY_BANNER
	var out := {}
	for group in came:
		var far := world.player.global_position.distance_to(banners[group["id"]].global_position)
		if group["does"] in ready_now and far < best:
			best = far
			out = group
	return out


## His collar's next rivet on the picture, while they hold him.
func rivet_at(index: int) -> Vector2:
	var at: Array = WorldArt.about(POSES, "held")["rivets"][him.sprite.frame if _pose == "held" and him.sprite.animation == "held" else 0][index]
	return him.sprite.global_position + Vector2(at[0], at[1]) - Vector2(WorldArt.size(POSES, "held")) / 2.0


func _at_collar() -> bool:
	return doing == HELD and world.player.global_position.distance_to(Vector2(rivet_at(2).x, him.global_position.y)) < BY_COLLAR


## What E is for here, in world pixels; null for nothing.
func at_hand() -> Variant:
	if not is_instance_valid(him) or him.dying:
		return null
	if _at_collar():
		return Rect2(rivet_at(mini(rivets(), LastNight.RIVETS - 1)) - Vector2.ONE * 4.0, Vector2.ONE * 8.0)
	var group := _at_banner() if doing == TELLS else {}
	if group.is_empty():
		return null
	var banner := banners[group["id"]]
	return Rect2(banner.global_position + banner.offset, banner.sprite_frames.get_frame_texture("default", 0).get_size())


func use() -> bool:
	if at_hand() == null:
		return false
	if doing == HELD:
		_strike()
	else:
		order(_at_banner()["does"])
	return true


## The word cried out: what answers him brings his neck down, anything else has had
## its turn.
func order(does: String) -> void:
	if doing != TELLS or does not in ready_now:
		return
	var group := group_that(does)
	called = does
	world.fx.float_text(group["order"], world.player.global_position + Player.OVER, UiStyle.GOLD, true, world.player)
	Sound.play("guard_raise")
	if does != moves[0]:
		wasted += 1
		_shine(ready_now.filter(func(other: String) -> bool: return other != does))
		MusterOrders.wasted(self, does)
		world.messages.flash(String(group["wasted"]))
		return
	for mark in _marks:
		Telegraph.cancel(mark)
	_marks.clear()
	_shine([])
	doing = WORKS
	_left = LastNight.number("works")
	MusterOrders.works(self, does)
	world.messages.log_fight(group["works"])


## The pose an order brings him to.
func pose(named: String) -> void:
	_pose = named
	_stay()


# --- Held ----------------------------------------------------------------------

func _hold() -> void:
	doing = HELD
	_left = LastNight.number("held")
	pose("held")
	_ropes.tie(self, mini(rivets() + 1, came.size()))
	Sound.play("rumble")
	world.camera_rig.shake(3.0, 0.3)
	world.messages.flash(String(LastNight.data()["reach"]))


## A rivet off: struck, it flies ringing one of the Five's notes, and a fifth of his
## fury with it.
func _strike() -> void:
	var nth := rivets()
	var at := rivet_at(nth)
	var hero := world.player
	hero.turn(him.global_position - hero.global_position)
	hero.play("give")
	Sound.play("forge_strike")
	Sound.play("crystal", false, NOTES[nth], -4.0)
	world.fx.skills.play("spark_burst", null, at)
	world.camera_rig.shake(3.0, 0.2)
	world.night.rivets += 1
	him.fighter["hp"] = _fury(nth + 1)
	him.fighter["keeps"] = him.fighter["hp"]
	var falls := him.global_position + Vector2(34 + 9 * nth, 14 + 5 * (nth % 3))
	toss("rivet", at, falls, 0.7, 34.0, func() -> void:
		Sound.play("crystal", false, NOTES[nth] * 2.0, -14.0)
		stood(ART, "rivet", falls).pause())
	world.messages.log_fight(Text.t("Fafnyr: \"%s\"") % LastNight.data()["rivets"][nth])
	if nth + 1 < LastNight.RIVETS:
		_break_loose()
	else:
		_left = 60.0


func _break_loose() -> void:
	doing = BREAKS
	_left = LastNight.number("breaks")
	_ropes.tie(self, 0)
	pose("roar")
	Sound.play("dragon_roar")
	world.camera_rig.shake(6.0, 0.5)
	clear_square()
	for id in people:
		for who: Mustered in people[id]:
			who.stagger(him.global_position)
			who.go_home()


## What the orders laid there, gone.
func clear_square() -> void:
	for node in laid:
		if is_instance_valid(node):
			var fade := node.create_tween()
			fade.tween_property(node, "modulate:a", 0.0, 0.4)
			fade.tween_callback(node.queue_free)
	laid.clear()


## `piece` laid there till he breaks loose.
func lay(piece: String, at: Vector2, off := Vector2.ZERO) -> AnimatedSprite2D:
	var out := stood(ART, piece, at)
	out.offset += off
	laid.append(out)
	return out


## `piece` thrown in an arc, over everybody's head, and `then` where it comes down.
func toss(piece: String, from: Vector2, to: Vector2, seconds: float, high: float, then := Callable(), family := ART) -> void:
	var flung := stood(family, piece, from)
	flung.offset = -Vector2(WorldArt.size(family, piece)) / 2.0
	flung.z_index = 6
	var tween := flung.create_tween()
	tween.tween_method(func(way: float) -> void: flung.position = from.lerp(to, way) - Vector2(0, 4.0 * high * way * (1.0 - way)), 0.0, 1.0, 0.05 if GameState.settings.reduce_motion else seconds)
	tween.tween_callback(func() -> void:
		flung.queue_free()
		if then.is_valid():
			then.call())


# --- What it says ----------------------------------------------------------------

## The Next line while they hold him.
func says() -> String:
	var said := LastNight.data()
	return "%s %s" % [said["held" if doing == HELD else "tells" if doing == TELLS else "loose"], String(said["got"]) % [rivets(), LastNight.RIVETS]]


## The view stands back to have everybody in it.
func wide() -> bool:
	return is_instance_valid(him) and not him.dying


## The harness's: who came, what goes on, the rivets off and the last order.
func report() -> String:
	return "%s;.%s;.rivets.%d;.glow.%s;.called.%s;.wasted.%d" % [".".join(came.map(func(group: Dictionary) -> String: return group["id"])), NAMES[doing], rivets(), ".".join(ready_now), called, wasted]


## On to the next thing at once (the harness).
func hasten() -> void:
	_left = 0.0
	_since = INF

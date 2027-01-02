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
## A banner is planted, and whoever leads its people has a word.
signal spoken(group: Dictionary)

## How near a banner, and his collar, E is for them (px).
const BY_BANNER := 44.0
const BY_COLLAR := 48.0
const BANNER_FOOT := Vector2(0, 4)
## While the hero is on it (cells) the view stands on the whole square, its middle
## clear of the boss's bar and of the dock, and keeps still: everybody is in it. So
## long to get there.
const STAGE := Rect2i(29, 17, 26, 19)
const STAGE_HEART := Vector2(40.5, 28.0)
const STAGE_S := 0.9
const GLOW := Color("ffcf6a")
## Before he comes: how often somebody sees to the ember nearest them, how near it is
## then and what of its health that takes; and how often the recruits' buckets put a
## roof out.
const SHOOS_S := 1.6
const SHOOS_NEAR := 5.0 * MapView.TILE
const SHOOS := 0.2
const BUCKETS_S := 13.0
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
## One more with each move and each order: what an order has under way is for its own.
var turn := 0
var _left := 0.0
var _since := 0.0
var _marks: Array[Polygon2D] = []
var _pose := ""
## Those whose order has answered him: each keeps a line on his collar.
var hands: Array = []
## Its scene, while it is on.
var shown: MusterScene
var ropes: MusterRopes
var _glow: Tween
var _staged := false
var _buckets := BUCKETS_S
var _moving: Tween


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
		for boat: Node2D in things[id].filter(func(_thing: Node2D) -> bool: return group.has("lands")):
			var lantern := WorldArt.sprite("river_lanterns", "drum")
			lantern.position = Vector2(8, -12)
			boat.add_child(lantern)
			LampArt.halo(boat, Vector2(8, -18), 46.0)
	ropes = MusterRopes.new()
	add_child(ropes)
	if world.night.beat() == Bells.DAWN:
		sit_down()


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
		sprite.frame = get_child_count() % sprite.sprite_frames.get_frame_count("default")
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


# --- They come, and they rest ----------------------------------------------------

## Out of the picture, for a scene to bring them in (MusterScene).
func stand_off() -> void:
	for group in came:
		for node: Node2D in [banners[group["id"]]] + things[group["id"]] + people[group["id"]]:
			node.hide()


## `group` comes in by its own way, and plants its banner: what it came with beside
## it, or its people off it where it came by the river.
func enter(group: Dictionary) -> void:
	var id: String = group["id"]
	var way: Array = group["way"].map(Muster.spot)
	var lands: bool = group.has("lands")
	var ride := 0.0
	for thing: Node2D in things[id]:
		var end := thing.position
		thing.set_meta("end", end)
		thing.position = end + way[0] - way[-1]
		thing.show()
		ride = maxf(ride, end.distance_to(thing.position) / Mustered.HURRY)
		thing.create_tween().tween_property(thing, "position", end, end.distance_to(thing.position) / Mustered.HURRY)
	for nth: int in people[id].size():
		var who: Mustered = people[id][nth]
		var path: Array[Vector2] = []
		for stop: Vector2 in way.slice(1):
			path.append(stop + (who.home - spot(group["at"])) * 0.6)
		path.append(who.home)
		var sets_out := func() -> void:
			who.stand_at(Vector2(who.home.x, 36.0 * MapView.TILE) if lands else way[0] + (who.home - spot(group["at"])) * 0.7)
			who.show()
			who.go([who.home] as Array[Vector2] if lands else path, Mustered.PACE if lands else Mustered.PACE * 1.25, _planted.bind(group) if nth == 0 else Callable())
		if lands:
			var steps_off := create_tween()
			steps_off.tween_interval(ride * 0.85 + 0.12 * nth)
			steps_off.tween_callback(sets_out)
		else:
			sets_out.call()


## Its foot on the stones, and a word from whoever leads them: fewer to somebody
## people are afraid of.
func _planted(group: Dictionary) -> void:
	var banner := banners[group["id"]]
	banner.show()
	var rest := banner.position
	banner.set_meta("end", rest)
	if not GameState.settings.reduce_motion:
		banner.position = rest - Vector2(0, 22)
		banner.create_tween().tween_property(banner, "position", rest, 0.16).set_ease(Tween.EASE_IN)
	Sound.play("strike", true, 0.8, -6.0)
	world.fx.dust(rest)
	spoken.emit(group)


## Everybody at their place at once.
func settle() -> void:
	for group in came:
		for node: Node2D in [banners[group["id"]]] + things[group["id"]]:
			node.show()
			if node.has_meta("end"):
				node.position = node.get_meta("end")
				node.reset_physics_interpolation()
		for who: Mustered in people[group["id"]]:
			who.show()
			who.stand_at(who.home)


## They let go of him, and sit down where they stand, all at once: it has been a long
## night.
func sit_down() -> void:
	ropes.tie(self, [])
	clear_square()
	_everybody(func(who: Mustered) -> void: who.sit())


func _everybody(does: Callable) -> void:
	for id in people:
		people[id].map(does)


## The scene of one or the other over the square, and back once it is done.
func scene(dawn: bool) -> void:
	shown = MusterScene.new()
	shown.muster = self
	shown.dawn = dawn
	world.add_child(shown)
	await shown.done


# --- The embers, before him -----------------------------------------------------

func _lend_a_hand(delta: float) -> void:
	_left -= delta
	if _left <= 0.0:
		_left = SHOOS_S
		_shoo()
	_buckets -= delta
	if _buckets <= 0.0 and not group_that("water").is_empty():
		_buckets = BUCKETS_S
		var roof := world.night.burns()
		if roof >= 0:
			MusterOrders.passes_buckets(self, [Bells.roofs()[roof]])
			create_tween().tween_callback(world.night.helped.bind(roof)).set_delay(1.2)
			world.messages.log_fight(group_that("water")["works"])


## Whoever an ember has come nearest to pushes it off.
func _shoo() -> void:
	for foe: Node in get_tree().get_nodes_in_group("mobs"):
		if not foe.has_meta("bells_wave") or foe.dying:
			continue
		var near := SHOOS_NEAR
		var who: Mustered
		for id in people:
			for one: Mustered in people[id]:
				if one.position.distance_to(foe.global_position) < near:
					near = one.position.distance_to(foe.global_position)
					who = one
		if who != null:
			who.work(foe.global_position, 0.6)
			foe.wounds.chip(ceili(int(foe.fighter["maxHp"]) * SHOOS), Color.WHITE)
			return


# --- He comes down -----------------------------------------------------------

func meets(dragon: Enemy) -> void:
	him = dragon
	him.fighter.erase("yieldsAt")
	him.fighter["hp"] = _fury(rivets())
	# His ground is the square's middle: everybody stands round it.
	him.hall = Rect2(Vector2(38, 26) * MapView.TILE, Vector2(4, 4) * MapView.TILE)
	_teach(him.sprite.sprite_frames)
	moves = []
	hands = came.slice(0, rivets()).map(func(group: Dictionary) -> String: return group["does"])
	_loose(LastNight.number("first"))
	_stage()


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


## The view on the square while the hero is on it, theirs again once they leave it.
func _stage() -> void:
	var rig := world.camera_rig
	var on := STAGE.grow(1 if _staged else 0).has_point(world.player_cell)
	# Whatever else frames the shot (he lands, a scene) is done first.
	if on == _staged or (on and not rig.follows):
		return
	_staged = on
	if _moving != null:
		_moving.kill()
	if not on:
		rig.take_back()
		return
	rig.follows = false
	var seconds := 0.0 if GameState.settings.reduce_motion else STAGE_S
	_moving = rig.camera.create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_moving.tween_property(rig.camera, "zoom", rig.far(), seconds)
	_moving.tween_property(rig.camera, "global_position", (STAGE_HEART * MapView.TILE).round(), seconds)


func _exit_tree() -> void:
	if world.night.muster == self:
		world.night.muster = null
	if _staged and not world.camera_rig.follows and world.camera_rig.is_inside_tree():
		world.camera_rig.take_back()


func _physics_process(delta: float) -> void:
	if world.night.beat() == Bells.EMBERS:
		_lend_a_hand(delta)
	if not is_instance_valid(him) or him.dying or world.player.dead:
		return
	_stage()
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
			ropes.queue_redraw()
			if _left <= 0.0:
				moves.pop_front()
				if moves.is_empty():
					_hold()
				else:
					_tell(LastNight.number("tells"))
		HELD:
			_stay()
			ropes.queue_redraw()
			if _left <= 0.0:
				world.messages.flash(String(LastNight.data()["late"]))
				_break_loose()
		BREAKS:
			_stay()
			if _left <= 0.0:
				_let_go()
				_loose(LastNight.number("loose"))


## Whether the hero is among them.
func on_square() -> bool:
	return STAGE.has_point(world.player_cell)


func _can_tell() -> bool:
	return on_square() and not him.ailments.is_stunned() and (him.brain as BossBrain).pending == 0 and him.state in [EnemyState.CHASE, EnemyState.IDLE, EnemyState.HOMEWARD, EnemyState.CAST]


func _loose(seconds: float) -> void:
	doing = LOOSE
	_left = seconds
	_since = 0.0
	_marks.clear()
	_shine([])
	MusterOrders.roofs_out(self, 0.8)
	moves = LastNight.tries(moves, came, rivets())
	# The hero's blows wear him down to the next rivet and no further.
	him.fighter["keeps"] = maxi(1, _fury(rivets() + 1))


# --- He shows what he means to do ----------------------------------------------

## Stood where he is, in the pose of it: his own legs and temper wait (`_let_go`).
func _stay() -> void:
	if him.state != EnemyState.CAST:
		# On his way home once the hero fell, or there: he is at it again.
		if him.state != EnemyState.CHASE:
			him.enter(EnemyState.CHASE)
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
	turn += 1
	doing = TELLS
	_left = seconds
	var does: String = moves[0]
	him.face(world.player.global_position - him.global_position)
	_shine(LastNight.glowing(moves, came, rivets()))
	ropes.tie(self, [])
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
	# How it goes, once: as the first banner glows.
	if turn == 1:
		_flash("first", TELLS)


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
			LampArt.halo(banner, Vector2(0, -32), 84.0)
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
	return doing == HELD and rivets() < LastNight.RIVETS and world.player.global_position.distance_to(Vector2(rivet_at(2).x, him.global_position.y)) < BY_COLLAR


## What E is for here, in world pixels; null for nothing.
func at_hand() -> Variant:
	if not is_instance_valid(him) or him.dying:
		return null
	if _at_collar():
		return Rect2(rivet_at(rivets()) - Vector2.ONE * 4.0, Vector2.ONE * 8.0)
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
	if does not in hands:
		hands.append(does)
	turn += 1
	doing = WORKS
	_left = LastNight.number("works")
	MusterOrders.works(self, does)
	world.messages.log_fight(group["works"])


## `line` of last_night.json up while he is at `during`.
func _flash(line: String, during: int) -> void:
	world.messages.flash(String(LastNight.data()[line]), func() -> bool: return doing == during)


## The pose an order brings him to.
func pose(named: String) -> void:
	_pose = named
	_stay()


# --- Held ----------------------------------------------------------------------

func _hold() -> void:
	doing = HELD
	_left = LastNight.number("held")
	pose("held")
	ropes.tie(self, hands)
	Sound.play("rumble")
	world.camera_rig.shake(3.0, 0.3)
	_flash("reach", HELD)


## A rivet off: struck, it flies ringing one of the Five's notes, and a fifth of his
## fury with it.
func _strike() -> void:
	var nth := rivets()
	var at := rivet_at(nth)
	var hero := world.player
	hero.turn(him.global_position - hero.global_position)
	hero.drawing.hold_out()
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
	var last := nth + 1 == LastNight.RIVETS
	if last:
		world.messages.clear()
	world.messages.log_fight(Text.t("Fafnyr: \"%s\"") % LastNight.data()["rivets"][nth])
	if not last:
		_break_loose()
		return
	# Nobody has to pull any more.
	_left = INF
	ropes.tie(self, [])
	_everybody(func(who: Mustered) -> void: who.go_home())


func _break_loose() -> void:
	turn += 1
	doing = BREAKS
	_left = LastNight.number("breaks")
	ropes.tie(self, [])
	pose("roar")
	Sound.play("dragon_roar")
	world.camera_rig.shake(6.0, 0.5)
	clear_square()
	_everybody(func(who: Mustered) -> void:
		who.stagger(him.global_position)
		who.go_home())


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
	var now := "loose"
	if rivets() == LastNight.RIVETS:
		now = "done"
	elif doing == HELD or (doing == WORKS and moves.size() == 1):
		now = "held"
	elif doing in [TELLS, WORKS]:
		now = "tells"
	return "%s %s" % [said[now], String(said["got"]) % [rivets(), LastNight.RIVETS]]


## The view stands back to have everybody in it.
func wide() -> bool:
	return is_instance_valid(him) and not him.dying


## The harness's: who came, what goes on (`comes` and `rests`: its two scenes), the
## rivets off and the last order.
func report() -> String:
	var on: String = NAMES[doing] if not is_instance_valid(shown) else "rests" if shown.dawn else "comes"
	return "%s;.%s;.rivets.%d;.glow.%s;.called.%s;.wasted.%d" % [".".join(came.map(func(group: Dictionary) -> String: return group["id"])), on, rivets(), ".".join(ready_now), called, wasted]


## On to the next thing at once (the harness).
func hasten() -> void:
	_left = 0.0
	_since = INF

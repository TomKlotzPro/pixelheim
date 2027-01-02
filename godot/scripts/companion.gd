class_name Companion
extends Node2D
## areas: combat field dungeon
## Bram beside the hero, for his one chapter (Company says when). He has no
## body: he walks through the hero, their foes and every doorway's jamb, so
## nothing he does can shut a way or push anyone. He keeps to open ground by
## the foes' own routes (Packs), and comes up behind when left far. In a
## fight he does one thing: walks up to a foe and brings a hard old cheese
## down on its head. He only joins in while the hero is fighting, and on a
## named foe only once it has missed them (Enemy.lets_in), so he wins
## nothing for them. What is drawn on the ground strikes him as it does them
## (Fought); at nothing left he sits a few seconds and gets up, sooner with
## a hand (E). He never dies.

## His blow beside the hero's own plain one, at any level and with any
## weapon (hero_attack through the foe's armour), how often it comes, and
## what the heavy one is worth. Measured, not guessed: between a fifth and a
## third of a fight's damage (the PR's table).
const SHARE := 0.9
const EVERY := 1.7
const HEAVY := 2.2
## How long he goes on swinging after the hero's last blow.
const HELPS_SECONDS := 6.0
## How long the wheel is up before it lands, and how near (px, past half the
## foe's body) he brings it down from.
const WIND_UP := 0.4
const REACH := 11.0
## How far round the foe from the hero he stands: at its side, out from
## between the two.
const BESIDE := deg_to_rad(100.0)
## A foe further than this from the hero isn't his to go after.
const KEEPS_WITHIN := 6.0 * MapView.TILE
## Where he waits on a named foe that hasn't missed yet, so far behind the
## hero from it; and held off so long, he has a word on it (CompanionTalk).
const BACK := 22.0
const HELD_OFF := 8.0
## A foe opened by a last-instant roll or a finisher: how long he has to
## reach it, and how long before the two can do it again.
const OPEN_SECONDS := 3.0
const CALL_EVERY := 6.0
## His pace beside the hero (a little over theirs), catching up, and running
## to an opened foe.
const PACE := 100.0
const HURRY := 150.0
const RUSH := 210.0
## How near he comes, how near is on the hero's toes, how far is left
## behind (he comes up out of sight, past the screen's edge).
const NEAR := 24.0
const TOES := 14.0
const LOST := 15.0 * MapView.TILE
const ROUTE_EVERY := 0.4
## A blow's grace, as the hero's; how long he sits a knock out, the share he
## gets up with, and what he mends a second out of a fight.
const GRACE := 0.5
const SITS_SECONDS := 7.0
const UP_WITH := 0.5
const MENDS := 0.12
## How near the hero stands to give him a hand.
const HAND := 26.0
## The wheel over an opened foe: its middle so far over its words.
const CUE_CLEAR := 7.0
## His blow's numbers, a cheese's yellow; and the dent in him, paler than
## the hero's own hurt, so theirs is still the one read.
const BLOW := Color(1.0, 0.86, 0.4)
const HURT := Color(1.0, 0.62, 0.55)
## Leaning on a wall beside him once the hero stands about.
const LEANS_AFTER := 4.0
const LEAN := 0.16
## The wheel on his raised hands, the heavy one bigger and a little higher,
## and where it lands.
const WHEEL_UP := Vector2(0, -28)
const HEAVY_UP := Vector2(0, -30)
const WHEEL := 0.75
const HEAVY_WHEEL := 1.1
const WHEEL_DOWN := Vector2(0, -6)
## Sitting: his legs folded away (rows of his art), in the brown of them.
const SEAT := 7
## Off home: this long on the road before he is out of sight, and fading.
const HOME_S := 2.6
const HOME_FADE_S := 1.0
const NOWHERE := Vector2(-1, -1)
const LEGS := Color(0.23, 0.13, 0.16)

var world: World
var called := ""
var hp := 0
var sprite: AnimatedSprite2D
## Its own on SeenThrough's picture, for one large enough to hide the hero.
var number := 0
var gait: Gait
var facing := "down"
## For the harness: what each of them has taken off foes since he came.
var dealt := 0
var hero_dealt := 0
## Falls, hands given and blows together since he came: what he talks about.
var falls := 0
var hands := 0
var together := 0
## Seconds until he is up again; none while he stands.
var _down_left := 0.0
var _safe_until := -100.0
var _hero_fought := -100.0
var _next_blow := 0.0
var _next_call := 0.0
## Seconds he has waited on a named foe that never misses, as the hero fights it.
var _waited := 0.0
## The foe he goes for, and the one opened for him, by id (a door frees them).
var foe_id := 0
var _opened := 0
var _open_until := -100.0
## The blow coming down: seconds left, and whether it is the heavy one.
var _wind := -1.0
var _heavy := false
var _wheel: Sprite2D
## The wheel over a foe opened for him, and the rim it wore before its gold.
var _cue: Sprite2D
var _rim := Color.TRANSPARENT
var _mending := 0.0
var _hero_was := Vector2.ZERO
var _still_for := 0.0
var _grid: AStarGrid2D
var _grid_map: MapData
var _route: Array[Vector2i] = []
var _route_to := Vector2i(-1, -1)
var _route_left := 0.0
## Where he is off to, his goodbye said (walk_home).
var _homeward := NOWHERE


## Him beside the hero where the story has him walk, and nobody where it
## doesn't: asked on every arrival (`placed`: through a door, he comes in on
## the hero's heels) and each second.
static func keep(on: World, placed := false) -> void:
	if on.map == null or on.player == null or not Company.walks_on(on.map.id, GameState.progression):
		if on.companion != null:
			on.companion.go()
			on.companion = null
		return
	if on.companion == null:
		var him := Companion.new()
		him.world = on
		on.companion = him
		on.actors.add_child(him)
		placed = true
	if placed:
		on.companion.come_up()
		# He can't have come through a door sitting down.
		if on.companion.down():
			on.companion.get_up(UP_WITH)


## Off home: a fade where he stands, doing nothing more.
func go() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED
	_close()
	if GameState.settings.reduce_motion or not is_inside_tree():
		queue_free()
		return
	var fade := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	fade.tween_property(self, "modulate:a", 0.0, HandOver.LINE_FADE)
	fade.tween_callback(queue_free)


## Off home on foot, up the road out of here, lost to sight along it; gone
## where he stands with no such road.
func walk_home() -> void:
	var here := Packs.cell_of(global_position)
	for cell: Vector2i in world.map.portals:
		if world.map.portals[cell].get("mapId", "") in ["overworld", "town"] and not plan(here, cell).is_empty():
			_homeward = Packs.middle(cell)
			break
	if _homeward == NOWHERE or GameState.settings.reduce_motion:
		go()
		return
	_close()
	var off := create_tween()
	off.tween_interval(HOME_S)
	off.tween_property(self, "modulate:a", 0.0, HOME_FADE_S)
	off.tween_callback(queue_free)


## His goodbye: a few words to be heard out (nobody says them twice), and as
## they close he goes home to his wall, his rail by the road at Blackiron.
static func goodbye(on: World) -> void:
	var him := Npcs.by_id(String(Company.data()["npc"]), [])
	var box := preload("res://scripts/dialogue_box.gd").new()
	box.npc = {"id": "companion", "name": him["name"], "sprite": him["sprite"], "lines": Company.data()["goodbye"]["lines"]}
	box.must_hear = true
	GameState.dialogue_closed.connect(func(_who: String) -> void:
		GameState.progression.companion = ""
		GameState.mark_seen(String(Company.data()["sceneId"]))
		if on.companion != null:
			on.companion.walk_home()
			on.companion = null
		CompanionRail.put_up(on)
		GameState.save_now(), CONNECT_ONE_SHOT)
	on.add_child(box)


## How long the hero has stood about, in seconds.
func still_for() -> float:
	return _still_for


func _ready() -> void:
	var data := Npcs.by_id(String(Company.data()["npc"]), [])
	called = String(data["name"])
	var art := Figures.villager(String(data["sprite"]))
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = Figures.frames(art)
	sprite.position = Vector2(0, Figures.lift(art))
	# Lit as the fighters are, and his own: he flashes when struck.
	sprite.material = Juice.fighter_material()
	add_child(EnemyDrawing.ground_shadow(sprite, 1.0, sprite.position.y))
	add_child(NightShadowsLayer.occluder_of(NightShadows.FEET, NightShadows.FOLK))
	add_child(sprite)
	gait = Gait.new(sprite, art, 1.0)
	_wheel = Sprite2D.new()
	_wheel.texture = ItemIcons.texture("cheese_wheel")
	_wheel.scale = Vector2.ONE * WHEEL
	_wheel.visible = false
	add_child(_wheel)
	hp = most()
	play("idle")
	# A night, a bench, a healer: whole again with the hero.
	GameState.rested.connect(_rested)


## As tough as the hero is: their health, and their armour takes his blows
## too (Fought.hurt), so he is no better a wall at one level than another.
func most() -> int:
	return int(GameState.hero.stats["maxHp"])


## What their line on the HUD says, and the head before it, if any
## (CompanionPlate).
func title() -> String:
	return called


func head() -> Texture2D:
	return null


func down() -> bool:
	return _down_left > 0.0


## Whether they are out of the fight by the hero's own wish: no foe is at them.
func kept_back() -> bool:
	return false


## What his plate shows, 0..1: his health, or how near he is to getting up.
func share() -> float:
	return 1.0 - _down_left / SITS_SECONDS if down() else clampf(float(hp) / most(), 0.0, 1.0)


## On the hero's heels: where they stand, whatever is between.
func come_up() -> void:
	global_position = world.player.global_position + Vector2(0, -1)
	_hero_was = world.player.global_position
	_route.clear()
	_route_to = Vector2i(-1, -1)
	reset_physics_interpolation()


func _rested() -> void:
	hp = most()
	if down():
		get_up(1.0)


func _physics_process(delta: float) -> void:
	if _homeward != NOWHERE:
		walk_to(_homeward, PACE, delta)
		return
	var hero := world.player.global_position
	_still_for = _still_for + delta if hero.is_equal_approx(_hero_was) else 0.0
	_hero_was = hero
	if down():
		_down_left -= delta
		if _down_left <= 0.0:
			get_up(UP_WITH)
		return
	if _wind >= 0.0:
		_bring_down(delta)
		return
	_mend(delta)
	if global_position.distance_to(hero) > LOST:
		come_up()
		return
	var foe := _pick_foe()
	if foe != null:
		_fight(foe, delta)
	elif not _hold_back(delta):
		_follow(delta)


## Mended a little each second out of a fight; whole by the next one.
func _mend(delta: float) -> void:
	if hp >= most() or world.foes.in_fight(Foes.CALM_S):
		return
	_mending += most() * MENDS * delta
	hp = mini(most(), hp + int(_mending))
	_mending -= int(_mending)


# --- Walking ------------------------------------------------------------------

## Behind the hero, stopping short of them; off their toes when they stop on
## him, and leaning on whatever is there once they stand about.
func _follow(delta: float) -> void:
	var hero := world.player.global_position
	var apart := global_position.distance_to(hero)
	if apart > NEAR:
		walk_to(hero, keeping_up(HURRY if apart > 4.0 * MapView.TILE else PACE), delta)
		return
	if apart < TOES and _still_for > 0.3:
		walk_to(_beside(hero), PACE, delta)
		return
	_stand(delta)


## `pace` beside a hero on foot; beside one in the saddle, as many times it as he goes
## quicker than they walk, and their feet with it.
func keeping_up(pace: float) -> float:
	var horse := world.player.mount
	if horse != null:
		pace *= maxf(1.0, horse.speed / PlayerMoves.SPEED)
		gait.quickest = maxf(gait.quickest, pace / gait.stride)
	return pace


func _stand(delta: float) -> void:
	if not (gait.rest(delta) or not gait.walking):
		return
	var on := _lean_way() if _still_for > LEANS_AFTER else 0.0
	sprite.skew = -LEAN * on
	if on == 0.0:
		facing = Gait.steer(facing, world.player.global_position - global_position)
	else:
		facing = "down"
	play("idle")


## Which side of him there is something to lean on: -1 left, 1 right, 0 none.
func _lean_way() -> float:
	var here := Packs.cell_of(global_position)
	for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT]:
		if not world.map.is_walkable(here + side):
			return float(side.x)
	return 0.0


## The open spot beside the hero nearest him, never a way out.
func _beside(hero: Vector2) -> Vector2:
	hero = Packs.off_the_wall(world.map, hero)
	var best := hero
	for off: Vector2 in [Vector2(-20, 0), Vector2(20, 0), Vector2(0, -18), Vector2(0, 18)]:
		var spot := hero + off
		var cell := Packs.cell_of(spot)
		if world.map.portals.has(cell) or not Packs.walks_straight(world.map, hero, spot):
			continue
		if best == hero or global_position.distance_to(spot) < global_position.distance_to(best):
			best = spot
	return best


## A step toward `to`: straight at it, or round what stands between by the
## foes' routes; with no way at all he comes up behind the hero. In its own
## cell always straight: a wall beside it stops only a body, and he stood at
## the cell's middle, a few pixels short of Cinderjaw, for a whole fight.
func walk_to(to: Vector2, speed: float, delta: float) -> void:
	sprite.skew = 0.0
	var step := to
	var there := Packs.cell_of(to)
	_route_left -= delta
	# A way planned on the map left behind at a line is no way here.
	if _grid_map != world.map:
		_route.clear()
	if Packs.cell_of(global_position) != there and not Packs.walks_straight(world.map, global_position, to):
		if _route.is_empty() or there != _route_to or _route_left <= 0.0:
			_route = plan(Packs.cell_of(global_position), there)
			_route_to = there
			_route_left = ROUTE_EVERY
			if _route.is_empty():
				come_up()
				return
			# Not back to the middle of the cell he stands in.
			if _route.size() > 1:
				_route.remove_at(0)
		while _route.size() > 1 and global_position.distance_to(Packs.middle(_route[0])) < 3.0:
			_route.remove_at(0)
		step = Packs.middle(_route[0])
	else:
		_route.clear()
	var from := global_position
	global_position = global_position.move_toward(step, speed * delta)
	var moved := global_position - from
	if moved.length() > 0.01:
		facing = Gait.steer(facing, moved)
		gait.walk(facing, moved.length(), delta)
	else:
		_stand(delta)


## The ground he walks on has shut or opened as he stood there (MapData.shut):
## his way is looked for again, as a foe's is (EnemyRoute.ground_changed).
func ground_changed() -> void:
	_grid = null
	_route.clear()


func plan(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	var area := Packs.route_area(from, to, EnemyRoute.ROUTE_MARGIN)
	if _grid == null or _grid_map != world.map or not _grid.region.encloses(area.intersection(Rect2i(Vector2i.ZERO, world.map.size))):
		_grid = Packs.route_grid(world.map, area.grow(EnemyRoute.ROUTE_SLACK))
		_grid_map = world.map
	return Packs.route(_grid, from, to)


# --- Fighting -----------------------------------------------------------------

## The hero struck a foe for `took`: he is in it with them a while.
func hero_fights(took: int, _foe: Enemy = null) -> void:
	_hero_fought = GameClock.played()
	hero_dealt += took


## How many times over the hero's blow on `foe` counts with him there, one of
## their own hand or a field's; and whether `foe` lets them by for him: the
## lion's (features/pet/kinds/lion.gd).
func backs(_foe: Enemy, _by_hand: bool) -> float:
	return 1.0


func awes(_foe: Enemy) -> bool:
	return false


## Whether a foe he strikes turns on him, and what his blow sounds like.
func minded() -> bool:
	return true


func thud() -> String:
	return "cheese_thud"


## A last-instant roll (`foe` null: the nearest hunting them, a named one
## too, as it has just missed) or a finisher on `foe` opens it: rimmed in gold
## as the hero is while a counter-blow waits, a wheel hanging over its head,
## and he runs in with the heavy one.
func call_on(foe: Enemy) -> void:
	var now := GameClock.played()
	if down() or now < _next_call:
		return
	if foe == null:
		foe = _nearest(world.player.global_position, _there)
	elif not _fights(foe):
		foe = null
	if foe == null:
		return
	_next_call = now + CALL_EVERY
	_hero_fought = now
	_opened = foe.get_instance_id()
	_open_until = now + OPEN_SECONDS
	Sound.play("tell", false, 1.6)
	_close()
	var coat := foe.sprite.material as ShaderMaterial
	_rim = coat.get_shader_parameter("outline")
	coat.set_shader_parameter("outline", UiStyle.GOLD)
	_cue = Sprite2D.new()
	_cue.texture = _wheel.texture
	_cue.scale = Vector2.ONE * WHEEL
	# Over its level and its name, where they stand now.
	var top := foe.drawing.bar_at
	for words in foe.drawing.labels():
		top = minf(top, words.position.y - foe.global_position.y)
	var over := Vector2(0, roundf(top - CUE_CLEAR))
	_cue.position = over
	_cue.z_as_relative = false
	_cue.z_index = Foes.OVER_TAGS
	Lights.unshade(_cue)
	foe.add_child(_cue)
	if not GameState.settings.reduce_motion:
		var bob := _cue.create_tween().set_loops()
		bob.tween_property(_cue, "position", over - Vector2(0, 3), 0.15).set_ease(Tween.EASE_OUT)
		bob.tween_property(_cue, "position", over, 0.15).set_ease(Tween.EASE_IN)


## The opening over, struck or missed: the wheel and the rim gone from it (a
## guard raised since keeps its own).
func _close() -> void:
	if is_instance_valid(_cue):
		var foe := _cue.get_parent() as Enemy
		var coat := foe.sprite.material as ShaderMaterial
		if coat.get_shader_parameter("outline") == UiStyle.GOLD:
			coat.set_shader_parameter("outline", _rim)
		_cue.queue_free()
	_cue = null


## A foe hunting them, near and there to be struck.
func _there(foe: Enemy) -> bool:
	return foe.hunting and not foe.dying and not foe.faded and foe.state != EnemyState.PILE and not foe.is_queued_for_deletion() \
			and foe.global_position.distance_to(world.player.global_position) <= KEEPS_WITHIN


## One he goes in on.
func _fights(foe: Enemy) -> bool:
	return _there(foe) and foe.lets_in()


func _nearest(to: Vector2, which: Callable) -> Enemy:
	var best: Enemy = null
	for foe: Enemy in get_tree().get_nodes_in_group("mobs"):
		if which.call(foe) and (best == null or foe.global_position.distance_to(to) < best.global_position.distance_to(to)):
			best = foe
	return best


## The one opened for him, else the one he is at, else the nearest; nobody
## once the hero has left off fighting, or has fallen.
func _pick_foe() -> Enemy:
	var now := GameClock.played()
	if _opened != 0:
		var open := instance_from_id(_opened) as Enemy
		if now < _open_until and open != null and _there(open):
			return open
		_opened = 0
		_close()
	if now - _hero_fought > HELPS_SECONDS or world.player.dead:
		return null
	var at := instance_from_id(foe_id) as Enemy
	if at == null or not _fights(at):
		at = _nearest(global_position, _fights)
		foe_id = at.get_instance_id() if at != null else 0
	return at


## Waiting on a named foe that hasn't missed the hero yet: behind them, out
## of a swing at them. False with none to wait on, or no room there.
func _hold_back(delta: float) -> bool:
	var foe := _nearest(global_position, _there)
	if foe == null or foe.lets_in() or world.player.dead:
		_waited = 0.0
		return false
	if GameClock.played() - _hero_fought <= HELPS_SECONDS:
		_waited += delta
	if _waited > HELD_OFF:
		GameState.mark_seen(Company.SAID % "held_off")
	var hero := world.player.global_position
	var back := hero + foe.global_position.direction_to(hero) * BACK
	if not Packs.walks_straight(world.map, Packs.off_the_wall(world.map, hero), back):
		return false
	if global_position.distance_to(back) > 3.0:
		walk_to(back, HURRY, delta)
	else:
		_stand(delta)
	return true


## Up to its side, and the wheel up once he is there and has his breath back.
func _fight(foe: Enemy, delta: float) -> void:
	var at := foe.global_position
	var reach := Enemy.body_of(foe.fighter).x / 2.0 + REACH
	var opened := _opened != 0
	var spot := _flank(at, reach)
	var near := global_position.distance_to(at) <= reach + 3.0
	# On the hero's toes he makes room first, but for an opened foe.
	if not near or (not opened and global_position.distance_to(world.player.global_position) < TOES and global_position.distance_to(spot) > 3.0):
		walk_to(spot, RUSH if opened else HURRY, delta)
		if global_position.distance_to(at) > reach + 3.0:
			return
	elif gait.rest(delta) or not gait.walking:
		facing = Gait.dir_of(at - global_position)
		play("idle")
	if opened or GameClock.played() >= _next_blow:
		_raise(foe, opened)


## The side of a foe at `at` nearest him, over open ground from it, or the
## foe itself where it has none.
func _flank(at: Vector2, reach: float) -> Vector2:
	var toward := at.direction_to(world.player.global_position)
	if toward == Vector2.ZERO:
		toward = Vector2.DOWN
	var spots: Array[Vector2] = [at + toward.rotated(BESIDE) * reach, at + toward.rotated(-BESIDE) * reach]
	spots.sort_custom(func(a: Vector2, b: Vector2) -> bool: return global_position.distance_to(a) < global_position.distance_to(b))
	for spot in spots:
		if Packs.walks_straight(world.map, at, spot):
			return spot
	return at


## The wheel goes up over his head: the tell, higher and longer for a heavy.
func _raise(foe: Enemy, heavy: bool) -> void:
	foe_id = foe.get_instance_id()
	_heavy = heavy
	_wind = WIND_UP
	facing = Gait.dir_of(foe.global_position - global_position)
	gait.halt()
	sprite.skew = 0.0
	sprite.animation = Figures.pick(sprite.sprite_frames, "attack", facing)
	sprite.pause()
	sprite.frame = 0
	_wheel.visible = true
	_wheel.position = HEAVY_UP if heavy else WHEEL_UP
	_wheel.scale = Vector2.ONE * (HEAVY_WHEEL if heavy else WHEEL)


func _bring_down(delta: float) -> void:
	_wind -= delta
	var foe := instance_from_id(foe_id) as Enemy
	if _wind > 0.0:
		# On its heels while the wheel is up: a shove would lose him the blow.
		if foe != null and not foe.dying:
			var reach := Enemy.body_of(foe.fighter).x / 2.0 + REACH
			var gap := foe.global_position - global_position
			if gap.length() > reach:
				global_position += gap.normalized() * minf(PACE * delta, gap.length() - reach)
		return
	_wind = -1.0
	_next_blow = GameClock.played() + EVERY - WIND_UP
	sprite.frame = sprite.sprite_frames.get_frame_count(sprite.animation) - 1
	_wheel.position = WHEEL_DOWN + Vector2(Gait.VECTORS[facing]) * 9.0
	var gone := _wheel.create_tween()
	gone.tween_interval(0.12)
	gone.tween_callback(func() -> void: _wheel.visible = _wind >= 0.0 or down())
	# A named foe that struck the hero under it calls the blow off.
	if foe == null or not (_there(foe) if _heavy else _fights(foe)):
		return
	_strike(foe)


func _strike(foe: Enemy) -> void:
	if not foe.named.is_empty():
		_waited = 0.0
	var had := int(foe.fighter["hp"])
	var raw := HeroRules.attack(GameState.hero, GameState.pack) * SHARE * (HEAVY if _heavy else 1.0)
	if _heavy:
		together += 1
		_opened = 0
		_close()
		world.fx.float_text(Text.t("Together!"), global_position + Player.OVER, UiStyle.GOLD, true, self)
		Sound.play("strike")
		world.fx.dust(foe.global_position)
		world.camera_rig.hit_stop(Juice.STOP)
	foe.wounds.take_help(HeroRules.beside(raw, int(foe.fighter["defense"]), GameState.hero, GameState.pack, GameState.roll), self, _heavy)
	dealt += maxi(0, had - int(foe.fighter["hp"]))


# --- Struck, sitting, up again --------------------------------------------------

## A foe's blow (Fought.hurt): what it took. Nothing while he sits or in the
## half-second after one, as the hero's grace is.
func take_hit(damage: int) -> int:
	var now := GameClock.played()
	if down() or now < _safe_until:
		return 0
	_safe_until = now + GRACE
	var took := mini(hp, damage)
	hp -= took
	Juice.flash(sprite)
	world.fx.float_number(damage, global_position + Player.OVER, HURT, false, self)
	Sound.play("hit_blunt")
	if hp == 0:
		_sit_down()
	return took


## Down on the ground, the wheel beside him: the villagers are drawn only
## standing, so he is his own figure with its legs folded away, as a wader's
## are under the water (fighter.gdshader's `wade`).
func _sit_down() -> void:
	falls += 1
	_down_left = SITS_SECONDS
	_wind = -1.0
	_opened = 0
	_close()
	gait.halt()
	facing = "down"
	play("idle")
	sprite.skew = 0.0
	_fold(SEAT)
	_wheel.visible = true
	_wheel.scale = Vector2.ONE * WHEEL
	_wheel.position = Vector2(11, 0)
	world.fx.dust(global_position)


## Up on his feet with at least the share `with` of his health.
func get_up(with: float) -> void:
	_down_left = 0.0
	hp = maxi(hp, roundi(most() * with))
	_fold(0)
	_wheel.visible = false
	_safe_until = GameClock.played() + GRACE


func _fold(rows: int) -> void:
	var coat := sprite.material as ShaderMaterial
	coat.set_shader_parameter("wade", float(rows))
	coat.set_shader_parameter("wade_lip", LEGS)
	coat.set_shader_parameter("wade_foot", Wading.foot(sprite))


## Whether the hero stands near enough to give him a hand up.
func in_hand() -> bool:
	return down() and global_position.distance_to(world.player.global_position) <= HAND


## The hero's hand (E): up at once.
func helped() -> void:
	hands += 1
	Sound.play("equip")
	get_up(UP_WITH)


## Where he is drawn, head to feet, for the E plate and his words.
func figure() -> Rect2:
	var top := Ink.crown(sprite.sprite_frames, ["idle_down"], sprite.position) + (SEAT if down() else 0)
	return Rect2(global_position + Vector2(-Npc.FIGURE_WIDE / 2.0, top), Vector2(Npc.FIGURE_WIDE, FigureArt.GROUND - top))


func play(anim: String) -> void:
	gait.halt()
	var wanted := Figures.pick(sprite.sprite_frames, anim, facing)
	if sprite.animation != wanted or not sprite.is_playing():
		sprite.play(wanted)

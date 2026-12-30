class_name Summoned
extends Pet
## areas: combat field dungeon
## One who comes when a skill calls (its `summon`): the ranger's wolves and the
## great bear, the necromancer's old soldiers and the bone giant (summons.json).
## It goes about the hero as their animal does (Pet), but further out, and
## fights what they fight, first a foe none of the others is on, by the
## strength of the skill's own stat (Skills.summon_power). It stays as long as
## the skill says and goes as it came; sooner when it is called again, when it
## is struck once too often, when the hero falls or takes a door, or as a
## story's night begins. Nobody dies of it: a beast goes home, bones lie down
## again.

## How far out from the hero each has its place, and which way from straight
## behind them (degrees), in the order they are taken: on both sides first,
## past the animal's own place and the companion's.
const OUT := 46.0
const WAYS := [65.0, -65.0, 115.0, -115.0, 0.0, 180.0]
## With no open ground there, any other way round, then nearer.
const ELSEWHERE := [90.0, -90.0, 30.0, -30.0, 150.0, -150.0]
const NEARER := [1.0, 0.65, 0.4]
## A foe one of the others is on counts as so much further off.
const EACH_ITS_OWN := 3.0 * MapView.TILE
## The more of them there are, the less room each has to strike: so much less
## for every other one. One takes about a quarter of a fight off the hero, the
## most a hero can call some two fifths.
const ROOM := 0.4
## A great one's blow does this much of itself to whoever stands by its foe.
const GLANCES := 0.5
## The rim of light round its feet: so far out past its shadow, and how strong.
const RIM_OUT := Vector2i(4, 2)
const RIM_ALPHA := 0.75
## What it leaves free round the hero, past its own body: it goes round them,
## never through, and no blow is worth standing on their toes.
const HEROS_ROOM := 14.0
## Struck, how long it winces.
const WINCES_S := 0.25
## How far above or below a foe's middle it still strikes it from its side.
const BESIDE_ROWS := 18.0
## Going: how far off a beast trots, how fast, and how long it is seen to.
const TROTS := 5.0 * MapView.TILE
const TROTS_S := 0.8
## A great one's blow: how the ground shakes under it.
const SHAKES := 2.0
const SHAKES_FOR := 0.15

## Its row of summons.json, the skill that called it, and that skill's key.
var row := {}
var skill := {}
var key := ""
## Till when it stays, and how long that was.
var until := 0.0
var lasts := 1.0
## Which of WAYS is its place.
var way := 0
## Whether it came on a story's night.
var _night := false
var _leaves := false
var _share := 1.0
var _off_to := NOWHERE


## One more called by `skill`, come up beside `hero`: `who` of summons.json, or
## the `row` it brings itself (the fox's tails).
static func come(by: Dictionary, hero: Player) -> Summoned:
	var one := Summoned.new()
	one.world = hero.world
	one.skill = by
	one.key = String(by.get("key", ""))
	one.row = by["summon"]["row"] if by["summon"].has("row") else Catalog.one(Text.doc("summons")["kinds"], by["summon"]["who"])
	one.lasts = Skills.summon_seconds(GameState.hero, GameState.pack, by)
	one.until = GameClock.played() + one.lasts
	while hero.lasting.called.any(func(other: Summoned) -> bool: return other.way == one.way):
		one.way += 1
	one._night = _story_night()
	hero.world.actors.add_child(one)
	one.come_up()
	# The call is the hero's own first blow: they go in at once.
	one._hero_fought = GameClock.played()
	return one


static func _story_night() -> bool:
	return GameState.progression.bells != Bells.NONE or GameState.progression.prologue != Prologue.DONE


## Asked on every arrival and each second: through a door, or into a story's
## night, they don't follow.
static func keep(on: World, placed := false) -> void:
	for one: Summoned in on.player.lasting.called.duplicate():
		if placed or one._night != _story_night():
			on.player.lasting.called.erase(one)
			one.queue_free()


func _ready() -> void:
	add_child(NightShadowsLayer.occluder_of(NightShadows.FEET, NightShadows.FOLK))
	id = row["id"]
	called = id
	fights = row["fights"]
	_draw_as({"sheet": row["sheet"], "family": FigureArt.FAMILY})
	add_child(_light_round())
	move_child(get_child(-1), 0)
	hp = most()


## A rim of its caller's light round its shadow, a pixel wide: whose side it is
## on, at a glance, in any crowd and in the dark.
func _light_round() -> Sprite2D:
	var size := Vector2i(_shadow.texture.get_size()) + RIM_OUT * 2
	var image := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	var within := func(x: int, y: int) -> bool:
		return ((Vector2(x, y) + Vector2(0.5, 0.5)) / Vector2(size) * 2.0 - Vector2.ONE).length_squared() <= 1.0
	for y in size.y:
		for x in size.x:
			if within.call(x, y) and not (within.call(x - 1, y) and within.call(x + 1, y) and within.call(x, y - 1) and within.call(x, y + 1)):
				image.set_pixel(x, y, Color(Color(String(row["light"])), RIM_ALPHA))
	var rim := Sprite2D.new()
	rim.texture = ImageTexture.create_from_image(image)
	rim.position = _shadow.position
	rim.z_as_relative = false
	Lights.unshade(rim)
	return rim


## Up out of the ground, or out of the trees, the first time; then as the
## animal comes back to the hero's side.
func _appear() -> void:
	if _hero_fought > 0.0 or GameState.settings.reduce_motion or not sprite.sprite_frames.has_animation("rise_right"):
		super()
		return
	facing = "right" if world.player.facing.x >= 0.0 else "left"
	play("rise")
	_held = _seconds_of(sprite.animation)


func _seconds_of(anim: StringName) -> float:
	var frames := sprite.sprite_frames
	var shares := 0.0
	for nth in frames.get_frame_count(anim):
		shares += frames.get_frame_duration(anim, nth)
	return shares / frames.get_animation_speed(anim)


## The share (1 to 0) of its stay still to come.
func left() -> float:
	return clampf((until - GameClock.played()) / lasts, 0.0, 1.0)


## Its time over, or enough of it: off among the trees, or down into the ground.
func leave() -> void:
	if _leaves:
		return
	_leaves = true
	_wind = -1.0
	world.player.lasting.called.erase(self)
	if GameState.settings.reduce_motion or not is_inside_tree():
		queue_free()
		return
	var off := create_tween()
	if row["leaves"] == "trots":
		_off_to = _way_off()
		off.tween_interval(TROTS_S)
	else:
		play("death")
		off.tween_interval(_seconds_of(sprite.animation))
	off.tween_property(self, "modulate:a", 0.0, FADES_S)
	off.tween_callback(queue_free)


## Where it trots off to: away from the hero, as straight as the ground lets it.
func _way_off() -> Vector2:
	var away := world.player.global_position.direction_to(global_position)
	for turn: float in [0.0, 0.5, -0.5, 1.0, -1.0, 1.6, -1.6, 2.4, -2.4, PI]:
		var spot := global_position + away.rotated(turn) * TROTS
		if away != Vector2.ZERO and Packs.walks_straight(world.map, global_position, spot):
			return spot
	return global_position


func _physics_process(delta: float) -> void:
	if _leaves:
		if _off_to != NOWHERE:
			_walk_to(_off_to, HURRY, delta)
		return
	if GameClock.played() >= until:
		leave()
		return
	super(delta)
	if not _leaves and _held <= 0.0:
		_make_room(delta)


# --- Walking ------------------------------------------------------------------

func _walk_to(to: Vector2, speed: float, delta: float) -> void:
	super(to, speed * float(row["pace"]), delta)


## Its own place in the ring round the hero, else the first open one after it,
## nearer in where the ground is narrow.
func _place(hero: Vector2) -> Vector2:
	for nearer: float in NEARER:
		for nth in WAYS.size() + ELSEWHERE.size():
			var round_by: float = WAYS[(way + nth) % WAYS.size()] if nth < WAYS.size() else ELSEWHERE[nth - WAYS.size()]
			var spot := hero - _ahead.rotated(deg_to_rad(round_by)) * maxf(OUT, near) * nearer
			if not world.map.portals.has(Packs.cell_of(spot)) and Packs.walks_straight(world.map, hero, spot):
				return spot
	return hero + Vector2(0, -1)


## It never sits: it hasn't long.
func _stand(delta: float) -> void:
	_quiet = 0.0
	super(delta)


## Off the others' feet, and faster than it walks off the hero's.
func _make_room(delta: float) -> void:
	var off := Vector2.ZERO
	for other in world.friends():
		var gap := global_position - other.global_position
		var room := half * 0.8 + ((other as Pet).half * 0.8 if other is Pet else 7.0)
		if other != self and gap.length() < room:
			off += (gap if gap != Vector2.ZERO else Vector2.RIGHT.rotated(way)).normalized() * (1.0 - gap.length() / room)
	var out := global_position - world.player.global_position
	if _on_the_hero(global_position):
		off = (out if out != Vector2.ZERO else Vector2.UP).normalized() * 1.6 + off.limit_length(0.5)
	var to := global_position + off.limit_length(1.6) * PACE * delta
	if off != Vector2.ZERO and Packs.walks_straight(world.map, global_position, to):
		global_position = to


# --- Fighting -----------------------------------------------------------------

## The foe it is at, else the nearest the hero that none of the others is on;
## nobody once they have left off fighting.
func _pick_foe() -> Enemy:
	if GameClock.played() - _hero_fought > HELPS_SECONDS or world.player.dead:
		return null
	var at := instance_from_id(foe_id) as Enemy
	if at == null or not _fights(at):
		at = null
		var least := INF
		for foe: Enemy in get_tree().get_nodes_in_group("mobs"):
			if not _fights(foe):
				continue
			var far := foe.global_position.distance_to(world.player.global_position)
			for other in world.player.lasting.called:
				far += EACH_ITS_OWN if other != self and other.foe_id == foe.get_instance_id() else 0.0
			if far < least:
				least = far
				at = foe
	foe_id = at.get_instance_id() if at != null else 0
	return at


func _on_the_hero(spot: Vector2) -> bool:
	return spot.distance_to(world.player.global_position) < half * 0.8 + HEROS_ROOM


func _at_side(at: Vector2, reach: float) -> bool:
	return not _on_the_hero(global_position) and absf(at.x - global_position.x) <= reach + 3.0 and absf(at.y - global_position.y) <= BESIDE_ROWS


## The place at its foe's side, or a little above or below it, nearest it that
## nobody else is at.
func _flank(at: Vector2, reach: float) -> Vector2:
	var best := at
	var least := INF
	for off: Vector2 in [Vector2(reach, 1), Vector2(-reach, 1), Vector2(reach * 0.75, 15), Vector2(-reach * 0.75, 15), Vector2(reach * 0.75, -13), Vector2(-reach * 0.75, -13)]:
		var spot := at + off
		var cost := global_position.distance_to(spot) + (6.0 * MapView.TILE if _on_the_hero(spot) else 0.0)
		for other in world.friends():
			if other != self and other.global_position.distance_to(spot) < half:
				cost += 4.0 * MapView.TILE
		if cost < least and Packs.walks_straight(world.map, at, spot):
			least = cost
			best = spot
	return best


func _raise(foe: Enemy, heavy: bool) -> void:
	super(foe, heavy)
	_wind = float(fights["drawn"])


## A great one's shakes the ground: whoever stands near the foe it strikes has
## half of it.
func _land(on: int, _counts := 1.0) -> void:
	var foe := instance_from_id(on) as Enemy
	var wide := float(row["wide"])
	var was := dealt
	if wide > 0.0 and foe != null:
		world.camera_rig.shake(SHAKES, SHAKES_FOR)
		world.fx.dust(foe.global_position)
		_share = GLANCES
		for other: Enemy in get_tree().get_nodes_in_group("mobs"):
			if other != foe and other.global_position.distance_to(foe.global_position) <= wide:
				super(other.get_instance_id())
		_share = 1.0
	super(on)
	world.player.lasting.helped += dealt - was


func blow_on(foe: Enemy) -> int:
	var raw := Skills.summon_power(GameState.hero, GameState.pack, skill) * float(fights["blow"]) * _share / (1.0 + ROOM * maxi(0, world.player.lasting.called.size() - 1))
	return HeroRules.beside(raw, int(foe.fighter["defense"]), GameState.hero, GameState.pack, GameState.roll)


func hero_fights(took: int, foe: Enemy = null) -> void:
	super(took, foe)
	# Told to each of them: counted once.
	if world.player.lasting.called[0] == self:
		world.player.lasting.beside += took


func thud() -> String:
	return row["thud"]


## The tricks are the hero's own animal's.
func _knows(_trick: String) -> bool:
	return false


func _say() -> void:
	var voice := Sound.voice_for(String(row["voice"]), "attack", "whiff")
	Sound.play(voice, true, 1.0, VOICE_DB)


# --- Struck -------------------------------------------------------------------

## Nobody's to strike once it is on its way.
func down() -> bool:
	return _leaves


func take_hit(damage: int) -> int:
	var took := super(damage)
	if took > 0 and not _leaves and _wind < 0.0 and _held <= 0.0:
		play("hurt")
		_held = WINCES_S
	return took


func _sit_down() -> void:
	falls += 1
	leave()

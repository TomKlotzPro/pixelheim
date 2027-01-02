extends Winged
## areas: combat town field dungeon
## The owl: it goes by the air, low from one place to the next, its shadow on the
## ground under it, and only once the hero is well away. When they stop it settles
## on a post, a fence or a barrel near them, or beside them, and looks round at
## them. In a fight it is up at their side; it comes over the foe they struck,
## draws its wings back, falls on it claws first, goes through and is up again on
## the other side. What it alone does is its tricks (pets.json), one an age. From
## the third there is a moon in its tail, which shines on it, and the last one's
## feathers come off as sparks.

## How high it flies from place to place, and in a fight, at each age; how fast it
## climbs and comes down, and how high its claws are when they strike.
const LOW: Array[float] = [4.0, 8.0, 10.0, 11.0, 12.0]
const HIGH: Array[float] = [13.0, 20.0, 24.0, 26.0, 28.0]
const CLIMBS := 90.0
const CLAWS := 5.0
## How far off its foe it draws its wings back, how long it takes to fall on it, and
## to be up again so far past it.
const STOOPS := 30.0
const FALLS_S := 0.13
const CLEARS_S := 0.24
const CLEARS := 30.0
## How far its place gets from it before it opens its wings, how near the hero what
## it perches on stands, and how far they go before it leaves that.
const LEAVES := 2.5 * MapView.TILE
const PERCH_NEAR := 3.0 * MapView.TILE
const PERCH_LEFT := 5.0 * MapView.TILE
## What it perches on, by the kinds of what stands about (MapProps, Routes).
const PERCHES := ["fence", "barrel", "crate", "lamp", "signpost"]
## `night_eyes`: how far it lets the hero see, in a paler light than any lamp's, and
## how well, under the sky and under the ground (wider than a lantern, and softer).
## `silent_wings`: by night a foe sees them from this share of its way; and how long
## before that is said again. `point_out`: for how long. `feather_storm`: so many
## foes, no further than this from the first, those after it taking a share of its
## blow; the feathers it leaves in the air, by its coat.
## shortcut: the light is one more than test_night_light's MOVING counts, so two spells
## landing at once where the most lamps are can leave one lamp out for that moment;
## count it there, and thin those lamps out, if it is ever seen.
const SEES := 210.0
const MOONLIT := Color(0.74, 0.84, 1.0)
const SEES_WELL := Vector2(0.28, 0.46)
const UNSEEN := 0.6
const HUSH_EVERY := 12.0
const HUSH := Color(0.75, 0.86, 1.0)
const POINTS_S := 5.0
const STORM := 3
const STORM_NEAR := 4.0 * MapView.TILE
const STORM_BLOW := 0.7
const PLUMAGE := {"brown": Color("8a5a34"), "snowy": Color("e6e2da"), "ash": Color("8d93a1")}
const FEATHERS := 5
const FEATHER := [
	".....LL",
	"...LLFo",
	"..LFFS.",
	".LFFS..",
	".FSSo..",
	"o......",
]

## How high it is, its shadow left on the ground; and its sprite on the ground.
var _high := 0.0:
	set(to):
		_high = to
		sprite.position.y = _ground - to
var _ground := 0.0
## Its way through whom it strikes and up again, while it lasts.
var _pass: Tween
## What it is perched on, or on its way to: where it stands for it and how high
## ({at, high}); {} on the ground.
var _perch := {}
var _sees: PointLight2D
var _next_hush := 0.0


static func adorn(drawn: AnimatedSprite2D, at_age: int, _at_coat: String) -> Node2D:
	if at_age < Pets.AGES - 2:
		return null
	var moon := Moonlit.new()
	moon.sheds = at_age == Pets.AGES - 1
	moon.over = Vector2(-20, -30) if moon.sheds else Vector2(-17, -20)
	drawn.add_child(moon)
	Lights.unshade(moon)
	return moon


func _draw_as(art: Dictionary) -> void:
	super(art)
	_ground = sprite.position.y
	_high = _high


## Its head as it stands: as it goes, the end of it is a wing.
func _portrait(_going_right: AtlasTexture) -> Texture2D:
	return super(sprite.sprite_frames.get_frame_texture("idle_right", 0) as AtlasTexture)


func wear(at_age: int) -> void:
	super(at_age)
	if _sees == null and _knows("night_eyes"):
		_sees = Lights.make(Vector2.ZERO, SEES, MOONLIT, SEES_WELL.x)
		add_child(_sees)


func come_up() -> void:
	_let_go()
	_high = 0.0
	if _sees != null:
		_sees.set_meta("energy", SEES_WELL.y if Lights.underground(world.map) else SEES_WELL.x)
	super()


func _physics_process(delta: float) -> void:
	var hero := world.player.global_position
	if not _perch.is_empty() and (hero.distance_to(_perch["at"]) > PERCH_LEFT or world.foes.in_fight(Foes.CALM_S)):
		_perch = {}
	super(delta)
	if _sees != null:
		_sees.position = hero - global_position
	_shadow.visible = _perch.is_empty() or _going


func _climb(delta: float) -> void:
	if _pass == null or not _pass.is_running():
		_high = move_toward(_high, _height(), CLIMBS * delta)


## How high it wants to be: on what it is perched on once it is there, and a
## little over it on the way.
func _height() -> float:
	if down():
		return 0.0
	if _aloft:
		return HIGH[age]
	var top: float = _perch.get("high", 0.0)
	return maxf(LOW[age], top + 3.0) if _going else top


# --- From place to place --------------------------------------------------------

func _follow(delta: float) -> void:
	var settled := not _going and not _aloft and _perch.is_empty() and _by_bed == NO_CELL
	if settled and global_position.distance_to(_place(world.player.global_position)) < LEAVES:
		_stand(delta)
	else:
		super(delta)


func _place(hero: Vector2) -> Vector2:
	return super(hero) if _perch.is_empty() else _perch["at"]


## Straight to what it perches on, and from it, where nobody walks.
func walk_to(to: Vector2, speed: float, delta: float) -> void:
	if _perch.is_empty() and world.map.is_walkable(Packs.cell_of(global_position)):
		super(to, speed, delta)
	else:
		_fly_to(to, speed, delta)


## Down, then still but for its head, its front to the hero; and awake all night.
func _stand(delta: float) -> void:
	if not _aloft:
		if _high > _height() + 0.5:
			play("fly")
			return
		facing = Gait.dir_of(world.player.global_position - global_position)
		_look_left = LOOKS.y
		_quiet = maxf(_quiet, SITS_AFTER)
		if _by_bed == NO_CELL and DayNight.is_night(GameState.world.steps):
			_quiet = minf(_quiet, SLEEPS_AFTER - delta)
	super(delta)


## The hero has stopped: up on the nearest thing to them that has a top.
func _nose_about() -> void:
	var hero := world.player.global_position
	if world.view == null or not _perch.is_empty() or _by_bed != NO_CELL:
		return
	var least := PERCH_NEAR
	for prop: Dictionary in world.view.outdoor_props["props"] + world.view.routes["pieces"]:
		var off := hero.distance_to(Packs.middle(prop["cell"]))
		if off < least and prop["kind"] in PERCHES:
			var stood := _on_top(prop)
			if not stood.is_empty():
				least = off
				_perch = stood
	_going = _going or not _perch.is_empty()


## Where it stands to be on `prop` as it is drawn, in front of it, and how high.
func _on_top(prop: Dictionary) -> Dictionary:
	var art: String = prop["kind"]
	if prop.has("foot"):
		art = PropsLayer.look_of(world.view, prop)
		art = LampArt.LOOKS[art] if prop["kind"] == "lamp" else art
	if not WorldArt.has("things", art):
		return {}
	art = PropsLayer.in_snow(world.view, prop["cell"], art)
	var foot := WorldArt.foot("things", art)
	var ink := Ink.pixels(WorldArt.texture("things", art))
	var top := 0
	while top < foot.y and ink.get_pixel(int(foot.x), top).a < 0.5:
		top += 1
	var rise := MapProps.STORE_RISE if prop["kind"] in PropsLayer.STORED else 0
	return {"at": Vector2(prop["cell"] * MapView.TILE) + Vector2(MapView.TILE / 2.0, MapView.TILE + 1), "high": foot.y - top + rise + 1.0 + FigureArt.GROUND}


# --- In a fight -----------------------------------------------------------------

func _fight(foe: Enemy, delta: float) -> void:
	if GameClock.played() < _next_blow:
		_follow(delta)
	elif global_position.distance_to(foe.global_position) > STOOPS:
		walk_to(foe.global_position, SWOOPS, delta)
	else:
		_raise(foe, false)


func _stay_on(foe: Enemy, delta: float) -> void:
	if global_position.distance_to(foe.global_position) > STOOPS:
		global_position = global_position.move_toward(foe.global_position, SWOOPS * delta)


## Through its foe, and with its `feather_storm` through those about it, each as it
## comes to them, and up.
func _throw(foe: Enemy) -> void:
	if global_position.distance_to(foe.global_position) > STOOPS * 2.0:
		return
	var on: Array[Enemy] = [foe]
	if _knows("feather_storm"):
		on.append_array(foes_within(STORM_NEAR, foe.global_position).filter(func(one: Enemy) -> bool: return one != foe).slice(0, STORM - 1))
	_held = on.size() * FALLS_S + CLEARS_S
	var still: bool = GameState.settings.reduce_motion
	_pass = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	var from := global_position
	for nth in on.size():
		var at := on[nth].global_position + Vector2(0, 1)
		_pass.tween_callback(_strike_at.bind("right" if at.x > from.x else "left"))
		_pass.tween_property(self, "global_position", global_position if still else at, FALLS_S)
		_pass.parallel().tween_property(self, "_high", _high if still else CLAWS, FALLS_S).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		_pass.tween_callback(land.bind(on[nth].get_instance_id(), 1.0 if nth == 0 else STORM_BLOW))
		if on.size() > 1:
			_pass.tween_callback(_moult.bind(at))
		if nth == on.size() - 1 and not still:
			_pass.tween_property(self, "global_position", at + from.direction_to(at) * CLEARS, CLEARS_S)
			_pass.parallel().tween_property(self, "_high", HIGH[age], CLEARS_S).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		from = at


## Its claws out, from the first of the blow's pictures, for each it comes to.
func _strike_at(side: String) -> void:
	facing = side
	play("attack")
	sprite.frame = 0
	sprite.play()


func _show_hit(foe: Enemy) -> void:
	world.fx.skills.play(fights["lands"], foe, Vector2.ZERO, 1.0, Vector2.RIGHT if facing == "right" else Vector2.LEFT)


## A few of its feathers in the air at `at`, each its own way, then down (sprites:
## particles would draw from the fight's dice).
func _moult(at: Vector2) -> void:
	if GameState.settings.reduce_motion:
		return
	var tone: Color = PLUMAGE[Pets.kept(GameState.settlement, id)["coat"]]
	var feather := ImageTexture.create_from_image(Marks.lettered(FEATHER, {"L": tone.lightened(0.3), "F": tone, "S": tone.darkened(0.35), "o": tone.darkened(0.6)}))
	for nth in FEATHERS:
		var one := Sprite2D.new()
		one.texture = feather
		one.material = sprite.material
		one.flip_h = nth % 2 == 1
		one.position = at - Vector2(0, 10)
		one.z_index = 2
		get_parent().add_child(one)
		var falls := one.create_tween()
		falls.tween_property(one, "position", one.position + Vector2.from_angle(TAU * (nth + 0.3) / FEATHERS) * Vector2(26, 16), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		falls.tween_property(one, "position:y", 16.0, 0.6).as_relative()
		falls.parallel().tween_property(one, "modulate:a", 0.0, 0.2).set_delay(0.4)
		falls.tween_callback(one.queue_free)


func _sit_down() -> void:
	_let_go()
	super()
	_shine()


func get_up(with: float) -> void:
	super(with)
	_shine()


## Off its perch, and its blow left there.
func _let_go() -> void:
	_perch = {}
	if _pass != null:
		_pass.kill()


## What it lets the hero see by, out while it is down.
func _shine() -> void:
	if _sees != null:
		_sees.set_meta("unlit", down())


# --- Its tricks -----------------------------------------------------------------

## By night a foe sees the hero only from nearer (`silent_wings`), and it says so.
func hushes(at: Vector2) -> bool:
	if down() or not _knows("silent_wings") or not DayNight.is_night(GameState.world.steps) \
			or at.distance_to(world.player.global_position) <= Packs.tiles("noticeTiles") * UNSEEN:
		return false
	if GameClock.played() >= _next_hush:
		world.fx.float_text(Text.t("hush"), global_position + Vector2(0, head_y()), HUSH)
	_next_hush = GameClock.played() + HUSH_EVERY
	return true


func _leaves_on(foe: Enemy, _takes: int, _first: bool) -> void:
	if not _knows("point_out"):
		return
	foe.wounds.pointed_until = GameClock.played() + POINTS_S
	if foe.get_node_or_null("beak") == null:
		foe.add_child(Beak.new())


## What the hero learns more by it (`wisdom`), over its head.
func sent_for(foe: Enemy) -> void:
	if not _knows("wisdom"):
		return
	var more := roundi(Bestiary.xp_for(foe.fighter, GameState.hero.level) * Pets.WISDOM)
	if more > 0:
		world.fx.float_text("+" + Text.t("%d XP") % more, global_position + Vector2(0, head_y()), WorldFx.GAIN_TONES["xp"])


## The beak over a foe it has pointed out, while the hero's blows count for more on
## it.
class Beak extends Sprite2D:
	const ART := [
		".ooooo..",
		"oLLFFSo.",
		"oLFFFSSo",
		"oLFFFSSo",
		".oLFFSo.",
		"..oLFSo.",
		"..oLFo..",
		"..oSo...",
		"...o....",
	]
	const INKS := {"o": UiStyle.NIGHT, "L": UiStyle.BRASS_LIGHT, "F": UiStyle.GOLD, "S": UiStyle.BRASS_DARK}
	const CLEAR := 7.0
	const BOBS := 3.0
	static var _drawn: Texture2D

	func _init() -> void:
		name = "beak"
		if _drawn == null:
			_drawn = ImageTexture.create_from_image(Marks.lettered(ART, INKS))
		texture = _drawn
		z_as_relative = false
		z_index = Foes.OVER_TAGS
		Lights.unshade(self)

	func _process(_delta: float) -> void:
		var foe := get_parent() as Enemy
		if foe.dying or GameClock.played() >= foe.wounds.pointed_until:
			queue_free()
			return
		var top := foe.drawing.bar_at
		for words in foe.drawing.labels():
			top = minf(top, words.position.y - foe.global_position.y)
		var bob := 0.0 if GameState.settings.reduce_motion else float(int(GameClock.played() * BOBS) % 2)
		position = Vector2(0, roundf(top - CLEAR - bob))


## The light of the moon in its tail, out while it is down; and what the last one
## sheds (`sheds`): a small feather now and then, a spark on its way down and out
## before it is there. With Reduce motion it sheds none.
class Moonlit extends Node2D:
	## In the air its moon comes after it, lower; its halo is so much of how far
	## the moon is from its feet.
	const FLIES := ["walk", "fly", "windup", "attack"]
	const AFTER := Vector2(1.3, 0.5)
	const SHINES := 0.85
	const TONE := Color("ffe2a0")
	const EVERY := 0.55
	const LASTS := 2.4
	const FALLS := 15.0
	const SWAYS := 4.0
	const COLD := Color("4e63ae")
	const FEATHER := ["...d", "..dc", ".cdc", ".cc.", "b..."]
	const INKS := {"b": Color("b8742f"), "c": Color("f5cd4e"), "d": Color("fdee94")}
	static var _feather: Texture2D

	var sheds := false
	## Where its moon is as it stands, from its feet.
	var over := Vector2.ZERO
	## Each that is on its way: where from its feet, and how long it has been.
	var _loose: Array[Vector3] = []
	var _was := Vector2.INF
	var _next := 0.0
	var _nth := 0

	func _init() -> void:
		show_behind_parent = true
		if _feather == null:
			_feather = ImageTexture.create_from_image(Marks.lettered(FEATHER, INKS))

	func _does() -> String:
		return (get_parent() as AnimatedSprite2D).animation

	func _physics_process(delta: float) -> void:
		var went := (global_position - _was) / global_scale if _was != Vector2.INF else Vector2.ZERO
		_was = global_position
		queue_redraw()
		if not sheds or GameState.settings.reduce_motion:
			_loose.clear()
			return
		for nth in _loose.size():
			_loose[nth] += Vector3(-went.x, FALLS * delta - went.y, delta)
		while not _loose.is_empty() and _loose[0].z > LASTS:
			_loose.pop_front()
		_next -= delta
		if _next <= 0.0 and not _does().begins_with("fallen"):
			_next = EVERY
			_nth += 1
			_loose.append(Vector3((10.0 + 6.0 * (_nth * 7 % 3)) * (1.0 if _nth % 2 == 0 else -1.0), -20.0 - 7.0 * (_nth * 5 % 4), 0.0))

	func _draw() -> void:
		var does := _does()
		if not does.begins_with("fallen"):
			var at := over * (AFTER if does.get_slice("_", 0) in FLIES else Vector2.ONE)
			_halo(Vector2(-at.x if does.ends_with("left") else at.x, at.y), over.length() * SHINES, 0.3)
		for one in _loose:
			var gone := one.z / LASTS
			var at := Vector2(one.x + SWAYS * sin(one.z * 3.0 + one.x), one.y).round()
			_halo(at, 7.0, 0.5 * (1.0 - gone))
			draw_texture(_feather, at - Vector2(2, 2), Color(Color.WHITE.lerp(COLD, gone), 1.0 - gone * gone))

	func _halo(at: Vector2, far: float, much: float) -> void:
		draw_texture_rect(Lights.soft(), Rect2(at - Vector2.ONE * far, Vector2.ONE * far * 2.0), false, Color(TONE, much))

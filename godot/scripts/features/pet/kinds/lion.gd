extends Pet
## areas: combat field dungeon rooms +town_house*
## The lion: at the foe the hero strikes, on its other side, till it falls. What
## it alone does is its tricks (pets.json), one an age; the hero at rest by the
## throne of their castle, it lies at the foot of it.

## `try_roar`: how often it roars at one foe, for how long, and how many turns
## that one hesitates.
const ROARS_EVERY := 9.0
const ROAR_S := 0.8
const HESITATES := 1
## `pride`: what the hero's blows count while it stands. `hunt`: what the next
## one counts on the foe it has just struck, and how long that waits.
const PROUD := 1.1
const TOGETHER := 1.5
const TOGETHER_S := 2.0
## `great_roar`: how far from it or the hero, for how many turns and how long its
## picture is held, once so many foes are that near or the hero has no more than
## this of their health.
const ROARS_FAR := 4.0 * MapView.TILE
const FREEZES := 2
const GREAT_S := 1.3
const CROWDED := 2
const HEAD_OUT := 0.5
const HEAD_UP := 0.5
const BADLY_HURT := 0.5
## `king`: beasts lie down for the hero from as far as they would have seen
## them, and get up once they are so much further.
const LETS_UP := 2.0 * MapView.TILE
## How far the fire of its mane shows at each age: a hearth's, then a sun's.
const GLOWS: Array[float] = [0.0, 0.0, 0.0, 36.0, 60.0]

var _glow: PointLight2D
var _next_roar := 0.0
## How many times over the hero's last blow counted, and whether this fight has
## been told of its pride.
var _backed := 1.0
var _told := false
## The beasts lying down for the hero, by id, and how each was before; and
## whether this place has been told.
var _bowed := {}
var _hailed := false


func wear(at_age: int) -> void:
	super(at_age)
	if GLOWS[age] == 0.0:
		return
	if _glow == null:
		_glow = Lights.make(Vector2.ZERO, GLOWS[age], Lights.CANDLE, Lights.CANDLE_ENERGY)
		_glow.set_meta("pulse", true)
		add_child(_glow)
	_glow.position.y = head_y() * HEAD_UP
	Lights.reach(_glow, GLOWS[age])


func come_up() -> void:
	super()
	_hailed = false


func _exit_tree() -> void:
	_close()
	_let_up(true)


func _physics_process(delta: float) -> void:
	super(delta)
	_told = _told and world.foes.in_fight(Foes.CALM_S)
	if _opened != 0 and (down() or GameClock.played() > _open_until):
		_close()
	_let_up()


# --- Its roars ------------------------------------------------------------------

func _fight(foe: Enemy, delta: float) -> void:
	if not _roars(foe):
		super(foe, delta)


## The great one, once a fight, when they are many or the hero badly hurt; else,
## now and then, at `foe` once it stands before it.
func _roars(foe: Enemy) -> bool:
	if not _spent and _knows("great_roar"):
		var about := _in_hearing()
		if about.size() >= CROWDED or (not about.is_empty() and GameState.hero.hp <= int(GameState.hero.stats["maxHp"]) * BADLY_HURT):
			_spent = true
			_roar(foe, GREAT_S, _great_roar)
			return true
	if GameClock.played() < _next_roar or not _at_side(foe.global_position, reach_of(foe)):
		return false
	_roar(foe, ROAR_S, _tried.bind(foe.get_instance_id()))
	return true


## It breathes in, and `then` out it comes, its mouth wide.
func _roar(at: Enemy, seconds: float, then: Callable) -> void:
	_next_roar = GameClock.played() + ROARS_EVERY
	_held = seconds
	facing = _side_of(at)
	play("roar")
	sprite.speed_scale = ROAR_S / seconds
	_after(seconds / 4.0, then)
	_after(seconds, func() -> void: sprite.speed_scale = 1.0)


## One foe hesitates, and no cub was ever prouder.
func _tried(at: int) -> void:
	if down():
		return
	speak()
	var foe := instance_from_id(at) as Enemy
	if foe != null and _there(foe):
		_shaken(foe, HESITATES)
	if age == 0:
		world.fx.float_text(Text.t("mrrow?"), global_position + Vector2(0, head_y()), UiStyle.CREAM, false, self)
		_after(ROAR_S * 0.75, func() -> void:
			if not down():
				glad())


## Those it reaches from where it stands and from where the hero does.
func _in_hearing() -> Array[Enemy]:
	var hero := world.player.global_position
	return foes_within(INF, hero, func(foe: Enemy) -> bool:
		return _there(foe) and minf(foe.global_position.distance_to(global_position), foe.global_position.distance_to(hero)) <= ROARS_FAR)


## A ring runs out in the dust as far as it is heard, and nobody in it moves.
func _great_roar() -> void:
	if down():
		return
	Sound.play("dragon_roar", false)
	var mouth := global_position + Vector2(half * (HEAD_OUT if facing == "right" else -HEAD_OUT), head_y() * HEAD_UP)
	world.fx.skills.play("roar", null, mouth)
	world.fx.skills.lay("ground_shakes", global_position - Vector2(0, float(ItemIcons.spell("ground_shakes")["ground"])))
	world.fx.skills.ring("thud", "", global_position, ROARS_FAR)
	world.camera_rig.shake(3.0, 0.5)
	for foe in _in_hearing():
		_shaken(foe, FREEZES)


func _shaken(foe: Enemy, turns: int) -> void:
	world.fx.skills.play("shaken", foe, Vector2.ZERO, 1.0, foe.global_position - global_position)
	foe.wounds.freeze(turns)


# --- With the hero ----------------------------------------------------------------

func _show_hit(foe: Enemy) -> void:
	world.fx.skills.play("claw", foe, Vector2.ZERO, 1.0, foe.global_position - global_position)


## The foe it has struck is rimmed in gold, as one opened for the companion is:
## the hero's next blow on it is theirs together (`hunt`).
func _leaves_on(foe: Enemy, _takes: int, _first: bool) -> void:
	if not _knows("hunt") or foe.dying:
		return
	_close()
	_opened = foe.get_instance_id()
	_open_until = GameClock.played() + TOGETHER_S
	var coat := foe.sprite.material as ShaderMaterial
	_rim = coat.get_shader_parameter("outline")
	coat.set_shader_parameter("outline", UiStyle.GOLD)


func _close() -> void:
	var foe := instance_from_id(_opened) as Enemy
	_opened = 0
	if foe == null:
		return
	var coat := foe.sprite.material as ShaderMaterial
	if coat.get_shader_parameter("outline") == UiStyle.GOLD:
		coat.set_shader_parameter("outline", _rim)


func backs(foe: Enemy, by_hand: bool) -> float:
	_backed = 1.0
	if down():
		return _backed
	if _knows("pride"):
		_backed = PROUD
		if not _told:
			_told = true
			world.fx.skills.play("prayer", world.player)
			_tells("pride")
	if by_hand and _opened == foe.get_instance_id():
		_close()
		_backed *= TOGETHER
		world.fx.skills.impact(foe, world.player.global_position, SkillFx.IMPACT_ALPHA, true)
		world.fx.float_text(Text.t("Together!"), global_position + Vector2(0, head_y()), UiStyle.GOLD, false, self)
	return _backed


## What it added to the hero's blow counts as its own (the harness's pethelped=).
func hero_fights(took: int, foe: Enemy = null) -> void:
	super(took, foe)
	var added := roundi(took * (1.0 - 1.0 / _backed))
	dealt += added
	hero_dealt -= added
	_backed = 1.0


## A trick of its own told by its name, over its head.
func _tells(trick: String) -> void:
	for one: Dictionary in Pets.tricks(id, age):
		if one["id"] == trick:
			world.fx.float_text(one["name"], global_position + Vector2(0, head_y()), UiStyle.GOLD, false, self)


# --- King of beasts -----------------------------------------------------------------

## A beast of the wilds' own packs lets the hero by: it lies down where it is,
## or stands and looks where its kind can't lie. Never a boss, nor one of a
## name, nor one a story or a wagon's road has sent.
func awes(foe: Enemy) -> bool:
	if down() or not _knows("king") or foe.boss_like or foe.spawn_id == "" or Bestiary.family_of(String(foe.fighter["id"])) != "beasts":
		return false
	if foe.at_peace() and not foe.peace.feeding and not foe.peace.asleep:
		_bowed[foe.get_instance_id()] = foe.peace.pose
		foe.peace.feeding = true
		foe.face(world.player.global_position - foe.global_position)
		foe.peace.take("lie")
		if not _hailed:
			_hailed = true
			_tells("king")
	return true


## Up again, those the hero has left behind or struck; `all` of them as it goes.
func _let_up(all := false) -> void:
	for key: int in _bowed.keys():
		var foe := instance_from_id(key) as Enemy
		if foe != null and not all and foe.at_peace() and not down() \
				and foe.global_position.distance_to(world.player.global_position) <= Packs.tiles("noticeTiles") + LETS_UP:
			continue
		if foe != null and not foe.dying:
			foe.peace.feeding = false
			foe.peace.take(_bowed[key] if foe.at_peace() else "idle")
		_bowed.erase(key)


# --- At the foot of the throne ------------------------------------------------------

## The throne's foot, near it, on the side the hero isn't; a bed's elsewhere.
func _bed_foot(within: int) -> Vector2i:
	var throne := RoomArt.in_hall(world, "throne")
	var here := Packs.cell_of(world.player.global_position)
	if not throne.grow(within).has_point(here):
		return super(within)
	for foot: Vector2i in [Vector2i(throne.position.x - 1, throne.end.y + 1), throne.end + Vector2i.DOWN]:
		if foot != here and world.map.is_walkable(foot):
			return foot
	return NO_CELL


## A grown one keeps its head up there, and its eyes on whoever comes.
func play(anim: String) -> void:
	if anim == "sleep" and age > 1 and _by_bed != NO_CELL:
		var throne := RoomArt.in_hall(world, "throne")
		if throne.has_area() and throne.grow(2).has_point(_by_bed):
			anim = "sit"
			facing = "right" if _by_bed.x < throne.get_center().x else "left"
	super(anim)

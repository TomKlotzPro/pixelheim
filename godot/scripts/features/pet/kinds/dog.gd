extends Pet
## areas: combat field dungeon
## The dog: it stands in front of the hero and takes the blows. What it alone
## does is its tricks (pets.json), one an age.

## `fetch`: one fall in so many, and how long it goes on looking for what it is
## after. `hold`: so many turns held by the first bite. `stand`: under this
## share of the hero's health, from no further off them, and no oftener: a great
## foe still beats a hero who only stands there.
const FETCHES := 0.25
const FETCH_S := 6.0
const HOLDS := 2
const BADLY_HURT := 0.3
const STEPS_IN := 4.0 * MapView.TILE
const STEPS_IN_EVERY := 12.0
## The heads it has at each age; each barks in its turn, a breath after the last
## and lower. And how far the fire along the old gate's keeper's back shows.
const HEADS: Array[int] = [1, 1, 1, 2, 3]
const IN_TURN := 0.13
const TURNS_DB := -4.0
const GLOWS := 40.0

## What it has gone to fetch ({at, gains, left}).
var _brings := {}
var _next_step_in := 0.0
var _glow: PointLight2D


func wear(at_age: int) -> void:
	super(at_age)
	if _glow == null and HEADS[age] == 3:
		_glow = Lights.make(Vector2(0, head_y() / 2.0), GLOWS, Lights.EMBER, Lights.EMBER_ENERGY)
		_glow.set_meta("pulse", true)
		add_child(_glow)


func speak() -> void:
	super()
	var bark := Sound.voice_for(id, "attack", "whiff")
	for nth in range(1, HEADS[age]):
		_after(nth * IN_TURN, Sound.play.bind(bark, true, VOICE[age] * (1.0 - 0.1 * nth), VOICE_DB + TURNS_DB * nth))


func come_up() -> void:
	if not _brings.is_empty():
		_give()
	super()


## Now and then one more of what its kind carries is the hero's (`fetch`), and
## it goes for it once the fight leaves it time.
func sent_for(foe: Enemy) -> void:
	if down() or not _knows("fetch") or Prologue.of_ash(GameState.progression.prologue, foe.fighter):
		return
	# Never what is had once (Fafnyr's scale).
	var carried := Bestiary.drops_of(foe.fighter["id"]).filter(func(one: Dictionary) -> bool: return not one.has("once"))
	if carried.is_empty() or GameState.roll.call() >= FETCHES:
		return
	var item: String = carried[0]["itemId"]
	GameState.pack.add_item(item)
	var gains := Gains.none()
	Gains.add_item(gains, item)
	_brings = {"at": foe.global_position, "gains": gains, "left": FETCH_S}


## To where it lies, and there it is: in the pack already, whatever keeps it.
func _errand(delta: float) -> bool:
	if _brings.is_empty():
		return false
	_quiet = 0.0
	_brings["left"] -= delta
	if _brings["left"] <= 0.0 or global_position.distance_to(_brings["at"]) < half + 4.0:
		_give()
		glad()
	else:
		walk_to(_brings["at"], HURRY, delta)
	return true


func _give() -> void:
	world.fx.show_gains(_brings["gains"], global_position + Vector2(0, head_y()), true, true)
	_brings = {}


## `growl`: whoever stands too near the hero is thrown back.
func _barked(foes: Array) -> void:
	var hero := world.player.global_position
	for foe: Enemy in foes:
		if _knows("growl") and foe.global_position.distance_to(hero) <= TOO_NEAR:
			foe.wounds.push(hero, Juice.shove(true, false))


func _leaves_on(foe: Enemy, _takes: int, first: bool) -> void:
	if first and _knows("hold"):
		foe.wounds.freeze(HOLDS)


## The hero badly hurt and not far: it is in the blow's way (`stand`).
func steps_in(damage: int) -> bool:
	var hero := GameState.hero
	if down() or grows() or kept_back() or hero.hp > int(hero.stats["maxHp"]) * BADLY_HURT or not _knows("stand") \
			or GameClock.played() < _next_step_in or global_position.distance_to(world.player.global_position) > STEPS_IN:
		return false
	_next_step_in = GameClock.played() + STEPS_IN_EVERY
	world.fx.float_text(Text.t("%s steps in") % called, global_position + Vector2(0, head_y()), BLOW)
	world.fx.dust(global_position)
	take_hit(damage)
	return true

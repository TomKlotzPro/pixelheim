extends Pet
## areas: combat field dungeon
## The cat: quick, and gone before the blow comes back. What it alone does is
## its tricks (pets.json), one an age; the life it lends (`nine_lives`) is
## Upkeep's. From the prowler on its shadow comes a step behind it, and nine
## small lights go about the last of them, its lives.

## `nose`: a chest so many cells off. `claws`: a scratch bleeds this share of
## its blow a turn, for so many. `shadow`: what its first blow counts.
const SMELLS := 14
const BLEEDS := 0.08
const BLEED_TURNS := 3
const FROM_THE_DARK := 2.0
## Its shadow: how far behind it may be, and how fast it comes up (a second's
## share of the way).
const LAGS := 9.0
const COMES_UP := 5.0
## Its lives are of its eyes' colour, from their edge to their middle; and the
## light they give in the dark, its smoke's.
const LIVES := {
	"grey": {"d": Color("6f8f2c"), "t": Color("cfe06a"), "c": Color("fbffd8")},
	"ginger": {"d": Color("b8651c"), "t": Color("ffc957"), "c": Color("fff9e4")},
	"black": {"d": Color("b8651c"), "t": Color("ffc957"), "c": Color("fff9e4")},
}
const MOONLIT := {"grey": Color("b9d4e6"), "ginger": Color("f7bd84"), "black": Color("c3b2ec")}
const GLOWS := 58.0
const GLOW_ENERGY := 0.55

## The chests it has said it smells.
var _smelt := {}
var _was := Vector2.ZERO
var _behind := Vector2.ZERO
var _glow: PointLight2D


static func adorn(drawn: AnimatedSprite2D, at_age: int, at_coat: String) -> Node2D:
	return Lives.about(drawn, LIVES[at_coat]) if at_age == Pets.AGES - 1 else null


func wear(at_age: int) -> void:
	super(at_age)
	_behind = Vector2.ZERO
	if _glow == null and _knows("nine_lives"):
		_glow = Lights.make(Vector2(0, _top() / 2.0), GLOWS, MOONLIT[Pets.kept(GameState.settlement, id)["coat"]], GLOW_ENERGY)
		_glow.set_meta("pulse", true)
		add_child(_glow)


func _physics_process(delta: float) -> void:
	super(delta)
	if age >= 2:
		_trail(delta)


func _trail(delta: float) -> void:
	var went := global_position - _was
	_was = global_position
	var late := ((_behind - went).limit_length(LAGS) if went.length() < MapView.TILE else Vector2.ZERO) * maxf(0.0, 1.0 - COMES_UP * delta)
	_shadow.position += late - _behind
	_behind = late


func _sit_down() -> void:
	super()
	_shine()


func get_up(with: float) -> void:
	super(with)
	_shine()


func _shine() -> void:
	if _glow != null:
		_glow.set_meta("unlit", down())


## The nearest chest the hero hasn't opened, near enough for its nose (`nose`).
func _nose_about() -> void:
	if not _knows("nose"):
		return
	var here := Packs.cell_of(world.player.global_position)
	var near_one := {}
	for chest: Dictionary in Interactables.chests_on(world.map.id):
		var at := Vector2i(int(chest["x"]), int(chest["y"]))
		if GameState.spoils.is_opened(chest) or not Interactables.lies_out(chest, GameState.progression.quests) or here.distance_to(at) > SMELLS:
			continue
		if near_one.is_empty() or here.distance_squared_to(at) < here.distance_squared_to(_points_at):
			near_one = chest
			_points_at = at
	if near_one.is_empty() or _smelt.has(near_one["id"]):
		return
	_smelt[near_one["id"]] = true
	world.fx.float_text(Text.t("%s smells something") % called, global_position + Vector2(0, _top()), UiStyle.GOLD)


func _counts_more(_foe: Enemy, first: bool) -> float:
	return FROM_THE_DARK if first and _knows("shadow") else 1.0


func _leaves_on(foe: Enemy, takes: int, _first: bool) -> void:
	if _knows("claws"):
		foe.wounds.afflict({"kind": "bleed", "chance": 1.0, "turns": BLEED_TURNS, "power": maxi(1, roundi(takes * BLEEDS))})


## Its nine lives: small lights going slowly round it, before it and behind it,
## that come after it as it walks, each at its own pace. Once it has lent one
## that one goes to the hero, and is a thread of smoke in its place till the next
## day (Upkeep). With Reduce motion they stand round it.
class Lives extends Node2D:
	const NINE := 9
	## Their round: half its width and its height, how high over the ground its
	## middle is, and one turn of it in seconds.
	const ROUND := Vector2(43, 18)
	const HIGH := 29.0
	const TURN_S := 26.0
	## How fast the last and the first come after it (a second's share of the way).
	const COMES := Vector2(1.7, 4.2)
	## Further than this at once, it went through a door: they are there with it.
	const FAR := 48.0
	const GIVEN_S := 0.9
	const SMOKE := Color("9aa0b6")
	## One of them, its tip going from one side to the other.
	const FLAME := [["..d..", "..td.", ".dtd.", "dtctd", "dtctd", ".dtd."], ["..d..", ".dt..", ".dtd.", "dtctd", "dtctd", ".dtd."]]

	var tone: Color
	var _flames: Array[Texture2D] = []
	var _at: Array[Vector2] = []
	var _was := Vector2.INF
	var _clock := 0.0
	## How long ago it gave one today; below nought it has all nine.
	var _given := -1.0
	## Those on the far side of it.
	var _beyond := Node2D.new()

	static func about(drawn: AnimatedSprite2D, inks: Dictionary) -> Lives:
		var out := Lives.new()
		out.tone = inks["t"]
		for rows: Array in FLAME:
			out._flames.append(ImageTexture.create_from_image(Marks.lettered(rows, inks)))
		drawn.add_child(out)
		out._beyond.show_behind_parent = true
		out._beyond.draw.connect(out._paint.bind(out._beyond, true))
		drawn.add_child(out._beyond)
		for half: Node2D in [out, out._beyond]:
			Lights.unshade(half)
		return out

	func _ready() -> void:
		_given = -1.0 if _whole() else GIVEN_S
		for nth in NINE:
			_at.append(_place(nth))

	## Whether it still has the one it lends a day.
	func _whole() -> bool:
		return Gathering.is_ready(GameState.world, "nine_lives")

	func lit() -> int:
		return NINE if _given < 0.0 else NINE - 1

	func _turn(nth: int) -> float:
		return TAU * (nth / float(NINE) + _clock / TURN_S)

	## The place of the `nth` in the round.
	func _place(nth: int) -> Vector2:
		return Vector2(cos(_turn(nth)), sin(_turn(nth))) * ROUND * (1.0 + 0.1 * sin(nth * 2.4)) - Vector2(0, HIGH + 6.0 * sin(nth * 4.1))

	func _physics_process(delta: float) -> void:
		var still: bool = GameState.settings.reduce_motion
		var went := (global_position - _was) / global_scale if _was != Vector2.INF else Vector2.ZERO
		_was = global_position
		if not still:
			_clock += delta
		_given = -1.0 if _whole() else maxf(_given, 0.0) + delta
		for nth in NINE:
			var to := _place(nth)
			_at[nth] = to if still or went.length() > FAR else (_at[nth] - went).lerp(to, 1.0 - exp(-lerpf(COMES.x, COMES.y, nth / (NINE - 1.0)) * delta))
		_beyond.position = position
		_beyond.queue_redraw()
		queue_redraw()

	func _draw() -> void:
		_paint(self, false)

	func _paint(on: Node2D, far: bool) -> void:
		for nth in _at.size():
			if (sin(_turn(nth)) < 0.0) != far:
				continue
			var at := _at[nth]
			if nth < lit():
				_light(on, at, nth)
				continue
			var pet := get_parent().get_parent() as Pet
			if _given < GIVEN_S and pet != null and not GameState.settings.reduce_motion:
				_light(on, at.lerp(to_local(pet.world.player.global_position) - Vector2(0, 14), ease(_given / GIVEN_S, -2.0)), nth)
				continue
			for up in 6:
				on.draw_rect(Rect2((at + Vector2(1.6 * sin(_clock * 1.6 + up * 0.9), 2 - up)).round(), Vector2.ONE), Color(SMOKE, 0.75 - 0.11 * up))

	func _light(on: Node2D, at: Vector2, nth: int) -> void:
		at = at.round()
		on.draw_texture_rect(Lights.soft(), Rect2(at - Vector2(10, 10), Vector2(20, 20)), false, Color(tone, 0.4))
		on.draw_texture(_flames[int(_clock * 2.5 + nth * 0.7) % 2], at - Vector2(2, 4))

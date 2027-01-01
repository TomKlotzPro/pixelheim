class_name NightGoods
extends Node2D
## areas: travel night field town
## The two things of the night market one opens from the pack: moon tea, which
## has the hours run on to the evening, or to the morning, before one's eyes;
## and the jar, whose weather comes out over whoever opened it: a little snow,
## a rainbow, or a thunder nobody need be afraid of.

const TEA_S := 3.5
const SKY_S := 16.0
const WEATHERS: Array[String] = ["snow", "bow", "storm"]
const BOW: Array[Color] = [Color("d63a48"), Color("f5cd4e"), Color("62a34a"), Color("558dcc"), Color("7563aa")]
const HIGH := 50.0

## What was opened while the pack was, for the world to play as it closes.
static var opened := ""

var world: World
var what := ""
var _age := 0.0
var _struck := 0


## Why `thing` isn't opened here and now, "" when it is.
static func refuses(thing: String) -> String:
	var map := (Engine.get_main_loop() as SceneTree).current_scene as World
	return NightMarket.word("jar_in") if thing == "jar" and map != null and map.map != null and not Lights.under_sky(map.map) else ""


## `thing` opened: what is said of it.
static func open(thing: String) -> String:
	opened = thing
	if thing == "jar":
		return NightMarket.data()["words"]["jar_out"]
	return NightMarket.word("tea_night" if _dark() else "tea_day")


static func _dark() -> bool:
	return NightMarket.open(GameState.world.steps) or DayNight.minute_of(GameState.world.steps) < DayNight.MORNING_MINUTE


## Where the tea takes the clock: eight in the evening, or the next morning.
static func after_tea(steps: float) -> float:
	var minute := DayNight.minute_of(steps)
	return DayNight.next_morning(steps) if minute >= NightMarket.OPENS or minute < DayNight.MORNING_MINUTE else floorf(steps) + NightMarket.OPENS - minute


static func play(in_world: World) -> void:
	if opened == "" or Screen.holds() > 0:
		return
	var out := NightGoods.new()
	out.what = opened if opened != "jar" else WEATHERS[randi() % WEATHERS.size()]
	out.world = in_world
	opened = ""
	in_world.actors.add_child(out)


func _ready() -> void:
	z_index = 40
	if what == "moon_tea":
		var tween := create_tween()
		tween.tween_method(func(to: float) -> void: GameState.world.steps = to, GameState.world.steps,
				after_tea(GameState.world.steps), 0.4 if GameState.settings.reduce_motion else TEA_S)
		tween.tween_callback(GameState.mark_dirty)
		tween.tween_callback(queue_free)
		Sound.play("lamp_lit")
		return
	position = world.player.position
	material = Lights.unshaded()
	Sound.play("whiff", true, 0.6)


func _process(delta: float) -> void:
	if what == "moon_tea":
		return
	_age += delta
	if _age >= SKY_S:
		queue_free()
		return
	position = position.lerp(world.player.position, 1.0 - exp(-1.8 * delta))
	if what == "storm" and _age > 3.0 + _struck * 4.0 and _struck < 3:
		_struck += 1
		Sound.play("whiff", true, 0.4)
	queue_redraw()


func _draw() -> void:
	if what == "moon_tea":
		return
	var calm: bool = GameState.settings.reduce_motion
	var there := clampf(_age / 1.2, 0.0, 1.0) * clampf((SKY_S - _age) / 1.5, 0.0, 1.0)
	var dark := what == "storm"
	if what == "bow":
		for i in BOW.size():
			draw_arc(Vector2(0, 4), 62.0 - i * 3.0, PI, PI + PI * clampf((_age - 1.0) / 2.5, 0.0, 1.0), 48,
					Color(BOW[i], 0.55 * there), 3.0)
	else:
		for i in 46:
			var fall := fposmod(i * 0.377 + (0.0 if calm else _age * (0.22 if what == "snow" else 0.9)), 1.0)
			var at := Vector2(fposmod(i * 23.7, 60.0) - 30.0 + (sin(_age * 1.4 + i) * 4.0 if what == "snow" and not calm else 0.0),
					-HIGH + 12.0 + fall * (HIGH - 8.0))
			draw_rect(Rect2(at.round(),
					Vector2(2, 2) if what == "snow" and i % 3 == 0 else Vector2(1, 1 if what == "snow" else 4)),
					Color(Color("fffdf2") if what == "snow" else Color("8fc6e6"), 0.9 * there))
	if dark and not calm and _struck > 0 and _age - (3.0 + (_struck - 1) * 4.0) < 0.18:
		var from := Vector2(6, -HIGH + 10)
		for to: Vector2 in [Vector2(1, -32), Vector2(8, -28), Vector2(3, -14)]:
			draw_line(from, to, Color("fdee94"), 2.0)
			from = to
	for side: int in ([-1, 1] if what == "bow" else [0]):
		var cloud := WorldArt.texture(MarketBoats.FAMILY, "cloud_dark" if dark else "cloud")
		draw_texture(cloud,
				Vector2(side * 56.0, 8.0 if side != 0 else -HIGH + 14.0) - WorldArt.foot(MarketBoats.FAMILY, "cloud"),
				Color(1, 1, 1, there))

class_name Ewe
extends AnimatedSprite2D
## areas: trade town
## The one of Bram's who won't be shorn, twice as much of her as of the others. She grazes, and
## she looks up: whoever is walking just then, she leaves; whoever stands like a tree, she
## forgets. Beside her, E is the shears (ShearingScreen). Shorn, she's half of herself, and turns
## her back on the hero for good.

enum { GRAZES, LOOKS, TROTS }
const GROUP := "ewe"
## How close one has to be to take hold of her, and from how far she minds.
const HOLD := 24.0
const MINDS := 92.0
const TROT := 74.0
const BIG := 1.3333
## A breath before a step counts: she has only just looked up.
const GRACE_S := 0.3
const ABOVE := Vector2(0, -34)

## Given her once the map is up (feature.gd); till then she grazes.
var world: World
var state := GRAZES
var _pen: Rect2
var _t := 0.0
var _till := 1.5
var _to := Vector2.ZERO
var _dice := RandomNumberGenerator.new()


static func on(at: World) -> Ewe:
	return at.get_tree().get_first_node_in_group(GROUP) as Ewe


static func shorn() -> bool:
	return Tales.told(_tale(), GameState) or Tales.beat(_tale(), GameState).get("id", "") in ["judged", "pieces"]


static func _tale() -> String:
	return Text.doc("fields")["ewe"]["tale"]


## Onto her grass, once Bram has spoken of her or is about to.
static func bring(view: MapView) -> void:
	var row: Dictionary = Text.doc("fields")["ewe"]
	if view.data.id != row["mapId"] or not view.actors.is_inside_tree() or not (Tales.told("farming_1", GameState) or Tales.begun(row["tale"], GameState)) or view.actors.get_tree().get_first_node_in_group(GROUP) != null:
		return
	var ewe := Ewe.new()
	ewe.add_to_group(GROUP)
	var pen: Array = row["moved" if Royal.GARDENS in GameState.settlement.projects else "pen"]
	ewe._pen = Rect2(Vector2(pen[0], pen[1]) * MapView.TILE, Vector2(pen[2], pen[3]) * MapView.TILE)
	ewe.position = ewe._pen.get_center().round()
	view.actors.add_child(ewe)
	ewe._dress()


func _dress() -> void:
	var model := FarmAnimals.stand("sheep_shorn" if shorn() else "sheep", "left")
	sprite_frames = model.sprite_frames
	offset = model.offset
	material = model.material
	for shade: Node in get_children():
		shade.queue_free()
	var shadow := model.get_child(0)
	model.remove_child(shadow)
	add_child(shadow)
	model.free()
	scale = Vector2.ONE * (1.0 if shorn() else BIG)
	play("idle_right")


func beside(at: Vector2) -> bool:
	return state != TROTS and position.distance_to(at) < HOLD


func _way(to: Vector2) -> String:
	return "left" if to.x < position.x else "right"


func _process(delta: float) -> void:
	if world == null or Screen.holds() > 0:
		return
	var hero := world.player
	_t += delta
	var near := position.distance_to(hero.position)
	match state:
		GRAZES:
			# Her back to them, while she isn't looking.
			if _t > _till and near < MINDS and not shorn():
				_turn(LOOKS, _dice.randf_range(1.0, 1.7))
				play("idle_" + _way(hero.position))
				pause()
				frame = 0
				world.fx.say("?", global_position + ABOVE)
				Sound.play("ui_tick")
			elif near < MINDS:
				play("idle_" + ("right" if hero.position.x < position.x else "left"))
		LOOKS:
			if _t > GRACE_S and hero.velocity.length() > 6.0:
				_leave(hero)
			elif _t > _till:
				_turn(GRAZES, _dice.randf_range(1.3, 2.3))
		TROTS:
			position = position.move_toward(_to, TROT * delta)
			if position.distance_to(_to) < 1.0:
				_turn(GRAZES, _dice.randf_range(0.8, 1.4))
				play("idle_" + _way(_to))


func _turn(next: int, seconds: float) -> void:
	state = next
	_t = 0.0
	_till = seconds


## Off to the far side of her grass, without running: she has her dignity.
func _leave(hero: Player) -> void:
	var spots: Array[Vector2] = []
	for i in 9:
		spots.append(_pen.position + _pen.size * Vector2(0.1 + 0.4 * (i % 3), 0.15 + 0.35 * (i / 3)))
	spots.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_to(hero.position) > b.distance_to(hero.position))
	_to = spots[_dice.randi() % 3].round()
	_turn(TROTS, 9.0)
	play("walk_" + _way(_to))
	Sound.play("animal_sheep", true, 0.9)


## Held: the shears, if they were asked for; else what she thinks of it.
func hold(at: World) -> ShearingScreen:
	play("idle_" + _way(at.player.position))
	if Tales.beat(_tale(), GameState).get("id", "") != "shear":
		at.messages.flash(Text.doc("fields")["says"]["offended" if shorn() else "wool"])
		Sound.play("animal_sheep")
		return null
	var screen := ShearingScreen.new()
	screen.on_done = func(how: int) -> void:
		if how == Afternoons.MISSED:
			_leave(at.player)
			return
		Trades.keep(Reaping.TRADE, "wool", how, GameState.hero)
		Trades.find(Reaping.TRADE, "burr", GameState.hero)
		Tales.choose(_tale(), "shear", "well" if how == Afternoons.SUPERB else "ill", GameState)
		GameState.save_now()
		_dress()
		_leave(at.player)
	at.add_child(screen)
	return screen

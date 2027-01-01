class_name SmokingIsle
extends Node2D
## areas: travel
## What moves on the glass island: the mountain's smoke, in rings when she is content and
## in coughs when she isn't; the steam, and who sits in it; the globes that ring as one
## goes by, one note each; what the hero has hung in the crooked tree; and the sparks,
## some nights, when she has been read the right thing. Drawn over its actors.

const NAME := "smoking_isle"
const ART := SmokeLayer.ART
## Who sits where, in the isle's cells; the eldest first, in the cove.
const BATHERS: Array[Vector2] = [Vector2(27.2, 8.9), Vector2(6.2, 13.2), Vector2(8.9, 12.9), Vector2(7.4, 14.6), Vector2(11.3, 16.6), Vector2(25.5, 13.6), Vector2(27.0, 14.3)]
## Seconds between two puffs, and how long one lasts.
const PUFFS := 2.6
const LASTS := 6.5
const SHOW := 11.0
## The notes of the poles, a scale nobody can play wrong.
const NOTES: Array[float] = [1.0, 1.125, 1.25, 1.5, 1.6875, 2.0]
const NEAR := 20.0
## How far off it still lives, in cells.
const AWAKE := 30.0

var world: World
## Seconds of the sparks' show gone by, under 0 when there is none.
var sparks := -1.0
var _time := 0.0
var _poles: Array[Dictionary] = []
var _bathers: Array[Sprite2D] = []
var _tree := Node2D.new()
var _shown := -1
var _fire: PointLight2D
var _crown: PointLight2D
var _tree_light: PointLight2D
var _air := Node2D.new()
var _played := 0


static func of(from: World) -> SmokingIsle:
	return from.get_tree().get_first_node_in_group(NAME) as SmokingIsle


func _ready() -> void:
	name = NAME
	add_to_group(NAME)
	add_to_group("decor")
	y_sort_enabled = true
	for i in BATHERS.size():
		var one := Sprite2D.new()
		one.centered = false
		one.position = Vector2(SmokeLayer.at(Vector2i.ZERO) * MapView.TILE) + BATHERS[i] * MapView.TILE
		one.offset = -WorldArt.foot(ART, "bather") + Vector2(0, 3)
		one.flip_h = i % 2 == 1
		add_child(one)
		_bathers.append(one)
	for cell: Vector2i in SmokeLayer.THINGS:
		if SmokeLayer.THINGS[cell].begins_with("pole"):
			_poles.append({"at": SmokeLayer.foot(cell), "note": NOTES[(cell.x * 5 + cell.y) % NOTES.size()], "ready": true})
			add_child(Lights.make(SmokeLayer.foot(cell) - Vector2(0, 30), 46.0, Lights.LAMP, 0.3, false))
	# In front of the tree they hang on.
	_tree.position = SmokeLayer.foot(SmokeLayer.TREE) + Vector2(0, 3)
	add_child(_tree)
	_fire = Lights.make(SmokeLayer.foot(SmokeLayer.MOUTH) + Vector2(0, 4), 120.0, Lights.FIRE, Lights.FIRE_ENERGY, true)
	_crown = Lights.make(lip(), 90.0, Lights.FIRE, Lights.FIRE_ENERGY, true)
	_tree_light = Lights.make(SmokeLayer.foot(SmokeLayer.TREE) - Vector2(0, 62), 110.0, Lights.LAMP, 0.4, false)
	for light: PointLight2D in [_fire, _crown, _tree_light]:
		add_child(light)
	_air.z_index = Boat.Z_GULLS
	_air.light_mask = 0
	add_child(_air)
	_air.draw.connect(_draw_air)


## The crater's, in the map's pixels.
static func lip() -> Vector2:
	var said := WorldArt.about(ART, "cone")
	return SmokeLayer.foot(SmokeLayer.CONE) - WorldArt.foot(ART, "cone") + Vector2(said["lip"][0], said["lip"][1])


static func day() -> int:
	return Gathering.day_of(GameState.world.steps)


static func content() -> bool:
	return Glass.content(GameState.settlement.glass, day())


func _process(delta: float) -> void:
	world = get_tree().current_scene as World
	if world == null or world.player == null or world.map.id != Offing.MAP:
		return
	visible = world.player.position.distance_to(lip()) < AWAKE * MapView.TILE
	if not visible:
		return
	_time += delta
	_hang()
	var eldest := "elder_hat" if Glass.hat_worn(GameState.settlement.glass, day()) else "elder"
	for i in _bathers.size():
		# One at a time opens an eye.
		var beat := int(_time * 0.7 + i * 1.7) % 9
		var frame := 0 if beat < 4 else 1 if beat < 7 else 2 if beat == 7 else 3
		_bathers[i].texture = WorldArt.texture(ART, eldest if i == 0 else "bather", 0 if GameState.settings.reduce_motion else frame)
	if not world.player.aloft:
		for pole in _poles:
			_ring(pole)
	if sparks >= 0.0:
		_burn(delta)
	_air.queue_redraw()


## The globe one goes by rings, until they have gone from it.
func _ring(pole: Dictionary) -> void:
	var off: float = (pole["at"] as Vector2).distance_to(world.player.position)
	if off < NEAR and pole["ready"]:
		pole["ready"] = false
		Sound.play("crystal", false, pole["note"], -13.0)
	elif off > NEAR * 1.6:
		pole["ready"] = true


## What the hero has made and left, on the tree.
func _hang() -> void:
	var made := Glass.made(GameState.settlement.glass)
	if made == _shown:
		return
	_shown = made
	for old in _tree.get_children():
		old.queue_free()
	var slots: Array = WorldArt.about(ART, "tree")["slots"]
	var kept: Array = GameState.settlement.glass.get("kept", [])
	for i in kept.size():
		var piece := GlassArt.hung(kept[i], 3, 0.34)
		piece.position = Vector2(slots[i % slots.size()][0], slots[i % slots.size()][1]) - WorldArt.foot(ART, "tree") - Vector2(0, 3)
		_tree.add_child(piece)


# --- The sparks -----------------------------------------------------------------

## A small eruption, of nothing but sparks; all the glass there is answers.
func erupt() -> void:
	sparks = 0.0
	_played = 0
	Sound.play("rumble", true, 1.0, -6.0)
	GameState.mark_seen("smoke:sparks")
	if not GameState.settings.reduce_motion:
		world.camera_rig.shake(1.5, 0.5)
	world.camera_rig.ahead = (lip() + Vector2(20, 76) - world.player.position).limit_length(110.0)


func _burn(delta: float) -> void:
	sparks += delta
	var up := smoothstep(0.6, 2.0, sparks) * (1.0 - smoothstep(SHOW - 3.0, SHOW, sparks))
	_crown.energy = Lights.FIRE_ENERGY * (1.0 + up)
	_tree_light.energy = 0.4 + 0.7 * up
	# Each globe on its note, from the nearest the mouth outwards.
	if sparks > 1.2 + _played * 0.34 and _played < 20:
		Sound.play("crystal", false, NOTES[(_played * 2 + _played / 6) % NOTES.size()] * (1.0 if _played % 4 else 0.5), -11.0)
		_played += 1
	if sparks >= SHOW:
		sparks = -1.0
		world.camera_rig.ahead = Vector2.ZERO


# --- The air --------------------------------------------------------------------

const SMOKE: Array[Color] = [Color("d3c7ba"), Color("aa9b9d"), Color("80717d")]
const SPARK: Array[Color] = [Color("fffbd8"), Color("ffe07a"), Color("fbb440"), Color("ea7a2e"), Color("a8402e")]


func _draw_air() -> void:
	var dark := Lights.darkness(Lights.outdoor(GameState.world.steps))
	var time := 20.0 if GameState.settings.reduce_motion else _time + LASTS
	var glad := content()
	for k in ceili(LASTS / PUFFS) + 1:
		var n := floorf(time / PUFFS) - k
		var age := time - n * PUFFS
		if age < LASTS and n >= 0.0:
			_puff(lip(), age / LASTS, int(n), glad, dark)
	for i in SmokeLayer.POOLS.size():
		_steam(i, time, dark)
	if sparks >= 0.0:
		_fountain(lip())


## One puff: a ring that widens as it goes, or a cough, thrown out crooked.
func _puff(mouth: Vector2, by: float, n: int, glad: bool, dark: float) -> void:
	var fade := (1.0 - by) * 0.85 * (1.0 - 0.45 * dark)
	var at := mouth + Vector2(by * by * 46.0, -6.0 - by * 66.0)
	if glad:
		var wide := 5.0 + by * 15.0
		for i in 26:
			var turn := TAU * i / 26.0
			var spot := at + Vector2(cos(turn) * wide, sin(turn) * wide * 0.42)
			var thick := 3.0 + by * 1.5 - (1.0 if sin(turn) < 0.0 else 0.0)
			_air.draw_rect(Rect2(spot.round(), Vector2.ONE * roundf(thick)), Color(SMOKE[0 if sin(turn) < 0.1 else 1], fade))
		return
	for i in 5:
		var odd := fposmod(n * 7.3 + i * 3.1, 1.7) - 0.85
		var spot := at + Vector2(odd * (8.0 + by * 26.0), (i - 2) * (2.5 + by * 4.0))
		var wide := 3.0 + by * 7.0 + float(i % 3)
		_blot(spot, wide, Color(SMOKE[2], fade))
		_blot(spot - Vector2(1, 2), wide - 2.0, Color(SMOKE[1], fade))


## A round of whole pixels.
func _blot(at: Vector2, wide: float, colour: Color) -> void:
	var r := roundi(wide)
	for y in range(-r, r + 1, 2):
		var half := roundf(sqrt(maxf(0.0, r * r - y * y)))
		_air.draw_rect(Rect2((at + Vector2(-half, y)).round(), Vector2(half * 2.0, 2.0)), colour)


func _steam(i: int, time: float, dark: float) -> void:
	var pool := SmokeLayer.POOLS[i]
	var origin := Vector2(SmokeLayer.at(Vector2i.ZERO) * MapView.TILE)
	for k in int(pool.size.x):
		var by := fposmod(time * 0.16 + k * 0.37 + i * 0.2, 1.0)
		var spot := origin + (pool.position + Vector2(0.6 + k * 0.95, pool.size.y * (0.35 + 0.3 * float(k % 2)))) * MapView.TILE
		spot += Vector2(sin(by * 5.0 + k) * 3.0 + by * 7.0, -by * 24.0)
		_blot(spot, 2.0 + by * 5.0, Color(0.93, 0.97, 0.95, 0.3 * sin(by * PI) * (1.0 - 0.6 * dark)))


func _fountain(mouth: Vector2) -> void:
	var strong := smoothstep(0.0, 1.0, sparks) * (1.0 - smoothstep(SHOW - 3.0, SHOW - 1.0, sparks))
	for i in 150:
		var life := 1.5 + fposmod(i * 0.618, 1.0) * 1.3
		var age := fposmod(sparks + i * 0.271, life)
		if sparks - age < 0.0 or fposmod(i * 0.377, 1.0) > strong:
			continue
		var aside := (fposmod(i * 0.754 + floorf((sparks + i * 0.271) / life) * 0.31, 1.0) - 0.5) * 92.0
		var up := 78.0 + fposmod(i * 0.419, 1.0) * 62.0
		var at := mouth + Vector2(aside * age, -up * age + 58.0 * age * age)
		var tone := clampi(int(age / life * 5.0), 0, 4)
		_air.draw_rect(Rect2(at.round(), Vector2.ONE * (2.0 if tone < 3 else 1.0)), SPARK[tone])
		if tone < 3:
			var was := maxf(0.0, age - 0.05)
			_air.draw_rect(Rect2((mouth + Vector2(aside * was, -up * was + 58.0 * was * was)).round(), Vector2.ONE), SPARK[tone + 1])

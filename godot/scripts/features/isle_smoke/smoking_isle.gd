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
const BATHERS: Array[Vector2] = [Vector2(27.0, 9.2), Vector2(6.6, 13.5), Vector2(9.2, 13.1), Vector2(8.0, 14.8), Vector2(11.6, 17.1)]
## Seconds between two puffs, and how long one lasts.
const PUFFS := 2.6
const LASTS := 6.5
const SHOW := 11.0
const SPARKS := 260
## The notes of the poles, a scale nobody can play wrong.
const NOTES: Array[float] = [1.0, 1.125, 1.25, 1.5, 1.6875, 2.0]
const NEAR := 20.0
## Seconds a pole that has rung stays lit up.
const GLEAMS := 1.6
## Seconds between two notes the night wind finds, when nobody walks.
const WIND := 5.0
## A pole's light, and the tree's.
const GLOWS := 0.3
const TREE_GLOWS := 0.4
## How far off it still lives, in cells.
const AWAKE := 30.0

var world: World
## Seconds of the sparks' show gone by, under 0 when there is none.
var sparks := -1.0
var _time := 0.0
var _poles: Array[Dictionary] = []
var _bathers: Array[Sprite2D] = []
var _tree := Node2D.new()
## Every globe there is, [where, how wide, its light, its pole's cell], the nearest the
## mouth first; then the hero's own.
var _globes: Array[Array] = []
var _mine: Array[Array] = []
var _shown := -1
var _fire: PointLight2D
var _crown: PointLight2D
var _tree_light: PointLight2D
var _air := Node2D.new()
## The sparks, which no night darkens.
var _embers := Node2D.new()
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
			var pole := {"at": SmokeLayer.foot(cell), "note": NOTES[(cell.x * 5 + cell.y) % NOTES.size()], "ready": true, "rang": -GLEAMS, "cell": cell}
			# The ground takes Lights.PER_ITEM of them, the boat's and a lantern among them:
			# the two at the back only shine.
			if cell.y > SmokeLayer.CONE.y - 6:
				pole["light"] = Lights.make(pole["at"] - Vector2(0, 30), 46.0, Lights.LAMP, GLOWS, false)
				add_child(pole["light"])
			_poles.append(pole)
		if WorldArt.about(ART, SmokeLayer.THINGS[cell]).has("globes"):
			_lit_by(SmokeLayer.THINGS[cell], cell)
	_lit_by("tree", SmokeLayer.TREE)
	var mouth := SmokeLayer.foot(SmokeLayer.MOUTH)
	_globes.sort_custom(func(a: Array, b: Array) -> bool: return mouth.distance_to(a[0]) < mouth.distance_to(b[0]))
	# In front of the tree they hang on.
	_tree.position = SmokeLayer.foot(SmokeLayer.TREE) + Vector2(0, 3)
	add_child(_tree)
	_fire = Lights.make(SmokeLayer.foot(SmokeLayer.MOUTH) + Vector2(0, 4), 120.0, Lights.FIRE, Lights.FIRE_ENERGY, true)
	_crown = Lights.make(lip(), 90.0, Lights.FIRE, Lights.FIRE_ENERGY, true)
	_tree_light = Lights.make(SmokeLayer.foot(SmokeLayer.TREE) - Vector2(0, 62), 110.0, Lights.LAMP, TREE_GLOWS, false)
	for light: PointLight2D in [_fire, _crown, _tree_light]:
		add_child(light)
	for part: Node2D in [_air, _embers]:
		part.z_index = Boat.Z_GULLS
		part.light_mask = 0
		add_child(part)
	_embers.material = Lights.unshaded()
	_air.draw.connect(_draw_air)
	_embers.draw.connect(_draw_embers)


func _lit_by(piece: String, cell: Vector2i) -> void:
	for said: Array in WorldArt.about(ART, piece)["globes"]:
		_globes.append([SmokeLayer.foot(cell) - WorldArt.foot(ART, piece) + Vector2(said[0], said[1]), float(said[2]), Glass.LIGHTS[int(said[3])], cell])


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
		var frame := 0 if beat < 4 else 1 if beat < 7 else 2 if (i + int(_time / 13.0)) % 3 > 0 else 3
		_bathers[i].texture = WorldArt.texture(ART, eldest if i == 0 else "towel" if i % 3 == 2 else "bather", 0 if GameState.settings.reduce_motion else frame)
	if not world.player.aloft:
		for pole in _poles:
			_ring(pole)
	if DayNight.is_night(GameState.world.steps) and sparks < 0.0 and fmod(_time, WIND) < delta:
		_sound(_poles[int(_time / WIND) * 5 % _poles.size()], -20.0)
	if sparks >= 0.0:
		_burn(delta)
	_air.queue_redraw()
	_embers.queue_redraw()


## The globe one goes by rings, until they have gone from it.
func _ring(pole: Dictionary) -> void:
	var off: float = (pole["at"] as Vector2).distance_to(world.player.position)
	if off < NEAR and pole["ready"]:
		pole["ready"] = false
		_sound(pole, -13.0)
	elif off > NEAR * 1.6:
		pole["ready"] = true


func _sound(pole: Dictionary, loud: float) -> void:
	pole["rang"] = _time
	Sound.play("crystal", false, pole["note"], loud)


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
	_mine.clear()
	for i in kept.size():
		var piece := GlassArt.hung(kept[i], 3, 0.34)
		piece.position = Vector2(slots[i % slots.size()][0], slots[i % slots.size()][1]) - WorldArt.foot(ART, "tree") - Vector2(0, 3)
		_tree.add_child(piece)
		_mine.append([_tree.position + piece.position + Vector2(0, 7), 4.0, Glass.light(kept[i]), SmokeLayer.TREE])


# --- The sparks -----------------------------------------------------------------

## A small eruption, of nothing but sparks; all the glass there is answers.
func erupt() -> void:
	sparks = 0.0
	_played = 0
	Sound.play("rumble", true, 1.0, -6.0)
	GameState.mark_seen("smoke:sparks")
	if not GameState.settings.reduce_motion:
		world.camera_rig.shake(1.5, 0.5)
	world.camera_rig.stands_off = true
	world.camera_rig.ahead = (lip() + Vector2(24, 62) - world.player.position).limit_length(180.0)


func _burn(delta: float) -> void:
	sparks += delta
	var up := smoothstep(0.6, 2.0, sparks) * (1.0 - smoothstep(SHOW - 3.0, SHOW, sparks))
	_crown.set_meta("energy", Lights.FIRE_ENERGY * (1.0 + up))
	_tree_light.set_meta("energy", TREE_GLOWS + 0.7 * up)
	for i in _poles.size():
		if _poles[i].has("light"):
			_poles[i]["light"].set_meta("energy", GLOWS + up * 0.45 * (0.6 + 0.4 * sin(sparks * 5.0 - i * 0.9)))
	# Each globe on its note, from the nearest the mouth outwards.
	if sparks > 1.2 + _played * 0.34 and _played < 20:
		Sound.play("crystal", false, NOTES[(_played * 2 + _played / 6) % NOTES.size()] * (1.0 if _played % 4 else 0.5), -11.0)
		_played += 1
	if sparks >= SHOW:
		_settle()


## Over, or the hero gone elsewhere in the middle of it: the view is theirs again.
func _settle() -> void:
	sparks = -1.0
	if is_instance_valid(world):
		world.camera_rig.stands_off = false
		world.camera_rig.ahead = Vector2.ZERO


func _exit_tree() -> void:
	if sparks >= 0.0:
		_settle()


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


## One puff: a ring that widens as it goes, or a cough, thrown out crooked.
func _puff(mouth: Vector2, by: float, n: int, glad: bool, dark: float) -> void:
	var fade := (1.0 - by) * 0.9 * (1.0 - 0.25 * dark)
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
		_blot(_air, spot, wide, Color(SMOKE[2], fade))
		_blot(_air, spot - Vector2(1, 2), wide - 2.0, Color(SMOKE[1], fade))


## A round of whole pixels.
func _blot(on: Node2D, at: Vector2, wide: float, colour: Color) -> void:
	var r := roundi(wide)
	for y in range(-r, r + 1, 2):
		var half := roundf(sqrt(maxf(0.0, r * r - y * y)))
		on.draw_rect(Rect2((at + Vector2(-half, y)).round(), Vector2(half * 2.0, 2.0)), colour)


func _steam(i: int, time: float, dark: float) -> void:
	var pool := SmokeLayer.POOLS[i]
	var origin := Vector2(SmokeLayer.at(Vector2i.ZERO) * MapView.TILE)
	for k in int(pool.size.x):
		var by := fposmod(time * 0.16 + k * 0.37 + i * 0.2, 1.0)
		var spot := origin + (pool.position + Vector2(0.6 + k * 0.95, pool.size.y * (0.35 + 0.3 * float(k % 2)))) * MapView.TILE
		spot += Vector2(sin(by * 5.0 + k) * 3.0 + by * 7.0, -by * 24.0)
		_blot(_air, spot, 2.0 + by * 5.0, Color(0.93, 0.97, 0.95, 0.3 * sin(by * PI) * (1.0 - 0.6 * dark)))


## The globes of a pole that has just rung, lit up; and when she is at it, all the glass
## there is, one after the other, and the sparks thrown up, each falling in its own curve,
## gold to red.
func _draw_embers() -> void:
	for pole in _poles:
		var left := 1.0 - (_time - float(pole["rang"])) / GLEAMS
		if left > 0.0 and sparks < 0.0:
			for globe in _globes.filter(func(one: Array) -> bool: return one[3] == pole["cell"]):
				_gleam(globe, left)
	if sparks < 0.0:
		return
	var ends := 1.0 - smoothstep(SHOW - 3.0, SHOW, sparks)
	var all := _globes + _mine
	for i in all.size():
		_gleam(all[i], clampf((sparks - 1.2) * 2.0 - i * 0.05, 0.0, 1.0) * ends * (0.8 + 0.2 * sin(sparks * 4.0 + i * 1.9)))
	var mouth := lip()
	var strong := smoothstep(0.0, 1.0, sparks) * (1.0 - smoothstep(SHOW - 3.0, SHOW - 1.0, sparks))
	for i in SPARKS if not GameState.settings.reduce_motion else SPARKS / 5:
		var life := 1.7 + fposmod(i * 0.618, 1.0) * 1.5
		var since := sparks + i * 0.271
		var age := fposmod(since, life)
		if sparks < age or fposmod(i * 0.377, 1.0) > strong:
			continue
		var dice := fposmod(i * 0.754 + floorf(since / life) * 0.31, 1.0)
		var thrown := Vector2((dice - 0.5) * 118.0 * (0.4 + fposmod(i * 0.291, 1.0)), -88.0 - fposmod(i * 0.419, 1.0) * 58.0)
		var tone := clampi(int(age / life * 5.0), 0, 4)
		for back in 3:
			var was := maxf(0.0, age - back * 0.035)
			_embers.draw_rect(Rect2((mouth + thrown * was + Vector2(0, 56.0 * was * was)).round(), Vector2.ONE * (2.0 if back == 0 and tone < 3 else 1.0)), SPARK[mini(tone + back, 4)])


func _gleam(globe: Array, lit: float) -> void:
	for ring in 3:
		_blot(_embers, globe[0], float(globe[1]) + 2.0 + ring * 4.0, Color(globe[2] as Color, 0.15 * lit))

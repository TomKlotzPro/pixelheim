class_name FellingPlay
extends Node2D
## areas: trade field quest +deepwood*
## One marked tree felled where it stands (Felling), the axe in the hero's own hands. One
## walks round it, and its shadow lies where it would come down: E notches it on that side.
## Then left and right in turn, each as the axe is up again; the cut opens and the tree
## answers. It goes quiet, and leans by a hair: then E is the cry, and it falls there; too
## late, and it goes its own way. Nobody is ever under it: the one who cuts stands behind
## the notch. `ended` tells where it fell, "" when it was left standing.

signal ended(way: String, grade: int)

enum { LOOK, NOTCH, ROUND, CUT, HUSH, LEANS, FALLS, LIES }
const TILE := MapView.TILE
const AXE := "steel_axe"
const CLOSER := 4.0 / 3.0
## Further than this from it, they have thought better of it.
const GONE := 60.0
## When each picture of the fall comes, in seconds (tools/hand/felled.py's TILTS), the one
## that meets the ground, and how long the last is looked at.
const FALL_S: Array[float] = [0.0, 0.0, 0.30, 0.56, 0.78, 0.96, 1.10, 1.21, 1.30, 1.38, 1.45, 1.55, 1.66]
const LANDS := 10
const LOOKED_AT := 1.3
const STILL_FRAMES := [2, 6, 10, 12]
## A stroke bites this long after its key, and the axe is up again at this share of the beat;
## from there till LATE of it the next one is in time.
const BITES := 0.13
const READY := 0.72
const LATE := 1.75
const TUG := 0.28
## It leans so long before it goes by itself.
const LEANS_S := 1.25
const GIRTH := {"oak": 4, "ash": 3, "fir": 4, "yew": 5, "burnt": 6}

var world: World
var row: Dictionary
## How the harness plays it: "superb", "good", "late" (no cry), "" for a player.
var bot := ""
## And from which side.
var bot_way := ""
var state := LOOK
## The side it is notched on, or would be.
var way := ""
var bits: WoodBits
var _at: Vector2
var _kind: Dictionary
var _family := ""
var _standing: Sprite2D
var _falling: Sprite2D
var _shade: Sprite2D
var _cut: Node2D
var _keys: Control
var _page := CanvasLayer.new()
var _still := false
## Seconds in this state, and since the last stroke.
var _t := 0.0
var _since := 0.0
var _side := 0
var _stuck := false
var _bitten := true
var _strokes := 0
var _flaws := 0
var _cold := 0
var _cried := false
var _hush_s := 1.0
var _frame := 0
var _goes := ""
var _path: Array[Vector2] = []
var _hp := 0
var _quiver := 0.0
var _dice := RandomNumberGenerator.new()
var _look_at := Vector2.ZERO
var _over := false


func _ready() -> void:
	_still = GameState.settings.reduce_motion
	_kind = Felling.kind(row)
	_at = FelledLayer.foot(row)
	_dice.seed = hash(row["id"]) + GameState.world.timber.size()
	_standing = FelledLayer.standing(world.view, row)
	_family = _sheet()
	bits = WoodBits.new(_dice.seed)
	world.add_child(bits)
	_shade = Sprite2D.new()
	_shade.centered = false
	_shade.modulate = Color(0.05, 0.02, 0.1, 0.0)
	world.actors.add_child(_shade)
	_cut = Node2D.new()
	_cut.position = _at + Vector2(0, 0.5)
	_cut.draw.connect(_draw_cut)
	world.actors.add_child(_cut)
	_page.layer = 2
	add_child(_page)
	_axe_in_hand()
	_hp = world.player.health.hp
	_look_at = world.player.position
	_says("{key:interact}  notch it      Esc  leave")
	_zoom(CLOSER, 0.6)
	tree_exiting.connect(_leave)


## The sheet of it coming down, as the year has it just there (season.gdshaderinc).
func _sheet() -> String:
	var looks := Seasons.now(GameState)
	var bands := WorldArt.season_px((_standing.texture as AtlasTexture).atlas, _at + world.plane_px(), looks) / WorldArt.SEASON_BAND if world.map.id in Seasons.LANDS else 0.0
	var look: String = ["summer", "autumn", "winter", "spring"][int(bands)]
	for one: String in [look, "summer"]:
		if ResourceLoader.exists(WorldArt.SHEET % ("fall_%s_%s" % [row["kind"], one])):
			return "fall_%s_%s" % [row["kind"], one]
	return ""


func _axe_in_hand() -> void:
	var hero := world.player
	hero.art = GameState.upkeep.hero_art({"weapon": "blackiron_axe" if Trades.step(Felling.TRADE, GameState.hero) == Trades.MASTER else AXE, "offhand": ""})
	hero.sprite.sprite_frames = Figures.frames(hero.art)
	hero.drawing.play("idle")


## Everything as it was, whatever ended it.
func _leave() -> void:
	for thing: Node in [_shade, _cut, _falling]:
		if is_instance_valid(thing):
			thing.queue_free()
	if is_instance_valid(_standing):
		_standing.offset.x = -WorldArt.foot(FelledLayer.ART, row["kind"]).x
		_standing.visible = true
		_standing.modulate.a = 1.0
	if is_instance_valid(bits):
		bits.done = true
	if world == null or not is_instance_valid(world.player):
		return
	world.player.scripted_dir = Vector2.ZERO
	world.player.set_physics_process(true)
	world.player.drawing.dress()
	if not world.player.dead:
		world.player.drawing.play("idle")
	world.camera_rig.ahead = Vector2.ZERO
	if world.camera_rig.follows:
		world.camera_rig.fit_zoom()


func _zoom(closer: float, seconds: float) -> void:
	var rig := world.camera_rig
	if _still:
		rig.camera.zoom = rig.near(closer)
		return
	create_tween().tween_property(rig.camera, "zoom", rig.near(closer), seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _says(line: String) -> void:
	if _keys != null:
		_keys.queue_free()
	_keys = null
	if line != "":
		_keys = UiStyle.plated_footer(line, Vector2(1256, Hud.UNDER_CLOCK))
		_page.add_child(_keys)


func _turn_to(next: int) -> void:
	state = next
	_t = 0.0


# --- The keys ------------------------------------------------------------------

## The hero's hands are at the axe: what would walk, roll or strike is the cut's.
func _input(event: InputEvent) -> void:
	if _over or state in [FALLS, LIES] or Screen.holds() > 0:
		return
	if event.is_action_pressed("menu"):
		get_viewport().set_input_as_handled()
		stop()
		return
	if state == LOOK:
		return
	if event is InputEventScreenTouch and event.pressed and state == CUT:
		strike(-1 if event.position.x < get_viewport().get_visible_rect().size.x / 2.0 else 1)
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("move_left", false, true):
		strike(-1)
	elif event.is_action_pressed("move_right", false, true):
		strike(1)
	elif not ["move_up", "move_down", "move_left", "move_right", "attack", "dodge"].any(func(action: String) -> bool: return event.is_action(action)):
		return
	get_viewport().set_input_as_handled()


## E (the feature's interact): the notch, then the cry.
func press() -> void:
	match state:
		LOOK:
			if way != "":
				_notch()
		CUT, HUSH:
			# Too soon: it stands there, and so do they.
			if _t > 0.2:
				world.fx.say(Text.t("Timber?"), world.player.global_position + Player.OVER)
				_flaws += 1
				_hush_s = _t + 1.2
		LEANS:
			_cry()


## What E would meet now: the trunk, or the cry over the hero's head.
func target() -> Rect2:
	if state == LOOK and way != "":
		return Rect2(_at - Vector2(8, 26), Vector2(16, 16))
	if state == LEANS:
		return Rect2(world.player.position - Vector2(8, 20), Vector2(16, 16))
	return Rect2()


func stop() -> void:
	_end("", Afternoons.MISSED)


func _end(where: String, how: int) -> void:
	if _over:
		return
	_over = true
	ended.emit(where, how)


# --- What goes on ---------------------------------------------------------------

func _physics_process(delta: float) -> void:
	if _over:
		return
	_t += delta
	_since += delta
	var hero := world.player
	if state < FALLS and (hero.dead or hero.health.hp < _hp or world.map.id != row["mapId"] or hero.position.distance_to(_at) > GONE):
		stop()
		return
	_hp = hero.health.hp
	_frame_it(delta)
	match state:
		LOOK: _look(delta)
		NOTCH:
			if _t > BITES and not _bitten:
				_bite(6)
			if _t > 0.45:
				_go_round()
		ROUND: _walk_round()
		CUT: _swing_on(delta)
		HUSH:
			if _t > _hush_s:
				_lean()
		LEANS:
			if _t > LEANS_S:
				_fall(Felling.astray(row, way))
		FALLS: _come_down()
	if bot != "":
		_play_itself()


## The tree, its shadow and who cuts it, all in the view.
func _frame_it(delta: float) -> void:
	var wanted := _at + Vector2(0, -26)
	var to := _goes if _goes != "" else way
	if to != "":
		wanted += Vector2(Felling.WAYS[to]) * (26.0 if to in ["e", "w"] else 20.0)
	if state == LOOK:
		wanted = wanted.lerp(world.player.position, 0.35)
	_look_at = wanted if _still else _look_at.lerp(wanted, 1.0 - exp(-3.5 * delta))
	world.camera_rig.ahead = _look_at - world.player.position


func _look(delta: float) -> void:
	var now := Felling.side(world.player.position - _at + Vector2(0, 4))
	if Felling.lies(row, now) == "":
		now = ""
	if now != way:
		way = now
		if way != "":
			_lay_shade()
	var quick := delta * (5.0 if not _still else 99.0)
	_shade.modulate.a = move_toward(_shade.modulate.a, 0.5 if way != "" else 0.0, quick)
	# Going away from us it would lie just behind itself: one looks through it.
	_standing.modulate.a = move_toward(_standing.modulate.a, 0.4 if way == "n" else 1.0, quick)


func _lay_shade() -> void:
	var piece := "%s_12" % way
	_shade.modulate.a = 0.0
	_shade.texture = WorldArt.texture(_family, piece)
	var line: float = _at.y + {"n": -1.0, "e": -1.0, "w": -1.0, "s": int(_kind["long"]) * float(TILE)}[way]
	_shade.position = Vector2(_at.x, line)
	_shade.offset = -WorldArt.foot(_family, piece) + Vector2(0, _at.y - line)


## The mouth on the side it must go, one good stroke from that side.
func _notch() -> void:
	_turn_to(NOTCH)
	_says("")
	var hero := world.player
	hero.set_physics_process(false)
	hero.velocity = Vector2.ZERO
	hero.face(-Vector2(Felling.WAYS[way]))
	hero.drawing.play("sword")
	_bitten = false
	_flaws = 0
	_shade.modulate.a = 0.28
	_standing.modulate.a = 1.0


## Out from under it: round the trunk, to the far side of the notch.
func _go_round() -> void:
	_turn_to(ROUND)
	var side := Vector2(Felling.WAYS[way])
	var across := Vector2(side.y, side.x).abs()
	# By the nearer of the two flanks, round the front of it when neither is.
	if (world.player.position - _at).dot(across) < -1.0:
		across = -across
	_path = [_middle() + side * 12.0 + across * 15.0, _middle() - side * 10.0 + across * 15.0, _stand()]
	world.player.set_physics_process(true)


func _middle() -> Vector2:
	return Vector2(Felling.cell_of(row) * TILE) + Vector2(8, 8)


## Where the one who cuts stands: behind the notch, and where it goes south, at its flank,
## for them to be seen.
func _stand() -> Vector2:
	return _middle() + ({"n": Vector2(0, 15), "e": Vector2(-15, 0), "w": Vector2(15, 0), "s": Vector2(-15, -3)}[way] as Vector2)


func _walk_round() -> void:
	var hero := world.player
	while not _path.is_empty() and hero.position.distance_to(_path[0]) < 3.5:
		_path.pop_front()
	if not _path.is_empty() and _t < 1.6:
		hero.scripted_dir = hero.position.direction_to(_path[0])
		return
	hero.scripted_dir = Vector2.ZERO
	hero.set_physics_process(false)
	hero.velocity = Vector2.ZERO
	hero.position = _stand()
	hero.reset_physics_interpolation()
	hero.face((Vector2(_at.x, hero.position.y) if way in ["e", "w", "s"] else Vector2(hero.position.x, _at.y - 20)) - hero.position)
	_turn_to(CUT)
	_strokes = 0
	_side = 0
	_since = 9.0
	_raise()
	_says("{key:move_left}/{key:move_right}  strike, in turn      {key:interact}  cry      Esc  leave")


## The axe up on the side its next stroke comes from.
func _raise() -> void:
	var sprite := world.player.sprite
	sprite.play(Figures.pick(sprite.sprite_frames, "backhand" if _side > 0 else "sword", world.player.dir_name()))
	sprite.pause()
	sprite.frame = 0


func beat() -> float:
	return float(_kind["beat"])


## Whether the axe is up again.
func ready_to_strike() -> bool:
	return state == CUT and not _stuck and _since >= beat() * READY


## A stroke from the left or from the right. In turn and in the swing's own time it bites;
## otherwise the blade sticks, and it takes a tug.
func strike(from: int) -> void:
	if state != CUT or _strokes >= int(_kind["strokes"]):
		return
	if _stuck:
		if _since > TUG:
			_stuck = false
			_since = 0.0
			_side = 0
			Sound.play("unequip")
			world.player.drawing.spring_from(Vector2(0.9, 1.1))
			_raise()
			_quiver = 0.12
		return
	if _since < BITES + 0.1:
		return
	var good := _since >= beat() * READY and from != _side
	if good and _side != 0 and _since > beat() * LATE:
		_cold += 1
	_side = from
	_since = 0.0
	_bitten = false
	_stuck = not good
	if _stuck:
		_flaws += 1
	else:
		_strokes += 1
	world.player.drawing.play("sword" if from < 0 else "backhand")


func _swing_on(_delta: float) -> void:
	if not _bitten and _since >= BITES:
		_bite(0 if _stuck else 5)
		if _stuck:
			world.player.sprite.pause()
	if _stuck or not _bitten:
		return
	if _strokes >= int(_kind["strokes"]):
		if _since > 0.45:
			_fall_quiet()
	elif _since >= 0.3 and _since < 0.3 + 0.05:
		_raise()


## The blade meets the wood: chips out of the cut, a shiver up the tree.
func _bite(chips: int) -> void:
	_bitten = true
	var far := Vector2(Felling.WAYS[way]) * (1.0 if state == NOTCH else -1.0)
	var mouth := _at + far * (int(GIRTH[row["kind"]]) + 1.0)
	if chips == 0:
		Sound.play("cheese_thud")
		_quiver = 0.1
		return
	var deep := float(_strokes) / int(_kind["strokes"])
	Sound.play("hit_blunt", true, 1.05 - deep * 0.25)
	bits.chips(mouth, 8.0, (far + Vector2(0, 0.25)).normalized(), chips + _strokes / 2, WoodBits.CINDERS if row["kind"] == "burnt" else WoodBits.PALE)
	_quiver = 0.16
	_cut.queue_redraw()
	_sheds(2 + _strokes / 2)
	if state != CUT:
		return
	if _strokes == int(int(_kind["strokes"]) / 3.0) + 1:
		Sound.play("door", true, 0.55, -7.0)
		bits.birds(_at, 60.0, 1, -1.0 if _dice.randf() < 0.5 else 1.0)
	elif _strokes == int(int(_kind["strokes"]) * 2 / 3.0) + 1:
		Sound.play("cave_stones", true, 1.3, -6.0)
		bits.birds(_at, 56.0, 3, 1.0)


func _hues() -> Array:
	if _family.ends_with("winter") or row["kind"] == "burnt":
		return WoodBits.LEAVES["winter"] if row["kind"] != "burnt" else WoodBits.CINDERS
	return WoodBits.NEEDLES if row["kind"] in ["fir", "yew"] else WoodBits.LEAVES[_family.get_slice("_", 2)]


## The crown's box as it stands.
func _crown() -> Rect2:
	var size := Vector2(WorldArt.size(FelledLayer.ART, row["kind"]))
	var foot := WorldArt.foot(FelledLayer.ART, row["kind"])
	return Rect2(_at - foot + Vector2(8, 6), Vector2(size.x - 16, size.y * 0.55))


func _sheds(many: int) -> void:
	bits.leaves(_crown(), _at.y, many, _hues(), WoodBits.SNOW if _family.ends_with("winter") else WoodBits.LEAF)


func _process(delta: float) -> void:
	if _standing == null or not is_instance_valid(_standing):
		return
	# A shiver, a whole pixel to and fro.
	_quiver = maxf(0.0, _quiver - delta)
	var rest := -WorldArt.foot(FelledLayer.ART, row["kind"]).x
	_standing.offset.x = rest + (0.0 if _quiver <= 0.0 or _still else signf(sin(_quiver * 60.0)))
	_cut.queue_redraw()


# --- It goes ---------------------------------------------------------------------

func _fall_quiet() -> void:
	_turn_to(HUSH)
	_hush_s = _dice.randf_range(0.8, 1.9)
	Sound.duck(_hush_s + 1.6)
	world.player.drawing.play("idle")


func _lean() -> void:
	_turn_to(LEANS)
	_lay_over()
	_show(1)
	Sound.play("door", true, 0.45, -3.0)
	_sheds(3)


## The tree that stands gives its place to the one that comes down.
func _lay_over() -> void:
	if _falling != null:
		return
	_falling = Sprite2D.new()
	_falling.centered = false
	world.actors.add_child(_falling)
	_standing.visible = false


func _show(frame: int) -> void:
	_frame = frame
	var to := _goes if _goes != "" else way
	var piece := "%s_%d" % [to, frame]
	# Over what it comes down on, under who stands before it.
	var line: float = _at.y + ({"n": 0.0, "e": 8.0, "w": 8.0, "s": int(_kind["long"]) * float(TILE)}[to] if frame > 3 else 0.0)
	_falling.texture = WorldArt.texture(_family, piece)
	_falling.position = Vector2(_at.x, line)
	_falling.offset = -WorldArt.foot(_family, piece) + Vector2(0, _at.y - line)


## The cry, drawn in the air, and everybody in the wood looks up.
func _cry() -> void:
	_cried = true
	var hero := world.player
	hero.drawing.play("give")
	Sound.play("whiff")
	var cry := Text.t("Timber!")
	var wide := 9.0
	for i in cry.length():
		var letter := world.fx.over(cry[i], hero.position + Vector2((i - (cry.length() - 1) / 2.0) * wide, -40.0 - sin(PI * (i + 0.5) / cry.length()) * 7.0))
		letter.scale *= 2.0
		letter.position.x -= letter.size.x * letter.scale.x / 4.0
		letter.modulate.a = 0.0
		var tween := letter.create_tween()
		tween.tween_interval(0.035 * i)
		tween.tween_property(letter, "modulate:a", 1.0, 0.01)
		if not _still:
			tween.parallel().tween_property(letter, "position:y", letter.position.y, 0.22).from(letter.position.y + 9.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_interval(0.9)
		tween.tween_property(letter, "modulate:a", 0.0, 0.25)
		tween.tween_callback(letter.queue_free)
	for who: Node in get_tree().get_nodes_in_group("npcs"):
		if who is Npc and not who.away and who.position.distance_to(_at) < 260.0:
			who.look_to(Vector2i(Felling.WAYS[Felling.side(_at - who.position)]))
	_fall(way)


func _fall(to: String) -> void:
	_goes = to
	_turn_to(FALLS)
	_says("")
	_lay_over()
	_show(1)
	_shade.texture = null
	Sound.play("ruin_falls", true, 1.35, -9.0)
	bits.birds(_at, 62.0, 5, 1.0 if to != "e" else -1.0)
	_sheds(10)


func _come_down() -> void:
	var now := 1
	for i in FALL_S.size():
		if _t >= FALL_S[i]:
			now = i
	if _still:
		now = STILL_FRAMES.filter(func(one: int) -> bool: return one <= maxi(now, 2)).back()
	if now != _frame:
		var before := _frame
		_show(now)
		if before < LANDS and now >= LANDS:
			_land()
		elif now < LANDS and not _still:
			_trail(float(now) / LANDS)
	if _t > FALL_S.back() + LOOKED_AT:
		_turn_to(LIES)
		_end(_goes, Felling.grade(Felling.lies(row, _goes), _flaws, _cold, _cried))


## Leaves left in the air by the crown as it comes over, `over` of the way down.
func _trail(over: float) -> void:
	var a := over * PI / 2.0
	var long := int(_kind["long"]) * TILE * 0.72
	var head := _at + Vector2(Felling.WAYS[_goes]) * sin(a) * long
	bits.leaves(Rect2(head + Vector2(-16, -cos(a) * long - 14), Vector2(32, 26)), head.y + 8.0, 6, _hues(), WoodBits.SNOW if _family.ends_with("winter") else WoodBits.LEAF)


func _land() -> void:
	var to := Vector2(Felling.WAYS[_goes])
	var long := int(_kind["long"]) * TILE
	world.camera_rig.shake(5.0, 0.42, Vector2.DOWN)
	world.player.drawing.spring_from(Vector2(1.12, 0.88))
	Sound.play("ruin_falls")
	Sound.play("rumble")
	var wet := 0
	for cell in Felling.cells(row, _goes):
		var at := Vector2(cell * TILE) + Vector2(8, 10)
		if world.map.tile_at(cell) in ["water", "bridge"]:
			wet += 1
			bits.splash(at, 5 if _still else 16)
		else:
			bits.dust(at, 3 if _still else 8, 8.0)
	if wet > 0:
		Sound.play("bucket_fill")
	var middle := _at + to * long * 0.66
	for i in 3 if not _still else 1:
		bits.leaves(Rect2(middle + Vector2(-34, -40 - i * 16), Vector2(68, 34)), middle.y + 6.0, 16, _hues(), WoodBits.SNOW if _family.ends_with("winter") else WoodBits.LEAF)
	bits.birds(middle, 30.0, 3, -1.0)
	_open_sky()


## The light comes down where it stood.
func _open_sky() -> void:
	if DayNight.is_night(GameState.world.steps) or world.view.data.id not in Seasons.LANDS:
		return
	var beam := Node2D.new()
	beam.position = _at
	beam.z_index = 1
	beam.material = Lights.additive()
	beam.draw.connect(func() -> void:
		for i in 3:
			var half := 20.0 - i * 5.0
			beam.draw_colored_polygon(PackedVector2Array([Vector2(-58 - half * 0.5, -96), Vector2(-58 + half * 0.5, -96), Vector2(half, 3), Vector2(0, 6), Vector2(-half, 3)]), Color(1.0, 0.86, 0.55, 0.07)))
	world.add_child(beam)
	beam.modulate.a = 0.0
	var tween := beam.create_tween()
	tween.tween_property(beam, "modulate:a", 1.0, 0.9)
	tween.tween_interval(5.0)
	tween.tween_property(beam, "modulate:a", 0.0, 3.0)
	tween.tween_callback(beam.queue_free)


## The mouth and the cut behind it, on the trunk that still stands; and the star on the
## blade when the axe is up again.
func _draw_cut() -> void:
	if state == LOOK or state >= FALLS:
		return
	var r: float = GIRTH[row["kind"]]
	var pale: Array = WoodBits.CINDERS if row["kind"] == "burnt" else WoodBits.PALE
	if way == "":
		return
	var mouth := state != NOTCH or _bitten
	if mouth and way != "n":
		for k in range(-2, 3):
			var deep := roundf(r * 1.15 - absf(k) * 1.1)
			if deep <= 0.0:
				continue
			var tint: Color = pale[0 if k <= 0 else 1]
			match way:
				"e": _cut.draw_rect(Rect2(r + 1.0 - deep, -8 + k, deep, 1), tint)
				"w": _cut.draw_rect(Rect2(-r, -8 + k, deep, 1), tint)
				"s": _cut.draw_rect(Rect2(-deep, -8 + k, deep * 2.0, 1), tint)
	if state not in [CUT, HUSH] or _strokes == 0:
		return
	var share := float(_strokes) / int(_kind["strokes"])
	var open := 1.0 + floorf(share * 2.0)
	var into := maxf(1.0, roundf(share * r * 1.3))
	match way:
		"e", "s": _cut.draw_rect(Rect2(-r, -8 - (1.0 if open > 1.0 else 0.0), into, open), pale[0])
		"w": _cut.draw_rect(Rect2(r + 1.0 - into, -8 - (1.0 if open > 1.0 else 0.0), into, open), pale[0])
		"n": _cut.draw_rect(Rect2(-into, -9, into * 2.0, 1.0 + open), pale[0])
	if ready_to_strike() and _side != 0 and _since < beat() * LATE:
		var star := world.player.position - _cut.position + Vector2(9.0 * _side * (1.0 if way != "w" else 1.0), -25.0)
		var big := 2.0 if _since < beat() * READY + 0.12 else 1.0
		_cut.draw_rect(Rect2(star - Vector2(big, 0), Vector2(big * 2.0 + 1.0, 1)), Color("fff8dc"))
		_cut.draw_rect(Rect2(star - Vector2(0, big), Vector2(1, big * 2.0 + 1.0)), Color("fff8dc"))


# --- The harness's hand -------------------------------------------------------------

func _play_itself() -> void:
	match state:
		LOOK:
			if _t > 0.5:
				var to := bot_way if bot_way != "" else String((row["lies"] as Dictionary).keys()[0])
				world.player.position = _middle() + Vector2(Felling.WAYS[to]) * 15.0
				world.player.reset_physics_interpolation()
				if way == to and _t > 1.4:
					press()
		CUT:
			if _stuck:
				if _since > 0.5:
					strike(-_side)
			elif _since > beat() * (0.9 if bot != "good" or _strokes % 3 != 1 or _flaws > 1 else 0.5) + (0.5 if _strokes == 0 and _flaws == 0 else 0.0) * 0.0:
				strike(-1 if _side >= 0 else 1)
		LEANS:
			if _t > 0.25 and bot != "late":
				press()

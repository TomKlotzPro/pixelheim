class_name SleepScene
extends Node2D
## areas: rooms town
## A night's sleep, seen: the hero to bed, the lights out one by one, the night
## going by on the clock and over the floor, and the morning at the window; or
## Sela's tent while the inn is ash, from outside, the stars going over it. One
## clock runs it (`at`) and all that shows is read off it, so any second of it
## can be looked at. What the night does to the game happens once, at its
## darkest (CHANGE), or as a key goes straight to the morning
## (Crossing.sleep_through).

## The beats, in seconds: bent down over their boots, up again without them, in
## the bed, tucked in; the lamps from the furthest to the last; the night at its
## darkest, a dream in it; the first ray, their eyes open, out of bed, a
## stretch, dressed.
const BENDS := 0.08
const BAREFOOT := 0.3
const HOPS := 0.42
const IN_BED := 0.66
const TUCKED := 1.02
const LAMPS := Vector2(0.72, 1.6)
const CHANGE := 1.9
const DREAMS := 2.6
const DAWN := 3.2
const WAKES := 3.62
const RISES := 3.8
const UP := 4.02
const STRETCHED := 4.42
const DRESSED := 4.58
const ENDS := 4.7
## Before the morning, in steps: the hour the lamps are out by, and the last of
## the dark (Lights.DAY_LIGHT); and the second it begins to pale.
const LATE := 8.0 * 60.0
const DARK := 3.5 * 60.0
const PALES := 2.8
## How far the picture leans in to the bed: a share of the way, so many pixels
## at most.
const LEANS := 0.3
const LEANS_MOST := 40.0
const MOONLIGHT := Color(0.42, 0.58, 1.0)
const GREY := Color(0.72, 0.78, 0.9)
const GOLD := Color(1.0, 0.7, 0.32)
## A fire let down to its embers, and to its ash.
const EMBERS := Color(0.78, 0.34, 0.22)
const ASH := Color(0.24, 0.14, 0.17)
## Cloth that hangs still, in the world's own light: Godot's own material mixes
## the game's lights instead of adding them (Lights.make).
const STILL := {"see": false, "hung": false, "span": 0.0, "reach": 0.0}
## How high they hop into it.
const HOP_UP := 9.0
const SMOKE_S := 1.3
const SMOKE := Color(0.72, 0.72, 0.84)
## At the tent: before its door, in it, the cloth down behind them, their shadow
## lain down; and in the morning the cloth up again.
const NO_TENT := Vector2i(-1, -1)
const TO_DOOR := 0.34
const INSIDE := 0.52
const SHUT := 0.68
const LAIN := Vector2(0.98, 1.3)
const OPENS := Vector2(3.64, 3.8)
const SHADOW := Color(0.18, 0.125, 0.21, 0.85)
## The sky that comes down over the village at night: how far down the picture,
## how far its stars show, how many and how far they turn.
const SKY_DOWN := 0.44
const STARS_DOWN := 0.62
const SKY := Color(0.05, 0.07, 0.19, 0.96)
const STARS := 150
const TURNS := 0.85
## The moon's sheen going over the ground with it: laid over the night, since a
## light there would show the ash in its daytime colours (moonlit.gdshaderinc).
const SHEEN := Color(0.4, 0.56, 1.0, 0.24)
const MOONLIT := Color(1.9, 1.95, 2.0)
## The longest step of the clock, whatever a frame took.
const STEP_MOST := 1.0 / 20.0

var world: World
var at := 0.0
## The seconds the harness looks at it (`--sleep-at`), and the one it is held at.
static var stops: Array[float] = []
var hold_at := INF
## What the night does to the game; it gives the morning's line.
var night: Callable
var dream: Callable
## Whether the night has passed in the game.
var changed := false
var _dreamt := false
var _line := ""
var _bed := {}
var _tent := NO_TENT
var _view: MapView
var _from := 0.0
## When they wake, and whether that is at dawn: the gold of the first sun is its own,
## and the moon stays a whole night in the room.
var _until := 0.0
var _at_dawn := true
## Where they stand to go to bed, and where they get up; and where their head
## lies, which the picture leans in to.
var _stood := Vector2.ZERO
var _rises_at := Vector2i.ZERO
var _up := Vector2.ZERO
var _heart := Vector2.ZERO
var _set: Array[Node] = []
var _lying: Lying
var _who: Sprite2D
var _dressed: Texture2D
var _shirt: Texture2D
var _left: Array[Sprite2D] = []
## What burns: {node, energy (a light's own), off (the second it goes out),
## fire (never quite out till the night is far gone)}.
var _lamps: Array[Dictionary] = []
var _fires: Array[Node] = []
var _panes: Array[CanvasItem] = []
var _moons: Array[PointLight2D] = []
var _suns: Array[PointLight2D] = []
var _pillow: PointLight2D
var _ray: PointLight2D
var _folk := {}
var _hud := {}
var _camera_from := Vector2.ZERO
var _camera_to := Vector2.ZERO
var _limits: Array = []
## Where the last candle stands, for its thread of smoke.
var _wick := Vector2.INF
var _over: Node2D
## The tent's cloth let fall, by day and lit from inside, and their shadow on it.
var _flaps: Array[Sprite2D] = []
var _shadow: Sprite2D
var _sheen: Sprite2D
var _stars: Array[Vector3] = []


## Somebody in a bed, on its own picture: the bed open, them in it, the covers
## drawn up round them.
class Lying extends Node2D:
	## The last row of their head, in the world.
	var chin := Vector2.ZERO
	var _name := ""
	var _family := ""
	var _corner := Vector2.ZERO
	var _rows := Vector2i.ZERO
	var _open := Sprite2D.new()
	var _body := Sprite2D.new()
	var _head := Sprite2D.new()
	var _covers := Sprite2D.new()

	func _init(bed: Dictionary, shirt: Texture2D) -> void:
		_name = "covers_" + String(bed["name"]).trim_prefix("bed_")
		_family = bed["family"]
		var said := WorldArt.about(_family, _name)
		var foot := WorldArt.foot(_family, _name)
		var x := int(said["chin"][0])
		_rows = Vector2i(int(said["chin"][1]), int(said["inside"][2]))
		# Just over the bed, which sorts by its head (RoomsLayer.furnish), and
		# under whoever is at its foot.
		position = bed["foot"] - Vector2(0, MapView.TILE - 1)
		_corner = Vector2(0, MapView.TILE - 1) - foot
		chin = position + _corner + Vector2(x, _rows.x)
		for part: Sprite2D in [_open, _body, _head, _covers]:
			part.centered = false
			part.region_enabled = true
			part.texture = shirt if part in [_body, _head] else WorldArt.texture(_family, _name).atlas
			if part in [_body, _head]:
				part.material = Npc.rim_material()
			else:
				MapLayer.sway(part, STILL)
			add_child(part)
		_head.position = _corner + Vector2(x - HeroArt.CELL / 2.0, _rows.x + 1 - HeroArt.CHIN)
		var side := int(said["inside"][0])
		_body.position = _corner + Vector2(side, _rows.x + 1)
		_body.region_rect = Rect2(side - x + HeroArt.CELL / 2.0, HeroArt.CHIN, int(said["inside"][1]) + 1 - side, mini(_rows.y - _rows.x, HeroArt.CELL - HeroArt.CHIN))
		lie(1.0, 1.0, true, 0)

	## The bed open so far down from the pillow, the covers drawn up so far over
	## whoever is in it (nobody under 0), their eyes, and their breath (0 or 1).
	func lie(opened: float, drawn: float, asleep: bool, breath: int) -> void:
		var tall := _rows.y - _rows.x + 1
		_part(_open, 0, 0, roundi(opened * tall))
		_head.visible = drawn >= 0.0
		_body.visible = drawn >= 0.0
		_head.region_rect = Rect2(HeroArt.CELL if asleep else 0, 0, HeroArt.CELL, HeroArt.CHIN)
		_part(_covers, 1 + breath, roundi((1.0 - maxf(drawn, 0.0)) * tall), tall)

	## `sprite` shows that frame's rows under the chin, from `down` of them on, as
	## if slid down by as many.
	func _part(sprite: Sprite2D, frame: int, down: int, tall: int) -> void:
		var whole := WorldArt.texture(_family, _name, frame).region
		sprite.visible = tall > down
		sprite.region_rect = Rect2(whole.position + Vector2(0, _rows.x), Vector2(whole.size.x, tall - down))
		sprite.position = _corner + Vector2(0, _rows.x + down)


## The night slept in the bed on `cell`, or in Sela's tent there, or null where
## it can't be seen.
static func of(on: World, cell: Vector2i, passing: Callable, dreaming: Callable, until := 0) -> SleepScene:
	var scene := SleepScene.new()
	scene._at_dawn = until == 0
	scene._until = DayNight.next_at(GameState.world.steps, until)
	for piece: Dictionary in on.view.room.get("pieces", []):
		if String(piece["name"]).begins_with("bed_") and (piece["cells"] as Rect2i).has_point(cell):
			scene._bed = piece
	if on.view.camps.get(cell, {}).get("art", "") == "sela":
		scene._tent = cell
	if scene._bed.is_empty() and scene._tent == NO_TENT:
		scene.free()
		return null
	scene.world = on
	scene.night = passing
	scene.dream = dreaming
	on.add_child(scene)
	return scene


## The hour shown at a second of it, in steps: dark by the time the lamps are
## out, whatever the hour they lay down, then the night in one go, and six, or
## the hour they asked for, as they open their eyes. A nap by day goes straight
## to its own.
static func shown(second: float, from: float, until: float) -> float:
	var turns: Array[Vector2] = [Vector2(0.2, from), Vector2(UP, until)]
	var morning := DayNight.next_morning(from)
	if until >= morning:
		turns.insert(1, Vector2(PALES, maxf(from, morning - DARK)))
		turns.insert(1, Vector2(LAMPS.y, maxf(from, morning - LATE)))
	for i in range(1, turns.size()):
		if second < turns[i].x:
			return lerpf(turns[i - 1].y, turns[i].y, clampf(inverse_lerp(turns[i - 1].x, turns[i].x, second), 0.0, 1.0))
	return until


func _ready() -> void:
	name = "sleep_scene"
	if not stops.is_empty():
		hold_at = stops[0]
	_from = GameState.world.steps
	var hero := world.player
	_stood = hero.position + Vector2(0, hero.sprite.position.y)
	_rises_at = _beside() if _tent == NO_TENT else _tent + Vector2i.ONE
	_up = MapView.center(_rises_at)
	if _tent != NO_TENT:
		_up.x = _rises_at.x * MapView.TILE
	var worn := GameState.upkeep.hero_clad()
	_dressed = HeroArt.texture(worn)
	_shirt = HeroArt.abed(worn)
	world.crossing.passing = true
	world.set_process(false)
	hero.set_physics_process(false)
	hero.sprite.hide()
	hero.drawing.show_shadow(false)
	world.interaction.prompt.prompt_label.visible = false
	if world.pet != null:
		for cell: Vector2i in [Vector2i.DOWN, Vector2i.RIGHT, Vector2i.LEFT] if _tent == NO_TENT else [Vector2i(-1, 1), Vector2i.DOWN]:
			cell += (_bed["cells"] as Rect2i).end - Vector2i.ONE if _tent == NO_TENT else _tent
			if world.map.is_walkable(cell) and cell != _rises_at and not world.map.portals.has(cell):
				world.pet.to_bed(cell)
				break
	var hud := world.hud
	_hud = {"dock": hud.dock.position.y, "next": hud.next.objective_box.position.y, "fades": {}}
	for piece: CanvasItem in [hud.arrow, hud.nameplate, world.messages.log_box]:
		_hud["fades"][piece] = piece.modulate.a
	var rig := world.camera_rig
	var camera := rig.camera
	_camera_from = rig.view_centre()
	_limits = [camera.limit_left, camera.limit_top, camera.limit_right, camera.limit_bottom]
	Sound.duck(DAWN)
	Sound.play("unequip", true, 0.9, -8.0)
	_set_out(worn)
	_camera_to = _camera_from + ((_heart - _camera_from) * LEANS).limit_length(LEANS_MOST)
	_show()


## Where they get up: on the floor beside the bed where they lay down over it,
## else where they stood.
func _beside() -> Vector2i:
	var bed: Rect2i = _bed["cells"]
	if not bed.has_point(world.player_cell):
		return world.player_cell
	var foot := bed.end - Vector2i.ONE
	for cell: Vector2i in [foot + Vector2i.RIGHT, foot + Vector2i.LEFT, foot + Vector2i.DOWN]:
		if world.map.is_walkable(cell):
			return cell
	return world.player_cell


## Everything of it that stands in the place, again as the place is drawn again
## (a dream comes back to it).
func _set_out(worn := GameState.upkeep.hero_clad()) -> void:
	_view = world.view
	for node in _set:
		if is_instance_valid(node):
			node.queue_free()
	_set.clear()
	_who = Sprite2D.new()
	_who.region_enabled = true
	_who.material = Npc.rim_material()
	if _tent == NO_TENT:
		_lying = Lying.new(_bed, _shirt)
		_heart = _lying.chin
		_put(_view.actors, _lying)
		_put(_view.actors, _who)
		_leave_things(worn)
	else:
		_pitch()
	_let_the_night_in()
	_count_lamps()
	_over = Node2D.new()
	_over.z_index = 8
	_over.material = Lights.unshaded()
	_over.draw.connect(_draw_smoke)
	_put(_view.actors, _over)
	_folk.clear()
	for one: Node2D in get_tree().get_nodes_in_group("npcs") + world.friends():
		if one != world.pet and one.visible:
			_folk[one] = one.modulate.a


## The tent they go in under: its cloth to be let fall behind them, and their
## shadow on it. On the tent's own root, which sorts the whole of it.
func _pitch() -> void:
	_heart = _up - Vector2(0, MapView.TILE)
	var root: Node2D = _view.hut_glows.filter(func(glow: Node2D) -> bool: return glow.get_meta("cell", NO_TENT) == _tent)[0].get_parent()
	_put(root, _who)
	_flaps.clear()
	for lit: bool in [false, true]:
		var cloth := Sprite2D.new()
		cloth.texture = WorldArt.texture(TentArt.FAMILY, "sela_shut", 0, lit).atlas
		cloth.region_enabled = true
		cloth.centered = false
		cloth.position = Vector2(_tent * MapView.TILE) + TentArt.corner("sela_shut") - root.position
		if lit:
			cloth.material = Lights.unshaded()
			cloth.self_modulate = TentArt.LIT
		else:
			MapLayer.sway(cloth, STILL)
		_flaps.append(cloth)
		_put(root, cloth)
	_shadow = Sprite2D.new()
	_shadow.texture = _shirt
	_shadow.region_enabled = true
	_shadow.centered = false
	_shadow.material = Lights.unshaded()
	_put(root, _shadow)
	_sheen = Sprite2D.new()
	_sheen.texture = Lights.soft()
	_sheen.material = Lights.glow()
	_sheen.scale = Vector2(2.4, 1.6)
	_sheen.z_index = 7
	_put(_view.actors, _sheen)
	if _stars.is_empty():
		var dice := RandomNumberGenerator.new()
		dice.seed = 526
		for i in STARS:
			_stars.append(Vector3(sqrt(dice.randf()) * 420.0, dice.randf() * TAU, dice.randf()))


func _put(under: Node, node: Node) -> void:
	under.add_child(node)
	_set.append(node)


## Their boots on the floor by the bed's foot, their weapon against its side.
func _leave_things(worn: Dictionary) -> void:
	_left.clear()
	var bed: Rect2i = _bed["cells"]
	var foot := bed.end - Vector2i.ONE
	var way := 1 if world.map.is_walkable(foot + Vector2i.RIGHT) else -1
	var edge := float(_bed["foot"].x) + way * (WorldArt.size(_bed["family"], _bed["name"]).x / 2.0 - 1.0)
	for thing: Array in [[HeroArt.on_end(worn), Vector2(edge + way * 5.0, foot.y * MapView.TILE + 8.0)], [HeroArt.boots(worn), Vector2(edge + way * 9.0, foot.y * MapView.TILE + 15.0)]]:
		if thing[0] == null:
			continue
		var left := Sprite2D.new()
		left.texture = thing[0]
		left.flip_h = way < 0
		left.offset = Vector2(0, -left.texture.get_height() / 2.0)
		left.position = (thing[1] as Vector2).round()
		left.material = Npc.rim_material()
		_left.append(left)
		_put(_view.actors, left)


## The moon through each window, where the sun lies by day, and the first sun
## with it; a little of either on the pillow.
func _let_the_night_in() -> void:
	_moons.clear()
	_suns.clear()
	_panes.assign(_view.day_glows)
	for beam in _view.beams:
		var reach := beam.texture_scale * Lights.TEXTURE_PX / 2.0
		_moons.append(Lights.make(beam.position, reach, MOONLIGHT, 0.0, false, beam.texture))
		_suns.append(Lights.daylight(beam.position, reach, GOLD, 0.0, beam.texture))
	_pillow = Lights.make(_heart, 40.0, MOONLIGHT, 0.0)
	_ray = Lights.daylight(_heart, 44.0, GOLD, 0.0, Lights.soft())
	for light: PointLight2D in _moons + _suns + [_pillow, _ray]:
		_put(_view.props, light)


## Everything that burns here and when it goes out: the furthest from the bed
## first, the one beside it last.
func _count_lamps() -> void:
	_lamps.clear()
	_fires.assign(get_tree().get_nodes_in_group(RoomsLayer.FIRES))
	if _tent != NO_TENT:
		for glow in _view.hut_glows + [_flaps[1]]:
			if glow == _flaps[1] or glow.get_meta("cell", NO_TENT) == _tent:
				_lamps.append({"node": glow, "lit": true, "off": LAMPS.y})
		return
	var windows := _panes.map(func(pane: CanvasItem) -> Node: return pane.get_parent())
	var lit := not changed and Weather.lamps_lit(world.map, _from)
	for glow in _view.night_glows:
		if is_instance_valid(glow) and glow.get_parent() not in windows:
			_lamps.append({"node": glow, "from": glow.global_position, "lit": lit})
	for light: PointLight2D in get_tree().get_nodes_in_group("lights"):
		if light != world.lights.lantern and light not in _set and not light.get_meta("by_day", false):
			_lamps.append({"node": light, "from": light.global_position, "energy": float(light.get_meta("energy")), "fire": light.get_meta("tint") == Lights.FIRE})
	var far := 1.0
	var near := INF
	for lamp in _lamps:
		lamp["far"] = _heart.distance_to(lamp["from"])
		far = maxf(far, lamp["far"])
		if lamp.has("lit") and lamp["far"] < near:
			near = lamp["far"]
			_wick = lamp["from"]
	for lamp in _lamps:
		lamp["off"] = lerpf(LAMPS.y, LAMPS.x, clampf((lamp["far"] - near) / maxf(far - near, 1.0), 0.0, 1.0))


func _process(delta: float) -> void:
	at = minf(at + minf(delta, STEP_MOST), maxf(hold_at, at))
	if _view != world.view:
		_set_out()
	if at >= CHANGE and not changed:
		_pass_night()
	if at >= DREAMS and not _dreamt and _dream():
		return
	if at >= ENDS:
		_finish()
		return
	_show()


## The night passes in the game: its gold, its hour, their health and the save,
## them and the folk where the morning has them. Its lights wait for the dawn
## to show.
func _pass_night() -> void:
	changed = true
	_get_up()
	_line = night.call()
	_stir()


func _get_up() -> void:
	world.player.position = _up
	world.player.reset_physics_interpolation()
	world.last_player_position = _up
	if _rises_at != world.player_cell:
		world.player_cell = _rises_at
		GameState.move_to(world.map, _rises_at, world.player.facing)


func _stir() -> void:
	world.folk.keep_hours(true)
	_folk.clear()
	for one: Node2D in get_tree().get_nodes_in_group("npcs") + world.friends():
		if one != world.pet and one.visible:
			_folk[one] = 1.0


## The night's dream, where one is due: true while it is told over the room.
func _dream() -> bool:
	_dreamt = true
	if dream.is_valid():
		dream.call()
	if Screen.holds() == 0:
		return false
	world.lights.hour = -1.0
	world.lights.hush = 0.0
	return true


## Any key, any button: straight to the morning, the night passed and its dream
## told all the same.
func _input(event: InputEvent) -> void:
	if not (event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton or event is InputEventScreenTouch):
		return
	get_viewport().set_input_as_handled()
	if not event.is_pressed() or event.is_echo() or Screen.hushed(event):
		return
	Dissolve.hold(world)
	if not changed:
		_pass_night()
	at = ENDS
	if _dreamt or not _dream():
		_finish()


## The room as `at` has it.
func _show() -> void:
	var dusk := smoothstep(0.2, LAMPS.y, at)
	var morning := smoothstep(DAWN, UP, at)
	var hour := shown(at, _from, _until)
	world.lights.hour = hour
	world.lights.hush = 1.1 * smoothstep(LAMPS.x, CHANGE, at) * (1.0 - smoothstep(DAWN - 0.3, WAKES, at))
	world.hud.update_clock(hour)
	_show_hud(smoothstep(0.3, 0.85, at) * (1.0 - smoothstep(UP, ENDS, at)))
	_lean(smoothstep(0.35, CHANGE, at) * (1.0 - smoothstep(WAKES, ENDS, at)))
	if _tent == NO_TENT:
		_show_hero()
	else:
		_view.set_night(DayNight.is_night(hour))
		_show_camper()
	_show_lamps(Lights.darkness(Lights.outdoor(hour)))
	var day := 1.0 - Lights.darkness(Lights.outdoor(hour))
	for pane in _panes:
		if is_instance_valid(pane):
			pane.visible = true
			pane.self_modulate.a = day
	for glow in _view.night_glows:
		if is_instance_valid(glow) and not glow.visible:
			glow.visible = true
	# The moon goes over: its light turns about the window's foot, and pales.
	var over := clampf((at - LAMPS.y) / (WAKES - LAMPS.y), 0.0, 1.0)
	var moon := smoothstep(LAMPS.y - 0.4, CHANGE, at) * (1.0 - morning) * (1.0 if _at_dawn else 1.0 - day)
	var sun := 1.0 if _at_dawn else 0.0
	for beam in _moons:
		beam.rotation = lerpf(0.55, -0.6, over)
		beam.set_meta("tint", MOONLIGHT.lerp(GREY, smoothstep(0.5, 1.0, over)))
		beam.set_meta("energy", 1.15 * moon)
	for beam in _suns:
		beam.set_meta("energy", sun * smoothstep(DAWN, WAKES, at) * (1.0 - smoothstep(UP, ENDS, at)))
	_pillow.set_meta("energy", 0.55 * moon if _tent == NO_TENT else 0.0)
	if _tent != NO_TENT:
		_sheen.position = _heart + Vector2(lerpf(-280.0, 280.0, over), 20.0)
		_sheen.modulate = Color(SHEEN, SHEEN.a * moon * (1.0 - smoothstep(DREAMS, DAWN, at)))
		_flaps[0].self_modulate = Color.WHITE.lerp(MOONLIT, moon * (1.0 - day))
	_ray.set_meta("energy", 0.6 * sun * smoothstep(DAWN + 0.1, WAKES, at) * (1.0 - smoothstep(RISES, ENDS, at)))
	var home := (1.0 - dusk) if not changed else smoothstep(DAWN + 0.2, UP, at)
	for one: Node2D in _folk:
		if is_instance_valid(one):
			one.modulate.a = home * float(_folk[one])
	_over.queue_redraw()


## Them, from their boots to the pillow and back.
func _show_hero() -> void:
	var up := _up + Vector2(0, world.player.sprite.position.y)
	var lying := _lying.chin + Vector2(0, HeroArt.CELL / 2.0 + 1.0 - HeroArt.CHIN)
	var in_bed := at >= IN_BED and at < RISES
	_who.visible = not in_bed
	var evening := at < IN_BED
	var stand := _stood if evening else up
	var hop := smoothstep(HOPS, IN_BED, at) if evening else 1.0 - smoothstep(RISES, UP, at)
	var cell := 0
	var bare := at >= BAREFOOT and at < DRESSED - 0.08
	if evening:
		cell = 0 if at < BENDS or at >= HOPS else (2 if at < BAREFOOT + 0.04 else 3)
	elif at >= UP:
		cell = _woken()
	_wear(cell, bare)
	var middle := stand.lerp(lying, hop) + Vector2(0, -HOP_UP * sin(hop * PI))
	var sorted := lerpf(stand.y + HeroArt.CELL / 3.0, _lying.position.y + 0.5, hop)
	_who.position = Vector2(middle.x, sorted)
	_who.offset = Vector2(0, middle.y - sorted)
	for left in _left:
		left.visible = bare
	var opened := smoothstep(HOPS - 0.1, IN_BED, at) if evening else 1.0 - smoothstep(UP, STRETCHED, at)
	var drawn := -1.0 if not in_bed else smoothstep(IN_BED, TUCKED, at) * (1.0 - smoothstep(WAKES + 0.08, RISES, at))
	_lying.lie(opened, drawn, at >= TUCKED - 0.06 and at < WAKES, 1 if fmod(at - TUCKED, 1.3) > 0.62 else 0)


## Out of bed: which of HeroArt.NIGHT's cells, a stretch and then their boots.
func _woken() -> int:
	var along := (at - UP) / (STRETCHED - UP)
	return (4 if along < 0.22 else 5 if along < 0.85 else 4) if along < 1.0 else 2 if at < DRESSED else 3


func _wear(cell: int, bare: bool) -> void:
	_who.texture = _shirt if bare else _dressed
	_who.region_rect = Rect2((cell if bare else int(HeroArt.NIGHT[cell][1])) * HeroArt.CELL, 0, HeroArt.CELL, HeroArt.CELL)


## Them at the tent: in under its cloth, a shadow on it that lies down, and out
## in the morning.
func _show_camper() -> void:
	var root: Node2D = _who.get_parent()
	var out := _up + Vector2(0, world.player.sprite.position.y) - root.position
	var within := out - Vector2(0, MapView.TILE / 2.0 + 1.0)
	var evening := at < INSIDE
	_who.visible = at < SHUT or at >= OPENS.x
	_who.flip_h = false
	if evening:
		var from := _stood - root.position
		var going := at < TO_DOOR
		_who.position = (from.lerp(out, at / TO_DOOR) if going else out.lerp(within, (at - TO_DOOR) / (INSIDE - TO_DOOR))).round()
		var anim := "walk_up" if not going or absf(from.x - out.x) < 4.0 else "walk_left" if from.x > out.x else "walk_right"
		var frames := world.player.sprite.sprite_frames
		var step := frames.get_frame_texture(anim, int(at * 11.0) % frames.get_frame_count(anim)) as AtlasTexture
		_who.texture = step.atlas
		_who.region_rect = step.region
	else:
		_who.position = within.lerp(out, smoothstep(OPENS.y - 0.04, UP, at)).round()
		_wear(0 if at < UP else _woken(), at >= SHUT and at < DRESSED - 0.08)
	var down := smoothstep(INSIDE - 0.06, SHUT, at) * (1.0 - smoothstep(OPENS.x, OPENS.y, at))
	for i in 2:
		var whole := WorldArt.texture(TentArt.FAMILY, "sela_shut", 0, i == 1).region
		_flaps[i].region_rect = Rect2(whole.position, Vector2(whole.size.x, roundf(whole.size.y * down)))
	# Their shadow, till it lies down under the cloth's foot.
	var sunk := roundf(24.0 * smoothstep(LAIN.x, LAIN.y, at))
	var feet := HeroArt.CELL - 7.0
	_shadow.visible = at >= SHUT and at < LAMPS.y
	_shadow.region_rect = Rect2(2 * HeroArt.CELL, 0, HeroArt.CELL, feet - sunk)
	var ground := _flaps[0].position.y + WorldArt.foot(TentArt.FAMILY, "sela_shut").y - 1.0
	_shadow.position = Vector2(roundf(within.x) - HeroArt.CELL / 2.0, ground + sunk - feet)
	_shadow.modulate = Color(SHADOW, SHADOW.a * _flaps[1].self_modulate.a)


## The lamps out one by one, each in a last flicker, and the fire down to its
## embers, then its ash; what lights the room by day comes back with it.
func _show_lamps(dark: float) -> void:
	var back := smoothstep(DAWN + 0.2, ENDS, at)
	var embers := smoothstep(LAMPS.x, CHANGE, at)
	var ash := smoothstep(CHANGE + 0.3, DAWN, at)
	for lamp in _lamps:
		var node: Node2D = lamp["node"] if is_instance_valid(lamp["node"]) else null
		if node == null:
			continue
		var burns := 1.0 - smoothstep(lamp["off"], lamp["off"] + 0.1, at)
		if lamp.has("lit"):
			node.self_modulate.a = burns * (1.0 if _tent == NO_TENT else smoothstep(0.35, 0.7, dark)) if lamp["lit"] else 0.0
		elif lamp["fire"]:
			node.set_meta("energy", lamp["energy"] * maxf(lerpf(lerpf(1.0, 0.42, embers), 0.06, ash), back))
		else:
			node.set_meta("energy", lamp["energy"] * maxf(burns, back))
	var glow := Color.WHITE.lerp(EMBERS, embers).lerp(ASH, ash).lerp(Color.WHITE, back)
	for fire in _fires:
		if fire is CPUParticles2D:
			(fire as CPUParticles2D).emitting = at < CHANGE or at > WAKES
		elif is_instance_valid(fire):
			(fire as CanvasItem).self_modulate = glow


## The night over the tent: the sky come down over the village, its stars
## turning about their pole, each a thread, and the moon across.
func _draw_sky() -> void:
	var near := smoothstep(LAMPS.x + 0.4, CHANGE, at) * (1.0 - smoothstep(DAWN - 0.1, WAKES, at))
	if near <= 0.0:
		return
	var camera := world.camera_rig.camera
	var size := get_viewport_rect().size / camera.zoom
	var corner := camera.global_position - size / 2.0
	var tall := size.y * SKY_DOWN * near
	var tint := SKY.lerp(Color(0.62, 0.36, 0.34, 0.75), smoothstep(DREAMS + 0.2, WAKES, at))
	var solid := tall * 0.25
	_over.draw_rect(Rect2(corner, Vector2(size.x, solid)), tint)
	_over.draw_polygon([corner + Vector2(0, solid), corner + Vector2(size.x, solid), corner + Vector2(size.x, tall), corner + Vector2(0, tall)],
		[tint, tint, Color(tint, 0.0), Color(tint, 0.0)])
	var over := inverse_lerp(LAMPS.x, WAKES, at)
	var pole := corner + Vector2(size.x * 0.46, size.y * 0.02)
	for star in _stars:
		for i in 10:
			var spot := pole + Vector2.from_angle(star.y + TURNS * over - i * 0.009) * star.x
			var low := (spot.y - corner.y) / (size.y * STARS_DOWN * near)
			if low > 0.0 and low < 0.95:
				_over.draw_rect(Rect2(spot.round(), Vector2.ONE), Color(1.0, 0.96, 0.84, minf(1.4 - 1.4 * low, 1.0) * (0.45 + 0.55 * star.z) * near * (1.0 if i == 0 else 0.6 - i * 0.055)))
	var moon := HudArt.texture("moon")
	var way := lerpf(0.1, 0.92, over)
	_over.draw_texture_rect(moon, Rect2((corner + Vector2(size.x * way, size.y * (0.34 - 0.24 * sin(way * PI))) - moon.get_size() / 4.0).round(), moon.get_size() / 2.0), false, Color(1, 1, 1, near))


## The thread off the last candle, blown out.
func _draw_smoke() -> void:
	if _tent != NO_TENT:
		_draw_sky()
		return
	var age := at - LAMPS.y - 0.04
	if _wick == Vector2.INF or age < 0.0 or age > SMOKE_S:
		return
	var from := _over.to_local(_wick)
	for i in mini(18, int(age * 34.0)):
		var fades := (1.0 - age / SMOKE_S) * (1.0 - i / 20.0)
		_over.draw_rect(Rect2((from + Vector2(sin(i * 0.55 - age * 7.0) * i * 0.13, -2.0 - i - age * 5.0)).round(), Vector2.ONE), Color(SMOKE, 0.75 * fades))


## All of the HUD but the clock, slid off the screen by `away`.
func _show_hud(away: float) -> void:
	var hud := world.hud
	hud.dock.position.y = _hud["dock"] + roundf(150.0 * away)
	hud.next.objective_box.position.y = _hud["next"] - roundf(80.0 * away)
	for piece: CanvasItem in _hud["fades"]:
		piece.modulate.a = float(_hud["fades"][piece]) * (1.0 - away)


## The picture `near` the bed, on whole screen pixels.
func _lean(near: float) -> void:
	var rig := world.camera_rig
	rig.follows = false
	var camera := rig.camera
	camera.limit_left = -10000000
	camera.limit_top = -10000000
	camera.limit_right = 10000000
	camera.limit_bottom = 10000000
	camera.offset = Vector2.ZERO
	camera.global_position = (_camera_from.lerp(_camera_to, near) * camera.zoom.x).round() / camera.zoom.x
	camera.reset_smoothing()


func _finish() -> void:
	_let_go()
	world.messages.flash(_line)
	queue_free()


func _exit_tree() -> void:
	_let_go()


## Everything as the morning has it, theirs again.
func _let_go() -> void:
	if _hud.is_empty():
		return
	var hud := world.hud
	_show_hud(0.0)
	_hud = {}
	for lamp in _lamps:
		if is_instance_valid(lamp["node"]):
			if lamp.has("lit"):
				(lamp["node"] as CanvasItem).self_modulate.a = 1.0
			else:
				(lamp["node"] as Node).set_meta("energy", lamp["energy"])
	for fire in _fires:
		if is_instance_valid(fire) and fire is not CPUParticles2D:
			(fire as CanvasItem).self_modulate = Color.WHITE
	for one: Variant in _folk:
		if is_instance_valid(one):
			(one as Node2D).modulate.a = 1.0
	# The day is in the windows only if they wake by day: after a nap till nightfall
	# the village lay in full sun behind the glass of a dark bedroom (Tom).
	var by_night := Weather.lamps_lit(world.map, GameState.world.steps)
	for pane in _panes:
		if is_instance_valid(pane):
			pane.self_modulate.a = 1.0
			pane.visible = not by_night
	for node in _set:
		if is_instance_valid(node):
			node.queue_free()
	world.lights.hour = -1.0
	world.lights.hush = 0.0
	var hero := world.player
	hero.sprite.show()
	hero.drawing.show_shadow(not hero.dead)
	hero.face(Vector2.DOWN)
	hero.set_physics_process(true)
	world.set_process(true)
	world.crossing.passing = false
	var rig := world.camera_rig
	rig.follows = true
	for i in 4:
		rig.camera.set(["limit_left", "limit_top", "limit_right", "limit_bottom"][i], _limits[i])
	rig.cut()
	for glow in _view.night_glows if is_instance_valid(_view) else ([] as Array[Node2D]):
		if is_instance_valid(glow):
			glow.visible = by_night
	hud.update_clock()

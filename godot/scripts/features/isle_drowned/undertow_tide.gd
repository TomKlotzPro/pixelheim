class_name UndertowTide
extends Node2D
## areas: travel
## Undertow's sea as it goes out and comes back (Undertow's hours and heights): how it
## lies over the streets and the walls, who wades, what floats, who is carried off to
## their boat; the shoals in its streets while it is in; the windows shut at this tide;
## and, the first night of winter, those who come back over their own houses.

## How near the hero must be for the sea to go out before them, in cells.
const SEEN_FROM := 9
## So many cells round the streets the bell still tells of it.
const EARSHOT := 16
## The panes that shine at night while the sea is in: two of them, and never the same
## two for long. Lantern-fish, says Marin, if anyone asks him.
const PANES := ["lost_a", "widow", "lost_b"]
const PANE_S := 16.0
const FISH := [Color("f0c655"), Color("d4f0f4"), Color("f46c56")]
const SKIFFS := [Vector2(122, 92), Vector2(276, 104), Vector2(136, 226), Vector2(286, 222), Vector2(208, 160), Vector2(40, 172), Vector2(352, 292)]

var view: MapView
var world: World
## Seconds since the sea began to go out; under 0, it is in.
var seconds := -1.0
var level := Undertow.HIGH
## The houses whose window the hero has shut at this tide.
var shut: Array[String] = []
var washed := 0
var houses := {}
var ferry: Node2D
var _looks: Array[ShaderMaterial] = []
var _heights := {}
var _all: StaticBody2D
var _canal: StaticBody2D
var _struck := 0
var _played := 0.0
var _in := true
var _afloat := false
var _sailed_over := false
var _panes: Array[Sprite2D] = []
var _skiffs: Array[Node2D] = []


## The look of something under this sea whose foot stands at `stands`.
func look(stands: float, ground := false) -> ShaderMaterial:
	var made := ShaderMaterial.new()
	made.shader = UndertowLayer.LOOK
	made.set_shader_parameter("stands", stands)
	made.set_shader_parameter("flat_ground", ground)
	if ground:
		made.set_shader_parameter("deep", load("res://assets/world/isle_drowned_deep.png"))
	_looks.append(made)
	return made


func _ready() -> void:
	light_mask = 0
	z_index = 0
	var deep: Image = (load("res://assets/world/isle_drowned_deep.png") as Texture2D).get_image()
	if deep.is_compressed():
		deep.decompress()
	var canal: Array[Vector2i] = []
	for cell in Undertow.streets():
		var middle := Undertow.own(cell) * MapView.TILE + Vector2i(8, 8)
		_heights[cell] = float(roundi(deep.get_pixelv(middle).r * 255.0) - 64)
		if Undertow.CANAL.has_point(Undertow.own(cell)) and not Undertow.FERRY.has_point(Undertow.own(cell)):
			canal.append(cell)
	_all = _walls(Undertow.streets())
	_canal = _walls(canal)
	_canal.collision_layer = 0
	for id: String in PANES:
		var pane := WorldArt.sprite(UndertowLayer.FAMILY, id, true)
		pane.material = Lights.unshaded()
		pane.modulate = Color(0.6, 0.95, 0.8, 0.0)
		(houses[id] as Node2D).add_child(pane)
		_panes.append(pane)
	_lay(true)
	_stand_at(Undertow.HIGH)


func _walls(cells: Array[Vector2i]) -> StaticBody2D:
	var body := StaticBody2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2.ONE * MapView.TILE
	for cell in cells:
		var shape := CollisionShape2D.new()
		shape.shape = box
		shape.position = MapView.center(cell)
		body.add_child(shape)
	add_child(body)
	return body


## The streets are water one sails over (`in_now`), or ground one walks.
func _lay(in_now: bool) -> void:
	_in = in_now
	for cell in Undertow.streets():
		view.data.grid[cell] = "shore" if in_now else "sand"
		if in_now:
			view.data.shallows.erase(cell)
			view.data.drag.erase(cell)
	_all.collision_layer = 1 if in_now else 0


func out() -> bool:
	return seconds >= 0.0


## The sea goes out, now. `from`: so many seconds of it gone by already.
func go_out(from := 0.0) -> void:
	seconds = from
	shut = []
	_struck = 0
	for each: float in Undertow.strokes():
		_struck += 1 if each < from else 0
	_lay(false)
	_boat_goes_too(from > 0.0)
	view.data.shallows_lip = Wading.SEA_LIP
	if from <= 0.0:
		Sound.play("douse", true, 0.5, -4.0)
		world.messages.flash(Text.t("The sea is going out."))


## Her rope gives: left over the streets, she goes out with the sea and lies off the pier.
func _boat_goes_too(at_once: bool) -> void:
	var boat := Boat.here
	if not is_instance_valid(boat) or Boat.under_way() or not Undertow.STREETS.merge(Undertow.CAUSEWAY).grow(1).has_point(Undertow.own(Packs.cell_of(boat.position))):
		return
	var to := Undertow.at(BERTH)
	GameState.settlement.boat = {"x": to.x, "y": to.y, "way": boat.way}
	GameState.mark_dirty()
	if at_once:
		boat.position = Packs.middle(to)
	else:
		var drift := boat.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		drift.tween_property(boat, "position", Packs.middle(Undertow.at(Vector2i(21, 20))), 4.0).set_trans(Tween.TRANS_SINE)
		drift.tween_property(boat, "position", Packs.middle(to), 4.0).set_trans(Tween.TRANS_SINE)


const BERTH := Vector2i(24, 18)


func _physics_process(delta: float) -> void:
	if world == null or world.map == null or world.map != view.data:
		return
	var calm: bool = GameState.settings.reduce_motion
	if not calm:
		_played += delta
		for made in _looks:
			made.set_shader_parameter("seconds", _played)
	_over_roofs()
	var hero := world.player
	if not out():
		if not hero.aloft and hero.visible and _heights.has(Packs.cell_of(hero.position)):
			# A save made in the streets: the tide it was made at has a while to go.
			go_out(Undertow.EBB_S + Undertow.DRY_S * 0.5)
		elif Undertow.waits(GameState) and _seen():
			Undertow.spend(GameState)
			go_out()
		queue_redraw()
		return
	# Watched from the belfry, the last of the streets goes sooner.
	var creeps := seconds > Undertow.EBB_S + 4.0 and seconds < Undertow.EBB_S + Undertow.DRY_S + Undertow.RISE_S
	seconds += delta * (UndertowPerch.HURRIES if creeps and is_instance_valid(UndertowPerch.taken) else 1.0)
	_stand_at(Undertow.level(seconds))
	_strike()
	if not hero.aloft and hero.visible:
		_wet(hero)
	if Undertow.over(seconds):
		seconds = -1.0
		_lay(true)
		_canal.collision_layer = 0
		for id: String in houses:
			_shutters(id, false)
		shut = []
	queue_redraw()


## Whether the hero is where they would see it go: on the green, or aboard, once they
## have sailed over the roofs and are off them again.
func _seen() -> bool:
	var cell := Undertow.own(Packs.cell_of(world.player.position))
	if not world.player.aloft:
		return Rect2i(Vector2i.ZERO, Offing.ISLES[Undertow.ISLE]["size"]).has_point(cell)
	var whole := Undertow.STREETS.merge(Undertow.CAUSEWAY)
	_sailed_over = _sailed_over and whole.grow(SEEN_FROM).has_point(cell) or whole.has_point(cell)
	return _sailed_over and not whole.grow(2).has_point(cell)


func _stand_at(high: float) -> void:
	level = high
	for made in _looks:
		made.set_shader_parameter("level", level)
	var floats := level >= Undertow.LIFTS
	if floats != _afloat and ferry != null:
		_afloat = floats
		var sprite: Sprite2D = ferry.get_child(0)
		sprite.texture = WorldArt.texture(UndertowLayer.FAMILY, "ferry_up" if floats else "ferry_sunk")
	if ferry != null:
		# She rises with it, and stays down among the roofs once it is over them.
		var lifted := clampf(level - 1.0, 0.0, 10.0)
		ferry.get_child(0).position.y = -roundf(lifted)
		(ferry.get_child(0) as Sprite2D).material.set_shader_parameter("stands", 1.0 if level > 26.0 or not floats else level + 1.0)


func depth(cell: Vector2i) -> float:
	if not _heights.has(cell):
		return -1.0
	if Undertow.FERRY.has_point(Undertow.own(cell)) and _afloat:
		return level - 20.0
	return level - float(_heights[cell])


## Who walks there wades, then is carried off.
func _wet(hero: Player) -> void:
	for cell: Vector2i in _heights:
		var under := depth(cell)
		if under >= Undertow.WADES:
			view.data.shallows[cell] = true
			view.data.drag[cell] = 0.85 if under < 5.0 else 0.65
		elif view.data.shallows.has(cell):
			view.data.shallows.erase(cell)
			view.data.drag.erase(cell)
	var on := Packs.cell_of(hero.position)
	var ebbs := seconds < Undertow.EBB_S
	_all.collision_layer = 1 if ebbs and level > Undertow.STREETS_UNDER * 0.5 else 0
	_canal.collision_layer = 1 if level - 1.0 >= Undertow.SWEEPS and not Undertow.CANAL.has_point(Undertow.own(on)) else 0
	if not ebbs and depth(on) >= Undertow.SWEEPS and not world.crossing.passing and not hero.stepping:
		_wash(hero)


## Off their feet and back to the green, wet, with a fish.
func _wash(hero: Player) -> void:
	washed += 1
	Sound.play("fish_cast")
	hero.stepping = true
	var bank: Vector2i = Offing.ISLES[Undertow.ISLE]["landings"][0]
	var carried := hero.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	carried.tween_property(hero, "global_position", Packs.middle(bank), 0.1 if GameState.settings.reduce_motion else 1.1).set_trans(Tween.TRANS_SINE)
	carried.tween_callback(func() -> void:
		hero.stepping = false
		hero.face(Vector2.DOWN)
		GameState.pack.add_item("fresh_fish")
		GameState.pack_changed()
		Sound.play("fish_catch")
		world.messages.flash(Text.t("The sea puts you down by your boat, very wet, with a fish.")))


func _strike() -> void:
	var when: Array = Undertow.strokes().keys()
	if _struck < when.size() and seconds >= float(when[_struck]):
		_struck += 1
		# Told to who may get wet: two isles off, over a game of bowls, it was no news of theirs.
		if not Undertow.STREETS.grow(EARSHOT).has_point(Undertow.own(world.player_cell)):
			return
		toll(_struck)
		var said: String = [Text.t("One stroke: it is in the gutters."), Text.t("Two strokes: it is over your boots."), Text.t("Three strokes: it wants its streets back.")][_struck - 1]
		world.messages.flash(said)


## The belfry's bell, so many strokes.
func toll(times: int, db := -3.0) -> void:
	var rings := create_tween()
	for i in times:
		rings.tween_callback(Sound.play.bind("forge_strike", false, 0.42, db))
		rings.tween_interval(1.1)


## Her boat goes over the roofs while they are under, whoever stands further down the
## screen; out of it, back among what stands.
func _over_roofs() -> void:
	if not is_instance_valid(Boat.here):
		return
	var above := not out() and Undertow.STREETS.grow(4).has_point(Undertow.own(Packs.cell_of(Boat.here.position)))
	Boat.here.z_index = 1 if above else 0


# --- The windows ---------------------------------------------------------------------

func shut_window(id: String) -> void:
	if id in shut:
		return
	shut.append(id)
	_shutters(id, true)
	Sound.play("door", true, 1.25, -4.0)


func _shutters(id: String, on: bool) -> void:
	var root: Node2D = houses[id]
	var leaves: Node = root.get_node_or_null("leaves")
	if leaves != null:
		leaves.queue_free()
		root.remove_child(leaves)
	if not on:
		return
	var sprite := WorldArt.sprite(UndertowLayer.FAMILY, "shut")
	sprite.name = "leaves"
	var hole: Array = WorldArt.about(UndertowLayer.FAMILY, id)["window"]
	# Held at the house's own foot, which the sea's line is counted from.
	sprite.offset += Vector2(hole[0], hole[1]) - WorldArt.foot(UndertowLayer.FAMILY, id)
	sprite.material = (root.get_child(0) as Sprite2D).material
	root.add_child(sprite)


# --- Drawn over it -----------------------------------------------------------------

## The first night of winter: a boat over each house, a lantern in it.
func gather(on: bool) -> void:
	if on == not _skiffs.is_empty():
		return
	for each in _skiffs:
		each.queue_free()
	_skiffs = []
	if not on:
		return
	for i in SKIFFS.size():
		var art := "skiff_%d" % i
		var root := UndertowLayer.stand(view, art, Vector2(Undertow.at(Vector2i.ZERO) * MapView.TILE) + (SKIFFS[i] as Vector2), Npc.rim_material())
		root.z_index = 1
		var shines := WorldArt.sprite(UndertowLayer.FAMILY, art, true)
		shines.material = Lights.unshaded()
		root.add_child(shines)
		var halo := LightsLayer.halo_of(34, 0.55)
		halo.position = Vector2(0, -28)
		root.add_child(halo)
		# Its light again on the water, in strokes.
		for k in 4:
			var stroke := ColorRect.new()
			stroke.mouse_filter = Control.MOUSE_FILTER_IGNORE
			stroke.color = Color(Lights.LANTERN, 0.5 - k * 0.1)
			stroke.size = Vector2(9 - k * 2, 1)
			stroke.position = Vector2(k - 4 + (k % 2) * 3, 4 + k * 4)
			stroke.material = Lights.unshaded()
			root.add_child(stroke)
		root.set_meta("home", root.position)
		_skiffs.append(root)


func here() -> int:
	return _skiffs.size()


func _process(delta: float) -> void:
	var dark := level > 60.0 and Weather.lamps_lit(view.data, GameState.world.steps)
	var turn := int(GameClock.played() / PANE_S) % PANES.size()
	for i in _panes.size():
		_panes[i].modulate.a = move_toward(_panes[i].modulate.a, 0.55 if dark and i != turn else 0.0, delta * 0.7)
	if GameState.settings.reduce_motion:
		return
	for i in _skiffs.size():
		var home: Vector2 = _skiffs[i].get_meta("home")
		_skiffs[i].position = (home + Vector2(sin(_played * 0.3 + i * 1.7) * 7.0, sin(_played * 0.9 + i * 2.3) * 1.5)).round()


## Shoals about the streets, and one that turns the corner by the baker's.
func _draw() -> void:
	if level < 20.0:
		return
	var from := Vector2(Undertow.at(Vector2i.ZERO) * MapView.TILE)
	for shoal in 3:
		var t := _played * (9.0 + shoal * 2.0) + shoal * 140.0
		for i in 7:
			var along := _round(t - i * 9.0 - (i % 3) * 3.0, shoal)
			var ahead := _round(t - i * 9.0 - (i % 3) * 3.0 + 3.0, shoal)
			var p := (from + along + Vector2((i % 2) * 4.0, (i % 3) * 5.0 - 5.0)).round()
			var way := signf(ahead.x - along.x)
			var ink: Color = Color(FISH[shoal], 0.85)
			var dark := Color("1b2f57", 0.5)
			draw_rect(Rect2(p + Vector2(-2, 5), Vector2(5, 1)), dark)
			draw_rect(Rect2(p + Vector2(-2, 0), Vector2(5, 2)), ink)
			draw_rect(Rect2(p + Vector2(-4.0 if way >= 0.0 else 3.0, -1), Vector2(2, 1)), ink)
			draw_rect(Rect2(p + Vector2(-4.0 if way >= 0.0 else 3.0, 2), Vector2(2, 1)), ink)


## A shoal's way round the streets, `far` pixels along it, in the isle's pixels.
static func _round(far: float, shoal: int) -> Vector2:
	var ways: Array = [
		[Vector2(70, 150), Vector2(330, 150), Vector2(330, 274), Vector2(180, 274), Vector2(180, 150)],
		[Vector2(340, 168), Vector2(208, 168), Vector2(208, 80), Vector2(190, 276), Vector2(330, 282)],
		[Vector2(72, 170), Vector2(72, 272), Vector2(190, 272), Vector2(200, 170)]]
	var way: Array = ways[shoal]
	var whole := 0.0
	for i in way.size():
		whole += (way[i] as Vector2).distance_to(way[(i + 1) % way.size()])
	var left := fposmod(far, whole)
	for i in way.size():
		var a: Vector2 = way[i]
		var b: Vector2 = way[(i + 1) % way.size()]
		var long := a.distance_to(b)
		if left <= long:
			return a.lerp(b, left / long)
		left -= long
	return way[0]

class_name RebuildRise
extends Node2D
## areas: town story
## A building rising on the town's tour (PIX-264). Tom found the tour after
## the board "an empty screen": the camera stopped on a finished house with
## a line under it. Now a project's stop shows the town as it stood a moment
## before - the ruin's ash with its burnt fence and rubble, or a plot's
## frame - from the moment the tour opens; at the stop the ruin gives way
## in a cloud of dust to a frame of new timber, the house goes up over it
## from its foot to its roof and its props spring up, and it lands with a
## squash and a burst of confetti; then its name and what it brings. With
## Reduce motion the ruin gives way to the building after a beat: a plain cut.
##
## The town's own drawing is never rebuilt. The town as it stood is drawn
## over it from the plan (GroundLayer.draw_ground on the map without the
## project), a little past the project so the ground's soft tones meet, and
## dissolves in the ground's own 2px Bayer blocks, every layer of it the
## same pixels at once (a fade let its ground show through its houses); the
## new houses wait hidden, a copy of each going up in their place; its props
## and lights wait hidden too. The old ground covers the new until the new is going up on it,
## so the stop never shows an empty plot or a black frame. It runs while
## the tour holds the world (PROCESS_MODE_ALWAYS), the old town under the
## actors, the new houses among them.
##
## The hero's own house grows the same way, out of the one it was
## (`grown_from`) in place of a ruin.

const TILE := MapView.TILE
## Where the harness and the look book find one.
const GROUP := &"rebuild_rise"
## How far around the project the old town is drawn: past the soft edge of
## the ash's tone, which PIX-247 bends up to a cell and a half off the grid.
const MARGIN := 2
## The ruin stands a moment as the camera settles on it, then gives way: a
## cloud of dust, the rubble sinking into it, the old town dissolving block
## by block into the new over GIVE_SECONDS.
const HOLD := 0.25
const GIVE_SECONDS := 0.45
## The building goes up RISE_FROM into the stop and stands RISE_SECONDS
## later, dust off both its ends every COURSE pixels; each prop springs up
## over POP_SECONDS.
const RISE_FROM := 0.45
const RISE_SECONDS := 0.9
const COURSE := 24
const POP_SECONDS := 0.3
## As it lands: squashed on its footing, springing back.
const SQUASH := Vector2(1.04, 0.9)
const SQUASH_SECONDS := 0.22
## Reduce motion: the ruin stands this long, then the building does.
const STILL_BEAT := 0.6

var world: World
var project_id := ""
## The picture the hero's house had, when it is that house that rises.
var grown_from := ""
## "ruin" until the stop plays it, "rising", then "built" (the harness
## reports it).
var phase := "ruin"

## Set when the town changes under the tour (RevealScreen._change_town): the
## view this stop has of it (map pixels), the town that was on the screen till
## then, still lying over the new one, what stood in it and is gone, and what is
## new in this view, in place of a past drawn again.
var zone := Rect2()
var left: MapView
var gone: Array[Node2D] = []
var fresh: Array[Node2D] = []
## An age's own house, raised at a stop of its own.
var raises := Rect2i()

var _view: MapView
var _footprint: Array[Rect2i] = []
## The town as it stood, over the town as it stands, and the materials it's
## drawn with (each dissolves it).
var _past: Node2D
var _past_materials: Array[ShaderMaterial] = []
## The ruin's own props (burnt fence, rubble, a plot's stakes), to sink.
var _rubble: Array[Node2D] = []
## Each new building: {"root": on its foot, "house": its picture, "whole": all
## of it on its sheet, "frame": the timber it goes up on (null for none)}.
var _buildings: Array[Dictionary] = []
## Each new flat flower in a node of its own, standing on its cell's foot.
var _blooms: Array[Node2D] = []
## The town's own props in the footprint (lamps, stalls, the fountain).
var _props: Array[Node2D] = []
## [layer, cell, source, coords, alternative] lifted out of the town's flowers.
var _lifted: Array = []
## The houses, window lights, glows and chimney smoke waiting: node -> was visible.
var _hidden := {}
## The rise's own timeline and the props' springs, stopped if it's stood at
## once.
var _tweens: Array[Tween] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group(GROUP)
	_view = world.view
	if raises.has_area():
		_footprint.append(raises)
	elif grown_from != "":
		_footprint.append(HouseArt.own_rect(_view))
	elif project_id != "":
		_footprint.assign(Town.footprint(project_id))
	if zone.has_area():
		_take_over()
		return
	_draw_past()
	_lift_houses()
	_lift_flowers()
	_hold_back()


## The town that was on the screen, just as it was: nothing of it changes till
## the stop plays.
func _take_over() -> void:
	# Only what is new goes up: one that stood already stands on.
	_footprint = _footprint.filter(func(rect: Rect2i) -> bool:
		return zone.intersects(Rect2(rect.position * TILE, rect.size * TILE)) and (raises.has_area() or not _view.houses.has(rect) or _view.houses[rect] in fresh))
	_past = left.under if left != null else Node2D.new()
	if left == null:
		add_child(_past)
	else:
		_dissolves(left)
	_rubble.assign(gone)
	# A house goes up as a house, whoever's it is.
	for rect: Rect2i in _view.houses:
		if _view.houses[rect] in fresh and rect not in _footprint:
			_footprint.append(rect)
	_lift_houses()
	_hold_lights()
	for node in fresh:
		if not _hidden.has(node):
			node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
			_hide(node)
			_props.append(node)


## From play() until it stands: when its name shows.
static func seconds() -> float:
	return STILL_BEAT if GameState.settings.reduce_motion else RISE_FROM + RISE_SECONDS


## The stop has come: the ruin gives way and the building goes up (or,
## with Reduce motion, simply stands after a beat).
func play() -> void:
	if phase != "ruin":
		return
	phase = "rising"
	var timeline := create_tween()
	_tweens.append(timeline)
	if GameState.settings.reduce_motion:
		timeline.tween_interval(STILL_BEAT)
		timeline.tween_callback(func() -> void:
			Sound.play("rebuild")
			finish())
		return
	for building: Dictionary in _buildings:
		_raise(building)
	_spring_up()
	timeline.tween_interval(HOLD)
	timeline.tween_callback(_give_way)
	timeline.tween_interval(seconds() - HOLD)
	timeline.tween_callback(_land)


## Stands the building at once, as the town has it (the stop's end, a key
## pressed mid-rise, the tour skipped): the lifted cells back in the town's
## layers, its props and lights back, the old town gone. The confetti falls
## on a moment; then this goes too.
func finish() -> void:
	if phase == "built":
		return
	phase = "built"
	for tween in _tweens:
		if tween.is_valid():
			tween.kill()
	for item: Array in _lifted:
		if is_instance_valid(item[0]):
			(item[0] as TileMapLayer).set_cell(item[1], item[2], item[3], item[4])
	_lifted.clear()
	for node: Variant in _hidden:
		if is_instance_valid(node):
			(node as CanvasItem).visible = _hidden[node]
	_hidden.clear()
	for i in _props.size():
		var prop: Variant = _props[i]
		if is_instance_valid(prop):
			(prop as Node2D).scale = Vector2.ONE
			(prop as Node2D).physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_INHERIT
			(prop as Node2D).reset_physics_interpolation()
	_past.queue_free()
	if left != null:
		left.stand.queue_free()
	for building: Dictionary in _buildings:
		(building["root"] as Node2D).queue_free()
	for bloom in _blooms:
		bloom.queue_free()
	var linger := create_tween()
	linger.tween_interval(Stage.CONFETTI_SECONDS)
	linger.tween_callback(queue_free)


## The town as it stood, around the project: its ground, houses and flat
## decor (MapView's own drawing of the map without it), and the ruin's
## props standing in it.
func _draw_past() -> void:
	if grown_from != "":
		_past = _among_actors(HouseArt.foot_of(_footprint[0]))
		var old := WorldArt.sprite(HouseArt.family_of(grown_from), grown_from)
		old.material = _view.ground_tint.duplicate()
		(old.material as ShaderMaterial).set_shader_parameter("strength", 0.0)
		_past_materials.append(old.material)
		_past.add_child(old)
		return
	var done := Town.done_projects(GameState.settlement)
	done.erase(project_id)
	var before := MapData.load_tiered("town", done, int(GameState.settlement.house.get("tier", 1)))
	var past := MapView.new(before, null)
	past.plan(before.spawn)
	var windows: Array[Rect2i] = []
	for rect in _footprint:
		windows.append(rect.grow(MARGIN))
	_past = GroundLayer.draw_ground(past, windows)
	add_child(_past)
	var burnt: Array[Sprite2D] = []
	for frame in past.frames:
		if _inside((frame["rect"] as Rect2i).position):
			var parts := HouseArt.slabs(frame)
			burnt.append(parts.pop_back())
			for part in parts:
				_past.add_child(part)
	for prop: Dictionary in past.outdoor_props["props"]:
		if _inside(prop["cell"]):
			var piece := _still_prop(past, prop)
			_past.add_child(piece)
			_rubble.append(piece)
	# Its front posts before the rubble inside.
	for part in burnt:
		_past.add_child(part)
	_dissolves(past)


## What `past` draws untoned (houses, spans, the rubble) takes the ground's
## shader at no strength, so all of it can dissolve as one.
func _dissolves(past: MapView) -> void:
	var plain := past.ground_tint.duplicate() as ShaderMaterial
	plain.set_shader_parameter("strength", 0.0)
	_past_materials.append(plain)
	for node: Node in _past.find_children("*", "", true, false):
		var item := node as CanvasItem
		if item == null:
			continue
		if item.material == null:
			item.material = plain
		elif item.material is ShaderMaterial and not _past_materials.has(item.material):
			_past_materials.append(item.material as ShaderMaterial)


## A prop of the town as it stood on `past`, still (a lamp unlit, PIX-311,
## in the look the live town gives it: PropsLayer.lamp_look), on its foot.
func _still_prop(past: MapView, prop: Dictionary) -> Node2D:
	var foot: Rect2 = prop["foot"]
	var sort_y := foot.end.y if foot.has_area() else float(TILE)
	var root := Node2D.new()
	root.position = Vector2(prop["cell"] * TILE) + Vector2(0, sort_y)
	var art: String = prop["art"]
	if prop["kind"] == "lamp":
		art = String(LampArt.LOOKS[PropsLayer.lamp_look(past, prop["cell"])]) + "_off"
	var sprite := WorldArt.sprite("things", art)
	sprite.position = Vector2(HamletArt.cells_wide(prop["art"]) * TILE / 2.0, 0)
	root.add_child(sprite)
	return root


## The new houses hidden, a copy of each on its foot to go up, on the frame of
## new timber of its size.
func _lift_houses() -> void:
	for rect in _footprint:
		var stood: Node2D = _view.houses.get(rect)
		if stood == null:
			continue
		_hide(stood)
		var root := _among_actors(stood.position)
		root.visible = false
		var timber := HouseArt.sized("raised", rect, 0)
		var frame: Sprite2D = null
		if timber != "":
			frame = WorldArt.sprite(HouseArt.family_of(timber), timber)
			root.add_child(frame)
		var house := (stood.get_child(0) as Sprite2D).duplicate() as Sprite2D
		house.texture = house.texture.duplicate()
		root.add_child(house)
		_buildings.append({"root": root, "house": house, "whole": (house.texture as AtlasTexture).region, "offset": house.offset, "frame": frame})


## A node on its foot `at`, sorted with what stands before and behind it (a line
## of washing hung over the roof that rose in front of it), and never held.
func _among_actors(at: Vector2) -> Node2D:
	var node := Node2D.new()
	node.position = at
	node.process_mode = Node.PROCESS_MODE_ALWAYS
	_view.actors.add_child(node)
	return node


## The flat flowers it plants, each lifted into a node standing on its
## cell's foot, to spring up.
func _lift_flowers() -> void:
	var flowers: TileMapLayer = _view.layers.get("flowers")
	if flowers == null:
		return
	for rect in _footprint:
		for cell in _cells(rect):
			if flowers.get_cell_source_id(cell) < 0:
				continue
			var bloom := Node2D.new()
			bloom.position = Vector2(cell.x * TILE, (cell.y + 1) * TILE)
			bloom.visible = false
			var copy := _lift(flowers, [cell])
			copy.position = -bloom.position
			bloom.add_child(copy)
			add_child(bloom)
			_blooms.append(bloom)


## `cells` of `layer` taken out of it, into a copy of their own (null when
## it holds none of them); finish() puts them back.
func _lift(layer: TileMapLayer, cells: Array) -> TileMapLayer:
	var copy: TileMapLayer = null
	for cell: Vector2i in cells:
		var source := layer.get_cell_source_id(cell)
		if source < 0:
			continue
		if copy == null:
			copy = TileMapLayer.new()
			copy.tile_set = layer.tile_set
			copy.material = layer.material
			copy.rendering_quadrant_size = layer.rendering_quadrant_size
		var coords := layer.get_cell_atlas_coords(cell)
		var alternative := layer.get_cell_alternative_tile(cell)
		copy.set_cell(cell, source, coords, alternative)
		_lifted.append([layer, cell, source, coords, alternative])
		layer.erase_cell(cell)
	return copy


## What else of the new building the town shows waits until it stands:
## its props, its window lights, glows and chimney smoke.
func _hold_back() -> void:
	for cell: Vector2i in _view.prop_nodes:
		var prop: Node2D = _view.prop_nodes[cell]
		if _inside(cell) and is_instance_valid(prop):
			# Sprung up outside the physics ticks the actors are drawn from.
			prop.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
			_hide(prop)
			_props.append(prop)
	_hold_lights()


func _hold_lights() -> void:
	for node: Node in _view.props.get_children():
		if node is Node2D and _inside(Vector2i(((node as Node2D).position / TILE).floor())):
			_hide(node as Node2D)


func _hide(node: CanvasItem) -> void:
	if not _hidden.has(node):
		_hidden[node] = node.visible
	node.visible = false


## The ruin gives way: a cloud of dust off it, its rubble sinking, the town
## as it stood dissolving into the town as it stands.
func _give_way() -> void:
	Sound.play("ruin_falls" if left != null or not zone.has_area() else "rebuild")
	var dissolve := func(at: float) -> void:
		for material in _past_materials:
			material.set_shader_parameter("dissolve", at)
	# Not a tween of theirs: a town that was on the screen is held with the world.
	var melt := create_tween()
	_tweens.append(melt)
	melt.tween_method(dissolve, 0.0, 1.0, GIVE_SECONDS)
	if left != null:
		# Its smoke with it, which doesn't melt.
		melt.tween_callback(left.under.hide)
		melt.tween_callback(left.stand.hide)
	# Untyped: some of it went with the folk of the old town (Arrival._leave).
	for piece: Variant in _rubble:
		if not is_instance_valid(piece):
			continue
		var sink := create_tween()
		_tweens.append(sink)
		sink.tween_property(piece, "scale:y", 0.05, GIVE_SECONDS).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	var fx: WorldFx = world.fx
	for rect in _footprint:
		_dust_cloud(rect)
		for x in range(rect.position.x, rect.end.x, 2):
			fx.dust(Vector2(x * TILE + TILE / 2.0, rect.end.y * TILE - 2), true)


## The frame stands as the ruin gives way, then the house goes up over it, from
## its foot to the top of its chimneys, dust off its ends on the way.
func _raise(building: Dictionary) -> void:
	var root: Node2D = building["root"]
	var house: Sprite2D = building["house"]
	var whole: Rect2 = building["whole"]
	var fx: WorldFx = world.fx
	var up := func(high: float) -> void:
		var shown := roundf(high)
		(house.texture as AtlasTexture).region = Rect2(whole.position + Vector2(0, whole.size.y - shown), Vector2(whole.size.x, shown))
		house.offset = (building["offset"] as Vector2) + Vector2(0, whole.size.y - shown)
	up.call(1.0)
	house.visible = false
	var rise := create_tween()
	_tweens.append(rise)
	rise.tween_interval(HOLD)
	rise.tween_callback(root.show)
	rise.tween_interval(RISE_FROM - HOLD)
	rise.tween_callback(house.show)
	rise.tween_method(up, 1.0, whole.size.y, RISE_SECONDS)
	rise.tween_callback(func() -> void:
		if building["frame"] != null:
			(building["frame"] as Sprite2D).hide())
	for i in floori(whole.size.y / COURSE):
		var puff := create_tween()
		_tweens.append(puff)
		puff.tween_interval(RISE_FROM + RISE_SECONDS * i * COURSE / whole.size.y)
		puff.tween_callback(func() -> void:
			for side: float in [-1.0, 1.0]:
				fx.dust(root.position + Vector2(side * (whole.size.x / 2.0 - 14.0), -i * COURSE), true))


## The props and flowers spring up out of the ground one after another.
func _spring_up() -> void:
	var popping: Array[Node2D] = []
	popping.append_array(_props)
	popping.append_array(_blooms)
	var step := (RISE_SECONDS - POP_SECONDS) / maxf(1.0, popping.size() - 1)
	var fx: WorldFx = world.fx
	for i in popping.size():
		var node := popping[i]
		# The town's own props stand among the actors, held with the world:
		# a tween of theirs would wait for the tour to end. This one runs.
		var pop := create_tween()
		_tweens.append(pop)
		pop.tween_interval(RISE_FROM + i * step)
		pop.tween_callback(func() -> void:
			node.scale = Vector2(1.0, 0.05)
			node.visible = true
			fx.dust(node.position + Vector2(TILE / 2.0, -2), true))
		pop.tween_property(node, "scale", Vector2.ONE, POP_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## It stands: squashed on its footing and springing back, confetti over it.
func _land() -> void:
	if phase == "built":
		return
	for building: Dictionary in _buildings:
		var root: Node2D = building["root"]
		root.scale = SQUASH
		root.create_tween().tween_property(root, "scale", Vector2.ONE, SQUASH_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for rect in _footprint:
		add_child(Stage.confetti_over(Rect2(Vector2(rect.position) * TILE, Vector2(rect.size) * TILE)))
	var settle := create_tween()
	settle.tween_interval(SQUASH_SECONDS)
	settle.tween_callback(finish)


## Dust billowing off the ruin as it gives way.
func _dust_cloud(rect: Rect2i) -> void:
	var cloud := CPUParticles2D.new()
	cloud.position = Vector2(rect.position * TILE) + Vector2(rect.size * TILE) / 2.0
	cloud.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	cloud.emission_rect_extents = Vector2(rect.size * TILE) / 2.0
	cloud.amount = clampi(rect.get_area() * 2, 8, 64)
	cloud.lifetime = 1.6
	cloud.one_shot = true
	cloud.explosiveness = 0.7
	cloud.direction = Vector2.UP
	cloud.spread = 35.0
	cloud.gravity = Vector2(0, -4)
	cloud.initial_velocity_min = 6.0
	cloud.initial_velocity_max = 16.0
	cloud.scale_amount_min = 2.0
	cloud.scale_amount_max = 4.0
	var fade := Gradient.new()
	fade.set_color(0, Color(0.86, 0.8, 0.68, 0.85))
	fade.set_color(1, Color(0.7, 0.64, 0.52, 0.0))
	cloud.color_ramp = fade
	cloud.z_index = 6
	add_child(cloud)
	cloud.finished.connect(cloud.queue_free)
	cloud.emitting = true


func _inside(cell: Vector2i) -> bool:
	return _footprint.any(func(rect: Rect2i) -> bool: return rect.has_point(cell))


func _cells(rect: Rect2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			out.append(Vector2i(x, y))
	return out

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
## (`grown_from`) in place of a ruin; and their castle out of the king's, at
## its own pace: the ruin, then everybody's works, then the walls going up from
## the gate to both ends, and its flags last of all. A business's wing
## (`project_id` its room's map, Town.wing) goes up against the shop, which
## stands as it was till both have landed.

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
## What the castle rises out of (houses_castle), the works in between, and all
## that takes: the ruin looked at, giving way, the works looked at, the walls,
## then the flags one after another.
const CASTLE_RUIN := "castle_ruin"
const CASTLE_WORKS := "raised_castle"
const CASTLE_HOLD := 0.7
const CASTLE_GIVE := 0.8
const CASTLE_FROM := 2.2
const CASTLE_RISE := 2.4
const CASTLE_CHIMNEYS := 112
const FLAGS_APART := 0.13
const FLAGS_SECONDS := 1.3
## Its walls go up in strips so wide, each so many pixels a second, those at the
## ends so long after the gate's.
const STRIP := 22
const CLIMB := 190.0
const WINGS_LATE := 0.9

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

## The house as it was, over what rises in its place (`grown_from`).
var _old: Node2D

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
	if (castle() or wing()) and not _footprint.is_empty():
		# It melts too, and doesn't sink: a hill's width of wall.
		_stand_old()
		for piece in gone:
			if piece.position == _old.position:
				piece.hide()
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
static func seconds(of_castle := false) -> float:
	if GameState.settings.reduce_motion:
		return STILL_BEAT
	return CASTLE_FROM + CASTLE_RISE + FLAGS_SECONDS if of_castle else RISE_FROM + RISE_SECONDS


func castle() -> bool:
	return grown_from == CASTLE_RUIN


func wing() -> bool:
	return Town.deeds().has(project_id)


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
		if castle():
			_raise_castle(building)
		else:
			_raise(building)
	_spring_up()
	var hold := CASTLE_HOLD if castle() else HOLD
	timeline.tween_interval(hold)
	timeline.tween_callback(_give_way)
	timeline.tween_interval(seconds(castle()) - hold)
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
	if _old != null:
		_old.queue_free()
		world.camera_rig.camera.offset = Vector2.ZERO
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
	if wing():
		_stand_old()
	elif grown_from != "":
		_past = Node2D.new()
		add_child(_past)
		_stand_old()
		return
	var done := Town.raised(GameState.settlement)
	done.erase(project_id)
	var before := MapData.load_tiered("town", done, int(GameState.settlement.house.get("tier", 1)))
	var past := MapView.new(before, null)
	past.plan(before.spawn)
	var windows: Array[Rect2i] = []
	for rect in _ground():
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


## The house as it was, on its foot, to melt into the ground's own blocks; a
## shop, before its bigger self till that has landed.
func _stand_old() -> void:
	var old := WorldArt.sprite(HouseArt.family_of(grown_from), grown_from)
	if wing():
		var shop := Town.rect_of(Town.deeds()[project_id]["house"])
		_old = _among_actors(HouseArt.foot_of(shop))
		_old.add_child(old)
		for entry: Dictionary in _view.door_signs:
			if shop.has_point(entry["door"]):
				var board := ShopSign.build(entry["label"])
				board.position = HouseArt.point(grown_from, Vector2.ZERO, HouseArt.about(grown_from)["sign"])
				_old.add_child(board)
		return
	_old = _among_actors(HouseArt.foot_of(_footprint[0]))
	old.material = _view.ground_tint.duplicate()
	(old.material as ShaderMaterial).set_shader_parameter("strength", 0.0)
	_past_materials.append(old.material)
	_old.add_child(old)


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
		if wing():
			# Nor does the chimney it brings smoke before it is there.
			for thread: Sprite2D in stood.get_meta("smoke", []).slice((HouseArt.about(grown_from)["chimneys"] as Array).size()):
				_hide(thread)
		var root := _among_actors(stood.position)
		root.visible = false
		var own := "raised_" + project_id
		var timber := CASTLE_WORKS if castle() else own if HouseArt.family_of(own) != "" else HouseArt.sized("raised", rect, 0)
		var frame: Sprite2D = null
		if timber != "":
			frame = WorldArt.sprite(HouseArt.family_of(timber), timber)
			root.add_child(frame)
		var house := (stood.get_child(0) as Sprite2D).duplicate() as Sprite2D
		house.texture = house.texture.duplicate()
		root.add_child(house)
		_buildings.append({"root": root, "house": house, "whole": (house.texture as AtlasTexture).region, "offset": house.offset, "frame": frame})
	if _old != null:
		# What it was melts over what it will be.
		_view.actors.move_child(_old, -1)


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
	# The castle's chimneys stand well over the ground it takes.
	var over := Vector2(0, CASTLE_CHIMNEYS if castle() else 0)
	for node: Node in _view.props.get_children():
		if node is Node2D and (_inside(Vector2i(((node as Node2D).position / TILE).floor())) or _inside(Vector2i((((node as Node2D).position + over) / TILE).floor()))):
			_hide(node as Node2D)


func _hide(node: CanvasItem) -> void:
	if not _hidden.has(node):
		_hidden[node] = node.visible
	node.visible = false


## The ruin gives way: a cloud of dust off it, its rubble sinking, the town
## as it stood dissolving into the town as it stands.
func _give_way() -> void:
	Sound.play("ruin_falls" if left != null or not zone.has_area() else "rebuild")
	if castle():
		Sound.play("rumble")
		_shake(4.0, CASTLE_GIVE * 1.5)
	var give := CASTLE_GIVE if castle() else GIVE_SECONDS
	var dissolve := func(at: float) -> void:
		for material in _past_materials:
			material.set_shader_parameter("dissolve", at)
	# Not a tween of theirs: a town that was on the screen is held with the world.
	var melt := create_tween()
	_tweens.append(melt)
	melt.tween_method(dissolve, 0.0, 1.0, give)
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
		sink.tween_property(piece, "scale:y", 0.05, give).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	var fx: WorldFx = world.fx
	for rect in _ground():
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
	var up := _from_foot(house, whole, building["offset"])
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
			for side: float in [1.0] if wing() else [-1.0, 1.0]:
				fx.dust(root.position + Vector2(side * (whole.size.x / 2.0 - 14.0), -i * COURSE), true))


## What shows `sprite` up to so many pixels from its foot; `whole`: all of it on
## its sheet, held by `offset`.
static func _from_foot(sprite: Sprite2D, whole: Rect2, offset: Vector2) -> Callable:
	return func(high: float) -> void:
		var shown := roundf(high)
		(sprite.texture as AtlasTexture).region = Rect2(whole.position + Vector2(0, whole.size.y - shown), Vector2(whole.size.x, shown))
		sprite.offset = offset + Vector2(0, whole.size.y - shown)


## The castle's walls go up over the works from the gate to both ends, the tall
## towers still climbing when the wings stand; then its flags, from the lowest
## to the king's.
func _raise_castle(building: Dictionary) -> void:
	var root: Node2D = building["root"]
	var house: Sprite2D = building["house"]
	var offset: Vector2 = building["offset"]
	var cloth := (house.texture as AtlasTexture).atlas.get_image().get_region(Rect2i(building["whole"]))
	var flags: Array = HouseArt.about("castle_great")["sway"].map(func(box: Array) -> Rect2i: return Rect2i(box[0], box[1], box[2], box[3]))
	flags.sort_custom(func(a: Rect2i, b: Rect2i) -> bool: return a.position.y > b.position.y)
	var bare := cloth.duplicate() as Image
	for flag: Rect2i in flags:
		# The wall behind a banner, from under it; the sky by a pennant, from over it.
		var plain := flag.end.y + 2 if flag.size.y > flag.size.x else maxi(0, flag.position.y - 3)
		for y in range(flag.position.y, flag.end.y):
			bare.blit_rect(cloth, Rect2i(flag.position.x, plain, flag.size.x, 1), Vector2i(flag.position.x, y))
	var walls := ImageTexture.create_from_image(bare)
	house.hide()
	var works := create_tween()
	_tweens.append(works)
	works.tween_interval(CASTLE_HOLD)
	works.tween_callback(root.show)
	works.tween_interval(CASTLE_FROM - CASTLE_HOLD)
	for i in 3:
		works.tween_callback(Sound.play.bind("rebuild"))
		works.tween_interval(CASTLE_RISE / 3.0)
	if building["frame"] != null:
		works.tween_callback((building["frame"] as Sprite2D).hide)
	var puffs: Array[Array] = []
	for x in range(0, bare.get_width(), STRIP):
		var whole := Rect2(x, 0, mini(STRIP, bare.get_width() - x), bare.get_height())
		var drawn := bare.get_region(whole).get_used_rect()
		if not drawn.has_area():
			continue
		var strip := house.duplicate() as Sprite2D
		strip.texture = Ink.part(walls, whole)
		var up := _from_foot(strip, whole, offset + Vector2(x, 0))
		up.call(1.0)
		strip.show()
		root.add_child(strip)
		var tall := whole.size.y - drawn.position.y
		var middle := whole.get_center().x + offset.x
		var late := CASTLE_FROM + WINGS_LATE * absf(middle) / -offset.x
		var climb := create_tween()
		_tweens.append(climb)
		climb.tween_interval(late)
		climb.tween_method(up, 1.0, tall, tall / CLIMB)
		# The ruin comes down in dust, and it flies off the masons' hammers.
		for i in 4:
			puffs.append([CASTLE_HOLD + 0.12 * i + randf() * 0.12, Vector2(middle, -randf_range(4.0, 120.0) if i > 0 else -6.0)])
		for high in range(COURSE, int(tall), COURSE * 2):
			puffs.append([late + high / CLIMB, Vector2(middle, -high)])
	for i in flags.size():
		var flag: Rect2i = flags[i]
		var flies := Sprite2D.new()
		flies.texture = Ink.part(ImageTexture.create_from_image(cloth.get_region(flag)), Rect2(Vector2.ZERO, flag.size))
		flies.centered = false
		flies.position = offset + Vector2(flag.position)
		# A banner falls open from its rod, a pennant from its pole.
		flies.scale = Vector2(1.0, 0.05) if flag.size.y > flag.size.x else Vector2(0.05, 1.0)
		flies.hide()
		root.add_child(flies)
		var unfurl := create_tween()
		_tweens.append(unfurl)
		unfurl.tween_interval(CASTLE_FROM + CASTLE_RISE + i * FLAGS_APART)
		unfurl.tween_callback(flies.show)
		unfurl.tween_property(flies, "scale", Vector2.ONE, POP_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for puff in puffs:
		_puff(root, puff[0], puff[1])


## A puff of dust on `root`, `at` from its foot, `after` seconds into the stop.
func _puff(root: Node2D, after: float, at: Vector2) -> void:
	var cloud := AnimatedSprite2D.new()
	cloud.sprite_frames = ItemIcons.effect("smoke", false)
	cloud.position = at.round()
	cloud.flip_h = randf() < 0.5
	cloud.hide()
	cloud.animation_finished.connect(cloud.queue_free)
	root.add_child(cloud)
	var blown := create_tween()
	_tweens.append(blown)
	blown.tween_interval(after)
	blown.tween_callback(cloud.show)
	blown.tween_callback(cloud.play.bind(&"default", randf_range(0.5, 0.9)))


## The ground shakes under it: the camera's own shake waits with the world.
func _shake(strength: float, lasts: float) -> void:
	var camera := world.camera_rig.camera
	var rattle := create_tween()
	_tweens.append(rattle)
	rattle.tween_method(func(at: float) -> void: camera.offset = CameraRig.shake_offset(strength, at, lasts, Vector2.ZERO) / camera.zoom.x, 0.0, lasts, lasts)


## The props and flowers spring up out of the ground one after another.
func _spring_up() -> void:
	var popping: Array[Node2D] = []
	popping.append_array(_props)
	popping.append_array(_blooms)
	var from := CASTLE_FROM if castle() else RISE_FROM
	var step := ((CASTLE_RISE if castle() else RISE_SECONDS) - POP_SECONDS) / maxf(1.0, popping.size() - 1)
	var fx: WorldFx = world.fx
	for i in popping.size():
		var node := popping[i]
		# The town's own props stand among the actors, held with the world:
		# a tween of theirs would wait for the tour to end. This one runs.
		var pop := create_tween()
		_tweens.append(pop)
		pop.tween_interval(from + i * step)
		pop.tween_callback(func() -> void:
			node.scale = Vector2(1.0, 0.05)
			node.visible = true
			fx.dust(node.position + Vector2(TILE / 2.0, -2), true))
		pop.tween_property(node, "scale", Vector2.ONE, POP_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## It stands: squashed on its footing and springing back, confetti over it.
func _land() -> void:
	if phase == "built":
		return
	if wing():
		_old.hide()
	for building: Dictionary in _buildings if not castle() else []:
		var root: Node2D = building["root"]
		root.scale = SQUASH
		root.create_tween().tween_property(root, "scale", Vector2.ONE, SQUASH_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for rect in _footprint:
		var over := Rect2(Vector2(rect.position) * TILE, Vector2(rect.size) * TILE)
		# One burst is a house wide.
		var bursts := ceili(rect.size.x / 14.0)
		for i in bursts:
			add_child(Stage.confetti_over(Rect2(over.position + Vector2(over.size.x / bursts * i, 0), over.size / Vector2(bursts, 1))))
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
	return _ground().any(func(rect: Rect2i) -> bool: return rect.has_point(cell))


## Where the town changes: what goes up, of a shop no more than its wing.
func _ground() -> Array[Rect2i]:
	return [Town.wing(project_id)] as Array[Rect2i] if wing() else _footprint


func _cells(rect: Rect2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			out.append(Vector2i(x, y))
	return out

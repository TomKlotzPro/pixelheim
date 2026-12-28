class_name Telegraph
## areas: combat dungeon
## A danger marked on the ground before it lands (PIX-150, shared by the
## bosses and, PIX-155, the elites): within a bright edge the ground cracks
## open from where the blow comes, and the cracks reach the edge as it lands
## (telegraph.gdshader); hazard stripes with a dark outline that pulse, under
## clear warnings (PIX-160). It then calls `strike` with the shape so the
## caster can hurt whoever still stands in it, flares and cools. Shape helpers
## build the usual lines and circles in map pixels.

const SHADER := preload("res://shaders/telegraph.gdshader")
## How long the struck ground takes to cool, and how round a band's corners
## are.
const COOLS := 0.45
const CORNER := 3.0
## How opaque the stripes pulse, at their height and as they strike.
const PULSE := 0.7
const PULSE_LOW := 0.4
## The group every mark is in, its `strikes_at` when it strikes (GameClock
## seconds): what the harness's hero rolls by (`--roll`).
const TOLD := "told"
## How many points a circle is drawn with.
const POINTS := 20


## Draws `shape` over the ground (under everyone standing on it) and strikes
## after `tell` seconds. Returns the mark (freed by itself after the strike).
## A mark is heard as it's drawn and as it strikes (PIX-210), unless `heard`
## is false (a bite's band under clear warnings, whose foe blips its own tell).
## `turns`: no blow but the ground itself about to change there (a boss's
## second half), told in a cold blue.
static func mark(world: World, shape: PackedVector2Array, tell: float, strike: Callable, heard := true, turns := false) -> Polygon2D:
	var shown := Polygon2D.new()
	shown.polygon = shape
	var clear := GameState.settings.clear_warnings
	if clear:
		_stripe(shown)
	else:
		shown.material = _ground(shape, turns)
	under_actors(world, shown)
	if not turns:
		shown.add_to_group(TOLD)
	shown.set_meta("strikes_at", GameClock.played() + tell)
	if heard:
		Sound.play("mark")
	var telling := shown.create_tween()
	if clear:
		telling.tween_property(shown, "color:a", PULSE, tell * 0.5)
		telling.tween_property(shown, "color:a", PULSE_LOW, tell * 0.5)
	else:
		telling.tween_method(_goes(shown, "told"), 0.0, 1.0, tell)
	telling.tween_callback(func() -> void:
		# Taken back this very frame (cancel), and not gone yet.
		if shown.is_queued_for_deletion():
			return
		shown.set_meta("struck", true)
		if strike.is_valid():
			strike.call(shown.polygon)
		if heard:
			Sound.play("strike")
		var flash := shown.create_tween()
		if clear:
			flash.tween_property(shown, "color", Color(1, 1, 1, 0.95), 0.06)
			flash.tween_property(shown, "color:a", 0.0, 0.25)
		else:
			flash.tween_method(_goes(shown, "spent"), 0.01, 1.0, COOLS)
		flash.tween_callback(shown.queue_free)
	)
	return shown


## `shown` told again over the great `foe` it starts under, and over what
## stands behind them: Fafnyr's own body hid his breath's band, and burnt
## whoever stood in it. Its edge only, and how far it has run, just before
## their feet, so a hero before them stands clear of it. A foe the hero can't
## be lost behind (show_hero) hides no mark.
static func over(shown: Polygon2D, foe: Enemy) -> void:
	if not foe.drawing.shows_hero:
		return
	var before := Node2D.new()
	before.position = Vector2(0, foe.global_position.y + 1.0)
	var again := Polygon2D.new()
	again.polygon = shown.polygon
	again.position = -before.position
	if shown.material is ShaderMaterial:
		again.material = shown.material
		# What tells the shader which of the two it draws.
		again.color.a = 0.5
	else:
		again.color = Color.TRANSPARENT
		_outline(again)
		Lights.unshade(again)
	before.add_child(again)
	foe.add_sibling(before)
	shown.tree_exiting.connect(before.queue_free)


static func _goes(shown: Polygon2D, how: String) -> Callable:
	return func(far: float) -> void: (shown.material as ShaderMaterial).set_shader_parameter(how, far)


## Clear warnings (PIX-160): hazard stripes, a dark outline and a gold edge,
## read by their pattern rather than their red, in the dark as by day.
static func _stripe(shown: Polygon2D) -> void:
	shown.texture = _stripes()
	shown.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	shown.color = Color(1, 1, 1, 0.5)
	_outline(shown)
	Lights.unshade(shown)


static func _outline(shown: Polygon2D) -> void:
	for one: Array in [[4.0, UiStyle.NIGHT], [2.0, UiStyle.GOLD]]:
		var line := Line2D.new()
		line.points = shown.polygon
		line.closed = true
		line.width = one[0]
		line.default_color = one[1]
		shown.add_child(line)


## The cracking ground of `shape`, one of `circle`'s or of `band`'s.
static func _ground(shape: PackedVector2Array, turns: bool) -> ShaderMaterial:
	var middle := Vector2.ZERO
	for point in shape:
		middle += point / shape.size()
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter("middle", middle)
	material.set_shader_parameter("cold", turns)
	if shape.size() == 4:
		var side := shape[1] - shape[0]
		var size := Vector2(side.length(), shape[0].distance_to(shape[3])) / 2.0
		var corner := minf(CORNER, minf(size.x, size.y))
		material.set_shader_parameter("along", side.normalized())
		material.set_shader_parameter("half_size", size - Vector2.ONE * corner)
		material.set_shader_parameter("round_by", corner)
	else:
		# Within the straight sides it is drawn with.
		material.set_shader_parameter("round_by", middle.distance_to(shape[0]) * cos(PI / shape.size()))
	return material


## Takes back a mark that hasn't struck yet (PIX-440: a stun broke the attack
## it told), so it never does; true if it hadn't. One that has struck is left
## its flash. A Variant: a freed mark can't be passed as a node to be checked.
static func cancel(shown: Variant) -> bool:
	if not is_instance_valid(shown) or shown.is_queued_for_deletion() or shown.has_meta("struck"):
		return false
	shown.queue_free()
	return true


## `node` on the ground of `world`, under the layer everyone stands in: a
## mark, a digger's mound (PIX-639: at a fixed index a mark had come to
## stand over it as the world grew, and a boss's checker hid the hero).
static func under_actors(world: World, node: Node) -> void:
	world.add_child(node)
	if world.actors != null and world.actors.get_parent() == world:
		world.move_child(node, world.actors.get_index())


static var _hazard: ImageTexture


## Diagonal gold and dark stripes, four pixels each, tiling.
static func _stripes() -> ImageTexture:
	if _hazard == null:
		var art := Image.create(8, 8, false, Image.FORMAT_RGBA8)
		for y in 8:
			for x in 8:
				art.set_pixel(x, y, UiStyle.GOLD if (x + y) % 8 < 4 else UiStyle.NIGHT)
		_hazard = ImageTexture.create_from_image(art)
	return _hazard


static func circle(center: Vector2, radius: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in POINTS:
		points.append(center + Vector2.RIGHT.rotated(TAU * i / POINTS) * radius)
	return points


## A band from `from` toward `toward`, `length` long and `width` wide.
static func band(from: Vector2, toward: Vector2, length: float, width: float) -> PackedVector2Array:
	var along := (toward - from).normalized()
	if along == Vector2.ZERO:
		along = Vector2.DOWN
	var across := along.orthogonal() * width / 2.0
	var tip := along * length
	return PackedVector2Array([from + across, from + tip + across, from + tip - across, from - across])


## A band as `band` gives it, moved sideways until it lies beside `figure`,
## `air` apart, the shorter way (PIX-571, Tom's call: under clear warnings
## the bite's striped plate lay over the hero's body; it is drawn beside
## them, never over them). One already clear of the figure stays.
static func band_beside(from: Vector2, toward: Vector2, length: float, width: float, figure: Rect2, air := 2.0) -> PackedVector2Array:
	var shape := band(from, toward, length, width)
	var across := (shape[0] - shape[3]).normalized()
	var low := INF
	var high := -INF
	for corner: Vector2 in [figure.position, Vector2(figure.end.x, figure.position.y), figure.end, Vector2(figure.position.x, figure.end.y)]:
		var off := (corner - from).dot(across)
		low = minf(low, off)
		high = maxf(high, off)
	var half := width / 2.0 + air
	if low >= half or high <= -half:
		return shape
	var shift := high + half if high + half <= half - low else low - half
	for i in shape.size():
		shape[i] += across * shift
	return shape

class_name Telegraph
## areas: combat dungeon
## A danger marked on the ground before it lands (PIX-150, shared by the
## bosses and, PIX-155, the elites): a red shape with a bright edge (hazard
## stripes with a dark outline under clear warnings, PIX-160) that pulses
## for its tell, then calls `strike` with the shape so the caster can hurt
## whoever still stands in it, then flashes and fades. Shape helpers build
## the usual lines and circles in map pixels.

const COLOR := Color(1.0, 0.18, 0.08, 0.36)
## How opaque it pulses, at its height and as it strikes: its red stands off
## a night's blue ground as far as it stood off a green one.
const PULSE := 0.7
const PULSE_LOW := 0.4
## The group every mark is in, its `strikes_at` when it strikes (GameClock
## seconds): what the harness's hero rolls by (`--roll`).
const TOLD := "told"
const EDGE := Color(1.0, 0.62, 0.2, 0.95)


## Draws `shape` over the ground (under everyone standing on it) and strikes
## after `tell` seconds. Returns the mark (freed by itself after the strike).
## A mark is heard as it's drawn and as it strikes (PIX-210), unless `heard`
## is false (a bite's band under clear warnings, whose foe blips its own tell).
static func mark(world: World, shape: PackedVector2Array, tell: float, strike: Callable, heard := true) -> Polygon2D:
	var shown := Polygon2D.new()
	shown.polygon = shape
	shown.color = COLOR
	var clear := GameState.settings.clear_warnings
	# Clear warnings (PIX-160): hazard stripes and a dark outline, read by
	# their pattern rather than their red.
	if clear:
		shown.texture = _stripes()
		shown.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		shown.color = Color(1, 1, 1, 0.5)
		var outline := Line2D.new()
		outline.points = shape
		outline.closed = true
		outline.width = 4.0
		outline.default_color = UiStyle.NIGHT
		shown.add_child(outline)
	# A bright edge so the mark reads on grass, stone and water alike.
	var edge := Line2D.new()
	edge.points = shape
	edge.closed = true
	edge.width = 2.0 if clear else 1.5
	edge.default_color = UiStyle.GOLD if clear else EDGE
	shown.add_child(edge)
	# A warning reads in the dark as by day (PIX-221).
	Lights.unshade(shown)
	under_actors(world, shown)
	shown.add_to_group(TOLD)
	shown.set_meta("strikes_at", GameClock.played() + tell)
	if heard:
		Sound.play("mark")
	var pulse := shown.create_tween()
	pulse.tween_property(shown, "color:a", PULSE, tell * 0.5)
	pulse.tween_property(shown, "color:a", PULSE_LOW, tell * 0.5)
	pulse.tween_callback(func() -> void:
		# Taken back this very frame (cancel), and not gone yet.
		if shown.is_queued_for_deletion():
			return
		shown.set_meta("struck", true)
		if strike.is_valid():
			strike.call(shown.polygon)
		if heard:
			Sound.play("strike")
		var flash := shown.create_tween()
		flash.tween_property(shown, "color", Color(1, 1, 1, 0.95) if clear else Color(1.0, 0.75, 0.3, 0.7), 0.06)
		flash.tween_property(shown, "color:a", 0.0, 0.25)
		flash.tween_callback(shown.queue_free)
	)
	return shown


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
	for i in 20:
		points.append(center + Vector2.RIGHT.rotated(TAU * i / 20.0) * radius)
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


## Whether the hero stands in a struck shape; a roll begun at the last
## instant out of it counts for them (Player.judge_roll), once an `attack`.
static func catches(world: World, shape: PackedVector2Array, attack := []) -> bool:
	var player: Player = world.player
	player.judge_roll(func(spot: Vector2) -> bool: return Geometry2D.is_point_in_polygon(spot, shape), attack)
	return not player.dead and Geometry2D.is_point_in_polygon(player.global_position, shape)

class_name Motes
## areas: field rank
## The small life of the world (PIX-225): fireflies at dusk and night over
## the grass and in the woods, dawn's mist over the river and the grass
## (PIX-526), leaves falling in the forests, dust floating in a room's
## light, embers off forges, hearths and camp fires, dust and splashes under
## the hero's feet, sparks where steel meets armour. What glows (fireflies,
## embers, sparks) ignores the dark and blooms at night, and takes no light
## (light_mask 0, as the room's dust: PIX-559, the web compiled a lit
## variant for the fireflies in the frame the lantern first reached them);
## the rest takes the scene's light. Pure: what each looks like and when
## it shows. The Atmosphere node keeps them over the view and fires the
## bursts.

## What the hero's feet kick up from the ground: its dust's colour...
const DUST := {
	"path": Color(0.72, 0.6, 0.42), "sand": Color(0.86, 0.78, 0.55),
	"ash": Color(0.6, 0.57, 0.53), "stone": Color(0.64, 0.64, 0.66),
	"snow": Color(0.95, 0.97, 1.0), "ice": Color(0.84, 0.92, 1.0),
	"bridge": Color(0.66, 0.55, 0.4), "dock": Color(0.66, 0.55, 0.4),
}
## ...or a splash, wading through a bog or the shallows drawn beside the
## Mirefen's boardwalks (PIX-519).
const WADES := ["marsh", "water"]
## Foes in plate or mail, of stone or of iron: steel throws sparks off them.
const ARMOURED := [
	"orc", "boneknight", "golem", "iron_demon", "hollow_guard", "turncoat",
	"turncoat_bowman", "pirate_captain", "mimic", "dragon", "frost_drake", "wyvern",
]
## Fireflies come out as the light goes, from this darkness to full.
const FIREFLY_DUSK := 0.3
const FIREFLY_NIGHT := 0.7
## The airs they keep away from: too hot, too cold, too salt.
const NO_FIREFLIES := ["ash", "frost", "coast"]


## How many fireflies, 0..1: under the sky at dusk and night, but not on the
## Ash, the Frostgate or the coast, not in the rain, not in the fire.
static func fireflies(map: MapData, air: String, dark: float, rain: float) -> float:
	if not Lights.under_sky(map) or air in NO_FIREFLIES:
		return 0.0
	# Not the night the village burns, nor the night it holds (PIX-253 step 9).
	if map.id == "town" and (GameState.progression.prologue != Prologue.DONE or GameState.progression.bells != Bells.NONE):
		return 0.0
	return fireflies_at(dark, rain) * (1.0 - Weather.of_season(map, "winter") - 0.6 * Weather.of_season(map, "autumn"))


## How many are out by the hour's dark and the rain alone.
static func fireflies_at(dark: float, rain: float) -> float:
	return clampf((dark - FIREFLY_DUSK) / (FIREFLY_NIGHT - FIREFLY_DUSK), 0.0, 1.0) * (1.0 - rain)


## Dawn's mist (PIX-526): low over the river and the grass from first light,
## thickest from five till twenty past six, gone by twenty to eight (clock
## minutes).
const MIST_FROM := 260
const MIST_FULL := 300
const MIST_THINS := 380
const MIST_GONE := 460
## An autumn morning keeps it this much longer.
const MIST_LATE := 140
## The airs it never lies in: the Ash too hot, the Frostgate's snow, the
## coast with its own sea mist.
const NO_MIST := ["ash", "frost", "coast"]
## What it lies over: a map's own tiles.
const MISTY := {"grass": true, "flowers": true, "crops": true, "water": true}
## How long and how tall a bank of it is at most (shaders/mist.gdshader tears
## its edges), in pixels, three ways.
const BANKS := [Vector2(176, 34), Vector2(136, 26), Vector2(104, 22)]
## How fast a bank drifts east, px a second, slowest and fastest: those that
## lie on the ground, and those that pass before the trees and the folk.
const MIST_SPEED := Vector2(1.5, 3.0)
const MIST_SPEED_OVER := Vector2(3.5, 6.0)
## What a bank never lies on nor against (a tile's name up to its "_"), at
## these cells along it, there and a row up.
const MIST_WALLS := {"roof": true, "wall": true, "door": true, "mountain": true}
const MIST_CLEAR := [-3, -1, 1, 3, 5]


## How thick dawn's mist lies, 0..1: under the sky at first light, but not
## in the rain, not the night the village burns or holds. Where it lies is
## mist_points' (not over the airs of NO_MIST, cell by cell): the air the
## hero stands in turned the whole mist off and on at a region's edge.
static func mist(map: MapData, steps: float, rain: float) -> float:
	if not Lights.under_sky(map):
		return 0.0
	# Not the night the village burns nor the night it holds, nor their dawns.
	if map.id == "town" and not Weather.village_rains():
		return 0.0
	var minute := DayNight.minute_of(steps)
	var late := MIST_LATE * Weather.of_season(map, "autumn")
	return clampf(minf(inverse_lerp(MIST_FROM, MIST_FULL, minute), inverse_lerp(MIST_GONE + late, MIST_THINS + late, minute)), 0.0, 1.0) * (1.0 - rain)


## Where the mist's banks rise on a map drawn at `origin` (its cell (0, 0)
## in the hero's map's cells), among `cells` (the hero's map's): from each
## cell of `grid` (the ground as drawn) with a misty cell west of it, two
## east and one north, and no house or rock along the bank (MIST_CLEAR); at
## a jitter of its own, so they never line up. A cell off the map counts as misty: the map beside
## carries the mist on and nothing stops at a line. A cell whose region's
## air is in NO_MIST (`regions`) is not misty. `seen` keeps what each of the
## map's cells was found to be from one call to the next (its point, or
## Vector2.INF), so a view moved a cell looks again only at the cells new
## to it: looking at the whole view every step cost about a millisecond.
static func mist_points(grid: Dictionary, size: Vector2i, origin: Vector2i, cells: Rect2i, regions := {}, seen := {}) -> PackedVector2Array:
	var points := PackedVector2Array()
	var own := cells.intersection(Rect2i(origin, size))
	var shift := Vector2(origin * MapView.TILE)
	for y in range(own.position.y - origin.y, own.end.y - origin.y):
		for x in range(own.position.x - origin.x, own.end.x - origin.x):
			var cell := Vector2i(x, y)
			var point: Variant = seen.get(cell)
			if point == null:
				point = _rises(grid, regions, cell)
				seen[cell] = point
			if point != Vector2.INF:
				points.append(shift + (point as Vector2))
	return points


## Where on `cell` a bank rises, in the map's pixels, or Vector2.INF when it
## doesn't: misty there, one cell west, two east and one north, no wall near.
static func _rises(grid: Dictionary, regions: Dictionary, cell: Vector2i) -> Vector2:
	for near: Vector2i in [Vector2i.LEFT, Vector2i.ZERO, Vector2i.RIGHT, Vector2i(2, 0), Vector2i.UP]:
		if not _misty(grid, regions, cell + near):
			return Vector2.INF
	for x: int in MIST_CLEAR:
		for y in range(-1, 1):
			if MIST_WALLS.has(String(grid.get(cell + Vector2i(x, y), "grass")).get_slice("_", 0)):
				return Vector2.INF
	var h := absi(hash(cell))
	return Vector2(cell * MapView.TILE) + Vector2(2 + h % 12, 2 + (h >> 8) % 12)


## Whether the mist lies on `cell` of `grid`: its ground misty, its air not
## one of NO_MIST, off the map misty.
static func _misty(grid: Dictionary, regions: Dictionary, cell: Vector2i) -> bool:
	return MISTY.has(grid.get(cell, "grass")) and not (Weather.AIRS.get(regions.get(cell, ""), "") in NO_MIST)


## Dawn's mist is drawn bank by bank by the Atmosphere, from dice of its own
## (MIST_SEED), not as particles: Godot's CPUParticles2D draws from the
## game's dice as it is made, and emitting from points it draws one for
## every particle, a fixed seed or not (PIX-526's probe), which shifted
## every seeded flow at six. How many banks lie over the view at once (every
## other one before the trees and the folk), how many misty cells round the
## view they all rise from, how long each lies (seconds) and how far either
## side of east it drifts (degrees); from MIST_RISE to MIST_SINK of its life
## it lies whole. Over water, more often than not (MIST_LOW).
const MIST_BANKS := 14
const MIST_CELLS := 70
const MIST_LIFE := 26.0
const MIST_SPREAD := 6.0
const MIST_RISE := 0.2
const MIST_SINK := 0.75
const MIST_LOW := 0.6
const MIST_SEED := 526
## _drift()'s, by how many pictures.
static var _drifts := {}


## How far a bank has risen `share` of the way through its life: out of
## nothing, lying a while, sinking back.
static func mist_risen(share: float) -> float:
	return clampf(minf(share / MIST_RISE, (1.0 - share) / (1.0 - MIST_SINK)), 0.0, 1.0)


## Whether steel throws sparks off a foe.
static func sparks_off(foe_id: String) -> bool:
	return foe_id in ARMOURED


## The kick of a footfall on `tile`: "dust", "splash" or "" (grass, floors).
static func footfall(tile: String) -> String:
	if tile in WADES:
		return "splash"
	return "dust" if DUST.has(tile) else ""


## Particles over a rectangle the Atmosphere keeps on the view.
static func over_view(amount: int, lifetime: float, direction: Vector2, spread: float, speed: Vector2, gravity: Vector2) -> CPUParticles2D:
	var node := CPUParticles2D.new()
	node.amount = amount
	node.lifetime = lifetime
	node.preprocess = lifetime
	node.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	node.direction = direction
	node.spread = spread
	node.initial_velocity_min = speed.x
	node.initial_velocity_max = speed.y
	node.gravity = gravity
	# Lit as what they drift by (what glows takes a material of its own).
	node.material = _drift(1)
	return node


## The material of what drifts by and has so many `pictures`, one for all.
static func _drift(pictures: int) -> ShaderMaterial:
	if not _drifts.has(pictures):
		var made := ShaderMaterial.new()
		made.shader = preload("res://shaders/drift.gdshader")
		made.set_shader_parameter("pictures", float(pictures))
		_drifts[pictures] = made
	return _drifts[pictures]


## `node`'s motes turn over as they drift, `turns` of them in a life at the
## least and the most: `rows` draws its pictures one after the other, `high`
## rows each (drawn()).
static func tumble(node: CPUParticles2D, rows: Array[String], high: int, turns: Vector2) -> void:
	@warning_ignore("integer_division")
	var pictures := rows.size() / high
	var strip: Array[String] = []
	for y in high:
		var row := ""
		for at in pictures:
			row += rows[at * high + y]
		strip.append(row)
	node.texture = drawn(strip)
	node.material = _drift(pictures)
	node.anim_offset_max = 1.0
	node.anim_speed_min = turns.x
	node.anim_speed_max = turns.y


## A picture in white for its motes to colour, a character a pixel: X lit,
## o in shade, a space none.
static func drawn(rows: Array[String]) -> ImageTexture:
	var image := Image.create(rows[0].length(), rows.size(), false, Image.FORMAT_RGBA8)
	for y in rows.size():
		for x in rows[y].length():
			if rows[y][x] != " ":
				image.set_pixel(x, y, Color.WHITE if rows[y][x] == "X" else Color(0.78, 0.76, 0.78))
	return ImageTexture.create_from_image(image)


## A one-shot burst, all at once from a small circle, fired where needed.
static func burst(amount: int, lifetime: float, spread: float, speed: Vector2, gravity: Vector2) -> CPUParticles2D:
	var node := CPUParticles2D.new()
	node.amount = amount
	node.lifetime = lifetime
	node.one_shot = true
	node.explosiveness = 1.0
	node.emitting = false
	node.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	node.emission_sphere_radius = 3.0
	node.direction = Vector2.UP
	node.spread = spread
	node.initial_velocity_min = speed.x
	node.initial_velocity_max = speed.y
	node.gravity = gravity
	# Lit as what they drift by (what glows takes a material of its own).
	node.material = _drift(1)
	return node


## `color` fading to nothing over a particle's life.
static func fading(color: Color) -> Gradient:
	var ramp := Gradient.new()
	ramp.set_color(0, color)
	ramp.set_color(1, Color(color, 0.0))
	return ramp


## Fireflies: slow, wandering, blinking yellow-green, each a bright pixel
## with a faint glow round it, glowing in the dark.
static func make_fireflies() -> CPUParticles2D:
	var node := over_view(45, 5.0, Vector2.UP, 180.0, Vector2(2, 7), Vector2.ZERO)
	var glow := Image.create(3, 3, false, Image.FORMAT_RGBA8)
	glow.set_pixel(1, 1, Color.WHITE)
	for arm: Vector2i in [Vector2i(0, 1), Vector2i(2, 1), Vector2i(1, 0), Vector2i(1, 2)]:
		glow.set_pixelv(arm, Color(1, 1, 1, 0.35))
	node.texture = ImageTexture.create_from_image(glow)
	var blink := Gradient.new()
	blink.set_color(0, Color(0.85, 1.0, 0.45, 0.0))
	blink.set_color(1, Color(0.85, 1.0, 0.45, 0.0))
	blink.add_point(0.2, Color(0.9, 1.0, 0.5, 1.0))
	blink.add_point(0.45, Color(0.85, 1.0, 0.45, 0.15))
	blink.add_point(0.7, Color(0.9, 1.0, 0.5, 1.0))
	node.color_ramp = blink
	node.tangential_accel_min = -6.0
	node.tangential_accel_max = 6.0
	node.material = Lights.glow()
	node.light_mask = 0
	return node


## A leaf turning over as it falls: its face, its edge, its underside in the
## shade, its edge again, and its stem.
const LEAF: Array[String] = [
	"  XX", " XXX", " XX ", "o   ",
	"  XX", " XX ", " X  ", "o   ",
	"   X", "  X ", " o  ", "    ",
	"    ", " XXo", "oooo", "    ",
	"oo  ", "ooo ", " ooX", "    ",
	"    ", "ooo ", " XXo", "    ",
	"    ", "XXXo", "    ", "    ",
	"  XX", "oXX ", "    ", "    ",
]


## Leaves drifting down through the woods, turning over as they fall, in greens
## and autumn browns.
static func make_leaves() -> CPUParticles2D:
	var node := over_view(26, 7.0, Vector2(0.4, 1.0), 30.0, Vector2(6, 14), Vector2(2, 3))
	tumble(node, LEAF, 4, Vector2(2.0, 3.6))
	var hues := Gradient.new()
	hues.set_color(0, Color(0.42, 0.62, 0.28))
	hues.set_color(1, Color(0.78, 0.55, 0.22))
	hues.add_point(0.5, Color(0.62, 0.68, 0.26))
	node.color_initial_ramp = hues
	return node


## The leaves of autumn, coming down everywhere there are trees, on the wind.
static func make_fallen_leaves() -> CPUParticles2D:
	var node := over_view(110, 6.0, Vector2(0.9, 1.0), 26.0, Vector2(12, 28), Vector2(4, 3))
	tumble(node, LEAF, 4, Vector2(2.4, 4.6))
	node.color_initial_ramp = _hues([Color(0.86, 0.62, 0.2), Color(0.8, 0.42, 0.16), Color(0.6, 0.2, 0.14), Color(0.55, 0.36, 0.2)])
	return node


## Spring's petals off the orchards, nearly white, carried more than falling.
static func make_petals() -> CPUParticles2D:
	var node := over_view(110, 7.0, Vector2(1.0, 0.6), 24.0, Vector2(8, 20), Vector2(3, 1.5))
	tumble(node, SCRAP, 2, Vector2(2.0, 4.4))
	node.color_initial_ramp = _hues([Color(1.0, 0.98, 0.95), Color(0.97, 0.9, 0.89), Color(0.95, 0.82, 0.82)])
	return node


## The motes of a kind each of one of `hues`.
static func _hues(hues: Array[Color]) -> Gradient:
	var ramp := Gradient.new()
	ramp.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	ramp.colors = PackedColorArray(hues)
	ramp.offsets = PackedFloat32Array(range(hues.size()).map(func(i: int) -> float: return float(i) / hues.size()))
	return ramp


## A petal or a flake of ash as it turns over: open to the eye, on its edge,
## open the other way.
const SCRAP: Array[String] = [" XX", "XXo", "   ", "XXo", "   ", " Xo", "XX ", "oXX", "   ", "oXX", " X ", " o "]


## Where a room's dust floats (PIX-315): over its floor, in map pixels - the
## box round every cell that isn't wall - never in the dark round a room
## smaller than the view, where it twinkled like stars.
static func room_rect(map: MapData) -> Rect2:
	var box := Rect2i()
	var first := true
	for cell: Vector2i in map.grid:
		if map.grid[cell] == "wall":
			continue
		if first:
			box = Rect2i(cell, Vector2i.ONE)
			first = false
		else:
			box = box.expand(cell).expand(cell + Vector2i.ONE)
	return Rect2(Vector2(box.position * MapView.TILE), Vector2(box.size * MapView.TILE))


## Dust floating in a room's light: faint warm specks, drifting slowly.
static func make_room_dust() -> CPUParticles2D:
	var node := over_view(48, 8.0, Vector2.UP, 180.0, Vector2(1, 4), Vector2(0, 0.6))
	var drift := Gradient.new()
	drift.set_color(0, Color(1.0, 0.93, 0.76, 0.0))
	drift.set_color(1, Color(1.0, 0.93, 0.76, 0.0))
	drift.add_point(0.5, Color(1.0, 0.94, 0.8, 0.75))
	node.color_ramp = drift
	node.material = Lights.unshaded()
	node.light_mask = 0
	return node


## Embers rising off a fire: a few at a time, orange to red, glowing.
static func make_embers(amount := 6) -> CPUParticles2D:
	var node := CPUParticles2D.new()
	node.amount = amount
	node.lifetime = 1.6
	node.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	node.emission_sphere_radius = 3.0
	node.direction = Vector2.UP
	node.spread = 25.0
	node.initial_velocity_min = 10.0
	node.initial_velocity_max = 22.0
	node.gravity = Vector2(0, -6)
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1.0, 0.8, 0.35, 1.0))
	ramp.set_color(1, Color(0.75, 0.15, 0.05, 0.0))
	ramp.add_point(0.5, Color(1.0, 0.45, 0.12, 0.9))
	node.color_ramp = ramp
	node.material = Lights.glow()
	node.light_mask = 0
	return node


## A little dust from a footfall, tinted by the ground: light, since it
## comes with every step.
static func make_dust() -> CPUParticles2D:
	var node := burst(4, 0.35, 70.0, Vector2(5, 11), Vector2(0, 16))
	node.color_ramp = fading(Color(1, 1, 1, 0.5))
	return node


## A splash from wading: droplets thrown up that fall back.
static func make_splash() -> CPUParticles2D:
	var node := burst(6, 0.35, 60.0, Vector2(14, 26), Vector2(0, 90))
	node.color_ramp = fading(Color(0.75, 0.88, 0.86, 0.85))
	return node


## What a fallen foe leaves as it dissolves (PIX-226): motes of its colour
## drifting up and away.
static func make_remains() -> CPUParticles2D:
	var node := burst(12, 0.7, 180.0, Vector2(8, 24), Vector2(0, -14))
	node.emission_sphere_radius = 6.0
	node.damping_min = 10.0
	node.damping_max = 20.0
	node.color_ramp = fading(Color(1, 1, 1, 0.9))
	return node


## Sparks off armour: white-hot, flying every way, falling, glowing.
static func make_sparks() -> CPUParticles2D:
	var node := burst(10, 0.28, 180.0, Vector2(40, 90), Vector2(0, 160))
	node.damping_min = 40.0
	node.damping_max = 80.0
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1.0, 1.0, 0.85, 1.0))
	ramp.set_color(1, Color(1.0, 0.45, 0.1, 0.0))
	ramp.add_point(0.4, Color(1.0, 0.8, 0.35, 1.0))
	node.color_ramp = ramp
	node.material = Lights.glow()
	node.light_mask = 0
	return node

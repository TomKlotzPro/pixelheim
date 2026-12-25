class_name Meadow
## areas: town travel field
## The open country's grass: how tall it stands and where its tufts grow
## (shaders/meadow.gdshaderinc draws it). Every field was one lime green with
## Shade's tuft stamped in each cell. Now one slow noise over the Reach's
## plane raises and lowers it in broad shapes, and what the land holds
## pushes those about: tall and thick by the trees, the water and a fence,
## short by a road, trodden round a camp. Pure: KeptGround lays the push a
## few rows a frame and keeps it.

## The push's texels a side of a cell.
const FINE := 4
## What a cell's tile does to the grass round it: [how much taller (under 0,
## shorter), how thick its tufts grow (1: as anywhere)].
const PUSH := {
	"forest": [0.36, 1.8], "mountain": [0.2, 1.5], "water": [0.3, 1.9], "marsh": [0.24, 1.8],
	"wall": [0.2, 1.7], "fence": [0.3, 2.0], "roof": [0.1, 1.4], "flowers": [0.06, 1.3],
	"path": [-0.3, 0.25], "bridge": [-0.3, 0.2], "door": [-0.4, 0.0], "ash": [-0.3, 0.5], "sand": [-0.22, 0.9],
}
## A pack's home and round it, trodden.
const CAMP := [-0.55, 0.0]
const CAMP_REACH := 2.3
## The trails feet have worn over the open country between the places on it
## (a camp, a landmark, a chest, the roads), by map, each the cells it bends
## at. Paint alone: any ground is walked as well. Worn this deep, TRAIL_WIDE
## texels either side of its middle, which wanders WANDER texels off the
## straight line.
const TRAILS := {
	"overworld": [
		[Vector2i(46, 40), Vector2i(36, 40), Vector2i(32, 43), Vector2i(26, 46), Vector2i(16, 48)],
		[Vector2i(26, 46), Vector2i(24, 43), Vector2i(24, 38), Vector2i(27, 33)],
		[Vector2i(48, 40), Vector2i(62, 41), Vector2i(70, 44), Vector2i(82, 45), Vector2i(82, 50), Vector2i(89, 55), Vector2i(91, 59)],
		[Vector2i(70, 44), Vector2i(71, 52), Vector2i(72, 57), Vector2i(70, 60), Vector2i(62, 60)],
		[Vector2i(82, 45), Vector2i(82, 42), Vector2i(84, 33)],
		[Vector2i(16, 55), Vector2i(26, 54), Vector2i(34, 55), Vector2i(41, 57)],
		[Vector2i(16, 50), Vector2i(8, 51), Vector2i(3, 59)],
	],
	"saltmere": [
		[Vector2i(17, 9), Vector2i(27, 7), Vector2i(38, 9), Vector2i(48, 7)],
		[Vector2i(16, 7), Vector2i(8, 7), Vector2i(6, 13)],
	],
	"greyhold": [
		[Vector2i(12, 25), Vector2i(8, 23), Vector2i(8, 16), Vector2i(9, 10), Vector2i(4, 8)],
		[Vector2i(37, 30), Vector2i(43, 30), Vector2i(50, 33)],
		[Vector2i(21, 30), Vector2i(22, 32), Vector2i(25, 32)],
		[Vector2i(33, 30), Vector2i(36, 32), Vector2i(38, 33)],
	],
}
const TRAIL := -0.62
const TRAIL_WIDE := 1.7
const WANDER := 2.6

## The land's sheets, made by tools/hand/ground.py: the uniform each is.
const SHEETS := {
	"land_inks": "res://assets/world/land_inks.png",
	"land_shapes": "res://assets/world/land_shapes.png",
	"land_grain": "res://assets/world/land_grain.png",
	"land_marks": "res://assets/world/land_marks.png",
	"land_stones": "res://assets/world/land_stones.png",
}


## The grass's climate at `cell` of the Reach's plane: a half spring's, by
## the town; to 0 as it dries down the south to Saltmere, to 1 as it deepens
## east to the Deepwood (Greyhold's moor half as much).
static func climate(cell: Vector2i) -> float:
	var deep := smoothstep(82.0, 104.0, cell.x) * lerpf(0.45, 1.0, smoothstep(8.0, 28.0, cell.y))
	return 0.5 + 0.5 * deep - 0.42 * smoothstep(40.0, 62.0, cell.y) * (1.0 - deep)


## A push's colour: red how much taller than a half, green how thick; blue
## the climate there.
static func ink(push: Array, climate_there := 0.5) -> Color:
	return Color(0.5 + float(push[0]) * 0.5, float(push[1]) * 0.5, climate_there)


## The push of a map of `size` cells with `ring` more round it, a texel a
## cell, for its tiles to be laid on (KeptGround._meadow_rows).
static func blank(size: Vector2i) -> Image:
	var image := Image.create(size.x, size.y, false, Image.FORMAT_RGB8)
	image.fill(ink([0.0, 1.0]))
	return image


## Treads the ground round each camp on `image` (its first texel cell -ring);
## a night pack keeps none.
static func tread_camps(image: Image, map_id: String, ring: int) -> void:
	for spawn: Dictionary in Bestiary.spawns_on(map_id):
		if Packs.of_the_night(spawn):
			continue
		var home := Vector2i(int(spawn["x"]), int(spawn["y"]))
		for y in range(-3, 4):
			for x in range(-3, 4):
				var at := home + Vector2i(x, y) + Vector2i.ONE * ring
				if Vector2(x, y).length() <= CAMP_REACH and Rect2i(Vector2i.ZERO, image.get_size()).has_point(at):
					image.set_pixelv(at, ink(CAMP, image.get_pixelv(at).b))


## `image` eased over the cells beside each, FINE texels a cell.
static func ease_out(image: Image) -> void:
	var size := image.get_size()
	image.resize(size.x / 2, size.y / 2, Image.INTERPOLATE_BILINEAR)
	image.resize(size.x * FINE, size.y * FINE, Image.INTERPOLATE_CUBIC)


## Wears trail `i` of a map into its eased `image`.
static func wear(image: Image, map_id: String, i: int, ring: int) -> void:
	var bends: Array = TRAILS[map_id][i].map(func(cell: Vector2i) -> Vector2: return (Vector2(cell) + Vector2.ONE * (ring + 0.5)) * FINE)
	var walked := 0.0
	for leg in bends.size() - 1:
		var from: Vector2 = bends[leg]
		var to: Vector2 = bends[leg + 1]
		var steps := from.distance_to(to)
		var across := (to - from).orthogonal() / steps
		for step in int(steps):
			walked += 1.0
			# None at a leg's ends, where the next begins.
			var stray := minf(minf(step, steps - step) / 8.0, 1.0) * WANDER * (0.65 * sin(walked * 0.11 + i) + 0.35 * sin(walked * 0.29 + i * 2.0))
			var at := from.cubic_interpolate(to, bends[maxi(leg - 1, 0)], bends[mini(leg + 2, bends.size() - 1)], step / steps) + across * stray
			for y in range(floori(at.y - TRAIL_WIDE), ceili(at.y + TRAIL_WIDE) + 1):
				for x in range(floori(at.x - TRAIL_WIDE), ceili(at.x + TRAIL_WIDE) + 1):
					var worn := 1.0 - smoothstep(0.5, 1.0, Vector2(x, y).distance_to(at) / TRAIL_WIDE)
					if worn > 0.0:
						var was := image.get_pixel(x, y)
						image.set_pixel(x, y, Color(minf(was.r, 0.5 + TRAIL * 0.5 * worn), minf(was.g, 1.0 - worn), was.b))

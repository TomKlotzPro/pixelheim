class_name Meadow
## areas: town travel field
## The open country's grass: how tall it stands and where its tufts grow
## (shaders/meadow.gdshaderinc draws it). Every field was one lime green with
## one tuft stamped in each cell. Now one slow noise over the Reach's
## plane raises and lowers it in broad shapes, and what the land holds
## pushes those about: tall and thick by the trees, the water and a fence,
## short by a road, trodden round a camp. Pure: KeptGround lays the push a
## few rows a frame and keeps it.

## The push's texels a side of a cell.
const FINE := 4
## What a cell's tile does to the grass round it: [how much taller (under 0,
## shorter), how thick its tufts grow (1: as anywhere), how thick autumn's
## leaves lie there (LEAVES where not told)].
const PUSH := {
	"forest": [0.36, 1.8, 1.0], "mountain": [0.2, 1.5, 0.4], "water": [0.3, 1.9], "marsh": [0.24, 1.8],
	"wall": [0.2, 1.7, 0.6], "fence": [0.3, 2.0, 0.6], "roof": [0.1, 1.4, 0.4], "flowers": [0.06, 1.3],
	"path": [-0.3, 0.25], "bridge": [-0.3, 0.2], "door": [-0.4, 0.0], "ash": [-0.3, 0.5, 0.0], "sand": [-0.22, 0.9, 0.0],
}
const LEAVES := 0.2
## A pack's home and round it, trodden.
const CAMP := [-0.55, 0.0]
const CAMP_REACH := 2.3
## The yards trodden as bare, by map: before Blackiron's furnace, where the heat
## keeps the snow off as well.
const YARDS := {"blackiron": Rect2i(39, 16, 13, 4)}
## The trails feet have worn over the open country between the places on it
## (a camp, a landmark, a chest, the roads), by map, each the cells it bends
## at. Paint alone: any ground is walked as well. Worn this deep, TRAIL_WIDE
## texels either side of its middle, which wanders WANDER texels off the
## straight line.
const TRAILS := {
	"overworld": [
		# Along the village's wall to the reeds and the croft, out of the
		# skeletons' sight; theirs goes down to the west road and no nearer (the
		# one worn trail south led a new hero through their camp).
		[Vector2i(46, 38), Vector2i(36, 37), Vector2i(32, 38), Vector2i(31, 42), Vector2i(32, 47), Vector2i(32, 53), Vector2i(29, 57)],
		[Vector2i(21, 42), Vector2i(16, 43)],
		[Vector2i(48, 40), Vector2i(60, 40), Vector2i(67, 41), Vector2i(70, 44), Vector2i(82, 45), Vector2i(82, 50), Vector2i(89, 55), Vector2i(91, 59)],
		[Vector2i(70, 44), Vector2i(73, 51), Vector2i(75, 56), Vector2i(75, 59), Vector2i(70, 61), Vector2i(62, 60)],
		[Vector2i(82, 45), Vector2i(82, 42), Vector2i(84, 33)],
		[Vector2i(16, 55), Vector2i(26, 55), Vector2i(32, 59), Vector2i(41, 60)],
		[Vector2i(16, 50), Vector2i(8, 51), Vector2i(3, 59)],
	],
	# Off the bridge, to the sheep and to the recruits.
	"town": [
		[Vector2i(53, 40), Vector2i(50, 43), Vector2i(45, 43), Vector2i(39, 44), Vector2i(30, 43), Vector2i(21, 44)],
		[Vector2i(54, 40), Vector2i(57, 43), Vector2i(62, 43), Vector2i(67, 43)],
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
	# Between the miners' doors, the pump, the rock and the rails.
	"blackiron": [
		[Vector2i(23, 20), Vector2i(17, 19), Vector2i(11, 18), Vector2i(7, 17), Vector2i(4, 20)],
		[Vector2i(22, 21), Vector2i(22, 24), Vector2i(22, 27), Vector2i(24, 30), Vector2i(30, 29), Vector2i(32, 27)],
		[Vector2i(28, 21), Vector2i(27, 24), Vector2i(29, 27), Vector2i(32, 27)],
		[Vector2i(28, 17), Vector2i(33, 17), Vector2i(36, 18), Vector2i(40, 19)],
		[Vector2i(7, 17), Vector2i(4, 15), Vector2i(5, 11), Vector2i(8, 7), Vector2i(14, 6), Vector2i(20, 6), Vector2i(25, 6)],
	],
}
const TRAIL := -0.62
const TRAIL_WIDE := 1.7
const WANDER := 2.6

## The land's sheets, made by tools/hand/ground.py: the uniform each is.
const SHEETS := {
	"land_sheet": "res://assets/world/land_sheet.png",
	"land_shapes": "res://assets/world/land_shapes.png",
	"land_grain": "res://assets/world/land_grain.png",
}
## The rows of the sheet the stones and the inks begin at (the marks lead).
const STONES_ROW := 256
const INKS_ROW := 512


## A push's colour: red how much taller than a half, green how thick, blue the
## leaves.
static func ink(push: Array) -> Color:
	return Color(0.5 + float(push[0]) * 0.5, float(push[1]) * 0.5, float(push[2]) if push.size() > 2 else LEAVES)


## The push of a map of `size` cells with `ring` more round it, a texel a
## cell, for its tiles to be laid on (KeptGround._meadow_rows).
static func blank(size: Vector2i) -> Image:
	var image := Image.create(size.x, size.y, false, Image.FORMAT_RGB8)
	image.fill(ink([0.0, 1.0]))
	return image


## The cells trodden round each camp of a map, and its yard's (YARDS),
## {cell: true}: a night pack keeps none.
static func camped(map_id: String) -> Dictionary:
	var out := {}
	for spawn: Dictionary in Bestiary.spawns_on(map_id):
		if Packs.of_the_night(spawn):
			continue
		for y in range(-3, 4):
			for x in range(-3, 4):
				if Vector2(x, y).length() <= CAMP_REACH:
					out[Vector2i(int(spawn["x"]) + x, int(spawn["y"]) + y)] = true
	var yard: Rect2i = YARDS.get(map_id, Rect2i())
	for i in yard.get_area():
		out[yard.position + Vector2i(i % yard.size.x, i / yard.size.x)] = true
	return out


## Treads that ground on `image` (its first texel cell -ring).
static func tread_camps(image: Image, map_id: String, ring: int) -> void:
	for cell: Vector2i in camped(map_id):
		var at := cell + Vector2i.ONE * ring
		if Rect2i(Vector2i.ZERO, image.get_size()).has_point(at):
			image.set_pixelv(at, ink(CAMP))


## `image` eased over the cells beside each, FINE texels a cell.
static func ease_out(image: Image) -> void:
	var size := image.get_size()
	image.resize(size.x / 2, size.y / 2, Image.INTERPOLATE_BILINEAR)
	image.resize(size.x * FINE, size.y * FINE, Image.INTERPOLATE_CUBIC)


## Wears trail `i` of a map into its eased `image`.
static func wear(image: Image, map_id: String, i: int, ring: int) -> void:
	tread(image, TRAILS[map_id][i].map(func(cell: Vector2i) -> Vector2: return (Vector2(cell) + Vector2.ONE * (ring + 0.5)) * FINE), i, TRAIL_WIDE)


## Wears a trail into an eased `image` along `bends` (its texels), `wide` of
## them either side of its middle, which wanders `off` the straight line as the
## `i`-th of its map does.
static func tread(image: Image, bends: Array, i: int, wide: float, off := WANDER) -> void:
	var walked := 0.0
	for leg in bends.size() - 1:
		var from: Vector2 = bends[leg]
		var to: Vector2 = bends[leg + 1]
		var steps := from.distance_to(to)
		var across := (to - from).orthogonal() / steps
		for step in int(steps):
			walked += 1.0
			# None at a leg's ends, where the next begins.
			var stray := minf(minf(step, steps - step) / 8.0, 1.0) * off * (0.65 * sin(walked * 0.11 + i) + 0.35 * sin(walked * 0.29 + i * 2.0))
			var at := from.cubic_interpolate(to, bends[maxi(leg - 1, 0)], bends[mini(leg + 2, bends.size() - 1)], step / steps) + across * stray
			for y in range(maxi(floori(at.y - wide), 0), mini(ceili(at.y + wide) + 1, image.get_height())):
				for x in range(maxi(floori(at.x - wide), 0), mini(ceili(at.x + wide) + 1, image.get_width())):
					var worn := 1.0 - smoothstep(0.5, 1.0, Vector2(x, y).distance_to(at) / wide)
					if worn > 0.0:
						var was := image.get_pixel(x, y)
						image.set_pixel(x, y, Color(minf(was.r, 0.5 + TRAIL * 0.5 * worn), minf(was.g, 1.0 - worn), was.b))

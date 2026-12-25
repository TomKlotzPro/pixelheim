class_name MireArt
## areas: field night +mirefen*
## What the Mirefen stands in that Shade's sheets don't draw (PIX-401): its
## dead trees (AshArt's snags, their foot in the mud and moss, not the
## ash), reed beds of cattails, and the will-o'-wisps' glow (its boardwalks are
## Shade's own bridge planks: MireDressing, PIX-519; its stilt huts HouseArt's). Drawn here in code in Shade's palette
## (HamletArt.INKS) with his dark outline, so they sit beside his art: our
## own, drawn in code on purpose.

const TILE := 16
## The fen's mud and moss at a dead tree's foot, for the ash AshArt heaps
## there (its Q and U inks).
const MUD := Color("3b4a2a")
const MOSS := Color("5d6e3a")
## A reed bed's stems, dark to light, and a cattail's head.
const REED_GREENS := [Color("2f5a3a"), Color("4c8a4e"), Color("7bb35a")]
const CATTAIL := Color("79542d")
const CATTAIL_LIT := Color("a1753f")
## How many reed beds there are, picked by the cell.
const REED_BEDS := 4
## A reed bed's picture: a cell wide, this tall, its foot the bottom row.
const REED_SIZE := Vector2i(16, 20)
## A will-o'-wisp's glow: its pale green, its halo's radius and peak.
const WISP := Color(0.66, 1.0, 0.78)
const WISP_HALO := 14
const WISP_PEAK := 0.5

static var _textures := {}


## A picture by name, made once a session: "snag_<n>", "reeds_<n>",
## "wisp" (the bright heart).
static func texture(name: String) -> Texture2D:
	if not _textures.has(name):
		_textures[name] = ImageTexture.create_from_image(draw(name))
	return _textures[name]


## Picture `name`, drawn.
static func draw(name: String) -> Image:
	if name.begins_with("snag_"):
		return snag(int(name.trim_prefix("snag_")))
	if name.begins_with("reeds_"):
		return reeds(int(name.trim_prefix("reeds_")))
	return wisp()


## AshArt's dead tree `n` with its foot in the fen's mud and moss.
static func snag(n: int) -> Image:
	var image := AshArt.draw("snag_%d" % n)
	var ash: Color = AshArt.INKS["Q"]
	var pale: Color = AshArt.INKS["U"]
	for y in image.get_height():
		for x in image.get_width():
			var c := image.get_pixel(x, y)
			if c.is_equal_approx(ash):
				image.set_pixel(x, y, MUD)
			elif c.is_equal_approx(pale):
				image.set_pixel(x, y, MOSS)
	return image


## Reed bed `n`: a clump of stems rising from a dark tuft, the tallest with
## a cattail's brown head, seeded by `n`.
static func reeds(n: int) -> Image:
	var image := Image.create(REED_SIZE.x, REED_SIZE.y, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 401 + n * 7919
	var foot := REED_SIZE.y - 1
	var stems := 7 + n % 3
	for stem in stems:
		# Spread across the bed, a pixel off either way: drawn anywhere,
		# one bed's stems piled up as one stake (PR #466's review).
		var x := clampi(2 + stem * (REED_SIZE.x - 5) / stems + rng.randi_range(-1, 1), 2, REED_SIZE.x - 3)
		var tall := rng.randi_range(7, REED_SIZE.y - 3)
		var lean := rng.randi_range(-1, 1)
		var green: Color = REED_GREENS[rng.randi_range(0, 2)]
		for rise in tall:
			var at := x + (lean if rise > tall * 2 / 3 else 0)
			image.set_pixel(at, foot - rise, green)
		if rng.randf() < 0.45:
			var top := x + lean
			for dy in 3:
				image.set_pixel(top, foot - tall - dy, CATTAIL if dy > 0 else CATTAIL_LIT)
	# A dark tuft at their foot.
	for x in range(3, REED_SIZE.x - 3):
		if (x + n) % 3 != 0:
			image.set_pixel(x, foot, REED_GREENS[0])
	return _outlined(image)


## A wisp's bright heart: a pale dot with a dimmer cross round it.
static func wisp() -> Image:
	var image := Image.create(5, 5, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	for step: Vector2i in [Vector2i(1, 2), Vector2i(3, 2), Vector2i(2, 1), Vector2i(2, 3)]:
		image.set_pixelv(step, Color(WISP, 0.55))
	image.set_pixel(2, 2, Color(0.92, 1.0, 0.94))
	return image


## A soft halo of `tint` (the wisp's green; the hut's window's warmth),
## smooth to nothing at its rim as MapView's lamps' are, added onto the
## night.
static func halo(tint := WISP, radius := WISP_HALO, peak := WISP_PEAK) -> Texture2D:
	var key := "halo:%s:%d:%f" % [tint.to_html(), radius, peak]
	if not _textures.has(key):
		var size := radius * 2
		var image := Image.create(size, size, false, Image.FORMAT_RGBA8)
		for y in size:
			for x in size:
				var d := Vector2(x + 0.5 - radius, y + 0.5 - radius).length() / radius
				image.set_pixel(x, y, Color(tint, peak * pow(1.0 - d, 2.2)) if d < 1.0 else Color(0, 0, 0, 0))
		_textures[key] = ImageTexture.create_from_image(image)
	return _textures[key]


## Shade's dark outline on every clear pixel beside the figure, in place.
static func _outlined(image: Image) -> Image:
	var ink: Color = HamletArt.INKS["o"]
	var size := image.get_size()
	var marks: Array[Vector2i] = []
	for y in size.y:
		for x in size.x:
			if image.get_pixel(x, y).a > 0.0:
				continue
			for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var next := Vector2i(x, y) + step
				if next.x >= 0 and next.y >= 0 and next.x < size.x and next.y < size.y and image.get_pixelv(next).a > 0.0 and image.get_pixelv(next) != ink:
					marks.append(Vector2i(x, y))
					break
	for cell in marks:
		image.set_pixelv(cell, ink)
	return image

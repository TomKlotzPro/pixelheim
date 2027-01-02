class_name Footing
## areas: town field travel rooms dungeon
## What stands on what, read off the map as it was really laid, whoever laid
## it: every thing among the actors by its picture's name, the ground its foot
## takes, the box it is drawn in, and how much of it what stands before it
## hides. Half of what stands is laid by code, and no table knows it all: a
## sign stood in a pot's fire, the kings' gate over a camp, and Tom found them
## one at a time. tools/footing.py reads it over every map (`footing=`), and
## test_footing refuses two things on one ground.

## A foot is as wide as the last rows of a picture, where it touches the
## ground, and about half as deep: a post's a few pixels, a fire's ring's a
## dozen, a house's its front wall's alone.
const ROWS := 5
const DEEP := 16.0
## A picture that ends this far over the ground it is sorted on hangs there
## (a net on a wall, a garland), and has no foot.
const HANGS := 7.0

## Each picture's drawn pixels, and each family's pieces by where they lie.
static var _inks := {}
static var _sheets := {}


## Everything that stands under `actors` (the world's, or a drawing's own):
## [{"name", "y" (the line it is sorted on), "box", "foot" (empty for what
## hangs), "parts"}], in map pixels, behind to in front.
static func of(actors: Node2D) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	_gather(actors, actors.get_global_transform().affine_inverse(), out)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["y"] < b["y"] if a["y"] != b["y"] else a["at"] < b["at"])
	return out


static func _gather(layer: Node, home: Transform2D, out: Array[Dictionary]) -> void:
	for node in layer.get_children():
		if not node is Node2D or not (node as Node2D).visible:
			continue
		if (node as Node2D).y_sort_enabled and not (node is Sprite2D or node is AnimatedSprite2D):
			_gather(node, home, out)
			continue
		var thing := _thing(node as Node2D, home)
		if not thing.is_empty():
			thing["at"] = out.size()
			out.append(thing)


## `root` with all it is drawn with; {} for what is no picture (a body, a light).
static func _thing(root: Node2D, home: Transform2D) -> Dictionary:
	var parts: Array[Dictionary] = []
	for node: Node in [root] + root.find_children("*", "Node2D", true, false):
		var part := _part(node, home)
		if not part.is_empty():
			parts.append(part)
	if parts.is_empty():
		return {}
	var y := (home * root.get_global_transform()).origin.y
	var box: Rect2 = parts[0]["box"]
	var main := parts[0]
	for part in parts:
		box = box.merge(part["box"])
		if (part["box"] as Rect2).get_area() > (main["box"] as Rect2).get_area():
			main = part
	var said := String(root.name)
	return {"name": main["name"] if said.begins_with("@") else "%s:%s" % [said, main["name"]], "y": y, "box": box, "foot": _foot(parts, y), "parts": parts}


## The ground under `parts`: as wide as what they draw in their last rows.
static func _foot(parts: Array[Dictionary], y: float) -> Rect2:
	var low: float = parts.map(func(part: Dictionary) -> float: return (part["box"] as Rect2).end.y).max()
	if low < y - HANGS:
		return Rect2()
	var left := INF
	var right := -INF
	for part in parts:
		var box: Rect2 = part["box"]
		for row in range(maxi(0, int(low - ROWS - box.position.y)), int(box.size.y)):
			for x in int(box.size.x):
				if _drawn(part, box.position + Vector2(x, row)):
					left = minf(left, box.position.x + x)
					right = maxf(right, box.position.x + x + 1)
	var deep := clampf(roundf((right - left) / 2.0), ROWS, DEEP)
	return Rect2(left, low - deep, right - left, deep) if right > left else Rect2()


## How much of `thing` those of `others` that stand before it cover, 0 to 1,
## and the one that covers the most: [share, name].
static func hidden(thing: Dictionary, others: Array[Dictionary]) -> Array:
	var before := others.filter(func(other: Dictionary) -> bool:
		return (other["y"] > thing["y"] or other["y"] == thing["y"] and other["at"] > thing["at"]) and (other["box"] as Rect2).intersects(thing["box"]))
	if before.is_empty():
		return [0.0, ""]
	var drawn := 0
	var lost := 0
	var whose := {}
	for part: Dictionary in thing["parts"]:
		var box: Rect2 = part["box"]
		for row in int(box.size.y):
			for x in int(box.size.x):
				var at := box.position + Vector2(x, row)
				if not _drawn(part, at):
					continue
				drawn += 1
				for other: Dictionary in before:
					if (other["box"] as Rect2).has_point(at) and (other["parts"] as Array[Dictionary]).any(func(one: Dictionary) -> bool: return _drawn(one, at)):
						lost += 1
						whose[other["name"]] = int(whose.get(other["name"], 0)) + 1
						break
	var most := ""
	for name: String in whose:
		if int(whose[name]) > int(whose.get(most, 0)):
			most = name
	return [float(lost) / maxi(drawn, 1), most]


## Whether `part` draws the map's pixel at `at`.
static func _drawn(part: Dictionary, at: Vector2) -> bool:
	var box: Rect2 = part["box"]
	if not box.has_point(at):
		return false
	var ink: Rect2i = part["ink"]
	var from := Vector2i((at - box.position).floor())
	if part["flip"]:
		from.x = ink.size.x - 1 - from.x
	return (part["bits"] as BitMap).get_bitv((ink.position + from).clamp(ink.position, ink.end - Vector2i.ONE))


## One picture of a thing: {"name", "box", "bits", "ink", "flip"}; {} for a
## node that draws none, for what floats over everybody and for the quad a
## shader makes smoke or sparks of.
static func _part(node: Node, home: Transform2D) -> Dictionary:
	var item := node as Node2D
	var texture: Texture2D = null
	var corner := Vector2.ZERO
	var flip := false
	if item is Sprite2D and (item as Sprite2D).texture != null and (item as Sprite2D).hframes == 1 and not (item as Sprite2D).region_enabled:
		var sprite := item as Sprite2D
		texture = sprite.texture
		corner = sprite.get_rect().position
		flip = sprite.flip_h
	elif item is AnimatedSprite2D and (item as AnimatedSprite2D).sprite_frames != null:
		var moving := item as AnimatedSprite2D
		if moving.sprite_frames.get_frame_count(moving.animation) == 0:
			return {}
		texture = moving.sprite_frames.get_frame_texture(moving.animation, moving.frame)
		corner = moving.offset - (texture.get_size() / 2.0 if moving.centered else Vector2.ZERO)
		flip = moving.flip_h
	if texture == null or item.z_index > 0 or texture.get_size().x < 2.0 or not _shown(item):
		return {}
	var ink := _ink(texture)
	if (ink["ink"] as Rect2i).size.x == 0:
		return {}
	var size := texture.get_size()
	var drawn: Rect2i = ink["ink"]
	var at := Vector2(size.x - drawn.end.x if flip else float(drawn.position.x), drawn.position.y)
	var to := home * item.get_global_transform()
	return {"name": called(texture, node), "box": Rect2((to * (corner + at)).round(), drawn.size), "bits": ink["bits"], "ink": drawn, "flip": flip}


## Whether `item` is seen, whatever its drawing's own root says (a map drawn
## beside the hero's waits hidden).
static func _shown(item: CanvasItem) -> bool:
	return item.visible and item.modulate.a > 0.1 and item.self_modulate.a > 0.1


static func _ink(texture: Texture2D) -> Dictionary:
	var cut := texture as AtlasTexture
	var key := "%d %s" % [cut.atlas.get_instance_id(), cut.region] if cut != null else str(texture.get_instance_id())
	if not _inks.has(key):
		var whole := cut.atlas if cut != null else texture
		if not _sheets.has(whole):
			var image := whole.get_image()
			image.decompress()
			_sheets[whole] = image
		var image: Image = _sheets[whole]
		if cut != null:
			image = image.get_region(Rect2i(cut.region))
		var bits := BitMap.new()
		bits.create_from_image_alpha(image, 0.5)
		_inks[key] = {"bits": bits, "ink": image.get_used_rect()}
	return _inks[key]


## What `texture` is a picture of: its piece's name in its family's facts
## (WorldArt), else its sheet's, else its node's.
static func called(texture: Texture2D, node: Node) -> String:
	var cut := texture as AtlasTexture
	var path := (cut.atlas if cut != null else texture).resource_path
	if path == "":
		# A figure's sheet turned to the left is made as it is needed.
		return "figure" if node is AnimatedSprite2D else String(node.name)
	var family := path.trim_prefix("res://assets/world/").get_basename().trim_suffix("_lit")
	if cut == null or "/" in family or not FileAccess.file_exists(WorldArt.FACTS % family):
		return family
	for piece: String in WorldArt.family(family):
		var at: Variant = WorldArt.about(family, piece).get("at") if WorldArt.family(family)[piece] is Dictionary else null
		if at is Array and Rect2(at[0], at[1], float(at[2]) * int(WorldArt.about(family, piece).get("frames", 1)), at[3]).has_point(cut.region.position):
			return "%s/%s" % [family, piece]
	return family

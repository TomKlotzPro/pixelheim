class_name ChoiceMarks
extends MapLayer
## areas: quest story field
## What a side story's answer left standing in the world, drawn (PIX-623):
## each of Choices' marks on the map, by its `look`, on its cell among the
## actors, and E at it says its line of the week on the plate. Bertil's oak
## with the little door in its roots (the woods' big round tree, its foot on
## its cell, the door our own, drawn in code in Shade's palette as the
## lookout's spyglass is), its stump with the axe
## left in it once it's felled, this week's letter in the hollow of Odile's,
## a strongbox by Rook or the captain's take open on Saltmere's quay, and a
## notice on a post. A mark is drawn as the map is: an answer given on its
## own map shows the next time the hero comes there.

## The little door in the oak's roots, a row a line (HamletArt.INKS): its
## planks, a brass knocker, and the mat.
const DOOR := [
	".oooo.",
	"o3443o",
	"o34Q3o",
	"o3443o",
	"o3443o",
	"oooooo",
	"eReReR",
]
## Looks that stand on their cell and block it; a letter lies at the roots
## of Odile's oak, walked over.
const SOLID := ["oak", "stump", "chest", "chest_open", "notice"]

static var _door: Texture2D
static var _oak: AtlasTexture


## Each mark's cell kept clear of the field's decor, and taken when what
## stands there is solid.
func plan(view: MapView, slices: Slicer) -> void:
	var marks := Choices.marks_on(view.data.id, GameState.progression)
	if marks.is_empty():
		return
	slices.add("plan_choice_marks", func() -> void:
		for mark: Dictionary in marks:
			var cell := _cell(mark)
			view.bare[cell] = true
			if mark["look"] in SOLID:
				view.data.covered[cell] = true)


func build(view: MapView, slices: Slicer) -> void:
	var marks := Choices.marks_on(view.data.id, GameState.progression)
	if marks.is_empty():
		return
	slices.add("choice_marks", func() -> void:
		for mark: Dictionary in marks:
			_stand(view, mark))


## One mark drawn on its cell.
func _stand(view: MapView, mark: Dictionary) -> void:
	var cell := _cell(mark)
	match String(mark["look"]):
		"oak":
			var tree := Sprite2D.new()
			tree.texture = oak_texture()
			tree.position = Vector2(cell * TILE) + Vector2(TILE / 2.0, TILE - 2)
			tree.offset = Vector2(0, -TILE)
			tree.material = view.woods_sway
			tree.set_meta("tall", true)
			tree.add_to_group("decor")
			view.actors.add_child(tree)
			cast(view, tree.position, 2 * TILE * MapView.CROWN_SHADOW.x, 2 * TILE * MapView.CROWN_SHADOW.y)
			# The door at the foot of the trunk, sorted just before it.
			var door := Sprite2D.new()
			door.texture = door_texture()
			door.centered = false
			door.position = tree.position + Vector2(-DOOR[0].length() / 2.0, 1)
			door.offset = Vector2(0, -DOOR.size())
			door.add_to_group("decor")
			view.actors.add_child(door)
			block(view, cell)
		"letter":
			var lying := PatchesLayer.pickup(ItemIcons.texture("oak_letter"), cell, 1.0)
			var glint := AnimatedSprite2D.new()
			glint.sprite_frames = AshRuins.glint_frames()
			glint.centered = false
			glint.material = Lights.unshaded()
			glint.position = Vector2(-TILE / 2.0, -TILE)
			glint.play()
			lying.add_child(glint)
			view.actors.add_child(lying)
		_:
			var sprite := Sprite2D.new()
			sprite.centered = false
			sprite.texture = _texture(String(mark["look"]))
			var size := sprite.texture.get_size()
			stand_on(view, sprite, cell, Vector2((TILE - size.x) / 2.0, TILE - size.y))
			block(view, cell)


static func _texture(look: String) -> Texture2D:
	match look:
		"stump":
			return HamletArt.texture("woodpile_split")
		"notice":
			# A board with its papers pinned up, the square's (PIX-639: a
			# fingerpost showed no notice).
			return PunyTerrain.sheet().tile_texture(CampsLayer.PROJECT_BOARD)
	return PunyProps.texture(PunyProps.CHEST_OPEN if look == "chest_open" else PunyProps.CHEST)


## The woods' big round tree, cut once a session (every drawing shares it).
static func oak_texture() -> Texture2D:
	if _oak == null:
		_oak = AtlasTexture.new()
		_oak.atlas = load(Woods.SHEET)
		_oak.region = Rect2(Woods.BIG[0] * TILE, Vector2(2 * TILE, 2 * TILE))
	return _oak


## The little door in HamletArt's inks, drawn once a session.
static func door_texture() -> Texture2D:
	if _door == null:
		var image := Image.create(String(DOOR[0]).length(), DOOR.size(), false, Image.FORMAT_RGBA8)
		for y in DOOR.size():
			var row := String(DOOR[y])
			for x in row.length():
				if row[x] != ".":
					image.set_pixel(x, y, HamletArt.INKS[row[x]])
		_door = ImageTexture.create_from_image(image)
	return _door


static func _cell(mark: Dictionary) -> Vector2i:
	return Vector2i(int(mark["x"]), int(mark["y"]))


## E facing a mark with something to say: its line of the week, on the
## plate. True when E meant it.
static func read(world: World, cell: Vector2i) -> bool:
	var mark := Choices.mark_at(world.map.id, cell, GameState.progression)
	if mark.is_empty():
		return false
	world.messages.flash(Choices.line(mark, Gathering.day_of(GameState.world.steps)))
	return true


## The marks drawn on the view's map, for the report: quest:option:look@x,y.
static func describe(map_id: String) -> String:
	var said: PackedStringArray = []
	for mark: Dictionary in Choices.marks_on(map_id, GameState.progression):
		said.append("%s:%s:%s@%d,%d" % [mark["quest"], mark["option"], mark["look"], int(mark["x"]), int(mark["y"])])
	return ";".join(said)

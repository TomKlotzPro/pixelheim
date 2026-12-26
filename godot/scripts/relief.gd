class_name Relief
## areas: town field night dungeon rooms
## Light relief's materials and the stone it carves (PIX-528, PIX-529): what
## a map draws with no material of its own wears shaders/relief.gdshader, a
## sprite standing among the actors (a prop, a lamp post, a crate, a stall,
## a cart, a room's furniture) domed from its outline, a tile layer carved
## from its stones' joints (a dungeon's stone alone), so the lamps and the
## lantern shape them by their forms (shaders/relief.gdshaderinc). MapView
## dresses its drawing once it stands, and what comes to stand among the
## actors later.

## The forms, as relief.gdshaderinc's RELIEF_PLAIN, CARVED and DOMED.
const PLAIN := 0
const CARVED := 1
const DOMED := 2

static var _materials := {}
static var _joints: ImageTexture
## lamp_post()'s key among the materials, past every form's two.
const LAMP_POST := 6


## The one material every piece of a `form` shares (`tiles`: a tile layer,
## its taps kept on its tile of the TileSet's padded sheet).
static func material(form: int, tiles: bool) -> ShaderMaterial:
	var key := form * 2 + int(tiles)
	if not _materials.has(key):
		var made := ShaderMaterial.new()
		made.shader = preload("res://shaders/relief.gdshader")
		made.set_shader_parameter("relief_form", form)
		made.set_shader_parameter("relief_tiles", tiles)
		made.set_shader_parameter("relief_joints", joints())
		_materials[key] = made
	return _materials[key]


## A street lamp's post (PIX-531): domed as every prop, but the lights never
## rim it. Its own light pools at its foot, between the square's two
## lanterns, and rimmed their inner sides: a lamp lit by its own pool.
static func lamp_post() -> ShaderMaterial:
	if not _materials.has(LAMP_POST):
		var made := material(DOMED, false).duplicate() as ShaderMaterial
		made.set_shader_parameter("relief_rimmed", false)
		_materials[LAMP_POST] = made
	return _materials[LAMP_POST]


## `node` and everything under it: each tile layer with no material of its
## own, nor its parent's, carved; each such sprite domed when it stands
## (`standing`: among the actors), left flat when it lies under them (a
## rug, a door sign, a pickup). Never an animated sprite (flames, the
## fountain's jet, boats, animals), never what has a material already
## (unshaded, a glow, the ground's toning, see-through), never a
## character's (on_character).
static func dress(node: Node, standing := true) -> void:
	var pieces := node.find_children("*", "", true, false)
	pieces.append(node)
	for piece: Node in pieces:
		if not (piece is TileMapLayer or (standing and piece is Sprite2D)):
			continue
		var item := piece as CanvasItem
		if item.material == null and not item.use_parent_material and not on_character(piece):
			item.material = material(CARVED, true) if piece is TileMapLayer else material(DOMED, false)


## Whether `piece` is part of the hero, a foe, a villager or an animal (its
## ground shadow, the hero's ailment icon): characters stay lit as they were,
## a 14 px face would turn to bumps.
static func on_character(piece: Node) -> bool:
	var at := piece
	while at != null:
		if at is CharacterBody2D or at is AnimatableBody2D:
			return true
		at = at.get_parent()
	return false


## How many pieces under `node` wear material() (the report's relief=).
static func worn(node: Node) -> int:
	var ours := _materials.values()
	if ours.is_empty():
		return 0
	return node.find_children("*", "", true, false).filter(func(piece: Node) -> bool: return piece is CanvasItem and (piece as CanvasItem).material in ours).size()


## The Medieval Age's sheet to the shaders' `relief_joints`, a texel a tile, all
## black: no stone of it carves since the walls are ours, and what the dungeons
## still lay of it lies flat.
static func joints() -> ImageTexture:
	if _joints == null:
		_joints = ImageTexture.create_from_image(Image.create(PunyTown.COLUMNS, PunyTown.ROWS, false, Image.FORMAT_R8))
	return _joints

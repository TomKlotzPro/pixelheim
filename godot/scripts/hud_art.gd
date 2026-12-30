class_name HudArt
## areas: screen
## What stands over the world as it is played, drawn by the hand that drew the
## courier's book (assets/ui/hud/, by tools/hud_art.py): its pieces, at the
## canvas's own size, and from its hud.json where their parts lie. The paper
## words stand on is UiStyle's (plate, tag, plate_tag).

const DIR := "res://assets/ui/hud/"
## The type of the small numbers written on the pieces themselves: glanced at,
## never read at length.
const FIGURE := 15
const ON_BRASS := Color("fff0c4")

static var _doc := {}
## The pieces asked for, kept: one drawn by hand (SkyClock) is gone before
## it shows if nothing holds it.
static var _kept: Dictionary[String, Texture2D] = {}


static func doc() -> Dictionary:
	if _doc.is_empty():
		_doc = JSON.parse_string(FileAccess.get_file_as_string(DIR + "hud.json"))
	return _doc


static func texture(name: String) -> Texture2D:
	if not _kept.has(name):
		_kept[name] = load(DIR + name + ".png")
	return _kept[name]


## The piece `name`, its corner at `at`.
static func piece(name: String, at := Vector2.ZERO) -> TextureRect:
	var node := TextureRect.new()
	node.texture = texture(name)
	node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.position = at
	node.size = node.texture.get_size()
	return node


## A small number or word written in `room` on a piece, ringed in `ring`
## where what is under it changes.
static func figure(room: Rect2, color: Color, ring := Color.TRANSPARENT, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var node := Label.new()
	node.position = room.position
	node.size = room.size
	node.horizontal_alignment = align
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.add_theme_font_override("font", UiStyle.title_font())
	node.add_theme_font_size_override("font_size", FIGURE)
	node.add_theme_color_override("font_color", color)
	if ring.a > 0.0:
		node.add_theme_color_override("font_outline_color", ring)
		node.add_theme_constant_override("outline_size", 5)
	return node


## A tube of glass held in brass ("health", "energy", "boss", "friend"), filled
## from its left.
class Tube extends TextureRect:
	## The glass.
	var room: Rect2
	var fill: TextureRect
	## The light on the level's edge.
	var edge: ColorRect
	## What stands before it: a ward over the hero's health.
	var guard: ColorRect

	func _init(kind: String, holds: String) -> void:
		texture = HudArt.texture("tube_" + kind)
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size = texture.get_size()
		custom_minimum_size = size
		var at: Array = HudArt.doc()["at"]["tube_" + kind]
		room = Rect2(at[0], at[1], at[2], at[3])
		fill = layer(holds)
		edge = ColorRect.new()
		edge.color = Color(1, 1, 1, 0.45)
		edge.size = Vector2(2, room.size.y)
		edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fill.add_child(edge)
		guard = ColorRect.new()
		guard.color = PlayerLasting.WARDED
		guard.position = room.position
		guard.size = Vector2(0, 4)
		guard.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(guard)

	## What fills the glass, to its end: cut where its rect ends, never
	## stretched (STRETCH_TILE).
	func layer(holds: String) -> TextureRect:
		var wet := TextureRect.new()
		wet.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		wet.stretch_mode = TextureRect.STRETCH_TILE
		wet.texture = HudArt.texture("fill_" + holds)
		wet.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wet.position = room.position
		wet.size = room.size
		add_child(wet)
		return wet

	func hold(holds: String) -> void:
		fill.texture = HudArt.texture("fill_" + holds)

	func show_share(share: float) -> void:
		fill.size.x = level(share, room.size.x)
		edge.position.x = fill.size.x - 2.0
		edge.visible = fill.size.x > 2.0 and fill.size.x < room.size.x

	func show_guard(share: float) -> void:
		guard.size.x = level(share, room.size.x)

	## A share of a glass `wide`, in whole pixels of the art (two of the
	## canvas's): one at least while there is any (PIX-378: a boss a few
	## points from its fall drew an empty bar).
	static func level(share: float, wide: float) -> float:
		var width := floorf(wide * clampf(share, 0.0, 1.0) / 2.0) * 2.0
		return maxf(width, 2.0) if share > 0.0 else width


## The window of a medallion on what stands in it: "well", "hurt", or an
## ailment's.
static func ground(kind: String) -> Texture2D:
	return texture("window_" + kind)

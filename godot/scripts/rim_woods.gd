class_name RimWoods
extends Node2D
## areas: travel field
## The rims' woods of one drawing in rows, each hidden while it lies off the
## screen (PIX-673). PIX-663 stood 12,409 trees on the nine maps with rock
## (WoodsLayer._decor_rims), each a sprite the renderer y-sorted and culled
## every frame though nearly all lie past the screen's edges: in the browser
## they rendered the walk into the Deepwood some 0.3 ms slower. A row is
## the trees of one row of cells in COLUMNS of its columns, stood in the
## order the cells were (row by row, west to east), and the rows and this
## node sort their children with the actors, so what is shown is the same
## y-sort in the same order as when each tree stood among the actors on its
## own. Just before each frame is drawn (RenderingServer.frame_pre_draw) a
## row is shown or hidden by whether its trees' pictures reach the screen;
## a row holding a tree that may cast a night foot (NightShadowsLayer
## .footless) is always shown, as a shadow can reach the screen from past
## it, and only its trees go to NightShadowsLayer for their feet
## (`casting`). Headless runs draw no frame, so there every row stays shown.

## How many columns of cells a row takes in.
const COLUMNS := 8
## How far past its pictures a row is still shown, in pixels: the wind's
## lean on the crowns' tops (region_tint.gdshaderinc's sway), and a pixel more.
const LEAN := 8.0

## Vector2i(column block, cell row) -> its row (a y-sorted Node2D).
var _rows := {}
## Each row -> the rect its trees' pictures cover, grown by LEAN.
var _covers := {}
## The rows always shown.
var _kept := {}
## The rect last shown, in this node's space (none yet), and the rows
## stood in or grown since.
var _shown := Rect2()
var _fresh := {}


func _init() -> void:
	y_sort_enabled = true


func _enter_tree() -> void:
	RenderingServer.frame_pre_draw.connect(_show_on_screen)


func _exit_tree() -> void:
	RenderingServer.frame_pre_draw.disconnect(_show_on_screen)


## Stands `sprite`, a tree of the drawing's `cell`, in its row; `kept`: it
## may cast a night foot, so its row is always shown.
func stand(sprite: Sprite2D, cell: Vector2i, kept: bool) -> void:
	var key := Vector2i(floori(cell.x / float(COLUMNS)), cell.y)
	var row: Node2D = _rows.get(key)
	if row == null:
		row = Node2D.new()
		row.y_sort_enabled = true
		add_child(row)
		_rows[key] = row
		# Neighbours._drop frees a drawing deepest first over several frames,
		# so a row can be gone while this node still looks at its rows.
		row.tree_exiting.connect(_forget.bind(key, row))
	row.add_child(sprite)
	var drawn := sprite.get_rect()
	drawn.position += sprite.position
	var cover: Variant = _covers.get(row)
	_covers[row] = drawn.grow(LEAN) if cover == null else (cover as Rect2).merge(drawn.grow(LEAN))
	if kept:
		_kept[row] = true
	_fresh[row] = true


## Lets go of `row`, about to be freed.
func _forget(key: Vector2i, row: Node2D) -> void:
	_rows.erase(key)
	_covers.erase(row)
	_kept.erase(row)
	_fresh.erase(row)


## The trees that may cast a night foot (in the rows always shown), for
## NightShadowsLayer to lay their feet: the others lay none.
func casting() -> Array[Node]:
	var out: Array[Node] = []
	for row: Node2D in _kept:
		out.append_array(row.get_children())
	return out


## Each row shown only where it covers part of `view` (this node's space),
## the view taken out to whole cells and a cell more, so the rows are looked
## at again only as it crosses a cell, not every frame it moves; else only
## those stood in since (the units drawing it).
func show_within(view: Rect2) -> void:
	var low := (view.position / MapView.TILE).floor() - Vector2.ONE
	var high := (view.end / MapView.TILE).ceil() + Vector2.ONE
	var cells := Rect2(low * MapView.TILE, (high - low) * MapView.TILE)
	var rows: Dictionary = _fresh if cells == _shown else _covers
	_shown = cells
	for row: Node2D in rows:
		row.visible = _kept.has(row) or (_covers[row] as Rect2).intersects(cells)
	_fresh.clear()


## The screen in this node's space, as it is about to be drawn: hidden too
## (a map drawn beside the hero before it is shown), where hiding a row
## costs nothing but its own flag and the stand's showing then passes over
## the rows hidden.
func _show_on_screen() -> void:
	show_within(get_global_transform_with_canvas().affine_inverse() * get_viewport_rect())

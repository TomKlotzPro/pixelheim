class_name WaterMirror
extends IceMirror
## areas: travel field town night
## A river, a pond or the mire's murk as a mirror: whoever stands on the north
## bank, and the trees, the posts and the lamps along it, upside down under
## their own foot, as black ice shows them (IceMirror), but a bank's height
## lower and pulled apart by the water (shaders/water_mirror.gdshader). Hung
## from the foot, not turned about the shore: one a step back from the edge
## still shows from the waist up, as over real water.
## The sea shows none: its surf breaks along the beach.

## How many cells above its water a foot may stand and still show: a tree
## five cells tall shows its crown from four cells back.
const REACH := 4
## How much lower than its foot a picture hangs: the bank's face as drawn
## (water_bank.gdshaderinc's BANK_FACE), and its wet edge.
const BELOW := 7.0
## How much of a picture shows by the bank, and DEEP pixels out from it.
const MOST := 0.95
const LEAST := 0.35
const DEEP := 56.0

## How many cells down from each cell the first water under it lies, for the
## cells that have some within REACH; 0 on the water.
var over_water := {}
## The year its pictures were last drawn in (Seasons.now).
var _looks := Vector4(0.0, 1.0, 0.0, 0.0)


## `over_water` for `view`, as its ground is drawn.
static func over(view: MapView) -> Dictionary:
	var out := {}
	var look := view.look()
	for cell: Vector2i in look:
		if PunyTerrain.ground_of(look[cell]) != "river":
			continue
		for up in REACH + 1:
			var from := cell - Vector2i(0, up)
			if int(out.get(from, REACH + 1)) <= up:
				break
			out[from] = up
	return out


func _wear() -> void:
	name = "water_mirror"
	var water := ShaderMaterial.new()
	water.shader = preload("res://shaders/water_mirror.gdshader")
	for mask: String in ["water_map", "map_pixels", "mask_origin", "map_origin", "river_swing"]:
		water.set_shader_parameter(mask, view.ground_tint.get_shader_parameter(mask))
	material = water
	# Handed a neighbour's masks beside its own with the ground's.
	view.toned.append(water)
	light_mask = view.ground_layer.light_mask


func shows(at: Vector2) -> bool:
	return over_water.has(Packs.cell_of(at))


## Fainter by how far out from the bank it lies, not from the foot; nothing
## over the land in between.
func _shown_of(i: int, at: Vector2) -> float:
	var foot := at - Vector2(0, 1)
	var down: int = over_water.get(Packs.cell_of(foot), 0)
	var out := (i + 1) * STRIP + BELOW - maxi(down * MapView.TILE - posmod(int(foot.y), MapView.TILE), 0)
	return 0.0 if out < 0.0 else lerpf(MOST, LEAST, minf(out / DEEP, 1.0))


func _follow_ground() -> void:
	pass


## The trees and the houses on its banks turn with the year, and so do these.
func _process(delta: float) -> void:
	super(delta)
	var looks := Seasons.now(GameState)
	if looks != _looks:
		_looks = looks
		for figure: Node2D in shown:
			(shown[figure] as Node2D).queue_redraw()


func _season_px(picture: Texture2D, sprite: Node2D) -> float:
	var world := get_tree().current_scene as World
	if world == null or not picture is AtlasTexture or not Lights.under_sky(world.map):
		return 0.0
	return WorldArt.season_px((picture as AtlasTexture).atlas, sprite.global_position + world.plane_px(), _looks)


## A bird of the water has its foot in it, or as far over it as its picture is
## under.
func _below(figure: Node2D) -> float:
	return 2.0 * (figure as Fowl).height if figure is Fowl else BELOW


func _figures(world: World) -> Array[Node]:
	var out := super(world)
	for group: String in ["npcs", Fowl.GROUP, Herd.GROUP]:
		out.append_array(get_tree().get_nodes_in_group(group))
	return out

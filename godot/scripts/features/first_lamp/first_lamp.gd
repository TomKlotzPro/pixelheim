class_name FirstLamp
extends MapLayer
## areas: town story travel night +town-age* +mountain_road* +vault*
## The First Lamp, the main story's last chapter, once Morvax has his answer:
## the small brass lamp the old kings took off Pixelheim's gate, a house
## stamped on its shade. Fafnyr, who sat by it a hundred years, remembers it
## (story.json's `lamp`: `asks`); it goes in the satchel beside the throne
## once the Hollow King is settled with, and Fafnyr has carried it up himself
## for a hero who left it there (`brings`); and the first night the courier
## comes by the gate after Aske has it, it is hung back and lit (the scene
## `first_lamp`). It hangs there lit from then on, by day too. The rules are
## pure; the lamp is drawn here.

## The lamp, a piece of the Post; its scene; and the story ledger's word that
## Fafnyr has spoken of it.
const PIECE := "heir_gate"
const SCENE := "first_lamp"
const WORDS := "fafnyr_lamp"
## The middle of the gate, how near it the scene waits for the hero, and
## where they stand in it.
const GATE := Vector2i(40, 2)
const REACH := 9.0
const PLACE := Vector2i(40, 8)
## Where Fafnyr finds the hero: the open sky over his mountain.
const SKY: Array[String] = ["town", "overworld", "mountain_road"]
## What is lit of the lamp (its glass, halo and light), shown as the scene
## lights it.
const LIT := &"gate_lamp"
## The lamp as rows of LampArt's characters, hung from the gate's keystone:
## its ring, a cone of brass with a small house on it, its glass cold.
const ROWS := [
	"....ooo....",
	"....o.o....",
	"....ooo....",
	"....oeo....",
	"...oeqpo...",
	"..oeqqqpo..",
	".oeqqqqqPo.",
	"oeepqeqpPPo",
	"oeepqeqpPPo",
	"ooooooooooo",
	"..oGgggko..",
	"..oGgggko..",
	"...oggko...",
	"....ooo....",
]
const GLASS := [
	"...........",
	"...........",
	"...........",
	"...........",
	"...........",
	"...........",
	"...........",
	".....Y.....",
	".....Y.....",
	"...........",
	"...aYyYa...",
	"...aYYYa...",
	"....rar....",
	"...........",
]
## Where it hangs from the gate cell's corner, in pixels, and the middle of
## its glass in the picture.
const HOOK := Vector2(2, 0)
const FLAME := Vector2(5.5, 11.5)
## How far it lights the road, in pixels: a little short of a street lamp,
## or one light too many reaches the ground before the houses
## (test_night_light).
const POOL := 56.0

static var _cold: Texture2D
static var _glass: Texture2D


## What the chapter does now with the hero at `cell` of `map_id`, or "":
## "scene", "found", "brings" or "asks".
static func due(map_id: String, cell: Vector2i, progression: ProgressionState, steps: float) -> String:
	if Homecoming.chosen(progression) == "" or SCENE in progression.story_seen or PIECE in progression.post.bag:
		return ""
	if PIECE in progression.post.delivered:
		return "scene" if map_id == "town" and DayNight.is_night(steps) and Vector2(cell).distance_to(Vector2(GATE)) <= REACH else ""
	var king := Hunts.named(Depths.boss(Vault.DUNGEON))
	var settled: bool = king["id"] in progression.hunted
	if settled and map_id == king["mapId"]:
		return "found"
	if map_id not in SKY:
		return ""
	if settled:
		return "brings"
	return "" if WORDS in progression.story_seen else "asks"


## Whether the lamp hangs on the gate: for good once lit, and as Aske hangs
## it that night.
static func hung(progression: ProgressionState, steps: float) -> bool:
	return SCENE in progression.story_seen or (PIECE in progression.post.delivered and DayNight.is_night(steps))


# --- The layer ------------------------------------------------------------------

func build(view: MapView, slices: Slicer) -> void:
	if view.data.id == "town" and hung(GameState.progression, GameState.world.steps):
		slices.add("first_lamp", func() -> void: _hang(view, SCENE in GameState.progression.story_seen))


static func _hang(view: MapView, lit: bool) -> void:
	if _cold == null:
		_cold = ImageTexture.create_from_image(LampArt.picture(ROWS))
		_glass = ImageTexture.create_from_image(LampArt.picture(GLASS))
	var lamp := Sprite2D.new()
	lamp.texture = _cold
	lamp.centered = false
	var root := stand_on(view, lamp, GATE, HOOK)
	var flame := Node2D.new()
	flame.position = lamp.position
	flame.visible = lit
	flame.add_to_group(LIT)
	root.add_child(flame)
	var glass := Sprite2D.new()
	glass.texture = _glass
	glass.centered = false
	glass.material = Lights.unshaded()
	flame.add_child(glass)
	# A halo as wide as a street lamp's, but by day too, as its glass is.
	var halo := Sprite2D.new()
	halo.texture = Lights.soft()
	halo.scale = Vector2.ONE * MapView.LAMP_HALO * 2.0 / Lights.TEXTURE_PX
	halo.material = Lights.glow()
	halo.modulate = Color(MapView.HALO_TINT, MapView.LAMP_HALO_PEAK)
	halo.position = FLAME
	halo.z_index = 5
	flame.add_child(halo)
	flame.add_child(Lights.make(FLAME, POOL, Lights.LAMP, Lights.LAMP_ENERGY, true))

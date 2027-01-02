class_name FirstLamp
extends MapLayer
## areas: town story travel night +town-age* +mountain_road* +vault*
## The First Lamp, the main story's last chapter, once Morvax has his answer:
## the small brass lamp the old kings took off Pixelheim's gate, a house
## stamped on its shade. Fafnyr, who sat by it a hundred years, remembers it
## (story.json's `lamp`: `asks`); it stands beside the throne, E to take it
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
## Where it stands down there, at the foot of the throne.
const BESIDE := Vector2i(45, 13)
## Where Fafnyr finds the hero: the open sky over his mountain.
const SKY: Array[String] = ["town", "overworld", "mountain_road"]
## What is lit of the lamp (its glass, halo and light), shown as the scene
## lights it.
const LIT := &"gate_lamp"
## The lamp's picture among the gate's own (WorldArt), and where it hangs from
## them: the gate's `hook`, the iron eye under its keystone.
const LAMP := "gate_lamp"
## How far it lights the road, in pixels: a little short of a street lamp,
## or one light too many reaches the ground before the houses
## (test_night_light).
const POOL := 56.0

## What the chapter does now with the hero at `cell` of `map_id`, or "":
## "scene", "found" (there to be taken), "brings" or "asks". He has a part in all but
## one of them: with the old kings' collar on him, the lamp can only be found.
static func due(map_id: String, cell: Vector2i, progression: ProgressionState, steps: float) -> String:
	if Homecoming.chosen(progression) == "" or SCENE in progression.story_seen or PIECE in progression.post.bag:
		return ""
	var chained := Finale.leashed(progression)
	if PIECE in progression.post.delivered:
		return "scene" if not chained and map_id == "town" and DayNight.is_night(steps) and Vector2(cell).distance_to(Vector2(GATE)) <= REACH else ""
	var king := Hunts.named(Depths.boss(Vault.DUNGEON))
	var settled: bool = king["id"] in progression.hunted
	if settled and map_id == king["mapId"]:
		return "found"
	if map_id not in SKY or chained:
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
	var progression := GameState.progression
	if view.data.id == "town" and hung(progression, GameState.world.steps):
		slices.add("first_lamp", func() -> void: _hang(view, SCENE in progression.story_seen))
	elif view.data.id == Hunts.named(Depths.boss(Vault.DUNGEON))["mapId"] and Homecoming.chosen(progression) != "" \
			and PIECE not in progression.post.bag + progression.post.delivered:
		slices.add("first_lamp", func() -> void: _stand(view))


## Cold by the throne, the first time anyone sees it; a glint on it once it
## may be taken (the feature's every_second).
static func _stand(view: MapView) -> void:
	var root := Node2D.new()
	root.name = "first_lamp"
	root.position = HouseArt.foot_of(Rect2i(BESIDE, Vector2i.ONE))
	root.add_to_group("decor")
	view.actors.add_child(root)
	# Drawn from the ring it hangs by: stood on its base.
	var lamp := WorldArt.sprite(Rampart.FAMILY, LAMP)
	lamp.position.y = -lamp.texture.get_height() - lamp.offset.y
	root.add_child(lamp)
	var glint := KingsCount.glint()
	glint.name = "glint"
	glint.position.y -= 4.0
	glint.hide()
	root.add_child(glint)


static func _hang(view: MapView, lit: bool) -> void:
	var gate: Dictionary = view.rampart["gates"][0]
	var root := Node2D.new()
	root.position = HouseArt.foot_of(Rect2i(gate["cells"][0], Vector2i(gate["cells"].size(), 1)))
	root.add_to_group("decor")
	view.actors.add_child(root)
	var hook := HouseArt.point(gate["piece"], root.position, HouseArt.about(gate["piece"])["hook"]) - root.position
	if Keepsakes.is_home(GameState, Keepsakes.SHIELD):
		hook += KeepsakesLayer.LAMP_DROP
	var lamp := WorldArt.sprite(Rampart.FAMILY, LAMP)
	lamp.position = hook
	root.add_child(lamp)
	var flame := Node2D.new()
	flame.position = hook
	flame.visible = lit
	flame.add_to_group(LIT)
	root.add_child(flame)
	var glass := WorldArt.sprite(Rampart.FAMILY, LAMP, true)
	glass.material = Lights.unshaded()
	flame.add_child(glass)
	# A halo as wide as a street lamp's, but by day too, as its glass is.
	var at := HouseArt.point(LAMP, Vector2.ZERO, HouseArt.about(LAMP)["flame"])
	var halo := Sprite2D.new()
	halo.texture = Lights.soft()
	halo.scale = Vector2.ONE * LightsLayer.LAMP_HALO * 2.0 / Lights.TEXTURE_PX
	halo.material = Lights.glow()
	halo.modulate = Color(LightsLayer.HALO_TINT, LightsLayer.LAMP_HALO_PEAK)
	halo.position = at
	halo.z_index = 5
	flame.add_child(halo)
	flame.add_child(Lights.make(at, POOL, Lights.LAMP, Lights.LAMP_ENERGY, true))

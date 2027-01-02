extends Feature
## areas: trade town field night
## Herbs (Tom: "each plant has its hour and its way"): E on one of the ten with manners
## (HerbPlant), its sheet of the herbarium once it is picked (HerbSheet), and Hessa's three
## pieces in the village (HerbsLayer). Her riddles are told in her own talk (WorldTalks).

## Which beat of which tale waits for which plant.
const WAITS := {"foraging_1": "nettle", "foraging_2": "grumbler"}
const SOWS := "sow"
## Where the two of them stand at the bed: she above it, they below.
const SHE_STANDS := Vector2i(13, 12)

## What she said last over the bed: a quick hand doesn't pile her words up.
var _said: Label


func flags_after() -> String:
	return "--bench"


func layers() -> Dictionary[String, MapLayer]:
	return {"herbs": HerbsLayer.new()}


## Those of this map: the next one over stands ready beside it, with its own.
static func plants(world: World) -> Array:
	return world.get_tree().get_nodes_in_group(HerbPlant.GROUP).filter(func(plant: HerbPlant) -> bool: return plant.row["mapId"] == world.map.id and not plant.is_queued_for_deletion())


static func _sowing() -> bool:
	return Tales.beat(HerbsLayer.LAST, GameState).get("id", "") == SOWS


func every_second(world: World) -> void:
	if world.view == null:
		return
	for plant: HerbPlant in plants(world):
		_minds(plant, world)
	for id: String in WAITS:
		if Tales.beat(id, GameState).get("id", "") == "pick" and Herbs.is_pressed(WAITS[id], GameState.hero):
			Tales.go_on(id, GameState)
	if world.map.id == "town" and _sowing() and world.view.actors.get_node_or_null(^"herb_garden") == null:
		HerbsLayer.lay_garden(world.view)
	# What a beat just left is put up where it is, the hero looking on or not.
	if world.map.id == "town":
		HerbsLayer.leave(world.view)


## Hessa at the bed with her pockets full of seeds, while it is being sown.
func placed(folk: Array, map_id: String) -> Array:
	if map_id != "town" or not _sowing():
		return folk
	return folk.map(func(who: Dictionary) -> Dictionary:
		return who if who["id"] != "shrine_keeper" else who.merged({"x": SHE_STANDS.x, "y": SHE_STANDS.y, "wander": false, "face": "down", "evening": {}}, true))


func needs(state: Node) -> Array[Dictionary]:
	return HandOrders.needs(Herbs.TRADE, state)


func _plant_at(world: World, cell: Vector2i) -> HerbPlant:
	for plant: HerbPlant in plants(world):
		if plant.at_hand() and (plant.cell() in [cell, world.player_cell] or plant.row["manner"] == "away"):
			return plant
	return null


## The river's edge, for whoever has seen the moss shrink from a warm hand.
static func _cools(world: World, cell: Vector2i) -> bool:
	return not HerbPlant.hands_cold() and world.map.tile_at(cell) == "water" and (GameState.has_seen(HerbPlant.SHRANK) or Herbs.heard("ember_moss", GameState.hero) != "") \
		and Herbs.growing(world.map.id, GameState.hero).any(func(row: Dictionary) -> bool: return row["manner"] == "cold" and Vector2(Herbs.cell_of(row) - cell).length() < 16.0)


func prompt_at(world: World, cell: Vector2i) -> Variant:
	if cell == Things.NOWHERE:
		return null
	var plant := _plant_at(world, cell)
	if plant != null:
		return plant.box()
	if _cools(world, cell) or _sowing() and world.map.id == "town" and HerbsLayer.BED.has_point(cell):
		return Rect2(Vector2(cell) * MapView.TILE, Vector2.ONE * MapView.TILE)
	return null


func interact(world: World, cell: Vector2i) -> bool:
	var plant := _plant_at(world, cell)
	if plant != null:
		_minds(plant, world)
		plant.press()
		return true
	if _cools(world, cell):
		HerbPlant.cold_till = GameClock.seconds() + HerbPlant.COLD_S
		world.player.drawing.reach()
		Sound.play("bucket_fill", true, 0.9)
		world.player.add_child(ColdHands.new())
		world.fx.say(Text.t("Cold. COLD."), world.player.position + Player.OVER)
		return true
	if _sowing() and world.map.id == "town" and HerbsLayer.BED.has_point(cell):
		_sow(world)
		return true
	return HandOrders.meets(world, Herbs.TRADE, cell)


## It is pressed once it is in the satchel.
func _minds(plant: HerbPlant, world: World) -> void:
	if not plant.picked.is_connected(_picked):
		plant.picked.connect(_picked.bind(world))


func _picked(id: String, world: World) -> void:
	if not Herbs.press(id, GameState):
		return
	GameState.save_now()
	var sheet := HerbSheet.new()
	sheet.at = id
	sheet.fresh = true
	world.add_child(sheet)
	# The nine others pressed: the last one is there when one goes by.
	for row: Dictionary in Herbs.growing(world.map.id, GameState.hero):
		if row.get("last", false):
			HerbsLayer.grow(world.view, row)


## One of the garden's rows: pressed in, and what she says of it.
func _sow(world: World) -> void:
	var garden := world.view.actors.get_node_or_null(^"herb_garden") as HerbsLayer.Garden
	if garden == null or garden.rows >= HerbsLayer.ROWS or world.player.drawing.reaching():
		return
	var said: Array = Text.doc("herbs")["garden"]
	var line := Text.t(said[garden.rows])
	garden.rows += 1
	garden.queue_redraw()
	world.player.drawing.reach()
	Sound.play("step_dirt")
	var she := world.get_tree().get_nodes_in_group("npcs").filter(func(who: Npc) -> bool: return who.data["id"] == "shrine_keeper")
	if not she.is_empty():
		if is_instance_valid(_said):
			_said.queue_free()
		_said = world.fx.say(line, she[0].position + Player.OVER)
	if garden.rows < HerbsLayer.ROWS:
		return
	Tales.keep(HerbsLayer.LAST, HerbsLayer.SOWN, Gathering.day_of(GameState.world.steps), GameState)
	Tales.go_on(HerbsLayer.LAST, GameState)
	Sound.play("quest_done")
	GameState.save_now()


## Hands the river has been at: a glint or two of it on them, as long as they are cold.
class ColdHands:
	extends Node2D

	func _process(_delta: float) -> void:
		if not HerbPlant.hands_cold():
			queue_free()
		queue_redraw()


	func _draw() -> void:
		var now := GameClock.seconds()
		for i in 4:
			if fmod(now * 1.6 + i * 0.37, 1.0) < 0.5 or GameState.settings.reduce_motion:
				draw_rect(Rect2(Vector2([-6, 5, -5, 6][i], [0, 1, 3, -1][i]), Vector2(1, 1)), Color("d8f2ff"))


# --- The harness --------------------------------------------------------------------------

## `--pressed nettle,clover`, `--pressed nine` (all but the last), `--pressed all`; `--garden 5`:
## sown five days since.
func before_first_map(flags: HarnessFlags) -> void:
	HerbPlant.cold_till = -1.0
	for said: String in flags.list("--pressed"):
		for row: Dictionary in Herbs.all():
			if said == row["id"] or said == "all" or said == "nine" and not row.get("last", false):
				Herbs.press(row["id"], GameState)
	if flags.has("--garden"):
		Tales.go_on(HerbsLayer.LAST, GameState, SOWS)
		GameState.settlement.tales[HerbsLayer.LAST]["beat"] = ""
		GameState.mark_seen(Tales.KEY + HerbsLayer.LAST + ":begun")
		GameState.mark_seen(Tales.KEY + HerbsLayer.LAST)
		Tales.keep(HerbsLayer.LAST, HerbsLayer.SOWN, Gathering.day_of(GameState.world.steps) - int(flags.value("--garden")), GameState)


## `--herb nettle:bot`, by its side and picked by itself to its sheet; `--herb nettle:2`, by its side for two seconds.
func step_herb(h: Harness) -> void:
	var said := h.flags.value("--herb").split(":")
	await h.get_tree().physics_frame
	for plant: HerbPlant in plants(h.world):
		if plant.row["id"] != said[0]:
			continue
		# Beside it, and their back turned to the one that wants that; before a pane.
		var at_pane: bool = plant.row["manner"] == "frost"
		h.world.player.position = plant.position + (Vector2(0, 11) if at_pane else Vector2(-20, -4))
		h.world.player.reset_physics_interpolation()
		h.world.player.face(Vector2.UP if at_pane else Vector2.LEFT if plant.row["manner"] == "away" else Vector2.RIGHT)
		plant.bot = said.has("bot")
		var till := GameClock.seconds() + 30.0
		while is_instance_valid(plant) and plant.bot and GameClock.seconds() < till:
			await h.get_tree().physics_frame
	await h.get_tree().create_timer(float(said[-1]) if String(said[-1]).is_valid_float() else 0.5).timeout


## `--sheet lookaway`: that sheet of the herbarium, open.
func step_sheet(h: Harness) -> void:
	var sheet := HerbSheet.new()
	sheet.at = h.flags.value("--sheet")
	h.world.add_child(sheet)
	await h.get_tree().create_timer(0.5).timeout


# --- The report's fields, by name ---------------------------------------------

func field_herb(report: HarnessReport) -> String:
	if report.world.map == null:
		return ""
	for node: Node in report.world.find_children("*", "HerbSheet", true, false):
		return "sheet " + (node as HerbSheet).at
	var out: PackedStringArray = []
	for plant: HerbPlant in plants(report.world):
		out.append("%s:%d%s" % [plant.row["id"], plant.frame, "" if plant.visible else " away"])
	if report.world.map.id == "town":
		for left: String in ["herb_bunches", "herb_red_wool", "herb_garden"]:
			if report.world.view.actors.get_node_or_null(left) != null:
				out.append(left.trim_prefix("herb_") + (":%d" % HerbsLayer.age() if left == "herb_garden" else ""))
	return " ".join(out)

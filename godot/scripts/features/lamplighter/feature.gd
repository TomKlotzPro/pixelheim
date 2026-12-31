extends Feature
## areas: town night
## Tilly's round over the river (npcs.json's `tilly`, from the Town on). At
## dusk the lamps of her bank stay cold until she comes to them, the nearest
## first, and each is lit as her pole reaches it; the old village's light by
## themselves as ever, and so does whatever she had no time for once it is
## night.

const LAMPLIGHTER := "tilly"
## Her bank: every lamp east of the old east wall.
const BANK := 83


func every_second(world: World) -> void:
	if world.map.id != "town":
		return
	var lamps := hers(world.view)
	# Sooner in the season that darkens sooner.
	var dusk := DayNight.is_dusk(DayNight.by_season(GameState.world.steps, Seasons.now(GameState)))
	if not dusk or DayNight.is_night(GameState.world.steps):
		for lamp in lamps:
			lamp.erase("lit")
		return
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if villager.data["id"] != LAMPLIGHTER or villager.away:
			continue
		for lamp in lamps:
			lamp["lit"] = lamp.get("lit", false) or Npcs.near(lamp["cell"], {villager.cell: true})
		if villager.gather_at in [Npc.NOWHERE, villager.cell]:
			villager.gather_at = beside(next_of(lamps, villager.cell), world.map, villager.home)


## The lamps of her bank on `view`.
static func hers(view: MapView) -> Array[Dictionary]:
	return view.lamps.filter(func(lamp: Dictionary) -> bool: return (lamp["cell"] as Vector2i).x >= BANK)


## The cold one of `lamps` nearest `from`, {} once they all burn.
static func next_of(lamps: Array[Dictionary], from: Vector2i) -> Dictionary:
	var cold := lamps.filter(func(lamp: Dictionary) -> bool: return not lamp.get("lit", false))
	cold.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return Vector3i(from.distance_squared_to(a["cell"]), a["cell"].x, a["cell"].y) < Vector3i(from.distance_squared_to(b["cell"]), b["cell"].x, b["cell"].y))
	return {} if cold.is_empty() else cold[0]


## The open cell she lights `lamp` from; `home` with none left to light.
static func beside(lamp: Dictionary, map: MapData, home: Vector2i) -> Vector2i:
	for side: Vector2i in [Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP] if not lamp.is_empty() else []:
		var cell: Vector2i = lamp["cell"] + side
		if map.is_walkable(cell):
			return cell
	return home


# --- The report's fields, by name ---------------------------------------------

## How many of her lamps burn, and where she stands.
func field_lamplighter(report: HarnessReport) -> String:
	var here := report.world.get_tree().get_nodes_in_group("npcs").filter(func(villager: Npc) -> bool: return villager.data["id"] == LAMPLIGHTER and not villager.away)
	if here.is_empty():
		return ""
	var lamps := hers(report.world.view)
	return "%d/%d at %d,%d" % [lamps.filter(func(lamp: Dictionary) -> bool: return is_instance_valid(lamp["flame"]) and lamp["flame"].visible).size(), lamps.size(), here[0].cell.x, here[0].cell.y]

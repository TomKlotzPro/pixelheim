extends Feature
## areas: trade town
## What comes of leaning on a counter, seen the day after (Leaning): its keeper has gone
## and a note is pinned to a crate where they stand, which E reads, or a cousin is there.
## The report's leaning=.

## What the map shows of it, drawn again when a night has passed over it.
var _shown := ""


func flags_after() -> String:
	return "--pebbles"


func layers() -> Dictionary[String, MapLayer]:
	return {"leaning": LeanLayer.new()}


func placed(folk: Array, map_id: String) -> Array:
	_shown = _now(map_id)
	return Leaning.placed(folk, map_id, GameState)


func every_second(world: World) -> void:
	if _now(world.map.id) != _shown and Screen.holds() == 0:
		LeanLayer.lay(world.view)
		world.folk.respawn()


static func _now(map_id: String) -> String:
	return str(Leaning.here(map_id, "shut", GameState).keys(), Leaning.here(map_id, "after", GameState).keys())


func prompt_at(world: World, cell: Vector2i) -> Variant:
	return Rect2(cell * MapView.TILE, Vector2i.ONE * MapView.TILE) if world.map != null and cell in Leaning.here(world.map.id, "shut", GameState) else null


func interact(world: World, cell: Vector2i) -> bool:
	if prompt_at(world, cell) == null:
		return false
	read(world, Leaning.here(world.map.id, "shut", GameState)[cell])
	return true


static func read(world: World, row: Dictionary) -> void:
	Sound.play("ui_page")
	world.messages.flash(row["note"])


# --- The report's fields, by name ---------------------------------------------

func field_leaning(report: HarnessReport) -> String:
	var said: PackedStringArray = []
	for stands: String in ["shut", "after"]:
		var by := Leaning.here(report.world.map.id, stands, GameState)
		for cell in by:
			said.append("%s %s@%d,%d" % [stands, by[cell]["who"], cell.x, cell.y])
	return "; ".join(said)

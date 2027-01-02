extends Feature
## areas: dungeon +vault*
## The Kings' Vault, a king a floor (depths.json's `reign` and `sights`): the
## layer that sets out what is large on each (ReignsLayer), and what one
## notices there, once each. Its row is beside this script, its flows in
## tools/flows.d/reigns.txt.

## How near a hero comes to a sight to have seen it, in cells.
const NEAR := 3.2


func layers() -> Dictionary[String, MapLayer]:
	return {"reigns": ReignsLayer.new()}


func every_second(world: World) -> void:
	var at := world.player.position / MapView.TILE
	for sight: Dictionary in Depths.floor_of(world.map.id).get("sights", []):
		var id := "said:%s:%s" % [world.map.id, sight.get("piece", "here")]
		if sight.has("note") and not GameState.has_seen(id) and at.distance_to(Vector2(float(sight["x"]), float(sight["y"]))) < float(sight.get("near", NEAR)):
			GameState.mark_seen(id)
			world.messages.log_here(String(sight["note"]))
			return


func field_reign(report: HarnessReport) -> String:
	var about := Depths.floor_of(report.world.map.id)
	var lit := LampsAgain.lit(report.world.view)
	return "%s %d%s" % [about["reign"], (about.get("sights", []) as Array).size(), " lit=%d" % lit if lit > 0 else ""] if about.has("reign") else ""

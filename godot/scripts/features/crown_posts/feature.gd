extends Feature
## areas: story travel field night
## The camps the crown keeps (Realm), as the harness reads them: what stands
## there is laid by CampsLayer and SettlementsLayer, who does by Folk. A small
## one freed while the hero is about its map (RealmMap tells it wherever they
## are) stays as it was drawn until it is out of sight, and is the crown's when
## they come back to it.

## How far off the screen a camp's standard is before the rest of it is too.
const OFF := 10.0 * MapView.TILE
## The camps changed behind the hero's back, once each.
var _changed := {}


func every_second(world: World) -> void:
	for entry: Dictionary in Realm.kept_on(world.map.id, GameState.settlement):
		if not entry["alone"] or _changed.has(entry["id"]) or not _laid(world, entry).is_empty():
			continue
		var camp := MapView.center(Vector2i(entry["post"][0]["x"], entry["post"][0]["y"]))
		# Nor with anybody in view, who would be back at their post, nor any of a
		# map beside this one, which goes and comes back.
		if world.camera_rig.in_view(camp, OFF) or world.foes.in_fight() or not world.neighbours.drawn.is_empty() \
				or world.get_tree().get_nodes_in_group("npcs").any(func(villager: Npc) -> bool: return not villager.away and world.camera_rig.in_view(villager.global_position, MapView.TILE)):
			return
		if world.foes.move_out(entry["spawn"], camp) and world.arrival.draw_again():
			_changed[entry["id"]] = true
		return


## What `entry`'s camp has of the crown's on the map as it is drawn.
static func _laid(world: World, entry: Dictionary) -> Array:
	return world.view.hamlet["pieces"].filter(func(piece: Dictionary) -> bool: return piece.get("camp", "") == entry["id"])


# --- The report's fields, by name ---------------------------------------------

## Each camp of this map the crown keeps: how many of its things are laid, who
## is about there and where, and where its pack stands now.
func field_posts(report: HarnessReport) -> String:
	var world := report.world
	return " ".join(Realm.kept_on(world.map.id, GameState.settlement).map(func(entry: Dictionary) -> String:
		var laid := _laid(world, entry)
		var about := world.get_tree().get_nodes_in_group("npcs").filter(func(villager: Npc) -> bool: return villager.data.get("camp", "") == entry["id"] and not villager.away)
		var pack: Dictionary = Depths.spawns_by(world.map).filter(func(spawn: Dictionary) -> bool: return spawn["id"] == entry["spawn"])[0]
		return "%s:%d;%s;pack@%d,%d" % [
			entry["id"], laid.size(),
			"nobody" if about.is_empty() else "+".join(about.map(func(villager: Npc) -> String: return "%s@%d,%d" % [villager.data.get("name", villager.data["sprite"]), villager.cell.x, villager.cell.y])),
			pack["x"], pack["y"]]))

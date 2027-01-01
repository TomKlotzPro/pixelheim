extends Feature
## areas: combat field travel +overworld* +saltmere* +blackiron* +greyhold* +mirefen* +deepwood* +frostgate*
## Somebody comes by with a stone (Renown): now and then, in a fight in sight of a road,
## one whom a loved hero once freed or carried for throws it at the foe, has a word, and is
## off again (StoneThrower). That a feared hero's name puts a foe to flight is the foe's
## own (EnemyFlight.cowed).

## How long a fight has gone on before anybody comes by, in seconds.
const AFTER := 3
## How near the foe they stand, and how far from the hero, in cells.
const THROWS := 9.0
const APART := 3.0

var _fought := 0
## The harness's: who comes today whatever the day, and with what it came to.
var _asked := ""
var _last := ""


func flags_after() -> String:
	return "--mercy"


func every_second(world: World) -> void:
	_fought = _fought + 1 if world.foes.in_fight(1.0) else 0
	var today := Gathering.day_of(GameState.world.steps)
	if _fought < AFTER or world.map.id not in Mercy.data()["wilds"] or int(GameState.sky_told.get("stone", -1)) == today or (_asked == "" and not Renown.stone_day(today)) or world.foes.boss_hunting() != null:
		return
	var friends := Renown.friends(world.map.id, GameState)
	if _asked != "":
		friends = friends.filter(func(row: Dictionary) -> bool: return row["who"] == _asked)
	var foe := _foe(world)
	if friends.is_empty() or foe == null:
		return
	var at := _by_the_road(world, foe)
	if at.x < 0:
		return
	GameState.sky_told["stone"] = today
	var row: Dictionary = friends[today % friends.size()]
	world.view.actors.add_child(StoneThrower.new(world, row, foe, at, func(hit: bool) -> void: _last = "%s %s %s" % [row["who"], "hit" if hit else "missed", foe.fighter["id"] if is_instance_valid(foe) else "nobody"]))


## The nearest of those on the hero that a stone wouldn't finish.
func _foe(world: World) -> Enemy:
	var near: Enemy = null
	for mob: Enemy in world.get_tree().get_nodes_in_group("mobs"):
		if not mob.hunting or mob.dying or int(mob.fighter["hp"]) < 2 or not world.camera_rig.in_view(mob.global_position):
			continue
		if near == null or mob.global_position.distance_to(world.player.global_position) < near.global_position.distance_to(world.player.global_position):
			near = mob
	return near


## The cell of a road in sight nearest the foe, not on top of the fight; (-1, -1) for none.
func _by_the_road(world: World, foe: Enemy) -> Vector2i:
	var best := Vector2i(-1, -1)
	var seen: Rect2 = world.camera_rig.view_rect(-2.0 * MapView.TILE)
	var here := Packs.cell_of(foe.global_position)
	for y in range(-int(THROWS), int(THROWS) + 1):
		for x in range(-int(THROWS), int(THROWS) + 1):
			var cell := here + Vector2i(x, y)
			if world.map.tile_at(cell) not in Hamlet.WAYS or not Ways.open_ground(world.map, cell) or not seen.has_point(MapView.center(cell)):
				continue
			if minf(Vector2(cell).distance_to(Vector2(world.player_cell)), Vector2(cell).distance_to(Vector2(here))) < APART:
				continue
			if best.x < 0 or cell.distance_squared_to(here) < best.distance_squared_to(here):
				best = cell
	return best


# --- The harness -----------------------------------------------------------------------

## `--nerve 0`: what it takes to frighten each foe; `--stone settler_tomas`: they come by in
## today's first fight, freed or carried for already.
func before_first_map(flags: HarnessFlags) -> void:
	_last = ""
	_asked = flags.value("--stone") if flags.has("--stone") else ""
	Renown.asked_nerve = float(flags.value("--nerve")) if flags.has("--nerve") else -1.0
	for row: Dictionary in Renown.data()["stone"]["throws"]:
		if row["who"] != _asked:
			continue
		if row.has("load"):
			GameState.post.loads.get_or_add("stands", {})[row["load"]] = {"day": 0, "hurt": 0, "at": {"mapId": "", "x": 0, "y": 0}}
		elif _asked.begins_with("mercy_"):
			GameState.progression.pebbles[Mercy.pebble(_asked.trim_prefix("mercy_"), Mercy.GO)] = {"day": Gathering.day_of(GameState.world.steps) - 1}
		else:
			GameState.settlement.settlers.append(_asked)


# --- The report's fields, by name ---------------------------------------------

func field_stone(report: HarnessReport) -> String:
	return _last if report.flags.has("--stone") else ""

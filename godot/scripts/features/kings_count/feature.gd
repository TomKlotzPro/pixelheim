extends Feature
## areas: dungeon combat +vault*
## The Hollow King's count in the game: its map layer (KingsCountLayer), E
## and its cap, the Next line; and in the harness `--putback` and the report's
## count=, their rows beside this script and their flows in
## tools/flows.d/kings_count.txt. The rule is KingsCount's (kings_count.gd).


func layers() -> Dictionary[String, MapLayer]:
	return {"kings_count": KingsCountLayer.new()}


func prompt_at(world: World, _cell: Vector2i) -> Variant:
	var count := of(world.view)
	var target := count.target() if count != null else Rect2()
	return target if target.has_area() else null


func interact(world: World, _cell: Vector2i) -> bool:
	var count := of(world.view)
	return count != null and count.interact()


func lead(world: World) -> Dictionary:
	var count := of(world.view)
	return count.lead() if count != null else {}


## The count on `view`'s floor, null where there is none.
static func of(view: MapView) -> KingsCount:
	return view.dungeon_objects.get_node_or_null("kings_count") as KingsCount if view != null and is_instance_valid(view.dungeon_objects) else null


## `--putback 0.1`: his gold put back as a hero who reads his marks does it:
## thing by thing to the hoard, E at each, rolling that many seconds before a
## blow lands on them (`--reads 0`: never, 0.5: every other one). Until he
## stands down, the hero falls or MOST_S are up; the report's fought= says
## how long it took and what it cost.
func step_putback(h: Harness) -> void:
	const MOST_S := 120.0
	const FRONT := Vector2i(46, 14)
	var world := h.world
	var hero := world.player
	var count := of(world.view)
	var ground := Packs.route_grid(world.map, Rect2i(Vector2i.ZERO, world.map.size))
	var before := float(h.flags.value("--putback"))
	# How much of the next blow is read, as the harness's own fights read them.
	var share := float(h.flags.value("--reads", "1"))
	var read := share
	var was_due := INF
	var since := GameClock.played()
	var cost := {"lost": 0, "at": GameState.hero.hp}
	var tally := func(hp: int, _most: int) -> void:
		cost["lost"] += maxi(0, int(cost["at"]) - hp)
		cost["at"] = hp
	GameState.hp_changed.connect(tally)
	while GameClock.played() - since < MOST_S and not hero.dead and count.counted.size() < count.things.size():
		# While he is on his pile, to the hoard's front, for him to follow.
		var to := count.next_cell() if count.carried < 0 or count.clear() else FRONT
		var goal := Packs.middle(to) if to != Bearing.NOWHERE else hero.global_position
		var way := _step(world.map, ground, hero.global_position, to) if hero.global_position.distance_to(goal) > 4.0 else Vector2.ZERO
		hero.scripted_dir = way
		var due := _due(h)
		if was_due != INF and (due == INF or due > was_due + 0.02):
			read = fmod(read, 1.0) + share
		was_due = due
		if read >= 1.0 and due <= before and hero.moves.can_dodge():
			# Through him to his gold, or out of the way.
			hero.moves.dodge(way)
		elif hero.can_act() and hero.global_position.distance_to(goal) < MapView.TILE * 1.2 and count.target().has_area():
			world.interaction.interact()
		await h.get_tree().physics_frame
	hero.scripted_dir = Vector2.ZERO
	GameState.hp_changed.disconnect(tally)
	h.report.note("fought", "%.1fs -%d%s" % [GameClock.played() - since, cost["lost"], " fell" if hero.dead else ""])
	# On through a screen: his words hold the world.
	await h.get_tree().create_timer(1.5).timeout


## Which way a hero at `from` walks to the cell `to`, round what stands
## between.
func _step(map: MapData, ground: AStarGrid2D, from: Vector2, to: Vector2i) -> Vector2:
	var way := Packs.route(ground, Packs.cell_of(from), to)
	if way.size() <= 2:
		return from.direction_to(Packs.middle(to))
	return from.direction_to(Packs.middle(way[1] if Packs.walks_straight(map, from, Packs.middle(way[1])) else way[0]))


## Seconds until the next told blow under the hero lands, INF for none.
func _due(h: Harness) -> float:
	var hero := h.world.player.global_position
	var due := INF
	for mark: Polygon2D in h.get_tree().get_nodes_in_group(Telegraph.TOLD):
		if not mark.has_meta("struck") and Geometry2D.is_point_in_polygon(hero, mark.polygon):
			due = minf(due, float(mark.get_meta("strikes_at")) - GameClock.played())
	return due


func field_count(report: HarnessReport) -> String:
	var count := of(report.world.view)
	return count.describe() if count != null else ""

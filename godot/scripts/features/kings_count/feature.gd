extends Feature
## areas: dungeon combat +vault*
## The Hollow King's count in the game: its map layer (KingsCountLayer), E
## and its cap; and in the harness `--settle` and the report's count=, their
## rows beside this script and their flows in tools/flows.d/kings_count.txt.
## The rule is KingsCount's (kings_count.gd).


func layers() -> Dictionary[String, MapLayer]:
	return {"kings_count": KingsCountLayer.new()}


func prompt_at(world: World, _cell: Vector2i) -> Variant:
	var count := of(world.view)
	var target := count.target() if count != null else Rect2()
	return target if target.has_area() else null


func interact(world: World, _cell: Vector2i) -> bool:
	var count := of(world.view)
	return count != null and count.interact()


## The count on `view`'s floor, null where there is none.
static func of(view: MapView) -> KingsCount:
	return view.dungeon_objects.get_node_or_null("kings_count") as KingsCount if view != null and is_instance_valid(view.dungeon_objects) else null


## `--settle 0.1`: his gold put back as a hero who reads his marks does it:
## thing by thing to the pile, E at each, rolling that many seconds before a
## blow lands on them (`--reads 0`: never). Until he stands down, the hero
## falls, or KILL_SECONDS are up; the report's fought= says how long it took
## and what it cost.
func step_settle(h: Harness) -> void:
	const MOST_S := 120.0
	const LURE := 4.5
	var world := h.world
	var hero := world.player
	var count := of(world.view)
	var lead := float(h.flags.value("--settle"))
	var reads := float(h.flags.value("--reads", "1")) > 0.0
	var since := GameClock.played()
	var cost := {"lost": 0, "at": GameState.hero.hp}
	var tally := func(hp: int, _most: int) -> void:
		cost["lost"] += maxi(0, int(cost["at"]) - hp)
		cost["at"] = hp
	GameState.hp_changed.connect(tally)
	while GameClock.played() - since < MOST_S and not hero.dead and count.counted.size() < count.things.size():
		var pile := count._pile()
		var goal := pile
		if count.carried < 0:
			goal = _next_thing(count, hero)
		elif not count._clear():
			# He is on it: out to the hall's nearer end, for him to follow.
			goal = pile + Vector2((1.0 if hero.global_position.x > pile.x else -1.0) * LURE * MapView.TILE, 0)
		var way := hero.global_position.direction_to(goal) if hero.global_position.distance_to(goal) > 4.0 else Vector2.ZERO
		hero.scripted_dir = way
		var due := _due(h)
		if reads and due <= lead and hero.can_dodge():
			# Through him to his gold, or out of the way.
			hero.dodge(hero.global_position.direction_to(pile) if count.carried >= 0 else way)
		elif hero.can_act() and hero.global_position.distance_to(goal) < MapView.TILE * 1.2 and count.target().has_area():
			world.interaction.interact()
		if Engine.get_physics_frames() % 60 == 0:
			print("[settle] ", count.describe(), " hero ", Packs.cell_of(hero.global_position), " king ", count._king.mode, " ", (count._king.brain as EliteBrain).telling, " ", Packs.cell_of(count._king.global_position), " hp ", GameState.hero.hp)
		await h.get_tree().physics_frame
	hero.scripted_dir = Vector2.ZERO
	GameState.hp_changed.disconnect(tally)
	h.report.note("fought", "%.1fs -%d%s" % [GameClock.played() - since, cost["lost"], " fell" if hero.dead else ""])
	# On through a screen: his words hold the world.
	await h.get_tree().create_timer(1.5).timeout


func _next_thing(count: KingsCount, hero: Player) -> Vector2:
	var best := count._pile()
	var far := INF
	for index in count.things.size():
		var at := (count.things[index]["node"] as Node2D).position
		if index not in count.counted and index not in count.rolling and at.distance_to(hero.global_position) < far:
			far = at.distance_to(hero.global_position)
			best = at
	return best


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

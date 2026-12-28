extends Feature
## areas: dungeon combat +icecave*
## Black ice in the harness: `--throw`, `--stand-still` and the report's
## slid=, thrown=, struck= and glasshall=, their rows beside this script and
## their flows in tools/flows.d/black_ice.txt. The rule is BlackIce's
## (black_ice.gd), which the hero and the foes each hold; its look is the
## ice's own (shaders/frozen.gdshader). Rimefang's hall is GlassHall's
## (glass_hall.gd), which its room holds (BossRooms).


func layers() -> Dictionary[String, MapLayer]:
	return {"under_ice": UnderIceLayer.new()}


func field_under(report: HarnessReport) -> String:
	var view := report.world.view
	var under := view.dungeon_objects.get_node_or_null("under_ice") as UnderIce if view != null and is_instance_valid(view.dungeon_objects) else null
	return under.describe() if under != null else ""


func field_glasshall(report: HarnessReport) -> String:
	var view := report.world.view
	var hall := view.dungeon_objects.get_parent().get_node_or_null("boss_room/glass_hall") as GlassHall if view != null and is_instance_valid(view.dungeon_objects) else null
	return hall.describe() if hall != null else ""


func field_slid(report: HarnessReport) -> String:
	var ice: BlackIce = report.world.player.moves.ice
	var foes := 0
	for node: Node in report.world.get_tree().get_nodes_in_group("mobs"):
		if node is Enemy:
			foes += (node as Enemy).ice.slides
	if ice.slides + foes == 0:
		return ""
	return "%d %s foes %d" % [ice.slides, "still" if ice.way == Vector2i.ZERO else "going", foes]


## `--throw 19,9`: a blow each to the hero and to a foe, the hero's with the
## grace any blow gives, and what the walls they are thrown into cost them.
func step_throw(h: Harness) -> void:
	const BLOW := 10
	var hero := h.world.player
	var spot := h.flags.list("--throw")
	var foe: Enemy = h.world.foes.spawn_enemy("orc", Vector2i(int(spot[0]), int(spot[1])))
	var hero_had := GameState.hero.hp
	var foe_had := int(foe.fighter["hp"])
	hero.take_hit(BLOW, hero.global_position + Vector2.LEFT)
	foe.take_hit(BLOW, foe.global_position + Vector2.RIGHT)
	await h.get_tree().create_timer(0.4).timeout
	h.report.note("thrown", "hero %d/%d foe %d/%d" % [
		hero_had - BLOW - GameState.hero.hp, BlackIce.slam(h.world.map, int(GameState.hero.stats["maxHp"])),
		foe_had - BLOW - int(foe.fighter["hp"]), BlackIce.slam(h.world.map, int(foe.fighter["maxHp"]))])


func field_struck(report: HarnessReport) -> String:
	return report.noted("struck")


func field_thrown(report: HarnessReport) -> String:
	return report.noted("thrown")


## `--stand-still 20`: the hero stands still on that many spots of the floor's
## black ice, one after the other, each time before a new pack of the floor's
## kinds (`--foe`: that one) that has just seen them from firm ground: how many
## were struck within ten seconds, and the slowest blow. A STOOD line for each.
func step_stand_still(h: Harness) -> void:
	const WITHIN := 10.0
	var world := h.world
	var hero := world.player
	var ice := Tide.cells_of(world.map, BlackIce.TILE_ID)
	var firm: Array[Vector2i] = []
	for cell: Vector2i in world.map.grid:
		if world.map.is_walkable(cell) and world.map.tile_at(cell) != BlackIce.TILE_ID and world.map.region_at(cell) != "":
			firm.append(cell)
	var kinds := Bestiary.spawns_on(world.map.id)
	var asked := int(h.flags.value("--stand-still"))
	var struck := [0.0]
	hero.blow_taken.connect(func() -> void: struck[0] = GameClock.played())
	var times: Array[float] = []
	for i in asked:
		for mob in h.get_tree().get_nodes_in_group("mobs"):
			mob.queue_free()
		var spot := ice[i * ice.size() / asked]
		hero.global_position = MapView.center(spot)
		hero.reset_physics_interpolation()
		hero.moves.ice = BlackIce.new()
		GameState.hero.hp = int(GameState.hero.stats["maxHp"])
		hero.health.heal()
		world.camera_rig.cut()
		await h.get_tree().create_timer(1.0, false).timeout
		# Its home the firm ground nearest four cells off or more.
		var home := firm[0]
		for cell in firm:
			var off := cell.distance_to(spot)
			if off >= 4.0 and (home.distance_to(spot) < 4.0 or off < home.distance_to(spot)):
				home = cell
		var kind: String = h.flags.value("--foe", Bestiary.species_of(kinds[i % kinds.size()], world.map.region_at(home)))
		var pack: Array[Enemy] = []
		for cell in Packs.stands(world.map, {"x": home.x, "y": home.y}):
			pack.append(world.foes.spawn_enemy(kind, cell, world.map.region_at(cell)))
		for foe in pack:
			foe.notice()
		var since := GameClock.played()
		struck[0] = 0.0
		while struck[0] < since and GameClock.played() - since < WITHIN:
			await h.get_tree().physics_frame
		var took := float(struck[0]) - since if struck[0] >= since else INF
		times.append(took)
		print("STOOD %s before %s from %s: %s" % [spot, kind, home, "%.1f s" % took if took < INF else "unhurt, the pack at %s" % [pack.map(func(foe: Enemy) -> String: return "%s %s" % [Packs.cell_of(foe.global_position), foe.mode])]])
	var hits := times.filter(func(took: float) -> bool: return took < INF)
	h.report.note("struck", "%d/%d slowest %.1f" % [hits.size(), asked, hits.max() if not hits.is_empty() else 0.0])

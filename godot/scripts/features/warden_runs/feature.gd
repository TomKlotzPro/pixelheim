extends Feature
## areas: dungeon combat +shafts*
## The Seam Warden, that no blow beats and that is made to run (WardenRun,
## WardenBrain, WardenHall, WardenLeaves): its hall's layer, `--warden` and the
## report's warden=, their rows beside this script and their flows in
## tools/flows.d/warden_runs.txt.


func layers() -> Dictionary[String, MapLayer]:
	return {"warden_hall": WardenHallLayer.new(), "warden_outside": WardenOutside.new()}


func every_second(world: World) -> void:
	var hall := WardenHall.of(world.view)
	if hall != null:
		hall.keep_hour()
		if warden(world) != null and warden(world).helps():
			world.hud.next.look_again()
	WardenOutside.keep_hours(world)


## What its runs are for, once they have led nowhere (WardenBrain.helps): the
## nearest cracked rock that would give now.
func lead(world: World) -> Dictionary:
	var brain := warden(world)
	if brain == null or not brain.helps():
		return {}
	var hero := world.player_cell
	var best := Bearing.NOWHERE
	for wall: Dictionary in WardenRun.standing(world.map.id):
		var cell := WardenRun.rect_of(wall["crack"]).get_center()
		if WardenRun.gives(world.map.id, wall) and (best == Bearing.NOWHERE or hero.distance_squared_to(cell) < hero.distance_squared_to(best)):
			best = cell
	var out := Bearing.at_place("", Text.t("Get it to charge the cracked rock"), world.map.id, best)
	out.merge({"place": "", "progress": "%d/%d" % [brain.through(), WardenRun.walls(world.map.id).size()], "fight": true, "over": 40.0}, true)
	return out


static func warden(world: World) -> WardenBrain:
	for mob: Enemy in world.get_tree().get_nodes_in_group("mobs"):
		if mob.brain is WardenBrain and not mob.dying:
			return mob.brain
	return null


func field_warden(report: HarnessReport) -> String:
	var brain := warden(report.world)
	if brain != null:
		return brain.describe()
	if WardenOutside.of(report.world.view) != null:
		return "hill_asleep" if WardenOutside.of(report.world.view).visible else "hill_empty"
	var hall := WardenHall.of(report.world.view)
	return ("gone " + hall.told).strip_edges() if hall != null else ""


## `--warden 2`: woken, and led through that many walls as one who understood
## it does: stood on its way to the next cracks as it turns, and a step aside
## once it paws. `stand` stays there and is run over; `ring` strikes it thrice.
func step_warden(h: Harness) -> void:
	var told := h.flags.value("--warden")
	var world: World = h.world
	var brain := warden(world)
	if brain == null:
		return
	if brain.enemy.state == EnemyState.IDLE:
		brain.enemy.notice()
	if told == "ring":
		for i in WardenBrain.THINKS_AT:
			brain.enemy.wounds.take_hit(999, world.player.global_position)
			await h.get_tree().create_timer(0.3, false).timeout
		return
	if told == "stand":
		await _led(h, brain, brain.enemy.global_position + Vector2(0, 80), false)
		while brain.doing != WardenBrain.BACK:
			await h.get_tree().physics_frame
		return
	for wall: Dictionary in WardenRun.walls(world.map.id).slice(0, int(told)):
		var crack := WardenRun.rect_of(wall["crack"])
		while is_instance_valid(brain) and brain.doing != WardenBrain.LEAVES and not WardenRun.is_down(world.map.id, wall):
			await _led(h, brain, (Vector2(crack.position) + Vector2(crack.size) / 2.0) * MapView.TILE, true)
	while is_instance_valid(brain) and brain.doing not in [WardenBrain.TURNS, WardenBrain.STUNNED, WardenBrain.LEAVES]:
		await h.get_tree().physics_frame


## One run called towards `spot`: the hero five cells before it on that way.
func _led(h: Harness, brain: WardenBrain, spot: Vector2, aside: bool) -> void:
	while brain.doing != WardenBrain.TURNS:
		await h.get_tree().physics_frame
	var hero: Player = h.world.player
	var way := brain.enemy.global_position.direction_to(spot)
	hero.global_position = brain.enemy.global_position + way * 5.0 * MapView.TILE
	hero.reset_physics_interpolation()
	while brain.doing == WardenBrain.TURNS:
		await h.get_tree().physics_frame
	if aside:
		hero.scripted_dir = way.orthogonal()
		await h.get_tree().create_timer(0.5, false).timeout
		hero.scripted_dir = Vector2.ZERO
	while is_instance_valid(brain) and brain.doing in [WardenBrain.PAWS, WardenBrain.RUNS]:
		await h.get_tree().physics_frame

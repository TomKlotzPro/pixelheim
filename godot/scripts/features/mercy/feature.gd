extends Feature
## areas: combat field story town +overworld* +saltmere* +blackiron* +greyhold*
## The last of a band with its hands up (Mercy, EnemyState.YIELD): it pleads, and E on it
## asks the hero what becomes of it; a blow ends it as any foe. Then what comes of that on
## other days: whoever was robbed is back with two friends, and a note lies on the step.

## How near E reaches one with its hands up, and how far off it slips away unasked.
const NEAR := 2.3 * MapView.TILE
const FORGOTTEN := 16.0 * MapView.TILE
## How long the hero has been somewhere, and how far from everybody, before anybody
## comes back at them there.
const SETTLED_S := 12.0
const ALONE := 10.0 * MapView.TILE
## How far off they come from: past the screen's edge, walking in.
const COMES_FROM := [12, 20]
const WALK_S := 30.0

## Who has come back today, by instance, till they have said their piece.
var _back := 0


func flags_after() -> String:
	return "--pebbles"


func layers() -> Dictionary[String, MapLayer]:
	return {"mercy": MercyThings.new()}


## Enough: who it is, and the first thing it says; or one who came back for what was
## theirs, beaten again, who doesn't stay to ask.
func gave_up(world: Node, foe: Enemy) -> void:
	if foe.has_meta(&"robbed"):
		var id := String(foe.get_meta(&"robbed"))
		_says(world as World, foe, Mercy.one(id)["off"])
		GameState.mark_seen(Mercy.pebble(id, "back"))
		_off(world as World, foe)
		return
	var who := Mercy.next(String(foe.fighter["id"]), GameState)
	if who.is_empty() or not world is World:
		return
	foe.set_meta(&"mercy", who["id"])
	GameState.sky_told["mercy"] = Gathering.day_of(GameState.world.steps)
	_says(world as World, foe, who["plea"])


## `words` over its head once it has stepped back, and not over the gold of the friend who
## fell beside it, still rising. One the hero has answered meanwhile pleads no more.
func _says(world: World, foe: Enemy, words: String) -> void:
	var theirs := foe.get_instance_id()
	var ink := WorldFx.ink_of(words).size
	while true:
		await world.get_tree().create_timer(0.15, false).timeout
		var it := instance_from_id(theirs) as Enemy
		if it == null or it.dying or it.has_meta(&"mercy") and it.state != EnemyState.YIELD:
			return
		var at := it.global_position + Vector2(0, it.drawing.bar_at - 12.0)
		var room := Rect2(at - Vector2(ink.x / 2.0, 0), ink).grow(4.0)
		if not world.fx.shown().any(func(other: Rect2) -> bool: return other.intersects(room)):
			world.fx.say(words, at)
			return


## Whoever stands within the hero's reach with their hands up.
func _by(world: World) -> Enemy:
	for mob: Enemy in world.get_tree().get_nodes_in_group("mobs"):
		if mob.state == EnemyState.YIELD and mob.has_meta(&"mercy") and not mob.dying and mob.global_position.distance_to(world.player.global_position) <= NEAR:
			return mob
	return null


func prompt_at(world: World, cell: Vector2i) -> Variant:
	var foe := _by(world)
	if foe != null:
		return Rect2(foe.global_position + Vector2(-8, foe.drawing.bar_at), Vector2(16, 14.0 - foe.drawing.bar_at))
	return Rect2(MapView.center(PurseThings.mat()) + MercyThings.ASIDE - Vector2(8, 14), Vector2(16, 16)) if _on_step(world, cell) else null


func interact(world: World, cell: Vector2i) -> bool:
	var foe := _by(world)
	if foe != null:
		_ask(world, foe)
		return true
	if _on_step(world, cell):
		_read(world)
		return true
	return false


## What becomes of them. A talk left without an answer leaves them as they stand.
func _ask(world: World, foe: Enemy) -> void:
	var id := String(foe.get_meta(&"mercy"))
	var who := Mercy.one(id)
	world.player.face(foe.global_position - world.player.global_position)
	# By id: a lambda's captured foe, freed, is an engine error at the call.
	var theirs := foe.get_instance_id()
	var box := DialogueBox.new()
	box.npc = Mercy.person(id).merged({"id": "mercy", "lines": who["lines"]}, true)
	box.choices = [Text.t("Go on. Before I change my mind."), Text.t("Turn out your pockets.")]
	box.replies = [who["go"], who["robbed"]]
	box.on_choice = func(index: int) -> void:
		GameState.dialogue_closed.connect(func(_who: String) -> void: _settle(world, instance_from_id(theirs) as Enemy, Mercy.GO if index == 0 else Mercy.ROBBED), CONNECT_ONE_SHOT)
	world.add_child(box)


## Off they go: the band is beaten and paid for as by a fall, without their own gold, or
## with more of it than they'd have left.
func _settle(world: World, foe: Enemy, way: String) -> void:
	if foe == null or foe.dying:
		return
	var id := String(foe.get_meta(&"mercy"))
	if way == Mercy.ROBBED:
		foe.add_gold(int(foe.fighter["gold"]) * (int(Mercy.data()["pockets"]) - 1))
	else:
		foe.fighter["gold"] = 0
	_off(world, foe)
	if way == Mercy.FELLED:
		GameState.mark_seen(Mercy.pebble(id, way))
	else:
		Pebbles.did(Mercy.pebble(id, way), GameState)


func _off(world: World, foe: Enemy) -> void:
	foe.fighter["spared"] = true
	# What a goblin had snatched comes back with the rest (TrickBrain.died).
	if foe.trick != null:
		foe.trick.died()
	world.foes.on_enemy_died(foe)
	foe.spawn_id = ""
	foe.flight.let_go()


func every_second(world: World) -> void:
	Mercy.note(GameState)
	MercyThings.lay(world.view)
	for mob: Enemy in world.get_tree().get_nodes_in_group("mobs"):
		# Left with its hands up, it doesn't wait to be asked twice.
		if mob.has_meta(&"mercy") and mob.state == EnemyState.YIELD and mob.global_position.distance_to(world.player.global_position) > FORGOTTEN:
			_settle(world, mob, Mercy.FELLED)
	_come_back(world)


# --- Those who were robbed -------------------------------------------------------------

func _come_back(world: World) -> void:
	var foe := instance_from_id(_back) as Enemy if _back != 0 else null
	if foe != null and not foe.dying and world.camera_rig.in_view(foe.global_position):
		_says(world, foe, Mercy.one(foe.get_meta(&"robbed"))["back"])
		_back = 0
	var who := Mercy.comes_back(GameState)
	var today := Gathering.day_of(GameState.world.steps)
	if who.is_empty() or int(GameState.sky_told.get("mercy_back", -1)) == today or world.map.id not in Mercy.data()["wilds"] or world.foes.in_fight() or GameClock.played() - world.foes.arrived_at < SETTLED_S:
		return
	if world.get_tree().get_nodes_in_group("npcs").any(func(npc: Node2D) -> bool: return npc.global_position.distance_to(world.player.global_position) < ALONE):
		return
	if _bring_back(world, who):
		GameState.sky_told["mercy_back"] = today


## `who` and two of their kind, from past the screen's edge, all three after the hero.
func _bring_back(world: World, who: Dictionary) -> bool:
	var at := _far_off(world)
	if at.x < 0:
		return false
	var kind := String(who["kinds"][0])
	var near: Array = [at] + Npcs.SIDES.map(func(side: Vector2i) -> Vector2i: return at + side).filter(world.map.is_walkable)
	for i in 3:
		var foe: Enemy = world.foes.spawn_enemy(kind, near[i % near.size()], world.map.region_at(at), "", false, true, Vector2i(-1, -1), 0, {"name": Mercy.person(who["id"])["name"]} if i == 0 else {})
		if i == 0:
			foe.set_meta(&"robbed", who["id"])
			_back = foe.get_instance_id()
		# Held to it whatever the levels, and no leash for long enough to get here.
		foe.woken = true
		foe.at_bay = true
		foe.route.bound_until = GameClock.played() + WALK_S
		foe.notice()
	return true


## Open ground off the screen that can walk to the hero, (-1, -1) for none.
func _far_off(world: World) -> Vector2i:
	var hero: Vector2i = world.player_cell
	var map := world.map
	var area := Rect2i(hero - Vector2i.ONE * COMES_FROM[1], Vector2i.ONE * (2 * COMES_FROM[1] + 1))
	var grid := Packs.route_grid(map, area)
	for _try in 24:
		var at := hero + Vector2i(Vector2.from_angle(randf() * TAU) * randf_range(COMES_FROM[0], COMES_FROM[1]))
		if map.is_walkable(at) and not world.camera_rig.in_view(MapView.center(at)) and not Packs.route(grid, at, hero).is_empty():
			return at
	return Vector2i(-1, -1)


# --- What lies on the step --------------------------------------------------------------

static func _on_step(world: World, cell: Vector2i) -> bool:
	return world.map != null and world.map.id == "town" and PurseThings.mat() in [cell, world.player_cell] and not Mercy.left_on_step(GameState).is_empty()


func _read(world: World) -> void:
	var who := Mercy.left_on_step(GameState)
	var got := Mercy.take_in(who["id"], GameState)
	MercyThings.lay(world.view)
	var box := DialogueBox.new()
	box.npc = Mercy.person(who["id"]).merged({"id": "mercy_note", "lines": [who["leaves"]["note"]]}, true)
	GameState.dialogue_closed.connect(func(_who: String) -> void: world.messages.flash(got), CONNECT_ONE_SHOT)
	world.add_child(box)


# --- The harness -----------------------------------------------------------------------

## `--mercy crumb:robbed,mog:go`: what was done with them, the day before; `crumb:back`,
## one robbed who has been back already.
func before_first_map(flags: HarnessFlags) -> void:
	_back = 0
	for said: String in flags.list("--mercy"):
		var id := said.get_slice(":", 0)
		var way := said.get_slice(":", 1)
		GameState.progression.pebbles[Mercy.pebble(id, Mercy.ROBBED if way == "back" else way)] = {"day": Gathering.day_of(GameState.world.steps) - 1}
		if way == "back":
			GameState.mark_seen(Mercy.pebble(id, way))
	Mercy.note(GameState)


## The last of a band of `--begs <kind>` beside the hero, struck low: it gives up; or
## `--begs crumb`, robbed, come back, and beaten again.
func step_begs(h: Harness) -> void:
	var world: World = h.world
	var at := world.player_cell
	for side in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]:
		if world.map.is_walkable(world.player_cell + side):
			at = world.player_cell + side
			break
	var asked := h.flags.value("--begs")
	var back := Mercy.one(asked)
	var foe: Enemy = world.foes.spawn_enemy(asked if back.is_empty() else back["kinds"][0], at, world.map.region_at(at), "begs")
	if not back.is_empty():
		foe.set_meta(&"robbed", asked)
	world.foes.pack_alive["begs"] = 1
	await h.get_tree().physics_frame
	foe.notice()
	foe.enter(EnemyState.CHASE)
	foe.take_hit(99999, world.player.global_position)
	world.player.face(foe.global_position - world.player.global_position)
	await h.get_tree().create_timer(0.6).timeout


# --- The report's fields, by name ---------------------------------------------

func field_mercy(report: HarnessReport) -> String:
	if not (report.flags.has("--mercy") or report.flags.has("--begs")):
		return ""
	var said: PackedStringArray = []
	for each: Dictionary in Mercy.folk():
		var way := Mercy.done(each["id"], GameState)
		if way != "":
			said.append("%s:%s%s" % [each["id"], way, ":about" if GameState.has_seen(Mercy.pebble(each["id"], "about")) else ""])
	for mob: Enemy in report.world.get_tree().get_nodes_in_group("mobs"):
		if mob.has_meta(&"mercy"):
			said.append("%s %s" % [mob.get_meta(&"mercy"), "gone" if mob.dying else "off" if mob.flight.for_good else "begs" if mob.state == EnemyState.YIELD else mob.mode])
		elif mob.has_meta(&"robbed") and mob.flight.for_good:
			said.append("%s off" % mob.get_meta(&"robbed"))
		elif mob.has_meta(&"robbed"):
			said.append("%s back with %d" % [mob.get_meta(&"robbed"), report.world.get_tree().get_nodes_in_group("mobs").filter(func(one: Enemy) -> bool: return one != mob and one.woken and not one.dying).size()])
	var left := Mercy.left_on_step(GameState)
	if not left.is_empty():
		said.append("step:%s" % left["id"])
	return "; ".join(said)

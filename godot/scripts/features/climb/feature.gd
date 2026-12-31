extends Feature
## areas: field travel story night save +frostgate*
## The climb to the Frostgate in the world (Climb says when and by what rules,
## ClimbLayer draws it, Blizzard blows it): Gunnar at the foot of the pass with a
## light to give, E on a cairn, the way from fire to fire on the Next line, and
## the pass opening under a clear sky at the sixth. Its flags and its field are
## beside this script, its flows in tools/flows.d/climb.txt.

## How near E reaches a cairn, and Gunnar, in cells.
const REACH := 1.9
## The scene at the top.
const TOP := "climb_top"
## Who comes out at it: the group the scene shows, and where he stands then.
const ASKE := "frost_aske"
const COMES_OUT := &"climb_aske"
const DOORSTEP := Vector2i(27, 7)
## How long the hero stands in the quiet before the camera turns, in seconds.
const QUIET_S := 2.6


func layers() -> Dictionary[String, MapLayer]:
	return {"climb": ClimbLayer.new()}


static func _words() -> Dictionary:
	return Text.doc("story")["climb"]


## The cairn E would light, -1 for none: the next, within reach.
func _cold_cairn(world: World) -> int:
	var storm := Blizzard.here(world)
	var next := GameState.progression.cairns
	if storm == null or storm.dropped or next >= Climb.CAIRNS.size():
		return -1
	return next if world.player.global_position.distance_to(ClimbLayer.foot(next) + Vector2(0, -4)) < REACH * MapView.TILE else -1


## Him, near enough or the one E is said over: his own lines wait till he has
## given his light.
func _gunnar(world: World) -> Npc:
	var storm := Blizzard.here(world)
	if storm == null or storm.dropped:
		return null
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if villager.data["id"] == "frost_gunnar" and (villager.global_position.distance_to(world.player.global_position) < REACH * MapView.TILE or world.folk.beside().get("who") == villager):
			return villager
	return null


func prompt_at(world: World, _cell: Vector2i) -> Variant:
	var next := _cold_cairn(world)
	return Rect2(ClimbLayer.foot(next) - Vector2(20, 46), Vector2(40, 46)) if next >= 0 else null


func interact(world: World, _cell: Vector2i) -> bool:
	var next := _cold_cairn(world)
	if next >= 0:
		if Blizzard.flame > 0.0:
			var storm := Blizzard.here(world)
			storm.light(next)
			if storm.dropped:
				_open(world, storm)
			else:
				world.messages.flash(_words()["lit"][next])
		else:
			world.messages.flash(_words()["ask" if GameState.progression.cairns == 0 and not GameState.has_seen(Climb.FIRE_GIVEN) else "cold"])
		return true
	var gunnar := _gunnar(world)
	if gunnar == null:
		return false
	var box := DialogueBox.new()
	box.npc = gunnar.data.merged({"lines": _words()["again" if GameState.has_seen(Climb.FIRE_GIVEN) else "gunnar"]}, true)
	box.must_hear = not GameState.has_seen(Climb.FIRE_GIVEN)
	box.tree_exited.connect(func() -> void:
		if not GameState.has_seen(Climb.FIRE_GIVEN):
			GameState.mark_seen(Climb.FIRE_GIVEN)
			Blizzard.flame = 1.0
			Sound.play("lantern_lit"))
	world.add_child(box)
	return true


## The way up, while the storm is on: to Gunnar, then from fire to fire.
func lead(world: World) -> Dictionary:
	var storm := Blizzard.here(world)
	if storm == null or storm.dropped or not Climb.on(GameState.progression):
		return {}
	var step := "ask" if not GameState.has_seen(Climb.FIRE_GIVEN) else "light" if Blizzard.flame > 0.0 else "back"
	var out := Bearing.at_place(Catalog.place_name(Climb.MAP), _words()["next"][step], Climb.MAP, Climb.GUNNAR if step == "ask" else storm.next_step())
	out.merge({"place": "", "progress": "%d/%d" % [GameState.progression.cairns, Climb.CAIRNS.size()] if step != "ask" else "", "fight": true}, true)
	return out


## The way goes round banks and rocks: looked at again at each step.
func stepped(world: World) -> void:
	if Blizzard.here(world) != null and not Blizzard.here(world).dropped:
		world.hud.next.look_again()


## The sixth fire: the wind falls, it is quiet a while, Aske comes to the door,
## and the camera looks back down the road.
func _open(world: World, storm: Blizzard) -> void:
	await world.get_tree().create_timer(QUIET_S, false).timeout
	if not is_instance_valid(storm) or Blizzard.here(world) != storm:
		return
	# Behind his door till the scene opens it (`show`), or is skipped.
	for who: Dictionary in world.folk.folk_of(world.map):
		if who["id"] == ASKE:
			var aske := world.folk.walk_in(who, DOORSTEP)
			aske.gather_at = DOORSTEP
			aske.add_to_group(COMES_OUT)
			aske.hide()
	world.stage.play_story(TOP, func() -> void:
		for aske: Npc in world.get_tree().get_nodes_in_group(COMES_OUT):
			aske.show()
			aske.gather_at = aske.home
		world.hud.next.look_again())


# --- The harness ----------------------------------------------------------------

## `--climb <n>`: the storm on, Maren's letter to Aske in hand, n cairns lit;
## 6, it has blown over.
func before_first_map(flags: HarnessFlags) -> void:
	if not flags.has("--climb"):
		return
	var progression := GameState.progression
	progression.quests[Climb.LETTER] = {"done": false, "progress": 0}
	progression.cairns = clampi(int(String(flags.value("--climb"))), 0, Climb.CAIRNS.size())
	if progression.cairns > 0:
		GameState.mark_seen(Climb.FIRE_GIVEN)


## `--flame <share>`: what is left of the flame, and the storm whole at once,
## no gust in it but those asked for.
func step_flame(h: Harness) -> void:
	var storm := Blizzard.here(h.world)
	storm.tame = true
	storm._left = INF
	storm.strength = 1.0
	GameState.mark_seen(Climb.FIRE_GIVEN)
	Blizzard.flame = float(String(h.flags.value("--flame")))
	await h.get_tree().process_frame


## `--gust <west|east>`: one from there, told and blown.
func step_gust(h: Harness) -> void:
	var storm := Blizzard.here(h.world)
	storm.strength = 1.0
	storm.tell(-1.0 if h.flags.value("--gust") == "west" else 1.0)


## `--chill <share>`: how far the cold has gone.
func step_chill(h: Harness) -> void:
	Blizzard.here(h.world).cold = float(String(h.flags.value("--chill")))


func field_climb(report: HarnessReport) -> String:
	var storm := Blizzard.here(report.world)
	if storm == null:
		return "over %d" % ClimbLayer.cairns(report.world.view).filter(func(root: Node2D) -> bool: return root.has_node("fire")).size() if report.world.map != null and report.world.map.id == Climb.MAP else ""
	return "%s%d/%d flame %.2f cold %.2f %s carried %.1f" % ["over " if storm.dropped else "", GameState.progression.cairns, Climb.CAIRNS.size(),
		maxf(Blizzard.flame, 0.0), storm.cold, "lee" if storm.sheltered else "open", storm.carried]

extends Feature
## areas: town story quest rooms +town_house* +town_hall
## The evening of the four gifts, in the world: once it is set (Talks, FourGifts),
## out of the dark into the lit hall and its scene (GiftsScene); then the hall as
## they have it till eleven, everybody shifting from foot to foot to the music and
## with a word for the hero, and out by the door. `--gifts` and the report's
## gifts=; its flows are in tools/flows.d/four_gifts.txt.

## A foot to the other: the feast's tune goes at 110 to the minute.
const FOOT_S := 60.0 / 110.0


## `--gifts`: the four found, or the evening set, or held already.
func before_first_map(flags: HarnessFlags) -> void:
	var given := flags.value("--gifts")
	if given == "":
		return
	for place: Dictionary in FourGifts.places():
		# "old": a save in the middle of the errands, the first two delivered and
		# the third in the satchel.
		var at := FourGifts.places().find(place) if given == "old" else 3
		if at < 2:
			GameState.post.delivered.append(place["item"])
		elif at == 2:
			GameState.post.bag.append(place["item"])
		GameState.progression.hunted.append(FourGifts.keeper(place))
	FourGifts.hand_over(GameState)
	if given != "found":
		FourGifts.call_everybody(GameState)
	if given in ["held", "late"]:
		FourGifts.hold(GameState)
	if given == "late":
		GameState.world.steps += FourGifts.TILL - FourGifts.FROM - 3


func every_second(world: World) -> void:
	if (world.harness and not HarnessFlags.given().has("--gifts")) or Screen.holds() > 0:
		return
	if FourGifts.due(GameState):
		if not (world.foes.in_fight() or world.player.dead):
			_open_the_doors(world)
		return
	if world.map.id != FourGifts.hall(GameState.settlement):
		return
	var here := world.get_tree().get_nodes_in_group("npcs").filter(func(villager: Npc) -> bool: return FourGifts.is_guest(villager.data) and not villager.is_queued_for_deletion())
	for guest: Npc in here:
		if FourGifts.on(GameState):
			_dance(guest)
		elif FourGifts.question(FourGifts.USHER, GameState).is_empty():
			_see_out(world, guest, guest == here[0])


## Seven o'clock: the hall, lit, and the hero before the throne.
func _open_the_doors(world: World) -> void:
	if world.has_meta("gathering"):
		return
	world.set_meta("gathering", true)
	await world.hushed_build(true)
	world.remove_meta("gathering")
	if not FourGifts.due(GameState):
		return
	var room := FourGifts.hall(GameState.settlement)
	world.go(world.load_map(room), FourGifts.SPOTS[room]["hero"], Passage.CUT)
	world.player.face(Vector2.DOWN)
	var scene := GiftsScene.new(world)
	var tour := preload("res://scripts/reveal_screen.gd").new()
	tour.world = world
	tour.stops.assign(scene.stops())
	tour.on_done = scene.finish
	FourGifts.hold(GameState)
	world.add_child(tour)


## From one foot to the other, neighbours the other way round.
static func _dance(guest: Npc) -> void:
	if guest.has_meta("dances") or GameState.settings.reduce_motion:
		return
	guest.fete = true
	var stood := guest.sprite.position
	var side := 1 if (guest.home.x + guest.home.y) % 2 == 0 else -1
	var dance := guest.sprite.create_tween().set_loops()
	for foot: int in [side, -side]:
		dance.tween_property(guest.sprite, "position", stood + Vector2(0, -1), 0.08)
		dance.tween_property(guest.sprite, "position", stood + Vector2(foot, 0), 0.08)
		dance.tween_interval(FOOT_S - 0.16)
	guest.set_meta("dances", dance)
	guest.set_meta("stood", stood)


## Eleven: out by the door, and the mayor of the Town Hall back to his desk.
func _see_out(world: World, guest: Npc, first: bool) -> void:
	var door := FourGifts.door(world.map)
	if guest.has_meta("dances"):
		(guest.get_meta("dances") as Tween).kill()
		guest.remove_meta("dances")
		guest.sprite.position = guest.get_meta("stood")
		guest.fete = false
		if first:
			world.messages.flash(FourGifts.data()["over"])
	if world.map.id == FourGifts.TOWN_HALL and guest.data["who"] == "mayor":
		var desk := Npcs.by_id("mayor", [])
		guest.data = desk
		guest.home = Vector2i(int(desk["x"]), int(desk["y"]))
		guest.rest_face = "down"
		guest.gather_at = guest.home
	elif guest.cell == door:
		guest.queue_free()
	else:
		guest.gather_at = door


# --- The report's field ---------------------------------------------------------

## How far it is, who is in this room for it, and which of the four things.
func field_gifts(report: HarnessReport) -> String:
	var seen := GameState.progression
	var lit := FourGifts.places().filter(func(place: Dictionary) -> bool: return FourGifts.found(place, seen)).size()
	if lit == 0:
		return ""
	var here := report.world.get_tree().get_nodes_in_group("npcs").filter(func(villager: Npc) -> bool: return FourGifts.is_guest(villager.data) and not villager.is_queued_for_deletion())
	var there: Array = report.world.view.room.get("pieces", []).filter(func(piece: Dictionary) -> bool: return piece.get("of", "") == FourGifts.GIVEN and not FourGifts.still_to_come(piece, GameState))
	return "%s; here %d; there %d" % ["held" if FourGifts.HELD in seen.story_seen else "due" if FourGifts.due(GameState) else "found %d" % lit, here.size(), there.size()]

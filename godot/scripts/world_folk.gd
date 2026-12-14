class_name Folk
extends Node
## areas: town story
## The villagers (Solid Ground, PIX-260: moved out of world.gd as it was):
## who stands on a map, drawn again when a recruit settles or the town
## grows; who stands beside the hero; and the village's hours (PIX-149).
## They stand on the world's y-sorted actors layer, in the "npcs" group.

var world: World


## Villagers who live on this map now, each made and stood there.
func spawn_for(data: MapData) -> void:
	_arriving.clear()
	for npc: Dictionary in folk_of(data):
		_stand(npc)


## Who lives on this map now: tier-gated townsfolk and recruits.
func folk_of(data: MapData) -> Array:
	var settlers := GameState.settlement.settlers
	var folk := Npcs.on_map(data.id, GameState.settlement.town_tier, settlers, Town.done_projects(GameState.settlement), Relics.gate_open(GameState.progression), Letters.tin_waits(GameState.progression), beats())
	# Morvax where the story has him (PIX-253 step 10): by the fountain
	# once the collar is off, on his bench there once he's home, and up at
	# his forge staying but for festival days.
	folk = Homecoming.placed(folk, data.id, GameState.progression, GameState.settlement, GameState.holdings.festival_on(), Gathering.day_of(GameState.world.steps))
	# On the night of the fire only the survivors are about (PIX-152), and
	# nobody anywhere else (PIX-510: the banker by the road talked of
	# caravans, the mayor in his hall of rebuilding).
	if GameState.progression.prologue != Prologue.DONE:
		folk = Prologue.folk(data.id)
	# On the Night of Bells everyone is out at their job (PIX-253 step 9).
	var bells: bool = GameState.progression.bells != Bells.NONE and data.id == "town"
	if bells:
		folk = Bells.folk(settlers, GameState.settlement.town_tier)
	# A festival day's barker runs the ring toss on the square (PIX-159).
	if data.id == "town" and GameState.holdings.festival_on() and GameState.progression.prologue == Prologue.DONE and not bells:
		var barker: Dictionary = Npcs.festival_barker().duplicate()
		barker.merge({"x": int(Town.festival("barker")["x"]), "y": int(Town.festival("barker")["y"])})
		folk.append(barker)
	# Market day's keepers by their stalls, and Jory calling it unless the
	# festival has him (PIX-619).
	var market := MarketDay.open(GameState.progression, GameState.settlement, Gathering.day_of(GameState.world.steps))
	if data.id == "town" and market:
		folk.append_array(MarketDay.keepers(GameState.town_tier()))
		if not GameState.holdings.festival_on():
			folk.append(MarketDay.barker())
	# And those an answer sat on the square's bench for the day (PIX-623:
	# Odile and Bram, once she's been told), away from home meanwhile.
	folk = Choices.seated(folk, data.id, GameState.progression, market)
	# Someone out from the village to see a healed lamp (PIX-324).
	folk.append_array(Lamps.visitors(Lamps.now(data.id), Gathering.day_of(GameState.world.steps)))
	# Someone by the road today (PIX-625), away from home while they wait.
	return WaysideMoments.placed(folk, data.id, WaysideMoments.today())


## The villager `npc` (folk_of) made and stood at home.
func _stand(npc: Dictionary) -> Npc:
	var villager: Npc = preload("res://scripts/npc.gd").new()
	villager.world = world
	villager.data = npc
	# Home before they enter the world (PIX-253 step 10): a villager is
	# a body synced to physics, which takes its first place as it enters
	# the tree and holds it until physics runs - and the ending's tour
	# holds the world the moment the town is drawn, so everyone stood at
	# the map's corner through it (Morvax's bench empty).
	villager.position = MapView.center(Vector2i(int(npc["x"]), int(npc["y"])))
	villager.add_to_group("decor")
	villager.add_to_group("npcs")
	world.actors.add_child(villager)
	return villager


## Whether a villager's `linesWhen` condition holds for this hero (PIX-443).
func beats() -> Callable:
	return Npcs.beat_met.bind(GameState.progression, GameState.settlement, GameState.post)


## The folk of a map walked into over a line (One Reach, PIX-269): where
## the hour puts them, each in sight `coming` into it (fading in) - two
## frames on, as making them is a few milliseconds the crossing's own frame
## can do without, and COME_A_FRAME of them a frame (PIX-603: Saltmere's all
## at once were some 12 ms of a browser's frame, each new face dyed as it is
## made), each lot where the hour puts it before it is drawn.
const COME_A_FRAME := 3
var _coming := 0
var _come: Callable
## Those of the map walked into still to be made (folk_of).
var _arriving: Array = []


func come_in(coming: Callable) -> void:
	_come = coming
	_coming = 2
	_arriving.clear()


func _process(_delta: float) -> void:
	if _coming > 0:
		_coming -= 1
		if _coming > 0 or world.map == null:
			return
		_arriving = folk_of(world.map)
	elif _arriving.is_empty():
		return
	var came: Array[Npc] = []
	for i in mini(COME_A_FRAME, _arriving.size()):
		came.append(_stand(_arriving.pop_front()))
	keep_hours(true)
	for villager: Npc in came:
		_come.call(villager)


## The beam off the villager `id` lies pinned under (PIX-515, Npc.unpin).
func unpin(id: String) -> void:
	if not is_inside_tree():
		return
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		if villager.data["id"] == id:
			villager.unpin()


## A recruit settled or the town grew: redraw who stands on this map.
func respawn() -> void:
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		villager.queue_free()
	spawn_for(world.map)


## The villager beside the hero, faced side first: {npc, side, who (the
## one standing there)} or {}.
func beside() -> Dictionary:
	var occupied := {}
	var standing := {}
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		if not villager.away:
			occupied[villager.cell] = villager.data
			standing[villager.cell] = villager
	var found := Npcs.beside(occupied, world.player_cell, Vector2i(world.player.facing))
	if not found.is_empty():
		found["who"] = standing[world.player_cell + Vector2i(found["side"])]
	return found


## The village's hours (PIX-149): lamps and windows lit at night, and the
## folk who wander - villagers, builders, children, the cat and the dog - go
## home after dark and come back in the morning, never vanishing in view.
## On arriving, everyone is simply where the hour puts them.
func keep_hours(arriving := false) -> void:
	var night := DayNight.is_night(GameState.world.steps)
	# A room with no window keeps the night's glows at every hour, as its
	# light does (LightRig, PIX-582: Morvax's candle pools burned by day
	# with no halo on their flames).
	world.view.set_night(night or world.map.id in PunyInterior.WINDOWLESS)
	var map: MapData = world.map
	var rig: CameraRig = world.camera_rig
	var tile: float = world.TILE
	# At dusk, and all day on a festival, the town's folk walk to the square
	# (PIX-159); each takes a spot of its own.
	var gathering: bool = map.id == "town" and not night and GameState.progression.prologue == Prologue.DONE \
		and (DayNight.is_dusk(GameState.world.steps) or GameState.holdings.festival_on())
	var spots := Town.gathering_spots(map) if gathering else ([] as Array[Vector2i])
	var taken := {}
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		if villager.is_queued_for_deletion():
			continue
		var id := String(villager.data["id"])
		if not villager.data.get("wander", false) and not id.begins_with("worker_"):
			continue
		var home_seen := rig.in_view(MapView.center(villager.home), tile)
		if villager.away != night and (arriving or (not rig.in_view(villager.position, tile) and (night or not home_seen))):
			villager.set_away(night)
		if villager.away or id.begins_with("worker_") or not villager.data.get("wander", false):
			continue
		if gathering and villager.gather_at == villager.NOWHERE and taken.size() < spots.size():
			var index := Npcs.id_hash(id) % spots.size()
			while taken.has(index):
				index = (index + 1) % spots.size()
			taken[index] = true
			villager.gather_at = spots[index]
			if arriving or (not rig.in_view(villager.position, tile) and not rig.in_view(MapView.center(spots[index]), tile)):
				villager.place_at(spots[index])
		elif gathering and villager.gather_at != villager.NOWHERE:
			taken[spots.find(villager.gather_at)] = true
		elif not gathering and villager.gather_at != villager.NOWHERE and not rig.in_view(villager.position, tile) and not home_seen:
			# The gathering's over by day (a night skipped at the inn): home.
			villager.set_away(false)

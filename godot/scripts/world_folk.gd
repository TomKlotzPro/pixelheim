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
	var folk := folk_of(data)
	_keep_off = still(folk)
	for npc: Dictionary in folk:
		stand_one(npc)
	_past_the_gate()


## The village's people as the road before its gate sees them (Skyline): each a picture at
## what they do, out of everybody's reach and no part of this map's folk. Walked out past,
## they are where they were a step ago.
const PAST := "past_the_gate"
## And those of the village as it was left, each what _picture takes.
var _left: Array[Array] = []


## The map drawn now about to be taken down.
func leave() -> void:
	_left.clear()
	for villager: Npc in get_tree().get_nodes_in_group("npcs") if world.view != null and world.view.data.id == "town" else []:
		_left.append([villager.data, villager.cell, villager.rest_face, villager.away, villager.position - villager.place_of(villager.cell)])


func _past_the_gate() -> void:
	get_tree().call_group(PAST, "queue_free")
	if world.view == null or world.view.skyline.is_empty() or GameState.progression.prologue != Prologue.DONE:
		return
	for villager in _left:
		_picture.callv(villager)
	for npc: Dictionary in _placed(_living("town"), "town") if _left.is_empty() else []:
		var cell := out_in_town(npc)
		_picture(npc, cell if cell != Npc.NOWHERE else Vector2i(npc["x"], npc["y"]), npc.get("face", "down"), cell == Npc.NOWHERE)


func _picture(npc: Dictionary, cell: Vector2i, face: String, away: bool, off := Vector2.ZERO) -> void:
	var at := cell + Skyline.TOWN_AT
	if not Skyline.shows(world.view.skyline, at):
		return
	var figure: Npc = preload("res://scripts/npc.gd").new()
	figure.world = world
	# (A `line` of their own: no pace, no mark, no clock.)
	figure.data = npc.merged({"x": at.x, "y": at.y, "wander": false, "line": "", "face": face}, true)
	figure.add_to_group("decor")
	figure.add_to_group(PAST)
	# (Put where they are by hand, not by the body they have: stand_one.)
	figure.sync_to_physics = false
	world.actors.add_child(figure)
	figure.position += off
	figure.visible = not away


## Where `npc` of the village stands at this hour, in its cells: NOWHERE for in, or gone to
## the square with the others.
static func out_in_town(npc: Dictionary) -> Vector2i:
	if gone_in(npc, "town"):
		return Npc.NOWHERE
	var evening := Evenings.cell_on("town", npc, GameState.progression, GameState.settlement, GameState.world.steps)
	if evening != Npc.NOWHERE:
		return evening
	if npc.get("wander", false) and (DayNight.is_dusk(GameState.world.steps) or feasting("town")):
		return Npc.NOWHERE
	return Vector2i(npc["x"], npc["y"])


## Where those of `folk` (folk_of) who stand put all day stand, cell ->
## true: what the wanderers' pacing and the square's spots keep a cell
## clear of (PIX-627).
static func still(folk: Array) -> Dictionary:
	var out := {}
	for npc: Dictionary in folk:
		if not npc.get("wander", false):
			for cell in Crowd.holds(npc):
				out[cell] = true
	return out


## Who lives on this map now: tier-gated townsfolk and recruits; in somebody's
## home (Homes), who of them has gone in, whoever keeps it, and its own.
func folk_of(data: MapData) -> Array:
	if not Homes.has(data.id):
		return _placed(_living(data.id), data.id)
	var street := Homes.outside(data.id)
	var about := _living(street)
	# Whoever keeps it, unless they are out in the street today (Mirelle, an afternoon by the fountain).
	var keeps := _living(data.id).filter(func(npc: Dictionary) -> bool: return about.all(func(other: Dictionary) -> bool: return other["id"] != npc["id"]))
	return _placed(Homes.folk(data.id, about.filter(gone_in.bind(street)) + keeps, DayNight.minute_of(GameState.world.steps), _waited_on()), data.id)


func _placed(folk: Array, map_id: String) -> Array:
	for feature in Features.all():
		folk = feature.placed(folk, map_id)
	return folk


func _living(map_id: String) -> Array:
	var day := Gathering.day_of(GameState.world.steps)
	var folk := TaleLamp.placed(on(map_id, GameState.progression, GameState.settlement, GameState.post, GameState.holdings.festival_on(), day), GameState)
	# Someone out from the village to see a healed lamp (PIX-324).
	var out_to_see := Lamps.visitors(Lamps.now(map_id), day)
	if Company.walks_on(map_id, GameState.progression):
		# Not Bram by a lamp while he walks behind the hero.
		var him: String = Npcs.by_id(String(Company.data()["npc"]), [])["name"]
		out_to_see = out_to_see.filter(func(who: Dictionary) -> bool: return who["name"] != him)
	folk.append_array(out_to_see)
	# Those a banquet has in the castle's kitchen today.
	folk = BanquetDay.placed(folk, map_id, GameState)
	# The bakery's sisters at their table, or at the market.
	folk = BakeryTable.placed(folk, map_id)
	# The two of the duet, and who listens (Duet).
	folk = Duet.placed(folk, map_id, GameState)
	# Someone by the road today (PIX-625), away from home while they wait,
	# those at the crown's court this morning, by the Frostgate's fires, at the
	# evening of the four gifts and at the castle's banquet.
	folk = Court.placed(WaysideMoments.placed(folk, map_id, WaysideMoments.today()), map_id, GameState)
	folk = BanquetHall.placed(FourGifts.placed(Climb.placed(folk, map_id, GameState.progression), map_id, GameState), map_id, GameState)
	# And those the ruler's afternoon has gathered somewhere in the village.
	return Afternoons.placed(SniktDinner.placed(folk, map_id, GameState), map_id, GameState)


## Whether folk of map `map_id` are home for the night: after dark, but a festival
## goes on: nobody goes home before one. A season's feast is one from its table's
## hour to midnight. Nor do they on the Night of Bells, each at their job, nor on the
## quiet evening in its place (Sit), each at their lamp.
static func bedtime(map_id: String) -> bool:
	return not up_tonight() and DayNight.is_night(GameState.world.steps) and not (feasting(map_id) and Crowd.up_late(DayNight.minute_of(GameState.world.steps)))


static func up_tonight() -> bool:
	return GameState.progression.bells not in [Bells.NONE, Bells.MARCH] or Sit.on(GameState.progression)


static func feasting(map_id: String) -> bool:
	return map_id == "town" and (GameState.holdings.festival_on() and GameState.progression.prologue == Prologue.DONE \
		or DayNight.minute_of(GameState.world.steps) >= YearSquare.SERVED and Almanac.feast(GameState.progression, GameState.settlement, Gathering.day_of(GameState.world.steps)) != "")


## Whether the villager `npc` of map `map_id` has gone in for the night: whoever
## wanders by day, or has a bed we know of (Homes); not one out for the evening,
## nor one the hero's leads and letters wait on, who stays up wherever they live.
## Who keeps hours of their own is in outside them.
static func gone_in(npc: Dictionary, map_id: String) -> bool:
	if npc.has("hours"):
		return not Crowd.about(npc, DayNight.minute_of(GameState.world.steps))
	return bedtime(map_id) and _has_home(npc, map_id) and not Evenings.out(npc, GameState.progression, GameState.settlement, GameState.world.steps) \
		and npc["id"] not in _waited_on()


static func _waited_on() -> Array[String]:
	return Evenings.waited_on(GameState.progression, GameState.settlement, GameState.pack.items, GameState.world.discovered, GameState.post)


static func _has_home(npc: Dictionary, map_id: String) -> bool:
	return npc.get("wander", false) or Homes.has_bed(npc["id"], map_id) and not npc.has("hours") and not Guard.stays_up(npc["id"], GameState.settlement)


## Who lives on map `map_id` on day `day`, a `festival` or not, for the
## hero whose story, town and post these are: folk_of's, given its state,
## so a test can stand the square on every kind of day (PIX-627).
static func on(map_id: String, progression: ProgressionState, settlement: SettlementState, post: PostState, festival: bool, day: int) -> Array:
	var settlers := settlement.settlers
	var folk := Npcs.on_map(map_id, settlement.town_tier, settlers, Town.done_projects(settlement), Relics.gate_open(progression), Letters.tin_waits(progression), Npcs.beat_met.bind(progression, settlement, post))
	# Morvax where the story has him (PIX-253 step 10): by the fountain
	# once the collar is off and once he's home, and up at his forge
	# staying but for festival days.
	folk = Homecoming.placed(folk, map_id, progression, settlement, festival, day)
	# On the night of the fire only the survivors are about (PIX-152), and
	# nobody anywhere else (PIX-510: the banker by the road talked of
	# caravans, the mayor in his hall of rebuilding).
	if progression.prologue != Prologue.DONE:
		folk = Prologue.folk(map_id)
	# On the Night of Bells everyone is out at their job (PIX-253 step 9).
	var bells: bool = progression.bells not in [Bells.NONE, Bells.MARCH] and map_id == "town"
	if bells:
		folk = Bells.folk(settlers, settlement.town_tier)
	# A festival day's barker runs the ring toss on the square (PIX-159).
	if map_id == "town" and festival and progression.prologue == Prologue.DONE and not bells:
		var barker: Dictionary = Npcs.festival_barker().duplicate()
		barker.merge({"x": int(Town.festival("barker")["x"]), "y": int(Town.festival("barker")["y"])})
		folk.append(barker)
	# Market day's keepers by their stalls, and Jory calling it unless the
	# festival has him (PIX-619).
	var market := MarketDay.open(progression, settlement, day)
	if map_id == "town" and market:
		folk.append_array(MarketDay.keepers(clampi(settlement.town_tier, 0, Town.MAX_TIER), settlement.projects))
		folk.append_array(MarketDay.guest_keepers(settlement, day))
		if not festival:
			folk.append(MarketDay.barker())
	# And those an answer brought to the square for the day (PIX-623:
	# Odile and Bram, once she's been told), away from home meanwhile.
	folk = Choices.seated(folk, map_id, progression, market)
	# The nameless ones, who keep the stalls, sit, talk and dance.
	if progression.prologue == Prologue.DONE and progression.bells == Bells.NONE:
		folk = Crowd.among(folk, map_id, settlement.town_tier, Town.raised(settlement) + Keepsakes.home(progression.story_seen) + Tales.ledger(progression.story_seen), market, festival,
			Almanac.season(day) if Almanac.out(progression, settlement) else "", Almanac.feast(progression, settlement, day) != "")
	# And those who come to this room of the town's for the evening.
	if map_id != "town" and Catalog.place_name(map_id) == Catalog.place_name("town"):
		folk.append_array(Evenings.guests(map_id, Npcs.on_map("town", settlement.town_tier, settlers, Town.done_projects(settlement)), progression, settlement, day))
	# Whoever leads the crown's company is out with it, and its recruits keep
	# the camps it freed.
	return Realm.at_home(folk, settlement) + Realm.keepers(map_id, settlement)


## The villager `npc` in by the map's door, or out by one `at` a cell of it, for
## the place they have here.
func walk_in(npc: Dictionary, at := Vector2i(-1, -1)) -> Npc:
	# Made there, not moved there: made at their place, they were seen before the throne
	# and then falling to the door (Tom: "as if from nowhere").
	var villager := stand_one(npc, at if at.x >= 0 else world.map.portals.keys()[0] + Vector2i.UP)
	villager.gather_at = villager.home
	return villager


## Those who come to be heard here (Court, Desk), each `prefix` and their own id: in
## by the door as their morning begins, to their places, and out by it again once
## they aren't in `due` any more.
func receive(due: Array, prefix: String) -> void:
	var coming := {}
	for who: Dictionary in due:
		coming[who["id"]] = who
	var door: Vector2i = world.map.portals.keys()[0] + Vector2i.UP
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		var id := String(villager.data["id"])
		if not id.begins_with(prefix) or villager.is_queued_for_deletion():
			continue
		if coming.has(id):
			villager.data = coming[id]
			villager.rest_face = coming[id]["face"]
			villager.home = Vector2i(int(coming[id]["x"]), int(coming[id]["y"]))
			villager.gather_at = villager.home
			coming.erase(id)
		elif villager.cell == door:
			villager.queue_free()
		else:
			villager.gather_at = door
			# Heard already: no "!" on the way out.
			villager.data.erase("waits")
	for who: Dictionary in coming.values():
		# Not onto the hero, on the mat.
		if world.player_cell != door:
			walk_in(who)


## The villager `npc` (folk_of) made and stood at home, or on the cell they come in `by`.
func stand_one(npc: Dictionary, by := Npc.NOWHERE) -> Npc:
	var villager: Npc = preload("res://scripts/npc.gd").new()
	villager.world = world
	villager.data = npc
	villager.keep_off = _keep_off
	# Home before they enter the world (PIX-253 step 10): a villager is
	# a body synced to physics, which takes its first place as it enters
	# the tree and holds it until physics runs - and the ending's tour
	# holds the world the moment the town is drawn, so everyone stood at
	# the map's corner through it (Morvax's bench empty).
	villager.comes_by = by
	villager.position = villager.place_of(by if by != Npc.NOWHERE else Vector2i(int(npc["x"]), int(npc["y"])))
	villager.add_to_group("decor")
	villager.add_to_group("npcs")
	world.actors.add_child(villager)
	# Here for the evening, and it isn't.
	if npc.get("guest", false) and not Evenings.hour(GameState.world.steps):
		_send_out(villager)
	return villager


## A guest gone until dark, unseen by the door they'll come in by: moved
## there as they come in, they were seen to slide to it.
func _send_out(guest: Npc) -> void:
	guest.set_away(true)
	guest.place_at(world.map.portals.keys()[0])


## Whether a villager's `linesWhen` condition holds for this hero (PIX-443).
static func beats() -> Callable:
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
## Where the map's folk who stand put stand (still), for those made next.
var _keep_off := {}


func come_in(coming: Callable) -> void:
	_come = coming
	_coming = 2
	_arriving.clear()
	var seen := get_tree().get_nodes_in_group(PAST).filter(func(figure: Npc) -> bool: return figure.visible).map(func(figure: Npc) -> String: return figure.data["id"])
	_past_the_gate()
	if seen.is_empty() or world.map.id != "town":
		return
	# Those seen past the gate are there as it is walked through.
	_coming = 0
	_arriving = folk_of(world.map)
	_keep_off = still(_arriving)
	for npc: Dictionary in _arriving.filter(func(npc: Dictionary) -> bool: return npc["id"] in seen):
		stand_one(npc)
		_arriving.erase(npc)
	keep_hours(true)


## The same, waited on until the last of them is there (the village walked into
## through its gate: what the coming does next may look for any of them).
func all_in(coming: Callable) -> void:
	come_in(coming)
	while _coming > 0 or not _arriving.is_empty():
		await get_tree().process_frame


func _process(delta: float) -> void:
	_marks_in -= delta
	if _marks_in <= 0.0:
		_marks_in = Npc.MARK_SECONDS
		few_marks()
	if _coming > 0:
		_coming -= 1
		if _coming > 0 or world.map == null:
			return
		_arriving = folk_of(world.map)
		_keep_off = still(_arriving)
	elif _arriving.is_empty():
		return
	var came: Array[Npc] = []
	for i in mini(COME_A_FRAME, _arriving.size()):
		came.append(stand_one(_arriving.pop_front()))
	keep_hours(true)
	for villager: Npc in came:
		_come.call(villager)


## Whether the villager `id` has got up from under their beam (Npc.lying):
## not while it lies on them, nor when they aren't on this map.
func risen(id: String) -> bool:
	for villager: Npc in get_tree().get_nodes_in_group("npcs") if is_inside_tree() else []:
		if villager.data["id"] == id:
			return not villager.lying()
	return false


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
		if not _moves_out(villager):
			villager.queue_free()
	spawn_for(world.map)


## A recruit who has just said yes goes home on foot for as long as anybody sees
## them, after a last look at the hero: Wren was gone as the thanks closed.
const LAST_LOOK := 0.5


func _moves_out(villager: Npc) -> bool:
	var settlers := GameState.settlement.settlers
	if villager.data.get("settled", true) or villager.data["id"] not in settlers or not world.camera_rig.in_view(villager.position, world.TILE):
		return false
	var door := Bearing.before_way_out(world.map, String(Npcs.by_id(villager.data["id"], settlers)["mapId"]))
	if door == Bearing.NOWHERE:
		return false
	villager.remove_from_group("npcs")
	villager.unmarked = true
	villager.home = door
	villager.head_back(LAST_LOOK)
	return true


## How far E reaches somebody: a cell and three quarters, where two figures
## stand arm to arm, or anywhere in a cell that touches theirs (corner to
## corner, the two figures overlapping, E did nothing).
const REACH := 28.0


## The villager beside the hero (Npcs.beside), with who: the one standing
## there; or {}. One the hero isn't facing leaves E to the dragon they have
## turned to, to get on it.
func beside() -> Dictionary:
	# Both hands at somebody's work (a tray of the inn's): E is that work's alone.
	if world.player.carrying != null and world.player.carrying.has_meta(&"holds_e"):
		return {}
	var occupied := {}
	var standing := {}
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		# Nobody in the ruler's afternoon has eyes for anything else while it goes on.
		# Nor is one who can't be seen (Ola, under water) there to be spoken to.
		if not villager.away and villager.visible and not (villager.unmarked and villager.data.get("afternoon", false)):
			# One lying under a beam, by the hand they hold out as well.
			var hand := [villager.cell + Vector2i.LEFT] if villager.lying() else []
			for cell: Vector2i in [villager.cell] + Crowd.reached_on(villager.data) + hand:
				var off := (cell - world.player_cell).abs()
				if maxi(off.x, off.y) > 1 and MapView.center(cell).distance_to(world.player.position) > REACH:
					continue
				occupied[cell] = villager.data
				standing[cell] = villager
	var found := Npcs.beside(occupied, world.player_cell, Vector2i(world.player.facing))
	if found.is_empty():
		return _over_desk()
	if not found.is_empty():
		if Vector2(found["side"]).dot(world.player.facing) <= 0.0 and world.pet != null and Ride.carries(world.pet) and world.pet.in_reach() and world.pet.ahead():
			return {}
		found["who"] = standing[found["cell"]]
	return found


## The one behind the desk the hero faces, a piece of a room one or two cells
## deep (Brin at his ledger said nothing from where a visitor stands), or a step
## along it (Odo, at his counter's other end), as Npcs.beside has it; or {}.
func _over_desk() -> Dictionary:
	var facing := Vector2i(world.player.facing)
	var along := Vector2i(facing.y, facing.x)
	var at := world.player_cell + facing
	for _deep in 2:
		if at not in world.view.room.get("blocked", []) and world.map.tile_at(at) != "counter":
			return {}
		at += facing
		for cell: Vector2i in [at, at - along, at + along]:
			for villager: Npc in get_tree().get_nodes_in_group("npcs"):
				if not villager.away and villager.cell == cell:
					return {"npc": villager.data, "cell": cell, "side": facing, "who": villager}
	return {}


## The village's hours (PIX-149): lamps and windows lit at night, and the
## folk who wander - villagers, builders, children, the cat and the dog - go
## home after dark and come back in the morning, never vanishing in view.
## On arriving, everyone is simply where the hour puts them.
func keep_hours(arriving := false) -> void:
	var map: MapData = world.map
	var minute := DayNight.minute_of(GameState.world.steps)
	var fete := feasting(map.id)
	var night := bedtime(map.id)
	world.view.set_night(Weather.lamps_lit(world.map, GameState.world.steps))
	for figure: Npc in get_tree().get_nodes_in_group(PAST):
		var out := out_in_town(figure.data) != Npc.NOWHERE
		if figure.visible != out and not world.camera_rig.in_view(figure.position, world.TILE):
			figure.visible = out
	# In somebody's home they are who was in as the hero came (Homes.folk).
	if Homes.has(map.id):
		GameState.world.evenings.clear()
		return
	var rig: CameraRig = world.camera_rig
	var tile: float = world.TILE
	# At dusk, and all day on a festival, the town's folk walk to the square
	# (PIX-159); each takes the next spot of its own, a cell clear of those
	# who stand put there (PIX-627: one stood between Morvax and the barker).
	var gathering: bool = map.id == "town" and not night and GameState.progression.prologue == Prologue.DONE \
		and (DayNight.is_dusk(GameState.world.steps) or fete)
	var waited := _waited_on() if night else ([] as Array[String])
	var folk: Array[Npc] = []
	var standing := {}
	var taken := {}
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		if villager.is_queued_for_deletion():
			continue
		folk.append(villager)
		villager.fete = fete or (FourGifts.is_guest(villager.data) and FourGifts.on(GameState)) or BanquetHall.is_guest(villager.data)
		# The crowd by the hour, never coming nor going in sight, nor onto the
		# hero (a save made where one of them sits); the festival's own with it.
		if villager.data.has("hours"):
			var there: bool = Crowd.about(villager.data, minute) and (fete or villager.data.get("days", []) != ["fete"]) and not (arriving and villager.home == world.player_cell)
			if villager.away == there and (arriving or not rig.in_view(MapView.center(villager.home), tile)):
				villager.set_away(not there)
		if not villager.data.get("wander", false) or String(villager.data["id"]).begins_with("worker_"):
			if not villager.away:
				standing[villager.cell] = true
				for cell in Crowd.holds(villager.data):
					standing[cell] = true
		elif villager.gather_at != villager.NOWHERE:
			taken[villager.gather_at] = true
	var let_in := false
	# Nor within a cell of the hero, as they come (Pip was stood on Chloe).
	var spots := Town.gathering_spots(map, standing.merged({world.player_cell: true})) if gathering else ([] as Array[Vector2i])
	for villager: Npc in folk:
		var id := String(villager.data["id"])
		if villager.data.get("guest", false):
			var seen := not arriving and rig.in_view(MapView.center(villager.home), tile)
			var out := Evenings.hour(GameState.world.steps)
			if not out and not villager.away and not seen:
				_send_out(villager)
			elif out and villager.away and not seen:
				villager.set_away(false)
			elif out and villager.away and not let_in:
				# The hero is in the room as it falls dark: in by its door,
				# one at a time.
				let_in = true
				villager.set_away(false, villager.cell)
				villager.gather_at = villager.home
			continue
		if not _has_home(villager.data, map.id) and not id.begins_with("worker_"):
			continue
		# Somewhere else for a tale (`hours` of nothing), not back with the hour: Nell was
		# also by the river while she trailed behind whoever had found her.
		if villager.data.get("hours", []) == [0, 0]:
			continue
		var home_seen := rig.in_view(MapView.center(villager.home), tile)
		var lesson := School.lesson(id, GameState.settlement, minute).merged(Hessa.visit(id, GameState)) if map.id == "town" and not night and not gathering else {}
		var evening: Vector2i = lesson.get("cell", Evenings.cell_on(map.id, villager.data, GameState.progression, GameState.settlement, GameState.world.steps))
		var gone := night and evening == Npc.NOWHERE \
			and (id not in waited or Evenings.out(villager.data, GameState.progression, GameState.settlement, GameState.world.steps))
		if villager.away != gone and (arriving or (not rig.in_view(villager.position, tile) and (gone or not home_seen))):
			villager.set_away(gone)
		if villager.away or id.begins_with("worker_") or not villager.data.get("wander", false):
			continue
		if evening != Npc.NOWHERE:
			villager.gather_at = evening
			villager.rest_face = String(lesson.get("face", villager.data.get("evening", {}).get("face", "down")))
			if villager.cell != evening and (arriving or (not rig.in_view(villager.position, tile) and not rig.in_view(MapView.center(evening), tile))):
				villager.place_at(evening)
			continue
		var free := spots.filter(func(spot: Vector2i) -> bool: return not taken.has(spot))
		# (Not those from over the river, `gathers`: the square is full without them.)
		if gathering and villager.data.get("gathers", true) and villager.gather_at == villager.NOWHERE and not free.is_empty():
			var spot: Vector2i = free[0]
			taken[spot] = true
			villager.gather_at = spot
			villager.rest_face = Town.gathering_face(spot)
			if arriving or (not rig.in_view(villager.position, tile) and not rig.in_view(MapView.center(spot), tile)):
				villager.place_at(spot)
		elif not gathering and villager.gather_at != villager.NOWHERE and not rig.in_view(villager.position, tile) and not home_seen:
			# The gathering's over by day (a night skipped at the inn): home.
			villager.set_away(false)
	Crowd.sheet(get_tree(), folk.filter(func(villager: Npc) -> bool: return villager.data.has("keeps") and not villager.away).map(func(villager: Npc) -> String: return villager.data["keeps"]),
		map.id != "town" and Crowd.about(Crowd.UNKEPT, minute), func(at: Vector2) -> bool: return not arriving and rig.in_view(at, tile))
	# Who of them is at their evening now (WorldState.evenings).
	GameState.world.evenings.clear()
	for villager: Npc in folk:
		if not villager.away and not villager.data.get("evening", {}).is_empty():
			GameState.world.evenings[villager.data["id"]] = villager.data.get("guest", false) \
				or villager.cell == Evenings.cell_on(map.id, villager.data, GameState.progression, GameState.settlement, GameState.world.steps)


## The open ground of the map `_ground_of`, which its folk walk over.
var _ground: AStarGrid2D
var _ground_of: MapData


## The next cell of the way from `from` to `to`; `from` when there is none.
func next_cell(from: Vector2i, to: Vector2i) -> Vector2i:
	var cells := way(from, to)
	return cells[1] if cells.size() > 1 else from


## The shortest way from `from` to `to` over open ground, both of them in it,
## round the houses, what is set out and, where there is room to, the hero a
## cell off (their bodies are wider than one); [] when there is none.
func way(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	if _ground_of != world.map:
		_ground_of = world.map
		_ground = Packs.route_grid(world.map, Rect2i(Vector2i.ZERO, world.map.size))
		_ground.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	var hero := Rect2i(world.player_cell, Vector2i.ONE).grow(1)
	_ground.fill_weight_scale_region(hero, 9.0)
	var cells := Packs.route(_ground, from, to)
	_ground.fill_weight_scale_region(hero, 1.0)
	return cells


## At most so many talk marks in sight at once (PIX-627: five "!" over the
## festival's square read as noise, and the one that mattered was lost in
## them): the main story's first, then a quest to hand in, one to take, one
## under way; between two alike, the one showing already, then the nearer.
## The rest wait out of sight or for one of these to be taken.
const MARKS_AT_ONCE := 3
var _marks_in := 0.0


func few_marks() -> void:
	var seen: Array[Npc] = []
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		if not villager.away and villager.mark_rank >= 0 and world.camera_rig.in_view(villager.position, world.TILE):
			seen.append(villager)
		else:
			villager.may_mark = false
	var hero := world.player.position if world.player != null else Vector2.ZERO
	seen.sort_custom(func(a: Npc, b: Npc) -> bool:
		if a.mark_rank != b.mark_rank:
			return a.mark_rank < b.mark_rank
		if a.may_mark != b.may_mark:
			return a.may_mark
		return a.position.distance_squared_to(hero) < b.position.distance_squared_to(hero))
	for i in seen.size():
		seen[i].may_mark = i < MARKS_AT_ONCE

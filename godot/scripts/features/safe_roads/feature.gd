extends Feature
## areas: field travel town +overworld* +saltmere* +blackiron* +mirefen* +deepwood* +greyhold* +frostgate*
## The roads lived on since the crown made them safe (RoadFolk): each second,
## who is due on the hero's map sets out where nobody sees them appear, and
## walks (RoadParty).

## How long a road is empty after one party has gone by, and before anybody is
## on a map's, in seconds.
const GAP_S := 40
const FIRST_S := 2
## How many of a way's points are tried for one out of sight.
const TRIES := 9
## How far down the road the harness sets down the party it asks for.
const ASKED_OFF := 72.0

var _map: MapData
var _patrols := {}
var _by: RoadParty
## Seconds on this map, and the one from which the next may come by.
var _here := 0
var _next := FIRST_S
## How many have come by today, on this map.
var _came := 0
## Asked for by the harness, and set down beside the hero.
var _asked := ""


func flags_after() -> String:
	return "--joined"


func before_first_map(flags: HarnessFlags) -> void:
	_asked = flags.value("--road") if flags.has("--road") else ""


func every_second(world: World) -> void:
	if world.map != _map:
		_map = world.map
		_patrols.clear()
		_by = null
		_came = 0
		_here = 0
		_next = FIRST_S
	var settlement := GameState.settlement
	var out := RoadFolk.abroad(GameState.world.steps) and GameState.progression.prologue == Prologue.DONE and GameState.progression.bells == Bells.NONE
	for party: Variant in _patrols.values() + [_by]:
		if is_instance_valid(party):
			(party as RoadParty).caught_out = not out
	if not out:
		return
	_here += 1
	if _here < FIRST_S:
		return
	for entry: Dictionary in RoadFolk.patrols(_map.id, settlement):
		if not is_instance_valid(_patrols.get(entry["id"])):
			_patrols[entry["id"]] = _set_out(world, entry, true)
	if is_instance_valid(_by):
		_next = _here + GAP_S
	if _here < _next:
		return
	var day := Gathering.day_of(GameState.world.steps)
	var party := RoadFolk.comes_by(_map.id, settlement, day, _came, DayNight.minute_of(GameState.world.steps), MarketDay.open(GameState.progression, settlement, day), _asked)
	if party.is_empty():
		return
	# The first is on its way already when the hero comes; the next set out.
	_by = _set_out(world, party, _came == 0)
	if _by != null:
		_came += 1


## `entry`'s party on its way: `under_way` somewhere along it out of sight, and
## not yet with no such place; else at its beginning.
func _set_out(world: World, entry: Dictionary, under_way: bool) -> RoadParty:
	var from := 0.0
	if entry["id"] == _asked:
		var asked := RoadFolk.laid(entry["way"])
		from = maxf(0.0, RoadFolk.nearest(asked, world.player.position) - ASKED_OFF / RoadFolk.length(asked))
		_asked = ""
	elif under_way:
		var way := RoadFolk.laid(entry["way"])
		var long := RoadFolk.length(way)
		var start := posmod(hash([entry["id"], Gathering.day_of(GameState.world.steps)]), TRIES)
		var hidden := range(TRIES).map(func(i: int) -> float: return ((start + i) % TRIES + 0.5) / TRIES).filter(func(share: float) -> bool: return not world.camera_rig.in_view(RoadFolk.at(way, share * long), 64.0))
		if hidden.is_empty():
			return null
		from = hidden[0]
	var party := RoadParty.new(world, entry, from)
	world.actors.add_child(party)
	return party


# --- The report's fields, by name ---------------------------------------------

## Who is on this map's roads, where, and what they are at or saying.
func field_road(report: HarnessReport) -> String:
	if report.world.map != _map:
		return ""
	var said: PackedStringArray = []
	for party: Variant in _patrols.values() + [_by]:
		if is_instance_valid(party):
			said.append((party as RoadParty).told())
	return " ".join(said)

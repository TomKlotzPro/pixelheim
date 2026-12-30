class_name RoadFolk
extends RefCounted
## areas: field travel town story +overworld* +saltmere* +blackiron* +mirefen* +deepwood* +greyhold* +frostgate*
## Who is on the roads since the crown made them safe (Realm), roads.json's: by
## day two recruits walk up and down near each camp it freed (`patrols`), and
## between Pixelheim and the places that joined somebody comes by now and then
## (`travellers`): theirs with what they sell, or a pedlar or a family on
## either's road. Worked out from the day and the realm alone: nothing is
## saved. features/safe_roads walks them.

const DATA := "res://assets/data/roads.json"
## Mixed into every day's roll.
const SEED := 520

static var _doc := {}


static func data() -> Dictionary:
	if _doc.is_empty():
		_doc = Text.localize(SaveCodec.parse_json(FileAccess.get_file_as_string(DATA)))
	return _doc


## Whether anybody is on a road at this hour, under this sky: nobody at night
## nor in a thunderstorm.
static func abroad(steps: float) -> bool:
	var hours: Array = data()["hours"]
	var minute := DayNight.minute_of(steps)
	return minute >= int(hours[0]) * 60 and minute < int(hours[1]) * 60 and Weather.storm_at(steps) <= 0.0


## The patrols of `map_id`: one by each camp of it the crown keeps.
static func patrols(map_id: String, settlement: SettlementState) -> Array:
	return data()["patrols"].filter(func(entry: Dictionary) -> bool: return entry["mapId"] == map_id and Realm.is_free(entry["id"], settlement))


## Who may come by on `map_id`'s roads: a party for each place that joined with
## a road there, and once one has, whoever goes `anywhere`; but on a `market`
## day nobody who keeps a stall there (MarketDay).
static func travellers(map_id: String, settlement: SettlementState, market: bool) -> Array:
	var ways := roads(map_id, settlement)
	return [] if ways.is_empty() else data()["travellers"].filter(func(entry: Dictionary) -> bool: return (entry.get("anywhere", false) or ways.has(entry["id"])) and not (market and entry.get("stall", false)))


## The road to each place that joined, on `map_id`: place -> its corners, from
## the place to Pixelheim.
static func roads(map_id: String, settlement: SettlementState) -> Dictionary:
	var out := {}
	for place: String in data()["roads"].get(map_id, {}):
		if Realm.has_joined(place, settlement):
			out[place] = data()["roads"][map_id][place]
	return out


## The `n`th party to come by on day `day` of `map_id`, {} for none: theirs,
## its `way` the corners it walks, to Pixelheim in the morning and home from
## noon, each once before any again; or the one `asked` for first.
static func comes_by(map_id: String, settlement: SettlementState, day: int, n: int, minute: int, market: bool, asked := "") -> Dictionary:
	var all := travellers(map_id, settlement, market).filter(func(entry: Dictionary) -> bool: return asked == "" or entry["id"] == asked)
	if all.is_empty():
		return {}
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([SEED, day, map_id])
	# The day's own order, dealt round and round.
	for i in range(all.size() - 1, 0, -1):
		var j := dice.randi_range(0, i)
		var kept: Dictionary = all[i]
		all[i] = all[j]
		all[j] = kept
	var party: Dictionary = all[n % all.size()]
	var ways := roads(map_id, settlement)
	var from: String = party["id"] if ways.has(party["id"]) else ways.keys()[(day + n) % ways.size()]
	var way: Array = ways[from].duplicate()
	if minute >= 12 * 60:
		way.reverse()
	return party.merged({"way": way})


## A way's corners in pixels, each a cell's middle ([48, 32.5]: between two).
static func laid(way: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for corner: Array in way:
		out.append((Vector2(float(corner[0]), float(corner[1])) + Vector2(0.5, 0.5)) * MapView.TILE)
	return out


static func length(way: PackedVector2Array) -> float:
	var out := 0.0
	for i in range(1, way.size()):
		out += way[i - 1].distance_to(way[i])
	return out


## Where somebody `gone` pixels along `way` is, its two ends included.
static func at(way: PackedVector2Array, gone: float) -> Vector2:
	var left := maxf(gone, 0.0)
	for i in range(1, way.size()):
		var leg := way[i - 1].distance_to(way[i])
		if left <= leg:
			return way[i - 1].lerp(way[i], left / leg)
		left -= leg
	return way[-1]


## How far along `way`, 0 to 1, it passes nearest `to`.
static func nearest(way: PackedVector2Array, to: Vector2) -> float:
	var best := 0.0
	var off := INF
	var gone := 0.0
	for i in range(1, way.size()):
		var on := Geometry2D.get_closest_point_to_segment(to, way[i - 1], way[i])
		if on.distance_to(to) < off:
			off = on.distance_to(to)
			best = gone + way[i - 1].distance_to(on)
		gone += way[i - 1].distance_to(way[i])
	return best / gone

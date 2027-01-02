class_name NightGuard
## areas: story town
## The rules of the Night Guard's trials (the tale "den"; features/tale_den/ plays
## them): the lava course and where a hop lands, the ten places four children
## hide in, when the goose looks round, who of the children is where at each beat,
## and what is drawn in charcoal on the den's wall. Pure.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const ID := "den"
const ROOM := "town_den"
const PIP := "kid_pip"
const NELL := "kid_nell"

## The course, west from the well down the two lanes of the south street: @ where
## it starts, o a pale stone, O one that sinks, r one that bites, G home, the rest
## lava.
const LANES: Array[String] = ["@o.oo...orooO..O.G", "...o.ooro.r.O.OO.."]
const FROM := Vector2i(31, 33)
## How far a hop reaches, and how long a stone that sinks holds.
const REACH := 2
const HOLDS_S := 1.3
## The column each rule is cried at.
const RULE_TWO := 5
const RULE_THREE := 11


## What is on `cell` of the map: one of LANES' letters, "." off the course.
static func stone(cell: Vector2i) -> String:
	var lane := cell.y - FROM.y
	var along := FROM.x - cell.x
	return LANES[lane][along] if lane >= 0 and lane < LANES.size() and along >= 0 and along < LANES[lane].length() else "."


## Where a hop from `cell` the way `to` comes down: on the nearest safe stone within
## REACH, else on the nearest that bites, else in the lava one cell off. `sunk`: the
## stones gone under.
static func hop(cell: Vector2i, to: Vector2i, sunk := {}) -> Vector2i:
	for wanted: String in ["@oOG", "r"]:
		for far in range(1, REACH + 1):
			var at := cell + to * far
			if stone(at) in wanted and stone(at) != "." and not sunk.has(at):
				return at
	return cell + to


static func safe(cell: Vector2i, sunk := {}) -> bool:
	return stone(cell) in ["@", "o", "O", "G"] and not sunk.has(cell)


## The hop one means by the keys `way`, of which `kept` were down already at the last
## one: as pressed if a stone is there, else the one of the two keys that lands, the
## new one first. What is only held down carries nobody into the lava: ZERO.
static func meant(cell: Vector2i, way: Vector2i, kept: Vector2i, sunk := {}) -> Vector2i:
	var fresh := way - kept
	for one: Vector2i in [way, fresh, Vector2i(way.x, 0), Vector2i(0, way.y)]:
		if one != Vector2i.ZERO and safe(hop(cell, one, sunk), sunk):
			return one
	return fresh


## The next hop of the shortest way home from `cell`; ZERO if none is left.
static func way_home(cell: Vector2i, sunk := {}) -> Vector2i:
	var first := {cell: Vector2i.ZERO}
	var todo: Array[Vector2i] = [cell]
	while not todo.is_empty():
		var at: Vector2i = todo.pop_front()
		if stone(at) == "G":
			return first[at]
		for way: Vector2i in [Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP, Vector2i.RIGHT]:
			var to := hop(at, way, sunk)
			if safe(to, sunk) and not first.has(to):
				first[to] = way if at == cell else first[at]
				todo.append(to)
	return Vector2i.ZERO


# --- Hide and seek ------------------------------------------------------------------

## The places: the cell of what one hides behind, and how far off its middle, in
## pixels, who does stands: enough for a boot or a tuft to show. All of them are
## there from the Village on.
const PLACES := {
	"well": [Vector2i(33, 31), Vector2(12, -9)],
	"lamp": [Vector2i(31, 30), Vector2(0, -3)],
	"hall_lamp": [Vector2i(34, 18), Vector2(0, -3)],
	"chest": [Vector2i(26, 30), Vector2(-5, -8)],
	"notices": [Vector2i(36, 21), Vector2(4, -8)],
	"wanted": [Vector2i(47, 22), Vector2(-4, -8)],
	"cask": [Vector2i(20, 25), Vector2(5, -8)],
	"bench": [Vector2i(31, 26), Vector2(-4, -8)],
	"bed": [Vector2i(60, 31), Vector2(6, -8)],
	"far_lamp": [Vector2i(49, 30), Vector2(0, -3)],
}
## Who hides, as they are drawn, and what gives each away: a boot or a tuft in
## plain sight, a head that comes up to look, a giggle as one passes, the goose.
const HIDERS: Array[Dictionary] = [
	{"id": PIP, "look": "child", "tell": "plain"}, {"id": NELL, "look": "child_alt", "tell": "goose"},
	{"id": "crowd_kid", "look": "crowd_kid", "tell": "peeks"}, {"id": "pit_lad", "look": "pit_lad", "tell": "giggles"},
]


## Who is behind what this time, {place: index in HIDERS}. Pip is behind the lamppost
## the first time: he always is.
static func hidden(first: bool, dice: RandomNumberGenerator) -> Dictionary:
	var free := PLACES.keys()
	var out := {}
	if first:
		out["lamp"] = 0
		free.erase("lamp")
	for who in range(1 if first else 0, HIDERS.size()):
		var at := dice.randi() % free.size()
		out[free[at]] = who
		free.remove_at(at)
	return out


static func place_at(cell: Vector2i) -> String:
	for place: String in PLACES:
		if PLACES[place][0] == cell:
			return place
	return ""


## A time as one says it: 1:07.
static func said_time(seconds: int) -> String:
	return "%d:%02d" % [seconds / 60, seconds % 60]


# --- The goose ----------------------------------------------------------------------

const NEST := Vector2i(61, 32)
## How long she looks away (between), stretches her neck first, and stares.
const AWAY_S := Vector2(0.9, 1.7)
const STIRS_S := 0.5
const STARES_S := 1.5
## A foot may come down after her head is round.
const GRACE_S := 0.18
## From here in she minds who walks, and that near one has the feather.
const MINDS := 11.0 * 16
const AT_HAND := 24.0


## Whether she sees one: her eyes on them so long, `moving`, within her green.
static func seen(stared: float, moving: bool, far: float) -> bool:
	return moving and stared > GRACE_S and far < MINDS


# --- Who is where -------------------------------------------------------------------

## The two of them at each beat, {id: [map, cell, face]}; {} where they are about
## their own lives, and no cell for one out of sight.
const STANDS := {
	"ask": {PIP: ["town", Vector2i(31, 30), "down"]},
	"stones": {PIP: ["town", Vector2i(11, 33), "right"], NELL: ["town", Vector2i(30, 35), "up"]},
	"count": {PIP: ["town", Vector2i(11, 33), "right"], NELL: ["town", Vector2i(15, 35), "up"]},
	"seek": {PIP: [], NELL: []},
	"feather": {PIP: ["town", Vector2i(51, 32), "right"], NELL: ["town", Vector2i(51, 31), "right"]},
	"swear": {PIP: [ROOM, Vector2i(5, 5), "right"], NELL: [ROOM, Vector2i(7, 5), "left"]},
	"watch": {PIP: [ROOM, Vector2i(5, 5), "right"], NELL: [ROOM, Vector2i(7, 5), "left"]},
}


## The beat as far as the children go: offered and its hours come, it is "ask".
static func stands(state: GameStateScript) -> Dictionary:
	if state.progression.prologue != Prologue.DONE or state.progression.bells != Bells.NONE:
		return {}
	var beat: String = Tales.beat(ID, state).get("id", "")
	if beat == "" and Tales.word(PIP, state).get("tale", "") == ID and not Tales.told(ID, state):
		beat = "ask"
	return STANDS.get(beat, {})


## `folk` of map `map_id` with the two where the tale has them, whatever the hour.
## One the town hasn't got today (at a banquet, by the road) is waited for.
static func placed(folk: Array, map_id: String, state: GameStateScript) -> Array:
	var where := stands(state)
	if where.is_empty() or map_id not in ["town", ROOM]:
		return folk
	var out := folk.filter(func(who: Dictionary) -> bool: return not where.has(who["id"]))
	for id: String in where:
		if not where[id].is_empty() and where[id][0] == map_id and (map_id == ROOM or folk.any(func(who: Dictionary) -> bool: return who["id"] == id)):
			out.append(there(Npcs.by_id(id, []), where[id]))
	return out


## `npc` stood at `spot` (STANDS') all day.
static func there(npc: Dictionary, spot: Array) -> Dictionary:
	var out := npc.merged({"mapId": spot[0], "x": spot[1].x, "y": spot[1].y, "face": spot[2], "wander": false, "hours": [0, 24]}, true)
	out.erase("evening")
	return out


# --- The wall -----------------------------------------------------------------------

## What is drawn there, in the order it is: each with what must have been done.
const DRAWN := {
	"oath": "", "sea": "tidecaller", "forge": "seam_warden", "keep": "hollow_captain", "frost": "rimefang",
	"dragon": "chosen", "crown": "crowned",
}


static func drawn(state: GameStateScript) -> Array[String]:
	var out: Array[String] = []
	for what: String in DRAWN:
		var done: String = DRAWN[what]
		if done == "" or done in state.progression.hunted or state.has_seen(done) or done == "chosen" and Homecoming.chosen(state.progression) != "":
			out.append(what)
	return out

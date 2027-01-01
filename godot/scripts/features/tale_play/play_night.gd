class_name PlayNight
extends RefCounted
## areas: town rooms story
## The evenings Master Auberon's play is given (the tale `play`): which they are,
## who is in it, who comes and where each of them sits, and what the bill says.
## The first is the one the hero cast it for; once the tale is told, one evening
## in three. What is played is play_evening.json's, by PlayScene.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const TALE := "play"
const ROOM := "town_playhouse"
const FROM := 19 * 60
const TILL := 22 * 60 + 30
const EVERY := 3
## The parts, and who has one when nobody was asked (a run's `:told`).
const PARTS := {"courier": "kid_pip", "maren": "shrine_keeper", "dragon": "villager_bram"}
## Whoever it is under the answer a beat keeps (tale_play.json).
const ANSWERS := {"pip": "kid_pip", "odo": "shopkeeper", "hessa": "shrine_keeper", "bram": "villager_bram", "sela": "innkeeper"}
## What an id of the evening's begins with, their own behind it.
const HOUSE := "house_"
## The benches' places, the best first: the foot of each (the room's pixels), how
## much higher than a chair's, and the free cell they are spoken to on.
const SEATS := [
	[165, 144, 3, 10, 7], [235, 144, 3, 14, 7], [144, 144, 4, 9, 7], [256, 144, 4, 16, 7], [123, 144, 5, 7, 7], [277, 144, 5, 17, 7],
	[166, 176, 3, 10, 9], [234, 176, 3, 14, 9], [146, 176, 4, 9, 9], [254, 176, 4, 15, 9], [126, 176, 6, 7, 9], [274, 176, 6, 17, 9], [106, 176, 8, 6, 9], [294, 176, 8, 18, 9],
]


static func words() -> Dictionary:
	return Text.doc("play_evening")


## Whether the play is given on the day it is now: nobody gives one against a
## banquet, a feast or a festival, nor on the story's nights.
static func today(state: GameStateScript) -> bool:
	if state.progression.prologue != Prologue.DONE or state.progression.bells != Bells.NONE or not _free(state):
		return false
	if Tales.beat(TALE, state).get("id", "") == "evening":
		return true
	return Tales.told(TALE, state) and posmod(Banquet.today(state) - int(Tales.kept(TALE, "first", state, 0)), EVERY) == 0


static func _free(state: GameStateScript) -> bool:
	var day := Banquet.today(state)
	return int(Banquet.coming(state).get("day", -1)) != day and int(Banquet.last(state).get("day", -1)) != day \
		and not state.holdings.festival_on() and Banquet.free_from(day, state) == day


## Whether the doors are open and the house is in.
static func on(state: GameStateScript) -> bool:
	var minute := DayNight.minute_of(state.world.steps)
	return minute >= FROM and minute < TILL and today(state)


## Whether it is still to be played tonight.
static func waits(state: GameStateScript) -> bool:
	return on(state) and not _seen(state)


static func _seen(state: GameStateScript) -> bool:
	return int(Tales.kept(TALE, "seen", state, -1)) == Banquet.today(state)


## How often it was given.
static func given(state: GameStateScript) -> int:
	return int(Tales.kept(TALE, "given", state, 1 if Tales.told(TALE, state) else 0))


## Who plays what: part -> their id.
static func cast(state: GameStateScript) -> Dictionary:
	var out := {}
	for part: String in PARTS:
		var said := Tales.answer(TALE, part, state)
		out[part] = PARTS[part] if said == "" else ANSWERS.get(said, said)
	return out


## Who sits in the house, the nearest first: those who live here and aren't in it.
static func house(state: GameStateScript) -> Array:
	var playing := cast(state).values()
	var out: Array = words()["house"].keys().filter(func(id: String) -> bool: return id != "auberon" and id not in playing and Banquet.lives_here(id, state))
	return Realm.at_home(out.map(func(id: String) -> Dictionary: return {"id": id}), state.settlement).map(func(who: Dictionary) -> String: return who["id"]).slice(0, SEATS.size())


## `folk` of `map_id` on the evening: the house in its seats and Auberon before his
## curtain, and none of them nor of the cast anywhere else, but at a counter.
static func placed(folk: Array, map_id: String, state: GameStateScript) -> Array:
	if not (map_id == "town" or map_id.begins_with("town_")) or not on(state):
		return folk
	var sitting := house(state)
	if map_id != ROOM:
		var keeper: String = Npcs.keeper_of(map_id).get("id", "")
		var gone := goes(state)
		return folk.filter(func(who: Dictionary) -> bool: return who["id"] == keeper or who["id"] not in gone)
	var out := folk.filter(func(who: Dictionary) -> bool: return who["id"] in ["home_play_prompter", "home_play_drizzle"])
	for i in sitting.size():
		var seat: Array = SEATS[i]
		out.append(_one(sitting[i], state).merged({"x": seat[3], "y": seat[4], "seat": [seat[0], seat[1]], "rise": seat[2], "face": "up", "pose": "sit"}))
	out.append(_one("auberon", state).merged({"x": 11, "y": 5, "face": "down"}))
	return out


## Everybody who is in the playhouse on such an evening, by their id.
static func goes(state: GameStateScript) -> Array:
	return house(state) + cast(state).values() + ["auberon", "tilly"]


static func _one(id: String, state: GameStateScript) -> Dictionary:
	var known := Npcs.by_id(id, state.settlement.settlers, Town.done_projects(state.settlement))
	seats(known["sprite"])
	return {"id": HOUSE + id, "who": id, "mapId": ROOM, "wander": false, "name": known["name"], "sprite": known["sprite"], "line": words()["house"][id]}


## How many rows of a person's cell one sees of them from behind, on a bench.
const SEEN := 33

## Gives `look`'s frames a back, and two sides, sitting on a bench: as they stand,
## less the legs, which are before them.
static func seats(look: String) -> void:
	var frames := Figures.frames(Figures.villager(Faces.drawn_as(look)))
	for way: String in ["up", "left", "right"]:
		var anim := "sit_" + way
		if frames.has_animation(anim):
			continue
		frames.add_animation(anim)
		frames.set_animation_speed(anim, 1.0)
		var stands := frames.get_frame_texture(Figures.pick(frames, "idle", way), 0) as AtlasTexture
		var half := AtlasTexture.new()
		half.atlas = stands.atlas
		half.region = Rect2(stands.region.position, Vector2(stands.region.size.x, SEEN))
		half.margin = Rect2(0, 0, 0, stands.region.size.y - SEEN)
		frames.add_frame(anim, half)


## It has been played to its end: the tale is told the first time, and each time
## the hero has their share. What is said of it.
static func played(line: String, state: GameStateScript) -> int:
	var times := given(state) + 1
	if times == 1:
		Tales.keep(TALE, "first", Banquet.today(state), state)
	Tales.keep(TALE, "seen", Banquet.today(state), state)
	Tales.keep(TALE, "given", times, state)
	if line != "":
		Tales.keep(TALE, "line", line, state)
	if not Tales.told(TALE, state):
		Tales.go_on(TALE, state)
		state.save_now()
		return 0
	state.pack.gold += SHARE
	state.pack_changed()
	state.save_now()
	return SHARE


const SHARE := 25


## What the bill on the front says: the goose, the cast, and how act four went.
static func bill(state: GameStateScript) -> String:
	var playing: Array = cast(state).values().map(func(id: String) -> String: return Npcs.by_id(id, [])["name"])
	var out: String = words()["bill"] % playing
	var line: String = Tales.kept(TALE, "line", state, "")
	for option: Dictionary in words()["prompts"]["auberon"]["lines"]:
		if option["id"] == line:
			out += "\n" + words()["quote"] % option["said"]
	return out + ("\n" + words()["tonight"] if today(state) and not _seen(state) and DayNight.minute_of(state.world.steps) < TILL else "")

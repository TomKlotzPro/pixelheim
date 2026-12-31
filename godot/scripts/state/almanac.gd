class_name Almanac
## areas: town gathering +new-day*
## The year as people live it (almanac.json; its dates are Seasons'): the date
## said, what a villager has to say of the season, what grows more in it and
## what grows less, its first morning and its feast. A harness run on the plain
## season it is held to has none of it, so a flow written before the seasons
## is the run it was.

const GameStateScript := preload("res://scripts/state/game_state.gd")
## The day of each season its feast is held on.
const FEAST_DAY := 4
## What the story's ledger keeps of a season's feast the hero had a bite at.
const EATEN := "feast:%s"


static func data() -> Dictionary:
	return Text.doc("almanac")


## Whether the year goes by: always in the game, asked for in a harness run.
static func runs() -> bool:
	return Seasons.held != Seasons.PLAIN


## The season of `day`, whatever the map: what grows, the date, the talk.
static func season(day: int) -> String:
	return Seasons.held if Seasons.held != "" else Seasons.of(day)


## Which day of its season `day` is, from 1.
static func day_in(day: int) -> int:
	return (maxi(day, 1) - 1) % Seasons.DAYS + 1


## How many seasons had begun before the one `day` is in.
static func turns(day: int) -> int:
	return (maxi(day, 1) - 1) / Seasons.DAYS


## "Autumn, day 3".
static func date(day: int) -> String:
	return Text.t("%s, day %d") % [data()["seasons"][season(day)]["name"], day_in(day)]


## Whether the village lives by the seasons: it has roofs again, and it is none
## of the story's nights.
static func out(progression: ProgressionState, settlement: SettlementState) -> bool:
	return runs() and settlement.town_tier > 0 and progression.prologue == Prologue.DONE and progression.bells == Bells.NONE


## The season whose feast is held on Pixelheim's square on `day`, "" on any
## other: it makes way for the story's nights and the realm's own days.
static func feast(progression: ProgressionState, settlement: SettlementState, day: int) -> String:
	if not out(progression, settlement) or day_in(day) != FEAST_DAY \
			or Crowning.due(settlement, progression.story_seen) or Country.has_square(settlement, day) \
			or LanternNight.tonight(progression, settlement, day) or int(settlement.house.get(FourGifts.EVENING, -1)) == day or day * DayNight.DAY_CYCLE_STEPS < int(settlement.festival.get("until", 0)):
		return ""
	return season(day)


## What `npc` says of the season on `day` (npcs.json `seasonLines`): {"line",
## "key"}, the key one for each time a line comes round, so that it is said
## once (Talks._word_of); {} for nothing, and before the village has a roof.
static func word(npc: Dictionary, day: int, age: int) -> Dictionary:
	var lines: Array = npc.get("seasonLines", {}).get(season(day), []) if runs() and age > 0 else []
	if lines.is_empty():
		return {}
	var at := mini((day_in(day) - 1) * lines.size() / FEAST_DAY, lines.size() - 1)
	return {"line": lines[at], "key": "%s:%d:%d" % [npc["id"], turns(day), at]}


## The mayor's word on the day of a feast and the day before it, "" any other.
static func mayor_word(progression: ProgressionState, settlement: SettlementState, day: int) -> String:
	for when: String in ["today", "eve"]:
		var held := feast(progression, settlement, day + int(when == "eve"))
		if held != "":
			return data()["seasons"][held]["feast"][when]
	return ""


## The journal's row on the day of a feast: {title, step, detail}, {} any other.
static func notice(progression: ProgressionState, settlement: SettlementState, day: int) -> Dictionary:
	var held := feast(progression, settlement, day)
	if held == "":
		return {}
	return {"title": data()["seasons"][held]["feast"]["name"], "step": Text.t("Come to the square this evening"), "detail": data()["seasons"][held]["feast"]["says"]}


## How many of the `dealt` patches of `material` grow on `day`: twice as many
## in the season it has plenty, half in the one it is lean, and never none for
## that.
static func grown(material: String, dealt: int, day: int) -> int:
	var grows: Dictionary = data()["grows"].get(material, {}) if runs() else {}
	if grows.get("plenty", "") == season(day):
		return dealt * 2
	return ceili(dealt / 2.0) if grows.get("lean", "") == season(day) else dealt

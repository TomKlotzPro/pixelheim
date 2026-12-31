class_name NewYear
## areas: title town night story +new_year*
## The real night of the new year, by the player's own calendar: rockets over
## the title's town (TitleRockets) and, once it is dark there, over the village
## (FireworkNight), and a word from five of its people (npcs.json `newYear`).

## The hour of the last evening of December it begins.
const FROM := 17


## Whether it is that night, or the first day after it.
static func is_on(date: Dictionary, hour: int) -> bool:
	return date["month"] == 12 and date["day"] == 31 and hour >= FROM or date["month"] == 1 and date["day"] == 1


## Whether it is now. A harness run and a test (whose main loop is a script's
## own) say the same thing every day of the year: only `--new-year` turns it on.
static func now() -> bool:
	var flags := HarnessFlags.given()
	if flags.has("--screenshot") or flags.has("play") or Engine.get_main_loop().get_script() != null:
		return flags.has("--new-year")
	return is_on(Time.get_date_dict_from_system(), Time.get_time_dict_from_system()["hour"])


## What `npc` wishes the hero for the year that comes with `date`, {"line",
## "id"}: {} for who has no word for it, or has said it (`seen`, the story
## ledger, holds its `id`).
static func word(npc: Dictionary, seen: Array[String], date: Dictionary) -> Dictionary:
	var id := Npcs.said_id("new_year_%d_%s" % [int(date["year"]) + int(date["month"] == 12), npc["id"]])
	return {} if not npc.has("newYear") or id in seen else {"line": npc["newYear"], "id": id}

class_name LeanTab
extends CounterTab
## areas: trade
## Beside buying and selling, for who dares: both hands on the counter, and its keeper's
## prices come down for the day (Leaning). What comes of it stands there the next morning.


func offered() -> bool:
	return not Leaning.of(counter.shop_id).is_empty() and Leaning.stands(counter.shop_id, GameState) != "right"


func verb() -> String:
	return Text.t("lean")


func look() -> Array[String]:
	return ["weapons", "smith_gauntlets"]


func job() -> String:
	return ""


func bench() -> String:
	return ""


func in_gold() -> bool:
	return false


func rows() -> Array[Dictionary]:
	var stands := Leaning.stands(counter.shop_id, GameState)
	return [{
		"key": "lean", "no_thing": true, "label": Text.t("Lean on the counter"), "icon": "smith_gauntlets", "verb": verb(), "enabled": stands == "",
		"why_of": func() -> String: return Leaning.data()["twice"] if stands == "down" else Leaning.of(counter.shop_id)["after"],
		"action": _lean,
	}]


func card(_row: Dictionary, _item: Dictionary, _piece: Dictionary) -> Dictionary:
	var numbers: Array[Dictionary] = []
	return {"line": "", "numbers": numbers, "words": PackedStringArray([Text.t("Both hands flat on the counter, and not a word. Prices have been known to come down.")])}


## Back to the shelves, to see them come down.
func _lean() -> void:
	var row := Leaning.of(counter.shop_id)
	Pebbles.did(row.get("deed", ""), GameState)
	counter.greeting = row["says"]
	counter.switch(0)
	counter.leaned()

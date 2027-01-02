class_name SitClimb
extends SitStage
## areas: story night travel +mountain_road*
## Up the mountain road by the light of one lamp, and nothing on it: what was read
## on the way here comes back, a line at a place. At the top Morvax puts out the
## last lamp there is.

## How near its cell a word comes back; and the row at which the road is done.
const NEAR := 3.2
const TOP := 8

var _said: Array[int] = []


func stepped(cell: Vector2i) -> void:
	var passing: Array = Sit.doc()["passing"]
	for i in passing.size():
		if i not in _said and Vector2(cell).distance_to(Vector2(passing[i]["at"][0], passing[i]["at"][1])) < NEAR:
			_said.append(i)
			words.say(passing[i]["line"])
	if cell.y <= TOP - 2 and not busy:
		busy = true
		SitFeature.go(world, Sit.SUMMIT)


func lead() -> Dictionary:
	return Bearing.at_place("", Sit.doc()["next"]["climb"], "mountain_road", Vector2i(18, 7))


func says() -> String:
	return "climb:%d" % _said.size()

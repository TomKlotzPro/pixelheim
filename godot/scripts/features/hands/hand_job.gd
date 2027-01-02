class_name HandJob
extends AfternoonPlay
## areas: town quest
## One hand being lent (Hands), on the place's own ground with nothing held still: an
## AfternoonPlay whose row is hands.json's and whose people are whoever is there. Each
## is a file of `jobs/`, by its id. It says where its thing lies ready and what it is
## (`spot`, `thing`: the second hammer, the apron on its peg); E on it begins it. Sixty
## to ninety seconds, ended by `end(grade)`: poor, good or superb, never lost.

const NOWHERE := Vector2i(-1, -1)

var from := NOWHERE


## Where its thing lies ready on `map`, NOWHERE when the work isn't there.
static func spot(_map_id: String) -> Vector2i:
	return NOWHERE


## Its picture there, as a family and a piece of WorldArt.
static func lies() -> Array:
	return ["things", ""]


## What they ask for today, in place of the line for another day, "" for no more than that.
static func order(_row: Dictionary) -> String:
	return ""


func centre() -> Vector2:
	return at(from.x, from.y)


## Its own line while it is lent, and the way back to it: the story's arrow led out of
## the meadow.
func lead() -> Dictionary:
	return Bearing.at_place(row["says"], row["says"], world.map.id, from).merged({"place": ""}, true)


## Paid, and over: gone with all it set out, unless its kind leaves some of it to be seen.
func done() -> void:
	queue_free()


func folk() -> Array:
	return world.get_tree().get_nodes_in_group("npcs").filter(func(who: Npc) -> bool: return not who.away)

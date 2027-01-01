class_name TitleRockets
extends Node2D
## areas: title +new_year*
## The new year's rockets over the title's town (NewYear, TitlePicture): small
## and far, a few from behind its roofs, then the quiet, then a few others, and
## the river under the wall has their colours. In the painting's own pixels and
## a function of its time alone, as all that moves there: none at its first
## second, so none with Reduce motion. They light nothing and make no sound.

## When the first goes up, the name just struck, and how long from a round's
## first to the next one's.
const FIRST := 2.7
const EVERY := 17.0
## Two of a round, from one going up to the next.
const APART := Vector2(1.0, 2.1)
## Where they open, clear of the name, the menu and the sleeping dragon; and
## where they are lit, behind the town.
const SKY := Rect2(222, 111, 108, 19)
const LIT := Vector2(281, 178)
## A kind as it is from this far (Firework.KINDS): fewer sparks, finer, thrown less.
const FAR: Dictionary[String, Dictionary] = {
	"chrysanthemum": {"sparks": 46.0, "tail": 7.0, "reach": 17.0, "fall": 2.0, "head_wide": 1.0},
	"double": {"sparks": 60.0, "tail": 6.0, "reach": 18.0, "fall": 2.0, "head_wide": 1.0},
	"willow": {"sparks": 26.0, "tail": 15.0, "reach": 15.0, "fall": 4.5, "head_wide": 1.0, "lasts": 4.2},
	"ring": {"sparks": 34.0, "tail": 4.0, "reach": 17.0, "fall": 1.5, "head_wide": 1.0},
	"palm": {"sparks": 11.0, "tail": 24.0, "reach": 17.0, "fall": 5.0, "head_wide": 1.0},
}
## The picture's own colours (Firework.TONES), those a sky still gold shows best first.
const COLOURS: Array[String] = ["red", "teal", "gold", "cream"]
## The strokes the river has of them, where it runs under the wall: where one
## lies and how long it is; and how far to its side a rocket is seen in it.
const RIVER: Array[Vector3i] = [
	Vector3i(217, 221, 6), Vector3i(220, 224, 5), Vector3i(223, 222, 7), Vector3i(226, 226, 4), Vector3i(229, 223, 4), Vector3i(232, 226, 6), Vector3i(235, 230, 5), Vector3i(238, 228, 7),
	Vector3i(241, 230, 4), Vector3i(244, 229, 4), Vector3i(247, 232, 6), Vector3i(250, 237, 5), Vector3i(253, 233, 7), Vector3i(256, 238, 4), Vector3i(262, 236, 6), Vector3i(265, 240, 5),
	Vector3i(271, 239, 4), Vector3i(274, 233, 4), Vector3i(277, 238, 6), Vector3i(280, 242, 5), Vector3i(283, 237, 7), Vector3i(286, 240, 4), Vector3i(289, 234, 4), Vector3i(295, 236, 5),
	Vector3i(298, 234, 7), Vector3i(301, 236, 4), Vector3i(304, 232, 4), Vector3i(307, 233, 6), Vector3i(310, 235, 5), Vector3i(313, 232, 7), Vector3i(316, 234, 4), Vector3i(319, 228, 4),
	Vector3i(322, 232, 6), Vector3i(325, 234, 4), Vector3i(328, 227, 7), Vector3i(331, 229, 4), Vector3i(334, 222, 4), Vector3i(337, 226, 6), Vector3i(340, 222, 5), Vector3i(343, 220, 5),
]
const SEEN := 15.0

var up: Array[Firework] = []
var _round := -1
var _shots: Array[Dictionary] = []


## The rockets of the round `number`, each its own: `at` in seconds from its
## first, the rest as Firework takes them.
static func round_of(number: int) -> Array[Dictionary]:
	var dice := RandomNumberGenerator.new()
	dice.seed = hash("new year %d" % number)
	var out: Array[Dictionary] = []
	var at := 0.0
	var side := number % 2
	for i in dice.randi_range(3, 5):
		var kind: String = FAR.keys()[(number * 2 + i) % FAR.size()]
		var colour := COLOURS[(number + i) % COLOURS.size()]
		# To one side of the tower, then the other.
		var across := ((i + side) % 2 + dice.randf_range(0.05, 0.75)) / 2.0
		out.append({"at": at, "kind": kind, "colour": colour, "other": "gold" if colour != "gold" else "red", "seed": dice.randf_range(1.0, 60.0),
			"made": FAR[kind], "place": SKY.position + SKY.size * Vector2(across, dice.randf())})
		at += dice.randf_range(APART.x, APART.y)
	return out


## Those that are up `seconds` into the painting.
func pose(seconds: float) -> void:
	var now := floori((seconds - FIRST) / EVERY)
	if now != _round:
		_round = now
		for one in up:
			one.queue_free()
		up.clear()
		_shots = round_of(now) if now >= 0 else ([] as Array[Dictionary])
		for shot in _shots:
			var one := Firework.new(shot, shot["place"], LIT + Vector2((shot["place"].x - LIT.x) * 0.8, 0), false)
			# Under the town, over the lands behind it.
			one.z_index = 0
			add_child(one)
			up.append(one)
	for i in up.size():
		up[i].seconds = seconds - FIRST - now * EVERY - _shots[i]["at"]
		up[i].visible = up[i].seconds >= 0.0 and not up[i].over()
		up[i].burn(0.0)


## How many are in the sky now, for the report.
func seen() -> int:
	return up.filter(func(one: Firework) -> bool: return one.visible).size()


## What the river has of them, a stroke after another as each opens and dies
## down, the ripples taking one in four.
func draw_river(on: Node2D) -> void:
	for one in up:
		if not one.visible or not one.opened():
			continue
		for i in RIVER.size():
			var off := absf(RIVER[i].x + RIVER[i].z / 2.0 - one.position.x) / SEEN
			if off < one.shine() and (i + int(one.seconds * 5.0)) % 4 != 0:
				on.draw_rect(Rect2(RIVER[i].x, RIVER[i].y, RIVER[i].z, 1), Color(Firework.TONES[one.colour][1 if off < 0.5 else 2]))

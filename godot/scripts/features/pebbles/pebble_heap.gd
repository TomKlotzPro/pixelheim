class_name PebbleHeap
## areas: town quest rooms
## How the pebbles lie in a jar: dropped in one after the other, the oldest first, each
## where it comes to rest the lowest, so one more never moves those before it. A jar's
## `inside` and its stones' `sizes` are its tool's (tools/plates/jar.py for the
## journal's, tools/hand/pebbles.py for Sela's counter's).

const COLOURS := [Pebbles.WHITE, Pebbles.BLACK, Pebbles.GREY]
## The heaviest there is drawn larger.
const WEIGHTS := 3


## Which stone of a jar's is `pebble`'s, for good, where there are `each` for a weight.
static func look(pebble: Dictionary, each: int) -> int:
	return (mini(absi(int(pebble["weighs"])), WEIGHTS) - 1) * each + String(pebble["id"]).hash() % each


## The lower left corner of each of `sizes` ([wide, high]), its row counted from the
## floor: `inside` has the first and the last pixel of each of the jar's rows, from the
## floor up. `worn`: stones with no corners, that settle between those under them. One
## too many lies on top, in the middle.
static func lie(inside: Array, sizes: Array, worn := true) -> Array[Vector2i]:
	var left := int(inside.map(func(row: Array) -> int: return int(row[0])).min())
	var right := int(inside.map(func(row: Array) -> int: return int(row[1])).max())
	var tops := PackedFloat32Array()
	tops.resize(right - left + 1)
	var out: Array[Vector2i] = []
	for n in sizes.size():
		var wide := int(sizes[n][0])
		var high := int(sizes[n][1])
		var belly := PackedFloat32Array(range(wide).map(func(dx: int) -> float: return high / 2.0 * (1.0 - sqrt(1.0 - pow((dx + 0.5) * 2.0 / wide - 1.0, 2.0))) if worn else 0.0))
		var rests := Vector2i((left + right - wide) / 2, inside.size() - high)
		var lowest := INF
		for x in range(left, right - wide + 2):
			var on := 0.0
			for dx in wide:
				on = maxf(on, tops[x - left + dx] - belly[dx])
			var row := maxi(0, floori(on) - int(worn))
			while row + high <= inside.size() and not range(row, row + high).all(func(at: int) -> bool: return inside[at][0] <= x and x + wide - 1 <= inside[at][1]):
				row += 1
			# Not quite the lowest, or they would lie in courses, like bricks.
			var falls := row + fposmod(sin(n * 12.9898 + x * 78.233) * 43758.5453, 1.0)
			if row + high <= inside.size() and falls < lowest:
				lowest = falls
				rests = Vector2i(x, row)
		for dx in wide:
			tops[rests.x - left + dx] = maxf(tops[rests.x - left + dx], rests.y + high - belly[dx])
		out.append(rests)
	return out

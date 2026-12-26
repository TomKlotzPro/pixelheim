class_name GrownPen
extends RefCounted
## areas: combat field dungeon
## What draws on one frame of a grown foe (GrownArt): its inks, and the marks
## a look makes on them - a drawing laid on the head and body, moss along
## what faces the sky, icicles under what hangs, tufts of fur past the edge,
## seams through its stuff, wisps where its feet were. Every mark is in the
## frame's own pixels, placed from where the head rests (`home`), so it rides
## with it; a mark's dice are its place's (_dice), so it is the same in every
## frame.

var inks: PackedByteArray
var wide: int
var tall: int
## How much bigger than its look's drawings were made it is drawn (stamp).
var times: float
## Where the kind's cell has its corner in this frame, moved as its head is.
var home: Vector2i
var _first: Dictionary
## The blade it holds up and its outline (1): in front of what is stamped.
var _blade := PackedByteArray()


func _init(on: PackedByteArray, w: int, h: int, grown: float, at: Vector2i, ramps: Dictionary, blade := GrownArt.CLEAR) -> void:
	inks = on
	wide = w
	tall = h
	times = grown
	home = at
	_first = ramps
	_blade.resize(on.size())
	if blade == GrownArt.CLEAR:
		return
	for i in range(w, on.size() - w):
		if on[i] / GrownArt.TONES == blade / GrownArt.TONES and on[i] % GrownArt.TONES >= 5:
			_blade[i] = 1
			for near: int in [i - 1, i + 1, i - w, i + w]:
				if on[near] == GrownArt.EDGE:
					_blade[near] = 1


## The ink of a letter and a tone ("r3").
func ink(name: String) -> int:
	return int(_first[name[0]]) + int(name[1])


## A number from 0 to 99 for a place on the figure, always the same.
static func _dice(x: int, y: int) -> int:
	return posmod(x * 73 + y * 179 + (x * x + 3 * y) * 31, 100)


## Whether `ink` is of the ramp `letter`.
func _of(at: int, letter: String) -> bool:
	return inks[at] / GrownArt.TONES * GrownArt.TONES == int(_first[letter])


## `rows` drawn with their corner `at` from home, by `key` (a letter to its
## ink): "." leaves what is there, "," takes it off. `behind` draws only on
## clear pixels, `within` only on the figure; `turned` flips it across the
## kind's cell.
## shortcut: grown past the size it was made at (`times`) its lines come one
## pixel here and two there, until the bosses are drawn by our own hand too.
func stamp(rows: Array, at: Vector2i, key: Dictionary, behind := false, turned := false, within := false) -> void:
	var across := wide - 2 * GrownArt.PAD
	for v in int(rows.size() * times):
		var row: String = rows[int(v / times)]
		var y := home.y + int(at.y * times) + v
		if y < 1 or y >= tall - 1:
			continue
		for u in int(row.length() * times):
			var c := row[int(u / times)]
			if c == ".":
				continue
			var x := home.x + (across - 1 - int(at.x * times) - u if turned else int(at.x * times) + u)
			if x < 1 or x >= wide - 1:
				continue
			var i := y * wide + x
			if (behind and inks[i] != GrownArt.CLEAR) or (within and inks[i] == GrownArt.CLEAR) or _blade[i] == 1:
				continue
			inks[i] = GrownArt.CLEAR if c == "," else (GrownArt.EDGE if c == "#" else ink(key[c]))


## Growth of the ramp `letter` along what faces the sky, `deep` pixels at
## most, thinner and hanging in drips; over the rows `from` to `to` from home.
func moss(letter: String, deep: int, from := -99, to := 99) -> void:
	var was := inks.duplicate()
	var first := int(_first[letter])
	for x in range(1, wide - 1):
		for y in range(maxi(1, home.y + from), mini(tall - 2, home.y + to)):
			var i := y * wide + x
			if was[i] <= GrownArt.EDGE or was[i - wide] > GrownArt.EDGE:
				continue
			var hang := _dice(x - home.x, 7) % (deep + 1)
			for d in hang:
				var at := i + d * wide
				if at >= inks.size() or was[at] <= GrownArt.EDGE:
					break
				inks[at] = first + (6 if d == 0 else 5 if d < hang - 1 else 3) - int(_dice(x - home.x, y + d) % 3 == 0)


## Spikes of the ramp `letter` `long` pixels at most, on one column in
## `apart`: under what hangs (`down`), or up off what faces the sky.
func spikes(letter: String, long: int, apart: int, down: bool, from := -99, to := 99) -> void:
	var was := inks.duplicate()
	var first := int(_first[letter])
	var step := wide if down else -wide
	for x in range(1, wide - 1):
		if posmod(x - home.x, apart) != _dice((x - home.x) / apart, 3) % apart:
			continue
		for y in range(maxi(1, home.y + from), mini(tall - 1, home.y + to)):
			var i := y * wide + x
			if was[i] <= GrownArt.EDGE or was[i + step] != GrownArt.CLEAR:
				continue
			var reach := 1 + _dice(x - home.x, y - home.y) % long
			for d in range(0, reach + 1):
				var at := i + d * step
				if at < wide or at >= inks.size() - wide or (d > 0 and was[at] != GrownArt.CLEAR):
					break
				inks[at] = first + (4 if d == 0 else 6 if d < reach else 7)


## Tufts a pixel past the figure's edge, one place in `apart`: fur, not a
## cut-out.
func tufts(apart: int, from := -99, to := 99) -> void:
	var was := inks.duplicate()
	for y in range(maxi(1, home.y + from), mini(tall - 1, home.y + to)):
		for x in range(1, wide - 1):
			var i := y * wide + x
			if was[i] != GrownArt.CLEAR or _dice(x - home.x, y - home.y) % apart != 0:
				continue
			for near: int in [i + 1, i - 1, i - wide]:
				if was[near] > GrownArt.EDGE:
					inks[i] = was[near]
					break


## Seams through the stuff of the ramp `letter`: `rows` ("a" the seam, "b"
## its glow on the stuff beside) tiled over it, in `key`'s inks.
func seams(letter: String, rows: Array, key: Dictionary) -> void:
	var across := String(rows[0]).length()
	for y in range(1, tall - 1):
		var row: String = rows[posmod(y - home.y, rows.size())]
		for x in range(1, wide - 1):
			var c := row[posmod(x - home.x, across)]
			if c != "." and _of(y * wide + x, letter):
				inks[y * wide + x] = ink(key[c])


## The figure's last `deep` rows torn to wisps, thinning to nothing.
func wisps(deep: int) -> void:
	var bottom := 0
	for i in range(inks.size() - 1, -1, -1):
		if inks[i] != GrownArt.CLEAR:
			bottom = i / wide
			break
	for d in deep:
		var y := bottom - d
		for x in range(1, wide - 1):
			if posmod(x - home.x + (y - home.y) / 3, 5) >= 1 + d * 5 / deep:
				inks[y * wide + x] = GrownArt.CLEAR

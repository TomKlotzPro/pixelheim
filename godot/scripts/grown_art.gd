class_name GrownArt
extends RefCounted
## areas: combat field dungeon
## The foes drawn bigger than their kind (Enemy.growth: the fourteen named
## ones, Fafnyr on the Night of Bells), drawn anew at that size on the
## world's own pixels. Until this each was its kind's small sheet at 2x or
## 3x: the biggest moments of the game in the fattest pixels on the screen.
##
## The sheets are the packs', so nothing made from them is kept in the
## repository: a grown one's frames are built from its kind's while the game
## runs and kept for the session. Each frame, in the tones of its look's own
## ramps (GrownLooks), never in free colours:
## 1. enlarged by Scale2x or 3x, so its steps turn into slopes;
## 2. its outlines, as fat as its pixels were, thinned to one, what they
##    covered given back to the body;
## 3. lit from the upper left: a lit rim, a shaded one, a step between two
##    tones too far apart;
## 4. its flat stretches broken up as their stuff is (PATTERNS), the pattern
##    riding on its head;
## 5. what grows on it (moss, icicles, tufts of fur, hot seams), then its
##    look's own drawing over the head and body, wherever this frame has
##    them (_shift);
## 6. one pixel of outline round the lot.
## Its frames have PAD clear pixels more than its kind's each way, so a horn
## or a cloak may reach past them; its middle, its feet, the top of its head
## and the width it stands on stay its kind's (Ink.grown), so its shadow,
## crown, name and bars are where they were.
##
## A whole one takes a twentieth of a second to a fifth, so half a frame of it
## at a time (`work`, 1 to 5 ms): a dungeon's ahead with its floor, under the
## door's fade (World._draw_ahead); the open country's as the hero walks
## there, one step a tick for all of them (`tick`, Enemy); Fafnyr's while the lanterns are
## lit (WorldBells). Met before that, it wears its kind's pixels until it is
## done.

const PAD := 8
## An ink is a byte: 0 clear, 1 the outline, then eight tones a ramp, dark to
## light.
const CLEAR := 0
const EDGE := 1
const TONES := 8
## The rows of the head looked for in each frame, and how far from where it
## rests, in the kind's pixels (_shift).
const HEAD_ROWS := 7
const HEAD_REACH := Vector2i(3, 5)
## What breaks up a flat stretch of each stuff, tiled: "+" a tone lighter,
## "-" a tone darker.
const PATTERNS := {
	"fur": [
		"+......-....", ".+......-...", "....+.......", ".....+...-..", "..-.......-.", "...-..+.....",
		".......+....", "+...-.......", ".+...-....+.", "........-..+", "..+......-..", "...+........",
	],
	"stone": [
		"..-.......+.", ".-..+....-..", ".--......--.", "...-..+...-.", "+...-......-",
		"....--.+....", "..+...-....+", "-......-.-..", ".-..+...-...", "......+.....",
	],
	"iron": [
		"............", "..+.........", ".........-..", "............", ".-....+.....",
		"............", "..........+.", "....-.......",
	],
	"scale": ["-.+..-", ".-..-.", "..--..", "..--.+", ".-..-.", "-....-"],
	"hair": ["+.-..", "+.-..", ".+.-.", ".+.-.", "..+.-", "..+.-", "-..+.", "-..+.", ".-..+", ".-..+"],
	"cloth": ["..+..-", "..+..-", "..+.-.", ".+..-.", ".+..-.", ".+...-"],
	"bone": ["..........", "...-......", "...-......", "........+.", "..........", "-.........", ".-....+..."],
}

## The packs' sheets they are made from, by kind: what the common foes wore
## before our own hand drew them (PunyArt.MONSTERS), kept for these alone.
## `size`: how many times its sheet's size a kind's named ones are drawn,
## where their fight's own (Enemy.growth, the size their look was drawn at)
## would stand them no taller than a common foe of ours.
const KINS := {
	"wolf": {"sheet": "beasts/Gray-Wolf-32x32.png", "family": "beast", "size": 3},
	"skeleton": {"sheet": "mini/Skeleton-Soldier.png", "family": "mini", "size": 3},
	"boneknight": {"sheet": "mini/Skeleton-Soldier.png", "family": "mini", "size": 3},
	"wyvern": {"sheet": "mini/YellowDragon.png", "family": "mini", "frame": 32, "size": 3},
	"dragon": {"sheet": "mini/RedDragon.png", "family": "mini", "frame": 32},
	"troll": {"sheet": "mini/Minotaur.png", "family": "mini", "size": 3},
	"mimic": {"sheet": "beasts/Purple-Spider-32x32.png", "family": "beast"},
	"king_slime": {"sheet": "mini/KingSlimeBlue.png", "family": "mini"},
	"iron_demon": {"sheet": "mini/ArmouredRedDemon.png", "family": "mini", "size": 3},
	"hollow_guard": {"sheet": "mini/SwordsmanCyan.png", "family": "mini", "size": 3, "tint": Color(1, 1, 1, 0.78)},
	"shade": {"sheet": "mini/Wendigo.png", "family": "mini", "size": 3},
	"wendigo": {"sheet": "mini/Wendigo.png", "family": "mini", "size": 3},
	"frost_drake": {"sheet": "mini/WhiteDragon.png", "family": "mini", "frame": 32, "size": 3},
}

static var _built := {}
## The tick a frame was last drawn in, whoever's.
static var _ticked := -1

## Its frames, as its kind's are named; and the pixels of them that shine in
## the dark alone (null for a look with none).
var frames := SpriteFrames.new()
var shining: SpriteFrames

var _size: int
## The size its look's own drawings were made at (GrownPen.stamp).
var _made: int
var _look: Dictionary
## Each ramp's first ink by its letter, each ink's colour (as the pictures'
## bytes hold it), the stuff of each ramp, and which inks shine.
var _first := {}
var _colours := PackedInt32Array()
var _stuff := {}
var _shines := PackedByteArray()
## The kind's colours as inks.
var _codes := {}
## The frames to draw, each once ({small, anim, wide, tall, at}), and how many
## halves of them are.
var _cells: Array[Dictionary] = []
var _done := 0
## The frame begun: its inks, a blow's sweep, the way it faces and how far
## its head is from where it rests.
var _inks: PackedByteArray
var _arcs: PackedByteArray
var _way: String
var _by: Vector2i
var _rests := {}
var _image: Image
var _texture: ImageTexture
var _glow_image: Image
var _glow_texture: ImageTexture


## How many times its kind's sheet `fighter` is drawn.
static func size_of(fighter: Dictionary) -> int:
	return maxi(Enemy.growth(fighter), int(KINS[fighter["id"]].get("size", 1)))


## `fighter`'s drawing at the size it stands (Enemy.drawn_size): one for the
## session.
static func of(fighter: Dictionary) -> GrownArt:
	return drawn(String(fighter.get("named", "fafnyr" if fighter.has("bells") else "")), fighter["id"], size_of(fighter), Enemy.growth(fighter))


## `look` over the frames of the monster `kind`, `size` times as big, its own
## drawings made at `made` times: a scene's Fafnyr (Cutscene), smaller than
## the fight's in some.
static func drawn(look: String, kind: String, size: int, made: int) -> GrownArt:
	var key := "%s|%s|%d" % [look, KINS[kind]["sheet"], size]
	if not _built.has(key):
		_built[key] = GrownArt.new(PunyArt.frames(KINS[kind]), size, GrownLooks.of(look, made), made)
	return _built[key]


## A named foe asleep facing `way`, its eyes shut (EnemyDrawing.sleeper):
## that rest alone, drawn at once in a few milliseconds.
static func asleep(fighter: Dictionary, way: String) -> GrownArt:
	var key := "%s|asleep|%s" % [fighter["named"], way]
	if not _built.has(key):
		var kin: SpriteFrames = PunyArt.frames(KINS[fighter["id"]]).duplicate()
		var rest := PunyArt.pick(kin, "idle", way)
		for anim in kin.get_animation_names():
			if anim != rest:
				kin.remove_animation(anim)
		var sleeping := GrownArt.new(kin, size_of(fighter), GrownLooks.asleep(fighter["named"]), Enemy.growth(fighter))
		sleeping.finish()
		_built[key] = sleeping
	return _built[key]


func _init(kin: SpriteFrames, size: int, look: Dictionary, made: int) -> void:
	_size = size
	_made = made
	_look = look
	_colours.resize(256)
	_shines.resize(256)
	_colours[EDGE] = Color(String(look.get("edge", "150f16"))).to_abgr32()
	for letter: String in look.get("ramps", {}):
		_ramp(letter, look["ramps"][letter])
	for letter: String in look.get("stuff", {}):
		_stuff[_first[letter] / TONES] = _pattern(look["stuff"][letter])
	for letter: String in look.get("shines", ""):
		for tone in range(2, TONES):
			_shines[int(_first[letter]) + tone] = 1
	for pair: String in String(look.get("map", "")).split(" ", false):
		var into := pair.get_slice("=", 1)
		_codes[Color(pair.get_slice("=", 0)).to_abgr32()] = EDGE if into == "#" else _ink(into)
	_lay_out(kin)


## A ramp of its look's, from its eight tones.
func _ramp(letter: String, tones: String) -> void:
	var first := (_first.size() + 1) * TONES
	_first[letter] = first
	var given := tones.split(" ")
	for tone in TONES:
		_colours[first + tone] = Color(given[tone]).to_abgr32()


## The ink of a letter and a tone ("r3").
func _ink(name: String) -> int:
	return int(_first[name[0]]) + int(name[1])


## A pattern as numbers, its width first.
static func _pattern(stuff: String) -> PackedInt32Array:
	var rows: Array = PATTERNS[stuff]
	var out := PackedInt32Array([String(rows[0]).length(), rows.size()])
	for row: String in rows:
		for c in row:
			out.append(1 if c == "+" else (-1 if c == "-" else 0))
	return out


## Its frames laid out on one sheet, its kind's pixels in them for now, and
## what is measured on them told to Ink and PunyArt as its kind's, grown.
func _lay_out(kin: SpriteFrames) -> void:
	frames.remove_animation("default")
	var seen := {}
	var wide := 0
	var tall := 0
	for anim: String in kin.get_animation_names():
		for i in kin.get_frame_count(anim):
			var small: AtlasTexture = kin.get_frame_texture(anim, i)
			var key := [small.atlas, small.region, small.margin]
			if not seen.has(key):
				seen[key] = _cells.size()
				_cells.append({"small": small, "anim": anim, "wide": small.get_width() * _size + 2 * PAD, "tall": small.get_height() * _size + 2 * PAD})
			wide = maxi(wide, small.get_width() * _size + 2 * PAD)
			tall = maxi(tall, small.get_height() * _size + 2 * PAD)
	var across := ceili(sqrt(_cells.size()))
	_image = Image.create(wide * across, tall * ceili(float(_cells.size()) / across), false, Image.FORMAT_RGBA8)
	for n in _cells.size():
		var cell := _cells[n]
		cell["at"] = Vector2i(n % across * wide, n / across * tall)
		var small := Ink.pixels(cell["small"])
		small.resize(small.get_width() * _size, small.get_height() * _size, Image.INTERPOLATE_NEAREST)
		_image.blit_rect(small, Rect2i(Vector2i.ZERO, small.get_size()), cell["at"] + Vector2i(PAD, PAD))
	_texture = ImageTexture.create_from_image(_image)
	frames = _cut(kin, seen, _texture)
	if String(_look.get("shines", "")) != "":
		_glow_image = Image.create(_image.get_width(), _image.get_height(), false, Image.FORMAT_RGBA8)
		_glow_texture = ImageTexture.create_from_image(_glow_image)
		shining = _cut(kin, seen, _glow_texture)
	for anim: String in kin.get_animation_names():
		for i in kin.get_frame_count(anim):
			Ink.grown(frames.get_frame_texture(anim, i), kin.get_frame_texture(anim, i), _size, PAD)
		var rises := PunyArt.rises(kin, anim).duplicate()
		for i in rises.size():
			rises[i] *= _size
		frames.set_meta(StringName("rise_" + anim), rises)
	frames.set_meta(&"grown", _size)


## Its kind's animations over again, their frames cut from `sheet`.
func _cut(kin: SpriteFrames, seen: Dictionary, sheet: Texture2D) -> SpriteFrames:
	var out := SpriteFrames.new()
	out.remove_animation("default")
	for anim: String in kin.get_animation_names():
		out.add_animation(anim)
		out.set_animation_speed(anim, kin.get_animation_speed(anim))
		out.set_animation_loop(anim, kin.get_animation_loop(anim))
		for i in kin.get_frame_count(anim):
			var small: AtlasTexture = kin.get_frame_texture(anim, i)
			var cell := _cells[seen[[small.atlas, small.region, small.margin]]]
			var cut := AtlasTexture.new()
			cut.atlas = sheet
			cut.region = Rect2(cell["at"], Vector2i(cell["wide"], cell["tall"]))
			out.add_frame(anim, cut, kin.get_frame_duration(anim, i))
	return out


## How many steps are still to do, two a frame.
func left() -> int:
	return 2 * _cells.size() - _done


func whole() -> bool:
	return left() == 0


## Draws half of its next frame (a dragon's whole took 8 ms), and shows them
## all once the last is done.
func work() -> void:
	if whole():
		return
	var cell := _cells[_done / 2]
	if _done % 2 == 0:
		_begin(cell)
	else:
		_end(cell)
	_done += 1
	if whole():
		_texture.update(_image)
		if shining != null:
			_glow_texture.update(_glow_image)


## Its next step, one a tick for every grown foe there is: the Reach wakes
## three at once.
func tick() -> void:
	if whole() or _ticked == Engine.get_physics_frames():
		return
	_ticked = Engine.get_physics_frames()
	work()


## All that is left, at once.
func finish() -> void:
	while not whole():
		work()


## A frame's second half: its marks and its outline, laid on the sheet in
## their colours.
func _end(cell: Dictionary) -> void:
	var wide: int = cell["wide"]
	var tall: int = cell["tall"]
	var inks := _marked(wide, tall)
	var out := PackedInt32Array()
	out.resize(inks.size())
	for i in inks.size():
		out[i] = _colours[inks[i]]
	var at: Vector2i = cell["at"]
	var box := Rect2i(0, 0, wide, tall)
	_image.blit_rect(Image.create_from_data(wide, tall, false, Image.FORMAT_RGBA8, out.to_byte_array()), box, at)
	if shining == null:
		return
	for i in inks.size():
		if _shines[inks[i]] == 0:
			out[i] = 0
	_glow_image.blit_rect(Image.create_from_data(wide, tall, false, Image.FORMAT_RGBA8, out.to_byte_array()), box, at)


## A small frame as inks: each colour the look names, or the nearest it does;
## a look that names none makes a ramp of each it meets.
func _read(image: Image) -> PackedByteArray:
	image.convert(Image.FORMAT_RGBA8)
	var given := image.get_data().to_int32_array()
	var out := PackedByteArray()
	out.resize(given.size())
	for i in given.size():
		var colour := given[i]
		if (colour >> 24) & 0xff < 8:
			continue
		if not _codes.has(colour):
			_codes[colour] = _nearest(colour)
		out[i] = _codes[colour]
	_sweep_strays(out, image.get_width())
	return out


## The specks the packs left over a figure, off it (a dash over a dragon's
## head as it flies away), taken off: bits of outline round nothing.
static func _sweep_strays(small: PackedByteArray, w: int) -> void:
	for i in small.size():
		if small[i] != EDGE:
			continue
		var found: Array[int] = [i]
		var next := 0
		while next < found.size() and found.size() < 6:
			var at := found[next]
			next += 1
			for near: int in [at - 1, at + 1, at - w, at + w, at - w - 1, at - w + 1, at + w - 1, at + w + 1]:
				if near >= 0 and near < small.size() and small[near] != CLEAR and not near in found:
					found.append(near)
		if found.size() < 6:
			for at in found:
				small[at] = CLEAR


func _nearest(colour: int) -> int:
	var here := Vector3(colour & 0xff, (colour >> 8) & 0xff, (colour >> 16) & 0xff)
	if not _look.has("map"):
		if maxf(here.x, maxf(here.y, here.z)) < 0x2a:
			return EDGE
		var tones := PackedStringArray()
		var base := Color8(int(here.x), int(here.y), int(here.z))
		for tone in TONES:
			var by := (tone - 4) * 0.16
			tones.append((base.lightened(by) if by > 0.0 else base.darkened(-by * 1.2)).to_html(false))
		_ramp("%d" % _first.size(), " ".join(tones))
		return _first.size() * TONES + 4
	var best := EDGE
	var least := INF
	for known: int in _codes:
		var off := here.distance_squared_to(Vector3(known & 0xff, (known >> 8) & 0xff, (known >> 16) & 0xff))
		if off < least:
			least = off
			best = _codes[known]
	return best


## A frame's first half: its kind's inks grown, PAD clear pixels round them,
## its outlines thin, and lit.
func _begin(cell: Dictionary) -> void:
	var small := _read(Ink.pixels(cell["small"]))
	var anim := String(cell["anim"])
	var wide: int = cell["wide"]
	var tall: int = cell["tall"]
	var w := (wide - 2 * PAD) / _size
	var h := (tall - 2 * PAD) / _size
	_way = anim.get_slice("_", anim.get_slice_count("_") - 1)
	_by = _shift(small, w, h, _way) * _size
	var blow := _blow(small, w, h, anim)
	_inks = _enlarge(small, w, h, wide, tall)
	_arcs = PackedByteArray() if blow.is_empty() else _enlarge(blow, w, h, wide, tall)
	_thin(_inks, wide)
	_light(_inks, wide)


## The frame begun, its flats broken up, with its look's marks, its outline
## and a blow's sweep.
func _marked(wide: int, tall: int) -> PackedByteArray:
	_break_up(_inks, wide, tall, _by)
	var blade := _ink(_look["sweep"][0]) if _look.has("blade") else CLEAR
	var pen := GrownPen.new(_inks, wide, tall, float(_size) / _made, _by + Vector2i(PAD, PAD), _first, blade)
	GrownLooks.grow(_look, pen, _way)
	_stamp(pen, _way, "behind", true)
	_stamp(pen, _way, "over", false)
	var inks := pen.inks
	_outline(inks, wide)
	if not _arcs.is_empty():
		_sweep(inks, _arcs, wide)
	return inks


## The white sweep of a blow lifted off `small` (its pixels the body's edge
## after), or nothing in a frame without one: the packs draw it in the white
## of a blade or an eye, told from them by how much of it there is.
func _blow(small: PackedByteArray, w: int, h: int, anim: String) -> PackedByteArray:
	if not _look.has("sweep") or not (anim.begins_with("attack") or anim.begins_with("windup")):
		return PackedByteArray()
	var white := _ink(_look["sweep"][0])
	var least: int = _look["sweep"][2]
	var out := PackedByteArray()
	var seen := {}
	for start in small.size():
		if small[start] != white or seen.has(start):
			continue
		var found: Array[int] = [start]
		seen[start] = true
		var next := 0
		while next < found.size():
			var at := found[next]
			next += 1
			var x := at % w
			for off: Vector2i in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, -1), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1)]:
				var near := at + off.x + off.y * w
				if x + off.x >= 0 and x + off.x < w and near >= 0 and near < small.size() and small[near] == white and not seen.has(near):
					seen[near] = true
					found.append(near)
		if found.size() < least:
			continue
		if out.is_empty():
			out.resize(small.size())
		for at in found:
			out[at] = _ink(_look["sweep"][1])
			small[at] = CLEAR
	return out


## How far this frame's head stands from where it rests facing `way`, in the
## kind's pixels: where the rows of the head (or the box the look gives for
## one that isn't at the top) match best.
func _shift(small: PackedByteArray, w: int, h: int, way: String) -> Vector2i:
	if not _rests.has(way):
		_rests[way] = _rest(way)
	var rest: Dictionary = _rests[way]
	if rest.is_empty():
		return Vector2i.ZERO
	var inks: PackedByteArray = rest["inks"]
	var across: int = rest["w"]
	var looks: PackedInt32Array = rest["looks"]
	var best := -1.0
	var out := Vector2i.ZERO
	var down := (h - int(rest["h"])) / 2
	for dy in range(-HEAD_REACH.y, HEAD_REACH.y + 1):
		for dx in range(-HEAD_REACH.x, HEAD_REACH.x + 1):
			var same := -0.3 * (absi(dx) + absi(dy))
			for at in looks:
				var x := at % across + dx
				var y := at / across + dy + down
				if x >= 0 and x < w and y >= 0 and y < h:
					if small[y * w + x] == inks[at]:
						same += 1.0
				elif inks[at] == CLEAR:
					same += 1.0
			if same > best:
				best = same
				out = Vector2i(dx, dy + down)
	return out


## Where the head rests facing `way`: that frame's inks and the pixels of
## its head to look for, every other one.
func _rest(way: String) -> Dictionary:
	for cell in _cells:
		if cell["anim"] == "idle_" + way or cell["anim"] == "attack_" + way and not frames.has_animation("idle_" + way):
			var image := Ink.pixels(cell["small"])
			var w := image.get_width()
			var inks := _read(image)
			var used := image.get_used_rect()
			var head := Rect2i(used.position, Vector2i(used.size.x, mini(HEAD_ROWS, used.size.y)))
			if _look.has("heads") and _look["heads"].has(way):
				var own: Array = _look["heads"][way]
				head = Rect2i(own[0], own[1], own[2], own[3])
			var looks := PackedInt32Array()
			for y in range(head.position.y, head.end.y):
				for x in range(head.position.x, head.end.x):
					if (x + y) % 2 == 0:
						looks.append(y * w + x)
			return {"inks": inks, "w": w, "h": image.get_height(), "looks": looks}
	return {}


## `small` enlarged by Scale2x or Scale3x into a frame of `wide` by `tall`.
func _enlarge(small: PackedByteArray, w: int, h: int, wide: int, tall: int) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(wide * tall)
	for y in h:
		for x in w:
			var i := y * w + x
			var p := small[i]
			var a := small[i - w] if y > 0 else 0
			var d := small[i + w] if y < h - 1 else 0
			var c := small[i - 1] if x > 0 else 0
			var b := small[i + 1] if x < w - 1 else 0
			if p == 0 and a == 0 and b == 0 and c == 0 and d == 0:
				continue
			var at := (PAD + y * _size) * wide + PAD + x * _size
			var ca := c == a and c != d and a != b
			var ab := a == b and a != c and b != d
			var dc := d == c and d != b and c != a
			var bd := b == d and b != a and d != c
			if _size == 2:
				out[at] = a if ca else p
				out[at + 1] = b if ab else p
				out[at + wide] = c if dc else p
				out[at + wide + 1] = d if bd else p
				continue
			if _size != 3:
				for v in _size:
					for u in _size:
						out[at + v * wide + u] = p
				continue
			var up_left := small[i - w - 1] if y > 0 and x > 0 else 0
			var up_right := small[i - w + 1] if y > 0 and x < w - 1 else 0
			var down_left := small[i + w - 1] if y < h - 1 and x > 0 else 0
			var down_right := small[i + w + 1] if y < h - 1 and x < w - 1 else 0
			out[at] = c if ca else p
			out[at + 1] = a if (ca and p != up_right) or (ab and p != up_left) else p
			out[at + 2] = b if ab else p
			out[at + wide] = c if (dc and p != up_left) or (ca and p != down_left) else p
			out[at + wide + 1] = p
			out[at + wide + 2] = b if (ab and p != down_right) or (bd and p != up_right) else p
			out[at + 2 * wide] = c if dc else p
			out[at + 2 * wide + 1] = d if (bd and p != down_left) or (dc and p != down_right) else p
			out[at + 2 * wide + 2] = b if bd else p
	return out


## The fat outlines thinned: the figure's outermost pixels taken off it (the
## outline drawn last stands there, _outline), the rest of the outline round
## it given to the body it touches; a line inside it thinned from its lit
## side to one pixel.
func _thin(inks: PackedByteArray, wide: int) -> void:
	var last := inks.size() - wide
	var rim := PackedInt32Array()
	for i in range(wide, last):
		if inks[i] != CLEAR and (inks[i - 1] == CLEAR or inks[i + 1] == CLEAR or inks[i - wide] == CLEAR or inks[i + wide] == CLEAR):
			rim.append(i)
	# The outline round it: what of it lies within its own width of the air.
	var round_it := {}
	for i in rim:
		round_it[i] = true
	for step in _size - 1:
		for i: int in round_it.keys():
			for near: int in [i - 1, i + 1, i - wide, i + wide, i - wide - 1, i - wide + 1, i + wide - 1, i + wide + 1]:
				if inks[near] == EDGE:
					round_it[near] = true
	for i in rim:
		inks[i] = CLEAR
		round_it.erase(i)
	# A blade keeps its own width: spread into its outline it is a slab.
	var blade := _ink(_look["sweep"][0]) if _look.has("blade") else CLEAR
	for step in _size:
		var given := {}
		for i: int in round_it:
			if inks[i] != EDGE:
				continue
			# From the right and below it is its lit side; from the left and
			# above, its shaded one.
			for off: int in [1, wide, wide + 1, -1, -wide, -wide - 1, wide - 1, 1 - wide]:
				var from := inks[i + off]
				if from > EDGE and from != blade and from != blade - 1:
					given[i] = from if off > 0 else maxi(from - 1, from / TONES * TONES + 1)
					break
		for i: int in given:
			inks[i] = given[i]
	for step in _size - 1:
		var given := {}
		for i in range(wide, last):
			if inks[i] == EDGE and not round_it.has(i):
				var off := (1 if inks[i + 1] > EDGE else wide) if step == 0 else (-1 if inks[i - 1] > EDGE else -wide)
				if inks[i + off] > EDGE and inks[i - off] == EDGE and inks[i + off] != blade and inks[i + off] != blade - 1:
					given[i] = maxi(inks[i + off] - 1, inks[i + off] / TONES * TONES + 1)
		for i: int in given:
			inks[i] = given[i]


## Lit from the upper left: a tone up along its lit edges, a tone down along
## its shaded ones (against the air or a line inside it), and a step put in
## where two tones of one stuff stand too far apart.
func _light(inks: PackedByteArray, wide: int) -> void:
	var was := inks.duplicate()
	for i in range(wide, inks.size() - wide):
		var ink := was[i]
		if ink <= EDGE:
			continue
		var by := 0
		if was[i - wide] <= EDGE:
			by += 1
		if was[i - 1] == CLEAR:
			by += 1
		if was[i + wide] <= EDGE:
			by -= 1
		if was[i + 1] == CLEAR:
			by -= 1
		if by == 0:
			var ramp := ink / TONES
			var sum := 0
			for near: int in [was[i - 1], was[i + 1], was[i - wide], was[i + wide]]:
				if near / TONES == ramp:
					sum += near - ink
			if absi(sum) >= 3:
				by = signi(sum)
		if by != 0:
			inks[i] = clampi(ink + by, ink / TONES * TONES + 1, ink / TONES * TONES + TONES - 1)


## Its flat stretches broken up as their stuff is, the pattern riding `by`
## with its head.
func _break_up(inks: PackedByteArray, wide: int, tall: int, by: Vector2i) -> void:
	if _stuff.is_empty():
		return
	var was := inks.duplicate()
	for y in range(1, tall - 1):
		for x in range(1, wide - 1):
			var i := y * wide + x
			var ink := was[i]
			if ink <= EDGE or not _stuff.has(ink / TONES):
				continue
			if was[i - 1] != ink or was[i + 1] != ink or was[i - wide] != ink or was[i + wide] != ink:
				continue
			var tile: PackedInt32Array = _stuff[ink / TONES]
			var turn := tile[2 + posmod(y - by.y, tile[1]) * tile[0] + posmod(x - by.x, tile[0])]
			if turn != 0:
				inks[i] = clampi(ink + turn, ink / TONES * TONES + 1, ink / TONES * TONES + TONES - 1)


## Its look's own drawing for `way`, where the head and body stand in this
## frame: over the figure, or `behind` it. The left is the right's turned.
func _stamp(pen: GrownPen, way: String, layer: String, behind: bool) -> void:
	var drawings: Dictionary = _look.get(layer, {})
	var turned := way == "left" and not drawings.has("left")
	for drawing: Array in drawings.get("right" if turned else way, []):
		pen.stamp(drawing[2], Vector2i(drawing[0], drawing[1]), _look["key"], behind, turned, not behind and _look.get("within", false))


## One pixel of outline round the figure: the darkest tone of what it borders.
func _outline(inks: PackedByteArray, wide: int) -> void:
	var was := inks.duplicate()
	for i in range(wide, inks.size() - wide):
		if was[i] != CLEAR:
			continue
		if was[i - 1] > CLEAR or was[i + 1] > CLEAR or was[i - wide] > CLEAR or was[i + wide] > CLEAR:
			inks[i] = EDGE


## The sweep of a blow over the figure: white, its edges in its own colour.
func _sweep(inks: PackedByteArray, arcs: PackedByteArray, wide: int) -> void:
	for i in range(wide, inks.size() - wide):
		if arcs[i] == CLEAR:
			continue
		var edges := int(arcs[i - 1] == CLEAR) + int(arcs[i + 1] == CLEAR) + int(arcs[i - wide] == CLEAR) + int(arcs[i + wide] == CLEAR)
		inks[i] = arcs[i] - (3 if edges > 1 else 2 if edges == 1 else 0)

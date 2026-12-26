class_name PunyArt
## areas: combat town title
## Who wears which of Shade's CC0 sheets (assets/puny, PIX-130), and how each
## sheet family is laid out. Everyone is drawn at 1x on the 16px grid, so the
## hero, the villagers and the bestiary finally share one style.
##
## Families:
## - "puny": Puny Characters, 32px cells, 8 direction rows clockwise from down
##   (down 0, right 2, up 4, left 6), 24 columns of idle/walk/sword/bow/staff/
##   throw/hurt/death.
## - "beast": PunyMonsters, 32px cells, 8 rows clockwise like the characters
##   (down 0, right 2, up 4, left 6: the rat's tail trails left in row 2, the
##   wolf's fangs bite right); walk 0-5, bite 6-8, hurt 9-11.
## - "mini": Mini World, 16px cells (32 for dragons), rows down 0 / up 1 /
##   right 2 / left 3 for walking (the face, and the swing's arc, on the right
##   in row 2), the attack rows 4 below: the blow drawn back (`windup`, held
##   while it is told), then the blow itself from its white arc on (`attack`,
##   played as it lands). Some sheets are laid out apart from the rest
##   (LAYOUTS).
## (PIX-243 found the beasts' and Mini World's sides swapped: everything that
## walked left or right walked backwards. Check a sheet's facing on the art.)
## - "strip": one row of frames, no directions (the slime).

const DIRS := ["down", "right", "up", "left"]
## The actions drawn the ways between the four too, where a family draws
## them (its `between` rows, PIX-293).
const BETWEEN_ANIMS := ["idle", "walk"]
const FAMILIES := {
	"puny": {
		"frame": 32, "rows": {"down": 0, "right": 2, "up": 4, "left": 6},
		# The ways between, drawn in the rows between (PIX-293): walked and
		# stood in, a diagonal and a turn's middle (Gait).
		"between": {"down_right": 1, "up_right": 3, "up_left": 5, "down_left": 7},
		"anims": {
			"idle": [0, 2, 4.0, true], "sword": [4, 4, 14.0, false],
			"bow": [8, 4, 12.0, false], "staff": [12, 3, 10.0, false],
			# The throw's arm drawn back to the shoulder, empty-handed: a
			# flask at the lips (PIX-694).
			"drink": [15, 2, 5.0, false], "hurt": [18, 3, 12.0, false],
			"death": [21, 3, 6.0, false],
		},
	},
	"beast": {
		"frame": 32, "rows": {"down": 0, "right": 2, "up": 4, "left": 6},
		"anims": {"idle": [0, 2, 3.0, true], "attack": [6, 3, 10.0, false], "hurt": [9, 3, 12.0, false]},
	},
	"mini": {
		"frame": 16, "rows": {"down": 0, "up": 1, "right": 2, "left": 3}, "attack_row_offset": 4,
		"anims": {"idle": [0, 2, 3.0, true], "windup": [0, 1, 2.5, false], "attack": [1, 3, 10.0, false]},
	},
	# The slime's strip: six frames of bounce, its white hit flash at 6 and 9
	# (never in a loop, or every hop flashes white), and a splat from 9.
	"strip": {"frame": 32, "anims": {"idle": [0, 3, 5.0, true], "death": [9, 6, 12.0, false]}},
}

## How each family walks (PIX-243): the columns of one cycle, the frame rate
## a walk plays at where nothing moves it (a figure walking in place on a
## screen), and its stride: the ground, in the sheet's pixels, one frame of
## the walk carries the walker, so in the world the frames step with the
## ground covered (Gait) and the feet don't skate.
## - Puny Characters draw two steps (columns 2 and 3) and a breath up
##   (column 1): Shade's own Mini World walks put that rise between the steps
##   (stand, rise, step, rise, step), so the hero passes through it too - a
##   four-beat walk with the body a pixel up as the feet pass, from his frames.
##   Six pixels a frame is a twelve-pixel step: the hero's 95 px a second is
##   about 16 frames a second, eight steps (the two-frame walk took six steps
##   of 16 px, its feet skating a whole cell each).
## - Mini World's walkers stand in column 0 and walk 1-4 (rise, step, rise,
##   the other step): the old 0-3 never put the second foot down.
## - The beasts' six-frame trot and the slime's hop cover 24 px a cycle.
## `level`: the cycle's rise is the walk's bob, and Reduce motion holds the
## body level instead (Gait): feet on one line, the head still.
const WALKS := {
	"puny": {"cycle": [1, 2, 1, 3], "fps": 12.0, "stride": 6.0, "level": true},
	"beast": {"cycle": [0, 1, 2, 3, 4, 5], "fps": 10.0, "stride": 4.0, "level": false},
	"mini": {"cycle": [1, 2, 3, 4], "fps": 8.0, "stride": 4.0, "level": true},
	"strip": {"cycle": [0, 1, 2, 3, 4, 5], "fps": 10.0, "stride": 4.0, "level": false},
}

## Mini World's dragons face left in row 2 and right in row 3, the old way
## round (the head and its red eye lead), and their attacks follow suit: two
## frames, the head out to bite, then drawn back (its tail's tip from the
## front a pixel over the cell).
const _DRAGON := {
	"walk": [0, 1, 2, 3], "rows": {"down": 0, "up": 1, "left": 2, "right": 3}, "level": false,
	"windup": [1], "attack": [0, 1], "cells": {"down": {1: [Vector2i(1, 4), Vector2i(0, -1)]}},
}
## Casters and archers swing left in their third attack row, right in the
## fourth (the eye and the bow lead), unlike the blades.
const _CASTER_ATTACKS := {"down": 4, "up": 5, "left": 6, "right": 7}
## Sheets Shade laid out apart from their family (PIX-243), by sheet: their own
## walk cycle, rows and attack rows, `mirror` drawing a direction he didn't as
## another's row flipped; the columns of its `windup` and `attack`, played in
## the time its family's take; and `cells`, the attack frames drawn out of
## their row or past their cell: by direction and column, the cell the body
## stands in and the pixels drawn past it that way (_add).
const LAYOUTS := {
	# Four frames, a step at 1 and 3 between two rises.
	"mini/Wendigo.png": {"walk": [0, 1, 2, 3], "windup": [0, 1, 2], "attack": [3, 4, 5]},
	"mini/Yeti.png": {"windup": [0, 1, 2], "attack": [3, 4, 5]},
	"mini/RedDemon.png": {"windup": [0, 1, 2], "attack": [3, 4, 5]},
	"mini/ArmouredRedDemon.png": {"windup": [0, 1, 2], "attack": [3, 4, 5]},
	"mini/PirateGrunt.png": {"windup": [0, 1], "attack": [2, 3, 4]},
	"mini/PirateCaptain.png": {"windup": [0, 1], "attack": [2, 3]},
	"mini/ClubGoblin.png": {"attack": [1, 2]},
	# Its attacks stand in columns, a direction each (down, up, right, left),
	# three frames down each, the spear thrust out past the cell.
	"mini/SpearGoblin.png": {
		"attack": [1, 2],
		"cells": {
			"down": {0: [Vector2i(0, 4), Vector2i.ZERO], 1: [Vector2i(0, 6), Vector2i(0, 8)], 2: [Vector2i(0, 8), Vector2i(0, 8)]},
			"up": {0: [Vector2i(1, 5), Vector2i.ZERO], 1: [Vector2i(1, 7), Vector2i(0, -8)], 2: [Vector2i(1, 9), Vector2i(0, -8)]},
			"right": {0: [Vector2i(2, 7), Vector2i.ZERO], 1: [Vector2i(2, 8), Vector2i(8, 0)], 2: [Vector2i(2, 9), Vector2i(8, 0)]},
			"left": {0: [Vector2i(3, 4), Vector2i.ZERO], 1: [Vector2i(3, 5), Vector2i(-8, 0)], 2: [Vector2i(3, 6), Vector2i(-8, 0)]},
		},
	},
	# Side on to the right and left, then front and back.
	"mini/Mammoth.png": {"walk": [0, 1, 2, 3], "rows": {"right": 0, "left": 1, "down": 2, "up": 3}, "attack": [1, 2]},
	# Three walking rows (down, up, right) and four of attacks after them.
	"mini/Minotaur.png": {
		"walk": [0, 1, 2, 3], "rows": {"down": 0, "up": 1, "right": 2}, "mirror": {"left": "right"},
		"attack_rows": {"down": 3, "up": 4, "right": 5, "left": 6}, "windup": [0, 1, 2], "attack": [3, 4, 5],
	},
	# Stand, rise and two steps.
	"mini/MagePurple.png": {"walk": [1, 2, 1, 3]},
	"mini/GiantCrab.png": {"walk": [0, 1, 2], "rows": {"down": 0, "up": 1, "left": 2, "right": 3}},
	# The whole hop, not cut off at the top of it.
	"mini/KingSlimeBlue.png": {"walk": [0, 1, 2, 3, 4, 5], "level": false},
	"mini/RedDragon.png": _DRAGON,
	"mini/WhiteDragon.png": _DRAGON,
	"mini/YellowDragon.png": _DRAGON,
	"mini/Necromancer.png": {"attack_rows": _CASTER_ATTACKS},
	"mini/BowmanRed.png": {"attack_rows": _CASTER_ATTACKS, "attack": [1, 2]},
	# Two takes of each swing: down 4-5, up 6-7, right 8-9, left 10-11.
	"mini/AssasinRed.png": {"attack_rows": {"down": 4, "up": 6, "right": 8, "left": 10}},
	# From behind, its three-quarter back (PIX-606): Shade's straight back
	# view is a plain grey hide with no leg, tail or eye, and Old Greymaw at
	# twice the size, biting a hero north of it, was a featureless slab.
	"beasts/Gray-Wolf-32x32.png": {"rows": {"down": 0, "right": 2, "up": 3, "left": 6}},
}

## How each role strikes with no weapon in hand: blades swing, casters cast,
## rangers draw.
const ROLE_ATTACKS := {
	"warrior": "sword", "paladin": "sword", "rogue": "sword", "cleric": "staff",
	"mage": "staff", "necromancer": "staff", "ranger": "bow",
}
## The attack a worn weapon swings (PIX-172), by its catalog sprite: blades,
## daggers and heads swing (Shade's throw columns draw no weapon, so a dagger
## slashes), bows draw, staves and wands cast. Bare hands keep the role's own.
const WEAPON_ATTACKS := {
	"sword": "sword", "axe": "sword", "hammer": "sword", "dagger": "sword",
	"bow": "bow", "staff": "staff", "wand": "staff",
}
## A head is measured on the figure's top rows, whatever it holds out at its
## side (Ink).
const HEAD_ROWS := 7
## Everyone who talks has a sheet of their own by our hand, by their sprite id
## (assets/world/folk/). The two who aren't people are Shade's cat and dog,
## retouched (RESTYLED) and drawn at the farm animals' size (Herd.SCALE).
const PETS := {
	"cat": {"sheet": "beasts/Orange-Cat-32x32.png", "family": "beast", "scale": 2.0 / 3.0},
	"dog": {"sheet": "beasts/Blonde-Dog-32x32.png", "family": "beast", "scale": 2.0 / 3.0},
}
## Who stands in for a sprite nobody drew.
const ANYONE := "ivo"

## The grey wolf's coat, light to dark, its outline left dark: a spec's `dye`
## is the middle of the ramp drawn in its place.
const COAT := ["8c8c8c", "808080", "626262", "454545", "252525"]

## Sheets retouched as they load (PIX-393: Tom found the dog didn't match
## ninth-jedi's farm animals, chunky, flat and outlined in black beside
## Shade's finer, softly shaded fur): the tones each merges, its own hex to
## another of its own, and an OUTLINE round every frame (restyle). Wherever
## the sheet is drawn: the town, a cutscene, a portrait.
const RESTYLED := {
	# Its coat's mid into its light, a clean blonde; its two browns as one shade.
	"beasts/Blonde-Dog-32x32.png": {"dd993a": "f7bd4a", "5b411f": "976523"},
	# Its yellow and its brown into its orange; its darkest brown the shade.
	"beasts/Orange-Cat-32x32.png": {"dca93b": "bd7a2a", "8e5b2a": "bd7a2a"},
}
## The farm animals' outline, sampled once from ninth-jedi's frames.
const OUTLINE := Color.BLACK

## The bestiary by monster id: the closest creature Shade drew, tinted where
## one sheet stands in for a kin (bone knights, ghosts, shades). Every kind
## is drawn at its sheet's 1x on the art's grid (PIX-314: a troll, a king
## slime or a dragon grown by a fraction drew its pixels uneven, fatter than
## everything round it); a kind drawn bigger would say so as a whole
## `scale`, and a boss is grown a whole size more (Enemy.drawn_size).
const MONSTERS := {
	"slime": {"sheet": "characters/Slime.png", "family": "strip"},
	"goblin": {"sheet": "characters/aligned/Orc-Peon-Red.png", "family": "puny", "attack": "sword"},
	"orc": {"sheet": "characters/aligned/Orc-Grunt.png", "family": "puny", "attack": "sword"},
	"troll": {"sheet": "mini/Minotaur.png", "family": "mini"},
	"wolf": {"sheet": "beasts/Gray-Wolf-32x32.png", "family": "beast"},
	"skeleton": {"sheet": "mini/Skeleton-Soldier.png", "family": "mini"},
	"boneknight": {"sheet": "mini/Skeleton-Soldier.png", "family": "mini", "tint": Color(0.7, 0.72, 0.85)},
	"ghost": {"sheet": "mini/Yeti.png", "family": "mini", "tint": Color(0.75, 0.9, 1.0, 0.72)},
	"shade": {"sheet": "mini/Wendigo.png", "family": "mini", "tint": Color(0.45, 0.38, 0.6)},
	"golem": {"sheet": "mini/Mammoth.png", "family": "mini", "tint": Color(0.75, 0.75, 0.72)},
	"imp": {"sheet": "mini/RedDemon.png", "family": "mini"},
	"wyvern": {"sheet": "mini/YellowDragon.png", "family": "mini", "frame": 32},
	"dragon": {"sheet": "mini/RedDragon.png", "family": "mini", "frame": 32},
	"mimic": {"sheet": "beasts/Purple-Spider-32x32.png", "family": "beast"},
	# Saltmere's coast (PIX-165): Mini World's crabs, smugglers and a slime king.
	"crab": {"sheet": "mini/GiantCrab.png", "family": "mini"},
	"pirate": {"sheet": "mini/PirateGrunt.png", "family": "mini"},
	"pirate_gunner": {"sheet": "mini/PirateGunner.png", "family": "mini"},
	"pirate_captain": {"sheet": "mini/PirateCaptain.png", "family": "mini"},
	"king_slime": {"sheet": "mini/KingSlimeBlue.png", "family": "mini"},
	# The Blackiron shafts (PIX-167).
	"goblin_digger": {"sheet": "mini/ClubGoblin.png", "family": "mini"},
	"goblin_spear": {"sheet": "mini/SpearGoblin.png", "family": "mini"},
	"iron_demon": {"sheet": "mini/ArmouredRedDemon.png", "family": "mini"},
	# Greyhold (PIX-168): turncoats in the red cloaks, and the fort's dead
	# garrison, the same cyan as the living guard, gone pale.
	"turncoat": {"sheet": "mini/SwordsmanRed.png", "family": "mini"},
	"turncoat_bowman": {"sheet": "mini/BowmanRed.png", "family": "mini"},
	"cutthroat": {"sheet": "mini/AssasinRed.png", "family": "mini"},
	"hollow_guard": {"sheet": "mini/SwordsmanCyan.png", "family": "mini", "tint": Color(0.72, 0.88, 1.0, 0.78)},
	# The Frostgate pass (PIX-169): Mini World's frostborn as themselves, a
	# wolf gone white (its coat dyed, PIX-669: a tint over the grey sheet
	# left it near black), and the white dragon as a frost drake.
	"frost_wolf": {"sheet": "beasts/Gray-Wolf-32x32.png", "family": "beast", "dye": "9fb8d4"},
	"yeti": {"sheet": "mini/Yeti.png", "family": "mini"},
	"wendigo": {"sheet": "mini/Wendigo.png", "family": "mini"},
	"frost_mammoth": {"sheet": "mini/Mammoth.png", "family": "mini"},
	"frost_drake": {"sheet": "mini/WhiteDragon.png", "family": "mini", "frame": 32},
}

static var _frames_cache := {}


static func path(sheet: String) -> String:
	return "res://assets/puny/" + sheet


## The hero as dressed: plain clothes under whatever is worn (`worn`: slot ->
## item id, HeroArt), and the blow of the weapon in hand (PIX-172), else their
## role's own.
static func dressed(role_id: String, worn: Dictionary) -> Dictionary:
	var weapon := Catalog.item(worn.get("weapon", ""))
	return {
		"sheet": "hero/" + HeroArt.key(worn), "family": FigureArt.FAMILY, "worn": worn,
		"attack": WEAPON_ATTACKS.get(weapon.get("sprite", ""), ROLE_ATTACKS.get(role_id, "sword")),
	}


## The hero in plain clothes (PIX-242): everyone starts a courier, whatever
## their role.
static func plain(role_id: String) -> Dictionary:
	return dressed(role_id, {})


## An item's colour from the catalogue ("tint"), or `fallback` without one.
static func tint_of(item: Dictionary, fallback: Color) -> Color:
	if not item.has("tint"):
		return fallback
	var shade: Array = item["tint"]
	return Color(float(shade[0]), float(shade[1]), float(shade[2]))


## A colour's ramp, light to dark, for recolouring Shade's ramps over it.
static func _ramp(tint: Color, steps: int) -> Array[Color]:
	var out: Array[Color] = []
	for i in steps:
		var amount := 0.22 - 0.5 * float(i) / maxf(1.0, steps - 1)
		out.append(tint.lightened(amount) if amount > 0.0 else tint.darkened(-amount))
	return out


static func villager(sprite: String) -> Dictionary:
	if PETS.has(sprite):
		return PETS[sprite]
	return {"sheet": "folk/" + (sprite if drawn(sprite) else ANYONE), "family": FigureArt.FAMILY}


## Whether `sprite` is a look of its own.
static func drawn(sprite: String) -> bool:
	return PETS.has(sprite) or FigureArt.table("folk/folk.json").has(sprite)


## What a spec looks like, as one string: two looks are the same only where
## they draw the same.
static func look_of(spec: Dictionary) -> String:
	return "%s|%s%s" % [spec["sheet"], spec.get("dye", ""), "|small" if spec.get("small", false) else ""]


## `tones` (hex, light to dark) and the ramp of `tint` drawn in their place,
## as 0xRRGGBB, for `dyed`.
static func swap_of(tones: Array, tint: Color) -> Dictionary:
	var out := {}
	var ramp := _ramp(tint, tones.size())
	for i in tones.size():
		out[Color(tones[i]).to_rgba32() >> 8] = ramp[i].to_rgba32() >> 8
	return out


## `image`, a sheet of `size` px frames, with the tones of `swap` for others.
## Only each figure's bytes are looked at: once a session, 3-10 ms a sheet.
static func dyed(image: Image, size: int, swap: Dictionary) -> Image:
	var out := image.duplicate() as Image
	out.convert(Image.FORMAT_RGBA8)
	var width := out.get_width()
	var data := out.get_data()
	for top in range(0, out.get_height(), size):
		for left in range(0, width, size):
			var used := out.get_region(Rect2i(left, top, size, size)).get_used_rect()
			for y in range(top + used.position.y, top + used.end.y):
				for at in range((y * width + left + used.position.x) * 4, (y * width + left + used.end.x) * 4, 4):
					if data[at + 3] == 0:
						continue
					var into: int = swap.get((data[at] << 16) | (data[at + 1] << 8) | data[at + 2], -1)
					if into >= 0:
						data[at] = into >> 16
						data[at + 1] = (into >> 8) & 0xff
						data[at + 2] = into & 0xff
	return Image.create_from_data(width, out.get_height(), false, Image.FORMAT_RGBA8, data)


static func monster(id: String) -> Dictionary:
	return MONSTERS.get(id, MONSTERS["slime"])


## `spec` at half its size (PIX-489: the two a slain slime bursts into): its
## sheet with every other pixel kept, so the small one's pixels are the
## world's own, whole and square, as a sprite scaled by half never is.
static func small(spec: Dictionary) -> Dictionary:
	return spec.merged({"small": true, "frame": frame_size(spec) / 2}, true)


static func frame_size(spec: Dictionary) -> int:
	if FigureArt.ours(spec):
		return FigureArt.cell(spec).x
	return int(spec.get("frame", FAMILIES[spec["family"]]["frame"]))


## A spec's whole sheet: ours, or the drawn one's, retouched (RESTYLED) or
## dyed (the frost wolf's COAT).
static func sheet_texture(spec: Dictionary) -> Texture2D:
	if FigureArt.ours(spec):
		return FigureArt.texture(spec)
	var drawn: Texture2D = load(path(spec["sheet"]))
	if spec.get("small", false):
		var half := drawn.get_image().duplicate() as Image
		half.decompress()
		half.resize(half.get_width() / 2, half.get_height() / 2, Image.INTERPOLATE_NEAREST)
		return ImageTexture.create_from_image(half)
	if RESTYLED.has(spec["sheet"]):
		return ImageTexture.create_from_image(restyle(drawn.get_image(), frame_size(spec), RESTYLED[spec["sheet"]]))
	if spec.has("dye"):
		return ImageTexture.create_from_image(dyed(drawn.get_image(), frame_size(spec), swap_of(COAT, Color(spec["dye"]))))
	return drawn


## `image`, a sheet of `size` px frames, retouched (RESTYLED): each opaque
## tone `merge` names (hex to hex) drawn as the one it maps to, then OUTLINE
## on every clear pixel beside an opaque one in its own frame, so an outline
## never spills into the next frame. The sheet keeps its size: its figures
## must leave their frames' edges clear (test_puny_art). Only each figure
## and the pixel round it are looked at: once a session, a sheet ~10 ms.
static func restyle(image: Image, size: int, merge: Dictionary) -> Image:
	var out := image.duplicate() as Image
	out.convert(Image.FORMAT_RGBA8)
	for top in range(0, image.get_height(), size):
		for left in range(0, image.get_width(), size):
			var frame := Rect2i(left, top, size, size)
			var used := image.get_region(frame).get_used_rect()
			if not used.has_area():
				continue
			var near := Rect2i(used.position + frame.position, used.size).grow(1).intersection(frame)
			for y in range(near.position.y, near.end.y):
				for x in range(near.position.x, near.end.x):
					var colour := image.get_pixel(x, y)
					if colour.a > 0.0:
						var hex := colour.to_html(false)
						if merge.has(hex):
							out.set_pixel(x, y, Color(merge[hex]))
						continue
					for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
						if frame.has_point(Vector2i(x, y) + side) and image.get_pixelv(Vector2i(x, y) + side).a > 0.0:
							out.set_pixel(x, y, OUTLINE)
							break
	return out


## SpriteFrames with "<anim>_<dir>" animations (or "<anim>" for strips) for a
## spec; cached per sheet so a pack of twelve shares one set of frames.
static func frames(spec: Dictionary) -> SpriteFrames:
	var key: String = "%s|%s|%d" % [look_of(spec), spec["family"], frame_size(spec)]
	if _frames_cache.has(key):
		return _frames_cache[key]
	if FigureArt.ours(spec):
		var drawn := sheet_texture(spec)
		_frames_cache[key] = FigureArt.cut(drawn, _mirrored(drawn), FigureArt.about(spec["sheet"]))
		return _frames_cache[key]
	var family: Dictionary = FAMILIES[spec["family"]]
	var layout: Dictionary = LAYOUTS.get(spec["sheet"], {})
	var size := frame_size(spec)
	var texture := sheet_texture(spec)
	var columns := texture.get_width() / size
	var sheet := SpriteFrames.new()
	sheet.remove_animation("default")
	# Every family's actions as [columns, fps, loop], the walk from WALKS.
	var anims := {}
	for anim: String in family["anims"]:
		var def: Array = family["anims"][anim]
		var own: Array = layout.get(anim, range(def[0], def[0] + def[1]))
		anims[anim] = [own, float(def[2]) * own.size() / float(def[1]), def[3]]
	var walk := walk_of(spec)
	anims["walk"] = [walk["cycle"], walk["fps"], true]
	var rows: Dictionary = layout.get("rows", family.get("rows", {}))
	var mirror: Dictionary = layout.get("mirror", {})
	for anim: String in anims:
		var def: Array = anims[anim]
		var drawn: Array = (def[0] as Array).filter(func(column: int) -> bool: return column < columns)
		if spec["family"] == "strip":
			_add(sheet, anim, texture, size, 0, drawn, def[1], def[2])
			continue
		for dir: String in DIRS:
			# A sheet's own attack rows are drawn every way; its other rows
			# borrow the mirrored side where Shade drew one.
			var attacks: bool = anim in ["windup", "attack"]
			var own_attack: bool = attacks and layout.has("attack_rows")
			var flipped: bool = mirror.has(dir) and not own_attack
			var row: int = int(rows.get(mirror[dir] if flipped else dir, -1))
			if own_attack:
				row = int(layout["attack_rows"].get(dir, -1))
			elif attacks and row >= 0 and family.has("attack_row_offset"):
				row += int(family["attack_row_offset"])
			if row < 0 or (row + 1) * size > texture.get_height():
				continue
			_add(sheet, "%s_%s" % [anim, dir], _mirrored(texture) if flipped else texture, size, row, drawn, def[1], def[2], flipped, layout.get("cells", {}).get(dir, {}) if attacks else {})
		# The ways between the four, where the family draws them: only the
		# walk and the stand (a swing, a hurt, a fall face one of the four).
		if anim in BETWEEN_ANIMS and not layout.has("rows"):
			var between: Dictionary = family.get("between", {})
			for dir: String in between:
				if (int(between[dir]) + 1) * size <= texture.get_height():
					_add(sheet, "%s_%s" % [anim, dir], texture, size, int(between[dir]), drawn, def[1], def[2])
	_frames_cache[key] = sheet
	return sheet


## How `spec`'s sheet walks (WALKS, its LAYOUTS entry over its family's):
## cycle, fps, stride (at the sheet's 1x, its frame size counted) and level.
static func walk_of(spec: Dictionary) -> Dictionary:
	if FigureArt.ours(spec):
		return FigureArt.walk_of(spec)
	var walk: Dictionary = WALKS[spec["family"]].duplicate()
	var layout: Dictionary = LAYOUTS.get(spec["sheet"], {})
	if layout.has("walk"):
		walk["cycle"] = layout["walk"]
	walk["level"] = layout.get("level", walk["level"])
	# A dragon's 32 px cells in a 16 px family stride twice as far.
	walk["stride"] = float(walk["stride"]) * frame_size(spec) / float(FAMILIES[spec["family"]]["frame"])
	return walk


static var _flipped := {}


## A sheet mirrored left to right, for the directions Shade drew one side of.
static func _mirrored(texture: Texture2D) -> Texture2D:
	if not _flipped.has(texture):
		# A copy: headless, get_image hands back the texture's own image,
		# and flipping that would turn the sheet itself round.
		var image := texture.get_image().duplicate() as Image
		image.flip_x()
		_flipped[texture] = ImageTexture.create_from_image(image)
	return _flipped[texture]


## One animation from `row`'s `columns`, or from its sheet's own `cells`
## (LAYOUTS): a frame drawn past its cell has as much clear room on the other
## side (the atlas's margin), so the body stays where the other frames' is.
static func _add(sheet: SpriteFrames, anim: String, texture: Texture2D, size: int, row: int, columns: Array, fps: float, loop: bool, flipped := false, cells := {}) -> void:
	sheet.add_animation(anim)
	sheet.set_animation_speed(anim, fps)
	sheet.set_animation_loop(anim, loop)
	for column: int in columns:
		var atlas := AtlasTexture.new()
		atlas.atlas = texture
		# A mirrored sheet holds column c at the far end.
		var x: int = texture.get_width() - (column + 1) * size if flipped else column * size
		atlas.region = Rect2(x, row * size, size, size)
		if cells.has(column):
			var past: Vector2i = cells[column][1]
			atlas.region = Rect2(cells[column][0] * size + past.mini(0), Vector2i(size, size) + past.abs())
			atlas.margin = Rect2(past.maxi(0), past.abs())
		sheet.add_frame(anim, atlas)


## How far above the walk's lowest frame each frame of `anim` stands (its
## feet's last row, from the art): the cycle's rise, its bob. Read once per
## animation and kept on the frames.
static func rises(sheet: SpriteFrames, anim: String) -> PackedInt32Array:
	var meta := StringName("rise_" + anim)
	if sheet.has_meta(meta):
		return sheet.get_meta(meta)
	var images := {}
	var feet := PackedInt32Array()
	for i in sheet.get_frame_count(anim):
		var frame := sheet.get_frame_texture(anim, i) as AtlasTexture
		if frame == null:
			feet.append(0)
			continue
		if not images.has(frame.atlas):
			images[frame.atlas] = frame.atlas.get_image()
		var used := (images[frame.atlas] as Image).get_region(Rect2i(frame.region)).get_used_rect()
		feet.append(used.end.y)
	var lowest := 0
	for bottom in feet:
		lowest = maxi(lowest, bottom)
	var out := PackedInt32Array()
	for bottom in feet:
		out.append(lowest - bottom)
	sheet.set_meta(meta, out)
	return out


## The speed_scale for a walk crossing a screen outside the world at `pace`
## px a second, drawn at `scale`: a figure on the title or the rank-up steps
## with the ground it covers too (within Gait's limits).
static func walk_speed_scale(spec: Dictionary, pace: float, scale := 1.0) -> float:
	var walk := walk_of(spec)
	var fps := clampf(pace / (float(walk["stride"]) * scale), Gait.MIN_FPS, Gait.MAX_FPS)
	return fps / float(walk["fps"])


## The animation to play for `anim` facing `dir`, falling back to walking and
## idling when a sheet doesn't draw that action.
static func pick(sheet: SpriteFrames, anim: String, dir: String) -> String:
	for candidate: String in ["%s_%s" % [anim, dir], anim, "walk_%s" % dir, "idle_%s" % dir, "walk", "idle"]:
		if sheet.has_animation(candidate):
			return candidate
	return sheet.get_animation_names()[0]


## How far to lift a sprite so its feet stand on the node: Shade's figures sit
## low in their cells (about 3/4 down in 32px cells, at the bottom of 16px ones).
static func lift(spec: Dictionary) -> float:
	if FigureArt.ours(spec):
		return FigureArt.lift(spec)
	return -4.0 if frame_size(spec) == 32 else -3.0


## From a sprite's middle down to its feet, which a squash keeps where they
## stand.
static func feet(spec: Dictionary) -> float:
	return FigureArt.feet(spec) if FigureArt.ours(spec) else Juice.FEET

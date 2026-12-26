class_name AshRuins
extends MapLayer
## areas: travel field night +overworld*
## The Ash Fields' burnt farms (PIX-397, step 2; PIX-521), five of them, each
## where it stood (STEADS, by hand) and each somebody's: the ones whose
## keepsakes lie at their doors (Quests.keepsakes). A farm is drawn whole
## (tools/hand/steads.py): its stones, its chimney over a cold hearth, what
## stands of its frame, and one thing that says who lived there. It comes in
## four pictures, what lies and what stands on each of its three rows, so a
## hero walks in among them and is seen through them. Round it a cart
## loaded and left, a dead orchard in its rows and a paddock's fence, fallen
## in places.
## Where the land heals round a lit ember lamp (Lamps, the Post's
## waystations) an orchard mends with it, tree by tree on the healed cells: a
## young tree where a dead one stood. The houses, carts and fences lie past
## the widest ring's reach, so a farm comes back with the lamp its story
## names (`found`'s `lamp`), the day that lamp's ground is whole: grass
## through the floor, ivy up the chimney, flowers in the hearth, a nest on a
## stud, its dead apple trees in blossom, and the ash round it green again
## (`greened`). Its keepsake home as well, what its line says (`remembers`)
## is there to be seen: a sign, a horseshoe, a pot, herbs, a boot.
## What stands blocks open ground only, never a road, a portal, a pack's
## home, a chest or a way (Hamlet.fits, piece by piece in order: no way
## closed), and keeps clear of every waystation's and signpost's cell
## (test_ash_ruins); what lies flat blocks nothing. The field decor and a
## day's patch are lifted off a stead's cells, and any rock round its frame,
## so a stead is the same whatever the field grew, every day. The map is
## untouched.

const MAP := "overworld"
## Each stead: whose farm it is (its pictures' name); its house's frame (the
## rect its walls ring) open at its `door` and fallen at its `fallen` cells;
## what stands on its floor (`rubble`, never beside a fallen wall: it would
## cut the ground round it in two, Hamlet.fits); its `chimney` in the back
## wall and the two corner `posts` standing tall (cells of its walls that
## stand); the floor cell an ember is alive on under its fallen `beam`; its
## cart's left cell; its orchard (a dead tree every other cell of the rect,
## row and column: `trees`, each one's look); its paddock's fence (a rect a
## cell thick) and the gaps where it fell.
const STEADS: Array[Dictionary] = [
	# West, its cart left past its orchard.
	{"farm": "bram", "frame": Rect2i(4, 22, 4, 3), "door": Vector2i(5, 24), "fallen": [Vector2i(4, 22)], "rubble": [Vector2i(6, 23)],
		"chimney": Vector2i(6, 22), "posts": [Vector2i(7, 22), Vector2i(4, 24)], "beam": Vector2i(5, 23),
		"cart": Vector2i(16, 24), "orchard": Rect2i(10, 21, 5, 5), "trees": ["a", "split", "b", "c", "ladder", "d", "b", "a", "down"], "paddock": Rect2i(2, 26, 8, 1), "gaps": [Vector2i(5, 26), Vector2i(8, 26)]},
	# Below Blackiron's waystation: its orchard half in the lamp's ring.
	{"farm": "hilda", "frame": Rect2i(31, 22, 4, 3), "door": Vector2i(32, 24), "fallen": [Vector2i(31, 22)], "rubble": [Vector2i(33, 23)],
		"chimney": Vector2i(33, 22), "posts": [Vector2i(34, 22), Vector2i(31, 24)], "beam": Vector2i(32, 23),
		"cart": Vector2i(35, 23), "orchard": Rect2i(22, 22, 7, 3), "trees": ["d", "a", "down", "b", "c", "swing", "a", "d"], "paddock": Rect2i(30, 26, 7, 1), "gaps": [Vector2i(33, 26)]},
	# Between the roads north of the Ash's middle, its paddock by the road.
	{"farm": "sela", "frame": Rect2i(33, 13, 5, 3), "door": Vector2i(35, 15), "fallen": [Vector2i(37, 13), Vector2i(37, 14)], "rubble": [Vector2i(34, 14)],
		"chimney": Vector2i(35, 13), "posts": [Vector2i(33, 13), Vector2i(37, 15)], "beam": Vector2i(35, 14),
		"cart": Vector2i(39, 16), "orchard": Rect2i(25, 13, 5, 3), "trees": ["b", "d", "split", "a", "swing", "c"], "paddock": Rect2i(38, 12, 6, 1), "gaps": [Vector2i(40, 12), Vector2i(41, 12)]},
	# Below Greyhold's waystation: its orchard in the lamp's ring.
	{"farm": "vex", "frame": Rect2i(53, 17, 4, 3), "door": Vector2i(54, 19), "fallen": [Vector2i(53, 17)], "rubble": [Vector2i(55, 18)],
		"chimney": Vector2i(55, 17), "posts": [Vector2i(56, 17), Vector2i(53, 19)], "beam": Vector2i(54, 18),
		"cart": Vector2i(57, 20), "orchard": Rect2i(60, 17, 7, 3), "trees": ["c", "ladder", "a", "d", "b", "a", "split", "down"], "paddock": Rect2i(52, 22, 5, 1), "gaps": [Vector2i(54, 22)]},
	# East, toward Greyhold's road out.
	{"farm": "ana", "frame": Rect2i(70, 21, 4, 3), "door": Vector2i(71, 23), "fallen": [Vector2i(70, 21)], "rubble": [Vector2i(72, 22)],
		"chimney": Vector2i(72, 21), "posts": [Vector2i(73, 21), Vector2i(70, 23)], "beam": Vector2i(71, 22),
		"cart": Vector2i(75, 24), "orchard": Rect2i(76, 19, 5, 5), "trees": ["swing", "b", "a", "d", "down", "c", "a", "split", "b"], "paddock": Rect2i(68, 25, 8, 1), "gaps": [Vector2i(71, 25), Vector2i(74, 25)]},
]
## Their pictures (WorldArt's), a farm's by its name and one of these, by the
## row it stands on; `GREEN` after any of them once it has come back.
const FAMILY := "steads"
const ROWS := ["back", "mid", "front"]
const GREEN := "_green"
## How far the last of the fire in a floor glows at night, and how bright.
const COALS_GLOW := 13
const COALS_PEAK := 0.36
## How high its chimney and its corner posts stand, for the shadows they cast.
const CHIMNEY_TALL := 48.0
const POST_TALL := 28.0
## A paddock's fence, a post a cell, and its rails where they lie.
const RAILS := ["rail_a", "rail_b", "rail_c", "rail_d"]
const DOWN := ["down_a", "down_b"]
## An orchard's dead trees by their looks (`trees`), and the young one that
## stands in one's place once its ground has healed (Woods.sprite).
const DEAD := "orchard_%s"
const YOUNG := ["sapling_2", "sapling_1", "apple"]
## Which of the cinders' spots the ember under a beam glows at
## (GroundDetail.VARIANTS).
const EMBER := 2
## How far round a farm come back the land heals with it, in cells; how many
## of them a bend of its line takes, and how far it swings.
const GREENED := 3
const GREENED_BENDS := 2.3
const GREENED_SWING := 5.0
## A find's glint at its door (PIX-457: the Vault's glint, dark most of its
## beats and five pixels at most, was lost unless zoomed): a pale star that
## stays lit at GLINT_AT in the door's cell, bigger than the Ash's cinders,
## its arms reaching GLINT_BEATS' pixels in turn, so it flares now and then.
const GLINT_BEATS := [2, 2, 2, 2, 2, 2, 2, 3, 3, 3]
const GLINT_FPS := 6.0
const GLINT_AT := Vector2i(8, 9)
const GLINT_WARM := Color("f8ac34")

static var _glint: SpriteFrames


## The steads on `map` as they're laid: a list of pieces, each {"kind":
## "floor" (a farm's picture, over its whole frame of `size`), "post" (a
## frame's wall, `tall` its corner posts, or a paddock's `fence`), "chimney"
## (in a frame's wall), "doorframe" (at its door, blocking nothing), "beam"
## (flat), "log" (what fell of a wall or a `fence`, flat), "rubble" (what
## stands on its floor), "cart", "tree" (its `look` dead and its `variant`
## young), "stead" (which of STEADS), "cell", "cells" it blocks, "mended"
## where the ground under it has healed (`healed`, MapView's; and `come_back`)},
## and "blocks", every cell blocked. `kept`: cells nothing may stand on
## (Hamlet.kept_on).
static func lay(map: MapData, kept: Dictionary, healed: Dictionary) -> Dictionary:
	var pieces: Array[Dictionary] = []
	var blocks: Array[Vector2i] = []
	var out := {"pieces": pieces, "blocks": blocks}
	if map.id != MAP:
		return out
	for i in STEADS.size():
		var stead := STEADS[i]
		var first := pieces.size()
		# The orchard, then the frame from beside its door round to its other
		# side (so each wall leaves the ground round it one until the door is
		# all that's open), then the cart, the rubble and the paddock.
		var orchard: Rect2i = stead["orchard"]
		var trees: Array = stead["trees"]
		for y in range(orchard.position.y, orchard.end.y, 2):
			for x in range(orchard.position.x, orchard.end.x, 2):
				var cell := Vector2i(x, y)
				_stand(map, kept, out, {"kind": "tree", "cell": cell, "look": trees[pieces.size() - first], "variant": absi(hash(cell)) % YOUNG.size()})
		var frame: Rect2i = stead["frame"]
		pieces.append({"kind": "floor", "cell": frame.position, "size": frame.size, "cells": [] as Array[Vector2i], "middle": frame.get_center()})
		var walls := ring(frame, stead["door"])
		for cell: Vector2i in walls:
			if cell in stead["fallen"]:
				_lie(map, kept, out, cell)
			elif cell == stead["chimney"]:
				_stand(map, kept, out, {"kind": "chimney", "cell": cell})
			else:
				_stand(map, kept, out, {"kind": "post", "cell": cell, "tall": cell in stead["posts"]})
		pieces.append({"kind": "doorframe", "cell": stead["door"], "cells": [] as Array[Vector2i]})
		pieces.append({"kind": "beam", "cell": stead["beam"], "cells": [] as Array[Vector2i]})
		var cart: Vector2i = stead["cart"]
		_stand(map, kept, out, {"kind": "cart", "cell": cart, "cells": [cart, cart + Vector2i.RIGHT] as Array[Vector2i]})
		for cell: Vector2i in stead["rubble"]:
			_stand(map, kept, out, {"kind": "rubble", "cell": cell})
		var paddock: Rect2i = stead["paddock"]
		for x in range(paddock.position.x, paddock.end.x):
			var cell := Vector2i(x, paddock.position.y)
			if cell in stead["gaps"]:
				_lie(map, kept, out, cell, true)
			else:
				_stand(map, kept, out, {"kind": "post", "cell": cell, "fence": true})
		for piece: Dictionary in pieces.slice(first):
			piece["stead"] = i
			piece["mended"] = healed.has(piece.get("middle", piece["cell"]))
			piece.erase("middle")
	return out


## A frame's walls round `rect`, from beside `door` round to its other side.
static func ring(rect: Rect2i, door: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for x in range(rect.position.x, rect.end.x):
		cells.append(Vector2i(x, rect.position.y))
	for y in range(rect.position.y + 1, rect.end.y):
		cells.append(Vector2i(rect.end.x - 1, y))
	for x in range(rect.end.x - 2, rect.position.x - 1, -1):
		cells.append(Vector2i(x, rect.end.y - 1))
	for y in range(rect.end.y - 2, rect.position.y, -1):
		cells.append(Vector2i(rect.position.x, y))
	var start := cells.find(door)
	return cells.slice(start + 1) + cells.slice(0, start)


## A piece standing on its cells, if it fits (Hamlet.fits: open ground,
## nothing kept, no way closed).
static func _stand(map: MapData, kept: Dictionary, out: Dictionary, piece: Dictionary) -> void:
	var cells: Array[Vector2i] = piece.get("cells", [piece["cell"]] as Array[Vector2i])
	if not Hamlet.fits(map, cells, kept, out["blocks"]):
		return
	piece["cells"] = cells
	out["pieces"].append(piece)
	out["blocks"].append_array(cells)


## What fell of a wall, or of a `fence`, lying flat on open ground.
static func _lie(map: MapData, kept: Dictionary, out: Dictionary, cell: Vector2i, fence := false) -> void:
	if map.is_walkable(cell) and not kept.has(cell) and not Hamlet.is_way(map.id, map.tile_at(cell)) and cell not in out["blocks"]:
		out["pieces"].append({"kind": "log", "cell": cell, "cells": [] as Array[Vector2i], "fence": fence})


## Every cell a stead may lay a piece on, to lift the field decor off: its
## orchard's trees, its frame's walls, its cart, its rubble and its fence.
static func cells_of(stead: Dictionary) -> Array[Vector2i]:
	var out := ring(stead["frame"], stead["door"])
	var orchard: Rect2i = stead["orchard"]
	for y in range(orchard.position.y, orchard.end.y, 2):
		for x in range(orchard.position.x, orchard.end.x, 2):
			out.append(Vector2i(x, y))
	var paddock: Rect2i = stead["paddock"]
	for x in range(paddock.position.x, paddock.end.x):
		out.append(Vector2i(x, paddock.position.y))
	out.append_array([stead["cart"], stead["cart"] + Vector2i.RIGHT])
	out.append_array(stead["rubble"])
	return out


# --- The layer ------------------------------------------------------------------

func plan(view: MapView, slices: Slicer) -> void:
	if view.data.id != MAP:
		return
	slices.add("plan_ash_ruins", func() -> void:
		# The field's decor lifted off the steads, and a day's patch dealt
		# there (as under a lantern, Waysides): what stands there is theirs,
		# the same every day.
		for stead: Dictionary in STEADS:
			for cell: Vector2i in cells_of(stead):
				view.bare[cell] = true
				view.patches.erase(cell)
				if view.solid_scatter.has(cell):
					view.solid_scatter.erase(cell)
					view.data.covered.erase(cell)
			# And what it grew round a frame: a bush hid the door, and a rock
			# beside a wall shut the ground round it, and the wall wasn't laid
			# (Hamlet.fits).
			var round_it: Rect2i = (stead["frame"] as Rect2i).grow(1)
			for y in range(round_it.position.y, round_it.end.y):
				for x in range(round_it.position.x, round_it.end.x):
					var cell := Vector2i(x, y)
					view.bare[cell] = true
					if view.solid_scatter.has(cell):
						view.solid_scatter.erase(cell)
						view.data.covered.erase(cell)
		var kept := Hamlet.kept_on(view.data, {})
		kept[view.arrival] = true
		var laid := lay(view.data, kept, view.healed)
		for cell: Vector2i in laid["blocks"]:
			view.data.covered[cell] = true
		for i in come_back(laid, Lamps.now(MAP), GameState.progression.quests):
			view.healed.merge(greened(view.data.grid, STEADS[i]))
		view.set_meta("ash_ruins", laid))


## The farms of `laid` that have come back: each whose lamp's ground is whole
## among `rings`; their dead trees with them, "in_leaf" (a young one stands
## only where the ground itself has healed). In `laid`'s "home", those whose
## keepsake is home too (`entries`). Which of STEADS came back.
static func come_back(laid: Dictionary, rings: Array[Dictionary], entries: Dictionary) -> Array[int]:
	var back: Array[int] = []
	laid["home"] = [] as Array[int]
	for piece: Dictionary in laid["pieces"]:
		var quest := Quests.keepsake_of(MAP, STEADS[piece["stead"]]["door"])
		if Quests.lamp_whole(quest, rings):
			piece["in_leaf"] = true
			piece["mended"] = piece["mended"] or piece["kind"] != "tree"
			if piece["kind"] == "floor":
				back.append(piece["stead"])
				if Quests.remembered(quest, entries, rings) != "":
					laid["home"].append(piece["stead"])
	return back


## The ash of `grid` round the farm `stead` once it has come back, healed as
## round a lamp (Lamps.LOOKS): flowers by its walls, its cart and its fence,
## then grass, then bare earth some GREENED cells off, on a line that wanders.
## Drawn only: no ring of a lamp's, so nothing shelters there.
static func greened(grid: Dictionary, stead: Dictionary) -> Dictionary:
	var out := {}
	var yard: Array[Rect2i] = [stead["frame"], stead["paddock"], Rect2i(stead["cart"], Vector2i(2, 1))]
	var land := yard[0].merge(yard[1]).merge(yard[2]).grow(GREENED + 2)
	for y in range(land.position.y, land.end.y):
		for x in range(land.position.x, land.end.x):
			var cell := Vector2i(x, y)
			if grid.get(cell, "") != "ash":
				continue
			var off := INF
			for rect in yard:
				off = minf(off, Vector2(cell - cell.clamp(rect.position, rect.end - Vector2i.ONE)).length())
			off += (DungeonLook.noise(cell / GREENED_BENDS, 397) - 0.5) * GREENED_SWING
			var grown := mini(GREENED + 1 - roundi(off), Lamps.FLOWERS)
			if grown > 0:
				out[cell] = Lamps.LOOKS[grown]
	return out


func build(view: MapView, slices: Slicer) -> void:
	if not view.has_meta("ash_ruins"):
		return
	var laid: Dictionary = view.get_meta("ash_ruins")
	slices.add("decor_ash_ruins", func() -> void:
		for piece: Dictionary in laid["pieces"]:
			_draw(view, piece, piece["stead"] in laid["home"])
		# A keepsake still waiting at a door (PIX-448) glints in its ash,
		# day and night, so the stead reads as worth a search: a glint, not
		# the keepsake lying as a pickup does, which would ask to be walked
		# over. On the door, the cell E meets.
		var lying := {}
		for stead: Dictionary in STEADS:
			if not Quests.keepsake_at(MAP, stead["door"], GameState.progression.quests).is_empty():
				var glint := AnimatedSprite2D.new()
				glint.sprite_frames = glint_frames()
				glint.centered = false
				glint.material = Lights.unshaded()
				glint.position = Vector2(stead["door"] * TILE)
				glint.add_to_group("decor")
				glint.play()
				view.ground.add_child(glint)
				lying[stead["door"]] = glint
		view.set_meta("keepsakes", lying))


## The keepsake at `cell` found (PIX-448): no longer lying in the ash.
static func take_keepsake(view: MapView, cell: Vector2i) -> void:
	var lying: Dictionary = view.get_meta("keepsakes", {})
	if lying.has(cell):
		lying[cell].queue_free()
		lying.erase(cell)


## One piece, burnt or come back, and its cells blocked. A frame's own are in
## the farm's picture (`_farm`): they block, cast and glow for it. `home`:
## its keepsake is.
static func _draw(view: MapView, piece: Dictionary, home := false) -> void:
	var cell: Vector2i = piece["cell"]
	var mended: bool = piece["mended"]
	var tail := GREEN if mended else ""
	var foot := Vector2(cell * TILE) + Vector2(TILE / 2.0, TILE)
	var h := absi(hash(Vector3i(cell.x, cell.y, 397)))
	match String(piece["kind"]):
		"floor":
			_farm(view, piece, home)
		"beam":
			if not mended:
				GroundDetail.place(view.ember_layer, cell, GroundDetail.coords("cinders", EMBER))
		"chimney":
			cast(view, foot, TILE - 4.0, CHIMNEY_TALL)
		"log":
			if piece["fence"]:
				_put(view, DOWN[h % DOWN.size()] + tail, foot, view.ground)
		"post":
			if piece.get("fence", false):
				_put(view, RAILS[h % RAILS.size()] + tail, foot, view.actors)
			elif piece["tall"]:
				cast(view, foot, 6.0, POST_TALL)
		"cart":
			_put(view, "cart_%s%s" % [STEADS[piece["stead"]]["farm"], tail], foot + Vector2(TILE / 2.0, 0), view.actors)
		"tree":
			# As it died, or its young one, a pixel or two off its row.
			var at := foot + Vector2(h % 3 - 1, -1)
			if mended:
				WoodsLayer.add_wood(view, YOUNG[piece["variant"]], at)
			else:
				# In leaf again, it moves in the wind again.
				var in_leaf: bool = piece.get("in_leaf", false)
				var dead := _put(view, DEAD % piece["look"] + (GREEN if in_leaf else ""), at, view.actors)
				dead.material = Woods.material("" if in_leaf else "still")
				dead.set_meta("trunk", Woods.TRUNK)
				var size := dead.texture.get_size() * WoodsLayer.CROWN_SHADOW
				cast(view, at, size.x, size.y)
	for taken: Vector2i in piece["cells"]:
		block(view, taken)


## The farm over the frame of the floor `piece`: what lies under the Ash's
## embers, its three rows each standing on its own, and `home`, what somebody
## has put there since.
static func _farm(view: MapView, piece: Dictionary, home: bool) -> void:
	var frame := Rect2i(piece["cell"], piece["size"])
	var farm: String = STEADS[piece["stead"]]["farm"]
	var tail := GREEN if piece["mended"] else ""
	var middle := (frame.position.x + frame.size.x / 2.0) * TILE
	var foot := func(row: int) -> Vector2: return Vector2(middle, (frame.position.y + row + 1) * TILE)
	var lies := _put(view, farm + "_floor" + tail, foot.call(2), view.ground)
	view.ground.move_child(lies, view.ember_layer.get_index())
	var said := WorldArt.about(FAMILY, farm + "_floor" + tail)
	if said.has("fire"):
		LightsLayer.add_halo(view, lies.position + lies.offset + Vector2(said["fire"][0], said["fire"][1]), COALS_GLOW, COALS_PEAK, Lights.EMBER)
	for row in ROWS.size():
		_put(view, "%s_%s%s" % [farm, ROWS[row], tail], foot.call(row), view.actors)
	if home:
		var token := WorldArt.about(FAMILY, farm + "_home")
		var stands := _put(view, farm + "_home", foot.call(int(token["row"])), view.actors)
		stands.offset += Vector2(token["off"][0], token["off"][1])


## `art` with its foot at `foot`, on the ground or standing among the actors, a
## hero behind it seen through it; what is alive of it alight in the dark.
static func _put(view: MapView, art: String, foot: Vector2, on: Node2D) -> Sprite2D:
	var sprite := WorldArt.sprite(FAMILY, art)
	sprite.position = foot
	sprite.add_to_group("decor")
	if on == view.actors:
		sprite.material = see_through_material()
	if WorldArt.about(FAMILY, art).has("shines"):
		var alive := WorldArt.sprite(FAMILY, art, true)
		alive.material = Lights.unshaded()
		alive.visible = false
		sprite.add_child(alive)
		view.night_glows.append(alive)
	on.add_child(sprite)
	return sprite


## A find's glint (GLINT_BEATS), a cell's frames: its middle pale, its arms
## gold, their tips warm and half lit, and its heart's corners half lit so
## it reads as a light, not a thin cross. Made once.
static func glint_frames() -> SpriteFrames:
	if _glint == null:
		_glint = SpriteFrames.new()
		_glint.set_animation_speed("default", GLINT_FPS)
		for reach: int in GLINT_BEATS:
			var image := Image.create(TILE, TILE, false, Image.FORMAT_RGBA8)
			for corner: Vector2i in [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)]:
				image.set_pixelv(GLINT_AT + corner, Color(GLINT_WARM, 0.5))
			image.set_pixelv(GLINT_AT, HamletArt.GLINT)
			for way: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				for step in range(1, reach + 1):
					image.set_pixelv(GLINT_AT + way * step, HamletArt.GLINT_RAY if step < reach else Color(GLINT_WARM, 0.6))
			_glint.add_frame("default", ImageTexture.create_from_image(image))
	return _glint


## What the harness reports (ashruins=): the pieces laid by kind, and how
## many stand mended: floors 5 posts 62 chimneys 5 doorframes 5 beams 5
## trees 40 carts 5 rubble 5 logs 14 mended 0.
static func describe(view: MapView) -> String:
	if view == null or not view.has_meta("ash_ruins"):
		return ""
	var counts := {"floor": 0, "post": 0, "chimney": 0, "doorframe": 0, "beam": 0, "tree": 0, "cart": 0, "rubble": 0, "log": 0}
	var mended := 0
	for piece: Dictionary in view.get_meta("ash_ruins")["pieces"]:
		counts[piece["kind"]] += 1
		mended += 1 if piece["mended"] else 0
	return "floors %d posts %d chimneys %d doorframes %d beams %d trees %d carts %d rubble %d logs %d mended %d" % [
		counts["floor"], counts["post"], counts["chimney"], counts["doorframe"], counts["beam"], counts["tree"], counts["cart"], counts["rubble"], counts["log"], mended]

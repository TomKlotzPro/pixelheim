class_name HouseArt
## areas: town field travel night +town-age* +saltmere* +blackiron* +greyhold* +frostgate* +mountain_road*
## The houses of the world, each one picture of our own standing on its foot:
## which picture stands at which door, and how it stands there. They were rows
## of a pack's tiles, the same cottage under another roof from one end of the
## Reach to the other; now a house is somebody's, and a place is known by one
## of its roofs. Drawn by tools/hand (WorldArt): the town's trades, its homes
## with the fire's ruins and the frames of what is being built, and the
## settlements beyond.
##
## A house is still its map's cluster of roof cells (MapHouses.houses): that is
## what blocks, whole but for its door, and its picture stands on the middle of
## it, as wide, its door on its door. What is said of each: how many "cells" it
## stands on, its "door", its "chimneys" (where smoke leaves), the flame of the
## lantern by its door ("lamp"), those hung all over it ("lamps"), where its
## board hangs ("sign"), what the wind moves ("sway"), whether its owner's
## "arms" are over the door.

const TILE := MapView.TILE
const FAMILIES := ["houses_town", "houses_grown", "houses_homes", "houses_sites", "houses_hubs", "houses_hero", "houses_castle", "houses_pets", "houses_bank", "houses_quarter", "isle_gulls", "isle_pirates", Rampart.FAMILY]
## Which picture stands at each door, by map.
const STANDS := {
	"town": {
		Yards.INN: "inn", Yards.HALL: "hall", Yards.FORGE: "smith", Yards.ODO: "shop", Yards.VEX: "alchemist",
		Yards.MAREN: "home_moss", Yards.UPPER: "home_tile", Yards.LANE_WEST: "home_tile_west", Yards.HOME: "home_wide",
		Yards.LANE_EAST: "cottage_moss", Yards.FARM: "farmhouse", Yards.THATCH: "cottage_thatch", Yards.MOSS: "cottage_east",
		Yards.SLATE: "barn", Yards.FENN: "lawn_house", Yards.WEST: "blue_house", Yards.STEAD: "crimson_house", Yards.PETS: "pet_shop",
		Yards.BANK: "town_bank",
		# The new quarter, over the river.
		Vector2i(89, 18): "guildhall", Vector2i(103, 18): "playhouse", Vector2i(88, 29): "bakery", Vector2i(102, 29): "tall_house_red",
		Vector2i(89, 9): "counting_house", Vector2i(103, 9): "bathhouse", Vector2i(88, 38): "tall_house_blue", Vector2i(102, 38): "tall_house_green",
	},
	"saltmere": {Vector2i(37, 14): "salt_big", Vector2i(22, 14): "salt_long", Vector2i(44, 14): "salt_small"},
	"blackiron": {Vector2i(7, 15): "iron_small", Vector2i(19, 15): "iron_long", Vector2i(32, 25): "iron_thatch"},
	"greyhold": {
		Vector2i(37, 12): "keep", Vector2i(30, 7): "guard_a", Vector2i(45, 7): "guard_b",
		Vector2i(40, 22): "grey_house", Vector2i(12, 23): "grey_house_b",
	},
	"frostgate": {Vector2i(27, 6): "observatory", Vector2i(10, 38): "frost_house", Vector2i(17, 38): "frost_hut"},
	"mountain_road": {Vector2i(17, 5): "morvax_forge"},
}
## The house on the hero's plot from the street, by the size of their own
## (Town.house_tier, 0 while it is for sale): once it is the castle, up the
## hill, the village's school (School).
const OWN := ["home_wide", "home_wide", "home_cottage", "home_manor", "home_school"]
## The burnt houses that kept something of their own, by their door; the
## others are a ruin of their size.
const BURNT := {Yards.VEX: "alchemist_burnt"}
## What a shop's picture is called once it has its wing.
const GROWN := "_grown"
## What the hubs raise as their roads fill (Hubs, Hamlet's dressing), and how
## many cells wide the ground each blocks is: Saltmere's lighthouse, Gunnar's
## lodge; and the guardhouse Pixelheim finds for its guard (Yards).
const HUBS := {"lighthouse_dark": 2, "lighthouse_mended": 2, "lighthouse_lit": 2, "lodge_down": 3, "lodge_half": 3, "lodge_up": 3, "guard_town": 3}
## Those that smoke black, a forge's fire under them.
const FORGES := ["smith", "smith_grown", "iron_small", "morvax_forge"]
## The forges whose fire shows at their door, and how far it lights the ground
## before it, by day too (PIX-312).
const FIRES := {"morvax_forge": 96.0, "iron_small": 52.0}
## How far the candle on Sela's burnt table lights the ash about it.
const CANDLE_REACH := 30.0
## How far under its flame a lantern's light meets the ground.
const LANTERN_DOWN := TILE * 0.75
## How far a lit window throws its light on the ground below it (Lights.spill).
const WINDOW_SPILL := 48.0
## What burns in the open among the places (WorldArt's `places`), and how far its
## fire lights the ground; it burns by day too, as the forge's does.
const HEARTHS := {"forge_stack": 72.0, "campfire": 80.0, "lantern_tree": 92.0}
## How far the light of a gate's two torches reaches.
const GATE_REACH := 72.0
## The standing stones' sign: a cold light that never flickers, and its reach.
const SIGNS := {"standing_stone": 34.0, "frost_gate": 40.0, "frost_gate_right": 40.0}
## How fast what moves of a place plays: a fire, the ship on the swell, a mill
## that only tries.
const PLACE_FPS := {"ship": 1.2, "buoy": 1.2, "pump": 5.0, "burnt_mill": 3.0}
const FIRE_FPS := 8.0
## A window this near the ground throws its light on it; one higher, under the
## roof, only shines. So does one this near another's light or the lantern's,
## along the wall: a light to every window crowded the ground's blocks
## (test_night_light).
const GROUND_FLOOR := 34.0
const SPILLS_APART := 44.0
## How the Night of Ash leaves the hall, as a modulate.
const SCORCHED := Color(0.7, 0.6, 0.55)
## What the wind moves of a house, as a tent's flaps (MapLayer.sway).
const FLAG := {"hung": true, "see": true, "reach": 1.5, "span": 0.0}
const PANE := {"see": true, "lit": true, "reach": 0.0, "span": 0.0}

static var _family := {}
static var _panes := {}
static var _nights := {}


## The family `piece` is drawn in ("" for no house of ours).
static func family_of(piece: String) -> String:
	if not _family.has(piece):
		_family[piece] = ""
		# A chest is a thing of everybody's, though the pirates' isle has its own.
		for name: String in FAMILIES if not HamletArt.ours(piece) else []:
			if not WorldArt.about(name, piece).is_empty():
				_family[piece] = name
	return _family[piece]


static func about(piece: String) -> Dictionary:
	return WorldArt.about(family_of(piece), piece) if family_of(piece) != "" else {}


## Every house on `grid`, map `map_id`'s, with the picture it wears:
## [{"rect", "door", "kind" (its roof cells'), "piece"}].
static func plan(map_id: String, grid: Dictionary) -> Array[Dictionary]:
	var out := MapHouses.houses(grid)
	for house in out:
		house["piece"] = STANDS.get(map_id, {}).get(house["door"], "")
		# A business with its wing up (Town.wing).
		if WorldArt.has("houses_grown", house["piece"] + GROWN) and (house["rect"] as Rect2i).size.x > int(about(house["piece"])["cells"][0]):
			house["piece"] += GROWN
		if map_id == "town" and house["door"] in [Yards.HOME, Yards.CASTLE]:
			var size := Town.house_tier(GameState.household.owns_house(), int(GameState.settlement.house.get("tier", 1)))
			# The village's letter on its cloths, and the crown once whoever lives there wears it.
			var castle := "castle_ruin" if size < OWN.size() - 1 else "castle_crowned" if GameState.has_seen(Crowning.CROWNED) else "castle_great"
			house["piece"] = OWN[size] if house["door"] == Yards.HOME else castle
	return out


## The ground the hero's own house stands on, on `view` (the town's).
static func own_rect(view: MapView) -> Rect2i:
	return view.homes.filter(func(house: Dictionary) -> bool: return house["door"] == GameState.household.door())[0]["rect"]


## What `houses` cover of `grid` is house, but for their doors: their corners
## stop the hero and villagers too.
static func block(grid: Dictionary, houses: Array[Dictionary]) -> void:
	for house in houses:
		var rect: Rect2i = house["rect"]
		for y in range(rect.position.y, rect.end.y):
			for x in range(rect.position.x, rect.end.x):
				if not String(grid.get(Vector2i(x, y), "")).begins_with("door"):
					grid[Vector2i(x, y)] = "roof"


## The burnt houses that `grid`, the town's, holds, and the frames going up on
## the plots the village at `age` is building on: [{"rect", "door", "piece"}].
## A plot of a later age is still only staked out.
static func frames(grid: Dictionary, age: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var standing := func(frame: Dictionary) -> bool: return frame["piece"] != "" and grid.get((frame["rect"] as Rect2i).position, "") == "fence"
	for ruin: Dictionary in Town.ruins([]):
		out.append({"rect": ruin["rect"], "door": ruin["door"], "piece": BURNT.get(ruin["door"], sized("burnt", ruin["rect"], out.size()))})
	for tier in range(1, mini(age + 1, Town.MAX_TIER) + 1):
		for project: Dictionary in Town.age(tier).get("projects", []):
			if project.has("site"):
				var rect := Town.rect_of(project["site"])
				out.append({"rect": rect, "door": Vector2i(-1, -1), "piece": sized("raised", rect, 0)})
		for house: Dictionary in Town.age(tier).get("houses", []):
			var rect := Town.rect_of(house["rect"])
			var piece := sized("raised", rect, 0)
			# Never the same timber twice: the other plot of its size is only staked out.
			if house.get("plot", false) and not out.any(func(frame: Dictionary) -> bool: return frame["piece"] == piece and standing.call(frame)):
				out.append({"rect": rect, "door": Vector2i(-1, -1), "piece": piece})
	return out.filter(standing)


## The props planned on the town (MapProps.plan) without the log fence round
## `frames`: their own pictures stand there, and what the fence blocked the
## map's own cells do.
static func unfenced(planned: Dictionary, frames: Array[Dictionary]) -> Dictionary:
	var out := planned.duplicate()
	var drawn: Dictionary = (planned["drawn"] as Dictionary).duplicate()
	out["props"] = (planned["props"] as Array).filter(func(prop: Dictionary) -> bool:
		if prop["kind"] != "fence" or not frames.any(func(frame: Dictionary) -> bool: return (frame["rect"] as Rect2i).has_point(prop["cell"])):
			return true
		drawn.erase(prop["cell"])
		return false)
	out["drawn"] = drawn
	return out


## The `state` ("burnt", "raised") picture of a house of `rect`'s size, the
## `turn`th of them where there are several, or "" for none.
static func sized(state: String, rect: Rect2i, turn: int) -> String:
	# The quarter's plots are a row deeper than the old frames.
	for deep: int in [rect.size.y, rect.size.y - 1]:
		for family: String in FAMILIES:
			var all := WorldArt.named(family, "%s_%dx%d" % [state, rect.size.x, deep])
			if not all.is_empty():
				return all[turn % all.size()]
	return ""


## Where the foot of a picture on `rect` (cells) stands, in map pixels.
static func foot_of(rect: Rect2i) -> Vector2:
	return Vector2((rect.position.x + rect.size.x / 2.0) * TILE, rect.end.y * TILE)


## A point of `piece`'s picture in map pixels, its foot at `at`.
static func point(piece: String, at: Vector2, of: Array) -> Vector2:
	return at + Vector2(float(of[0]), float(of[1])) - WorldArt.foot(family_of(piece), piece)


## The opening of `house`'s door in map pixels, empty for none.
static func door_of(house: Dictionary) -> Rect2:
	var facts := about(house["piece"])
	if facts.get("door") == null:
		return Rect2()
	var door: Array = facts["door"]
	var from := point(house["piece"], foot_of(house["rect"]), [door[0], door[1]])
	return Rect2(from, Vector2(float(door[2]) - float(door[0]) + 1.0, float(door[3]) - float(door[1]) + 1.0))


## One of the map's houses standing (`plan`, Skyline's): its picture, its board
## over the street, its smoke. On the Night of Ash the hall alone still stands,
## nobody in it (PIX-516): dark, and scorched, from the road too.
static func raise(view: MapView, house: Dictionary) -> void:
	if house["piece"] == "":
		return
	var empty: bool = GameState.progression.prologue != Prologue.DONE and (view.data.id == "town" or not view.skyline.is_empty())
	var at := foot_of(house["rect"]) - Vector2(0, Skyline.RISES if house.has("sunk") else 0)
	var root := stand(view, house["piece"], at, empty or house.has("sunk"))
	view.houses[house["rect"]] = root
	if empty:
		(root.get_child(0) as CanvasItem).self_modulate = SCORCHED
	if house.has("sunk"):
		view.house_shadows.erase(shadow_of(house["piece"], at))
		_sink(root, house["sunk"])
		if not empty:
			glaze(view, root, house["piece"], [], false, house["sunk"])
		_wind_clock(root, house["piece"], at)
		return
	var door := door_of(house)
	# Flat stones before it, where no street is paved.
	var before: Vector2i = house["door"] + Vector2i.DOWN
	if door.has_area() and view.look().get(before, "") in Streets.BARE and not view.streets.has(before):
		var step := WorldArt.texture("things", "doorstep_%d" % ((before.x + before.y) % 3))
		SettlementsLayer._lay(view, step, Vector2(roundf(door.get_center().x - step.get_width() / 2.0), at.y - 1.0))
	for entry: Dictionary in view.door_signs:
		if entry["door"] != house["door"]:
			continue
		var top := door.position.y
		# A house with arms over its door needs no board.
		if ShopSign.BOARDS.has(entry["label"]) and not about(house["piece"]).has("arms"):
			entry["node"] = _hang(root, house, entry["label"])
			top = minf(top, at.y + entry["node"].position.y)
		# The nameplate rises over its door and its board.
		entry["over"] = house["door"].y * TILE - top + 2.0
	# The village's, seen past its gate, have their boards and no nameplate.
	if ShopSign.BOARDS.has(house.get("board", "")):
		_hang(root, house, house["board"])
	_wind_clock(root, house["piece"], at)


## The hands of `piece`'s clock, if it has one, over its lit face.
static func _wind_clock(root: Node2D, piece: String, at: Vector2) -> void:
	if about(piece).has("clock"):
		root.add_child(ClockHands.make(point(piece, at, about(piece)["clock"]) - root.position))


## The board `label` hung on `house`, standing on `root`.
static func _hang(root: Node2D, house: Dictionary, label: String) -> Node2D:
	var hook: Variant = about(house["piece"])["sign"]
	var hinge := point(house["piece"], root.position, hook) if hook != null else door_of(house).position + Vector2(-ShopSign.WIDE / 2.0, 1)
	var board := ShopSign.build(label, hook == null)
	board.position = hinge - root.position
	root.add_child(board)
	if root.has_meta("halo"):
		ShopSign.light(root.get_meta("halo"))
	return board


## Leaves of the house on `root` what rises over the wall it stands behind: its
## picture without the lowest `sunk` pixels, sorted there, before the wall. Its
## shadow is the wall's.
static func _sink(root: Node2D, sunk: int) -> void:
	var house := root.get_child(0) as Sprite2D
	var seen := house.texture.duplicate() as AtlasTexture
	seen.region.size.y -= sunk
	house.texture = seen
	house.offset.y += sunk
	root.position.y -= sunk
	for flag in root.get_children().slice(1):
		flag.free()


## `piece` standing among the actors with its foot at `at` (map pixels),
## a hero behind it seen through it: its shadow on the ground, its flags in
## the wind, its chimneys' smoke, and at night its windows lit each at its own
## minute of the evening, the lantern by its door, their light on the ground.
## `empty`: nobody is home, nothing burns.
static func stand(view: MapView, piece: String, at: Vector2, empty := false) -> Node2D:
	var family := family_of(piece)
	var facts := WorldArt.about(family, piece)
	var root := Node2D.new()
	root.position = at
	root.add_to_group("decor")
	var house := WorldArt.sprite(family, piece)
	if int(facts.get("frames", 1)) > 1:
		house.free()
		var moving := _moving(family, piece, at, false)
		moving.material = MapLayer.see_through_material()
		root.add_child(moving)
		# What shines of it over the dark, on the same beat.
		var lit := _moving(family, piece, at, true)
		lit.material = Lights.unshaded()
		lit.visible = false
		root.add_child(lit)
		view.night_glows.append(lit)
	else:
		MapLayer.see_through(house)
		root.add_child(house)
	for box: Array in facts.get("sway", []):
		root.add_child(_part(family, piece, Rect2i(int(box[0]), int(box[1]), int(box[2]), int(box[3])), false, FLAG))
	# The crowned castle's cloths are its country's own, each as it hangs there.
	for hung: Array in facts.get("hangs", []):
		var cloth := _part("castle_flags", Realm.flag(GameState.settlement), Rect2i(int(hung[0]), int(hung[1]), int(hung[2]), int(hung[3])), false, FLAG)
		cloth.offset = Vector2(float(hung[4]), float(hung[5])) - WorldArt.foot(family, piece)
		root.add_child(cloth)
	view.actors.add_child(root)
	if facts.has("water"):
		# At anchor: no ground under it to lie in its shade.
		MapLayer.float_on(view, Rect2(at - WorldArt.foot(family, piece), Vector2(WorldArt.size(family, piece).x, float(facts["water"][1]))))
	else:
		view.house_shadows[shadow_of(piece, at)] = facts.get("roofs", [])
	if empty:
		return root
	var smoke := "forge" if piece in FORGES else "cottage"
	var threads: Array[Sprite2D] = []
	for chimney: Array in facts.get("chimneys", []):
		var mouth := point(piece, at, chimney)
		threads.append(SettlementsLayer.add_smoke_thread(view, mouth, smoke))
		threads[-1].set_meta("mouth", mouth - at)
		threads[-1].set_meta("x", threads[-1].position.x)
	# (One that leans takes them along: Sills.tilt.)
	root.set_meta("smoke", threads)
	# The old forge at Blackiron's, its fire kept in as well.
	if piece == "forge_stack":
		SettlementsLayer.add_smoke_thread(view, point(piece, at, facts["smoke"]), "kiln")
	for lamp: Array in facts.get("lamps", []):
		LightsLayer.add_halo(view, point(piece, at, lamp), LightsLayer.LAMP_HALO, LightsLayer.LAMP_HALO_PEAK)
	if FIRES.has(piece):
		var step := Vector2((float(facts["door"][0]) + float(facts["door"][2])) / 2.0, float(facts["door"][3]) + 6.0)
		view.props.add_child(Lights.make(point(piece, at, [step.x, step.y]), FIRES[piece], Lights.FIRE, Lights.FIRE_ENERGY, true))
	# A house's lantern, or a gate's. Morvax's lamp is that
	# fire itself, in the mouth of the rock.
	var spilt: Array = []
	for flame: Variant in [facts.get("lamp"), facts.get("flame")] if not facts.has("flame2") else []:
		if flame != null:
			spilt.append(float(flame[0]))
			if HEARTHS.has(piece):
				view.props.add_child(Lights.make(point(piece, at, flame), HEARTHS[piece], Lights.FIRE, Lights.FIRE_ENERGY, true))
				continue
			if SIGNS.has(piece):
				view.props.add_child(Lights.make(point(piece, at, flame), SIGNS[piece], Lights.ICE, Lights.WINDOW_ENERGY))
				continue
			if piece != "morvax_forge":
				# Afloat, its light meets the water at the hull's own line.
				var down := float(facts["water"][1] - flame[1]) if facts.has("water") else LANTERN_DOWN
				root.set_meta("halo", _lantern(view, point(piece, at, flame), SettlementsLayer.LANTERN_REACH, down))
	# A gate's two torches: a halo each, and one fire's light on the road from
	# between them (a light each crowded the ground's blocks, test_night_light).
	if facts.has("flame2"):
		var one := point(piece, at, facts["flame"])
		var other := point(piece, at, facts["flame2"])
		for torch: Vector2 in [one, other]:
			LightsLayer.add_halo(view, torch, LightsLayer.LAMP_HALO - 3, LightsLayer.LAMP_HALO_PEAK)
		view.props.add_child(Lights.make((one + other) / 2.0 + Vector2(0, TILE), GATE_REACH, Lights.FIRE, Lights.FIRE_ENERGY, true))
	if int(facts.get("frames", 1)) == 1:
		glaze(view, root, piece, spilt, family != Rampart.FAMILY)
	if facts.has("beam"):
		_shine(view, point(piece, at, facts["beam"]))
	return root


## `piece` moving, on its foot, each on its own beat; still with Reduce motion.
static func _moving(family: String, piece: String, at: Vector2, lit: bool) -> AnimatedSprite2D:
	var moving := AnimatedSprite2D.new()
	moving.sprite_frames = WorldArt.frames(family, piece, PLACE_FPS.get(piece, FIRE_FPS), lit)
	moving.centered = false
	moving.offset = -WorldArt.foot(family, piece)
	moving.frame = absi(hash(at)) % moving.sprite_frames.get_frame_count("default")
	if not GameState.settings.reduce_motion:
		moving.play()
	return moving


## The windows of `piece`, on `root` at its foot, lit at night, each at its own
## minute of the evening. Those near the ground light it (`spills`), but beside
## another's light or the lantern's (`spilt`: where along the wall). None of
## the lowest `sunk` pixels', behind a wall (_sink).
static func glaze(view: MapView, root: Node2D, piece: String, spilt: Array, spills: bool, sunk := 0) -> void:
	var family := family_of(piece)
	for box: Rect2i in panes(piece):
		if sunk > 0 and box.end.y > WorldArt.foot(family, piece).y - sunk:
			continue
		var pane := _part(family, piece, box, true, PANE)
		pane.offset.y += sunk
		pane.self_modulate = TentArt.LIT
		pane.visible = false
		pane.set_meta("cell", Vector2i((root.position + pane.offset) / TILE))
		root.add_child(pane)
		view.panes.append(pane)
		var middle := box.position.x + box.size.x / 2.0
		var under := Vector2(root.position.x + pane.offset.x + box.size.x / 2.0, root.position.y)
		# (Never onto the front of a house that stands right before it: the forge's, behind Mirelle's bank.)
		if spills and WorldArt.foot(family, piece).y - box.end.y <= GROUND_FLOOR and not spilt.any(func(other: float) -> bool: return absf(other - middle) < SPILLS_APART) \
				and not view.data.tile_at(Vector2i((under + Vector2(0, WINDOW_SPILL)) / TILE)).begins_with("roof"):
			spilt.append(middle)
			var light := Lights.make(under, WINDOW_SPILL, Lights.WINDOW, Lights.WINDOW_ENERGY, false, Lights.spill())
			view.props.add_child(light)
			pane.set_meta("light", light)


## `piece` standing on a row of `wide` cells from `cell` (what a hub, a road, the
## fen or the Post raises).
static func stand_on_row(view: MapView, piece: String, cell: Vector2i, wide: int) -> Node2D:
	return stand(view, piece, foot_of(Rect2i(cell, Vector2i(wide, 1))))


## The cells `piece` stands on, its left one on its foot's row at `cell`.
static func cells_from(piece: String, cell: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in int(about(piece)["cells"][1]) if family_of(piece) == Rampart.FAMILY else 1:
		for x in cells_wide(piece):
			out.append(cell + Vector2i(x, -y))
	return out


## How many cells across `piece` stands.
static func cells_wide(piece: String) -> int:
	return int(about(piece)["cells"][0]) if family_of(piece) == Rampart.FAMILY else HUBS[piece]


## How high `piece` stands over the top of the row its foot is on: where a name
## over it goes.
static func rise(piece: String) -> float:
	return WorldArt.foot(family_of(piece), piece).y - TILE + 2.0


## A burnt house or a frame going up (`frames`). A frame stands whole, nobody
## walks in it; a ruin is walked round and into: its floor flat on the ground,
## its far wall and its near one, knee high, standing among the actors, each on
## its own foot, a hero behind it seen through it, its coals alight in the
## dark. What lies on its floor stops nobody, as the ash there never did. A
## candle burns on Sela's table once the night of the fire is over.
static func lay(view: MapView, frame: Dictionary) -> void:
	if frame["door"].x < 0:
		stand(view, frame["piece"], foot_of(frame["rect"]))
		return
	var night := WorldArt.texture(family_of(frame["piece"]), frame["piece"], 0, true)
	for part: Sprite2D in slabs(frame):
		var coals := part.duplicate() as Sprite2D
		coals.texture = part.texture.duplicate()
		(coals.texture as AtlasTexture).atlas = night.atlas
		coals.position = Vector2.ZERO
		coals.material = Lights.unshaded()
		coals.visible = false
		part.add_child(coals)
		view.night_glows.append(coals)
		if part.has_meta("flat"):
			view.ground.add_child(part)
		else:
			# see_through folds a sprite's own height into its offset; a slab
			# stands on the map by itself, so it keeps its place.
			var at := part.position
			part.position = Vector2.ZERO
			MapLayer.see_through(part)
			part.position = at
			part.add_to_group("decor")
			view.actors.add_child(part)
	var candle: Variant = about(frame["piece"])["lamp"]
	if candle != null and GameState.progression.prologue == Prologue.DONE:
		_lantern(view, point(frame["piece"], foot_of(frame["rect"]), candle), CANDLE_REACH)


## The parts of `frame`'s picture, each at its place on the map with its foot at
## its origin: a ruin's floor (`flat`), its far wall and its near one; a frame
## going up, or a house rising in one, is all of it one wall.
static func slabs(frame: Dictionary) -> Array[Sprite2D]:
	var piece: String = frame["piece"]
	var family := family_of(piece)
	var whole := WorldArt.texture(family, piece)
	var foot := WorldArt.foot(family, piece)
	var rect: Rect2i = frame["rect"]
	var facts := about(piece)
	var spans: Array[Vector2] = [Vector2(0, whole.region.size.y)]
	if facts.has("back"):
		spans = [Vector2(facts["back"], facts["front"]), Vector2(0, facts["back"]), Vector2(facts["front"], whole.region.size.y)]
	var out: Array[Sprite2D] = []
	for span in spans:
		var part := Sprite2D.new()
		part.texture = Ink.part(whole, Rect2(0, span.x, whole.region.size.x, span.y - span.x))
		part.centered = false
		var line := minf(span.y, foot.y)
		part.position = foot_of(rect) + Vector2(0, line - foot.y)
		part.offset = Vector2(-foot.x, span.x - line)
		if out.is_empty() and spans.size() > 1:
			part.set_meta("flat", true)
		out.append(part)
	return out


## What shines of `piece` at night, each window, door and lantern apart, in
## its own pixels: the blots of its night's picture, found once a session.
static func panes(piece: String) -> Array[Rect2i]:
	if not _panes.has(piece):
		var out: Array[Rect2i] = []
		var night := WorldArt.texture(family_of(piece), piece, 0, true)
		if night != null:
			if not _nights.has(night.atlas):
				_nights[night.atlas] = night.atlas.get_image()
			var shown: Image = (_nights[night.atlas] as Image).get_region(Rect2i(night.region))
			var whole := Rect2i(Vector2i.ZERO, shown.get_size())
			var lit := BitMap.new()
			lit.create_from_image_alpha(shown)
			# The bars of a window are dark: its panes joined over them.
			lit.grow_mask(2, whole)
			for blot: PackedVector2Array in lit.opaque_to_polygons(whole, 1.0):
				var box := Rect2(blot[0], Vector2.ZERO)
				for corner in blot:
					box = box.expand(corner)
				out.append(Rect2i(box).intersection(whole))
		_panes[piece] = out
	return _panes[piece]


## What `piece` covers with its foot at `at` (map pixels), its walls and its roof
## but not its chimneys: what the sun carries off as its shadow (ShadowsLayer).
static func shadow_of(piece: String, at: Vector2) -> Rect2:
	var facts := about(piece)
	var size := Vector2(float(facts["cells"][0]), float(facts["cells"][1])) * TILE
	return Rect2(at - Vector2(size.x / 2.0, size.y), size)


## The `box` of `piece`'s picture (of its night's, `lit`) as a sprite of its
## own over the whole, held by the same foot, moving as `look` says.
static func _part(family: String, piece: String, box: Rect2i, lit: bool, look: Dictionary) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = Ink.part(WorldArt.texture(family, piece, 0, lit), Rect2(box))
	sprite.centered = false
	sprite.offset = Vector2(box.position) - WorldArt.foot(family, piece)
	MapLayer.sway(sprite, look)
	return sprite


## The lighthouse's lantern, at `at`: a halo round it, its light about its foot,
## and the beam it throws (Beacon, PIX-521).
static func _shine(view: MapView, at: Vector2) -> void:
	var halo := LightsLayer.add_halo(view, at, LightsLayer.LAMP_HALO, LightsLayer.LAMP_HALO_PEAK)
	var light := Lights.make(at + Vector2(0, TILE * 0.5), LightsLayer.LAMP_REACH, Lights.LAMP, Lights.LAMP_ENERGY, true)
	view.props.add_child(light)
	halo.set_meta("light", light)
	var beacon := Beacon.make(at)
	view.props.add_child(beacon)
	view.night_glows.append(beacon)
	view.set_meta("beacon", beacon)


## The lantern by a door, its flame at `at`: a soft halo round it and its light
## on the ground `down` pixels below; its glass is one of the house's panes.
static func _lantern(view: MapView, at: Vector2, reach := SettlementsLayer.LANTERN_REACH, down := LANTERN_DOWN) -> Node2D:
	var halo := LightsLayer.add_halo(view, at, LightsLayer.LAMP_HALO - 3, LightsLayer.LAMP_HALO_PEAK)
	var light := Lights.make(at + Vector2(0, down), reach, Lights.LAMP, SettlementsLayer.LANTERN_ENERGY, true)
	view.props.add_child(light)
	halo.set_meta("light", light)
	return halo

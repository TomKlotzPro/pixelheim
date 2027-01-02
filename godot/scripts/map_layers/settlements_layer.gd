class_name SettlementsLayer
extends MapLayer
## areas: town rooms travel +town-age*
## Each settlement's set dressing, what the Post's routes put up, chimney
## smoke and the village seen from its road (Hamlet, Routes, PIX-248, PIX-313,
## PIX-322), and the houses' own plan: MapView's `plan_houses`,
## `plan_hamlet`, `plan_routes` and `plan_healed` units, its `decor_hamlet`
## and `decor_routes` ones (PIX-359).

## Chimney smoke (PIX-313, PIX-523): how far it may lean either side of its
## chimney's mouth (a gale leans it furthest), in pixels. A cottage's, a forge's
## and a camp's fire's (thin, PIX-554), off the ash of a burnt one (white: it
## is wet) and off a bath, beside a burning house's (shaders/fire_smoke.gdshader): how big
## its puffs and its lean, how dark (under 0, how pale), and how high it climbs
## (pixels).
const SMOKE_LEFT := 12
const SMOKE_RIGHT := 72
## Room above a chimney plume's top for its round puffs (about 8 px at most).
const SMOKE_HEAD := 10.0
const SMOKE := {
	"cottage": {"swell": 0.85, "soot": 0.0, "climb": 56},
	"forge": {"swell": 1.05, "soot": 1.0, "climb": 60},
	"camp": {"swell": 0.4, "soot": 0.0, "climb": 36},
	"ruin": {"swell": 0.7, "soot": -0.5, "climb": 72},
	"steam": {"swell": 0.6, "soot": -0.6, "climb": 24},
	"kiln": {"swell": 1.2, "soot": 0.7, "climb": 64, "under": 0.7},
	"furnace": {"swell": 2.2, "soot": 0.7, "climb": 104, "under": 1.0},
}
## A waystation's ember lamp at night (PIX-322): the halo round its shard
## and its warmth pooled on the ground about its foot (from its cell's top
## left), reaching this far.
const EMBER_HALO := 12
const EMBER_HALO_PEAK := 0.36
const EMBER_POOL := Vector2(8, 12)
const EMBER_REACH := 80.0
## How far the lantern by a house's door lights the ground at night (HouseArt).
const LANTERN_REACH := 40.0
## How strongly it burns: less than a street lamp, as the windows either side
## throw their own light on the same ground.
const LANTERN_ENERGY := 0.24


## The settlement's dressing, the routes' pieces and the ash healed round
## their lamps; the houses are planned first of all (plan_houses).
func plan(view: MapView, slices: Slicer) -> void:
	slices.add("plan_hamlet", func() -> void: _plan_hamlet(view))
	slices.add("plan_routes", func() -> void: _plan_routes(view))
	slices.add("plan_healed", func() -> void: view.healed = Lamps.healed(view.data.grid, Lamps.now(view.data.id)))


## The settlement's dressing, then the routes' pieces.
func build(view: MapView, slices: Slicer) -> void:
	slices.add("decor_hamlet", func() -> void: _decor_hamlet(view))
	slices.add("decor_routes", func() -> void: _decor_routes(view))


## Where patches may grow, then the houses and the wall round them: the map's
## own, or on the overworld what is seen of the village past its gate. Only
## drawn there: the block's cells stay as they are.
static func plan_houses(view: MapView) -> void:
	# Where patches may grow is read before anything is drawn over the map;
	# worked out on the first visit this session and kept (KeptGround).
	view.patch_decks = KeptGround.decks(view.data)
	view.skyline = {}
	if view.data.id in PunyTerrain.SKYLINE_MAPS:
		view.skyline = KeptGround.skyline(view.data)
		view.homes = view.skyline["houses"]
		view.frames = view.skyline["frames"]
		view.rampart = view.skyline["rampart"]
		return
	view.homes = HouseArt.plan(view.data.id, view.data.grid)
	view.frames = HouseArt.frames(view.data.grid, GameState.town_tier()) if view.data.id == "town" else ([] as Array[Dictionary])
	HouseArt.block(view.data.grid, view.homes)
	view.rampart = Rampart.plan(view.data.grid, view.data.id, view.data.id == "town" and Rampart.ashen(Town.done_projects(GameState.settlement)), Realm.on_walls(GameState.settlement) if view.data.id == "town" else "") if Rampart.STONE.has(view.data.id) else {}


## The town as its own map plans it now, as far as it is seen from its road
## (Skyline.plan): its houses, its props, its yards and its doors' boards. As
## units on `slices`, the view in the array handed back once the first has run.
static func plan_town(slices: Slicer) -> Array[MapView]:
	var town: Array[MapView] = []
	slices.add("town_load", func() -> void: town.append(MapView.new(MapData.load_tiered("town", Town.raised(GameState.settlement), 1), null)))
	for part: Callable in [plan_houses, PropsLayer._plan_props, _plan_hamlet, SignsLayer._read_doors]:
		slices.add("town" + part.get_method(), func() -> void: part.call(town[0]))
	return town


## A settlement's set dressing (Hamlet): what stands blocks the open ground it
## takes, never where the hero arrives, a villager stands or any day's patches
## may grow.
static func _plan_hamlet(view: MapView) -> void:
	view.hamlet = {"look": "", "pieces": [], "blocks": []}
	# Pixelheim's yards and square by its age, laid as a settlement's dressing
	# is, with the townsfolk's wishes built.
	var day := Gathering.day_of(GameState.world.steps)
	var market := MarketDay.open(GameState.progression, GameState.settlement, day)
	var yards := Yards.plan(view.data, GameState.town_tier(), market, Town.wishes_standing(GameState.settlement, day) + Court.laid(GameState) + Desk.laid(GameState) + Share.laid(GameState) + OneSide.laid(GameState) + Guard.laid(GameState.progression.story_seen) + Keepsakes.home(GameState.progression.story_seen) + GameState.settlement.projects + Country.laid(GameState.settlement) + School.laid(GameState.settlement) + Tales.ledger(GameState.progression.story_seen), GameState.holdings.festival_on()) if view.data.id == "town" else ([] as Array[Dictionary])
	# And the wood Fafnyr brings Maren.
	if view.data.id == "town":
		yards.append_array(Remembers.wood(GameState.progression))
	# And, of a market day, the stalls of the places that joined.
	if view.data.id == "town" and market:
		yards.append_array(MarketDay.guest_pieces(GameState.settlement, day))
	# What the season has set out, and its feast.
	yards.append_array(YearSquare.pieces(view.data.id, GameState.progression, GameState.settlement, day))
	# What the crown has set down in a place of its realm.
	yards.append_array(Realm.dressing(view.data.id, GameState.settlement))
	# The farmland round its walls on the Reach, laid the same way.
	yards.append_array(Farmland.plan(view.data, GameState.town_tier()))
	# What the crown set down at the camps it keeps.
	yards.append_array(Realm.laid(view.data.id, GameState.settlement))
	if Hamlet.look_of(view.data.id) == "" and yards.is_empty():
		return
	var kept := Hamlet.kept_on(view.data, view.patch_decks)
	if view.data.id == "town" and not yards.is_empty():
		kept.merge(Yards.kept())
	kept[view.arrival] = true
	# Clear of the camps' stashes.
	kept.merge(CampsLayer.stash_cells(view.camps))
	# What its hub has grown as its post road filled.
	var grown := Hubs.dressing(view.data.id, GameState.post)
	grown.append_array(yards)
	# Whoever holds the place now (Greyhold's colours).
	grown.append_array(Hamlet.held(view.data.id, GameState.progression.quests))
	view.hamlet = Hamlet.plan(view.data, kept, grown)
	view.hamlet["pieces"].append_array(view.skyline.get("pieces", []))
	for cell: Vector2i in view.hamlet["blocks"]:
		view.data.covered[cell] = true


## What the Post's routes put up on the Ashenreach: the signposts at the forks
## of the roads that have carried enough, and the waystations built, beside the
## road on open ground (Routes.plan: never a road, a way in, a gate, a pack's
## home or where the hero arrives). What they stand on blocks, and grows no
## patch: a day's patch dealt under one is left out.
static func _plan_routes(view: MapView) -> void:
	view.routes = {"pieces": [], "blocks": [], "open": []}
	if view.data.id != Routes.MAP:
		return
	var kept := Hamlet.kept_on(view.data, {})
	kept[view.arrival] = true
	kept.merge(CampsLayer.stash_cells(view.camps))
	view.routes = Routes.plan(view.data, GameState.post, GameState.settlement, kept)
	for cell: Vector2i in view.routes["blocks"]:
		view.data.covered[cell] = true
		view.patches.erase(cell)


## A thread of chimney smoke rising from `at`, as `look` (SMOKE) smokes:
## puffs (shaders/fire_smoke.gdshader, PIX-523; a cottage's were a few pale
## specks, PIX-313) leaning with the wind, gold with the sun low and pale blue
## under the moon. Held still with the clock under Reduce motion.
static func add_smoke_thread(view: MapView, at: Vector2, look := "cottage") -> Sprite2D:
	var own: Dictionary = SMOKE[look]
	# (A furnace's goes as far out as it swells.)
	var room := maxf(1.0, floorf(own["swell"]))
	var climb := float(own["climb"]) + SMOKE_HEAD * room
	var rect := Rect2(at - Vector2(SMOKE_LEFT * room, climb), Vector2((SMOKE_LEFT + SMOKE_RIGHT) * room, climb + 2))
	return CampsLayer._fire_air(view, "", rect, preload("res://shaders/fire_smoke.gdshader"), 6, {
		"source": Vector2(SMOKE_LEFT * room, climb), "head": SMOKE_HEAD * room, "seed": fposmod(at.x * 0.37 + at.y * 0.11, 9.7),
		"swell": own["swell"], "soot": own["soot"], "under": own.get("under", 0.0),
	})


## How far east of its cell's left edge a boat `wide` cells across rides
## at `cell` (PIX-532; Jetty ties its rope there): off a pier beside it by
## its foam's pad.
static func mooring(grid: Dictionary, cell: Vector2i, wide: int) -> int:
	return HamletArt.AFLOAT_PAD * (int(grid.get(cell + Vector2i.LEFT, "") == "dock") - int(grid.get(cell + Vector2i(wide, 0), "") == "dock"))


## A settlement's set dressing (Hamlet, PIX-313): what stands sorted among
## the actors on its foot with a box on each cell it blocks, what lies flat
## on the ground, boats afloat on the swell, washing on its line.
static func _decor_hamlet(view: MapView) -> void:
	for cell: Vector2i in view.skyline.get("growth", {}):
		WoodsLayer.add_wood(view, view.skyline["growth"][cell], Vector2(cell * TILE) + Woods.foot(cell))
	var beds := {}
	for piece: Dictionary in view.hamlet["pieces"]:
		if String(piece.get("art", "")).begins_with("kitchen_garden"):
			beds[piece["cell"]] = true
	for piece: Dictionary in view.hamlet["pieces"]:
		var cell: Vector2i = piece["cell"]
		var art: String = piece.get("art", "")
		match String(piece["kind"]):
			"line":
				_stand_thing(view, art, cell)
			"hung":
				_hang(view, art, cell, Vector2(piece["hung"]))
			"flat":
				# A field's cell (Farmland): what stands in it, in the wind, and
				# what lies on its soil.
				for one: Array in piece.get("grows", []):
					if WorldArt.about(Woods.FAMILY, one[0]).has("lies"):
						_lay(view, WorldArt.texture(Woods.FAMILY, one[0]), Vector2(cell * TILE) + one[1] - WorldArt.foot(Woods.FAMILY, one[0]))
					else:
						WoodsLayer.add_wood(view, one[0], Vector2(cell * TILE) + one[1])
				# Beds side by side are one bed, its end boards where it ends.
				if beds.has(cell):
					art += ("_w" if beds.has(cell + Vector2i.LEFT) else "") + ("_e" if beds.has(cell + Vector2i.RIGHT) else "")
				if art != "":
					_lay(view, HamletArt.texture(art), Vector2(cell * TILE) + HamletArt.corner(art))
			"moored" when HouseArt.family_of(art) != "":
				HouseArt.stand_on_row(view, art, cell, _wide(piece["cells"]))
			"moored":
				var boat := AnimatedSprite2D.new()
				boat.sprite_frames = HamletArt.afloat(piece["art"])
				boat.centered = false
				boat.frame = absi(hash(cell)) % 2
				# Still with Reduce motion, as the sea is (PIX-532).
				if not GameState.settings.reduce_motion:
					boat.play()
				# Moored off a pier beside it by its foam's pad, so its spray
				# never lands on the planks (PIX-532).
				var off := mooring(view.data.grid, cell, HamletArt.cells_wide(String(piece["art"])))
				var at := HamletArt.corner(piece["art"]) + Vector2(off - HamletArt.AFLOAT_PAD, HamletArt.AFLOAT_SINK)
				stand_on(view, boat, cell, at)
				float_on(view, Rect2(Vector2(cell * TILE) + at, Vector2(HamletArt.size(art).x + HamletArt.AFLOAT_PAD * 2, WorldArt.foot(HamletArt.family(art), art).y)))
			_:
				if piece.get("lamp", false):
					# A wayside lamp (PIX-397): the town's street lamp, its foot,
					# body and light, lit with them at night.
					var lamp: Dictionary = MapProps.plan({cell: "lamp"})["props"][0]
					PropsLayer.add_puny_prop(view, lamp.merged({"look": piece["look"]}) if piece.has("look") else lamp)
					continue
				if not TentArt.about(art).is_empty():
					# Mabel's at Greyhold (TentArt), hung and lit as the camps' are.
					TentArt.pitch(view, stand_on(view, Node2D.new(), cell, Vector2.ZERO), cell, art)
					for taken: Vector2i in piece["cells"]:
						block(view, taken)
					continue
				if HouseArt.family_of(art) != "":
					HouseArt.stand_on_row(view, art, cell, _wide(piece["cells"]))
					for taken: Vector2i in piece["cells"]:
						block(view, taken)
					continue
				if piece.has("grows"):
					WoodsLayer.add_wood(view, piece["grows"], Vector2(cell * TILE) + Vector2(piece["cells"].size() * TILE / 2.0, TILE - 1))
					for taken: Vector2i in piece["cells"]:
						block(view, taken)
					continue
				var root := _stand_thing(view, art, cell, piece.get("shift", Vector2i.ZERO)) if HamletArt.ours(art) else _stand_piece(view, piece)
				if HamletArt.goes_on(art):
					(root.get_child(0) as Sprite2D).material = Rampart.goes_on()
				if art == "lamp_post":
					PropsLayer.lamp_shadow(view, cell, HamletArt.size(art).y)
				if piece["kind"] == "stand":
					# Flowers don't stop a step.
					for taken: Vector2i in ([] if art.begins_with("flowerbed") else piece["cells"]):
						block(view, taken)
					if piece.get("lit", false):
						_add_shine(view, root, cell, art)
					if piece.get("candle", false):
						PropsLayer.burn(view, root, root.get_child(0), art)
					if piece.has("smokes"):
						# Out of its pipe, or off its water: where its picture says.
						for mouth: Array in WorldArt.about(HamletArt.family(art), art)["mouths"]:
							add_smoke_thread(view, Vector2(cell * TILE) + HamletArt.corner(art) + Vector2(mouth[0], mouth[1]), piece["smokes"])
					if piece.has("fire"):
						var at: Vector2 = Vector2(cell * TILE) + piece["fire"] - root.position
						CampsLayer.add_fire(view, root, cell, at, Rect2(at - Vector2(4, 2), Vector2(9, 3)))


## How many cells wide `cells` are.
static func _wide(cells: Array[Vector2i]) -> int:
	return cells.map(func(cell: Vector2i) -> int: return cell.x).max() - cells[0].x + 1


## A picture lying flat on the ground, its top left at `at`.
static func _lay(view: MapView, picture: Texture2D, at: Vector2) -> void:
	var flat := Sprite2D.new()
	flat.texture = picture
	flat.centered = false
	flat.position = at
	flat.add_to_group("decor")
	view.ground.add_child(flat)


## One of our own things on the cells from `cell` on (PropsLayer.stand_thing),
## `shift` pixels off its place there: its root. A lamp's stands unlit;
## `_add_shine` lights it.
static func _stand_thing(view: MapView, art: String, cell: Vector2i, shift := Vector2i.ZERO) -> Node2D:
	var root := stand_on(view, Node2D.new(), cell, Vector2(0, TILE))
	root.get_child(0).free()
	PropsLayer.stand_thing(root, PropsLayer.in_snow(view, cell, "lamp_post_off" if art == "lamp_post" else art), Vector2(HamletArt.cells_wide(art) * TILE / 2.0, 0) + Vector2(shift))
	return root


## A piece without a picture in `things` yet, on its cell: HamletArt's rows.
## Its root.
static func _stand_piece(view: MapView, piece: Dictionary) -> Node2D:
	var still := Sprite2D.new()
	still.centered = false
	still.texture = HamletArt.texture(piece["art"])
	return stand_on(view, still, piece["cell"], Vector2(piece.get("shift", Vector2i.ZERO)) + HamletArt.corner(piece["art"]))


## A garland, its left end tied at `knot`, over whatever goes by under it and
## sorted on `cell`, where its nearer end is tied (Yards): its flags in the
## wind, its paper lanterns burning at night as a candle does.
static func _hang(view: MapView, art: String, cell: Vector2i, knot: Vector2) -> void:
	var root := stand_on(view, Node2D.new(), cell, Vector2(0, TILE))
	root.get_child(0).free()
	var tied: Array = WorldArt.about("things", art)["tied"][0]
	var strung := PropsLayer.stand_thing(root, art, knot - Vector2(tied[0], tied[1]) + WorldArt.foot("things", art) - root.position)
	PropsLayer.burn(view, root, strung, art)


## What the Post's routes put up (PIX-322, Routes.plan), standing among the
## actors on their cells, each blocking them: a fingerpost at each fork
## signed, its name on a plate as the hero comes near ("Bram's Corner", the
## post roads it points down); and each waystation built, its hut (its
## window lit at night, its name on a plate), its post box (full while the
## day's post waits, as the square's), its bench and its ember lamp.
static func _decor_routes(view: MapView) -> void:
	view.waystations = []
	view.ember_lamps = {}
	view.post_boxes = []
	# Lamps close together share a light (PIX-323, Lamps.lit_among).
	var lamp_cells: Array[Vector2i] = []
	for piece: Dictionary in view.routes["pieces"]:
		if piece["kind"] == "lamp":
			lamp_cells.append(piece["cell"])
	var own_light := Lamps.lit_among(lamp_cells)
	for piece: Dictionary in view.routes["pieces"]:
		var cell: Vector2i = piece["cell"]
		var kind := String(piece["kind"])
		match kind:
			"box":
				var root := _stand_thing(view, "post_box", cell)
				view.post_boxes.append(PatchesLayer.add_post(root))
			"lamp":
				_add_ember_lamp(view, cell, String(piece["place"]), cell in own_light, String(piece.get("lamp", "ember")))
			"hut":
				HouseArt.stand_on_row(view, "waystation", cell, Routes.HUT.x)
				view.waystations.append(String(piece["place"]))
				view.door_signs.append({
					"door": cell, "name": String(Routes.station(piece["place"])["name"]),
					"about": Text.t("Halfway to %s") % Text.mid(Catalog.place_name(piece["place"])), "node": null, "over": HouseArt.rise("waystation"),
				})
			_:
				_stand_thing(view, kind, cell)
		for taken: Vector2i in piece["cells"]:
			block(view, taken)
		if kind == "signpost":
			view.door_signs.append({
				"door": cell, "name": Routes.fork_name(piece["fork"], GameState.post),
				"about": Routes.fork_about(piece["fork"], GameState.post), "node": null, "over": HamletArt.size("signpost").y - TILE + 4,
			})
	PatchesLayer.show_post_box(view)


## A waystation's ember lamp (PIX-322): a shard of the mountain's warmth in
## its cage, dull by day; at night alight (the dark doesn't touch it), a
## soft halo round it and its warmth on the ground about its foot. One
## light: test_night_light's budget holds with every waystation built; a
## lamp close by one that has it (`own_light` false) keeps its halo alone,
## a cheaper light, so dozens of lamps hold it too (PIX-323). It burns in
## its `kind`'s colour (PIX-324: sea glass, frost lily, grave moss).
static func _add_ember_lamp(view: MapView, cell: Vector2i, place: String, own_light := true, kind := "ember") -> void:
	var corner := HamletArt.corner("lamp_ember")
	var dull := Sprite2D.new()
	dull.texture = RouteArt.lamp(kind)
	dull.centered = false
	# Domed, never rimmed by its own pool, as a street lamp (PIX-531).
	dull.material = Relief.lamp_post()
	var root := stand_on(view, dull, cell, corner)
	PropsLayer.lamp_shadow(view, cell, HamletArt.size("lamp_ember").y)
	var lit := AnimatedSprite2D.new()
	lit.sprite_frames = RouteArt.ember(kind)
	lit.material = Lights.unshaded()
	lit.centered = false
	lit.position = dull.position
	lit.frame = absi(hash(cell)) % lit.sprite_frames.get_frame_count("default")
	lit.play()
	lit.visible = false
	root.add_child(lit)
	view.night_glows.append(lit)
	view.ember_lamps[place] = lit
	var halo := LightsLayer.add_halo(view, Vector2(cell * TILE) + corner + HamletArt.shine_at("lamp_ember"), EMBER_HALO, EMBER_HALO_PEAK, RouteArt.light_of(kind) if RouteArt.KINDS.has(kind) else LightsLayer.HALO_TINT)
	if kind != "frost_lily":
		halo.material = Lights.lamp_halo()
	# Lit or held dark with its ember (LanternLayer, PIX-362).
	lit.set_meta("halo", halo)
	if not own_light:
		return
	var light := Lights.make(Vector2(cell * TILE) + EMBER_POOL, EMBER_REACH, RouteArt.light_of(kind), Lights.EMBER_ENERGY, true)
	view.props.add_child(light)
	halo.tree_exiting.connect(light.queue_free)
	halo.set_meta("light", light)


## A hub's lit piece at night (PIX-324: the stall's lantern): what burns in it (the dark doesn't
## touch it), a halo and its light on the ground about it. A lamp post's
## flickers as the town's lamps' do (LampArt.look).
static func _add_shine(view: MapView, root: Node2D, cell: Vector2i, art: String) -> void:
	var lit: Node2D
	if art == "lamp_post":
		var flame := AnimatedSprite2D.new()
		art = PropsLayer.in_snow(view, cell, art)
		flame.sprite_frames = LampArt.look("post", art != "lamp_post")["lit"]
		flame.centered = false
		flame.frame = absi(hash(cell)) % flame.sprite_frames.get_frame_count("default")
		flame.play()
		lit = flame
	else:
		var burns := Sprite2D.new()
		burns.texture = HamletArt.shine(art)
		burns.centered = false
		lit = burns
	lit.material = Lights.unshaded()
	lit.position = HamletArt.corner(art) - Vector2(0, TILE)
	lit.visible = false
	root.add_child(lit)
	view.night_glows.append(lit)
	var at := Vector2(cell * TILE) + HamletArt.corner(art) + HamletArt.shine_at(art)
	var halo := LightsLayer.add_halo(view, at, LightsLayer.LAMP_HALO, LightsLayer.LAMP_HALO_PEAK)
	var light := Lights.make(at + Vector2(0, TILE * 0.5), LightsLayer.LAMP_REACH, Lights.LAMP, Lights.LAMP_ENERGY, true)
	view.props.add_child(light)
	halo.set_meta("light", light)

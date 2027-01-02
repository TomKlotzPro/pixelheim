class_name KeepsakesLayer
extends MapLayer
## areas: town field night travel +town-age* +town_smith* +overworld*
## What the four left behind, put up where it serves (Keepsakes): Tam's ladle
## on the pot before the inn, the last ingot's blue fire at Hilda's, Oskar's
## shield over the gate (from the Reach too), Liane's lantern on the shrine and
## its light over the roofs; and out in the country, what lies in that light
## tonight. Each piece is kept by name on the view (`piece`), for the walk that
## puts it up (KeepsakeScene).

const FAMILY := "keepsakes"
const META := "keepsakes"
## The ingot's fire: how far and how bright on the ground before it.
const BLUE := Color(0.6, 0.82, 1.0)
const BLUE_REACH := 74.0
## Where Hilda's hearth burns in her house's picture, and the free cell beside
## her stall for a basket of it, while the forge is a ruin.
const HEARTH := [145, 122]
const BASKET := Vector2i(48, 23)
## The pot's fire: its light by her tent, its glow on the ground by the inn.
const POT_REACH := 62.0
const POT_GLOW := 46
## Liane's light: its glass, how far it goes over the roofs, and the pale way it
## leaves in the air.
const STAR := Color(0.74, 0.89, 1.0)
const REACH := 300.0
const HAZE := 0.13
## The shrine, and its top over its foot.
const SHRINE := Vector2i(10, 5)
const SHRINE_TOP := 25.0
## How much lower the First Lamp hangs from the gate under Oskar's shield.
const LAMP_DROP := Vector2(0, 5)
## Where the ladle hangs on the pot's near pole, from the pot's foot.
const NAIL := Vector2(-11, -21)


## The node of piece `id` on `view`, null where there is none.
static func piece(view: MapView, id: String) -> Node2D:
	return view.get_meta(META, {}).get(id)


## Where piece `id` has its foot in the village, stood there or not yet.
static func stands(view: MapView, id: String) -> Vector2:
	match id:
		Keepsakes.LADLE:
			return Vector2(Keepsakes.pot(Town.done_projects(GameState.settlement)) * TILE) + Vector2(TILE / 2.0, TILE)
		Keepsakes.INGOT:
			var forge := Remembers.forge_of(view)
			return HouseArt.point(Remembers.forge_piece(view), forge.position, HEARTH) if forge != null else Vector2(BASKET * TILE) + Vector2(TILE / 2.0, TILE)
		Keepsakes.SHIELD:
			var cells: Array = view.rampart["gates"][0]["cells"]
			return HouseArt.foot_of(Rect2i(cells[0], Vector2i(cells.size(), 1)))
	return Vector2(SHRINE * TILE) + Vector2(TILE / 2.0, TILE)


func plan(view: MapView, slices: Slicer) -> void:
	var home := Keepsakes.home(GameState.progression.story_seen)
	if view.data.id == "town" and Keepsakes.LADLE in home:
		slices.add("plan_keepsakes", func() -> void: view.data.covered[Keepsakes.pot(Town.done_projects(GameState.settlement))] = true)
	elif view.data.id == "town_smith" and Keepsakes.INGOT in home:
		# Her hearth is the room's own, with the blue fire in it.
		slices.add("plan_keepsakes", func() -> void:
			for one: Dictionary in view.room["pieces"]:
				if one["name"] == "forge_hearth":
					one.merge({"name": "hearth_blue", "family": FAMILY}, true))
	elif Keepsakes.LANTERN in home and Keepsakes.SPOTS.has(view.data.id):
		# Nothing grows where the light may rest.
		slices.add("plan_keepsakes", func() -> void:
			for spot: Vector2i in Keepsakes.SPOTS[view.data.id]:
				view.bare[spot] = true)


func build(view: MapView, slices: Slicer) -> void:
	var home := Keepsakes.home(GameState.progression.story_seen)
	if home.is_empty():
		return
	slices.add("keepsakes", func() -> void:
		for id in home:
			put(view, id)
		refresh(view))


## Piece `id` on the ground as it is drawn, null where it has no place on this
## map; the one that stands already, when it does.
static func put(view: MapView, id: String) -> Node2D:
	var there := piece(view, id)
	if there != null:
		return there
	if view.data.id != "town" and not (view.data.id == Keepsakes.SAFE and id == Keepsakes.SHIELD):
		return null
	match id:
		Keepsakes.LADLE:
			there = _pot(view)
		Keepsakes.INGOT:
			there = _fire(view)
		Keepsakes.SHIELD:
			there = _shield(view)
		Keepsakes.LANTERN:
			there = _lantern(view)
	view.set_meta(META, view.get_meta(META, {}).merged({id: there}))
	return there


## What goes by the hour, not by the night: the pot's fire and steam, the
## lantern's light, and what lies in it.
static func refresh(view: MapView) -> void:
	var steps := GameState.world.steps
	var pot := piece(view, Keepsakes.LADLE)
	if pot != null:
		var hot := Keepsakes.served(steps)
		pot.get_node("cold").visible = not hot
		pot.get_node("hot").visible = hot
		(pot.get_meta("steam") as Node2D).visible = hot
		if pot.has_node("light"):
			pot.get_node("light").set_meta("unlit", not hot)
	var lantern := piece(view, Keepsakes.LANTERN)
	if lantern != null:
		var beam: Beacon = lantern.get_node("beam")
		beam.visible = Keepsakes.turning(steps)
		(beam.get_node("haze") as Sprite2D).visible = not GameState.settings.reduce_motion
		beam.light.set_meta("unlit", not beam.visible)
		beam.rests = Keepsakes.way(GameState)
	_find(view)


# --- The pieces -----------------------------------------------------------------

## `art`'s frames playing, with what shines of them over the dark.
static func _moving(art: String, fps: float, at := Vector2.ZERO) -> Node2D:
	var out := Node2D.new()
	out.position = at
	for lit: bool in [false, true]:
		var one := AnimatedSprite2D.new()
		one.sprite_frames = WorldArt.frames(FAMILY, art, fps, lit)
		one.centered = false
		one.offset = -WorldArt.foot(FAMILY, art)
		if lit:
			one.material = Lights.unshaded()
		if not GameState.settings.reduce_motion:
			one.play()
		out.add_child(one)
	return out


static func _root(view: MapView, at: Vector2) -> Node2D:
	var root := Node2D.new()
	root.position = at
	root.add_to_group("decor")
	view.actors.add_child(root)
	return root


static func _pot(view: MapView) -> Node2D:
	var cell := Keepsakes.pot(Town.done_projects(GameState.settlement))
	var root := _root(view, stands(view, Keepsakes.LADLE))
	for tub: Node in view.actors.get_children():
		# Put up on the ground as it stood: Sela's flowers make room.
		if tub != root and tub is Node2D and not tub is CharacterBody2D and Rect2(Vector2(cell * TILE), Vector2(TILE, TILE + 1)).has_point((tub as Node2D).position):
			tub.queue_free()
	cast(view, root.position, 30.0, 34.0)
	var cold := WorldArt.sprite(FAMILY, "pot_cold")
	cold.name = "cold"
	root.add_child(cold)
	var hot := _moving("pot", 6.0)
	hot.name = "hot"
	root.add_child(hot)
	var ladle := WorldArt.sprite(FAMILY, "ladle")
	ladle.name = "ladle"
	ladle.position = NAIL
	root.add_child(ladle)
	if cell == Keepsakes.BY_TENT:
		var light := Lights.make(Vector2(0, -6), POT_REACH, Lights.FIRE, Lights.FIRE_ENERGY, true)
		light.name = "light"
		root.add_child(light)
	else:
		# The avenue's lamps and the inn's are all its ground can take (Lights.PER_ITEM).
		var glow := LightsLayer.halo_of(POT_GLOW, 0.4, Lights.FIRE)
		glow.position = Vector2(0, -4)
		glow.show_behind_parent = true
		hot.add_child(glow)
		view.night_glows.append(glow)
	var steams: Array = WorldArt.about(FAMILY, "pot")["steams"]
	root.set_meta("steam", SettlementsLayer.add_smoke_thread(view, root.position + Vector2(steams[0], steams[1]) - WorldArt.foot(FAMILY, "pot"), "steam"))
	block(view, cell)
	return root


## Over her own hearth, and five marks on her door; while the forge is a ruin,
## in a basket beside her stall.
static func _fire(view: MapView) -> Node2D:
	var forge := Remembers.forge_of(view)
	var at := Vector2.ZERO
	var root: Node2D
	if forge == null:
		root = _root(view, stands(view, Keepsakes.INGOT))
		root.add_child(_moving("basket", 9.0))
		cast(view, root.position, 14.0, 20.0)
		block(view, BASKET)
		at = Vector2(0, -20)
	else:
		root = Node2D.new()
		root.add_to_group("decor")
		forge.add_child(root)
		root.add_child(_moving("forge_blue", 9.0))
		var door: Array = HouseArt.about("smith")["door"]
		var plate := Node2D.new()
		plate.name = "marks"
		plate.position = HouseArt.point(Remembers.forge_piece(view), Vector2.ZERO, [(float(door[0]) + float(door[2])) / 2.0 + 1.0, float(door[1]) + 10.0])
		for lit: bool in [false, true]:
			var one := WorldArt.sprite(FAMILY, "marks", lit)
			if lit:
				one.material = Lights.unshaded()
			plate.add_child(one)
		root.add_child(plate)
		at = HouseArt.point(Remembers.forge_piece(view), Vector2.ZERO, HEARTH)
	var light := Lights.make(at + Vector2(0, 14), BLUE_REACH, BLUE, Lights.FIRE_ENERGY, true)
	light.name = "light"
	root.add_child(light)
	return root


static func _shield(view: MapView) -> Node2D:
	var gate: Dictionary = view.rampart["gates"][0]
	var root := _root(view, stands(view, Keepsakes.SHIELD) + Vector2(0, 0.1))
	var hook := HouseArt.point(gate["piece"], root.position, HouseArt.about(gate["piece"])["hook"]) - root.position
	var hung := Node2D.new()
	hung.name = "hung"
	hung.position = hook + Vector2(0, 1)
	root.add_child(hung)
	hung.add_child(WorldArt.sprite(FAMILY, "shield"))
	var lit := WorldArt.sprite(FAMILY, "shield", true)
	lit.material = Lights.unshaded()
	lit.visible = false
	hung.add_child(lit)
	view.night_glows.append(lit)
	return root


static func _lantern(view: MapView) -> Node2D:
	var root := _root(view, stands(view, Keepsakes.LANTERN) + Vector2(0, 0.1))
	var glass := _moving("lantern", 5.0, Vector2(0, -SHRINE_TOP))
	glass.name = "glass"
	root.add_child(glass)
	var flame: Array = WorldArt.about(FAMILY, "lantern")["flame"]
	var at := glass.position + Vector2(flame[0], flame[1]) - WorldArt.foot(FAMILY, "lantern")
	view.night_glows.append(LightsLayer.add_halo(view, root.position + at, LightsLayer.LAMP_HALO, LightsLayer.LAMP_HALO_PEAK, STAR))
	var beam := Beacon.make(at, REACH, STAR)
	beam.name = "beam"
	beam.z_index = 5
	var haze := Sprite2D.new()
	haze.name = "haze"
	haze.texture = Beacon.wedge()
	haze.scale = Vector2.ONE * REACH * 2.0 / Lights.TEXTURE_PX
	haze.material = Lights.glow()
	haze.modulate = Color(STAR, HAZE)
	beam.add_child(haze)
	root.add_child(beam)
	return root


# --- What lies in its light -----------------------------------------------------

## Tonight's find on this map, laid out at nightfall and gone when it is picked
## up or the night is over: a purse in a pool of the lantern's own light.
static func _find(view: MapView) -> void:
	var spot := Keepsakes.tonight(GameState)
	var lying: Node2D = view.get_meta("lantern_find", null) if view.has_meta("lantern_find") else null
	var here: bool = spot.get("map", "") == view.data.id
	if here and not is_instance_valid(lying):
		var cell := open_ground(view.data, spot["cell"])
		var loot: Dictionary = spot["loot"]
		var ours := HamletArt.ours("find_" + String(loot.get("itemId", "")))
		lying = PatchesLayer.find(loot["itemId"], cell) if ours else PatchesLayer.pickup(WorldArt.texture("things", "pouch"), cell, 1.0)
		var halo := LightsLayer.halo_of(LightsLayer.LAMP_HALO, 0.5, STAR)
		halo.z_index = 5
		lying.add_child(halo)
		lying.add_child(Lights.make(Vector2.ZERO, 58.0, STAR, 0.8))
		lying.add_child(ChestsLayer.glint())
		lying.set_meta("cell", cell)
		view.actors.add_child(lying)
		view.set_meta("lantern_find", lying)
	elif not here and is_instance_valid(lying):
		lying.queue_free()
		view.remove_meta("lantern_find")


## Whether the find lies on `cell` of the map.
static func finds(view: MapView, cell: Vector2i) -> bool:
	var lying: Variant = view.get_meta("lantern_find") if view.has_meta("lantern_find") else null
	return is_instance_valid(lying) and (lying as Node2D).get_meta("cell") == cell


## The nearest place to `cell` where it can lie and be seen: a camp pitched
## since may stand on the spot. With open ground all round it, or open alone.
static func open_ground(map: MapData, cell: Vector2i) -> Vector2i:
	# Out from under a tree's crown, which stands up from its foot below; else
	# with room round it; else as it is.
	for room: Rect2i in [Rect2i(-1, -1, 3, 6), Rect2i(-1, -1, 3, 3), Rect2i(0, 0, 1, 1)]:
		for reach in 5:
			for y in range(-reach, reach + 1):
				for x in range(-reach, reach + 1):
					var at := cell + Vector2i(x, y)
					if maxi(absi(x), absi(y)) == reach and _clear(map, Rect2i(at + room.position, room.size)):
						return at
	return cell


static func _clear(map: MapData, room: Rect2i) -> bool:
	for y in range(room.position.y, room.end.y):
		for x in range(room.position.x, room.end.x):
			if not map.is_walkable(Vector2i(x, y)):
				return false
	return true

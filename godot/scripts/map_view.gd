class_name MapView
extends RefCounted
## areas: town rooms travel +town-age*
## One visit to a map, as drawn: the order its parts are planned and drawn
## in, each part a MapLayer's (scripts/map_layers/); what they came to, in the
## fields below, under the layer that fills them; and what the rest of the
## game asks of it. Planning it also tells the map what all that covers (house
## corners, prop feet, blocking scatter, chests), so the grid, the villagers
## and the monsters agree with the art. world.gd keeps the play: the actors,
## interaction, combat and music; standing things go into its y-sorted
## `actors` layer, everything else under it.
## A drawing stands at an `offset` (One Reach, PIX-269, step 5): the map the
## hero stands on at the world's origin, a map beside it where the plane
## puts it. What it draws under the actors (`under`: the ground, the
## invisible boxes, the door signs) and what stands among them (`stand`,
## y-sorted with the world's actors) move as one. Planning and drawing are
## lists of small units (`planning`, `building`): a map entered through a
## door runs them all at once (plan, build), the map beside the hero a few
## a frame (Neighbours), the same units, so it draws the same map.

const TILE := 16
## How many cells of ground are drawn on past the map's edges: more than the
## dock covers, so the camera looking past the south edge never shows the
## void.
const EDGE_PAD := 4
## A unit of drawing: a tile layers' physics quadrant, 16 cells square, and
## four whole rendering quadrants (LIGHT_BLOCK), laid and drawn once; the
## decor and the objects a few rows at a time; the props a handful.
const BLOCK := 16
## Each tile layer's rendering quadrant, this many cells a side. A rendering
## quadrant is one canvas item, and Godot lights a canvas item with only the
## first Lights.PER_ITEM lights that reach it: with quadrants of 16, three
## dozen fires reached one on the Night of Ash, and each light left out of one
## stopped at its edge, the ground lit and dark in straight lines. A quadrant
## of 8 is a quarter of the ground, and far fewer lights reach it
## (test_night_light). It divides BLOCK, so a unit of drawing still lays whole
## quadrants, each drawn once.
const LIGHT_BLOCK := 8
## A settlement's standing dressing's foot in its cell (MapLayer.block): the
## middle of the bottom of the cell, as every prop's.
const HAMLET_FOOT := Rect2(2, 5, 12, 11)
## Indoors and underground, the dark goes on this many cells past the map's
## edges: a map smaller than the view (every room since the camera stood
## back to CameraRig.ZOOM 3, a short dungeon floor) is shown whole in the
## middle of the screen, and round it must be the dark, not the window's
## flat grey, out to the screen's edges at any window size.
const DARK_PAD := 32
## How far off a drawing asleep has its walls (sleep), in pixels.
const AWAY := 100000
## The dark beyond a room's walls and a dungeon's rock.
const DARK := Color("0b0a0e")
## The style of the glass mountain, twenty thousand cells its own layer draws
## under the view as it goes by (SledgeSlope), and no other layer.
const SLOPE := "slope"
## The style of the mountain's top, one painting its own layer lays (SummitView),
## with what blocks a step, and the shadow of what stands on it.
const SUMMIT := "summit"

var data: MapData
## What stands among the actors goes here: this drawing's own y-sorted layer
## (`stand`) once it's built, sorted with the world's actors.
var actors: Node2D
## Where this drawing's cell (0, 0) stands in the world, in pixels: the
## origin for the map the hero stands on, its place in the plane for a map
## drawn beside it (Neighbours). Moving it moves the whole drawing.
var offset := Vector2.ZERO:
	set(value):
		offset = value
		if under != null:
			under.position = value
		if stand != null:
			stand.position = value
## The ground, the blockers and the signs, under the world's actors; and
## what stands among them, y-sorted with them (the world's actors layer).
var under: Node2D
var stand: Node2D
var _actor_layer: Node2D
## Door signs, above the world and outside the y-sort; and every light, halo
## and ember.
var props: Node2D
## Where the hero arrives, as the plan settled it.
var arrival := Vector2i.ZERO
## Drawn a few units a frame beside the hero: its tile layers drawn as each
## unit lays them, not at the frame's end, so the clock counts it; and
## `hidden` until it's whole.
var sliced := false
var hidden := false
## What each part of `build` took, in ms, when `timed` (the harness's
## `reentry`): what drawing a map beside the hero would cost part by part.
## Off, nothing is noted.
var timed := false
var took := {}

# --- The ground (GroundLayer) -------------------------------------------------

var ground: Node2D
## The ground as kept (KeptGround), and the layers drawn from it: the corner
## tiles, the cliffs standing in water, sand or a road, and the forest's
## crowns, which a map beside it stitches along their line (Neighbours).
var kept: KeptGround
var ground_layer: TileMapLayer
## The rivers and the sea, over it.
var water_layer: TileMapLayer
var rim_layer: TileMapLayer
var crown_layer: TileMapLayer
var objects_layer: TileMapLayer
## The open ground's small things.
var detail_layer: TileMapLayer
## What grows of those, in the wind (GroundDetail.growing).
var growing_layer: TileMapLayer
## The Ash's cinders, lit by nothing but themselves.
var ember_layer: TileMapLayer
## The look each street takes by the town's age (Streets.plan), and the paved
## cells its traffic has worn (Streets.worn).
var streets := {}
var worn_paving := {}
## The plans the ground is drawn from (GroundPlans), by name.
var ground_plans := {}
## How hard each cell of the village's lawns burnt (ScorchedLawns), if any did.
var burnt_lawns: Image
## Every material that reads the region's masks (region_tint.gdshaderinc), to
## hand them a neighbour's masks beside their own (GroundLayer.set_masks).
var toned: Array[ShaderMaterial] = []
var ground_tint: ShaderMaterial
## The same for the dark under the ridges' woods (crown_layer).
var canopy: ShaderMaterial
## The same for the field decor that stands still (a rock, a stump), domed
## in Light relief where the ground stays plain.
var decor_still: ShaderMaterial
## The ash healed round the lit ember lamps (Lamps.healed): cell -> what it's
## drawn as (bare earth, grass, a meadow, a grove), laid over the ground as
## drawn (look); empty elsewhere.
var healed := {}
## What a feature's layer draws a cell as, laid over the ground as drawn
## (look) after the healed ash, set in its plan: cell -> tile. Only drawn,
## the map's own cells stay as they are (the Mirefen's boardwalks, drawn as
## bridges over the fen's water).
var drawn_as := {}
## The material that draws the map's ice frozen (frozen.gdshaderinc: the
## floor's in a cave, the ground's in the open air), null on a map with none;
## and the cold lights the ice gives back.
var frozen: ShaderMaterial
var ice_lights: Array[PointLight2D] = []

# --- A dungeon floor (DungeonLayer), a room (RoomsLayer) ----------------------

## What is let into a dungeon's ground, under the rock (the ice, the stairs
## down, a boss's paving), and what is set over it, under everyone (its gates,
## its machines).
var dungeon_ground: Node2D
var dungeon_objects: Node2D
## Its ground: the tide raises its water. And the rock round its rooms, under
## the Vault's last floor a drop with lamps in it (LampsAgain).
var stone: ShaderMaterial
var rock: ShaderMaterial
## The light through a hole in its roof (RoofGarden), for the air's pass:
## {light, way, at, rain}; empty without one.
var well := {}
## Its torches on the wall, by cell.
var wall_torches: Array[Vector2i] = []
## How it is dressed as its place (DungeonLook.plan); empty on any other map.
var dressing := {}
## A room as it is laid out (RoomArt.plan); {} on any other map; and the
## ground round it, which takes the hour's light, not the room's (LightRig).
var room := {}
var yard: RoomYard

# --- What blocks a step (BlockersLayer) ---------------------------------------

var tile_layer: TileMapLayer

# --- What grows (FieldLayer, WoodsLayer) --------------------------------------

## The cells that grow no field decor, as the plan settles them: where a prop,
## a camp, a shut gate or a dungeon's entrance stands, a chest or a pickup
## lies, a villager lives, or a way leads on. No tree hides a tent or a
## pickup, and no log lies under a gate.
var bare := {}
## And those round a camp's pieces (CampsLayer.clearing) or worn bare by its
## pack (Meadow.camped), where the workings and the patches may still lie.
var clearing := {}
## The small things on its ground (GroundLayer._small), each as it grows in
## summer; the season they were last laid for, and the cells still to look at.
var small_things := {}
var turned_to := Vector4(0.0, 1.0, 0.0, 0.0)
var turning: Array = []
## Where a broad tree stands by itself, its leaves not down yet
## (GroundLayer._shed).
var sheds: Array[Vector2] = []
## Field decor that blocks: cell -> what stands there (Scatter.solid).
var solid_scatter := {}
## The field decor the drawing grew, cell -> what (Scatter.choice): the wheat,
## the stumps, stones and logs. The harness reports how many (decor=).
var field := {}
## The dead trees on the burnt rock (Woods.BURNT), cell -> which; and the
## workings dressing a mining country (AshLand.workings, drawn by GatesLayer)
## with the cells their pieces take, where nothing else is drawn.
var snags := {}
var workings := {}
var worked := {}
## What its woods grew (Woods.grows), cell -> which of the family: the
## forest's and the ridges' rim's; and over the rock the forest crowns, on
## the map and past its edges.
var woods := {}
var rim_woods := {}
## The same on another map's cells past its edges, which that map draws
## itself when it's drawn: map id -> {cell -> which}; their sprites and their
## shadows' mesh, which Neighbours hides while that map is drawn (WoodsLayer
## .show_beside); and those shadows (as `casters`).
var woods_beside := {}
var beside_nodes := {}
var beside_casters := {}
## The rims' woods' trees among the actors, in rows hidden off the screen
## (RimWoods); null until the first stands.
var rim_rows: RimWoods

# --- What stands (Props, Settlements, Gates, Camps, RuinsLayer) ----------------

## Outdoor props (MapProps): {"props", "flat", "drawn"}.
var outdoor_props := {"props": [], "flat": {}, "drawn": {}}
## Each outdoor prop's node by its cell, and the shadows' group: what a
## building rising on the town's tour lifts out and puts back.
var prop_nodes := {}
var layers := {}
## The houses that stand on the map, each with the picture it wears
## (HouseArt.plan), and the town's ruins and frames going up (HouseArt.frames);
## then, drawn, each one's root by its cells and what its shadow falls from:
## the box it is drawn in, on its foot, and its roofs (its facts' "roofs").
var homes: Array[Dictionary] = []
var frames: Array[Dictionary] = []
var houses := {}
var house_shadows := {}
## What floats, for the sea to hold its picture (reflections.gdshader): its
## waterline from x to z on the row y, and how far down it is mirrored, in
## map pixels.
var afloat := PackedVector4Array()
## The village seen from its road (Skyline.plan), on the maps that hold it as
## one block (PunyTerrain.SKYLINE_MAPS); empty elsewhere.
var skyline := {}
## The wall and its gatehouse (Rampart.plan): the town's own, the ring round
## the village on the overworld, or Greyhold's; empty elsewhere.
var rampart := {}
## A settlement's set dressing as planned (Hamlet.plan); empty elsewhere.
var hamlet := {"look": "", "pieces": [], "blocks": []}
## What the Post's routes put up on the Ashenreach (Routes.plan): the
## signposts at their forks and the waystations built, and the cells they
## block; empty elsewhere.
var routes := {"pieces": [], "blocks": [], "open": []}
## The waystations drawn on this map, by their route's place, and each one's
## ember lamp's shard alight at night: the harness reports them. And their
## post boxes: each holds the day's post as the square's does.
var waystations: Array[String] = []
var ember_lamps := {}
var post_boxes: Array[Sprite2D] = []
## The post box on the square, once the Post is open, and the post house
## behind it once built; null elsewhere.
var post_box: Sprite2D
var post_house: Node2D
## The ways on from this map (Ways.on): bare ground and rock, but for the
## gate the story bars.
var ways: Array[Dictionary] = []
## The gates still shut on this visit (Gates): drawn across their cells
## (GateArt), which block; and the cells whose objects they hide (a burnt
## bridge's planks).
var gates: Array[Dictionary] = []
var gate_hides := {}
## Each dungeon's way in drawn as an entrance in its setting (EntranceArt
## .plan): its look, pieces and the open cells they block; their cells' own
## objects (the plain mouth, the castle gate) go in gate_hides.
var entrances: Array[Dictionary] = []
## Each wild pack's camp, and the town's boards and tents: cell -> {"kind",
## ...} (CampsLayer.plan_camps): a tent two cells wide in its region's cloth by
## its home, its fire, bedroll and log.
var camps := {}
## The ruins burning on the Night of Ash: [{rect, nodes}], in Town.ruins'
## order, so the dawn can put them out one by one.
var fires: Array[Dictionary] = []
## The old stone ruins in the open (Ruins.plan) and the crofts' (Landmarks):
## what stands; empty on a map without any.
var ruins: Array[Dictionary] = []
## What stands and casts a shadow, as MapLayer.cast lays it: its foot, width
## and height, for ShadowsLayer once the rest is drawn.
var casters: Array[Vector4] = []

# --- What lies and what is read (ChestsLayer, PatchesLayer, SignsLayer) -------

## Chest id -> its sprite, to open or take it.
var chest_sprites := {}
## Gathering patches: cell -> {"id", "item"}, and each one's sprite.
var patches := {}
var patch_sprites := {}
## Where the map's wild patches may grow, shuffled (Gathering.decks), and
## the day they were dealt for: a new day deals new ones.
var patch_decks := {}
var patch_day := -1
## The door signs: {door, name, about}, for the nameplate.
var door_signs: Array = []
## Morvax's tally marks on his forge's wall; null elsewhere.
var tally_marks: SignsLayer.TallyMarks

# --- What is lit (LightsLayer) ------------------------------------------------

## Night: each lamp's flame and its cold torch for the day, and the warm
## glows of lamps and windows; set_night shows one or the other.
var lamps: Array[Dictionary] = []
var night_glows: Array[Node2D] = []
## A room's windows full of the day, shown until night.
var day_glows: Array[Node2D] = []
## What lights the map for the harness's `lamplight`: the lit windows' glass,
## a room's candles and sconces (their halos) and the day through its windows
## (their lights).
var panes: Array[Node2D] = []
var flames: Array[Node2D] = []
var beams: Array[PointLight2D] = []
## The lit windows off the town's glass (a waystation hut's, a stilt hut's and
## its halo, a tent's cloth) and the small flames outdoors (PropsLayer.burn),
## lit with `panes` one by one in the evening, each by the `cell` it says (it
## stands on its own root, not on the map).
var hut_glows: Array[Node2D] = []
## The sun's shafts into the Deepwood's glades by day.
var shafts: Array[PointLight2D] = []
var _night := -1

# --- The order ----------------------------------------------------------------

## What MapView draws through layers of their own: each adds its units where
## its kind stands in `planning` and `building`, and all are set for the hour,
## the lights before the rest (LightsLayer.set_night).
var _layers: Dictionary[String, MapLayer] = {
	"lights": LightsLayer.new(), "dungeon": DungeonLayer.new(), "rooms": RoomsLayer.new(), "ground": GroundLayer.new(),
	"blockers": BlockersLayer.new(), "signs": SignsLayer.new(), "camps": CampsLayer.new(), "patches": PatchesLayer.new(),
	"chests": ChestsLayer.new(), "props": PropsLayer.new(), "gates": GatesLayer.new(), "settlements": SettlementsLayer.new(),
	"ruins": RuinsLayer.new(), "field": FieldLayer.new(), "woods": WoodsLayer.new(), "shadows": ShadowsLayer.new(),
}
## Every feature's layers (Features, PIX-361), in `_layers` too so the hour
## sets them: their units come after the core's, in the plan and in the
## drawing before the set pieces.
var _feature_layers := Features.layers()


func _init(map_data: MapData, actor_layer: Node2D) -> void:
	data = map_data
	_actor_layer = actor_layer
	actors = actor_layer
	_layers.merge(_feature_layers)


## Decides what stands where and marks it on the map, before anything is
## drawn; returns where the hero arrives (the map's spawn when `arrival_at`
## is now covered).
func plan(arrival_at: Vector2i) -> Vector2i:
	var slices := Slicer.new()
	planning(arrival_at, slices)
	slices.finish()
	return arrival


## The plan as units on `slices`, in order (`plan` runs them at once). What
## takes longest is kept for the session (KeptGround): the village past its
## gate, the props, the blocking scatter.
func planning(arrival_at: Vector2i, slices: Slicer) -> void:
	arrival = arrival_at
	if data.style in [SLOPE, SUMMIT]:
		return
	if data.id in PunyTerrain.SKYLINE_MAPS:
		KeptGround.skyline_working(data, slices)
	slices.add("plan_houses", SettlementsLayer.plan_houses.bind(self))
	for part: String in ["rooms", "props"]:
		_layers[part].plan(self, slices)
	CampsLayer.planning(self, slices)
	for part: String in ["ruins", "gates", "settlements", "field"]:
		_layers[part].plan(self, slices)
	for layer: MapLayer in _feature_layers.values():
		layer.plan(self, slices)
	slices.add("plan_patches", PatchesLayer.deal_again.bind(self))


## Draws the map at once: its ground, the blockers and door signs under the
## actors (as the first child of `root`), then what stands among the actors.
func build(root: Node) -> void:
	var slices := Slicer.new()
	building(root, slices)
	slices.finish()
	if timed:
		took = parts_of(slices)


## What `slices` took by part: the first word of each unit's kind.
static func parts_of(slices: Slicer) -> Dictionary:
	var parts := {}
	for kind: String in slices.totals:
		var part := kind.get_slice("_", 0)
		parts[part] = float(parts.get(part, 0.0)) + float(slices.totals[kind])
	return parts


## The drawing as units on `slices`, in order (`build` runs them at once,
## Neighbours a few a frame): the ground (laid a unit at a time when
## `sliced`), the blockers a band of rows at a time, the signs, then what
## stands. The plan has run, and the units are counted from what it settled
## (the map's size, its props), never from what an earlier unit fills: the
## field's decor, counted from a list the first unit filled, came to no unit
## at all and no map grew a tree.
func building(root: Node, slices: Slicer) -> void:
	slices.add("ground_setup", _setup.bind(root))
	if data.style == SLOPE:
		_layers["lights"].build(self, slices)
		_feature_layers["sledge"].build(self, slices)
		return
	if data.style == SUMMIT:
		for layer: MapLayer in [_layers["blockers"], _layers["signs"], _layers["lights"], _feature_layers["summit"], _layers["shadows"]]:
			layer.build(self, slices)
		slices.add("rest", _rest)
		return
	# The ground's slot is a dungeon's, a room's or the open air's, each layer
	# adding its units only on its own kind of map.
	for part: String in ["dungeon", "rooms", "ground", "blockers", "signs"]:
		_layers[part].build(self, slices)
	# What stands, in the y-sorted actors' layer: the houses first, the woods
	# over the ridges last.
	slices.add_each("decor_houses", homes.size(), func(i: int) -> void: HouseArt.raise(self, homes[i]))
	slices.add_each("decor_frames", frames.size(), func(i: int) -> void: HouseArt.lay(self, frames[i]))
	if not rampart.is_empty():
		slices.add("decor_rampart", func() -> void: Rampart.raise(self))
	for part: String in ["camps", "patches", "lights", "chests", "props", "ruins", "gates", "settlements", "field", "woods"]:
		_layers[part].build(self, slices)
	for layer: MapLayer in _feature_layers.values():
		layer.build(self, slices)
	# Once everything that casts one stands.
	_layers["shadows"].build(self, slices)
	slices.add("set_pieces", SignsLayer.mark_walls.bind(self))
	slices.add("rest", _rest)


## Light relief on every plain piece drawn: the tile layers carved, what
## stands domed, what lies under the actors flat; and the lamps for the hour.
func _rest() -> void:
	Relief.dress(under, false)
	Relief.dress(stand)
	_night = -1
	set_night(Weather.lamps_lit(data, GameState.world.steps))


## The drawing's two roots: what lies under the actors (first under
## `root`), and its own y-sorted layer among the world's actors, still (a
## static drawing needs no smoothing between physics ticks).
func _setup(root: Node) -> void:
	under = Node2D.new()
	under.position = offset
	under.visible = not hidden
	under.visibility_layer |= GroundPicture.GROUND
	root.add_child(under)
	root.move_child(under, 0)
	stand = Node2D.new()
	stand.y_sort_enabled = true
	stand.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	stand.position = offset
	stand.visible = not hidden
	# And on what comes to stand among the actors later, domed.
	stand.child_entered_tree.connect(func(node: Node) -> void: Relief.dress(node))
	if _actor_layer != null:
		_actor_layer.add_child(stand)
	actors = stand


## Asleep (`on`) while it waits to be shown, or to be taken down: nothing of it
## moves, and no body of it stands in the hero's way.
func sleep(on: bool) -> void:
	for root: Node in [under, stand]:
		if root != null:
			root.process_mode = Node.PROCESS_MODE_DISABLED if on else Node.PROCESS_MODE_INHERIT
	# Tiles stand in the physics asleep or not.
	if tile_layer != null:
		tile_layer.position = Vector2(0, -AWAY) if on else Vector2.ZERO


## Takes the drawing down at once (Neighbours takes a map beside the hero
## down a few hundred nodes a frame instead).
func clear() -> void:
	# Untyped: a root already freed can't be bound to a typed loop (a
	# release build stops there), and asked twice it does nothing.
	for node: Variant in [under, stand]:
		if is_instance_valid(node):
			(node as Node).queue_free()


# --- For every layer ----------------------------------------------------------

## A cell's centre in map pixels.
static func center(cell: Vector2i) -> Vector2:
	return Vector2(cell * TILE) + Vector2(TILE, TILE) / 2.0


func ground_root(node: Node2D) -> void:
	ground = node
	under.add_child(ground)


## A tile layer of `tile_set`, drawn in rendering quadrants of LIGHT_BLOCK
## cells: every tile layer a drawing makes.
static func tile_layer_of(tile_set: TileSet) -> TileMapLayer:
	var layer := TileMapLayer.new()
	layer.tile_set = tile_set
	layer.rendering_quadrant_size = LIGHT_BLOCK
	return layer


## The dark under a room or a dungeon, on past the map's edges (DARK_PAD).
static func dark_beyond(data: MapData) -> ColorRect:
	var dark := ColorRect.new()
	dark.color = DARK
	dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dark.position = -Vector2.ONE * DARK_PAD * TILE
	dark.size = Vector2(data.size * TILE) + Vector2.ONE * DARK_PAD * TILE * 2
	return dark


# --- What the game asks of it -------------------------------------------------

## The ground as drawn: the map's, but for the village past its gate, whose
## streets and ash lie where its block's cells are, the ash healed round the
## lamps and what a feature's layer draws over it (drawn_as).
func look() -> Dictionary:
	var drawn: Dictionary = data.grid.merged(skyline["ground"], true) if not skyline.is_empty() else data.grid
	if not healed.is_empty():
		drawn = drawn.merged(healed, true)
	return drawn.merged(drawn_as, true) if not drawn_as.is_empty() else drawn


## Whether this drawing's ground is laid from the plan's tiles (the open air).
func has_ground_layers() -> bool:
	return ground_layer != null and is_instance_valid(ground_layer)


## The pixels of the piece standing on `cells` of this room (what a prompt
## stands over: a ledger open on its desk, a shelf taller than its cell); an
## empty rect for none.
func drawn_in(cells: Rect2i) -> Rect2:
	for piece: Dictionary in room.get("pieces", []):
		if piece["way"] == "stands" and cells.intersects(piece["cells"]):
			return Rect2(piece["foot"] - WorldArt.foot(piece["family"], piece["name"]), WorldArt.size(piece["family"], piece["name"])).grow(-1)
	return Rect2()


## How a room is drawn, for the harness: its shell and how many pieces stand,
## hang and lie in it, its stairs down counted.
func room_drawn() -> Dictionary:
	var names: Array = room.get("pieces", []).map(func(piece: Dictionary) -> String: return piece["name"])
	return {"shell": room.get("shell", "none"), "pieces": names.size(), "stairs": names.count("stairwell")}


## Lamps and windows for the hour: lit from dusk's end to dawn, cold by day;
## a room's windows full of the day until then. Asked every second, for the
## evening lights its windows and lamps one by one (LightsLayer
## .light_evening).
func set_night(night: bool) -> void:
	if int(night) != _night:
		_night = int(night)
		for layer: MapLayer in _layers.values():
			layer.set_night(self, night)
	LightsLayer.light_evening(self, night)
	GroundLayer.turn_year(self)


## The same again, for what was stood on it since (KeepsakeScene).
func relight() -> void:
	if _night >= 0:
		for layer: MapLayer in _layers.values():
			layer.set_night(self, _night == 1)

class_name TracksLayer
extends MapLayer
## areas: town travel story field night +overworld*
## What Hortense's story leaves about (Tracks), drawn by tools/hand/tracks.py:
## each morning's prints from the inn's back wall out by the gate, fading along
## the path under the wall; the sausage somebody dropped further on; and round
## the corner her cart, down on the side of the wheel it lost, its crates open
## and empty, a lantern lit after dark, and two pairs of eyes under it (LittleOne).

const ART := "tracks"
## The groups what it draws is in, for the feature to find.
const PRINTS := &"tracks_prints"
const SAUSAGE := &"tracks_sausage"
const LITTLE := &"tracks_little"
## The view's meta holding the lantern's glass, bright after dark.
const LIT := &"tracks_lit"
## The cells the cart blocks, its foot in the middle of their row; and its crates.
const CART := Rect2i(26, 42, 4, 1)
const CRATES := {Vector2i(26, 44): "crate_tipped", Vector2i(27, 45): "crate_empty"}
## Where the sausage lies: on the path at the corner of the wall, in sight of the
## cart, and clear of the fields the village sows there as it grows.
const DROPPED := Vector2i(32, 38)
## The way the prints go, in cells: by the inn's wall and out of the gate; then
## off the road onto the path, where they fade.
const WAY := {
	"town": [Vector2(42.7, 9.7), Vector2(42.4, 7.6), Vector2(41.3, 5.8), Vector2(40.5, 4.2), Vector2(40.3, 2.2)],
	"overworld": [Vector2(48.3, 42.0), Vector2(47.9, 40.4), Vector2(46.6, 39.0), Vector2(44.6, 38.5), Vector2(41.6, 38.4), Vector2(38.4, 38.1)],
}
## The ground a pair of prints covers, in pixels; how far each foot falls from the
## middle of its line; and the kitten's line from the puppy's. And how faint the
## prints are, the last of them all but gone.
const STRIDE := {"paw_dog": 9.0, "paw_cat": 7.0}
const FEET := {"paw_dog": 3.0, "paw_cat": 2.0}
const APART := 9.0
const INK := 0.64
const FAINTEST := 0.4
## Where each of the two is, in pixels: under the cart, behind Hortense, and out
## in the open once they trust the hero.
const KINDS := {"dog": "russet", "cat": "grey"}
const UNDER := {"dog": Vector2(445, 689), "cat": Vector2(456, 689)}
const BEHIND := {"dog": Vector2(463, 694), "cat": Vector2(482, 693)}
const OUT := {"dog": Vector2(466, 716), "cat": Vector2(499, 703)}


## The cells nothing of the country's grows on.
static func spots_on(map_id: String) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if map_id == Routes.MAP:
		for x in CART.size.x:
			out.append(CART.position + Vector2i(x, 0))
			out.append(CART.position + Vector2i(x, 1))
		out.append_array(CRATES.keys())
		out.append(DROPPED)
	return out


static func _day() -> int:
	return DayNight.minute_of(GameState.world.steps)


func plan(view: MapView, slices: Slicer) -> void:
	if view.data.id != Routes.MAP or not Tracks.waiting(GameState.progression, GameState.settlement):
		return
	slices.add("plan_tracks", func() -> void:
		for x in CART.size.x:
			view.data.covered[CART.position + Vector2i(x, 0)] = true
		for cell: Vector2i in CRATES:
			view.data.covered[cell] = true)


func build(view: MapView, slices: Slicer) -> void:
	var progression := GameState.progression
	var settlement := GameState.settlement
	if not WAY.has(view.data.id) or not Tracks.waiting(progression, settlement):
		return
	slices.add("decor_tracks", func() -> void:
		if Tracks.unsolved(progression, settlement) and Tracks.PRINTS not in progression.story_seen:
			var prints := PawPrints.new()
			prints.map_id = view.data.id
			prints.add_to_group("decor")
			prints.add_to_group(PRINTS)
			prints.visible = Tracks.printed(progression, settlement, _day())
			view.ground.add_child(prints)
		if view.data.id != Routes.MAP:
			return
		if Tracks.dropped(progression, settlement):
			var sausage := PatchesLayer.pickup(WorldArt.texture(ART, "sausage"), DROPPED, 1.0)
			sausage.add_child(ChestsLayer.glint())
			sausage.add_to_group(SAUSAGE)
			view.ground.add_child(sausage)
		_stand_cart(view))


static func _stand_cart(view: MapView) -> void:
	var foot := HouseArt.foot_of(CART)
	var root := Node2D.new()
	root.position = foot
	root.add_to_group("decor")
	var cart := WorldArt.sprite(ART, "dealer_cart")
	cart.material = see_through_material()
	root.add_child(cart)
	var glass := WorldArt.sprite(ART, "dealer_cart", true)
	glass.material = Lights.unshaded()
	view.set_meta(LIT, glass)
	glass.visible = DayNight.is_night(GameState.world.steps)
	root.add_child(glass)
	view.actors.add_child(root)
	cast(view, foot, CART.size.x * TILE, 40.0)
	var flame: Array = WorldArt.about(ART, "dealer_cart")["flame"]
	LightsLayer.add_candle(view, foot - WorldArt.foot(ART, "dealer_cart") + Vector2(flame[0], flame[1]))
	for x in CART.size.x:
		block(view, CART.position + Vector2i(x, 0))
	for cell: Vector2i in CRATES:
		var crate := WorldArt.sprite(ART, CRATES[cell])
		stand_on(view, crate, cell, Vector2(TILE / 2.0, TILE))
		block(view, cell)
	for kind: String in KINDS:
		var little := LittleOne.new(kind)
		little.add_to_group("decor")
		little.add_to_group(LITTLE)
		view.actors.add_child(little)


func set_night(view: MapView, night: bool) -> void:
	var glass: Variant = view.get_meta(LIT) if view.has_meta(LIT) else null
	if is_instance_valid(glass):
		glass.visible = night


## Every print on `map_id`, in the order they were made: {art, at (its middle, in
## the map's pixels), side (whether it goes along the map), back (left or down),
## ink (how much of it is left)}.
static func prints_on(map_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for art: String in STRIDE:
		var way: Array = WAY[map_id].map(func(cell: Vector2) -> Vector2: return cell * TILE)
		var whole := 0.0
		for leg in way.size() - 1:
			whole += (way[leg] as Vector2).distance_to(way[leg + 1])
		var gone := 0.0
		var foot := 1.0
		var left := 0.0
		for leg in way.size() - 1:
			var from: Vector2 = way[leg]
			var to: Vector2 = way[leg + 1]
			var ahead := from.direction_to(to)
			var long := from.distance_to(to)
			while left < long:
				# The kitten goes now on one side of the puppy, now on the other.
				var across := foot * float(FEET[art]) + (0.0 if art == "paw_dog" else APART * sin((gone + left) * 0.05 + 1.0))
				out.append({
					"art": art, "at": (from + ahead * left + ahead.orthogonal() * across).round(),
					"side": absf(ahead.x) > absf(ahead.y), "back": ahead.x < 0.0 if absf(ahead.x) > absf(ahead.y) else ahead.y > 0.0,
					"ink": INK if map_id == "town" else lerpf(INK, FAINTEST, (gone + left) / whole),
				})
				foot = -foot
				left += float(STRIDE[art])
			left -= long
			gone += long
	return out


## The cells they lie on.
static func trodden(map_id: String) -> Dictionary:
	var out := {}
	if WAY.has(map_id):
		for print_: Dictionary in prints_on(map_id):
			out[Vector2i((print_["at"] / TILE).floor())] = true
	return out

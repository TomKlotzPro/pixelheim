class_name MarketLayer
extends MapLayer
## areas: travel night
## What stands at the ring of old piers in the Offing: its posts and, by day,
## a cormorant on one of them; after dark the night market (MarketBoats).

## The posts, each at its foot in the isle's pixels; the bird has the first.
const POSTS: Array[Vector3i] = [
	Vector3i(253, 334, 2), Vector3i(121, 120, 0), Vector3i(423, 118, 1), Vector3i(120, 226, 3),
	Vector3i(424, 232, 2), Vector3i(122, 318, 1), Vector3i(424, 318, 0),
	Vector3i(166, 142, 3), Vector3i(378, 142, 1), Vector3i(292, 76, 0), Vector3i(252, 74, 3),
	Vector3i(290, 352, 1), Vector3i(200, 328, 3), Vector3i(340, 328, 0),
]
## Where the market's carpet lies in the castle's hall, in pixels: on the boards
## east of the pillars, where nothing else did.
const CARPET := Vector2i(454, 226)
const META := "night_market"


static func of(view: MapView) -> MarketBoats:
	return view.get_meta(META) if view != null and view.has_meta(META) and is_instance_valid(view.get_meta(META)) else null


static func px() -> Vector2:
	return Vector2(NightMarket.origin() * TILE)


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id + view.data.variant == Bearing.CASTLE and NightMarket.has("carpet", GameState):
		slices.add("lanterns_carpet", func() -> void: Jetty.flat(view, WorldArt.texture(MarketBoats.FAMILY, "carpet"), CARPET))
	if view.data.id != Offing.MAP:
		return
	Sound.warm_place("market", slices)
	slices.add("lanterns_posts", func() -> void:
		for post in POSTS:
			var sprite := WorldArt.sprite(MarketBoats.FAMILY, "post_%d" % (post.z + 1))
			sprite.position = px() + Vector2(post.x, post.y)
			sprite.material = see_through_material()
			sprite.add_to_group("decor")
			view.actors.add_child(sprite)
			float_on(view, Rect2(sprite.position - Vector2(3, 30), Vector2(6, 30))))
	slices.add("lanterns_market", func() -> void:
		var boats := MarketBoats.new()
		boats.view = view
		boats.position = Vector2.ZERO
		boats.add_to_group("decor")
		view.actors.add_child(boats)
		view.set_meta(META, boats))
	slices.add_each("lanterns_market", MarketBoats.PARTS, func(i: int) -> void: of(view).lay(i))

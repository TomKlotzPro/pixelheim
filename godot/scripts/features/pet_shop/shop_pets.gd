class_name ShopPets
extends MapLayer
## areas: town +town-age*
## Who is seen at Hortense's: on the straw in her window up to two of the kinds
## for sale, or, once the hero has one of each, the first of their own who
## stays behind; and the next of those in the basket in her yard, which one of
## them outgrows long before it gives it up.

const HOUSE := Rect2i(21, 29, 5, 4)
## How many lie in the window, and how far apart.
const SEEN := 2
const APART := 14.0
## The cushion of the yard's basket (Yards.PETS_YARD), in the map's pixels, and
## the line it is sorted on.
const BASKET := Vector2(440, 505)
const BASKET_ROW := 512.5


static func stands(id: String) -> bool:
	return id == "town" and "pet_shop" in GameState.settlement.projects


## The newest kinds first: they are what changed.
static func in_window(town: SettlementState) -> Array:
	var out := Pets.on_sale(town).map(func(row: Dictionary) -> String: return row["id"])
	out.reverse()
	return out.slice(0, SEEN) if not out.is_empty() else _behind(town).slice(0, 1)


static func in_basket(town: SettlementState) -> Array:
	return _behind(town).filter(func(id: String) -> bool: return id not in in_window(town)).slice(0, 1)


## The hero's own who aren't beside them, until they have a room at the castle.
static func _behind(town: SettlementState) -> Array:
	return [] if PetHome.open(town) else (town.pets.get("own", {}) as Dictionary).keys().filter(func(id: String) -> bool: return id != Pets.beside(town))


func build(view: MapView, slices: Slicer) -> void:
	if stands(view.data.id):
		slices.add("decor_pet_shop", keep.bind(view))


## Everybody in their place: drawn again only when somebody came or went.
static func keep(view: MapView) -> void:
	if view == null or not stands(view.data.id):
		return
	var town := GameState.settlement
	var lying := in_window(town).map(_looks.bind(town))
	var curled := in_basket(town).map(_looks.bind(town))
	var who := "%s %s" % [lying, curled]
	if view.get_meta("pet_shop", "") == who:
		return
	view.set_meta("pet_shop", who)
	for one: Variant in view.get_meta("shop_pets", []):
		if is_instance_valid(one):
			(one as Node).queue_free()
	var them: Array[Node2D] = []
	view.set_meta("shop_pets", them)
	var straw := HouseArt.point("pet_shop", HouseArt.foot_of(HOUSE), HouseArt.about("pet_shop")["straw"])
	for at in lying.size():
		# Over the house, whose foot is the row's: they lie inside its window.
		them.append(_put(view, lying[at], straw + Vector2((at - (lying.size() - 1) / 2.0) * APART, at), HOUSE.end.y * TILE + 0.5, at == 1))
	for art: Dictionary in curled:
		them.append(_put(view, art, BASKET, BASKET_ROW))


## The sheet of `id`: theirs as it is by now, or a little one for sale.
static func _looks(id: String, town: SettlementState) -> Dictionary:
	return Pets.sheet(id, Pets.age(town, id), Pets.kept(town, id)["coat"]) if Pets.owns(town, id) else Pets.sheet(id, 0, Pets.kind(id)["coats"][0]["id"])


## One of them asleep at `at`, sorted on the line `on`.
static func _put(view: MapView, art: Dictionary, at: Vector2, on: float, turned := false) -> Node2D:
	var root := Node2D.new()
	root.position = Vector2(at.x, on)
	root.add_to_group("decor")
	var alive := AnimatedSprite2D.new()
	alive.sprite_frames = Figures.frames(art)
	alive.animation = Figures.pick(alive.sprite_frames, "sleep", "down")
	alive.position.y = at.y - on + Figures.lift(art)
	alive.flip_h = turned
	if not GameState.settings.reduce_motion:
		alive.play()
	root.add_child(alive)
	view.actors.add_child(root)
	return root

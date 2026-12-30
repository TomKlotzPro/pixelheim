class_name ShopPets
extends MapLayer
## areas: town +town-age*
## Who lives at Hortense's: up to two of the kinds for sale, asleep on the
## straw in her window, and in her yard those of the hero's own who aren't
## beside them, each as old as it is by now.

## How many lie in the window, and how far apart.
const SEEN := 2
const APART := 14.0
## Where the first of them waits in the yard, then the next, in the map's
## pixels, and what they do there.
const YARD: Array[Vector2] = [Vector2(437, 497), Vector2(462, 489), Vector2(424, 516), Vector2(456, 508)]
const DOES := ["sit", "sleep", "idle", "sleep"]


static func stands(id: String) -> bool:
	return id == "town" and "pet_shop" in GameState.settlement.projects


## The newest kinds first: they are what changed.
static func in_window(town: SettlementState) -> Array:
	var out := Pets.on_sale(town).map(func(row: Dictionary) -> String: return row["id"])
	out.reverse()
	return out.slice(0, SEEN)


static func in_yard(town: SettlementState) -> Array:
	return (town.pets.get("own", {}) as Dictionary).keys().filter(func(id: String) -> bool: return id != Pets.beside(town)).slice(0, YARD.size())


func build(view: MapView, slices: Slicer) -> void:
	if stands(view.data.id):
		slices.add("decor_pet_shop", keep.bind(view))


## Everybody in their place: drawn again only when somebody came or went.
static func keep(view: MapView) -> void:
	if view == null or not stands(view.data.id):
		return
	var town := GameState.settlement
	var who := "%s %s" % [in_window(town), in_yard(town).map(func(id: String) -> String: return "%s%d" % [id, Pets.age(town, id)])]
	if view.get_meta("pet_shop", "") == who:
		return
	view.set_meta("pet_shop", who)
	for one: Variant in view.get_meta("shop_pets", []):
		if is_instance_valid(one):
			(one as Node).queue_free()
	var them: Array[Node2D] = []
	view.set_meta("shop_pets", them)
	var lying := in_window(town)
	var straw := HouseArt.point("pet_shop", HouseArt.foot_of(Rect2i(21, 29, 5, 4)), HouseArt.about("pet_shop")["straw"])
	for at in lying.size():
		var by := (at - (lying.size() - 1) / 2.0) * APART
		# Over the house, whose foot is the row's: they lie inside its window.
		var coats: Array = Pets.kind(lying[at])["coats"]
		them.append(_put(view, Pets.sheet(lying[at], 0, coats[at % coats.size()]["id"]), straw + Vector2(by, at), "sleep", at == 1, 33 * TILE + 0.5))
	var home := in_yard(town)
	for at in home.size():
		them.append(_put(view, Pets.sheet(home[at], Pets.age(town, home[at]), Pets.kept(town, home[at])["coat"]), YARD[at], DOES[at], at % 2 == 1))


## One of them at `at`, sorted on the row `on` where it isn't its own.
static func _put(view: MapView, art: Dictionary, at: Vector2, does: String, turned: bool, on := at.y) -> Node2D:
	var root := Node2D.new()
	root.position = Vector2(at.x, on)
	root.add_to_group("decor")
	var alive := AnimatedSprite2D.new()
	alive.sprite_frames = Figures.frames(art)
	alive.animation = Figures.pick(alive.sprite_frames, does, "down")
	alive.position.y = at.y - on + Figures.lift(art)
	alive.flip_h = turned
	if not GameState.settings.reduce_motion:
		alive.play()
	root.add_child(alive)
	view.actors.add_child(root)
	return root

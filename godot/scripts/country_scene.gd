class_name CountryScene
extends Node2D
## areas: town story rooms +town_house*
## What is laid out for the birth of the country (Country): on the square the
## red carpet, and either side of the fountain the standard that stays there
## (Yards.COUNTRY), its flag changing with the answer lit; then the flag let
## down along the north wall, one after the other. In the castle's war room, for
## the council table to change it, the one standard by the table. RevealScreen
## puts it there as its tour opens and takes it away as it goes.

const MAYOR := Vector2i(40, 26)
const HERO := Vector2i(40, 28)
## The envoys nearest the carpet, Maren before them; then whoever is about.
const ENVOYS_STAND: Array[Vector2i] = [Vector2i(38, 27), Vector2i(42, 28), Vector2i(38, 29), Vector2i(42, 29), Vector2i(38, 28)]
const MAREN := Vector2i(42, 27)
const VILLAGE := {
	"innkeeper": Vector2i(37, 28), "shopkeeper": Vector2i(43, 28), "smith": Vector2i(37, 30), "alchemist_vex": Vector2i(43, 29), "villager_bram": Vector2i(36, 28), "kid_pip": Vector2i(41, 29),
}
const CROWD: Array[Vector2i] = [
	Vector2i(36, 27), Vector2i(44, 27), Vector2i(44, 28), Vector2i(36, 29), Vector2i(44, 29), Vector2i(35, 28), Vector2i(45, 28), Vector2i(35, 29), Vector2i(45, 29),
]
## In the castle's war room, clear of the council table.
const BY_THE_TABLE := Vector2i(18, 8)
## Where the camera looks at the wall from, and at the feast.
const WALL := Vector2(30.5 * MapView.TILE, 4.5 * MapView.TILE)
const SUPPER := Vector2(37.5 * MapView.TILE, 27.0 * MapView.TILE)
## Who is where round the long table (Yards.FESTIVAL): the crown at its head,
## Maren beside them, the mayor at the far end, the envoys between; then
## whoever was about (ROUND), clear of the crown.
const HEAD := Vector2i(36, 27)
const FOOT := Vector2i(32, 27)
const SEATS := {
	"greyhold_mabel": Vector2i(34, 26), "frost_gunnar": Vector2i(35, 26), "elder": Vector2i(37, 26),
	"saltmere_brin": Vector2i(33, 28), "mire_pike": Vector2i(34, 28), "mines_garrick": Vector2i(35, 28),
}
const ROUND: Array[Vector2i] = [
	Vector2i(32, 28), Vector2i(32, 26), Vector2i(31, 27), Vector2i(31, 28), Vector2i(38, 27), Vector2i(39, 28), Vector2i(39, 26),
]
## Each flag that is SEEN from there is let down in DROP_S, the next a BEAT
## after it.
const SEEN := 220.0
const DROP_S := 0.35
const BEAT := 0.3
const UNFURL_S := 2.6
## The cloth on its cell's picture of the wall (tools/hand/places_walls.py).
const CLOTH := Rect2(3, 26, 11, 16)

var world: World
## The flag shown now.
var cloth: String
var device: String
var _standards: Array[Sprite2D] = []
var _left: Array[Node2D] = []
## In the hall: where its one standard stands.
var _indoors := Vector2i.ZERO


static func view() -> Vector2:
	return MapView.center(HERO) + Vector2(0, 6)


## Who must be there, and where: Maren, the five envoys, and those who have a
## word to say about it.
static func called() -> Dictionary:
	var out := {"elder": MAREN}
	for i in Realm.places().size():
		out[Realm.places()[i]["envoy"]] = ENVOYS_STAND[i]
	return out.merged(VILLAGE)


func _init(of: World, indoors := Vector2i.ZERO) -> void:
	world = of
	_indoors = indoors
	var flag := Realm.flag(GameState.settlement).split("_")
	cloth = flag[0]
	device = flag[1]
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	if _indoors == Vector2i.ZERO:
		var carpet := WorldArt.sprite("furniture", "rug_royal")
		carpet.position = MapView.center(HERO + Vector2i(0, 3)) + Vector2(0, MapView.TILE / 2.0)
		world.view.ground.add_child(carpet)
		_left.append(carpet)
	for cell: Vector2i in Yards.COUNTRY.map(func(piece: Dictionary) -> Vector2i: return piece["cell"]) if _indoors == Vector2i.ZERO else [_indoors]:
		var root := MapLayer.stand_on(world.view, Node2D.new(), cell, Vector2(0, MapView.TILE))
		_standards.append(PropsLayer.stand_thing(root, "standard_crown", Vector2(MapView.TILE / 2.0, 0)) as Sprite2D)
		_left.append(root)


## The cloth, or what is on it, as the answer lit has it.
func dye(as_cloth: String) -> void:
	cloth = as_cloth
	_hang()


func bear(as_device: String) -> void:
	device = as_device
	_hang()


func _hang() -> void:
	for standard in _standards:
		standard.texture = WorldArt.texture("things", "standard_%s_%s" % [cloth, device])


## The flag let down along the wall over WALL, from its rod, one after the
## other from the west; each then is the wall's own.
func unfurl() -> void:
	var pieces: Dictionary = Rampart.plan(world.map.grid, "town", false, "%s_%s" % [cloth, device])["pieces"]
	var hung := pieces.keys().filter(func(cell: Vector2i) -> bool: return cell.y < HERO.y and String(pieces[cell]).contains(Rampart.BANNER))
	hung.sort()
	var after := 0.0
	for cell: Vector2i in hung:
		if GameState.settings.reduce_motion or absf(MapView.center(cell).x - WALL.x) > SEEN:
			Rampart.redraw(world.view, cell, pieces[cell])
		else:
			_let_down(cell, pieces[cell], after)
			after += BEAT


func _let_down(cell: Vector2i, piece: String, after: float) -> void:
	var cut := WorldArt.texture(Rampart.FAMILY, piece)
	var shown := AtlasTexture.new()
	shown.atlas = cut.atlas
	var flag := Sprite2D.new()
	flag.centered = false
	flag.texture = shown
	flag.position = HouseArt.foot_of(Rect2i(cell, Vector2i.ONE)) + Vector2(0, 1)
	flag.offset = CLOTH.position - WorldArt.foot(Rampart.FAMILY, piece) - Vector2(0, 1)
	flag.hide()
	world.view.actors.add_child(flag)
	_left.append(flag)
	var drop := create_tween()
	drop.tween_interval(after)
	drop.tween_callback(func() -> void:
		flag.show()
		Sound.play("ui_page"))
	drop.tween_method(func(way: float) -> void:
		shown.region = Rect2(cut.region.position + CLOTH.position, Vector2(CLOTH.size.x, maxf(1.0, roundf(CLOTH.size.y * way)))), 0.0, 1.0, DROP_S).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	drop.tween_callback(func() -> void:
		Rampart.redraw(world.view, cell, piece)
		flag.queue_free())


func _exit_tree() -> void:
	for thing in _left:
		if is_instance_valid(thing):
			thing.queue_free()

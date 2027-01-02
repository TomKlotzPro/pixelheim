class_name GreatSign
extends Node2D
## areas: gathering trade
## One of the great fish as anybody sees it from the bank, or from their boat (Angling.is_about): its back
## going round under the water, and now and then a ring too wide for the small fry. Casting at it is the
## feature's (near enough, facing the water); drawn by tools/hand/great_fish.py.

const GROUP := &"great_signs"
## Cells: how near one is to cast at it from the bank, and from one's own boat; to see it the first time.
const REACH := 3.2
const FROM_BOAT := 5.0
const SEES := 8.0
## Seconds of once round, of a beat of its tail, between two rings, and that a ring lasts.
const ROUND_S := 15.0
const BEAT_S := 0.2
const RING_S := 6.0
const LASTS_S := 2.0
const FOAM := Color("e6f4ee")
## Those with something of them standing out of the water: they never turn up or down the picture.
const STAND: Array[String] = ["needle", "sunday"]

var row: Dictionary
var still := false
## Where in its round it began, and how far it is along it.
var _from := 0.0
var _back := Sprite2D.new()
var _pictures: Array[Texture2D] = []


static func here(world: World) -> Array[GreatSign]:
	var out: Array[GreatSign] = []
	out.assign(world.view.actors.get_children().filter(func(node: Node) -> bool: return node is GreatSign and not node.is_queued_for_deletion()))
	return out


## Those of this map that are about, and no others.
static func keep(world: World) -> void:
	var about := Angling.all().filter(func(one: Dictionary) -> bool: return one["map"] == world.map.id and Angling.is_about(one, GameState))
	for sign_of in here(world):
		if sign_of.row in about:
			about.erase(sign_of.row)
		else:
			sign_of.queue_free()
	for one: Dictionary in about:
		var sign_of := GreatSign.new()
		sign_of.name = "great_" + one["id"]
		sign_of.row = one
		sign_of.position = (Angling.home(one, Gathering.day_of(GameState.world.steps)) + Vector2(0.5, 0.5)) * MapView.TILE
		sign_of.still = GameState.settings.reduce_motion
		world.view.actors.add_child(sign_of)


## The one in reach of whoever faces `cell` of water, or is out in their boat; null for none.
static func in_reach(world: World, cell: Vector2i) -> GreatSign:
	var aboard := Boat.under_way()
	var from := Boat.here.position if aboard else MapView.center(cell)
	if not aboard and world.map.tile_at(cell) not in PunyTerrain.WATERS:
		return null
	for sign_of in here(world):
		if sign_of.position.distance_to(from) < (FROM_BOAT if aboard else REACH) * MapView.TILE:
			return sign_of
	return null


func _ready() -> void:
	add_to_group("decor")
	add_to_group(GROUP)
	var art: String = "sign_" + row["id"]
	if row["id"] == "mitten" and Tales.told("fishing_2", GameState):
		art += "_pair"
	for frame in 4:
		_pictures.append(WorldArt.texture(LineScreen.ART, art, frame))
	_back.texture = _pictures[0]
	_back.centered = false
	_back.offset = -WorldArt.foot(LineScreen.ART, art)
	_back.modulate.a = 0.82 if row["id"] in ["button", "cobbler"] else 1.0
	_from = float(hash(row["id"]) % 100) / 100.0
	if row["id"] == "pilot":
		# Her lights are her own, whatever the hour.
		_back.material = Lights.unshaded()
	add_child(_back)


func _process(_delta: float) -> void:
	var now := GameClock.played()
	var along := fposmod(now / ROUND_S + _from, 1.0) if not still else _from
	var reach := Vector2(row["round"][0], row["round"][1]) * MapView.TILE
	_back.position = (Vector2(cos(along * TAU), sin(along * TAU)) * reach).round()
	# Drawn with its head to the left, and turned a quarter at a time to the way it goes.
	var way := Vector2(-sin(along * TAU), cos(along * TAU)) * reach
	var upright: bool = absf(way.y) > absf(way.x) and row["id"] not in STAND
	var foot := WorldArt.foot(LineScreen.ART, "sign_" + row["id"])
	_back.rotation = 0.0 if not upright else PI / 2.0 if way.y < 0.0 else -PI / 2.0
	_back.flip_h = not upright and way.x > 0.0
	_back.offset.x = foot.x - _back.texture.get_width() if _back.flip_h else -foot.x
	_back.texture = _pictures[int(now / BEAT_S) % 4 if not still else 0]
	queue_redraw()


## The box of it, for the key's cap over it.
func figure() -> Rect2:
	return Rect2(position + _back.position - Vector2(12, 8), Vector2(24, 14))


func _draw() -> void:
	var age := fposmod(GameClock.played() + _from * RING_S, RING_S) / LASTS_S if not still else 0.5
	if age >= 1.0:
		return
	for more in 2:
		var wide := (6.0 + age * 20.0) * (1.0 - more * 0.45)
		var many := int(wide * 3.2)
		for i in many:
			if (i + more) % 4 != 0:
				draw_rect(Rect2((_back.position + Vector2(cos(TAU * i / many), sin(TAU * i / many) * 0.5) * wide).round(), Vector2(2, 1)), Color(FOAM, 0.8 * (1.0 - age)))

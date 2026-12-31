class_name GiftsScene
extends TourScene
## areas: story quest rooms +town_house* +town_hall
## The evening of the four gifts (FourGifts), before the castle's throne or in
## the Town Hall: everybody in by the door, one after the other, to their places;
## then one by one the four come up, the hero gives each what the kings took,
## they are glad of it in their own way and put down what they brought for the
## hall. RevealScreen puts it there as its tour opens and takes it away as it
## goes, and what was skipped has happened all the same (finish).

## How fast they walk, in the world's pixels a second, and how long after the one
## before each comes in.
const PACE := 96.0
const APART_S := 0.36
## From the hero's hands to theirs, over an arc so high.
const FLIGHT_S := 0.55
const RISE := 20.0
## In somebody's hand, from the middle of their feet, and held up.
const HAND := Vector2(7, -5)
const UP := Vector2(0, -15)
## The dog that answers the bell, from Greyhold.
const DOG_AFTER_S := 1.2
const FAR_DB := -16.0
## The moth's look at the room, from where the banner hangs.
const MOTH: Array[Vector2] = [Vector2(-20, -10), Vector2(-34, -26), Vector2(-6, -34), Vector2(24, -24), Vector2(30, -6), Vector2(4, -4)]

var _spots: Dictionary
var _guests: Array[Npc] = []
var _walks: Array[Tween] = []
## What the four give the hall, each till it is there.
var _to_come: Array = []
## What goes from hand to hand.
var _thing := Sprite2D.new()


func _init(of: World) -> void:
	_spots = FourGifts.SPOTS[of.map.id]
	super(of, MapView.center(_spots["hero"]))
	_to_come = of.view.room["pieces"].filter(func(piece: Dictionary) -> bool: return piece.get("of", "") == FourGifts.GIVEN)


func _ready() -> void:
	for node in get_tree().get_nodes_in_group("npcs"):
		var guest := node as Npc
		if FourGifts.is_guest(guest.data) and not guest.is_queued_for_deletion():
			# Moved by hand, as those of a tour are.
			guest.sync_to_physics = false
			guest.unmarked = true
			guest.fete = true
			_guests.append(guest)
	_thing.z_index = 6
	_thing.hide()
	add_child(_thing)


## Its stops on the tour: who comes in, then for each of the four the usher's
## call, the gift (asked for with E, or in their hand already for whoever had it
## from the Post) and what they give back; and the dance.
func stops() -> Array[Dictionary]:
	var said := FourGifts.data()
	var stop := {"at": (_spots["view"] as Vector2) * MapView.TILE, "travel": 0.2, "low": true, "sound": "ui_page"}
	var out: Array[Dictionary] = [stop.merged(said["opens"]).merged({"set": self, "hero": middle, "stays": true, "sound": "bell_ring", "play": come_in, "seconds": 0.4}, true)]
	for i in FourGifts.places().size():
		var place: Dictionary = FourGifts.places()[i]
		var had := FourGifts.home(place, GameState.progression)
		var takes := stop.merged({"line": place["takes"][0], "detail": place["takes"][1], "sound": "pickup", "play": hand_over.bind(i, had), "seconds": 0.0 if had else FLIGHT_S}, true)
		var called := stop.merged({"line": place["call"], "play": call_up.bind(i, had), "seconds": 0.0})
		if not had:
			called["asks"] = [{"label": place["give"], "then": func() -> Dictionary: return takes}]
		out.append(called)
		if had:
			out.append(takes)
		out.append(stop.merged({"line": place["back"], "sound": "fund", "play": give_back.bind(i), "seconds": 0.0}, true))
	out.append(stop.merged(said["closes"]).merged({"play": _finish_walks, "seconds": 0.2}))
	return out


## In by the door, each to the place they have, the first ones first.
func come_in() -> void:
	var door := FourGifts.door(world.map)
	var there: Array[Vector2i] = []
	for i in _guests.size():
		var guest := _guests[i]
		guest.position = MapView.center(door)
		guest.hide()
		_walk(guest, guest.home, there.duplicate(), i * APART_S)
		there.append(guest.home)


## `index` of the four up to the throne.
func call_up(index: int, had: bool) -> void:
	_settle(index)
	var who := _who(index)
	if who == null:
		return
	_walk(who, _spots["called"], _homes())
	if had:
		_hold_out(index, who.position)


## The gift goes over to them, they turn round to show it, and each is glad of it
## in their own way.
func hand_over(index: int, had: bool) -> void:
	_finish_walks()
	var who := _who(index)
	if who == null:
		return
	var from := world.player.position + UP
	var to := who.position + HAND
	_hold_out(index, to if had else from)
	_begin()
	if not had:
		_now.tween_method(func(way: float) -> void:
			_thing.position = (from.lerp(to, way) - Vector2(0, sin(way * PI) * RISE)).round(), 0.0, 1.0, seconds(FLIGHT_S))
	_now.tween_callback(who.look_to.bind(Vector2i.DOWN))
	_now.tween_interval(seconds(0.25))
	match String(FourGifts.places()[index]["item"]):
		"heir_cup":
			_now.tween_property(_thing, "position", who.position + UP + Vector2(3, 3), seconds(0.2))
			_now.parallel().tween_property(_thing, "rotation", -0.9, seconds(0.2))
			_now.tween_interval(seconds(0.7))
			_now.tween_property(_thing, "position", to, seconds(0.2))
			_now.parallel().tween_property(_thing, "rotation", 0.0, seconds(0.2))
			_now.tween_callback(_glad.bind(who))
		"heir_pick":
			for weighed in 3:
				_now.tween_property(_thing, "position", to + Vector2(0, 3), seconds(0.22)).set_trans(Tween.TRANS_SINE)
				_now.tween_property(_thing, "position", to - Vector2(0, 5), seconds(0.16)).set_trans(Tween.TRANS_SINE)
			_now.tween_property(_thing, "position", to, seconds(0.2))
		"heir_banner":
			_now.tween_property(_thing, "position", who.position + UP - Vector2(0, 9), seconds(0.25))
			_now.tween_property(_thing, "scale", Vector2.ONE, seconds(0.35)).from(Vector2(0.2, 1)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			_now.tween_callback(_let_the_moth_out)
		"heir_bell":
			_now.tween_callback(func() -> void: Sound.play("bell_ring", true, 1.6, -4.0))
			for swung in 3:
				_now.tween_property(_thing, "rotation", 0.5, seconds(0.12))
				_now.tween_property(_thing, "rotation", -0.5, seconds(0.12))
			_now.tween_property(_thing, "rotation", 0.0, seconds(0.12))
			_now.tween_interval(seconds(DOG_AFTER_S))
			_now.tween_callback(func() -> void: Sound.play("wolf_hurt", true, 1.3, FAR_DB))


## What they brought for the hall, there from now on, and they go back to where
## they stood.
func give_back(index: int) -> void:
	_finish_walks()
	_put_down(index)
	Sound.play("equip")
	var who := _who(index)
	if who != null:
		_thing.hide()
		_walk(who, who.home, _homes(), 0.5)


## Everything as the scene leaves it, however much of it was seen: as the tour
## goes (RevealScreen.on_done).
func finish() -> void:
	_settle(_to_come.size())
	for guest in _guests:
		# Their body told at once: else it brings whoever just moved back to the throne.
		guest.force_update_transform()
		guest.sync_to_physics = true


## Everybody in their place and what the first `given` of the four brought set
## down: Esc goes from name to name, over their way back.
func _settle(given: int) -> void:
	_finish_walks()
	_thing.hide()
	for i in given:
		_put_down(i)
	for guest in _guests:
		guest.show()
		guest.place_at(guest.home)


func _put_down(index: int) -> void:
	var piece: Dictionary = _to_come[index]
	if piece.is_empty():
		return
	_to_come[index] = {}
	RoomsLayer.set_down(world.view, piece)
	world.fx.dust(piece["foot"], true)


func _who(index: int) -> Npc:
	return _one("gifts_" + String(FourGifts.places()[index]["who"]))


func _homes() -> Array:
	return _guests.map(func(guest: Npc) -> Vector2i: return guest.home)


## `who` on foot to the cell `to`, round those on `others`.
func _walk(who: Npc, to: Vector2i, others: Array, after := 0.0) -> void:
	var line := Curve2D.new()
	for cell in FourGifts.way(world.map, Packs.cell_of(who.position), to, others):
		line.add_point(MapView.center(cell))
	var walk := create_tween()
	walk.tween_interval(seconds(after))
	walk.tween_callback(who.show)
	if line.point_count > 1:
		walk.tween_method(func(gone: float) -> void: who.walked(line.sample_baked(gone)), 0.0, line.get_baked_length(), seconds(line.get_baked_length() / PACE))
	walk.tween_callback(func() -> void:
		who.position = MapView.center(to)
		who.reset_physics_interpolation()
		who.gait.halt()
		who.look_to(Vector2i.UP if to == _spots["called"] else FourGifts.side(who.data["face"])))
	_walks.append(walk)


func _finish_walks() -> void:
	for walk in _walks:
		if walk.is_valid():
			walk.custom_step(60.0)
	_walks.clear()
	_begin()


func _hold_out(index: int, at: Vector2) -> void:
	_thing.texture = ItemIcons.texture(FourGifts.places()[index]["item"])
	_thing.position = at
	_thing.rotation = 0.0
	_thing.scale = Vector2.ONE
	_thing.show()


func _glad(who: Npc) -> void:
	if not GameState.settings.reduce_motion:
		RevealScreen.hop(who, 2)


## It has lived in there for a hundred years. It has a look at the room, and goes
## back in.
func _let_the_moth_out() -> void:
	if GameState.settings.reduce_motion:
		return
	var picture := Image.create(5, 3, false, Image.FORMAT_RGBA8)
	for wing: Vector2i in [Vector2i(0, 0), Vector2i(4, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(3, 1), Vector2i(4, 1)]:
		picture.set_pixelv(wing, Color("e8c99b"))
	picture.set_pixel(2, 1, Color("80594d"))
	picture.set_pixel(2, 2, Color("80594d"))
	var moth := Sprite2D.new()
	moth.texture = ImageTexture.create_from_image(picture)
	moth.z_index = 7
	moth.position = _thing.position
	add_child(moth)
	var beats := moth.create_tween().set_loops()
	beats.tween_property(moth, "scale:x", 0.4, 0.07)
	beats.tween_property(moth, "scale:x", 1.0, 0.07)
	var flies := moth.create_tween()
	for spot in MOTH:
		flies.tween_property(moth, "position", _thing.position + spot, 0.42).set_trans(Tween.TRANS_SINE)
	flies.tween_property(moth, "position", _thing.position, 0.4)
	flies.tween_callback(moth.queue_free)

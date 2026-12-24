class_name MineCarts
extends Node2D
## areas: dungeon combat +shafts*
## The mine's carts (the Blackiron Shafts' idea to play with): an ore cart
## stands at the end of its rail (a map's `track` cells, its own the `cart`
## one). Struck, or pushed with E, it rumbles a beat, arrows on the rail
## before it, and runs to the rail's other end, faster than anybody walks.
## Whoever it meets, hero, companion or foe, is bowled over by one blow: the
## same share of their health, a turn on the floor, and off the rail they go.
## Rocks fallen on a rail (`rubble`) it breaks through, given a run-up;
## standing nose to them it has none, and goes the other way. Its numbers are
## depths.json's (the dungeon's `idea`).
##
## A cart only ever comes to rest at an end of its rail and can be sent from
## there again, so where everything may stand is a matter of cells alone,
## which is what lets test_mine_carts walk every state of a floor to every
## way out. Nothing is saved: a floor left, or a fall, puts them all back.

const TRACK := "track"
const CART := "cart"
const ROCKS := "rubble"

## Where the cart is drawn in its cell (DungeonArt's `cart`).
const DRAWN := Rect2(1, 0, 14, 13)
## The room a cart takes as it goes: whoever's feet are in it are met.
const WIDE := Vector2(14, 14)
## How far to a body's side a blow still finds a cart (Reach).
const RADIUS := 7.0
## How long whoever is bowled over takes to land beside the rail.
const THROW_S := 0.22
## How often a second a cart about to go rattles from side to side.
const RATTLE := 18.0
## The arrows on the rail before a cart: their half, their colours.
const ARROW := [Vector2(-2, -4), Vector2(2, 0), Vector2(-2, 4)]


## One cart on its rail.
class Cart extends RefCounted:
	## The rail, end to end, and which of its cells the cart stands on.
	var cells: Array[Vector2i] = []
	var at := 0
	## The way it goes along them, +1 or -1; 0 while it stands.
	var way := 0
	## Seconds before it sets off, then the pixels it has run.
	var rumble := 0.0
	var gone := 0.0
	## Whoever it has met this run, once each, by id.
	var met: Array[int] = []
	var body: StaticBody2D
	var sprite: Node2D


var view: MapView
var carts: Array[Cart] = []
## The rocks still lying on the rails: cell -> what blocks there.
var rocks := {}
## Runs begun this visit, and whom they bowled over: the hero, foes, and the
## companion.
var runs := 0
var bowled := [0, 0, 0]
var _rocks_drawn: TileMapLayer
var _arrows := Node2D.new()


# --- The rule ------------------------------------------------------------------

## Whether `map` has a cart to send.
static func on(map: MapData) -> bool:
	return map.grid.values().has(CART)


## The rails on `map`, each its cells from one end to the other.
static func rails_of(map: MapData) -> Array[Array]:
	var left := {}
	for cell: Vector2i in map.grid:
		if map.grid[cell] in [TRACK, CART, ROCKS]:
			left[cell] = true
	var out: Array[Array] = []
	for cell: Vector2i in left.keys():
		if not left.has(cell) or _beside(left, cell).size() > 1:
			continue
		var rail: Array[Vector2i] = [cell]
		left.erase(cell)
		while not _beside(left, rail[-1]).is_empty():
			rail.append(_beside(left, rail[-1])[0])
			left.erase(rail[-1])
		out.append(rail)
	return out


static func _beside(cells: Dictionary, cell: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for step: Vector2i in BlackIce.WAYS:
		if cells.has(cell + step):
			out.append(cell + step)
	return out


## The way a cart at `at` goes along `cells` when it is sent: to the other
## end, or, on a rail with `rocks` left right before it, away from them.
static func way_of(cells: Array[Vector2i], at: int, rocks_left: Dictionary) -> int:
	if at == cells.size() - 1 or (at > 0 and rocks_left.has(cells[at + 1])):
		return -1
	return 1


## Where it comes to rest, going `way`.
static func end_of(cells: Array[Vector2i], way: int) -> int:
	return cells.size() - 1 if way > 0 else 0


## The middle of a cart `gone` pixels from `at`, on its way to its rest.
static func place_of(cells: Array[Vector2i], at: int, way: int, gone: float) -> Vector2:
	var run := minf(gone / MapView.TILE, absi(end_of(cells, way) - at)) if way != 0 else 0.0
	var from := Packs.middle(cells[at + way * floori(run)])
	return from.lerp(Packs.middle(cells[at + way * ceili(run)]), fposmod(run, 1.0))


## Where one bowled off `cell` lands: the nearest open ground that is no
## rail and no way out, by the open cells round it.
static func aside(map: MapData, cell: Vector2i) -> Vector2i:
	var seen := {cell: true}
	var next: Array[Vector2i] = [cell]
	while not next.is_empty():
		var here: Vector2i = next.pop_front()
		if map.is_walkable(here) and not map.portals.has(here) and map.tile_at(here) not in [TRACK, CART, ROCKS]:
			return here
		for step: Vector2i in BlackIce.WAYS:
			if not seen.has(here + step) and map.is_walkable(here + step):
				seen[here + step] = true
				next.append(here + step)
	return cell


# --- The floor's own carts --------------------------------------------------------

func _init(of_view: MapView) -> void:
	view = of_view
	name = "mine_carts"
	var laid := MapView.tile_layer_of(DungeonArt.tileset())
	add_child(laid)
	_rocks_drawn = MapView.tile_layer_of(PunyDungeon.sheet().tileset)
	add_child(_rocks_drawn)
	for rail: Array[Vector2i] in rails_of(view.data):
		var cart := Cart.new()
		cart.cells = rail
		for i in rail.size():
			var ways := 0
			for other: int in [i - 1, i + 1]:
				if other >= 0 and other < rail.size():
					ways |= DungeonLook.way_bit(rail[other] - rail[i])
			DungeonArt.place(laid, rail[i], DungeonArt.rail(ways))
			match view.data.tile_at(rail[i]):
				CART:
					cart.at = i
				ROCKS:
					rocks[rail[i]] = _block(rail[i])
					PunyDungeon.sheet().place(_rocks_drawn, rail[i], PunyDungeon.BOULDERS[absi(hash(rail[i])) % PunyDungeon.BOULDERS.size()])
		cart.body = _block(rail[cart.at])
		var drawn := Sprite2D.new()
		drawn.texture = DungeonArt.texture("cart")
		drawn.centered = false
		cart.sprite = MapLayer.stand_on(view, drawn, rail[cart.at], Vector2.UP)
		carts.append(cart)
	_arrows.draw.connect(_draw_arrows)
	# A warning reads in the dark as by day.
	Lights.unshade(_arrows)
	add_child(_arrows)
	_shut()


func _numbers() -> Dictionary:
	return Depths.idea(view.data.id)


func _block(cell: Vector2i) -> StaticBody2D:
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(MapView.TILE, MapView.TILE)
	shape.shape = box
	body.add_child(shape)
	body.position = Packs.middle(cell)
	add_child(body)
	return body


## The cells a standing cart and the rocks left shut.
func _shut() -> void:
	view.data.shut = {}
	for cell: Vector2i in rocks:
		view.data.shut[cell] = true
	for cart in carts:
		if cart.way == 0 or cart.rumble > 0.0:
			view.data.shut[cart.cells[cart.at]] = true


## The cart standing on `cell`, or null: none that is already on its way.
func standing(cell: Vector2i) -> Cart:
	for cart in carts:
		if cart.way == 0 and cart.cells[cart.at] == cell:
			return cart
	return null


## A cart sent on its way: it rumbles first.
func send(cart: Cart) -> void:
	cart.way = way_of(cart.cells, cart.at, rocks)
	cart.rumble = float(_numbers()["rumble"])
	cart.gone = 0.0
	cart.met.clear()
	runs += 1
	Sound.play("forge_strike")
	Sound.play("rumble")
	_arrows.queue_redraw()


func _physics_process(delta: float) -> void:
	var world := get_tree().current_scene as World
	# Drawn ahead, or already left: nobody is here to send one.
	if world == null or world.view != view:
		return
	for cart in carts:
		if cart.way == 0:
			if _struck(world.player, cart):
				send(cart)
		elif cart.rumble > 0.0:
			cart.rumble -= delta
			if cart.rumble <= 0.0:
				cart.body.collision_layer = 0
				_ground_changed(world)
			_stand(cart)
		else:
			_run(world, cart, delta)


## Whether the hero's blow finds `cart` this tick: as it would a foe there
## (Player.struck), a shot stopped by a wall or by a foe standing nearer.
func _struck(hero: Player, cart: Cart) -> bool:
	if not (hero.attacking and hero.striking):
		return false
	var at := Packs.middle(cart.cells[cart.at])
	var from := hero.global_position
	var swing := Reach.swing(hero.art["attack"])
	return Reach.lands(from, hero.facing, at, RADIUS, swing) \
		and Packs.can_see(view.data, Packs.cell_of(from), cart.cells[cart.at]) \
		and not (swing.get("shot", false) and hero.struck().any(func(foe: Enemy) -> bool: return from.distance_to(foe.global_position) < from.distance_to(at)))


## Its sprite where it is now, rattling before it goes (not with Reduce
## motion: the arrows alone say so then).
func _stand(cart: Cart) -> void:
	cart.sprite.position = place_of(cart.cells, cart.at, cart.way, cart.gone) + Vector2(-1, 1) * MapView.TILE / 2.0
	if cart.rumble > 0.0 and not GameState.settings.reduce_motion:
		cart.sprite.position.x += 1 if int(cart.rumble * RATTLE) % 2 == 0 else -1


func _run(world: World, cart: Cart, delta: float) -> void:
	var was := floori(cart.gone / MapView.TILE)
	cart.gone += float(_numbers()["speed"]) * delta
	var here := place_of(cart.cells, cart.at, cart.way, cart.gone)
	_stand(cart)
	if floori(cart.gone / MapView.TILE) != was:
		_arrows.queue_redraw()
		# A joint in the rail every other cell: one a cell is a drum roll.
		if was % 2 == 0:
			Sound.play("step_planks")
			world.atmosphere.sparks(here + Vector2(0, 5))
	for cell: Vector2i in rocks.keys():
		if cell in cart.cells and Packs.middle(cell).distance_to(here) < MapView.TILE:
			_break(world, cell)
	for who in _standing_in(world, Rect2(here - WIDE / 2.0, WIDE)):
		_meet(cart, who, here)
	if cart.gone >= absi(end_of(cart.cells, cart.way) - cart.at) * MapView.TILE:
		_arrive(world, cart)


## Whoever has their feet in `room`, up and not being thrown already: the
## hero, the companion beside them, foes.
func _standing_in(world: World, room: Rect2) -> Array[Node2D]:
	var out: Array[Node2D] = []
	var feet := Rect2(Player.BODY_AT - Player.BODY / 2.0, Player.BODY)
	var hero := world.player
	if not (hero.dead or hero.stepping) and room.intersects(Rect2(hero.global_position + feet.position, feet.size)):
		out.append(hero)
	var friend := world.companion
	if Fought.up(friend) and friend.is_physics_processing() and room.intersects(Rect2(friend.global_position + feet.position, feet.size)):
		out.append(friend)
	for node: Node in get_tree().get_nodes_in_group("mobs"):
		var foe := node as Enemy
		if foe != null and not foe.dying and not foe.faded and foe.is_physics_processing() \
			and room.intersects(Rect2(foe.global_position - Enemy.FEET / 2.0, Enemy.FEET)):
			out.append(foe)
	return out


## One blow a run for whoever stands in the way, hero, companion or foe: the
## same share of their health and as long on the floor. A roll or a ward that
## takes the blow keeps them on their feet.
func _meet(cart: Cart, who: Node2D, here: Vector2) -> void:
	if who.get_instance_id() in cart.met:
		return
	cart.met.append(who.get_instance_id())
	var crush := float(_numbers()["crush"])
	var dazed := {"kind": "stun", "chance": 1.0, "turns": int(_numbers()["daze"]), "power": 0}
	var took := 0
	if who is Player:
		var had := GameState.hero.hp
		(who as Player).take_hit(ceili(int(GameState.hero.stats["maxHp"]) * crush), here, dazed)
		took = had - GameState.hero.hp
		bowled[0] += int(took > 0)
	elif who is Companion:
		took = (who as Companion).take_hit(ceili((who as Companion).most() * crush))
		bowled[2] += int(took > 0)
	else:
		var foe := who as Enemy
		var had := int(foe.fighter["hp"])
		foe.take_hit(ceili(int(foe.fighter["maxHp"]) * crush), here, dazed, false, "hit_blunt", true)
		took = had - int(foe.fighter["hp"])
		bowled[1] += int(took > 0)
	if took > 0 and not (who is Player and (who as Player).dead or who is Enemy and (who as Enemy).dying):
		_throw(who)


## `who` thrown clear of the rail, as a step no blow can reach.
func _throw(who: Node2D) -> void:
	var hero := who as Player
	if hero != null:
		hero.stepping = true
	else:
		who.set_physics_process(false)
	var thrown := who.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	thrown.tween_property(who, "global_position", Packs.middle(aside(view.data, Packs.cell_of(who.global_position))), THROW_S).set_ease(Tween.EASE_OUT)
	thrown.tween_callback(func() -> void:
		if hero != null:
			hero.stepping = false
		else:
			who.set_physics_process(true))


## Rocks on the rail broken through: gone for this visit.
func _break(world: World, cell: Vector2i) -> void:
	(rocks[cell] as Node).queue_free()
	rocks.erase(cell)
	_rocks_drawn.erase_cell(cell)
	_ground_changed(world)
	Sound.play("ruin_falls")
	world.fx.dust(Packs.middle(cell))
	world.camera_rig.shake(3.0, 0.2)


## At its rail's end: it stands there now, and nobody under it.
func _arrive(world: World, cart: Cart) -> void:
	cart.at = end_of(cart.cells, cart.way)
	cart.way = 0
	cart.gone = 0.0
	_stand(cart)
	_arrows.queue_redraw()
	Sound.play("hit_blunt")
	world.fx.dust(Packs.middle(cart.cells[cart.at]))
	# One who rolled under it, or has a foot over the edge, is set back off.
	var cell := cart.cells[cart.at]
	for who in _standing_in(world, Rect2(cell * MapView.TILE, Vector2.ONE * MapView.TILE)):
		_throw(who)
	cart.body.position = Packs.middle(cell)
	cart.body.collision_layer = 1
	_ground_changed(world)


## What is shut has changed: every foe finds its way again, and so does the
## companion.
func _ground_changed(world: World) -> void:
	_shut()
	if world.companion != null:
		world.companion.ground_changed()
	for node: Node in get_tree().get_nodes_in_group("mobs"):
		if node is Enemy:
			(node as Enemy).ground_changed()


## The way a cart is about to come, and still has to: an arrow a cell on the
## rail before it, dark-rimmed, so it is told by its shape.
func _draw_arrows() -> void:
	for cart in carts:
		if cart.way == 0:
			continue
		var to := end_of(cart.cells, cart.way)
		var i := cart.at + cart.way * (floori(cart.gone / MapView.TILE) + 1)
		while (to - i) * cart.way >= 0:
			var along := Vector2(cart.cells[i] - cart.cells[i - cart.way]).angle()
			var line := PackedVector2Array(ARROW.map(func(point: Vector2) -> Vector2: return Packs.middle(cart.cells[i]) + point.rotated(along)))
			_arrows.draw_polyline(line, UiStyle.NIGHT, 5.0)
			_arrows.draw_polyline(line, UiStyle.GOLD, 2.0)
			i += cart.way


## The report's carts=: where each stands on its rail (or that it is going),
## the rocks left, the runs begun and whom they bowled over.
func describe() -> String:
	var each := PackedStringArray()
	for cart in carts:
		each.append("%d/%d" % [cart.at, cart.cells.size() - 1] if cart.way == 0 else ("rumbling" if cart.rumble > 0.0 else "going"))
	return "%s rocks %d runs %d bowled %d %d %d" % ([" ".join(each), rocks.size(), runs] + bowled)

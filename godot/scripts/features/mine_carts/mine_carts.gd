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
## In its boss's hall (the Seam Warden's) the rail lies half buried, its cart
## under the rocks, till the roof he brings down at half his health throws
## them off it (his `act`). Sent from there it rolls back by itself, so it is
## there to be sent again; met, it costs him his `cart`: the share `crush` of
## his health, whatever he was at, and `open` seconds before he is up again.
##
## A cart only ever comes to rest at an end of its rail and can be sent from
## there again, so where everything may stand is a matter of cells alone,
## which is what lets test_mine_carts walk every state of a floor to every
## way out. Nothing is saved: a floor left, or a fall, puts them all back.

const TRACK := "track"
const CART := "cart"
const ROCKS := "rubble"

## The room a cart takes as it goes: whoever's feet are in it are met.
const WIDE := Vector2(14, 14)
## And past it below the rail, for a foe: drawn taller than its feet are, one a
## row nearer stands before the cart, which was seen to go through it unharmed.
const BELOW := 12.0
## How far to a body's side a blow still finds a cart (Reach).
const RADIUS := 7.0
## How long whoever is bowled over takes to land beside the rail.
const THROW_S := 0.22
## How often a second a cart about to go rattles from side to side.
const RATTLE := 18.0
## In a boss's hall: how long the roof coming down on a cart is told, and the
## cart rolling back, and how many cells round it the roof falls.
const TOLD_S := 1.4
const FALLS := 1.5
## How long that hall's cart rests at the far end before it rolls back.
const RESTS_S := 0.8
## The mine's own sheet (DungeonArt), and the rocks on a cart, each by its foot
## from the cart's: its ore shows between them, so the hall promises it.
const ART := "dungeon_mine"
const HEAP := [Vector2(-9, -6), Vector2(10, -3), Vector2(-1, 1)]
## The arrows on the rail before a cart: their half, their colours, and how
## faint they are before one the hero only faces.
const ARROW := [Vector2(-2, -4), Vector2(2, 0), Vector2(-2, 4)]
const FACED := 0.55
## How near a cart the hero first hears what one does, in cells.
const NEAR := 3.0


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
	## The rocks it lies under, null for one free to go.
	var heap: Node2D
	## Where a boss's hall has it roll back to, -1 for one that stays where it
	## is sent, and the seconds before it does.
	var home := -1
	var rests := 0.0


var view: MapView
var carts: Array[Cart] = []
## The rocks still lying on the rails: cell -> what blocks there.
var rocks := {}
## Runs begun this visit, and whom they bowled over: the hero, foes, and the
## companion.
var runs := 0
var bowled := [0, 0, 0]
var _boulders := {}
var _arrows := Node2D.new()
## The cart the hero faces, standing: its arrows show the way it would go.
var _faced: Cart


# --- The rule ------------------------------------------------------------------

## Whether `map` has a cart to send.
static func on(map: MapData) -> bool:
	return map.grid.values().has(CART)


## Whether the carts of `map_id` lie under the rocks: its boss's hall, till he
## is no more.
static func under_rocks(map_id: String) -> bool:
	var boss := String(Depths.floor_of(map_id).get("boss", ""))
	return boss != "" and boss not in GameState.progression.hunted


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
	for rail: Array[Vector2i] in rails_of(view.data):
		var cart := Cart.new()
		cart.cells = rail
		for i in rail.size():
			match view.data.tile_at(rail[i]):
				CART:
					cart.at = i
				ROCKS:
					rocks[rail[i]] = _block(rail[i])
					_boulders[rail[i]] = DungeonLayer.stand(view, "boulder", DungeonLayer.foot_of(rail[i]))
		cart.body = _block(rail[cart.at])
		cart.sprite = DungeonLayer.stand(view, "cart_full", DungeonLayer.foot_of(rail[cart.at]))
		if under_rocks(view.data.id):
			cart.home = cart.at
			cart.heap = Node2D.new()
			for at: Vector2 in HEAP:
				var rock := WorldArt.sprite(ART, "boulder")
				rock.position = at
				cart.heap.add_child(rock)
			cart.sprite.add_child(cart.heap)
		else:
			_lay(cart)
		carts.append(cart)
	_arrows.draw.connect(_draw_arrows)
	# A warning reads in the dark as by day.
	Lights.unshade(_arrows)
	add_child(_arrows)
	_shut()


## A boss's hall's rail once its cart is free of the rocks: its iron whole
## again, over what the ground shows of it (DungeonLook).
func _lay(cart: Cart) -> void:
	if String(Depths.floor_of(view.data.id).get("boss", "")) == "":
		return
	for i in cart.cells.size():
		var rail := WorldArt.sprite(ART, "rail_%d" % DungeonLook.ways_of(cart.cells, i))
		rail.position = DungeonLayer.foot_of(cart.cells[i]) + Vector2.DOWN
		rail.light_mask |= Lights.FLOOR
		add_child(rail)
		move_child(rail, 0)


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
		if cart.way == 0 and cart.heap == null and cart.cells[cart.at] == cell:
			return cart
	return null


## Whether a cart free to go stands within NEAR cells of `cell`.
func near(cell: Vector2i) -> bool:
	return carts.any(func(cart: Cart) -> bool: return cart.way == 0 and cart.heap == null and Vector2(cart.cells[cart.at] - cell).length() <= NEAR)


## Whether a cart lies on `cell` under the rocks.
func buried(cell: Vector2i) -> bool:
	return carts.any(func(cart: Cart) -> bool: return cart.heap != null and cart.cells[cart.at] == cell)


## The roof brought down by `foe` (its act): told round each cart under the
## rocks, as his blows are, and it strikes whoever still stands there.
func roof_falls(world: World, foe: Enemy) -> void:
	for cart in carts:
		if cart.heap != null:
			Telegraph.mark(world, Telegraph.circle(Packs.middle(cart.cells[cart.at]), FALLS * MapView.TILE), TOLD_S, _uncover.bind(cart, foe.get_instance_id()))


func _uncover(shape: PackedVector2Array, cart: Cart, foe_id: int) -> void:
	var world := get_tree().current_scene as World
	if world == null or world.view != view:
		return
	var foe := instance_from_id(foe_id) as Enemy
	if foe != null and not foe.dying:
		for who in Fought.caught(world, Fought.inside(shape), [get_instance_id()]):
			Fought.hurt(world, who, foe.fighter, float(foe.named["act"]["move"]["power"]), Packs.middle(cart.cells[cart.at]))
	clear(cart)
	Sound.play("ruin_falls")
	world.camera_rig.shake(5.0, 0.4)
	for cell in cart.cells:
		world.fx.dust(Packs.middle(cell))


## The rocks off `cart`: it stands on a clear rail, free to be sent.
func clear(cart: Cart) -> void:
	if cart.heap != null:
		cart.heap.queue_free()
		cart.heap = null
		_lay(cart)


## A cart sent on its way: it rumbles first, `rumble` seconds.
func send(cart: Cart, rumble := float(_numbers()["rumble"])) -> void:
	cart.way = way_of(cart.cells, cart.at, rocks)
	cart.rumble = rumble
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
	var faced := standing(world.interaction.facing_cell())
	if faced != _faced:
		_faced = faced
		_arrows.queue_redraw()
	for cart in carts:
		if cart.heap != null:
			continue
		if cart.way == 0:
			cart.rests -= delta
			if _struck(world.player, cart):
				world.hud.hints.hint_learnt("cart")
				send(cart)
			elif cart.home >= 0 and cart.at != cart.home and cart.rests <= 0.0:
				send(cart, TOLD_S)
		elif cart.rumble > 0.0:
			cart.rumble -= delta
			if cart.rumble <= 0.0:
				cart.body.collision_layer = 0
				_ground_changed(world)
			_stand(cart)
		else:
			_run(world, cart, delta)


## Whether the hero's blow finds `cart` this tick: as it would a foe there
## (PlayerSwing.struck), a shot stopped by a wall or by a foe standing nearer.
func _struck(hero: Player, cart: Cart) -> bool:
	if not (hero.attacking and hero.swing.striking):
		return false
	var at := Packs.middle(cart.cells[cart.at])
	var from := hero.global_position
	var swing := Reach.swing(hero.art["attack"])
	return Reach.lands(from, hero.facing, at, RADIUS, swing) \
		and Packs.can_see(view.data, Packs.cell_of(from), cart.cells[cart.at]) \
		and not (swing.get("shot", false) and hero.swing.struck().any(func(foe: Enemy) -> bool: return from.distance_to(foe.global_position) < from.distance_to(at)))


## Its sprite where it is now, rattling before it goes (not with Reduce
## motion: the arrows alone say so then).
func _stand(cart: Cart) -> void:
	cart.sprite.position = place_of(cart.cells, cart.at, cart.way, cart.gone) + Vector2(0, MapView.TILE / 2.0)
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
		if foe == null or foe.dying or foe.faded or not foe.is_physics_processing():
			continue
		# One grown past its kind (a boss) is met by its body's width: a cart
		# would pass right through one standing beside the rail.
		var wide := Enemy.FEET if Enemy.growth(foe.fighter) == 1 else Vector2.ONE * Enemy.body_of(foe.fighter).x
		if room.grow_side(SIDE_BOTTOM, BELOW).intersects(Rect2(foe.global_position - wide / 2.0, wide)):
			out.append(foe)
	return out


## One blow a run for whoever stands in the way, hero, companion or foe: the
## same share of their health and as long on the floor. A roll or a ward that
## takes the blow keeps them on their feet. A boss it costs what his act says
## (`cart`), and it stops whatever he was at.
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
		var costs: Dictionary = foe.named.get("act", {}).get("cart", {})
		if costs.is_empty():
			foe.take_hit(ceili(int(foe.fighter["maxHp"]) * crush), here, dazed, false, "hit_blunt", true)
		else:
			var brain := foe.brain as EliteBrain
			brain.interrupt()
			foe.take_hit(ceili(int(foe.fighter["maxHp"]) * float(costs["crush"])), here, null, false, "hit_blunt", true)
			brain.stagger(float(costs["open"]))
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
	(_boulders[cell] as Node).queue_free()
	_ground_changed(world)
	Sound.play("ruin_falls")
	world.fx.dust(Packs.middle(cell))
	world.camera_rig.shake(3.0, 0.2)


## At its rail's end: it stands there now, and nobody under it.
func _arrive(world: World, cart: Cart) -> void:
	cart.at = end_of(cart.cells, cart.way)
	cart.way = 0
	cart.gone = 0.0
	cart.rests = RESTS_S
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
			(node as Enemy).route.ground_changed()


## Seconds until a cart on its way reaches one standing at `spot`, INF when
## none will: what the harness's hero reads off the arrows.
func due(spot: Vector2) -> float:
	var soonest := INF
	var room := Rect2(spot + Player.BODY_AT - (Player.BODY + WIDE) / 2.0, Player.BODY + WIDE)
	for cart in carts:
		if cart.way == 0:
			continue
		var most := absi(end_of(cart.cells, cart.way) - cart.at) * MapView.TILE
		var ahead := cart.gone
		while ahead <= most and not room.has_point(place_of(cart.cells, cart.at, cart.way, ahead)):
			ahead += 2.0
		if ahead <= most:
			soonest = minf(soonest, cart.rumble + (ahead - cart.gone) / float(_numbers()["speed"]))
	return soonest


## The way a cart is about to come, and still has to: an arrow a cell on the
## rail before it, dark-rimmed, so it is told by its shape. Fainter, the way
## the one the hero faces would go: whoever pushes from the rail sees it.
func _draw_arrows() -> void:
	for cart in carts:
		if cart.way == 0 and cart != _faced:
			continue
		var way := cart.way if cart.way != 0 else way_of(cart.cells, cart.at, rocks)
		var shown := 1.0 if cart.way != 0 else FACED
		var to := end_of(cart.cells, way)
		var i := cart.at + way * (floori(cart.gone / MapView.TILE) + 1)
		while (to - i) * way >= 0:
			var along := Vector2(cart.cells[i] - cart.cells[i - way]).angle()
			var line := PackedVector2Array(ARROW.map(func(point: Vector2) -> Vector2: return Packs.middle(cart.cells[i]) + point.rotated(along)))
			_arrows.draw_polyline(line, Color(UiStyle.NIGHT, shown), 5.0)
			_arrows.draw_polyline(line, Color(UiStyle.GOLD, shown), 2.0)
			i += way


## The report's carts=: where each stands on its rail (or that it is going, or
## buried still), the rocks left, the runs begun and whom they bowled over.
func describe() -> String:
	var each := PackedStringArray()
	for cart in carts:
		if cart.heap != null:
			each.append("buried")
			continue
		each.append("%d/%d" % [cart.at, cart.cells.size() - 1] if cart.way == 0 else ("rumbling" if cart.rumble > 0.0 else "going"))
	return "%s rocks %d runs %d bowled %d %d %d" % ([" ".join(each), rocks.size(), runs] + bowled)

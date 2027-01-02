class_name BrewedLayer
extends MapLayer
## areas: trade town
## What Vex's three lessons leave in the village (tale_alchemy_*.json), drawn by tools/hand/brew_things.py: bubbles that
## don't burst, about their business over the square; the mayor's hedge, which was knee-high; and the black tree by
## Maren's door, with the one bough of it that flowers from the morning after.

const ART := "brew_things"
const HEDGE := Vector2i(44, 20)
## Where it is dug in again once the post house has its ground, and over the king's pond once the crown's garden has that.
const HEDGE_LAWN := Vector2i(55, 31)
const HEDGE_PARK := Vector2i(135, 40)
const TREE := Vector2i(25, 11)


static func hedge_at() -> Vector2i:
	if not Post.house_built(GameState.settlement):
		return HEDGE
	return HEDGE_PARK if Royal.GARDENS in GameState.settlement.projects else HEDGE_LAWN


static func hedge_grown() -> bool:
	return Tales.told("alchemy_2", GameState) or Tales.beat("alchemy_2", GameState).get("id", "") == "judged"


static func tree_flowers() -> bool:
	return Tales.told("alchemy_3", GameState) or Tales.beat("alchemy_3", GameState).get("id", "") == "judged" and Tales.mornings("alchemy_3", GameState) == 0


static func bubbles_out() -> bool:
	return Tales.told("alchemy_1", GameState) or Tales.beat("alchemy_1", GameState).get("id", "") == "judged"


func plan(view: MapView, slices: Slicer) -> void:
	if view.data.id == "town" and GameState.settlement.town_tier > 0:
		slices.add("plan_brewed", func() -> void:
			for cell: Vector2i in [hedge_at(), TREE]:
				view.bare[cell] = true
				view.patches.erase(cell)
				view.data.covered[cell] = true
			# The crate of apples in the gap behind it showed through its boughs. On a copy: the plan is kept.
			view.outdoor_props = view.outdoor_props.merged({"props": view.outdoor_props["props"].filter(func(prop: Dictionary) -> bool: return prop["cell"] != TREE + Vector2i.UP)}, true))


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id != "town" or GameState.settlement.town_tier == 0:
		return
	slices.add("brewed", func() -> void:
		_stand(view, hedge_at(), "hedge_mayor" if hedge_grown() else "hedge_low")
		var earth := WorldArt.sprite(ART, "earth")
		earth.position = Vector2(TREE * TILE) + Vector2(8, 14)
		view.ground.add_child(earth)
		if tree_flowers():
			var down := WorldArt.sprite(ART, "petals")
			down.position = Vector2(TREE * TILE) + Vector2(4, 18)
			view.ground.add_child(down)
			var falls := Petals.new()
			falls.position = Vector2(TREE * TILE) + Vector2(0, TILE)
			view.actors.add_child(falls)
		_stand(view, TREE, "tree_flower" if tree_flowers() else "tree_black")
		if bubbles_out():
			view.actors.get_parent().add_child(Bubbles.new()))


## The moment Pip blows: there they are, all from where he stands.
static func let_out(world: World) -> void:
	var over := world.view.actors.get_parent()
	if over.get_node_or_null(^"bubbles") != null:
		return
	var bubbles := Bubbles.new()
	over.add_child(bubbles)
	var pip := world.get_tree().get_nodes_in_group("npcs").filter(func(who: Npc) -> bool: return who.data["id"] == "kid_pip")
	if not pip.is_empty() and not GameState.settings.reduce_motion:
		for one in bubbles.all:
			one["at"] = pip[0].position + Vector2(0, -18) + one["go"]


static func _stand(view: MapView, cell: Vector2i, piece: String) -> void:
	var sprite := WorldArt.sprite(ART, piece)
	var root := stand_on(view, sprite, cell, Vector2(TILE / 2.0, TILE - 1))
	root.name = "brewed_" + piece
	see_through(sprite)
	block(view, cell)
	var size := WorldArt.texture(ART, piece).get_size()
	cast(view, Vector2(cell * TILE) + Vector2(TILE / 2.0, TILE - 1), size.x * 0.7, size.y)


## A petal or two on their way down from it, whatever the month.
class Petals:
	extends Node2D

	const MANY := 4
	const FALLS_S := 5.0
	var _age := 0.0


	func _process(delta: float) -> void:
		if not GameState.settings.reduce_motion:
			_age += delta
			queue_redraw()


	func _draw() -> void:
		for i in MANY:
			var far := fposmod(_age / FALLS_S + i * 0.27, 1.0)
			var at := Vector2(2 + i * 5 - 14 + sin(far * 9.0 + i) * 5.0, -34 + i * 3 + far * 36.0).round()
			draw_rect(Rect2(at, Vector2(2, 1)), Color(0.97, 0.82, 0.86, minf(1.0, (1.0 - far) * 5.0)))


## Fourteen of them, and Gerald. They go round whoever walks through them; nothing bursts them.
class Bubbles:
	extends Node2D

	const MANY := 15
	const OVER := Rect2(Vector2(25, 19) * 16, Vector2(26, 14) * 16)
	## How near one lets the hero come, and how hard it goes aside.
	const AWAY := 26.0
	var all: Array[Dictionary] = []


	func _ready() -> void:
		name = "bubbles"
		z_index = 3
		var lot := RandomNumberGenerator.new()
		lot.seed = 11
		for i in MANY:
			all.append({"at": OVER.position + Vector2(lot.randf(), lot.randf()) * OVER.size, "big": i == 0, "frame": lot.randi() % 4, "phase": lot.randf() * TAU, "go": Vector2.from_angle(lot.randf() * TAU) * lot.randf_range(4, 9)})


	func _process(delta: float) -> void:
		if GameState.settings.reduce_motion:
			return
		var world := get_tree().current_scene as World
		var hero := world.player if world != null else null
		for one in all:
			one["phase"] += delta
			one["at"] += (one["go"] + Vector2(sin(one["phase"] * 0.9), cos(one["phase"] * 1.3)) * 5.0) * delta
			if is_instance_valid(hero):
				var off: Vector2 = one["at"] - (hero.position - Vector2(0, 14))
				if off.length() < AWAY:
					one["at"] += off.normalized() * (AWAY - off.length()) * 4.0 * delta
			for axis in 2:
				if one["at"][axis] < OVER.position[axis] and one["go"][axis] < 0.0 or one["at"][axis] > OVER.end[axis] and one["go"][axis] > 0.0:
					one["go"][axis] *= -1.0
		queue_redraw()


	func _draw() -> void:
		for one in all:
			if one["big"]:
				GestureScreen.piece_on(self, ART, "bubble", int(one["phase"] * 1.4) % 2, one["at"])
			else:
				GestureScreen.piece_on(self, "brewery", "bubble", one["frame"], one["at"], Color("dceefa"))

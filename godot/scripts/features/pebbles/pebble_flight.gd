class_name PebbleFlight
extends Control
## areas: town story quest
## A pebble on its way to the jar, as somebody lays it (Pebbles.did): from them, or from
## the hero where nobody is by, in a small arc to the tag that comes in at the screen's
## edge, where it rings like a glass and the tag says whose it is. Two seconds, one at a
## time, after the talk; with Reduce motion the tag alone.

const FLIES_S := 0.65
const STAYS_S := 1.7
const SLIDES_S := 0.18
## How high it is thrown, on the canvas.
const ARC := 70.0
## The glass's note for each, the lighter the higher.
const RINGS := {Pebbles.WHITE: 2.0, Pebbles.GREY: 1.7, Pebbles.BLACK: 1.4}

## What it says, for the report.
var words := ""
var _art: BookSheet
var _stone: TextureRect


## `id`'s pebble, laid just now.
static func fly(world: World, id: String) -> PebbleFlight:
	var flight := PebbleFlight.new()
	flight.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flight._art = BookSheet.of("jar")
	world.hud.root.add_child(flight)
	flight._throw(world, Pebbles.deed(id).merged({"id": id, "colour": Pebbles.colour(id, GameState)}))
	return flight


static func said(pebble: Dictionary) -> String:
	var whose := JournalJar.whose(pebble)
	match pebble["colour"]:
		Pebbles.BLACK:
			return Text.t("%s: a black pebble") % whose
		Pebbles.GREY:
			return Text.t("%s: only grey, now") % whose
	return Text.t("%s: a white pebble") % whose


func _throw(world: World, pebble: Dictionary) -> void:
	words = said(pebble)
	var still: bool = GameState.settings.reduce_motion
	var mark: Dictionary = _art.marks["tag"]
	var px := UiStyle.reading(18)
	var wide: float = ceilf(Book.wide(words, px, true) / Book.PX) + mark["words"] + mark["end"]
	# Under the clock, its thread off the screen's edge.
	position = Vector2(Touch.DESIGN.x - wide * Book.PX, mark["top"] * Book.PX).round()
	_art.stretch(self, "jar/tag", Vector2.ZERO, wide)
	BookSheet.say(self, words, Vector2(mark["words"], mark["middle"]), px, UiStyle.INK, true)
	var sizes: Array = _art.marks["sizes"]
	var look := PebbleHeap.look(pebble, sizes.size() / PebbleHeap.WEIGHTS)
	var corner := [roundi(mark["stone"] - sizes[look][0] / 2.0), roundi(mark["middle"] - sizes[look][1] / 2.0)]
	_stone = _art.stamp(self, "jar/stones", corner, PebbleHeap.COLOURS.find(pebble["colour"]) * sizes.size() + look)
	var rests := _stone.position
	var rings := func() -> void: Sound.play("pebble", false, RINGS[pebble["colour"]])
	var goes := create_tween()
	if still:
		rings.call()
	else:
		var from := _from(world, pebble["who"]) - position - _stone.size * Book.PX / 2.0
		var in_at := position.x
		position.x = Touch.DESIGN.x
		goes.tween_property(self, "position:x", in_at, SLIDES_S).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		goes.parallel().tween_method(func(share: float) -> void:
			# In the screen's own room: the tag still comes in under it.
			_stone.position = (from.lerp(rests, share) - Vector2(position.x - in_at, sin(share * PI) * ARC)).round(), 0.0, 1.0, FLIES_S).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		goes.tween_callback(rings)
	goes.tween_interval(STAYS_S * (1.5 if GameState.settings.large_text else 1.0))
	if not still:
		goes.tween_property(self, "position:x", Touch.DESIGN.x, SLIDES_S).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	goes.tween_callback(queue_free)


## On the canvas, over the head of `id` when they are in sight, else of the hero.
func _from(world: World, id: String) -> Vector2:
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		if villager.data.get("id", "") == id and not villager.away and world.camera_rig.in_view(villager.global_position):
			var head := world.hud.to_screen(villager.figure())
			return Vector2(head.get_center().x, head.position.y)
	return world.hud.to_screen(Rect2(world.player.global_position + Player.OVER, Vector2.ZERO)).position

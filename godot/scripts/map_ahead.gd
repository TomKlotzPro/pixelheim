class_name MapAhead
extends Node
## areas: travel
## The next map drawn ahead of a door (PIX-616): hidden under the map the
## hero is leaving, a few units a frame, while the door's fade runs over a
## world still alive. Until then a door, a gate or a stair built its map
## whole in one frame, and the picture stood still for it (35 ms a shop, a
## third of a second the Reach's first visit; Tom: « des fois le jeu lag un
## peu, problème de chargement ? »). It is MapView's own units, as
## Neighbours runs them for a map beside the hero's, but with the frame to
## itself: `BUDGET_MS` of it by the clock, and a kind of unit not yet timed
## run wherever its turn comes (Slicer.eager), so a door opens within its
## fade. Arrival takes the drawing once it is whole (`_draw_map`) and
## shows it in the old one's place.
## It works while the tree is paused, and under a world held still (the
## first map of a world started over, built under Loading's dark).
## The place past the village's gate is begun sooner, as the hero comes up to
## it (Arrival.look_ahead), and `waits` whole till they walk through.

## Milliseconds of each frame spent drawing: with the world's own few it
## keeps a browser's frame near a 60 Hz one.
const BUDGET_MS := 10.0
## The same while the hero is still at play, on their way to the gate.
const WALKING_MS := 4.0

## So many units a frame instead, whatever they take (the harness's
## `ahead`: stepped, a run lives the same frames on any machine).
const UNITS_A_FRAME := 12

## How long a unit of each kind has taken at most, for the session, shared
## by every map drawn ahead: a kind known not to fit what is left of a frame
## waits for the next. A room's and a dungeon's floor are each one unit (17
## and 27 ms in a browser), and so are the ridge's sheets read back off the
## graphics card (Seam.ridge_unit's first, 14 ms in a browser: PIX-663):
## known as long from the start, so each has a frame to itself the first
## time too.
static var _learned := {"ground_room": 20.0, "dungeon_plan": 15.0, "dungeon_line": 15.0, "ground_dungeon": 30.0, "plan_ridge_sheets": 15.0}

var view: MapView
## How many units a frame (the harness's `ahead`); 0: by the clock.
var counted := 0:
	set(value):
		counted = value
		_slices.counted = value > 0
## How many frames it has worked in.
var frames := 0
## Milliseconds of each frame it may take.
var budget := BUDGET_MS
## Drawn while the hero still walks the place left: asleep till it is shown,
## or its walls would stand in their way.
var waits := false:
	set(value):
		waits = value
		view.sleep(value)
## What it was drawn from while it `waits`: how things stood, and the place's
## cells (Arrival.look_ahead).
var drawn_from: Array[int] = [0, 0]
var _slices := Slicer.new()


## `place` planned and drawn for a hero arriving at `arrival`, as units not
## yet run: the ground worked out first where it isn't kept, as a map
## beside the hero's is (Neighbours._draw).
func draw(world: World, place: MapData, arrival: Vector2i) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_slices.eager = true
	_slices.learn_from(_learned)
	view = MapView.new(place, world.actors)
	view.sliced = true
	view.hidden = true
	# The plane first, for a map on it (kept after the first asking).
	if ReachPlane.holds(place.id):
		Neighbours.plane_units(_slices)
	KeptGround.decks_working(place, _slices)
	view.planning(arrival, _slices)
	_slices.add("plan_kept", func() -> void:
		if GroundLayer.open_air(view):
			view.kept = KeptGround.working(place, view.look(), MapView.EDGE_PAD, _slices)
		_slices.add("plan_draw", func() -> void: view.building(world, _slices)))


func _process(_delta: float) -> void:
	if whole():
		return
	frames += 1
	_slices.run(counted if counted > 0 else budget)
	if waits:
		view.sleep(true)


## One more unit of work to do ahead with the drawing (the art of who will
## stand in it, Arrival.draw_ahead).
func also(kind: String, run: Callable) -> void:
	_slices.add(kind, run)


## What is heard at `place` (audio.json's), decoded ahead too.
func heard(place: String) -> void:
	Sound.warm_place(place, _slices)


## Whether the drawing is whole: every unit run.
func whole() -> bool:
	return _slices.done()


## Everything left at once (a harness run, stepped, lives the same frames
## on any machine; a door asked through before its map was whole).
func finish() -> void:
	_slices.finish()
	if waits:
		view.sleep(true)


## Whether `node` is part of the drawing.
func holds(node: Node) -> bool:
	return (view.stand != null and view.stand.is_ancestor_of(node)) or (view.under != null and view.under.is_ancestor_of(node))


## The drawing, whole and shown, and this gone: the world's to keep.
func take() -> MapView:
	finish()
	waits = false
	view.sliced = false
	view.hidden = false
	view.under.visible = true
	view.stand.visible = true
	queue_free()
	return view


## The drawing given up (the world went elsewhere meanwhile), and this gone.
func drop() -> void:
	_slices.cancel()
	view.clear()
	queue_free()


## Work under way is given up with the world (its units hold the slicer).
func _exit_tree() -> void:
	_slices.cancel()

class_name WatchBells
extends Node2D
## areas: dungeon combat +cellars*
## The watch bells of the Greyhold cellars (their idea to play with): Captain
## Hale's watch is fifty years dead and still on duty, and the bell at a post
## still calls it. Rung with E, or struck by a blow, a shot or a spell, a
## bell's ring goes out over the floor as far as it is heard, and each Hollow
## Guard and Skeleton it reaches stands to attention (Enemy.fall_in): one at
## peace marches to the bell and stays there a while, away from what it kept;
## one in a fight freezes where it is for a moment. Ghosts were never on the
## rolls, and one with a name of its own takes no orders - but the Captain
## himself, an old soldier, who has a bell in his own hall and stands to it
## where he is, his shield down, longer than his men do (the seconds his
## `salutes` says). The bell then swings until it may be rung again, and
## whoever answered it is deaf to every other as long, so no fight is won by
## ringing alone. A floor's `roll` is its named bells, to be rung in the order
## of their watches: each answers in its keeper's own words, and the last
## raises the bars of a cell. The numbers are depths.json's (the dungeon's
## `idea`, a floor's `roll`). Nothing is saved: the bars stand open once what
## they kept is taken, and no way needs a bell (test_watch_bells walks them
## all).

const BELL := "bell"
## How fast a ring goes out, px a second, and how long it is seen once out.
const SWEEP := 400.0
const FADES := 0.4
## How near a hero stands, in cells, to see how far a bell is heard and who
## would answer it, and how strongly that shows.
const NEAR := 2.6
const FAINT := 0.55
const DASHES := 40
const BRASS := Color("fbe08a")
## How far it leans as it swings (half as far, held, with Reduce motion on),
## in radians, how fast, and over how long it settles, in seconds.
const LEANS := 0.6
const SWINGS := 7.0
const SETTLES := 8.0
## How thick a blow finds it, and where its words rise, off its middle.
const THICK := 6.0
const SAYS := Vector2(0, -34)
## How far the bars go up for each watch that answers, in pixels; how long
## the roll's bells take to be ready again after one out of turn.
const NOTCH := 4.0
const AGAIN := 1.0


## A bell where it hangs: its cell and its middle, when it was last rung and
## when it may be again, whom that ring has reached, the places by it still
## free, and what swings.
class Bell:
	var cell: Vector2i
	var at: Vector2
	var rung := -INF
	var again := -INF
	var reached: Array[int] = []
	var places: Array[Vector2i] = []
	var sprite: Sprite2D


var view: MapView
var bells: Array[Bell] = []
## Rings and foes that fell in, this visit.
var rung := 0
var fell_in := 0
## The harness's (`ringing`): each rung whenever it helps the hero.
var by_itself := false
## The roll call: the floor's `roll`, how many of its bells have answered in
## their order, whether its bars are up, and what bars the way till then.
var roll: Dictionary
var answered := 0
var open := true
var _bars: StaticBody2D
var _grilles: Array[Sprite2D] = []
## The bell the hero stands by, and those shown they would answer it.
var _near: Bell
var _shown: Array[int] = []
var _drew := false

static var _art: Array[Texture2D] = []


# --- The rule ------------------------------------------------------------------

## Whether `fighter` is of the watch `numbers` lists, and has no name of its
## own: a named foe, the week's legend and one with a grudge take no orders,
## but one that `salutes`.
static func of_the_watch(numbers: Dictionary, fighter: Dictionary) -> bool:
	return fighter["id"] in numbers["watch"] and (Hunts.named(String(fighter.get("named", ""))).has("salutes") \
		or not ["named", "legend", "grudge"].any(func(own: String) -> bool: return fighter.has(own)))


## The roll call with `cell`'s bell rung after `so_far` answered in `order`:
## how many have now, 0 for one out of turn. The first watch's bell always
## begins it again.
static func call_roll(order: Array[Vector2i], so_far: int, cell: Vector2i) -> int:
	return so_far + 1 if order[so_far] == cell else int(order[0] == cell)


## The bell's lean, `left` seconds before it may be rung again: it swings
## till then, settling, and hangs straight once it may; `still`, for Reduce
## motion, it is held askew instead.
static func lean(left: float, still: bool) -> float:
	if left <= 0.0:
		return 0.0
	return LEANS * 0.5 if still else LEANS * minf(1.0, left / SETTLES) * cos(left * SWINGS)


## Where the watch falls in at `bell`: the open cells nearest it by foot,
## `hero`'s own and those beside it left free.
static func places(map: MapData, bell: Vector2i, hero: Vector2i) -> Array[Vector2i]:
	const MOST := 8
	var out: Array[Vector2i] = []
	var seen := {bell: true}
	var next: Array[Vector2i] = [bell]
	while not next.is_empty() and out.size() < MOST:
		var here: Vector2i = next.pop_front()
		if here != bell and maxi(absi(here.x - hero.x), absi(here.y - hero.y)) > 1:
			out.append(here)
		for step: Vector2i in BlackIce.WAYS:
			var beside := here + step
			if not seen.has(beside) and map.is_walkable(beside) and not map.portals.has(beside):
				seen[beside] = true
				next.append(beside)
	return out


# --- The floor's own bells -------------------------------------------------------

func _init(of_view: MapView) -> void:
	view = of_view
	name = "watch_bells"
	Lights.unshade(self)
	for cell in Tide.cells_of(view.data, BELL):
		var bell := Bell.new()
		bell.cell = cell
		bell.at = MapView.center(cell)
		bell.sprite = _hang(cell)
		bells.append(bell)
	var floor_entry := Depths.floor_of(view.data.id)
	for pinned: Dictionary in floor_entry.get("notes", []):
		_pin(Vector2i(int(pinned["x"]), int(pinned["y"])))
	roll = floor_entry.get("roll", {})
	if not roll.is_empty():
		for watch: Dictionary in roll["bells"]:
			view.door_signs.append({"door": Vector2i(int(watch["x"]), int(watch["y"])), "name": watch["name"], "about": "", "node": null, "over": 18.0})
		open = Interactables.chests_on(view.data.id).any(func(chest: Dictionary) -> bool: return chest["id"] == roll["chest"] and GameState.spoils.is_opened(chest))
	if not open:
		_bar()


## tag_bell's pieces, cut once a session: its post, the bell off it, and that
## bell without its pull, for the heads of those it calls.
static func _pieces() -> Array[Texture2D]:
	if _art.is_empty():
		var post := HamletArt.picture("tag_bell")
		var bell := post.get_region(_hangs())
		post.fill_rect(_hangs(), Color.TRANSPARENT)
		for image: Image in [post, bell, bell.get_region(Rect2i(0, 0, bell.get_width(), bell.get_width()))]:
			_art.append(ImageTexture.create_from_image(image))
	return _art


## Where the bell hangs in the picture, as its painter says; it swings on
## its `hook`.
static func _hangs() -> Rect2i:
	var at: Array = WorldArt.about("things", "tag_bell")["hangs"]
	return Rect2i(at[0], at[1], at[2], at[3])


static func mark() -> Texture2D:
	return _pieces()[2]


func _hang(cell: Vector2i) -> Sprite2D:
	var post := Sprite2D.new()
	post.texture = _pieces()[0]
	post.centered = false
	var root := MapLayer.stand_on(view, post, cell, HamletArt.corner("tag_bell"))
	var bell := Sprite2D.new()
	bell.texture = _pieces()[1]
	bell.centered = false
	var at: Array = WorldArt.about("things", "tag_bell")["hook"]
	var hook := Vector2(at[0], at[1])
	bell.offset = Vector2(_hangs().position) - hook
	bell.position = post.position + hook
	root.add_child(bell)
	return bell


## What is pinned to a wall to be read: the parchment under a dagger of the
## rooms' tables (RoomArt).
func _pin(cell: Vector2i) -> void:
	var sheet := Sprite2D.new()
	var cut := AtlasTexture.new()
	cut.atlas = RoomArt.texture("map_dagger")
	cut.region = Rect2(2, 1, 17, 12)
	sheet.texture = cut
	sheet.position = MapView.center(cell)
	add_child(sheet)


func _bar() -> void:
	_bars = StaticBody2D.new()
	for bar: Dictionary in roll["bars"]:
		var cell := Vector2i(int(bar["x"]), int(bar["y"]))
		view.data.shut[cell] = true
		var shape := CollisionShape2D.new()
		shape.shape = RectangleShape2D.new()
		(shape.shape as RectangleShape2D).size = Vector2(MapView.TILE, MapView.TILE)
		shape.position = MapView.center(cell)
		_bars.add_child(shape)
		var grille := Sprite2D.new()
		var cut := AtlasTexture.new()
		cut.atlas = load(PunyDungeon.SHEET)
		cut.region = Rect2(PunyDungeon.GRILLE % PunyDungeon.COLUMNS * MapView.TILE, PunyDungeon.GRILLE / PunyDungeon.COLUMNS * MapView.TILE, MapView.TILE, MapView.TILE)
		grille.texture = cut
		grille.position = MapView.center(cell)
		add_child(grille)
		_grilles.append(grille)
	add_child(_bars)


func _numbers() -> Dictionary:
	return Depths.idea(view.data.id)


func _since(bell: Bell) -> float:
	return GameClock.played() - bell.rung


func _hears() -> float:
	return float(_numbers()["hears"]) * MapView.TILE


## The bell on `cell`, null for none.
func at_cell(cell: Vector2i) -> Bell:
	for bell in bells:
		if bell.cell == cell:
			return bell
	return null


func is_ready(bell: Bell) -> bool:
	return GameClock.played() >= bell.again


## `bell` rung, unless it still swings: true when it was.
func ring(world: World, bell: Bell) -> bool:
	if not is_ready(bell):
		return false
	rung += 1
	bell.rung = GameClock.played()
	bell.again = bell.rung + float(_numbers()["rests"])
	bell.reached.clear()
	bell.places = places(view.data, bell.cell, world.player_cell)
	Sound.play("bell_ring")
	_call_roll(world, bell)
	return true


func _physics_process(_delta: float) -> void:
	var world := get_tree().current_scene as World
	if world == null or world.view != view:
		return
	var still := GameState.settings.reduce_motion
	_near = null
	var nearest := NEAR * MapView.TILE
	for bell in bells:
		var apart := world.player.global_position.distance_to(bell.at)
		if apart < nearest and is_ready(bell):
			nearest = apart
			_near = bell
		if by_itself and is_ready(bell) and _watch_by(bell).any(func(foe: Enemy) -> bool: return foe.hunting):
			ring(world, bell)
		_call_out(world, bell)
		bell.sprite.skew = lean(bell.again - GameClock.played(), still)
	_foretell()
	# Drawn while there is a ring to see, and once more to take it back.
	var draws := _near != null or bells.any(func(bell: Bell) -> bool: return _since(bell) < _hears() / SWEEP + FADES)
	if draws or _drew:
		queue_redraw()
	_drew = draws


## Those of the watch within hearing of `bell` who would answer it now.
func _watch_by(bell: Bell) -> Array[Enemy]:
	var out: Array[Enemy] = []
	for node: Node in get_tree().get_nodes_in_group("mobs"):
		var foe := node as Enemy
		if foe != null and foe.global_position.distance_to(bell.at) <= _hears() and foe.hears_bells(_numbers()):
			out.append(foe)
	return out


## The ring going out from `bell`: whoever it has just reached falls in.
func _call_out(world: World, bell: Bell) -> void:
	var out := _since(bell) * SWEEP
	if out > _hears() + SWEEP * 0.1:
		return
	for node: Node in get_tree().get_nodes_in_group("mobs"):
		var foe := node as Enemy
		if foe == null or foe.dying or foe.get_instance_id() in bell.reached or foe.global_position.distance_to(bell.at) > minf(out, _hears()):
			continue
		bell.reached.append(foe.get_instance_id())
		if foe.hears_bells(_numbers()):
			var place := foe.global_position
			# In a fight, or the Captain at his post: where it is, for a breath.
			var stays := not foe.hunting and foe.named.is_empty()
			if stays and not bell.places.is_empty():
				place = Packs.middle(bell.places[0])
				bell.places.remove_at(0)
			foe.fall_in(bell.at, place, float(foe.named.get("salutes", _numbers()["stays" if stays else "holds"])), float(_numbers()["rests"]))
			fell_in += 1
			if not foe.named.is_empty():
				world.fx.float_text(Text.t("Present!"), foe.global_position + Vector2(0, -40), BRASS, true, foe)
		elif foe.fighter["id"] == "ghost":
			world.fx.float_text(Text.t("Never enlisted"), foe.global_position + Vector2(0, -26), Color(0.75, 0.9, 1.0), false, foe)


## Who would answer the bell the hero stands by shows it, faintly, before
## it is rung.
func _foretell() -> void:
	var would: Array[int] = []
	if _near != null:
		for foe in _watch_by(_near):
			foe.drawing.called(FAINT)
			would.append(foe.get_instance_id())
	for id in _shown:
		var foe := instance_from_id(id) as Enemy
		if foe != null and id not in would and foe.state != EnemyState.ATTENTION:
			foe.drawing.called(0.0)
	_shown = would


## Each ring as it goes out, or all of it at once with Reduce motion; and
## how far the bell the hero stands by would be heard, in dashes.
func _draw() -> void:
	var hears := _hears()
	for bell in bells:
		var since := _since(bell)
		if since < hears / SWEEP + FADES:
			var wide := hears if GameState.settings.reduce_motion else minf(since * SWEEP, hears)
			draw_arc(bell.at, maxf(wide, 1.0), 0.0, TAU, 72, Color(BRASS, 0.9 * clampf(1.0 - (since - hears / SWEEP) / FADES, 0.0, 1.0)), 2.0)
	if _near != null:
		for i in DASHES:
			draw_arc(_near.at, hears, TAU * i / DASHES, TAU * (i + 0.5) / DASHES, 4, Color(BRASS, FAINT), 1.0)


# --- The roll call ----------------------------------------------------------------

## `bell` answers the roll, in its keeper's own words: here, and the bars go
## up a notch; or not their watch, and they drop, every bell of the roll
## ready to be rung again.
func _call_roll(world: World, bell: Bell) -> void:
	if open:
		return
	var order: Array[Vector2i] = []
	for watch: Dictionary in roll["bells"]:
		order.append(Vector2i(int(watch["x"]), int(watch["y"])))
	var nth := order.find(bell.cell)
	if nth < 0:
		return
	answered = call_roll(order, answered, bell.cell)
	var said := String(roll["bells"][nth]["here" if answered > 0 else "grumbles"])
	world.fx.float_text(said, bell.at + SAYS, BRASS if answered > 0 else Color(0.85, 0.85, 0.85))
	if answered == 0:
		world.fx.dust(bell.at)
		for cell in order:
			at_cell(cell).again = minf(at_cell(cell).again, GameClock.played() + AGAIN)
	for grille in _grilles:
		grille.offset.y = -NOTCH * answered
	if answered == order.size():
		_raise(world)


## Everyone present: the bars go up, and the cell behind them is open.
func _raise(world: World) -> void:
	open = true
	for bar: Dictionary in roll["bars"]:
		view.data.shut.erase(Vector2i(int(bar["x"]), int(bar["y"])))
	_bars.collision_layer = 0
	for node: Node in get_tree().get_nodes_in_group("mobs"):
		if node is Enemy:
			(node as Enemy).ground_changed()
	Sound.play("shortcut_open")
	world.messages.flash(String(roll["opened"]))
	for grille in _grilles:
		var up := grille.create_tween()
		up.tween_property(grille, "modulate:a", 0.0, 0.6)
		up.tween_callback(grille.queue_free)


## The report's watch=.
func describe() -> String:
	var standing := get_tree().get_nodes_in_group("mobs").filter(func(node: Node) -> bool: return node is Enemy and (node as Enemy).state == EnemyState.ATTENTION).size()
	return "%d rung %d fell in %d now %d" % [bells.size(), rung, fell_in, standing] + ("" if roll.is_empty() else " roll %d/%d %s" % [answered, (roll["bells"] as Array).size(), "open" if open else "barred"])

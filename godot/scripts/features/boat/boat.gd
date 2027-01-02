class_name Boat
extends Node2D
## areas: travel
## The courier's own boat, Return to Sender: a small clinker boat that sails out of
## Saltmere's bay over the Offing. Moored, she lies on the water with her rope out and
## E gets in. Under way the hero sits at her tiller, their node going with her
## (`Player.aloft`, as on a dragon's back: nothing touches them and nothing is
## underfoot), and the save stays on the shore they left. The keys point where to go:
## she comes round with some weight, gathers way in a second and glides on when let
## go; Shift lets the sail right out, and the wind, always the game's own out of the
## west, helps or hinders a little. Before her story is told (TaleBoat) she lies there bare,
## and whoever gets in goes nowhere: she drifts out a little, and comes back.

## The hero out of her, on the shore; and taken off her at sea by other means.
signal came_ashore
signal left_at_sea

## Over her mast and every pine.
const Z_GULLS := 45
const Z_HAZE := 50

enum { MOORED, BOARDS, SAILS, LANDS, DRIFTS }

## Pixels a second: under sail, and with it right out.
const SPEED := 158.0
const FULL := 205.0
## With the wind a third more, against it a fifth less.
const WITH := 0.33
const AGAINST := 0.2
## How fast she gathers way and how slowly she loses it, how fast she comes round
## (radians a second), and how soon she goes where she points: the rest is drift.
const GAINS := 185.0
const COASTS := 62.0
const TURNS := 2.9
const GRIPS := 4.2
const STILL := 12.0
## Her hull on the water, from its middle: what may not touch rock or sand.
const HULL := Vector2(17, 8)
## A rock is drawn wider than its cell, and the wood on it wider still: further off,
## and met head on she falls off to the side that is open, so many pixels a second.
const BERTH := Vector2(28, 20)
const FALLS_OFF := 70.0
## What a bump leaves her of her way.
const BUMPS := 0.35
## How long she takes to drift out and back without a sail, and how far.
const DRIFTS_S := 6.0
const DRIFTS_TO := Vector2(6, 46)
const BOARDS_S := 0.45
const LANDS_S := 0.6
## As far as the whole of the jetty's last cell: E fished there, two pixels too far off.
const REACH := 73.0
const DRAWN := "res://assets/world/boat/boat.png"
## At her moorings, her sail rolled under its yard, and the pictures of its fall.
const FURLED := "res://assets/world/boat/furled.png"
const FALLS_S := 0.4
## How long it is let down for, moored, when something of it has changed.
const SHOWN_S := 4.0
const SAID := "boat/boat.json"
## The view stands off (Player.aloft) and looks on ahead by so much of a second.
const LOOKS_AHEAD := 0.42
## The hours the sea takes, of what it would cost on foot.
const HOURS := 0.25

const GameStateScript := preload("res://scripts/state/game_state.gd")

## The one in the world, moored or under way; null where there is none.
static var here: Boat

var world: World
var velocity := Vector2.ZERO
## The way she points, in radians, and the picture that shows it.
var heading := 0.0
var way := 0
var phase := MOORED
## Under sail with it right out, and what of her own speed she makes.
var full := false
var _since := 0.0
var _from := Vector2.ZERO
var _to := Vector2.ZERO
var _lands_s := LANDS_S
## Her way in round the jetty's end, null when nothing is in it.
var _round: Curve2D = null
var _layer := 0
var _bumped := 0.0
var _swell := Node2D.new()
var _shade := Sprite2D.new()
var _hull := Sprite2D.new()
var _before := Sprite2D.new()
var _rider: Array[Sprite2D] = []
var _clad := {}
## Who sits at her tiller and who lies in her bow, each under what of her passes
## before them: the one further off is drawn first.
var _crew := Node2D.new()
var _bow := Node2D.new()
var _beast: AnimatedSprite2D
var _before_bow := Sprite2D.new()
## What shines of her at night, and its light on the water.
var _glass := Sprite2D.new()
var _lamp: PointLight2D
var _dress := BoatDress.new()
## The hero's own glass on her mast, if they have hung one there (Glass), and which.
var _blown: Node2D
var _blown_row := {}
var _spray := Node2D.new()
var _wake := BoatWake.new()
var _gulls := Node2D.new()
var dolphins := Dolphins.new()
var _gulls_in := 0.0
## Who stands in her bow in their animal's place: their frames and how high they are
## drawn; and whether she may put in anywhere but at home.
var passenger: SpriteFrames
var passenger_at := Vector2.ZERO
var home_alone := false
## Under mast and sail; and what is laid over that sail (`dress`), by its picture's name.
var _rigged := true
var _sewn: Array[String] = []
## How much of her sail is down, and how long yet it is, moored, to be looked at.
var sail_down := 0.0
var _shown := 0.0
## Whether she is drawn from FURLED now, and both sheets, each with what shines of it.
var _rolled := false
var _sheets: Array[Texture2D] = []
## The drawing of the map she is mirrored on, and her line of its `afloat`.
var _mirrored: MapView
var _line := -1
var _mark := Sprite2D.new()
var _ashore := Offing.NOWHERE
var _cell := Offing.NOWHERE


## Whether the hero has a boat (TaleBoat): the one place that says so.
static func owned(state: GameStateScript) -> bool:
	return TaleBoat.owned(state)


## Whether the hero is out in her.
static func under_way() -> bool:
	return is_instance_valid(here) and here.phase != MOORED


## Brought to where the save has her on the hero's map, or taken away. She lies at
## Saltmere's jetty unless she was left at a shore of the Offing by a hero still
## there: gone home any other way, they find her back.
static func keep(world: World) -> void:
	# Patience has her along (IsleTurtle.carry).
	if under_way() or IsleTurtle.under_way() or world.crossing.passing:
		return
	if ReachPlane.holds(world.map.id) and world.map.id != Offing.MAP and not GameState.settlement.boat.is_empty():
		GameState.settlement.boat = {}
	var at := lies(world.map.id)
	if at == Offing.NOWHERE:
		if is_instance_valid(here):
			here.queue_free()
			here = null
		return
	if is_instance_valid(here) and here.world == world and here.get_meta("map") == world.map.id and not here.is_queued_for_deletion():
		return
	var boat := Boat.new()
	boat.world = world
	boat.lie(at)
	boat.heading = float(GameState.settlement.boat.get("way", 0)) * TAU / 16.0
	boat.set_meta("map", world.map.id)
	world.actors.add_child(boat)


## At `cell`, and clear of its shore: a save keeps the cell alone, whose middle may be
## nearer the land than she was left, and there she would be held for good.
func lie(cell: Vector2i) -> void:
	position = _near(Packs.middle(cell))


## The nearest to `at` that she floats at with room all round, and by the shore still if
## `at` is: one has to get in again. `at` itself when there is none.
func _near(at: Vector2) -> Vector2:
	var out := not _by_shore(at)
	for far in range(0, 8 * MapView.TILE, 4):
		for i in 16:
			var to := at + Vector2.from_angle(i * TAU / 16.0) * far
			if _clear(to) and (out or _by_shore(to)):
				return to
	return at


func _by_shore(at: Vector2) -> bool:
	return Offing.ashore(world.map, Packs.cell_of(at)) != Offing.NOWHERE


## Something comes to lie where she is moored (the night market's boats): she is off it.
func make_way() -> void:
	if phase != MOORED or _clear(position):
		return
	var to := _near(position)
	if to == position:
		return
	drift([to], Packs.cell_of(to), position.distance_to(to) / FALLS_OFF)


## Moored, and gone on her rope through `by`, so many seconds each, to lie at `cell`.
func drift(by: Array[Vector2], cell: Vector2i, each: float) -> void:
	GameState.settlement.boat = {"x": cell.x, "y": cell.y, "way": way}
	GameState.mark_dirty()
	if _drifts != null:
		_drifts.kill()
	_drifts = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_trans(Tween.TRANS_SINE)
	for at in by:
		_drifts.tween_property(self, "position", at, each)
	# Another may have come to lie there meanwhile.
	_drifts.tween_callback(make_way)


## While it runs nobody gets in.
var _drifts: Tween


## The cell she lies at on `map_id`, NOWHERE when she is not there.
static func lies(map_id: String) -> Vector2i:
	if not TaleBoat.lies(GameState):
		return Offing.NOWHERE
	var left: Dictionary = GameState.settlement.boat
	if map_id == Offing.BAY and left.is_empty():
		return Offing.MOORED
	return Vector2i(int(left["x"]), int(left["y"])) if map_id == Offing.MAP and not left.is_empty() else Offing.NOWHERE


func _ready() -> void:
	here = self
	add_child(_shade)
	add_child(_swell)
	for half in 2:
		_rider.append(Sprite2D.new())
	_mark.texture = Ride.ring()
	_mark.modulate.a = 0.0
	_mark.z_index = -1
	_mark.top_level = true
	add_child(_mark)
	for part: Node2D in [_hull, _bow, _crew, _glass]:
		_swell.add_child(part)
	for part: Node2D in [_rider[1], _rider[0], _before]:
		_crew.add_child(part)
	_bow.add_child(_before_bow)
	add_child(_spray)
	_spray.draw.connect(_draw_spray)
	_gulls.z_index = Z_GULLS
	add_child(_gulls)
	_gulls.draw.connect(_draw_gulls)
	# Foam, shade and birds take the hour's light and no lamp's: they have no light() of
	# their own to answer it with.
	for part: CanvasItem in [_wake, _spray, _shade, _gulls]:
		part.light_mask = 0
	_wake.boat = self
	world.actors.add_child.call_deferred(_wake)
	dolphins.boat = self
	world.actors.add_child.call_deferred(dolphins)
	_lamp = Lights.make(Vector2.ZERO, 120.0, Lights.LANTERN, Lights.LANTERN_ENERGY, true)
	_swell.add_child(_lamp)
	for part: Sprite2D in [_shade, _hull, _before, _before_bow, _glass, _rider[0], _rider[1]]:
		part.region_enabled = true
		part.centered = false
	for sheet: String in [DRAWN, FURLED]:
		_sheets.append_array([load(sheet), load(sheet.replace(".png", "_lit.png"))])
	_draw_from(false)
	_glass.material = Lights.unshaded()
	for part: CanvasItem in [_hull, _before, _before_bow, _rider[0], _rider[1]]:
		part.material = Npc.rim_material()
	_swell.add_child(_dress)
	_dress.cloths = lay_over(null)
	_dress.rolls = lay_over(null, true)
	dress()
	_shown = 0.0
	_shade.modulate.a = 0.3
	way = _way_of(heading)
	_pose()


## What she wears, looked at again each second and by whoever changes it in plain sight:
## her mast and sail once she has them (TaleBoat), dyed or not (BoatDress), the patch
## chosen for it where it isn't her own picture's, Constance's postmark (LostLetters) and
## the hero's own glass.
func dress() -> void:
	var had := [_rigged, _sewn.size(), _dress.sail]
	_rigged = TaleBoat.rigged(GameState)
	_dress.wear()
	for piece: String in ["patch_" + TaleBoat.patch(GameState), "late"]:
		if piece in _sewn or piece == "patch_" + TaleBoat.PATCHES[0] or piece == "late" and not Tales.told(LostLetters.TALE, GameState):
			continue
		_sewn.append(piece)
		lay_over(load(DRAWN.replace("boat.png", piece + ".png")))
	if had != [_rigged, _sewn.size(), _dress.sail]:
		_shown = SHOWN_S
	_hang_glass()


## A sheet drawn as hers is (as FURLED is, `rolled`), over each part that has any of her
## sail; it goes with them (`_pose`).
func lay_over(sheet: Texture2D, rolled := false) -> Array[Sprite2D]:
	var out: Array[Sprite2D] = []
	for part: Sprite2D in [_hull, _before, _before_bow]:
		var laid := Sprite2D.new()
		laid.texture = sheet
		laid.region_enabled = true
		laid.centered = false
		laid.use_parent_material = true
		laid.set_meta("rolled", rolled)
		part.add_child(laid)
		out.append(laid)
	return out


func _exit_tree() -> void:
	_mirror(null)
	_wake.queue_free()
	dolphins.queue_free()
	if here == self:
		here = null


static func _way_of(angle: float) -> int:
	return posmod(roundi(angle / (TAU / 16.0)), 16)


## Whether E, by the hero, gets in: she is within a step and a half of them.
func in_reach() -> bool:
	return phase == MOORED and world.player.global_position.distance_to(global_position) <= REACH and not world.player.aloft \
			and (_drifts == null or not _drifts.is_valid())


## The pixels of her hull, for the prompt to stand by: over her rail, not at her
## masthead, which the hero stands three cells under on a beach south of her.
func figure() -> Rect2:
	return Rect2(position + Vector2(-28, -14), Vector2(56, 22))


## The hero in, and off from the shore.
func board() -> void:
	if not in_reach() or world.foes.in_fight(Pet.UP_AFTER):
		return
	var hero := world.player
	_from = hero.global_position
	hero.aloft = true
	hero.visible = false
	_layer = hero.collision_layer
	hero.collision_layer = 0
	hero.gait.halt()
	_hold_friends(true)
	Sound.play("whiff", true, 0.7)
	_begin(BOARDS)
	# Here, where a moment's work is not seen: the whole of it is laid once.
	Offing.charted(GameState.world.discovered.get_or_add(Offing.MAP, {}), Offing.NOWHERE)
	_go_with()


func _begin(next: int) -> void:
	phase = next
	_since = 0.0


## Those who walk with the hero wait out of the world, or are back.
func _hold_friends(held: bool) -> void:
	for friend in world.friends():
		friend.visible = not held
		friend.process_mode = Node.PROCESS_MODE_DISABLED if held else Node.PROCESS_MODE_INHERIT
		if not held:
			friend.come_up()


func _physics_process(delta: float) -> void:
	if phase == MOORED:
		# The hero gone elsewhere: she is on their map no more.
		if get_meta("map") != world.map.id:
			queue_free()
	elif not world.player.position.is_equal_approx(position):
		_left()
		return
	_since += delta
	match phase:
		BOARDS:
			if _since >= BOARDS_S:
				_begin(SAILS if _rigged else DRIFTS)
				_moored = position
				if _rigged:
					Sound.play("sail")
		DRIFTS:
			_drift()
		SAILS:
			_sail(delta)
		LANDS:
			var by := smoothstep(0.0, 1.0, clampf(_since / _lands_s, 0.0, 1.0))
			position = _from.lerp(_to, by) if _round == null else _round.sample_baked(by * _round.get_baked_length())
			if _since >= _lands_s:
				_step_out()
	if phase != MOORED:
		_go_with()
	_shown = maxf(0.0, _shown - delta)
	sail_down = move_toward(sail_down, float(phase == SAILS or _shown > 0.0), 1.0 if GameState.settings.reduce_motion else delta / FALLS_S)
	_pose()


var _moored := Vector2.ZERO


## Out on the tide, once about, and home by herself: nobody steers her.
func _drift() -> void:
	var by := clampf(_since / DRIFTS_S, 0.0, 1.0)
	position = (_moored + DRIFTS_TO * sin(PI * smoothstep(0.0, 1.0, by))).round()
	if not GameState.settings.reduce_motion:
		heading = TAU * smoothstep(0.15, 0.85, by)
	if by >= 1.0:
		heading = 0.0
		position = _moored
		Sound.play("step_wood", true, 0.7)
		_ashore = Offing.JETTY
		_from = position
		_to = position
		_begin(LANDS)


## On by the keys: round to where they point, up to her speed there, and what way
## she has carries her on.
func _sail(delta: float) -> void:
	var asked := _asked() if Screen.holds() == 0 else Vector2.ZERO
	if world.map.id == Offing.MAP:
		asked = _handed_back(asked)
	full = Input.is_action_pressed("dodge") or full_asked
	var speed := velocity.dot(Vector2.from_angle(heading))
	if asked != Vector2.ZERO:
		var off := angle_difference(heading, asked.angle())
		heading += clampf(off, -TURNS * delta, TURNS * delta) * (1.6 if _hazed else 1.0) * clampf(0.55 + speed / SPEED * 0.45, 0.0, 1.0)
		# Coming right round she loses way, so she turns where she is.
		var wanted := pace(Vector2.from_angle(heading), full) * clampf(0.35 + 0.65 * cos(off), 0.2, 1.0)
		speed = move_toward(speed, wanted, (GAINS if wanted > speed else COASTS * 2.0) * delta)
	else:
		speed = move_toward(speed, 0.0, COASTS * delta)
	# She goes where she points, but for the drift a turn leaves her.
	var ahead := Vector2.from_angle(heading)
	velocity = ahead * speed + (velocity - ahead * velocity.dot(ahead)) * exp(-GRIPS * delta)
	if asked == Vector2.ZERO and velocity.length() < STILL * 0.25:
		velocity = Vector2.ZERO
	_bumped = maxf(0.0, _bumped - delta)
	_move(velocity * delta)
	_rang = maxf(0.0, _rang - delta)
	var bell := bell_on(world.map.id)
	if _rang <= 0.0 and velocity.length() > STILL and position.distance_to(bell) < BRUSHED:
		_rang = 3.0
		Sound.play("bell_ring", true, 0.9, -10.0)
		world.fx.say(Text.t("Ding."), bell - Vector2(0, 46))


## So near, she rocks the bell buoy and it rings; seconds till it may again.
const BRUSHED := 24.0
var _rang := 0.0


## Where the bell buoy rides on `map_id`, INF where there is none.
static func bell_on(map_id: String) -> Vector2:
	for piece: Dictionary in Hamlet.DRESSING.get(map_id, []):
		if piece.get("art", "") == "buoy":
			return Packs.middle(piece["cell"]) + Vector2(MapView.TILE / 2.0, 0)
	return Vector2.INF


## Where the keys, the pad or the thumbstick point; else, its button held, where the
## mouse is from her.
func _asked() -> Vector2:
	var keys := world.player.heading()
	if keys != Vector2.ZERO or not _mouse_held or not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		return keys
	var to := get_global_mouse_position() - global_position
	return to.normalized() if to.length() > MOUSE_NEAR else Vector2.ZERO


## Held nearer than this, the mouse asks for nothing: she would turn about it.
const MOUSE_NEAR := 24.0
## Pressed on the sea, not on a page or a button of the HUD.
var _mouse_held := false


## In the haze she comes about by herself and sails out of it: the keys take her no further
## in, only along it, or an isle in her way back held her there for good.
func _handed_back(asked: Vector2) -> Vector2:
	var back := Offing.back_in(Packs.cell_of(position), 3 if _hazed else 0)
	if back != Vector2.ZERO and not _hazed and not GameState.has_seen(HAZED):
		GameState.mark_seen(HAZED)
		world.messages.flash(Text.t("The boat comes about by itself. It has been out there before."))
	_hazed = back != Vector2.ZERO
	return (back + asked.slide(back)).normalized() if _hazed else asked


const HAZED := "offing_haze"
var _hazed := false


## What she makes heading `to`: her speed, the wind's help in it.
static func pace(to: Vector2, let_out := false) -> float:
	return (FULL if let_out else SPEED) * (1.0 + (to.x * WITH if to.x > 0.0 else to.x * AGAINST))


## The harness's Shift.
var full_asked := false


## On by `by`, or along what is in the way, with a soft bump.
func _move(by: Vector2) -> void:
	var hit := false
	for step: Vector2 in [Vector2(by.x, 0), Vector2(0, by.y)]:
		if step == Vector2.ZERO:
			continue
		if _clear(position + step):
			position += step
		else:
			hit = true
			if step.x != 0.0:
				velocity.x *= -BUMPS * 0.5
			else:
				velocity.y *= -BUMPS * 0.5
	if hit and not _clear(position):
		# It came to lie there while she sailed: out of it first.
		position = position.move_toward(_near(position), FALLS_OFF / Engine.physics_ticks_per_second)
	elif hit and (_hazed or _asked() != Vector2.ZERO):
		var aside := Vector2.from_angle(heading).orthogonal()
		# In the haze nobody steers her round a whole isle: she looks as far as its end.
		for far: float in [8.0, 24.0, 48.0] + ([96.0, 160.0, 240.0] if _hazed else []):
			var open: Array = [aside, -aside].filter(func(to: Vector2) -> bool: return _clear(position + to * far + Vector2.from_angle(heading) * 10.0))
			if open.size() > 0:
				var step: Vector2 = (open[0] as Vector2) * FALLS_OFF / Engine.physics_ticks_per_second
				for part: Vector2 in [Vector2(step.x, 0), Vector2(0, step.y)]:
					if _clear(position + part):
						position += part
				break
	if hit and _bumped <= 0.0 and by.length() > 0.6:
		Sound.play("whiff", true, 0.5, -8.0)
		world.camera_rig.shake(1.0, 0.12)
		var other := _lies_on(position + by.normalized() * 4.0)
		if other != null:
			Sound.play("step_wood", true, 0.6, -4.0)
			MarketLayer.of(world.view).rock(other, by)
	if hit:
		_bumped = 0.5


## Where she is felt for, all round: never a cell apart, or a rock got in between two
## of them and held her there.
const AROUND: Array[Vector2] = [
	Vector2(-1, -1), Vector2(-0.5, -1), Vector2(0, -1), Vector2(0.5, -1), Vector2(1, -1),
	Vector2(-1, -0.33), Vector2(1, -0.33), Vector2.ZERO, Vector2(-1, 0.33), Vector2(1, 0.33),
	Vector2(-1, 1), Vector2(-0.5, 1), Vector2(0, 1), Vector2(0.5, 1), Vector2(1, 1),
]


## Whether she floats at `at`: water all round her hull, on this map or on the one
## past the line, once it is drawn there.
func _clear(at: Vector2) -> bool:
	for point: Vector2 in AROUND:
		if world.map.tile_at(Packs.cell_of(at + point * BERTH)) == "mountain":
			return false
		var cell := Packs.cell_of(at + point * HULL)
		if Rect2i(Vector2i.ZERO, world.map.size).has_point(cell):
			if not Offing.floats(world.map, cell) or anchored(world.map.id).has(cell):
				return false
			continue
		var there := Seam.across(world.map.id, cell)
		if there.is_empty() or not Offing.floats(_beside(there["map"]), there["cell"]):
			return false
	return _lies_on(at) == null


## The night market's boat she would be over at `at`, as long as she is the way she heads.
func _lies_on(at: Vector2) -> MarketBoats.Moored:
	var market := MarketLayer.of(world.view) if world.map.id == Offing.MAP else null
	return null if market == null else market.against(at, Vector2(12.0 + 18.0 * absf(cos(heading)), 6.0 + 12.0 * absf(sin(heading))))


static var _at_anchor := {}


## The cells of what rides at anchor on `map_id` (Hamlet's `moored`): she goes round
## the mail ship, or behind her, never through. The bell buoy only bobs out of her way:
## it is the first thing east of the jetty, and the lesson begins that way.
static func anchored(map_id: String) -> Dictionary:
	if not _at_anchor.has(map_id):
		_at_anchor[map_id] = {}
		for piece: Dictionary in Hamlet.DRESSING.get(map_id, []):
			if piece.get("moored", false) and piece["art"] != "buoy":
				for cell in Hamlet.cells_of(piece):
					_at_anchor[map_id][cell] = true
	return _at_anchor[map_id]


## The water past the line, whole and to be sailed onto; an empty map until then.
func _beside(map_id: String) -> MapData:
	if world.harness and not world.neighbours.unstreamed:
		world.neighbours.draw_now(map_id)
	var beside: Dictionary = world.neighbours.drawn.get(map_id, {})
	return beside["data"] if beside.get("state", "") == "ready" else MapData.new()


## The world goes with her: the hero's node, the view ahead, the plate of the
## waters they are on. The save stays where they last stood.
func _go_with() -> void:
	var hero := world.player
	hero.position = position
	hero.turn(Vector2.from_angle(heading))
	world.camera_rig.ahead = velocity * LOOKS_AHEAD if phase == SAILS and not GameState.settings.reduce_motion else Vector2.ZERO
	var cell := Packs.cell_of(position)
	if cell != _cell:
		_cell = cell
		world.hud.cards.name_place(world.map, cell)
		if world.map.id == Offing.MAP:
			Offing.charted(GameState.world.discovered.get_or_add(Offing.MAP, {}), cell)
	if get_meta("map") != world.map.id:
		set_meta("map", world.map.id)
		_hold_friends(true)


## Taken off her by other means (the map's travel, a door): on foot where they are,
## and she goes home by herself.
func _left() -> void:
	_on_foot()
	GameState.settlement.boat = {}
	left_at_sea.emit()
	queue_free()


## The hero is in the world again, and those who walk with them.
func _on_foot() -> void:
	var hero := world.player
	hero.aloft = false
	hero.visible = true
	hero.collision_layer = _layer
	world.camera_rig.ahead = Vector2.ZERO
	_hold_friends(false)


## Where E would put them ashore from here, NOWHERE on open water.
func landing() -> Vector2i:
	if phase != SAILS:
		return Offing.NOWHERE
	var cell := Packs.cell_of(position)
	if world.map.id == Offing.BAY:
		# Either side of the jetty's end.
		return Offing.JETTY if minf(Vector2(cell - Offing.MOORED).length(), Vector2(cell - Offing.JETTY).length()) <= 6.0 else Offing.NOWHERE
	if home_alone:
		return Offing.NOWHERE
	return Offing.ashore(world.map, cell, Vector2.from_angle(heading)) if world.map.id == Offing.MAP else Offing.NOWHERE


## E at a shore: she runs in and the hero is out, and she lies there on her rope.
func land() -> void:
	_ashore = landing()
	if _ashore == Offing.NOWHERE:
		return
	_from = position
	_to = Packs.middle(Offing.MOORED) if world.map.id == Offing.BAY else position
	_round = null
	var far := _from.distance_to(_to)
	if _from.x < _to.x - 4.0 * MapView.TILE:
		# From its other side: down beside the jetty, under its end but this side of the
		# line, where the Offing begins, and in.
		var under := (Offing.JETTY.y + 2.1) * MapView.TILE
		_round = Curve2D.new()
		for at: Vector2 in [_from, Vector2(_from.x, under), Vector2(_to.x, under), _to]:
			_round.add_point(at)
		far = _round.get_baked_length()
	_lands_s = maxf(LANDS_S, far / SPEED)
	velocity = Vector2.ZERO
	_begin(LANDS)


func _step_out() -> void:
	var hero := world.player
	position = _to
	_begin(MOORED)
	hero.position = Packs.middle(_ashore)
	hero.face(hero.position - position)
	hero.reset_physics_interpolation()
	world.player_cell = _ashore
	world.last_player_position = hero.position
	_on_foot()
	var cell := Packs.cell_of(position)
	GameState.settlement.boat = {"x": cell.x, "y": cell.y, "way": way} if world.map.id == Offing.MAP else {}
	GameState.move_to(world.map, _ashore, hero.facing)
	var isle := Offing.isle_at(_ashore) if world.map.id == Offing.MAP else ""
	if isle != "":
		GameState.mark_seen(Offing.landed_mark(isle))
	GameState.save_now()
	came_ashore.emit()


func _unhandled_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click != null and click.button_index == MOUSE_BUTTON_LEFT:
		# Not a finger's: the thumbstick and its buttons are under those.
		_mouse_held = click.pressed and phase != MOORED and click.device != InputEvent.DEVICE_ID_EMULATION
	if phase != SAILS or Screen.holds() > 0:
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		# What is beside her on open water (a great fish) before nothing at all.
		if landing() == Offing.NOWHERE and Features.all().any(func(feature: Feature) -> bool: return feature.out_at_sea(world)):
			return
		land()


# --- Drawn ---------------------------------------------------------------------

## Her line of boat.json's `sails` with no mast in her.
const BARE := 3


func _pose() -> void:
	var calm: bool = GameState.settings.reduce_motion
	# A picture is kept until she has turned well past it, or she would shiver
	# between two.
	if absf(angle_difference(way * TAU / 16.0, heading)) > TAU / 16.0 * 0.62:
		way = _way_of(heading)
	var said := FigureArt.table(SAID)
	var cell := Vector2(said["cell"][0], said["cell"][1])
	var foot := Vector2(said["foot"][0], said["foot"][1])
	var rolled := _rigged and sail_down < 1.0
	if rolled != _rolled:
		_draw_from(rolled)
	var sail := 0 if phase != SAILS or rolled or velocity.length() < 40.0 else 2 if full else 1
	var time := GameClock.played()
	if not _rigged:
		sail = BARE
	var bobs := int(said["bobs"])
	# The pictures of its fall have no ride of their own.
	var bob := 0 if calm or rolled and sail_down > 0.0 else int(time * 2.4) % bobs
	var i := (sail * bobs + bob) * int(said["ways"]) + way
	var shown := (bob if sail_down <= 0.0 else bobs + int(sail_down * 3.0)) * int(said["ways"]) + way if rolled else i
	var columns := int(said["columns"])
	var lines := int(said["furled_lines" if rolled else "lines"])
	for layer in 5:
		var part: Sprite2D = [_hull, _before, _before_bow, _shade, _glass][layer]
		var row: int = [0, 1, 2, 3, 0][layer]
		part.region_rect = Rect2(Vector2(shown % columns, shown / columns + row * lines) * cell, cell)
		part.offset = -foot
		for laid: Sprite2D in part.get_children():
			laid.visible = _rigged and laid.get_meta("rolled") == rolled
			laid.region_rect = part.region_rect
			laid.offset = part.offset
	_swell.position.y = 0.0 if calm else roundf(sin(time * 1.6) * 1.2)
	# Whoever stands behind her shows through her sail.
	_hull.material = moored_material() if phase == MOORED else Npc.rim_material()
	_crew.visible = phase != MOORED
	_swell.move_child(_crew, 2 if int(said["near"][i]) == 1 else 1)
	_glass.visible = _rigged and Weather.lamps_lit(world.map, GameState.world.steps)
	_lamp.visible = _rigged
	_lamp.position = Vector2(said["lamps"][i][0], said["lamps"][i][1]) - foot
	_dress.pose(heading, _glass.visible)
	if _blown != null:
		_blown.position = _lamp.position - Vector2(0, 5)
	_lay_in_bow(Vector2(said["lies"][i][0], said["lies"][i][1]) - foot)
	# Thrown up beyond her when she heads away from us.
	move_child(_spray, 1 if sin(heading) < -0.2 else get_child_count() - 1)
	_spray.queue_redraw()
	_mirror(world.view)
	# They keep off whoever talks in her bow: white wings on white words.
	var flown := phase == SAILS and not calm and passenger == null and not _glass.visible and Weather.rain_at(GameState.world.steps) <= 0.0
	_gulls_in = move_toward(_gulls_in, float(flown), 0.01)
	_gulls.queue_redraw()
	if phase != MOORED:
		_seat(Vector2(said["seats"][i][0], said["seats"][i][1]) - foot)
	_show_mark()


static var _moors: ShaderMaterial

## Her sheets are as wide as a year's: read as one, she lay the wrong way round in autumn,
## and every other second not at all.
static func moored_material() -> ShaderMaterial:
	if _moors == null:
		_moors = MapLayer.see_through_material().duplicate() as ShaderMaterial
		_moors.set_shader_parameter("yearless", true)
	return _moors


## Her pictures out of FURLED or out of DRAWN.
func _draw_from(rolled: bool) -> void:
	_rolled = rolled
	for part: Sprite2D in [_shade, _hull, _before, _before_bow]:
		part.texture = _sheets[2 * int(rolled)]
	_glass.texture = _sheets[2 * int(rolled) + 1]


## The hero's own glass where her lantern is, and its colour what she sails by.
func _hang_glass() -> void:
	var row := Glass.at(GameState.settlement.glass, "mast")
	if row != _blown_row:
		_blown_row = row
		if _blown != null:
			_blown.queue_free()
		_blown = GlassArt.hung(row, 1)
		_swell.add_child(_blown)
		_lamp.set_meta("tint", Glass.light(row))


## The foam at her bow, or moored, the rope from it to the shore.
func _draw_spray() -> void:
	if phase != MOORED:
		_draw_scale()
		BoatWake.curl(_spray, heading, clampf(velocity.length() / SPEED, 0.0, 1.0) * float(not GameState.settings.reduce_motion), int(GameClock.played() * 6.0))
		return
	var shore := Offing.JETTY if world.map.id == Offing.BAY else Offing.ashore(world.map, Packs.cell_of(position))
	if shore == Offing.NOWHERE:
		return
	_draw_scale()
	var from := on_water(heading, 29.0) - Vector2(0, 9)
	var to := Packs.middle(shore) - position
	for k in 33:
		var by := k / 32.0
		_spray.draw_rect(Rect2((from.lerp(to, by) + Vector2(0, 7.0 * sin(PI * by))).round(), Vector2(2, 1)), ROPE[k % 2])


## A scale of Patience's on her prow, once they are friends (Turtle).
func _draw_scale() -> void:
	if GameState.has_seen(Turtle.MAP_GIVEN):
		var at := (on_water(heading, 32.0) - Vector2(1, 14) + _swell.position).round()
		_spray.draw_rect(Rect2(at - Vector2.ONE, Vector2(4, 5)), Color("182c42"))
		_spray.draw_rect(Rect2(at, Vector2(2, 3)), Color("46a5a4"))
		_spray.draw_rect(Rect2(at, Vector2(1, 1)), Color("c6efd0"))


const ROPE: Array[Color] = [Color("c8b2b0"), Color("9a86a0")]
## Each gull's place round her masthead, and how it beats: wings up, level, down.
const GULLS: Array[Vector2] = [Vector2(-30, -74), Vector2(22, -92), Vector2(-4, -108)]
const WINGS: Array = [["w.....w", ".w...w.", "..www..", "...g..."], [".......", "ww...ww", "..www..", "...g..."], [".......", "..www..", "ww.g.ww", "......."]]


## Gulls hanging over her mast by day, out at sea: they let themselves be carried, a
## beat now and then.
func _draw_gulls() -> void:
	if _gulls_in <= 0.02:
		return
	var time := GameClock.played()
	for i in GULLS.size():
		var at := GULLS[i] * (1.0 + 0.6 * (1.0 - _gulls_in)) + Vector2(sin(time * 0.5 + i * 2.1) * 13.0, sin(time * 0.8 + i) * 5.0) - velocity * 0.12
		var beats := sin(time * 0.7 + i * 1.9) > 0.35
		var wings: Array = WINGS[int(time * 8.0 + i) % 3 if beats else 1]
		for y in wings.size():
			for x in (wings[y] as String).length():
				var ink: String = wings[y][x]
				if ink != ".":
					_gulls.draw_rect(Rect2((at + Vector2(x, y) * 2.0).round(), Vector2(2, 2)), Color("fffbec", _gulls_in) if ink == "w" else Color("9a86a0", _gulls_in))


## The passenger's bow to the sea, the animation that shows it.
var bowed := ""


## `frames` in her bow from now on, a figure of its own each time: what shines of `pet`
## and what lives about it (Pet.adorn) come and go with it.
func _sits_in_bow(frames: SpriteFrames, pet: Pet = null) -> void:
	if _beast != null:
		if _beast.sprite_frames == frames:
			return
		_beast.queue_free()
	_beast = AnimatedSprite2D.new()
	_beast.sprite_frames = frames
	_beast.material = Npc.rim_material()
	_bow.add_child(_beast)
	_bow.move_child(_beast, 0)
	if pet == null:
		return
	var coat: String = Pets.kept(GameState.settlement, pet.id)["coat"]
	var shining := FigureArt.lit(Pets.sheet(pet.id, pet.age, coat))
	if shining != null:
		EnemyDrawing.shine_on(_beast, shining)
	var about: Node2D = Pet.script_of(pet.id).adorn(_beast, pet.age, coat)
	if about != null:
		about.position.y = -pet.sprite.position.y


## Their animal, if one is with them, in her bow; or whoever came along.
func _lay_in_bow(at: Vector2) -> void:
	if passenger != null:
		_bow.visible = phase != MOORED
		_sits_in_bow(passenger)
		_beast.play(Figures.pick(passenger, "idle", "left" if cos(heading) < -0.1 else "right") if bowed == "" else bowed)
		if GameState.settings.reduce_motion and bowed == "":
			_beast.pause()
		_beast.offset = Vector2.ZERO
		_beast.scale = Vector2.ONE
		_beast.position = (at + passenger_at).round()
		return
	var pet := world.pet
	_bow.visible = phase == SAILS and is_instance_valid(pet) and not pet.down() and pet.sprite.sprite_frames != null
	if not _bow.visible:
		return
	_sits_in_bow(pet.sprite.sprite_frames, pet)
	var dir := "left" if cos(heading) < -0.1 else "right"
	for act: String in ["sit_", "idle_"]:
		if _beast.sprite_frames.has_animation(act + dir):
			_beast.play(act + dir)
			break
	if GameState.settings.reduce_motion:
		_beast.pause()
	_beast.offset = pet.sprite.offset
	_beast.scale = pet.sprite.scale
	_beast.position = (at + pet.sprite.position).round()


## Mirrored on `view`'s water (MapLayer.float_on's line, kept under her as she goes),
## and no more on the last one's.
func _mirror(view: MapView) -> void:
	if view != _mirrored:
		if _mirrored != null and _line < _mirrored.afloat.size():
			_mirrored.afloat[_line] = Vector4.ZERO
		_mirrored = view
		if view == null:
			return
		_line = view.afloat.find(Vector4.ZERO)
		if _line < 0:
			_line = view.afloat.size()
			view.afloat.append(Vector4.ZERO)
	if view == null or _line >= view.afloat.size():
		return
	var half := 12.0 + 18.0 * absf(cos(heading))
	var foot := position.y + 4.0 + 13.0 * absf(sin(heading))
	var held := Offing.mirrored(position / MapView.TILE) if view.data.id == Offing.MAP else 1.0
	view.afloat[_line] = Vector4(roundf(position.x - half), roundf(foot), roundf(position.x + half), MapLayer.MIRRORED * held)


## `far` pixels ahead of her middle, on the water as it is seen from above it.
static func on_water(angle: float, far: float) -> Vector2:
	return Vector2(cos(angle), sin(angle) * 0.63) * far


## The hero's own two halves (ThroneSeat's), sat at the tiller; in and out of her in
## one hop.
func _seat(seat: Vector2) -> void:
	seat.y += 3.0
	if phase == BOARDS:
		var by := smoothstep(0.0, 1.0, _since / BOARDS_S)
		seat = (_from - position).lerp(seat, by) + Vector2(0, -12.0 * sin(PI * by))
	elif phase == LANDS:
		var by := smoothstep(0.3, 1.0, _since / _lands_s)
		seat = seat.lerp(Packs.middle(_ashore) - position, by) + Vector2(0, -12.0 * sin(PI * by))
	var row: Array = FigureArt.HERO[Gait.steer_eight("", Vector2.from_angle(heading))]
	var ground := int(FigureArt.table(FigureArt.RIG)["ground"])
	var column := FigureArt.drawn("walk", int(GameClock.played() * 6.0) % 6) if velocity.length() > 70.0 and not GameState.settings.reduce_motion else FigureArt.drawn("idle", int(GameClock.played() * 3.0) % 3)
	# What they wear is a long name to look a picture up by: asked when it has changed.
	var clad := GameState.upkeep.hero_clad()
	if clad != _clad:
		_clad = clad
		for part in _rider:
			part.texture = HeroArt.texture(clad)
	for i in 2:
		var rows: Vector2i = [Vector2i(0, ThroneSeat.HIPS), Vector2i(ThroneSeat.HIPS + ThroneSeat.THIGHS, HeroArt.CELL)][i]
		var part := _rider[i]
		part.flip_h = row[1]
		part.region_rect = Rect2((column if i == 0 else 0) * HeroArt.CELL, int(row[0]) * HeroArt.CELL + rows.x, HeroArt.CELL, rows.y - rows.x)
		part.position = (seat + Vector2(-HeroArt.CELL / 2.0, rows.x - ground + FigureArt.GROUND + (ThroneSeat.THIGHS if i == 0 else 0))).round()


## The ring where E puts them ashore.
func _show_mark() -> void:
	var at := landing() if velocity.length() < SPEED * 0.75 else Offing.NOWHERE
	if at != Offing.NOWHERE:
		_mark.position = Packs.middle(at)
	_mark.modulate.a = move_toward(_mark.modulate.a, 0.9 if at != Offing.NOWHERE else 0.0, 0.08)


## The pixels of what E does aboard, for the prompt: the shore it would step out on.
func ashore() -> Rect2:
	var at := landing() if velocity.length() < SPEED * 0.75 else Offing.NOWHERE
	return Rect2(Vector2(at * MapView.TILE), Vector2.ONE * MapView.TILE) if at != Offing.NOWHERE else Rect2()

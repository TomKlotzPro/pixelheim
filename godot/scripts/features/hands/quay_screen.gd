class_name QuayScreen
extends Screen
## areas: screen town quest
## A boat unloaded on Saltmere's quay, seen from the water (the hand lent there): each crate comes
## out of the hold on a rope and swings by itself; left and right push it, E lets go. They fall,
## stack, lean and topple as the engine's own bodies, so the pile is what it is. One that misses
## the cart opens on the quay and shows what was in it, or swims. The gulls have an interest. The
## picture is tools/hand/hands_quay.py's, drawn piece by piece on its own pixels (Yard).

const ROOM := preload("res://assets/world/hands_quay_room.png")
const ART := "hands_quay"
const CRATES := "hands_crates"
const PX := Book.PX
## In the picture's pixels: where the rope hangs from, its pulley a little further along the arm
## for each of these the rope is shorter; where the quay begins and its height, the cart's bed
## between its boards, the boat's deck and the water.
const PIVOT := Vector2(236, 20)
const ALONG := Vector2(0.6, -0.1)
const QUAY := 182.0
const FLOOR := 200.0
const BED := Rect2(262, 176, 106, 24)
const BOARD := 9.0
const DECK := Rect2(20, 177, 116, 30)
const WATER := 212.0
## Where the next three wait in the hold, the first to go on top.
const HOLD: Array[Vector2] = [Vector2(114, 142), Vector2(129, 166), Vector2(99, 166)]
const CRATE := Vector2(28, 24)
## The rope out of the hold, and how near the pile a crate may hang.
const LONGEST := 118.0
const SHORTEST := 56.0
const CLEAR := 36.0
const LIFT_S := 0.8
## A body of the engine's own, and of this picture only.
const LAYER := 1 << 19
enum { LIFTING, SWINGING, FALLING, DONE }
## His faces: at you, at the rope, a wince, pleased.
enum { CALM, ASIDE, WINCE, PLEASED }
const PERCHES: Array[Vector2] = [Vector2(190, 182), Vector2(170, 29)]
const SAID_S := 2.2

## Told how it went (Afternoons' grades) and how many the cart took, MISSED when it was left.
var on_done: Callable
var row: Dictionary
var day := 0
## The harness plays it.
var bot := false
var doing := LIFTING
var left := Unloading.CRATES
var angle := Unloading.FROM
var speed := 0.0
var rope := LONGEST
var since := 0.0
var winced := 9.0
var still := false
var yard: Yard
## Where the bodies are: no picture of its own.
var ground: Node2D
var crates: Array[RigidBody2D] = []
var word: Label
var footer: Control
var _last: RigidBody2D
var _push := 0.0
## How far from its goal the harness would have let go a tick ago.
var _off := 0.0
var _broken := 0
var _word_left := 0.0
var _keys := ""
var _told := false
var _awake := false


func _open() -> void:
	layer = 6
	still = GameState.settings.reduce_motion
	_put_hud_aside()
	_show_floats(false)
	var behind := ColorRect.new()
	behind.color = UiStyle.NIGHT
	behind.position = -offset
	behind.size = Touch.view_size(self)
	add_child(behind)
	ground = Node2D.new()
	add_child(ground)
	_wall("quay", Rect2(QUAY, FLOOR, 400, 60))
	_wall("cart", BED)
	for x: float in [BED.position.x, BED.end.x - 4.0]:
		_wall("cart", Rect2(x, BED.position.y - BOARD, 4, BOARD))
	_wall("boat", DECK)
	var stage := Control.new()
	stage.scale = Vector2.ONE * PX
	stage.size = ROOM.get_size()
	stage.clip_contents = true
	stage.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stage.gui_input.connect(_clicked_on)
	add_child(stage)
	yard = Yard.new()
	yard.of = self
	yard.size = stage.size
	yard.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(yard)
	word = TitleScreen.written(UiStyle.label("", UiStyle.reading(24), UiStyle.CREAM))
	word.position = Vector2(186, 208) * PX
	word.size = Vector2(176, 31) * PX
	word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	word.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	word.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	word.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(word)
	say(row["how"], 5.0)
	Sound.play("step_planks", true, 0.7, -6.0)


func _wall(what: String, where: Rect2) -> void:
	var wall := StaticBody2D.new()
	wall.name = what
	wall.set_meta("is", what)
	wall.physics_material_override = _grip()
	_shaped(wall, where.size)
	wall.position = where.get_center()
	ground.add_child(wall)


static func _grip() -> PhysicsMaterial:
	var grip := PhysicsMaterial.new()
	grip.friction = 0.85
	grip.bounce = 0.04
	return grip


static func _shaped(body: PhysicsBody2D, size: Vector2) -> void:
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	(shape.shape as RectangleShape2D).size = size
	body.add_child(shape)
	body.collision_layer = LAYER
	body.collision_mask = LAYER


## A word of his, by his side.
func say(text: String, seconds := SAID_S) -> void:
	word.text = text
	_word_left = maxf(seconds, UiStyle.reading_seconds(text))


# --- The rope --------------------------------------------------------------------

func _command(event: InputEvent) -> Callable:
	if event.is_action_pressed("interact") or event.is_action_pressed("attack"):
		return _act
	return Callable()


## It falls as it is let go.
func _reads_at_once() -> bool:
	return true


func _act() -> void:
	if doing == SWINGING:
		_drop()
	elif counted():
		close()


## Whether E may end it: the last crate lies still and the bell has rung.
func counted() -> bool:
	return doing == DONE and since > 0.8


func _clicked_on(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
		_act()


func pivot() -> Vector2:
	return PIVOT + ALONG * (LONGEST - rope)


## Where the crate waits in the hold: the last two side by side.
static func waits(crate: int) -> Vector2:
	return HOLD[crate % 3 + int(crate >= Unloading.CRATES - 2)]


## Where the crate on the rope is: its middle.
func hangs() -> Vector2:
	var at := pivot() + Vector2(sin(angle), cos(angle)) * rope
	return at if doing != LIFTING else waits(Unloading.CRATES - left).lerp(at, ease(clampf(since / LIFT_S, 0.0, 1.0), -1.8))


## How it goes on once let go of.
func _goes() -> Vector2:
	return Vector2(cos(angle), -sin(angle)) * speed * rope * Unloading.KEEPS


func kind(crate: int) -> String:
	return "pine" if (day + crate) % 3 != 1 else "teak"


func _drop() -> void:
	var crate := RigidBody2D.new()
	crate.set_meta("kind", kind(Unloading.CRATES - left))
	crate.physics_material_override = _grip()
	_shaped(crate, CRATE)
	crate.gravity_scale = Unloading.GRAVITY / float(ProjectSettings.get_setting("physics/2d/default_gravity"))
	crate.linear_damp_mode = RigidBody2D.DAMP_MODE_REPLACE
	crate.angular_damp_mode = RigidBody2D.DAMP_MODE_REPLACE
	crate.linear_damp = 0.05
	crate.angular_damp = 1.6
	crate.contact_monitor = true
	crate.max_contacts_reported = 6
	crate.position = hangs()
	crate.rotation = -angle * Unloading.KEEPS
	crate.linear_velocity = _goes()
	# Its tilt comes out as it falls, so that it sits down where it lands.
	crate.angular_velocity = angle * Unloading.KEEPS * 2.0
	crate.body_entered.connect(_met.bind(crate))
	ground.add_child(crate)
	crates.append(crate)
	_last = crate
	left -= 1
	doing = FALLING
	since = 0.0
	Sound.play("whiff", true, 0.9, -8.0)


## What a falling crate has come down on.
func _met(what: Node, crate: RigidBody2D) -> void:
	if crate not in crates:
		return
	match String(what.get_meta("is", "crate")):
		"quay":
			_breaks.call_deferred(crate)
		"boat":
			_back.call_deferred(crate)
		_:
			if not crate.has_meta("sat"):
				crate.set_meta("sat", true)
				Sound.play("cheese_thud", true, 0.9, -5.0)
				yard.dust(crate.position + Vector2(0, CRATE.y / 2.0))
				if crates.size() == 1:
					say(row["words"]["first"])


func _gone(crate: RigidBody2D) -> void:
	crates.erase(crate)
	if crate == _last:
		_last = null
	crate.queue_free()


## It is where it was: that is no loss to anybody.
func _back(crate: RigidBody2D) -> void:
	if crate not in crates:
		return
	_gone(crate)
	left += 1
	Sound.play("cheese_thud", true, 0.7, -6.0)
	say(row["words"]["boat"])


func _breaks(crate: RigidBody2D) -> void:
	if crate not in crates:
		return
	_gone(crate)
	winced = 0.0
	var what := Unloading.inside(day, _broken)
	_broken += 1
	Sound.play("hit_blocked", true, 0.7, -2.0)
	var rings := what in ["spoon", "clock"]
	Sound.play("crystal" if rings else "item_drop", true, 0.8, -8.0)
	yard.opens(what, Vector2(crate.position.x, FLOOR - 6.0), crate.linear_velocity.x)
	if _broken <= Unloading.INSIDE.size():
		say(row["words"][what])


func _swims(crate: RigidBody2D) -> void:
	_gone(crate)
	winced = 0.0
	Sound.play("bucket_fill", true, 0.8, -2.0)
	yard.splash(crate.position.x, crate.get_meta("kind"))
	say(row["words"]["sea"])


## The top of what stands on the cart, anywhere or this `near` to `x`, in crates.
func top(x := -1.0, near := 0.85) -> float:
	var out := BED.position.y
	for crate in crates:
		if x < 0.0 or absf(crate.position.x - x) < CRATE.x * near:
			out = minf(out, crate.position.y - CRATE.y / 2.0)
	return out


## How many the cart has now.
func landed() -> int:
	return crates.size()


func close() -> void:
	# Nothing else falls while the world waits.
	PhysicsServer2D.set_active(false)
	super()
	if not _told:
		_told = true
		on_done.call(Unloading.grade(landed()) if doing == DONE else Afternoons.MISSED, landed())


# --- It goes on by itself ------------------------------------------------------------

func _physics_process(delta: float) -> void:
	if _told:
		return
	if not _awake:
		# The world is held still, its bodies with it: these fall all the same.
		_awake = true
		PhysicsServer2D.set_active(true)
	since += delta
	winced += delta
	if _word_left > 0.0:
		_word_left -= delta
		if _word_left <= 0.0:
			word.text = ""
	rope = move_toward(rope, clampf((top() if not crates.is_empty() else BED.position.y) - CLEAR - PIVOT.y, SHORTEST, LONGEST), delta * 40.0)
	for crate in crates.duplicate():
		if crate.position.x < QUAY and crate.position.y > WATER - 6.0:
			_swims(crate)
	match doing:
		LIFTING:
			if since >= LIFT_S:
				doing = SWINGING
				since = 0.0
		SWINGING:
			_push = Input.get_axis("move_left", "move_right")
			if bot:
				_plays_itself()
			if doing == SWINGING:
				var was := speed
				var now := Unloading.swing(angle, speed, rope, _push, delta)
				angle = now.x
				speed = now.y
				if was * speed < 0.0:
					Sound.play("step_planks", true, 0.6, -16.0)
		FALLING:
			if since > 0.5 and (_last == null or _last.linear_velocity.length() < 5.0 and absf(_last.angular_velocity) < 0.15) or since > 3.0:
				_next()
		DONE:
			if since > 2.6 and _word_left <= 0.0:
				close()
	_say_keys()


func _next() -> void:
	since = 0.0
	if left > 0:
		doing = LIFTING
		angle = Unloading.FROM
		speed = 0.0
		Sound.play("step_planks", true, 0.7, -8.0)
		return
	# The last one may have set the others going.
	if crates.any(func(crate: RigidBody2D) -> bool: return crate.linear_velocity.length() > 8.0):
		return
	doing = DONE
	var grade := Unloading.grade(landed())
	Sound.play("bell_ring" if grade == Afternoons.SUPERB else "ui_page", true, 1.0, -6.0)


## Three piles, the lowest first, each let go of as it would come down there.
func _plays_itself() -> void:
	var goal := 281.0
	for x: float in [313.0, 345.0]:
		if top(x) > top(goal) + 4.0:
			goal = x
	# As wide as it has to go, and after a while the middle will do.
	_push = signf(speed) if cos(angle) - speed * speed * rope / (2.0 * Unloading.GRAVITY) > 0.55 else 0.0
	var off := Unloading.lands(hangs(), _goes(), top(goal) - CRATE.y / 2.0) - (goal if since < 6.0 else 312.0)
	if off * _off <= 0.0 and since > 0.2 and absf(off) < 12.0:
		_drop()
	_off = off


func _say_keys() -> void:
	var says := ("{key:interact}  go on" if counted() else "") if doing == DONE else "{key:move_left}/{key:move_right}  swing      {key:interact}  let go      Esc  leave"
	if says == _keys:
		return
	_keys = says
	if footer != null:
		footer.queue_free()
	footer = UiStyle.plated_footer(says, Vector2(530, 660)) if says != "" else null
	if footer != null:
		add_child(footer)


func _hands_changed() -> void:
	_keys = ""


## `what`'s frame drawn on `onto` with its foot on `foot`.
static func put(onto: CanvasItem, what: String, frame: int, foot: Vector2, art := ART) -> void:
	onto.draw_texture(WorldArt.texture(art, what, frame), (foot - WorldArt.foot(art, what)).round())


## The picture, from the far shore to his shoulder.
class Yard:
	extends Control

	const ROPE := Color("7b513f")
	const ROPE_LIT := Color("fbdfa6")
	const FOAM := Color("d6efe0")
	const DEEP := Color("215c80")
	## How far each sort of thing rolls on, as what the stone leaves of its speed.
	const SLIDES := {"orange": 0.99, "spoon": 0.9}
	var of: QuayScreen
	var _t := 0.0
	## What flew out: {piece, frame, at, by, floor, turns, left}; what swims: {kind, x, age}.
	var _bits: Array[Dictionary] = []
	var _swimming: Array[Dictionary] = []
	var _rings: Array[Dictionary] = []
	var _gulls: Array[Gull] = []


	func _ready() -> void:
		for perch in QuayScreen.PERCHES:
			var gull := Gull.new()
			gull.home = perch
			gull.at = perch
			_gulls.append(gull)


	func _bit(piece: String, frame: int, at: Vector2, by: Vector2, lasts := INF) -> void:
		_bits.append({"piece": piece, "frame": frame, "at": at, "by": by, "floor": QuayScreen.FLOOR + randf_range(0.0, 7.0), "left": lasts})


	func dust(at: Vector2) -> void:
		if of.still:
			return
		for i in 8:
			_bit("", 0, at + Vector2(-14 + i * 4, -1), Vector2(-60 + i * 17, -40), 0.22)


	## What was in it, for all to see.
	func opens(what: String, at: Vector2, by: float) -> void:
		for i in 7:
			_bit("splinter", i % 4, at, Vector2(randf_range(-90, 90) + by * 0.4, randf_range(-170, -60)), 1.4 if i > 3 else INF)
		if what not in SLIDES:
			# There is one of it: where it can be seen.
			_bit(what, 0, Vector2(clampf(at.x, QuayScreen.QUAY + 12.0, 350.0), at.y - 4.0), Vector2(0, -110))
		for i in {"orange": 6, "spoon": 7}.get(what, 0) as int:
			_bit(what, 0, at + Vector2(i * 3 - 8, -4), Vector2(by * 0.3 + randf_range(-85, 85), randf_range(-130, -70)))


	func splash(x: float, kind: String) -> void:
		_swimming.append({"kind": kind, "x": x, "age": 0.0})
		_rings.append({"x": x, "age": 0.0})
		for i in 0 if of.still else 12:
			_bit("", 0, Vector2(x, QuayScreen.WATER - 2), Vector2(-77 + i * 14, randf_range(-170, -70)), 0.7)


	func _process(delta: float) -> void:
		_t += delta
		for bit in _bits.duplicate():
			bit["left"] -= delta
			if bit["left"] <= 0.0:
				_bits.erase(bit)
				continue
			_falls(bit, delta)
		for ring in _rings.duplicate():
			ring["age"] += delta
			if ring["age"] > 1.6:
				_rings.erase(ring)
		for one in _swimming:
			one["age"] += delta
			one["x"] = maxf(14.0, one["x"] - delta * 3.0)
		for gull in _gulls:
			if gull.idle() and gull.rides.is_empty():
				_interests(gull)
			if gull.rides.is_empty() and not _swimming.is_empty() and gull.idle() and float(_swimming[0]["age"]) > 1.5 and not _gulls.any(func(other: Gull) -> bool: return not other.rides.is_empty()):
				gull.rides = _swimming[0]
				gull.goes(_raft(gull.rides))
			gull.tick(delta, of.still)
			if gull.idle() and not gull.rides.is_empty():
				gull.at = _raft(gull.rides)
		queue_redraw()


	## The top of a crate that swims.
	func _raft(one: Dictionary) -> Vector2:
		return Vector2(one["x"], QuayScreen.WATER - 7.0 + (0.0 if of.still else sin(float(one["age"]) * 2.1) * 1.5))


	func _falls(bit: Dictionary, delta: float) -> void:
		var at: Vector2 = bit["at"]
		var by: Vector2 = bit["by"]
		if bit.get("taken", false) or by == Vector2.ZERO:
			return
		by.y += Unloading.GRAVITY * delta
		at += by * delta
		if at.y >= float(bit["floor"]) and at.x > QuayScreen.QUAY - 2.0 and bit["piece"] != "":
			at.y = bit["floor"]
			by = Vector2(by.x * (SLIDES.get(bit["piece"], 0.8) as float), -by.y * 0.34 if by.y > 60.0 else 0.0)
			if absf(by.x) < 4.0 and by.y == 0.0:
				by = Vector2.ZERO
		elif at.y > QuayScreen.WATER and at.x <= QuayScreen.QUAY - 2.0:
			bit["left"] = 0.0
			if bit["piece"] != "":
				_rings.append({"x": at.x, "age": 0.6})
		bit["at"] = at
		bit["by"] = by


	## What lies still and is small enough to be anybody's, or a crate that swims.
	func _interests(gull: Gull) -> void:
		for bit in _bits.filter(func(one: Dictionary) -> bool: return one["piece"] == "bowler") + _bits:
			if bit["by"] == Vector2.ZERO and not bit.get("taken", false) and bit["piece"] in ["orange", "spoon", "bowler"]:
				bit["taken"] = true
				gull.takes(bit, _bits)
				Sound.play("goose", false, 1.9, -14.0)
				return
			if bit["by"] == Vector2.ZERO and not bit.get("taken", false) and bit["piece"] in ["cello", "clock"]:
				bit["taken"] = true
				gull.home = bit["at"] - Vector2(0, WorldArt.foot(QuayScreen.ART, bit["piece"]).y - 3)
				gull.goes(gull.home)
				return


	func _draw() -> void:
		draw_texture(QuayScreen.ROOM, Vector2.ZERO)
		# The tide goes out from under her, a pixel a crate; she breathes meanwhile.
		var tide := Vector2(0, (Unloading.CRATES - of.left) / 2 + (0 if of.still else roundi(sin(_t * 1.3) * 0.8)))
		QuayScreen.put(self, "mast", 0, tide)
		_hold(tide)
		QuayScreen.put(self, "boat", 0, tide)
		for one in _swimming:
			_swims(one)
		for ring in _rings:
			var wide := roundf(6.0 + float(ring["age"]) * 22.0)
			for side: float in [-1.0, 1.0]:
				draw_rect(Rect2(roundf(ring["x"]) + side * wide - 3.0, QuayScreen.WATER + 2.0, 6, 1), FOAM)
		QuayScreen.put(self, "cart", 0, Vector2(246, 150))
		if of.doing in [QuayScreen.LIFTING, QuayScreen.SWINGING]:
			_shadow()
		for crate in of.crates:
			_crate(crate.get_meta("kind"), crate.position, crate.rotation)
		for bit in _bits:
			if bit["piece"] == "":
				draw_rect(Rect2((bit["at"] as Vector2).round(), Vector2(1, 2)), FOAM)
			else:
				QuayScreen.put(self, bit["piece"], bit["frame"], bit["at"])
		_rope()
		for gull in _gulls:
			gull.draw_on(self)
		var look := QuayScreen.ASIDE
		if of.winced < 0.9:
			look = QuayScreen.WINCE
		elif of.doing == QuayScreen.DONE:
			look = QuayScreen.PLEASED if Unloading.grade(of.landed()) == Afternoons.SUPERB else QuayScreen.CALM
		elif of._word_left > 0.0:
			look = QuayScreen.CALM
		QuayScreen.put(self, "brin", look, Vector2(363, 176))


	## Three at a time; the next three come up from below as the last of these goes.
	func _hold(tide: Vector2) -> void:
		var first := Unloading.CRATES - of.left + int(of.doing in [QuayScreen.LIFTING, QuayScreen.SWINGING])
		var below := 0.0
		if first > 0 and first % 3 == 0 and of.doing == QuayScreen.LIFTING and not of.still:
			below = 50.0 * (1.0 - smoothstep(0.0, QuayScreen.LIFT_S, of.since))
		for crate in range(first, mini(first - first % 3 + 3, Unloading.CRATES)):
			var at := QuayScreen.waits(crate)
			# Behind her side until then.
			at.y = minf(at.y + below, 196.0)
			QuayScreen.put(self, of.kind(crate), 0, tide + at, QuayScreen.CRATES)


	func _crate(kind: String, at: Vector2, turned: float) -> void:
		QuayScreen.put(self, kind, posmod(roundi(rad_to_deg(turned) / 5.0), 36), at, QuayScreen.CRATES)


	## Under what hangs, on whatever is there: it says where it is.
	func _shadow() -> void:
		var middle := roundf(of.hangs().x)
		for x in range(middle - 11, middle + 11):
			if x > QuayScreen.BED.position.x and x < QuayScreen.BED.end.x:
				draw_rect(Rect2(x, roundf(of.top(x, 0.5)) - 1.0, 1, 2), Color(0.14, 0.1, 0.2, 0.5))
			elif x > QuayScreen.QUAY + 2.0:
				draw_rect(Rect2(x, QuayScreen.FLOOR + 2.0, 1, 2), Color(0.14, 0.1, 0.2, 0.35))


	func _rope() -> void:
		var hangs := of.doing in [QuayScreen.LIFTING, QuayScreen.SWINGING]
		var from := of.pivot()
		var to := of.hangs() if hangs else from + Vector2(0, 34)
		var way := from.direction_to(to)
		var ring := to - way * (QuayScreen.CRATE.y / 2.0 + 9.0) if hangs else to
		QuayScreen.put(self, "pulley", 0, from)
		_line(from, ring)
		if hangs:
			var turned := -atan2(way.x, way.y)
			for side: float in [-1.0, 1.0]:
				_line(ring, to + Vector2(side * 12.0, -11.0).rotated(turned * Unloading.KEEPS))
			_crate(of.kind(Unloading.CRATES - of.left), to, turned * Unloading.KEEPS)
		draw_rect(Rect2(ring.round() - Vector2(2, 1), Vector2(4, 3)), Color("3b2538"))
		draw_rect(Rect2(ring.round() - Vector2(1, 1), Vector2(2, 1)), Color("a6a6bc"))


	## A rope of whole pixels, its light on its left.
	func _line(from: Vector2, to: Vector2) -> void:
		var steps := maxi(1, int(maxf(absf(to.x - from.x), absf(to.y - from.y))))
		for i in steps + 1:
			var at := from.lerp(to, float(i) / steps).round()
			draw_rect(Rect2(at, Vector2(2, 1)), ROPE)
			if i % 3 != 0:
				draw_rect(Rect2(at, Vector2.ONE), ROPE_LIT)


	## A crate with the water up to its middle.
	func _swims(one: Dictionary) -> void:
		var age: float = one["age"]
		var down := maxf(0.0, 14.0 - age * 30.0) if age < 0.5 else 0.0 if of.still else sin(age * 2.1) * 1.5
		var at := Vector2(one["x"], QuayScreen.WATER + 4.0 + down).round()
		var drawn := WorldArt.texture(QuayScreen.CRATES, one["kind"], 2 if of.still or sin(age * 0.9) > 0.0 else 34)
		var size := drawn.get_size()
		var shown := clampf(QuayScreen.WATER + 5.0 - (at.y - size.y / 2.0), 0.0, size.y)
		draw_texture_rect_region(drawn, Rect2(at - size / 2.0, Vector2(size.x, shown)), Rect2(0, 0, size.x, shown))
		draw_rect(Rect2(at.x - 17, QuayScreen.WATER + 5.0, 34, 1), FOAM)
		draw_rect(Rect2(at.x - 12, QuayScreen.WATER + 7.0, 25, 1), DEEP)


## One of the two with an interest: it stands on its perch, goes to what lies about, and takes it home.
class Gull:
	extends RefCounted

	const FLIES := 130.0
	const PECKS_S := 0.5
	## It has done with a spoon after so long, and never with a hat.
	const HAS_S := 3.0
	var home := Vector2.ZERO
	var at := Vector2.ZERO
	## The crate it goes to sea on, {} for none.
	var rides: Dictionary = {}
	var _to := Vector2.INF
	var _from := Vector2.ZERO
	var _way := 0.0
	var _prey: Dictionary = {}
	var _among: Array[Dictionary] = []
	var _holds := ""
	var _pecks := 0.0
	var _had := 0.0
	var _t := 0.0


	func idle() -> bool:
		return _to == Vector2.INF and _holds == ""


	func goes(to: Vector2) -> void:
		_to = to
		_from = at
		_way = 0.0


	func takes(what: Dictionary, among: Array[Dictionary]) -> void:
		_prey = what
		_among = among
		goes((what["at"] as Vector2) + Vector2(8, 0))


	func tick(delta: float, still: bool) -> void:
		_t += delta
		if _to == Vector2.INF and _holds != "" and _holds != "bowler":
			_had += delta
			if _had > HAS_S:
				_holds = ""
				_had = 0.0
		if _pecks > 0.0:
			_pecks -= delta
			if _pecks <= 0.0:
				_holds = _prey["piece"]
				_among.erase(_prey)
				_prey = {}
				goes(home)
			return
		if _to == Vector2.INF:
			return
		_way = minf(1.0, _way + delta * FLIES / maxf(30.0, _from.distance_to(_to)))
		at = _from.lerp(_to, smoothstep(0.0, 1.0, _way)) - Vector2(0, 0.0 if still else sin(_way * PI) * 26.0)
		if _way >= 1.0:
			at = _to
			_to = Vector2.INF
			if not _prey.is_empty():
				_pecks = PECKS_S


	func draw_on(onto: Control) -> void:
		var look := "gull_stand"
		if _pecks > 0.0:
			look = "gull_peck"
		elif _to != Vector2.INF:
			look = "gull_up" if int(_t * 9.0) % 2 == 0 else "gull_down"
		QuayScreen.put(onto, look, 0, at)
		if _holds == "bowler":
			QuayScreen.put(onto, _holds, 0, at - Vector2(4, 15 if _to == Vector2.INF else 8))
		elif _holds != "":
			QuayScreen.put(onto, _holds, 0, at - Vector2(10, 7 if _to == Vector2.INF else 0))

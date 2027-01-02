class_name LineScreen
extends GestureScreen
## areas: screen trade gathering
## One of the great fish on the line (Angling), from where one holds the rod. What goes on the hook comes
## out of the bag, and it has its own opinion of that; it asks twice before it takes; then the line. It
## pulls to a side and one gives, it tires and one winds; the rod bends, the reel sings, and the line goes
## pale before it breaks. Held up, it is measured against whoever holds it, and let go: nobody keeps one.
## For one of Pike's pieces somebody stands by, and the words are theirs (`by`); for the last it is he who
## takes his own hook out. Drawn by tools/hand/great_fish.py and great_waters.py; its shadow, the rod and the line are drawn here,
## a pixel at a time. Left with Esc, nothing of it is kept.

const NODE := "line_screen"
const ART := "great_fish"
## How the last one ended, for the report.
static var went := ""
const SIZE := Vector2(427, 240)
enum { CHOOSES, WAITS, PLAYS, BROKEN, HOLDS, LETS_GO }
## Where the rod's foot is, and its tip when nothing pulls.
const FOOT := Vector2(292, 246)
const TIP := Vector2(262, 58)
const REEL := 0.2
const HAND := 0.33
## The water one plays it in, in the picture's pixels: as far as it goes, as near, and across.
const ROOM := {"": Rect2(84, 106, 262, 82), "mitten": Rect2(112, 140, 204, 48), "button": Rect2(128, 108, 226, 80), "lodger": Rect2(92, 108, 190, 80)}
const BOX := Vector2(170, 219)
const PLACES := 9
const PLACE := 23.0
## Seconds: it comes to have a look, it asks (twice), how long it has hold before it lets go again.
const COMES_S := 2.6
const ASKS_S := 1.0
const BITES_S := 1.15
## The same for whoever hasn't caught one yet: they are told, and have to read it.
const LEARNS_S := 2.2
## Seconds a hand lets go by without winding, before the word comes back.
const SLACK_S := 7.0
const CAST_S := 0.55
## When, held up for him, Pike's pliers have closed on his own hook.
const UNHOOKS_S := 3.0
## How each one looks from over it: how long near the boat, how thick, its back, the light on it, its fins,
## what it is marked with, and its shadow.
const LOOKS := {
	"button": [96.0, 19.0, "e2892f", "fbcf62", "f8dc94", "fff4d8", "173a52"],
	"lodger": [132.0, 14.0, "5f7a40", "8fa356", "9aa85c", "3c5436", "12262e"],
	"passenger": [186.0, 23.0, "5a5c50", "84805c", "757258", "3f4848", "18242e"],
	"mitten": [104.0, 16.0, "5f739f", "a9c0dc", "ea9f86", "dfeef4", "142648"],
	"pilot": [96.0, 17.0, "3f74a4", "7fb9cc", "9ad0d8", "ffe9a0", "0c1430"],
	"cobbler": [100.0, 27.0, "8a6450", "b98e68", "a07458", "5a4440", "173e56"],
	"needle": [156.0, 15.0, "4a6494", "93a7c0", "3c4f82", "cfd8e0", "122a52"],
	"sunday": [70.0, 46.0, "bfc2cc", "e8e6e0", "959ab0", "fbf6e8", "3a7c90"],
}
const CANE := [Color("f4dc9a"), Color("d9ab5c"), Color("a8743c"), Color("704a34")]
const LINE := Color("1c1228")
const SLACK := Color("ecd68c")
const FOAM := Color("f2fbf0")
const SPINE := 14
## What lies on the water is seen from over it, and a little from the side.
const FLAT := 0.7
const TICK := 1.0 / 60.0

var row: Dictionary
var line: Angling
var words: Dictionary
var doing := CHOOSES
## The piece it is for, and what whoever stands by says; whether one has held one of them up before.
var lesson := ""
var his := {}
var knows := false
## What there is in the bag to put on a hook, and the one under the hand.
var things: Array[String] = []
var under := 0
## What whoever stands by has brought for it: first in the box whatever the bag holds, and never used up.
var brought := ""
## The first of the things the box has room to show.
var first := 0
## Whether E, or a finger, is down, and where the finger is.
var held := false
var pointed := false
var pointer := Vector2.ZERO
var lean := 0.0
## Seconds since this part began, and since the last thing it did.
var since := 0.0
var turned := 9.0
var bites_at := 0.0
var asked := 0
## The body, from its nose: a chain that follows itself.
var body: Array[Vector2] = []
## How near the top of the water it is, 1 with its back out.
var up := 0.4
## How much of it one sees: it comes up out of the deep and goes down into it, for the water's edge is stone, or ice.
var seen := 0.0
var spun := 0.0
var drops: Array[Dictionary] = []
var rings: Array[Dictionary] = []
var picture: Picture
var titles: Label
## For a run stopped there, and the report.
var bot_grade := Afternoons.SUPERB
var _glints: Array[Vector3] = []
var _reeled := 0.0
var _said := {}
var _slack := 0.0
var _bot_waits := 0.6
## Where on its round it began, and which way it goes.
var _round := 0.0
var _way := 1.0


## Great fish `id` on the line, whoever asked for it standing by.
static func play(world: World, id: String, by_itself := false, as_well := Afternoons.SUPERB) -> LineScreen:
	var screen := LineScreen.new()
	screen.name = NODE
	screen.row = Angling.by_id(id)
	screen.lesson = Angling.lesson(id, GameState)
	screen.his = Text.doc("great_fish")["by"].get(screen.lesson, {})
	screen.knows = not Trades.finds(Angling.ID, GameState.hero).is_empty()
	screen.bot = by_itself
	screen.bot_grade = as_well
	screen.on_done = came_in.bind(screen)
	world.add_child(screen)
	return screen


static func playing(world: World) -> LineScreen:
	return world.get_node_or_null(NODE) as LineScreen


## Held up, it is written down, and the piece it was for goes on; left with Esc, it is where it was.
static func came_in(grade: int, screen: LineScreen) -> void:
	went = "%s %s" % [screen.row["id"], ["missed", "poor", "good", "superb"][grade + 1]]
	if grade == Afternoons.MISSED:
		if screen.doing == BROKEN:
			Angling.goes(screen.row, false, GameState)
		return
	Trades.find(Angling.ID, screen.row["id"], GameState.hero)
	Trades.keep(Angling.ID, screen.row["id"], grade, GameState.hero)
	Angling.goes(screen.row, true, GameState)
	if screen.lesson != "":
		Tales.keep(screen.lesson, "grade", grade, GameState)
		Tales.go_on(screen.lesson, GameState)
	GameState.save_now()


func _open() -> void:
	_lay(SIZE, Rect2(104, 4, 219, 36))
	words = Text.doc("great_fish")["says"]
	line = Angling.new(row, 7 if bot else int(GameState.world.steps))
	brought = row["fond"][0] if his.has("box") else ""
	things = baits(GameState.pack.items, brought)
	var water := Sprite2D.new()
	water.centered = false
	water.texture = load("res://assets/world/great_water_%s.png" % row["id"])
	_put_on(water)
	_find_glints(water.texture.get_image())
	picture = Picture.new()
	picture.of = self
	picture.material = arms()
	_put_on(picture)
	body.resize(SPINE)
	if things.is_empty():
		says("empty", 4.0)
	else:
		says("box", 3.0)


## What the bag `items` has that could go on a hook: whatever is eaten first, then whatever is small.
static func baits(items: Dictionary, lent := "") -> Array[String]:
	var fond := {}
	for one: Dictionary in Angling.all():
		for id: String in one["fond"]:
			fond[id] = true
	var out: Array[String] = []
	for food: bool in [true, false]:
		for id: String in items:
			var item := Catalog.item(id)
			if (item.get("category", "") == "food") == food and not item.get("quest", false) and (food or fond.has(id) or int(item.get("value", 0)) <= 12):
				out.append(id)
	if lent != "":
		out.erase(lent)
		out.push_front(lent)
	return out


func says(what: String, seconds := SAID_S) -> void:
	say(his.get(what, words.get(what, "")), seconds)


## Said the first times it happens, to whoever is still learning.
func teaches(what: String, times := 2) -> void:
	if knows and what != "leap" or int(_said.get(what, 0)) >= times:
		return
	_said[what] = int(_said.get(what, 0)) + 1
	says(what, 2.2)


func room() -> Rect2:
	return ROOM.get(row["id"], ROOM[""])


func float_at() -> Vector2:
	return room().position + room().size * Vector2(0.46, 0.5)


func _becomes(what: int) -> void:
	doing = what
	since = 0.0


func _grade() -> int:
	return line.grade() if doing in [HOLDS, LETS_GO] else Afternoons.MISSED


# --- The hands ------------------------------------------------------------------

func _command(event: InputEvent) -> Callable:
	var acts := event.is_action_pressed("interact") or event.is_action_pressed("attack")
	if event.is_action_released("interact") or event.is_action_released("attack"):
		return _grips.bind(false)
	match doing:
		CHOOSES:
			if acts:
				return _cast
			for way: Array in [["move_left", -1], ["move_right", 1]]:
				if event.is_action_pressed(way[0], true):
					return _choose.bind(way[1])
		WAITS:
			if acts:
				return _strike
		PLAYS:
			if acts:
				return _grips.bind(true)
		HOLDS:
			if acts:
				return _sets_free
	return Callable()


func _grips(on: bool) -> void:
	held = on
	pointed = false


func _clicked_on(event: InputEvent) -> void:
	var move := event as InputEventMouse
	if move != null:
		pointer = move.position
	var click := event as InputEventMouseButton
	if click == null or click.button_index != MOUSE_BUTTON_LEFT:
		return
	if doing == PLAYS:
		_grips(click.pressed)
		pointed = click.pressed
		return
	held = false
	if not click.pressed:
		return
	match doing:
		CHOOSES:
			# Past an end of the box is the next along.
			var nth := first + clampi(floori((click.position.x - BOX.x + PLACE * PLACES / 2.0) / PLACE), -1, PLACES)
			if absf(click.position.y - BOX.y) < 20.0 and nth >= 0 and nth < things.size() and nth != under:
				_choose(nth - under, 0)
			else:
				_cast()
		WAITS:
			_strike()
		HOLDS:
			_sets_free()


## Where the rod is asked to lean: the keys, or the finger that holds it.
func _leant() -> float:
	return clampf((pointer.x - 214.0) / 90.0, -1.0, 1.0) if pointed else Input.get_axis("move_left", "move_right")


func _choose(by: int, ahead := 1) -> void:
	if things.is_empty():
		return
	under = posmod(under + by, things.size())
	first = row_from(first, under, things.size(), PLACES, ahead)
	Sound.play("ui_tick", true, 1.0, -10.0)
	say(Catalog.item_name(things[under]), 1.2)


func _cast() -> void:
	if since < 0.3 or things.is_empty():
		return
	_becomes(WAITS)
	asked = 0
	bites_at = COMES_S + ASKS_S * (2 + randi() % 2)
	Sound.play("fish_cast")
	_round = randf() * TAU
	_way = 1.0 if randf() < 0.5 else -1.0
	body.fill(float_at())
	seen = 0.0
	teaches("wait", 1)


func _strike() -> void:
	if since < CAST_S + 0.2:
		return
	var wants := Angling.likes(row, things[under])
	if wants and since >= bites_at:
		_becomes(PLAYS)
		held = false
		turned = 0.0
		Sound.play("fish_catch")
		Sound.play("sail", true, 1.5, -6.0)
		_splash(float_at(), 12)
		line.side = clampf((body[0].x - room().get_center().x) / (room().size.x / 2.0), -0.6, 0.6)
		_spend()
		says("on", 1.2)
		return
	# Too soon: it goes off a little, and comes back to it.
	Sound.play("fish_nothing")
	_splash(float_at(), 4)
	says("early")
	since = CAST_S
	bites_at = COMES_S + ASKS_S * (1 + randi() % 3)
	asked = 0


func _spend() -> void:
	if things[under] == brought:
		return
	GameState.pack.spend(things[under], 1)
	GameState.pack_changed()
	var was := things[under]
	things = baits(GameState.pack.items, brought)
	under = maxi(0, things.find(was))
	first = row_from(first, under, things.size(), PLACES, 0)


## Whether it can be let go yet: for Pike's last piece, not with his hook in it.
func _can_go() -> bool:
	return since > (UNHOOKS_S + 1.2 if lesson == "fishing_3" else 0.9)


func _sets_free() -> void:
	if not _can_go():
		return
	_becomes(LETS_GO)
	Sound.play("fish_cast", true, 0.7)
	_splash(Vector2(214, 176), 16)
	titles.queue_free()
	says("free", 2.6)


# --- It goes on by itself ---------------------------------------------------------

func _going(delta: float) -> void:
	turned += delta
	var steps := maxi(1, ceili(delta / TICK))
	for i in steps:
		_step(delta / steps)
	for drop in drops:
		drop["at"] += drop["by"] * delta
		drop["by"] += Vector2(0, 190.0) * delta
	drops = drops.filter(func(drop: Dictionary) -> bool: return drop["at"].y < drop["to"])
	for ring in rings:
		ring["age"] += delta
	rings = rings.filter(func(ring: Dictionary) -> bool: return ring["age"] < 1.1)
	picture.queue_redraw()


func _step(delta: float) -> void:
	since += delta
	up = move_toward(up, 1.0 if doing == PLAYS and line.doing in [Angling.RESTS, Angling.SPENT] else 0.62 if doing == PLAYS else 0.42, delta * 1.4)
	var comes := doing == WAITS and since > 1.0 and (asked == 0 or Angling.likes(row, things[under]))
	seen = move_toward(seen, 1.0 if doing == PLAYS or comes else 0.0, delta * 1.5)
	_bot_waits -= delta
	match doing:
		CHOOSES:
			_leaves(delta)
			lean = move_toward(lean, 0.0, delta * 3.0)
			if bot and _bot_waits <= 0.0:
				_bot_chooses()
		WAITS:
			_waits(delta)
		PLAYS:
			_plays(delta)
		BROKEN:
			_leaves(delta)
			if since > 2.6:
				close()
		HOLDS:
			if lesson == "fishing_3" and since >= UNHOOKS_S and since - delta < UNHOOKS_S:
				Sound.play("crystal", true, 0.8, -6.0)
				say(his["out"], 6.0)
			if bot and since > 3.4 and _can_go():
				_sets_free()
		LETS_GO:
			if since > 2.8:
				close()


func _waits(delta: float) -> void:
	var wants := Angling.likes(row, things[under])
	var at := float_at()
	if wants or asked == 0:
		# Round the float, nearer and nearer, and under it.
		var wide := (room().size * 0.28).lerp(Vector2(16, 7), smoothstep(1.0, COMES_S, since))
		_swims(at + Vector2(0, 12) + Vector2.from_angle(_round + since * 1.5 * _way) * wide, delta)
	else:
		_leaves(delta)
	if since < COMES_S:
		return
	if not wants:
		if asked == 0 and since > COMES_S + 0.9:
			asked = 1
			_ring(at, 7.0)
			say(row["no"], 3.2)
		if since > COMES_S + 4.2:
			_becomes(CHOOSES)
			_bot_waits = 0.6
		return
	var asks := COMES_S + ASKS_S * asked
	if since >= asks and since < bites_at - 0.2:
		asked += 1
		Sound.play("pebble", true, 1.4, -10.0)
		_ring(at, 5.0)
		teaches("nibble", 1)
	if since >= bites_at and since - delta < bites_at:
		Sound.play("fish_bite")
		Sound.play("bucket_fill", true, 1.5, -12.0)
		_ring(at, 14.0)
		_splash(at, 6)
		teaches("bite", 9)
	if bot and since > bites_at + 0.25:
		_strike()
	elif since > bites_at + (BITES_S if knows else LEARNS_S):
		says("late")
		Sound.play("fish_nothing")
		_spend()
		_becomes(CHOOSES if not things.is_empty() else BROKEN)


func _plays(delta: float) -> void:
	var winds := _bot_winds() if bot else held
	var to := _bot_leans() if bot else _leant()
	lean = move_toward(lean, to, delta * 4.0)
	var was := line.far
	var came := line.step(winds, lean, delta)
	_swims(fish_at(), delta)
	# A hand that winds nothing while it could is told again, however much it knows.
	_slack = 0.0 if winds else _slack + delta
	if _slack > SLACK_S and line.doing in [Angling.RESTS, Angling.SPENT]:
		_slack = 0.0
		says("spent" if line.doing == Angling.SPENT else "rest")
	spun += (line.far - was) * -2.2
	_sings(line.far - was)
	match came:
		Angling.TURNED:
			turned = 0.0
			_splash(body[0], 7)
			Sound.play("fish_cast", true, 0.8, -6.0)
			teaches("run")
		Angling.LEAPT:
			turned = 0.0
			_splash(body[0], 14)
			Sound.play("bucket_fill", true, 0.8)
			teaches("leap", 3)
		Angling.TIRED:
			turned = 0.0
			_ring(body[0], 11.0)
			if line.doing == Angling.SPENT:
				says("spent", 2.4)
			else:
				teaches("rest")
		Angling.BROKE:
			_breaks()
			return
		Angling.LANDED:
			land()
			return
	if line.strain > Angling.PALE:
		if absf(line.side) > Angling.SNAG and row.get("rubs", 0.0) > 0.0:
			teaches("snag")
		else:
			teaches("pale", 3)
	elif line.doing == Angling.RUNS and line.turns >= 2 and turned > 0.5 and lean * line.way > -0.2:
		teaches("lean")


## The reel, as it takes the line and as it gives it: the more that goes, the higher it sings.
func _sings(by: float) -> void:
	_reeled += absf(by)
	if _reeled < (0.16 if by > 0.0 else 0.3):
		return
	_reeled = 0.0
	if by > 0.0:
		Sound.play("ui_tick", false, 1.5 + line.strain * 0.9, -7.0)
	else:
		Sound.play("ui_tick", false, 0.9 + line.strain * 0.3, -11.0)


func _breaks() -> void:
	_becomes(BROKEN)
	held = false
	Sound.play("whiff", true, 1.5)
	Sound.play("hit_blunt", true, 1.6, -6.0)
	_splash(body[0], 10)
	say(row["gone"] if his.get("broke", "") == "" else his["broke"], 2.6)


func land() -> void:
	_becomes(HOLDS)
	held = false
	Sound.play("fish_catch")
	Sound.play("quest_done", false, 1.0, -4.0)
	_splash(Vector2(214, 190), 26)
	word.text = ""
	_word_left = 0.0
	titles = UiStyle.titled(TitleScreen.written(UiStyle.label(Text.t(row["name"]), UiStyle.BIG, UiStyle.CREAM)))
	titles.size = Vector2(1280, 60)
	titles.position = Vector2(0, 8)
	titles.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(titles)
	word.position = Vector2(170, 84)
	word.size = Vector2(940, 80)
	word.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	word.text = row["held"]
	if row["id"] == "mitten" and Tales.told("fishing_2", GameState) or row["id"] == "passenger" and Tales.told("fishing_3", GameState):
		word.text = row["since"]


## Where the fish is in the picture: by the line that is out, and how far to a side.
func fish_at() -> Vector2:
	var here := room()
	var out := clampf((line.far - Angling.NEAR) / (float(row["far"]) * 1.2), 0.0, 1.0) ** 0.7
	return Vector2(here.get_center().x + line.side * here.size.x * lerpf(0.5, 0.34, out), lerpf(here.end.y, here.position.y, out))


## On the way it was going, and down.
func _leaves(delta: float) -> void:
	if seen > 0.0:
		_swims(body[0] + (body[0] - body[2]).normalized() * 60.0 * delta, delta)


## Its nose goes there, and the rest of it after: a chain, flat on the water.
func _swims(to: Vector2, delta: float) -> void:
	var by := to - body[0]
	body[0] += by.limit_length(160.0 * delta)
	var step := _size(body[0]) * float(LOOKS[row["id"]][0]) / SPINE
	# It bends, it doesn't fold: a long one the less.
	var most := minf(0.3, 1.5 * float(LOOKS[row["id"]][1]) / float(LOOKS[row["id"]][0]))
	for i in range(1, SPINE):
		var back := (body[i] - body[i - 1]) / Vector2(1, FLAT)
		if back.length() < 0.01:
			back = Vector2(0.3 * (i % 2 - 0.5), -1)
		back = back.normalized()
		if i > 1:
			var ahead := ((body[i - 1] - body[i - 2]) / Vector2(1, FLAT)).normalized()
			back = ahead.rotated(clampf(ahead.angle_to(back), -most, most))
		body[i] = body[i - 1] + back * step * Vector2(1, FLAT)


## How large it is there: smaller the further off.
func _size(at: Vector2) -> float:
	return lerpf(0.55, 1.15, clampf((at.y - 100.0) / 84.0, 0.0, 1.0))


func _splash(at: Vector2, many: int) -> void:
	_ring(at, many * 0.9)
	for i in many:
		drops.append({"at": at, "by": Vector2(randf_range(-46, 46), randf_range(-90, -34)) * (0.6 + many / 40.0), "to": at.y + randf_range(-2, 5)})


func _ring(at: Vector2, wide: float) -> void:
	rings.append({"at": at, "wide": wide, "age": 0.0})


# --- The harness's hand -----------------------------------------------------------

func _bot_chooses() -> void:
	for nth in things.size():
		if Angling.likes(row, things[nth]):
			under = nth
			_cast()
			return


func _bot_winds() -> bool:
	if bot_grade == Afternoons.MISSED:
		return since > 3.0
	return line.doing in [Angling.RESTS, Angling.SPENT] and line.told <= 0.1


func _bot_leans() -> float:
	return -0.8 * line.way if line.doing == Angling.RUNS and bot_grade != Afternoons.MISSED else 0.0


func _keys_now() -> String:
	match doing:
		CHOOSES:
			return "{key:move_left}/{key:move_right}  choose      {key:interact}  cast      Esc  leave" if not things.is_empty() else "Esc  leave"
		WAITS:
			return "{key:interact}  pull      Esc  leave"
		PLAYS:
			return "{key:interact}  hold to wind      {key:move_left}/{key:move_right}  lean the rod"
		HOLDS:
			return "{key:interact}  let it go" if _can_go() else ""
	return ""


## Of the harness's report.
func told() -> String:
	return "%s %s %s far %d strain %.1f" % [row["id"], ["chooses", "waits", "plays", "broken", "holds", "lets_go"][doing], things[under] if not things.is_empty() else "nothing", roundi(line.far), line.strain]


## Where the light moves on the water: short strokes, only where the picture has water under all their way.
func _find_glints(water: Image) -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 11
	for i in 240:
		var at := Vector2i(dice.randi_range(8, 400), dice.randi_range(98, 214))
		var long := 3 + int((at.y - 90) / 14.0)
		var wet := true
		for x in range(at.x - 7, at.x + long + 7, 2):
			var c := water.get_pixel(clampi(x, 0, 426), at.y)
			wet = wet and c.r < maxf(c.g, c.b) - 0.06
		if wet:
			_glints.append(Vector3(at.x, at.y, long))
		if _glints.size() == 44:
			return


## Everything in the picture but its water.
class Picture:
	extends Control

	var of: LineScreen
	## Spans of a row already drawn: a body laid over itself is drawn once.
	var _rows := {}


	func _put(what: String, frame: int, foot: Vector2, tint := Color.WHITE) -> void:
		GestureScreen.piece_on(self, ART, what, frame, foot, tint)


	func _dot(at: Vector2, color: Color, wide := 1.0, high := 1.0) -> void:
		draw_rect(Rect2(at.round(), Vector2(wide, high)), color)


	func _draw() -> void:
		_light()
		if of.doing in [HOLDS, LETS_GO]:
			_held()
			return
		if of.doing == PLAYS and of.line.doing == Angling.LEAPS:
			_leaps()
		elif of.seen > 0.0 and of.doing in [CHOOSES, WAITS, PLAYS, BROKEN]:
			_swimmer()
		_rings()
		if of.doing == PLAYS:
			_wake()
		_rod()
		for drop in of.drops:
			_dot(drop["at"], FOAM)
		if of.doing == CHOOSES:
			_box()


	## The water's light, each stroke a little this way and that.
	func _light() -> void:
		var now := GameClock.seconds()
		for i in of._glints.size():
			var one := of._glints[i]
			var turn := 0.5 if of.still else sin(now * 0.9 + i * 1.7)
			if turn < -0.2:
				continue
			_dot(Vector2(one.x + (0.0 if of.still else sin(now * 0.5 + i) * 4.0), one.y), Color(FOAM, 0.16 + 0.3 * turn), one.z * (0.5 + 0.5 * turn))


	# --- It ---------------------------------------------------------------------

	## From over it: its shadow, its line, its fins, its back and the light along it, paler the deeper it goes.
	func _swimmer() -> void:
		var look: Array = LOOKS[of.row["id"]]
		var long: float = look[0]
		var thick: float = look[1]
		var up := of.up * of.seen
		_laid(thick * 0.5, 0.0, 1.0, Vector2(4, 7) * up, Color(Color(look[6]), 0.42 * of.seen))
		_rows = {}
		_lay_fins(thick, 1.0)
		_lay(thick * 0.5 + 1.2, 0.0, 1.0, Vector2.ZERO)
		_fill(Color(LINE, 0.62 * up))
		_rows = {}
		_lay_fins(thick, 0.0)
		_lay(thick * 0.5, 0.84, 1.0, Vector2.ZERO)
		_fill(Color(Color(look[4]), 0.9 * up))
		_laid(thick * 0.5, 0.0, 0.86, Vector2.ZERO, Color(Color(look[2]), up))
		_laid(thick * 0.24, 0.05, 0.8, Vector2(-0.16, -0.12) * thick * of._size(of.body[0]), Color(Color(look[3]), 0.9 * up))
		_marks(Color(look[5]), thick, up)
		if long > 150.0:
			_lay_nose(long, Color(Color(look[3]), up))


	func _laid(half: float, from: float, to: float, shift: Vector2, color: Color) -> void:
		_rows = {}
		_lay(half, from, to, shift)
		_fill(color)


	## Its body from `from` to `to` of its length, `half` its width at the thickest, swimming.
	func _lay(half: float, from: float, to: float, shift: Vector2) -> void:
		var steps := maxf(40.0, float(LOOKS[of.row["id"]][0]) * of._size(of.body[0]) * 1.6)
		for i in range(int(from * steps), int(to * steps) + 1):
			var t := i / steps
			var at := _swum(t)
			var wide := half * of._size(at) * _round(t)
			var across := (_spine(minf(1.0, t + 0.04)) - _spine(maxf(0.0, t - 0.04))).orthogonal().normalized() * Vector2(1, FLAT)
			for k in range(-ceili(wide * 1.5), ceili(wide * 1.5) + 1):
				# The tail is forked: nothing in the middle of its end.
				var v := k / maxf(0.5, wide * 1.5)
				if t > 0.93 and absf(v) < (t - 0.93) * 8.0 and of.row["id"] != "sunday":
					continue
				var spot := at + across * v * wide + shift
				_span(roundi(spot.y), roundi(spot.x), roundi(spot.x) + 1)


	## Where `t` along it is as it swims: the further back, the more it goes from side to side.
	func _swum(t: float) -> Vector2:
		var at := _spine(t)
		var side := (_spine(minf(1.0, t + 0.05)) - _spine(maxf(0.0, t - 0.05))).orthogonal().normalized()
		return at + side * sin(GameClock.seconds() * (11.0 if of.doing == PLAYS and of.line.doing == Angling.RUNS else 5.0) - t * 5.0) * t * 5.0 * of._size(at)


	## Its two side fins, held out and swept back; `out` more for their line.
	func _lay_fins(thick: float, out: float) -> void:
		var disc: bool = of.row["id"] == "sunday"
		var root := 0.74 if disc else 0.25
		var at := _spine(root)
		var back := (_spine(root + 0.1) - at).normalized()
		var side := back.orthogonal()
		var size := of._size(at)
		var wave := 0.0 if of.still else sin(GameClock.seconds() * 3.2) * 0.12
		for d: float in [-1.0, 1.0]:
			for i in 13:
				var k := i / 12.0
				var reach := thick * ((0.45 + k * 0.62) if disc else (0.3 + k * 0.72))
				var spot := at + (side * d * reach * Vector2(1, FLAT) + back * k * thick * (0.16 if disc else 0.62 + wave * d)) * size
				var half := sin((0.25 + k * 0.7) * PI) * thick * (0.11 if disc else 0.2) * size + out
				_span(roundi(spot.y), roundi(spot.x - half), roundi(spot.x + half))
				_span(roundi(spot.y) + 1, roundi(spot.x - half), roundi(spot.x + half))


	## What tells it from any other: white that never turned, bars, blotches, lights, a mitten.
	func _marks(color: Color, thick: float, up: float) -> void:
		var id: String = of.row["id"]
		var size := of._size(of.body[0])
		for mark: Array in {
			"button": [[0.07, 0.0, 0.3, 0.05], [0.36, 0.4, 0.3, 0.07], [0.56, -0.3, 0.34, 0.06]],
			"lodger": [[0.28, 0.3, 0.3, 0.02], [0.38, -0.35, 0.3, 0.02], [0.48, 0.35, 0.3, 0.02], [0.58, -0.3, 0.3, 0.02], [0.68, 0.2, 0.3, 0.02]],
			"passenger": [[0.3, 0.4, 0.28, 0.04], [0.42, -0.35, 0.3, 0.05], [0.55, 0.3, 0.3, 0.04], [0.68, -0.2, 0.3, 0.03]],
			"mitten": [[0.34, 0.2, 0.1, 0.01], [0.42, -0.2, 0.1, 0.01], [0.5, 0.2, 0.1, 0.01], [0.58, -0.15, 0.1, 0.01], [0.27, -0.25, 0.1, 0.01]],
			"cobbler": [[0.3, 0.45, 0.28, 0.05], [0.4, -0.4, 0.3, 0.06], [0.54, 0.3, 0.3, 0.05], [0.66, -0.25, 0.3, 0.04]],
			"needle": [[0.3, 0.0, 0.12, 0.14]],
			"sunday": [[0.3, 0.3, 0.16, 0.05], [0.5, -0.3, 0.2, 0.06]],
		}.get(id, []):
			_rows = {}
			for i in range(-4, 5):
				var t: float = mark[0] + mark[3] * i / 4.0
				var across := (_spine(t + 0.03) - _spine(t - 0.03)).orthogonal().normalized() * Vector2(1, FLAT)
				var at: Vector2 = _swum(t) + across * mark[1] * thick * 0.5 * _round(t) * size
				var half: float = mark[2] * thick * 0.5 * size * sqrt(1.0 - pow(i / 4.6, 2.0))
				for k in range(-ceili(half * 1.5), ceili(half * 1.5) + 1):
					var spot: Vector2 = at + across * (k / maxf(0.5, half * 1.5)) * half
					_span(roundi(spot.y), roundi(spot.x), roundi(spot.x) + 1)
			_fill(Color(color, 0.9 * up))
		if id == "mitten":
			var at := _spine(0.33)
			var side := (_spine(0.4) - at).normalized().orthogonal()
			var spot := at + side * thick * 0.95 * size * Vector2(1, FLAT)
			for box: Array in [[3.4, "1c1228"], [2.4, "d6503f"]]:
				draw_rect(Rect2((spot - Vector2.ONE * box[0] * size).round(), (Vector2.ONE * box[0] * 2.0 * size).round()), Color(Color(box[1]), maxf(0.6, of.up) * of.seen))
		if id == "pilot":
			for i in 9:
				var lit := 1.0 if of.still or sin(GameClock.seconds() * 6.0 - i * 0.9) > -0.3 else 0.4
				var at := _swum(0.1 + i * 0.085)
				draw_rect(Rect2((at - Vector2(2, 2)).round(), Vector2(4, 4)), Color(color, 0.25 * lit * of.seen))
				_dot(at - Vector2(1, 1), Color(color, lit * of.seen), 2.0, 2.0)


	## What the longest have before them: a sword, or two whiskers.
	func _lay_nose(long: float, color: Color) -> void:
		var nose := _spine(0.0)
		var ahead := (nose - _spine(0.08)).normalized()
		var size := of._size(nose)
		if of.row["id"] == "needle":
			for i in int(long * 0.34 * size):
				_dot(nose + ahead * i, color, 2.0 if i < 20 else 1.0, 1.0)
			return
		for d: float in [-1.0, 1.0]:
			for i in 26:
				var k := i / 25.0
				_dot(nose + (ahead * k * 9.0 + ahead.orthogonal() * d * (k * 24.0) - ahead * k * k * 22.0) * size, color)


	const SHAPE: Array[Vector2] = [Vector2(0, 0.24), Vector2(0.05, 0.56), Vector2(0.14, 0.84), Vector2(0.28, 1.0), Vector2(0.46, 0.9), Vector2(0.66, 0.56), Vector2(0.82, 0.22), Vector2(0.87, 0.2), Vector2(0.94, 0.62), Vector2(1, 0.9)]

	## How wide it is at `t`, of its thickest.
	func _round(t: float) -> float:
		if of.row["id"] == "sunday":
			return sqrt(maxf(0.04, 1.0 - pow(t * 2.0 - 1.0, 2.0)))
		for i in range(1, SHAPE.size()):
			if t <= SHAPE[i].x:
				return lerpf(SHAPE[i - 1].y, SHAPE[i].y, (t - SHAPE[i - 1].x) / (SHAPE[i].x - SHAPE[i - 1].x))
		return SHAPE[-1].y


	func _spine(t: float) -> Vector2:
		var f := clampf(t, 0.0, 1.0) * (SPINE - 1)
		var i := mini(int(f), SPINE - 2)
		return of.body[i].lerp(of.body[i + 1], f - i)


	func _span(y: int, from: int, to: int) -> void:
		var spans: Array = _rows.get_or_add(y, [])
		for span: Array in spans:
			if from <= span[1] + 1 and to >= span[0] - 1:
				span[0] = mini(span[0], from)
				span[1] = maxi(span[1], to)
				return
		spans.append([from, to])


	func _fill(color: Color) -> void:
		for y: int in _rows:
			var last := -999
			var spans: Array = _rows[y]
			spans.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
			for span: Array in spans:
				var from := maxi(span[0], last)
				if span[1] > from:
					draw_rect(Rect2(from, y, span[1] - from, 1), color)
				last = maxi(last, span[1])


	func _leaps() -> void:
		var far := 1.0 - of.line.left / 0.9
		var at: Vector2 = of.fish_at() + Vector2(of.line.way * (far - 0.5) * 40.0, -sin(clampf(far, 0.0, 1.0) * PI) * 46.0)
		var frame := 0 if far < 0.36 else 1 if far < 0.66 else 2
		var picture := WorldArt.texture(ART, "leap_" + of.row["id"], frame)
		var foot := WorldArt.foot(ART, "leap_" + of.row["id"])
		# Its nose is drawn to the left: turned over when it goes the other way.
		var flip: bool = of.line.way > 0
		draw_set_transform(at.round(), 0.0, Vector2(-1 if flip else 1, 1))
		draw_texture(picture, -foot)
		draw_set_transform(Vector2.ZERO)


	func _rings() -> void:
		for ring in of.rings:
			var age: float = ring["age"] / 1.1
			_ring(ring["at"], ring["wide"] * (0.4 + age * 1.6), Color(FOAM, 0.75 * (1.0 - age)))


	func _ring(at: Vector2, wide: float, color: Color) -> void:
		var n := maxi(10, int(wide * 3.0))
		var was := Vector2(-999, -999)
		for i in n:
			var spot := (at + Vector2(cos(TAU * i / n) * wide, sin(TAU * i / n) * wide * 0.4)).round()
			if spot != was:
				_dot(spot, color, 2.0)
			was = spot


	## What it leaves behind it as it runs, and the bubbles of its breath when it doesn't.
	func _wake() -> void:
		var now := GameClock.seconds()
		var nose: Vector2 = of.body[0]
		if of.line.doing == Angling.RUNS:
			var thick: float = LOOKS[of.row["id"]][1]
			for side: float in [-1.0, 1.0]:
				for i in 24:
					var t := i / 24.0
					var across := (_spine(minf(1.0, t + 0.06)) - _spine(maxf(0.0, t - 0.06))).orthogonal().normalized() * Vector2(1, FLAT)
					if (i + int(now * 16.0)) % 5 != 0:
						_dot(_spine(t) + across * side * (4.0 + thick * 0.4 + t * 15.0), Color(FOAM, 0.9 - t * 0.7), 2.0)
		elif of.line.doing == Angling.RESTS:
			for i in 4:
				var t := fposmod(now * 0.9 + i * 0.27, 1.0)
				_ring(nose + Vector2((i - 1.5) * 5.0, -3.0 - i % 2 * 3), 1.0 + t * 1.6, Color(FOAM, 0.7 * (1.0 - t)))
			if of.line.told > 0.0:
				_ring(nose, 4.0 + of.line.told * 40.0, Color(FOAM, 0.9))


	# --- The rod, and what hangs from it ----------------------------------------

	func _rod() -> void:
		var pulled: float = of.line.strain if of.doing == PLAYS else 0.0
		var foot := FOOT + Vector2(of.lean * 10.0, 0)
		var rest := TIP + Vector2(of.lean * 92.0, absf(of.lean) * 16.0)
		var to := _hook(rest)
		if of.doing == WAITS and of.since < CAST_S:
			# Back, and over.
			var swing: float = of.since / CAST_S
			rest += Vector2(70.0, 26.0) * sin(minf(1.0, swing * 1.7) * PI) * (1.0 if swing < 0.6 else 0.4)
		var tip := rest
		if of.doing == PLAYS:
			tip += (to - rest).normalized() * pow(pulled, 1.3) * 78.0
			if pulled > Angling.PALE and not of.still:
				tip += Vector2(sin(GameClock.seconds() * 60.0), cos(GameClock.seconds() * 47.0)) * 1.2
		var knee := foot.lerp(rest, 0.62)
		if of.doing != BROKEN:
			_string(tip, to, pulled)
		elif of.since < 0.5:
			_string(tip, tip + Vector2(-20, 70.0 * (1.0 - of.since * 2.0)), 0.0)
		var hand := _along(foot, knee, tip, HAND)
		var reel := _along(foot, knee, tip, REEL) + Vector2(7, 2)
		for tone in 2:
			for i in 120:
				var t := i / 119.0
				var at := _along(foot, knee, tip, t)
				var thick := lerpf(5.4, 1.0, pow(t, 0.8))
				if tone == 0:
					draw_rect(Rect2((at - Vector2.ONE * (thick / 2.0 + 1.0)).round(), Vector2.ONE * roundf(thick + 2.0)), LINE)
				else:
					var wood: Color = CANE[2] if i % 17 < 2 else CANE[1]
					draw_rect(Rect2((at - Vector2.ONE * thick / 2.0).round(), Vector2.ONE * roundf(maxf(1.0, thick))), wood)
					if thick > 2.0:
						_dot(at - Vector2(thick / 2.0, thick / 2.0), CANE[0])
		_put("crank", posmod(int(of.spun * 2.0), 6), reel)
		_put("reel", 0, reel)
		_put("hold", 0, hand)
		if of.doing == CHOOSES and not of.things.is_empty():
			_bait(to)
		elif of.doing == WAITS:
			_float(to)


	static func _along(a: Vector2, b: Vector2, c: Vector2, t: float) -> Vector2:
		return a.lerp(b, t).lerp(b.lerp(c, t), t)


	## Where the line ends: on the hook by the rod's own tip, on the float, or in its mouth.
	func _hook(tip: Vector2) -> Vector2:
		match of.doing:
			CHOOSES:
				return tip + Vector2(-26 + (0.0 if of.still else sin(GameClock.seconds() * 1.8) * 3.0), 70)
			WAITS:
				return tip.lerp(of.float_at(), smoothstep(0.35, 1.0, of.since / CAST_S)) if of.since < CAST_S else of.float_at()
			PLAYS:
				if of.line.doing == Angling.LEAPS:
					var far := 1.0 - of.line.left / 0.9
					return of.fish_at() + Vector2(of.line.way * (far - 0.5) * 40.0, -sin(clampf(far, 0.0, 1.0) * PI) * 46.0)
				return of.body[0] - Vector2(0, 3)
		return tip + Vector2(0, 40)


	## Gold while it has room, white when it has none left: it sags, then it is a rule.
	func _string(from: Vector2, to: Vector2, pulled: float) -> void:
		var color := SLACK.lerp(Color.WHITE, clampf(pulled / Angling.PALE, 0.0, 1.0))
		var sag := (1.0 - clampf(pulled * 2.2, 0.0, 1.0)) * (14.0 if of.doing != CHOOSES else 0.0)
		var n := int(maxf(absf(to.x - from.x), absf(to.y - from.y))) + 1
		var pale := pulled > Angling.PALE
		for i in n:
			var t := i / float(n)
			var at := from.lerp(to, t) + Vector2(0, sin(t * PI) * sag)
			if pale and not of.still:
				at.x += sin(GameClock.seconds() * 70.0 + t * 9.0) * 0.8 * sin(t * PI)
			_dot(at, Color(color, 0.7 + 0.3 * pulled))
			if pale and i % 2 == 0:
				_dot(at + Vector2(1, 0), Color(1, 1, 1, 0.8))


	func _float(at: Vector2) -> void:
		if of.since < CAST_S:
			_dot(at - Vector2(2, 2), Color("d8443c"), 4, 4)
			return
		var now := GameClock.seconds()
		var sunk := 0.0 if of.still else roundf(sin(now * 2.6) * 0.8)
		var asks: float = of.since - COMES_S - ASKS_S * (of.asked - 1)
		if of.asked > 0 and Angling.likes(of.row, of.things[of.under]) and asks < 0.28:
			sunk += 3.0
		var bitten: bool = of.since >= of.bites_at and Angling.likes(of.row, of.things[of.under])
		if bitten:
			sunk = 9.0
			_ring(at, 6.0 + fposmod(of.since - of.bites_at, 0.4) * 22.0, Color("ffe07a"))
			_ring(at, 4.0, Color("fff6c8"))
		var top := at + Vector2(0, sunk - 13.0)
		for part: Array in [[Rect2(-1, 0, 3, 3), "1c1228"], [Rect2(0, 0, 1, 3), "f4dc9a"], [Rect2(-3, 3, 7, 5), "1c1228"], [Rect2(-2, 3, 5, 4), "ffe07a" if bitten else "d8443c"], [Rect2(-2, 3, 2, 2), "fffbd8" if bitten else "ff9a78"],
				[Rect2(-3, 7, 7, 5), "1c1228"], [Rect2(-2, 7, 5, 4), "f4efe6"], [Rect2(1, 7, 2, 4), "c8bcc4"]]:
			var box: Rect2 = part[0]
			var low := minf(box.end.y + top.y, at.y) - box.position.y - top.y
			if low > 0.0:
				draw_rect(Rect2((top + box.position).round(), Vector2(box.size.x, roundf(low))), Color(part[1]))
		_dot(at + Vector2(-4, 0), Color(FOAM, 0.8), 9)


	func _bait(at: Vector2) -> void:
		var icon := ItemIcons.texture(of.things[of.under])
		draw_texture(icon, (at - Vector2(icon.get_width() / 2.0, 2)).round())
		for spot: Vector2 in [Vector2(0, -6), Vector2(0, -5), Vector2(0, -4), Vector2(0, -3)]:
			_dot(at + spot, Color("d8d8e4"))


	## What the bag has for it, in Pike's old box.
	func _box() -> void:
		_put("box", 0, BOX)
		if of.first > 0:
			GestureScreen.more_on(self, BOX + Vector2(-106, -6), -1)
		if of.first + PLACES < of.things.size():
			GestureScreen.more_on(self, BOX + Vector2(106, -6), 1)
		for nth in mini(PLACES, of.things.size()):
			var corner := BOX + Vector2(-106 + 5 + nth * PLACE, -17 + 5)
			var icon := ItemIcons.texture(of.things[of.first + nth])
			if of.first + nth == of.under:
				draw_rect(Rect2(corner, Vector2(21, 21)), Color("b8742f"))
				draw_rect(Rect2(corner, Vector2(21, 21)).grow(-1), Color("5a3a34"))
			draw_texture(icon, (corner + (Vector2(21, 21) - icon.get_size()) / 2.0).round())


	# --- Held up ----------------------------------------------------------------

	func _held() -> void:
		var up := smoothstep(0.0, 0.5, of.since) if of.doing == HOLDS else 1.0 - smoothstep(0.1, 0.9, of.since)
		draw_rect(Rect2(Vector2.ZERO, SIZE), Color(LINE, 0.5 * up))
		var id: String = of.row["id"]
		var look := id
		var his: bool = of.lesson == "fishing_3"
		if id == "mitten" and Tales.told("fishing_2", GameState):
			look = "mitten_pair"
		elif id == "passenger" and (Tales.told("fishing_3", GameState) or his and (of.since > UNHOOKS_S or of.doing == LETS_GO)):
			look = "passenger_free"
		var picture := WorldArt.texture(ART, "held_" + look)
		var at := Vector2(214, 124 + (1.0 - up) * 150.0) + Vector2(0, 0.0 if of.still else roundf(sin(GameClock.seconds() * 2.0) * 1.2))
		var wide := picture.get_width()
		# Under its belly, where neither its eye nor what it wears is.
		var hands: Array = {"passenger": [-0.1, 0.2, 6.0], "needle": [-0.03, 0.24, -2.0], "sunday": [-0.19, 0.17, 54.0], "cobbler": [-0.19, 0.17, 28.0], "pilot": [-0.19, 0.17, 24.0],
				"button": [-0.19, 0.17, 20.0], "mitten": [-0.36, 0.17, 9.0], "lodger": [-0.18, 0.2, 12.0]}[id]
		_put("held_" + look, 0, at)
		_put("cradle_l", 0, Vector2(at.x + wide * hands[0], at.y + hands[2] + 6))
		_put("cradle_r", 0, Vector2(at.x + wide * hands[1], at.y + hands[2] + 4))
		if his and of.doing == HOLDS and of.since > 1.2 and of.since < UNHOOKS_S + 1.2:
			# In from the side, one moment, and out with it.
			var far := 1.0 - smoothstep(1.2, UNHOOKS_S - 0.5, of.since) if of.since < UNHOOKS_S else smoothstep(UNHOOKS_S + 0.2, UNHOOKS_S + 1.2, of.since)
			var bite := at + Vector2(-wide / 2.0 + 30.0, 8.0) + Vector2(150.0, 150.0) * far
			_put("pliers", 0, bite)
			if of.since > UNHOOKS_S:
				_put("hook", 0, bite + Vector2(-4, 5))
		_put("slate_" + id, 0, Vector2(74, 204 + (1.0 - up) * 80.0))
		for drop in of.drops:
			_dot(drop["at"], FOAM)
		_rings()

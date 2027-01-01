class_name MastScene
extends Node2D
## areas: travel story
## Hob at his mother's door with twelve feet of mast, and the way down to the jetty
## with it (MastWalk): who is out this morning, what the mast does when he turns to
## answer them, and the mast stepped in the boat at the end. Left half-way (another
## map, a night), it begins again at the door.

const NAME := "mast_scene"
const SHOULDER := 12.0
const WORD := 30.0
## At the door it is beside any of his twelve feet of mast.
const DOOR := 52.0
## He finds its balance before he sets off: time to see who is waiting to say it.
const HOISTS_S := 1.0
const INK := Color("2e2036")
const WOOD: Array[Color] = [Color("e9bd80"), Color("a26a4a"), Color("7b4a42")]
const SAIL: Array[Color] = [Color("fffbec"), Color("e8d5bb"), Color("c8b2b0")]
const PATCH := {"blue": Color("558dcc"), "yellow": Color("e0a032"), "check": Color("d63a48")}

var world: World
var walk := MastWalk.new()
## "asks" at the door, "goes", "stands" the mast up, "done".
var step := "asks"
var bearer: BoatFolk
## How far up the mast stands, 0 on his shoulder and 1 on its foot, and where it stands.
var _up := 0.0
## What he says of his morning.
var told_lines: Array = []
var _foot := Vector2.ZERO
var _folk: Array[BoatFolk] = []
var _ducks := 0.0
var _hoists := HOISTS_S
var _behind := Node2D.new()
var _before := Node2D.new()
var _fish: Array[Dictionary] = []


static func on(view: MapView) -> MastScene:
	if view == null or not is_instance_valid(view.actors):
		return null
	var found := view.actors.get_node_or_null(NAME) as MastScene
	return found if found != null and not found.is_queued_for_deletion() else null


static func words() -> Dictionary:
	return Tales.by_id(TaleBoat.ID)["words"]


## Hob, where he is home; else the one who says he has moved bigger things.
static func rook_carries() -> bool:
	return not MainQuest.holds({"kind": "choice", "questId": "fenwick_locket", "option": "spare"}, GameState.progression, GameState.settlement)


func _ready() -> void:
	name = NAME
	y_sort_enabled = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_to_group("decor")
	bearer = BoatFolk.stands(self, "smuggler" if rook_carries() else "hob", walk.at(), "down")
	_behind.show_behind_parent = true
	for half: Node2D in [_behind, _before]:
		bearer.add_child(half)
		half.draw.connect(_draw_mast.bind(half, half == _before))
	for who: Dictionary in _greets():
		walk.stands(Vector2(who["at"][0], who["at"][1]), who.get("loud", false))
		_folk.append(BoatFolk.stands(self, who["sprite"], walk.folk[-1]["at"], "down"))
	bearer.marked(true)
	keep()


## Who is out, but for whoever has the mast, and what is said where that is Rook.
static func _greets() -> Array:
	if not rook_carries():
		return words()["greets"]
	return (words()["greets"] as Array).filter(func(who: Dictionary) -> bool: return who["who"] != "saltmere_rook") \
			.map(func(who: Dictionary) -> Dictionary: return who.merged(who.get("rook", {}), true))


## Whoever is here is not also in the street.
func keep() -> void:
	var here := _greets().map(func(who: Dictionary) -> String: return who["who"]) + ["saltmere_rook" if rook_carries() else "saltmere_hob"]
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		if villager.data["id"] in here and not villager.away:
			villager.set_away(true)


func clear() -> void:
	name = "gone"
	queue_free()
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		if villager.away and not Folk.gone_in(villager.data, world.map.id):
			villager.set_away(false)


func unseen() -> bool:
	return not ([bearer] + _folk).any(func(one: BoatFolk) -> bool: return world.camera_rig.in_view(one.position, 24.0))


# --- E ------------------------------------------------------------------------------

## Who the hero would have a word with: the nearest who can still be asked, or the
## bearer at his door.
func _by() -> int:
	var best := -1
	for i in _folk.size():
		if not walk.folk[i]["done"] and not walk.folk[i]["hushed"] and not walk.folk[i]["loud"] and _near(_folk[i]) \
				and (best < 0 or world.player.position.distance_to(_folk[i].position) < world.player.position.distance_to(_folk[best].position)):
			best = i
	return best


func _near(one: BoatFolk) -> bool:
	return world.player.position.distance_to(one.position - Vector2(0, FigureArt.GROUND)) < (DOOR if one == bearer else WORD)


func prompt() -> Variant:
	if step == "asks" and _near(bearer):
		return bearer.drawn()
	return _folk[_by()].drawn() if step == "goes" and _by() >= 0 else null


func use() -> bool:
	if step == "asks" and _near(bearer):
		world.player.face(bearer.position - world.player.position)
		_talk(words()["rook" if rook_carries() else "hob"], func() -> void:
			step = "goes"
			bearer.marked(false)
			for i in _folk.size():
				_folk[i].marked(not walk.folk[i]["loud"]))
		return true
	var who := _by()
	if step != "goes" or who < 0:
		return false
	hush(who)
	return true


func hush(who: int) -> void:
	if not walk.hush(who):
		return
	_folk[who].marked(false)
	_folk[who].face(Gait.dir_of(world.player.position - _folk[who].position))
	_folk[who].say(world, _greets()[who]["hushed"])
	Sound.play("ui_tick")


func _talk(lines: Array, heard: Callable) -> void:
	var box := DialogueBox.new()
	box.npc = Npcs.by_id("saltmere_rook" if rook_carries() else "saltmere_hob", []).merged({"id": "tale", "lines": lines}, true)
	GameState.dialogue_closed.connect(func(_who: String) -> void:
		if is_instance_valid(self) and is_inside_tree():
			heard.call(), CONNECT_ONE_SHOT)
	world.add_child(box)


## Where the Next line points while he walks: the next one to have a word with.
func lead() -> Dictionary:
	if step != "goes":
		return {}
	var title: String = Tales.by_id(TaleBoat.ID)["title"]
	for i in _folk.size():
		if not walk.folk[i]["done"] and not walk.folk[i]["hushed"] and not walk.folk[i]["loud"]:
			return Bearing.at_place(title, Text.t("Run ahead and hush them, or duck: %s") % Controls.key_label(Controls.key_for("dodge", GameState.settings.bindings)),
					"saltmere", Packs.cell_of(_folk[i].position))
	return Bearing.at_place(title, Text.t("See the mast to the jetty"), "saltmere", Packs.cell_of(bearer.position))


# --- The walk -------------------------------------------------------------------------

func _process(delta: float) -> void:
	if world == null or Screen.holds() > 0:
		return
	_throw(delta)
	if step == "goes":
		advance(delta)
	_behind.queue_redraw()
	_before.queue_redraw()


func advance(delta: float) -> void:
	_hoists -= delta
	if _hoists > 0.0:
		return
	# A roll counts a moment longer than it lasts: it is the thought.
	_ducks = 0.3 if world.player.dodging else maxf(0.0, _ducks - delta)
	var was := walk.step
	for what in walk.tick(delta, world.player.position, _ducks > 0.0):
		_comes(what.get_slice(":", 0), int(what.get_slice(":", 1)) if ":" in what else -1)
	if walk.step == "walks":
		bearer.walk_to(walk.at(), delta)
	elif was == "walks":
		bearer.face(Gait.dir_of(walk.heading()))


func _comes(what: String, who: int) -> void:
	match what:
		"calls":
			_folk[who].marked(false)
			_folk[who].face(Gait.dir_of(bearer.position - _folk[who].position))
			_folk[who].say(world, _greets()[who]["call"])
			_folk[who].hop(4.0)
		"answers":
			bearer.face(Gait.dir_of(_folk[who].position - bearer.position))
			# Under him: over him it lay on the words of whoever he has just felled.
			world.fx.say(_greets()[who]["answer"], bearer.position + Vector2(0, 6))
		"hushed":
			_folk[who].face(Gait.dir_of(bearer.position - _folk[who].position))
		"knocks":
			Sound.play("cheese_thud", true, 1.2, -3.0)
			_folk[who].hop(10.0)
			_folk[who].felled()
			_folk[who].say(world, _greets()[who]["hit"])
			world.fx.dust(_folk[who].position)
			if _greets()[who]["who"] == "saltmere_marta":
				for i in 7:
					_fish.append({"at": _folk[who].position, "high": 18.0, "way": Vector2(i * 14 - 42, 8 - i * 5 % 17), "up": 90.0 + i * 31 % 50, "turn": i})
		"bonk":
			Sound.play("cheese_thud", true, 0.9)
			world.camera_rig.shake(2.0, 0.2)
			world.player.move_and_collide((world.player.position - bearer.position).normalized() * 14.0)
			world.fx.say(Text.t("Bonk."), world.player.position + Vector2(0, -42))
		"over":
			Sound.play("whiff", true, 0.8)
			world.fx.say(Text.t("Whoosh."), world.player.position + Vector2(0, -42))
		"there":
			_step_mast()


## Marta's fish, for a moment as they were.
func _throw(delta: float) -> void:
	for fish in _fish:
		if fish["high"] > 0.0:
			fish["at"] += (fish["way"] as Vector2) * delta
			fish["up"] -= 260.0 * delta
			fish["high"] = maxf(0.0, float(fish["high"]) + float(fish["up"]) * delta)
	if not _fish.is_empty():
		queue_redraw()


func _draw() -> void:
	for fish in _fish:
		var at := ((fish["at"] as Vector2) - Vector2(0, fish["high"])).round()
		var way := 1.0 if int(fish["turn"]) % 2 == 0 else -1.0
		draw_rect(Rect2(at + Vector2(-5, -3), Vector2(10, 5)), INK)
		draw_rect(Rect2(at + Vector2(-4, -2), Vector2(8, 3)), Color("8fa9c4"))
		draw_rect(Rect2(at + Vector2(-3, -2), Vector2(5, 1)), Color("dfeaf0"))
		draw_rect(Rect2(at + Vector2(5 * way - (1 if way < 0 else 0), -4), Vector2(2, 7)), INK)


## Up on its end, out over her, and down into its place: the whole jetty feels it.
func _step_mast() -> void:
	step = "stands"
	bearer.face("right")
	_foot = Vector2.ZERO
	var boat := Boat.here.position - bearer.position + Vector2(7, -4) if is_instance_valid(Boat.here) else Vector2(48, 8)
	var still: bool = GameState.settings.reduce_motion
	var tween := create_tween()
	tween.tween_property(self, "_up", 1.0, 0.01 if still else 0.9).set_trans(Tween.TRANS_SINE)
	tween.tween_property(self, "_foot", boat - Vector2(0, 10), 0.01 if still else 0.7).set_trans(Tween.TRANS_SINE)
	tween.tween_property(self, "_foot", boat, 0.12).set_ease(Tween.EASE_IN)
	tween.tween_callback(func() -> void:
		step = "done"
		Sound.play("cheese_thud", false, 0.6)
		world.camera_rig.shake(2.0, 0.25)
		for one in _folk:
			one.hop(3.0)
		var how := "none" if walk.greeted <= 1 else "all" if walk.greeted >= _folk.size() else "some" if walk.bonks > 0 else "quiet"
		var told: Array = words()[how].duplicate()
		if rook_carries():
			told[0] = words()["rook_told"][how]
		if "%d" in told[0]:
			told[0] = told[0] % walk.greeted
		Tales.keep(TaleBoat.ID, "mornings", walk.greeted, GameState)
		Tales.go_on(TaleBoat.ID, GameState)
		if is_instance_valid(Boat.here):
			Boat.here.dress()
		GameState.save_now()
		_behind.queue_redraw()
		_before.queue_redraw()
		told_lines = told)
	# She is looked at before anybody speaks.
	tween.tween_interval(1.3)
	tween.tween_callback(func() -> void: _talk(told_lines, func() -> void: pass))


## The mast on his shoulder, the sail rolled on it: `front` the half of it nearer to us,
## drawn over him, the other behind him.
func _draw_mast(on: Node2D, front: bool) -> void:
	if step == "done":
		return
	var flat := Vector2(cos(walk.angle), sin(walk.angle) * MastWalk.DEEP) * MastWalk.HALF
	var tip := flat.lerp(Vector2(0, -MastWalk.HALF), _up)
	var middle := Vector2(0, -SHOULDER).lerp(_foot - Vector2(0, MastWalk.HALF), _up) if step == "stands" else Vector2(0, -SHOULDER)
	var long := int(maxf(absf(tip.x), absf(tip.y)))
	var patch: Color = PATCH[TaleBoat.patch(GameState)]
	for layer in 2:
		for k in range(-long, long + 1):
			var by := k / float(long)
			if (tip.y * by > 0.0 or is_zero_approx(tip.y) or _up > 0.0) != front:
				continue
			var at := (middle + tip * by).round()
			var rolled := absf(by - 0.14) < 0.52
			var half := 2 if rolled else 1
			if layer == 0:
				on.draw_rect(Rect2(at - Vector2.ONE * (half + 1), Vector2.ONE * (half * 2 + 3)), INK)
				continue
			var inks := SAIL if rolled else WOOD
			var tied := rolled and posmod(k, 11) == 0
			on.draw_rect(Rect2(at - Vector2.ONE * half, Vector2.ONE * (half * 2 + 1)), inks[1] if not tied else WOOD[1])
			if rolled and absf(by - 0.28) < 0.09:
				on.draw_rect(Rect2(at - Vector2.ONE * half, Vector2.ONE * (half * 2 + 1)), patch)
			elif not tied:
				on.draw_rect(Rect2(at + Vector2(-half, -half), Vector2(half * 2 + 1, 1) if absf(tip.x) >= absf(tip.y) else Vector2(1, half * 2 + 1)), inks[0])
				on.draw_rect(Rect2(at + (Vector2(-half, half) if absf(tip.x) >= absf(tip.y) else Vector2(half, -half)), Vector2(half * 2 + 1, 1) if absf(tip.x) >= absf(tip.y) else Vector2(1, half * 2 + 1)), inks[2])

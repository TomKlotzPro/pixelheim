extends HandJob
## areas: town quest rooms
## A hand lent at the inn, in the room itself (Serving's rules): every chair is taken, somebody
## asks on a slip of paper, and the hero goes from the counter to them with a tray of two. It
## sways the way their walk does and a roll empties it. Who waits sighs, drums on the table,
## then turns their chair. Once all have eaten, one tray for everybody, left as one walks by.

const ART := "hands_inn"
const PEG := Vector2i(15, 1)
## The chairs: where one sits (Crowd's own numbers) and looks, where a plate goes and the line it
## is sorted `on` (the table's), on which side the slip is held, and the way round to it for the
## harness. The fire's first (Serving.FUSSY).
const SEATS: Array[Dictionary] = [
	{"seat": [360, 80], "cell": [22, 4], "face": "left", "plate": Vector2(350, 73), "on": 82.0, "slip": "down", "by": [Vector2(338, 72)]},
	{"seat": [222, 114], "cell": [13, 7], "face": "down", "plate": Vector2(211, 127), "on": 149.0, "slip": "down", "by": [Vector2(212, 90)]},
	{"seat": [323, 130], "cell": [20, 8], "face": "left", "plate": Vector2(307, 134), "on": 152.0, "slip": "down", "by": [Vector2(330, 102)]},
	{"seat": [254, 149], "cell": [15, 9], "face": "up", "plate": Vector2(268, 136), "on": 149.0, "slip": "left", "by": [Vector2(283, 92), Vector2(283, 150), Vector2(275, 152)]},
	{"seat": [93, 114], "cell": [5, 7], "face": "right", "plate": Vector2(110, 114), "on": 132.0, "slip": "down", "by": [Vector2(104, 92)]},
	{"seat": [250, 114], "cell": [15, 7], "face": "down", "plate": Vector2(241, 127), "on": 149.0, "slip": "down", "by": [Vector2(260, 90)]},
	{"seat": [278, 48], "cell": [17, 2], "face": "down", "plate": Vector2(278, 43), "on": 50.0, "slip": "down", "by": [Vector2(278, 66)]},
	{"seat": [228, 149], "cell": [14, 9], "face": "up", "plate": Vector2(214, 138), "on": 149.0, "slip": "right", "by": [Vector2(184, 92), Vector2(184, 152), Vector2(204, 152)]}]
## Nobody of the village sits with their back to the room but in the crowd's own drawings.
const REGULARS: Array[String] = ["crowd_grocer", "crowd_fisher", "crowd_draper", "crowd_grey", "crowd_carrier", "crowd_shawl", "crowd_baker", "crowd_reader"]
const DOZER := "crowd_elder"
const TOMAS := "settler_tomas"
## How much lower than the crowd's figures those drawn for a banquet sit.
const LOWER := -3
## On the counters' edge (both sorted on one line), and how near one stands to each.
const STOCK := {"mug": Vector2(112, 54), "bowl": Vector2(150, 54), "cheese": Vector2(168, 54), "pie": Vector2(187, 54)}
const COUNTERS := 65.5
const WIDE := 416.0
const AT_COUNTER := 21.0
const AT_TABLE := 40.0
## How the tray takes a change of way, how soon it is still again, and what it forgives: stopping
## and starting, not zigzags. A roll empties it.
const TURN := 0.29
const STILL := 1.7
const SWAY := 1.0
const HEAD := Vector2(0, -23)
## How often each mood shows, and what becomes of their paper.
const MOOD_S := [99.0, 4.2, 1.5, 6.0]
const PAPER: Array[Color] = [Color("ece2d4"), Color("e6d3b8"), Color("d9b898"), Color("c49a90")]
const SCALE := [1.0, 1.125, 1.25, 1.333, 1.5, 1.667, 1.875, 2.0]

var serving: Serving
## Who sits on each chair, their slip while they have one, and when they last let it be seen.
var guests: Array[Npc] = []
var slips := {}
var shown := {}
var tray: Node2D
var sway := 0.0
## The round at the end: null before it, then the chairs still to be given a mug.
var toast: Variant = null
var loaded := false
var seated := false
var _was := Vector2.ZERO
var _quiet := 0.0
var _spoke := 0
var _thanked: Array[Npc] = []


static func spot(map_id: String) -> Vector2i:
	return PEG if map_id == "town_inn" else NOWHERE


static func lies() -> Array:
	return [ART, "apron"]


func centre() -> Vector2:
	return hero() if not over else super()


func _begin() -> void:
	serving = Serving.of_day(Gathering.day_of(GameState.world.steps), GameState.settlement.town_tier, SEATS.size())
	_hands(true)
	tree_exiting.connect(_hands.bind(false))
	Sound.play("equip")
	# A moment of dark, and the room is full.
	var dark := CanvasLayer.new()
	dark.layer = 4
	var sheet := ColorRect.new()
	sheet.color = Color(UiStyle.NIGHT, 0.0)
	sheet.set_anchors_preset(Control.PRESET_FULL_RECT)
	sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dark.add_child(sheet)
	add_child(dark)
	var fall := create_tween()
	fall.tween_property(sheet, "color:a", 1.0, 0.25)
	fall.tween_callback(_fill_the_room)
	fall.tween_interval(0.1)
	fall.tween_property(sheet, "color:a", 0.0, 0.35)
	fall.tween_callback(dark.queue_free)


## The tray taken up, or put down with the work: nothing is struck, drunk or lit meanwhile.
func _hands(full: bool) -> void:
	var peg := world.view.actors.get_node_or_null(HandsThings.NAMED % "inn") as Node2D
	if peg != null:
		peg.visible = not full
	if full:
		tray = Node2D.new()
		tray.position = HEAD
		world.player.add_child(tray)
		tray.set_meta(&"holds_e", true)
		world.player.carrying = tray
		_lay_tray()
	elif is_instance_valid(tray):
		tray.queue_free()
		world.player.carrying = null


## Whoever sits there already stays; the village takes the other chairs, each day others first, and
## the regulars what is left.
func _fill_the_room() -> void:
	var day := Gathering.day_of(GameState.world.steps)
	var words: Dictionary = row["guests"]
	var here := folk().map(func(who: Npc) -> String: return who.data["id"])
	var village: Array = words.keys().filter(func(id: String) -> bool: return not id.begins_with("crowd_") and id != TOMAS and id not in here and _in_town(id))
	if not village.is_empty():
		village = village.slice(day % village.size()) + village.slice(0, day % village.size())
	# Who stood about for the evening, or would come in by now, sits like everybody else.
	for who: Npc in get_tree().get_nodes_in_group("npcs"):
		if who.data.get("guest", false):
			who.data = who.data.merged({"guest": false}, true)
			if not who.away:
				who.set_away(true)
				village.push_front(who.data["id"])
	var regulars := REGULARS.filter(func(look: String) -> bool: return not folk().any(func(who: Npc) -> bool: return who.data["sprite"] == look))
	for i in SEATS.size():
		var chair: Dictionary = SEATS[i]
		var who := _on(chair)
		if who == null:
			var id: String = DOZER if i == Serving.FUSSY else ""
			if i == Serving.FUSSY and _in_town(TOMAS):
				id = TOMAS
			elif id == "":
				id = village.pop_front() if chair["face"] != "up" and not village.is_empty() else regulars.pop_front()
			who = _sit(id, chair)
		guests.append(who)
	for dish: String in STOCK:
		_lay(dish, STOCK[dish], COUNTERS)
	seated = true


## Whether villager `id` lives in the village by now.
func _in_town(id: String) -> bool:
	var lives: Dictionary = Post.spot(id, GameState.progression, GameState.settlement)
	return Post.present(id, GameState.progression, GameState.settlement) and Catalog.place_name(lives["mapId"]) == Catalog.place_name(world.map.id)


## A dish on a table or a counter, sorted on that one's own line. The last round's mugs stay
## there after the work.
func _lay(dish: String, where: Vector2, on: float) -> Sprite2D:
	var plate := WorldArt.sprite(ART, dish)
	plate.position = Vector2(where.x, on)
	plate.offset.y += where.y - on
	plate.add_to_group("decor")
	world.actors.add_child(plate)
	Relief.dress(plate, false)
	if toast == null:
		tree_exiting.connect(plate.queue_free)
	return plate


func _on(chair: Dictionary) -> Npc:
	for who: Npc in folk():
		if who.seated() and absf(who.position.x - chair["seat"][0]) < 3.0 and absf(who.position.y - chair["seat"][1]) < 4.0:
			return who
	return null


func _sit(id: String, chair: Dictionary) -> Npc:
	var ours := id.begins_with("crowd_")
	return world.folk.stand_one({"id": "inn_" + id, "name": "", "sprite": id if ours else Npcs.by_id(id, [])["sprite"], "mapId": world.map.id, "x": chair["cell"][0], "y": chair["cell"][1],
		"seat": chair["seat"], "rise": 1 if ours else LOWER, "face": chair["face"], "pose": "sit" if ours else "feast", "wander": false, "line": row["guests"].get(id, "")})


# --- The work -------------------------------------------------------------------

func _tick(delta: float) -> void:
	# Out by the door with the apron on: it is given back, and nobody says a word.
	if world.map.id != Hands.job("inn")["mapId"] or guests.any(func(who: Variant) -> bool: return not is_instance_valid(who)):
		end(Afternoons.MISSED)
		return
	_carry(delta)
	if not seated:
		return
	if toast != null:
		_round()
		return
	serving.tick(delta)
	for i in guests.size():
		var order := serving.wants(i)
		if order.is_empty():
			continue
		if not slips.has(i):
			_ask(i, order["dish"])
		_wait(i, serving.mood(order), delta)
		# Out of the way of whoever has come to it.
		slips[i].modulate.a = move_toward(slips[i].modulate.a, 0.3 if hero().distance_to(slips[i].position + Vector2(0, 4)) < 22.0 else 1.0, delta * 6.0)
	if serving.all_served():
		_quiet += delta
		if _quiet > 1.6:
			toast = range(guests.size())
			say(row["words"]["round"], _over(one("innkeeper")))
			Sound.play("bell_ring", true, 1.0, -8.0)
			for i in guests.size():
				_ask(i, "mug")


func _ask(i: int, dish: String) -> void:
	var chair: Dictionary = SEATS[i]
	var side: String = chair["slip"]
	var slip := Node2D.new()
	# Read by day and by candle alike.
	var paper := WorldArt.sprite(ART, "says_" + side)
	paper.material = Lights.unshaded()
	slip.add_child(paper)
	var what := WorldArt.sprite(ART, dish)
	what.material = Lights.unshaded()
	what.position = Vector2(1 if side == "left" else 0, -10 if side == "down" else -5)
	slip.add_child(what)
	var head := _over(guests[i])
	slip.position = Vector2(head.x, maxf(head.y + 2.0, 27.0)) if side == "down" else head + Vector2(23 if side == "left" else -23, 21)
	slip.z_index = 15
	slip.modulate = PAPER[0]
	stand(slip)
	slips[i] = slip
	shown[i] = 0.0
	Sound.play("ui_tick", true, 1.0, -8.0)
	if not GameState.settings.reduce_motion:
		slip.scale = Vector2(0.4, 0.4)
		slip.create_tween().tween_property(slip, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


static func _over(who: Npc) -> Vector2:
	return Vector2(who.position.x, who.figure().position.y)


## What waiting looks like: a sigh, then fingers on the wood, then a back.
func _wait(i: int, mood: int, delta: float) -> void:
	shown[i] += delta
	if mood == 0 or shown[i] < MOOD_S[mood]:
		return
	shown[i] = 0.0
	var who := guests[i]
	var chair: Dictionary = SEATS[i]
	slips[i].modulate = Color(PAPER[mood], slips[i].modulate.a)
	match mood:
		1:
			_puff("sigh", 3, _over(who) + Vector2(10, 12))
			Sound.play("whiff", true, 0.7, -14.0)
		2:
			_puff("drum", 2, chair["plate"] + Vector2(0, -1), 3)
			Sound.play("ui_tick", true, 0.7, -8.0)
		3:
			var away: String = {"down": "right", "up": "left", "left": "right", "right": "left"}[chair["face"]]
			if who.rest_face != away:
				who.rest_face = away
				who._idle(away)
				Sound.play("bench_rest", true, 1.0, -6.0)


func _puff(piece: String, frames: int, where: Vector2, times := 1) -> void:
	var drawn := thing(piece, where, ART)
	drawn.z_index = 16
	var sprite := drawn.get_node("sprite") as Sprite2D
	var run := drawn.create_tween()
	for i in frames * times:
		run.tween_callback(func() -> void: sprite.texture = WorldArt.texture(ART, piece, i % frames)).set_delay(0.0 if i == 0 else 0.16)
	run.tween_interval(0.2)
	run.tween_callback(drawn.queue_free)


## Which chair E is for, -1 for none: the nearest that waits, one whose plate is at hand first.
func _chair() -> int:
	var out := -1
	var least := INF
	for i: int in slips:
		if _off(i) < AT_TABLE and _off(i) - (14.0 if serving.wants(i).get("dish", "") in serving.tray else 0.0) < least:
			least = _off(i) - (14.0 if serving.wants(i).get("dish", "") in serving.tray else 0.0)
			out = i
	return out


## How far the hero is from chair `i`, a little nearer from above: their slip is there.
func _off(i: int) -> float:
	return ((hero() - Vector2(SEATS[i]["seat"][0], SEATS[i]["seat"][1] - 5)) * Vector2(1.0, 0.8)).length()


func _dish() -> String:
	var out := ""
	var least := AT_COUNTER
	for dish: String in STOCK:
		if toast != null and dish != "mug":
			continue
		# From a step back too: one sees the counter over the tray.
		var far: Vector2 = (hero() - STOCK[dish] - Vector2(0, 14)).abs()
		var off := far.x + maxf(0.0, far.y - 12.0)
		if off < least:
			least = off
			out = dish
	return out


func target() -> Rect2:
	if not seated or loaded:
		return Rect2()
	if toast == null and not serving.tray.is_empty() and _chair() >= 0:
		return guests[_chair()].figure()
	return Rect2(STOCK[_dish()] - Vector2(8, 12), Vector2(16, 14)) if _dish() != "" else Rect2()


func press() -> bool:
	var at_hand := target().has_area()
	if toast != null:
		if at_hand:
			loaded = true
			Sound.play("item_use")
			_lay_tray()
	elif at_hand and not serving.tray.is_empty() and _chair() >= 0:
		_serve(_chair())
	elif at_hand:
		serving.take(_dish())
		Sound.play("pickup", true, 1.0, -4.0)
		_lay_tray()
	# Whatever E meets, nobody is talked to with a tray overhead.
	return true


func _serve(i: int) -> void:
	var dish: String = serving.wants(i)["dish"]
	var held := serving.tray.duplicate()
	var who := guests[i]
	match serving.serve(i):
		Serving.RIGHT:
			_lay_down(i, dish)
			# Each has one thing to say, and says it once.
			if i == Serving.FUSSY and dish == "bowl":
				_word(who, row["words"]["better"])
			elif who not in _thanked:
				_thanked.append(who)
				_word(who, row["guests"].get(String(who.data["id"]).trim_prefix("inn_"), row["guests"].get(who.data["sprite"], "")))
			Sound.play("crystal", false, SCALE[_spoke % SCALE.size()], -12.0)
			_spoke += 1
		Serving.WRONG_ONE:
			_lay_down(i, held[0])
			_word(who, row["words"]["wrong"][_spoke % row["words"]["wrong"].size()])
			_spoke += 1
		Serving.BACK:
			_word(who, row["words"]["back"])
			Sound.play("item_drop")
		Serving.SAME:
			_word(who, row["words"]["same"])
			Sound.play("ui_deny", true, 1.0, -8.0)
	_lay_tray()


func _word(who: Npc, words: String) -> void:
	# Whole on the screen, by the fire too.
	var half := words.length() * 2.0
	var over_it := _over(who) - Vector2(0, 8)
	say(words, Vector2(clampf(over_it.x, half, maxf(half, WIDE - half)), over_it.y))


## Before them on the table for as long as it lasts, and they turn back to it.
func _lay_down(i: int, dish: String) -> void:
	var chair: Dictionary = SEATS[i]
	slips[i].queue_free()
	slips.erase(i)
	var who := guests[i]
	who.rest_face = chair["face"]
	if who.data["pose"] == "feast":
		who.at_table("cup" if dish == "mug" else "eat")
	else:
		who._idle(chair["face"])
	hop(who)
	Sound.play("cheese_thud", true, 1.3, -12.0)
	var plate := _lay(dish, chair["plate"], chair["on"])
	if toast != null:
		return
	var eaten := plate.create_tween()
	eaten.tween_interval(7.0)
	eaten.tween_callback(func() -> void:
		plate.queue_free()
		_at_ease(who, "rest"))


static func _at_ease(who: Npc, how: String) -> void:
	if who.data["pose"] == "feast":
		who.at_table(how)


# --- The tray ------------------------------------------------------------------

func _lay_tray() -> void:
	for part in tray.get_children():
		part.queue_free()
	var big := toast != null and loaded
	tray.add_child(WorldArt.sprite(ART, "tray_big" if big else "tray"))
	var on: Array = serving.tray if not big else (toast as Array).map(func(_i: int) -> String: return "mug")
	for i in on.size():
		var dish := WorldArt.sprite(ART, on[i])
		dish.position = Vector2((i % 4) * 9 - 15 + (i / 4) * 4, -3 - 3 * int(i < 4)) if big else Vector2(-7 + 14 * i if on.size() > 1 else 0, -4)
		tray.add_child(dish)
	# Lit as the room's things are: a candle's light leaves it black otherwise.
	for part: Node2D in tray.get_children():
		part.material = Relief.material(Relief.PLAIN, false)


func _carry(delta: float) -> void:
	# The way they mean to go: brushing past a chair is no jerk.
	var now := world.player.heading()
	sway = maxf(0.0, sway - STILL * delta) + (now - _was).length() * TURN
	_was = now
	tray.position = HEAD + Vector2(0 if GameState.settings.reduce_motion else roundf(sin(clock * 12.0) * minf(sway, 1.0) * 3.0), 0)
	if (sway > SWAY or world.player.dodging) and toast == null and not serving.tray.is_empty():
		sway = 0.3
		_spill(serving.spill())


## Over it goes, and it stays there till the work is done.
func _spill(dish: String) -> void:
	_lay_tray()
	var where := hero() + Vector2(6 if _was.x >= 0.0 else -6, 7)
	var mess := WorldArt.sprite(ART, "spilt_" + dish)
	mess.position = where
	Relief.dress(mess, false)
	world.view.ground.add_child(mess)
	tree_exiting.connect(mess.queue_free)
	var wet := dish in ["bowl", "mug"]
	Sound.play("douse" if wet else "cheese_thud", true, 1.3, -8.0)
	if serving.spilt == 1:
		say(row["words"]["spilt"], _over(one("innkeeper")))


# --- One for everybody -----------------------------------------------------------

## A mug to each as the tray goes by.
func _round() -> void:
	if not loaded:
		return
	for i: int in (toast as Array).duplicate():
		if _off(i) < AT_TABLE:
			(toast as Array).erase(i)
			_lay_down(i, "mug")
			Sound.play("crystal", false, SCALE[SEATS.size() - 1 - (toast as Array).size()], -10.0)
			_lay_tray()
	if (toast as Array).is_empty():
		for who in guests:
			_at_ease(who, "toast")
			hop(who, 2)
			var down := who.create_tween()
			down.tween_interval(4.0)
			down.tween_callback(_at_ease.bind(who, "talk"))
		Sound.play("coin_gain", true, 1.0, -6.0)
		end(serving.grade())


func one(id: String) -> Npc:
	for who: Npc in folk():
		if who.data["id"] == id:
			return who
	return guests[0]


# --- The harness's hands ---------------------------------------------------------

func _bot() -> void:
	if not seated:
		return
	var goal := -1
	if toast != null:
		if not loaded:
			if _walks(STOCK["mug"] + Vector2(0, 16)):
				press()
			return
		goal = (toast as Array).filter(func(i: int) -> bool: return true).reduce(func(a: int, b: int) -> int: return a if hero().distance_to(SEATS[a]["by"][-1]) <= hero().distance_to(SEATS[b]["by"][-1]) else b) if not (toast as Array).is_empty() else -1
	else:
		for order: Dictionary in serving.waiting():
			if order["dish"] in serving.tray and not (order["back"] >= 0.0 and serving.clock - order["back"] < Serving.BETTER_S + 0.5):
				goal = order["seat"]
				break
		if goal < 0:
			var wanted := serving.waiting().filter(func(order: Dictionary) -> bool: return order["dish"] not in serving.tray)
			if not wanted.is_empty() and _walks(STOCK[wanted[0]["dish"]] + Vector2(0, 16)):
				press()
			elif wanted.is_empty():
				world.player.scripted_dir = Vector2.ZERO
			return
	if goal >= 0 and _walks_to_chair(goal) and toast == null and _chair() >= 0:
		press()


var _goal := -2
var _leg := 0

func _walks(to: Vector2) -> bool:
	_goal = -2
	# Out of the corners first: the tables are not in the room's plan.
	if hero().y > 104.0 and absf(hero().x - to.x) > 20.0:
		return _leg_to(Vector2(184 if hero().x < 240.0 else 283, 92), 6.0) and false
	return _leg_to(to, 4.0)


func _walks_to_chair(i: int) -> bool:
	if _goal != i:
		_goal = i
		_leg = 0
		if hero().y > 104.0:
			_leg = -1
	var way: Array = SEATS[i]["by"]
	if _leg < 0:
		if _leg_to(Vector2(184 if hero().x < 240.0 else 283, 92), 6.0):
			_leg = 0
		return false
	if _leg_to(way[_leg], 4.0):
		_leg = mini(_leg + 1, way.size() - 1)
		return hero().distance_to(way[-1]) < 6.0
	return false


func _leg_to(to: Vector2, near: float) -> bool:
	if hero().distance_to(to) <= near:
		world.player.scripted_dir = Vector2.ZERO
		return true
	world.player.scripted_dir = hero().direction_to(to)
	return false

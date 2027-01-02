extends HandJob
## areas: town quest
## A hand lent to Osmund, once "One Coin Short" is told: the song he has in his ear, let out on
## the square for whoever passes (Busking's rules). The hero stands behind a hat with a music box
## on a strap, Osmund feeds it its paper, and each hole wants a turn of the handle as it goes in.
## People stop, sway and throw a handful. There is a hole in the hat: one coin comes back out.

const ART := "hands_street"
const HAT := Vector2i(38, 31)
## Where the hero plays, behind it.
const BY := Vector2i(38, 30)
## From them, in the world's pixels: the lip the paper goes in by, Osmund's hands, and where the
## played end hangs; and how fast it goes.
const LIP := 9.0
const HANDS := 72.0
const TAIL := -23.0
const PACE := 36.0
const BELLY := -7.0
## Before the first hole.
const LEAD_S := 2.6
## Where whoever stops stands, from the hat, and who: the two whose song it is come for the last
## verse, one to each side of it.
const PLACES: Array[Vector2] = [Vector2(38, 9), Vector2(-34, 11), Vector2(56, 16), Vector2(74, 10), Vector2(-52, 3)]
const PASSING: Array[String] = ["crowd_kid", "crowd_shawl", "crowd_carrier", "crowd_grey", "crowd_reader"]
const THEIRS := {"gudrun": Vector2(-18, 15), "auberon": Vector2(20, 16)}
const OFF := 240.0
const WALK := 62.0
## A run of coins out of the hat's hole, each to lie a little further.
const ROLLS: Array[Vector2] = [Vector2(15, 1), Vector2(22, 5), Vector2(-17, 3), Vector2(30, 2), Vector2(12, 7), Vector2(-24, 6), Vector2(37, 6), Vector2(-12, 8), Vector2(26, 9), Vector2(44, 2), Vector2(-31, 2), Vector2(18, 11), Vector2(-20, 10)]

var song: Busking
var now := -LEAD_S
var box: Node2D
var paper: Paper
var hat: Sprite2D
## Who stands about: {who, place, look}.
var listeners: Array[Dictionary] = []
## Those who were about on the square and have come over from there.
var _came: Array[Npc] = []
var _paid := 0
var _thrown := 0
var _turned := 0
var _spoke := 0
var _leaving := 0.0
var _closing := 0.0


static func spot(map_id: String) -> Vector2i:
	return HAT if map_id == "town" else NOWHERE


static func lies() -> Array:
	return [ART, "hat"]


func _begin() -> void:
	song = Busking.new(row["verses"])
	hat = world.view.actors.get_node_or_null(HandsThings.NAMED % "hat") as Sprite2D
	tree_exiting.connect(_put_down)


## The box on its strap, the paper from Osmund's hands through it. Both hands are on it: they
## stay where they are, and nobody else has E.
func _take_up() -> void:
	world.player.face(Vector2.DOWN)
	box = Node2D.new()
	paper = Paper.new()
	paper.song = song
	paper.material = Lights.unshaded()
	box.add_child(paper)
	for piece: Array in [["roll", Vector2(HANDS + 2.0, 3)], ["curl", Vector2(TAIL, 2)], ["box", Vector2(0, 2)]]:
		var drawn := WorldArt.sprite(ART, piece[0])
		drawn.name = piece[0]
		drawn.position = piece[1]
		box.add_child(drawn)
	box.set_meta(&"holds_e", true)
	world.player.add_child(box)
	world.player.carrying = box
	world.player.carry_pace = 0.0
	Sound.play("equip")


func _put_down() -> void:
	if is_instance_valid(box):
		box.queue_free()
		world.player.carrying = null
		world.player.carry_pace = 1.0
	if is_instance_valid(hat):
		hat.texture = WorldArt.texture(ART, "hat", 0)
	for who in _came:
		if is_instance_valid(who):
			who.set_away(false)


func _tick(delta: float) -> void:
	if box == null:
		if walk_to(at(BY.x, BY.y), 2.0) or clock > 4.0:
			_take_up()
		return
	# Somebody who means to go goes: a moment of it, not a key brushed.
	_leaving = maxf(0.0, _leaving + (delta if world.player.heading() != Vector2.ZERO else -delta))
	if _leaving > 0.8 or world.map.id != "town":
		end(Afternoons.MISSED)
		return
	now += delta
	paper.now = now
	if song.tick(now):
		Sound.play("ui_tick", true, 0.5, -10.0)
	while _paid < song.bars and _all_in(_paid):
		if song.earns(_paid) and not listeners.is_empty():
			_throw(listeners[_paid % listeners.size()])
		_paid += 1
	_gather(delta)
	if song.next().is_empty():
		_close(delta)


func _all_in(bar: int) -> bool:
	return song.notes.all(func(note: Dictionary) -> bool: return note["bar"] != bar or note["how"] != Busking.AHEAD)


# --- The handle ------------------------------------------------------------------

## The cap stands over the lip until they have the way of it.
func target() -> Rect2:
	return Rect2(hero() + Vector2(LIP - 8.0, -20.0), Vector2(16, 16)) if box != null and song.played < 8 and not song.next().is_empty() else Rect2()


func press() -> bool:
	if box == null or song.next().is_empty():
		return true
	_turned += 1
	(box.get_node("box") as Sprite2D).texture = WorldArt.texture(ART, "box", _turned % 4)
	var note := song.turn(now)
	if note.is_empty():
		Sound.play("ui_tick", true, 0.7, -8.0)
	elif note["how"] == Busking.PLAYED:
		_sounds(note)
	else:
		Sound.play("ui_deny", true, 0.8, -10.0)
	return true


func _sounds(note: Dictionary) -> void:
	var pitch := Busking.SCALE[int(note["step"]) - 1]
	Sound.play("crystal", false, pitch, -4.0)
	# The last verse has both halves of it under the box, each from whoever's it is.
	for one: Dictionary in listeners:
		if one["look"] in THEIRS and one["here"] and (int(note["bar"]) % 2 == 0) == (one["look"] == "gudrun"):
			Sound.play(Bather.HUMS[one["look"]], false, pitch, -9.0)
	if GameState.settings.reduce_motion:
		return
	var up := WorldArt.sprite(ART, "note", song.played % 2)
	up.material = Lights.unshaded()
	up.position = Vector2(-4 + song.played % 3 * 5, -24)
	box.add_child(up)
	var rise := up.create_tween().set_parallel()
	rise.tween_property(up, "position", up.position + Vector2(-5 + song.played % 2 * 10, -16), 0.7).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	rise.tween_property(up, "modulate:a", 0.0, 0.3).set_delay(0.4)
	rise.chain().tween_callback(up.queue_free)


# --- Whoever passes ----------------------------------------------------------------

func _gather(delta: float) -> void:
	var wanted := mini(song.listeners(), PLACES.size())
	var about := listeners.filter(func(one: Dictionary) -> bool: return one["look"] not in THEIRS and not one["goes"])
	if about.size() < wanted and not listeners.any(func(one: Dictionary) -> bool: return one["look"] == PASSING[about.size()]):
		_comes(PASSING[about.size()], PLACES[about.size()])
	elif about.size() > wanted:
		about.back()["goes"] = true
	var next := song.next()
	if not next.is_empty() and next["verse"] == row["verses"].size() - 1 and not about.is_empty():
		for look: String in THEIRS:
			if not listeners.any(func(one: Dictionary) -> bool: return one["look"] == look):
				_comes(look, THEIRS[look])
	for one: Dictionary in listeners.duplicate():
		var who: Visitor = one["who"]
		if one["goes"]:
			if who.go(Vector2(_edge(one["place"]), who.position.y), WALK, delta):
				listeners.erase(one)
				who.queue_free()
			continue
		if not one["here"]:
			one["here"] = who.go(_hat() + one["place"], WALK, delta)
			if one["here"]:
				who._way = "up" if absf(one["place"].x) < 30.0 else "left" if one["place"].x > 0.0 else "right"
				_says(one)
			continue
		who.halt(delta)
		if not GameState.settings.reduce_motion:
			who.sprite.position.x = roundf(sin(now * PI / float(row["verses"][0]["beat"]) + one["place"].x) * 1.3)


func _hat() -> Vector2:
	return Vector2((HAT.x + 0.5) * TILE, (HAT.y + 1.0) * TILE - 2.0)


func _edge(place: Vector2) -> float:
	return _hat().x + (OFF if place.x > 0.0 else -OFF)


## From where they stand on the square, if that is who it is, or along the road.
func _comes(look: String, place: Vector2) -> void:
	var from := Vector2(_edge(place), _hat().y + place.y + 4.0)
	for about: Npc in folk():
		if about.data["sprite"] == look and not about.seated() and about.position.distance_to(_hat()) < OFF:
			from = about.position
			about.set_away(true)
			_came.append(about)
			break
	var who := Visitor.new(look, from)
	stand(who)
	listeners.append({"who": who, "place": place, "look": look, "here": false, "goes": false})


## Each has one thing to say of it, once.
func _says(one: Dictionary) -> void:
	say(row["words"].get(one["look"], ""), _over(one))


static func _over(one: Dictionary) -> Vector2:
	return (one["who"] as Visitor).position + Vector2(0, -34)


# --- The hat -----------------------------------------------------------------------

## A handful in, and one of them out by the hole.
func _throw(one: Dictionary) -> void:
	if not one["here"] or one["goes"]:
		return
	_thrown += 1
	for i in 3:
		_flies((one["who"] as Visitor).position + Vector2(0, -14), _hat() + Vector2(-3 + i * 3, -9), 0.5, 20.0, 0.09 * i, _lands.bind(i))


func _lands(coin: Sprite2D, i: int) -> void:
	coin.queue_free()
	Sound.play("coin_gain", false, 1.0 + 0.12 * i, -12.0)
	if not is_instance_valid(hat):
		return
	hat.texture = WorldArt.texture(ART, "hat", clampi(1 + _thrown / 5, 1, 2))
	if i == 2:
		var to := ROLLS[_thrown % ROLLS.size()]
		_flies(_hat() + Vector2(4, -3), _hat() + to, 0.45, 7.0, 0.25, func(out: Sprite2D) -> void:
			out.texture = WorldArt.texture(ART, "coin_down")
			out.offset = -WorldArt.foot(ART, "coin_down")
			Sound.play("ui_tick", true, 1.6, -8.0))


## A coin from `from` to `to`, `high` over the straight line, turning as it goes.
func _flies(from: Vector2, to: Vector2, seconds: float, high: float, after: float, then: Callable) -> void:
	var coin := WorldArt.sprite(ART, "coin")
	coin.visible = false
	# On the ground it leaves; drawn as high as it flies.
	coin.position = from
	stand(coin)
	var still: bool = GameState.settings.reduce_motion
	var flight := coin.create_tween()
	flight.tween_interval(after)
	flight.tween_callback(coin.set_visible.bind(not still))
	flight.tween_method(func(far: float) -> void:
		coin.position = from.lerp(to, far).round()
		coin.offset.y = -WorldArt.foot(ART, "coin").y - roundf(sin(far * PI) * high)
		coin.texture = WorldArt.texture(ART, "coin", int(far * 11.0) % 4), 0.0, 1.0, seconds)
	flight.tween_callback(func() -> void:
		coin.visible = true
		then.call(coin))


## The last note dies away, all of them throw, and it is over.
func _close(delta: float) -> void:
	if _closing == 0.0:
		for piece: String in ["roll", "curl"]:
			(box.get_node(piece) as Node2D).visible = false
		paper.visible = false
		for one: Dictionary in listeners:
			_throw(one)
			if not GameState.settings.reduce_motion and one["here"]:
				var who: Visitor = one["who"]
				var jump := who.create_tween().set_loops(3)
				jump.tween_property(who.sprite, "offset:y", -4.0, 0.12)
				jump.tween_property(who.sprite, "offset:y", 0.0, 0.14)
		if not listeners.is_empty():
			hurrah()
	_closing += delta
	if _closing > 1.7:
		end(song.grade())


func _bot() -> void:
	if box != null and not song.next().is_empty() and now >= float(song.next()["at"]):
		press()


## The roll of paper as it goes by: from Osmund's hands to the lip, and out behind the box.
class Paper extends Node2D:
	const SHEET := Color("f8ecd0")
	const SHADE := Color("d9bd9c")
	const RULED := Color("ecdabb")
	const EDGE := Color("2e2036")
	const HOLE := Color("4a3350")
	const SUNG := Color("e0a032")
	const GONE := Color("c8b2b0")

	var song: Busking
	var now := 0.0


	func _process(_delta: float) -> void:
		queue_redraw()


	func _draw() -> void:
		var top := BELLY - 7.0
		draw_rect(Rect2(TAIL, top - 1, HANDS - TAIL, 16), EDGE)
		draw_rect(Rect2(TAIL, top, HANDS - TAIL, 14), SHEET)
		draw_rect(Rect2(TAIL, top + 13, HANDS - TAIL, 1), SHADE)
		for line in 3:
			draw_rect(Rect2(TAIL, top + 4 + line * 3, HANDS - TAIL, 1), RULED)
		# Its edges, pricked all along: they say how fast it goes.
		var along := fposmod(-now * PACE, 6.0)
		for i in int((HANDS - TAIL) / 6.0):
			var x := roundf(TAIL + along + i * 6.0)
			draw_rect(Rect2(x, top + 1, 1, 1), SHADE)
			draw_rect(Rect2(x, top + 12, 1, 1), SHADE)
		for note: Dictionary in song.notes:
			var x := roundf(LIP + (float(note["at"]) - now) * PACE)
			if x > HANDS - 6.0:
				break
			if x > TAIL:
				draw_rect(Rect2(x, top + 10.0 - note["step"], 5, 3), [HOLE, SUNG, GONE][note["how"]])
				draw_rect(Rect2(x, top + 13.0 - note["step"], 5, 1), SHADE)

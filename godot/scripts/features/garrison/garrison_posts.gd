class_name GarrisonPosts
extends Node2D
## areas: dungeon story +cellars*
## Greyhold's garrison on a floor of its cellars (Garrison): each soldier at
## his post with the one thing the captain's register says of him, till the
## hero calls him by his name (RegisterScreen); then he goes out like a lamp
## and leaves the thing tidy. A name that isn't his brings two of the Hollow
## Guard round the corner, and nothing worse: nobody of the seven can be
## fought. Over the stair down, a portcullis with a small lamp for each post
## of the floor, up once they are all lit; on the captain's floor, a light at
## the knights' feet for each who has gone.

const FAMILY := "garrison"
## The soldier's frames (tools/hand/garrison.py): four at his post, then to
## attention, then with his helmet off.
const FRAMES := 4
const FPS := 3.0
const PRESENT := 4
const BARE := 5
## How near E calls a soldier, reads what one left or minds the portcullis, in
## pixels, and how thick a blow finds one.
const REACH := 30.0
const BY_THE_GATE := 26.0
const THICK := 7.0
## A soldier struck: how far back he steps, and how long he stands there.
const STEP := 5.0
## How far under him the hero backs off to see one go, a tall helmet and all,
## and how near abreast they would hide him.
const ROOM := 27.0
const ABREAST := 13.0
const BACKS_S := 0.5
const LOOKS_S := 1.4
## The portcullis over each stair, and where its foot is from the stair's.
const GRILLES := {"cellars": ["portcullis_arch", Vector2(0, -3)], "cellars_crypt": ["portcullis_well", Vector2(0, -3)]}
const LAMPS_APART := 7.0
const RISE_S := 1.6
## What a wrong name brings, how many, and how far round the corner from.
const PRICE := 2
const NEAREST := 5
const FURTHEST := 11
const AMBER := Color("ffc873")


## One post: whose it is, where, the man while he keeps it, and what he
## leaves there.
class Station:
	var who: Dictionary
	var at: Vector2
	var man: Sprite2D
	var shine: Sprite2D
	var thing: Sprite2D
	var frame := -1
	## Called by his name, and on his way.
	var going := false
	## What it taught to send him there, shown as he goes.
	var taught := 0


var view: MapView
var posts: Array[Station] = []
## Whether the portcullis is up; no floor's but those with posts has one.
var up := true
var lights := 0
## This visit's, for the harness: guards a wrong name brought, blows on a post.
var brought := 0
var hits := 0
var _bars: StaticBody2D
var _grille: Sprite2D
var _lamps: Array[Sprite2D] = []
var _stair := Bearing.NOWHERE
var _greeted := false


func _init(of_view: MapView) -> void:
	view = of_view
	name = "garrison"
	for who: Dictionary in Garrison.soldiers(view.data.id):
		posts.append(_post(who))
	if not posts.is_empty():
		_bar()
	elif view.data.id == Hunts.named(Garrison.doc()["named"])["mapId"]:
		_light_the_hall()


# --- The floor as the hero finds it ------------------------------------------------

func _post(who: Dictionary) -> Station:
	var post := Station.new()
	var cell := Vector2i(int(who["x"]), int(who["y"]))
	post.who = who
	post.at = DungeonLayer.foot_of(cell) - Vector2(0, 3)
	view.data.shut[cell] = true
	var body := _block(MapView.center(cell), Vector2(12, 10))
	add_child(body)
	post.thing = _piece("%s_left" % who["id"], post.at)
	if Garrison.relieved(who["id"], GameState.progression):
		return post
	post.thing.visible = false
	post.man = _piece(who["id"], post.at)
	post.shine = WorldArt.sprite(FAMILY, who["id"], true)
	post.shine.material = Lights.unshaded()
	post.man.add_child(post.shine)
	var glow := Lights.make(Vector2(2, -14), 42.0, AMBER, 0.7)
	glow.name = "glow"
	post.man.add_child(glow)
	return post


func _piece(piece: String, at: Vector2) -> Sprite2D:
	var out := WorldArt.sprite(FAMILY, piece)
	out.position = at
	out.add_to_group("decor")
	view.actors.add_child(out)
	return out


static func _block(at: Vector2, size: Vector2) -> StaticBody2D:
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = size
	shape.shape = box
	shape.position = at
	body.add_child(shape)
	return body


## The stair down behind its portcullis, a lamp for each post of the floor.
func _bar() -> void:
	_stair = Depths.stairs(view.data.id)["down"]["cell"]
	var grille: Array = GRILLES[view.data.id]
	var foot: Vector2 = DungeonLayer.foot_of(_stair) + grille[1]
	up = Garrison.over(GameState.progression, view.data.id)
	_grille = _piece(grille[0], foot)
	var top := foot.y - WorldArt.foot(FAMILY, grille[0]).y
	for i in posts.size():
		var lamp := _piece("lamp_out", Vector2(foot.x + (i - (posts.size() - 1) / 2.0) * LAMPS_APART, top - 4.0))
		# Before the arch, whatever else stands on the line.
		lamp.z_index = 1
		_lamps.append(lamp)
	_show_lamps()
	if up:
		_raise(1.0)
		return
	view.data.shut[_stair] = true
	_bars = _block(MapView.center(_stair), Vector2(MapView.TILE, MapView.TILE))
	add_child(_bars)


## As many lamps burning as posts are relieved.
func _show_lamps() -> void:
	for i in Garrison.count(GameState.progression, view.data.id):
		var lamp := _lamps[i]
		if lamp.get_child_count() > 0:
			continue
		lamp.texture = WorldArt.texture(FAMILY, "lamp_lit")
		var shine := WorldArt.sprite(FAMILY, "lamp_lit", true)
		shine.material = Lights.unshaded()
		lamp.add_child(shine)
		lamp.add_child(Lights.make(Vector2(0, 5), 26.0, AMBER, 0.6))


## The portcullis `share` of the way up into its lintel: what is under it
## shows, and once up its spikes do.
func _raise(share: float) -> void:
	const SPIKES := 5.0
	var piece: String = GRILLES[view.data.id][0]
	var at: Array = WorldArt.about(FAMILY, piece)["at"]
	var tall := lerpf(float(at[3]), SPIKES, share)
	_grille.texture = Ink.part(load(WorldArt.SHEET % FAMILY), Rect2(float(at[0]), float(at[1]) + float(at[3]) - tall, float(at[2]), tall))


## At the knights' feet, one for each who has gone.
func _light_the_hall() -> void:
	var spots: Array = Garrison.doc()["lights"]
	lights = Garrison.count(GameState.progression)
	for i in lights:
		var wick := AnimatedSprite2D.new()
		wick.sprite_frames = WorldArt.frames(FAMILY, "wick", 6.0)
		wick.centered = false
		wick.offset = -WorldArt.foot(FAMILY, "wick")
		wick.position = DungeonLayer.foot_of(Vector2i(int(spots[i][0]), int(spots[i][1]))) - Vector2(0, 6)
		wick.material = Lights.unshaded()
		wick.add_to_group("decor")
		view.actors.add_child(wick)
		if not GameState.settings.reduce_motion:
			wick.play()
			wick.frame = i % 3
		wick.add_child(Lights.make(Vector2(0, -4), 30.0, AMBER, 0.55))


func _process(_delta: float) -> void:
	for post in posts:
		if post.man == null or post.going:
			continue
		_show(post, 0 if GameState.settings.reduce_motion else int(GameClock.played() * FPS + posts.find(post) * 1.7) % FRAMES)


func _show(post: Station, frame: int) -> void:
	if frame == post.frame:
		return
	post.frame = frame
	post.man.texture = WorldArt.texture(FAMILY, post.who["id"], frame)
	post.shine.texture = WorldArt.texture(FAMILY, post.who["id"], frame, true)


# --- The hero's hand ----------------------------------------------------------------

## The register's own key, in the keep and down here.
func _unhandled_input(event: InputEvent) -> void:
	if not Controls.own_pressed(event, "register") or not GameState.pack.items.has(Garrison.doc()["item"]):
		return
	var world := get_tree().current_scene as World
	if world != null and world.view == view and world.player != null and not world.player.dead:
		get_viewport().set_input_as_handled()
		world.add_child(RegisterScreen.new())


## The post the hero stands by, null for none: a soldier before a thing left.
func at_hand(world: World) -> Station:
	var found: Station = null
	var nearest := REACH
	for post in posts:
		var apart := post.at.distance_to(world.player.global_position)
		if apart < nearest and not post.going:
			nearest = apart
			found = post
	return found


func _by_the_gate(world: World) -> bool:
	return not up and MapView.center(_stair).distance_to(world.player.global_position) < BY_THE_GATE


## Where E's cap stands, null for nowhere.
func target(world: World) -> Variant:
	var post := at_hand(world)
	if post != null:
		return Rect2(post.at - Vector2(8, 28 if post.man != null else 14), Vector2(16, 28 if post.man != null else 14))
	return Rect2(Vector2(_stair + Vector2i.UP) * MapView.TILE, Vector2(1, 2) * MapView.TILE) if _by_the_gate(world) else null


func interact(world: World) -> bool:
	var post := at_hand(world)
	if post == null:
		if _by_the_gate(world):
			world.messages.flash(_gate_says())
			return true
		return false
	if post.man == null:
		world.messages.flash(String(post.who["left"]))
		return true
	var register := GameState.pack.items.has(Garrison.doc()["item"])
	var lines: Array = [post.who["says"]]
	if not register:
		lines.append(Text.t("(He waits, for a name perhaps. The captain must have kept a list.)"))
	_say(world, Garrison.doc()["stranger"], lines, func() -> void:
		if register:
			var page := RegisterScreen.new()
			page.world = world
			page.calling = post.who["id"]
			world.add_child(page)
	)
	return true


func _gate_says() -> String:
	var lit := Garrison.count(GameState.progression, view.data.id)
	var said := Text.t("%d of %d lamps lit. The watch lets nobody down till it's relieved.") % [lit, posts.size()]
	return said if lit > 0 else Text.t("%d small lamps, none of them lit. The watch lets nobody down till it's relieved.") % posts.size()


func _say(world: World, who: String, lines: Array, then: Callable) -> void:
	var box := preload("res://scripts/dialogue_box.gd").new()
	box.npc = {"id": Garrison.GUARD, "name": who, "lines": lines}
	box.must_hear = true
	GameState.dialogue_closed.connect(func(_who: String) -> void: then.call_deferred(), CONNECT_ONE_SHOT)
	world.add_child(box)


## The soldier at `post` called by the name of `id`.
func answer(world: World, post: Station, id: String) -> void:
	if id == post.who["id"]:
		_relieve(world, post)
		return
	_say(world, Garrison.doc()["stranger"], [Garrison.shrug(post.who["id"], id)], _bring_guards.bind(world, post))


## His own name: heels together, a line to the living, the helmet off; and he
## goes out like a lamp. It is so in the ledger from his name on.
func _relieve(world: World, post: Station) -> void:
	post.taught = GameState.questing.relieve(post.who["id"])
	post.going = true
	await _give_room(world.player, post.at)
	_show(post, PRESENT)
	Sound.play("guard_raise", false, 0.9, -6.0)
	_say(world, post.who["name"], [Text.t("Present."), post.who["present"]], _go.bind(world, post))


## The hero backs off the one who stands at `him`, who would leave unseen
## behind their back.
func _give_room(hero: Player, him: Vector2) -> void:
	var since := GameClock.played()
	while GameClock.played() - since < BACKS_S and not hero.dead and _hidden(hero.global_position - him):
		hero.scripted_dir = Vector2.DOWN
		await get_tree().physics_frame
	hero.scripted_dir = Vector2.ZERO
	hero.face(him - hero.global_position)


## Whether one stands behind a hero who is `off` him.
static func _hidden(off: Vector2) -> bool:
	return absf(off.x) < ABREAST and off.y > 0.0 and off.y < ROOM


func _go(world: World, post: Station) -> void:
	if not is_instance_valid(post.man):
		return
	_show(post, BARE)
	var tween := create_tween()
	tween.tween_interval(0.9)
	tween.tween_callback(func() -> void:
		post.thing.visible = true
		# Once, a long way down.
		Sound.play("bell_ring", false, 0.55, -11.0)
	)
	# A last lift of the flame, then out.
	tween.tween_property(post.man, "modulate", Color(1.5, 1.35, 1.0), 0.25)
	tween.tween_property(post.man, "modulate", Color(1.0, 0.8, 0.5, 0.0), 1.1).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(post.man.get_node(^"glow"), "energy", 0.0, 1.1)
	tween.tween_callback(func() -> void:
		world.fx.show_gains(Gains.none().merged({"xp": post.taught}, true), post.at, false)
		post.man.queue_free()
		post.man = null
		post.going = false
		_light_next(world)
	)


## One more lamp over the stair, and the last raises its portcullis.
func _light_next(world: World) -> void:
	_show_lamps()
	Sound.play("lamp_lit", false, 1.0, -4.0)
	if not Garrison.over(GameState.progression, view.data.id):
		world.messages.log_here(_gate_says())
		return
	if up:
		return
	up = true
	view.data.shut.erase(_stair)
	_bars.queue_free()
	for foe: Node in get_tree().get_nodes_in_group("mobs"):
		if foe is Enemy:
			foe.route.ground_changed()
	Sound.play("shortcut_open")
	world.messages.flash(Text.t("The last lamp catches. Somewhere a chain runs, and the portcullis goes up."))
	create_tween().tween_method(_raise, 0.0, 1.0, 0.01 if GameState.settings.reduce_motion else RISE_S).set_trans(Tween.TRANS_SINE)


# --- What a wrong name costs -----------------------------------------------------------

func _bring_guards(world: World, post: Station) -> void:
	for cell in round_the_corner(view.data, post.at, world.player.global_position, PRICE):
		var guard: Enemy = world.foes.spawn_enemy(Garrison.GUARD, cell, view.data.region_at(cell))
		# The price of a wrong name, not a purse to call names at.
		guard.fighter["xp"] = 0
		guard.fighter["gold"] = 0
		guard.plain()
		world.fx.appear(guard)
		guard.notice()
		brought += 1
	world.messages.flash(Text.t("Two of the others heard that, and they don't know you."))


## The `count` cells nearest `from` by foot, far enough off and out of the
## hero's sight where there are any: where whoever heard comes from.
static func round_the_corner(map: MapData, from: Vector2, hero: Vector2, count: int) -> Array[Vector2i]:
	var seen := {Packs.cell_of(from): 0}
	var next: Array[Vector2i] = [Packs.cell_of(from)]
	var hidden: Array[Vector2i] = []
	var plain: Array[Vector2i] = []
	while not next.is_empty():
		var here: Vector2i = next.pop_front()
		if seen[here] >= NEAREST:
			(plain if Packs.walks_straight(map, Packs.middle(here), hero) else hidden).append(here)
		if seen[here] == FURTHEST:
			continue
		for step: Vector2i in BlackIce.WAYS:
			var beside := here + step
			if not seen.has(beside) and map.is_walkable(beside) and not map.portals.has(beside):
				seen[beside] = int(seen[here]) + 1
				next.append(beside)
	hidden.append_array(plain)
	return hidden.slice(0, count)


## A blow on one of the seven: he takes a step back and looks at the hero.
func struck(world: World, finds: Callable) -> void:
	for post in posts:
		if post.man == null or post.going or post.man.position != post.at or not finds.call(post.at - Vector2(0, 8), THICK):
			continue
		hits += 1
		var away := world.player.global_position.direction_to(post.at)
		post.man.position = post.at + (away * STEP).round()
		Sound.play("hit_blocked", false, 0.8, -10.0)
		if hits == 1:
			world.messages.flash(Text.t("He takes one step back, and looks at you."))
		create_tween().tween_property(post.man, "position", post.at, 0.4).set_delay(LOOKS_S)


# --- What the rest is told -------------------------------------------------------------

## The hero come into the captain's hall with nobody left to answer him: what
## stands along the aisle, said once.
func greet(world: World) -> void:
	var named := String(Garrison.doc()["named"])
	if _greeted or lights == 0 or named in GameState.progression.hunted or not Garrison.unanswered(named, GameState.progression):
		return
	_greeted = true
	world.messages.log_here(Garrison.doc()["hall"])


## The captain's register, from under the order book the hero has just read;
## to one who read it before there was one, as they come down.
static func hand_register(world: World) -> void:
	if world.map == null or world.map.id not in Garrison.doc()["found"] or not Garrison.owes_register(GameState.progression, GameState.pack.items):
		return
	GameState.pack.add_item(Garrison.doc()["item"])
	GameState.mark_dirty()
	Sound.play("pickup")
	world.messages.flash(Controls.say(Text.t("Under the order book lay the captain's register: seven names, all of them down in the cellars. Open it with {key:register}.")))


## The Next line down here till the seven are told: to the nearest on this
## floor, else to the first on another. A quest or a bounty the hero follows
## instead keeps it.
func lead() -> Dictionary:
	var followed := GameState.progression.tracked
	if followed != "" and (Quests.by_id(followed).is_empty() or not Journal.is_main_line(Quests.by_id(followed))):
		return {}
	if not GameState.pack.items.has(Garrison.doc()["item"]) or Garrison.over(GameState.progression):
		return {}
	var world := get_tree().current_scene as World
	if world == null or world.player == null:
		return {}
	var hero := world.player.global_position
	var left := Garrison.left(GameState.progression)
	var rank := func(one: Dictionary) -> float: return hero.distance_to(MapView.center(Vector2i(int(one["x"]), int(one["y"])))) if one["mapId"] == view.data.id else INF
	left.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return rank.call(a) < rank.call(b))
	var seven := Garrison.soldiers().size()
	return Bearing.at_place("", Text.t("Tell the watch it's over: call each by his name"), left[0]["mapId"], Vector2i(int(left[0]["x"]), int(left[0]["y"]))).merged(
		{"place": "", "progress": "%d/%d" % [seven - left.size(), seven]}, true)


func describe() -> String:
	if posts.is_empty():
		return "lights %d" % lights if lights > 0 else ""
	return "%d/%d %s price %d struck %d" % [Garrison.count(GameState.progression, view.data.id), posts.size(), "up" if up else "down", brought, hits]

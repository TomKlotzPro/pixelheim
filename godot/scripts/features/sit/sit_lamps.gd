class_name SitLamps
extends SitStage
## areas: story night town +town-age*
## The village puts itself out: a lamp at each of seven doors, and each has its own
## way with it. Its house goes dark, then the street lamps near by, and the music
## with them, a little of it a lamp. The last lamp on the green is the hero's to
## put out. Then there is only the night, and what had been over it all along.

const LAMP := "garrison"
## Where a lamp stands by whoever keeps it, from their feet.
const BESIDE := Vector2(11, 3)
const REACH := 62.0
## A door takes the street lamps within so many cells of it.
const TAKES := 11.0
const INK := Color(1.0, 0.74, 0.4)
## How long they look up; how dark it is without a lamp (LightRig.hush); and the row
## of the gate's arch.
const STARS_S := 13.0
const DARKER := 0.8
const GATE_ROW := 4
## How long each way with a lamp takes, and how its light goes (_put_out).
const WAYS := {"snuff": 0.12, "pinch": 0.3, "blow": 0.9, "cover": 2.2, "down": 2.8}

## Each lamp still lit, by whose it is: {lamp, light, halo}.
var _lit := {}
var _last := {}
var _music := SitMusic.new()
var _leaves := false
var _bowed: Array[Npc] = []


func _ready() -> void:
	add_child(_music)
	clapper.call_deferred()
	if Sit.GIVEN in GameState.progression.story_seen:
		_music.thin(1, 1)
		_all_dark()
		_off()
		return
	_music.thin(dark(), all())
	for row in rows():
		if Sit.is_out(row["who"], GameState.progression):
			_darken(row, true)
		else:
			_lit[row["who"]] = _stand(MapView.center(Vector2i(row["at"][0], row["at"][1])) + BESIDE)
	var at: Array = Sit.doc()["clapper"]["lamp"]
	_last = _stand(MapView.center(Vector2i(at[0], at[1])) + Vector2(0, 4))


func rows() -> Array[Dictionary]:
	return Sit.doors(GameState.settlement.settlers, GameState.town_tier())


func all() -> int:
	return rows().size()


func dark() -> int:
	return Sit.dark(GameState.settlement.settlers, GameState.town_tier(), GameState.progression)


## A small lamp on the ground at `at`, its light with it.
func _stand(at: Vector2) -> Dictionary:
	var lamp := WorldArt.sprite(LAMP, "lamp_lit")
	lamp.position = at
	lamp.material = Lights.unshaded()
	lamp.scale = Vector2.ONE
	world.view.actors.add_child(lamp)
	var halo := LightsLayer.halo_of(13, 0.5)
	halo.position = at - Vector2(0, 6)
	halo.z_index = 5
	var light := Lights.make(at - Vector2(0, 6), REACH, INK, 1.1, true)
	for part: Node2D in [halo, light]:
		world.view.props.add_child(part)
	return {"lamp": lamp, "halo": halo, "light": light}


func interact(cell: Vector2i) -> bool:
	if busy:
		return true
	if _leaves:
		var near: Npc = world.folk.beside().get("who")
		if near != null and not near.greeting:
			near.greet(world.player.global_position - near.position, true)
		return true
	if _left() == 0 and _by_last(cell):
		_end()
		return true
	var met: Npc = world.folk.beside().get("who")
	if met == null:
		return false
	var row := Catalog.one(rows(), met.data["id"], "who")
	if not row.is_empty() and _lit.has(row["who"]):
		_ask(row, met)
		return true
	var holder := Sit.holder(GameState.settlement.settlers, GameState.town_tier())
	if met.data["id"] == holder["who"] and _left() == 0:
		words.say(holder["last"])
		return true
	words.say(met.data["lines"][0] if row.is_empty() else String(row.get("after", "(%s)" % Text.t("They're listening to the dark."))))
	return true


func prompt_at(cell: Vector2i) -> Variant:
	return Rect2(_last["lamp"].position - Vector2(4, 12), Vector2(9, 12)) if _left() == 0 and not busy and _by_last(cell) else null


func _left() -> int:
	return _lit.size()


func _by_last(_cell: Vector2i) -> bool:
	return is_instance_valid(_last.get("lamp")) and world.player.global_position.distance_to(_last["lamp"].position) < 26.0


## One of the seven: their word, and their light goes the way they have with it.
func _ask(row: Dictionary, met: Npc) -> void:
	busy = true
	hold_hero(true)
	met.look_to(Vector2i(signi(roundi(world.player.global_position.x - met.position.x)), 0))
	words.say(row["line"])
	await wait(1.3)
	await _put_out(_lit[row["who"]], row["way"])
	_lit.erase(row["who"])
	GameState.mark_seen(Sit.OUT + row["who"])
	GameState.save_now(GameState.QUIET)
	hold_hero(false)
	busy = false
	_music.thin(dark(), all())
	_darken(row, false)
	world.hud.next.look_again()


## A light goes out `way`, and a thread of smoke after it.
func _put_out(of: Dictionary, way: String) -> void:
	var light: PointLight2D = of["light"]
	var halo: Sprite2D = of["halo"]
	var full := float(light.get_meta("energy", 1.0))
	var t := create_tween()
	var seen := func(k: float) -> void:
		light.set_meta("energy", full * k)
		halo.modulate.a = k
	if way == "blow" and not still():
		for k: float in [0.45, 0.95, 0.3, 0.7]:
			t.tween_method(seen, 1.0, k, 0.11)
		t.tween_method(seen, 0.7, 0.0, 0.3)
	else:
		t.tween_method(seen, 1.0, 0.0, 0.0 if still() else WAYS[way])
	await t.finished
	var lamp: Sprite2D = of["lamp"]
	lamp.texture = WorldArt.texture(LAMP, "lamp_out")
	lamp.material = null
	Sound.play("shutter", true, 1.0, -14.0)
	for part: Node in [light, halo]:
		part.queue_free()
	world.view.props.add_child(SitSmoke.new(lamp.position - Vector2(0, 11)))


## Its house and the street lamps near it, one after another from the door out, and
## with the last door whatever still burns; at once for a lamp put out before this
## map was drawn (`told`).
func _darken(row: Dictionary, told: bool) -> void:
	var door := Vector2(row["door"][0], row["door"][1])
	var gone: Array = []
	for pane in world.view.panes:
		if is_instance_valid(pane) and not pane.get_meta("dark", false):
			gone.append([door.distance_to(pane.get_meta("cell")), pane])
	for lamp: Dictionary in world.view.lamps:
		if is_instance_valid(lamp["flame"]) and not lamp.get("out", false):
			gone.append([door.distance_to(lamp["cell"]) + 3.0, lamp])
	var reach := TAKES if dark() < all() else INF
	gone = gone.filter(func(one: Array) -> bool: return one[0] <= reach)
	gone.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for one: Array in gone:
		if not told and not still():
			await wait(0.16)
		LightsLayer.put_out(world.view, one[1])


## The last lamp is out: everything else that burns in the village goes with it, and
## for a while there is only the night. Then somebody looks up.
func _end() -> void:
	busy = true
	hold_hero(true)
	words.hush()
	quiet_hud(true)
	world.player.drawing.reach()
	await _put_out(_last, "pinch")
	_music.thin(1, 1)
	_all_dark()
	await wait(3.4)
	var sky := SitSky.new()
	sky.folk = _backs()
	add_child(sky)
	_look_off(MapView.TILE * -7.0, SitSky.COMES_S)
	_under_the_stars()
	await sky.look_up(STARS_S)
	_look_off(0.0, SitSky.GOES_S)
	await sky.look_down()
	world.camera_rig.take_back()
	_give()


## What is said under them.
func _under_the_stars() -> void:
	await wait(SitSky.COMES_S + 1.8)
	await words.say(Sit.doc()["stars"][0], true)
	await wait(0.8)
	words.say(Sit.doc()["stars"][1], true)


## Every window and lamp out, the hero's own too, and the night as dark as it is.
func _all_dark() -> void:
	for pane in world.view.panes:
		LightsLayer.put_out(world.view, pane)
	LightsLayer.lamps_out(world.view)
	world.lights.lantern.set_meta("unlit", true)
	create_tween().tween_property(world.lights, "hush", DARKER, 0.0 if still() else 2.0)


## The view so far up off the hero, in the map's pixels.
func _look_off(up: float, seconds: float) -> void:
	var rig := world.camera_rig
	rig.follows = false
	if not still():
		create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).tween_property(rig.camera, "global_position:y", world.player.position.y + up, seconds)


## Everybody's frames, from behind, the hero's first.
func _backs() -> Array[SpriteFrames]:
	var out: Array[SpriteFrames] = [world.player.sprite.sprite_frames]
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		if villager.sprite != null and villager.sprite.sprite_frames.has_animation("idle_up") and not villager.is_queued_for_deletion():
			out.append(villager.sprite.sprite_frames)
	return out.slice(0, 15)


## The lantern and the cheese, and the way to the gate, with everybody along it.
func _give() -> void:
	var pages: Array = Sit.doc()["given"]
	GameState.mark_seen(Sit.GIVEN)
	GameState.save_now(GameState.QUIET)
	var box := DialogueBox.new()
	box.npc = {"id": "sit", "lines": pages.map(func(page: Array) -> String: return page[1]), "turns": pages.map(func(page: Array) -> Dictionary:
		var who := Npcs.by_id(page[0], [])
		return {"name": who["name"], "sprite": who["sprite"]})}
	box.npc.merge(box.npc["turns"][0])
	box.must_hear = true
	GameState.dialogue_closed.connect(func(_who: String) -> void: _off(), CONNECT_ONE_SHOT)
	world.add_child(box)


func _off() -> void:
	SitLoad.give(world.player)
	Sound.play("lantern_lit", true, 1.0, -6.0)
	world.folk.respawn()
	world.folk.keep_hours(true)
	clapper.call_deferred()
	quiet_hud(false)
	hold_hero(false)
	busy = false
	_leaves = true


## Whoever stands along the way out bows as the one lamp goes by, and the gate is
## the way up.
func stepped(cell: Vector2i) -> void:
	if not _leaves or busy:
		return
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		if villager not in _bowed and absi(villager.cell.y - cell.y) <= 1 and absi(villager.cell.x - cell.x) <= 5:
			_bowed.append(villager)
			villager.greet(world.player.global_position - villager.position, true)
	if cell.y <= GATE_ROW:
		busy = true
		SitFeature.go(world, Sit.CLIMB)


func lead() -> Dictionary:
	var place := Sit.doc()["next"] as Dictionary
	if _leaves:
		return Bearing.at_place("", place["gate"], "town", Vector2i(40, GATE_ROW))
	for row in rows():
		if _lit.has(row["who"]):
			return Bearing.at_place("", String(place["lamps"]) % [dark(), all()], "town", Vector2i(row["at"][0], row["at"][1]))
	var at: Array = Sit.doc()["clapper"]["lamp"]
	return Bearing.at_place("", place["last"], "town", Vector2i(at[0], at[1]))


func says() -> String:
	return "lamps:%d/%d%s" % [dark(), all(), ",given" if _leaves else ""]

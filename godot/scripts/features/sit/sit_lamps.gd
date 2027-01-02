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
## How long each way with a lamp takes, and how its light goes (_put_out).
const WAYS := {"snuff": 0.12, "pinch": 0.3, "blow": 0.9, "cover": 2.2, "down": 2.8}

## Each lamp still lit, by whose it is: {lamp, light, halo}.
var _lit := {}
var _last := {}
var _music := SitMusic.new()


func _ready() -> void:
	add_child(_music)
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


## Its house and the street lamps near it, one after another from the door out; at
## once for a lamp put out before this map was drawn (`told`).
func _darken(row: Dictionary, told: bool) -> void:
	var door := Vector2(row["door"][0], row["door"][1])
	var gone: Array = []
	for pane in world.view.panes:
		if is_instance_valid(pane) and not pane.get_meta("dark", false):
			gone.append([door.distance_to(pane.get_meta("cell")), pane])
	for lamp: Dictionary in world.view.lamps:
		if is_instance_valid(lamp["flame"]) and not lamp.get("out", false):
			gone.append([door.distance_to(lamp["cell"]) + 3.0, lamp])
	gone = gone.filter(func(one: Array) -> bool: return one[0] <= TAKES)
	gone.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for one: Array in gone:
		if not told and not still():
			await wait(0.16)
		LightsLayer.put_out(world.view, one[1])


## The last lamp is out: everything else that burns in the village goes with it.
func _end() -> void:
	busy = true
	hold_hero(true)
	world.player.drawing.reach()
	await _put_out(_last, "pinch")
	_music.thin(1, 1)
	for pane in world.view.panes:
		LightsLayer.put_out(world.view, pane)
	LightsLayer.lamps_out(world.view)
	quiet_hud(true)


func lead() -> Dictionary:
	var place := Sit.doc()["next"] as Dictionary
	for row in rows():
		if _lit.has(row["who"]):
			return Bearing.at_place("", String(place["lamps"]) % [dark(), all()], "town", Vector2i(row["at"][0], row["at"][1]))
	var at: Array = Sit.doc()["clapper"]["lamp"]
	return Bearing.at_place("", place["last"], "town", Vector2i(at[0], at[1]))


func says() -> String:
	return "lamps:%d/%d" % [dark(), all()]

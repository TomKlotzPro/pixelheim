class_name PufflingHunt
extends Node2D
## areas: travel night
## A night of the young ones on the Puffin Stacks (Pufflings' rules): ten of them, in
## whatever has a hole in it or walking with great decision towards the wrong light.
## One that sees the hero runs, in small serious zigzags, tires, and sits down; walked
## into, it is in the box. The lamps the hero lights draw them, and there they stand
## and look. Only what is caught is kept: a save loaded begins with the rest at home.

## What stands about on the isle, and may have one in it (Pufflings.HIDES).
const THINGS := {
	Vector2i(8, 9): "wheelbarrow", Vector2i(16, 9): "basin", Vector2i(11, 8): "boot", Vector2i(19, 8): "pail",
	Vector2i(5, 12): "barrel", Vector2i(7, 18): "crate_open",
}
const LAMPS: Array[Vector2i] = [Vector2i(10, 13), Vector2i(18, 10), Vector2i(4, 15)]
## The one light they all see unless a lamp is nearer: her front step.
const STEP := Vector2i(13, 7)
enum { HID, WALKS, RUNS, SITS, IN }
## Pixels a second: on its way, and away from the hero, who makes 95.
const WALK := 15.0
const RUN := 84.0
## How near the hero is seen, how near is caught, how far a lamp draws, in pixels.
const SEES := 46.0
const CATCHES := 14.0
const DRAWS := 130.0
## A run, in seconds, a shorter one each time, each leg of its zigzag, and the sit after.
const LASTS := 1.5
const ZIG := 0.24
const RESTS := 1.7
const REACH := 26.0

static var here: PufflingHunt

var world: World
var night := 0
## The young: {i, at (its node), state, for (seconds left of it), runs, zag, to}.
var young: Array[Dictionary] = []
## The lamps lit: {cell: their light}.
var lit := {}
var _box := Sprite2D.new()
var _peeps := 0.0


func _ready() -> void:
	here = self
	name = "puffling_hunt"
	y_sort_enabled = true
	night = Pufflings.tonight(GameState)
	var got := Pufflings.boxed(GameState)
	var places := Pufflings.places(night)
	for i in places.size():
		if i in got:
			continue
		var node := AnimatedSprite2D.new()
		node.sprite_frames = SpriteFrames.new()
		for act: String in ["chick", "chick_run", "chick_sulk"]:
			node.sprite_frames.add_animation(act)
			node.sprite_frames.set_animation_speed(act, 11.0 if act == "chick_run" else 2.5)
			for frame in int(WorldArt.about(GullRockLayer.ART, act)["frames"]):
				node.sprite_frames.add_frame(act, WorldArt.texture(GullRockLayer.ART, act, frame))
		node.centered = false
		node.offset = -WorldArt.foot(GullRockLayer.ART, "chick")
		node.material = Npc.rim_material()
		node.position = Packs.middle(GullRockLayer.at(places[i]["at"])) + Vector2(0, 5)
		node.visible = not places[i]["hid"]
		node.play("chick")
		add_child(node)
		young.append({"i": i, "at": node, "state": HID if places[i]["hid"] else WALKS, "for": 0.0, "runs": 0, "zag": 1.0, "to": Vector2.ZERO, "home": places[i]["at"]})
	_box.centered = false
	_box.offset = -WorldArt.foot(GullRockLayer.ART, "carried")
	add_child(_box)
	_hold()


func _exit_tree() -> void:
	if here == self:
		here = null


func _physics_process(delta: float) -> void:
	var hero := world.player
	_carry()
	if hero.aloft:
		return
	_peep(delta)
	for one in young:
		if one["state"] in [HID, IN]:
			continue
		_step(one, delta)
		if (one["at"] as Node2D).position.distance_to(hero.position) < CATCHES and one["for"] < LASTS - 0.35:
			_take(one)
	young = young.filter(func(one: Dictionary) -> bool: return one["state"] != IN)


## One's moment: on to the light, off from the hero, or sat down to think.
func _step(one: Dictionary, delta: float) -> void:
	var node: AnimatedSprite2D = one["at"]
	var away := node.position - world.player.position
	one["for"] = maxf(0.0, one["for"] - delta)
	match int(one["state"]):
		WALKS:
			one["for"] = 0.0
			var light := _light_near(node.position)
			var to := light - node.position
			var calm := to.length() < 20.0
			if away.length() < (SEES * 0.5 if calm else SEES) and int(one["runs"]) < 3:
				_bolt(one, away)
				return
			if calm:
				node.play("chick")
				node.flip_h = to.x < 0.0
			else:
				node.play("chick_run")
				node.speed_scale = 0.45
				_go(one, to.normalized() * WALK * delta)
		RUNS:
			if fmod(one["for"], ZIG) < delta:
				one["zag"] = -one["zag"]
				one["to"] = away.normalized()
			node.speed_scale = 1.4
			_go(one, (one["to"] as Vector2).rotated(0.75 * one["zag"]) * RUN * delta)
			if one["for"] <= 0.0:
				one["state"] = SITS
				one["for"] = RESTS
				node.play("chick_sulk")
		SITS:
			if one["for"] <= 0.0:
				one["state"] = WALKS


func _bolt(one: Dictionary, away: Vector2) -> void:
	one["state"] = RUNS
	one["runs"] += 1
	one["for"] = LASTS / float(one["runs"])
	one["to"] = away.normalized() if away != Vector2.ZERO else Vector2.DOWN
	(one["at"] as AnimatedSprite2D).play("chick_run")
	_say_peep((one["at"] as Node2D).position, "!")


## On by `by`, or along what is in the way, never off the isle.
func _go(one: Dictionary, by: Vector2) -> void:
	var node: AnimatedSprite2D = one["at"]
	if absf(by.x) > 0.02:
		node.flip_h = by.x < 0.0
	for turn: float in [0.0, 0.9, -0.9, 1.9, -1.9]:
		var to := node.position + by.rotated(turn)
		if _open(to):
			node.position = to
			return


func _open(at: Vector2) -> bool:
	return [Vector2(-4, 0), Vector2(4, 0), Vector2(0, -3)].all(func(off: Vector2) -> bool: return world.map.is_walkable(Packs.cell_of(at + off)))


## The light it takes for the moon: the nearest lamp lit, else Signe's.
func _light_near(at: Vector2) -> Vector2:
	var best := Packs.middle(GullRockLayer.at(STEP))
	var least := DRAWS
	for cell: Vector2i in lit:
		var light := Packs.middle(GullRockLayer.at(cell)) + Vector2(0, 6)
		if at.distance_to(light) < least:
			least = at.distance_to(light)
			best = light
	return best


## In the box, which says what it thinks.
func _take(one: Dictionary) -> void:
	one["state"] = IN
	(one["at"] as Node2D).queue_free()
	var many := Pufflings.catch(one["i"], GameState)
	world.player.drawing.reach()
	Sound.play("pickup")
	_hold()
	if many == Pufflings.BOX:
		world.messages.log_here(Text.t("Ten. The box grumbles. The flat stone on the cliff is for the morning."))
	elif many == 1:
		world.messages.log_here(Text.t("In the box. It bites you, out of principle."))
	elif many == 5:
		world.messages.log_here(Text.t("Five. They have begun to queue in there."))
	world.fx.float_text(str(many), world.player.position + Vector2(0, -44), UiStyle.CREAM, many == Pufflings.BOX)


## The box in the hero's arms, every head in it one caught.
func _hold() -> void:
	_box.texture = WorldArt.texture(GullRockLayer.ART, "carried", Pufflings.boxed(GameState).size())
	_carry()


func carries() -> bool:
	return not world.player.aloft and world.player.visible and Offing.box(GullRockLayer.ISLE).has_point(world.player_cell)


func _carry() -> void:
	var hero := world.player
	# Hers, and it stays on her isle: it went with them to the night market, empty.
	_box.visible = carries()
	var side := signf(hero.facing.x) if absf(hero.facing.x) > absf(hero.facing.y) else 0.0
	var behind := side == 0.0 and hero.facing.y < 0.0
	# Sorted just before them or just behind, drawn at the height of their arms.
	_box.position = hero.position + Vector2(side * 6.0, -1.0 if behind else 1.0)
	_box.offset = -WorldArt.foot(GullRockLayer.ART, "carried") + Vector2(0, -9.0 if behind else -5.0)


## Those hidden are heard, and what they are in gives a shake.
func _peep(delta: float) -> void:
	_peeps -= delta
	var near: Array = young.filter(func(one: Dictionary) -> bool: return one["state"] == HID and (one["at"] as Node2D).position.distance_to(world.player.position) < 92.0)
	for one: Dictionary in near:
		var thing := _thing(one["home"])
		if thing != null:
			thing.position.x = roundf(sin(GameClock.played() * 40.0)) if _peeps > 1.9 and not GameState.settings.reduce_motion else 0.0
	if _peeps <= 0.0 and not near.is_empty():
		_peeps = 2.2
		_say_peep((near.pick_random()["at"] as Node2D).position, Text.t("peep"))


func _say_peep(at: Vector2, word: String) -> void:
	Sound.play("duck", true, 1.9, -12.0)
	world.fx.float_text(word, at + Vector2(0, -24), UiStyle.CREAM)


func _thing(cell: Vector2i) -> Node2D:
	var root := world.view.actors.get_node_or_null("%s_%d" % [THINGS[cell], cell.x])
	return root.get_child(0) if root != null else null


# --- E ----------------------------------------------------------------------------

## What E does on `cell` of the map, {} for nothing: a lamp to light, or something with
## one in it (or nobody, which one only learns by looking).
func at_hand(cell: Vector2i) -> Dictionary:
	var own := cell - GullRockLayer.at(Vector2i.ZERO)
	if own in LAMPS and not lit.has(own):
		return {"lamp": own}
	return {"thing": own} if THINGS.has(own) else {}


func take(cell: Vector2i) -> bool:
	var what := at_hand(cell)
	if what.has("lamp"):
		light(what["lamp"])
	elif what.has("thing"):
		_look_in(what["thing"])
	return not what.is_empty()


func light(cell: Vector2i) -> void:
	# In front of the cold one, which is sorted on its row's bottom (stand_on).
	var row := Node2D.new()
	row.position = Packs.middle(GullRockLayer.at(cell)) + Vector2(0, 8.5)
	var root := Node2D.new()
	root.position.y = -2.5
	row.add_child(root)
	root.add_child(WorldArt.sprite(GullRockLayer.ART, "lamp"))
	var glass := WorldArt.sprite(GullRockLayer.ART, "lamp", true)
	glass.material = Lights.unshaded()
	root.add_child(glass)
	root.add_child(Lights.make(Vector2(0, -8), 84.0, Lights.LANTERN, 0.5, true))
	var flame: Array = WorldArt.about(GullRockLayer.ART, "lamp")["flame"]
	var halo := LightsLayer.halo_of(9, LightsLayer.LAMP_HALO_PEAK)
	halo.position = Vector2(flame[0], flame[1]) - WorldArt.foot(GullRockLayer.ART, "lamp")
	root.add_child(halo)
	add_child(row)
	lit[cell] = row
	Sound.play("lamp_lit")


func _look_in(cell: Vector2i) -> void:
	world.player.drawing.reach()
	for one in young:
		if one["state"] == HID and one["home"] == cell:
			var node: AnimatedSprite2D = one["at"]
			for off: Vector2 in [Vector2(0, 14), Vector2(18, 4), Vector2(-18, 4), Vector2(0, -14)]:
				if _open(Packs.middle(GullRockLayer.at(cell)) + off):
					node.position = Packs.middle(GullRockLayer.at(cell)) + off
					break
			node.visible = true
			_bolt(one, node.position - world.player.position)
			return
	world.messages.flash(Text.t("Nobody. Somebody has been sitting in it."))


## The harness's: so many of them caught.
func catch_some(many: int) -> void:
	for one in young.slice(0, many):
		_take(one)
	young = young.filter(func(one: Dictionary) -> bool: return one["state"] != IN)

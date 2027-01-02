class_name OddBrews
extends Node2D
## areas: trade town field
## What was drunk at Vex's cauldron, seen on the hero (Brewing.under): a hen's voice, hiccups in
## bubbles, a beard (HeroArt's own layer), a shadow a second late, a hand's breadth under their feet,
## a cloud for one. It lives on the hero while any of it lasts, and whoever they pass says a word about
## it, once each. Nothing of it is in anybody's way, and a fight is fought as ever.

const ODD: Array[String] = ["hen", "hiccups", "beard", "shadow", "float", "cloud"]
## Seconds: between two hiccups, two clucks, and how late the shadow is.
const HICCUPS_S := 3.2
const CLUCKS_S := 4.5
const LATE_S := 0.9
## How high a hand's breadth is, and how far it goes up and down.
const UP := 7.0
const BOBS := 1.5
## How near somebody has to be to say so, and how long till the next one does.
const NEAR := 46.0
const HUSH_S := 3.0
const HEAD := Vector2(0, -30)
const RAIN := Color("8fc6e6")

static var _said := {}

var world: World
var cloud: Sprite2D
var late: Sprite2D
## Where the hero was, and how they stood: {at, texture, flip, when}.
var _was: Array[Dictionary] = []
var _bubbles: Array[Dictionary] = []
var _drops: Array[Dictionary] = []
var _next := 1.0
var _hush := 1.0
var _age := 0.0
var _over := Vector2.ZERO
var _lifted := false


## On the hero of `world` while there is anything to see, and off them after.
static func on(world: World) -> void:
	if world.player == null or world.player.drawing == null:
		return
	var there := world.player.get_node_or_null(^"odd_brews") as OddBrews
	if there == null and ODD.any(has):
		there = OddBrews.new()
		there.name = "odd_brews"
		there.world = world
		world.player.add_child(there)
	# A beard grows and goes with their clothes; what they have in hand just then is their own affair.
	if world.player.art.has("beard") != has("beard"):
		world.player.drawing.dress()


static func has(what: String) -> bool:
	return Brewing.under(what, GameState.hero, GameState.world.steps)


static func told(in_world: World) -> String:
	var there := in_world.player.get_node_or_null(^"odd_brews") as OddBrews
	return " ".join(Text.doc("brewing")["people"].keys().filter(has)) + ("" if there == null else " seen") + (" said" if not _said.is_empty() else "")


func _process(delta: float) -> void:
	_age += delta
	var hero := world.player
	if not ODD.any(has) or hero.dead:
		_let_go()
		queue_free()
		return
	_floats(hero)
	_casts(hero)
	_rains(hero, delta)
	_next -= delta
	if _next <= 0.0 and Screen.holds() == 0:
		_next = HICCUPS_S if has("hiccups") else CLUCKS_S
		if has("hiccups"):
			_hiccup(hero)
		elif has("hen"):
			_cluck(hero)
	_hush -= delta
	if _hush <= 0.0 and Screen.holds() == 0:
		_hush = HUSH_S if _somebody_says(hero) else 0.4
	for one in _bubbles.duplicate():
		one["left"] -= delta
		one["at"] += Vector2(sin((one["left"] + one["phase"]) * 5.0) * 7.0, -13.0) * delta
		if one["left"] <= 0.0:
			_bubbles.erase(one)
	queue_redraw()


func _draw() -> void:
	for one in _bubbles:
		GestureScreen.piece_on(self, "brewery", "bubble", 4 if one["left"] < 0.1 else one["big"], one["at"], Color("d4eef8"))
	for drop in _drops:
		draw_rect(Rect2((drop["at"] as Vector2).round(), Vector2(1, 2)), RAIN)


func _let_go() -> void:
	if _lifted:
		world.player.drawing.squash = world.player.drawing.squash
	world.player.drawing.show_shadow(not world.player.dead)
	if late != null:
		late.queue_free()


# --- A hand's breadth ------------------------------------------------------------

func _floats(hero: Player) -> void:
	if not has("float"):
		if _lifted:
			_lifted = false
			hero.drawing.squash = hero.drawing.squash
		return
	_lifted = true
	var bob := 0.0 if GameState.settings.reduce_motion else sin(_age * 2.1) * BOBS
	hero.sprite.position.y = Figures.lift(hero.art) + Figures.feet(hero.art) * (1.0 - hero.drawing.squash.y) - roundf(UP + bob)


# --- A shadow that runs late ------------------------------------------------------

func _casts(hero: Player) -> void:
	hero.drawing.show_shadow(not has("shadow"))
	if not has("shadow"):
		if late != null:
			late.queue_free()
			late = null
		_was.clear()
		return
	if late == null:
		late = Sprite2D.new()
		late.centered = false
		late.modulate = Color(0.06, 0.04, 0.16, 0.62)
		late.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		world.view.under.add_child(late)
	_was.append({"at": hero.position, "when": _age, "texture": hero.sprite.sprite_frames.get_frame_texture(hero.sprite.animation, hero.sprite.frame)})
	while _was.size() > 1 and _age - float(_was[1]["when"]) >= LATE_S:
		_was.pop_front()
	var then: Dictionary = _was[0]
	var size: Vector2 = (then["texture"] as Texture2D).get_size()
	late.texture = then["texture"]
	# Lying on the ground from their feet, the way every shadow falls.
	late.transform = Transform2D(Vector2(1, 0), Vector2(-0.72, 0.36), (then["at"] as Vector2) + Vector2(0, Figures.feet(hero.art) + Figures.lift(hero.art)))
	late.offset = Vector2(-size.x / 2.0, -size.y / 2.0 - Figures.feet(hero.art))


# --- A cloud for one ---------------------------------------------------------------

func _rains(hero: Player, delta: float) -> void:
	if not has("cloud"):
		if cloud != null:
			cloud.queue_free()
			cloud = null
		_drops.clear()
		return
	if cloud == null:
		cloud = Sprite2D.new()
		cloud.texture = WorldArt.texture("brew_things", "cloud")
		cloud.z_index = 2
		add_child(cloud)
		_over = hero.position
	# It keeps up as well as it can.
	_over = _over.lerp(hero.position, 1.0 - exp(-4.0 * delta))
	var away := _over - hero.position
	cloud.position = (HEAD + Vector2(0, -16) + away).round()
	if GameState.settings.reduce_motion:
		return
	if _drops.size() < 14 and randf() < delta * 26.0:
		_drops.append({"at": cloud.position + Vector2(randf_range(-9, 9), 4), "to": randf_range(6, 14)})
	for drop in _drops.duplicate():
		drop["at"] += Vector2(0, 92) * delta
		if drop["at"].y > drop["to"]:
			_drops.erase(drop)


# --- What one says ---------------------------------------------------------------------

func _hiccup(hero: Player) -> void:
	hero.drawing.spring_from(Vector2(0.9, 1.14))
	Sound.play("fish_bite", true, 1.5, -6.0)
	world.fx.say(Text.t("Hic!"), hero.position + HEAD - Vector2(0, 10))
	for i in 3 + randi() % 2:
		_bubbles.append({"at": HEAD + Vector2(randf_range(-4, 4), 8), "big": randi() % 3, "left": randf_range(1.4, 2.6), "phase": randf() * TAU})


func _cluck(hero: Player) -> void:
	Sound.play("animal_hen", true, 1.1, -6.0)
	var words: Array = Text.doc("brewing")["clucks"]
	world.fx.say(words[randi() % words.size()], hero.position + HEAD - Vector2(0, 10))


## The nearest who hasn't said it yet says it: their own word where they have one, else what people say. Whether somebody did.
func _somebody_says(hero: Player) -> bool:
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		if villager.away or not villager.visible or villager.position.distance_to(hero.position) > NEAR:
			continue
		var id: String = villager.data.get("id", "")
		for what: String in ODD:
			if not has(what) or _said.has([id, what]):
				continue
			var said: Dictionary = Text.doc("brewing")["people"][what]
			var all: Array = said["all"]
			_said[[id, what]] = true
			world.fx.say(said.get(id, all[absi((id + what).hash()) % all.size()]), villager.position + HEAD)
			return true
	return false

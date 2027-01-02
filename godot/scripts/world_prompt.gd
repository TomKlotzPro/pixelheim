class_name Prompt
extends Node
## areas: town rooms trade story quest gathering
## The cap over whatever E would meet: the interact key on a tag (PromptTag),
## or "!" on a phone, which has its Use button. It asks what E asks, in E's
## order (Interaction.interact): the water beside the hero, Things' rows, what
## a feature put there, the villager beside, then what lies at hand, then their
## animal, once they turn to it. It has one
## place, over what it's for (`spot_over`), whichever side the hero is on.

## How far its point stands over what it's for.
const PROMPT_CLEAR := 1.0
## A hat's height over the hero's own, and how much of their side it may graze
## (leaning over the water, they were in the way of its cap).
const HAT := 5.0
const GRAZES := 4.0
## How fast it slides to what E meets next, and shows, a second; and how far
## under its place it comes in, or dips as E is pressed.
const SLIDES := 13.0
const SHOWS := 9.0
const DIPS := Vector2(0.0, 2.0)

var interaction: Interaction
var world: World:
	get:
		return interaction.world
## The cap itself, hidden until there's something to meet; and what it still
## has to slide to be there (its layer's offset).
var prompt_label: Control
var _over := CanvasLayer.new()
var _slide := Vector2.ZERO
var _beat := 1.0 / 60.0


func build_prompt() -> void:
	if Touch.enabled():
		var mark := Label.new()
		mark.text = "!"
		# A world label the camera enlarges: pixel type, as the floats.
		mark.add_theme_font_override("font", UiStyle.pixel_font())
		mark.add_theme_font_size_override("font_size", 10)
		mark.add_theme_color_override("font_color", Color(1, 0.9, 0.3))
		mark.add_theme_color_override("font_outline_color", Color(0.1, 0.08, 0.12))
		mark.add_theme_constant_override("outline_size", 3)
		prompt_label = mark
	else:
		prompt_label = PromptTag.new()
		(prompt_label as PromptTag).show_key(_interact_key())
	prompt_label.visible = false
	# Over the world, past the light's passes, under the HUD: the water's
	# reflections read the world drawn under them, and mirrored the key cap
	# (Bertil's E in the Deepwood's pond). Its layer follows the
	# camera, so it stands where it did, and the dark never reaches it.
	_over.name = "prompt_layer"
	_over.layer = LightRig.GLOW_LAYER
	_over.follow_viewport_enabled = true
	world.add_child(_over)
	_over.add_child(prompt_label)
	# Gone while a conversation or screen holds the world (it hung
	# over the speaker all through the talk); the world shows it again after.
	world.child_entered_tree.connect(func(node: Node) -> void:
		if node is Screen:
			prompt_label.visible = false)


## What the cap stands over ([what E takes, the pixels it's drawn in, its
## cell]), kept LOOK_TICKS while the hero stands facing the same way: every feature
## and the day's post are asked for it, a quarter of the frame at sixty times
## a second.
const LOOK_TICKS := 6
var _look := []
var _look_from := []
var _look_until := 0
## What is at hand on another side of them, kept so long while they stand there:
## with their animal by, every feature is asked for every cell round them, half a
## frame in a browser.
const HAND_TICKS := 60
var _hand := Things.NOWHERE
var _hand_from := []
var _hand_until := 0


func _look_ahead(faced: Vector2i) -> Array:
	var from := [world.map, world.player_cell, faced]
	if from != _look_from or Engine.get_physics_frames() >= _look_until:
		var kind := interaction.things.takes(faced)
		_look = [kind, _prompt_target(faced, kind), faced]
		if kind == &"" and not (_look[1] as Rect2).has_area():
			var by := _at_hand()
			if by != Things.NOWHERE:
				kind = interaction.things.takes(by)
				_look = [kind, _prompt_target(by, kind), by]
		_look_from = from
		_look_until = Engine.get_physics_frames() + LOOK_TICKS
	return _look


func _at_hand() -> Vector2i:
	var from := [world.map, world.player.position, interaction.for_pet()]
	if from != _hand_from or Engine.get_physics_frames() >= _hand_until:
		# Walking on, only what is taken by hand.
		_hand = interaction.at_hand() if world.player.velocity == Vector2.ZERO else interaction.things.at_hand()
		_hand_from = from
		_hand_until = Engine.get_physics_frames() + HAND_TICKS
	return _hand


## E pressed: the tag dips under the finger, and what it did shows at once.
func look_again() -> void:
	_look_from = []
	_hand_from = []
	if not GameState.settings.reduce_motion:
		_slide = DIPS


## The one interaction-prompt rule (interactionPrompt.ts): on the Night of
## Ash's fires, the well or a burning home beside the hero, over all of the
## well or the burning cell (the Night of Bells' embers likewise); then what
## E takes faced, off E's own list (Things.takes), what a feature put there
## (Feature.prompt_at), then a villager beside the hero; and what lies at
## hand on another side of them (Things.at_hand) with nobody there.
func update_prompt(beat := 1.0 / 60.0) -> void:
	_beat = beat
	prompt_label.scale = Vector2.ONE * (world.camera_rig.grown() if world.player.aloft else 1.0)
	if world.player.aloft:
		var shore := Boat.here.ashore() if Boat.under_way() else IsleTurtle.rests_at()
		var beside := Rect2()
		if not shore.has_area() and Boat.under_way():
			for feature in Features.all():
				beside = beside if beside.has_area() else feature.beside_boat(world)
		if beside.has_area():
			_fresh_key()
			_show_at(spot_over(beside, prompt_label.size * prompt_label.scale))
		elif shore.has_area():
			_fresh_key(" " + (Text.t("Go ashore") if Boat.under_way() else IsleTurtle.here.word()))
			_show_at(spot_over(shore, prompt_label.size * prompt_label.scale))
		else:
			prompt_label.visible = false
		return
	if world.player.chasing != null:
		_prompt_on(null)
		var it: Variant = world.player.chasing.prompt()
		if it == null:
			prompt_label.visible = false
		else:
			_fresh_key()
			_show_at(spot_over(it, prompt_label.size, _hero_drawn()))
		return
	# At a trot the whole country goes by: what E is for shows once they draw rein.
	if world.player.mount != null and world.player.mount.speed > PlayerMoves.SPEED:
		_prompt_on(null)
		prompt_label.visible = false
		return
	var water := interaction.water_beside()
	# The well with the bucket full has no more to give (its prompt stayed).
	if not water.is_empty() and not (water["ruin"] < 0 and interaction.bucket_full()):
		_prompt_on(null)
		_show_prompt(pixels(interaction.well_cells() if water["ruin"] < 0 else Rect2i(water["cell"], Vector2i.ONE)), water["cell"], water["ruin"] < 0)
		return
	var facing := interaction.facing_cell()
	var ahead := _look_ahead(facing)
	var kind: StringName = ahead[0]
	var target: Rect2 = ahead[1]
	var cell: Vector2i = ahead[2]
	# Something E takes wearing no cap (a board on the Night of Ash) still
	# keeps E off the folk: no cap at all then. What is only at hand doesn't.
	var beside: Dictionary = {} if cell == facing and (kind != &"" or target.has_area()) else world.folk.beside()
	_prompt_on(beside.get("who"))
	if not beside.is_empty():
		# By the one standing there, not their cell.
		_fresh_key()
		_show_at(spot_over((beside["who"] as Npc).figure(), prompt_label.size, _hero_drawn()))
		# Their mark back while a word rising there hides the plate.
		(beside["who"] as Npc).prompted = prompt_label.visible
		return
	if world.companion != null and target == world.companion.figure():
		# Over Bram where he sits, as over a villager, whatever cell is faced.
		_fresh_key()
		_show_at(spot_over(target, prompt_label.size, _hero_drawn()))
	elif target.has_area():
		# A feature's within reach beside the faced cell (the King's things):
		# the cap over it, not over the cell.
		_show_prompt(target, cell if kind != &"" or target.intersects(pixels(Rect2i(cell, Vector2i.ONE))) else Packs.cell_of(target.get_center()))
	elif HorseFeature.at_hand(world):
		_fresh_key(" " + Text.t("Ride") if Horseback.lent(GameState) else "")
		_show_at(spot_over(Tomorrow.of(world).figure(), prompt_label.size, _hero_drawn()))
	elif world.pet != null and world.pet.faced() and world.pet.in_reach():
		_fresh_key(" " + Text.t("Ride") if Ride.carries(world.pet) else "")
		_show_at(spot_over(world.pet.figure(), prompt_label.size, _hero_drawn()))
	else:
		prompt_label.visible = false


## The hero as drawn, a villager's width (their figure's).
func _hero_drawn() -> Rect2:
	if world.player.mount != null:
		return world.player.mount.figure().grow_side(SIDE_TOP, Tomorrow.HIPS + HAT)
	return Rect2(world.player.global_position + Vector2(-Npc.FIGURE_WIDE / 2.0, Hud.HERO_BODY.position.y), Vector2(Npc.FIGURE_WIDE, Hud.HERO_BODY.size.y))


## What E meets facing `cell`, `kind` of it (Things.takes), as the pixels it's
## drawn in, for the prompt to stand over; an empty rect for nothing. With
## none of the core's, what a feature put there.
func _prompt_target(cell: Vector2i, kind: StringName) -> Rect2:
	if kind != &"":
		return interaction.things.cap_over(kind, cell)
	for feature in Features.all():
		var target: Variant = feature.prompt_at(world, cell)
		if target != null:
			return target
	return Rect2()


## Where the prompt `size` big stands: over the middle of `target`, the pixels
## what E meets is drawn in, its point PROMPT_CLEAR off, in their mark's place
## (Npc.prompted). It has no other side to go to (it leapt about a villager as
## the hero walked round them): where the `hero` stands in the way, it stands
## over their head instead, in the same column.
static func spot_over(target: Rect2, size: Vector2, hero := Rect2()) -> Vector2:
	var spot := Vector2(target.get_center().x - size.x / 2.0, target.position.y - PROMPT_CLEAR - size.y)
	if hero.has_area() and Rect2(spot, size).grow(1.0).intersects(hero.grow_individual(-GRAZES, 0.0, -GRAZES, 0.0)):
		spot.y = hero.position.y - HAT - size.y
	return spot.snappedf(PromptTag.PIXEL)


## The same over the faced `cell`'s column of `target` (a long table's).
static func prompt_spot(target: Rect2, cell: Vector2i, size: Vector2, hero := Rect2()) -> Vector2:
	return spot_over(Rect2(cell.x * MapView.TILE, target.position.y, MapView.TILE, target.size.y), size, hero)


## The villager E's plate stands on, or none: their mark waits meanwhile
## (the report's prompt= names them).
var capped: Npc


func _prompt_on(who: Variant) -> void:
	if is_instance_valid(capped) and capped != who:
		capped.prompted = false
	capped = who
	if who != null:
		(who as Npc).prompted = true


## Where the well's prompt stands: the well wears it in the
## middle of its roof, the cells of `target` above its rim, from every side
## (over it stood three cells from a hero below); a well of one cell as
## anything else (prompt_spot).
static func well_spot(target: Rect2, cell: Vector2i, size: Vector2, hero := Rect2()) -> Vector2:
	if target.size.y <= MapView.TILE:
		return prompt_spot(target, cell, size, hero)
	return (Vector2(target.get_center().x, target.position.y + (target.size.y - MapView.TILE) / 2.0) - size / 2.0).round()


## `cells` in the world's pixels.
static func pixels(cells: Rect2i) -> Rect2:
	return Rect2(Vector2(cells.position * MapView.TILE), Vector2(cells.size * MapView.TILE))


## The prompt over `target` (prompt_spot); the key read fresh (it may have
## been rebound).
func _show_prompt(target: Rect2, cell: Vector2i, well := false) -> void:
	_fresh_key()
	var spot := well_spot(target, cell, prompt_label.size, _hero_drawn()) if well else prompt_spot(target, cell, prompt_label.size, _hero_drawn())
	# Hung under a door's plate that names the place (a signpost's hid it whole).
	if world.hud != null and world.hud.behind_plate(Rect2(spot, prompt_label.size)):
		spot.y = world.hud.plate_foot() + PROMPT_CLEAR
	_show_at(spot)


## The key, and a word after it for what is no plain matter (getting on a dragon).
var _word := ""


func _fresh_key(word := "") -> void:
	if prompt_label is PromptTag and (not prompt_label.visible or word != _word):
		_word = word
		(prompt_label as PromptTag).show_key(_interact_key() + word)


## The prompt at `spot`, and still there: what E meets next has it in a short
## slide, never a jump (it bobbed, and leapt from side to side as the hero
## turned). It waits while anything rises through where it stands (a catch
## read "Sm[E] Pike").
func _show_at(spot: Vector2) -> void:
	# A pixel round it, so that a word stopping at its edge doesn't blink it.
	var stands := Rect2(spot, prompt_label.size * prompt_label.scale).grow(1.0)
	var shown := not world.fx.shown().any(func(word: Rect2) -> bool: return word.intersects(stands))
	var from := prompt_label.position + _slide - spot
	var slides := shown and prompt_label.visible and not GameState.settings.reduce_motion and from.length() < MapView.TILE * 3.0
	if shown and not prompt_label.visible and not GameState.settings.reduce_motion:
		from = DIPS
		slides = true
	_slide = from * exp(-SLIDES * _beat) if slides else Vector2.ZERO
	_over.offset = _slide.snappedf(PromptTag.PIXEL)
	if not prompt_label.visible:
		prompt_label.modulate.a = 0.0
	prompt_label.modulate.a = move_toward(prompt_label.modulate.a, 1.0, SHOWS * _beat)
	prompt_label.position = spot
	prompt_label.visible = shown


func _interact_key() -> String:
	return Controls.key_label(Controls.key_for("interact", GameState.settings.bindings))

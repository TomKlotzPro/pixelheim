class_name Prompt
extends Node
## areas: town rooms trade story quest gathering
## The cap over whatever E would meet: the interact key as a keycap,
## or "!" on a phone, which has its Use button. It asks what E asks, in E's
## order (Interaction.interact): the water beside the hero, Things' rows, what
## a feature put there, then the villager beside; and it stands clear of what
## it's for, of the hero and of the HUD's words.

## How far the prompt's foot stands over what it's for.
const PROMPT_CLEAR := 2.0
## How fast it slides to what E meets next, and shows, a second.
const SLIDES := 20.0
const SHOWS := 10.0

var interaction: Interaction
var world: World:
	get:
		return interaction.world
## The cap itself, hidden until there's something to meet; and what it still
## has to slide to be there (its layer's offset).
var prompt_label: Control
var _over := CanvasLayer.new()
var _slide := Vector2.ZERO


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
		prompt_label = UiStyle.world_keycap(_interact_key())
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


## What the cap stands over ([what E takes faced, the pixels it's drawn in]),
## kept LOOK_TICKS while the hero stands facing the same way: every feature
## and the day's post are asked for it, a quarter of the frame at sixty times
## a second.
const LOOK_TICKS := 6
var _look := []
var _look_from := []
var _look_until := 0


func _look_ahead(faced: Vector2i) -> Array:
	var from := [world.map, world.player_cell, faced]
	if from != _look_from or Engine.get_physics_frames() >= _look_until:
		var kind := interaction.things.takes(faced)
		_look = [kind, _prompt_target(faced, kind)]
		_look_from = from
		_look_until = Engine.get_physics_frames() + LOOK_TICKS
	return _look


## E pressed: what it did shows at once.
func look_again() -> void:
	_look_from = []


## The one interaction-prompt rule (interactionPrompt.ts): on the Night of
## Ash's fires, the well or a burning home beside the hero, over all of the
## well or the burning cell (the Night of Bells' embers likewise); then what
## E takes faced, off E's own list (Things.takes), what a feature put there
## (Feature.prompt_at), and only then a villager beside the hero,
## whom E reaches last; the prompt floats over them.
func update_prompt() -> void:
	var water := interaction.water_beside()
	# The well with the bucket full has no more to give (its prompt stayed).
	if not water.is_empty() and not (water["ruin"] < 0 and interaction.bucket_full()):
		_prompt_on(null)
		_show_prompt(pixels(interaction.well_cells() if water["ruin"] < 0 else Rect2i(water["cell"], Vector2i.ONE)), water["cell"], water["ruin"] < 0)
		return
	var faced := interaction.facing_cell()
	var ahead := _look_ahead(faced)
	var kind: StringName = ahead[0]
	var target: Rect2 = ahead[1]
	# Something E takes wearing no cap (a board on the Night of Ash) still
	# keeps E off the folk: no cap at all then.
	var beside: Dictionary = {} if kind != &"" or target.has_area() else world.folk.beside()
	_prompt_on(beside.get("who"))
	if not beside.is_empty():
		# By the one standing there, not their cell (folk_spot).
		_fresh_key()
		var npc := beside["who"] as Npc
		var west := world.map.covered.has(npc.cell + Vector2i.RIGHT) and not world.map.covered.has(npc.cell + Vector2i.LEFT)
		_show_at(folk_spot(npc.figure(), prompt_label.size, beside["side"] == Vector2i.DOWN, _hero_drawn(), west))
		# Their mark back while a word rising there hides the plate.
		(beside["who"] as Npc).prompted = prompt_label.visible
		return
	if world.companion != null and target == world.companion.figure():
		# Over Bram where he sits, as over a villager, whatever cell is faced.
		_fresh_key()
		_show_at(folk_spot(target, prompt_label.size, false, _hero_drawn()))
	elif target.has_area():
		# A feature's within reach beside the faced cell (the King's things):
		# the cap over it, not over the cell.
		_show_prompt(target, faced if kind != &"" or target.intersects(pixels(Rect2i(faced, Vector2i.ONE))) else Packs.cell_of(target.get_center()))
	else:
		prompt_label.visible = false


## The hero as drawn, a villager's width (their figure's).
func _hero_drawn() -> Rect2:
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


## Where the prompt `size` big stands so it never hides what it's for:
## over the faced `cell`'s column, its foot PROMPT_CLEAR pixels
## above the top of `target`, the pixels what E meets is drawn in. Facing
## down (`below`), the hero stands right there (it covered them
## whole), so its head is PROMPT_CLEAR under the target's foot instead.
static func prompt_spot(target: Rect2, cell: Vector2i, size: Vector2, below := false) -> Vector2:
	var y := target.end.y + PROMPT_CLEAR if below else target.position.y - PROMPT_CLEAR - size.y
	return Vector2(cell.x * MapView.TILE + roundf((MapView.TILE - size.x) / 2.0), y)


## Where the prompt `size` big stands for a villager drawn in `figure`:
## over their head, PROMPT_CLEAR off, in their mark's place
## (Npc.prompted; over their cell it covered their head). With the hero in
## the cell `above` them the hero has that place, and under their feet the
## plate belonged to the ground (Sela's; Bram's on the fence behind him):
## it stands at their side, head high. Never on the `hero` drawn there
## (Bram, a step from the cell under the hero's and still drawn
## beside them, had the plate at his side, over the hero whole): the other
## of the two places then. Their side is the west one when something stands
## east of them (by a wayside pedlar's handcart, it read as « press
## E on the cart »).
static func folk_spot(figure: Rect2, size: Vector2, above: bool, hero := Rect2(), west := false) -> Vector2:
	var side := Vector2(figure.position.x - PROMPT_CLEAR - size.x if west else figure.end.x + PROMPT_CLEAR, figure.position.y).round()
	var over := Vector2(figure.get_center().x - size.x / 2.0, figure.position.y - PROMPT_CLEAR - size.y).round()
	var first := side if above else over
	if hero.has_area() and Rect2(first, size).grow(1.0).intersects(hero):
		return over if above else side
	return first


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
## (over it stood three cells from a hero below, and under it, facing down,
## on bare ground two cells from the hero); a well of one cell as anything
## else (prompt_spot).
static func well_spot(target: Rect2, cell: Vector2i, size: Vector2, below := false) -> Vector2:
	if target.size.y <= MapView.TILE:
		return prompt_spot(target, cell, size, below)
	return (Vector2(target.get_center().x, target.position.y + (target.size.y - MapView.TILE) / 2.0) - size / 2.0).round()


## `cells` in the world's pixels.
static func pixels(cells: Rect2i) -> Rect2:
	return Rect2(Vector2(cells.position * MapView.TILE), Vector2(cells.size * MapView.TILE))


## The prompt over `target` (prompt_spot); the key read fresh (it may have
## been rebound).
func _show_prompt(target: Rect2, cell: Vector2i, well := false) -> void:
	_fresh_key()
	var below: bool = cell.y > world.player_cell.y
	var spot := well_spot(target, cell, prompt_label.size, below) if well else prompt_spot(target, cell, prompt_label.size, below)
	# Under the target, at a map's south edge, is under the HUD's words; over
	# it, behind a door's plate (a signpost's hid it whole, and over
	# its sign the house door's would). At its side then, away from a villager
	# at the hero's right.
	if world.hud != null and (under_words(spot, prompt_label.size, world.hud.words_top_in_world()) if below else world.hud.behind_plate(Rect2(spot, prompt_label.size))):
		spot = side_spot(target, prompt_label.size, world.folk.beside().get("side") == Vector2i.RIGHT)
	_show_at(spot)


## Whether the prompt `size` big at `spot` would stand in the HUD's words,
## which begin at `top` in the world (at Saltmere's jetty head,
## the camera held at the map's south edge, the fishing spot's cap stood
## behind the Next line, only its rim showing): its foot under their top.
static func under_words(spot: Vector2, size: Vector2, top: float) -> bool:
	return spot.y + size.y + 1.0 > top


## Where the prompt stands then: at the side of `target`, PROMPT_CLEAR off,
## half way up it, as it stands by a villager the hero is above (folk_spot);
## the east side, or the `west` one (east, it stood on Ana's mark).
static func side_spot(target: Rect2, size: Vector2, west := false) -> Vector2:
	var x := target.position.x - PROMPT_CLEAR - size.x if west else target.end.x + PROMPT_CLEAR
	return Vector2(x, target.get_center().y - size.y / 2.0).round()


func _fresh_key() -> void:
	if prompt_label is Keycap and not prompt_label.visible:
		(prompt_label as Keycap).show_key(_interact_key())
		prompt_label.reset_size()


## The prompt at `spot`, and still there: what E meets next has it in a short
## slide, never a jump (it bobbed, and leapt from side to side as the hero
## turned). It waits while anything rises through where it stands (a catch
## read "Sm[E] Pike").
func _show_at(spot: Vector2) -> void:
	# A pixel round it, so that a word stopping at its edge doesn't blink it.
	var stands := Rect2(spot, prompt_label.size).grow(1.0)
	var shown := not world.fx.shown().any(func(word: Rect2) -> bool: return word.intersects(stands))
	var beat := get_physics_process_delta_time()
	var from := prompt_label.position + _slide - spot
	var slides := shown and prompt_label.visible and not GameState.settings.reduce_motion and from.length() < MapView.TILE * 3.0
	_slide = from * exp(-SLIDES * beat) if slides else Vector2.ZERO
	_over.offset = _slide.round()
	if not prompt_label.visible:
		prompt_label.modulate.a = 0.0
	prompt_label.modulate.a = move_toward(prompt_label.modulate.a, 1.0, SHOWS * beat)
	prompt_label.position = spot
	prompt_label.visible = shown


func _interact_key() -> String:
	return Controls.key_label(Controls.key_for("interact", GameState.settings.bindings))

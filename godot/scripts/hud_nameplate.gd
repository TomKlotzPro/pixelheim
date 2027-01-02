class_name HudNameplate
extends PanelContainer
## areas: screen
## The nameplate over the signed door the hero walks up to (ShopSign), or
## over a way out: the place's name and who keeps it.

var hud: Hud
## The door it names, (-1, -1) for none.
var nameplate_door := Vector2i(-1, -1)
## How far over its door's cell the nameplate stands, in world pixels: over
## a sign's board, or just over a way out (an entry's `over`).
var nameplate_over := 0.0
var nameplate_under := false
var _title: Label
var _keeper: Label
## How long the nameplate takes to fade in or out, in seconds.
const PLATE_FADE_S := 0.15
## The least between a door's plate and the canvas's edge.
const PLATE_EDGE := 8.0


func _init() -> void:
	add_theme_stylebox_override("panel", UiStyle.window(8))
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", 0)
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(lines)
	_title = UiStyle.strong("", 16, UiStyle.LAMP)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lines.add_child(_title)
	_keeper = UiStyle.label("", 12, UiStyle.INK)
	_keeper.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lines.add_child(_keeper)


## The nameplate of the sign the hero stands near (two tiles or so): the
## place's name and who keeps it, over the board, in the UI's window style.
## None in a fight: a bell's hid the hero, the inn's the dragon's health; and
## none in the air, where no door is theirs.
func update_nameplate() -> void:
	const TILE := MapView.TILE
	var near := {}
	var best := 2.6 * TILE
	for entry: Dictionary in ([] if hud.world.foes.in_fight() or hud.world.player.aloft or hud.world.messages.chasing() else hud.world.view.door_signs):
		if entry.get("hushed", false):
			continue
		var at := Vector2(entry["door"] * TILE) + Vector2(TILE / 2.0, TILE / 2.0)
		var distance: float = hud.world.player.position.distance_to(at)
		if distance < best:
			best = distance
			near = entry
	if near.is_empty():
		if visible and nameplate_door != Vector2i(-1, -1):
			nameplate_door = Vector2i(-1, -1)
			var fade := create_tween()
			fade.tween_property(self, "modulate:a", 0.0, PLATE_FADE_S)
			fade.tween_callback(hide)
		return
	if near["door"] != nameplate_door or near["name"] != _title.text:
		nameplate_door = near["door"]
		nameplate_over = float(near.get("over", TILE))
		# Come at from above (a stair down, the way out risen before the
		# hero), it hangs under: over the door, it hid who stood there.
		nameplate_under = near.get("node") == null and hud.world.player.position.y < nameplate_door.y * TILE
		_title.text = near["name"]
		_keeper.text = near["about"]
		_keeper.visible = near["about"] != ""
		reset_size()
		show()
		modulate.a = 0.0
	# Over the board, wherever the camera has the door on screen.
	var top := Vector2(nameplate_door.x * TILE + TILE / 2.0, (nameplate_door.y + 1.25) * TILE if nameplate_under else nameplate_door.y * TILE - nameplate_over)
	var canvas := get_viewport().get_canvas_transform()
	var screen := canvas * top + Vector2(0, size.y if nameplate_under else 0.0)
	# A hanging sign's half width on the screen (its bracket's); a signpost,
	# a hut and a way out have no board to keep clear of.
	var board := ShopSign.WIDE / 2.0 * canvas.get_scale().x if near.get("node") != null else 0.0
	var view := get_viewport().get_visible_rect().size
	# From the screen to the layout, which stands in from the edges of a phone's
	# or a tablet's (the plate stood as far off its door).
	position = plate_spot(screen, size, view, board) - hud.root.offset
	# Under the Next line, never on it.
	if get_rect().intersects(hud.next_rect()):
		position = plate_spot(screen, size, view, board, hud.next_rect().end.y + hud.root.offset.y + Hud.LINE_GAP) - hud.root.offset
	# Faded in, and out again while what rises over the world is behind it
	# (the Hollow King's « +219 XP » and his crown's row went up
	# behind the way out's plate): a win reads once, the plate stays.
	var rect := get_global_rect()
	var behind := hud.world.fx != null and hud.world.fx.shown().any(func(risen: Rect2) -> bool: return hud.to_screen(risen).intersects(rect))
	# And under the place's own card, come out of a door by the village's name.
	behind = behind or (is_instance_valid(hud.cards.place_card) and hud.cards.place_card.get_global_rect().intersects(rect))
	var alpha := 0.0 if behind else 1.0
	modulate.a = alpha if GameState.settings.reduce_motion else move_toward(modulate.a, alpha, get_process_delta_time() / PLATE_FADE_S)


## The nameplate gone at once, with the place its door was in.
func drop_nameplate() -> void:
	nameplate_door = Vector2i(-1, -1)
	hide()


## Where a door's plate stands: its foot's middle on `foot`, and the whole of
## it `PLATE_EDGE` inside a `view`-sized canvas (under a door near
## the top of the screen the plate's first line was cut by the edge).
## Pushed down by the top edge it would lie over the sign it names
## (the Inn's two lines covered its bracket and the top of its board): it
## stands beside the sign then, `board` (the sign's half width) off the
## door's middle, to the east unless only the west has room. `top` is how
## high it may stand: lower where the Next line is over it.
static func plate_spot(foot: Vector2, plate: Vector2, view: Vector2, board := 0.0, top := PLATE_EDGE) -> Vector2:
	var spot := (foot - Vector2(plate.x / 2.0, plate.y)).round()
	if spot.y < top and board > 0.0:
		spot.x = roundf(foot.x + board)
		if spot.x + plate.x + PLATE_EDGE > view.x:
			spot.x = roundf(foot.x - board - plate.x)
	return Vector2(clampf(spot.x, PLATE_EDGE, maxf(PLATE_EDGE, view.x - plate.x - PLATE_EDGE)), clampf(spot.y, top, maxf(top, view.y - plate.y - PLATE_EDGE)))

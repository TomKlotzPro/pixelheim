extends Feature
## areas: field town
## The red kite up the small oak by the Reach's road (Landmarks). E at its foot has
## it down; Nell, whose name is on its tail, has a word for whoever brings it home
## (npcs.json, her `once`), and from then on flies it over the square on dry
## afternoons with a wind. Nothing asks for it: whoever looks up finds out.

const NELL := "kid_nell"
## Nell has had her word about it; and it has been counted among the hero's thanks.
const BACK := "said:kite_nell"
const COUNTED := "kite_counted"
## The afternoon, in minutes of the day, and one day in so many with no wind.
const HOURS := Vector2i(13 * 60, 18 * 60)
const CALM := 3
## Her hand, from her middle, and the kite's pictures a second.
const HAND := Vector2(5, 0)
const PULLS := 4.0
## How long it takes from the branch to the hero.
const FALLS := 0.8

var _up: AnimatedSprite2D


func prompt_at(world: World, cell: Vector2i) -> Variant:
	return null if _tree(world, cell).is_empty() else Rect2(cell * MapView.TILE, Vector2.ONE * MapView.TILE)


func interact(world: World, cell: Vector2i) -> bool:
	var tree := _tree(world, cell)
	if tree.is_empty():
		return false
	var foot: Vector2 = tree["foot"]
	GameState.mark_seen(Landmarks.KITE_DOWN)
	for stood in world.get_tree().get_nodes_in_group(Landmarks.KITE_TREE):
		stood.queue_free()
	Landmarks.stand_kite_tree(world.view, foot)
	world.fx.dust(foot)
	Sound.play("pickup")
	if not GameState.settings.reduce_motion:
		var kite := WorldArt.sprite("things", "kite")
		kite.position = foot - Vector2(0, 20)
		kite.z_index = 8
		world.actors.add_child(kite)
		var falls := kite.create_tween()
		falls.tween_property(kite, "position", world.player.position + Vector2(0, 8), FALLS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		falls.parallel().tween_property(kite, "rotation", 0.4, FALLS).set_trans(Tween.TRANS_SINE)
		falls.tween_property(kite, "modulate:a", 0.0, 0.3)
		falls.tween_callback(kite.queue_free)
	world.messages.flash(Text.t("A red kite, mended once before. On its tail, in very careful letters: Nell."))
	return true


## The tree on `cell` while the kite is up it, {} for none.
static func _tree(world: World, cell: Vector2i) -> Dictionary:
	if GameState.has_seen(Landmarks.KITE_DOWN) or not world.view.has_meta("landmarks"):
		return {}
	for one: Dictionary in world.view.get_meta("landmarks")["stand"]:
		if one["piece"] == Landmarks.KITE_TREE and one["cell"] == cell:
			return one
	return {}


## Whether it is up at `steps`.
static func flies(steps: float) -> bool:
	var minute := DayNight.minute_of(steps)
	return GameState.has_seen(BACK) and minute >= HOURS.x and minute < HOURS.y and Gathering.day_of(steps) % CALM != 0 and not Weather.shut(steps)


## Up from her hand, it goes where she goes.
func every_second(world: World) -> void:
	if GameState.has_seen(BACK) and not GameState.has_seen(COUNTED):
		GameState.mark_seen(COUNTED)
		Thanks.give("want", GameState)
	var flying := world.map.id == "town" and flies(GameState.world.steps)
	if is_instance_valid(_up):
		if not flying:
			_up.queue_free()
		return
	if not flying:
		return
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if villager.data["id"] != NELL or not villager.visible:
			continue
		_up = AnimatedSprite2D.new()
		_up.sprite_frames = WorldArt.frames("year", "year_kite", PULLS)
		_up.centered = false
		_up.offset = -WorldArt.foot("year", "year_kite")
		_up.position = HAND
		villager.add_child(_up)
		if not GameState.settings.reduce_motion:
			_up.play()
		return


@warning_ignore("unused_parameter")
func field_kite(report: HarnessReport) -> String:
	if is_instance_valid(_up) and not _up.is_queued_for_deletion():
		return "flying"
	return "back" if GameState.has_seen(BACK) else "down" if GameState.has_seen(Landmarks.KITE_DOWN) else ""

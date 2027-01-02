extends Feature
## areas: travel field night +saltmere* +mirefen* +greyhold* +overworld* +blackiron*
## The pieces heard where they stand (PIX-585: v0.420's jetty at Saltmere,
## its cloth in the wind and the burnt steads were silent): by night
## the sea against the jetty's piles and the moored boats' creak, cloth
## flapping in the wind, louder as it rises, the faint crackle of a stead's
## ember close by, the birds or the crickets of a cave's garden, and at
## Blackiron the great wheel, that groans as it turns, the ore cart on its
## rails and the furnace, day and night. Each is its event's loop from the packs
## (Sound.near: audio.json's "near", its reach in cells) on a positional
## player at the nearest such piece within reach, panned and fading with
## the distance from the hero (the Player's AudioListener2D, PIX-593), in
## Sound.NEAR_GROUP; quiet with Reduce motion where the motion is gone (a
## sea lying still at the piles, a boat still on it, cloth hanging in no
## wind). And the report's heard=, ears= and footstep= (the planks of a jetty, a bridge
## or a boardwalk: Sound.step_for), its rows beside this script and its
## flows in tools/flows.d/near_sounds.txt.

## What is heard, in audio.json's "near"'s order.
const KINDS: Array[String] = ["piles", "boats", "cloth", "cinders", "garden_day", "garden_night", "wheel", "cart", "furnace"]
## Cloth in the everyday wind, under its level in a gale's (wind 1 +
## Weather.STORM_WIND, its family's level): a flutter, never a loop that
## covers the place.
const CLOTH_CALM_DB := -8.0
## A loop's fade in and out, as the place's bed's (Sound.set_bed).
const FADE_IN_S := Sound.FADE_S * 3
const FADE_OUT_S := Sound.FADE_S * 2
const SILENT_DB := -40.0


func every_second(world: World) -> void:
	listen(world)


## Each kind's loop on at the nearest of its pieces within its reach of
## the hero while it is heard (`level_of`), else faded out.
static func listen(world: World) -> void:
	var view := world.view
	if view == null or view.stand == null or world.player == null:
		return
	var hero := view.stand.to_local(world.player.global_position)
	for kind: String in KINDS:
		var player := view.stand.get_node_or_null(NodePath("near_" + kind)) as AudioStreamPlayer2D
		var sound := Sound.near(kind)
		var db: Variant = level_of(world, kind)
		var at: Variant = null
		if db != null and not sound.is_empty():
			at = nearest(spots(view, kind), hero, float(sound["reach"]) * MapView.TILE)
		if at == null:
			if player != null:
				_turn(player, false, SILENT_DB)
			continue
		if player == null:
			player = AudioStreamPlayer2D.new()
			player.name = "near_" + kind
			player.add_to_group(Sound.NEAR_GROUP)
			# Heard under the menus as the place's bed is.
			player.process_mode = Node.PROCESS_MODE_ALWAYS
			player.stream = sound["stream"]
			player.pitch_scale = sound["pitch"]
			player.bus = sound["bus"]
			player.max_distance = float(sound["reach"]) * MapView.TILE
			view.stand.add_child(player)
		player.position = at
		_turn(player, true, float(sound["db"]) + float(db))


## How loud `kind` is heard now over its family's level, or null where it
## isn't: the sea and the boats by night, both quiet with Reduce motion
## (the water lies still then, and the boats on it, SettlementsLayer:
## PIX-593, the sea was still heard lapping at the piles), cloth in the
## wind the shaders read (none with Reduce motion), rising to a gale's,
## the cinders by night. Never before the title has been left.
static func level_of(world: World, kind: String) -> Variant:
	if not GameState.title_seen and not HarnessFlags.given().has("--screenshot"):
		return null
	var night := DayNight.is_night(GameState.world.steps)
	match kind:
		"cinders", "garden_night":
			return 0.0 if night else null
		"garden_day":
			return 0.0 if not night else null
		"piles", "boats":
			return 0.0 if night and not GameState.settings.reduce_motion else null
		"cloth":
			var wind := world.lights.wind if world.lights != null else 0.0
			if wind <= 0.0:
				return null
			return lerpf(CLOTH_CALM_DB, 0.0, clampf((wind - 1.0) / Weather.STORM_WIND, 0.0, 1.0))
		"wheel":
			var wheel := PitShift.of(world.view) as GreatWheel
			return 0.0 if wheel != null and wheel.at_pace() else null
		"cart":
			var cart := PitShift.of(world.view, PitShift.CART) as PitCart
			return 0.0 if cart != null and cart.rolls else null
		"furnace":
			return 0.0
	return null


## Where `kind`'s pieces stand on `view`, in its own pixels: the jetty's
## piles (Jetty), its moored boats' hulls, every cloth hung in the wind
## (MapLayer.sway's "hung": a line's wash, a net, a banner, a tent's flap)
## each burnt stead's ember under its beam (AshRuins), a cave's garden
## (RoofGarden: the birds come down to it), the great wheel's winding house and
## the furnace's mouth (Ironworks).
## Found once a view, as it was built; the ore cart, wherever it has got to.
static func spots(view: MapView, kind: String) -> Array[Vector2]:
	if kind == "cart":
		return [(PitShift.of(view, PitShift.CART) as PitCart).position]
	var found: Dictionary = view.get_meta("near_spots", {})
	if found.has(kind):
		return found[kind]
	var out: Array[Vector2] = []
	match kind:
		"piles":
			var piles: Array = view.get_meta("jetty", {}).get("piles", [])
			for at: Vector2i in piles:
				out.append(Vector2(at) + Vector2(Jetty.PILE_SIZE) / 2.0)
		"boats":
			for boat: Dictionary in Jetty.boats_of(view):
				var hull: Vector2i = boat["at"]
				out.append(Vector2(hull) + Vector2(int(boat["wide"]) * MapView.TILE, MapView.TILE) / 2.0)
		"cloth":
			for node: Node in view.stand.find_children("*", "", true, false):
				var sprite := node as Sprite2D
				if sprite != null and MapLayer.sways(sprite) and (sprite.material as ShaderMaterial).get_shader_parameter("hung") == true:
					out.append(view.stand.to_local(sprite.to_global(sprite.get_rect().get_center())))
		"cinders":
			for piece: Dictionary in view.get_meta("ash_ruins", {}).get("pieces", []):
				var cell: Vector2i = piece["cell"]
				if piece["kind"] == "beam" and not piece["mended"]:
					out.append(MapView.center(cell))
		"garden_day", "garden_night":
			if view.well.has("at"):
				var falls: Vector4 = view.well["at"]
				out.append(Vector2(falls.x, falls.y))
		"wheel":
			out.append(PitShift.FOOT)
		"furnace":
			if Ironworks.of(view) != null:
				out.append(Ironworks.point("flame"))
	found[kind] = out
	view.set_meta("near_spots", found)
	return out


## The spot nearest `hero` within `reach` pixels, or null.
static func nearest(among: Array[Vector2], hero: Vector2, reach: float) -> Variant:
	var best: Variant = null
	var best_distance := reach
	for at: Vector2 in among:
		var distance := at.distance_to(hero)
		if distance < best_distance:
			best = at
			best_distance = distance
	return best


## `player` faded in to `level` dB (or kept there), or out and stopped.
static func _turn(player: AudioStreamPlayer2D, on: bool, level: float) -> void:
	var fade: Tween = player.get_meta("fade") if player.has_meta("fade") else null
	if on == bool(player.get_meta("on", false)):
		if on and (fade == null or not fade.is_running()):
			player.volume_db = level
		player.set_meta("level", level)
		return
	player.set_meta("on", on)
	player.set_meta("level", level)
	if fade != null:
		fade.kill()
	fade = player.create_tween()
	player.set_meta("fade", fade)
	if on:
		if not player.playing:
			player.volume_db = SILENT_DB
			player.play()
		fade.tween_property(player, "volume_db", level, FADE_IN_S)
	else:
		fade.tween_property(player, "volume_db", SILENT_DB, FADE_OUT_S)
		fade.tween_callback(player.stop)


# --- The report's fields, by name ---------------------------------------------

## Where what is heard fades from: the hero, whose AudioListener2D is the
## one listening (PIX-593), else the screen's centre.
func field_ears(report: HarnessReport) -> String:
	if field_heard(report) == "":
		return ""
	var ears := report.world.player.get_node_or_null(^"ears") as AudioListener2D
	return "hero" if ears != null and ears.is_current() else "screen"


## After a walk, the step the hero's last cell makes (World.step_at).
func field_footstep(report: HarnessReport) -> String:
	if not HarnessFlags.given().has("--walk"):
		return ""
	return report.world.step_at(report.world.player_cell)


## The pieces heard here now, each at its level over its family's: piles
## 0.0 boats 0.0, cloth -8.0 in the everyday wind.
func field_heard(report: HarnessReport) -> String:
	var world: World = report.world
	listen(world)
	if world.view == null or world.view.stand == null:
		return ""
	var out: Array[String] = []
	for kind: String in KINDS:
		var player := world.view.stand.get_node_or_null(NodePath("near_" + kind)) as AudioStreamPlayer2D
		if player != null and player.get_meta("on", false):
			# Plus nought: a gale's lerp lands a hair under 0, never "-0.0".
			out.append("%s %.1f" % [kind, snappedf(float(player.get_meta("level")), 0.1) + 0.0])
	return " ".join(out)

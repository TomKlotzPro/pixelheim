extends Feature
## areas: gathering
## A bite on the line (PIX-620): E on a fishing spot casts a FishingLine and
## E again pulls it, on the float's dip or not; in the harness `--fish`
## plays a cast through and the report's fishing= says how it went, their
## rows beside this script and their flows in tools/flows.d/fishing.txt.


## After the Post's, whose book shows a record.
func flags_after() -> String:
	return "--post"


## On a spot, facing its water, the E cap over the water (PIX-692: E takes
## it here, after the core's, so its cap is here too); with a line out, only
## once it is bitten.
func prompt_at(world: World, cell: Vector2i) -> Variant:
	if not _small_fry(world, cell):
		return null
	var line := FishingLine.of(world)
	if line != null and line.state == FishingLine.SITTING:
		return null
	return Rect2(Vector2(cell * MapView.TILE), Vector2.ONE * MapView.TILE)


## E on a spot, facing its water: a line out is pulled, else one is cast
## (or the spot, fished out, says so).
func interact(world: World, cell: Vector2i) -> bool:
	if not _small_fry(world, cell):
		return false
	var line := FishingLine.of(world)
	if line != null:
		line.pull()
		return true
	var spot := Gathering.fishing_spot_at(world.map.id, world.player_cell, world.interaction.facing_cell())
	if Gathering.fish_ready(GameState.world, spot["id"]):
		FishingLine.cast(world, spot)
	else:
		Sound.play("fish_nothing")
		world.messages.flash(GameState.spoils.fish(spot["id"])["message"])
	return true


## A spot, and none of the great ones in reach of it (features/trade_fishing): those have the line first.
static func _small_fry(world: World, cell: Vector2i) -> bool:
	return world.interaction.fishing_here() and (FishingLine.of(world) != null or not Angling.taught(GameState) or GreatSign.in_reach(world, cell) == null)


## `--fish land|early|late|sit|dip`: a cast from where the hero stands, by E
## as a player's; then E on the dip, E at once, or no E at all, each waited
## to its end; `sit` and `dip` hold the float sitting and dipped, for a
## shot.
func step_fish(h: Harness) -> void:
	var how := String(h.flags.value("--fish"))
	h.world.interaction.interact()
	var line := FishingLine.of(h.world)
	if line == null:
		h.report.note("fishing", "none")
		return
	line.ended.connect(func(ending: String) -> void: h.report.note("fishing", ending))
	# Held for a shot, the report says how the float shows it: by its bob
	# and its sinking, or still, by its colour alone (reduce motion).
	var shown := " still" if line.still else " bobbing"
	h.report.note("fishing", "sitting" + shown)
	if how in ["land", "dip"]:
		await line.dipped
		h.report.note("fishing", "dipped" + shown)
	if how in ["land", "early"]:
		h.world.interaction.interact()
	elif how == "late":
		await line.ended
	await h.get_tree().process_frame


# --- The report's fields, by name ---------------------------------------------

## How the cast went, then every record in the spots' order.
func field_fishing(report: HarnessReport) -> String:
	var said := report.noted("fishing")
	if said == "":
		return ""
	for spot: Dictionary in Bestiary.fishing_spots():
		var best: Dictionary = GameState.world.fish_records.get(spot["id"], {})
		if not best.is_empty():
			said += " %s:%s:%d" % [spot["id"], best["item"], best["size"]]
	if GameState.last_deed.get("kind", "") == "catch":
		said += " deed"
	# The records the courier's book shows on its open page.
	var leaf := report.world.find_child("book_page", true, false)
	if leaf != null:
		for line in leaf.get_children():
			if line.has_meta("fish_record"):
				said += " book:%s" % line.get_meta("fish_record")
	return said

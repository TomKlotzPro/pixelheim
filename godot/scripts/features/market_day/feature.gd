extends Feature
## areas: town trade +town-age*
## Market day in the world (PIX-619): the square drawn again when the day
## that brings the stalls or takes them begins with the hero in town,
## Barker Jory's cries by him, E at a stall's counter, and the
## report's market=. The rules are MarketDay's; Yards lays its stalls and
## Folk stands its keepers.

## The day the square was last drawn again for (every_second).
var _redrawn := -1


## The town drawn again round the hero when market day begins or ends there
## (as Lantern Night's stalls go up, LanternPass.watch), and the barker's
## cry while the hero is near enough to hear it.
func every_second(world: World) -> void:
	if world.map.id != "town":
		return
	var day := Gathering.day_of(GameState.world.steps)
	var open := MarketDay.open(GameState.progression, GameState.settlement, day)
	if open != _laid(world):
		# Once a day: a square that couldn't take its stalls isn't drawn again
		# every second.
		if _redrawn != day and Screen.holds() == 0:
			_redrawn = day
			if await world.hushed_build():
				world.go(world.load_map("town"), world.player_cell, Passage.REDRAW)
		return
	var cry := MarketDay.cry(int(GameClock.seconds())) if open and not DayNight.is_night(GameState.world.steps) else ""
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs") if cry != "" else []:
		if villager.data["id"] == "market_barker" and villager.cell.distance_to(world.player_cell) <= MarketDay.CRY_REACH:
			# In cream, not a gain's gold (PIX-639: gold on the sand square,
			# hardly read), by him where it keeps clear (MarketDay.cry_spot).
			var spot := MarketDay.cry_spot(WorldFx.ink_of(cry), villager.figure(), keep_clear(world, villager))
			world.fx.float_text(cry, Vector2(spot.x, spot.y), UiStyle.CREAM, true, null, spot.z)


## What the barker's cry keeps clear of (MarketDay.cry_spot): every other
## villager about and their mark, the hero (MarketDay.hero_clear), E's
## plate while it shows (PIX-680 review: over his head the cry hid it,
## Interaction._show_at, for its whole life by the hero talking to him),
## and the square's fountain (PIX-639: over it the cry could hardly be read).
static func keep_clear(world: World, barker: Npc) -> Array[Rect2]:
	var out: Array[Rect2] = [MarketDay.hero_clear(world.player.global_position)]
	var plate := world.interaction.prompt_label
	if plate.visible:
		# A pixel round it for its bob, as _show_at keeps it clear.
		out.append(Rect2(plate.position, plate.size).grow(1.0))
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if villager != barker and villager.visible and not villager.away:
			out.append(villager.marked() if villager.marked().has_area() else villager.figure())
	for prop: Dictionary in world.view.outdoor_props["props"]:
		if prop["kind"] == "fountain":
			for cell: Vector2i in prop["covers"]:
				out.append(Rect2(Vector2(cell * MapView.TILE), Vector2.ONE * MapView.TILE))
	return out


## The prompt over a stall's counter.
func prompt_at(world: World, cell: Vector2i) -> Variant:
	if _shop_on(world, cell) == "":
		return null
	return Rect2(Vector2(cell * MapView.TILE), Vector2.ONE * MapView.TILE).grow_side(SIDE_TOP, MapView.TILE / 2.0)


## E facing a stall's counter opens its keeper's shop, as E on the keeper
## does (Interaction's stall: the shop as if in its building, until the
## screen closes).
func interact(world: World, cell: Vector2i) -> bool:
	var shop := _shop_on(world, cell)
	if shop == "":
		return false
	GameState.trade.stall_shop = shop
	var screen := ShopScreen.new()
	screen.tree_exited.connect(func() -> void: GameState.trade.stall_shop = "")
	world.add_child(screen)
	return true


## The shop of the market stall drawn on `cell`, "" for none.
func _shop_on(world: World, cell: Vector2i) -> String:
	return MarketDay.shop_on(cell, GameState.town_tier()) if world.map.id == "town" and _laid(world) else ""


## Whether the town as drawn has the market's stalls out.
func _laid(world: World) -> bool:
	var pieces: Array = world.view.hamlet["pieces"]
	return pieces.any(func(piece: Dictionary) -> bool: return piece.get("market", false))


# --- The report's fields, by name ---------------------------------------------

func field_market(report: HarnessReport) -> String:
	if report.world.map == null or report.world.map.id != "town":
		return ""
	if not _laid(report.world):
		return "tomorrow" if MarketDay.open(GameState.progression, GameState.settlement, Gathering.day_of(GameState.world.steps) + 1) else ""
	var pieces: Array = report.world.view.hamlet["pieces"]
	var stalls := pieces.filter(func(piece: Dictionary) -> bool: return piece.get("market", false))
	var folk: Array = report.world.get_tree().get_nodes_in_group("npcs").filter(func(villager: Npc) -> bool: return String(villager.data["id"]).begins_with("market_"))
	return "stalls%d,folk%d" % [stalls.size(), folk.size()]

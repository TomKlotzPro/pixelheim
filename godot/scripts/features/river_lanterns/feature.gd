extends Feature
## areas: town night story +river-lantern*
## The lanterns on the village's river on a festival's evening (RiverNight,
## RiverLanterns): their map layer, the hero's own from the handcart on the
## bank, and the report's afloat=, its row beside this script and its flows in
## tools/flows.d/river_lanterns.txt. Who stands there says whose they are
## (crowd.json's crowd_river_*).


func layers() -> Dictionary[String, MapLayer]:
	return {"river_lanterns": RiverNight.new()}


func every_second(world: World) -> void:
	var here := RiverNight.of(world.view)
	if here == null:
		return
	here.light_cart()
	# One word of it a festival, wherever in the village the hero is.
	if RiverNight.now() > 0.0 and not GameState.settlement.festival.get("told", false):
		GameState.settlement.festival["told"] = true
		world.messages.log_here("Lanterns are going down the river.")


func prompt_at(world: World, cell: Vector2i) -> Variant:
	if not _left_for_hero(world, cell):
		return null
	return Rect2(RiverNight.cart_foot() - WorldArt.foot(RiverLantern.FAMILY, "handcart"), WorldArt.size(RiverLantern.FAMILY, "handcart"))


## One a festival: the hero's is on the river.
func interact(world: World, cell: Vector2i) -> bool:
	if not _left_for_hero(world, cell):
		return false
	GameState.settlement.festival.merge({"told": true, "laid": true}, true)
	RiverNight.of(world.view).lay()
	world.player.drawing.reach()
	Sound.play("lamp_lit")
	world.messages.log_here("You set a lantern on the river. It catches up with the others.")
	return true


static func _left_for_hero(world: World, cell: Vector2i) -> bool:
	return cell in RiverNight.cart() and RiverNight.of(world.view) != null \
			and RiverNight.now() > 0.0 and not GameState.settlement.festival.get("laid", false)


func field_afloat(report: HarnessReport) -> String:
	var here := RiverNight.of(report.world.view)
	return here.describe() if here != null else ""

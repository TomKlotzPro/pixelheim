extends Feature
## areas: rooms +town_house*
## The hero's throne, in the hall of their castle (Tom: "that I become king,
## with my court"): E sits them on it (ThroneSeat), E again is the next thing
## one thinks up there, and a step gets them up. Its flows are in
## tools/flows.d/throne.txt.

## Which thought comes next, the first again after the last.
var _thought := 0


func prompt_at(world: World, cell: Vector2i) -> Variant:
	if not _stands(world, cell) or ThroneSeat.taken(world) != null:
		return null
	return Rect2(ThroneSeat.foot(cell) - WorldArt.foot("furniture", "throne"), WorldArt.size("furniture", "throne"))


func interact(world: World, cell: Vector2i) -> bool:
	if not _stands(world, cell):
		return false
	if ThroneSeat.taken(world) == null:
		var seat := ThroneSeat.new()
		seat.hero = world.player
		seat.position = ThroneSeat.foot(cell) + Vector2.DOWN
		world.view.actors.add_child(seat)
	var thoughts := _thoughts()
	world.messages.flash(thoughts[_thought % thoughts.size()])
	_thought += 1
	return true


static func _stands(world: World, cell: Vector2i) -> bool:
	return world.map.id == RoomArt.HOME and RoomArt.placed(world.map.id + world.map.variant, "throne").has_point(cell)


static func _thoughts() -> Array[String]:
	return [
		Text.t("It's a chair. Taller than most, and yours."),
		Text.t("The crown itches a little. That'll be the spoon.") if GameState.has_seen(Crowning.CROWNED) else Text.t("Something's missing. Best sleep on it."),
		Text.t("Your feet don't touch the ground. Nobody needs to know."),
		Text.t("From up here you can see everything. Even the cheese Bram hid behind a pillar."),
		Text.t("The pigeon on the pillar is asleep. It has seen others come and go."),
		Text.t("Your old satchel hangs on the arm. There's still a letter in it."),
	]


# --- The report's fields, by name ---------------------------------------------

## In the castle: who is on the throne.
func field_throne(report: HarnessReport) -> String:
	var world := report.world
	if world.map == null or world.map.id != RoomArt.HOME or not RoomArt.placed(world.map.id + world.map.variant, "throne").has_area():
		return ""
	return "taken" if ThroneSeat.taken(world) != null and not world.player.sprite.visible else "empty"

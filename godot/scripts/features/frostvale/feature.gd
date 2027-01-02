extends Feature
## areas: travel field night +frostgate*
## The Frostgate under its lights (Frostvale): its map layer, the second its dog
## breathes by, and what E says of it all.

## How near the hero is when the dog opens an eye, in pixels.
const NEAR := 30.0

var _looked := false


func layers() -> Dictionary[String, MapLayer]:
	return {"frostvale": Frostvale.new()}


func every_second(world: World) -> void:
	var dog := Frostvale.dog(world.view)
	if dog == null:
		return
	Frostvale.answer(world.view, NorthernLights.now())
	# One eye, once, for whoever comes near; then she sleeps on.
	var near := dog.global_position.distance_to(world.player.global_position) < NEAR
	var frame := 2 if near and not _looked else Time.get_ticks_msec() / 1000 % 2
	_looked = near
	dog.texture = WorldArt.texture(Frostvale.FAMILY, "husky", frame)


func field_frostvale(report: HarnessReport) -> String:
	var signs := Frostvale.signs(report.world.view)
	return "signs %.2f dog %s" % [signs[0].modulate.a if signs[0].visible else 0.0, "looks" if _looked else "sleeps"] if not signs.is_empty() else ""


func prompt_at(world: World, cell: Vector2i) -> Variant:
	var box := Frostvale.box_at(cell) if world.map != null and world.map.id == Frostvale.MAP else Rect2()
	return box if box.has_area() else null


func interact(world: World, cell: Vector2i) -> bool:
	if prompt_at(world, cell) == null:
		return false
	world.messages.flash(_said(cell))
	return true


static func _said(cell: Vector2i) -> String:
	if (Frostvale.STANDS[1] as Rect2i).has_point(cell):
		return Text.t("She pulled all of this up here. She isn't pulling anything today.")
	if (Frostvale.STANDS[2] as Rect2i).has_point(cell):
		return Text.t("They have seen you. They have decided that they haven't.")
	if (Frostvale.STANDS[3] as Rect2i).has_point(cell):
		return Text.t("Older than the gate, and nobody knows what the rest of it is doing. Every winter the drivers bring it a scarf.")
	return Text.t("Nine drivers, one candle, and somebody who snores in two voices.")

class_name SitRide
extends SitFlight
## areas: travel night +overworld*
## Home on his back any day after the story (SitAgain): down off the mountain and over the
## forests to the village's gate, at whatever hour it is.

const SHORT: Array[Vector2] = [
	Vector2(48, 10), Vector2(60, 12), Vector2(74, 19), Vector2(79, 32), Vector2(70, 43), Vector2(58, 49), Vector2(48, 47),
]


static func off(on: World) -> void:
	await on.hushed_build(true)
	await on.go(on.load_map(Sit.PLACES[Sit.FLIGHT]), Vector2i(SHORT[0]), Passage.CUT)
	SitFeature.stand(on, SitRide.new())


func _goes() -> Array[Vector2]:
	return SHORT


func _sets_off() -> void:
	pass


func _arrives() -> void:
	await world.hushed_build(true)
	await world.go(world.load_map(Sit.PLACES[Sit.HOME]), SitFeature.STARTS[Sit.HOME], Passage.CUT)
	SitFeature.stand(world, SitDown.new())


func says() -> String:
	return "ride" + super().trim_prefix("flight")

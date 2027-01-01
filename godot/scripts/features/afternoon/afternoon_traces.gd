class_name AfternoonTraces
extends MapLayer
## areas: town story
## What the ruler's afternoons leave in the village for good (Afternoons'
## `trace`): a feather on a stick, a cheese by the kerb, a rope hung up.

const META := "afternoon_traces"


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id != "town":
		return
	slices.add("afternoon_traces", func() -> void:
		for ruling: String in Court.rulings(GameState.progression.story_seen):
			if GameState.has_seen(Afternoons.key(ruling)):
				put(view, ruling))


## The one of `ruling`, once.
static func put(view: MapView, ruling: String) -> void:
	var trace: Dictionary = Afternoons.about(ruling).get("trace", {})
	var laid: Dictionary = view.get_meta(META, {})
	if trace.is_empty() or laid.has(ruling) or view.data.id != "town":
		return
	laid[ruling] = true
	view.set_meta(META, laid)
	var foot := Vector2((float(trace["x"]) + 0.5) * TILE, (float(trace["y"]) + 1.0) * TILE - 2.0)
	var family := String(trace.get("family", "afternoon"))
	if family == "hen":
		var hen := FarmAnimals.stand(trace["piece"], "left")
		hen.play("sleep_left")
		hen.position = foot
		hen.add_to_group("decor")
		view.actors.add_child(hen)
		return
	var sprite := WorldArt.sprite(family, trace["piece"])
	sprite.texture = WorldArt.texture(family, trace["piece"], int(trace.get("frame", 0)))
	sprite.position = foot
	sprite.add_to_group("decor")
	view.actors.add_child(sprite)

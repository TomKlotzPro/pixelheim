class_name GooseLayer
extends MapLayer
## areas: rooms town
## The goose in her armchair, behind the little door (OneSide), and in Rook's back room
## the crate that isn't there any more once it is on the hero's back.

const BREATHES_FPS := 2.0


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id == OneSide.GOOSE:
		slices.add("goose", func() -> void: _sit(view))
	elif view.data.id == OneSide.BACK and (CrateRun.carried or not OneSide.crate_waits(GameState)):
		slices.add("goose", func() -> void: crate_gone(view))


static func _sit(view: MapView) -> void:
	var chair := RoomArt.standing(OneSide.GOOSE, "armchair")
	var goose := AnimatedSprite2D.new()
	goose.name = "goose"
	goose.sprite_frames = WorldArt.frames("afternoon", "goose_stand", BREATHES_FPS)
	goose.centered = false
	goose.offset = -WorldArt.foot("afternoon", "goose_stand")
	goose.position = chair["foot"] + Vector2(0, 1)
	# On its seat.
	goose.offset.y -= 9.0
	goose.flip_h = true
	goose.add_to_group("decor")
	goose.play()
	view.actors.add_child(goose)


static func crate_gone(view: MapView) -> void:
	for piece: Node in view.actors.get_children():
		if piece.is_in_group("decor") and (piece as Node2D).position == RoomArt.standing(OneSide.BACK, "crate")["foot"]:
			piece.queue_free()

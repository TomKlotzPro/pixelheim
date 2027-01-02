class_name HandsThings
extends MapLayer
## areas: town quest
## What lies ready for whoever lends a hand (HandJob's `lies`), where its work is.

## Its sprite's name among the actors, for a job that takes it up.
const NAMED := "hand_%s"


func build(view: MapView, slices: Slicer) -> void:
	slices.add("hands", func() -> void:
		for row: Dictionary in Hands.jobs():
			var at := spot(row["id"], view.data.id)
			if at == HandJob.NOWHERE or not Hands.there(row["id"], GameState):
				continue
			var piece: Array = load(Hands.JOBS % row["id"]).lies()
			if piece[1] == "":
				continue
			var sprite := WorldArt.sprite(piece[0], piece[1])
			sprite.name = NAMED % row["id"]
			sprite.position = Vector2((at.x + 0.5) * TILE, (at.y + 1.0) * TILE - 2.0)
			sprite.add_to_group("decor")
			view.actors.add_child(sprite))


## Where job `id` lies ready on `map`.
static func spot(id: String, map_id: String) -> Vector2i:
	return load(Hands.JOBS % id).spot(map_id) if Hands.job(id)["mapId"] == map_id and ResourceLoader.exists(Hands.JOBS % id) else HandJob.NOWHERE

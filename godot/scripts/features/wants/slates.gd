class_name Slates
extends MapLayer
## areas: trade town
## The slate by each place's counter (Slate), and the stand Old Pike sells his honey
## from.

const GROUP := "want_slate"


func build(view: MapView, slices: Slicer) -> void:
	slices.add("wants", func() -> void:
		if GameState.progression.prologue != Prologue.DONE:
			return
		for place in here(view.data.id):
			var slate := Slate.new()
			slate.place = place
			slate.add_to_group(GROUP)
			stand_on(view, slate, cell_of(place["slate"]), Vector2(float(place["slate"]["x"]), TILE - 1.0))
			block(view, cell_of(place["slate"]))
			if place.has("stand"):
				var at := cell_of(place["stand"])
				stand_on(view, WorldArt.sprite(Slate.ART, place["stand"]["look"]), at, Vector2(TILE, TILE - 1.0))
				for by in 2:
					block(view, at + Vector2i(by, 0)))


## The places whose slate hangs on `map_id` today: Tove's only while the market's
## stalls are out (MarketDay).
static func here(map_id: String) -> Array:
	return Wants.places().filter(func(place: Dictionary) -> bool:
		return place["slate"]["mapId"] == map_id and not Wants.lacks(place["id"], GameState).is_empty() \
			and (place["id"] != "crates" or MarketDay.open(GameState.progression, GameState.settlement, Gathering.day_of(GameState.world.steps))))


static func cell_of(spot: Dictionary) -> Vector2i:
	return Vector2i(int(spot["cell"][0]), int(spot["cell"][1]))

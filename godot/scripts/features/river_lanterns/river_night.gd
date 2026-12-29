class_name RiverNight
extends MapLayer
## areas: town night story +river-lantern*
## A festival's evening on the village's river: from dusk a lantern for every
## name of the Night of Ash goes down it (RiverLanterns), and the handcart they
## came in stands on the bank at the end of the street (town.json's festival,
## `handcart`), one left in it for the hero. That they set theirs down is the
## festival's to remember (SettlementState.festival's `laid`).

const MAP := "town"
## When the first is set down and when the last candle is out, in minutes of
## the day, and how many it takes them all.
const DUSK := 19 * 60 + 15
const LATE := 2 * 60
const TAKES := 30
const META := "river_lanterns"
const LAMP_REACH := 52.0


## The two cells the handcart stands across.
static func cart() -> Array[Vector2i]:
	var at: Dictionary = Town.festival("handcart")
	var cell := Vector2i(int(at["x"]), int(at["y"]))
	return [cell, cell + Vector2i.RIGHT]


## The middle of the handcart's foot, in the map's pixels.
static func cart_foot() -> Vector2:
	return Vector2(cart()[1] * TILE) + Vector2(0, TILE - 2)


## How many of them are lit at `steps`, a share of them all.
static func share(steps: float) -> float:
	var minute := DayNight.minute_of(steps)
	return clampf(float(minute - DUSK if minute >= DUSK else LATE - minute) / TAKES, 0.0, 1.0)


## The same now, none once the festival is over.
static func now() -> float:
	return share(GameState.world.steps) if GameState.holdings.festival_on() else 0.0


## The lanterns of `view`, null on any other day or map.
static func of(view: MapView) -> RiverLanterns:
	return view.get_meta(META) if view != null and view.has_meta(META) and is_instance_valid(view.get_meta(META)) else null


func plan(view: MapView, slices: Slicer) -> void:
	if view.data.id == MAP and GameState.holdings.festival_on():
		slices.add("plan_river_lanterns", func() -> void:
			for cell in cart():
				view.data.covered[cell] = true)


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id != MAP or not GameState.holdings.festival_on():
		return
	slices.add("river_lanterns", func() -> void:
		var handcart := WorldArt.sprite(RiverLantern.FAMILY, "handcart")
		handcart.position = cart_foot()
		handcart.material = see_through_material()
		handcart.add_to_group("decor")
		view.actors.add_child(handcart)
		for cell in cart():
			block(view, cell)
		cast(view, cart_foot(), 38, 26)
		var lanterns := RiverLanterns.new(view, handcart)
		view.actors.add_child(lanterns)
		view.set_meta(META, lanterns)
		lanterns.light_cart()
		if GameState.settlement.festival.get("laid", false):
			lanterns.lay(true))

class_name FeastLayer
extends MapLayer
## areas: rooms +town_house*
## The castle's hall laid for a banquet (FeastTable), as it is when the hero
## walks in: covers and candles by the hour, or everything served.


func build(view: MapView, slices: Slicer) -> void:
	if BanquetHall.is_laid(view.data.id, GameState):
		slices.add("feast", func() -> void: lay(view))


static func lay(view: MapView) -> FeastTable:
	var table := FeastTable.new()
	table.view = view
	table.menu = Banquet.laid(GameState)
	table.season = Almanac.season(Gathering.day_of(GameState.world.steps))
	view.actors.add_child(table)
	var minute := DayNight.minute_of(GameState.world.steps)
	if Banquet.on(GameState).is_empty():
		table.lay(minute)
	else:
		table.serve()
		table.linen("served")
		table.wear(minute)
	return table

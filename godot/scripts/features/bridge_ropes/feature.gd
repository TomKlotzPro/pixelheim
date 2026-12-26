extends Feature
## areas: town travel field
## The ropes of the bridges in the game: their map layer (BridgeRopes).


func layers() -> Dictionary[String, MapLayer]:
	return {"bridge_ropes": BridgeRopes.new()}

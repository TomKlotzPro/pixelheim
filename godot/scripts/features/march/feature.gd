extends Feature
## areas: travel story combat night +summit*
## The crown goes up the mountain.


func layers() -> Dictionary[String, MapLayer]:
	return {"summit": SummitLayer.new()}

extends Feature
## areas: town night +town-age*
## The burnt lawns round the village's ruins (ScorchedLawns).


func layers() -> Dictionary[String, MapLayer]:
	return {"scorched_lawns": ScorchedLawns.new()}

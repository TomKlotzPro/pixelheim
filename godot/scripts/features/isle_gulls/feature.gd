extends Feature
## areas: travel


func layers() -> Dictionary[String, MapLayer]:
	return {"isle_gulls": GullRockLayer.new()}

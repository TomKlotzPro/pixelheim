extends Feature
## areas: travel field town night
## What the rivers, the ponds and the mire show of who and what stands on
## their north bank (WaterMirror), each map its own.


func layers() -> Dictionary[String, MapLayer]:
	return {"water_mirror": WaterMirrorLayer.new()}

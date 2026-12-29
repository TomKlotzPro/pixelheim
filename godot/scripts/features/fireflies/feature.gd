extends Feature
## areas: field night +mirefen*
## The fireflies that light together over the Mirefen (FireflyNights says when,
## FireflySwarm draws them), and the report's fireflies=, its row beside this
## script and its flows in tools/flows.d/fireflies.txt.


func layers() -> Dictionary[String, MapLayer]:
	return {"fireflies": FirefliesLayer.new()}


func field_fireflies(report: HarnessReport) -> String:
	var swarm := FireflySwarm.of(report.world.view)
	return swarm.describe() if swarm != null and swarm.visible else ""

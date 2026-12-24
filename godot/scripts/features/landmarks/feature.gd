extends Feature
## areas: travel field
## The open country's landmarks in the harness: their map layer (Landmarks)
## and the report's landmarks=, its row beside this script and its flows in
## tools/flows.d/landmarks.txt.


func layers() -> Dictionary[String, MapLayer]:
	return {"landmarks": Landmarks.new()}


func field_landmarks(report: HarnessReport) -> String:
	return Landmarks.describe(report.world.view)

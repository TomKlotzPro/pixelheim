extends Feature
## areas: travel field night +saltmere*
## A pier standing in the sea in the harness (PIX-521): its map layer
## (Jetty: piles, shade on the water, bollards on its head, a rope from each
## moored boat) and the report's jetty=, its row beside this script and its
## flows in tools/flows.d/jetty.txt.


func layers() -> Dictionary[String, MapLayer]:
	return {"jetty": Jetty.new()}


# --- The report's fields, by name ---------------------------------------------

func field_jetty(report: HarnessReport) -> String:
	return Jetty.describe(report.world.view)

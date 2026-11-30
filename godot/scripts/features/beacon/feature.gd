extends Feature
## areas: travel field night +saltmere*
## The lighthouse's beam in the harness (PIX-521, Beacon): the report's
## beacon=, its row beside this script and its flows in
## tools/flows.d/beacon.txt.


# --- The report's fields, by name ---------------------------------------------

func field_beacon(report: HarnessReport) -> String:
	return Beacon.describe(report.world.view)

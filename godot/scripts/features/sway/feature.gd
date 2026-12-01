extends Feature
## areas: town travel field +mirefen* +saltmere* +greyhold* +overworld*
## The wind in cloth and reeds in the harness (PIX-521, MapLayer.sway,
## shaders/sway.gdshader): the report's sway=, its row beside this script
## and its flows in tools/flows.d/sway.txt.


# --- The report's fields, by name ---------------------------------------------

## How many pieces standing on the map move in the wind, and the wind the
## shaders read now: 0.00 with Reduce motion, when nothing moves.
func field_sway(report: HarnessReport) -> String:
	var view: MapView = report.world.view
	if view == null or view.stand == null:
		return ""
	var swaying := view.stand.find_children("*", "", true, false).filter(MapLayer.sways).size()
	return "" if swaying == 0 else "%d wind %.2f" % [swaying, report.world.lights.wind]

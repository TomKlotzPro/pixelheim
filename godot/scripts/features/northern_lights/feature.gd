extends Feature
## areas: field night +frostgate*
## The northern lights over the Frostgate (NorthernLights): their light on the
## snow and their picture in the lake's ice (Curtains), and the report's
## northern=, its row beside this script and its flows in
## tools/flows.d/northern_lights.txt.


func layers() -> Dictionary[String, MapLayer]:
	return {"northern_lights": NorthernLightsLayer.new()}


func field_northern(report: HarnessReport) -> String:
	var view := report.world.view
	var curtains := view.ground.get_node_or_null("northern_lights") as Curtains if view != null and is_instance_valid(view.ground) else null
	return "%.2f rim %s" % [curtains.strength, curtains.glow.to_html()] if curtains != null and curtains.visible else ""

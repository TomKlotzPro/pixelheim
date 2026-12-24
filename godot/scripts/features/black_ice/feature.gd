extends Feature
## areas: dungeon combat +icecave*
## Black ice in the harness: the report's slid=, its row beside this script
## and its flows in tools/flows.d/black_ice.txt. The rule is BlackIce's
## (black_ice.gd), which the hero and the foes each hold; its look is the
## ice's own (shaders/frozen.gdshader).


func field_slid(report: HarnessReport) -> String:
	var ice: BlackIce = report.world.player.ice
	var foes := 0
	for node: Node in report.world.get_tree().get_nodes_in_group("mobs"):
		if node is Enemy:
			foes += (node as Enemy).ice.slides
	if ice.slides + foes == 0:
		return ""
	return "%d %s foes %d" % [ice.slides, "still" if ice.way == Vector2i.ZERO else "going", foes]

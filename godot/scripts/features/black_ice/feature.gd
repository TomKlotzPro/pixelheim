extends Feature
## areas: dungeon combat +icecave*
## Black ice in the harness: `--throw` and the report's slid=, thrown= and
## hall=, their rows beside this script and their flows in
## tools/flows.d/black_ice.txt. The rule is BlackIce's (black_ice.gd), which
## the hero and the foes each hold; its look is the ice's own
## (shaders/frozen.gdshader). Rimefang's hall is GlassHall's (glass_hall.gd),
## its map layer GlassHallLayer.


func layers() -> Dictionary[String, MapLayer]:
	return {"glass_hall": GlassHallLayer.new()}


func field_slid(report: HarnessReport) -> String:
	var ice: BlackIce = report.world.player.ice
	var foes := 0
	for node: Node in report.world.get_tree().get_nodes_in_group("mobs"):
		if node is Enemy:
			foes += (node as Enemy).ice.slides
	if ice.slides + foes == 0:
		return ""
	return "%d %s foes %d" % [ice.slides, "still" if ice.way == Vector2i.ZERO else "going", foes]


## `--throw 19,9`: a blow each to the hero and to a foe, the hero's with the
## grace any blow gives, and what the walls they are thrown into cost them.
func step_throw(h: Harness) -> void:
	const BLOW := 10
	var hero := h.world.player
	var spot := h.flags.list("--throw")
	var foe: Enemy = h.world.foes.spawn_enemy("orc", Vector2i(int(spot[0]), int(spot[1])))
	var hero_had := GameState.hero.hp
	var foe_had := int(foe.fighter["hp"])
	hero.take_hit(BLOW, hero.global_position + Vector2.LEFT)
	foe.take_hit(BLOW, foe.global_position + Vector2.RIGHT)
	await h.get_tree().create_timer(0.4).timeout
	h.report.note("thrown", "hero %d/%d foe %d/%d" % [
		hero_had - BLOW - GameState.hero.hp, BlackIce.slam(h.world.map, int(GameState.hero.stats["maxHp"])),
		foe_had - BLOW - int(foe.fighter["hp"]), BlackIce.slam(h.world.map, int(foe.fighter["maxHp"]))])


func field_thrown(report: HarnessReport) -> String:
	return report.noted("thrown")


func field_hall(report: HarnessReport) -> String:
	var view := report.world.view
	var hall := view.dungeon_objects.get_node_or_null("glass_hall") as GlassHall if view != null and is_instance_valid(view.dungeon_objects) else null
	return hall.describe() if hall != null else ""

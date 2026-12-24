extends Feature
## areas: field
## A throwaway probe.


func step_probe(h: Harness) -> void:
	var w := h.world
	var tree := h.get_tree()
	var hero: Player = w.player
	hero.global_position = Packs.middle(Vector2i(17, 53))
	await tree.create_timer(0.3).timeout
	for m: Enemy in tree.get_nodes_in_group("mobs"):
		if m.spawn_id == "marsh_3":
			m.notice()
	for stop: Vector2i in [Vector2i(22, 49), Vector2i(24, 47)]:
		await tree.create_timer(1.6).timeout
		hero.global_position = Packs.middle(stop)
		var still := {}
		for i in 48:
			var out := "%5.2f " % (i * 0.25)
			for m: Enemy in tree.get_nodes_in_group("mobs"):
				if m.spawn_id == "marsh_3":
					var t := m.global_position / 16.0
					var v := m.get_real_velocity().length()
					still[m.get_instance_id()] = still.get(m.get_instance_id(), 0) + int(v < 1.0 and m.mode == "chase" and m.trick.state == "")
					out += "| %.1f,%.1f %s %s home %.1f hero %.1f v%.0f " % [t.x, t.y, m.mode, m.trick.state if m.trick else "", m.global_position.distance_to(m.home) / 16.0, m.global_position.distance_to(hero.global_position) / 16.0, v]
			if i % 3 == 0:
				print("PROBE ", stop, " ", out)
			await tree.create_timer(0.25).timeout
		print("STILL ", stop, " ", still.values().map(func(n: int) -> float: return n * 0.25), " hp ", GameState.hero.hp)

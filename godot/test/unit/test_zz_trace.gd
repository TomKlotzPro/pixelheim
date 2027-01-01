extends GutTest
const F := preload("res://test/unit/test_flock.gd")
func test_trace() -> void:
	var out := {}
	var helper: GutTest = F.new()
	for seed: int in [3, 4, 8, 12]:
		var flock: Flock = helper._flock(6 + (seed - 1) % 4, seed)
		var hero := Vector2(896, 548)
		var rows := []
		for tick in 60 * 100:
			if tick % 20 == 0:
				var spots := []
				for i in flock.at.size():
					spots.append([flock.at[i].x, flock.at[i].y, flock.home[i], flock.fear[i]])
				rows.append({"hero": [hero.x, hero.y], "at": spots, "ran": flock.ran})
			if flock.all_in():
				break
			hero = F.walks(flock, hero, 1.0 / 60.0)
			flock.step(1.0 / 60.0, hero)
		out[str(seed)] = rows
	helper.free()
	FileAccess.open("/Users/klotztom/.claude-perso/jobs/13c6ec2c/tmp/v535/HANDS_B/trace.json", FileAccess.WRITE).store_string(JSON.stringify(out))
	assert_true(true)

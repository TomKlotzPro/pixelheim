extends RefCounted
## The skill trees as the tests lend them: a class's paths, and a hero who has
## learned everything on one of them.


## The first steps of a class's paths, in the order of their branches.
static func paths(role_id: String) -> Array:
	return Bestiary.path_nodes().filter(func(step: Dictionary) -> bool:
		return step["roleId"] == role_id and int(step["tier"]) == 1
	).map(func(step: Dictionary) -> String: return step["id"])


## `hero` on `path` (the class's first unsaid), every skill of it learned.
static func learn(hero: HeroState, path := "") -> void:
	hero.path = [path if path != "" else String(paths(hero.role_id)[0])]
	for entry: Dictionary in Skills.own(hero):
		if entry["id"] not in hero.skill_nodes:
			hero.skill_nodes.append(entry["id"])

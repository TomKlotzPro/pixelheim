class_name BookAhead
extends Node
## areas: screen
## What the pages a key opens are drawn with, made ready before the first of
## them is opened, one thing a frame from the title on, and kept
## (Book.texture, Figures.still): made as the page opened, some fifty at a
## time, it was more than half of its first frame, 20 to 90 ms in a browser.
## World adds it, and it goes once it is done.

## The last of it first.
var _left: Array[Callable] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var hero := GameState.hero
	var ways := SkillsScreen.ways_of(hero.role_id)
	var folders: Array = ["", "shared/", "pack/", "journal/", "climb/%d/" % ways.size(), "tree/%s/" % hero.role_id, "letters/", "ledger/", "shop/", "codex/", "map/", "animal/"]
	# The path walked, or all of them for a hero who has still to choose.
	for way in ways:
		if Skills.path_of(hero) in ["", way]:
			folders.append("tree/%s/%s/" % [hero.role_id, way])
	for folder: String in folders:
		for file in ResourceLoader.list_directory(Book.DIR + folder):
			if file.ends_with(".png"):
				_left.append(Book.texture.bind(folder + file.get_basename()))
	# Whom the codex and the great map show, and whom the council table does.
	for kind: String in Bestiary.monster_ids():
		for lit: bool in [false, true]:
			_left.append(Figures.still.bind(Figures.monster(kind), lit))
	for hire: Dictionary in Town.guard()["hires"]:
		_left.append(Figures.still.bind(Figures.villager(CouncilScreen.sprite_of(hire))))
	_left.reverse()


func _process(_delta: float) -> void:
	# After the shaders, which take a frame each to themselves.
	if not ShaderWarm.left.is_empty():
		return
	if _left.is_empty():
		queue_free()
		return
	_left.pop_back().call()

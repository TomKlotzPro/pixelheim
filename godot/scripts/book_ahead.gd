class_name BookAhead
extends Node
## areas: screen
## The pictures of the pages a key opens read before the first of them is
## opened, one a frame from the title on, and kept (Book.texture): read as the
## page opened, some fifty at a time, they were more than half of its first
## frame, 20 to 60 ms in a browser. World adds it, and it goes once it is done.

## Where they are, the pages opened soonest first; the hero's own tree after.
const FOLDERS: Array[String] = ["", "shared/", "pack/", "journal/", "letters/", "ledger/", "shop/", "codex/"]

var _left: PackedStringArray


static func pages(role_id: String) -> PackedStringArray:
	var out: PackedStringArray
	for folder: String in FOLDERS + ["tree/%s/" % role_id]:
		for file in ResourceLoader.list_directory(Book.DIR + folder):
			if file.ends_with(".png"):
				out.append(folder + file.get_basename())
	out.reverse()
	return out


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_left = pages(GameState.hero.role_id)


func _process(_delta: float) -> void:
	if ShaderWarm.warming:
		return
	# On to the next one no page has shown yet.
	while not _left.is_empty():
		var layer := _left[-1]
		_left.resize(_left.size() - 1)
		if not Book.kept(layer):
			Book.texture(layer)
			return
	queue_free()

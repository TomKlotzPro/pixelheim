extends SceneTree
## Loads every script of the game, so that Godot, under its debugger, says
## what it thinks of each (lost_names.py reads it); then which don't compile.


func _initialize() -> void:
	# The autoloads stand first: the scripts name them.
	await process_frame
	var broken: PackedStringArray = []
	var folders: PackedStringArray = ["res://scripts", "res://test", "res://tools"]
	while not folders.is_empty():
		var folder := folders[0]
		folders.remove_at(0)
		for inside in DirAccess.get_directories_at(folder):
			folders.append(folder.path_join(inside))
		for file in DirAccess.get_files_at(folder):
			if file.ends_with(".gd"):
				var script := load(folder.path_join(file)) as GDScript
				if script == null or not script.can_instantiate() and not script.is_abstract():
					broken.append(folder.path_join(file))
	print("BROKEN: ", ", ".join(broken))
	quit()

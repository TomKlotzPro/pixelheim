class_name Postcards
## areas: screen field
## What the courier's postcards go by (PhotoScreen takes one, Postcard draws it, PostcardScreen sends it): how much of
## the world is in one, its file's name, the words it says when nobody writes any, the last ones kept, and the Post's
## thanks once each of the five places has had its own. Nothing here ever leaves the player's own computer.

const GameStateScript := preload("res://scripts/state/game_state.gd")
## The file's, in pixels.
const SIZE := Vector2i(1800, 1200)
## The world's own pixels in it, near and from far: six of the file's each, or four.
const CUT: Array[Vector2i] = [Vector2i(280, 172), Vector2i(420, 258)]
const FRAMES: Array[String] = ["plain", "greetings", "night", "crown", "sepia"]
const LINE_MOST := 40
const KEPT := 12
## The cards kept, in the player's own folder and not in the save. A run of the harness names another (--postcards),
## or none: then nothing is written anywhere.
const ALBUM := "user://postcards"
const THANKS := "thanks.png"
static var album := ALBUM


static func _data() -> Dictionary:
	return Text.doc("postcards")


## The world in `frame` (in `seen`'s own pixels), one pixel for each of the world's.
static func cut(seen: Image, frame: Rect2, size: Vector2i) -> Image:
	var out := seen.get_region(Rect2i(frame.position.round(), frame.size.round()))
	out.resize(size.x, size.y, Image.INTERPOLATE_NEAREST)
	return out


static func file_name(map_id: String, day: int) -> String:
	return "pixelheim-%s-%d.png" % [map_id.replace("_", "-"), day]


static func frames(crowned: bool) -> Array[String]:
	return FRAMES if crowned else FRAMES.filter(func(frame: String) -> bool: return frame != "crown")


## A dry line for whoever writes none: one of the place's own two times in three, else one of the hour's or of any.
static func line(map_id: String, day: int, hour: int) -> String:
	var part := "night" if hour < 5 or hour >= 21 else "morning" if hour < 11 else "day" if hour < 17 else "evening"
	var fits: Array = _data()["lines"].filter(func(one: Dictionary) -> bool:
		return map_id in one.get("at", [map_id]) and one.get("when", part) == part)
	var own := fits.filter(func(one: Dictionary) -> bool: return one.has("at"))
	var from: Array = own if not own.is_empty() and (day + hour) % 3 != 0 else fits
	return from[(day * 7 + hour) % from.size()]["say"]


## The stamp's place on stamps.png: the village's, or the country's flag, a row a cloth and a column a device.
static func stamp(settlement: SettlementState) -> Vector2i:
	if Realm.country(settlement).is_empty():
		return Vector2i.ZERO
	var at := func(list: String, id: String) -> int: return maxi(0, Realm.birth()[list].find_custom(func(one: Dictionary) -> bool: return one["id"] == id))
	return Vector2i(1 + at.call("devices", Realm.country(settlement).get("device", "")), at.call("cloths", Realm.country(settlement).get("cloth", "")))


## One of `map_id` is sent: true the once, as the last of the five places has had its own.
static func thanked(state: GameStateScript, map_id: String) -> bool:
	if Catalog.one(Realm.places(), map_id, "mapId").is_empty():
		return false
	state.mark_seen("card:" + map_id)
	if state.has_seen("card:thanks") or not Realm.places().all(func(place: Dictionary) -> bool: return state.has_seen("card:" + String(place["mapId"]))):
		return false
	state.mark_seen("card:thanks")
	return true


static func thanks() -> Dictionary:
	return _data()["thanks"]


# ---- the files ---------------------------------------------------------------------------

## The cards kept, the last first, the Post's before them all.
static func kept() -> PackedStringArray:
	var out := PackedStringArray()
	if album == "" or not DirAccess.dir_exists_absolute(album):
		return out
	for file in DirAccess.get_files_at(album):
		if file.begins_with("card_") and file.ends_with(".png"):
			out.append(file)
	out.sort()
	out.reverse()
	if FileAccess.file_exists(album.path_join(THANKS)):
		out.insert(0, THANKS)
	return out


## Keeps `card`, half the size it is sent in, and lets the oldest go past the last KEPT.
static func keep(card: Image, file := "") -> void:
	if album == "":
		return
	DirAccess.make_dir_recursive_absolute(album)
	var cards := Array(kept()).filter(func(one: String) -> bool: return one != THANKS)
	if file == "":
		file = "card_%06d.png" % (int(String(cards[0]).trim_prefix("card_")) + 1 if not cards.is_empty() else 1)
		for old: String in cards.slice(KEPT - 1):
			DirAccess.remove_absolute(album.path_join(old))
	var small := card.duplicate() as Image
	small.resize(SIZE.x / 2, SIZE.y / 2, Image.INTERPOLATE_NEAREST)
	small.save_png(album.path_join(file))


## Where a card goes on the installed game: the system's Pictures.
static func folder() -> String:
	return OS.get_system_dir(OS.SYSTEM_DIR_PICTURES).path_join("Pixelheim") if album == ALBUM else album.path_join("sent")


## `card` handed to the player as `file`: downloaded by a browser, else written in `folder`, never over another. The
## name it has there, "" when it couldn't be.
static func send(card: Image, file: String) -> String:
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(card.save_png_to_buffer(), file, "image/png")
		return file
	if album == "" or DirAccess.make_dir_recursive_absolute(folder()) != OK:
		return ""
	var name := file
	var again := 1
	while FileAccess.file_exists(folder().path_join(name)):
		again += 1
		name = "%s-%d.png" % [file.trim_suffix(".png"), again]
	return name if card.save_png(folder().path_join(name)) == OK else ""

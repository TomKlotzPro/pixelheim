class_name RegisterScreen
extends BookPage
## areas: dungeon story screen +cellars*
## Captain Hale's register, a page of the courier's book (assets/ui/book/
## register*, by tools/register_art.py): Greyhold's last watch, seven names
## and beside each his one dry remark, which is all there is to know them by.
## One who has been relieved is struck through in red pencil, his lamp lit and
## his thing drawn beside him; all seven, and the captain signs. Opened from
## the pack, with its own key in the cellars, or by E at a post, where a name
## is called (`calling`): W/S and A/D choose one, the first E only chooses.

const RED := Color("b3352c")

var world: World
## The soldier who is called at, "" to read it.
var calling := ""
var selected := 0
## No name chosen yet, as it opens: the E that heard his line calls nobody.
var resting := true
var marks: Dictionary
var art: BookSheet
var men: Array = []
var _choice: Control


func _open() -> void:
	lay_book()
	art = BookSheet.of("register")
	marks = art.marks
	men = Garrison.soldiers()
	art.lay(sheet("ruled"), "register/ruled")
	var head := sheet("head")
	art.stamp(head, "register/keep", marks["keep"])
	BookSheet.write(head, Text.t("Greyhold, the last watch"), marks["title"], [28, 26, 24, 22], UiStyle.INK, true, "center")
	var rows := sheet("rows")
	_choice = sheet("choice")
	if calling != "":
		_ask()
	else:
		BookSheet.write(sheet("said"), Text.t("In Captain Hale's hand"), marks["said"], [20, 18], UiStyle.FADED, false, "center")
	for i in men.size():
		var touch := Book.box(marks["rows"][i]["touch"])
		var room := Control.new()
		room.name = "name_%d" % i
		room.position = touch.position
		room.size = touch.size
		book.add_child(room)
		UiStyle.clicks(room, _touched.bind(i))
	selected = maxi(0, men.find_custom(func(one: Dictionary) -> bool: return not _relieved(one)))
	_fill(rows)
	_choose(selected)
	_set_footer()


## What he says at his post, on a slip over the page while his name is sought.
func _ask() -> void:
	var on := sheet("said")
	art.lay(on, "register/slip")
	BookSheet.write(on, "\"%s\"" % Garrison.soldier(calling)["says"], marks["asks"], [20, 19, 18, 17, 16], UiStyle.INK, false, "center")


func _relieved(one: Dictionary) -> bool:
	return Garrison.relieved(one["id"], GameState.progression)


func _fill(on: Control) -> void:
	for i in men.size():
		var one: Dictionary = men[i]
		var mark: Dictionary = marks["rows"][i]
		var gone := _relieved(one)
		art.stamp(on, "register/lamp_lit" if gone else "register/lamp", mark["lamp"])
		BookSheet.write(on, one["name"], mark["name"], [26, 24, 22, 20], UiStyle.FADED if gone else UiStyle.INK, true)
		BookSheet.write(on, one["remark"], mark["remark"], [20, 19, 18, 17, 16], UiStyle.FADED, false, "left", 2)
		if gone:
			_strike(on, i)
			art.stamp(on, "register/%s" % one["id"], mark["thing"])
			BookSheet.write(on, Text.t("relieved"), mark["relieved"], [18, 17, 16], RED, true, "right")
	var signed := String(Garrison.doc()["named"]) in GameState.progression.hunted
	BookSheet.write(on, Text.t("All relieved.") if signed else Text.t("To be signed when all are relieved."), marks["closing"], [20, 19, 18, 17], UiStyle.INK if signed else UiStyle.FADED, signed)
	art.stamp(on, "register/scrawl" if signed else "register/pen", marks["scrawl" if signed else "pen"])
	if signed:
		art.stamp(on, "register/seal", marks["seal"])


## A red pencil through a name, as long as it is.
func _strike(on: Control, index: int) -> void:
	var name_at: Array = marks["rows"][index]["name"]
	var line := art.stamp(on, "register/stroke", [int(name_at[0]) - 4, int(name_at[1]) + 4], index)
	var wide := minf(Book.wide(men[index]["name"], 24, true) / Book.PX + 9.0, line.texture.get_width())
	line.texture = Ink.part(line.texture, Rect2(0, 0, wide, line.texture.get_height()))
	line.size = line.texture.get_size() * Book.PX


func _choose(index: int) -> void:
	selected = wrapi(index, 0, men.size())
	Layout.clear(_choice)
	if calling == "" or resting:
		return
	# Its point just past the name.
	var at: Array = marks["rows"][selected]["name"]
	art.stamp(_choice, "register/pencil", [roundi(float(at[0]) + Book.wide(men[selected]["name"], 24, true) / Book.PX + 3.0), int(at[1]) + 7])


func _move(by: int) -> void:
	Sound.play("ui_tick")
	if resting and calling != "":
		resting = false
		_choose(selected)
	else:
		_choose(selected + by)
	_set_footer()


func _touched(index: int) -> void:
	if calling == "":
		return
	if not resting and index == selected and clicked_again(index):
		_call()
		return
	clicked_again(index)
	resting = false
	Sound.play("ui_tick")
	_choose(index)
	_set_footer()


func _call() -> void:
	if resting:
		_move(0)
		return
	var one: Dictionary = men[selected]
	if _relieved(one):
		Sound.play("ui_deny")
		return
	var posts := world.view.dungeon_objects.get_node_or_null("garrison") as GarrisonPosts
	close()
	for post in posts.posts:
		if post.who["id"] == calling:
			posts.answer.call_deferred(world, post, one["id"])


func _set_footer() -> void:
	if calling == "":
		say_keys("{key:register} / Esc  close")
	else:
		say_keys("{key:move_up}/{key:move_down}  choose      {key:interact}  %s      Esc  close" % Text.t("call this name"))


func _hands_changed() -> void:
	_set_footer()


func _command(event: InputEvent) -> Callable:
	if calling == "":
		return close if Controls.own_pressed(event, "register") else Callable()
	if event.is_action_pressed("move_up", true):
		return _move.bind(-1)
	if event.is_action_pressed("move_down", true):
		return _move.bind(1)
	if event.is_action_pressed("move_left") or event.is_action_pressed("move_right"):
		return _move.bind(4 if selected < 3 else -4 if selected > 3 else 3)
	if event.is_action_pressed("interact"):
		return _call
	return Callable()

class_name PostcardsScreen
extends Screen
## areas: quest screen
## The cork board over the courier's table, from the journal's Post: the last cards sent (Postcards.kept), the Post's
## own first once it has come. E looks at one as large as it lay on the table.

const BOARD := Rect2(82, 66, 1116, 588)
## Cards to a row and how much larger each hangs, while they are few and once they are many.
const FEW := 6
const ROOMY := [3, 1.5]
const CLOSE := [5, 1.0]
const CELL := Vector2(208, 178)
const SMALL := Vector2(198, 132)
## How far a card hangs from straight, at most, and how much larger the chosen one is.
const TILT := 0.045
const NEARER := 1.12

var files := PackedStringArray()
var chosen := 0
var columns := 5
var large := 1.0
var cards: Array[Control] = []
## The one looked at, null while the board is.
var looked: Control
var _footer: Control


func _open() -> void:
	dim()
	add_child(UiStyle.title("Your postcards"))
	add_child(_picture(Postcard.art("board"), BOARD.position, BOARD.size))
	files = Postcards.kept()
	columns = (ROOMY if files.size() <= FEW else CLOSE)[0]
	large = (ROOMY if files.size() <= FEW else CLOSE)[1]
	var rows := ceili(float(files.size()) / columns)
	for i in files.size():
		var image := Image.load_from_file(Postcards.album.path_join(files[i]))
		var in_row := mini(columns, files.size() - i / columns * columns)
		var middle := BOARD.get_center() + Vector2(i % columns - (in_row - 1) / 2.0, i / columns - (rows - 1) / 2.0) * CELL * large
		var card := Control.new()
		card.position = middle
		card.rotation = TILT * sin(i * 2.4 + 0.8)
		add_child(card)
		var under := ColorRect.new()
		under.color = Color(UiStyle.NIGHT, 0.4)
		under.position = -SMALL / 2.0 + Vector2(4, 5)
		under.size = SMALL
		under.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(under)
		if image != null:
			image.generate_mipmaps()
			var picture := _picture(ImageTexture.create_from_image(image), -SMALL / 2.0, SMALL)
			picture.name = "picture"
			picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			picture.mouse_filter = Control.MOUSE_FILTER_STOP
			card.add_child(picture)
			UiStyle.clicks(picture, func() -> void:
				if clicked_again(i):
					look()
				else:
					choose(i))
		card.add_child(_picture(Postcard.art("pin"), Vector2(-9, -SMALL.y / 2.0 - 4), Vector2(27, 27)))
		cards.append(card)
	choose(0)
	_say_keys()


func _picture(art: Texture2D, at: Vector2, size: Vector2) -> TextureRect:
	var out := TextureRect.new()
	out.texture = art
	out.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	out.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	out.mouse_filter = Control.MOUSE_FILTER_IGNORE
	out.position = at
	out.size = size
	return out


func _say_keys() -> void:
	if _footer != null:
		_footer.queue_free()
	var line := "Esc  close" if looked != null else "{key:interact}  look closer      Esc  close"
	_footer = UiStyle.screen_footer(("{key:move_left}/{key:move_right}  choose      " if files.size() > 1 else "") + line)
	_footer.z_index = 3  # over the one looked at
	add_child(_footer)


func _hands_changed() -> void:
	_say_keys()


func choose(index: int) -> void:
	if index < 0 or index >= cards.size():
		return
	chosen = index
	for i in cards.size():
		cards[i].scale = Vector2.ONE * large * (NEARER if i == index else 1.0)
		cards[i].z_index = 1 if i == index else 0
		cards[i].modulate = Color.WHITE if i == index else Color(0.8, 0.77, 0.74)
	if looked != null:
		look()


func _command(event: InputEvent) -> Callable:
	if looked != null and (event.is_action_pressed("interact") or _closes_on(event)):
		return _put_back
	for way: Array in [["move_left", -1], ["move_right", 1], ["move_up", -columns], ["move_down", columns]]:
		if event.is_action_pressed(way[0]) and files.size() > 1:
			return choose.bind(chosen + way[1])
	return look if event.is_action_pressed("interact") else Callable()


## The chosen one, half as large as its file.
func look() -> void:
	var picture := cards[chosen].get_node_or_null("picture") as TextureRect
	if picture == null:
		return
	if looked != null:
		looked.queue_free()
	looked = ColorRect.new()
	(looked as ColorRect).color = Color(UiStyle.NIGHT, 0.72)
	looked.position = -offset
	looked.size = Touch.view_size(self)
	looked.z_index = 2
	looked.add_child(_picture(picture.texture, offset + PostcardScreen.CARD.position, PostcardScreen.CARD.size))
	add_child(looked)
	Sound.play("ui_page")
	_say_keys()


func _put_back() -> void:
	looked.queue_free()
	looked = null
	_say_keys()

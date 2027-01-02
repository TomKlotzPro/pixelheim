class_name JournalPost
extends JournalPage
## areas: quest
## The journal's Post: what the box on the square holds this morning, then the
## pieces carried, sealed, and those delivered, newest first; the chosen one
## read on the right as the letters are.

const LEFT_ENDS := JournalScreen.LEFT_ENDS
## A piece's cover (journal_art.py's `cover`): how wide it is, how far down the
## page it may begin, and the line on each kind where its name is written
## [x, y, how wide].
const COVER_WIDE := 157.0
const COVER_TOP := 128.0
const ADDRESSED := {"letter": [20.0, 42.0, 114.0], "note": [22.0, 30.0, 110.0], "parcel": [60.0, 30.0, 82.0]}


## Once the Post is open.
func there() -> bool:
	return GameState.posting.is_open()


func use() -> Array:
	return [] if Postcards.kept().is_empty() else ["{key:interact}  your postcards", show_cards]


func fill() -> void:
	var post := GameState.post
	var pages := journal.pages
	var list := journal.list
	var mark: Dictionary = journal.art.marks["post"]
	var waiting := GameState.posting.in_box().size()
	var box_line := Text.t("Nothing in the post box today. Fresh post comes in the morning.")
	if waiting == 1:
		box_line = Text.t("The post box on the square holds one piece this morning.")
	elif waiting > 1:
		box_line = Text.t("The post box on the square holds %d pieces this morning.") % waiting
	elif post.taken >= GameState.posting.today():
		box_line = Text.t("You've taken today's post. The box fills again in the morning.")
	journal.art.stamp(journal.content, "journal/post_box", mark["box"], 1 if waiting > 0 else 0)
	# Clear of the box's flag.
	var said_at: float = mark["said"][0] + 4.0
	BookSheet.write(journal.content, box_line, [said_at, mark["said"][1], LEFT_ENDS - said_at, 0], journal.sizes([20, 18, 17, 16]), UiStyle.INK, false, "left", 5 if journal.large else 4)
	var all: Array[Dictionary] = [list.head(Text.t("In your satchel"))]
	for id: String in post.bag:
		if not Post.piece(id).is_empty():
			pages.append({"entry": Post.piece(id), "delivered": false})
			all.append(list.row(pages.size() - 1))
	if pages.is_empty():
		all.append(list.note(Text.t("Nothing to deliver just now.")))
	var own := CourierPost.kept(GameState.progression)
	if not own.is_empty():
		all.append(list.head(CourierPost.data()["title"]))
	for card in own:
		pages.append({"entry": {"kind": "note", "addressed": CourierPost.signed(card), "card": card}, "delivered": true})
		all.append(list.row(pages.size() - 1))
	if not post.delivered.is_empty():
		all.append(list.head(Text.t("Delivered: %d") % post.delivered.size()))
	for at in range(post.delivered.size() - 1, -1, -1):
		if not Post.piece(post.delivered[at]).is_empty():
			pages.append({"entry": Post.piece(post.delivered[at]), "delivered": true})
			all.append(list.row(pages.size() - 1))
	list.start(all, _post_row)
	if pages.is_empty():
		# Nothing to read yet: the notice the Post went up with.
		journal.tin.stretch(journal.about, "letters/sheet", Vector2(253, 52), 0.0, 100.0)
		BookSheet.write(journal.about, Post.opened_line(GameState.progression), [263, 60, 104, 0], journal.sizes([20, 18]), UiStyle.INK, false, "left", 9)
		return
	journal.choose(0)


## A piece of the post on its row: what it is (a letter, a note, a parcel),
## whose, and a tick once it's delivered.
func _post_row(index: int, x: float, mid: float) -> float:
	var marks := journal.list.marks
	var entry: Dictionary = journal.pages[index]["entry"]
	var kind := "journal/post_" + String(entry["kind"])
	journal.art.stamp(journal.listed, kind if ResourceLoader.exists(Book.DIR + kind + ".png") else "journal/post_letter", [x + marks["piece"][0], mid])
	if journal.pages[index]["delivered"]:
		journal.art.stamp(journal.listed, "shared/tick", [x + marks["state"][0] - 10, mid + 1])
	return journal.list.write_name(String(entry["addressed"]), x + marks["name"][0], mid, marks["name"][2])


## A card the courier was sent: its picture, two of the screen's pixels to each of its
## own, and what it says under it.
func _show_own(card: Dictionary) -> void:
	var cut := AtlasTexture.new()
	cut.atlas = load(CourierCard.ART % card["art"])
	cut.region = CourierCard.PICTURE
	var front := TextureRect.new()
	front.texture = cut
	front.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	front.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	front.size = CourierCard.PICTURE.size * 2.0
	front.position = Vector2((JournalScreen.RIGHT_BEGINS + JournalScreen.RIGHT_ENDS) * Book.PX / 2.0 - front.size.x / 2.0, 104)
	journal.about.add_child(front)
	CourierCard.words(journal.about, card, Rect2(front.position + Vector2(6, front.size.y + 18), Vector2(front.size.x - 12, 190)))


## The cork board over the courier's table, the cards they sent on it.
func show_cards() -> void:
	journal.open_over(PostcardsScreen.new())


## The chosen piece: sealed, what its outside says (a courier never reads
## the post); delivered, its words beside its sender's face, and what was
## said as it was handed over. Its thread, and where it goes or went.
func show_chosen() -> void:
	var about := journal.about
	Layout.clear(about)
	var entry: Dictionary = journal.pages[journal.selected]["entry"]
	if entry.has("card"):
		_show_own(entry["card"])
		return
	var delivered: bool = journal.pages[journal.selected]["delivered"]
	var mark: Dictionary = journal.art.marks["post"]
	var title := String(Post.thread(Post.thread_of(String(entry["id"]))).get("title", ""))
	var where := Post.where(entry, GameState.progression, GameState.settlement)
	var went := String(GameState.post.places.get(entry["id"], ""))
	if delivered and went != "":
		where = Catalog.place_name(went)
	var written := "\n".join(entry["words"]) if delivered else String(entry["note"])
	var room: Array = mark["sheet_words"]
	var sheet: Array = mark["sheet"]
	var sizes := journal.sizes([20, 19, 18, 17, 16])
	var k := 1.35 if journal.large else 1.0
	var fit := sizes.find_custom(func(px: int) -> bool: return BookSheet.wrapped(written, room[2] * Book.PX, px).size() * 8.0 * k + 14.0 <= 82.0)
	var px: int = sizes[fit]
	var words := BookSheet.wrapped(written, room[2] * Book.PX, px)
	var lead := 8.0 * k if fit >= 0 else BookSheet.leading(px)
	var tall := maxf(68.0, words.size() * lead + 14.0)
	journal.tin.stretch(about, "letters/sheet", Vector2(sheet[0], sheet[1]), 0.0, tall + 3.0)
	BookSheet.say(about, "\n".join(words), Vector2(room[0], room[1] + 4), px, UiStyle.INK if delivered else UiStyle.FADED, false, "left", lead)
	journal.portrait(String(Npcs.by_id(Post.sender(entry), GameState.settlement.settlers).get("sprite", "")), mark["face"])
	# Under them, from as big as it goes: whose, its thread, what was said.
	var top := maxf(sheet[1] + tall, 95.0) + 4.0
	var under := Control.new()
	under.mouse_filter = Control.MOUSE_FILTER_IGNORE
	about.add_child(under)
	var x := JournalScreen.RIGHT_BEGINS
	var wide := JournalScreen.RIGHT_ENDS - x
	var foot := 0.0
	for size: int in journal.sizes([20, 19, 18, 17, 16]):
		Layout.clear(under)
		var small: int = mini(size, journal.sizes([18])[0])
		var y := BookSheet.write(under, String(entry["addressed"]), [x, top, wide, 0], journal.sizes([24, 22, 20]) if not journal.large else [27, 24], UiStyle.INK, true, "left", 2)
		y = BookSheet.write(under, "%s (%s)" % [Text.t("%s - %s") % [title, where] if where != "" else title, Post.tags(entry)[1 if delivered else 0].to_lower()], [x, y, wide, 0], [small], UiStyle.FADED)
		if delivered:
			y = BookSheet.write(under, Text.t("As it was handed over:"), [x, y + 2, wide, 0], [small], UiStyle.LAMP, true)
			for said: String in entry["said"]:
				y = BookSheet.write(under, said, [x, y + 1, wide, 0], [size], UiStyle.INK, false, "left", 99)
		foot = y
		if y <= 210.0:
			break
	if not delivered and foot <= COVER_TOP - 2.0:
		_cover(entry, Vector2(x + (wide - COVER_WIDE) / 2.0, minf(foot + 5.0, COVER_TOP)).round(), where)


## The piece itself, as it lies in the satchel: whose it is in its writer's
## hand, where it goes, and over a letter's stamp the mark of where it set out.
func _cover(entry: Dictionary, at: Vector2, where: String) -> void:
	var kind := String(entry["kind"])
	journal.art.stamp(journal.about, "journal/cover_" + kind, [at.x, at.y])
	var from := Post.place_for(Post.sender(entry), GameState.progression, GameState.settlement)
	if kind == "letter" and ResourceLoader.exists(Book.DIR + "journal/album_%s.png" % from):
		journal.art.stamp(journal.about, "journal/album_" + from, [at.x + 108, at.y + 20])
	var on: Array = ADDRESSED[kind]
	var whose := Text.t(String(Npcs.by_id(Post.addressee(entry), GameState.settlement.settlers).get("name", "")))
	BookSheet.write(journal.about, whose, [at.x + on[0], at.y + on[1], on[2], 0], [26, 24, 22, 20, 18], UiStyle.INK, true, "center", 1)
	BookSheet.write(journal.about, where, [at.x + on[0], at.y + on[1] + 11, on[2], 0], [20, 18, 16], UiStyle.INK, false, "center", 1)

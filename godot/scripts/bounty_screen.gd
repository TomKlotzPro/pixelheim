class_name BountyScreen
extends LedgerScreen
## areas: quest
## The bounty board on the square (PIX-156): the named monsters posted so far,
## the wanted first, then the slain, each a poster pinned on the right-hand
## page. The chosen one's hangs large on the left with its tale beside it
## (a wanted one's ending on what its second act brings, PIX-624), where its
## lair is and what it pays; the lairs of the wanted are marked on
## the map too. A new notice goes up as the relics come home, or as the
## town grows (Grandmother Gulp, once Pixelheim is a Town: PIX-257); the old
## mountain's floors posted some too, before they left play. The foe that
## keeps a fall's gold has its notice first (PIX-622, Grudge), until slain;
## then the week's local legend (PIX-641, Legends), and slain it heads the
## slain for the rest of its week.


## E here only says where a lair is: the first notice is chosen as it
## opens, its tale on the card (PIX-486).
func _open() -> void:
	resting = false
	super()


## With no notice up, the board itself and the words under it.
func _view() -> String:
	return "bounties"


func _words_at() -> String:
	return "tells" if _rows().is_empty() else "tale"


## The posters over the fold, no list and no card.
func _lay() -> void:
	word(sheet("head"), marks["head"], Text.t(_intro()), UiStyle.FADED).name = "intro"
	marks["news"] = marks["board"]["news"]
	sheet("board")
	book.add_child(Book.piece("fold"))


func _show_view() -> void:
	if rows.is_empty():
		super()
		return
	var on := sheet("view")
	Layout.clear(on)
	_poster(on, rows[selected], Vector2(marks["poster"]["at"][0], marks["poster"]["at"][1]), Book.PX, marks["poster"])


## The posters, six to a page, each a little off its line as a hand pins
## them.
func _show_choice() -> void:
	var on := sheet("board")
	Layout.clear(on)
	_loop = null
	var m: Dictionary = marks["board"]
	var shown := int(m["shown"])
	first = selected / shown * shown
	if not rows.is_empty() and rows.size() <= int(m["wide"]):
		# A board with room left: the board itself on the square, under them.
		on.add_child(Book.drawn(art("ledger/bounties"), Vector2(m["view"][0], m["view"][1])))
	for index in range(first, mini(first + shown, rows.size())):
		var place := index - first
		var sway: Array = m["sway"][place]
		var at := Vector2(int(m["at"][0]) + place % int(m["wide"]) * int(m["step"][0]) + int(sway[0]), int(m["at"][1]) + place / int(m["wide"]) * int(m["step"][1]) + int(sway[1]))
		var poster := _poster(on, rows[index], at, 2, m)
		poster.mouse_filter = Control.MOUSE_FILTER_STOP
		poster.set_meta("chosen", index == selected)  # What play.py's `focus` reads.
		UiStyle.clicks(poster, _touched.bind(index))
		if index == selected:
			poster.add_child(ring(Rect2(Vector2.ZERO, poster.size / Book.PX).grow(1)))
	var pages := ceili(float(rows.size()) / shown)
	for page in pages if pages > 1 else 0:
		on.add_child(stamp("shop/pip_on" if page == first / shown else "shop/pip", float(m["pips"]["middle"][0]) + (page - (pages - 1) / 2.0) * float(m["pips"]["step"]), m["pips"]["middle"][1]))


## `row`'s poster pinned `at`, a pixel of its art `px` of the canvas's: the
## beast's own large drawing in its window, its name and what it pays, a red
## stamp over one that is down and a claw's mark for the grudge.
func _poster(on: Control, row: Dictionary, at: Vector2, px: int, m: Dictionary) -> Control:
	var piece: Dictionary = Book.doc("ledger/ledger")["pieces"]["poster"]
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.position = at * Book.PX
	holder.size = art("ledger/poster").get_size() * px
	on.add_child(holder)
	holder.add_child(Book.drawn(art("ledger/poster"), Vector2.ZERO, px))
	var room := Rect2(Vector2(piece["window"][0], piece["window"][1]) * px, Vector2(piece["window"][2], piece["window"][3]) * px)
	var beast := _beast(row)
	var window := Control.new()
	window.position = room.position
	window.size = room.size
	window.clip_contents = true
	window.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(window)
	var drawn := Book.drawn(beast, Vector2.ZERO, px - 1)
	# On the window's sill; one too tall for it keeps its head in.
	drawn.position = Vector2(roundf((room.size.x - drawn.size.x) / 2.0), maxf(room.size.y - drawn.size.y, 2.0 * px))
	window.add_child(drawn)
	var slain: bool = not row["enabled"]
	var ink := UiStyle.FADED if slain else UiStyle.INK
	var name := Text.t(String(row["label"]))
	# One too long for a small poster takes two lines, never an ellipsis.
	var long := Book.wide(name, m["name"]["size"][-1], true) > float(m["name"]["box"][2]) * Book.PX
	word(holder, m.get("name_long", m["name"]) if long else m["name"], name, ink, true)
	var pays := row.has("gold") and not slain
	var note := word(holder, m["price"], Text.thousands(int(row["gold"])) if pays else Text.t(String(row["note"])), ink, true, Vector2(4.5 if pays else 0.0, 0))
	if pays:
		holder.add_child(stamp("shared/coin", span(note).x - 6.0, note.position.y / Book.PX + int(note.get_theme_font_size("font_size")) / 5.0))
	for mark: String in (["paid"] if slain else []) + (["claw"] if row.has("grudge") else []):
		var struck := Book.drawn(art("ledger/" + mark), Vector2.ZERO, px)
		struck.position = Vector2(piece[mark][0], piece[mark][1]) * px
		holder.add_child(struck)
	return holder


## A named one as it stands in its lair, cut to what is drawn of it.
static func own_picture(named_id: String) -> Texture2D:
	var frames := Figures.still(Figures.fighter(Hunts.fighter(named_id)))
	var cell := frames.get_frame_texture(Figures.pick(frames, "idle", "down"), 0) as AtlasTexture
	return Ink.part(cell, Rect2(Ink.used(cell)))


## The beast on `row`'s poster: a grudge's or a legend's kind, a named one
## itself.
func _beast(row: Dictionary) -> Texture2D:
	if row.has("grudge"):
		return art("beasts/" + String(GameState.spoils.grudge()["kind"]))
	return art("beasts/" + Legends.kind(Legends.by_id(row["legend"]))) if row.has("legend") else own_picture(row["named"])


## Along the posters, and down to the board under them where there is one.
func _command(event: InputEvent) -> Callable:
	for way: Array in [["move_left", Vector2i.LEFT], ["move_right", Vector2i.RIGHT], ["move_up", Vector2i.UP], ["move_down", Vector2i.DOWN]]:
		if event.is_action_pressed(way[0], true) and not rows.is_empty():
			var step: Vector2i = way[1]
			var to := toward(selected, step, rows.size(), int(marks["board"]["shown"]), int(marks["board"]["wide"]))
			return _select.bind(to if to >= 0 and to != selected else selected + step.x + step.y)
	return super(event)


## The place `way` of `from` on a board of `goods` posters to a page, `wide`
## to a row, `count` in all; -1 where the step leaves them sideways. A
## shorter row is met at its last thing, and past the last page, or before
## the first, is the other.
static func toward(from: int, way: Vector2i, count: int, goods: int, wide: int) -> int:
	var page := from / goods
	var place := from % goods
	var column := place % wide
	var here := mini(goods, count - page * goods)
	if way.x != 0:
		var to := place + way.x
		return page * goods + to if column + way.x >= 0 and column + way.x < wide and to < here else -1
	var board := place / wide + way.y
	if board >= 0 and board * wide < here:
		return page * goods + mini(board * wide + column, here - 1)
	page = posmod(page + way.y, ceili(float(count) / goods))
	here = mini(goods, count - page * goods)
	board = 0 if way.y > 0 else (here - 1) / wide
	return page * goods + mini(board * wide + column, here - 1)


func _footer() -> String:
	return super().replace("{key:move_up}/{key:move_down}", "{key:move_up}/{key:move_left}/{key:move_down}/{key:move_right}")


func _title() -> String:
	return "Bounties"


func _intro() -> String:
	return Text.t("Kill a named monster and the bounty is yours where it falls.")


func _info() -> String:
	if selected < rows.size() and rows[selected].has("grudge"):
		var held := GameState.spoils.grudge()
		return "\n".join([
			Text.t("WANTED: %s") % held["name"], "", Grudge.notice(held), "",
			Text.t("Last seen: %s.") % Grudge.where(held),
			Text.t("Slay %s for %s: your gold, and half again.") % [held["name"], Text.coins(Grudge.paid(int(held["gold"])))],
		])
	if selected < rows.size() and rows[selected].has("legend"):
		var legend := Legends.by_id(rows[selected]["legend"])
		var said: Array[String] = [Text.t("LEGEND: %s") % legend["name"], "", String(legend["line"]), ""]
		if not rows[selected]["enabled"]:
			said[0] = Text.t("Legend slain: %s") % legend["name"]
			said.append(Text.t("The next legend goes up next week."))
			return "\n".join(said)
		said.append(Text.t("Last seen: %s.") % Grudge.where(legend))
		said.append(Text.t("Slay %s for %s.") % [legend["name"], Legends.prize_line(GameState.spoils.legend_prize(legend))])
		said.append_array(["", Text.t("A legend waits for you, however long. The next goes up the week after it falls.")])
		return "\n".join(said)
	var chosen := _chosen()
	if chosen.is_empty():
		var first := goes_up_when(Hunts.next_notice(GameState.questing.board_floors()))
		# Never "yet": a grudge's notice may have come and gone (PIX-669).
		if first == "":
			return Text.t("No notices up now. The board waits for word from the wilds.")
		return Text.t("No notices up now. The board waits for word from the wilds.\n\nThe next goes up when %s.") % first
	var slain: bool = chosen["id"] in GameState.progression.hunted
	var notice := String(chosen["notice"])
	# What changes at half its health (PIX-624), while it is wanted.
	var act: Dictionary = chosen.get("act", {})
	if not slain and act.has("hint"):
		notice += " " + String(act["hint"])
	var lines: Array[String] = [(Text.t("Slain: %s") if slain else Text.t("Wanted: %s")) % chosen["name"], "", notice, ""]
	lines.append(Text.t("Its lair: %s.") % chosen["where"])
	lines.append("%s." % Hunts.reward_line(chosen))
	if slain:
		lines.append_array(["", String(chosen["homecoming"])])
	var next := goes_up_when(Hunts.next_notice(GameState.questing.board_floors()))
	if next != "":
		lines.append_array(["", Text.t("Another notice goes up when %s.") % next])
	return "\n".join(lines)


func _verb() -> String:
	return Text.t("where")


func _rows() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var held := GameState.spoils.grudge()
	if not held.is_empty():
		out.append({
			"named": "",
			"grudge": true,
			"enabled": true,
			"label": held["name"],
			"gold": Grudge.paid(int(held["gold"])),
			"note": Text.coins(Grudge.paid(int(held["gold"]))),
			"action": func() -> String:
				_mark(String(Grudge.home(held).get("mapId", "")))
				return Text.t("%s keeps to %s. Its lair is marked on your map.") % [held["name"], Grudge.where(held)],
		})
	# The week's legend, or the one slain this week until the next goes up.
	var wanted := GameState.spoils.legend()
	var legend := wanted if not wanted.is_empty() else Legends.just_slain(GameState.world.legend, Legends.week_of(GameState.world.steps))
	var legend_row := {} if legend.is_empty() else {
		"named": "",
		"legend": legend["id"],
		"label": legend["name"],
		"note": Text.t("LEGEND") if legend == wanted else Text.t("LEGEND SLAIN"),
		"enabled": legend == wanted,
		"why": "Slain. The next legend goes up next week.",
		"action": func() -> String:
			_mark(String(Grudge.home(legend).get("mapId", "")))
			return Text.t("%s keeps to %s. Its lair is marked on your map.") % [legend["name"], Grudge.where(legend)],
	}
	if legend_row.get("enabled", false):
		out.append(legend_row)
	for entry in Hunts.notices(GameState.questing.board_floors(), GameState.progression.hunted):
		var slain: bool = entry["id"] in GameState.progression.hunted
		out.append({
			"named": entry["id"],
			"label": entry["name"],
			"gold": int(entry["bounty"]),
			"note": Text.t("SLAIN") if slain else Text.coins(int(entry["bounty"])),
			"enabled": not slain,
			"why": "Slain. Pixelheim still talks about it.",
			"action": func() -> String:
				_mark(String(entry["mapId"]))
				return Text.t("%s keeps to %s. Its lair is marked on your map.") % [entry["name"], entry["where"]],
		})
	# Slain, it heads the slain.
	if not legend_row.is_empty() and not legend_row["enabled"]:
		var at := out.find_custom(func(row: Dictionary) -> bool: return not row["enabled"])
		out.insert(out.size() if at == -1 else at, legend_row)
	return out


## M, next on the map the board is read on, opens on the page `map_id` is
## drawn on (MapScreen.asked).
func _mark(map_id: String) -> void:
	var world := get_parent() as World
	MapScreen.asked = {"page": Atlas.page_of(map_id), "on": world.map.get_instance_id() if world != null and world.map != null else 0}


func _chosen() -> Dictionary:
	if rows.is_empty() or selected >= rows.size():
		return {}
	return Hunts.named(rows[selected]["named"])


## When a notice goes up: enough of the five relics won out in the Reach
## (PIX-170), or Pixelheim grown to a town (PIX-257: Grandmother Gulp); ""
## for one only the old mountain's floors posted, which left play: the
## board says nothing of when, rather than send the hero to a floor; nor
## of the relics before Maren has asked for them (PIX-689: day one's
## journal spoke of "the relics" no one had named).
static func goes_up_when(entry: Dictionary) -> String:
	if entry.has("postedTier"):
		return Text.t("Pixelheim has grown into a town")
	if not entry.has("postedRelics") or not GameState.progression.quests.has(Relics.quest_id()):
		return ""
	var relics := int(entry["postedRelics"])
	# Words a language can say its own way (PIX-196): the count, and is/are.
	var count: String = [Text.t("one"), Text.t("two"), Text.t("three"), Text.t("four")][relics - 1]
	return (Text.t("%s of the relics is home") if relics == 1 else Text.t("%s of the relics are home")) % count

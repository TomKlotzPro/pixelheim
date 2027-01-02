class_name RealmScreen
extends LedgerScreen
## areas: town rooms travel +town_house*
## The great map by the council's table, for whoever has a guard to send (Realm):
## on the left the realm as it lies, a rag on a stick at each foes' camp, the
## crown's pennon where one is free and its tent where the company is; on the
## right the camps, whom to send to each and their pay. The company is called
## home from the row it went to.

## In the story ledger once the map has been read.
const READ := "realm_map"
## A press this near a camp's mark chooses its row.
const REACH := Vector2(16, 18)
## The most of a foe a row has room for.
const ROW := Vector2(28, 28)
## The corner of each foe's face in the bestiary's drawing of it.
const FACES := {
	"goblin": Vector2(8, 8), "skeleton": Vector2(15, 0), "orc": Vector2(3, 2), "pirate": Vector2(24, 0), "goblin_spear": Vector2(18, 0),
	"troll": Vector2(13, 17), "turncoat": Vector2(18, 0), "yeti": Vector2(4, 12),
}

## The row that isn't a camp, while the crown may still go up there (Ascent):
## where the mountain is on the picture, and his face in his portrait.
const MOUNT := "mount"
const MOUNT_AT := Vector2(93, 34)
const HIS_FACE := Rect2(7, 8, 50, 56)
const HIS_EYE := Rect2(20, 11, 28, 28)

## ledger.json's `realm`: where the camps' marks and the places' names stand
## on the picture.
var _lies: Dictionary = Book.doc("ledger/ledger")["pieces"]["realm"]
## Asked to call the company home: the next E does it.
var _sure := false


func _open() -> void:
	super()
	GameState.mark_seen(READ)


func _title() -> String:
	return "The realm" if GameState.has_seen(Crowning.CROWNED) else "The country round"


func _intro() -> String:
	return "One guard, one camp at a time." if _small() else "One company, one camp at a time."


## A small guard, till the boss of Pixelheim has a whole company to send.
static func _small() -> bool:
	return not Standing.may("company", GameState.progression, GameState.settlement)


func _view() -> String:
	return "realm" if Crowning.lives_in_castle(GameState.settlement) else "realm_village"


func _words_at() -> String:
	return "realm"


func _lay() -> void:
	super()
	for index in rows.size():
		press(Rect2(_at(rows[index]["camp"]) - Vector2(REACH.x / 2.0, REACH.y - 3.0), REACH), _touched.bind(index))


func _info() -> String:
	var state := GameState.settlement
	var free := Realm.camps().filter(func(entry: Dictionary) -> bool: return Realm.is_free(entry["id"], state)).size()
	var lines: Array[String] = [Text.t("Camps free: %d of %d.") % [free, Realm.camps().size()]]
	var with := Realm.joined(state).map(func(entry: Dictionary) -> String: return entry["name"])
	if not with.is_empty():
		lines.append((Text.t("With the crown: %s.") if GameState.has_seen(Crowning.CROWNED) else Text.t("With Pixelheim: %s.")) % Text.listed(PackedStringArray(with)))
	var gone := Realm.camp(_away())
	if gone.is_empty():
		lines.append(Text.t("The guard is home. It has polished everything twice.") if _small() else Text.t("The company is home. It has polished everything twice."))
	elif gone["alone"]:
		lines.append((Text.t("The guard is out: %s.") if _small() else Text.t("The company is out: %s.")) % gone["land"] + " " + Text.t("Lend them a hand, or they'll bring the news in the morning."))
	else:
		lines.append(Text.t("The company is out: %s. It won't start without you.") % gone["land"])
	return "\n".join(lines)


func _rows() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if Ascent.may_order(GameState):
		out.append({
			"camp": MOUNT, "picture": Ink.part(Faces.of("fafnyr"), HIS_EYE), "label": Text.t("The Ashen Mountain"),
			"done": false, "enabled": true, "why": "", "action": _march, "note": Text.t("TONIGHT"), "line": Ascent.words()["row"]["line"], "words": Ascent.words()["row"]["words"],
		})
	for entry: Dictionary in Realm.camps():
		var id: String = entry["id"]
		var free := Realm.is_free(id, GameState.settlement)
		var there := id == _away()
		var why := "" if there else Realm.blocker(entry, GameState)
		var row := {
			"camp": id, "picture": _figure(entry["foe"]), "label": entry["land"], "done": free, "enabled": why == "", "why": why,
			"action": _call_home if there else _send.bind(id),
		}
		if free or there:
			row["note"] = Text.t("FREE") if free else Text.t("THE GUARD IS THERE") if _small() else Text.t("THE COMPANY IS THERE")
		else:
			row["cost"] = {"gold": entry["cost"]}
		out.append(row)
	return out


func _card(row: Dictionary) -> Dictionary:
	if row["camp"] == MOUNT:
		return super(row).merged({"picture": null, "face": Ink.part(Faces.of("fafnyr"), HIS_FACE)}, true)
	var entry := Realm.camp(row["camp"])
	var led := Text.t("Led by %s") if entry["alone"] else Text.t("Led by %s, and you")
	return super(row).merged({
		"line": led % Guard.one(entry["lead"])["name"], "picture": null,
		"face": Ink.part(art("beasts/" + String(entry["foe"])), Rect2(FACES[entry["foe"]], Vector2(50, 56))),
		"words": Standing.addressed(entry["report"]) if row["done"] else entry["sent"] if row["camp"] == _away() else entry["words"],
	}, true)


func _verb() -> String:
	if resting or rows[selected]["done"]:
		return ""
	if rows[selected]["camp"] == MOUNT:
		return Text.t("march")
	return Text.t("call home") if rows[selected]["camp"] == _away() else Text.t("send")


func _select(index: int) -> void:
	_sure = false
	super(index)


## The marks stand on the picture, the chosen row's over the others.
func _show_view() -> void:
	super()
	var on := sheet("view")
	for place: String in _lies["names"]:
		var name := Book.ink(Realm.place(place).get("name", Catalog.place_name(place)), 16, UiStyle.INK, true)
		name.add_theme_color_override("font_outline_color", Color("f6e6bf"))
		name.add_theme_constant_override("outline_size", 6)
		on.add_child(name)
		var middle := (Vector2(marks["view"][0], marks["view"][1]) + Vector2(_lies["names"][place][0], _lies["names"][place][1])) * Book.PX
		name.position = (middle - name.get_minimum_size() / 2.0).round()
	var chosen := {} if resting else rows[selected]
	for row in rows:
		if row != chosen:
			on.add_child(_mark(row))
	if not chosen.is_empty():
		on.add_child(Book.drawn(art("ledger/realm_ring"), _at(chosen["camp"]) - Vector2(10, 14)))
		var mark := _mark(chosen)
		on.add_child(mark)
		if not GameState.settings.reduce_motion:
			var stands := mark.position
			mark.position.y -= 3 * Book.PX
			mark.create_tween().tween_property(mark, "position", stands, 0.22).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)


func _mark(row: Dictionary) -> TextureRect:
	var picture := art("ledger/realm_" + ("company" if row["camp"] == _away() else "free" if row["done"] else "foe"))
	return Book.drawn(picture, _at(row["camp"]) - Vector2(floorf(picture.get_width() / 2.0), picture.get_height() - 1.0))


## Where a camp's mark has its foot, on the page.
func _at(id: String) -> Vector2:
	return Vector2(marks["view"][0], marks["view"][1]) + (MOUNT_AT if id == MOUNT else Vector2(_lies["camps"][id][0], _lies["camps"][id][1]))


## The crown points at the mountain: the map is put away, and the army's captain
## asks whether it is sure.
func _march() -> String:
	close()
	March.ask.call_deferred(get_tree().current_scene as World)
	return ""


static func _away() -> String:
	return Realm.out(GameState.settlement).get("camp", "")


func _send(id: String) -> String:
	var line := Realm.send(id, GameState)
	if line != "":
		Sound.play("fund")
		# E pressed on would ask to call them home, and do it.
		hush()
		# The card tells the rest, and the plate under the map.
		return Text.t("They're on their way.")
	return ""


func _call_home() -> String:
	if not _sure:
		_sure = true
		hush()
		return Text.t("Call them home? Their pay stays spent. Press %s again.") % Controls.shown("E")
	_sure = false
	Realm.recall(GameState)
	return Text.t("They're home. They'd packed sandwiches.")


## A foe as the hero meets it, for its row: all that is drawn of it, or of one
## too large for a row as much round its head.
static func _figure(kind: String) -> Texture2D:
	var frames := Figures.still(Figures.monster(kind))
	var idle := Figures.pick(frames, "idle", "down")
	var whole := frames.get_frame_texture(idle, 0) as AtlasTexture
	var drawn := Rect2(Ink.used(whole))
	var size := drawn.size.min(ROW)
	var head := Ink.head(frames, idle).get_center() + whole.get_size() / 2.0
	return Ink.part(whole, Rect2((head - size / 2.0).round().clamp(drawn.position, drawn.end - size), size))

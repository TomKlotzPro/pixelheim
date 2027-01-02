class_name FaceScreen
extends GestureScreen
## areas: screen trade
## Somebody with the hero's plate in front of them, seen from across the table: they look at it, they chew
## with their eyes shut, and then one sees their face. What they say is their own (cooking.json), and when
## it was theirs the notebook keeps it. For Sela's last piece it is a whole table, one after the other, each
## with something of their own on it. Drawn by tools/portraits/tasters.py, the room by tools/hand/pan.py.

const NODE := "face_screen"
const ART := "tasters"
const SIZE := Vector2(214, 120)
## Twice as near as the pan was.
const NEAR := 6
const SITS := Vector2(107, 92)
const PLATE := Vector2(107, 104)
const LOOKS_S := 1.3
const CHEWS_S := 1.7
## How the last of them took it, for the report.
static var went := ""
enum { LOOKS, CHEWS, SAYS }

## Who is at the table: {"id", "face", "says", "took"} each, in Afternoons' grades.
var table: Array[Dictionary] = []
var dish := {}
var who := 0
var doing := LOOKS
var since := 0.0
var picture: Picture
var called: Label


## The plate the hero carries, set down before `ids`; `says`, what the one of a whole table who minds has to say of it.
static func serve(world: World, ids: Array, says := "") -> FaceScreen:
	var screen := FaceScreen.new()
	screen.name = NODE
	screen.dish = Cooking.plate(GameState.hero)
	var seven: Dictionary = Cooking.data()["seven"]
	for id: String in ids:
		if says != "":
			screen.table.append({"id": id, "face": seven[id]["face"], "says": says, "took": Afternoons.POOR})
		elif ids.size() > 1:
			screen.table.append({"id": id, "face": seven[id]["face"], "says": seven[id]["says"], "took": Afternoons.SUPERB})
		else:
			screen.table.append({"id": id, "face": Cooking.eater(id)["face"], "says": Cooking.said(id, screen.dish), "took": Cooking.liked(id, screen.dish)})
	screen.on_done = eaten.bind(screen)
	world.add_child(screen)
	return screen


static func playing(world: World) -> FaceScreen:
	return world.get_node_or_null(NODE) as FaceScreen


## Eaten: theirs, it is written down in their own words, and the piece it was for goes on.
static func eaten(_grade_of: int, screen: FaceScreen) -> void:
	var first := screen.table[0]
	var made: int = screen.dish["grade"]
	var theirs: bool = first["took"] == Afternoons.SUPERB and made > Afternoons.POOR
	went = "%s %s" % [first["id"], "theirs" if theirs else ["minds", "polite", "burnt"][first["took"]]]
	var waited: bool = theirs and Cooking.hungry(GameState).get("id", "") == first["id"]
	Cooking.set_down(GameState.hero)
	for one in screen.table:
		if one["took"] == Afternoons.SUPERB and theirs and not Cooking.eater(one["id"]).is_empty() and Trades.find(Cooking.ID, one["id"], GameState.hero):
			# One more thing found for somebody, whom nobody had asked.
			Thanks.give("want", GameState, 1, one["id"] + ":")
	if waited:
		GameState.pack.gold += Cooking.PAYS
		GameState.pack_changed()
		Sound.play("coin_gain")
		GameState.message.emit(Text.t("+%d gold") % Cooking.PAYS)
	var tale := Cooking.lesson(Cooking.CARRY, GameState)
	if tale != "" and first["id"] in Cooking.LESSONS[tale]:
		if theirs:
			Tales.keep(tale, "grade", made, GameState)
			Tales.go_on(tale, GameState)
		else:
			# Back to the fire: there is another pan where that one came from.
			Tales.keep(tale, "again", true, GameState)
			Tales.go_on(tale, GameState, Cooking.COOK)
	GameState.save_now()


func _open() -> void:
	_lay(SIZE, Rect2(60, 10, 307, 50))
	stage.scale = Vector2.ONE * NEAR
	var behind := Sprite2D.new()
	behind.centered = false
	behind.texture = load("res://assets/world/pan_table.png")
	_put_on(behind)
	picture = Picture.new()
	picture.of = self
	_put_on(picture)
	word.vertical_alignment = VERTICAL_ALIGNMENT_TOP


func _grade() -> int:
	return int(dish["grade"])


func _command(event: InputEvent) -> Callable:
	return _on if event.is_action_pressed("interact") or event.is_action_pressed("attack") else Callable()


func _touched(_at: Vector2) -> void:
	_on()


func _on() -> void:
	if doing != SAYS or since < 0.6:
		return
	if who + 1 < table.size():
		who += 1
		doing = LOOKS
		since = 0.0
		word.text = ""
	else:
		close()


## Nobody takes a plate back once they have begun.
func _closes_on(event: InputEvent) -> bool:
	return doing == SAYS and who == table.size() - 1 and super(event)


func _going(delta: float) -> void:
	since += delta
	# A whole table doesn't wait for one another.
	var quick := 1.0 if table.size() == 1 else 1.9
	match doing:
		LOOKS:
			if since > LOOKS_S / quick:
				doing = CHEWS
				since = 0.0
				Sound.play("item_use", true, 0.9, -10.0)
		CHEWS:
			if since > CHEWS_S / quick:
				_tells()
		SAYS:
			if bot and since > 1.6 or table.size() > 1 and since > 2.6 and who + 1 < table.size():
				_on()
	picture.queue_redraw()


func _tells() -> void:
	doing = SAYS
	since = 0.0
	word.text = table[who]["says"]
	_word_left = 0.0
	match int(table[who]["took"]):
		Afternoons.SUPERB:
			Sound.play("quest_done" if who == 0 else "feat", false, 1.0 + who * 0.06, -5.0)
		Afternoons.POOR:
			Sound.play("ui_deny", true, 0.8, -6.0)
		_:
			Sound.play("ui_page", true, 1.0, -6.0)


func _keys_now() -> String:
	return "" if doing != SAYS or since < 0.6 else "{key:interact}  go on"


## Of the harness's report.
func told() -> String:
	return "%s %s" % [table[who]["id"], ["looks", "chews", "says"][doing]]


class Picture:
	extends Control

	var of: FaceScreen


	func _draw() -> void:
		var them := of.table[of.who]
		var took: int = them["took"]
		var look: String = ["looks_", "chews_", ["minds_", "looks_", "loves_"][took]][of.doing] + them["face"]
		var frame := 0
		var sits := SITS
		if of.doing == CHEWS and not of.still:
			frame = int(of.since * 4.0) % 2
			sits.y += frame
		elif of.doing == LOOKS:
			# They come down to it.
			sits.y += roundf(3.0 * smoothstep(0.3, 1.0, of.since)) if not of.still else 2.0
		elif took == Afternoons.SUPERB:
			sits.y -= roundf(absf(sin(of.since * 7.0)) * 3.0 * maxf(0.0, 1.0 - of.since * 1.2)) if not of.still else 0.0
		elif took == Afternoons.POOR:
			sits += Vector2(-2, 1)
		if of.doing == SAYS and took == Afternoons.SUPERB:
			# It gets lighter in here.
			draw_rect(Rect2(Vector2.ZERO, SIZE), Color("ffe2a0", 0.2 * smoothstep(0.0, 0.5, of.since)))
		GestureScreen.piece_on(self, ART, look, frame, sits)
		draw_texture_rect_region(load("res://assets/world/pan_table.png"), Rect2(0, 90, SIZE.x, 30), Rect2(0, 90, SIZE.x, 30))
		GestureScreen.piece_on(self, PanScreen.ART, "plate_near", 0, PLATE)
		var eaten := of.doing == SAYS and took == Afternoons.SUPERB
		if not eaten:
			PanScreen.heap(self, of.dish, PLATE, 0.62)
			PanScreen.steams(self, PLATE + Vector2(0, 2), GameClock.seconds(), of.still)

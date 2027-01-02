class_name BowlsGround
extends Node2D
## areas: travel town
## A bowls ground where it is laid: the shell in its frame, the pig asleep on it, the
## balls in a row where one throws from (E takes them up), the slate with the score and
## the cups won. A game on it is BowlsGame's, its rules Bowls'.

const ART := "isle_pirates"
const TILE := 16
const NAME := "bowls_ground"
## Where the balls lie between games, on the ground.
const RACK := Vector2(22.0, 46.0)
## What a game is worth either way, in gold.
const STAKE := 10

var world: World
var cells := Rect2i()
var rows: Array = []
var game: BowlsGame = null
var pig: AnimatedSprite2D
var bed := Vector2.ZERO
var slate: Node2D
## Under everybody: the chalk of the game.
var chalk: Node2D
var score: Array[int] = [0, 0]
var _rack: Array[Node2D] = []
## Over the balls till a first game is played, as over anybody with a word for the hero.
var _asks: Sprite2D
## Seconds ashore before whoever is to be the partner calls across: the isle's name read.
var _calls_in := 2.8
var _called: Label
## The map it is laid on: the Offing's is drawn beside Saltmere too.
var _on := ""


## Laid over `on` of `view`'s cells in `art`, its slate standing on `board`, for those of
## `players` (isle_pirates.json) in turn.
func lay(view: MapView, on: Rect2i, art: String, board: Vector2i, players: Array) -> void:
	name = NAME
	add_to_group(NAME)
	add_to_group("decor")
	y_sort_enabled = true
	cells = on
	_on = String(view.data.id)
	rows = players
	position = Vector2(on.position * TILE)
	var flat := WorldArt.sprite(ART, art)
	flat.position = position
	flat.add_to_group("decor")
	view.under.add_child(flat)
	chalk = Node2D.new()
	chalk.position = position
	chalk.add_to_group("decor")
	view.under.add_child(chalk)
	chalk.draw.connect(func() -> void:
		if game != null:
			game.draw_chalk(chalk)
		elif Tales.beat(TALE, GameState).get("id", "") in ["pig", "choose"]:
			_cross())
	slate = WorldArt.sprite(ART, "slate")
	slate.position = Vector2(board * TILE) + Vector2(TILE / 2.0, TILE - 2.0) - position
	slate.draw.connect(_chalk_score)
	add_child(slate)
	pig = FarmAnimals.stand("pig", "left")
	bed = size() * Vector2(0.72, 0.52)
	pig.position = bed
	pig.play("sleep_left")
	add_child(pig)
	for i in 3:
		var ball := WorldArt.sprite(ART, "ball_ours" if i < 2 else "ball_theirs")
		ball.position = RACK + Vector2(i * 11 - 11, i % 2)
		add_child(ball)
		_rack.append(ball)
	if not GameState.has_seen("bowls:played"):
		_asks = Npc.mark_sprite("offer", false)
		_asks.position = (RACK - Vector2(_asks.texture.get_width() / 2.0, 16.0 + _asks.texture.get_height())).round()
		add_child(_asks)
	view.actors.add_child(self)
	if art == "court":
		# After the answer given in it is kept (Talks).
		GameState.dialogue_closed.connect(_talked, CONNECT_DEFERRED)
		_dress()


## Nobody who lands here knows yet that they are the one who was missing.
func _process(delta: float) -> void:
	if _asks == null or world == null or world.map == null or world.map.id != _on:
		return
	# Nor under the key's own plate.
	_asks.visible = game == null and not GameState.has_seen("bowls:played") and not (_by_rack(world.player_cell) or _by_rack(world.interaction.facing_cell()))
	if _calls_in <= 0.0 or world.player.aloft or Screen.holds() > 0 or not cells.grow(7).has_point(world.player_cell):
		return
	_calls_in -= delta
	for who: Npc in get_tree().get_nodes_in_group("npcs") if _calls_in <= 0.0 else []:
		if who.data["id"] == Text.doc(ART)["partner"]["id"]:
			_called = world.fx.say(Text.t("You there! We're one short!"), who.position + Vector2(0, -34))


func size() -> Vector2:
	return Vector2(cells.size * TILE)


static func of(from: World) -> BowlsGround:
	var ground := from.get_tree().get_first_node_in_group(NAME) as BowlsGround
	if ground != null:
		ground.world = from
	return ground


## Whom one plays today: another each day.
func today() -> Dictionary:
	return rows[Gathering.day_of(GameState.world.steps) % rows.size()]


## The parrot, who repeats what he believes he heard.
func squawk(words: String) -> void:
	var bird := get_parent().get_node_or_null("perch_13") as Node2D
	if bird != null and words != "":
		world.fx.say(words, bird.position + Vector2(8, -58))
		Sound.play("animal_hen", true, 1.7, -8.0)


func name_of(id: String) -> String:
	return String(Npcs.by_id(id, []).get("name", ""))


# --- E --------------------------------------------------------------------------

func _by_pig(cell: Vector2i) -> bool:
	return game == null and Rect2(position + pig.position - Vector2(20, 18), Vector2(40, 30)).has_point(Packs.middle(cell))


func _by_rack(cell: Vector2i) -> bool:
	return game == null and Rect2i(cells.position + Vector2i(0, 1), Vector2i(3, 3)).has_point(cell)


func prompt(cell: Vector2i) -> Variant:
	if _by_pig(cell):
		return Rect2(position + pig.position - Vector2(12, 14), Vector2(24, 16))
	return Rect2(position + RACK - Vector2(16, 12), Vector2(32, 14)) if _by_rack(cell) else null


func take(cell: Vector2i) -> bool:
	# Answered: nothing of it is left hanging behind the box.
	if is_instance_valid(_called):
		_called.queue_free()
	if _by_pig(cell):
		_look_under()
		return true
	if not _by_rack(cell):
		return false
	var against := today()
	var box := DialogueBox.new()
	# The whole of the rules, the first time.
	var rules: Array = [] if GameState.has_seen("bowls:played") else [
		Text.t("The pig's the jack. Nearest to it wins. And nobody wakes it."),
		Controls.say(Text.t("We cheat. It's tradition. See it done, press {key:interact}, and it costs us a ball.")),
	]
	box.npc = Npcs.by_id(against["id"], []).merged({"id": "bowls", "lines": rules + [against["says"]["start"]], "linesWhen": [], "once": []}, true)
	box.choices = [Text.t("A short one, to seven"), Text.t("The proper length, to thirteen"), Text.t("Another time")]
	box.on_choice = func(index: int) -> void:
		if index < 2:
			GameState.dialogue_closed.connect(func(_who: String) -> void: begin([7, 13][index]), CONNECT_ONE_SHOT)
	world.add_child(box)
	return true


func begin(to: int) -> void:
	if game != null:
		return
	game = BowlsGame.new()
	game.ground = self
	game.world = world
	game.against = today()
	game.bowls = Bowls.new(size(), to)
	game.y_sort_enabled = true
	_racked(false)
	add_child(game)


## The game put away, won, lost or left.
func over() -> void:
	game = null
	_racked(true)
	chalk.queue_redraw()
	slate.queue_redraw()


func _racked(on: bool) -> void:
	for ball in _rack:
		ball.visible = on


# --- The treasure (tale_pirates.json) ---------------------------------------------

const TALE := "pirates"


## One of the five heard out: their piece goes up on the slate; the fifth, and the
## map is whole.
func _talked(who: String) -> void:
	_dig_pays()
	if not Tales.at(TALE, "hear", GameState) or not Text.doc(ART)["pieces"].has(who):
		return
	var heard := _heard()
	if who in heard:
		return
	heard.append(who)
	Tales.keep(TALE, "heard", heard, GameState)
	Sound.play("ui_tick")
	if heard.size() == Text.doc(ART)["pieces"].size():
		Tales.go_on(TALE, GameState)
		world.messages.flash(Text.t("The map is whole, on the slate. It doesn't point at the sea. It points at the pig."))
		chalk.queue_redraw()
	slate.queue_redraw()


func _heard() -> Array:
	return (Tales.kept(TALE, "heard", GameState, []) as Array).duplicate()


## E on the pig, which one doesn't do.
func _look_under() -> void:
	Sound.play("animal_pig", true)
	if Tales.at(TALE, "pig", GameState):
		Tales.go_on(TALE, GameState)
		world.messages.flash(Text.t("Under the pig, scratched in the shell: a cross. The pig opens one eye. It has always known."))
	else:
		world.messages.flash(Text.t("The pig is the jack. Nobody moves the pig."))


## Dug up: what was in it, the once.
func _dig_pays() -> void:
	if GameState.has_seen("tale:pirates:dig") and not Tales.kept(TALE, "paid", GameState, false):
		Tales.keep(TALE, "paid", true, GameState)
		var gold := GameState.pack.earn(DUG)
		GameState.pack_changed()
		GameState.save_now()
		Sound.play("ring_prize")
		world.messages.flash(Text.t("The chest: %d gold for the finder, nine spoons, and seven pairs of very old boots.") % gold)
	_dress()


const DUG := 180


## What the choice left: the pig's cushion, or the chest in the sun and the ground's bump.
func _dress() -> void:
	if GameState.has_seen("tale:pirates:leave") and not pig.has_node("cushion"):
		var cushion := WorldArt.sprite(ART, "cushion")
		cushion.name = "cushion"
		cushion.show_behind_parent = true
		cushion.position = Vector2(0, 2)
		pig.add_child(cushion)
	elif GameState.has_seen("tale:pirates:dig") and not has_node("chest"):
		var chest := WorldArt.sprite(ART, "chest")
		chest.name = "chest"
		chest.position = size() + Vector2(-34, 34)
		add_child(chest)
	chalk.queue_redraw()


## Under the pig: two strokes with a boot's heel.
func _cross() -> void:
	for way: float in [-1.0, 1.0]:
		chalk.draw_line(pig.position - Vector2(16 * way, 8), pig.position + Vector2(16 * way, 8), BowlsGame.CHALK, 2.0)


## The map on the slate, a stroke for each who was heard.
func _chalk_map(at: Vector2) -> void:
	slate.draw_polyline(PackedVector2Array([at + Vector2(3, 9), at + Vector2(10, 3), at + Vector2(27, 2), at + Vector2(38, 7), at + Vector2(37, 15), at + Vector2(24, 19), at + Vector2(8, 17), at + Vector2(3, 9)]), Color(CHALK, 0.6), 1.0)
	for who: String in _heard():
		match String(Text.doc(ART)["pieces"][who]):
			"north":
				slate.draw_line(at + Vector2(33, 16), at + Vector2(33, 7), CHALK, 1.0)
				slate.draw_polyline(PackedVector2Array([at + Vector2(31, 9), at + Vector2(33, 7), at + Vector2(35, 9)]), CHALK, 1.0)
			"tree":
				slate.draw_arc(at + Vector2(11, 7), 2.5, 0.0, TAU, 10, CHALK, 1.0)
				slate.draw_line(at + Vector2(11, 9), at + Vector2(11, 13), CHALK, 1.0)
			"steps":
				slate.draw_dashed_line(at + Vector2(8, 15), at + Vector2(21, 12), CHALK, 1.0, 2.0)
			"moon":
				for i in 3:
					slate.draw_arc(at + Vector2(18 + i * 5, 5), 1.5, 0.0, TAU, 8, CHALK, 1.0)
			"flat":
				for way: float in [-2.0, 2.0]:
					slate.draw_line(at + Vector2(24 - way, 10), at + Vector2(24 + way, 14), CHALK, 1.0)


# --- The slate ------------------------------------------------------------------

## The score in strokes, ours over theirs, five to a gate; and on the shelf what was won.
func _chalk_score() -> void:
	var about := WorldArt.about(ART, "slate")
	var foot := WorldArt.foot(ART, "slate")
	var board := Vector2(about["board"][0], about["board"][1]) - foot
	var mapped: bool = game == null and Tales.beat(TALE, GameState).get("id", "") in ["hear", "pig"] and rows[0]["id"] == "pirate_agatha"
	if mapped:
		_chalk_map(board)
	for side in 2 if game != null or (not mapped and maxi(score[0], score[1]) > 0) else 0:
		var at := board + Vector2(4, 2 + side * 11)
		# Whose it is: a ball of theirs, as it lies on the shell.
		slate.draw_circle(at + Vector2(0, 4), 3.0, [Color("8fb4d8"), Color("d8956b")][side])
		slate.draw_rect(Rect2(at + Vector2(-1, 2), Vector2(1, 1)), CHALK)
		for i in score[side]:
			var x := at.x + 6 + (i % 5) * 2 + i / 5 * 12
			if i % 5 == 4:
				slate.draw_line(Vector2(x - 9, at.y + 6), Vector2(x, at.y + 1), CHALK, 1.0)
			else:
				slate.draw_rect(Rect2(x, at.y + i % 2, 1, 6), CHALK)
	var shelf := Vector2(about["shelf"][0], about["shelf"][1]) - foot
	for row: Dictionary in rows:
		if int(row["cup"]) >= 0 and GameState.has_seen("bowls:won:" + row["id"]):
			var cup := "cup_%d" % int(row["cup"])
			slate.draw_texture(WorldArt.texture(ART, cup), shelf + Vector2(4 + int(row["cup"]) * 11, 1) - WorldArt.foot(ART, cup))


const CHALK := Color(0.96, 0.95, 0.88, 0.9)

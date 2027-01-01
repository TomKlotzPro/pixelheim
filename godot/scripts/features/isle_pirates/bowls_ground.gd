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


## Laid over `on` of `view`'s cells in `art`, its slate standing on `board`, for those of
## `players` (isle_pirates.json) in turn.
func lay(view: MapView, on: Rect2i, art: String, board: Vector2i, players: Array) -> void:
	name = NAME
	add_to_group(NAME)
	add_to_group("decor")
	y_sort_enabled = true
	cells = on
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
			game.draw_chalk(chalk))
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
	view.actors.add_child(self)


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


func name_of(id: String) -> String:
	return String(Npcs.by_id(id, []).get("name", ""))


# --- E --------------------------------------------------------------------------

func _by_rack(cell: Vector2i) -> bool:
	return game == null and Rect2i(cells.position + Vector2i(0, 1), Vector2i(3, 3)).has_point(cell)


func prompt(cell: Vector2i) -> Variant:
	return Rect2(position + RACK - Vector2(16, 12), Vector2(32, 14)) if _by_rack(cell) else null


func take(cell: Vector2i) -> bool:
	if not _by_rack(cell):
		return false
	var against := today()
	var box := DialogueBox.new()
	box.npc = Npcs.by_id(against["id"], []).merged({"id": "bowls", "lines": [against["says"]["start"]], "linesWhen": [], "once": []}, true)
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


# --- The slate ------------------------------------------------------------------

## The score in strokes, ours over theirs, five to a gate; and on the shelf what was won.
func _chalk_score() -> void:
	var about := WorldArt.about(ART, "slate")
	var foot := WorldArt.foot(ART, "slate")
	var board := Vector2(about["board"][0], about["board"][1]) - foot
	for side in 2:
		var at := board + Vector2(4, 2 + side * 11)
		slate.draw_rect(Rect2(at + Vector2(-2, 2), Vector2(2, 3)), [Color("8fb4d8"), Color("d8956b")][side])
		for i in score[side]:
			var x := at.x + 3 + (i % 5) * 2 + i / 5 * 13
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

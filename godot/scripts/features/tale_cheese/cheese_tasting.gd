class_name CheeseTasting
extends CheeseStage
## areas: town story quest night
## The evening Bram's cheese is opened, on the square: a table, two candles, and
## a saw. The hero saws (E, and it rings like the bell before it gives), says who
## gets the first slice, and then nobody speaks for a while.

const TABLE := Vector2(40.5 * 16, 33 * 16 - 2)
## Who comes, their sheet, where their feet are from the table's, and the way
## they face.
const GUESTS: Array = [
	["villager_bram", "bram", Vector2(-40, 2), "right"], ["gudrun", "gudrun", Vector2(41, 0), "left"], ["settler_tomas", "tomas", Vector2(22, -15), "down"],
	["sela", "sela", Vector2(-21, -15), "down"], ["mayor", "mayor", Vector2(60, 10), "left"], ["kid_pip", "child", Vector2(-27, 20), "right"],
	["kid_nell", "child_alt", Vector2(29, 21), "left"],
]
## Who has the saw and who says it, before the Town brings Gudrun and Old Tomas.
const BEFORE_THEM := {"gudrun": ["villager_ana", "ana"], "settler_tomas": ["settler_mira", "mira"]}
## How far through the saw is after each stroke (the table's pictures): the first
## two do nothing at all but ring.
const STROKES: Array[int] = [1, 1, 2, 3, 4, 5]
const SILENCE_S := 3.2

## "waits", "sawing", "asks", "eats", "done".
var step := "waits"
var strokes := 0
var first := ""
var _table: Sprite2D
var _folk := {}
var _goose: CheeseFolk


func _ready() -> void:
	here = []
	for guest: Array in GUESTS:
		var who: Array = BEFORE_THEM.get(guest[0], guest) if GameState.settlement.town_tier < 3 else guest
		here.append(who[0])
		_folk[guest[0]] = CheeseFolk.stands(self, who[1], TABLE + (guest[2] as Vector2), guest[3], who[0])
	_goose = CheeseFolk.stands(self, "goose", TABLE + Vector2(-50, 24))
	var root := StaticBody2D.new()
	root.position = TABLE
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(54, 10)
	shape.shape = box
	shape.position = Vector2(0, -4)
	root.add_child(shape)
	_table = WorldArt.sprite(CheeseWheel.ART, "table")
	_table.material = Juice.fighter_material()
	root.add_child(_table)
	for x in [-22, 22]:
		root.add_child(Lights.make(Vector2(x, -26), 52.0, Lights.CANDLE, 0.8))
	add_child(root)


## Those the hero is looking at, as it is laid, come to it on their own feet.
func called(from: World) -> void:
	from.fx.dust(TABLE + Vector2(-16, 0))
	from.fx.dust(TABLE + Vector2(16, 0))
	for villager: Npc in from.get_tree().get_nodes_in_group("npcs"):
		for guest: Array in GUESTS:
			var one: CheeseFolk = _folk[guest[0]]
			if one.who == villager.data["id"] and not villager.away and from.camera_rig.in_view(villager.position, 16.0):
				one.goal = one.position
				one.then_face = guest[3]
				one.pace = 60.0
				one.position = villager.position


func prompt() -> Variant:
	return Rect2(TABLE + Vector2(-10, -38), Vector2(20, 20)) if step in ["waits", "sawing"] and near(TABLE, 42.0) else null


func use() -> bool:
	if step not in ["waits", "sawing"] or not near(TABLE, 42.0):
		return false
	step = "sawing"
	world.player.face(TABLE - world.player.position)
	_turn_to(mini(STROKES[strokes], 5))
	Sound.play("bell_ring" if strokes < 2 else "step_wood", false, 2.0 if strokes < 2 else 0.7 + strokes * 0.06, -12.0 if strokes < 2 else -2.0)
	CheeseFolk.hops(_table, 1.0)
	strokes += 1
	if strokes == 2:
		_say("gudrun", Text.t("It's a good saw. It's BEEN a good saw."))
	if strokes == STROKES.size():
		_opens()
	return true


func _turn_to(cut: int) -> void:
	_table.texture = WorldArt.texture(CheeseWheel.ART, "table", cut)


func _say(who: String, text: String) -> void:
	(_folk[who] as CheeseFolk).say(world, text)


func _everyone(does: Callable) -> void:
	for who: String in _folk:
		does.call(_folk[who])


func _opens() -> void:
	step = "asks"
	Sound.play("cheese_thud", false, 0.6)
	_everyone(func(one: CheeseFolk) -> void: one.hop(6.0))
	await wait(0.9)
	var options := [
		{"id": "bram", "label": Text.t("Bram. It's his."), "line": Text.t("Me? I only leaned near it for a year. ...Give me a moment. I need to lean on something.")},
		{"id": "dragon", "label": Text.t("The dragon. He carried it."), "line": Text.t("He had it in his claw, and he gave it back. I'd not have. I'll leave it up by the shrine. He'll know.")},
		{"id": "goose", "label": Text.t("The goose. She ran."), "line": Text.t("She ran furthest. I don't say fastest. Mind your fing- there. She's got it.")},
	]
	talk("villager_bram", [Text.t("The first slice. That's not a small thing. Who's it for?")], func() -> void:
		if first == "":
			step = "sawing"
			strokes = STROKES.size() - 1
		else:
			_taste(), options, func(index: int) -> void: first = options[index]["id"])


func _taste() -> void:
	step = "eats"
	Tales.keep(ID, "first", first, GameState)
	if first == "goose":
		Sound.play("goose", false, 1.0, -4.0)
		_goose.hop(12.0)
	# The first slice goes where it was sent (the dragon's to the table's end, for the
	# shrine), then everybody has theirs.
	_serve({"bram": _folk["villager_bram"], "goose": _goose}.get(first), 0.0)
	await wait(0.8)
	var turn := 0.0
	for who: String in _folk:
		if who != "villager_bram" or first != "bram":
			_serve(_folk[who], turn)
			turn += 0.09
	_everyone(func(one: CheeseFolk) -> void: one.act("give"))
	world.player.face(Vector2.UP)
	await wait(1.1)
	# Nobody speaks.
	_everyone(func(one: CheeseFolk) -> void: one.act("grave"))
	await wait(SILENCE_S)
	_say("settler_tomas", Text.t("...It's got a bit of dragon in it."))
	await wait(1.9)
	_everyone(func(one: CheeseFolk) -> void: one.act("glad"))
	(_folk["kid_pip"] as CheeseFolk).hop()
	(_folk["kid_nell"] as CheeseFolk).hop()
	await wait(0.8)
	step = "done"
	if Tales.beat(ID, GameState).get("id", "") == "open":
		Tales.go_on(ID, GameState)
	CheeseProps.keep(world.view)


## A slice, from the table to the hands of `whom`; nobody: to the table's end.
func _serve(whom: Node2D, after: float) -> void:
	var slice := WorldArt.sprite(CheeseWheel.ART, "slice")
	slice.z_index = 1
	slice.material = Juice.fighter_material()
	add_child(slice)
	var from := TABLE + Vector2(8, -20)
	var to := TABLE + Vector2(-20, -17)
	if whom != null:
		to = whom.position + (Vector2(12, -15) if whom == _goose else Vector2(signf(TABLE.x - whom.position.x) * 5.0, -9))
	slice.position = from
	slice.visible = after == 0.0
	var tween := slice.create_tween()
	tween.tween_interval(after)
	tween.tween_callback(slice.show)
	if GameState.settings.reduce_motion:
		tween.tween_callback(slice.set.bind("position", to))
	else:
		tween.tween_method(func(t: float) -> void: slice.position = from.lerp(to, t) + Vector2(0, -14.0 * sin(t * PI)), 0.0, 1.0, 0.34)
	if whom != null:
		# Eaten, a while into the silence.
		tween.tween_interval(2.4)
		tween.tween_callback(slice.set.bind("texture", WorldArt.texture(CheeseWheel.ART, "slice", 1)))
		tween.tween_interval(1.2)
		tween.tween_callback(slice.queue_free)


## They stay by the table until nobody is looking.
func keep() -> void:
	super()
	if (step == "done" or step == "waits" and not Tales.at(ID, "open", GameState)) and unseen():
		clear()


func describe() -> String:
	return "table %s %d %s" % [step, strokes, first if first != "" else "-"]

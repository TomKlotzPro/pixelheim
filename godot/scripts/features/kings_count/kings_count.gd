class_name KingsCount
extends Node2D
## areas: dungeon combat +vault*
## The Hollow King's count (the Kings' Vault's idea to play with): on his
## floor five of his things lie about his hall, and the one thing nobody ever
## did is put them back. E lifts one over the hero's head, both hands full
## (Player.carrying); E at the pile by his throne puts it back, once he has
## been drawn off it, and he is on it in one stride, stops there and counts
## it aloud. A blow that hurts the hero knocks it out of their hands where
## they stand; one that hurts him makes him lose count, and the last one
## rolls back out. At five he stands down (Foes.stood_down), and the pile
## slides off his stair with him asleep on top, there on every later visit.
## Its numbers are depths.json's (the dungeon's `idea`).
##
## Nothing of the count is saved: it lives with the floor's view, and
## whenever his fight is given up everything is back where it lay. That he
## was settled is the story ledger's (Hunts.settled).

## The cup and the shield are drawn in copper: gilded.
const GILT := {"goblet": Color(1.2, 1.6, 0.65), "plate": Color(1.15, 1.35, 0.8)}
## The pile's stacks of coins, and where each thing put back stands on it.
const COINS: Array[Vector2] = [Vector2(-13, -3), Vector2(13, -3), Vector2(0, -5), Vector2(-7, 3), Vector2(8, 3)]
const PLACES: Array[Vector2] = [Vector2(-1, -17), Vector2(-14, -13), Vector2(12, -13), Vector2(-23, -5), Vector2(22, -5)]
const OVERHEAD := Vector2(0, -36)
## Asleep on top of it: sunk to the knees in his gold, a "Z" by his crown.
const ATOP := Vector2(0, -16)
const SNORE := Vector2(25, -58)
## The picture of his fall he sleeps in: sunk in his robe, the crown on.
const LIES := 3
const ROLL_S := 0.5
const STRIDE_S := 0.25
const FADE_S := 0.4
const SLIDE_S := 1.4
const SAID_S := 1.6

var view: MapView
var world: World
## His things as the hall holds them: {icon, home, node}, and those a roll is
## still carrying back.
var things: Array[Dictionary] = []
var rolling: Array[int] = []
## The one over the hero's head, -1 for none; and those put back, in order.
var carried := -1
var counted: Array[int] = []
## For the report: things put back and blows that cost him one, this visit.
var put := 0
var lost := 0
var _king: Enemy
var _gold: Node2D
var _heap: Array[Sprite2D] = []
var _pile_glint: AnimatedSprite2D
var _fought := false
var _since := 0.0
var _told := false
var _shouted := false
var _said := ""
var _said_at := 0.0
var _over := false


func _init(of_view: MapView) -> void:
	view = of_view
	name = "kings_count"
	_gold = Node2D.new()
	_gold.position = pile()
	add_child(_gold)
	for at in COINS:
		_gold.add_child(_sprite(ItemIcons.texture("gold_pile"), at))
	for each: Dictionary in _numbers()["things"]:
		var icon := String(each["icon"])
		var home := MapView.center(_cell(each))
		var node := PatchesLayer.pickup(ItemIcons.hoard(icon), _cell(each), 1.0)
		var item := node.get_node("item") as Sprite2D
		item.self_modulate = GILT.get(icon, Color.WHITE)
		item.material = Lights.unshaded()
		node.add_child(glint())
		add_child(node)
		things.append({"icon": icon, "home": home, "node": node})
		var back := _sprite(ItemIcons.hoard(icon), PLACES[_heap.size()])
		back.self_modulate = item.self_modulate
		back.visible = false
		_gold.add_child(back)
		_heap.append(back)
	_pile_glint = glint()
	_pile_glint.position.y -= 8.0
	_pile_glint.visible = false
	_gold.add_child(_pile_glint)
	if Hunts.settled(_boss(), GameState.progression.story_seen):
		_sleep(false)


func _exit_tree() -> void:
	_empty_hands()


func _numbers() -> Dictionary:
	return Depths.idea(view.data.id)


func _boss() -> String:
	return Depths.floor_of(view.data.id)["boss"]


static func _cell(at: Dictionary) -> Vector2i:
	return Vector2i(int(at["x"]), int(at["y"]))


static func _sprite(texture: Texture2D, at: Vector2) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.position = at
	sprite.material = Lights.unshaded()
	return sprite


## The glint a quest's find lies under (ChestsLayer._quest_find).
static func glint() -> AnimatedSprite2D:
	var glint := AnimatedSprite2D.new()
	glint.sprite_frames = AshRuins.glint_frames()
	glint.centered = false
	glint.material = Lights.unshaded()
	glint.position = Vector2(-MapView.TILE / 2.0, -MapView.TILE)
	glint.play()
	return glint


func _physics_process(delta: float) -> void:
	if world == null:
		world = get_tree().current_scene as World
	# Drawn ahead, or already left.
	if world == null or world.view != view or _over:
		return
	if _boss() in GameState.progression.hunted:
		_slide_off()
		return
	if not is_instance_valid(_king):
		_meet()
		return
	if carried >= 0 and (world.player.dead or _king.dying):
		drop()
	if _fought and not _king.hunting and not _king.dying:
		put_out()
	_fought = _king.hunting
	_pile_glint.visible = carried >= 0 and clear()
	if _fought and not _told:
		_since += delta
		if _since >= float(_numbers()["toldAfter"]):
			_told = true
			world.messages.log_fight(String(_numbers()["told"]))


## The king of this floor, once he stands on it.
func _meet() -> void:
	for mob: Enemy in get_tree().get_nodes_in_group("mobs"):
		if mob.fighter.get("named", "") == _boss():
			_king = mob
			_king.blow_taken.connect(lose_count)
			if not world.player.blow_taken.is_connected(_knocked):
				world.player.blow_taken.connect(_knocked)


## Whether E has anything to do with it now: only in his fight, which his
## guards come before (Foes.guarded).
func _open() -> bool:
	return world != null and is_instance_valid(_king) and _king.hunting and not _king.dying


## What E would meet, for its cap: the pile while the hero carries and he is
## off it, else the nearest thing within reach; an empty rect for neither.
func target() -> Rect2:
	if not _open():
		return Rect2()
	if carried >= 0:
		return Rect2(pile() - Vector2(20, 14), Vector2(40, 22)) if _by_pile() and clear() else Rect2()
	var near := nearest()
	return Rect2((things[near]["node"] as Node2D).position - Vector2(8, 8), Vector2(16, 16)) if near >= 0 else Rect2()


## E: the thing within reach lifted; the one carried put back at the pile,
## or down anywhere else. False when it is none of this.
func interact() -> bool:
	if not _open():
		return false
	if carried < 0:
		var near := nearest()
		if near < 0 or not world.player.can_act() or world.player.attacking:
			return near >= 0
		lift(near)
	elif _by_pile() and clear():
		put_back()
	elif _by_pile():
		_say(String(_numbers()["mine"]))
		Sound.play("skill_refused")
	else:
		drop()
	return true


## The thing E takes: the nearest to a step ahead of the hero, within reach
## of their feet; -1 for none.
func nearest() -> int:
	var feet := world.player.global_position
	var ahead := feet + world.player.facing * MapView.TILE / 2.0
	var best := -1
	for index in things.size():
		var at := (things[index]["node"] as Node2D).position
		if index in counted or index in rolling or at.distance_to(feet) > _reach():
			continue
		if best < 0 or at.distance_to(ahead) < (things[best]["node"] as Node2D).position.distance_to(ahead):
			best = index
	return best


func _reach() -> float:
	return float(_numbers()["reach"]) * MapView.TILE


func pile() -> Vector2:
	return MapView.center(_cell(_numbers()["pile"]))


func _by_pile() -> bool:
	return world.player.global_position.distance_to(pile()) <= _reach()


## Whether he stands off his pile: nothing goes back under his feet.
func clear() -> bool:
	return _king.global_position.distance_to(pile()) > float(_numbers()["clear"]) * MapView.TILE


## Over the hero's head.
func lift(index: int) -> void:
	carried = index
	var hero := world.player
	(things[index]["node"] as Node2D).visible = false
	var over := _sprite(ItemIcons.hoard(things[index]["icon"]), OVERHEAD)
	over.self_modulate = GILT.get(things[index]["icon"], Color.WHITE)
	# Over him too: carried round behind the king, it was gone from sight.
	over.z_index = 20
	hero.add_child(over)
	hero.carrying = over
	hero.carry_pace = float(_numbers()["pace"])
	Sound.play("pickup")
	if not _shouted:
		_shouted = true
		_say(String(_numbers()["back"]))


## Out of their hands by a blow, and said so.
func _knocked() -> void:
	if carried >= 0:
		world.fx.float_text(Text.t("Dropped!"), world.player.global_position + OVERHEAD, UiStyle.CREAM, false, world.player)
	drop()


## Out of the hero's hands, on the ground where they stand.
func drop() -> void:
	if carried < 0:
		return
	_lay(carried, MapView.center(Packs.cell_of(world.player.global_position)))
	_empty_hands()
	Sound.play("hit_blocked")


## On the pile again: he is there in a stride, and counts it.
func put_back() -> void:
	counted.append(carried)
	_heap[carried].visible = true
	_empty_hands()
	put += 1
	Sound.play("coin_gain")
	(_king.brain as EliteBrain).stand_still(float(_numbers()["rest"]))
	_king.face(pile() - _king.global_position)
	_king.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).tween_property(_king, "global_position", pile(), STRIDE_S)
	_say(String(_numbers()["counts"][counted.size() - 1]))
	if counted.size() == things.size():
		_king.wounds.stand_down()
		_guards_too()


## His guards, woken with him and still on their feet, lie down when he does:
## nobody goes on fighting for a king asleep. Nothing is paid for them.
func _guards_too() -> void:
	for guard: Enemy in get_tree().get_nodes_in_group("mobs"):
		if guard.spawn_id == _king.named.get("guards", "") and guard.spawn_id != "" and not guard.dying:
			guard.dying = true
			guard.stood_down = true
			guard.wounds.lie_down()


## A blow has hurt him: the last one put back rolls out to where it lay.
func lose_count() -> void:
	if counted.is_empty() or _king.dying:
		return
	var index: int = counted.pop_back()
	lost += 1
	_heap[index].visible = false
	_say(String(_numbers()["loses"][counted.size()]))
	Sound.play("coin_gain")
	var home: Vector2 = things[index]["home"]
	if GameState.settings.reduce_motion:
		_lay(index, home)
		return
	_lay(index, pile())
	rolling.append(index)
	var roll := (things[index]["node"] as Node2D).create_tween()
	roll.tween_property(things[index]["node"], "position", home, ROLL_S).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	roll.tween_callback(rolling.erase.bind(index))


## His fight given up: everything back where it lay.
func put_out() -> void:
	_empty_hands()
	counted.clear()
	for index in things.size():
		_heap[index].visible = false
		_lay(index, things[index]["home"])


func _lay(index: int, at: Vector2) -> void:
	var node := things[index]["node"] as Node2D
	node.position = at
	node.visible = true


func _empty_hands() -> void:
	if carried < 0:
		return
	carried = -1
	if is_instance_valid(world.player) and world.player.carrying != null:
		world.player.carrying.queue_free()
		world.player.carrying = null


## His words, over his head; not the same again over themselves.
func _say(words: String) -> void:
	if words == _said and GameClock.played() - _said_at < SAID_S:
		return
	_said = words
	_said_at = GameClock.played()
	world.fx.float_text(words, _king.global_position + Vector2(0, minf(-26.0, _king.drawing.bar_at)), UiStyle.GOLD, true, _king)


## He is gone, one way or the other: the gold slides off the stair under it,
## with him on top if it is all there.
func _slide_off() -> void:
	_empty_hands()
	if Hunts.settled(_boss(), GameState.progression.story_seen):
		if is_instance_valid(_king):
			_king.hide()
		_sleep(not GameState.settings.reduce_motion)
		return
	_over = true
	var fade := create_tween()
	fade.tween_property(self, "modulate:a", 0.0, FADE_S)
	fade.tween_callback(queue_free)


## All five on the pile and he asleep on it, beside the stair (`bed`): slid
## there, or found there.
func _sleep(slides: bool) -> void:
	_over = true
	for index in things.size():
		(things[index]["node"] as Node2D).visible = false
		_heap[index].visible = true
	_pile_glint.visible = false
	var king := EnemyDrawing.sleeper(_boss(), "right", LIES)
	king.position = ATOP
	_gold.add_child(king)
	_gold.move_child(king, 0)
	_gold.add_child(EnemyDrawing.sleep_cue(SNORE))
	var bed := MapView.center(_cell(_numbers()["bed"]))
	if slides:
		create_tween().tween_property(_gold, "position", bed, SLIDE_S).set_trans(Tween.TRANS_SINE)
	else:
		_gold.position = bed


## The report's count=.
func describe() -> String:
	if _over:
		return "asleep"
	var said := "%d/%d" % [counted.size(), things.size()]
	if carried >= 0:
		said += " carries " + String(things[carried]["icon"])
	return said + " put %d lost %d" % [put, lost]

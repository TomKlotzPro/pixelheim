class_name KingsCount
extends Node2D
## areas: dungeon combat +vault*
## The Hollow King's count (the Kings' Vault's idea to play with): on his
## floor five of his things lie about his hall, and the one thing nobody ever
## did is put them back. E lifts one over the hero's head, both hands full
## (Player.carrying); E at any part of his hoard (`hoard`: the pile he sits
## on, a coffer, a heap, the throne) puts it back once he has been drawn off
## the pile: it flies there, and he is on it in one stride, stops and counts
## it aloud. A blow that hurts the hero knocks it out of their hands, one that
## hurts him makes him lose count, and either way it rolls back to where it
## lay. At five he stands down (Foes.stood_down), and the pile slides
## off his stair with him asleep on top, there on every later visit.
## Its numbers are depths.json's (the dungeon's `idea`).
##
## Nothing of the count is saved: it lives with the floor's view, and
## whenever his fight is given up everything is back where it lay. That he
## was settled is the story ledger's (Hunts.settled).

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
## How long one put back flies to its place on the pile.
const FLIES_S := 0.35
## How many cells round the hero it is looked for a place to put one down.
const LOOKS := 3
const STRIDE_S := 0.25
const FADE_S := 0.4
const SLIDE_S := 1.4
const SAID_S := 1.6
## This far over the hero a word is still on the screen, under a boss's bar.
const IN_SIGHT := 100.0

var view: MapView
var world: World
## The cells that take one back: the pile's first, then all that stands of the
## hoard before it, the ground these stand on, and the glint over each while
## the hero carries one.
var hoard: Array[Vector2i] = []
var _ground: Rect2
var _glints: Array[AnimatedSprite2D] = []
## His things as the hall holds them: {icon, home, node}, and those a roll is
## still carrying back.
var things: Array[Dictionary] = []
var rolling: Array[int] = []
## The one over the hero's head, -1 for none; and those put back, in order.
var carried := -1
var counted: Array[int] = []
## For the report: things put back, and those a blow sent rolling back, this visit.
var put := 0
var lost := 0
var _king: Enemy
var _gold: Node2D
var _heap: Array[Sprite2D] = []
var _fought := false
var _since := 0.0
var _told := false
var _shouted := false
var _said := ""
var _said_at := 0.0
var _words: Node
var _over := false


func _init(of_view: MapView) -> void:
	view = of_view
	name = "kings_count"
	hoard.assign([_cell(_numbers()["pile"]), Depths.find_cell(view.data.id)] + view.data.notes.keys())
	_ground = Rect2(MapView.center(hoard[1]), Vector2.ZERO)
	for cell in hoard.slice(2):
		_ground = _ground.expand(MapView.center(cell))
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
		item.material = Lights.unshaded()
		node.add_child(glint())
		add_child(node)
		things.append({"icon": icon, "home": home, "node": node})
		var back := _sprite(ItemIcons.hoard(icon), PLACES[_heap.size()])
		back.visible = false
		_gold.add_child(back)
		_heap.append(back)
	for cell in hoard:
		var over := glint()
		over.position += _drawn(cell).get_center()
		over.frame = absi(hash(cell)) % over.sprite_frames.get_frame_count("default")
		# Over the coffers and the throne, which stand among the actors.
		over.z_index = 20
		over.visible = false
		add_child(over)
		_glints.append(over)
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
	for over in _glints:
		over.visible = carried >= 0 and clear()
	if _fought and not _told:
		_since += delta
		if _since >= float(_numbers()["toldAfter"]):
			_told = true
			world.messages.log_fight(String(_numbers()["toldAlone" if Finale.leashed(GameState.progression) else "told"]))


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


## Whether he still sits on his pile, his things about the hall only to be
## looked at.
func _asleep() -> bool:
	return world != null and is_instance_valid(_king) and not _king.hunting and not _king.dying


## What E would meet, for its cap: the hoard while the hero carries and he is
## off his pile, else the nearest thing within reach; an empty rect for neither.
func target() -> Rect2:
	if not _open() and not _asleep():
		return Rect2()
	if carried >= 0:
		return _drawn(hoard[place()]) if place() >= 0 and clear() else Rect2()
	var near := nearest()
	return Rect2((things[near]["node"] as Node2D).position - Vector2(8, 8), Vector2(16, 16)) if near >= 0 else Rect2()


## E: the thing within reach lifted; the one carried put back on the hoard, or
## down anywhere else. False when it is none of this.
func interact() -> bool:
	if _asleep() and nearest() >= 0:
		world.messages.log_here(String(_numbers()["dropped"]))
		return true
	if not _open():
		return false
	if carried < 0:
		var near := nearest()
		if near < 0 or not world.player.can_act() or world.player.attacking:
			return near >= 0
		lift(near)
	elif place() >= 0 and clear():
		put_back()
	elif place() >= 0:
		_say(String(_numbers()["waits" if _king.state == EnemyState.CAST and (_king.brain as EliteBrain).telling == EliteBrain.COUNTING else "mine"]))
		Sound.play("skill_refused")
	else:
		drop()
	return true


## The thing E takes, and the part of the hoard it puts one back on (from
## anywhere beside it, a gap between two coffers too); -1 for none.
func nearest(reach := _reach()) -> int:
	return _nearest(range(things.size()).map(func(index: int) -> Vector2: return (things[index]["node"] as Node2D).position if _lies(index) else Vector2.INF), reach)


func place(reach := _reach()) -> int:
	return _nearest(hoard.map(MapView.center), INF if _ground.grow(reach).has_point(world.player.global_position) else reach)


## Of `spots`, the nearest to a step ahead of the hero within `reach` of their
## feet; -1 for none.
func _nearest(spots: Array, reach: float) -> int:
	var feet := world.player.global_position
	var ahead := feet + world.player.facing * MapView.TILE / 2.0
	var best := -1
	for index in spots.size():
		var at: Vector2 = spots[index]
		if at.is_finite() and at.distance_to(feet) <= reach and (best < 0 or at.distance_to(ahead) < (spots[best] as Vector2).distance_to(ahead)):
			best = index
	return best


func _reach() -> float:
	return float(_numbers()["reach"]) * MapView.TILE


## Whether the thing `index` lies on the floor to be taken.
func _lies(index: int) -> bool:
	return index != carried and index not in counted and index not in rolling


## Where the hero is wanted next: at the nearest part of the hoard with one of
## his things in hand, else at the nearest of them.
func next_cell() -> Vector2i:
	if carried >= 0:
		return hoard[place(INF)]
	var near := nearest(INF)
	return Packs.cell_of((things[near]["node"] as Node2D).position) if near >= 0 else Bearing.NOWHERE


## The Next line once it has been said what he wants, and the way there.
func lead() -> Dictionary:
	if not _open() or not (_told or _shouted):
		return {}
	var out := Bearing.at_place(String(_king.fighter["name"]), String(_numbers()["next"]), view.data.id, next_cell())
	out.merge({"place": "", "progress": "%d/%d" % [counted.size(), things.size()], "fight": true}, true)
	return out


func pile() -> Vector2:
	return MapView.center(hoard[0])


## Whether he has been drawn off his pile (`clear`, in cells): any nearer, he
## is still on his gold.
func clear() -> bool:
	return _king.global_position.distance_to(pile()) > float(_numbers()["clear"]) * MapView.TILE


## What stands on the hoard's `cell`, as drawn.
func _drawn(cell: Vector2i) -> Rect2:
	if cell == hoard[0]:
		return Rect2(pile() - Vector2(20, 14), Vector2(40, 22))
	var piece := view.prop_nodes.get(cell) as Sprite2D
	return piece.transform * piece.get_rect() if piece != null else Prompt.pixels(Rect2i(cell, Vector2i.ONE))


## Over the hero's head.
func lift(index: int) -> void:
	carried = index
	var hero := world.player
	(things[index]["node"] as Node2D).visible = false
	var over := _sprite(ItemIcons.hoard(things[index]["icon"]), OVERHEAD)
	# Over him too: carried round behind the king, it was gone from sight.
	over.z_index = 20
	hero.add_child(over)
	hero.carrying = over
	hero.carry_pace = float(_numbers()["pace"])
	Sound.play("pickup")
	if not _shouted:
		_shouted = true
		_say(String(_numbers()["back"]))


## A blow has hurt the hero: what they carry rolls back to where it lay, and he
## loses count as at one on him.
func _knocked() -> void:
	if carried >= 0:
		world.fx.float_text(Text.t("Dropped!"), world.player.global_position + OVERHEAD, UiStyle.CREAM, false, world.player)
		Sound.play("hit_blocked")
		var index := carried
		_empty_hands()
		_roll_back(index, world.player.global_position)
	if _open():
		lose_count()


## Out of the hero's hands, on the ground where they stand.
func drop() -> void:
	if carried < 0:
		return
	_lay(carried, _in_sight(Packs.cell_of(world.player.global_position)))
	_empty_hands()
	Sound.play("hit_blocked")


## Where one put down at `cell` lies: there, or the nearest open floor by it
## that nothing standing is drawn over (one lay whole behind a guard of stone).
func _in_sight(cell: Vector2i) -> Vector2:
	var best := cell
	var least := INF
	for y in range(-LOOKS, LOOKS + 1):
		for x in range(-LOOKS, LOOKS + 1):
			var at := cell + Vector2i(x, y)
			if Vector2(x, y).length() < least and view.data.is_walkable(at) and Packs.can_see(view.data, cell, at) and at not in hoard and not hidden(at) and not range(things.size()).any(func(index: int) -> bool: return _lies(index) and Packs.cell_of((things[index]["node"] as Node2D).position) == at):
				least = Vector2(x, y).length()
				best = at
	return MapView.center(best)


## Whether something that stands further down is drawn over the middle of
## `cell`.
func hidden(cell: Vector2i) -> bool:
	var at := MapView.center(cell)
	return view.prop_nodes.values().any(func(piece: Sprite2D) -> bool: return piece.position.y > at.y and (piece.transform * piece.get_rect()).has_point(at))


## On the pile again: he is there in a stride, and counts it.
func put_back() -> void:
	counted.append(carried)
	var back := _heap[carried]
	back.visible = true
	if not GameState.settings.reduce_motion:
		back.position = world.player.global_position + OVERHEAD - pile()
		back.z_index = 20
		var flies := back.create_tween()
		flies.tween_property(back, "position", PLACES[carried], FLIES_S).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		flies.tween_property(back, "z_index", 0, 0.0)
	_empty_hands()
	put += 1
	Sound.play("coin_gain")
	(_king.brain as EliteBrain).stand_still(float(_numbers()["rest"]))
	_king.face(pile() - _king.global_position)
	_king.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).tween_property(_king, "global_position", pile(), STRIDE_S)
	_say(String(_numbers()["counts"][counted.size() - 1]), pile())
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
	_heap[index].visible = false
	_say(String(_numbers()["loses"][counted.size()]))
	Sound.play("coin_gain")
	_roll_back(index, pile())


## From `at` to where he had it lying.
func _roll_back(index: int, at: Vector2) -> void:
	lost += 1
	var home: Vector2 = things[index]["home"]
	if GameState.settings.reduce_motion:
		_lay(index, home)
		return
	_lay(index, at)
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


## His words, over his head (where he stands, or strides to), or as high as is
## seen from before his hoard; not the same again over themselves, and the
## next in the place of those still up: with the boss bar over them they had
## no room to step clear.
func _say(words: String, from := _king.global_position) -> void:
	if words == _said and GameClock.played() - _said_at < SAID_S:
		return
	_said = words
	_said_at = GameClock.played()
	var over := maxf(from.y + minf(-26.0, _king.drawing.bar_at), world.player.global_position.y - IN_SIGHT)
	if is_instance_valid(_words):
		_words.queue_free()
	world.fx.float_text(words, Vector2(from.x, over), UiStyle.GOLD, true, _king if from == _king.global_position else null)
	_words = world.fx.get_children().back()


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
	for over in _glints:
		over.visible = false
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

class_name Npc
extends AnimatableBody2D
## areas: town story
## A villager: their own sheet (Figures.villager), a body the hero bumps
## into, their work while they stand to the street, and — for wanderers — an
## amble around the pacing loop, walking the way they step. Who they are and
## where they may step comes from Npcs; the world only hosts them.

const TILE := 16
## A pace every four beats: villagers amble roughly every 1.6 s.
const BEAT_SECONDS := 0.4
const STEP_SECONDS := 0.35
## After a step they look the way they walked this long before turning back
## to face the street (PIX-243: they used to snap round the moment they
## stopped).
const LOOK_SECONDS := 0.5
## The body the hero bumps into (_ready says why this shape), at its
## shortest; body_of is each villager's own.
const BODY := Vector2(20, 17)
## How far under their middle the body ends, and the furthest over it that
## it begins: the hero, stopped there, stands a pixel short of the middle
## of the cell above, and walks that row's middle past them, as the next
## column's (PIX-484); higher, and the tallest (Old Hessa, the Mayor, the
## Smith) stopped a hero walking by along the row over them.
const BODY_FOOT := 14.0
const BODY_TOP := -8.0
## A figure's width (the hero's and every villager's, at most), and
## how far under its middle its feet are drawn.
const FIGURE_WIDE := 16.0
const FIGURE_FOOT := FigureArt.GROUND

var world: World
var data: Dictionary
var home := Vector2i.ZERO
## The tile the villager occupies (or is stepping onto).
var cell := Vector2i.ZERO
## The one they come in by (WorldFolk.walk_in), made there; NOWHERE for who is at home.
var comes_by := NOWHERE
var offsets: Array[Vector2i] = []
var sprite: AnimatedSprite2D
## Their walk (PIX-243): frames by the ground the step covers, two steps a
## cell, and the way the last step went.
var gait: Gait
var _step_dir := "down"
var _step: Tween
## Where they stood last tick, the way their idle faces, and how long until
## they turn it back toward the street.
var _was := Vector2.ZERO
var _facing := "down"
var _look_left := 0.0
## The way they face standing still (PIX-627): their data's `face`, else
## the street; a spot on the square turns them to its group's middle
## (Town.gathering_face), so a fête stands in rings that talk, not in rows
## facing the camera.
var rest_face := "down"
## Where those who stand put on their map that day stand (Folk), each a
## cell their pacing keeps clear of (Npcs.offsets_for, PIX-627: Aske paced
## into the fishwife's elbow on market day).
var keep_off := {}
## The villagers' one material (PIX-531): the fighters' shader, so the lights
## rim them as they rim the hero and the foes. A villager is never flashed
## nor dissolved, so all share it, and they still draw together.
static var _rim: ShaderMaterial


## Somebody seated (Crowd: the foot of their seat, in the map's pixels) is
## drawn just before it, this much higher than standing for their hips to be
## on it.
const SEATED_RISE := 10


func seated() -> bool:
	return data.has("seat")


static func rim_material() -> ShaderMaterial:
	if _rim == null:
		_rim = Juice.fighter_material()
	return _rim


func _ready() -> void:
	home = Vector2i(data["x"], data["y"])
	offsets = Npcs.offsets_for(data, world.map, keep_off)
	rest_face = String(data.get("face", rest_face))
	cell = comes_by if comes_by != NOWHERE else home + Npcs.pace_offset(data, offsets, _beat())
	position = place_of(cell)
	reset_physics_interpolation()

	var art := Figures.villager(Faces.drawn_as(data["sprite"]))
	var size: float = art.get("scale", 1.0)
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = Figures.frames(art)
	GameState.dialogue_closed.connect(dress)
	sprite.scale = Vector2.ONE * size
	sprite.position = Vector2(0, Figures.lift(art) * size)
	sprite.material = rim_material()
	if seated():
		sprite.position.y -= SEATED_RISE + int(data.get("rise", 0))
	_idle(rest_face)
	# Offset the idle phase per villager so the square doesn't breathe in unison.
	if sprite.is_playing():
		sprite.frame = Npcs.id_hash(data["id"]) % (sprite.sprite_frames.get_frame_count(sprite.animation) if data.has("pose") else 2)
	if not seated():
		add_child(EnemyDrawing.ground_shadow(sprite, size, sprite.position.y))
		# Their feet block the street lamps' light (PIX-490).
		add_child(NightShadowsLayer.occluder_of(NightShadows.FEET, NightShadows.FOLK))
	add_child(sprite)
	# Their mark keeps over their head as they turn (PIX-268).
	sprite.animation_changed.connect(_place_mark)
	gait = Gait.new(sprite, art, size)
	_was = position

	# The body is the villager's feet and the ground before them, so the hero,
	# whose box is only their feet, stops a step away instead of standing half
	# inside them (from the south the hero's sprite covered the villager's).
	# It ends 6 px into the cell below: the hero, standing there to talk or
	# walking past along that row, clears it by a pixel, their head over the
	# villager's legs, never their face.
	# Either side it runs 10 px (PIX-484): the hero's feet stop 15 px off,
	# clear of a figure 16 px wide, and still walk the next column.
	# Over them it runs as high as their head does (PIX-515, body_of): the
	# hero came 10 px off from above, whoever they were, and stood half
	# over Maren, Bram and Sela, behind them and under their "!".
	_crown = Ink.crown(sprite.sprite_frames, _poses(sprite.sprite_frames), sprite.position, sprite.scale)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	var box := body_of(_crown)
	rect.size = box.size
	shape.shape = rect
	# Somebody seated may have their feet before the cell they keep.
	shape.position = MapView.center(home) - place_of(home) if seated() else box.get_center()
	add_child(shape)
	body = shape
	# One of the crowd stays at what they do: no pace, no mark, no clock.
	if data.has("line"):
		_stay_put()
	if data.get("pose", "") == "feast":
		_stir(data.get("up", false))
	# Laid down after the body is sized from their standing head (body_of).
	if Prologue.pinned(data, GameState.progression.prologue):
		_pin()
	if data.has("lies_in"):
		_lie()
	# Their mark's rank from the start, for Folk to let it show (few_marks).
	_refresh_mark()


## One breath in, or out, of somebody asleep.
const BREATH_S := 1.6


## Asleep in their bed (Homes), a piece of the room's plan: their head on its
## pillow, the covers up to the chin and breathing; still with Reduce motion.
func _lie() -> void:
	sprite.hide()
	body.disabled = true
	unmarked = true
	var bed := SleepScene.Lying.new(data["lies_in"], Figures.pillowed(Faces.drawn_as(data["sprite"])))
	bed.position = Vector2.ZERO
	add_child(bed)
	if GameState.settings.reduce_motion:
		return
	var breath := create_tween().set_loops()
	for drawn: int in [1, 0]:
		breath.tween_callback(bed.lie.bind(1.0, 1.0, true, drawn)).set_delay(BREATH_S)
	# Two in two beds don't breathe as one.
	breath.custom_step(Npcs.id_hash(data["id"]) % 8 * BREATH_S / 4.0)


## Lying pinned under a burning beam on the Night of Ash (PIX-515: Bram
## stood in the street with no beam while his line said he lay under one).
## He lies on his front, head to the west and up, an arm out (his look's
## `lies`, folk_looks.py), the beam down across his hips; FireArt's flames
## stand on its far end, clear of him, with a blaze's light of their own.
## Where the beam's near end lies from his middle, where each flame stands on
## it (from there), and how far its light reaches.
const BEAM_AT := Vector2(1, 17)
const BEAM_FLAMES: Array[Vector2] = [Vector2(13, -34), Vector2(11, -27)]
const BEAM_LIGHT := 44.0
## Where his mark's tail points, from the cell's middle: the top of his
## chest, as low as it goes without hiding him (a head higher, as over a
## villager standing, it was on the face of a hero come down the road).
const PINNED_MARK := Vector2(-6, -6)
## The beam's going (unpin): it shifts, then rolls away east, so far, fading.
const SHIFT := 2.0
const SHIFT_SECONDS := 0.25
const ROLL := 22.0
const ROLL_SECONDS := 0.6
## The middle of a body lying, the beam's and theirs under it: BODY, ending
## at BODY_FOOT; and theirs, out to the hand they hold out (a hero come from
## the west stood behind their face).
const LYING := BODY_FOOT - BODY.y / 2.0
const LYING_WEST := -7.0
## The beam while they lie under it, else null.
var beam: Node2D
## The beam's cell east of them, blocked while it lies there: from the
## east the hero stood in its fire, the flames over their legs.
var _beam_body: CollisionShape2D
## Their standing body, kept while they lie: lying, they stop the hero no
## higher than the beam over them does (PIX-571: Bram's body still ran up to
## his standing head, so a hero come along the beam's top from the east
## caught its corner over him and never reached the open road at his side).
var _stood_body: Array = []


func _pin() -> void:
	sprite.play("lies_down")
	beam = Node2D.new()
	beam.position = BEAM_AT
	beam.add_child(WorldArt.sprite("story", "beam_fallen"))
	var size: Vector2i = FireArt.KINDS["lick"]
	for i in BEAM_FLAMES.size():
		var flame := AnimatedSprite2D.new()
		flame.sprite_frames = FireArt.frames("lick", i % FireArt.VARIANTS)
		flame.centered = false
		flame.offset = Vector2(-(size.x / 2), -size.y)
		flame.position = BEAM_FLAMES[i]
		flame.frame = i * 4
		flame.speed_scale = FireArt.pace({"cell": home, "frame": i}, GameState.settings.reduce_motion)
		flame.material = Lights.unshaded()
		beam.add_child(flame)
		flame.play()
	beam.add_child(Lights.blaze(Vector2.ZERO, BEAM_LIGHT))
	add_child(beam)
	_beam_body = CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = BODY
	_beam_body.shape = rect
	_beam_body.position = Vector2(TILE, LYING)
	add_child(_beam_body)
	_stood_body = [body.shape, body.position]
	body.shape = rect
	body.position = Vector2(LYING_WEST, LYING)


## The beam off them (the hero's shoulder to it: Talks.talk): it
## shifts, rolls away and is gone, and they get up. With Reduce motion it
## only fades. It goes while the talk holds the world still.
func unpin() -> void:
	if not lying():
		return
	beam.process_mode = Node.PROCESS_MODE_ALWAYS
	var tween := beam.create_tween()
	if not GameState.settings.reduce_motion:
		tween.tween_property(beam, "position:x", beam.position.x + SHIFT, SHIFT_SECONDS)
		tween.tween_property(beam, "position:x", beam.position.x + ROLL, ROLL_SECONDS).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.parallel()
	tween.tween_property(beam, "modulate:a", 0.0, ROLL_SECONDS).set_ease(Tween.EASE_IN)
	tween.tween_callback(_stand)


## Whether they still lie under their beam, not yet shifted (PIX-671: a talk
## left after the beam's line finds them up).
func lying() -> bool:
	return beam != null and beam.process_mode != Node.PROCESS_MODE_ALWAYS


func _stand() -> void:
	beam.queue_free()
	beam = null
	_beam_body.queue_free()
	_beam_body = null
	body.shape = _stood_body[0]
	body.position = _stood_body[1]
	_idle("down")
	_place_mark()


## The body of a villager whose head reaches `crown` (from their middle,
## Ink.crown): BODY's, begun high enough that the hero, stopped on it from
## above (the foot of Player.BODY on its top, the feet drawn FIGURE_FOOT
## under the hero's middle), stands over their head, not on it (PIX-515),
## on a whole pixel, and never lower than it was or higher than BODY_TOP
## (the tallest's head then reaches a few pixels up the hero's feet, drawn
## over them).
static func body_of(crown: float) -> Rect2:
	var top := clampf(floorf(crown + Player.BODY_AT.y + Player.BODY.y / 2.0 - FIGURE_FOOT), BODY_TOP, BODY_FOOT - BODY.y)
	return Rect2(-BODY.x / 2.0, top, BODY.x, BODY_FOOT - top)


## Whether their body stands on any of `ground`.
func stands_on(ground: Rect2) -> bool:
	var box := (body.shape as RectangleShape2D).size
	return not away and ground.intersects(Rect2(global_position + body.position - box / 2.0, box))


## What making one who looks like `look` reads off its pictures, read ahead of
## their coming (Arrival.draw_ahead).
static func look_over(look: String) -> void:
	var frames := Figures.frames(Figures.villager(Faces.drawn_as(look)))
	Ink.crown(frames, _poses(frames))


## Every pose they stand and walk in, whichever way they face.
static func _poses(frames: SpriteFrames) -> Array:
	var poses := []
	for way: String in Figures.DIRS:
		poses.append(Figures.pick(frames, "idle", way))
		poses.append(Figures.pick(frames, "walk", way))
	return poses


## Where they are drawn in the world, head to feet, for the E plate to
## stand by (Prompt).
func figure() -> Rect2:
	return Rect2(position.x - FIGURE_WIDE / 2.0, position.y + _crown, FIGURE_WIDE, FIGURE_FOOT - _crown)


## Them and the mark over their head, while they wear one: a title card
## keeps off it (PIX-639: « The Ash Fields » stood over a wayside goblin and
## half his « ! »). Empty without a mark showing.
func marked() -> Rect2:
	if _mark == null or not _mark.visible or away or not visible:
		return Rect2()
	return figure().merge(Rect2(position + _mark.position, _mark.texture.get_size()))


## The highest their head reaches, from their middle (Ink.crown).
var _crown := 0.0
## E's plate stands on them (Prompt): it has their mark's place over
## their head, so the mark waits (PIX-515: both stood there, and from
## above, on the hero).
var prompted := false:
	set(value):
		if prompted == value:
			return
		prompted = value
		if _mark != null:
			_mark.visible = not value
		if data.has("line") and not greeting:
			_idle(_facing if value else rest_face)


## Home for the night (PIX-149): out of sight and out of the way.
var away := false
var body: CollisionShape2D
## Where they're headed on the square at dusk or on a festival day
## (PIX-159), or NOWHERE.
const NOWHERE := Vector2i(-1, -1)
var gather_at := NOWHERE
var _last_beat := -1
## What hangs over their head for the hero (PIX-240): the talk mark
## (Marks, PIX-289), a "!" with a quest to give, a "?" with one to hand in, a
## faded "?" while it's under way; gold when it's the main story's (a letter
## of Maren's carried to them, PIX-253 step 2, or her relics and a relic's
## hunt: Quests.mark_tells_story), parchment for a side quest. Looked at
## twice a second, not every frame.
const MARK_SECONDS := 0.5
## Each kind's glyph.
const MARK_GLYPHS := {"offer": "!", "letter": "!", "ready": "?", "waiting": "?"}
## Air between the mark's tail and the highest their head reaches.
const MARK_CLEAR := 1.0
var _mark: Sprite2D
## The mark showing, as "<kind> <tone>", or "".
var _mark_shown := ""
var _mark_left := 0.0


## Gone for the night, or back: back means at home, wherever the evening
## left them, or `at` a cell of its own.
func set_away(gone: bool, at := NOWHERE) -> void:
	away = gone
	visible = not gone
	body.set_deferred("disabled", gone)
	if not gone:
		gather_at = NOWHERE
		rest_face = String(data.get("face", "down"))
		place_at(at if at != NOWHERE else home + Npcs.pace_offset(data, offsets, _beat()))


## Straight to `at` (only ever where nobody's watching: their body is there
## a tick or two later): not a walk.
func place_at(at: Vector2i) -> void:
	# The step they were taking would carry them back to where it ends.
	if _step != null:
		_step.kill()
	cell = at
	position = place_of(cell)
	_was = position
	reset_physics_interpolation()
	if sprite != null:
		_idle(rest_face)


func _process(delta: float) -> void:
	if away:
		return
	_mark_left -= delta
	if _mark_left <= 0.0:
		_mark_left = MARK_SECONDS
		_refresh_mark()
	if gather_at != NOWHERE and _last_look > 0.0:
		_last_look -= delta
		return
	if gather_at != NOWHERE:
		# On their way somewhere too, but for one who has just been to them (ClerkRound
		# `goes`); and one with something to ask as the hero comes up (Tilly lit her
		# next lamp, and the one after, with them at her heels).
		if (not prompted or data.get("goes", false)) and not (mark_rank == OFFERS and world.player != null and position.distance_to(world.player.position) < WAITS_PX):
			_walk_to_square()
		return
	# Whoever has E over them waits for the hero (walked up to, Bram strolled
	# off before the key was pressed).
	if not data["wander"] or prompted or greeting:
		return
	var next: Vector2i = home + Npcs.pace_offset(data, offsets, _beat())
	# Never step onto the hero, nor brush past them; wait for the next pace instead.
	if next == cell or next == world.player_cell or _would_shove(next):
		return
	_step_to(next)


## Whether a step to `next` would sweep their body through the hero's feet
## (PIX-689): the body is wider than a cell, and Fenwick, pacing the cell
## beside a hero who stood still, shoved them a cell aside.
func _would_shove(next: Vector2i) -> bool:
	return world.player != null and shoves(position, place_of(next), body_of(_crown), world.player.position)


## Whether a body `box` stepping from `from` to `to` runs into the feet of a
## hero standing at `hero`, anywhere along the step: a diagonal one sweeps
## the corner between its ends (PIX-689 review: Fenwick, a pace skipped,
## went from south of the hero to east of them through their feet), so it
## is looked at every quarter, a few pixels apart, the body far wider.
static func shoves(from: Vector2, to: Vector2, box: Rect2, hero: Vector2) -> bool:
	var feet := Rect2(hero + Player.BODY_AT - Player.BODY / 2.0, Player.BODY)
	for quarter in range(1, 5):
		if Rect2(from.lerp(to, quarter / 4.0) + box.position, box.size).grow(1.0).intersects(feet):
			return true
	return false


## No mark over them while a scene has them (PIX-509: Maren kept her "!"
## through the dawn she speaks in).
var unmarked := false:
	set(value):
		unmarked = value
		_refresh_mark()
## Whether their mark may show: Folk lets only a few show at once in sight,
## the most important first (Folk.MARKS_AT_ONCE, PIX-627: five "!" over the
## festival's square read as noise).
var may_mark := false:
	set(value):
		if may_mark != value:
			may_mark = value
			_refresh_mark()
## How much the mark they have matters, as Folk ranks it: 0 the main
## story's, 1 a quest to hand in, 2 one to take, 3 one under way; -1 none.
var mark_rank := -1
## The rank of one with something to ask, and how near a hero they stop for.
const OFFERS := 2
const WAITS_PX := 44.0


## Their quest mark as things stand: the right one, or none with the marks
## turned off in Options.
func _refresh_mark() -> void:
	var kind := ""
	var story := false
	# Nobody asks or hands in anything on the Night of Bells (PIX-253 step 9).
	if GameState.settings.quest_marks and GameState.progression.bells == Bells.NONE and not unmarked:
		var id := String(data.get("id", ""))
		kind = Quests.mark_for(id, GameState.progression.quests, GameState.pack.items, GameState.questing.quest_open)
		story = Quests.mark_tells_story(id, GameState.progression.quests, GameState.pack.items, GameState.questing.quest_open)
		# A tale's (Tales), where no errand has more to say.
		var tale := Tales.mark_for(id, GameState) if kind in ["", "waiting"] else ""
		if tale != "":
			kind = tale
			story = false
		# Maren with the whole story to tell and the fifth letter to give
		# (PIX-253 step 8): the main story's gold "!".
		if id == "elder" and Letters.fifth_due(GameState.progression, GameState.settlement):
			kind = "letter"
		# Morvax with his question (PIX-253 step 10): the same.
		if id == Homecoming.MORVAX and Homecoming.choice_due(GameState.progression, GameState.settlement):
			kind = "letter"
		# Bram with a word on coming along: his chapter is the main story's.
		if id == String(Company.data()["npc"]) and (Company.asks(GameState.progression, GameState.settlement) or Company.leaving(GameState.progression)):
			kind = "letter"
		# Someone by the road with a question (PIX-625), till it's answered;
		# whoever is with them leaves it to them.
		if data.has("wayside") and not data.has("asks") and not GameState.world.wayside.has(data["wayside"]) or data.get("waits", false) \
				or data.get("reports", false) and not Guard.report(GameState).is_empty():
			kind = "offer"
		# Maren, for the last night told another way.
		if kind in ["", "waiting"] and id == RetellFeature.ASKER and Retell.wants(GameState):
			kind = "offer"
		# On the Night of Ash, the survivor its step waits on (PIX-426): where
		# the arrow and the map's goal point.
		if GameState.progression.prologue != Prologue.DONE and id == Prologue.goal(GameState.progression.prologue)["who"]:
			kind = "letter"
	mark_rank = -1 if kind == "" else (0 if mark_tone(kind, story) == "gold" else ["ready", "offer", "waiting"].find(kind) + 1)
	if not may_mark:
		kind = ""
	var shown := "" if kind == "" else "%s %s" % [kind, mark_tone(kind, story)]
	if shown == _mark_shown:
		return
	_mark_shown = shown
	if _mark != null:
		_mark.queue_free()
		_mark = null
	if kind == "":
		return
	_mark = mark_sprite(kind, story)
	_mark.visible = not prompted
	_place_mark()
	add_child(_mark)


## The talk mark for a mark of `kind` (Quests.mark_for), the main story's
## when `story`: drawn at the world's scale, over the people round it, and
## bright at night too (PIX-221).
static func mark_sprite(kind: String, story: bool) -> Sprite2D:
	var mark := Sprite2D.new()
	mark.texture = Marks.talk(MARK_GLYPHS[kind], mark_tone(kind, story))
	mark.centered = false
	mark.z_index = 10
	mark.material = Lights.unshaded()
	return mark


## A mark's tone (Marks.TALK_TONES): faded while a quest is under way, gold
## for the main story (a letter carried is always its), else parchment.
static func mark_tone(kind: String, story: bool) -> String:
	if kind == "waiting":
		return "waiting"
	return "gold" if story or kind == "letter" else "plain"


## The mark over their head the way they face now (PIX-268): they turn
## after a step (PIX-243), and a figure's head isn't always where its frame's
## middle is.
func _place_mark() -> void:
	if _mark != null and beam != null:
		_mark.position = Vector2(Marks.centred(_mark.texture.get_width(), PINNED_MARK.x), PINNED_MARK.y - _mark.texture.get_height())
	elif _mark != null:
		_mark.position = mark_spot(_mark.texture.get_size(), sprite.sprite_frames, sprite.animation, sprite.position, sprite.scale)


## Where a mark `size` pixels big goes over a figure drawn from `frames`
## playing `anim`, centred at `at` and drawn at `scale` (PIX-268): its middle
## (the glyph's two middle columns) on the head of the idle pose facing that
## way, in whole pixels; its tail's tip MARK_CLEAR over the highest their
## head reaches standing or walking, whichever way they face, so it neither
## bobs as they breathe, step and look about nor touches their head.
static func mark_spot(size: Vector2, frames: SpriteFrames, anim: String, at: Vector2, scale: Vector2) -> Vector2:
	var head := Ink.head(frames, Ink.rest_pose(frames, anim), at, scale)
	return Vector2(Marks.centred(size.x, head.get_center().x), floorf(Ink.crown(frames, _poses(frames), at, scale) - MARK_CLEAR - size.y))


## A step a beat toward their spot on the square, by the shortest way (Folk);
## they wait while there is none, or the hero stands in it.
func _walk_to_square() -> void:
	if _heads_back and (cell == gather_at or not (_seen(position) or _seen(place_of(home if _back_to == NOWHERE else _back_to)))):
		_heads_back = false
		# One of a scene's own (RevealScreen._stand_in): in at their door.
		if not is_in_group("npcs"):
			queue_free()
			return
		gather_at = _back_to
		if _back_to != NOWHERE:
			place_at(_back_to)
		elif cell != home:
			set_away(false)
		if data.has("line"):
			_stay_put()
		return
	# Not all on one frame: each looks for their way over the whole village.
	if _heads_back and (Engine.get_process_frames() + get_index()) % 8 != 0:
		return
	var beat := _beat()
	if beat == _last_beat or cell == gather_at:
		return
	_last_beat = beat
	var next := world.folk.next_cell(cell, gather_at)
	if next != cell and next != world.player_cell and not _would_shove(next):
		_step_to(next)


func _stay_put() -> void:
	set_process(false)
	set_physics_process(data.get("pose", "") == "dance")


func _seen(at: Vector2) -> bool:
	return world.camera_rig.in_view(at, world.TILE)


## Whoever was called somewhere (RevealScreen) goes back to where they were on foot,
## for as long as anybody sees them, after a last look at the hero so long; as far as
## the old gate if they stand somewhere no way leads to.
var _heads_back := false
var _back_to := NOWHERE
var _last_look := 0.0


func head_back(last_look := 0.0) -> void:
	_back_to = gather_at
	place_at(Packs.cell_of(position))
	if gather_at == NOWHERE:
		gather_at = home
	if cell != gather_at and world.folk.next_cell(cell, gather_at) == cell:
		gather_at = Esplanade.GATE + Vector2i(0, -3)
	_heads_back = true
	_last_look = last_look
	if last_look > 0.0:
		look_to(Vector2i((world.player.position - position).sign()))
		_look_left = last_look
	# Whoever stays put all day (the crowd's) has no walk of their own.
	set_process(true)
	set_physics_process(true)


## Whether they are on their way back from where they were called.
func leaving() -> bool:
	return _heads_back


func _step_to(next: Vector2i) -> void:
	var step := next - cell
	cell = next
	_step_dir = "down" if step.y > 0 else ("up" if step.y < 0 else ("right" if step.x > 0 else "left"))
	# Stepped on physics ticks, so the step is interpolated like any walk;
	# the gait draws it (_physics_process).
	# A step begun over another takes its place: left running, the first
	# would carry them back once this one is done.
	if _step != null:
		_step.kill()
	_step = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_step.tween_property(self, "position", place_of(cell), STEP_SECONDS)


## A tick of a walk somebody leads them on (RoadParty): there, at the pace that
## takes, and standing the way they went once they stop.
func led(to: Vector2, delta: float) -> void:
	# The step they were taking took Vex back under the ash coming down.
	if _step != null:
		_step.kill()
	var by := to - position
	position = to
	cell = Packs.cell_of(to)
	if by.length() > 0.01:
		_step_dir = Gait.steer(_step_dir, by)
		_facing = _step_dir
		gait.walk(_step_dir, by.length(), delta)
	elif gait.rest(delta) and not greeting:
		_idle(_facing)


## Walked `to` by a scene while the world is held (TourScene), by the ground
## they cover.
func walked(to: Vector2) -> void:
	var by := to - position
	position = to
	reset_physics_interpolation()
	if by.length() > 0.01:
		# Steered: on a slant their side and their back took turns (Pip, with the crown).
		_step_dir = Gait.steer(_step_dir, by)
		gait.walk(_step_dir, by.length(), get_process_delta_time())


## The walk on physics ticks, beside the step's tween (PIX-243): frames by
## the ground covered, the last step held a breath before they settle facing
## the way they went, then a look that way before they turn back to face the
## street - by their side, from their back.
func _physics_process(delta: float) -> void:
	if away or beam != null:
		return
	if data.has("ring"):
		_dance(delta)
	var moved := (position - _was).length()
	_was = position
	if moved > 0.0:
		if greeting:
			_greets.kill()
		gait.walk(_step_dir, moved, delta)
		return
	if greeting:
		return
	if gait.rest(delta):
		_idle(_step_dir)
		_look_left = LOOK_SECONDS
	elif not gait.walking and _facing != rest_face:
		_look_left -= delta
		if _look_left <= 0.0:
			var via := Gait.through(_facing, rest_face)
			_idle(via if via != "" else rest_face)
			_look_left = Gait.TURN_SECONDS
	elif not gait.walking:
		_work()


## Round the festival's fire with the others (Crowd's dance), the first of them
## setting the pace, and what they do on the spot between two steps.
func _dance(delta: float) -> void:
	if int(data["ring"]) == 0 and world.player != null:
		Crowd.dance(delta, world.player.position)
	position = Crowd.ring_at(int(data["ring"]), Crowd.danced())
	cell = Packs.cell_of(position)
	var step := position - _was
	if step != Vector2.ZERO:
		_step_dir = Gait.dir_of(step)
	rest_face = Crowd.ring_face(int(data["ring"]), Crowd.danced())
	_look_left = 0.0


## A bout of their own work (folk.json's "task"), and the rest after it, in
## seconds.
const BOUT_S := 3.0
const REST_S := 4.0


## Standing to the street with nobody to talk to, they go about their work,
## each on their own clock: never on the nights of the story, at a fête or
## with motion reduced.
func _work() -> void:
	var busy := _facing == "down" and sprite.sprite_frames.has_animation("task_down") and not prompted and gather_at == NOWHERE \
			and not GameState.settings.reduce_motion and GameState.progression.prologue == Prologue.DONE and GameState.progression.bells == Bells.NONE \
			and fmod(GameClock.seconds() + Npcs.id_hash(data["id"]) % 70 / 10.0, BOUT_S + REST_S) < BOUT_S
	var wanted := "task_down" if busy else _resting(_facing)
	if sprite.animation != wanted:
		sprite.play(wanted)


## A hand out to the hero on `side` of them, as a letter or a thing changes
## hands: the talk holds the world, and the two of them, still.
func hold_out(side: Vector2i) -> void:
	if greeting:
		_greets.kill()
	_facing = Gait.dir_of(Vector2(side))
	_look_left = LOOK_SECONDS
	sprite.play(Figures.pick(sprite.sprite_frames, "give", _facing))
	sprite.frame = 1


## Turned to the hero on `side` of them, who has a word with them. Lying under
## a beam they can't: the drawing laid on its back showed the back of a head.
func look_to(side: Vector2i) -> void:
	if beam != null or (seated() and not data.get("up", false)):
		return
	if greeting:
		_greets.kill()
	_look_left = LOOK_SECONDS
	_idle(Gait.dir_of(Vector2(side)))


## Greeting the hero who goes by (greet), till they are as they were.
var _greets: Tween
var greeting: bool:
	get:
		return _greets != null and _greets.is_running()
## How long a nod takes, and a bow (Figures.BOW).
const NOD_S := 0.5
const BOW_S := 1.05
const LOW_S := 1.9


## The hero goes by and has a name here (Regard): they turn to them on `side`,
## nod, or bow (the crown's recruits salute), or bow `low`, look a moment longer and
## turn back, each half-way round first, as after a step. With motion reduced they
## only turn.
func greet(side: Vector2, bows: bool, low := false) -> void:
	var to := Gait.dir_of(side)
	_greets = create_tween()
	_turn(_facing, to)
	if not GameState.settings.reduce_motion:
		_greets.tween_callback(func() -> void: sprite.play("salute_" + to if sprite.sprite_frames.has_animation("salute_" + to) else Figures.bow(sprite.sprite_frames, to, low) if bows else "grave_" + to))
	_greets.tween_interval(LOW_S if low else BOW_S if bows else NOD_S)
	_greets.tween_callback(_idle.bind(to))
	_greets.tween_interval(LOOK_SECONDS)
	_turn(to, rest_face)


## How far they come to meet a hero people love, and draw back from one they fear, in
## pixels; how long that takes, and how long they look at the ground.
const MEETS := 5.0
const SHRINKS := 6.0
const OUT_S := 0.24
const DOWN_S := 2.2


## What people say of the hero who goes by, on `side` of them (Pebbles): a step towards
## them, and the nod or the bow; or `afraid`, a step out of their way and their eyes on
## the ground till the hero is past. Then back where they stood. With motion reduced they
## stay where they are.
func step_out(side: Vector2, bows: bool, afraid: bool) -> void:
	var way := (Vector2(signf(side.x), 0) if absf(side.x) > absf(side.y) else Vector2(0, signf(side.y))) * (-1.0 if afraid else 1.0)
	var here := func() -> void:
		if afraid:
			_look_down(Gait.dir_of(way))
		else:
			greet(side, bows)
	if GameState.settings.reduce_motion or not world.is_walkable(cell + Vector2i(way)):
		here.call()
		return
	var stood := position
	_step_dir = Gait.dir_of(way)
	if _step != null:
		_step.kill()
	_step = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_step.tween_property(self, "position", stood + way * (SHRINKS if afraid else MEETS), OUT_S)
	_step.tween_interval(0.1)
	_step.tween_callback(here)
	_step.tween_interval((DOWN_S if afraid else (BOW_S if bows else NOD_S) + LOOK_SECONDS) + 0.2)
	_step.tween_callback(func() -> void: _step_dir = Gait.dir_of(-way))
	_step.tween_property(self, "position", stood, OUT_S)


func _look_down(to: String) -> void:
	_greets = create_tween()
	_greets.tween_callback(sprite.play.bind("grave_" + to))
	_greets.tween_interval(DOWN_S)
	_greets.tween_callback(_idle.bind(to))


func _turn(from: String, to: String) -> void:
	var via := Gait.through(from, to)
	if via != "":
		_greets.tween_callback(_idle.bind(via))
		_greets.tween_interval(Gait.TURN_SECONDS)
	_greets.tween_callback(_idle.bind(to))


## Whether they are free to greet somebody: up, standing, at nothing that has
## them (a seat, the dance, the river's lanterns, a scene, a walk), and
## somebody who can bow.
func at_leisure() -> bool:
	return not (away or greeting or unmarked or lying() or seated() or data.get("pose", "") in ["dance", "grave"] or gait.walking) \
			and sprite.sprite_frames.has_animation("grave_" + rest_face)


## Drawn as the talk leaves them: Old Pell has his canary with him from the
## moment she is given back, not from the next visit.
func dress(_who: String) -> void:
	var frames := Figures.frames(Figures.villager(Faces.drawn_as(data["sprite"])))
	if frames != sprite.sprite_frames:
		var shown := sprite.animation
		sprite.sprite_frames = frames
		sprite.play(shown)


func _idle(dir: String) -> void:
	_facing = dir
	sprite.play(_resting(dir))
	# At what one of the crowd is there for, but still, with Reduce motion.
	if data.has("pose") and GameState.settings.reduce_motion:
		sprite.stop()


## At table (BanquetHall): sat down, or `up`, and doing this from now on
## (FeastArt's poses).
func at_table(does: String, up := false) -> void:
	data["does"] = does
	data["up"] = up
	_stir(up)
	_idle(rest_face)


## At table there is no walk nor mark to look after: thirty of them were a third
## of the hall's frame.
func _stir(on: bool) -> void:
	set_process(on)
	set_physics_process(on)
	sync_to_physics = on


## Sat down for good where `place` says (BanquetHall.at_place).
func take_seat(place: Dictionary) -> void:
	data.merge(place, true)
	home = Vector2i(data["x"], data["y"])
	rest_face = data["face"]
	place_at(home)
	body.position = MapView.center(home) - position


## Up from the table for good, and a step away from it, onto the cell `to`.
func leave_table(to: Vector2i) -> void:
	for key: String in ["seat", "pose", "up", "counter"]:
		data.erase(key)
	body.position = body_of(_crown).get_center()
	_stir(true)
	_step_to(to)


## Whether there's a fête on around them (Folk.keep_hours): glad, all of them.
var fete := false:
	set(value):
		if fete != value:
			fete = value
			_idle(_facing)


## How they stand still: a quiet face, glad at a fête and of the hero come up
## for a word, the head bowed while the village burns and at its dawn. The cat
## and the dog sleep at night, until the hero comes up to them; one whose words
## say it is asleep (`pose`) sleeps on, at any hour.
func _resting(dir: String) -> String:
	# At what one of the crowd is there for, till the hero is beside them.
	var pose := String(data.get("pose", ""))
	if pose == "feast" and not data.get("up", false):
		return FeastArt.at_table(sprite.sprite_frames, data["sprite"], data.get("does", "rest"), dir)
	if pose in ["sit", "sleep"] or (pose in ["task", "grave"] and not prompted):
		return Figures.pick(sprite.sprite_frames, pose, dir)
	var mood := "idle"
	if GameState.progression.prologue != Prologue.DONE:
		mood = "idle" if prompted else "grave"
	elif prompted or fete:
		mood = "glad"
	elif DayNight.is_night(GameState.world.steps):
		mood = "sleep"
	var frames := sprite.sprite_frames
	return Figures.pick(frames, mood if frames.has_animation("%s_%s" % [mood, dir]) else "idle", dir)


func _beat() -> int:
	return int(GameClock.seconds() / BEAT_SECONDS)


## The middle of `at`, or on their spot on the square, in toward their group;
## for one of the crowd, on their seat, their place in the ring or as they lean.
func place_of(at: Vector2i) -> Vector2:
	if seated():
		return Vector2(int(data["seat"][0]), int(data["seat"][1]) + 1)
	if data.has("ring"):
		return Crowd.ring_at(int(data["ring"]), Crowd.danced())
	if data.has("lean"):
		return MapView.center(at) + Vector2(int(data["lean"][0]), int(data["lean"][1]))
	return Vector2(at * TILE) + Vector2(TILE, TILE) / 2.0 + (Town.gathering_lean(at, world.map) if at == gather_at else Vector2.ZERO)

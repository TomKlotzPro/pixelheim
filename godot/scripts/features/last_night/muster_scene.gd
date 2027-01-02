class_name MusterScene
extends Screen
## areas: story night town screen
## The last night's two scenes over the square itself (Muster). They come: from the
## hill, a light answers the bell for each place that joined, then each arrives by
## its own way, plants its banner and has a word. And the first light (`dawn`): they
## all sit down at once on the stones, and the village brings round some soup. E goes
## on, Esc ends it, and it is never more than twenty seconds.

## Where each place lies in the painting from the hill, in its pixels.
const LIES := {
	"saltmere": Vector2(242, 136), "frostgate": Vector2(292, 128), "blackiron": Vector2(368, 139),
	"mirefen": Vector2(382, 178), "greyhold": Vector2(468, 124),
}
## In what order they come in, so that two words in a row are never said side by side.
const ORDER := ["recruits", "guard", "greyhold", "saltmere", "mirefen", "blackiron", "frostgate"]
## The horizon: before its first light, from one to the next, how fast one leaps up,
## and how long they are all looked at.
const DARK_S := 1.1
const APART_S := 0.55
const LEAPS_S := 0.5
const LOOKED_S := 1.3
## The square: how long they take to come in, all together, how long a word is read,
## and the last look at them all.
const THEY_COME_S := 9.8
const READ_S := 2.9
const MELTS_S := 0.5
const ALL_S := 0.8
## The first light: before they sit, how long the bowls take to come, and its end.
const SITS_S := 1.0
const BOWLS_S := 2.0
const DAWN_S := 7.5
const MIDDLE := Vector2(40.5, 27.5)
## The first light goes on from the grey he was held till (Night.FIRST_GREY): from so
## long before the morning they have won to so long, in steps.
const GREY := Vector2(60.0, 40.0) / 1440.0 * DayNight.DAY_CYCLE_STEPS
## Who brings the bowls, where from, and to whose leader.
const BOWLS := [["sela", Vector2(44, 20)], ["ana", Vector2(37, 20)], ["bram", Vector2(50, 23)]]

## Closed: not as the world goes, which is no morning.
signal done

var muster: Muster
var dawn := false
var world: World
var _picture: HillPicture
var _caption: Label
var _note: Panel
var _tour: Tween
var _words: Array[Label] = []
var _modes := {}
var _morning := 0.0


func _open() -> void:
	layer = 4
	world = muster.world
	_put_hud_aside()
	_note = UiStyle.page(Rect2())
	_note.hide()
	add_child(_note)
	_caption = UiStyle.strong("", 24, UiStyle.INK)
	add_child(_caption)
	add_child(UiStyle.plated_footer("{key:interact}  next      Esc  skip", Vector2(1256, 34)))
	# What lives on the square goes on while the world is held.
	var rig := world.camera_rig
	rig.follows = false
	for node: Node in [rig.camera, world.lights, world.fx, muster]:
		_modes[node] = node.process_mode
		node.process_mode = Node.PROCESS_MODE_ALWAYS
	if dawn:
		_first_light()
		return
	muster.stand_off()
	var lights := muster.came.filter(func(group: Dictionary) -> bool: return LIES.has(group["id"]))
	if lights.is_empty():
		_they_come()
	else:
		_answer(lights)


func _eases_in() -> bool:
	return false


func _is_scene() -> bool:
	return true


func _command(event: InputEvent) -> Callable:
	if event.is_action_pressed("interact") or event.is_action_pressed("attack"):
		return _they_come if _picture != null else close
	return Callable()


## The words at the foot of the picture, on their note; none, and it goes.
func _say(words: String) -> void:
	_caption.text = words
	_caption.reset_size()
	_caption.position = Vector2(640.0 - _caption.size.x / 2.0, 640.0)
	_note.position = _caption.position - Vector2(20, 8)
	_note.size = _caption.size + Vector2(40, 16)
	_note.visible = words != ""


func _fresh() -> Tween:
	if _tour != null:
		_tour.kill()
	_tour = create_tween()
	return _tour


## From the hill: the dark, then a light for each, in its colour.
func _answer(lights: Array) -> void:
	_picture = HillPicture.new()
	_picture.steps = GameState.world.steps
	_picture.age = clampi(GameState.town_tier(), 0, HillPicture.WHOLE)
	_picture.home = false
	_picture.beacon = HillPicture.lighthouse_lit(GameState.post)
	add_child(_picture)
	move_child(_picture, 0)
	_picture.courier.hide()
	_picture.cat.hide()
	_say(LastNight.data()["horizon"])
	var tour := _fresh()
	tour.tween_interval(DARK_S)
	var still := GameState.settings.reduce_motion
	for group: Dictionary in lights:
		var one := [LIES[group["id"]], Color(group["light"]), 0.0]
		_picture.answers.append(one)
		tour.tween_callback(func() -> void:
			Sound.play("lantern_lit", false, 0.7)
			one[2] = 1.0 if still else 0.0
			if not still:
				create_tween().tween_method(func(up: float) -> void: one[2] = up, 0.0, 1.0, LEAPS_S).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))
		tour.tween_interval(APART_S)
	tour.tween_interval(LOOKED_S)
	tour.tween_callback(_they_come)


## Down to the square, and each in turn.
func _they_come() -> void:
	_say("")
	_look()
	var tour := _fresh()
	if _picture != null:
		var gone := _picture
		_picture = null
		var melts := gone.create_tween()
		melts.tween_property(gone, "modulate:a", 0.0, MELTS_S)
		melts.tween_callback(gone.queue_free)
	if GameState.settings.reduce_motion:
		muster.settle()
		for group in muster.came:
			_word(group)
		tour.tween_interval(READ_S * 2.0)
	else:
		muster.spoken.connect(_word)
		var apart := minf(READ_S, THEY_COME_S / muster.came.size())
		for id: String in ORDER:
			var group := Catalog.one(muster.came, id)
			if not group.is_empty():
				tour.tween_callback(muster.enter.bind(group))
				tour.tween_interval(apart)
		tour.tween_interval(READ_S + ALL_S + 1.2)
	tour.tween_callback(close)


## The whole square, from as far as it takes.
func _look() -> void:
	var rig := world.camera_rig
	rig.camera.zoom = rig.far()
	rig.camera.global_position = (MIDDLE * MapView.TILE).round()
	rig.camera.reset_smoothing()


## What whoever leads `group` says, over their head while it is read.
func _word(group: Dictionary) -> void:
	var who: Mustered = muster.people[group["id"]].front()
	var said := world.fx.over(Text.t("\"%s\"") % BanquetScene.in_lines(group["feared" if Pebbles.side(GameState) < 0 else "says"]), who.home + Player.OVER)
	# The world's words are made for the near view.
	var times := CameraRig.ZOOM / world.camera_rig.camera.zoom.x
	said.scale *= times
	said.position = (who.home + Player.OVER - Vector2(said.size.x / 2.0, said.size.y) * said.scale).round()
	# One it would be written over has had its time.
	for other in _words:
		if is_instance_valid(other) and Rect2(other.position, other.size * other.scale).intersects(Rect2(said.position, said.size * said.scale)):
			other.queue_free()
	_words.append(said)
	var fades := said.create_tween()
	fades.tween_interval(READ_S)
	fades.tween_property(said, "modulate:a", 0.0, 0.3)


## The night is over: they sit down where they stand, and there is soup.
func _first_light() -> void:
	_look()
	_morning = GameState.world.steps
	create_tween().tween_method(func(back: float) -> void: GameState.world.steps = _morning - back, GREY.x, GREY.y, DAWN_S)
	var tour := _fresh()
	tour.tween_interval(SITS_S)
	tour.tween_callback(func() -> void:
		muster.sit_down()
		Sound.play("stood_down"))
	tour.tween_interval(BOWLS_S)
	tour.tween_callback(func() -> void:
		_say(LastNight.data()["soup"])
		_bring_bowls())
	tour.tween_interval(DAWN_S - SITS_S - BOWLS_S)
	tour.tween_callback(close)


func _bring_bowls() -> void:
	for nth in mini(BOWLS.size(), muster.came.size()):
		var to: Mustered = muster.people[muster.came[-1 - nth]["id"]].front()
		var bearer := Mustered.new()
		bearer.world = world
		bearer.sheet = BOWLS[nth][0]
		bearer.home = BOWLS[nth][1] * MapView.TILE
		muster.add_child(bearer)
		var bowl := WorldArt.sprite(Muster.ART, "bowl")
		bowl.position = Vector2(4, -9)
		bearer.add_child(bowl)
		var beside := to.home + Vector2(15 if to.home.x < bearer.home.x else -15, 1)
		bearer.go([beside] as Array[Vector2], Mustered.PACE, func() -> void:
			bearer.work(to.home, 1.0)
			bowl.reparent(to)
			bowl.position = Vector2(0, -4)
			Sound.play("bench_rest"))


func close() -> void:
	if is_queued_for_deletion():
		return
	for word in _words:
		if is_instance_valid(word):
			word.queue_free()
	if dawn:
		GameState.world.steps = _morning
	else:
		muster.settle()
	for node: Variant in _modes:
		if is_instance_valid(node):
			(node as Node).process_mode = _modes[node]
	if not dawn:
		world.camera_rig.take_back()
	super()
	done.emit()

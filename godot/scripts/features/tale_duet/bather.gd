class_name Bather
extends Node2D
## areas: rooms story
## A head out of the water (Duet): one of the two of a Thursday evening, the rest of
## them under it; what they sing goes out over the pool in rings.

## The notes, each as so much of the hum's own: hers go up and wait, his come home.
const SONG := {"gudrun": [1.0, 1.26, 1.5, 1.335], "auberon": [1.5, 1.335, 1.122, 1.0]}
const HUMS := {"gudrun": "hum", "auberon": "hum_low"}
const NOTE_S := 0.62
## How much of somebody at table is out of the water, and its poses by what they do.
const ABOVE := 20
const RING_S := 1.9
const RING := Vector2(30, 11)
## They are sorted on the pool's near lip, as it is, and drawn this far up in it.
const LIP := 146.0

var who := ""
var _head := AnimatedSprite2D.new()
## When each ring began, by this one's own clock.
var _rings: Array[float] = []
var _clock := 0.0
var _deep := 0.0
var _song: Tween


func _init(of: String, at: Vector2) -> void:
	who = of
	position = Vector2(at.x, LIP)
	_deep = LIP - at.y
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	_head.sprite_frames = _frames(who)
	_head.centered = false
	_head.position.y = -_deep
	_head.offset = Vector2(-HeroArt.CELL / 2.0, -_head.sprite_frames.get_frame_texture("rest", 0).get_height())
	add_child(_head)
	does("rest")


## Their heads at table (FeastArt), cut at the waterline.
static func _frames(id: String) -> SpriteFrames:
	var whole := Figures.frames(Figures.villager(id)).duplicate() as SpriteFrames
	var out := SpriteFrames.new()
	for pose: String in ["rest", "talk", "laugh"]:
		var anim := FeastArt.at_table(whole, id, pose, "down")
		out.add_animation(pose)
		out.set_animation_speed(pose, FeastArt.PACE[pose])
		for i in whole.get_frame_count(anim):
			var frame := whole.get_frame_texture(anim, i) as AtlasTexture
			var cut := AtlasTexture.new()
			cut.atlas = frame.atlas
			cut.region = Rect2(frame.region.position, Vector2(frame.region.size.x, ABOVE))
			cut.margin = Rect2(frame.margin.position.x, 0, frame.margin.size.x, 0)
			out.add_frame(pose, cut)
	return out


func does(pose: String) -> void:
	_head.play(pose)
	if GameState.settings.reduce_motion:
		_head.stop()


## Their half of the song, `after` a while, `db` softer.
func sing(after := 0.0, db := 0.0) -> void:
	if _song != null:
		_song.kill()
	_song = create_tween()
	_song.tween_interval(after)
	_song.tween_callback(does.bind("talk"))
	for note: float in SONG[who]:
		_song.tween_callback(_note.bind(note, db))
		_song.tween_interval(NOTE_S)
	_song.tween_callback(does.bind("rest"))


func _note(tuned: float, db: float) -> void:
	Sound.play(HUMS[who], false, tuned, db)
	_rings.append(_clock)


func hush() -> void:
	if _song != null:
		_song.kill()
	does("rest")


func _process(delta: float) -> void:
	_clock += delta
	_rings = _rings.filter(func(since: float) -> bool: return _clock - since < RING_S)
	queue_redraw()


## The water round their neck, and the rings, a pixel at a time.
func _draw() -> void:
	draw_set_transform(Vector2(0, -_deep))
	draw_rect(Rect2(-9, -1, 18, 2), Color("8fd0bd"))
	draw_rect(Rect2(-7, 1, 14, 1), Color("3f8c94"))
	if GameState.settings.reduce_motion:
		return
	for since in _rings:
		var on := (_clock - since) / RING_S
		var wide := Vector2(9, 3).lerp(RING, on)
		var drawn := {}
		for i in 72:
			var at := (wide * Vector2.from_angle(TAU * i / 72.0)).round()
			if not drawn.has(at) and not Rect2(-8, -20, 16, 20).has_point(at):
				drawn[at] = true
				draw_rect(Rect2(at, Vector2.ONE), Color("cdeed8", 0.8 * (1.0 - on)))

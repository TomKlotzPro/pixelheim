class_name Dolphins
extends Node2D
## areas: travel
## Who races the courier's boat: kept running over open water for a while, three of them
## come up from astern, leap beside her bow, and are away ahead. Nothing is to be done
## about them but to sail well: slowing down loses them.

const ART := "dolphins"
## Where each keeps by her, ahead and aside in pixels, and how late it leaps.
const LANES: Array[Vector3] = [Vector3(40, -46, 0.0), Vector3(4, 52, 0.62), Vector3(66, 30, 1.25)]
## Her pace that brings them, and the one that loses them, in pixels a second.
const BRISK := 120.0
const SLACK := 60.0
## How long she runs before they come, in seconds (isle to isle is five or six of them),
## and how long they are elsewhere once they have been; how long they stay, and how long
## their coming up and their going ahead take.
const RUNS := 1.8
const ELSEWHERE := Vector2(70.0, 160.0)
const STAYS := 14.0
const COMES := 1.3
const GOES := 2.0
## A leap and the swim to the next, in seconds, the share of it in the air, and how high.
const LEAP := 1.9
const ALOFT := 0.5
const HIGH := 22.0
const TILTS := 7
## Going up or down the screen they cross her bow instead, so far.
const CROSS := 30.0
const SPLASH := 0.5
const SEEN := "sea:dolphins"

var boat: Boat
var _ran := 0.0
var _away := 0.0
## How long they have been by her, under none for nobody.
var _since := -1.0
var _course := 0.0
var _pod: Array[Sprite2D] = []
var _up: Array[bool] = []
## Where the water closed or opened on one: {at, born}.
var _drops: Array[Dictionary] = []
var _foam := Node2D.new()


func _ready() -> void:
	name = "dolphins"
	y_sort_enabled = true
	for lane in LANES:
		var one := WorldArt.sprite(ART, "leap")
		one.material = Npc.rim_material()
		one.visible = false
		add_child(one)
		_pod.append(one)
		_up.append(false)
	_foam.light_mask = 0
	_foam.z_index = -1
	_foam.draw.connect(_draw_foam)
	add_child(_foam)


func here() -> bool:
	return _since >= 0.0


## Up they come: by themselves, or for the harness.
func come() -> void:
	_since = 0.0
	_course = boat.heading


func _physics_process(delta: float) -> void:
	if not is_instance_valid(boat):
		return
	var pace := boat.velocity.length() if boat.phase == Boat.SAILS and boat.world.map.id == Offing.MAP else 0.0
	if not here():
		_away -= delta
		_ran = _ran + delta if pace > BRISK else 0.0
		if _ran > RUNS and _away <= 0.0 and (not boat.world.harness or HarnessFlags.given().has("play")) and _open(boat.position):
			come()
	else:
		_since += delta
		if pace < SLACK:
			_since = maxf(_since, STAYS - GOES)
		if _since > COMES + 1.0 and not GameState.has_seen(SEEN) and _since < STAYS - GOES:
			GameState.mark_seen(SEEN)
			boat.world.messages.flash(Text.t("They race you. They let you think it is close."))
		if _since > STAYS:
			_since = -1.0
			_away = randf_range(ELSEWHERE.x, ELSEWHERE.y)
		_course = lerp_angle(_course, boat.heading, 1.0 - exp(-1.8 * delta))
	for i in _pod.size():
		_swim(i)
	if not _drops.is_empty():
		_drops = _drops.filter(func(one: Dictionary) -> bool: return GameClock.played() - float(one["born"]) < SPLASH)
		_foam.queue_redraw()


## Water all round, no isle near enough to leap onto.
func _open(at: Vector2) -> bool:
	return Offing.floats(boat.world.map, Packs.cell_of(at)) and Offing.isle_at(Packs.cell_of(at)) == ""


func _swim(i: int) -> void:
	var one := _pod[i]
	var beat := (_since + LANES[i].z) / LEAP
	var into := fmod(beat, 1.0) / ALOFT
	var ahead := Vector2.from_angle(_course)
	var along := LANES[i].x - 210.0 * (1.0 - smoothstep(0.0, COMES, _since)) + 260.0 * smoothstep(STAYS - GOES, STAYS, _since)
	var at := boat.position + ahead * along + ahead.orthogonal() * LANES[i].y * Vector2(1.0, 0.8)
	# They are drawn from the side: up and down the screen, each leap goes across instead.
	var level := absf(ahead.x)
	var face := signf(ahead.x) if level > 0.4 else 1.0 if (int(beat) + i) % 2 == 0 else -1.0
	at.x += face * CROSS * (1.0 - level) * (into - 0.5)
	var up := here() and into < 1.0 and _since > 0.4 and _open(at)
	if up != _up[i]:
		_up[i] = up
		if here():
			_drops.append({"at": at, "born": GameClock.played()})
			if not up:
				Sound.play("bucket_fill", true, 1.5, -17.0)
	one.visible = up
	if up:
		one.position = at.round()
		one.flip_h = face < 0.0
		one.texture = WorldArt.texture(ART, "leap", clampi(int(into * TILTS), 0, TILTS - 1))
		one.offset.y = -WorldArt.foot(ART, "leap").y - roundf(HIGH * sin(PI * into))


## A ring, and a few drops thrown up out of it.
func _draw_foam() -> void:
	for one in _drops:
		var age := (GameClock.played() - float(one["born"])) / SPLASH
		for k in 9:
			var out := Vector2.from_angle(k * TAU / 9.0 + 0.3) * (4.0 + 11.0 * age) * Vector2(1.0, 0.5)
			_foam.draw_rect(Rect2(((one["at"] as Vector2) + out).round(), Vector2(3.0 if age < 0.5 else 2.0, 1.0)), BoatWake.FOAM if age < 0.6 else BoatWake.LACE)
			if k % 2 == 0 and age < 0.8:
				_foam.draw_rect(Rect2(((one["at"] as Vector2) + out * 0.7 - Vector2(0, 15.0 * sin(PI * minf(age * 1.25, 1.0)))).round(), Vector2(1, 1)), BoatWake.FOAM)

class_name HillWeather
extends RefCounted
## areas: travel night screen +overworld*
## The weather over the view from the courier's hill (HillPicture), by the
## world's own clock (Weather). Under a shower the colours go grey
## (title_hours.gdshader's `overcast`), its curtains hang over the valley and
## its drops cross the view; a thunderstorm lights the village's lamps and
## sends a bolt down behind the mountains now and then, its thunder after it;
## and once a shower has gone by day a rainbow stands over the valley while
## the ground dries. In winter it snows over it instead.

## How grey a shower turns the view, and how much darker a thunderstorm.
const GREY := 0.86
const DARK := 0.26
## The drops: how many, how long, and the seconds one takes to cross the view.
const DROPS := 170
const LONG := 6.0
const FALL_S := Vector2(0.34, 0.6)
## The flakes: how many, the seconds one takes to come down, and how grey they turn
## the view.
const FLAKES := 420
const DOWN_S := Vector2(5.0, 11.0)
const SNOW_GREY := 0.5
## The curtains, far off, from the clouds down to the foot of the mountains:
## where each hangs and how wide, blown along and aslant, in steps of so many
## pixels; and their ink.
const HANG := Vector2(56, 158)
const CURTAINS: Array[Vector2] = [Vector2(40, 74), Vector2(150, 38), Vector2(262, 92), Vector2(398, 46), Vector2(520, 80)]
const STEP := 3
const BLOWN := 2.2
const CURTAIN := Color(0.62, 0.7, 0.8, 0.1)
## A bolt: from the clouds to behind the land, white, then what the eye keeps.
const BOLT := Vector2(64, 152)
const STRUCK_S := Vector2(0.14, 0.34)
const FROM_X := Vector2(215, 400)
## Only at the storm's height: the rainbow comes as it goes.
const STRIKES_FROM := 0.8
## The rainbow: where its middle stands (under the horizon), how far out its
## first band and the second bow's, their inks from the outside in, how wide
## each, and the hours the sun is behind the hill (minutes of the day).
const MIDDLE := Vector2(296, 202)
const REACH := Vector2(126, 150)
const BANDS: Array[Color] = [Color("d9808a"), Color("e8b07a"), Color("efe3a0"), Color("9fd0a4"), Color("84b6dc"), Color("a08cc8")]
const WIDE := 2
const BY_DAY := Vector2(380, 1010)

var picture: HillPicture
var rain := 0.0
var storm := 0.0
var snow := 0.0
## How much of the rainbow shows.
var bow := 0.0
var _arcs: ImageTexture
var _dice := RandomNumberGenerator.new()
## The strike to come, by the painting's seconds, and of Weather's list; the
## last one's moment and its way down; the thunder on its way, [when, event].
var _next := -1.0
var _n := 0
var _struck := -INF
var _way := PackedVector2Array()
var _thunder: Array = []


func _init(of: HillPicture) -> void:
	picture = of
	_dice.seed = hash("hill_weather")
	read()


## What the clock says of it.
func read() -> void:
	var falls := Weather.village_rains()
	rain = Weather.rain_at(picture.steps) if falls else 0.0
	storm = Weather.storm_at(picture.steps) if falls else 0.0
	snow = Weather.snow_at(picture.steps) if falls else 0.0
	# The ground is as wet as it rains till the shower goes: what is left of it.
	var sun := picture.minute() > BY_DAY.x and picture.minute() < BY_DAY.y
	bow = clampf((Weather.wet_at(picture.steps) - rain) * 1.6, 0.0, 1.0) if falls and sun else 0.0


## How grey the view is now and how dark: a strike lights it a moment.
func overcast() -> Vector2:
	var flash := Weather.flash_light(picture.seconds - _struck, false)
	return Vector2(maxf(rain * GREY * (1.0 - 0.2 * flash), snow * SNOW_GREY), storm * DARK * (1.0 - 0.7 * flash))


## The painting's seconds have gone on: a strike falls, its thunder rolls.
## With the Flashes option off only the thunder comes.
func pass_by() -> void:
	read()
	var now := picture.seconds
	if storm < STRIKES_FROM:
		_next = -1.0
	elif _next < 0.0:
		_next = now + Storm.FIRST * float(Weather.strike(_n)["gap"])
	elif now >= _next:
		var far := float(Weather.strike(_n)["far"])
		_n += 1
		_next = now + float(Weather.strike(_n)["gap"])
		if GameState.settings.flashes:
			_struck = now
			_fall(_dice.randf_range(FROM_X.x, FROM_X.y))
		_thunder.append(now + 0.5 + Weather.thunder_delay(far))
	if not _thunder.is_empty() and now >= _thunder[0]:
		_thunder.pop_front()
		Sound.play("thunder_far", false)


## A bolt's way down from the clouds, by whole pixels.
func _fall(x: float) -> void:
	_way.clear()
	var lean := _dice.randf_range(-0.5, 0.5)
	for y in range(int(BOLT.x), int(BOLT.y)):
		if y % 7 == 0:
			lean = _dice.randf_range(-1.3, 1.3)
		x += lean
		_way.append(Vector2(roundf(x), y))


## Behind the mountains: the rainbow, and the bolt.
func draw_behind(on: Node2D) -> void:
	if bow > 0.0:
		on.draw_texture(_rainbow(), MIDDLE - Vector2(REACH.y, REACH.y), Color(1, 1, 1, bow))
	var since := picture.seconds - _struck
	if since < STRUCK_S.y:
		var ink := Color("f4f2ff") if since < STRUCK_S.x else Color(0.72, 0.74, 0.95, 0.4)
		for at in _way:
			on.draw_rect(Rect2(at, Vector2(2 if since < STRUCK_S.x and int(at.y) % 7 < 3 else 1, 1)), ink)


## Over the mountains and the sea: the shower's curtains, each a wide one and
## its heart, their edges ragged.
func draw_curtains(on: Node2D) -> void:
	if rain + snow == 0.0:
		return
	var ink := Color(CURTAIN, CURTAIN.a * maxf(rain, snow))
	for i in CURTAINS.size():
		var left := fposmod(CURTAINS[i].x - picture.seconds * BLOWN, TitlePicture.SIZE.x + 160.0) - 60.0
		for y in range(int(HANG.x), int(HANG.y), STEP):
			var lean := (y - HANG.x) * 0.3
			for heart in [0.0, 0.24]:
				var ragged := 5.0 * sin(y * 1.9 + i * 2.3 + heart * 40.0) + 3.0 * sin(y * 0.7 + i)
				on.draw_rect(Rect2(roundf(left - lean + CURTAINS[i].y * heart + ragged), y, roundf(CURTAINS[i].y * (1.0 - 2.0 * heart)), STEP), ink)


## Before it all: the drops, or the flakes, one in five of them near.
func draw_drops(on: Node2D) -> void:
	for i in int(FLAKES * snow):
		var near := i % 5 == 0
		var part := picture.seconds / (lerpf(DOWN_S.x, DOWN_S.y, fposmod(i * 0.569840, 1.0)) * (0.7 if near else 1.0)) + i * 0.381966
		var at := Vector2(fposmod(i * 0.754877 + floorf(part) * 0.6180, 1.0) * (TitlePicture.SIZE.x + 80.0), fposmod(part, 1.0) * (TitlePicture.SIZE.y + 20.0) - 10.0)
		at.x += 7.0 * sin(picture.seconds * 0.8 + i) - at.y * 0.12
		on.draw_rect(Rect2(at.round(), Vector2.ONE * (2 if near else 1)), Color(1, 1, 1, lerpf(0.85, 0.5, picture.evening() / 2.0)))
	var ink := Color(0.8, 0.88, 0.97, lerpf(0.55, 0.3, picture.evening() / 2.0))
	for i in int(DROPS * rain * (1.0 + storm)):
		# Each its own column, pace and moment, off its number.
		var column := fposmod(i * 0.754877, 1.0)
		var pace := lerpf(FALL_S.x, FALL_S.y, fposmod(i * 0.569840, 1.0))
		var part := picture.seconds / pace + i * 0.381966
		var at := Vector2(fposmod(column + floorf(part) * 0.6180, 1.0) * (TitlePicture.SIZE.x + 80.0), fposmod(part, 1.0) * (TitlePicture.SIZE.y + 20.0) - 10.0)
		at.x -= at.y * 0.24
		on.draw_rect(Rect2(at.round(), Vector2(1, LONG / 2.0)), ink)
		on.draw_rect(Rect2(at.round() + Vector2(-1, LONG / 2.0), Vector2(1, LONG / 2.0)), ink)


## The two bows, a column at a time: the second is fainter, its inks the
## other way round.
func _rainbow() -> ImageTexture:
	if _arcs == null:
		var out := int(REACH.y)
		var image := Image.create(out * 2, out, false, Image.FORMAT_RGBA8)
		for band in BANDS.size() * 2:
			var second := band >= BANDS.size()
			var nth := band % BANDS.size()
			var from := (REACH.y if second else REACH.x) - nth * WIDE
			var ink := Color(BANDS[BANDS.size() - 1 - nth], 0.13) if second else Color(BANDS[nth], 0.42)
			for x in range(-int(from), int(from)):
				var top := sqrt(from * from - (x + 0.5) * (x + 0.5))
				var under := sqrt(maxf(0.0, (from - WIDE) * (from - WIDE) - (x + 0.5) * (x + 0.5)))
				image.fill_rect(Rect2i(out + x, out - roundi(top), 1, maxi(0, roundi(top) - roundi(under))), ink)
		_arcs = ImageTexture.create_from_image(image)
	return _arcs

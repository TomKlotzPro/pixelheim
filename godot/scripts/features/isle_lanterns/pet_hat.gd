class_name PetHat
extends Sprite2D
## areas: travel town field
## The hat the night market sells for an animal, on the head of whatever one of
## them is drawn in: the top of its front half, in every picture it has.

const ON := "night_hat"

## Each picture's crown, by its place on its sheet; found once.
static var _crowns := {}

var _beast: AnimatedSprite2D
var _hat := ""


## On `beast` while a hat is had, and no second one.
static func put_on(beast: AnimatedSprite2D) -> void:
	if beast == null or beast.has_meta(ON) or NightMarket.worn("hat", GameState) == "":
		return
	var hat := PetHat.new()
	beast.set_meta(ON, true)
	hat._beast = beast
	hat.centered = false
	hat.material = Npc.rim_material()
	beast.add_child(hat)


func _process(_delta: float) -> void:
	var hat := NightMarket.worn("hat", GameState)
	if hat != _hat:
		_hat = hat
		texture = WorldArt.texture(MarketBoats.FAMILY, hat) if hat != "" else null
		offset = -WorldArt.foot(MarketBoats.FAMILY, hat) if hat != "" else Vector2.ZERO
	var frame := _beast.sprite_frames.get_frame_texture(_beast.animation,
			_beast.frame) if _beast.sprite_frames != null else null
	# Asleep it lies beside it, which is to say nowhere.
	visible = frame != null and _hat != "" and not String(_beast.animation).begins_with("sleep")
	if visible:
		position = (_crown(frame, String(_beast.animation).get_slice("_", 1)) + _beast.offset).round()


## Where a hat's brim goes on `frame`, from its middle.
static func _crown(frame: Texture2D, dir: String) -> Vector2:
	var key := [frame.get_rid() if not frame is AtlasTexture else (frame as AtlasTexture).atlas.get_rid(),
			(frame as AtlasTexture).region if frame is AtlasTexture else Rect2(), dir]
	if not _crowns.has(key):
		var image := Ink.pixels(frame)
		var used := image.get_used_rect()
		var from := used.position.x
		var to := used.end.x
		# Sitting up like an owl, its head is as wide as it is.
		if used.size.x <= used.size.y:
			pass
		elif dir == "right":
			from = used.end.x - ceili(used.size.x * 0.28)
		elif dir == "left":
			to = used.position.x + ceili(used.size.x * 0.28)
		var top := used.end.y
		var sum := 0.0
		var many := 0
		for y in range(used.position.y, used.end.y):
			for x in range(from, to):
				if image.get_pixel(x, y).a > 0.5:
					top = mini(top, y)
					if y < top + 4:
						sum += x + 0.5
						many += 1
		_crowns[key] = Vector2(sum / maxi(1, many), top + 3) - Vector2(image.get_size()) / 2.0
	return _crowns[key]

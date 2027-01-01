class_name AfternoonRope
extends AfternoonPlay
## areas: town story
## The wardrobe down the Upper Street on its four small wheels, the hero on
## the rope behind it: it gathers way by itself, and only whoever pulls the
## other way holds it back. Somebody is always in the road.

const FROM := Vector2(19, 11.6)
const TO := 46.0
const ROPE := 46.0
const FASTEST := 74.0
## Who stops in the road, and where; each goes on in a moment.
const IN_ROAD := [[25.5, "cat"], [32.0, "duck"], [38.5, "hen_white"]]
const GAP := 26.0

var wardrobe: Node2D
var rope: Line2D
var bumps := 0
var speed := 0.0
var _crossers: Array[Dictionary] = []
var _men: Array[Visitor] = []
var _noise := 0.0
## How long the rope is: the hero takes it up from where they stand.
var _long := ROPE


func _set_out() -> void:
	wardrobe = thing("wardrobe_home", at(FROM.x, FROM.y) + Vector2(0, 6), "things")
	for i in 2:
		var man := Visitor.new(["crowd_carrier", "crowd_baker"][i], wardrobe.position + Vector2(22 + i * 3, -7 + i * 14))
		stand(man)
		_men.append(man)


func _begin() -> void:
	_long = maxf(ROPE, hero().distance_to(wardrobe.position + Vector2(-12, -6)))
	rope = Line2D.new()
	rope.width = 1.0
	rope.default_color = Color("b98f54")
	stand(rope)
	for entry: Array in IN_ROAD:
		var beast_ := FarmAnimals.stand(entry[1], "left")
		beast_.position = at(entry[0], 9.9)
		stand(beast_)
		_crossers.append({"who": beast_, "x": at(entry[0], 0).x, "state": "waits", "since": 0.0})


func _tick(delta: float) -> void:
	var back := wardrobe.position + Vector2(-12, -6)
	var along := hero() - back
	_long = clampf(along.length(), ROPE, _long)
	var taut := along.length() > _long - 0.5 and along.length() > ROPE - 0.5
	# Time to take it in hand.
	if clock < 1.6:
		_draw_rope(back, taut)
		return
	var pulls := world.player.heading().x < -0.2 or (taut and world.player.heading() == Vector2.ZERO)
	speed += (-150.0 if taut and pulls else 30.0 if not taut else 12.0) * delta
	speed = clampf(speed, 0.0, FASTEST)
	wardrobe.position.x += speed * delta
	var sprite := wardrobe.get_node("sprite") as Sprite2D
	sprite.rotation = 0.0 if GameState.settings.reduce_motion else sin(wardrobe.position.x * 0.35) * 0.02 * speed / FASTEST
	if taut:
		# Dragged along, heels and all.
		var hand := back + along.normalized() * _long
		if open(hand):
			world.player.global_position = hand
	_noise -= delta
	if speed > 12.0 and _noise <= 0.0:
		_noise = 0.5
		Sound.play("step_planks", true, 0.7, -10.0)
	_draw_rope(back, taut)
	for i in _men.size():
		var man := _men[i]
		man.go(Vector2(wardrobe.position.x + 22 + i * 3, man.position.y), FASTEST + 20.0, delta)
	for one_: Dictionary in _crossers:
		_cross(one_, delta)
	if wardrobe.position.x >= TO * TILE:
		hurrah()
		end(Afternoons.SUPERB if bumps == 0 else Afternoons.GOOD if bumps == 1 else Afternoons.POOR)


func _draw_rope(back: Vector2, taut: bool) -> void:
	var hand := hero() + Vector2(0, -4)
	rope.position = Vector2(back.x, maxf(back.y, hero().y) + 1.0)
	var dip := 0.0 if taut else 9.0
	rope.points = PackedVector2Array([back - rope.position, (back.lerp(hand, 0.5) + Vector2(0, dip)).round() - rope.position, hand - rope.position])


## Out from the kerb as the wardrobe comes, sat down right before it, and off
## again once they have looked at it long enough.
func _cross(one_: Dictionary, delta: float) -> void:
	var who: AnimatedSprite2D = one_["who"]
	var gap := who.position.x - wardrobe.position.x - 22.0
	one_["since"] += delta
	match one_["state"]:
		"waits":
			if gap < 92.0:
				one_["state"] = "walks"
		"walks":
			who.play("walk_right")
			who.position.y = move_toward(who.position.y, wardrobe.position.y, 46.0 * delta)
			if who.position.y == wardrobe.position.y:
				who.play("idle_left")
				one_.merge({"state": "sits", "since": 0.0}, true)
				cheer(_crossers.find(one_))
		"sits":
			if gap < GAP - 22.0:
				bumps += 1
				speed = 0.0
				Sound.play("hit_blunt", true, 0.8, -4.0)
				say(Text.t("WATCH IT!"), _men[0].position + Vector2(0, -38))
				one_["state"] = "goes"
			elif gap < 60.0 and speed < 14.0 and one_["since"] > 0.6:
				one_["since"] += delta
				if one_["since"] > 2.6:
					say(["...", Text.t("Thank you."), Text.t("In your own time.")][_crossers.find(one_)], _men[0].position + Vector2(0, -38))
					one_["state"] = "goes"
		"goes":
			who.play("walk_right")
			who.position.y += 60.0 * delta
			if who.position.y > 13.6 * TILE:
				who.hide()
				one_["state"] = "gone"


func _bot() -> void:
	var held := _crossers.any(func(one_: Dictionary) -> bool: return one_["state"] in ["walks", "sits"] and one_["who"].position.x - wardrobe.position.x < 90.0)
	world.player.scripted_dir = Vector2.LEFT if held else Vector2.RIGHT if hero().distance_to(wardrobe.position) > 40.0 else Vector2.ZERO

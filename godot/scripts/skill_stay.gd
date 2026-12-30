class_name SkillStay
extends Node2D
## areas: combat
## What is seen of a skill for as long as what it left runs
## (PlayerLasting.share_left): the ground a field strikes, ringed in the
## skill's light under everyone's feet, or paved (its look's "floor"), a strip
## going round the hero (its "stays") and one planted where it was cast (its
## "stands"). It fades as they end.

const COMES := 0.2
const GOES := 0.35
## The ring's edge, and the ground within it.
const EDGE := 0.7
const WITHIN := 0.13
## What is laid on the ground lets a little of it through.
const FLOOR_ALPHA := 0.8

static var _rings := {}

var _hero: Player
var _key := ""
## A place on the ground, or with the hero wherever they go.
var _follows := true
var _stands: AnimatedSprite2D


## Shows `skill` running from `centre`, its field `wide` px round (0 for none).
## Null when its look has nothing that lasts.
static func begin(skill: Dictionary, hero: Player, centre: Vector2, wide: float) -> SkillStay:
	var look := ItemIcons.skill_look(String(skill["name"]))
	if wide <= 0.0 and look["stays"] == "" and look["stands"] == "":
		return null
	var shown := SkillStay.new()
	shown._hero = hero
	shown._key = String(skill.get("key", ""))
	shown._follows = wide <= 0.0 or skill["field"].get("follows", false)
	shown.modulate.a = 0.0
	Telegraph.under_actors(hero.world, shown)
	shown.global_position = centre.round()
	if wide > 0.0:
		var ring := Sprite2D.new()
		ring.texture = _ring(roundi(wide))
		ring.position.y = FigureArt.GROUND
		ring.modulate = Color(String(look["light"])) if look["light"] != "" else UiStyle.GOLD
		Lights.unshade(ring)
		shown.add_child(ring)
		if look["floor"] != "" and not GameState.settings.reduce_motion:
			var laid := SkillFx.looping(look["floor"], null)
			laid.modulate.a = FLOOR_ALPHA
			shown.add_child(laid)
	if look["stays"] != "" and not GameState.settings.reduce_motion:
		var round_them := SkillFx.looping(look["stays"], hero)
		round_them.z_as_relative = false
		round_them.z_index = SkillFx.Z
		shown.add_child(round_them)
	if look["stands"] != "" and not GameState.settings.reduce_motion:
		shown._stands = SkillFx.looping(look["stands"], null)
		var grown := int(ItemIcons.spell(look["stands"]).get("grown", 0))
		shown._stands.animation_looped.connect(func() -> void: shown._stands.frame = grown)
		hero.world.actors.add_child(shown._stands)
		# Behind whoever stands on that very spot: the hero, more often than not.
		shown._stands.global_position = centre.round() + Vector2.UP
		shown._stands.offset += Vector2.DOWN
		shown.tree_exiting.connect(shown._stands.queue_free)
	return shown


func _process(delta: float) -> void:
	var left: float = _hero.lasting.share_left(_key) if is_instance_valid(_hero) else 0.0
	if _follows and is_instance_valid(_hero):
		global_position = _hero.global_position.round()
	modulate.a = move_toward(modulate.a, 1.0 if left > 0.0 else 0.0, delta / (COMES if left > 0.0 else GOES))
	if _stands != null:
		_stands.modulate.a = modulate.a
	if left <= 0.0 and modulate.a == 0.0:
		queue_free()


## A ring `wide` px round on whole pixels, white to be coloured: its edge in
## short strokes, the ground within barely lit. One a width.
static func _ring(wide: int) -> ImageTexture:
	if not _rings.has(wide):
		var art := Image.create_empty(wide * 2 + 1, wide * 2 + 1, false, Image.FORMAT_RGBA8)
		for y in art.get_height():
			for x in art.get_width():
				var off := Vector2(x - wide, y - wide)
				var far := off.length()
				if far > wide:
					continue
				var stroke := fposmod(off.angle() * wide / 11.0, 1.0) < 0.62
				art.set_pixel(x, y, Color(1, 1, 1, EDGE if far > wide - 1.0 and stroke else WITHIN))
		_rings[wide] = ImageTexture.create_from_image(art)
	return _rings[wide]

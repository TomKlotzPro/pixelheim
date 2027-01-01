class_name CrateBack
extends OnBack
## areas: travel town
## Rook's crate on the hero's back (CrateRun), on the frame a load goes on: Vex's box,
## to look at.

const LOOKS_LIKE := "bet"


static func hang_on(hero: Player) -> CrateBack:
	var sprite: AnimatedSprite2D = hero.sprite
	var there := sprite.get_node_or_null("crate_back") as CrateBack
	if there != null:
		return there
	var crate := CrateBack.new()
	crate.name = "crate_back"
	sprite.add_child(crate)
	sprite.add_child(crate.straps)
	return crate


func follow() -> void:
	var hero := get_parent() as AnimatedSprite2D
	if hero == null:
		return
	if not CrateRun.carried:
		leave()
		return
	var action := String(hero.animation).get_slice("_", 0)
	wear("" if action == "death" else LOOKS_LIKE, String(hero.animation).trim_prefix(action + "_"), FigureArt.drawn(action, hero.frame), Vector2(0, Wading.sunk(hero)))
	show_behind_parent = not over


func leave() -> void:
	straps.queue_free()
	queue_free()

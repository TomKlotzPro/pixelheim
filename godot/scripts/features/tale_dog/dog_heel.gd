class_name DogHeel
extends Node
## areas: town story
## The village's dog while what he buried is carried home (« What the Dog Knows »):
## at the hero's heel, over the ground they walked, for he means to see it done. He
## looks elsewhere as each is handed back.

## Pixels a second, and how far behind he keeps: out of the hand's reach, or E was
## his all the way.
const PACE := 104.0
const BEHIND := 40.0

var world: World
var dog: Npc
var _trail := PackedVector2Array()


func _ready() -> void:
	dog.unmarked = true
	# Turning back in a lane, the hero walks through him.
	dog.body.set_deferred("disabled", true)


func _physics_process(delta: float) -> void:
	if not is_instance_valid(dog) or dog.away or dog.is_queued_for_deletion():
		queue_free()
		return
	var hero := world.player.position
	var to := dog.position
	if to.distance_to(hero) <= BEHIND:
		_trail.clear()
	else:
		if _trail.is_empty() or _trail[-1].distance_to(hero) > 4.0:
			_trail.append(hero)
		to = to.move_toward(_trail[0], PACE * delta)
		if to.distance_to(_trail[0]) < 1.0:
			_trail.remove_at(0)
	dog.led(to, delta)
	dog.gather_at = dog.cell


## Nothing to do with him: his back to whoever has just been given theirs.
func look_off() -> void:
	dog.look_to(Vector2i(0, -1) if world.player.facing.y >= 0.0 else Vector2i(0, 1))


## He stays where he is, till he goes to what he does next.
func leave() -> void:
	dog.unmarked = false
	dog.body.set_deferred("disabled", false)
	queue_free()

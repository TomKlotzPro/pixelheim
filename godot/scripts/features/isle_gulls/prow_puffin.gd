class_name ProwPuffin
extends Sprite2D
## areas: travel
## The one who came back, grown, at the prow of the hero's boat (Pufflings.rides): he
## faces the way she goes, and bows to Saltmere.

## How far ahead of her middle he stands, and how high off the water.
const AHEAD := 25.0
const HIGH := 11.0

var boat: Boat


func _ready() -> void:
	centered = false
	material = Npc.rim_material()
	offset = -WorldArt.foot(GullRockLayer.ART, "puffin")


func _process(_delta: float) -> void:
	position = (Boat.on_water(boat.heading, AHEAD) - Vector2(0, HIGH)).round()
	flip_h = cos(boat.heading) < 0.0
	# Beyond her sail when she heads away from us.
	boat.move_child(self, 2 if sin(boat.heading) < -0.2 else boat.get_child_count() - 1)
	var time := GameClock.played()
	var bows := not GameState.settings.reduce_motion and fmod(time, 9.0) < 0.9
	texture = WorldArt.texture(GullRockLayer.ART, "puffin_bow" if bows else "puffin", int(fmod(time, 9.0) * 5.0) % 5 if bows else int(time * 1.3) % 4)

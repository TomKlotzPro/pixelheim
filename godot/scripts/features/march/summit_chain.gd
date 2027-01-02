class_name SummitChain
extends Node2D
## areas: travel story combat +summit*
## One of the three chains, link by link from his collar to what holds him: it
## hangs to the ground and lies there while he is quiet, and comes up straight
## as he pulls (SummitBeast.pull).

## From link to link, and how far a link's own picture turns (tools/hand/
## summit.py `links`: sixteen ways flat, sixteen on its edge).
const PITCH := 7.0
const WAYS := 16
## How high its ring is over the foot of what holds it.
const HIGH := {"throne": 8.0, "winch": 6.0, "ringstone": 48.0}
## How far it strays as it lies, and how long it takes to fall.
const STRAYS := 11.0
const FALLS_S := 0.5
const COMES_AWAY := 0.3

var beast: SummitBeast
var hold := ""
## Where its ring is, on the map.
var ring := Vector2.ZERO
var fallen := 0.0
var _falls := false
static var _links: Array[Texture2D] = []


func _init(of: SummitBeast, by: String) -> void:
	beast = of
	hold = by
	name = "summit_chain_" + by
	var work: Array = SummitView.WORKS[by]
	var at: Array = WorldArt.about(SummitView.ART, work[0])["ring"]
	ring = work[1] + Vector2(at[0], at[1]) - WorldArt.foot(SummitView.ART, work[0])
	if _links.is_empty():
		for i in WAYS * 2:
			_links.append(WorldArt.texture(SummitView.ART, "link", i))


func _ready() -> void:
	material = Relief.material(Relief.PLAIN, false)


func _process(delta: float) -> void:
	if _falls:
		fallen = minf(1.0, fallen + delta / FALLS_S)
	# Before him, but for the one that goes round behind.
	position = Vector2(beast.position.x, beast.position.y + (-1.0 if hold == "throne" else 1.0))
	queue_redraw()


func fall() -> void:
	_falls = true


## Its links' middles, from his collar on, on the map.
func links() -> PackedVector2Array:
	var from := beast.position + Vector2(beast.collar().x, 0.0)
	var high := -beast.collar().y
	var to := Vector2(ring.x, ring.y + HIGH[hold])
	var low: float = HIGH[hold]
	if _falls:
		high *= 1.0 - fallen
		low = 0.0
		# It has come away from its work, and lies nearer him.
		to = to.lerp(from, COMES_AWAY * fallen)
	var way := to - from
	var side := way.orthogonal().normalized()
	var drop := clampf(high * 0.75 / maxf(1.0, way.length()), 0.12, 0.8)
	var out := PackedVector2Array()
	var was := from - Vector2(0, high)
	out.append(was)
	var taut := 0.0 if _falls else beast.pull
	for i in range(1, 241):
		var t := i / 240.0
		var hangs := high * pow(maxf(0.0, 1.0 - t / drop), 2.0) + low * pow(maxf(0.0, 1.0 - (1.0 - t) / 0.22), 2.0)
		var strays := side * STRAYS * sin(t * TAU) * sin(t * PI) * (1.0 - taut)
		var straight := lerpf(high, low, t) - 14.0 * t * (1.0 - t)
		var at := from + way * t + strays - Vector2(0, lerpf(hangs, straight, taut))
		if at.distance_to(was) >= PITCH:
			out.append(at)
			was = at
	return out


func _draw() -> void:
	var at := links()
	for i in at.size():
		var way := at[mini(i + 1, at.size() - 1)] - at[maxi(i - 1, 0)]
		var turn := posmod(roundi(way.angle() / (PI / WAYS)), WAYS)
		draw_texture(_links[turn + WAYS * (i % 2)], (at[i] - position - Vector2(8.5, 8.5)).round())

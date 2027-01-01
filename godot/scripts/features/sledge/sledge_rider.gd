class_name SledgeRider
extends Node2D
## areas: dungeon travel +icecave* +frostgate
## Aske's old sledge with everyone on it: the hero sitting in what they wear
## (as on the throne, ThroneSeat), Liane's lantern on its nose, and their
## animal behind them, ears in the wind. Drawn coming at us, at seven turns.

## The seat over the snow, where the animal sits, and the lantern.
const SEAT := 1.0
const PERCH := Vector2(12, -14)
const LANTERN_AT := Vector2(-15, -12)
const LANTERN := "lianes_lantern"

var _seat := Node2D.new()
var _shade: Sprite2D
var _wood: Array[Sprite2D] = []
var _halves: Array[Sprite2D] = []
var _stood: Array[Vector2] = []
var _pet: AnimatedSprite2D
## What they carry on their back (Loads).
var _load: OnBack


func _ready() -> void:
	_shade = SledgeSlope.shadow_of(Vector2(32, 12))
	_shade.position = Vector2(0, 2)
	add_child(_shade)
	add_child(_seat)
	_wood.append(_part("sledge_back"))
	_take_pet()
	_load = OnBack.hang(_seat)
	var ground := int(FigureArt.table(FigureArt.RIG)["ground"])
	for half: Vector2i in [Vector2i(0, ThroneSeat.HIPS), Vector2i(ThroneSeat.HIPS + ThroneSeat.THIGHS, HeroArt.CELL)]:
		var part := Sprite2D.new()
		part.region_enabled = true
		part.region_rect = Rect2(FigureArt.drawn("idle", 0) * HeroArt.CELL, half.x, HeroArt.CELL, half.y - half.x)
		part.centered = false
		part.texture = HeroArt.texture(GameState.upkeep.hero_clad())
		part.material = Npc.rim_material()
		_seat.add_child(part)
		_halves.append(part)
		_stood.append(Vector2(-HeroArt.CELL / 2.0, half.x - ground - SEAT + (ThroneSeat.THIGHS if half.x == 0 else 0)))
	_seat.move_child(_load.straps, -1)
	_wood.append(_part("sledge_front"))
	var lantern := SledgeWay.lantern(6.0, Lights.LANTERN_ENERGY)
	lantern.position = LANTERN_AT
	_seat.add_child(lantern)
	pose(0.0, 0.0, 0.0)


func _part(piece: String) -> Sprite2D:
	var out := Sprite2D.new()
	out.centered = false
	out.offset = -WorldArt.foot(SledgeSlope.ART, piece)
	out.set_meta("piece", piece)
	_seat.add_child(out)
	return out


## Who goes with the hero sits behind them.
func _take_pet() -> void:
	var id := Pets.beside(GameState.settlement)
	if id == "":
		return
	var art := Pets.sheet(id, Pets.age(GameState.settlement, id), Pets.kept(GameState.settlement, id)["coat"])
	_pet = AnimatedSprite2D.new()
	_pet.sprite_frames = Figures.frames(art)
	_pet.material = Juice.fighter_material()
	_pet.position = PERCH + Vector2(0, Figures.lift(art))
	_pet.play(Figures.pick(_pet.sprite_frames, "idle", "down"))
	_seat.add_child(_pet)


## Leaning `lean` (-1..1) into its turn, `up` pixels over the snow, `seconds`
## into the run: it shivers over the snow as it goes.
func pose(lean: float, up: float, seconds: float) -> void:
	_seat.position.y = -up
	_shade.scale = Vector2.ONE * clampf(1.0 - up / 90.0, 0.6, 1.0)
	var turn := clampi(roundi(lean * 3.4), -3, 3)
	for part in _wood:
		part.texture = SledgeSlope.frame_of(String(part.get_meta("piece")), turn + 3)
	var shivers := 1.0 if seconds > 0.0 and up == 0.0 and fmod(seconds * 9.0, 2.0) < 1.0 else 0.0
	for i in _halves.size():
		_halves[i].position = (_stood[i] + Vector2(turn * (2 - i), absf(turn) * 0.5 + shivers)).round()
	_load.wear(Loads.on_back(GameState.post), "down", FigureArt.drawn("idle", 0), _halves[0].position + Vector2.ONE * HeroArt.CELL / 2.0)
	if _pet != null:
		_pet.rotation = 0.0
		_pet.offset = Vector2(-turn, shivers)


## Thrown over, `by` 0..1 of the way: once round and on, to lie with its runners
## in the air. By eighths of a turn, or its pixels smear.
func tumble(by: float) -> void:
	var turned := roundf(by * 12.0) * TAU / 8.0
	_seat.rotation = turned
	var middle := Vector2(0, -14)
	_seat.position = middle - middle.rotated(turned) - Vector2(0, 30.0 * absf(sin(by * PI * 2.0)) * (1.0 - by))

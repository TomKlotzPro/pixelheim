class_name AfternoonPlay
extends Node2D
## areas: town story
## One afternoon of the ruler being played (Afternoons), on the village's own
## ground with nothing held still: what its kind shares. A kind says how it
## begins (`_begin`), what a tick does (`_tick`), what E does (`press`, and
## where its cap stands, `target`) and how it would be played by itself
## (`_bot`, the harness's); it ends with `end(grade)`. It ends by itself when
## the hero walks off, and can be begun again till evening.

signal ended(grade: int)

const TILE := MapView.TILE
## Further off than this from where it goes on, they have gone.
const LEFT := 30 * TILE
const CHEER_S := 3.2

var world: World
var ruling := ""
var row: Dictionary
## The harness plays it.
var bot := false
var over := false
var clock := 0.0
var _cheered := 0.0
var _cheer := 0


func _ready() -> void:
	# No "!" over those who are in it.
	_marked(false)
	tree_exiting.connect(_marked.bind(true))
	_begin()


func _marked(shown: bool) -> void:
	for who: Npc in folk() if world.is_inside_tree() else []:
		who.unmarked = not shown


func _physics_process(delta: float) -> void:
	if over:
		return
	clock += delta
	_cheered -= delta
	# (Whoever walks up later too.)
	if Engine.get_physics_frames() % 30 == 0:
		_marked(false)
	_tick(delta)
	if over:
		return
	if bot:
		_bot()
	if world.player.dead or hero().distance_to(centre()) > LEFT:
		end(Afternoons.MISSED)


func _begin() -> void:
	pass


func _tick(_delta: float) -> void:
	pass


func _bot() -> void:
	pass


## E: true when it was this play's.
func press() -> bool:
	return false


## What E would meet now, in the world's pixels; empty for nothing.
func target() -> Rect2:
	return Rect2()


## Where it goes on, for whoever walks off.
func centre() -> Vector2:
	return at(int(row["at"][0]), int(row["at"][1]))


## Where the Next line leads meanwhile, {} for where it did.
func lead() -> Dictionary:
	return {}


func end(grade: int) -> void:
	if over:
		return
	over = true
	world.player.scripted_dir = Vector2.ZERO
	ended.emit(grade)


# --- What they share ----------------------------------------------------------

func hero() -> Vector2:
	return world.player.global_position


static func at(x: float, y: float) -> Vector2:
	return Vector2((x + 0.5) * TILE, (y + 0.5) * TILE)


## A thing stood `where` (its foot), sorted with whoever walks by.
func thing(piece: String, where: Vector2, family := "afternoon") -> Node2D:
	var root := Node2D.new()
	root.position = where
	var sprite := WorldArt.sprite(family, piece)
	sprite.name = "sprite"
	root.add_child(sprite)
	stand(root)
	return root


## `node` among those who walk, and gone with the play.
func stand(node: Node2D) -> void:
	world.actors.add_child(node)
	node.add_to_group("decor")
	tree_exiting.connect(node.queue_free)


## An animal of ours, its `looks` as {name: piece}, played by `show_as`.
func beast(pieces: Array, where: Vector2, fps := 7.0) -> AnimatedSprite2D:
	var sheet := SpriteFrames.new()
	for piece: String in pieces:
		sheet.add_animation(piece)
		sheet.set_animation_speed(piece, fps)
		for i in int(WorldArt.about("afternoon", piece)["frames"]):
			sheet.add_frame(piece, WorldArt.texture("afternoon", piece, i))
	var out := AnimatedSprite2D.new()
	out.sprite_frames = sheet
	out.centered = false
	out.position = where
	stand(out)
	show_as(out, pieces[0], false)
	return out


## `look` of a beast, its feet where they were whichever way it looks.
static func show_as(one: AnimatedSprite2D, look: String, left: bool) -> void:
	one.play(look)
	one.flip_h = left
	var foot := WorldArt.foot("afternoon", look)
	one.offset = -foot if not left else Vector2(foot.x - WorldArt.size("afternoon", look).x, -foot.y)


## Ground one may walk on: not a wall, the water nor a thing set out.
func open(spot: Vector2) -> bool:
	return world.map.is_walkable(Packs.cell_of(spot)) and not world.map.portals.has(Packs.cell_of(spot))


## `from` moved by `by`, along whatever stands in the way.
func slid(from: Vector2, by: Vector2) -> Vector2:
	for way: Vector2 in [by, Vector2(by.x, 0), Vector2(0, by.y)]:
		if way != Vector2.ZERO and open(from + way):
			return from + way
	return from


func folk() -> Array:
	return world.get_tree().get_nodes_in_group("npcs").filter(func(one: Npc) -> bool: return one.data.get("afternoon", false) and not one.away)


func one(id: String) -> Npc:
	for who: Npc in folk():
		if who.data["id"] == id:
			return who
	return null


## A word over a head, or wherever something happens.
func say(words: String, over_it: Vector2) -> void:
	if words != "":
		world.fx.say(words, over_it)


## Somebody there has a word for what has just been done, one at a time and not
## every time, and jumps.
func cheer(loud := false) -> void:
	var here := folk()
	if here.is_empty() or (_cheered > 0.0 and not loud):
		return
	_cheered = CHEER_S
	var who: Npc = here[_cheer % here.size()]
	var words: Array = row.get("cheers", [])
	if not words.is_empty():
		say(words[_cheer % words.size()], Vector2(who.position.x, who.figure().position.y - 12.0))
	_cheer += 1
	hop(who)


## All of them at once.
func hurrah() -> void:
	for who: Npc in folk():
		hop(who, 2)


static func hop(who: Npc, times := 1) -> void:
	if GameState.settings.reduce_motion or who.sprite == null or who.gait.walking or who.has_meta("hops"):
		return
	who.set_meta("hops", true)
	var foot := who.sprite.position.y
	var tween := who.create_tween()
	for i in times:
		tween.tween_property(who.sprite, "position:y", foot - 5.0, 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(who.sprite, "position:y", foot, 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(who.remove_meta.bind("hops"))


## The harness's hero walks to `spot`, round what stands between.
func walk_to(spot: Vector2, near := 3.0) -> bool:
	if hero().distance_to(spot) <= near:
		world.player.scripted_dir = Vector2.ZERO
		return true
	var way := Packs.route(Packs.route_grid(world.map, Rect2i(Vector2i.ZERO, world.map.size)), Packs.cell_of(hero()), Packs.cell_of(spot)) if Engine.get_physics_frames() % 12 == 0 or not has_meta("way") else get_meta("way") as Array
	set_meta("way", way)
	var next := spot
	for cell: Vector2i in way.slice(1):
		if hero().distance_to(Packs.middle(cell)) > 6.0:
			next = Packs.middle(cell) if Packs.cell_of(spot) != cell else spot
			break
	world.player.scripted_dir = hero().direction_to(next)
	return false


## Somebody passing through: a figure of the village's folk that walks where
## it is told, with something over their head if they carry it.
class Visitor extends Node2D:
	var sprite: AnimatedSprite2D
	var gait: Gait
	var load_: Node2D
	var _way := "right"

	func _init(look: String, where: Vector2) -> void:
		var art := Figures.villager(look)
		sprite = AnimatedSprite2D.new()
		sprite.sprite_frames = Figures.frames(art)
		sprite.position = Vector2(0, Figures.lift(art))
		sprite.material = Npc.rim_material()
		add_child(EnemyDrawing.ground_shadow(sprite, 1.0, sprite.position.y))
		add_child(sprite)
		gait = Gait.new(sprite, art, 1.0)
		position = where

	func carry(piece: String, family := "things") -> void:
		load_ = WorldArt.sprite(family, piece)
		load_.position = Vector2(0, -12)
		load_.z_index = 1
		add_child(load_)

	## On towards `to`; true once there.
	func go(to: Vector2, speed: float, delta: float) -> bool:
		var by := (to - position).limit_length(speed * delta)
		position += by
		if by.length() > 0.01:
			_way = Gait.steer(_way, by)
			gait.walk(_way, by.length(), delta)
			return position.distance_to(to) < 0.5
		halt(delta)
		return true

	func halt(delta: float) -> void:
		if gait.rest(delta):
			sprite.play(Figures.pick(sprite.sprite_frames, "idle", _way))

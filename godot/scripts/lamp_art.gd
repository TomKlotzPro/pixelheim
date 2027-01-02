class_name LampArt
## areas: town rooms field night title +town-age*
## Lamps (PIX-311). A street lamp is one of our own things (WorldArt): a crook
## with a small dragon that holds the lantern, a small flame in its pane by
## day, lit at night in the beats of its flame (the only part the dark doesn't
## touch), with a lantern either side at the square's corners (`look`,
## PIX-524); a few hang from the smith's iron or the carpenter's beam (ARMS). A
## house's own glass is lit in its picture (HouseArt), a room's in its
## window's. The hero's own Tin Lantern hangs at their belt (HeroArt.lantern).

## Each look (`look`): its picture in `things`.
const LOOKS := {
	"post": "lamp_post", "post_left": "lamp_post_left", "double": "lamp_double",
	"swan": "lamp_swan", "swan_left": "lamp_swan_left", "beam": "lamp_beam", "beam_left": "lamp_beam_left",
}
## Those that hang from another arm than the crook, by map and row: the two
## either side of a way are alike.
const ARMS := {"town": {4: "swan", 19: "beam"}, "greyhold": {13: "swan", 26: "beam", 28: "beam"}, "blackiron": {10: "beam", 13: "beam", 18: "beam", 23: "beam", 28: "beam"}}
const LIT_FPS := 5.0


## Lamp `name` of LOOKS: by day ("cold"), what shines of it over that in the
## beats of its flame ("lit"), its "foot" and the heart of each flame, where
## a halo stands ("halos"); `snow` lies on it where our hand drew it so.
static func look(name: String, snow := false) -> Dictionary:
	var piece: String = LOOKS[name]
	var under := "_snow" if snow and WorldArt.has("things", piece + "_snow") else ""
	var cold := piece + "_off" + under
	piece += under
	var said := WorldArt.about("things", piece)
	return {
		"cold": WorldArt.texture("things", cold), "lit": WorldArt.frames("things", piece, LIT_FPS, true),
		"foot": WorldArt.foot("things", piece),
		"halos": ["flame", "flame2"].filter(func(key: String) -> bool: return said.has(key)).map(func(key: String) -> Vector2: return Vector2(said[key][0], said[key][1])),
	}


## Where a lantern of the five has its foot, from its cell's middle; and its
## halo, `HALO` pixels round the flame, at `HALO_PEAK` of its light.
const FIVE_FOOT := Vector2(0, 7)
const HALO := 20.0
const HALO_PEAK := 0.45
## What each of the five left behind (Town.lanterns' order), and where it lies
## from its lantern's foot.
const KEEPSAKES := ["marens_promise", "oskars_shield", "lianes_lantern", "tams_ladle", "last_ingot"]
const KEPT_AT := Vector2(12, 3)


## One of the five lanterns on the square, `i` in Town.lanterns' order: its
## glass cold (five_lit lights it), its ribbon the climber's it stands for, and
## their keepsake at its foot once it is `given`.
static func five(i: int, given := false) -> Node2D:
	var root := Node2D.new()
	root.position = MapView.center(Town.lanterns()[i])
	root.add_to_group("decor")
	var post := WorldArt.sprite("things", "lantern_%d_off" % (i + 1))
	post.position = FIVE_FOOT
	post.material = Relief.lamp_post()
	root.add_child(post)
	if given:
		var keepsake := WorldArt.sprite("story", KEEPSAKES[i])
		keepsake.position = FIVE_FOOT + KEPT_AT
		root.add_child(keepsake)
	return root


## It lit: the flame in its glass, a halo round it, and its light reaching
## `reach` pixels (0: none of its own).
static func five_lit(root: Node2D, i: int, reach: float, tint: Color, energy: float) -> void:
	var piece := "lantern_%d" % (i + 1)
	var wick := WorldArt.about("things", piece)["flame"] as Array
	var heart := FIVE_FOOT - WorldArt.foot("things", piece) + Vector2(wick[0], wick[1])
	var flame := AnimatedSprite2D.new()
	flame.sprite_frames = WorldArt.frames("things", piece, LIT_FPS, true)
	flame.centered = false
	flame.offset = -WorldArt.foot("things", piece)
	flame.position = FIVE_FOOT
	flame.material = Lights.unshaded()
	flame.play()
	flame.frame = i % flame.sprite_frames.get_frame_count("default")
	root.add_child(flame)
	halo(root, heart, reach, tint, energy)


## A halo round a flame at `heart` of `root`, and its light reaching `reach` pixels
## (0: none of its own).
static func halo(root: Node2D, heart: Vector2, reach: float, tint := Lights.LAMP, energy := Lights.LAMP_ENERGY) -> void:
	var round_it := Sprite2D.new()
	round_it.texture = Lights.soft()
	round_it.scale = Vector2.ONE * HALO * 2.0 / round_it.texture.get_width()
	round_it.self_modulate = Color(LightsLayer.HALO_TINT, HALO_PEAK)
	round_it.material = Lights.glow()
	round_it.position = heart
	root.add_child(round_it)
	if reach > 0.0:
		root.add_child(Lights.make(heart, reach, tint, energy, true))

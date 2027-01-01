class_name Faces
## areas: town story
## The cast's faces, drawn by hand for the talk box: 64 art pixels square, by
## the speaker's `sprite` (assets/ui/faces), looking right to where the words
## are, the foot cut straight for the window's frame to hide. They are ours,
## so they live in git, unlike the packs the small figures come from.

const ART := "res://assets/ui/faces/%s.png"


## `sprite`'s face as they say `line`, null while nobody has drawn them.
## `<sprite>-2` is a second mood, for a line that laughs or shouts (« ! ») or
## that their record picks by hand (npcs.json `smiles`: Maren teases without
## raising her voice). `<sprite>-3` is a third, for the `grave` ones: what
## Maren owns to at the shrine.
static func of(sprite: String, line := "", smiles := [], grave := []) -> Texture2D:
	sprite = drawn_as(sprite)
	var mood := ART % (sprite + ("-3" if line in grave else "-2"))
	# Another look of somebody's (tilly_coat) has their face.
	if not ResourceLoader.exists(ART % sprite):
		sprite = sprite.get_slice("_", 0)
	var path := mood if ("!" in line or line in smiles or line in grave) and ResourceLoader.exists(mood) else ART % sprite
	return load(path) as Texture2D if ResourceLoader.exists(path) else null


## The drawing of `sprite` as they are today, their face and their figure: Old
## Pell without his canary while she is lost. His thanks for her are said with
## her back, before the quest closes with the talk. The crown's guard and its
## recruits, in the cloth of the country's flag.
static func drawn_as(sprite: String) -> String:
	if sprite == "pell" and GameState.questing.thanked != "pell_canary" and not GameState.progression.quests.get("pell_canary", {}).get("done", false):
		return "pell-alone"
	return Realm.clothed(sprite, FigureArt.table("folk/folk.json"), GameState.settlement)


## The same face to put on a screen, `px` canvas pixels to an art pixel: a
## menu's two, a talk's three. Null while nobody has drawn them.
static func shown(sprite: String, line := "", px := UiStyle.UI_SCALE) -> TextureRect:
	var face := of(sprite, line)
	if face == null:
		return null
	var node := TextureRect.new()
	node.texture = face
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.custom_minimum_size = face.get_size() * px
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node

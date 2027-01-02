extends HandJob
## areas: town quest screen
## A hand lent with the post: a sack beside the post box on the square, and nobody's name on
## anything in it. Sorted with Pip at his table (SortingScreen), by Sorting's rules.

const SACK := Vector2i(43, 22)

var screen: SortingScreen


static func spot(map_id: String) -> Vector2i:
	return SACK if map_id == Post.box_map() else NOWHERE


static func lies() -> Array:
	return ["hands_post", "ready"]


func _begin() -> void:
	# He says it himself, at the table.
	world.messages.withdraw(row["how"])
	screen = SortingScreen.new()
	screen.row = row
	screen.bot = bot
	screen.post = Sorting.of_day(Gathering.day_of(GameState.world.steps), GameState.settlement.town_tier, Banquet.lives_here.bind(GameState))
	screen.on_done = end
	world.add_child(screen)

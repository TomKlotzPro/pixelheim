extends Feature
## areas: dungeon story screen +cellars* +greyhold*
## Greyhold's garrison in the game: its map layers (GarrisonLayer), E at a
## post, a blow on one, the Next line down there, the captain's call that
## nobody answers; and in the harness `--call`, `register` and the
## report's garrison=, their rows beside this script and their flows in tools/flows.d/garrison.txt.
## The rule is Garrison's (scripts/state/garrison.gd), the posts are
## GarrisonPosts', the register's page RegisterScreen's.


func layers() -> Dictionary[String, MapLayer]:
	return {"garrison": GarrisonLayer.new()}


## The posts on `view`'s floor, null where there are none.
static func of(view: MapView) -> GarrisonPosts:
	return view.dungeon_objects.get_node_or_null("garrison") as GarrisonPosts if view != null and is_instance_valid(view.dungeon_objects) else null


func prompt_at(world: World, _cell: Vector2i) -> Variant:
	var posts := of(world.view)
	return posts.target(world) if posts != null else null


func interact(world: World, _cell: Vector2i) -> bool:
	var posts := of(world.view)
	return posts != null and posts.interact(world)


func struck(world: World, finds: Callable) -> void:
	var posts := of(world.view)
	if posts != null:
		posts.struck(world, finds)


func every_second(world: World) -> void:
	GarrisonPosts.hand_register(world)
	var posts := of(world.view)
	if posts != null:
		posts.greet(world)


func lead(world: World) -> Dictionary:
	var posts := of(world.view)
	return posts.lead() if posts != null else {}


## `--call right`: the soldier in reach called by his name, `wrong` by the
## next man's, or by the name given.
func step_call(h: Harness) -> void:
	var posts := of(h.world.view)
	var post := posts.at_hand(h.world) if posts != null else null
	if post == null:
		return
	var said := h.flags.value("--call")
	var men := Garrison.soldiers()
	var called: String = {"right": post.who["id"], "wrong": men[(men.find(post.who) + 1) % men.size()]["id"]}.get(said, said)
	posts.answer(h.world, post, called)
	await h.get_tree().process_frame


## `register`: Captain Hale's register, to read.
func step_register(h: Harness) -> void:
	h.world.add_child(RegisterScreen.new())
	await h.get_tree().create_timer(0.4).timeout


func field_garrison(report: HarnessReport) -> String:
	var posts := of(report.world.view)
	if posts != null:
		return posts.describe()
	var glass := GarrisonLayer.keep_panes(report.world.view)
	return "windows %d of %d" % [glass.filter(func(pane: Sprite2D) -> bool: return pane.visible).size(), glass.size()] if not glass.is_empty() else ""

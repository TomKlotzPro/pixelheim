class_name Posting
extends RefCounted
## areas: town story quest save
## The Pixelheim Post in play (PIX-320): the day's post taken from the box
## on the square, a piece handed over to its addressee (their line, the
## tip, a reply to carry back). The rules are Post's; what the hero did is
## GameState's `post` section, reached through `owner`.

const GameStateScript := preload("res://scripts/state/game_state.gd")

## The GameState this works on, never the `GameState` autoload: tests build
## their own (GameStateScript.new()), and a module reaching the autoload
## would change the real game's state from inside one.
var owner: GameStateScript


func _init(state: GameStateScript) -> void:
	owner = state


## Whether the Post is open for this hero (Post.open).
func is_open() -> bool:
	return Post.open(owner.progression, owner.settlement)


## Today, as the box counts its mornings.
func today() -> int:
	return Post.day_of(owner.world.steps)


## What the post box on the square holds now, by piece id.
func in_box() -> Array[String]:
	return Post.in_box(owner.post, today(), owner.progression, owner.settlement, owner.world.discovered)


## E at the post box: the day's post into the satchel, and the line to
## show (where it goes, or that the box is empty till the morning). "" while
## the Post isn't open.
func take_bag() -> String:
	if not is_open():
		return ""
	var ids := in_box()
	# Something for the hero, for once: thanks for a letter fifty years late.
	var thanks := LostLetters.thanks(owner)
	if thanks != "":
		owner.noted.emit([thanks])
	if ids.is_empty():
		if owner.post.taken >= today():
			return Text.t("The post box is empty. Fresh post comes in the morning.")
		return Text.t("Nothing in the post box today. Fresh post comes in the morning.")
	Post.take(owner.post, ids, today())
	owner.mark_dirty()
	owner.save_now()
	fly(ids)
	if ids.size() == 1:
		return Text.t("You take the day's post: one piece, for %s.") % Post.where(Post.piece(ids[0]), owner.progression, owner.settlement)
	return Text.t("You take the day's post: %d pieces. Who each is for is in the journal's Post tab.") % ids.size()


## The Dragon Post (PIX-326): after the story, Fafnyr flies the piece of
## the day's post (`ids`) going furthest straight to its addressee as it's
## taken, delivered as a word with them would (Post.dragon_pick), and the
## log says so.
func fly(ids: Array[String]) -> void:
	if not Post.dragon_open(owner.progression, owner.settlement):
		return
	var npc_id := Post.dragon_pick(ids, owner.progression, owner.settlement)
	if npc_id == "":
		return
	owner.noted.emit(Post.flown_lines(Text.mid(Post.where(carried_for(npc_id), owner.progression, owner.settlement)), today()))
	owner.noted.emit([deliver(npc_id)])


## A piece come by on the way, never through the box (`found`: the first
## lamp, in the kings' hoard): into the satchel, once.
func find(piece_id: String) -> void:
	if piece_id in owner.post.bag or piece_id in owner.post.delivered:
		return
	owner.post.bag.append(piece_id)
	owner.mark_dirty()
	owner.save_now()


## The piece in the satchel for `npc_id` ({} for none): handed over at the
## end of a word with them.
func carried_for(npc_id: String) -> Dictionary:
	return Post.carried_for(owner.post, npc_id)


## The piece for `npc_id` handed over as the word with them ends: their
## tip (and now and then a thing to keep, or a recipe for the book), the
## thread on a step, the courier's book stamped on their page (PIX-321, PIX-375),
## and its reply, if one follows, in the satchel to carry back (said in the
## log, with a page stamped for the first time); and counted toward the
## routes it travelled (PIX-322: signposts going up, a waystation offered on
## the board, said in the log too). Returns the line to show, "" when
## they're owed none.
func deliver(npc_id: String) -> String:
	var entry := carried_for(npc_id)
	if entry.is_empty():
		return ""
	var place := Post.page_for(npc_id, owner.progression, owner.settlement)
	var new_page := place != "" and not owner.post.stamps.has(place)
	var reply := Post.hand_over(owner.post, String(entry["id"]))
	Post.stamp(owner.post, String(entry["id"]), place, today())
	Thanks.teach("letter", owner)
	var paid: Array[String] = []
	var tip := owner.pack.earn(int(entry.get("tip", 0)))
	if tip > 0:
		paid.append(Text.t("+%d gold") % tip)
	var kept := Post.kept(entry)
	if kept["gift"] != "":
		owner.pack.add_item(kept["gift"])
		paid.append(Catalog.item_name(kept["gift"]))
	if kept["recipe"] != "":
		paid.append(Text.t("a recipe in your book: %s") % Catalog.item_name(String(Economy.recipe(kept["recipe"]).get("itemId", ""))))
	owner.pack_changed()
	owner.save_now()
	var notes: Array[String] = []
	if new_page:
		notes.append(Text.t("New postmark: %s.") % Text.mid(Catalog.place_name(place)))
	if not reply.is_empty():
		notes.append(Text.t("A reply to carry back: %s.") % reply["addressed"])
	notes.append_array(Routes.carry(owner.post, entry, owner.progression, owner.settlement))
	if not notes.is_empty():
		owner.noted.emit(notes)
	if paid.is_empty():
		return Text.t("Delivered: %s.") % entry["addressed"]
	return Text.t("Delivered: %s. %s.") % [entry["addressed"], ", ".join(paid)]

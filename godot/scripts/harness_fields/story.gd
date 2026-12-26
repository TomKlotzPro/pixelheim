extends HarnessFields
## areas: all
## What the report line says of the story: its chapters, its scenes and its
## talks, the ways it keeps shut, and the quest it leads to.


func field_barred() -> String:
	return world.departure.barred_said


func field_book() -> String:
	var names: Array = world.view.room.get("pieces", []).map(func(piece: Dictionary) -> String: return piece["name"])
	return "shut" if names.has("desk_orders_shut") else ("open" if names.has("desk_orders") else "")


## The chapter card up, or null.
func _chapter_card() -> ChapterScreen:
	for node in world.get_children():
		if node is ChapterScreen:
			return node
	return null


func field_chapter() -> String:
	var card := _chapter_card()
	return str(card.number) if card != null and not card.continued else ""


func field_continued() -> String:
	var card := _chapter_card()
	return str(card.number) if card != null and card.continued else ""


func field_credits() -> String:
	for node in world.get_children():
		var scene := node as Cutscene
		if scene != null and not scene.finished and scene.roll_end != "":
			return scene.roll_end
	return ""


func field_ending() -> String:
	return Story.ending_of(GameState.progression.story_seen)


func field_feats() -> String:
	return ",".join(GameState.progression.deeds)


func field_gate() -> String:
	return world.interaction.gate_said


func field_newcomer() -> String:
	return report.noted("newcomer")


func field_next() -> String:
	if GameState.progression.prologue != Prologue.DONE:
		return ""
	return String(MainQuest.next_step(GameState.progression, GameState.settlement).get("id", ""))


func field_rose() -> String:
	var card := _chapter_card()
	return str(roundi(card.rose)) if card != null else ""


## What a villager is saying: the conversation's page, or the greeting over a
## counter, in the run's language.
func field_said() -> String:
	for node in world.get_children():
		var counter := node as ShopScreen
		if counter != null:
			return Text.t(counter.greeting)
		var box := node as DialogueBox
		if box != null:
			return Text.t(box.text.text)
	return ""


func field_scene() -> String:
	for node in world.get_children():
		var scene := node as Cutscene
		if scene != null and not scene.finished:
			return scene.scene_id
	return ""


func field_speaker() -> String:
	for node in world.get_children():
		var box := node as DialogueBox
		if box != null:
			return String(box.npc.get("id", ""))
	return ""


func field_tour() -> String:
	for node in world.get_children():
		var tour := node as RevealScreen
		if tour != null:
			return tour.caption.text
	return ""

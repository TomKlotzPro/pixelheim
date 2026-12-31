extends Feature
## areas: screen town field
## The postcards' part of a harness run: where the cards go instead of the player's own folders, and what the open
## viewfinder or card shows (Postcards, PhotoScreen, PostcardScreen).


func before_first_map(flags: HarnessFlags) -> void:
	Postcards.album = flags.value("--postcards")
	if flags.has("--card-frame"):
		GameState.settings.postcard_frame = flags.value("--card-frame")


## Writes the open card's line, as a hand would, and gives it back.
func step_card_line(h: Harness) -> void:
	for screen: Node in h.world.get_children():
		if screen is PostcardScreen:
			screen.write()
			screen.field.text = h.flags.value("--card-line").replace("_", " ")
			await h.get_tree().process_frame
			screen._written()
			await DesktopLook.drawn(h)


## E on the card on the table, and the picture it made.
func step_card_sent(h: Harness) -> void:
	for screen: Node in h.world.get_children():
		if screen is PostcardScreen:
			await screen.send()


func field_postcard(report: HarnessReport) -> String:
	for screen: Node in report.world.get_children():
		if screen is PhotoScreen and not screen.is_queued_for_deletion():
			return "finder %s %s" % ["far" if screen.far else "near", "alone" if screen.alone else "with the hero"]
		if screen is PostcardScreen and not screen.is_queued_for_deletion():
			var said := "%s of %s, %s" % [screen.card.frame, screen.card.place, screen.card.line]
			if screen.sent != "":
				var made := Image.load_from_file(Postcards.folder().path_join(screen.sent))
				said += "; %s %dx%d, %d kept" % [screen.sent, made.get_width(), made.get_height(), Postcards.kept().size()]
			return said
	return ""

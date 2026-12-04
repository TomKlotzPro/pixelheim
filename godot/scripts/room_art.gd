class_name RoomArt
## areas: rooms +observatory*
## A keeper's room its own (PIX-315): Liane keeps the stars in her
## observatory, and nothing in Shade's packs is a telescope, a star chart or
## a globe of the sky. So these are drawn here, a pixel a character in his
## palette (LampArt.PALETTE), and stand in a room's layout as any piece does
## (interiors.json: a vignette's `art`, [x, y, name]): the telescope on its
## tripod aimed up at a window, the chart of the two skies hung on the back
## wall, the celestial globe on its stand. Each takes whole cells, its top
## left on the cell it names; what stands on the floor blocks it. And the
## ledgers read in the world (PIX-338: Hale's order book was a pair of jugs
## on his table): a book lying open, laid over a table with its keeper's
## touch beside it. And the canopy over the hero's best bed (PIX-628).

const PIECES := {
	# A brass telescope on a wooden tripod, its tube up and to the right.
	"telescope": [
		"................................",
		"................................",
		"................................",
		"................................",
		"............................o...",
		".........................oooGo..",
		"........................oeeeho..",
		"......................ooeeeeyo..",
		"......................weecccGo..",
		"...................ooowecbbbGo..",
		"..................oeeewcbmmmGo..",
		"...............oooecccwbmwwwoo..",
		"..............oewecbbbwmwooo....",
		"...........oooecwcbmmmdwo.......",
		"..........oeeecbwbmooooo........",
		".......oooecccbmdmo.............",
		"......oeewcbbbmoooo.............",
		"....ooeccwbmmmolllo.............",
		"...oeecbbwmooooiiio.............",
		".ooebbbmmdo...oiiio.............",
		".oebmmmooo....oooooo............",
		".obmooo.......obwbwo............",
		".omo.........obwddbwo...........",
		"..o.........obwoddbwo...........",
		"............obwoddobwo..........",
		"...........obwooddoobwo.........",
		"..........obwo.oddoobwo.........",
		"..........obwo.oddo.obwo........",
		".........obwo..oddo.obwo........",
		"........obwo...oddo..obwo.......",
		"........obwo...oooo..obwo.......",
		".......oooo...........oooo......",
	],
	# The sky in two halves on a parchment hung from a rod, stars and a
	# constellation inked in.
	"star_chart": [
		"................................",
		"..oooooooooooooooooooooooooooo..",
		"..ommwmmmmwmmmmwmmmmwmmmmwmmmo..",
		"...oPppppppppppppppppppppppPo...",
		"...oPqqpqqtqqppppppqqttqqpqPo...",
		"...oPppqttstyqppqpqttsyttqpPo...",
		"...oPpqtsyssstqpppqtYssstqpPo...",
		"...oPpqtssssstqppptssuysstpPo...",
		"...oPpqtsssYstqpqptsssusstpPo...",
		"...oPpqtYsssstqpppqtyssYtqpPo...",
		"...oPppqttyttqpqppqttssttqpPo...",
		"...oPqppqqtqqppppppqqttqqqqPo...",
		"...oPPPPPPPPPPPPPPPPPPPPPPPPo...",
		"..oooooooooooooooooooooooooooo..",
		"..ommwmmmmwmmmmwmmmmwmmmmwmmmo..",
		"..oooooooooooooooooooooooooooo..",
	],
	# A globe of the night sky in its brass ring, on a stand.
	"star_globe": [
		".....oooooo.....",
		"....oeeeecco....",
		"...oeooGGooco...",
		"..oeoGyGuuuoco..",
		"..oeoGGuuYgomo..",
		"..oeGGuuuggsmo..",
		"..oeGYuuygssmo..",
		"..ocouuggYsomo..",
		"..ocouggsssomo..",
		"...ocoossoomo...",
		"....ocmmmmmo....",
		".....oobmoo.....",
		"......obmo......",
		"....obbccmmo....",
		"....oooooooo....",
		"................",
	],
	# A ledger lying open on a table (PIX-338): two ruled pages written
	# down, a red ribbon hanging from its spine, and a quill standing in its
	# inkwell; the table's top left cell is its, the candle clear of it.
	"open_book": [
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"..............................o.",
		".............................oy.",
		"............................oyo.",
		"....ooooooooo.ooooooooo.....yho.",
		"...oBBBBBBBBDoDBBBBBBBBo...oyho.",
		"...oBqqBqqqBDqDBqqqBqqBo...yho..",
		"...oDDDDDDDDDqDDDDDDDDDo..oyho..",
		"...oBqqqBqqBDqDBqqBqqqBo..yho...",
		"...oDDDDDDDDDqDDDDDDDDDo..oDo...",
		"...oBqBqqqqBDqDBqqqBqBBo.okDko..",
		"...oDDDDDDDDDqDDDDDDDDDo.oihiko.",
		"...oBqqBqqBBDqDBqqBBBBBo.oiiiko.",
		"...oDDDDDDDDDqDDDDDDDDDo.oikkko.",
		"...oBBBBBBBBDqDBBBBBBBBo..ooooo.",
		"...owwwwwwwwwRwwwwwwwwwo........",
		"....oooooooooRooooooooo.........",
		".............R..................",
		"............R.R.................",
		"................................",
		"................................",
		"................................",
		"................................",
	],
	# The same ledger shut (PIX-348: Hale's book lay open while its line
	# said shut): a brown leather cover, its spine darker, a written label
	# and a brass clasp, the pages' edge below, the ribbon out of the
	# bottom; the quill in its inkwell as when it's open.
	"shut_book": [
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"..............................o.",
		".............................oy.",
		"............................oyo.",
		".....ooooooooooooooo........yho.",
		".....odmmmmmmmmmmmeo.......oyho.",
		".....odwwwwwwwwwwwwo.......yho..",
		".....odwwwwwwwwwwwwo......oyho..",
		".....odwwoooooooowwo......yho...",
		".....odwwoBBBBBBoweo......oDo...",
		".....odwwoBqqqqBoweo.....okDko..",
		".....odwwoBBBBBBoweo.....oihiko.",
		".....odwwoooooooowwo.....oiiiko.",
		".....odwwwwwwwwwwwwo.....oikkko.",
		".....oddddddddddddeo......ooooo.",
		".....oBDBDBDBDBDBDBo............",
		".....owwwwwwRwwwwwwo............",
		"......ooooooRoooooo.............",
		"............R...................",
		"...........R.R..................",
		"................................",
		"................................",
		"................................",
	],
	# Captain Hale's map of the mountain road under his dagger, beside his
	# order book (PIX-338).
	"map_dagger": [
		"................................",
		"...oooooooooooooo...............",
		"..onnnnnnnnnnnnnPo..............",
		"..onnGnnnnnnqnnnPo..............",
		"..onnnGnnnnqnqnnPo..............",
		"..onnnGGnnnnnnnnPo..............",
		"..onRnnnGnnnnRnnPo..............",
		"..onnRnnnoRnRnnnPo..............",
		"..onnnoooeoooooooo..............",
		"..onnoewweyyyyyyyo..............",
		"..oPPoewwehhhhhhhho.............",
		"...ooooooeoooooooo..............",
		".........o......................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
	],
	# The village's plans, rolled, and a seal, beside its ledger in the hall
	# (PIX-338).
	"plans": [
		"................................",
		"................................",
		"....oooooooooooo................",
		"...obBBBBBBBBBBbo...............",
		"..ombDDDDDDDDDDbmo..............",
		"..ombBBBBBBBBBBbmo..............",
		"...omoooooooooooo...............",
		"....obBBBBBBBBBBoo..............",
		"...ombDDDDDDDDDoRRo.............",
		"...ombBBBBBBBBBoRdo.............",
		"....omoooooooooooo..............",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
	],
	# Mirelle's counting table by the hall (PIX-338), a cell wide and two
	# long: her ledger open at its head, a candle between two coin stacks,
	# the strongbox below.
	"bank_desk": [
		"oooooooooooooooo",
		"ocooooocooooocco",
		"ooBBBBDoDBBBBobo",
		"ooBqqBDqDBqqBobo",
		"ooDDDDDqDDDDDobo",
		"ooBqBqDqDBqqBobo",
		"ooDDDDDqDDDDDobo",
		"ooBqqBDqDBqBBobo",
		"ooDDDDDqDDDDDobo",
		"oowwwwwRwwwwwobo",
		"ocoooooRooooocco",
		"ocbbbbbRbbbmbbbo",
		"ocbmbbRmRbbbbbbo",
		"occoobbYbbbbbbbo",
		"ocoYaoaYabboobbo",
		"ocoaeooyoboYaobo",
		"ocoPeooBoboaeobo",
		"ocoaeooyoboPeobo",
		"ocboobmembboobbo",
		"occcooooooooccco",
		"ocboihhhhhhiobbo",
		"occoimmmmmmiobbo",
		"ocboiiiiiiiiobbo",
		"ocbowwwoowwwobbo",
		"ocbowwoeYowwobbo",
		"occowwoeeowwobbo",
		"ocbokkkookkkobbo",
		"ocbboooooooobbbo",
		"owwwwwwwwwwwwwwo",
		"oddddddddddddddo",
		"oowoooooooooowoo",
		".owo........owo.",
	],
	# The canopy over the house's best bed (PIX-628: Shade draws no
	# four-poster): his red bed's corner posts carried up to a rail, a red
	# valance hemmed in gold, and curtains tied back to the posts. Laid on
	# the wall cell over the bed (PunyInterior.HOME_LOOKS), so its posts
	# meet the headboard's.
	"canopy": [
		"................",
		".oo..........oo.",
		"oebo........oebo",
		"oooooooooooooooo",
		"oeeeeceeeeceeeeo",
		"obbbbbbbbbbbbbbo",
		"oooooooooooooooo",
		"offfFfffFfffFffo",
		"offfFfffFfffFffo",
		"offfFfffFfffFffo",
		"oaPaPaPaPaPaPaPo",
		"oFffoffooffoffFo",
		"oFffooo..oooffFo",
		"oFfo........ofFo",
		"oFfo........ofFo",
		"ofoo........oofo",
		"oaoo........ooao",
		"oaoo........ooao",
		"ofoo........oofo",
		"oFfo........ofFo",
		"oFfo........ofFo",
		"oFffo......offFo",
		"oFffo......offFo",
		"ooooo......ooooo",
		"ocmo........ocmo",
		"ocmo........ocmo",
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
	],
}

static var _textures := {}


## Whether `name` is drawn here: a piece, or pieces laid one over the other
## ("open_book+plans": the ledger and the plans by it, PIX-338).
static func has(name: String) -> bool:
	return Array(name.split("+")).all(func(part: String) -> bool: return PIECES.has(part))


## How many cells `name` takes, across and down (pieces laid over one
## another take the first's).
static func cells(name: String) -> Vector2i:
	var rows: Array = PIECES[name.get_slice("+", 0)]
	return Vector2i(String(rows[0]).length() / 16, rows.size() / 16)


## A letter's answer lies shut on its table until the letter is delivered
## (PIX-348): in `pieces` (cell -> name), each open book over one of
## `shut`'s cells is shut.
static func shut_books(pieces: Dictionary, shut: Array[Rect2i]) -> void:
	for cell: Vector2i in pieces:
		var name: Variant = pieces[cell]
		if name is String and "open_book" in name and shut.any(func(rect: Rect2i) -> bool: return Rect2i(cell, cells(String(name))).intersects(rect)):
			pieces[cell] = String(name).replace("open_book", "shut_book")


## `name` drawn, once a session; "a+b" is b drawn over a.
static func texture(name: String) -> ImageTexture:
	if not _textures.has(name):
		var parts := name.split("+")
		var image := LampArt.picture(PIECES[parts[0]])
		for part: String in parts.slice(1):
			var over := LampArt.picture(PIECES[part])
			image.blend_rect(over, Rect2i(Vector2i.ZERO, over.get_size()), Vector2i.ZERO)
		_textures[name] = ImageTexture.create_from_image(image)
	return _textures[name]

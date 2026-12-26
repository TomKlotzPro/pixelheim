class_name HamletArt
## areas: town travel field +blackiron* +saltmere* +greyhold* +frostgate* +mountain_road*
## The things the world is dressed in, by name (PIX-313): our own hand's
## (WorldArt's `things`: barrels, stalls, lamps, carts, washing...), and what
## has no picture there yet, drawn here in code in Shade's palette: coal and
## ore, Saltmere's boat, nets, creels and fish rack, the Frostgate's sledges,
## Morvax's forge stack and the light under his door, the Kings' Vault's black
## iron door, the post house (PIX-325), the window boxes, the wild packs' camps
## (PIX-554) and some of the townsfolk's wishes (PIX-642). Those are rows of
## characters, one a pixel, keyed in INKS; such a piece's foot is its bottom
## row, one of ours stands on its own (`corner`).

const TILE := 16
## Shade's palette, a character a colour: o his outline; woods dark to
## light (1-6); irons and greys (k i l h j); snow (y s S); a net's tarred
## twine (t T); cork and cloth (r R e, u U, b B); the dark of a doorway
## (n N); leaves (f F v) and carrots (c C); coal (z Z); flame and gold
## (a Y q Q); slate (g G) and water (w W); sea glass (m M, PIX-324: the
## coast's shallows' greens); and, sampled off the Medieval Age's own sacks,
## baskets and cloth (PIX-524), burlap (x X d D), wicker (E H K) and a red's
## highlight (p), so a store or an awning takes four tones as his do.
const INKS := {
	"x": Color("574442"), "X": Color("766855"), "d": Color("968662"), "D": Color("ada56f"),
	"E": Color("6e5139"), "H": Color("96793f"), "K": Color("c5ab63"), "p": Color("e55e4d"),
	"o": Color("2e2036"), "1": Color("4a3132"), "2": Color("644227"), "3": Color("79542d"), "4": Color("a1753f"),
	"5": Color("c18f4f"), "6": Color("d6a555"), "k": Color("2d2d2d"), "i": Color("484849"), "l": Color("6f6f70"),
	"h": Color("9a9b9e"), "j": Color("b5b7bb"), "y": Color("ffffff"), "s": Color("d7e3ec"), "S": Color("a9bfd0"),
	"t": Color("1f3d46"), "T": Color("3a6466"), "r": Color("d5773b"), "R": Color("c0463b"), "e": Color("8f2d2d"),
	"u": Color("4f6d96"), "U": Color("7d9bc4"), "n": Color("141318"), "N": Color("26252b"), "b": Color("b3aa8f"),
	"B": Color("e8e2cc"), "f": Color("2f5a3a"), "F": Color("4c8a4e"), "v": Color("7bb35a"), "c": Color("8a4a32"),
	"C": Color("e0884a"), "z": Color("1d1b22"), "Z": Color("3b3944"), "a": Color("f8ac34"), "Y": Color("fbe08a"),
	"q": Color("fff4c0"), "Q": Color("e8b84a"), "g": Color("4d587a"), "G": Color("5e769e"), "w": Color("596b7a"),
	"W": Color("8ea6b8"), "m": Color("3e9e94"), "M": Color("8fd8c8"),
	# The sea breaking (PIX-532): his white water (overworld tiles 598-601,
	# his falls) and his sea foam (his sand shore's ring, 282-286).
	"A": Color("9dfffe"), "J": Color("9feadd"),
	# Rolf's nightcap: the purples of the hood it is worn as.
	"P": Color("8c4a86"), "O": Color("b671ab"), "V": Color("65325f"),
}
## A glint's beats over the Vault's gold once its door stands open: most
## beats dark, then a star that opens and closes.
const GLINT_BEATS := 14
const GLINT_FPS := 7.0
## Where on the open door the glints catch, in its pixels, in turn.
const GLINT_AT := [Vector2i(8, 12), Vector2i(6, 11), Vector2i(10, 13)]
## The light under Morvax's door, in three beats of his fire.
const DOOR_GLOW_FPS := 6.0
const DOOR_GLOW := [Color(1.0, 0.62, 0.25, 0.85), Color(1.0, 0.7, 0.32, 0.7), Color(1.0, 0.56, 0.2, 0.9)]
## A boat afloat rises and settles a pixel on the swell, this many times a
## second; its frames have this much room either side for the ripples at
## its waterline (this far up from its keel), and it rides this far down
## in its cells.
const AFLOAT_FPS := 1.2
const AFLOAT_PAD := 2
const WATERLINE := 4
const AFLOAT_SINK := 2
## Where the smoke leaves Morvax's forge stack, from its cell's top left.
const STACK_MOUTH := Vector2(8, 2)
## Our own things that stand on more than a cell: how many across.
const WIDE := {
	"well": 2, "fountain": 2, "trough": 2, "cart": 2, "handcart": 2, "bench_wide": 2, "table": 2, "notice_board": 2, "board_projects": 2, "board_wanted": 2,
	"hen_house": 2, "woodpile": 2, "woodpile_snow": 2, "swing": 2, "washing_1": 3, "washing_2": 3, "washing_3": 3,
	"stall_greens": 2, "stall_fish": 2, "stall_bread": 2, "stall_cloth": 2, "stall_empty": 2,
}

const PIECES := {
	## A crate of coal, and one of charcoal sacks.
	"coal": [
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
		"......oo.oo.....",
		"....ooZzoZzo....",
		"...oZzzZzzZzo...",
		"..oooooooooooo..",
		"..o5444444443o..",
		"..o4ooooooo23o..",
		"..o4444444443o..",
		"..o4ooooooo23o..",
		"..o3222222221o..",
		"..oooooooooooo..",
	],
	## Iron ore heaped by the miners' door: grey rock, rust in it.
	"ore": [
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
		".......ooo......",
		"......ohhlo.....",
		"....ooljrlloo...",
		"...ohjllloCrlo..",
		"..ohlrClhjlllo..",
		"..olllliilrClio.",
		".oilCrliiillliio",
		".oiiiiiiiiiiiio.",
		"..oooooooooooo..",
	],
	## An ore cart on a stub of rail.
	"ore_cart": [
		"................",
		"................",
		"................",
		".....oooooo.....",
		"...ooljrlCloo...",
		"..olhjlrClhjlo..",
		".ooooooooooooooo",
		".okhhhhhhhhhhhko",
		"..okllllllllko..",
		"..okiillliiiko..",
		"...okkkkkkkko...",
		"..oZzo....oZzo..",
		".o3ozo3333ozo3o.",
		".o3333333333333o",
		"..o.o..o..o..o..",
		"................",
	],
	## Lobster pots stacked on the sand: woven cages, a rope's eye on top.
	"creels": [
		"................",
		"................",
		"................",
		"................",
		".......oo.......",
		"......o5co......",
		".....oooooo.....",
		"....o5o5o5oo....",
		"....o4o4o43o....",
		"....oooooooo....",
		"..oooooooooooo..",
		"..o5o5o5o5o5co..",
		"..o4o4o4o4o43o..",
		"..o4o4o4o4o43o..",
		"..o3o3o3o3o32o..",
		"..oooooooooooo..",
	],
	## Fish drying on a rack: two posts, a pole, four fish hung by the tail.
	"fish_rack": [
		"................",
		"................",
		".oo..........oo.",
		".o5oooooooooo5o.",
		".o4o4444444443o.",
		".o4ooooooooooo4.",
		".o4o.o..o..o.o4.",
		".o4ojojojojo.o4.",
		".o4ojhjojhjo.o4.",
		".o4ohWhohWho.o4.",
		".o4ohWhohWho.o4.",
		".o4ohWhohWho.o4.",
		".o4ohhhohhho.o4.",
		".o4o.oho.oho.o4.",
		".o4o..o...o..o4.",
		".o3o.........o3.",
		".o3o.........o3.",
		".o3o.........o3.",
		".o2o.........o2.",
		".ooo.........ooo",
	],
	## Nets drying on a rack: three posts and a rail, the net sagging between
	## them, its cork floats along the top.
	"nets": [
		"................................",
		"................................",
		".oo............oo............oo.",
		".o5oooooooooooo5ooooooooooooo5o.",
		".o4o4444444444o4o44444444444o4o.",
		".o4ooroooorooo.4ooroooorooooo4o.",
		".o4TtTtTtTtTtTo4TtTtTtTtTtTtTo4o",
		".o4tTtTtTtTtTto4tTtTtTtTtTtTto4o",
		".o4TtTtTtTtTtTo4TtTtTtTtTtTtTo4o",
		".o4otTtTtTtTtoo4otTtTtTtTtTtoo4o",
		".o4ooTtTtTtTo.o4.oTtTtTtTtTo.o4o",
		".o4o.otTtTtoo.o4.ootTtTtTtoo.o4o",
		".o4o..ooTtoo..o4..oooTtTtoo..o4o",
		".o4o....oo....o4.....oooo....o4o",
		".o3o..........o3o............o3o",
		".o3o..........o3o............o3o",
		".o3o..........o3o............o3o",
		".o2o..........o2o............o2o",
		".ooo..........ooo............ooo",
	],
	## A sledge at the Frostgate (PIX-400), bow to the east: a deck of planks
	## on iron-shod runners curling up at the bow, snow on its back corner.
	"sledge": [
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"...ooooooooooooooooooooooo......",
		"..oss6666666666666666666o.......",
		"..o553553553553553553553o.......",
		"..o444444444444444444443o.......",
		"..o333333333333333333333o..oo...",
		"...oo2oooooooooooooo2oo...ohko..",
		"....oko.............oko..ohlo...",
		".ollllllllllllllllllllllllo.....",
		".oooooooooooooooooooooooooo.....",
	],
	## The same loaded with firewood, roped down.
	"sledge_wood": [
		"................................",
		"................................",
		".....ooooooorooooooooooooo......",
		"....oss44444r44444444o5665o.....",
		"....o3333333r33333333o6c36o.....",
		"...s44444444r44444444oo56oo.....",
		"...o33333333r33333333o5665o.....",
		"...o22222222r22222222o6c36o.....",
		"..osooooooooroooooooooooooo.....",
		"..o553553553553553553553o.......",
		"..o444444444444444444443o.......",
		"..o333333333333333333333o..oo...",
		"...oo2oooooooooooooo2oo...ohko..",
		"....oko.............oko..ohlo...",
		".ollllllllllllllllllllllllo.....",
		".oooooooooooooooooooooooooo.....",
	],
	## A rowing boat, bow to the east: its strakes, its thwarts, a pair of oars
	## shipped along it. 32x16, its keel on the bottom rows.
	"boat": [
		"................................",
		"................................",
		"................................",
		"................................",
		".......oooooooooooooooooo.......",
		"....ooo566666666666666665ooo....",
		"..oo5662222222222222222222665oo.",
		".o5621111o4o11111111o4o111112665",
		"o5621111o445o1111111o45o1111126o",
		"o4621111o4o11111111o4o111111264o",
		".o45622222222222222222222226543o",
		"..o3445555555555555555555544433o",
		"...oo33444444444444444444433oo..",
		".....oo2222222222222222222oo....",
		".......ooooooooooooooooooo......",
		"................................",
	],
	## A window box (PIX-382, Pixelheim's yards): a planter of planks hung
	## under a window's sill, its flowers over the glass's foot and spilling
	## over its edges; red here, the others by TINTS. On the wall, so
	## it blocks nothing.
	"window_box": [
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
		"...e.....e...e..",
		"..eRe.F.eRe.eRe.",
		"..RrRFvFRrRFRrR.",
		".FvRFfvFvRFvFRvF",
		".oooooooooooooo.",
		".o665666656665o.",
		".o444344443444o.",
		".o332333323332o.",
		"..oooooooooooo..",
	],
	## The Kings' Vault's door (PIX-312): two leaves of black iron studded and
	## banded, a ring on each, in a doorway cut in the rock, a carved step.
	## Two cells tall (PIX-521: at one it stood shorter than the hero).
	"vault_door": [
		"....oooooooo....",
		"..oollhhhhlloo..",
		".olhhoooooohhlo.",
		".olhokkkkkkohlo.",
		"olhokzZkkZzkohlo",
		"olhokhzkkzhkohlo",
		"olhokzZkkZzkohlo",
		"olhokiiiiiikohlo",
		"olhokzZkkZzkohlo",
		"olhokhzkkzhkohlo",
		"olhokzZkkZzkohlo",
		"olhokzZkkZzkohlo",
		"olhokiiiiiikohlo",
		"olhokzZkkZzkohlo",
		"olhokhzkkzhkohlo",
		"olhokzZkkZzkohlo",
		"olhokzjkkjzkohlo",
		"olhokzjkkjzkohlo",
		"olhokzZkkZzkohlo",
		"olhokiiiiiikohlo",
		"olhokzZkkZzkohlo",
		"olhokhzkkzhkohlo",
		"olhokzZkkZzkohlo",
		"olhokzZkkZzkohlo",
		"olhokiiiiiikohlo",
		"olhokzZkkZzkohlo",
		"olhokhzkkzhkohlo",
		"olhokzZkkZzkohlo",
		"olhokzZkkZzkohlo",
		"olhokzZkkZzkohlo",
		"ohjjjjjjjjjjjjho",
		"oooooooooooooooo",
	],
	## Open: the leaves swung in against the jambs, the dark beyond, the hoard's
	## gold catching what light comes in.
	"vault_door_open": [
		"....oooooooo....",
		"..oollhhhhlloo..",
		".olhhoooooohhlo.",
		".olhokinnnikohlo",
		"olhokznnnnzkohlo",
		"olhokznnnnzkohlo",
		"olhokinnnnikohlo",
		"olhokznnnnzkohlo",
		"olhokznnnnzkohlo",
		"olhokznnnnzkohlo",
		"olhokinnnnikohlo",
		"olhokznnnnzkohlo",
		"olhokznnnnzkohlo",
		"olhokznnnnzkohlo",
		"olhokinnnnikohlo",
		"olhokznnnnzkohlo",
		"olhokznnnnzkohlo",
		"olhokznnnnzkohlo",
		"olhokinnnnikohlo",
		"olhokzNnnNzkohlo",
		"olhokzNNNNzkohlo",
		"olhokzNNNNzkohlo",
		"olhokiNNNNikohlo",
		"olhokzNNNNzkohlo",
		"olhokzNNNNzkohlo",
		"olhokiNNNNikohlo",
		"olhokzN6QNzkohlo",
		"olhokz6QaQzkohlo",
		"olhokzQa6Qzkohlo",
		"olhokiQa6aikohlo",
		"ohjjjjjjjjjjjjho",
		"oooooooooooooooo",
	],
	## The carved lintel over it: the old kings' crown cut in the rock.
	"vault_lintel": [
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
		".....o.oo.o.....",
		"....oQoQQoQo....",
		"....oQQaaQQo....",
		"....oQQQQQQo....",
		"...oooooooooo...",
		"..olhhhhhhhhlo..",
		".olhjjjjjjjjhlo.",
		"olhhllllllllhhlo",
		"olhlhhhhhhhhlhlo",
	],
	## Morvax's forge stack (PIX-312): a broad chimney of soot-black stone, its
	## mouth glowing, taller than a cottage's.
	"forge_stack": [
		"................",
		"...oooooooooo...",
		"..ozzzzzzzzzzo..",
		"..oZnnnnnnnnZo..",
		"..olhhhhhhhhlo..",
		"...oZlZlZlZlo...",
		"...olZlZlZlZo...",
		"...oZliZlZilo...",
		"...olZlZiZlZo...",
		"...oZlZlZlZlo...",
		"...olZiZlZlZo...",
		"...oZlZlZiZlo...",
		"..oolZlZlZlZoo..",
		".olhlhlhlhlhlhlo",
		".oiiiiiiiiiiiiio",
		"..oooooooooooo..",
	],
	## The fire's glow in the forge stack's mouth, over it: untouched by the
	## dark, so it shows red at night.
	"forge_mouth": [
		"................",
		"................",
		"................",
		"...CaaYaaYaaC...",
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
	],
	## A net hung to dry on a fisher's wall, its corks along the top.
	"wall_net": [
		"................",
		"..oo........oo..",
		"..o4oooooooo4o..",
		"...orTrTrTrTo...",
		"...oTtTtTtTto...",
		"...otTtTtTtTo...",
		"...oTtTtTtTto...",
		"....oTtTtTtTo...",
		"....otTtTtTo....",
		".....oTtTtTo....",
		".....otTtTo.....",
		"......oTtTo.....",
		"......otTo......",
		".......oo.......",
		"................",
		"................",
	],
	## A sealed letter lying flat, its back up: the flap's fold to a red wax
	## seal (PIX-639: Shade's papers are curled hides, and Odile's letter in
	## the oak read as a tan sack). ItemIcons' "drawn@letter". 16x16.
	"sealed_letter": [
		"................",
		"................",
		"................",
		"................",
		"..oooooooooooo..",
		"..obBBBBBBBBbo..",
		"..oBbBBBBBBbBo..",
		"..oBBbBBBBbBBo..",
		"..oBBBbRRbBBBo..",
		"..oBBBBReBBBBo..",
		"..oBBBbBBbBBBo..",
		"..oBBbBBBBbBBo..",
		"..obbbbbbbbbbo..",
		"..oooooooooooo..",
		"................",
		"................",
	],
	## Rolf's nightcap in the pack, its bobble hanging (no icon of Shade's is
	## one). ItemIcons' "drawn@nightcap". 16x16.
	"nightcap": [
		"................",
		".....ooooo......",
		"...ooPPPPPoo....",
		"..oPOOPPPPPPo...",
		"..oPOPPPPPPVPo..",
		".oPOOPPPPPVooPo.",
		".oPOPPPPPPVo.oPo",
		".oPPPPPPPVVo.oPo",
		"oPPPPPPPPVVo.oVo",
		"oPPPPPPPVVVo.oVo",
		"ooooooooooooooo.",
		"oyyBBBBBBBbooyBo",
		"oyBBBBBBBBboyBBo",
		"oBBBBBBBBBboBBbo",
		".oooooooooo.obbo",
		".............oo.",
	],
	## The post house behind the box (PIX-325): a slate-roofed timber house
	## two cells wide, Pip's loft on its ridge (two holes, a dove at one,
	## another on the perch and one on the ridge: the rest are off seeing
	## the Reach), a window, the door under Wren's horseshoe, an envelope
	## sign on its bracket. 32x44, foot on the bottom row.
	"post_house": [
		"................................",
		"...............oo...............",
		"..............oGGo..............",
		".............oGGGgo.............",
		"............oGGGGggo............",
		"...........oGGGGGgggo...........",
		"..........oooooooooooo..........",
		"........oo.o54444443o...........",
		".......oyyoo4nn44yn3o...........",
		"......oyyyoo4nn44nn3o..oo.......",
		".....a22222o44444443o.oyyo......",
		"...........oooooooooo.oyyyo.....",
		"...oooooooooooooooooooooooooo...",
		"..oGGGGGGGGGGGGGGGGGGGGGGGGGGo..",
		"..oGGGGGGGGGGGGGGGGGGGGGGGGGGo..",
		".oggggggggggggggggggggggggggggo.",
		".oGGGGGGGGGGGGGGGGGGGGGGGGGGGGo.",
		".oGGGGGGGGGGGGGGGGGGGGGGGGGGGGo.",
		"oggggggggggggggggggggggggggggggo",
		"oGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGo",
		"oGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGo",
		"oggggggggggggggggggggggggggggggo",
		"oooooooooooooooooooooooooooooooo",
		".o2222222222222222222222222222o.",
		".o4bbbbbbbbbbbbbbbbbbbbbbbbbb3o.",
		".o4BBBBBBBBBBBBBBBBBBBBkkkkkk3o.",
		".o4BBoooooBBBBBBBBBBBBBBkBBkB3o.",
		".o4BBouUuoBBBBBBBhBBhBBoooooo3o.",
		".o4BBoUuuoBBBBBBBhBBhBBobBBbo3o.",
		".o4BBouUuoBBBBBBBBhhBBBoBbbBo3o.",
		".o4BBoooooBBBBBBooooooBoBRBBo3o.",
		".o4BB33333BBBBBBo3443oBoooooo3o.",
		".o4BBBBBBBBBBBBBo3443oBBBBBBB3o.",
		".o4BBBBBBBBBBBBBo3443oBBBBBBB3o.",
		".o42222222222222o3443o22222223o.",
		".o4BBBBBBBBBBBBBo344QoBBBBBBB3o.",
		".o4BBBBBBBBBBBBBo3443oBBBBBBB3o.",
		".o4BBBBBBBBBBBBBo3443oBBBBBBB3o.",
		".o4BBBBBBBBBBBBBo3443oBBBBBBB3o.",
		".o4BBBBBBBBBBBBBo3443oBBBBBBB3o.",
		".o4BBBBBBBBBBBBBo3443oBBBBBBB3o.",
		".ollllllllllllllo3443ollllllllo.",
		".oiiiiiiiiiiiiiio3443oiiiiiiiio.",
		".oooooooooooooooooooooooooooooo.",
	],
	## A wild pack's fire's ring (PIX-554): stones round a bed of ash and coals, two
	## charred logs across it, the flame (FireArt's) standing over its middle
	## (CAMP_FLAME). 16x9, foot on the bottom row.
	"camp_fire": [
		"....oooooooo....",
		"..oohhloohhloo..",
		".ohllozZZzZolho.",
		"ohlio1zrCz21oilo",
		"olio21CaaC12oilo",
		"ohlioZzrrzZoilho",
		".olhhlohhlohhlo.",
		"..oiiioiiiioio..",
		"...oooooooooo...",
	],
	## A bedroll laid out by the tent (PIX-554): a checked blue wool
	## blanket, its top turned back, on a mat, a canvas roll for a pillow.
	## 16x6, foot on the bottom row.
	"bedroll": [
		"..ooooooooooooo.",
		".oBBossUUUuUUUuo",
		"oBBbosSuuuuuuuuo",
		"obbbosSUUUuUUUuo",
		".ooooSSggggggggo",
		"..oo2222222222o.",
	],
	## A log to sit on by the fire (PIX-554): its bark in Shade's woods, its
	## end sawn, rings showing. 16x6, foot on the bottom row.
	"camp_log": [
		"..ooooooooooooo.",
		".o443444344o656o",
		"o3333433343o545o",
		"o2332333233o656o",
		".o222232222oooo.",
		"..ooooooooooo...",
	],
	## The cat's window box (PIX-642): the window box's planks with no
	## flowers in them, a gingham cushion filling it, a ball of red yarn on
	## it and its thread down the front. Not one plant (PIX-657: catmint at
	## its ends read as the house's other flower box). On the wall, so it
	## blocks nothing.
	"window_box_cat": [
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
		"..........ooo...",
		".........oRpRo..",
		"..ooooooooRRpo..",
		".oBRBRBRBoopoBo.",
		".oRBRBRBRBRpRBo.",
		".ooooooooooopoo.",
		".o665666656p65o.",
		".o44434444p444o.",
		".o665666656665o.",
		".o444344443444o.",
		".o332333323332o.",
		"..oooooooooooo..",
	],
	## Nell's bell (PIX-642): a post with an arm, a brass bell hung from
	## it and its pull. 16x32, its foot on the bottom rows.
	"tag_bell": [
		"................",
		"................",
		"...oooooooooo...",
		"..o6566666656o..",
		"..o3333333333o..",
		"..oooooooooooo..",
		"...o53o...oo....",
		"...o53o..oYQo...",
		"...o53o.oYQQao..",
		"...o53o.oQQQao..",
		"...o52ooQQaaaoo.",
		"...o53ooaaaaaao.",
		"...o53o.oooooo..",
		"...o53o....oko..",
		"...o53o....d....",
		"...o53o....d....",
		"...o52o....d....",
		"...o53o....d....",
		"...o53o....D....",
		"...o53o.........",
		"...o53o.........",
		"...o52o.........",
		"...o53o.........",
		"...o53o.........",
		"...o53o.........",
		"...o52o.........",
		"...o53o.........",
		"..o553o.........",
		".o55432o........",
		".oooooooo.......",
		"................",
		"................",
	],
	## Mira's dye tubs (PIX-642): two of the quenching tub's kind, woad
	## blue with its stirring stick, and madder red. 32x16.
	"dye_tubs": [
		"................................",
		"................................",
		"................................",
		"................................",
		".......o........................",
		"......o5o.......................",
		".......o5o......................",
		"........o5o.....................",
		"..oooooooo5oo.....oooooooooo....",
		".o45555555o54o...o4555555554o...",
		".o5uuUUuuu5o5o...o5eRRpReeR5o...",
		".o4uuuuuUuuuuo...o4eeeRRpRe4o...",
		".okiiiiiiiiiko...okiiiiiiiiko...",
		".o344444444443o..o3444444443o...",
		"..o23333333332o..o2333333332o...",
		"...oooooooooooo...oooooooooo....",
	],
	## Old Tomas's sundial (PIX-642): a stone dial on a pillar, its
	## gnomon standing on it. 16x22.
	"sundial": [
		"................",
		"................",
		"................",
		"................",
		"................",
		"......o.........",
		".....oio........",
		"...ooikiooo.....",
		"..ojhoikojjo....",
		".ojhjjoijjhjo...",
		".ojjjjjojjjjo...",
		".oljhjjjjjhllo..",
		"..olllllllllo...",
		"...oooooooooo...",
		"....ojjhhlo.....",
		"....ojhhlio.....",
		"....ojhhlio.....",
		"....ojhhlio.....",
		"...ojjhhllio....",
		"..ojjhhhllliio..",
		"..oooooooooooo..",
		"................",
	],
	## Old Hessa's bird table (PIX-642): a tray under a little roof on a
	## post, a sparrow at the crumbs. 16x32.
	"bird_table": [
		"................",
		"................",
		"................",
		"................",
		"......oooo......",
		"....oo6556oo....",
		"..oo66555544oo..",
		".o6655554444332o",
		".oooooooooooooo.",
		"..o5o......o3o..",
		"..o5o..oo..o3o..",
		"..o5o.oXXo.o3o..",
		"..o5ooxXoar.o3o.",
		".oo4oxxXDDoooo3o",
		".o6666666666655o",
		".o4444444444443o",
		"..ooooo53ooooo..",
		".......o52o.....",
		".......o53o.....",
		".......o53o.....",
		".......o52o.....",
		".......o53o.....",
		".......o53o.....",
		".......o53o.....",
		".......o52o.....",
		".......o53o.....",
		"......o553o.....",
		".....o5432o.....",
		".....oooooo.....",
		"................",
		"................",
		"................",
	],
}


static var _textures := {}
static var _bunting := {}
static var _afloat := {}
static var _glint: SpriteFrames
static var _door_glow: SpriteFrames


## A piece in other colours: [whose, inks swapped]. The window box's
## flowers in the town's other colours (PIX-382): its reds swapped,
## blossom, shade and highlight.
const TINTS := {
	"window_box_gold": ["window_box", {"R": "Y", "e": "a", "r": "q"}],
	"window_box_white": ["window_box", {"R": "B", "e": "b", "r": "y"}],
	"window_box_blue": ["window_box", {"R": "U", "e": "u", "r": "s"}],
}
## How far the bunting over the City's square (PIX-382) sags at most.
const BUNTING_SAG := 7


## Whether `name` is one of our own things.
static func ours(name: String) -> bool:
	return WorldArt.has("things", name)


## Piece `name`'s rows, for one that isn't in `things` yet: these, what the
## hubs grow (HubArt, PIX-324), or what the Post's roads put up (RouteArt).
static func rows_of(name: String) -> Array:
	if TINTS.has(name):
		var swap: Dictionary = TINTS[name][1]
		var base: Array = PIECES[TINTS[name][0]]
		return base.map(func(row: String) -> String:
			var out := ""
			for ink in row:
				out += String(swap.get(ink, ink))
			return out)
	if PIECES.has(name):
		return PIECES[name]
	return HubArt.PIECES[name] if HubArt.PIECES.has(name) else RouteArt.PIECES[name]


## Piece `name` drawn (a "." clear), as an image.
static func picture(name: String) -> Image:
	var rows := rows_of(name)
	var image := Image.create(String(rows[0]).length(), rows.size(), false, Image.FORMAT_RGBA8)
	for y in rows.size():
		var row := String(rows[y])
		for x in row.length():
			if row[x] != ".":
				image.set_pixel(x, y, INKS[row[x]])
	return image


## Piece `name` as a texture, drawn once a session.
static func texture(name: String) -> Texture2D:
	if ours(name):
		return WorldArt.texture("things", name)
	if not _textures.has(name):
		_textures[name] = ImageTexture.create_from_image(picture(name))
	return _textures[name]


## How big piece `name` is, in pixels.
static func size(name: String) -> Vector2i:
	if ours(name):
		return WorldArt.size("things", name)
	var rows := rows_of(name)
	return Vector2i(String(rows[0]).length(), rows.size())


## The piece `name` is another picture of: the same under last night's snow
## (`_snow`), or its neighbour's twin (`_2`, `_3`); its foot is hers.
static func plain(name: String) -> String:
	return name.trim_suffix("_snow").trim_suffix("_2").trim_suffix("_3")


## How many cells across piece `name` stands: a tent (TentArt), two.
static func cells_wide(name: String) -> int:
	if ours(name):
		return WIDE.get(plain(name), 1)
	return ceili(size(name).x / float(TILE)) if TentArt.about(name).is_empty() else 2


## Where the top left of piece `name`'s picture goes, from the top left of
## its (left) cell: one of ours on its foot, in the middle of the cells it
## stands on; one in rows on its bottom row.
static func corner(name: String) -> Vector2:
	if ours(name):
		return Vector2(cells_wide(name) * TILE / 2.0, TILE) - WorldArt.foot("things", name)
	return Vector2(0, TILE - size(name).y)


static var _inked := {}

## Where piece `name` is drawn in its picture: the bounds of its inked
## pixels (what casts its shadow, PIX-524), read off its rows, once.
static func inked(name: String) -> Rect2i:
	if ours(name):
		# Whole but for the clear pixel round it.
		return Rect2i(Vector2i.ZERO, size(name)).grow(-1)
	if not _inked.has(name):
		var rows := rows_of(name)
		var bounds := Rect2i()
		for y in rows.size():
			var row := String(rows[y])
			for x in row.length():
				if row[x] != ".":
					bounds = Rect2i(x, y, 1, 1) if bounds.size == Vector2i.ZERO else bounds.merge(Rect2i(x, y, 1, 1))
		_inked[name] = bounds
	return _inked[name]


## What burns in a lit piece at night (PIX-324: the lighthouse's lantern,
## the lodge's windows, the stall's lantern): its flame's and its sea
## glass's pixels alone, a step brighter, drawn over it unshaded.
const SHINE := {"a": "Y", "Y": "q", "q": "q", "m": "a", "M": "Y"}


static func shine(name: String) -> Texture2D:
	if ours(name):
		return WorldArt.texture("things", name, 0, true)
	var key := "shine:" + name
	if not _textures.has(key):
		var rows := rows_of(name)
		var image := Image.create(String(rows[0]).length(), rows.size(), false, Image.FORMAT_RGBA8)
		for y in rows.size():
			var row := String(rows[y])
			for x in row.length():
				if SHINE.has(row[x]):
					image.set_pixel(x, y, INKS[SHINE[row[x]]])
		_textures[key] = ImageTexture.create_from_image(image)
	return _textures[key]


## Where a lit piece's light stands, in its pixels: the middle of what
## burns in it.
static func shine_at(name: String) -> Vector2:
	if ours(name):
		var flame: Array = WorldArt.about("things", name)["flame"]
		return Vector2(flame[0], flame[1])
	var image := (shine(name) as ImageTexture).get_image()
	return Rect2(image.get_used_rect()).get_center()


## The bunting over the City's square (PIX-382), strung between two lamps
## `cells` + 1 cells apart (from the left lamp's middle, half a cell before
## its first cell): the painter's length of it laid end to end, each column let
## down as the rope sags, its knots on the lamps.
static func bunting(cells: int) -> Texture2D:
	if not _bunting.has(cells):
		var length := WorldArt.texture("things", "bunting").get_image()
		length.convert(Image.FORMAT_RGBA8)
		var part := length.get_size() - Vector2i(2, 2)
		var width := (cells + 1) * TILE
		var sag := mini(BUNTING_SAG, 2 + cells / 3)
		var image := Image.create(width, part.y + sag, false, Image.FORMAT_RGBA8)
		for x in width:
			var t := x / float(width - 1)
			image.blit_rect(length, Rect2i(1 + x % part.x, 1, 1, part.y), Vector2i(x, roundi(sag * 4.0 * t * (1.0 - t))))
		_bunting[cells] = ImageTexture.create_from_image(image)
	return _bunting[cells]


## Boat `name` afloat (Saltmere's at the jetty, PIX-313): two beats, riding
## a pixel higher then lower on the swell, the sea breaking along its
## waterline (PIX-532): Shade's foam on every pixel of water by the hull
## there, broken on the row under it, white at its bow and stern as it
## settles (a spray over them) and drawn back as it rises, in whole pixels,
## AFLOAT_PAD clear either side.
static func afloat(name: String) -> SpriteFrames:
	if not _afloat.has(name):
		var frames := SpriteFrames.new()
		frames.set_animation_speed("default", AFLOAT_FPS)
		var hull := picture(name)
		var size := hull.get_size()
		var foam: Color = INKS["J"]
		var white: Color = INKS["A"]
		for beat in 2:
			var image := Image.create(size.x + AFLOAT_PAD * 2, size.y + 1, false, Image.FORMAT_RGBA8)
			image.blend_rect(hull, Rect2i(Vector2i.ZERO, size), Vector2i(AFLOAT_PAD, beat))
			var placed := image.duplicate() as Image
			var water := size.y - WATERLINE + beat
			var width := image.get_width()
			for row: int in [water, water + 1]:
				for x in width:
					if _drawn_at(placed, x, row) or (row == water + 1 and (x + beat) % 2 != 0):
						continue
					if _drawn_at(placed, x - 1, row) or _drawn_at(placed, x + 1, row) or _drawn_at(placed, x, row - 1):
						image.set_pixel(x, row, foam)
			for x: int in [1, width - 2]:
				if beat == 1:
					image.set_pixel(x - 1 if x == 1 else x + 1, water, white)
					image.set_pixel(x, water, white)
					image.set_pixel(x, water - 1, white)
				else:
					image.set_pixel(x, water + 1, foam)
			frames.add_frame("default", ImageTexture.create_from_image(image))
		_afloat[name] = frames
	return _afloat[name]


## Whether `image` has a pixel drawn at (x, y); none off its edges.
static func _drawn_at(image: Image, x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x < image.get_width() and y < image.get_height() and image.get_pixel(x, y).a > 0.0


## The glint over the open Vault's gold: GLINT_BEATS beats, a small star
## opening and closing over the last few, at each of GLINT_AT in turn.
static func glint() -> SpriteFrames:
	if _glint == null:
		_glint = SpriteFrames.new()
		_glint.set_animation_speed("default", GLINT_FPS)
		var cross := [Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
		var star := [[], [Vector2i.ZERO], cross, cross + [Vector2i(-2, 0), Vector2i(2, 0), Vector2i(0, -2), Vector2i(0, 2)]]
		var steps := [1, 2, 3, 2, 1]
		for spot: Vector2i in GLINT_AT:
			for beat in GLINT_BEATS:
				var image := Image.create(TILE, TILE, false, Image.FORMAT_RGBA8)
				var lit := beat - (GLINT_BEATS - steps.size())
				for point: Vector2i in star[steps[lit] if lit >= 0 else 0]:
					var at: Vector2i = spot + point
					if Rect2i(0, 0, TILE, TILE).has_point(at):
						image.set_pixel(at.x, at.y, INKS["q"] if point == Vector2i.ZERO else INKS["Y"])
				_glint.add_frame("default", ImageTexture.create_from_image(image))
	return _glint


## The light under Morvax's door (PIX-312): the gap under it and its
## keyhole lit by the fire inside (Shade's door's), and a warm wash on the
## threshold below, flickering through DOOR_GLOW's beats. 16x24: the door's
## cell and the top half of the cell before it.
static func door_glow() -> SpriteFrames:
	if _door_glow == null:
		_door_glow = SpriteFrames.new()
		_door_glow.set_animation_speed("default", DOOR_GLOW_FPS)
		for beat: Color in DOOR_GLOW:
			var image := Image.create(TILE, TILE + TILE / 2, false, Image.FORMAT_RGBA8)
			for at: Vector2i in [Vector2i(11, 8), Vector2i(10, 9), Vector2i(11, 9), Vector2i(12, 9)]:
				image.set_pixel(at.x, at.y, beat)
			# The gap under the door, and the light along its jambs.
			for x in range(1, 15):
				image.set_pixel(x, 13, beat)
			for y in range(6, 13):
				var seam := Color(beat, beat.a * 0.55)
				image.set_pixel(0, y, seam)
				image.set_pixel(15, y, seam)
			for y in range(14, TILE + TILE / 2):
				var fade := 1.0 - (y - 13) / float(TILE / 2 + 3)
				for x in range(1, 15):
					var middle := clampf((1.0 - absf(x - 7.5) / 8.0) * 1.6, 0.0, 1.0)
					var tint := beat
					tint.a = beat.a * 0.7 * fade * fade * middle
					if tint.a > 0.02:
						image.set_pixel(x, y, tint)
			_door_glow.add_frame("default", ImageTexture.create_from_image(image))
	return _door_glow

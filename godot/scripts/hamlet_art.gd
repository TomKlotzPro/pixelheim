class_name HamletArt
## areas: town travel field +blackiron* +saltmere* +greyhold* +frostgate* +mountain_road*
## What the settlements beyond Pixelheim are dressed in that Shade's sheets
## don't draw (PIX-313), and the story's last set pieces (PIX-312): kegs and
## crates at the Puny folk's scale (Shade's barrel stood as tall as the
## villager beside it), woodpiles, coal and ore, a quenching tub, Saltmere's
## boats, drying nets, creels and fish rack, a washing line, a vegetable
## bed, a miner's lantern by a door, Morvax's forge stack and the light
## under his door, and the Kings' Vault's black iron door in its carved
## surround, shut and open; and Pixelheim's post box (PIX-320), empty or
## with the day's post in it, and the post house behind it (PIX-325). Pixelheim's
## yards take its window boxes and the City's bunting (PIX-382, Yards), and
## its market Mabel's stalls cleared for the pack's wares, a handcart and a
## crate of fish (PIX-382 step 4); the Frostgate's sledges, bare and loaded
## with firewood, and a street's lamp post (PIX-400); the stores a door keeps
## (a crate shut or ajar, a pair of kegs, a sack and a basket) and a stump
## with its axe, the woodpile's second shape (PIX-524); and the wild packs'
## camps, a tent in its region's cloth, a fire's ring, a bedroll and a log
## (PIX-554); and the townsfolk's wishes Shade has no piece for (PIX-642):
## the dog's kennel, Pip's swing, Nell's bell, Mira's dye tubs, Old Tomas's
## sundial, Old Hessa's bird table, the mayor's flagpole and the cat's
## window box. Drawn here in code in Shade's palette (his
## outline, his woods, irons and greys), at 1x on his 16 px grid, so they
## sit beside his art as his: our own, drawn in code on purpose. Pictures
## are rows of characters, one a pixel, keyed in INKS; a piece's foot is its
## bottom row.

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
## A washing line's cloths, pegged along it in turn: [width, height, cloth
## ink, its shade].
const CLOTHS := [[5, 6, "B", "b"], [3, 4, "u", "g"], [7, 7, "B", "b"], [4, 5, "R", "e"], [2, 4, "U", "u"]]
## How far a washing line sags in its middle, in pixels, and how high its
## ends are tied above the bottom of its cells.
const LINE_SAG := 3
const LINE_HIGH := 13
## A boat afloat rises and settles a pixel on the swell, this many times a
## second; its frames have this much room either side for the ripples at
## its waterline (this far up from its keel), and it rides this far down
## in its cells.
const AFLOAT_FPS := 1.2
const AFLOAT_PAD := 2
const WATERLINE := 4
const AFLOAT_SINK := 2
## Where the smoke leaves Morvax's forge stack and where a miner's
## lantern's glass hangs, from its cell's top left.
const STACK_MOUTH := Vector2(8, 2)
const LANTERN_GLASS := Vector2(8, 9)

const PIECES := {
	## A keg at the Puny folk's scale (PIX-313: Shade's barrel stood as tall as a
	## villager): staves, two iron hoops, its lid. 16x16, foot on the bottom row.
	"keg": [
		"................",
		"................",
		"................",
		"................",
		"................",
		".....oooooo.....",
		"....o344443o....",
		"....o455554o....",
		"....okiiiiko....",
		"....o344443o....",
		"....o345543o....",
		"....o344443o....",
		"....okiiiiko....",
		"....o234432o....",
		".....o2332o.....",
		"......oooo......",
	],
	## A crate at their scale, its lid on (PIX-524: the first, all front and
	## a pixel of lid, read as a brown plaque on the wall): the lid's top lit,
	## two planks across its front, the corner posts, the west catching the
	## light and the east in shade.
	"box": [
		"................",
		"................",
		"................",
		"................",
		"................",
		"..oooooooooooo..",
		".o656666666665o.",
		".o545555555554o.",
		".oooooooooooooo.",
		".o4o55555555o2o.",
		".o4o43333332o2o.",
		".o4oooooooooo2o.",
		".o4o55555554o2o.",
		".o3o43333221o1o.",
		".o3o22222221o1o.",
		".oooooooooooooo.",
	],
	## The same crate opened (PIX-524), its lid slid back askew on it, apples
	## and a cabbage in straw inside.
	"crate_ajar": [
		"................",
		"................",
		"................",
		"................",
		"......oooooooo..",
		"....oo66666665o.",
		"..oo66555555oo..",
		".o65544444oo....",
		".ooopRoopRoFvoo.",
		".oQYRepYReoFfQo.",
		".oooooooooooooo.",
		".o4o55555555o2o.",
		".o4o43333332o2o.",
		".o4o55555554o2o.",
		".o3o22222221o1o.",
		".oooooooooooooo.",
	],
	## A pair of kegs (PIX-524), the one behind a step up the yard and half
	## hidden: lids lit, staves lit to the west, bright iron hoops.
	"barrels": [
		"................",
		"................",
		"................",
		"................",
		"................",
		"..ooooo.........",
		".o45654oooooo...",
		".o2444o456654o..",
		".ohjhlo244442o..",
		".o5543ohjhhlio..",
		".o4543o556432o..",
		".ohjhlo456432o..",
		".o3432o456432o..",
		"..ooooohjhhlio..",
		"......o345321o..",
		".......oooooo...",
	],
	## A sack of grain tied at the neck (PIX-524) against a wicker basket of
	## apples: burlap and wicker in the pack's own tones.
	"sack_basket": [
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
		"..oooo..........",
		".oDDdXo..oo.oo..",
		".oXccxo.opRopReo",
		"oXDDDdXoRepRRpeo",
		"oDDDddXoKKKKKKHo",
		"oDDdddXoEKHKHKEo",
		"oXDdddxoKHKHKHEo",
		"oXddXXxoEHEHEEEo",
		"oxXXXxxoo1EEE1o.",
		".oooooo..ooooo..",
	],
	## Logs stacked against a wall: their cut ends, rings in them.
	"woodpile": [
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
		"......oooo......",
		".....o5665o.....",
		"...ooo6c36ooo...",
		"..o5665o56o5665o",
		"..o6c36oooo6c36o",
		"oooo56ooo5o5665o",
		"o5665o5665o6c36o",
		"o6c36o6c36oo56oo",
		"oo56ooo56oo2222o",
		".oooooooooooooo.",
	],
	## The woodpile's second shape (PIX-524: one heap by every door): the
	## stump the logs are split on, the axe left in it, a split log or two
	## by it. The stump's top lit, its rings in it, its bark in shade.
	"woodpile_split": [
		"................",
		"................",
		"................",
		"...........oo...",
		"..........o54o..",
		".........o54o...",
		"......oooo4o....",
		".....ohjjio.....",
		"....oooooooooo..",
		"...o665c56665o..",
		"...o56c6c6654o..",
		".o.oo4333332oo..",
		"o6oo543432321o..",
		"o5c5o3332322o2o.",
		"o4553o3232221oo.",
		".ooooooooooooo..",
	],
	## The same under the Frostgate's snow.
	"woodpile_snow": [
		"................",
		"................",
		"................",
		"................",
		"................",
		"......ssss......",
		".....oyyyyo.....",
		"....oyyyyyyo....",
		"...oyy6c36yyoo..",
		"..oyyyyo56oyyyyo",
		"..o6c36oooo6c36o",
		"oyyyy6ooosyyyyyo",
		"o5665o5665o6c36o",
		"o6c36o6c36oo56oo",
		"oo56ooo56oo2222o",
		".oooooooooooooo.",
	],
	## A tub of water for quenching hot iron.
	"tub": [
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
		"...oooooooooo...",
		"..o4555555554o..",
		"..o5wwWWwwww5o..",
		"..o4wwwwWWww4o..",
		"..okiiiiiiiiko..",
		"..o3444444443o..",
		"..o2333333332o..",
		"...o22222222o...",
		"....oooooooo....",
	],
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
	"cart": [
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
	## A lamp post on a hamlet's street (PIX-400): LampArt's street lamp in
	## these inks, its candle wax-pale by day (q: its halo stands on it,
	## `shine_at`); at night LampArt's lit glass burns over it, as the town's.
	"lamp_post": [
		"................",
		"................",
		".......oo.......",
		"......oiko......",
		".....oliiko.....",
		"....oiiiiiko....",
		"....okkkkkko....",
		"....okGgggko....",
		"....okGgggko....",
		"....okggogko....",
		"....okggqgko....",
		"....okggqgko....",
		"....okgiigko....",
		"....oiiiiiio....",
		".....okkkko.....",
		"......o53o......",
		"......o53o......",
		"......o53o......",
		"......o52o......",
		"......o53o......",
		"......o53o......",
		"......o53o......",
		"......o53o......",
		"......o52o......",
		"......o53o......",
		"......o53o......",
		".....oiiiio.....",
		".....o5332o.....",
		"....ohlllllo....",
		"....oiiiiiio....",
		"....oooooooo....",
		"................",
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
	## A lantern on an iron bracket by a door, its glass cold by day.
	"lantern": [
		"................",
		"................",
		"..oooooo........",
		"..okiiikoo......",
		"..oooookiko.....",
		"........oko.....",
		".......o4o......",
		"......o464o.....",
		".....okkkkko....",
		".....okhgGko....",
		".....okgggko....",
		".....okggako....",
		".....okkkkko....",
		"......o464o.....",
		".......ooo......",
		"................",
	],
	## Its glass lit at night (the only part the dark doesn't touch).
	"lantern_lit": [
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
		".......Yqa......",
		".......aYa......",
		".......aaa......",
		"................",
		"................",
		"................",
		"................",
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
	## A vegetable bed in a fenced yard: dark tilled earth, rows of cabbages
	## and carrot tops.
	"garden": [
		"................",
		"................",
		"..2.2..2...2.2..",
		".2121212121212..",
		".21fF1fF1fF1f12.",
		"..1FvF1FvF1Fv1..",
		".2111111111111..",
		"..21v1v1v1v1v12.",
		".212C1C1C1C1C1..",
		"..21111111111112",
		".21fF1fF1fF1f12.",
		"..1FvF1FvF1Fv1..",
		".2111111111111..",
		"..2121212121212.",
		"...2..2.2..2....",
		"................",
	],
	## A handcart come up to Pixelheim's market (PIX-382 step 4): its bed of
	## planks on one wheel, its shafts resting on the ground; empty, the
	## pack's wares laid on it (Yards' `on`). 32x16, foot on the bottom row.
	"handcart": [
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"..oooooooooooooooooooo..........",
		"..o3333333333333333332o.........",
		"..o2222222222222222222o.........",
		"..oooooooooooooooooooooo........",
		"..o6666o66666666o666665oooooooo.",
		"..o4444o4oooo444o444443o5555556o",
		"..o3333oo2552oo3o33333oooooooooo",
		"..ooooo2o2oo2o2ooooooo.......o..",
		"......o5o2552o5o.............o..",
		"......oo2o22o2oo.............o..",
		".......ooo22ooo.................",
	],
	## A crate of the coast's catch (PIX-382 step 4), the one ware the pack
	## doesn't draw: two silver fish laid head to tail, heaped over a wooden
	## crate's rim, bright enough to read as fish at the play zoom (the review
	## found the first crate a grey box): a fin, a forked tail, a dark eye.
	"fish_crate": [
		"......oooo......",
		"oo..ooUUUUooo...",
		"oUooUUUUUUUUUo..",
		".oUSSSSSSSSSkyo.",
		"oUoossssssssso..",
		"oo..ooooooooo...",
		"...oooUUUUoo..oo",
		"..oUUUUUUUUUooUo",
		".oykSSSSSSSSSUo.",
		"..osssssssssooUo",
		".o666666666665o.",
		".o544444444443o.",
		".o533333333332o.",
		".oooooooooooooo.",
		".o3o........o3o.",
		".ooo........ooo.",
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
	## Saltmere's fish stall by the jetty road: a striped awning on two poles
	## over a plank counter on trestles, the morning's catch laid out on it and
	## a basket of it beside.
	"fish_stall": [
		"................................",
		"................................",
		"...oooooooooooooooooooooooooo...",
		"..oBBuuBBuuBBuuBBuuBBuuBBuuBBo..",
		".oBBuuBBuuBBuuBBuuBBuuBBuuBBuuo.",
		".obbgubbgubbgubbgubbgubbgubbgbo.",
		"..ooBoooBoooBoooBoooBoooBoooBo..",
		"...o4o...................o4o....",
		"...o4o...................o4o....",
		"...o4o...................o4o....",
		"...o4o...................o4o....",
		"..oo4oooooooooooooooooooooo4oo..",
		"..o5ohjhoo5ojhjhoo5ohjho5o5o55o.",
		"..o4ohWhho4ohWhhhoo4hWho4o4o44o.",
		"..oooooooooooooooooooooooooooooo",
		"..o3333333333333333333333333333o",
		"..oooooooooooooooooooooooooooooo",
		"...o2o.....................o2o..",
		"...o2o.....................o2o..",
		"...ooo.....................ooo..",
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
	## Pixelheim's post box on the square (PIX-320): a slate-roofed box on a
	## post, its slot under the eave and an envelope's back on its front.
	## 16x26, foot on the bottom row.
	"post_box": [
		"................",
		"................",
		"................",
		"................",
		"................",
		"......oooo......",
		"....ooGGGGoo....",
		"..ooGGGGGGGgoo..",
		".oGGGGGGGGggggo.",
		".oooooooooooooo.",
		"..o5444444443o..",
		"..o4kkkkkkkk3o..",
		"..o4knnnnnnk3o..",
		"..o4kkkkkkkk3o..",
		"..o44bBBBBb43o..",
		"..o44BbBBbB43o..",
		"..o44BBbbBB43o..",
		"..o44BbBBbB43o..",
		"..o44bBBBBb43o..",
		"..o3333333332o..",
		"..oooooooooooo..",
		"......o42o......",
		"......o32o......",
		".....oo32oo.....",
		"....o233332o....",
		"....oooooooo....",
	],
	## The same with the day's post in it: a letter sealed in red poking out
	## of the slot, and the red pennant up on the roof.
	"post_box_full": [
		"........o.......",
		"........kooo....",
		"........kRRRo...",
		"........kRReo...",
		"........kooo....",
		"......ookoo.....",
		"....ooGGkGoo....",
		"..ooGGGGGGGgoo..",
		".oGGGGGGGGggggo.",
		".oooooooooooooo.",
		"..o5444444443o..",
		"..o4kkBBkkkk3o..",
		"..o4knBBBRnk3o..",
		"..o4kkkkkkkk3o..",
		"..o44bBBBBb43o..",
		"..o44BbBBbB43o..",
		"..o44BBbbBB43o..",
		"..o44BbBBbB43o..",
		"..o44bBBBBb43o..",
		"..o3333333332o..",
		"..oooooooooooo..",
		"......o42o......",
		"......o32o......",
		".....oo32oo.....",
		"....o233332o....",
		"....oooooooo....",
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
	## A wild pack's tent (PIX-554: Shade's one-tile tent stood shorter than
	## the goblin beside it): the sutler's (HubArt) at the folk's scale, its
	## doorway open and dark, a rag on its pole. In canvas here, in its
	## region's cloth by TINTS. 32x26, foot on the bottom row.
	"camp_tent": [
		"...............o3RRRo...........",
		"...............o3RRo............",
		"...............o3oo.............",
		".............ooo3oo.............",
		"............oRBB3bRo............",
		"...........oRBBBbbbRo...........",
		"...........oRBBBbbbRo...........",
		"..........oRBBBBbbbbRo..........",
		"..........oRBBBBbbbbRo..........",
		".........oRBBBBBbbbbbRo.........",
		"........oRBBBBBBbbbbbbRo........",
		"........oRBBBBBBbbbbbbRo........",
		".......oRBBBBBBNNbbbbbbRo.......",
		".......oRBBBBBBNNbbbbbbRo.......",
		"......oRBBBBBBNNNNbbbbbbRo......",
		".....oRBBBBBBBNNNNbbbbbbbRo.....",
		".....oRBBBBRBBNNNNbbRbbbbRo.....",
		"....oRBBBBBBBNNnnNNbbbbbbbRo....",
		"....oRBBBBBBBNNnnNNbbbbbbbRo....",
		"...oRBBBBBBBBNnnnnNbbbbbbbbRo...",
		"..oRBBBBBBBBNNnnnnNNbbbbbbbbRo..",
		"..oRBBBBBBBBNnnnnnnNbbbbbbbbRo..",
		".oRBBBBBBBBBNnnnnnnNbbbbbbbbbRo.",
		"ooRBBBBBBBBNNnnnnnnNNbbbbbbbbRoo",
		"2RBBBBBBBBBNNnnnnnnNNbbbbbbbbbR2",
		"oooooooooooooooooooooooooooooooo",
	],
	## Its fire's ring (PIX-554): stones round a bed of ash and coals, two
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
	## Ana's kennel for the town's dog (PIX-642): plank walls under a red
	## pitched roof, its door an arch in the dark. 16x16, foot on the bottom row.
	"kennel": [
		"................",
		"................",
		"................",
		".......oo.......",
		"......oRpo......",
		".....oRpRRo.....",
		"....oRpRRRRo....",
		"...oRpRRRRRRo...",
		"..oRpRRRRRRReo..",
		".oeeeeeeeeeeeeo.",
		".oooooooooooooo.",
		"..o5545oo443o...",
		"..o554onno43o...",
		"..o54onNNno3o...",
		"..o54onNNno2o...",
		"..oooooooooooo..",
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
	## Pip's swing (PIX-642): no tree by the green would hold one, so two
	## log posts and a beam, the plank hung on two ropes. 32x28, its posts'
	## feet on the bottom row.
	"swing": [
		"................................",
		".oooooooooooooooooooooooooooooo.",
		".o6656666665666666656666665666o.",
		".o3343333334333333343333334332o.",
		".oooooooooooooooooooooooooooooo.",
		"..o54o.....o........o.....o53o..",
		"..o54o.....d........d.....o53o..",
		"..o54o.....d........d.....o53o..",
		"..o54o.....d........d.....o52o..",
		"..o54o.....d........d.....o53o..",
		"..o54o.....d........d.....o53o..",
		"..o54o.....d........d.....o53o..",
		"..o54o.....d........d.....o53o..",
		"..o54o.....d........d.....o52o..",
		"..o54o.....d........d.....o53o..",
		"..o54o.....d........d.....o53o..",
		"..o54o.....d........d.....o53o..",
		"..o54o.....d........d.....o53o..",
		"..o54o.....d........d.....o53o..",
		"..o44o....oDoooooooDoo....o53o..",
		"..o54o....o6666666666o....o52o..",
		"..o54o....o4444444443o....o53o..",
		"..o54o.....oooooooooo.....o53o..",
		"..o54o....................o53o..",
		"..o44o....................o52o..",
		".o554o....................o532o.",
		".o5443o..................o4332o.",
		".oooooo..................oooooo.",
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
	## The mayor's flagpole by the hall (PIX-642): an iron pole on a stone
	## foot, a gold finial, and flag number twelve: the goose, white on
	## blue. 16x42.
	"flagpole": [
		"..........oo....",
		".........oQYo...",
		".........oaQo...",
		"..........oo....",
		"..oooooooooo....",
		".ouuuuUUUUUjo...",
		"..ouuuyrUUUjo...",
		"...ouuyUUUUjo...",
		"..ouyyyyyUUUjo..",
		".ouuuyyyyUUUjo..",
		".ouuuuuuuuUUjo..",
		"..oooooooooolo..",
		"..........ohlo..",
		"..........ohlo..",
		"..........ohlo..",
		"..........ohio..",
		"..........ohlo..",
		"..........ohlo..",
		"..........ohlo..",
		"..........ohio..",
		"..........ohlo..",
		"..........ohlo..",
		"..........ohlo..",
		"..........ohio..",
		"..........ohlo..",
		"..........ohlo..",
		"..........ohlo..",
		"..........ohio..",
		"..........ohlo..",
		"..........ohlo..",
		"..........ohlo..",
		"..........ohio..",
		"..........ohlo..",
		"..........ohlo..",
		"..........ohlo..",
		"..........ohio..",
		"..........ohlo..",
		"..........ohlo..",
		"..........ohlo..",
		"..........ohio..",
		"..........ohlo..",
		".........ojhllo.",
		"........ojjhllio",
		"........oooooooo",
	],
}


static var _textures := {}
static var _lines := {}
static var _bunting := {}
static var _afloat := {}
static var _glint: SpriteFrames
static var _door_glow: SpriteFrames


## A piece in other colours: [whose, inks swapped]. The window box's
## flowers in the town's other colours (PIX-382): its reds swapped,
## blossom, shade and highlight; a camp's tent in its region's cloth
## (PIX-554, CampsLayer.TENTS), cloth, shade and seam: green, straw, red,
## and teal for a festival's (town.json's festival stalls, with the red).
const TINTS := {
	"window_box_gold": ["window_box", {"R": "Y", "e": "a", "r": "q"}],
	"window_box_white": ["window_box", {"R": "B", "e": "b", "r": "y"}],
	"window_box_blue": ["window_box", {"R": "U", "e": "u", "r": "s"}],
	"camp_tent_green": ["camp_tent", {"B": "v", "b": "F", "R": "f"}],
	"camp_tent_straw": ["camp_tent", {"B": "6", "b": "5", "R": "3"}],
	"camp_tent_red": ["camp_tent", {"B": "R", "b": "e", "R": "p"}],
	"camp_tent_teal": ["camp_tent", {"B": "m", "b": "T", "R": "M"}],
}
## The bunting strung across the City's square (PIX-382): its pennants'
## [ink, shade] in turn, a lantern in place of every LANTERN_EVERY-th, and
## how far its rope sags at most.
const PENNANTS := [["R", "e"], ["Y", "a"], ["U", "u"], ["B", "b"]]
const LANTERN_EVERY := 5
const BUNTING_SAG := 7


## Pixelheim's market stalls (PIX-382 step 4): Mabel's (HubArt) with their
## counters cleared of her small heaps, so the pack's wares lie on them
## (Yards' `on`), and others with their awnings in green, gold and teal:
## [whose, inks swapped].
const STALLS := {
	"stall_red": ["market_stall", {}],
	"stall_blue": ["market_stall_blue", {}],
	"stall_green": ["market_stall", {"p": "v", "R": "F", "e": "f"}],
	"stall_gold": ["market_stall", {"p": "Y", "R": "a", "e": "4"}],
	"stall_teal": ["market_stall", {"p": "M", "R": "m", "e": "T"}],
}
## Where on Mabel's stall her heaps lie: between the poles, over the counter.
const STALL_HEAPS := Rect2i(6, 14, 20, 4)
## Her awning's rows, down to its valance's points: drawn again over the
## wares on the counter, so they sit under it (a basket is taller than the
## room between them).
const AWNING := 9


## Piece `name`'s rows: ours, what the hubs grow (HubArt, PIX-324), or
## what the Post's roads put up (RouteArt: the town's benches, PIX-382).
static func rows_of(name: String) -> Array:
	if STALLS.has(name):
		var swap: Dictionary = STALLS[name][1]
		var rows := rows_of(STALLS[name][0])
		var out := []
		for y in rows.size():
			var row := ""
			for x in String(rows[y]).length():
				var ink := String(rows[y])[x]
				row += "." if STALL_HEAPS.has_point(Vector2i(x, y)) else String(swap.get(ink, ink))
			out.append(row)
		return out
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
	if not _textures.has(name):
		_textures[name] = ImageTexture.create_from_image(picture(name))
	return _textures[name]


## How big piece `name` is, in pixels.
static func size(name: String) -> Vector2i:
	var rows := rows_of(name)
	return Vector2i(String(rows[0]).length(), rows.size())


## How many cells across piece `name` stands.
static func cells_wide(name: String) -> int:
	return ceili(size(name).x / float(TILE))


static var _inked := {}

## Where piece `name` is drawn in its picture: the bounds of its inked
## pixels (what casts its shadow, PIX-524), read off its rows, once.
static func inked(name: String) -> Rect2i:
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
	var image := (shine(name) as ImageTexture).get_image()
	return Rect2(image.get_used_rect()).get_center()


## A washing line strung `cells` cells across (between two walls, PIX-313):
## its rope sagging in the middle and the week's wash pegged along it.
static func washing(cells: int) -> Texture2D:
	if not _lines.has(cells):
		var width := cells * TILE
		var image := Image.create(width, TILE, false, Image.FORMAT_RGBA8)
		var high := TILE - LINE_HIGH
		var line: Array[int] = []
		for x in width:
			var t := x / float(maxi(1, width - 1))
			line.append(high + roundi(LINE_SAG * 4.0 * t * (1.0 - t)))
			image.set_pixel(x, line[x], INKS["3"])
		var x := 3
		var turn := cells
		while x < width - 3:
			var cloth: Array = CLOTHS[turn % CLOTHS.size()]
			var w: int = cloth[0]
			var h: int = cloth[1]
			if x + w >= width - 2:
				break
			var top: int = line[x + w / 2] + 1
			for dy in h:
				for dx in w:
					var ink: String = cloth[2]
					if dx == 0 or dx == w - 1 or dy == h - 1:
						ink = "o"
					elif dx == w - 2 or dy == h - 2:
						ink = cloth[3]
					image.set_pixel(x + dx, top + dy, INKS[ink])
			# A peg at each top corner.
			image.set_pixel(x, top - 1, INKS["4"])
			image.set_pixel(x + w - 1, top - 1, INKS["4"])
			x += w + 2 + turn % 2
			turn += 1
		_lines[cells] = ImageTexture.create_from_image(image)
	return _lines[cells]


## The bunting over the City's square (PIX-382): a rope tied under the
## lanterns of two lamps `cells` + 1 cells apart (it starts at the left
## lamp's middle, half a cell before its first cell), sagging between, a
## pennant in the town's colours every few pixels and a small lantern in
## place of every LANTERN_EVERY-th. By day ("day"), what burns in its
## lanterns at night ("lit", drawn over it unshaded) and each lantern's
## middle ("lights"). Two cells tall, its foot the bottom of its row.
static func bunting(cells: int) -> Dictionary:
	if not _bunting.has(cells):
		var width := (cells + 1) * TILE
		var day := Image.create(width, TILE * 2, false, Image.FORMAT_RGBA8)
		var lit := Image.create(width, TILE * 2, false, Image.FORMAT_RGBA8)
		var lights: Array[Vector2] = []
		var sag := mini(BUNTING_SAG, 2 + cells / 3)
		var rope: Array[int] = []
		for x in width:
			var t := x / float(width - 1)
			# Tied a pixel above its row, where a lamp's post meets its lantern.
			rope.append(TILE - 1 + roundi(sag * 4.0 * t * (1.0 - t)))
			day.set_pixel(x, rope[x], INKS["3"])
		var x := 4
		var turn := 0
		while x + 5 < width - 3:
			var top: int = rope[x + 2] + 1
			if turn % LANTERN_EVERY == LANTERN_EVERY - 1:
				# A lantern on its hook: cap, glass, foot.
				day.set_pixel(x + 2, top, INKS["o"])
				for dy: int in [1, 2]:
					day.set_pixel(x + 1, top + dy, INKS["o"])
					day.set_pixel(x + 2, top + dy, INKS["Q"])
					day.set_pixel(x + 3, top + dy, INKS["o"])
					lit.set_pixel(x + 2, top + dy, INKS["q"])
				day.set_pixel(x + 2, top + 3, INKS["o"])
				lights.append(Vector2(x + 2.5, top + 2.0))
			else:
				var pennant: Array = PENNANTS[turn % PENNANTS.size()]
				for dy in 3:
					for dx in range(dy, 5 - dy):
						day.set_pixel(x + dx, top + dy, INKS[pennant[1] if dy == 2 or dx == 4 - dy else pennant[0]])
			x += 6
			turn += 1
		_bunting[cells] = {"day": ImageTexture.create_from_image(day), "lit": ImageTexture.create_from_image(lit), "lights": lights}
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

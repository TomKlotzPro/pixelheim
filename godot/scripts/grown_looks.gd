class_name GrownLooks
## areas: combat field dungeon
## How each grown foe is drawn (GrownArt): its own stuff in place of its
## kind's colours, and what the story puts on it. All of it is our own
## drawing; its kind's sheet gives only the pose.
##
## A look: `ramps`, eight tones each, dark to light, by a letter; `map`, which
## ink each of its sheet's colours becomes ("#" the outline); `stuff`, what
## breaks up a ramp's flats (GrownArt.PATTERNS); `shines`, the ramps that show
## in the dark; `sweep`, the ink its sheet's white blow is read as, the ink it
## is drawn in and the fewest pixels of one (fewer: a blade, an eye); `heads`,
## where the head is in the resting frame when it isn't its top; `grow`, the
## marks made on every frame (GrownPen), each after the ways it is for ("" all
## of them); `over` and `behind`, its drawings each way (across, down, rows: in
## its own pixels from the corner of its kind's cell as it rests; the left is
## the right's turned), in the letters of `key` ("#" the outline, "," air);
## `within`, `over` kept to its body, where nothing of it stands out past it;
## `blade`, the sword it holds up kept in front of `over`.

const STEEL := "15161c 262a33 3a404c 525a68 6f7988 929cab b9c3cf e4ecf2"
const HOT := "3a0b08 6e180c a82a0e dc4a16 ff7e26 ffb040 ffdc7a fff6cf"
const IVORY := "2b211f 4c3d35 71604f 96836a b9a583 d8c6a0 efe2c0 fffaea"
const GOLD := "2e1a0c 553110 83521a b27a26 d9a43a f2cc5c ffea96 fffbd6"
const COLD := "0a1a2a 123a52 1c6480 2e9cc0 5ad0ee 9af0ff d4fcff ffffff"
## Where a dragon's head is in its kind's cell, each way it faces.
const DRAGON_HEADS := {"down": [10, 16, 12, 10], "right": [18, 7, 13, 12], "left": [1, 7, 13, 12], "up": [8, 2, 16, 10]}
## Fafnyr's colours, in the fight and in the scenes.
const FAFNYR := {"c": "1e0610 3c0a16 66121c 941f22 c23a2c e2623a f69a5c ffd69c", "m": IVORY, "h": HOT}
const FAFNYR_MAP := "211317=# 37282c=c1 6d695c=m2 c8bbc8=m4 eee9da=m6 c5454c=c2 c45050=c3 c84c54=c3 d76860=c3 e98262=c4 eb8668=c4 f8ac85=c5 f7be9e=c6 f8001f=c3"
## One of Ironheart's two smokestacks, its fire showing at the top.
const STACK := ["#fhHhf#", "IhHYHhj", "iIIiijj", ".#iij#.", ".#Iij#.", ".#Cdd#.", ".#Iij#.", ".#iij#.", ".#ijj#.", ".#ijj#.", ".#ijj#."]

const LOOKS := {
	"greymaw": {
		"ramps": {
			"f": "15161c 272a33 3d424d 59606c 7b838f a1a9b3 c9cfd5 f2f5f6",
			"e": "2a1216 4a2022 6f3430 955046 b77263 d29a88 e8c2b0 f8e4d6",
			"y": "3a2206 6b420a a06c10 d29a1a f2c52e ffe25c fff3a2 ffffe0",
			"w": STEEL,
		},
		"map": "151515=f1 252525=f2 454545=f3 626262=f4 8c8c8c=f5 e8e8e8=w7 808080=w5 864929=e2 ac5c32=e3 f3d600=y5 c57919=y3",
		"stuff": {"f": "fur"}, "shines": "y",
		"grow": [["", "tufts", 3]],
		"key": {"W": "f7", "w": "f6", "v": "f5", "n": "f2", "M": "f4", "s": "e5", "S": "e6", "N": "f3", "T": "w7", "b": "w6", "B": "w4"},
		"over": {
			"down": [
				[24, 28, ["###........###", ".####....####."]],
				[24, 33, [
					".....WWWW.....", "...WWw##wWw...", "..Ww######wv..", "..Wwn####nwv..", ".Wwwwn##nwwwv.", ".ww#T#nn#T#wv.",
					".w##T####T##v.", ".v##ssssss##v.", "..v#TssssT#v..", "...v######v...", "....vwwwwv....",
				]],
				[33, 24, ["......sS", ".....sS.", ".....sS.", "....sS..", "....sS..", "..####..", "..#####.", "..#Bb##.", "..#bB##.", "...#BsM.", "..sSMM..", ".sSMM...", ".s......"]],
			],
			"right": [
				[37, 25, ["###...", "..###."]],
				[41, 28, [".....Ww.", "...Wwwww", ".Wwwwwww", "Wwwwwww.", "W######.", ".vT##T#.", "..vvvv.."]],
			],
		},
	},
	"drowned_knight": {
		"ramps": {
			"b": "14201c 22332c 38503f 557058 7c9377 a6b594 cfd5b4 f1f1d8",
			"i": "17120f 2e211a 4a3226 6b4631 8c6140 ae8257 c9a67c e3cfab",
			"k": "0c1a12 17301c 284a26 3f6a30 5f8c3c 88b04e b8d270 e6f0a8",
			"g": "0a2410 124a1c 1e7a2a 38ac34 6ade3e a8fb58 d8ffa0 f8ffe4",
			"w": "161a18 28302c 404a42 5e6a5e 828f7e a9b49e d0d8c4 f2f6ea",
		},
		"map": "171717=# 0f0f0f=# 000000=# 2c2c2c=i1 595959=i3 696969=i4 877d72=b2 baa58c=b4 e2d8bd=b5 ffffeb=b6 eaf4e3=b6 f4f4f4=w6 ededed=w6 cccccc=w5 cacaca=w5 acacac=w4 86ff00=g5",
		"stuff": {"b": "bone", "i": "iron"}, "shines": "g", "blade": true, "sweep": ["w6", "w7", 8],
		"key": {
			"S": "w6", "s": "w5", "m": "w4", "d": "w3", "D": "w2", "K": "w1", "R": "i5", "r": "i4", "q": "i3", "Q": "i2",
			"e": "g6", "E": "g4", "F": "g2", "a": "k6", "b": "k5", "c": "k3",
		},
		"behind": {
			"right": [[0, 6, [
				"......bc", "....abcc", "...abccc", "..abcccc", "..bccbcc", ".abcabcc", ".bccbccc", ".bc.bccc", "abc.abcc", "bcc.bccc", "bc..bccc",
				"bc.abccc", "bcc.bccc", ".bc.bccc", ".bc.abcc", "abc..bcc", "bc...bcc", "bc..abcc", ".c..bccc", "....bc.c", "....c...",
			]]],
		},
		"over": {
			"down": [
				[8, 20, ["KdqdqdQQdqdqdDK", "DqdqdqQQqdqdqDK", "KdqdqdQQdqdqdDK", "DqdqdqQQqdqdqDK", ".DqdqdQQdqdqDK.", ".KDqdqQQqdqDKK."]],
				[8, 3, [
					"....dmRrmmmd....", "...dmsRrssmmd...", "..dmsSRrsmmmdD..", ".dmsSSRrsmmmddD.", ".dmsSsRrmmRmddD.",
					"ddmssmRrmRrRmdDK", "RRRRRrRrrrrrrrrQ", "QQQQQQRrQQQQQQQQ", "dm####Rr####mdDK", "dm#eE#Rr#Ee#mdDK",
					"dm#EF#Rr#FE#mdDK", "dmm###Rr###RmdDK", "ddmmmmRrmmRrmdDK", ".dm#m#Rr#m#mdDK.", ".dR#m#Rr#m#mdDK.", ".dRrmmRrmmmmdDK.",
					"..dDmmRrmmddDK..", "...KDDrQDDDKK...",
				]],
				[15, 1, [
					"..abb....", ".abccbb..", "abc..bcb.", "b.....bc.", "b......bc", ".......bc", "......bc.", "......bc.", ".......bc", "......bc.",
					"......c..", ".......c.",
				]],
			],
			"right": [
				[8, 18, [".DqdqdqdqdDK", ".KdqdqdqdqDK", ".DqdqdqdqdDK", ".KdqdqdqdqDK", "DqdqdqdqdqDK", "KdqdqdqdqdDK", "DqdqdqdqdqDK", ".KDdqdqdqDK."]],
				[8, 3, [
					"....dmmmmmRr..........", "...dmsssmmRrd.........", "..dmsSSsmmmRrD........", ".dmsSSssmmmRrdD.......", ".dmsSsmRmmmRrdDK......",
					"ddmssmRrRmmRrddDK.....", "RRRRRrrrrrrrrrrrQQ....", "QQQQQQQKKsssssssmmD...", "dmmsmmKRrK##########D.", "dmmmmmKrqK##eEEe####mD",
					"ddmmmmmKKssssssssssmmd", "ddmmRmmmmDsmmmmm#m#mdK", "ddmRrRmmmDsmmmm#m#mdK.", ".ddmRmmmmDmmmmmm#mdDK.", ".ddmmmmmmmDmmmmmmdDK..",
					"..ddmmmmmmDDmmmddDK...", "...KDDdddddDDDDDKK....",
				]],
				[6, 18, ["..dmmd..", ".dmssmd.", "dmsSsmdD", "dmssmmdD", "dmmmmddK", "RRRRRRRQ", ".QQQQQQ."]],
				[6, 2, ["....bbb...", "..bbccab..", ".bccb.cb..", "bcb...c...", "bc........", "cb........", ".c........"]],
			],
			"up": [
				[8, 20, ["DqdqdqdqdqdqdqDK", "KdqdqdqdqdqdqdDK", "DqdqdqdqdqdqdqDK", "KdqdqdqdqdqdqdDK", ".DqdqdqdqdqdqDK.", ".KDqdqdqdqdqDKK."]],
				[8, 3, [
					"....dmmmmmmd....", "...dmsssmmmdd...", "..dmsSSsmmmmdD..", ".dmsSSssmmmmddD.", ".dmsSsmmmRmmddD.",
					"ddmsssmmRrRmmdDK", "RRRRRrrrrrrrrrrQ", "QQQQQQQQQQQQQQQQ", "dmmsmmmmmmmmmdDK", "dmmmmmmmmmmmmdDK",
					"ddmmRmmmmmmmddDK", "ddmRrRmmmmmmddDK", ".ddmRmmmmmmddDK.", ".ddmmmmmmmmddDK.", "..ddmmmmmmddDK..", "...KDDdddDDKK...",
				]],
				[8, 1, ["...bba..", "..bccba.", ".cb..cba", ".cb....b", "cb.....b", "cb......", ".cb.....", ".cb.....", "cb......", ".cb.....", "..c....."]],
			],
		},
	},
	"cinderjaw": {
		"ramps": {
			"c": "160b0c 2c1312 4a1c16 74291a a23f1e cf6226 f0923c ffd078",
			"m": "120e10 231b1c 382c2b 52413d 705b54 927b70 b59f91 d9c9bb",
			"h": HOT,
		},
		"map": "211317=# 37282c=m1 6d695c=m2 c8bbc8=m4 eee9da=m5 cd7a3d=c2 ce8946=c3 d07f44=c3 dd9c5a=c3 edb35e=c4 efb664=c4 fcd881=c5 f9e99c=c6 f8001f=c3",
		"stuff": {"c": "scale"}, "shines": "h",
		"heads": DRAGON_HEADS,
		"within": true, "key": {"e": "h6", "E": "h5", "F": "h3", "T": "m7"},
		"over": {
			"down": [
				[24, 42, ["##...", "#ee#.", ".#eE#", "..##."]], [35, 42, ["...##", ".#ee#", "#Ee#.", ".##.."]],
				[27, 51, ["##########", "#FEEEEEEF#", "T#TFFFFT#T"]],
				[31, 8, ["F..", ".F.", ".EF", "F..", ".F.", ".EF", ".F.", "F..", "EF.", ".F."]],
				[27, 24, ["F.......F", ".FE....F.", "...EF.EF.", ".....E..."]],
			],
			"right": [
				[48, 30, ["##....", "#eeE#.", ".##E##"]],
				[56, 34, ["#######", "FEEEEF#", "T#FT#T#"]],
				[20, 29, ["F.......", ".FE...F.", "..FEFE..", "...F..EF", "......F."]],
				[9, 32, ["F..F..", ".FE.EF"]],
			],
			"up": [
				[27, 17, ["F.......F", ".FE....F.", "...EF.EF.", ".....E...", "....EF...", "...F.....", "...EF....", "....F...."]],
			],
		},
	},
	"mossback": {
		"ramps": {
			"b": "16140f 2a251b 433b2b 60553d 807353 a3966f c6bb92 e8e0bf",
			"h": "1a100c 321f16 523424 754c33 966a46 b78c60 d4b086 efd7b4",
			"m": "0d1a0c 183014 284a1c 3c6824 56882e 78a83c a2c854 d4e886",
			"r": "240a0c 4c1216 7c1e20 aa2e2a cc4a36 e47a54 f4b088 ffe0c4", "y": GOLD, "w": STEEL,
		},
		"map": "171717=# 50391c=b1 93674d=b2 c59355=b3 d8aa62=b4 e7d593=b5 a43434=h3 bc4e4e=h4 f4f4f4=w7",
		"stuff": {"b": "stone", "h": "cloth"}, "sweep": ["w7", "w7", 1],
		"grow": [["", "moss", "m", 6]],
		"key": {
			"R": "r5", "r": "r4", "q": "r2", "W": "w7", "c": "b6", "C": "b5", "y": "y6", "Y": "y5", "T": "b7", "t": "b6", "M": "m6", "m": "m4",
			"n": "m3", "S": "b5", "s": "b4", "d": "b3", "D": "b2",
		},
		"behind": {
			"down": [[4, 0, [
				"........MMMm..MMMM......", ".....MMMmMmMMMmMMmMm....", "...MMmMmSmMmSmMmmSmmmn..", "..MmMmSSmSmSSsmSmssmsmn.",
				".MmSmSSSSsSSSsSssssmsmmn", ".MSSmSSSssssssssssmsssmn", "MSSSSSsssssssssssssssddn", "SSSSssssssssssssssssdddD",
				"SSSssssssssssssssssddddD", "Ssssssssssssssssssddddd.",
			]]],
			"right": [[1, 4, [
				"....MMm..", "..MMmMMMm", ".MMmMmmMM", ".MmSmmsmm", "MmSSmSsmm", "MSSSsSssm", "mSSsSssss", "SSSssssdd", "SmSsssddd", "SmsssdddD",
				"Sssssdddd", "ssssdddDD", ".sssddDDD", ".ssdddDDD", "..sddDDDD", "..ddDDDD.", "...DDDD..",
			]]],
		},
		"over": {
			"down": [
				[11, 11, ["####..####", "#yY#..#Yy#", ".##....##."]],
				[12, 16, ["T......T", "Tt....tT", ".t....t."]],
				[19, -2, [".RRR.", "RWRRr", "RRRWr", ".#cC.", "..cC."]],
				[4, 13, [".RRr", "RWRr", ".cC."]],
			],
			"right": [
				[21, 11, ["####.", "#yY##", ".###."]],
				[22, 16, ["..T.", ".tT.", ".t.."]],
				[12, -2, [".RRR.", "RWRRr", "RRRWr", ".#cC.", "..cC."]],
				[8, 13, [".RRr", "RWRr", ".cC."]],
			],
			"up": [
				[4, 0, [
					"........MMmMMMMm........", "......MMMMMMMMMMMM......", "....MmMMMmMnMmmMMMMM....", "...MmMmnnmnSmMmMmnMMM...",
					"..MMmMMSSnSSnmMmmsmMMM..", "..MnMmnSSSSsSmMmnsnmmM..", ".MmSMmSSSSsssnmMsssmMmM.", ".MnSnMSSSsssssmnsssMnnM.",
					"SnSSSmSSSsssssMssssndddd", "SSSSSnsSsDSsssmssssddddd", "SSSSSssssDSsssnsdsdddddd", "SSSSSsssssDSsssdddddddDd",
					"#ssSssssssDSssdddddddDD#", "#ssssssssssDSsdddddddDD#", ".#sssssssssDSdddddddDD#.", ".#ssssssssDsdddddDdDDD#.",
					"..#ssssssddDsdddDDDDD#..", "..#sssddsdddDsddDDDDD#..", "...#ssddddddDDdDDDDD#...", "....##ddddddDDDDDD##....",
					"......##dddDDDDD##......", "........########........",
				]],
				[19, -2, [".RRR.", "RWRRr", "RRRWr", ".#cC.", "..cC."]],
				[5, 13, [".RRr...", "RWRr.R.", ".cC.RWr", ".....c."]],
			],
		},
	},
	"gulp": {
		"ramps": {
			"p": "1c0f0a 361d10 56301a 7a4826 9e6434 c28748 e0ae6a f6d79a",
			"l": "17100a 2c2010 46351a 665026 8c7136 b5954a dcc06c f8e8a4",
			"t": "2a0a18 4f1226 7d1c38 ad2f4e d6506a ee7f8e fbb3b4 ffe2da",
			"g": GOLD, "w": STEEL,
		},
		"map": "151515=p1 101010=p1 22201c=l1 27261f=l1 2b2920=l2 48442f=l3 504e43=l4 676247=l4 847d56=l5 2e282d=p2 4c424b=p3 756173=p4 a15bbd=t3 ff86f0=t5 e8e8e8=w7 808080=w5",
		"stuff": {"p": "cloth"},
		"key": {
			"g": "g5", "G": "g4", "y": "g6", "Y": "g7", "o": "g2", "q": "p2", "Q": "p1", "T": "g6", "E": "g7", "e": "g5", "u": "t4", "U": "t5",
		},
		"within": true,
		"over": {
			"down": [
				[23, 20, [
					"...GgqqqqqqqqGg...", "...Gg........Gg...", "...yG........yG...", "...Gg........Gg...", "qqqGgqqqqqqqqGgqqq",
					"...Gg........Gg...", "...yG........yG...", "...Gg........Gg...", "qqqGgqqqqqqqqGgqqq", "...GgygggggGGGg...",
					"yygggYg####gYgGGGo", "ooooogg#oo#ggooooo", "T#T#Tgy#oo#ygT#T#T", "#T#T#Ggg##ggG#T#T#", "##QQQ#GGGGGG#QQQ##", "#EeQQQ#QQQQ#QQQeE#",
					"#YE#QQQQQQQQQQ#EY#", "##e###########e##.",
				]],
			],
			"right": [
				[17, 21, [
					"...qqqGgqqqqqqqqqGg.......", "......Gg.........Gg.......", "......yG.........yG.......", "qqqqqqGgqqqqqqqqqGgqq.....",
					"......Gg.........Gg.......", "......yG.........yG.......", "......Gg.........Gg.......", "qqqqqqGgqqqqqqqqqGgqq.....", "......Gg.........Gg.......",
					"yygggggYggggggGGGYGGGGGGo.", "oooooooooooooooooooooooo..",
				]],
				[44, 22, ["####.", "#EY##", "##e#."]],
				[42, 27, ["T.......", "yT.T....", "..yT.T..", "....yT.T"]],
				[45, 34, ["T.T.T"]],
			],
			"up": [
				[23, 19, [
					"...GgqqqqqqqqGg...", "...Gg........Gg...", "...yG........yG...", "...Gg........Gg...", "qqqGgqqqqqqqqGgqqq",
					"...Gg........Gg...", "...yG........yG...", "...Gg........Gg...", "qqqGgqqqqqqqqGgqqq", "...Gg........Gg...",
					"yygggYggggggYgGGGo", "oooooooooooooooooo",
				]],
			],
		},
	},
	"tidecaller": {
		"ramps": {
			"t": "08202c 0f3a4a 17586a 22788a 35a0a8 62c8c0 a2ecd8 e6fff2",
			"g": "25302a 3c4f3c 5c7048 8f8a44 c0a848 e6cf6a fbeea2 fffbdc",
			"k": "0c1a12 17301c 284a26 3f6a30 5f8c3c 88b04e b8d270 e6f0a8",
			"c": "2a0f1c 521c2c 85323e b84d50 dd7468 f2a088 fbcdb0 fff0dd", "b": IVORY,
		},
		"map": "171717=# 207d86=t3 349aa4=t4 4ebcb9=t5 8ae0d2=t6 ffbe59=t5 ffe86c=g4 000000=#",
		"stuff": {},
		"key": {
			"T": "t7", "u": "t6", "v": "t5", "w": "t4", "x": "t3", "z": "t2", "Z": "t1", "Y": "g7", "y": "g6", "g": "g5", "G": "g4", "o": "g2", "O": "g1",
			"K": "k5", "k": "k4", "l": "k2", "C": "c6", "c": "c4", "e": "c3", "p": "b6", "P": "b4", "n": "b2",
		},
		"over": {
			"down": [
				[12, 21, [".TT.", "TTu.", "Tu..", "Tu..", "u..."]],
				[9, 28, ["zz........................zz", ".Zz......................zZ.", "..ZZZ..................ZZZ.."]],
				[11, 31, [".ZZZZ.", "Z#TT#Z", "Z#TT##", "Z#####", "Z##vv#", ".#vv#.", "..ZZ.."]],
				[31, 31, [".ZZZZ.", "Z#TT#Z", "Z#TT##", "Z#####", "Z##vv#", ".#vv#.", "..ZZ.."]],
				[18, 35, ["Z..........Z", ".Z########Z.", "..#p##p###..", "...ZZZZZZ...", "....uuuu...."]],
				[32, 37, [".uu..", "u..T.", "u..u.", ".uu.u"]],
				[8, 37, [".pP...", "p#nP..", ".PnpP.", "..p#nP", "...PP."]],
				[36, 22, [".pP.", "p#nP", ".PP."]],
				[16, 24, ["yyYyyygggyygggGo", ".GCGGyGGCGGyGCo.", "..ooooooooooOO.."]],
				[20, 18, ["y....G", "y....G", "yg...G", "yg..GG", "yg..GG", "yg..GG"]],
				[14, 20, ["ygG", "ygG", "ygG", ".gG"]], [29, 20, ["gGo", "gGo", "gGo", "gG."]],
				[8, 15, ["....C....", "....cC...", "CCccCcCCC", ".cCCyCCe.", "..ccCce..", ".cCe.eCe.", ".ce...ce."]],
				[29, 8, [
					".....C...C", "..C..cC.cC", "..cC..cCc.", "...cC.cC..", "....cCce..", "....cCe...", "...cCe....", "..cCee....",
				]],
				[33, 19, ["kK....", "lkK...", ".lkK..", "..lkK.", "...lK.", "..lkK.", "..lK..", ".lkK..", ".lK...", "..lK..", "..lkK.", "...lK."]],
			],
			"right": [
				[12, 21, [".TT.", "TTu.", "Tu..", "Tu..", "u..."]],
				[24, 28, ["zz.........zz", ".Zz.......zZ.", "..ZZZ...ZZZ.."]],
				[21, 31, [".ZZZ.", "Z#TT#", "Z#TT#", "Z####", "Z#vv#", ".#v#."]],
				[34, 31, [".ZZZ", "Z#TT", "Z#TT", "Z###", "Z#vv", ".#v#"]],
				[26, 36, ["Z........Z", ".Z######Z.", "..#p##p#..", "...uuuu..."]],
				[9, 36, [".pP...", "p#nP..", ".PnpP.", "..p#nP", "...PP."]],
				[16, 24, ["yyYyyygggyygggGo", ".GCGGyGGCGGyGCo.", "..ooooooooooOO.."]],
				[20, 18, ["y....G", "y....G", "yg...G", "yg..GG", "yg..GG", "yg..GG"]],
				[14, 20, ["ygG", "ygG", "ygG", ".gG"]], [29, 20, ["gGo", "gGo", "gGo", "gG."]],
				[8, 15, ["....C....", "....cC...", "CCccCcCCC", ".cCCyCCe.", "..ccCce..", ".cCe.eCe.", ".ce...ce."]],
				[29, 8, [
					".....C...C", "..C..cC.cC", "..cC..cCc.", "...cC.cC..", "....cCce..", "....cCe...", "...cCe....", "..cCee....",
				]],
				[14, 19, ["..kK", ".lkK", "lkK.", "lK..", ".lK.", ".lkK", "..lK", ".lkK", ".lK.", "lkK.", "lK..", "lkK."]],
			],
			"up": [
				[12, 21, [".TT.", "TTu.", "Tu..", "Tu..", "u..."]],
				[18, 32, [".uu..", "u..T.", "u..u.", ".uu.u"]],
				[32, 34, [".pP...", "p#nP..", ".PnpP.", "..p#nP", "...PP."]],
				[16, 24, ["yyYyyygggyygggGo", ".GCGGyGGCGGyGCo.", "..ooooooooooOO.."]],
				[20, 18, ["y....G", "y....G", "yg...G", "yg..GG", "yg..GG", "yg..GG"]],
				[14, 20, ["ygG", "ygG", "ygG", ".gG"]], [29, 20, ["gGo", "gGo", "gGo", "gG."]],
				[8, 15, ["....C....", "....cC...", "CCccCcCCC", ".cCCyCCe.", "..ccCce..", ".cCe.eCe.", ".ce...ce."]],
				[29, 8, [
					".....C...C", "..C..cC.cC", "..cC..cCc.", "...cC.cC..", "....cCce..", "....cCe...", "...cCe....", "..cCee....",
				]],
				[14, 19, ["..kK", ".lkK", "lkK.", "lK..", ".lK.", ".lkK", "..lK", ".lkK", ".lK.", "lkK.", "lK..", "lkK."]],
			],
		},
	},
	"seam_warden": {
		"ramps": {
			"r": "141018 241f2a 362f3c 4b4350 645b68 827987 a39aa6 c9c2c9",
			"i": STEEL, "o": IVORY, "h": HOT,
		},
		"map": "171717=# 2c2c2c=i1 3f3f3f=i2 545454=i3 818181=i4 b1b1b1=i5 790f09=r2 b53927=r3 e9624f=r4 ffb75b=h4 fff1c5=o5 f4f4f4=h7",
		"stuff": {"r": "stone", "i": "iron"}, "shines": "h", "sweep": ["h7", "h7", 3],
		"key": {
			"a": "h5", "b": "h3", "c": "h7", "A": "h6", "S": "r6", "s": "r5", "r": "r4", "R": "r3", "q": "r2",
			"I": "i6", "i": "i4", "k": "i3", "j": "i2", "W": "o7", "O": "o6", "o": "o5", "w": "o3",
		},
		"behind": {
			"right": [
				[2, 10, [
					"......###", "....##Ssr", "...#SsrrR", "..#SsrrRR", "..#srrRRq", "...bbaabb", ".##bbaa##", "#SssrrRRq", "#ssrrRRqq",
					"#srrRRqqq", ".#RRRqqqq", "..bbaabbb", "..#ssrrRR", ".#ssrrRRq", ".#srrRRqq", "..#RRqq##", "...###...",
				]],
				[9, 22, [".#rrRR#", "#srrRRq", "#srrRRq", "#######"]], [17, 22, ["#ssrRR#.", "#ssrrRq#", "#srrRRq#", "########"]],
			],
		},
		"grow": [["", "seams", "r", [
			"..........b.....", "b........ba.....", "ab......ba......", ".ab....ba.......",
			"..aabbba........", "....aab.........", ".....a..........", "....ab........b.",
			"...ab........ba.", "..ab........baa.", ".ba........ab..a", "ba........ab....",
			"a........ab.....", ".........a......", ".........ab.....", "..........a.....",
		]]],
		"over": {
			"down": [
				[12, 3, ["....b...", "...ba...", "...ab...", "....ab..", "....bab.", "...ba.b.", "..ba....", "..ab....", "...b...."]],
				[8, 13, [
					"..q##########q..", "..#bAb####bAb#..", "..#acA#qq#Aca#..", "..q#ab#rr#ba#q..", "...qqqqrrqqqq...",
					"...R#b#b#b#bR...", "...R#a#a#a#aR...", "...Rqbqbqbqbq...",
				]],
				[12, 22, ["a.a.a.a.a", "b.b.b.b.b"]],
			],
			"right": [
				[12, 3, ["..b..", ".ab..", "..ab.", ".ba..", "ab..."]],
				[14, 11, [
					"..RRRRRRR#..", ".RrrrrrrRR#.", ".r######qR#.", ".R##bAAb##R#", ".R##Acca##s#", ".Rq##ab##rrR#", ".RrRRRRRrrsr#", ".Rrrrrrrrrrr#",
					".q##########.", ".Rb#a#a#a#b#.", ".RrrRrrRrrrR#", ".qRrrrrrrrRq#", "..qqRRRRRqq#.",
				]],
				[9, 0, [
					"................##..", "...............#WO#.", "..............#WOo#.", ".............#WOOo#.", "...........##WOOow#.",
					".........##WWOOow#..", ".......##WWOOOow#...", ".....##WWOOOoow#....", "..###WWOOOooww#.....", ".#Iik#OOooww##......",
					"#Iiiik#ow###........", "#iiikj#w#...........", ".#kjj##.............", "..####..............",
				]],
			],
			"up": [
				[12, 3, ["....b...", "...ba...", "...ab...", "....ab..", "....bab.", "...ba.b.", "..ba....", "..ab....", "...b...."]],
			],
		},
	},
	"hollow_captain": {
		"ramps": {
			"s": "151a26 26303f 3b4a5f 55677f 7588a2 9bb0c6 c4d5e4 eef7ff",
			"k": "2a0d1a 441626 662235 873547 a4505c bd7378 d5a09e eed2cb",
			"g": "20180f 3b2c1a 5d4728 82673a a68850 c8ab70 e4cf9c f9efcf",
			"e": COLD, "w": STEEL,
		},
		"map": "171717=# 000000=# 515151=s2 818181=s4 b1b1b1=s5 349aa4=k3 4ebcb9=k4 99703b=g3 d3a061=g4 c3a990=g5 dcba99=g5 f4f4f4=w7 f0ece8=w6",
		"stuff": {"s": "iron", "k": "cloth"}, "shines": "e", "blade": true, "sweep": ["w7", "e7", 8],
		"key": {
			"S": "s6", "s": "s5", "m": "s4", "d": "s3", "D": "s2", "K": "s1", "P": "k6", "r": "k5", "R": "k4", "q": "k2",
			"y": "g6", "g": "g5", "G": "g4", "o": "g3", "O": "g2", "e": "e6", "E": "e4", "F": "e2",
		},
		"over": {
			"down": [
				[12, 21, ["qRRRRRq", "qRrRRRq", "qRrRRRq", ".RrRRq.", ".RrR.q.", "..r...."]],
				[8, 1, [
					"......rr........", ".....rrRR.......", ".....rRRRq......", ".....rRRRq......", ".....rRRRq......",
					"......RRq.......", "......RRq.......", "......RRq.......", "......Rq........", ".yggggggggggGGo.",
					".GoOoOoOoOoOoOO.", ".ssddddddddddmD.", ".sd##########dD.", ".sd#eE####Ee#dD.", ".smd#EF##FE#dmD.",
					".smmdd#gG#ddmmD.", ".Ssmmd#gG#dmmdD.", "..smmd#gG#dmmD..", "..dsmmddddmmdD..", "..KdddDDDDddKK..",
				]],
				[21, 15, [
					"..ggggg..", "gqRRRRRqG", "gRSRSRSRG", "gRSSSSSRG", "gRRSdSRRG", "gRRSSSRRG", "gRRSdSRRG", "gRRSdSRqG",
					"GqRRRRqqo", ".GqRRqqo.", "..GGqGo..", "...GGo...",
				]],
			],
			"right": [
				[4, 1, [
					".......rrrrrrr......", ".....rrRrRrRrRr.....", "....rRRRRRRRRRRR....", "...rRRRRqqqqqqRRq...", "...rRRRq............",
					"..rRRRq.............", "..rRRq..............", ".rRRRq..............", ".rRRq...............", ".rRRqyggggggggggGGo.",
					"..RRqoOoOoOoOoOoOoO.", "..rRq.......ddddddd.", "...Rq......d#######.", "...q.......d###eE##.", "............d##EF##.",
					".............dddgGd.",
				]],
				[20, 16, [".gGo.", "gRRqo", "gRSqo", "gSSqo", "gRSqo", "gRSqo", "gRSqo", "gRRqo", "GRqqo", ".Gqo.", ".Go.."]],
			],
			"up": [
				[8, 10, [".yggg.....ggggGo", ".oOoO.....OoOoOO"]],
				[13, 1, [
					"..rr.", ".rRRq", "rRRRq", "rRRRq", "rRrRq", "rRRRq", "rRRRq", "rRrRq", "rRRRq", "rRRRq", "rRrRq",
					".rRRq", ".rRq.", ".RRq.", "..Rq.", "..q..",
				]],
				[14, 20, ["r.r.r", "rrrrr", ".rqr.", ".rrr.", ".rqr."]],
				[8, 26, [".R,RR,,RRR,RR,R.", "q,,RR,,,RR,,RR,q"]],
			],
		},
	},
	"rimefang": {
		"ramps": {
			"c": "0e1a30 1b2f4e 2e4b72 48709a 6c99bf 98c1dc c8e4f2 f4fdff",
			"m": "1c2a44 35506f 5c7f9e 8bb0c8 b6d5e4 d8ecf4 f0fafd ffffff",
			"e": COLD,
		},
		"map": "211317=# 37282c=m1 6d695c=m2 c8bbc8=m4 eee9da=m6 a98974=c2 ac9581=c3 ab8e7b=c3 baa796=c3 d1bba0=c4 d2bea6=c4 e6dcc7=c5 ebe9e2=c6",
		"stuff": {"c": "scale", "m": "hair"}, "shines": "e",
		"heads": DRAGON_HEADS,
		"key": {"e": "e6", "E": "e4", "F": "e2", "C": "c7", "c": "c5", "d": "c2", "D": "c1", "M": "m7", "m": "m5", "n": "m3"},
		"grow": [["", "spikes", "m", 3, 5, true]],
		"over": {
			"down": [
				[24, 42, ["##...", "#ee#.", ".#eE#", "..##."]], [35, 42, ["...##", ".#ee#", "#Ee#.", ".##.."]],
				[29, 46, ["....DC", "...DC.", "..DC..", ".DC...", "DC...."]], [32, 47, ["...DC", "..DC.", ".DC..", "DC..."]],
				[27, 53, ["C.......C", "C.......C"]],
			],
			"right": [
				[48, 30, ["##....", "#eeE#.", ".##E##"]],
				[24, 30, ["...DC..", "..DC..C", ".DC..DC", ".DC.DC.", "DC..DC.", "...DC.."]],
				[57, 31, ["...DC", "..DC.", ".DC..", "DC..."]],
				[54, 39, ["C..C.C", "C....C"]],
			],
			"up": [[28, 27, ["...DC..", "..DC..C", ".DC..DC", ".DC.DC.", "DC..DC.", "...DC.."]]],
		},
		"shut": {"right": [[47, 29, [".cccc.", "#cccc#", ".#ccc#", "..###."]]]},
	},
	"grimshade": {
		"ramps": {
			"s": "07050d 100b1c 1b132e 2a1d46 3f2d64 5a4488 7c66ac a898d2",
			"v": "1a0a34 30125c 4f1f8c 7434be 9c58e8 c48aff e4c2ff faf0ff",
		},
		"map": "171717=# 332c29=s1 594a43=s2 695443=s3 886d58=s4 c2a584=s5 349aa4=v2 4ebcb9=v4 f4f4f4=v7",
		"stuff": {"s": "fur"}, "shines": "v", "sweep": ["v7", "v7", 1],
		"grow": [["", "wisps", 6]],
		"key": {"v": "v5", "V": "v6", "w": "v7", "u": "v3"},
		"over": {
			"down": [
				[11, 9, [
					"##........##", "#v##....##v#", "#vwV#..#Vwv#", "##vV#..#Vv##", ".###....###.", "............", "#u#......#u#", "#v#u#uu#u#v#", ".#v#v##v#v#.", "..##.##.##..",
				]],
			],
			"right": [
				[20, 9, [
					"##......", "#v##....", "#vwV#...", "##vV#...", ".###....", "........", "#u#...#.", "#v#u#u#u", ".#v#v#v#", "..##.##.",
				]],
			],
		},
	},
	"bone_abbot": {
		"ramps": {
			"b": "1c1820 322b36 54495a 7d7080 a8998f cdbfa6 ebe0c4 fffbe8",
			"r": "130d20 221637 36224f 4d336c 6a4a8c 8c6aad b394cf dcc8ee",
			"g": GOLD, "e": "1a0a34 30125c 4f1f8c 7434be 9c58e8 c48aff e4c2ff faf0ff",
		},
		"map": "171717=# 0f0f0f=# 000000=# 2c2c2c=g2 595959=g3 696969=g4 877d72=b2 baa58c=b4 e2d8bd=b5 ffffeb=b6 eaf4e3=b6 f4f4f4=g7 ededed=g6 cccccc=g5 cacaca=g5 acacac=g4 86ff00=e6",
		"stuff": {"r": "cloth", "g": "iron"}, "shines": "e", "blade": true, "sweep": ["g7", "e7", 8],
		"key": {
			"Y": "g7", "y": "g6", "g": "g5", "G": "g4", "o": "g3", "O": "g2", "W": "b7", "B": "b6", "b": "b5", "c": "b4", "d": "b3", "D": "b2",
			"v": "r6", "r": "r5", "R": "r4", "q": "r3", "Q": "r2", "e": "e6", "E": "e4",
		},
		"over": {
			"down": [
				[7, 20, [
					"vrRRRgYYgRRRRqQ", "rRRRqgYYgqRRRqQ", "rRRqRgYYgRqRRqQ", "rRRqRgYygRqRRqQ", "RRqqRgYygRqqRqQ", "RRqRRgyygRRqqQQ", ".RqRRgoogRRqQQ.",
				]],
				[8, -1, [
					".......yg.......", "......yrrg......", ".....yrYyRg.....", ".....vrYyRG.....", "....yrrYyRRG....", "....vYYYYyyG....", "...yrYYyyyyRG...",
					"...vrrrYyRRRG...", "..yrrrrYyRRRqG..", "..YYyyyyggggGG..", "..OrOrOeeOrOrO..",
					".dBBbbbbbbbbccD.", ".cBBBbbbbbbbccd.", ".bdDDdbbbdDDdcd.", ".bD###DbD###Dcd.", ".c#Ee#b#eE##Dcd.",
					".cD###DbD###Dcd.", ".bcDDDb##bDDDcD.", "..cbccb##bccdD..", "..DcBdBdBdBdcD..", "...D#B#B#B#BD...", "...DcBdBdBdcD...",
				]],
			],
			"right": [
				[8, 17, [
					"..vrrRRgYgRRq", ".vrRRRRgYgRqQ", ".rRRRRRgYgRqQ", ".rRRqRRgYgRqQ", "vrRqRRRgYgRqQ", "rRRqRRRgYgRqQ", "rRqRRRRgygRqQ", "rRqRRRRgogRQQ", ".RqRRRRgogQQ.",
				]],
				[8, -1, [
					"........yg......", ".......yrRg.....", "......yrrRRg....", "......vrrRRG....", ".....yrrrRYRG...", ".....vrrrYYyG...", "....yrrrrRYRRG..",
					"....vrrrrRYRRG..", "...yrrrrrRRRRqG.", "...YYyyyyyggggG.", "...OrOrOrOrOrOO.",
					".cBBBbbbbbbbbcd.", ".bBBbbbbbbbdDDd.", ".bBbbbbbbbD###D.", ".cbbbccbbb#Ee##.", ".cbbbcbbbbD###D.",
					".cccbbbbbbcDDbb.", "..cdccbbbbbb##b.", "....dccbbdBdBdB.", "......ddd.#B#B#.", "..........DBdBd.",
				]],
			],
			"up": [
				[8, -1, [
					".......yg.......", "......yrRg......", ".....yrrRRg.....", ".....vrrRRG.....", "....yrrrRRRG....", "....vrrrRRRG....", "...yrrrrRRRRG...",
					"...vrrrrRRRRG...", "..yrrrrrRRRRqG..", "..YYyyyyggggGG..", "..OrOrOrOrOrOO..",
				]],
				[6, 18, [
					"...vrrRRRRRRRRqq....", "..vrrRRRRRRRRRRqq...", ".vrRrRRqRRRRqRRRqQ..", ".rRRrRRqRRRRqRRRqQ..", "rRRrRRRqRYYRRqRRRqQ.",
					"rRRrRRRqYYYYRqRRRqQ.", "rRRrRRqRRYYRRRqRRqQ.", "rRRrRRqRRYYRRRqRRqQ.", ".RRRRqRRRRRRRRRqqQ..",
				]],
			],
		},
	},
	"hollowmother": {
		"ramps": {
			"s": "15161e 282a35 414552 5f6573 838a96 a9afb7 cfd3d6 f3f4f2",
			"a": "1d1712 372c21 584936 7d6a4d a48f69 c8b48b e4d7b5 fbf6e2",
			"w": STEEL, "e": COLD,
		},
		"map": "171717=# 332c29=s1 594a43=s2 695443=s3 886d58=s4 c2a584=s5 349aa4=a3 4ebcb9=a5 f4f4f4=w7",
		"stuff": {"s": "fur"}, "shines": "e", "sweep": ["w7", "w7", 1],
		"grow": [["", "tufts", 4]],
		"key": {
			"W": "a7", "A": "a6", "a": "a5", "b": "a4", "B": "a3", "e": "e6", "E": "e4",
		},
		"over": {
			"down": [
				[10, 5, [
					"...WAAaab...", "..WAAAaaab..", ".WAAAaaaabB.", "WAAAaaaaaabB", "WA###aa###bB", "WA#e#aa#e#bB", "WA#E#aa#E#bB",
					".A###aa###B.", ".#AaaaaaabB#", "..AaA##abB..", "..AaA##abB..", "..AAaaaabB..", "..W#A#a#bB..", "..#A#a#b#B..", "...#.#.#.#..",
				]],
			],
			"right": [
				[19, 5, [
					"..WAAab.....", ".WAAAaab....", "WAAAaaaab...", "WA###aaaabb.", "AA#e#aaaaaab", "AA#E#aaaA##b", ".A###aaaA##b", "..bbaaaaaabB", "...bB#A#A#A.", "....B#a#a#..",
				]],
			],
			"up": [
				[13, 9, ["..AB..", "..AB..", ".AAbB.", "..aB..", ".AAbB.", "..aB..", ".AAbB.", "..aB..", ".aabB.", "..bB..", ".aabB.", "..bB.."]],
			],
		},
	},
	"ironheart": {
		"ramps": {
			"c": "1c0f0d 3a1c14 5f2e1c 8a4626 b56432 d98a48 f2b871 ffe6b4",
			"i": "141216 25232a 3a3840 54525a 727078 95949a bcbabd e6e4e2",
			"h": HOT,
		},
		"map": "171717=# 2c2c2c=i1 3f3f3f=i2 545454=i3 818181=i4 b1b1b1=i5 790f09=c2 b53927=c3 e9624f=c4 ffb75b=h4 fff1c5=i6 f4f4f4=h7",
		"stuff": {"c": "iron", "i": "iron"}, "shines": "h", "sweep": ["h7", "h7", 3],
		"within": true, "key": {"I": "i6", "i": "i5", "j": "i3", "h": "h5", "H": "h6", "Y": "h7", "f": "h3", "F": "h2", "C": "c6", "c": "c4", "d": "c2"},
		"behind": {
			"down": [[6, -3, STACK], [19, -3, STACK]], "right": [[8, -3, STACK]], "up": [[6, -3, STACK], [19, -3, STACK]],
		},
		"over": {
			"down": [
				[12, 15, ["#hY#..#Yh#", "##H#..#H##"]],
				[10, 18, ["..IIiiiijj..", ".I########j.", "I#f#H##H#f#j", "I#h#Y##Y#h#j", "I#H#Y##Y#H#j", "I#h#H##H#h#j", ".i########j.", "..ijjjjjjj.."]],
				[4, 17, ["C.", "..", ".d"]], [25, 17, [".C", "..", "d."]],
				[13, 4, ["I....j", "......", "......", "I....j"]],
			],
			"right": [
				[18, 14, ["###...", "#hY##.", "##H##."]],
				[15, 18, ["IIiiiij", "I#####j", "I#h#H#j", "I#H#Y#j", "I#H#Y#j", "I#h#H#j", "i#####j", "ijjjjjj"]],
				[9, 18, ["C.C", "...", "d.d"]],
				[14, 4, ["I....j", "......", "......", "I....j"]],
			],
			"up": [
				[11, 14, [".IIiiiijj.", "I########j", "I#hHHHHh#j", "I########j", "I#fhHHhf#j", "I########j", "I#FfhhfF#j", ".i######j."]],
				[13, 4, ["I....j", "......", "......", "I....j"]],
			],
		},
	},
	"hollow_king": {
		"ramps": {
			"b": "1e1812 3a2f22 5c4c36 82704e a8956a c9b88c e6dab2 fdf8e0",
			"r": "1c070f 360c18 581423 7d1d2d a22b36 c44a48 df7a68 f6b49c",
			"g": GOLD, "h": HOT,
		},
		"map": "171717=# 0f0f0f=# 000000=# 2c2c2c=g1 595959=g3 696969=g4 877d72=b2 baa58c=b4 e2d8bd=b5 ffffeb=b6 eaf4e3=b6 f4f4f4=g6 ededed=g6 cccccc=g5 cacaca=g5 acacac=g4 86ff00=h5",
		"stuff": {"r": "cloth", "g": "iron", "b": "bone"}, "shines": "h", "blade": true, "sweep": ["g6", "g7", 8],
		"key": {
			"Y": "g7", "y": "g6", "g": "g5", "G": "g4", "o": "g3", "O": "g2", "W": "b7", "B": "b6", "b": "b5", "c": "b4", "d": "b3", "D": "b2",
			"r": "r5", "R": "r4", "q": "r3", "Q": "r2", "h": "h5",
		},
		"behind": {
			"down": [[1, 16, [
				"......RR...............RR......", ".....RRRR.............RRRR.....", "....rRRRRR...........RRRRqQ....",
				"...rRRRRRRRRRRRRRRRRRRRRRRqQ...", "..rRRqRRRRRRRRRRRRRRRRRRqRRqQ..", "..rRRqRRRRRRRRRRRRRRRRRRqRRqQ..",
				".rRRqRRRRRRRRRRRRRRRRRRRRqRRqQ.", ".rRRqRRRRRRRRRRRRRRRRRRRRqRRqQ.", "rRRqRRRRRRRRRRRRRRRRRRRRRRqRRqQ",
				"rRRqRRRRRRRRRRRRRRRRRRRRRRqRRqQ", "rR.qRRRRRRRRRRRRRRRRRRRRRRq.RqQ", "R..qR.RR.............RR.Rq..R.Q",
			]]],
			"right": [[1, 14, [
				"........rRRR", ".......rRRRR", "......rRRRRR", "......rRRqRR", ".....rRRqRRR", ".....rRRqRRR", "....rRRqRRRR",
				"....rRRqRRRR", "...rRRqRRqRR", "...rRRqRRqRR", "..rRRqRRqRRR", "..rRRqRRqRRR", ".rR.RqR.RqRR", ".R..q.R..q.R",
			]]],
		},
		"over": {
			"down": [
				[7, 20, [
					".WW#WWW.WW#WWW.", "WW#WWWWWWWWW#Wc", "cWWWW#yYyG#WWcd", "RrRRWWgrrGWWRqQ", "RrRRRqygGoQRRqQ", "RrRRRqygGoQRRqQ", ".RrRqqgGGoQRqQ.",
				]],
				[8, 0, [
					".......yg.......", ".y.....yG.......", ".yG.y..yG.....y.", ".yG.yG.ygG...yG.", ".ygGygGrRG.o.yG.",
					".yggggGRqGGoogG.", ".yggggggGGGGoGo.", ".YyyyyggggGG#Go.", ".ogrGgorGo#rGoO.", ".OOooooooo#oOOO.",
					".dBBbbbbbbbbccD.", ".cBBBbbbbbbbccd.", ".bdDDdbbbdDDdcd.", ".bD###DbD###Dcd.", ".c###h#b#h###cd.",
					".cD###DbD###Dcd.", ".bcDDDb##bDDDcD.", "..cbccb##bccdD..", "..DcBdBdBdBdcD..", "...D#B#B#B#BD...",
					"...DcBdBdBdcD...",
				]],
			],
			"right": [
				[8, 17, [
					"..WW#WWW#WWWc", ".WWWWW#WWWW#c", ".rRRWWWWWWgYg", ".rRRqRRRRRgYg", "rRRqRRRRRqgYg", "rRRqRRRRRqgyg", "rRRqRRRRRqgog", "rRqqRRRRqqgog",
					".RqRRqRRq.go.",
				]],
				[8, 0, [
					".........yg.....", "..y......yG.....", "..yG..y..yG..y..", "..yG..yG.ygG.yG.", ".yygG.yGGrRG.yG.",
					".ygggGygGRqGGgG.", ".yggggggGG#GGGo.", ".YyyyyyggGG#GGo.", ".ogGrGgoGrG#orO.", ".OOooooooooo#OO.",
					".cBBBbbbbbbbbcd.", ".bBBbbbbbbbdDDd.", ".bBbbbbbbbD###D.", ".cbbbccbbb##h##.", ".cbbbcbbbbD###D.",
					".cccbbbbbbcDDbb.", "..cdccbbbbBb##b.", "....dccbbbBdBdB.", "......ddd.#B#B#.", "..........DBdBd.", "...........DDD..",
				]],
			],
			"up": [
				[8, 0, [
					".......yg.......", ".y.....yG.......", ".yG.y..yG.....y.", ".yG.yG.yGG...yG.", ".ygGygGygGo.oyG.",
					".yggggggGGGoGGG.", ".yggggggGGGGoGo.", ".YyyyygggGGG#Go.", ".oGoGoGoGo#oGoO.", ".OOooooooo#oOOO.",
				]],
				[6, 20, [
					".rRRrRRRqRRRqRRRqQ..", ".rRRrRRqRRRRqRRRqQ..", "rRRrRRRqRRRRRqRRRqQ.", "rRRrRRRqRyRyRqRRRqQ.",
					"rRRrRRqRRyGyRRqRRqQ.", "rRRrRRqRRRRRRRqRRqQ.", "rR,rRRqRR,,RRRqR,qQ.", "R,,RR,,RR,,,RR,,,RQ.",
				]],
				[7, 16, ["....WW#WWWW#WW....", "..WWWWWW#WWWWW#W..", ".WW#WWWWWWW#WWWWc.", ".cWWWW#WWWWWWW#cd."]],
			],
		},
		"shut": {"down": [[10, 13, ["DcbcD.DcbcD", "#bbb#.#bbb#", "D###D.D###D"]]]},
	},
	"fafnyr": {
		"ramps": FAFNYR,
		"map": FAFNYR_MAP,
		"stuff": {"c": "scale", "m": "hair"}, "shines": "h",
		"heads": DRAGON_HEADS,
		"within": true, "key": {"e": "h7", "E": "h6", "f": "h5", "F": "h3", "g": "h2", "C": "c6", "d": "c2", "D": "c1", "M": "m7", "m": "m5"},
		"over": {
			"down": [
				[37, 63, ["###.....", "#Ee##...", "##EeE#..", ".##fEe#.", "...###.."]], [51, 63, [".....###", "...##eE#", "..#EeE##", ".#eEf##.", "..###..."]],
				[42, 72, ["#F#", "#f#", ".#."]], [51, 72, ["#F#", "#f#", ".#."]],
				[42, 78, ["M..M....M..M", "M..M....M..M", "m..m....m..m"]],
			],
			"right": [
				[72, 46, ["###.....", "#EeE##..", "##EeeE#.", "..##fE##", "....###."]],
				[89, 50, ["#F#", "#f#", ".##"]],
				[78, 58, ["M..M..M.M", "M..M..M.M", "m......m."]],
			],
		},
	},
	# In the story's scenes, twice his kind's size.
	"fafnyr_2": {
		"ramps": FAFNYR,
		"map": FAFNYR_MAP,
		"stuff": {"c": "scale", "m": "hair"}, "shines": "h", "heads": DRAGON_HEADS,
		"within": true, "key": {"e": "h7", "E": "h6", "f": "h5", "F": "h3", "M": "m7", "m": "m5"},
		"over": {
			"down": [
				[24, 42, ["##...", "#eE#.", ".#eE#", "..##."]], [35, 42, ["...##", ".#Ee#", "#Ee#.", ".##.."]],
				[28, 48, ["#F", "#f"]], [34, 48, ["F#", "f#"]],
				[28, 52, ["M.M..M.M", "m.M..M.m"]],
			],
			"right": [
				[48, 30, ["##....", "#eeE#.", ".##E##"]],
				[59, 33, ["#F", "#f"]],
				[52, 38, ["M.M.M.M", "m.M...m"]],
			],
		},
	},
}


## `id`'s look, the one drawn for `size` times its kind if there is; or none
## (a grown foe with no drawing of its own keeps its kind's colours).
static func of(id: String, size := 0) -> Dictionary:
	return LOOKS.get("%s_%d" % [id, size], LOOKS.get(id, {}))


## `id`'s look asleep: nothing of it shines, and its eyes are shut (`shut`,
## over the rest of it).
static func asleep(id: String) -> Dictionary:
	var look := of(id).duplicate()
	look["shines"] = ""
	look["over"] = (look["over"] as Dictionary).duplicate()
	for way: String in look.get("shut", {}):
		look["over"][way] += look["shut"][way]
	return look


## The marks a look makes on a frame facing `way`.
static func grow(look: Dictionary, pen: GrownPen, way: String) -> void:
	for mark: Array in look.get("grow", []):
		if String(mark[0]) != "" and not way in String(mark[0]).split(" "):
			continue
		var given := mark.slice(2)
		if mark[1] == "seams":
			given.append(look["key"])
		pen.callv(mark[1], given)

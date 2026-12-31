class_name WorldTiles
## areas: town rooms travel +town-age*
## Tile tables: the tile ids a map file may use (test_map_files refuses any
## other) and which the hero walks on. Map files hold tile ids, never
## characters (the sketches' keys name them).

## Tile id -> walkable: PunyTerrain, HouseArt, PropsLayer and DungeonLayer
## draw them; this only says what the hero may walk on.
const TILE_INFO := {
	"grass": true, "forest": true, "mountain": false, "water": false, "path": true,
	"sand": true, "bridge": true, "marsh": true, "ash": true, "crops": true,
	"trophy_shelf": false, "garden": false, "wall": false, "floor": true,
	"roof": false, "roof_slate": false, "roof_thatch": false, "roof_awning": false, "roof_moss": false,
	"roof_blue": false, "roof_crimson": false, "roof_teal": false,
	"sign_goods": false, "sign_smith": false, "sign_potion": false, "sign_inn": false,
	"fence": false, "flowers": true, "barrel": false, "crate": false, "well": false,
	"lamp": false, "anvil": false, "forge": false, "shelf": false, "cauldron": false,
	"counter": false, "bed": false, "hearth": false, "door": true, "door_shut": false,
	"cave": true, "shrine": true,
	# The smithy's forge, a bed of coals in a stone kerb (PIX-402).
	"coals": false,
	# The bigger Reach (PIX-164): the coast's shallows and sea, its docks;
	# snow and walkable ice on the pass; cobbled stone in the mines and the
	# castle.
	"shore": false, "sea": false, "deep_sea": false, "dock": true,
	"snow": true, "ice": true, "stone": true,
	# A stairwell cut in a room's floor (PIX-256): the way down to the
	# cellar under a house, walked onto.
	"stairwell": true,
	# A region dungeon's floors (PIX-255): a wreck's beams, the sea's
	# boulders, and the shortcut's door in the rock while it's sealed; the
	# shafts' ore cage's winch.
	"wreck": false, "rock": false, "sealed": false, "winch": false,
	# The Greyhold cellars' (PIX-255): a stone knight over a grave, and
	# iron grilles.
	"statue": false, "grille": false,
	# The dark under the shafts' chain bridge (Chasm).
	"chasm": false,
	# The dungeons' ideas to play with: the ice cave's black ice, slid on
	# (BlackIce); the sea cave's channels, shut at high tide, and where a raft
	# floats across one at high tide (Tide), over the `sea`; the mine's rails,
	# where a cart stands on one, and rocks fallen on one (MineCarts); the
	# Greyhold cellars' watch bells (WatchBells).
	"glaze": true, "ford": true, "raft": true, "track": true, "cart": true, "rubble": true, "bell": false,
	# The slope down from the glass hall (SledgeRun): snow that holds a
	# sledge back, a jump over a crevasse, a column of ice that breaks, a
	# pine, and a gate's pole.
	"powder": true, "ramp": true, "ice_column": false, "pine": false, "ski_pole": true,
}

## Terrain the Puny World ground draws (PunyTerrain, PIX-130).
const GROUND_TILES := {
	"grass": true, "forest": true, "path": true, "ash": true, "marsh": true,
	"sand": true, "crops": true, "water": true, "mountain": true,
	"bridge": true, "cave": true,
	"shore": true, "sea": true, "deep_sea": true, "dock": true, "snow": true, "ice": true, "stone": true,
}

static func is_walkable(tile: String) -> bool:
	return TILE_INFO.get(tile, false)

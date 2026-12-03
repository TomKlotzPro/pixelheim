// What stands over the hero turns see-through round them (PIX-429, PIX-430:
// the hero walked under the well's roof and into the west garden's grove and
// was lost there). Trees, props of tiles (the roofed well, stalls) and the
// mire's reeds are y-sorted on their foot, so a hero north of a foot is
// drawn under all of it: there, and only there, an oval about the hero's
// body lets them show through, the art pixel a step, and the same about the
// four nearest foes hunting them or showing their level (PIX-601: of two
// trolls at the hero's side only the nearest's was opened, and the other
// was a red bar over the crowns), so a fight under the trees can be read. `foot` is
// the y the piece is sorted on, in the canvas: its sprite's own origin
// (MapLayer.see_through puts it there). A swaying bush's sprite stands at its
// cell's top, 16 px over the root it sorts on, so beside one the hero can
// lose a few pixels to it: never the hero whole (test_hero_seen).
// world.gd sets `hero_at` each frame, world_foes.gd `foes_at` (the nearest
// two, xy and zw) and `foes_after` (the next two): their feet, as they are
// sorted; far off when there is no one to see.

global uniform vec2 hero_at;
global uniform vec4 foes_at;
global uniform vec4 foes_after;

// What is left of the piece in the middle of the oval: little, as in a
// thicket two or three crowns stand over the hero at once.
const float SEE_THROUGH_LEFT = 0.1;
// The oval's half width and height, in art pixels, and how far its middle
// stands above the feet: the hero's figure (14 px square, its feet 2 px
// below their place) and a hand round it.
const vec2 SEE_THROUGH_REACH = vec2(13.0, 16.0);
const float SEE_THROUGH_RISE = 5.0;
// Over these few pixels below the feet a foot's piece comes to draw over them.
const float SEE_THROUGH_EASE = 4.0;

float see_through_round(vec2 pixel, float foot, vec2 who) {
	float over = clamp((foot - who.y) / SEE_THROUGH_EASE, 0.0, 1.0);
	vec2 off = (floor(pixel) + 0.5 - who + vec2(0.0, SEE_THROUGH_RISE)) / SEE_THROUGH_REACH;
	return over * (1.0 - smoothstep(0.55, 1.0, length(off)));
}

// The share of the piece's pixel at `pixel` (canvas pixels) left drawn.
float see_through(vec2 pixel, float foot) {
	float open = max(see_through_round(pixel, foot, hero_at), max(see_through_round(pixel, foot, foes_at.xy), see_through_round(pixel, foot, foes_at.zw)));
	open = max(open, max(see_through_round(pixel, foot, foes_after.xy), see_through_round(pixel, foot, foes_after.zw)));
	return 1.0 - open * (1.0 - SEE_THROUGH_LEFT);
}

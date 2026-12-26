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

// What is left of the piece in the middle of the oval: nothing (PIX-605: a
// tenth of each, and in the Deepwood six crowns and more stand over one
// figure, so half of it showed in its middle and a fifth at its edges: a
// fight there was two faint shapes in a small hole).
const float SEE_THROUGH_LEFT = 0.0;
// The oval's half width and height, in art pixels, and how far its middle
// stands above the feet: the hero's figure (17 px wide and 26 high, its feet
// 4 px below their place) and a hand round it.
const vec2 SEE_THROUGH_REACH = vec2(20.0, 28.0);
const float SEE_THROUGH_RISE = 9.0;
// The share of the oval, from its middle, drawn clear: the whole figure
// stands in it (test_hero_seen), and the piece comes back from there out
// to the oval's edge.
const float SEE_THROUGH_WHOLE = 0.7;
// Over these few pixels below the feet a foot's piece comes to draw over them.
const float SEE_THROUGH_EASE = 4.0;

float see_through_round(vec2 pixel, float foot, vec2 who) {
	float over = clamp((foot - who.y) / SEE_THROUGH_EASE, 0.0, 1.0);
	vec2 off = (floor(pixel) + 0.5 - who + vec2(0.0, SEE_THROUGH_RISE)) / SEE_THROUGH_REACH;
	return over * (1.0 - smoothstep(SEE_THROUGH_WHOLE, 1.0, length(off)));
}

// The share of the piece's pixel at `pixel` (canvas pixels) left drawn.
float see_through(vec2 pixel, float foot) {
	float open = max(see_through_round(pixel, foot, hero_at), max(see_through_round(pixel, foot, foes_at.xy), see_through_round(pixel, foot, foes_at.zw)));
	open = max(open, max(see_through_round(pixel, foot, foes_after.xy), see_through_round(pixel, foot, foes_after.zw)));
	return 1.0 - open * (1.0 - SEE_THROUGH_LEFT);
}

// A great foe opens round the hero alone (Rimefang: they vanished behind it,
// level with it or north), this share of its body gone there, never all of
// it: it is there, and it is the one to strike. Level with it the hero is
// under it too: it opens this many pixels early. `foot`: where it stands.
const float BODY_OPENS = 0.85;
const float BODY_LEVEL = 4.0;

float body_left(vec2 pixel, float foot) {
	return 1.0 - BODY_OPENS * see_through_round(pixel, foot + BODY_LEVEL, hero_at);
}

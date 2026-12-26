shader_type canvas_item;
render_mode unshaded;
// What glows in cloth at night, its lamp behind it (a tent's, TentArt): it
// moves as the cloth it lies on does (sway.gdshaderinc), untouched by the dark,
// and leaves who stands behind it to the cloth to show.

#define SWAY_SHINES
#include "res://shaders/sway.gdshaderinc"

shader_type canvas_item;
// The ridge's tile under the snow (PIX-664, Neighbours, Seam.RIDGE_SNOWY):
// drawn over the green one, a cell at a time, where the snow off a snowfield
// lies (PunyTerrain.snow_mask), as the pads' woods turn snowy there, so the
// far ridge past the Frostgate's pad is no green and autumn wood under its
// falling snow. Nothing is toned here: a cell shows one tile or the other.

#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/plain_light.gdshaderinc"

uniform sampler2D snow_mask : filter_nearest, repeat_disable;
// Where the mask's first cell begins in the sprite (its own pixels), and how
// many cells the mask holds.
uniform vec2 mask_at;
uniform vec2 mask_cells = vec2(1.0);

const float CELL = 16.0;

varying vec2 at;

void vertex() {
	at = VERTEX;
}

void fragment() {
	vec2 cell = floor((at - mask_at) / CELL);
	if (any(lessThan(cell, vec2(0.0))) || any(greaterThanEqual(cell, mask_cells))
			|| texture(snow_mask, (cell + 0.5) / mask_cells).a < 0.5) {
		discard;
	}
}

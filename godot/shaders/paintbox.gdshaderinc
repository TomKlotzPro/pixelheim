// The world's paintbox (tools/hand/kit.py) for the ground's shaders: written by tools/hand/water.py, never by hand.
// Each ramp from dark to light, display colours.
#ifndef PAINTBOX
#define PAINTBOX
const vec3 INK_WATER[6] = vec3[6](
	vec3(0.106, 0.184, 0.341),
	vec3(0.122, 0.314, 0.471),
	vec3(0.165, 0.478, 0.573),
	vec3(0.275, 0.647, 0.643),
	vec3(0.502, 0.804, 0.714),
	vec3(0.776, 0.937, 0.816));
const vec3 INK_FEN[6] = vec3[6](
	vec3(0.094, 0.173, 0.227),
	vec3(0.129, 0.239, 0.235),
	vec3(0.192, 0.329, 0.247),
	vec3(0.298, 0.435, 0.286),
	vec3(0.490, 0.580, 0.341),
	vec3(0.725, 0.769, 0.494));
const vec3 INK_ICE[6] = vec3[6](
	vec3(0.184, 0.290, 0.486),
	vec3(0.310, 0.490, 0.690),
	vec3(0.518, 0.698, 0.831),
	vec3(0.706, 0.847, 0.910),
	vec3(0.863, 0.941, 0.957),
	vec3(0.984, 1.000, 1.000));
const vec3 INK_EARTH[7] = vec3[7](
	vec3(0.290, 0.200, 0.314),
	vec3(0.455, 0.314, 0.373),
	vec3(0.592, 0.420, 0.424),
	vec3(0.729, 0.553, 0.482),
	vec3(0.855, 0.690, 0.549),
	vec3(0.929, 0.800, 0.631),
	vec3(0.976, 0.898, 0.749));
const vec3 INK_GRASS[6] = vec3[6](
	vec3(0.176, 0.427, 0.314),
	vec3(0.263, 0.541, 0.298),
	vec3(0.384, 0.639, 0.290),
	vec3(0.518, 0.725, 0.294),
	vec3(0.663, 0.808, 0.333),
	vec3(0.875, 0.910, 0.541));
const vec3 INK_STONE[6] = vec3[6](
	vec3(0.231, 0.212, 0.337),
	vec3(0.353, 0.337, 0.471),
	vec3(0.498, 0.490, 0.596),
	vec3(0.651, 0.647, 0.698),
	vec3(0.796, 0.784, 0.769),
	vec3(0.922, 0.902, 0.847));
const vec3 INK_PLASTER[6] = vec3[6](
	vec3(0.420, 0.353, 0.490),
	vec3(0.604, 0.525, 0.627),
	vec3(0.784, 0.698, 0.690),
	vec3(0.910, 0.835, 0.733),
	vec3(0.973, 0.925, 0.816),
	vec3(1.000, 0.984, 0.925));
const vec3 INK_PETAL[5] = vec3[5](
	vec3(0.416, 0.247, 0.431),
	vec3(0.678, 0.416, 0.580),
	vec3(0.886, 0.604, 0.706),
	vec3(0.973, 0.784, 0.808),
	vec3(1.000, 0.945, 0.918));
const vec3 INK_FLAME[5] = vec3[5](
	vec3(0.659, 0.251, 0.180),
	vec3(0.918, 0.478, 0.180),
	vec3(0.984, 0.706, 0.251),
	vec3(1.000, 0.878, 0.478),
	vec3(1.000, 0.984, 0.847));
const vec3 INK_SAND[6] = vec3[6](
	vec3(0.490, 0.361, 0.376),
	vec3(0.678, 0.525, 0.443),
	vec3(0.812, 0.651, 0.478),
	vec3(0.906, 0.780, 0.561),
	vec3(0.953, 0.863, 0.667),
	vec3(0.992, 0.945, 0.812));
// What the ground's plan (assets/world/ground.png) tells each ground by.
const vec3 PLAN_GRASS = vec3(0.518, 0.725, 0.294);
const vec3 PLAN_DIRT = vec3(0.788, 0.627, 0.341);
const vec3 PLAN_SAND = vec3(0.906, 0.780, 0.561);
#endif

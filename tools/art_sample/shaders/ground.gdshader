shader_type spatial;
render_mode specular_disabled;
#include "world.gdshaderinc"
// 地面：草、土、鋪石、岩石四張貼圖。混合邊界先吸附到像素格再判斷，所以交界是一格一格的，不會糊。
uniform sampler2D t_grass : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D t_dirt : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D t_cobble : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D t_rock : source_color, filter_nearest_mipmap, repeat_enable;
uniform bool plain = false;
varying vec3 wp;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 uv = wp.xz;
	vec2 q = (floor(uv * texels_per_m) + 0.5) / texels_per_m;
	float n = vnoise(q * 1.7) * 0.6 + vnoise(q * 6.0) * 0.3 + hash(q * 31.0) * 0.1;
	float road = abs(q.y - 1.4 * sin((q.x + 6.0) * 0.13));
	float river = abs(q.x + 6.0 - 1.6 * sin(q.y * 0.16));
	vec3 grass = texture(t_grass, uv / 4.0).rgb;
	// 大塊明暗變化，避免一片同樣的綠
	float patch_n = vnoise(q * 0.22 + 5.0);
	grass *= patch_n > 0.62 ? vec3(1.12, 1.10, 0.92) : (patch_n < 0.34 ? vec3(0.84, 0.90, 0.92) : vec3(1.0));
	vec3 c = grass;
	if (!plain && road < 2.6 + n * 1.3 - 0.4) { c = texture(t_dirt, uv / 4.0).rgb; }
	if (!plain && road < 1.0 + n * 1.0 && n < 0.62) { c = texture(t_cobble, uv / 4.0).rgb; }
	if (vnoise(q * 0.5 + 40.0) + n * 0.35 > 1.06) { c = texture(t_dirt, uv / 4.0).rgb; }
	if (river < 3.5 + n * 0.8) { c = texture(t_dirt, uv / 4.0).rgb * 0.92; }
	if (river < 3.1 + n * 0.5) { c = texture(t_rock, uv / 4.0).rgb; }
	if (river < 2.55) { c *= 0.72; }
	ALBEDO = c;
	ROUGHNESS = 1.0;
	LIGHT_VERTEX = VERTEX + snap_offset(uv, VERTEX) + NORMAL * 0.03;
}

shader_type spatial;
render_mode specular_disabled;
// 新美術的平原地面：草、土、岩石三張貼圖（4 公尺一張）。交界先吸附到像素格再判斷，所以是一格一格的，不會糊
#include "res://shaders/hd_snap.gdshaderinc"
uniform sampler2D t_grass : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D t_dirt : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D t_rock : source_color, filter_nearest_mipmap, repeat_enable;
varying vec3 wp;
varying float slope;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	slope = 1.0 - NORMAL.y;
}
void fragment() {
	vec2 uv = wp.xz;
	vec2 q = (floor(uv * TEXELS) + 0.5) / TEXELS;
	float n = vnoise(q * 1.7) * 0.6 + vnoise(q * 6.0) * 0.3 + hash(q * 31.0) * 0.1;
	vec3 dirt = texture(t_dirt, uv / 4.0).rgb;
	vec3 c = texture(t_grass, uv / 4.0).rgb;
	// 大塊明暗與色調變化，避免一片同樣的綠
	float pn = vnoise(q * 0.22 + 5.0);
	c *= pn > 0.62 ? vec3(1.12, 1.10, 0.92) : (pn < 0.34 ? vec3(0.84, 0.90, 0.92) : vec3(1.0));
	float big = vnoise(q * 0.035 + 11.0);
	c *= big > 0.60 ? vec3(1.10, 1.02, 0.86) : (big < 0.36 ? vec3(0.90, 0.95, 0.96) : vec3(1.0));
	// 零星裸土、中央土路（跟 BattleTerrain 的路同一條線）、陡坡露土與岩石
	if (vnoise(q * 0.5 + 40.0) + n * 0.35 > 1.06) { c = dirt; }
	float road = abs(q.y + q.x * 0.15);
	if (road < 1.7 + n * 1.3) { c = dirt * (abs(road - 0.95) < 0.22 + n * 0.12 ? 0.84 : 1.0); }
	if (slope > 0.10 + n * 0.10) { c = dirt; }
	if (slope > 0.22 + n * 0.16) { c = texture(t_rock, uv / 4.0).rgb; }
	ALBEDO = c;
	ROUGHNESS = 1.0;
	LIGHT_VERTEX = VERTEX + snap_offset(uv, VERTEX) + NORMAL * 0.03;
}

shader_type spatial;
render_mode specular_disabled;
// 新美術的野戰地面：主地面、土、岩石（4 公尺一張），加上場地特有的林地、河灘、雪地（設定見 HdField.LOOKS）。交界先吸附到像素格再判斷，所以是一格一格的，不會糊
#include "res://shaders/hd_snap.gdshaderinc"
uniform sampler2D t_grass : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D t_dirt : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D t_rock : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D t_alt : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D t_bed : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D grove : filter_linear, repeat_disable;
uniform float size_m = 160.0;
uniform vec3 tint : source_color = vec3(1.0);
uniform vec3 dirt_tint : source_color = vec3(1.0);
uniform vec2 steep = vec2(0.10, 0.22);     // 坡度超過這兩個值露土、露岩
uniform bool road_on = true;
uniform vec2 road_at = vec2(0.15, 0.0);     // 土路的斜率、位移（BattleTerrain.road_line）
uniform int alt_mode = 0;                  // 1 = 林地（樹底下是腐葉土）、2 = 雪地
uniform float water_level = -1000.0;
uniform bool siege = false;                // 攻城戰：城內鋪石、城門前踩成泥地
#include "res://shaders/siege_ground.gdshaderinc"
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
	vec3 dirt = texture(t_dirt, uv / 4.0).rgb * dirt_tint;
	vec3 c = texture(t_grass, uv / 4.0).rgb * tint;
	bool snow = alt_mode == 2;
	// 大塊明暗與色調變化，避免一片同樣的綠
	float pn = vnoise(q * 0.22 + 5.0);
	if (!snow) { c *= pn > 0.62 ? vec3(1.12, 1.10, 0.92) : (pn < 0.34 ? vec3(0.84, 0.90, 0.92) : vec3(1.0)); }
	else if (pn < 0.36) { c *= vec3(0.90, 0.94, 0.99); }
	float big = vnoise(q * 0.035 + 11.0);
	if (!snow) { c *= big > 0.60 ? vec3(1.10, 1.02, 0.86) : (big < 0.36 ? vec3(0.90, 0.95, 0.96) : vec3(1.0)); }
	if (alt_mode == 1 && texture(grove, q / size_m + 0.5).r + (n - 0.5) * 0.16 > 0.55) { c = texture(t_alt, uv / 4.0).rgb; }
	// 零星裸土、中央土路（跟 BattleTerrain 的路同一條線）、陡坡露土與岩石
	if (vnoise(q * 0.5 + 40.0) + n * 0.35 > (snow ? 1.14 : 1.06)) { c = snow ? texture(t_alt, uv / 4.0).rgb : dirt; }
	float road = abs(q.y + q.x * road_at.x - road_at.y);
	// 雪地的路：踩實的雪，車轍露出泥土
	if (road_on && snow && road < 1.7 + n * 1.3) { c = abs(road - 0.95) < 0.20 + n * 0.34 ? dirt * 0.92 : c * vec3(0.86, 0.86, 0.90); }
	else if (road_on && road < 1.7 + n * 1.3) { c = dirt * (abs(road - 0.95) < 0.22 + n * 0.12 ? 0.84 : 1.0); }
	if (siege) {
		vec2 sg = siege_ground(q);
		if (sg.x > n * 0.7) { c = dirt * (sg.x > 0.8 ? 0.90 : 1.0); }
		if (sg.y > n * 0.8 + 0.1) { c = texture(t_alt, uv / 4.0).rgb * vec3(0.90, 0.85, 0.80); }
	}
	if (!snow && slope > steep.x + n * 0.10) { c = dirt; }
	if (slope > steep.y + n * 0.16) { c = texture(t_rock, uv / 4.0).rgb; }
	// 水邊：沙石灘，水線附近是濕的，再下去是河床
	float above = wp.y - water_level;
	if (siege && water_level > -999.0) {
		// 護城河：岸邊只有踩爛的泥土，城前的草地照舊
		if (above < 0.16 + n * 0.30) { c = dirt * (above < 0.02 + n * 0.10 ? 0.70 : 0.94); }
		if (above < -0.45 + n * 0.35) { c = texture(t_bed, uv / 4.0).rgb; }
	} else if (water_level > -999.0) {
		if (above < 0.25 + n * 0.55) { c = texture(t_alt, uv / 4.0).rgb * (above < 0.02 + n * 0.10 ? 0.72 : 1.0); }
		if (above < -0.45 + n * 0.35) { c = texture(t_bed, uv / 4.0).rgb; }
	}
	ALBEDO = c;
	ROUGHNESS = 1.0;
	LIGHT_VERTEX = VERTEX + snap_offset(uv, VERTEX) + NORMAL * 0.03;
}

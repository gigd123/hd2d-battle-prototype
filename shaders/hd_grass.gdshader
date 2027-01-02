shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, specular_disabled;
// 新美術的草叢與花：只在鏡頭附近一塊 area 公尺見方的範圍鋪滿，鏡頭移動時跑出範圍的草從另一邊補進來
// （同一個世界位置永遠是同一叢草，看不出在搬）。高度查地形高度圖。
uniform sampler2D tex : source_color, filter_nearest;
uniform sampler2D heights : filter_nearest, repeat_disable;
uniform float half_m = 80.0;         // 地圖半邊長
uniform float cell_m = 1.0;          // 高度圖一格幾公尺
uniform vec2 center = vec2(0.0);     // 鋪草範圍的中心
uniform float area = 70.0;
uniform bool road_on = true;
uniform vec2 road_at = vec2(0.15, 0.0);     // 同 hd_ground
uniform vec3 tint : source_color = vec3(1.0);
uniform float water_level = -1000.0;
uniform bool siege = false;
#include "res://shaders/siege_ground.gdshaderinc"
uniform bool paint_on = false;        // 據點實景：路、鋪石、田上不長草（見 TownTerrain）
uniform sampler2D paint : filter_linear, repeat_disable;
uniform float shore_m = 0.0;          // > 0：水邊的植物，只長在水面上下這個高度以內

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float height_at(vec2 p) {
	vec2 g = clamp((p + half_m) / cell_m, vec2(0.0), vec2(textureSize(heights, 0)) - 1.001);
	ivec2 i = ivec2(g);
	vec2 t = fract(g);
	return mix(mix(texelFetch(heights, i, 0).r, texelFetch(heights, i + ivec2(1, 0), 0).r, t.x),
		mix(texelFetch(heights, i + ivec2(0, 1), 0).r, texelFetch(heights, i + ivec2(1, 1), 0).r, t.x), t.y);
}
void vertex() {
	vec2 home = MODEL_MATRIX[3].xz;
	vec2 p = home + floor((center - home) / area + 0.5) * area;
	float s = length(MODEL_MATRIX[1].xyz);
	float rnd = hash(p);
	// 成群長，不要平均撒；路上、陡坡、地圖外不長
	bool gone = sin(p.x * 0.8 + 2.0 * sin(p.y * 0.5)) + rnd * 1.6 < 0.75 || (road_on && abs(p.y + p.x * road_at.x - road_at.y) < 2.6 + rnd * 1.2)
		|| max(abs(p.x), abs(p.y)) > half_m - 4.0;
	float h = height_at(p);
	if (siege) {
		vec2 sg = siege_ground(p);
		gone = gone || max(sg.x, sg.y) > rnd * 0.5 + 0.05 || (p.x > 7.0 && p.x < 13.0);
	}
	if (paint_on) {
		vec4 k = textureLod(paint, p / (half_m * 2.0) + 0.5, 0.0);
		gone = gone || max(max(k.r, k.g), max(k.b, k.a)) > 0.30 + rnd * 0.40;
	}
	gone = gone || (shore_m > 0.0 ? h - water_level > shore_m || h - water_level < -0.35 : h - water_level < 0.6);
	gone = gone || abs(height_at(p + vec2(1.0, 0.0)) - h) + abs(height_at(p + vec2(0.0, 1.0)) - h) > 0.6;
	// 範圍邊緣漸漸變矮，不會突然冒出來
	vec2 e = abs(p - center) / (area * 0.5);
	s *= gone ? 0.0 : 1.0 - smoothstep(0.82, 1.0, max(e.x, e.y));
	vec3 r = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z));
	vec3 w = vec3(p.x, h - 0.03, p.y) + (r * VERTEX.x + vec3(0.0, VERTEX.y, 0.0)) * s;
	w.x += floor(sin(TIME * 1.6 + p.x * 0.7 + p.y * 0.4) * 2.0 + 0.5) * 0.06 * VERTEX.y;
	VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	COLOR.rgb = tint * (0.88 + 0.24 * hash(p + 3.0));
}
void fragment() {
	vec4 t = texture(tex, UV);
	if (t.a < 0.5) { discard; }
	ALBEDO = t.rgb * COLOR.rgb;
	ROUGHNESS = 1.0;
	NORMAL = NORMAL;
	LIGHT_VERTEX = VERTEX + vec3(0.0, 0.0, 0.3);
}

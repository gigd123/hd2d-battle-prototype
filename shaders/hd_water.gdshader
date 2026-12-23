shader_type spatial;
render_mode cull_disabled, specular_disabled, depth_draw_opaque;
// 新美術的水面：顏色依水深分幾階（淺灘透明、深處偏暗），波紋與岸邊白沫都是一格一格的。水深查地形高度圖。
uniform sampler2D heights : filter_nearest, repeat_disable;
uniform float half_m = 80.0;
uniform float cell_m = 1.0;
uniform float water_level = -0.3;
uniform vec3 deep : source_color = vec3(0.09, 0.25, 0.32);
uniform vec3 mid : source_color = vec3(0.18, 0.44, 0.47);
uniform vec3 glint : source_color = vec3(0.86, 0.92, 0.84);
varying vec3 wp;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float height_at(vec2 p) {
	vec2 g = clamp((p + half_m) / cell_m, vec2(0.0), vec2(textureSize(heights, 0)) - 1.001);
	ivec2 i = ivec2(g);
	vec2 t = fract(g);
	return mix(mix(texelFetch(heights, i, 0).r, texelFetch(heights, i + ivec2(1, 0), 0).r, t.x),
		mix(texelFetch(heights, i + ivec2(0, 1), 0).r, texelFetch(heights, i + ivec2(1, 1), 0).r, t.x), t.y);
}
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec2 q = (floor(wp.xz * 16.0) + 0.5) / 16.0;
	float t = floor(TIME * 6.0) / 6.0;            // 波紋一格一格地動
	float depth = water_level - height_at(q);
	// 往 +Z 流；波紋橫向拉長
	float w = vnoise(vec2(q.x * 1.1, q.y * 2.6 - t * 1.5)) * 0.6 + vnoise(vec2(q.x * 2.7 + 9.0, q.y * 5.5 - t * 2.3)) * 0.4;
	float d = depth + (w - 0.5) * 0.22;
	vec3 c = d > 0.62 ? deep : (d > 0.32 ? mix(deep, mid, 0.55) : mid);
	ALPHA = d > 0.62 ? 0.90 : (d > 0.32 ? 0.76 : 0.55);
	if (w > 0.72) { c = mix(c, glint, 0.30); }
	if (w > 0.84) { c = glint; ALPHA = 0.9; }
	if (depth < 0.05 + w * 0.12) { c = glint; ALPHA = 0.75; }
	ALBEDO = c;
	ROUGHNESS = 1.0;
}

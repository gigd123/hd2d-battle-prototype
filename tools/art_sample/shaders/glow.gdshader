shader_type spatial;
// 火焰、火星、光點：面向鏡頭的像素發光片
render_mode skip_vertex_transform, unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never;
uniform int kind = 0;             // 0 火焰、1 光點
uniform float anim_time = 0.0;
uniform vec3 color : source_color = vec3(1.0, 0.55, 0.2);
uniform float power = 2.0;
varying float v_seed;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	v_seed = fract(o.x * 3.17 + o.z * 1.73);
	float s = length(MODEL_MATRIX[0].xyz);
	if (kind == 1) {
		o += vec3(sin(anim_time * 0.5 + v_seed * 40.0), sin(anim_time * 0.37 + v_seed * 70.0) * 0.6, cos(anim_time * 0.43 + v_seed * 20.0)) * 0.5;
	}
	VERTEX = (VIEW_MATRIX * vec4(o + (INV_VIEW_MATRIX[0].xyz * VERTEX.x + INV_VIEW_MATRIX[1].xyz * VERTEX.y) * s, 1.0)).xyz;
}
void fragment() {
	float a = 1.0;
	if (kind == 0) {
		vec2 g = floor(UV * 12.0) / 12.0 + 0.04;
		float t = floor(anim_time * 10.0);
		float y = 1.0 - g.y;
		float w = 0.34 * (1.0 - y) + 0.10 + (hash(vec2(floor(y * 6.0), t + v_seed * 99.0)) - 0.5) * 0.22 * y;
		float d = abs(g.x - 0.5);
		a = d < w && y < 0.95 ? 1.0 : 0.0;
		ALBEDO = (d < w * 0.5 && y < 0.6 ? vec3(1.0, 0.85, 0.45) : color) * power;
	} else {
		a = 0.4 + 0.6 * step(0.35, fract(v_seed * 13.0 + anim_time * 0.3));
		ALBEDO = color * power;
	}
	ALPHA = a;
}

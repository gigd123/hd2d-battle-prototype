shader_type spatial;
// 按住 Tab 的敵我標記（BattleFlags）：我方 = 倒三角形、敵方 = 菱形，顏色之外形狀也不同。
// COLOR = (陣營色, 1 = 敵方)；INSTANCE_CUSTOM.x = 離地幾公尺。遠的時候維持最小的畫面大小。
render_mode unshaded, skip_vertex_transform, cull_disabled, shadows_disabled;
uniform bool full_billboard = false;
uniform float pitch_comp = 0.85;
uniform float size_m = 0.36;
uniform float min_angle = 0.011;     // 每公尺距離至少多大
#include "res://shaders/upright.gdshaderinc"
varying flat float v_enemy;

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	vec3 axis = full_billboard ? INV_VIEW_MATRIX[1].xyz : upright_axis(origin - INV_VIEW_MATRIX[3].xyz, INV_VIEW_MATRIX[1].xyz, pitch_comp);
	vec3 p = (VIEW_MATRIX * vec4(origin + axis * INSTANCE_CUSTOM.x, 1.0)).xyz;
	float d = length(p);
	float s = max(size_m, d * min_angle);
	p.xy += vec2(UV.x - 0.5, 1.0 - UV.y) * s;
	VERTEX = p * max(d - 0.9, d * 0.5) / d;
	v_enemy = COLOR.a;
}

void fragment() {
	vec2 q = floor(UV * 11.0) - vec2(5.0, 0.0);          // 11×11 格的像素圖案
	float a = abs(q.x);
	float inside = v_enemy > 0.5 ? 5.0 - abs(q.y - 5.0) - a : 5.0 - ceil(max(q.y - 1.0, 0.0) * 0.6) - a;
	if (inside < 0.0 || (v_enemy < 0.5 && q.y > 9.0)) { discard; }
	bool edge = inside < 1.0 || (v_enemy < 0.5 && q.y < 1.0);
	ALBEDO = edge ? vec3(0.01) : pow(COLOR.rgb, vec3(2.2));
}

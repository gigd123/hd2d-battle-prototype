shader_type spatial;
// 小隊旗與指揮官大旗（BattleFlags）：直立紙片，跟士兵同一套「上」方向與深度，旗面一欄一欄像素地飄。
// INSTANCE_CUSTOM = (圖集第幾格, 1 = 旗面朝左, 飄動相位, 旗桿底離地幾公尺)
render_mode skip_vertex_transform, cull_disabled, specular_disabled;
uniform sampler2D atlas : source_color, filter_nearest;
uniform vec2 cell = vec2(48.0, 88.0);
uniform float pole_x = 4.0;          // 旗桿在格子裡的第幾欄
uniform float pixel_size = 0.03125;
uniform bool full_billboard = false;
uniform float pitch_comp = 0.85;
uniform float depth_pull = 0.6;      // 與 hd_unit 相同，旗才不會永遠在人的後面
uniform bool lit = true;
#include "res://shaders/upright.gdshaderinc"
#include "res://shaders/aged.gdshaderinc"
global uniform bool hd_lit;
varying flat vec2 v_cell;            // (第幾格, 飄動相位)

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	v_cell = INSTANCE_CUSTOM.xz;
	vec2 v = vec2(UV.x * cell.x - pole_x - 1.0, (1.0 - UV.y) * cell.y) * pixel_size;
	v.x = INSTANCE_CUSTOM.y > 0.5 ? -v.x : v.x;
	v.y += INSTANCE_CUSTOM.w;
	vec3 right = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z));
	vec3 axis = upright_axis(origin - INV_VIEW_MATRIX[3].xyz, INV_VIEW_MATRIX[1].xyz, pitch_comp);
	vec3 world = full_billboard ? origin + INV_VIEW_MATRIX[0].xyz * v.x + INV_VIEW_MATRIX[1].xyz * v.y : origin + right * v.x + axis * v.y;
	VERTEX = (VIEW_MATRIX * vec4(world, 1.0)).xyz;
	float d = max(length((VIEW_MATRIX * vec4(origin, 1.0)).xyz), 0.001);
	VERTEX *= max(d - depth_pull, d * 0.5) / d;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	vec2 q = floor(UV * cell);
	float k = max(q.x - pole_x - 2.0, 0.0) / cell.x;     // 離旗桿越遠飄得越多
	float w = k * 9.0 - TIME * 4.0 + v_cell.y;
	q.y += floor(sin(w) * min(k * 5.0, 1.0) * 2.0 + 0.5);
	if (q.y < 0.0 || q.y >= cell.y) { discard; }
	vec4 t = texelFetch(atlas, ivec2(q + vec2(v_cell.x * cell.x, 0.0)), 0);
	if (t.a < 0.5) { discard; }
	vec3 c = t.rgb * (k > 0.0 ? (cos(w) > 0.35 ? 1.1 : (cos(w) < -0.35 ? 0.82 : 0.97)) : 1.0);
	if (lit) { c = aged(c, 9.0, q); }
	if (lit && hd_lit) {
		ALBEDO = c;
		LIGHT_VERTEX = VERTEX + (VIEW_MATRIX * vec4(0.0, 0.25, 0.0, 0.0)).xyz + vec3(0.0, 0.0, 0.7);
	} else {
		ALBEDO = vec3(0.0);
		EMISSION = c * 0.95;
	}
	ROUGHNESS = 1.0;
}

void light() {
	// 旗面薄、會透光：不分正反面，只分有沒有照到太陽
	DIFFUSE_LIGHT += 0.8 * ATTENUATION * LIGHT_COLOR / PI;
}

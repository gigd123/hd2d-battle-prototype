shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, specular_disabled;
// 新美術的樹冠：很多張面向鏡頭的葉子貼片。頂點位置 = 貼片中心，UV2 = 貼片四角的位移（公尺），
// 法線 = 從樹冠中心往外，整棵樹才有圓潤的受光面與背光面。
#include "res://shaders/occlusion.gdshaderinc"
uniform sampler2D tex : source_color, filter_nearest;
uniform vec3 tint : source_color = vec3(1.0);

void vertex() {
	vec3 o = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float s = length(MODEL_MATRIX[1].xyz);
	vec3 w = o + (INV_VIEW_MATRIX[0].xyz * UV2.x + INV_VIEW_MATRIX[1].xyz * UV2.y) * s;
	w.x += floor(sin(TIME * 1.6 + o.x * 0.7 + o.z * 0.4) * 2.0 + 0.5) * 0.025;     // 一格一格地搖
	VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
	NORMAL = normalize((VIEW_MATRIX * vec4(mat3(MODEL_MATRIX) * NORMAL, 0.0)).xyz);
}
void fragment() {
	vec4 t = texture(tex, UV);
	if (t.a < 0.5 || (!IN_SHADOW_PASS && occluded(VERTEX, VIEW_MATRIX, FRAGCOORD.xy))) {
		discard;
	}
	ALBEDO = t.rgb * COLOR.rgb * tint;
	ROUGHNESS = 1.0;
	NORMAL = NORMAL;
	BACKLIGHT = t.rgb * 0.35;
	LIGHT_VERTEX = VERTEX + vec3(0.0, 0.0, 0.5);
}

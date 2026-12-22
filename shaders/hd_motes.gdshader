shader_type spatial;
// 空中的光點（電影感光影）或雪花（雪地）：跟著鏡頭附近一塊範圍飄（做法同 hd_grass）
render_mode skip_vertex_transform, unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never;
uniform vec3 center = vec3(0.0);
uniform float area = 34.0;
uniform bool snow = false;
varying float v_seed;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	v_seed = fract(o.x * 3.17 + o.z * 1.73);
	o.xz += floor((center.xz - o.xz) / area + 0.5) * area;
	if (snow) {
		o.y = mod(o.y - TIME * (0.9 + v_seed * 0.7), 12.0) - 1.0;
	}
	o.y += center.y;
	o += vec3(sin(TIME * 0.5 + v_seed * 40.0), sin(TIME * 0.37 + v_seed * 70.0) * 0.6, cos(TIME * 0.43 + v_seed * 20.0)) * 0.5;
	VERTEX = (VIEW_MATRIX * vec4(o + (INV_VIEW_MATRIX[0].xyz * VERTEX.x + INV_VIEW_MATRIX[1].xyz * VERTEX.y) * 0.045, 1.0)).xyz;
}
void fragment() {
	ALBEDO = snow ? vec3(0.55, 0.58, 0.64) : vec3(1.2, 0.77, 0.26);
	ALPHA = 0.4 + 0.6 * step(0.35, fract(v_seed * 13.0 + TIME * 0.3));
}

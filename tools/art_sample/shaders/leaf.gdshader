shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, specular_disabled;
// 樹葉／草叢貼片。樹葉的法線從樹冠中心往外（INSTANCE_CUSTOM.xyz），整棵樹才有圓潤的受光面與背光面。
uniform sampler2D tex : source_color, filter_nearest;
uniform float anim_time = 0.0;
uniform float sway = 0.05;
uniform bool billboard = false;
varying vec3 v_col;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	vec3 n = vec3(0.0, 1.0, 0.0);
	float s = length(MODEL_MATRIX[0].xyz);
	vec3 w;
	if (billboard) {
		n = normalize(o - INSTANCE_CUSTOM.xyz + vec3(0.0, 0.25, 0.0));
		w = o + (INV_VIEW_MATRIX[0].xyz * VERTEX.x + INV_VIEW_MATRIX[1].xyz * VERTEX.y) * s;
	} else {
		vec3 r = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z));
		w = o + (r * VERTEX.x + vec3(0.0, VERTEX.y, 0.0)) * s;
	}
	float a = floor(sin(anim_time * 1.6 + o.x * 0.7 + o.z * 0.4) * 2.0 + 0.5) * 0.5;
	w.x += a * sway * (billboard ? 1.0 : VERTEX.y);
	VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	v_col = COLOR.rgb;
}
void fragment() {
	vec4 t = texture(tex, UV);
	if (t.a < 0.5) { discard; }
	ALBEDO = t.rgb * v_col;
	ROUGHNESS = 1.0;
	NORMAL = NORMAL;
	BACKLIGHT = billboard ? t.rgb * 0.35 : vec3(0.0);
	LIGHT_VERTEX = VERTEX + vec3(0.0, 0.0, 0.5);
}

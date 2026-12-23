shader_type spatial;
render_mode cull_disabled, specular_disabled;
// 城旗：灰階貼圖乘上守方顏色，透明度 191 的像素是金色圖案不染色；下半截一格一格地飄
uniform sampler2D tex : source_color, filter_nearest;
uniform vec3 team : source_color = vec3(0.84, 0.20, 0.18);

void vertex() {
	float k = UV.y * UV.y;
	VERTEX.z += (floor(sin(TIME * 2.2 + UV.y * 4.0 + MODEL_MATRIX[3].z) * 2.0 + 0.5) * 0.05 + 0.12) * k;
}
void fragment() {
	vec4 t = texture(tex, UV);
	if (t.a < 0.5) { discard; }
	ALBEDO = t.a < 0.9 ? t.rgb : t.rgb * team * 1.4;
	ROUGHNESS = 1.0;
}

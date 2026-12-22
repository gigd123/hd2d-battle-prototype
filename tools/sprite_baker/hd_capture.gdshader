shader_type spatial;
// 新美術烘焙用：同一個零件畫三種資料。mask.b = 1 的是遮擋物（只用來把被擋住的部分挖掉）
render_mode unshaded, cull_disabled;
uniform vec4 albedo : source_color;
uniform int mode = 0;             // 0 顏色、1 法線＋深度、2 遮罩（R 陣營色、G 金屬、B 遮擋物）
uniform vec3 mask;
vec3 lin(vec3 c) { return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), c)); }
void fragment() {
	vec3 n = normalize(NORMAL);
	if (mode == 0) {
		// 只烤一點點「由上往下」的固定明暗，真正的光影交給遊戲裡的燈
		vec3 wn = normalize((INV_VIEW_MATRIX * vec4(n, 0.0)).xyz);
		float k = wn.y * 0.65 + n.x * -0.25 + n.z * 0.25;
		ALBEDO = albedo.rgb * (k > 0.42 ? vec3(1.12) : (k > -0.12 ? vec3(0.86) : vec3(0.56, 0.54, 0.66)));
	} else if (mode == 1) {
		ALBEDO = lin(vec3(n.xy * 0.5 + 0.5, clamp((-VERTEX.z - 36.0) / 8.0, 0.0, 1.0)));
	} else {
		ALBEDO = lin(mask);
	}
}

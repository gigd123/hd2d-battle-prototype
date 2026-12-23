shader_type spatial;
// 樣張人物：一個兵種一個 MultiMesh（跟正式遊戲同一種畫法），方向、動作幀都在 GPU 上算。
// 實例顏色 = 陣營色，a = 面向（0～1 = 一圈）；INSTANCE_CUSTOM = (起始列, 幀數, 每秒幀數, 相位)
render_mode skip_vertex_transform, cull_disabled;
uniform sampler2D atlas : source_color, filter_nearest;
uniform sampler2D normals : filter_nearest;
uniform vec2 grid = vec2(8.0, 1.0);
uniform vec2 quad = vec2(3.0);
uniform float below = 0.5;
uniform float anim_time = 0.0;
uniform bool lit = true;          // 關 = 不吃場景燈光（現在遊戲的做法）
uniform float saturation = 1.0;
uniform vec3 tint : source_color = vec3(1.0);
varying vec3 v_team;

void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	vec3 cz = MAIN_CAM_INV_VIEW_MATRIX[2].xyz;
	bool shadow = distance(cz, INV_VIEW_MATRIX[2].xyz) > 0.001;
	vec3 r = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z));
	float cp = max(length(cz.xz), 0.5);
	float k = shadow ? 1.12 : 1.0 / cp;
	float y = (UV.y - 1.0) * -quad.y - below;
	vec3 w = o + r * ((UV.x - 0.5) * quad.x) + vec3(0.0, y * k, 0.0);
	VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
	if (!shadow) {
		// 往鏡頭拉近一點點（畫面上位置大小不變），前腳才不會插進地面
		float d = length(VERTEX);
		VERTEX *= (d - 0.6) / d;
	}
	NORMAL = vec3(0.0, 0.0, 1.0);
	float yaw = COLOR.a * TAU - atan(cz.x, cz.z);
	float col = mod(round(yaw / (TAU / 8.0)) + 16.0, 8.0);
	float f = floor(mod(anim_time * INSTANCE_CUSTOM.z + INSTANCE_CUSTOM.w * INSTANCE_CUSTOM.y, INSTANCE_CUSTOM.y));
	UV = (vec2(col, INSTANCE_CUSTOM.x + f) + UV) / grid;
	v_team = pow(COLOR.rgb, vec3(2.2));
}

void fragment() {
	vec4 t = texture(atlas, UV);
	if (t.a < 0.5) { discard; }
	vec3 c = t.a < 0.9 ? t.rgb * v_team : t.rgb;
	c = mix(vec3(dot(c, vec3(0.3, 0.59, 0.11))), c, saturation) * tint;
	vec3 n = texture(normals, UV).rgb;
	if (lit) {
		ALBEDO = c;
		vec2 xy = n.rg * 2.0 - 1.0;
		NORMAL = normalize(vec3(xy, sqrt(max(0.05, 1.0 - dot(xy, xy)))));
		METALLIC = 0.0;
		ROUGHNESS = mix(1.0, 0.4, n.b);
		// 查影子的位置往鏡頭移一點，人才不會被自己的影子蓋住
		LIGHT_VERTEX = VERTEX + (VIEW_MATRIX * vec4(0.0, 0.25, 0.0, 0.0)).xyz + vec3(0.0, 0.0, 0.7);
	} else {
		ALBEDO = vec3(0.0);
		EMISSION = c * 0.95;
	}
}

void light() {
	// 分三階的明暗，保持像素畫的乾淨色塊；金屬多一階高光
	float nl = dot(NORMAL, LIGHT) * 0.5 + 0.5;
	float b = nl > 0.72 ? 1.05 : (nl > 0.46 ? 0.62 : (nl > 0.25 ? 0.25 : 0.06));
	if (ROUGHNESS < 0.7 && dot(NORMAL, normalize(LIGHT + VIEW)) > 0.93) { b += 0.4; }
	DIFFUSE_LIGHT += b * ATTENUATION * LIGHT_COLOR / PI;
}

shader_type spatial;
// 新美術烘焙用：同一個零件畫三種資料。mask.b = 1 的是遮擋物（只用來把被擋住的部分挖掉）
render_mode unshaded, cull_disabled;
uniform vec4 albedo : source_color;
uniform int mode = 0;             // 0 顏色、1 法線＋深度、2 遮罩（R 陣營色、G 金屬、B 遮擋物）
uniform vec3 mask;
uniform int pattern = 0;          // 材質花紋：0 無、1 布褶、2 甲片、3 鎖甲、4 板甲磨損、5 毛、6 皮革木紋、7 皮膚、8 馬甲（沿前後方向排的甲片）
varying vec3 v_obj;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

// 花紋只分幾階深淺（縮小時取最多的顏色，連續漸層會變雜點）。回傳：x = 明暗倍率、y = 法線往旁邊偏多少
vec2 surface(vec3 o) {
	float ang = atan(o.x, o.z);
	float r = max(length(o.xz), 0.03);
	float around = ang * r;
	if (pattern == 1) {
		float f = sin(ang * 8.0 + sin(o.y * 9.0) * 0.7);
		return vec2(f > 0.6 ? 1.12 : (f < -0.45 ? 0.74 : 1.0), cos(ang * 8.0 + sin(o.y * 9.0) * 0.7) * 0.45);
	}
	if (pattern == 2) {
		float u = fract(around / 0.095 + floor(o.y / 0.075) * 0.5);
		return vec2(u < 0.34 ? 0.66 : (u > 0.70 ? 1.14 : 1.0), (u - 0.6) * 0.7);
	}
	if (pattern == 3) {
		float k = mod(floor(around / 0.034) + floor(o.y / 0.034), 2.0);
		return vec2(k > 0.5 ? 0.76 : 1.05, 0.0);
	}
	if (pattern == 4) {
		float h = hash(floor(vec2(around, o.y) / vec2(0.05, 0.034)));
		return vec2(h > 0.90 ? 1.22 : (h < 0.12 ? 0.80 : 1.0), 0.0);
	}
	if (pattern == 5) {
		float h = hash(floor(vec2(around + o.z, o.y) / vec2(0.034, 0.07)));
		return vec2(h > 0.72 ? 1.10 : (h < 0.34 ? 0.78 : 0.95), (h - 0.5) * 0.7);
	}
	if (pattern == 6) {
		float h = hash(floor(vec2(around + o.y * 0.2, o.y) / vec2(0.05, 0.10)));
		return vec2(h > 0.80 ? 1.12 : (h < 0.28 ? 0.80 : 1.0), 0.0);
	}
	if (pattern == 8) {
		float u = fract(o.z / 0.10 + floor(o.y / 0.10) * 0.5);
		return vec2(u < 0.34 ? 0.66 : (u > 0.70 ? 1.14 : 1.0), (u - 0.6) * 0.5);
	}
	return vec2(1.0, 0.0);
}

void vertex() { v_obj = VERTEX; }

vec3 lin(vec3 c) { return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), c)); }
void fragment() {
	vec3 n = normalize(NORMAL);
	vec2 sf = surface(v_obj);
	if (pattern > 0) {
		n = normalize(n + vec3(sf.y, 0.0, 0.0));
	}
	if (mode == 0) {
		// 只烤一點點「由上往下」的固定明暗，真正的光影交給遊戲裡的燈
		vec3 wn = normalize((INV_VIEW_MATRIX * vec4(n, 0.0)).xyz);
		float k = wn.y * 0.65 + n.x * -0.25 + n.z * 0.25;
		ALBEDO = albedo.rgb * (k > 0.42 ? vec3(1.12) : (k > -0.12 ? vec3(0.86) : vec3(0.56, 0.54, 0.66))) * sf.x;
	} else if (mode == 1) {
		ALBEDO = lin(vec3(n.xy * 0.5 + 0.5, clamp((-VERTEX.z - 36.0) / 8.0, 0.0, 1.0)));
	} else {
		ALBEDO = lin(mask);
	}
}

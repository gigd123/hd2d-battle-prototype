shader_type spatial;
render_mode specular_disabled, cull_disabled;
// 大地圖的據點模型：一整座據點是一個網格、一個材質。
// 頂點色 = 底色，UV.x = 材質種類（SettlementKit 的常數）；花紋用模型座標算，吸附到像素格，跟地面同一種像素感
const float TEXELS = 12.0;           // 每單位幾格像素
varying flat float v_kind;
varying flat float v_snow;           // UV.y = 積雪比例
varying vec3 p;
varying vec3 pn;

float hash(vec2 v) { return fract(sin(dot(v, vec2(127.1, 311.7))) * 43758.5453); }

// 平滑的色塊（積雪的輪廓用）
float blob(vec2 v) {
	vec2 i = floor(v);
	vec2 f = smoothstep(0.0, 1.0, v - i);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	v_kind = UV.x;
	v_snow = UV.y;
	p = VERTEX;
	pn = NORMAL;
}

void fragment() {
	int kind = int(v_kind + 0.5);
	vec3 n = normalize(pn);
	bool flat_top = abs(n.y) > 0.92;
	vec3 side = flat_top ? vec3(1.0, 0.0, 0.0) : normalize(cross(vec3(0.0, 1.0, 0.0), n));
	// u 沿牆面橫向、v 往上（屋頂沿坡面）
	vec2 uv = flat_top ? p.xz : vec2(dot(p, side), p.y / max(length(n.xz), 0.35));
	vec2 g = floor(uv * TEXELS);                      // 第幾格像素
	float fine = 0.90 + 0.20 * hash(g + 3.0);
	float k = 1.0;
	vec3 c = COLOR.rgb;
	if (kind == 1) {                                  // 石塊
		float row = floor(g.y / 4.0);
		float x = g.x + mod(row, 2.0) * 3.0;
		float joint = (mod(g.y, 4.0) < 0.5 || mod(x, 7.0) < 0.5) ? 0.74 : 1.0;
		k = joint * (0.86 + 0.24 * hash(vec2(floor(x / 7.0), row)));
	} else if (kind == 2) {                           // 磚：比石塊細、對比低
		float row = floor(g.y / 3.0);
		float x = g.x + mod(row, 2.0) * 2.0;
		k = ((mod(g.y, 3.0) < 0.5) ? 0.80 : 1.0) * (0.90 + 0.18 * hash(vec2(floor(x / 4.0), row)));
	} else if (kind == 3) {                           // 石板瓦：一排一排錯開
		float row = floor(g.y / 3.0);
		float x = g.x + mod(row, 2.0) * 2.0;
		k = ((mod(g.y, 3.0) < 0.5) ? 0.62 : 1.0) * (0.82 + 0.34 * hash(vec2(floor(x / 3.0), row)));
	} else if (kind == 4) {                           // 木板
		k = ((mod(g.x, 4.0) < 0.5) ? 0.66 : 1.0) * (0.84 + 0.28 * hash(vec2(floor(g.x / 4.0), floor(g.y / 9.0))));
	} else if (kind == 5) {                           // 茅草
		k = 0.72 + 0.46 * hash(vec2(g.x, floor(g.y / 5.0))) - (mod(g.y, 7.0) < 0.5 ? 0.18 : 0.0);
	} else if (kind == 6) {                           // 木骨架白牆
		float b = min(mod(g.x, 8.0), abs(mod(g.x - g.y * 0.7, 24.0)));
		if (b < 1.0 || mod(g.y, 10.0) < 1.0) { c = vec3(0.075, 0.043, 0.025); }
	} else if (kind == 7) {                           // 筒瓦：順著坡面一條一條
		k = mod(g.x, 3.0) < 0.5 ? 0.58 : (mod(g.x, 3.0) < 1.5 ? 1.18 : 0.95);
		k *= mod(g.y, 6.0) < 0.5 ? 0.84 : 1.0;
	} else if (kind == 8) {                           // 金屬
		k = 0.9 + 0.35 * step(0.6, hash(floor(g / 2.0)));
	} else if (kind == 9) {                           // 鋪石地
		vec2 b = floor(g / 5.0);
		k = ((mod(g.x, 5.0) < 0.5 || mod(g.y, 5.0) < 0.5) ? 0.76 : 1.0) * (0.84 + 0.26 * hash(b));
	} else if (kind == 10) {                          // 水田：水面上一排排秧苗
		bool rice = mod(g.y, 4.0) < 1.5 && hash(g) > 0.25;
		c = rice ? vec3(0.12, 0.22, 0.05) : c;
	} else if (kind == 11) {                          // 水面
		float t = floor(TIME * 4.0) / 4.0;
		k = hash(vec2(floor(g.x / 4.0), floor(g.y + t * 4.0))) > 0.86 ? 1.9 : 1.0;
	} else if (kind == 12) {                          // 樹叢、作物
		k = 0.55 + 0.9 * hash(g);
	} else if (kind == 13) {                          // 金屬板：直的接縫，有幾片生鏽發暗
		vec2 b = vec2(floor(g.x / 5.0), floor(g.y / 11.0));
		k = (mod(g.x, 5.0) < 0.5 ? 1.35 : (mod(g.x, 5.0) < 1.5 ? 0.68 : 1.0)) * (0.80 + 0.36 * hash(b));
		c = mix(c, c * vec3(1.0, 0.72, 0.52), step(0.86, hash(b + 9.0)) * 0.7);
	} else if (kind == 14) {                          // 岩石：大小不一的色塊
		k = 0.68 + 0.34 * hash(floor(g / 5.0)) + 0.18 * hash(floor(g / 2.0) + 7.0);
	}
	// 積雪：只在朝上的面，一塊一塊的，邊緣是像素
	if (v_snow > 0.0 && n.y > 0.25) {
		float s = 0.72 * blob(g / vec2(11.0, 7.0)) + 0.28 * blob(g / vec2(4.0, 3.0) + 31.0);
		if (s < 0.14 + v_snow * 0.72) {
			c = vec3(0.60, 0.65, 0.74);
			k = mix(k, 0.96, 0.72) + 0.06 * hash(floor(g / 3.0));
		}
	}
	// 拉遠時像素比螢幕像素還小：花紋淡掉才不會閃
	vec2 w = fwidth(uv) * TEXELS;
	k = mix(k * fine, 0.92, clamp(max(w.x, w.y) - 1.1, 0.0, 0.85));
	// 牆腳暗一點，像是髒了
	if (!flat_top && p.y < 0.25 && kind != 11) { k *= 0.82; }
	c *= k * 0.74;
	ALBEDO = mix(c, vec3(dot(c, vec3(0.3, 0.59, 0.11))) * vec3(1.05, 1.0, 0.92), 0.20);      // 收斂一點，跟地面的復古色調一致
	ROUGHNESS = 1.0;
	NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(n, 0.0)).xyz);
}

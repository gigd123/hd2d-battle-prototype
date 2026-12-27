shader_type spatial;
render_mode cull_back, specular_disabled;
// 城鎮、城堡、村莊的建築（TownKit 產生的網格）：所有材質放在一個貼圖陣列，一棟房子只要畫一次。
// UV = 公尺、UV2.x = 材質編號、UV2.y = 離地高度（−1 = 不風化）、COLOR = 色調。
// 擋在鏡頭和玩家之間的房子會挖洞；背面不畫，所以切開後看到的是後面的街道，不是空房子的內牆。
#include "res://shaders/hd_snap.gdshaderinc"
#include "res://shaders/occlusion.gdshaderinc"
uniform sampler2DArray tex : source_color, filter_nearest_mipmap, repeat_enable;
uniform int roof_from = 100;         // 這個編號以後的材質是屋頂（長苔）
uniform int roof_to = 100;
uniform int snow_layer = 100;         // 屋頂上那層雪
uniform float snow = 0.0;             // 1 = 伊斯卡爾王國：朝上的面積雪（頂點色 alpha < 0.4 的不積，火堆旁用）
// 室內（RoomScene）：頂點色 alpha < 0.05 = 自己發光（燭火、燈籠）；0.05～0.12 = 玻璃窗（藍色的玻璃透光）；0.12～0.2 = 紙窗（整片透光）
uniform float indoor = 0.0;
uniform vec3 window_glow = vec3(1.0);
varying flat int layer;
varying flat float weather;
varying float high;
varying vec3 wp;
varying float up;

float hash(vec2 v) { return fract(sin(dot(v, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 v) {
	vec2 i = floor(v);
	vec2 f = fract(v);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
void vertex() {
	layer = int(UV2.x + 0.5);
	weather = UV2.y > -0.5 ? 1.0 : 0.0;
	high = UV2.y;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	up = normalize(MODEL_NORMAL_MATRIX * NORMAL).y;
}
void fragment() {
	if (!IN_SHADOW_PASS && occl_target.y > -900.0 && !(indoor > 0.5 && up > 0.9 && wp.y < occl_target.y)) {     // 室內的地板不挖洞
		// 離鏡頭很近的牆整片讓開（鏡頭可能在屋子裡），再加上玩家周圍的洞
		float d = -(VIEW_MATRIX * vec4(occl_target, 1.0)).z;
		float near = 1.0 - smoothstep(0.42, 0.62, -VERTEX.z / max(d, 0.1));
		if (near > bayer4(FRAGCOORD.xy) || occluded(VERTEX, VIEW_MATRIX, FRAGCOORD.xy)) {
			discard;
		}
	}
	vec4 t = texture(tex, vec3(UV / 4.0, float(layer)));
	if (t.a < 0.5) {
		discard;
	}
	vec2 sq = (floor(wp.xz * TEXELS) + 0.5) / TEXELS;
	float sn = vnoise(sq * 0.5) * 0.65 + vnoise(sq * 2.4) * 0.35;
	if (layer == snow_layer && up > 0.2 && sn > 0.72 && COLOR.a > 0.4) {
		discard;                     // 雪化掉、露出屋瓦的地方
	}
	vec3 c = t.rgb * COLOR.rgb;
	vec2 q = (floor(UV * TEXELS) + 0.5) / TEXELS + floor(wp.xz / 16.0) * 7.0;
	if (layer >= roof_from && layer < roof_to) {
		float n = vnoise(q * 0.55) * 0.65 + vnoise(q * 2.6) * 0.35;
		if (n > 0.66) { c *= vec3(0.92, 0.98, 0.72); }
		else if (n < 0.34) { c *= vec3(0.86, 0.86, 0.90); }
	} else if (weather > 0.5) {
		// 牆腳發潮、雨痕、大塊深淺
		float n = vnoise(q * 1.3) * 0.7 + vnoise(q * 5.0) * 0.3;
		if (high < 0.10 + n * 0.9) { c *= vec3(0.74, 0.78, 0.68); }
		else if (vnoise(vec2(q.x * 2.2, q.y * 0.22)) > 0.72) { c *= vec3(0.87, 0.87, 0.88); }
		float big = vnoise(q * 0.3 + 3.0);
		c *= big > 0.62 ? vec3(1.07, 1.04, 0.98) : (big < 0.36 ? vec3(0.91, 0.91, 0.93) : vec3(1.0));
	}
	if (snow > 0.5 && layer <= 13 && layer != 10 && layer != 11 && up > 0.6 && sn < 0.66 && COLOR.a > 0.4) {
		c = texture(tex, vec3(wp.xz / 4.0, float(snow_layer))).rgb;      // 牆頭、箱子、木欄的積雪（乾草、布除外）
	}
	if (layer == snow_layer) {
		c *= mix(0.70, 0.95, smoothstep(0.75, 1.0, up));      // 低斜的太陽正對屋頂，不壓暗會整片死白
	}
	if (indoor > 0.5 && COLOR.a < 0.2) {
		EMISSION = COLOR.a < 0.05 ? c * 2.4 : (COLOR.a > 0.12 ? c * window_glow : (t.b > t.r * 1.2 ? window_glow * (0.45 + 2.0 * t.g) : vec3(0.0)));
	}
	ALBEDO = c;
	ROUGHNESS = 1.0;
	LIGHT_VERTEX = VERTEX + snap_offset(UV, VERTEX) + NORMAL * 0.03;
}

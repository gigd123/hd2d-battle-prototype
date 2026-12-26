shader_type spatial;
render_mode specular_disabled;
// 城鎮、城堡、村莊的地面。哪裡是泥路、鋪石、田、乾草看 paint 圖（TownTerrain 依格局資料畫的）：
// R 泥土、G 鋪石、B 犁過的田、A 踩平的乾草沙地。交界用雜訊打散，再吸附到像素格。
#include "res://shaders/hd_snap.gdshaderinc"
uniform sampler2D t_grass : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D t_dirt : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D t_pave : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D t_soil : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D t_hay : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D t_rock : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D paint : filter_linear, repeat_disable;
uniform float snow = 0.0;             // 1 = 伊斯卡爾王國：路是踩爛的泥雪
uniform float size_m = 240.0;
uniform vec3 tint : source_color = vec3(1.0);
uniform vec3 dirt_tint : source_color = vec3(1.0);
uniform vec3 rock_tint : source_color = vec3(1.0);
uniform float steep = 9.0;             // 坡度（1 − 法線 y）超過多少露岩；預設不露
varying vec3 wp;
varying vec3 wn;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = NORMAL;
}
void fragment() {
	vec2 uv = wp.xz;
	vec2 q = (floor(uv * TEXELS) + 0.5) / TEXELS;
	float n = vnoise(q * 1.7) * 0.6 + vnoise(q * 6.0) * 0.3 + hash(q * 31.0) * 0.1;
	vec4 raw = texture(paint, q / size_m + 0.5);
	vec4 k = raw + (n - 0.5) * 0.7;
	vec3 dirt = texture(t_dirt, uv / 4.0).rgb * dirt_tint;
	float pn = vnoise(q * 0.22 + 5.0);
	float big = vnoise(q * 0.035 + 11.0);
	vec3 shade = (pn > 0.62 ? vec3(1.10, 1.07, 0.96) : (pn < 0.34 ? vec3(0.86, 0.89, 0.91) : vec3(1.0))) * (big > 0.6 ? vec3(1.06, 1.01, 0.92) : vec3(1.0));
	vec3 c = texture(t_grass, uv / 4.0).rgb * tint;
	if (k.r > 0.5) {
		c = dirt;
		// 車轍：TownTerrain 把路中間兩條輪跡的 R 畫成 0.72（路面是 1）
		bool rut = raw.r > 0.60 && raw.r < 0.84 && raw.r + raw.g + raw.b + raw.a < 0.86;
		float w = vnoise(q * 0.5 + 17.0) + n * 0.2;
		if (rut) { c *= w > 0.88 ? vec3(0.30, 0.36, 0.44) : vec3(0.74, 0.72, 0.70); }
		else if (raw.r > 0.95 && w > 0.98) { c *= vec3(0.80, 0.78, 0.76); }
	}
	if (k.a > 0.5) { c = mix(dirt, texture(t_hay, uv / 4.0).rgb, n > 0.52 ? 0.75 : 0.25); }
	if (k.b > 0.5) { c = texture(t_soil, uv / 4.0).rgb; }
	if (k.g > 0.5) {
		c = texture(t_pave, uv / 4.0).rgb * dirt_tint * 0.88;
		// 鋪石之間積土，邊緣長草
		if (k.g < 0.66 && n > 0.45) { c = mix(c, dirt, 0.6); }
		else if (vnoise(q * 0.6 + 60.0) > 0.70) { c *= vec3(0.84, 0.82, 0.78); }
	}
	if (1.0 - normalize(wn).y + (n - 0.5) * 0.12 > steep && raw.r + raw.g + raw.b + raw.a < 0.5) {
		vec2 side = abs(wn.x) > abs(wn.z) ? wp.zy : wp.xy;
		c = texture(t_rock, (wn.y > 0.75 ? uv : side) / 4.0).rgb * rock_tint;
	}
	if (snow > 0.5) {
		vec3 white = texture(t_grass, uv / 4.0).rgb * tint;
		float open = max(max(k.r, k.g), max(k.b, k.a));
		float sp = vnoise(q * 0.38 + 23.0) * 0.6 + n * 0.4;
		if (open > 0.5) {
			// 路邊是半融的灰雪，路上留幾塊沒踩到的白雪
			c *= vec3(0.80, 0.80, 0.84);
			if (open < 0.70 || sp > 0.60) { c = mix(white * vec3(0.90, 0.90, 0.93), c, n > 0.50 ? 0.42 : 0.12); }
		}
		shade = (big > 0.6 ? vec3(0.96, 0.97, 1.0) : vec3(1.0)) * (open > 0.5 ? vec3(1.0) : vec3(1.05, 1.21, 1.40));
	}
	ALBEDO = c * shade;
	ROUGHNESS = 1.0;
	LIGHT_VERTEX = VERTEX + snap_offset(uv, VERTEX) + NORMAL * 0.03;
}

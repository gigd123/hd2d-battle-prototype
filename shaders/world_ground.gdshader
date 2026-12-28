shader_type spatial;
render_mode specular_disabled;
// 大地圖的地面：跟野戰場地用同一批貼圖，但像素放大（大地圖 1 單位約等於戰場好幾公尺）。
// 哪裡是河、林、丘、路查 splat（WorldMapArt.splat 產生），邊界先吸附到像素格再判斷，所以是一格一格的
uniform sampler2D t_grass : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D t_dirt : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D t_rock : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D t_forest : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D t_sand : source_color, filter_nearest_mipmap, repeat_enable;
// 烘焙的大地圖（五國）才用：離路、山、雪另外一張圖，國界一張圖
uniform bool wide = false;
uniform sampler2D t_snow : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D splat2 : filter_linear, repeat_disable;    // R 離路、G 山（0.5 = 山腳）、B 雪
uniform sampler2D border : source_color, filter_nearest, repeat_disable;     // 國界顏色，黑 = 沒有
uniform sampler2D extra : filter_linear, repeat_disable;     // R 荒漠、G 冰湖（0.5 = 邊界）
uniform sampler2D splat : filter_linear, repeat_disable;     // R 離河、G 森林、B 丘陵（0.5 = 邊界）、A 離路
uniform vec2 size = vec2(240.0, 160.0);
uniform vec3 tint : source_color = vec3(1.0);
uniform vec3 dirt_tint : source_color = vec3(1.0);
uniform vec3 deep : source_color = vec3(0.07, 0.19, 0.25);
uniform vec3 mid : source_color = vec3(0.14, 0.34, 0.37);
uniform vec3 glint : source_color = vec3(0.70, 0.76, 0.68);
uniform float river_water = 2.6;
uniform float river_valley = 9.0;
uniform vec4 fields[12];             // 田地：中心 x、z，半長、半寬
uniform float field_turn[12];
uniform int field_count = 0;
const float TEXELS = 10.0;           // 每單位幾格像素
const float TILE = 12.8;             // 128 像素的貼圖鋪幾單位
varying vec3 wp;
varying float slope;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	slope = 1.0 - NORMAL.y;
}
void fragment() {
	vec2 uv = wp.xz / TILE;
	vec2 q = (floor(wp.xz * TEXELS) + 0.5) / TEXELS;
	float n = vnoise(q * 0.55) * 0.55 + vnoise(q * 1.9) * 0.3 + hash(q * 31.0) * 0.15;     // 0..1
	vec4 s = texture(splat, q / size + 0.5);
	float river = s.r * 16.0 + (n - 0.5) * 1.4;
	float forest = (s.g - 0.5) * 16.0 + (n - 0.5) * 5.0;
	float hills = (s.b - 0.5) * 16.0 + (n - 0.5) * 5.0;
	vec3 s2 = wide ? texture(splat2, q / size + 0.5).rgb : vec3(s.a, 0.0, 0.0);
	float road = s2.r * 8.0;
	vec3 dirt = texture(t_dirt, uv).rgb * dirt_tint;
	// 草地貼圖一塊一塊換方向，才看不出重複
	bool turn = vnoise(q * 0.12 + 70.0) > 0.5;
	vec2 gx = dFdx(uv);
	vec2 gy = dFdy(uv);
	vec3 c = textureGrad(t_grass, turn ? vec2(-uv.y, uv.x) + 0.37 : uv, gx, gy).rgb;
	c = mix(c, vec3(0.105, 0.125, 0.030), 0.35) * tint;       // 收斂貼圖裡的深淺，遠看才不會花
	// 大塊明暗與乾草色，避免整張地圖同一種綠
	float pn = vnoise(q * 0.13 + 5.0);
	c *= pn > 0.62 ? vec3(1.08, 1.05, 0.94) : (pn < 0.34 ? vec3(0.90, 0.94, 0.94) : vec3(1.0));
	float big = vnoise(q * 0.035 + 11.0);
	c *= big > 0.60 ? vec3(1.10, 1.02, 0.88) : (big < 0.36 ? vec3(0.91, 0.96, 0.95) : vec3(1.0));
	if (hills > 0.0) { c *= vec3(1.16, 1.02, 0.80); }
	// 越乾草越黃，沙土一塊一塊露出來；再乾就是沙漠
	vec2 s3 = wide ? texture(extra, q / size + 0.5).rg : vec2(0.0);
	float dry = smoothstep(0.02, 0.36, s3.r);
	c = mix(c, vec3(0.30, 0.225, 0.095) * (0.82 + n * 0.36), dry * 0.75);
	if (vnoise(q * 0.21 + 90.0) + n * 0.3 > 1.35 - dry * 0.62) { c = texture(t_sand, uv).rgb * vec3(0.92, 0.78, 0.56); }
	if (forest > 0.0) { c = texture(t_forest, uv).rgb * vec3(0.78, 0.80, 0.74); }
	if (river < river_valley - 1.5) { c *= vec3(0.86, 0.98, 0.88); }     // 河谷的草比較濕、比較深
	if (vnoise(q * 0.32 + 40.0) + n * 0.35 > 1.05) { c = dirt; }
	for (int i = 0; i < field_count; i++) {
		vec2 d = q - fields[i].xy;
		float a = field_turn[i];
		d = vec2(cos(a) * d.x + sin(a) * d.y, cos(a) * d.y - sin(a) * d.x);
		if (abs(d.x) < fields[i].z && abs(d.y) < fields[i].w) {
			// 一壟一壟：麥田、剛翻的土、菜畦輪流
			float ridge = step(0.5, fract(d.y * 1.25));
			int kind = i % 3;
			vec3 crop = kind == 0 ? vec3(0.27, 0.19, 0.065) : (kind == 1 ? vec3(0.085, 0.052, 0.030) : vec3(0.075, 0.105, 0.030));
			c = crop * (0.72 + 0.28 * ridge) * (0.86 + 0.28 * hash(q * 17.0));
			if (abs(d.x) > fields[i].z - 0.25 || abs(d.y) > fields[i].w - 0.25) { c = dirt * 0.62; }
		}
	}
	bool snowy = s2.b > 0.42 + n * 0.16;
	if (snowy) { c = texture(t_snow, uv).rgb * (big > 0.60 ? 0.80 : 0.86); }
	bool desert = s3.r > 0.42 + n * 0.16;
	if (desert) {            // 沙地貼圖也一塊一塊換方向、收斂深淺；再加一道一道彎曲的沙丘
		vec3 sand = textureGrad(t_sand, turn ? vec2(-uv.y, uv.x) + 0.37 : uv, gx, gy).rgb;
		sand = mix(sand, textureLod(t_sand, uv, 20.0).rgb, 0.6);
		float dune = fract(q.y * 0.11 + q.x * 0.035 + vnoise(q * 0.045 + 33.0) * 2.6);
		sand *= dune > 0.86 ? 0.90 : (dune < 0.16 ? 1.07 : 1.0);
		c = sand * (big > 0.60 ? vec3(1.12, 0.98, 0.74) : vec3(1.04, 0.90, 0.67));
	}
	if (slope > 0.10 + n * 0.10 && !snowy && !desert) { c = dirt; }
	if (slope > 0.17 + n * 0.12) { c = texture(t_rock, uv).rgb * vec3(0.94, 0.90, 0.84); }
	// 山：雪地的緩坡留雪；高處積雪，雪線高低不齊
	if (wide && s2.g > 0.3 && slope < 0.42 + n * 0.2 && !desert && wp.y > (snowy ? 1.5 : 7.0) + n * 3.0 + dry * 14.0) { c = texture(t_snow, uv).rgb * 0.84; }
	if (s3.g > 0.46 + n * 0.08) {            // 結冰的湖：藍白色，一塊一塊的深淺與裂縫，邊緣堆雪
		float plate = vnoise(q * 0.22 + 21.0);
		c = mix(vec3(0.36, 0.52, 0.60), vec3(0.58, 0.70, 0.74), step(0.5, plate) * 0.6 + n * 0.4);
		if (abs(plate - 0.5) < 0.012 || abs(vnoise(q * 0.4 + 60.0) - 0.5) < 0.012) { c = vec3(0.78, 0.86, 0.88); }
	}
	if (road < 0.55 + n * 0.55) { c = dirt * (abs(road - 0.34) < 0.13 ? 0.78 : 1.08); }
	if (wide) {
		vec3 b = texture(border, q / size + 0.5).rgb;
		if (b.r + b.g + b.b > 0.02) { c = mix(c, b, 0.5); }
	}
	if (river < river_water + 1.1) { c = texture(t_sand, uv).rgb * dirt_tint * (river < river_water + 0.35 ? 0.66 : 0.95); }
	if (river < river_water) {
		float t = floor(TIME * 5.0) / 5.0;
		float w = vnoise(vec2(q.x * 0.9, q.y * 1.9 - t * 0.9)) * 0.6 + vnoise(vec2(q.x * 2.1 + 9.0, q.y * 4.0 - t * 1.5)) * 0.4;
		float d = river_water - river + (w - 0.5) * 0.7;
		c = d > 1.3 ? deep : (d > 0.6 ? mix(deep, mid, 0.55) : mid);
		if (w > 0.74) { c = mix(c, glint, 0.35); }
		if (river > river_water - 0.12 - w * 0.22) { c = glint; }
	}
	ALBEDO = c;
	ROUGHNESS = 1.0;
	// 影子邊緣也吸附到像素格
	LIGHT_VERTEX = VERTEX + (VIEW_MATRIX * vec4(q.x - wp.x, 0.0, q.y - wp.z, 0.0)).xyz + NORMAL * 0.05;
}

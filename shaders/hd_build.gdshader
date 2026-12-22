shader_type spatial;
render_mode cull_disabled, specular_disabled;
// 新美術的建築（城牆、塔樓、木門、雲梯、攻城槌）：不靠 UV，依表面朝向從三個方向投影像素貼圖（一張 4 公尺）。
// 石牆用世界座標，相鄰的石塊磚縫才接得起來；會動的木頭用自己的座標，木紋沿 grain 指定的軸走。
#include "res://shaders/hd_snap.gdshaderinc"
uniform sampler2D tex : source_color, filter_nearest_mipmap, repeat_enable;
uniform vec3 tint : source_color = vec3(1.0);
uniform bool local_space = false;
uniform int grain = 0;               // local_space 時木紋沿哪個軸：0 = x、1 = y、2 = z
uniform float weather = 0.0;         // 1 = 牆腳發潮長苔、牆面有雨痕
uniform float base_y = 0.0;
varying vec3 p;
varying vec3 pn;

float hash(vec2 v) { return fract(sin(dot(v, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 v) {
	vec2 i = floor(v);
	vec2 f = fract(v);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
void vertex() {
	p = local_space ? VERTEX : (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	pn = local_space ? NORMAL : normalize(mat3(MODEL_MATRIX) * NORMAL);
}
void fragment() {
	vec3 a = abs(pn);
	vec2 uv;
	if (local_space) {
		vec3 g = grain == 0 ? p.xyz : (grain == 1 ? p.yzx : p.zxy);          // g.x = 沿木紋
		vec3 ga = grain == 0 ? a.xyz : (grain == 1 ? a.yzx : a.zxy);
		uv = ga.x > 0.7 ? g.yz : (ga.y > ga.z ? g.xz : g.xy);
	} else {
		uv = a.y > 0.65 ? p.xz : (a.x > a.z ? vec2(p.z, -p.y) : vec2(p.x, -p.y));
	}
	vec3 c = texture(tex, uv / 4.0).rgb * tint;
	if (weather > 0.5 && a.y < 0.65) {
		vec2 q = (floor(uv * TEXELS) + 0.5) / TEXELS;
		float h = p.y - base_y;
		float n = vnoise(q * 1.3) * 0.7 + vnoise(q * 5.0) * 0.3;
		if (h < 0.25 + n * 1.5) { c *= vec3(0.70, 0.80, 0.66); }
		else if (vnoise(vec2(q.x * 2.2, q.y * 0.22)) > 0.70) { c *= vec3(0.86, 0.87, 0.90); }
		float big = vnoise(q * 0.22 + 3.0);
		c *= big > 0.62 ? vec3(1.10, 1.06, 0.98) : (big < 0.36 ? vec3(0.90, 0.91, 0.95) : vec3(1.0));
	}
	ALBEDO = c;
	ROUGHNESS = 1.0;
	LIGHT_VERTEX = VERTEX + snap_offset(uv, VERTEX) + NORMAL * 0.03;
}

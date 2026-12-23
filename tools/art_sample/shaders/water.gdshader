shader_type spatial;
render_mode specular_schlick_ggx;
#include "world.gdshaderinc"
uniform vec3 deep : source_color = vec3(0.10, 0.25, 0.33);
uniform vec3 mid : source_color = vec3(0.18, 0.40, 0.46);
uniform vec3 foam : source_color = vec3(0.85, 0.93, 0.92);
uniform float anim_time = 0.0;
varying vec3 wp;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 q = (floor(wp.xz * texels_per_m) + 0.5) / texels_per_m;
	float t = floor(anim_time * 8.0) / 8.0;
	float bank = abs(q.x + 6.0 - 1.6 * sin(q.y * 0.16));
	float n = vnoise(vec2(q.x * 2.2, q.y * 0.8 - t * 0.9));
	float n2 = vnoise(vec2(q.x * 3.5 + 9.0, q.y * 1.3 - t * 1.4));
	vec3 c = n > 0.58 ? mid : deep;
	if (abs(n - n2) < 0.035 && n > 0.45) { c = mix(mid, foam, 0.55); }
	if (bank > 2.62 + 0.35 * n2) { c = foam; }
	else if (bank > 2.4 + 0.35 * n) { c = mix(mid, foam, 0.35); }
	ALBEDO = c;
	ROUGHNESS = 0.4;
	SPECULAR = 0.12;
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4((n - 0.5) * 0.35, 0.0, (n2 - 0.5) * 0.35, 0.0)).xyz);
	LIGHT_VERTEX = VERTEX + snap_offset(wp.xz, VERTEX);
}

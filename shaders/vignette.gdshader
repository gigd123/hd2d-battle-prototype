shader_type canvas_item;
// 畫面四角壓暗，往深褐色收
uniform float strength = 0.5;
void fragment() {
	vec2 q = UV - 0.5;
	COLOR = vec4(0.05, 0.03, 0.02, smoothstep(0.12, 0.52, dot(q, q)) * strength);
}

shader_type spatial;
render_mode cull_disabled, specular_disabled;
// 新美術的岩石、樹幹：像素貼圖（UV 以公尺計）＋像素狀影子＋擋住玩家時淡化
#include "res://shaders/hd_snap.gdshaderinc"
#include "res://shaders/occlusion.gdshaderinc"
uniform sampler2D tex : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D t_cap : source_color, filter_nearest_mipmap, repeat_enable;
uniform float cap = 0.0;             // 1 = 朝上的面積雪
varying float up;

void vertex() {
	up = normalize(mat3(MODEL_MATRIX) * NORMAL).y;
}

void fragment() {
	if (!IN_SHADOW_PASS && occluded(VERTEX, VIEW_MATRIX, FRAGCOORD.xy)) {
		discard;
	}
	ALBEDO = texture(tex, UV / 4.0).rgb * COLOR.rgb;
	if (cap > 0.5 && up > 0.45) { ALBEDO = texture(t_cap, UV / 4.0).rgb; }
	ROUGHNESS = 1.0;
	LIGHT_VERTEX = VERTEX + snap_offset(UV, VERTEX) + NORMAL * 0.03;
}

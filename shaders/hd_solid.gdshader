shader_type spatial;
render_mode cull_disabled, specular_disabled;
// 新美術的岩石、樹幹：像素貼圖（UV 以公尺計）＋像素狀影子＋擋住玩家時淡化
#include "res://shaders/hd_snap.gdshaderinc"
#include "res://shaders/occlusion.gdshaderinc"
uniform sampler2D tex : source_color, filter_nearest_mipmap, repeat_enable;

void fragment() {
	if (!IN_SHADOW_PASS && occluded(VERTEX, VIEW_MATRIX, FRAGCOORD.xy)) {
		discard;
	}
	ALBEDO = texture(tex, UV / 4.0).rgb * COLOR.rgb;
	ROUGHNESS = 1.0;
	LIGHT_VERTEX = VERTEX + snap_offset(UV, VERTEX) + NORMAL * 0.03;
}

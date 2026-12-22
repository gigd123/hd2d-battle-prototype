shader_type spatial;
render_mode cull_disabled, specular_disabled;
#include "world.gdshaderinc"
uniform sampler2D tex : source_color, filter_nearest_mipmap, repeat_enable;
uniform float emission = 0.0;

void fragment() {
	ALBEDO = texture(tex, UV / 4.0).rgb * COLOR.rgb;
	ROUGHNESS = 1.0;
	EMISSION = ALBEDO * emission;
	LIGHT_VERTEX = VERTEX + snap_offset(UV, VERTEX) + NORMAL * 0.03;
}

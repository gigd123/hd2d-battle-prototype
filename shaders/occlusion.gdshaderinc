// 遮擋淡化：會遮住玩家的物體（樹、岩石），玩家附近的部分用點陣挖洞。occl_target 每幀由 BattleTerrain.set_occlusion_target 更新
uniform vec3 occl_target = vec3(0.0, -1000.0, 0.0);
uniform float occl_radius = 1.5;     // 以玩家為中心的淡化半徑（公尺，換算成畫面大小）
uniform float occl_strength = 0.75;  // 最多挖掉幾成像素
float bayer4(vec2 p) {
	ivec2 i = ivec2(mod(p, 4.0));
	int idx = i.x + i.y * 4;
	float m[16] = float[](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
	return (m[idx] + 0.5) / 16.0;
}
// 物體在玩家前方（比玩家靠近鏡頭）且在畫面上蓋住玩家時，用點陣挖洞（不用半透明排序，效能穩定）
bool occluded(vec3 view_pos, mat4 view, vec2 fragcoord) {
	vec3 t = (view * vec4(occl_target, 1.0)).xyz;
	if (t.z > -0.5 || -view_pos.z > -t.z - 0.4) {
		return false;
	}
	vec2 a = view_pos.xy / -view_pos.z;
	vec2 b = t.xy / -t.z;
	float r = occl_radius / -t.z;
	float fade = 1.0 - smoothstep(r * 0.6, r, length(a - b));
	return fade * occl_strength > bayer4(fragcoord);
}

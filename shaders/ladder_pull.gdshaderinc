// 攻城戰爬梯的人：整張紙片沿視線往鏡頭拉近的比例（1 = 不拉）。soldier_billboard 與新美術 hd_unit 共用。
// ladder_geo = (梯腳 x, 城牆外側面 x, 地面基準 y, 牆高)；ladder_z = 各道梯子的 z（沒用到的填很大的數）
uniform bool ladder_on = false;
uniform vec4 ladder_geo = vec4(0.0);
uniform vec4 ladder_z = vec4(1e9);
uniform float ladder_gap = 0.35;
uniform float ladder_max_pull = 1.5;

// 只算真的在梯子上的人：站在梯子正中線上、而且離地（排隊的人在梯腳外面、不會剛好在中線上）
bool on_ladder(vec3 origin) {
	if (!ladder_on || origin.x <= ladder_geo.x - 0.05 || origin.x >= ladder_geo.y + 0.05) {
		return false;
	}
	vec4 dz = abs(ladder_z - vec4(origin.z));
	float t = clamp((origin.x - ladder_geo.x) / max(ladder_geo.y - ladder_geo.x, 0.01), 0.0, 1.0);
	return min(min(dz.x, dz.y), min(dz.z, dz.w)) < 0.05 && origin.y > ladder_geo.z + ladder_geo.w * t * 0.5 + 0.15;
}

// 拉到腳底與頭頂都在梯面靠鏡頭那側（畫面上的位置大小不變、圖不會變形）
float ladder_pull(vec3 origin, vec3 head, vec3 cam) {
	float k = 1.0;
	vec3 ln = normalize(vec3(-ladder_geo.w, ladder_geo.y - ladder_geo.x, 0.0));   // 梯面法線（朝城外、朝上）
	float side = dot(cam - origin, ln) >= 0.0 ? 1.0 : -1.0;
	float plane = dot(origin + ln * (ladder_gap * side) - cam, ln);
	float df = dot(origin - cam, ln);
	float dh = dot(head - cam, ln);
	if (abs(df) > 0.0001) {
		k = min(k, plane / df);
	}
	if (abs(dh) > 0.0001) {
		k = min(k, plane / dh);
	}
	// 最多拉近 ladder_max_pull 公尺：拉太多會跑到景深的近景模糊裡、也會蓋到城垛
	float d0 = max(length(origin - cam), 0.001);
	return clamp(k, max(d0 - ladder_max_pull, d0 * 0.5) / d0, 1.0);
}

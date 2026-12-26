// 攻城戰的地面分布（下面的數字以城牆 x = 8～12、城門 z = 0 為準，siege_at = 這座城的城牆中線與城門位置，整片跟著移）。回傳 (泥地, 鋪石)，0～1，邊緣漸變
uniform vec2 siege_at = vec2(10.0, 0.0);

vec2 siege_ground(vec2 p) {
	p -= siege_at - vec2(10.0, 0.0);
	float gate = 1.0 - smoothstep(5.0, 13.0, length((p - vec2(4.0, 0.0)) * vec2(0.8, 1.0)));       // 城門前
	float foot = smoothstep(3.6, 6.2, p.x) * (1.0 - step(8.5, p.x));                                // 牆腳
	vec2 e = abs(p - vec2(37.0, 0.0)) - vec2(25.5, 31.0);                                          // 城內廣場
	float d = max(e.x, e.y);
	float yard = p.x > 10.0 ? 1.0 - smoothstep(-3.0, 2.5, d) : 0.0;
	float rim = p.x > 10.0 ? 1.0 - smoothstep(2.0, 6.0, d) : 0.0;
	return vec2(max(max(gate, foot), rim), yard);
}

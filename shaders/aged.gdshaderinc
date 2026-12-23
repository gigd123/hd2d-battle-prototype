// 做舊（Leo 2026-12-23：五國裝備太鮮豔、有現代感）：褪色、壓暗亮部、染上一點土黃，靠近地面的地方沾泥。
// 人物、坐騎、旗共用；hd_aged = 強度（0 = 原本的顏色），由 GameConfig 設定。只改畫面顏色，不用重烘圖。
global uniform float hd_aged;

// c 是線性顏色；height = 離地幾公尺（不沾泥就給 9.0）；texel_at = 這個像素在圖集的座標，用來做不規則的邊
vec3 aged(vec3 c, float height, vec2 texel_at) {
	float l = dot(c, vec3(0.30, 0.56, 0.14));
	float hi = max(c.r, max(c.g, c.b));
	float sat = hi > 0.001 ? (hi - min(c.r, min(c.g, c.b))) / hi : 0.0;
	// 越鮮豔的退得越多：古代染料與舊布；灰黑的盔甲幾乎不動
	c = mix(c, vec3(l), hd_aged * (0.16 + 0.34 * sat));
	// 暖色與白色染一點土黃；藍色系改往青灰（只染黃會變紫），C 國才留得住冰冷的感覺
	float cool = hi > 0.001 ? clamp((c.b - c.r) / hi * 3.0, 0.0, 1.0) : 0.0;
	c *= mix(vec3(1.0), mix(vec3(1.0, 0.95, 0.84), vec3(0.84, 1.0, 0.94), cool), hd_aged * smoothstep(0.02, 0.22, l));
	// 白布、亮鐵、金邊不要那麼亮
	c /= 1.0 + hd_aged * 1.1 * l;
	c *= 1.0 - 0.10 * hd_aged;
	float n = fract(sin(dot(floor(texel_at / 2.0), vec2(12.99, 78.23))) * 43758.5);
	float mud = step(height + n * 0.30, 0.55) * 0.35 + step(height + n * 0.25, 0.24) * 0.25;
	return mix(c, vec3(0.105, 0.072, 0.045) * (0.6 + 1.6 * l), mud * hd_aged);
}

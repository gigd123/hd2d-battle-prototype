// 新美術場景共用：把「查影子的位置」吸附到貼圖像素的中心，影子邊緣也是一格一格的，跟貼圖同一個像素大小（每公尺 32 格）
const float TEXELS = 32.0;

vec3 snap_offset(vec2 uv_m, vec3 vx) {
	vec2 d = (floor(uv_m * TEXELS) + 0.5) / TEXELS - uv_m;
	vec2 ux = dFdx(uv_m);
	vec2 uy = dFdy(uv_m);
	float det = ux.x * uy.y - ux.y * uy.x;
	if (abs(det) < 1e-9) {
		return vec3(0.0);
	}
	vec2 s = vec2(uy.y * d.x - uy.x * d.y, -ux.y * d.x + ux.x * d.y) / det;
	vec3 o = dFdx(vx) * s.x + dFdy(vx) * s.y;
	float l = length(o);
	return l > 0.15 ? o * (0.15 / l) : o;
}

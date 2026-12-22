// 樣張場景共用：貼圖一格一格對齊的影子。
// 把「拿來查影子的位置」吸附到貼圖像素的中心，所以影子邊緣也是像素狀，跟貼圖同一個格子大小。
uniform float texels_per_m = 24.0;
uniform bool pixel_shadow = true;

vec3 snap_offset(vec2 uv_m, vec3 vx) {
	vec2 d = (floor(uv_m * texels_per_m) + 0.5) / texels_per_m - uv_m;
	vec2 ux = dFdx(uv_m);
	vec2 uy = dFdy(uv_m);
	float det = ux.x * uy.y - ux.y * uy.x;
	if (!pixel_shadow || abs(det) < 1e-9) {
		return vec3(0.0);
	}
	vec2 s = vec2(uy.y * d.x - uy.x * d.y, -ux.y * d.x + ux.x * d.y) / det;
	vec3 o = dFdx(vx) * s.x + dFdy(vx) * s.y;
	float l = length(o);
	return l > 0.15 ? o * (0.15 / l) : o;
}

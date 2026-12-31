shader_type canvas_item;
// 把 hd_baker 的原稿縮成像素圖：每個像素取 3×3 個點裡最多的顏色（不平均，色塊才乾淨），再加外框與內框線。
// 輸入由上到下三排：顏色、法線＋深度、遮罩；輸出兩排：顏色（透明度 191 = 陣營色）、法線＋金屬
render_mode blend_disabled, unshaded;
uniform sampler2D src : filter_nearest;
uniform ivec2 frame;
uniform float hold_gap = -0.02;    // 比假人（holdout_only，遮罩 R、B 都是 1）靠前多少公尺以上，才在它上面畫外框（換穿的圖層用內框線的 0.16，外框才不會吃掉底下的臉）

struct Px { bool solid; vec3 col; vec3 nd; bool team; bool metal; float key_depth; bool soft; };

Px reduce(ivec2 p) {
	Px o;
	o.solid = false; o.col = vec3(0.0); o.nd = vec3(0.0); o.team = false; o.metal = false; o.key_depth = 99.0; o.soft = false;
	if (p.x < 0 || p.y < 0 || p.x >= frame.x * 8 || p.y >= frame.y) { return o; }
	vec3 c[9];
	float team[9];
	int n = 0;
	int keys = 0;
	int soft = 0;
	float kd = 0.0;
	vec2 mk = vec2(0.0);
	int h = frame.y * 3;
	for (int i = 0; i < 9; i++) {
		ivec2 q = p * 3 + ivec2(i % 3, i / 3);
		vec4 t = texelFetch(src, q, 0);
		if (t.a < 0.5) { continue; }
		vec3 m = texelFetch(src, q + ivec2(0, h * 2), 0).rgb;
		vec3 nd = texelFetch(src, q + ivec2(0, h), 0).rgb;
		if (m.b > 0.5) { keys++; kd += nd.b; soft += m.r > 0.5 ? 1 : 0; continue; }
		c[n] = t.rgb;
		team[n] = m.r;
		o.nd += nd;
		mk += m.rg;
		n++;
	}
	o.soft = soft * 2 > keys;
	if (keys > 4) { o.key_depth = kd / float(keys) * 8.0; }
	if (n < 4) { return o; }
	o.solid = true;
	int best = 0;
	for (int i = 0; i < n; i++) {
		int k = 0;
		for (int j = 0; j < n; j++) { k += distance(c[i], c[j]) < 0.004 ? 1 : 0; }
		if (k > best) { best = k; o.col = c[i]; o.team = team[i] > 0.5; }   // 陣營色跟著選中的顏色走，交界才不會冒出沒染色的白點
	}
	o.nd /= float(n);
	o.nd.b *= 8.0;
	o.metal = mk.y / float(n) > 0.5;
	return o;
}

const ivec2 N4[4] = { ivec2(1, 0), ivec2(-1, 0), ivec2(0, 1), ivec2(0, -1) };

void fragment() {
	ivec2 p = ivec2(FRAGCOORD.xy);
	bool second = p.y >= frame.y;
	p.y = p.y % frame.y;
	Px me = reduce(p);
	vec4 col = vec4(0.0);
	vec4 nrm = vec4(0.5, 0.5, 0.0, 1.0);
	bool inner = false;
	float low = 99.0;
	for (int i = 0; i < 4; i++) {
		ivec2 q = p + N4[i];
		if (q.x < 0 || q.x / frame.x != p.x / frame.x) { continue; }
		Px nb = reduce(q);
		if (!nb.solid) { continue; }
		if (me.solid) {
			// 內框線：旁邊的零件比自己靠前 0.16 公尺以上
			inner = inner || me.nd.b - nb.nd.b > 0.16;
		} else if (me.key_depth - nb.nd.b > (me.soft ? hold_gap : -0.02) && dot(nb.col, vec3(1.0)) < low) {
			// 外框：同色系的深色；被別的東西擋住的交界不畫
			low = dot(nb.col, vec3(1.0));
			col = vec4(nb.col * vec3(0.34, 0.32, 0.42), nb.team ? 191.0 / 255.0 : 1.0);
			nrm = vec4(nb.nd.rg, nb.metal ? 1.0 : 0.0, 1.0);
		}
	}
	if (me.solid) {
		col = vec4(me.col * (inner ? 0.62 : 1.0), me.team ? 191.0 / 255.0 : 1.0);
		nrm = vec4(me.nd.rg, me.metal ? 1.0 : 0.0, 1.0);
	}
	COLOR = second ? nrm : col;
}

// 新美術的人物（細像素、吃光）共用部分。soldier_hd（士兵 MultiMesh）與 actor_hd（玩家、坐騎）都引用這份，
// 差別只在「幀、翻轉、閃白、陣營色」從哪裡來：引用前要先定義 UNIT_FRAME、UNIT_FLIP、UNIT_FX、UNIT_TEAM。
// 圖集每格只存有圖的部分，rects 記每格在圖集上的位置：第 2n 點 = (x, y, 寬, 高)，第 2n+1 點 = 左上角相對腳底原點的 (x, y)。
// UNIT_FOOT、UNIT_SHADOW 可不定義：騎在馬上的人用，見 actor_hd。
#ifndef UNIT_FOOT
#define UNIT_FOOT vec3(0.0)
#define UNIT_SHADOW vec3(0.0)
#endif
render_mode skip_vertex_transform, cull_disabled;

#ifdef UNIT_LAYERS
// 零件疊圖：每個零件一組圖。rects 每格 6 點：第 0 點 = 整格的 (左上角 x, y, 寬, 高)，
// 第 1～5 點 = 由前往後的零件 (圖集位置 − 格內位移 x, y, 格內 x ＋ 寬 × 512 ＋ 第幾組圖 × 262144, 格內 y ＋ 高 × 512)，寬 0 = 沒有
uniform sampler2D atlas0 : source_color, filter_nearest;
uniform sampler2D normals0 : filter_nearest;
uniform sampler2D atlas1 : source_color, filter_nearest;
uniform sampler2D normals1 : filter_nearest;
uniform sampler2D atlas2 : source_color, filter_nearest;
uniform sampler2D normals2 : filter_nearest;
uniform sampler2D atlas3 : source_color, filter_nearest;
uniform sampler2D normals3 : filter_nearest;
uniform sampler2D atlas4 : source_color, filter_nearest;
uniform sampler2D normals4 : filter_nearest;
uniform sampler2D atlas5 : source_color, filter_nearest;
uniform sampler2D normals5 : filter_nearest;
#else
uniform sampler2D atlas : source_color, filter_nearest;
uniform sampler2D normals : filter_nearest;
#endif
uniform sampler2D rects : filter_nearest;
uniform float pixel_size = 0.03125;
uniform bool full_billboard = false;
uniform float pitch_comp = 0.85;
// 整張紙片沿視線往鏡頭拉近幾公尺（畫面上位置大小不變，只改深度），前腳才不會插進地面
uniform float depth_pull = 0.6;
// 坐騎才開（見 mount_lean）；ground_slope = 往前走 1 公尺地面升高幾公尺（只有玩家的坐騎會給）
uniform bool mount = false;
uniform float ground_slope = 0.0;
const float BAKE_TAN = 0.57735;       // 烘焙俯角 30 度
#include "res://shaders/ladder_pull.gdshaderinc"
#include "res://shaders/upright.gdshaderinc"
#include "res://shaders/aged.gdshaderinc"
global uniform bool hd_lit;          // 光影畫質「簡潔」= false：不吃場景燈光

varying vec3 v_team;
varying vec2 v_fx;                   // 閃白、變暗
varying vec2 v_px;                   // 相對腳底原點的像素座標（y 往下）
#ifdef UNIT_LAYERS
varying flat vec4 v_l1;
varying flat vec4 v_l2;
varying flat vec4 v_l3;
varying flat vec4 v_l4;
varying flat vec4 v_l5;

vec4 fetch_color(int slot, ivec2 p) {
	if (slot == 0) return texelFetch(atlas0, p, 0);
	if (slot == 1) return texelFetch(atlas1, p, 0);
	if (slot == 2) return texelFetch(atlas2, p, 0);
	if (slot == 3) return texelFetch(atlas3, p, 0);
	if (slot == 4) return texelFetch(atlas4, p, 0);
	return texelFetch(atlas5, p, 0);
}

vec4 fetch_normal(int slot, ivec2 p) {
	if (slot == 0) return texelFetch(normals0, p, 0);
	if (slot == 1) return texelFetch(normals1, p, 0);
	if (slot == 2) return texelFetch(normals2, p, 0);
	if (slot == 3) return texelFetch(normals3, p, 0);
	if (slot == 4) return texelFetch(normals4, p, 0);
	return texelFetch(normals5, p, 0);
}

// 這個零件在格內 p 的位置有沒有圖；有的話給顏色、圖集座標、第幾組圖
bool layer_hit(vec4 l, ivec2 p, out vec4 color, out ivec2 texel, out int slot) {
	int a = int(l.z);
	int b = int(l.w);
	ivec2 d = p - ivec2(a & 511, b & 511);
	if (d.x < 0 || d.y < 0 || d.x >= ((a >> 9) & 511) || d.y >= (b >> 9)) {
		return false;
	}
	slot = a >> 18;
	texel = ivec2(l.xy) + p;
	color = fetch_color(slot, texel);
	return color.a >= 0.5;
}
#endif
varying flat vec4 v_rect;            // 這一格在圖集上的位置
varying flat vec2 v_off;             // 這一格左上角的像素座標
varying flat float v_lean;           // 往圖的右邊每移 1 像素，要多抬高幾像素

// 馬身很長，斜向的圖裡「前腳比後腳高（低）多少」是照 30 度俯角烘死的。鏡頭壓低時地面在畫面上變扁，
// 前腳卻還是抬那麼高，看起來就像前腳離地、用後腳立起來跑。這裡算出目前俯角該有的高低差，在 fragment 逐欄上下移。
float mount_lean(int col, float depth_rise) {
	float d = depth_rise - BAKE_TAN;
	d *= d > 0.0 ? 0.5 : 1.0;          // 往下看時只補一半，全補馬身會被拉得很長
	float g = clamp(ground_slope, -0.6, 0.6);
	if (col == 1) return -d + g * 1.4142;
	if (col == 2) return g;
	if (col == 3) return d + g * 1.4142;
	if (col == 5) return -d - g * 1.4142;
	if (col == 6) return -g;
	if (col == 7) return d - g * 1.4142;
	return 0.0;
}

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	int f = int(UNIT_FRAME + 0.5);
#ifdef UNIT_LAYERS
	ivec2 cell = ivec2((f % 8) * 6, f / 8);
	vec4 r = texelFetch(rects, cell, 0);
	v_off = r.xy;
	r.xy = vec2(0.0);
	v_l1 = texelFetch(rects, cell + ivec2(1, 0), 0);
	v_l2 = texelFetch(rects, cell + ivec2(2, 0), 0);
	v_l3 = texelFetch(rects, cell + ivec2(3, 0), 0);
	v_l4 = texelFetch(rects, cell + ivec2(4, 0), 0);
	v_l5 = texelFetch(rects, cell + ivec2(5, 0), 0);
#else
	ivec2 cell = ivec2((f % 8) * 2, f / 8);
	vec4 r = texelFetch(rects, cell, 0);
	v_off = texelFetch(rects, cell + ivec2(1, 0), 0).xy;
#endif
	v_rect = r;
	v_lean = 0.0;
	vec2 px = v_off + UV * r.zw;
	bool shadow = distance(MAIN_CAM_INV_VIEW_MATRIX[2].xyz, INV_VIEW_MATRIX[2].xyz) > 0.001;
	if (mount && !shadow) {
		// 1 公尺的地面深度在畫面上多高 ÷ 1 公尺的紙片在畫面上多高
		float se = clamp(-normalize(origin - INV_VIEW_MATRIX[3].xyz).y, 0.0, 1.0);
		float ce = sqrt(1.0 - se * se);
		v_lean = mount_lean(f % 8, full_billboard ? se : se / mix(max(ce, 0.5), 1.0, pitch_comp));
		float grow = ceil(abs(v_lean) * max(abs(v_off.x), abs(v_off.x + r.z)));
		px.y += UV.y > 0.5 ? grow : -grow;
	}
	v_px = px;
	vec2 v = vec2(UNIT_FLIP > 0.5 ? -px.x : px.x, -px.y) * pixel_size;
	vec3 right = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z));
	vec3 axis = upright_axis(origin + UNIT_FOOT - INV_VIEW_MATRIX[3].xyz, INV_VIEW_MATRIX[1].xyz, pitch_comp);
	vec3 world;
	if (shadow) {
		// 畫影子時紙片面向太陽，影子才不會變成一條線
		world = origin + UNIT_SHADOW + right * v.x + vec3(0.0, v.y * 1.12, 0.0);
	} else if (full_billboard) {
		world = origin + INV_VIEW_MATRIX[0].xyz * v.x + INV_VIEW_MATRIX[1].xyz * v.y;
	} else {
		world = origin + right * v.x + axis * v.y;
	}
	VERTEX = (VIEW_MATRIX * vec4(world, 1.0)).xyz;
	if (!shadow && on_ladder(origin)) {
		vec3 head = full_billboard ? origin + INV_VIEW_MATRIX[1].xyz * 2.0 : origin + normalize(axis) * 2.0 * mix(1.0, 2.0, pitch_comp);
		VERTEX *= ladder_pull(origin, head, INV_VIEW_MATRIX[3].xyz);
	} else if (!shadow) {
		float d = max(length((VIEW_MATRIX * vec4(origin, 1.0)).xyz), 0.001);
		VERTEX *= max(d - depth_pull, d * 0.5) / d;
	}
	NORMAL = vec3(0.0, 0.0, 1.0);
	v_team = UNIT_TEAM;
	v_fx = UNIT_FX;
}

void fragment() {
	// 整欄像素一起移，像素保持方正
	vec2 q = v_px - v_off;
	q.y += round(v_lean * (floor(v_px.x) + 0.5));
	if (q.y < 0.0 || q.y >= v_rect.w) {
		discard;
	}
	ivec2 texel = ivec2(v_rect.xy + clamp(q, vec2(0.0), v_rect.zw - 0.5));
#ifdef UNIT_LAYERS
	ivec2 p = texel;
	vec4 t;
	int slot;
	if (!layer_hit(v_l1, p, t, texel, slot) && !layer_hit(v_l2, p, t, texel, slot) && !layer_hit(v_l3, p, t, texel, slot)
			&& !layer_hit(v_l4, p, t, texel, slot) && !layer_hit(v_l5, p, t, texel, slot)) {
		discard;
	}
#else
	vec4 t = texelFetch(atlas, texel, 0);
	if (t.a < 0.5) {
		discard;
	}
#endif
	vec3 c = (t.a < 0.9 ? t.rgb * v_team : t.rgb) * vec3(1.0, 0.97, 0.92);
	c = aged(c, -v_px.y * pixel_size - (UNIT_FOOT).y, vec2(texel));
	c *= 1.0 - v_fx.y * 0.45;
#ifdef UNIT_MODULATE
	c *= UNIT_MODULATE;
#endif
#ifdef UNIT_LAYERS
	vec3 n = fetch_normal(slot, texel).rgb;
#else
	vec3 n = texelFetch(normals, texel, 0).rgb;
#endif
	if (hd_lit) {
		ALBEDO = c;
		vec2 xy = n.rg * 2.0 - 1.0;
		if (!FRONT_FACING) {
			xy.x = -xy.x;
		}
		NORMAL = normalize(vec3(xy, sqrt(max(0.05, 1.0 - dot(xy, xy)))));
		ROUGHNESS = mix(1.0, 0.4, n.b);
		// 查影子的位置往上、往鏡頭移一點，人才不會被自己的影子蓋住
		LIGHT_VERTEX = VERTEX + (VIEW_MATRIX * vec4(0.0, 0.25, 0.0, 0.0)).xyz + vec3(0.0, 0.0, 0.7);
		EMISSION = c * v_fx.x * 1.4;
	} else {
		ALBEDO = vec3(0.0);
		ROUGHNESS = 1.0;
		EMISSION = c * 0.95 * mix(1.0, 4.6, v_fx.x);
	}
	SPECULAR = 0.0;
}

void light() {
	// 分幾階的明暗，保持像素畫的乾淨色塊；金屬多一階高光
	float nl = dot(NORMAL, LIGHT) * 0.5 + 0.5;
	float b = nl > 0.72 ? 1.05 : (nl > 0.46 ? 0.62 : (nl > 0.25 ? 0.25 : 0.06));
	if (ROUGHNESS < 0.7 && dot(NORMAL, normalize(LIGHT + VIEW)) > 0.93) {
		b += 0.4;
	}
	DIFFUSE_LIGHT += b * ATTENUATION * LIGHT_COLOR / PI;
}

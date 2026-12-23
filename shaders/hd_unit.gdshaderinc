// 新美術的人物（細像素、吃光）共用部分。soldier_hd（士兵 MultiMesh）與 actor_hd（玩家、坐騎）都引用這份，
// 差別只在「幀、翻轉、閃白、陣營色」從哪裡來：引用前要先定義 UNIT_FRAME、UNIT_FLIP、UNIT_FX、UNIT_TEAM。
// 圖集每格只存有圖的部分，rects 記每格在圖集上的位置：第 2n 點 = (x, y, 寬, 高)，第 2n+1 點 = 左上角相對腳底原點的 (x, y)。
// UNIT_FOOT、UNIT_SHADOW 可不定義：騎在馬上的人用，見 actor_hd。
#ifndef UNIT_FOOT
#define UNIT_FOOT vec3(0.0)
#define UNIT_SHADOW vec3(0.0)
#endif
render_mode skip_vertex_transform, cull_disabled;

uniform sampler2D atlas : source_color, filter_nearest;
uniform sampler2D normals : filter_nearest;
uniform sampler2D rects : filter_nearest;
uniform float pixel_size = 0.03125;
uniform bool full_billboard = false;
uniform float pitch_comp = 0.85;
// 整張紙片沿視線往鏡頭拉近幾公尺（畫面上位置大小不變，只改深度），前腳才不會插進地面
uniform float depth_pull = 0.6;
#include "res://shaders/ladder_pull.gdshaderinc"
#include "res://shaders/upright.gdshaderinc"
global uniform bool hd_lit;          // 光影畫質「簡潔」= false：不吃場景燈光

varying vec3 v_team;
varying vec2 v_fx;                   // 閃白、變暗

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	int f = int(UNIT_FRAME + 0.5);
	ivec2 cell = ivec2((f % 8) * 2, f / 8);
	vec4 r = texelFetch(rects, cell, 0);
	vec2 px = texelFetch(rects, cell + ivec2(1, 0), 0).xy + UV * r.zw;
	UV = (r.xy + UV * r.zw) / vec2(textureSize(atlas, 0));
	vec2 v = vec2(UNIT_FLIP > 0.5 ? -px.x : px.x, -px.y) * pixel_size;
	vec3 right = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z));
	bool shadow = distance(MAIN_CAM_INV_VIEW_MATRIX[2].xyz, INV_VIEW_MATRIX[2].xyz) > 0.001;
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
	vec4 t = texture(atlas, UV);
	if (t.a < 0.5) {
		discard;
	}
	vec3 c = (t.a < 0.9 ? t.rgb * v_team : t.rgb) * vec3(1.0, 0.97, 0.92);
	c *= 1.0 - v_fx.y * 0.45;
#ifdef UNIT_MODULATE
	c *= UNIT_MODULATE;
#endif
	vec3 n = texture(normals, UV).rgb;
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

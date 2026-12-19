// 士兵 MultiMesh 用的 Y 軸 Billboard 著色器。
// 每個實例：transform 的位移 = 腳底位置；INSTANCE_CUSTOM = (幀編號 列*8+欄, 水平翻轉, 閃白, 變暗)；
// COLOR = 陣營色。貼圖裡純白 (1,1,1) 的像素才換成陣營色（調色盤交換），其他顏色保持原樣。
shader_type spatial;
render_mode unshaded, cull_disabled, skip_vertex_transform;

uniform sampler2D atlas : source_color, filter_nearest;
uniform vec2 grid = vec2(8.0, 4.0);
// false = Y 軸 Billboard（直立紙片，上方向修正成畫面垂直，畫面邊緣不會往外倒）；true = 完全面向相機（畫面上永遠直立）
uniform bool full_billboard = false;
// 預渲染圖：陣營色遮罩編在透明度（約 0.75 = 這個像素乘上陣營色，保留原本明暗）
uniform bool alpha_team_mask = false;
// 俯角補償：相機越往下看，Y 軸 Billboard 越扁，依俯角把高度拉長（腳底不動）。0 = 關
uniform float pitch_comp = 0.85;
// 完全面向相機時，紙片幾乎貼平地面（俯角越大越平），腳邊會被地面、城牆走道蓋掉，看起來人飄在陰影上方。
// 把深度往相機拉近這麼多公尺（沿著相機到腳底的視線等比縮放，畫面上的位置與大小完全不變，只改深度）
uniform float depth_pull = 0.6;

// 攻城戰雲梯（2026-12-19）：梯子斜靠在城牆上，紙片人卻是直立的，從城內往外看時梯子（比人更靠近鏡頭的那段）
// 會畫在爬梯的人前面，人看起來不在梯子上。爬梯的人改成：畫面上的位置大小不變，深度放到「梯面往鏡頭那側 ladder_gap 公尺」，
// 所以梯子永遠不會蓋住爬梯的人，但城牆、城垛、梯頂守軍照樣會擋（深度跟梯子一樣）。
// ladder_geo = (梯腳 x, 城牆外側面 x, 地面基準 y, 牆高)；ladder_z = 各道梯子的 z（沒用到的填很大的數）
uniform bool ladder_on = false;
uniform vec4 ladder_geo = vec4(0.0);
uniform vec4 ladder_z = vec4(1e9);
uniform float ladder_gap = 0.35;
uniform float ladder_max_pull = 1.5;

varying vec4 v_color;
varying vec2 v_fx;

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	vec3 world;
	if (full_billboard) {
		world = origin + INV_VIEW_MATRIX[0].xyz * VERTEX.x + INV_VIEW_MATRIX[1].xyz * VERTEX.y;
	} else {
		vec3 cam_right = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z));
		// 「上」不用世界正上方：往下看時，畫面左右兩側的直立紙片會沿透視往外倒（看起來斜斜扁扁一條，2026-12-19）。
		// 改用「投影後剛好在畫面上垂直」的方向：相機→腳底的視線與相機上方向張成的平面裡，最接近世界正上方的那個方向。
		// 畫面正中央就是世界正上方（跟以前一樣）；越往畫面邊緣越往視線方向偏一點，抵消透視傾斜，人在畫面上永遠直立。
		vec3 ray = origin - INV_VIEW_MATRIX[3].xyz;
		vec3 n = cross(ray, INV_VIEW_MATRIX[1].xyz);
		vec3 up = vec3(0.0, 1.0, 0.0);
		float nl = length(n);
		if (nl > 0.0001) {
			n /= nl;
			up = normalize(up - n * n.y);
		}
		// 俯角補償改成看「這個人」被看的角度（以前用相機整體俯角）：畫面中央跟以前一樣，
		// 畫面下緣（看得比較正上方）的人不會被壓得矮矮的，上緣的人也不會拉太長
		vec3 rn = normalize(ray);
		float cos_p = sqrt(max(1.0 - pow(dot(up, rn), 2.0), 0.0));
		float stretch = mix(1.0, 1.0 / max(cos_p, 0.5), pitch_comp);
		world = origin + cam_right * VERTEX.x + up * (VERTEX.y * stretch);
	}
	bool climbing = false;
	float pull_k = 1.0;
	if (ladder_on && origin.x > ladder_geo.x - 0.05 && origin.x < ladder_geo.y + 0.05) {
		vec4 dz = abs(ladder_z - vec4(origin.z));
		float t = clamp((origin.x - ladder_geo.x) / max(ladder_geo.y - ladder_geo.x, 0.01), 0.0, 1.0);
		// 只算真的在梯子上的人：站在梯子正中線上、而且離地（排隊的人在梯腳外面、不會剛好在中線上）
		climbing = min(min(dz.x, dz.y), min(dz.z, dz.w)) < 0.05 && origin.y > ladder_geo.z + ladder_geo.w * t * 0.5 + 0.15;
	}
	if (climbing) {
		// 整張紙片沿著視線等比例往鏡頭拉（畫面上的位置大小不變、圖不會變形），拉到腳底與頭頂都在梯面靠鏡頭那側
		vec3 cam = INV_VIEW_MATRIX[3].xyz;
		vec3 ln = normalize(vec3(-ladder_geo.w, ladder_geo.y - ladder_geo.x, 0.0));   // 梯面法線（朝城外、朝上）
		float side = dot(cam - origin, ln) >= 0.0 ? 1.0 : -1.0;
		float plane = dot(origin + ln * (ladder_gap * side) - cam, ln);
		vec3 head = full_billboard ? origin + INV_VIEW_MATRIX[1].xyz * 2.0 : origin + vec3(0.0, 2.0 * mix(1.0, 2.0, pitch_comp), 0.0);
		float df = dot(origin - cam, ln);
		float dh = dot(head - cam, ln);
		if (abs(df) > 0.0001) {
			pull_k = min(pull_k, plane / df);
		}
		if (abs(dh) > 0.0001) {
			pull_k = min(pull_k, plane / dh);
		}
		// 最多拉近 ladder_max_pull 公尺：拉太多會跑到景深的近景模糊裡、也會蓋到城垛
		float d0 = max(length(origin - cam), 0.001);
		pull_k = clamp(pull_k, max(d0 - ladder_max_pull, d0 * 0.5) / d0, 1.0);
	}
	VERTEX = (VIEW_MATRIX * vec4(world, 1.0)).xyz * pull_k;
	if (full_billboard && !climbing) {
		float d = length((VIEW_MATRIX * vec4(origin, 1.0)).xyz);
		VERTEX *= max(d - depth_pull, d * 0.5) / max(d, 0.001);
	}
	NORMAL = vec3(0.0, 0.0, 1.0);
	float frame = INSTANCE_CUSTOM.x;
	vec2 uv = UV;
	if (INSTANCE_CUSTOM.y > 0.5) {
		uv.x = 1.0 - uv.x;
	}
	float col = mod(frame, grid.x);
	float row = floor(frame / grid.x + 0.001);
	UV = (vec2(col, row) + uv) / grid;
	// 實例顏色以 sRGB 給定（與 Sprite3D.modulate 一致），轉成線性空間
	v_color = vec4(pow(COLOR.rgb, vec3(2.2)), COLOR.a);
	v_fx = INSTANCE_CUSTOM.zw;
}

void fragment() {
	vec4 tex = texture(atlas, UV);
	if (tex.a < 0.5) {
		discard;
	}
	vec3 col;
	if (alpha_team_mask) {
		float team = step(tex.a, 0.9);
		col = mix(tex.rgb, tex.rgb * v_color.rgb, team);
	} else {
		float team_mask = step(0.99, min(min(tex.r, tex.g), tex.b));
		col = mix(tex.rgb, v_color.rgb, team_mask);
	}
	// 受擊閃白：和 Sprite3D 後端的 modulate = (2,2,2) 一樣是「整體調亮」（sRGB 值 ×2 ≈ 線性值 ×4.6），
	// 暗部細節還在；以前是直接混成一片純白，打到人時看起來像整個人閃一下不見
	col *= mix(1.0, 4.6, v_fx.x);
	col *= 1.0 - v_fx.y * 0.45;
	ALBEDO = col;
}

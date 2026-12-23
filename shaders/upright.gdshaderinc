// 直立紙片的「上」方向（長度 = 拉高倍率）。soldier_billboard 與新美術 hd_unit 共用；GameConfig.upright_axis 是同一套公式，要一起改。
// 1. 畫面兩側的直立紙片會沿透視往外倒，所以「上」改成投影後剛好在畫面上垂直、又最接近世界正上方的方向。
// 2. 看得越斜，紙片在畫面上越扁，依這個人被看的角度拉高（comp）。
// 3. 看得比 60 度更陡時，光靠拉高不夠（正上方看直立紙片只剩一條線）：紙片往鏡頭傾斜，
//    畫面上的高度維持跟 60 度時一樣，越接近正上方越貼近「完全面向相機」，中間沒有突然切換。
const float UPRIGHT_MIN = 0.5;       // 紙片在畫面上至少留下的高度比例（拉高之前），0.5 = 60 度

vec3 upright_axis(vec3 ray, vec3 cam_up, float comp) {
	vec3 rn = normalize(ray);
	vec3 p = normalize(cam_up - rn * dot(cam_up, rn));       // 垂直視線、在畫面上朝上
	vec3 up = vec3(0.0, 1.0, 0.0);
	up -= cross(rn, p) * dot(up, cross(rn, p));
	up /= max(length(up), 0.0001);
	float a = dot(up, p);
	float b = dot(up, rn);
	if (a < UPRIGHT_MIN) {
		b = sign(b) * sqrt(1.0 - UPRIGHT_MIN * UPRIGHT_MIN) * max(a, 0.0) / UPRIGHT_MIN;
		a = UPRIGHT_MIN;
	}
	return (p * a + rn * b) * mix(1.0, 1.0 / a, comp);
}

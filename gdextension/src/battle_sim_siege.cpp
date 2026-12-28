// 戰場運算引擎：第 4 步，攻城戰的士兵運算。
//
// 逐行對照 GDScript 參考版：
// - scripts/siege/siege_map.gd 的士兵查詢（floor_y、zone_of、zone_of_point、nearest_ladder、nearest_ramp、waypoint、
//   ramp_detour、_segment_hits_box、crosses_wall、_best_ladder、_to_ladder_up、_through_gate、resolve 與三個
//   _resolve_*、blocks_arrow）
// - scripts/battle/battle_manager.gd 攻城段落（_target_zone、_ladder_pref、_siege_can_target、_siege_can_target_player、
//   _siege_mode、_siege_objective、_arc_walled、雲梯排隊 _build_ladder_queue／_ladder_foot_busy／_ladder_ahead_limit／
//   _ladder_top_blocked），以及 _move_and_fight、_move_one 的攻城分支
// --sim=check 會逐值比對。
//
// 和野戰不同：攻城戰每個士兵決策完立刻移動（後面的士兵看到前面士兵這一步移動後的位置），
// 騎兵衝撞、玩家騎馬衝撞的傷害也是當場結算（和 GDScript 版一樣），只有特效與玩家統計記成事件。
// 城牆、城門、雲梯、坡道的位置與尺寸由 GDScript 在開戰時從 SiegeLayout 傳進來（siege_setup），城門是否已破、攻城槌位置每步傳進來。
#include "battle_sim_run.h"

#include <godot_cpp/core/class_db.hpp>

using namespace godot;

namespace {

// Godot 的 fposmod（double 版）
inline double fposmod_d(double x, double y) {
	double value = std::fmod(x, y);
	if ((value < 0 && y > 0) || (value > 0 && y < 0)) {
		value += y;
	}
	value += 0.0;
	return value;
}

inline bool approx_eq_s(double a, double b) {
	if (a == b) {
		return true;
	}
	double tol = 0.00001 * std::fabs(a);
	if (tol < 0.00001) {
		tol = 0.00001;
	}
	return std::fabs(a - b) < tol;
}

inline double wrapf_s(double value, double mn, double mx) {
	double range = mx - mn;
	if (std::fabs(range) < 0.00001) {
		return mn;
	}
	double result = value - (range * std::floor((value - mn) / range));
	if (approx_eq_s(result, mx)) {
		return mn;
	}
	return result;
}

inline double lerp_s(double a, double b, double w) {
	return a + (b - a) * w;
}

// GDScript 的 Vector2(x, z).length()：分量先轉成 float
inline double vlen2(double x, double z) {
	return (double)Vector2((real_t)x, (real_t)z).length();
}

inline Vector3 v3(double x, double y, double z) {
	return Vector3((real_t)x, (real_t)y, (real_t)z);
}

// SiegeMap._segment_hits_box：線段 (ax,az)-(bx,bz) 是否穿過矩形 x∈[x0,x1]、|z|<half（Liang–Barsky 裁切）
bool segment_hits_box(double ax, double az, double bx, double bz, double x0, double x1, double half) {
	double t0 = 0.0;
	double t1 = 1.0;
	double dx = bx - ax;
	double dz = bz - az;
	for (int k = 0; k < 4; k++) {
		double pp;
		double qq;
		switch (k) {
			case 0:
				pp = -dx;
				qq = ax - x0;
				break;
			case 1:
				pp = dx;
				qq = x1 - ax;
				break;
			case 2:
				pp = -dz;
				qq = az + half;
				break;
			default:
				pp = dz;
				qq = half - az;
				break;
		}
		if (std::fabs(pp) < 1e-6) {
			if (qq < 0.0) {
				return false;
			}
			continue;
		}
		double t = qq / pp;
		if (pp < 0.0) {
			t0 = maxd(t0, t);
		} else {
			t1 = mind(t1, t);
		}
		if (t0 > t1) {
			return false;
		}
	}
	return t1 - t0 > 1e-4;
}

} // namespace

void BattleSim::siege_setup(const PackedFloat64Array &p_consts, const PackedFloat64Array &p_ladder_z,
		const PackedFloat64Array &p_ramp_z) {
	sg_ready = false;
	if (p_consts.size() < 31 || p_ladder_z.size() < 1 || p_ramp_z.size() < 1) {
		ERR_PRINT("BattleSim.siege_setup: 參數不足");
		return;
	}
	const double *c = p_consts.ptr();
	sg_wall_x0 = c[0];
	sg_wall_x1 = c[1];
	sg_walk_x0 = c[2];
	sg_wall_h = c[3];
	sg_parapet_h = c[4];
	sg_gate_half = c[5];
	sg_gate_tunnel_h = c[6];
	sg_ladder_run = c[7];
	sg_ladder_half = c[8];
	sg_ladder_speed = c[9];
	sg_ramp_run = c[10];
	sg_ramp_half = c[11];
	sg_bastion_x0 = c[12];
	sg_bastion_x1 = c[13];
	sg_bastion_z0 = c[14];
	sg_bastion_z1 = c[15];
	sg_ram_len = c[16];
	sg_ram_half_w = c[17];
	k_ladder_deal_mult = c[18];
	k_wall_arrow_mult = c[19];
	k_ladder_gap = c[20];
	role_normal = (int)c[21];
	role_ram = (int)c[22];
	src_charge = (int)c[23];
	zn_out = (int)c[24];
	zn_in = (int)c[25];
	zn_wall = (int)c[26];
	zn_ladder = (int)c[27];
	k_fall_vx = c[28];
	k_fall_vy = c[29];
	k_fall_g = c[30];
	if (p_consts.size() >= 36) {
		sg_tower_h = c[31];
		sg_tower_x0 = c[32];
		sg_tower_x1 = c[33];
		sg_stair_run = c[34];
		sg_stair_z1 = c[35];
	}
	if (p_consts.size() >= 39) {
		sg_roof_eave = c[36];
		sg_roof_ridge = c[37];
		sg_roof_eave_y = c[38];
	}
	if (p_consts.size() >= 42) {
		sg_crenel = c[39] != 0.0;
		sg_sill_h = c[40];
		sg_strike_h = c[41];
	} else {
		sg_crenel = false;
	}
	if (p_consts.size() >= 45) {
		sg_gate_z = c[42];
		sg_inner_x = c[43];
		sg_inner_half = c[44];
	}
	sg_nav_fix = p_consts.size() >= 46 && c[45] != 0.0;
	role_yard = p_consts.size() >= 47 ? (int)c[46] : -1;
	for (int k = 0; k < 8; k++) {
		sg_belfry[k] = p_consts.size() >= 59 + k && c[58 + k] != 0.0;
	}
	if (p_consts.size() >= 52) {
		sg_bel_hl = c[47];
		sg_bel_hw = c[48];
		sg_bel_top = c[49];
		sg_bel_climb = c[50];
		sg_bel_gap = c[51];
	}
	if (p_consts.size() >= 58) {
		sg_moat_x0 = c[52];
		sg_moat_x1 = c[53];
		sg_moat_bridge = c[54];
		sg_moat_fill = c[55];
		sg_moat_wait = c[56];
		sg_moat_look = c[57];
	}
	sg_ladder_z.assign(p_ladder_z.ptr(), p_ladder_z.ptr() + p_ladder_z.size());
	sg_ramp_z.assign(p_ramp_z.ptr(), p_ramp_z.ptr() + p_ramp_z.size());
	sg_ready = dc_ready;
}

// ---------------------------------------------------------------------------
// SiegeMap 的士兵查詢
// ---------------------------------------------------------------------------
// SiegeMap.in_tower_top / in_stair / on_tower / tower_split（城門塔樓頂與樓梯，2026-12-16）
bool DecideRun::in_tower_top(const Vector3 &p) const {
	double az = std::fabs((double)p.z - b.sg_gate_z);
	return az >= b.sg_bastion_z0 && az <= b.sg_bastion_z1 && (double)p.x >= b.sg_tower_x0 && (double)p.x <= b.sg_tower_x1;
}

bool DecideRun::in_stair(const Vector3 &p) const {
	double az = std::fabs((double)p.z - b.sg_gate_z);
	return az > b.sg_bastion_z1 && az <= b.sg_stair_z1 && (double)p.x >= b.sg_walk_x0 && (double)p.x <= b.sg_tower_x1;
}

bool DecideRun::on_tower(const Vector3 &p) const {
	return in_tower_top(p) || in_stair(p);
}

bool DecideRun::tower_split(const Vector3 &a, const Vector3 &c) const {
	bool ha = on_tower(a);
	bool hb = on_tower(c);
	if (ha != hb) {
		return true;
	}
	return ha && signd((double)a.z - b.sg_gate_z) != signd((double)c.z - b.sg_gate_z);
}

// SiegeMap.tower_route
Vector3 DecideRun::tower_route(const Vector3 &p, const Vector3 &goal, bool goal_on_wall) {
	last_climb = 0;
	bool ph = on_tower(p);
	bool gh = goal_on_wall && on_tower(goal);
	if (ph && gh && signd((double)p.z - b.sg_gate_z) == signd((double)goal.z - b.sg_gate_z)) {
		return goal;
	}
	double fx = (b.sg_walk_x0 + b.sg_tower_x1) * 0.5;
	if (ph) {
		if ((double)p.x < b.sg_walk_x0 + 0.4) {
			return v3(fx, 0, b.sg_gate_z + signd((double)p.z - b.sg_gate_z) * (b.sg_bastion_z1 - 0.4));
		}
		return v3(fx, 0, b.sg_gate_z + signd((double)p.z - b.sg_gate_z) * (b.sg_stair_z1 + 1.0));
	}
	double s = signd((double)goal.z - b.sg_gate_z);
	double footz = b.sg_gate_z + s * (b.sg_stair_z1 + 0.6);
	if (std::fabs((double)p.z - b.sg_gate_z) >= b.sg_stair_z1 - 0.2 && signd((double)p.z - b.sg_gate_z) == s && vlen2((double)p.x - fx, (double)p.z - footz) < 1.2) {
		last_climb = 1;
		return v3(fx, 0, b.sg_gate_z + s * (b.sg_bastion_z1 - 0.6));
	}
	return v3(fx, 0, footz);
}

double DecideRun::floor_y(int level, const Vector3 &p) const {
	switch (level) {
		case 1:
			if ((double)p.x > b.sg_wall_x1) {
				return sg_base_y + b.sg_wall_h * clampd(1.0 - ((double)p.x - b.sg_wall_x1) / b.sg_ramp_run, 0.0, 1.0);
			}
			if (in_tower_top(p)) {
				return sg_base_y + b.sg_wall_h + b.sg_tower_h;
			}
			if (in_stair(p)) {
				return sg_base_y + b.sg_wall_h + b.sg_tower_h * clampd((b.sg_stair_z1 - std::fabs((double)p.z - b.sg_gate_z)) / b.sg_stair_run, 0.0, 1.0);
			}
			return sg_base_y + b.sg_wall_h;
		case 2: {
			double t = clampd(((double)p.x - (b.sg_wall_x0 - b.sg_ladder_run)) / b.sg_ladder_run, 0.0, 1.0);
			return lerp_s(b._height(p.x, p.z), sg_base_y + b.sg_wall_h, t);
		}
		default:
			break;
	}
	if (in_moat(p) && moat_open(p.z)) {
		return sg_base_y;   // 橋面、填平的地方
	}
	return b._height(p.x, p.z);
}

// SiegeMap._moat_nearest / moat_open / moat_steer / _moat_wait（護城河，2026-12-25）
int DecideRun::moat_nearest(double z) const {
	int best = -1;
	for (int c = 0; c < (int)b.sg_ladder_z.size() && c < SG_MAX_LADDERS; c++) {
		if (moat_gap(c) > 0.0 && std::fabs(z - moat_gap_z(c)) < std::fabs(z - moat_gap_z(best))) {
			best = c;
		}
	}
	return best;
}

bool DecideRun::moat_open(double z) const {
	int c = moat_nearest(z);
	return std::fabs(z - moat_gap_z(c)) < moat_gap(c);
}

Vector3 DecideRun::moat_steer(const Vector3 &p, const Vector3 &desired) const {
	if (!has_moat()) {
		return desired;
	}
	double d = (double)Vector2(desired.x, desired.z).length();
	if (d < 0.05) {
		return desired;
	}
	int c = moat_nearest(p.z);
	double cz = moat_gap_z(c);
	double half = moat_gap(c) - 0.6;
	double z_in = clampd(p.z, cz - half, cz + half);
	bool west = (double)p.x <= b.sg_moat_x0 && desired.x > 0.0f && (double)p.x > b.sg_moat_x0 - b.sg_moat_look;
	bool east = (double)p.x >= b.sg_moat_x1 && desired.x < 0.0f && (double)p.x < b.sg_moat_x1 + b.sg_moat_look;
	if (z_in == (double)p.z || !(west || east || in_moat(p))) {
		return desired;
	}
	if (std::fabs((double)p.z - cz) < moat_gap(c)) {
		return v3(signd(desired.x), 0, signd(cz - (double)p.z)).normalized() * (real_t)d;
	}
	return v3((west ? b.sg_moat_x0 - 0.8 : b.sg_moat_x1 + 0.8) - (double)p.x, 0, z_in - (double)p.z).normalized() * (real_t)d;
}

Vector3 DecideRun::moat_wait(const Vector3 &p, double lz) {
	last_queue = true;
	return v3(b.sg_moat_x0 - b.sg_moat_wait, 0, lz + clampd((double)p.z - lz, -1.8, 1.8));
}

int DecideRun::zone_of(int level, double x) const {
	switch (level) {
		case 1:
			return b.zn_wall;
		case 2:
			return b.zn_ladder;
		default:
			break;
	}
	return x < (b.sg_wall_x0 + b.sg_wall_x1) * 0.5 ? b.zn_out : b.zn_in;
}

int DecideRun::zone_of_point(const Vector3 &p) const {
	double above = (double)p.y - sg_base_y;
	if (above > 2.2) {
		int nl = nearest_ladder(p.z);
		if ((double)p.x < b.sg_walk_x0 - 0.1 && nl >= 0 && std::fabs((double)p.z - b.sg_ladder_z[nl]) < b.sg_ladder_half + 0.3) {
			return b.zn_ladder;
		}
		if ((double)p.x >= b.sg_wall_x0 - 0.2) {
			return b.zn_wall;
		}
		return b.zn_ladder;
	}
	return (double)p.x < (b.sg_wall_x0 + b.sg_wall_x1) * 0.5 ? b.zn_out : b.zn_in;
}

int DecideRun::nearest_ladder(double z) const {
	int best = 0;
	for (int k = 0; k < (int)b.sg_ladder_z.size(); k++) {
		if (std::fabs(z - b.sg_ladder_z[k]) < std::fabs(z - b.sg_ladder_z[best])) {
			best = k;
		}
	}
	return best;
}

int DecideRun::nearest_ramp(double z, double goal_z) const {
	int best = 0;
	double best_c = INF_D;
	for (int k = 0; k < (int)b.sg_ramp_z.size(); k++) {
		double c = std::fabs(z - b.sg_ramp_z[k]) + std::fabs(goal_z - b.sg_ramp_z[k]);
		if (c < best_c) {
			best_c = c;
			best = k;
		}
	}
	return best;
}

int DecideRun::best_ladder(double z, double goal_z) const {
	int best = 0;
	double best_c = INF_D;
	for (int k = 0; k < (int)b.sg_ladder_z.size(); k++) {
		double c = std::fabs(z - b.sg_ladder_z[k]) + std::fabs(goal_z - b.sg_ladder_z[k]);
		if (c < best_c) {
			best_c = c;
			best = k;
		}
	}
	return best;
}

Vector3 DecideRun::waypoint(int level, const Vector3 &p, Vector3 goal, int goal_zone, int p_ladder_pref, bool no_ladder) {
	Vector3 w = waypoint_raw(level, p, goal, goal_zone, p_ladder_pref, no_ladder);
	return level == 1 && last_climb == 0 ? tower_detour(p, w) : w;
}

// SiegeMap.tower_detour：牆頂上直走會撞到城門塔樓 → 先靠到城內那側的走道再走過去
Vector3 DecideRun::tower_detour(const Vector3 &p, const Vector3 &goal) const {
	if (!b.sg_nav_fix || (double)p.x > b.sg_wall_x1 || on_tower(p)) {
		return goal;
	}
	double zc = (b.sg_bastion_z0 + b.sg_stair_z1) * 0.5;
	double half = (b.sg_stair_z1 - b.sg_bastion_z0) * 0.5;
	double lane = (b.sg_tower_x1 + b.sg_wall_x1) * 0.5;
	for (int si = 0; si < 2; si++) {
		double c = b.sg_gate_z + (si == 0 ? -1.0 : 1.0) * zc;
		if (segment_hits_box(p.x, (double)p.z - c, goal.x, (double)goal.z - c, b.sg_tower_x0 - 1.0, b.sg_tower_x1 + 0.4, half + 0.4)) {
			if ((double)p.x < lane - 0.3) {
				return v3(lane, 0, p.z);
			}
			return v3(lane, 0, c + signd((double)goal.z - (double)p.z) * (half + 1.0));
		}
	}
	return goal;
}

Vector3 DecideRun::waypoint_raw(int level, const Vector3 &p, Vector3 goal, int goal_zone, int p_ladder_pref, bool no_ladder) {
	last_climb = 0;
	last_queue = false;
	int z = zone_of(level, p.x);
	if (no_ladder) {
		if (z == b.zn_wall && (goal_zone == b.zn_out || goal_zone == b.zn_ladder)) {
			goal_zone = b.zn_in;
			goal = v3(b.sg_wall_x1 + b.sg_ramp_run + 3.0, 0, goal.z);
		} else if (z == b.zn_out && (goal_zone == b.zn_wall || goal_zone == b.zn_ladder)) {
			return sg_gate_broken ? through_gate(p, 1.0) : p;
		}
	}
	if (level == 0 && (goal_zone == b.zn_out || goal_zone == b.zn_in) && crosses_wall(p, goal) && sg_gate_broken) {
		// 地面上要穿過城牆（目標在門洞裡或另一邊）：城門破了先走到門洞口；沒破就照下面爬梯／走坡道上牆
		double side = (double)p.x < (b.sg_wall_x0 + b.sg_wall_x1) * 0.5 ? -1.0 : 1.0;
		return v3(side < 0.0 ? b.sg_bastion_x0 - 1.0 : b.sg_wall_x1 + 2.0, 0, b.sg_gate_z);
	}
	if (level == 1 && ((goal_zone != b.zn_wall && on_tower(p)) || (goal_zone == b.zn_wall && tower_split(p, goal)))) {
		return tower_route(p, goal, goal_zone == b.zn_wall);
	}
	if (z == goal_zone && z != b.zn_ladder) {
		return level == 0 ? ramp_detour(p, goal, 0.5) : goal;
	}
	if (z == b.zn_ladder) {
		double lz = b.sg_ladder_z[nearest_ladder(p.z)];
		if (goal_zone == b.zn_out) {
			last_climb = -1;
			return v3(b.sg_wall_x0 - b.sg_ladder_run - 1.5, 0, lz);
		}
		last_climb = 1;
		return v3(b.sg_walk_x0 + 0.9, 0, lz);
	}
	if (z == b.zn_out) {
		if (sg_gate_broken) {
			// 城門破了：除非人就在梯腳旁，否則從城門進城（再走坡道上牆），不去梯子排隊
			int lk0 = p_ladder_pref >= 0 ? p_ladder_pref : best_ladder(p.z, goal.z);
			// 2026-12-14：只有站在梯腳正前方的繼續爬梯，其他人走城門（GDScript SiegeMap.LADDER_NEAR_*）
			bool near_ladder = std::fabs((double)p.z - b.sg_ladder_z[lk0]) < b.sg_ladder_half + 0.3 && (double)p.x > b.sg_wall_x0 - b.sg_ladder_run - 1.6;
			if (goal_zone == b.zn_in || !near_ladder) {
				return through_gate(p, 1.0);
			}
		}
		return to_ladder_up(p, goal, p_ladder_pref);
	}
	if (z == b.zn_in) {
		if (goal_zone == b.zn_out && sg_gate_broken) {
			return through_gate(p, -1.0);
		}
		// 往牆上（或要從梯子下去到城外）：先走坡道上牆
		int rk = nearest_ramp(p.z, goal.z);
		double rz = b.sg_ramp_z[rk];
		if (std::fabs((double)p.z - rz) < b.sg_ramp_half - 0.15 && (double)p.x < b.sg_wall_x1 + b.sg_ramp_run + 2.5) {
			last_climb = 1;
			return v3(b.sg_wall_x1 - 1.0, 0, rz + clampd((double)p.z - rz, -(b.sg_ramp_half - 0.45), b.sg_ramp_half - 0.45));
		}
		Vector3 bottom = v3(b.sg_wall_x1 + b.sg_ramp_run + 1.2, 0, rz + clampd((double)p.z - rz, -(b.sg_ramp_half - 0.5), b.sg_ramp_half - 0.5));
		return ramp_detour(p, bottom, 0.5);
	}
	if (z == b.zn_wall) {
		if (goal_zone == b.zn_in) {
			int rk2 = nearest_ramp(p.z, goal.z);
			double rz2 = b.sg_ramp_z[rk2];
			if ((double)p.x > b.sg_wall_x1 - 0.6 || std::fabs((double)p.z - rz2) < b.sg_ramp_half - 0.4) {
				last_climb = -1;
				return v3(b.sg_wall_x1 + b.sg_ramp_run + 2.0, 0, rz2);
			}
			return v3(b.sg_wall_x1 - 1.0, 0, rz2);
		}
		// 要去城外或梯子上：走到梯頂（goal_zone 是 LADDER 時停在梯頂等）
		int lk = p_ladder_pref >= 0 ? p_ladder_pref : best_ladder(p.z, goal.z);
		double lz2 = b.sg_ladder_z[lk];
		if ((double)p.x > b.sg_wall_x1 + 0.1) {
			return v3(b.sg_wall_x1 - 1.0, 0, p.z);
		}
		if (goal_zone == b.zn_ladder) {
			return v3(b.sg_walk_x0 + 0.4, 0, lz2);
		}
		if (std::fabs((double)p.z - lz2) < b.sg_ladder_half - 0.2 && (double)p.x < b.sg_walk_x0 + 1.2) {
			last_climb = -1;
			return v3(b.sg_wall_x0 - b.sg_ladder_run - 1.5, 0, lz2);
		}
		return v3(b.sg_walk_x0 + 0.6, 0, lz2);
	}
	return goal;
}

Vector3 DecideRun::ramp_detour(const Vector3 &p, const Vector3 &goal, double r) const {
	double end_x = b.sg_wall_x1 + b.sg_ramp_run;
	for (double rz : b.sg_ramp_z) {
		double half = b.sg_ramp_half + r + 0.25;
		if (!segment_hits_box(p.x, (double)p.z - rz, goal.x, (double)goal.z - rz, b.sg_wall_x1, end_x + r + 0.25, half)) {
			continue;
		}
		double side_p = std::fabs((double)p.z - rz) > 0.01 ? signd((double)p.z - rz) : 1.0;
		double side_g = std::fabs((double)goal.z - rz) > 0.01 ? signd((double)goal.z - rz) : side_p;
		double side = (double)p.x <= end_x + r + 0.25 ? side_p : side_g;
		Vector3 corner = v3(end_x + r + 0.9, 0, rz + side * (b.sg_ramp_half + r + 0.9));
		if (vlen2((double)p.x - (double)corner.x, (double)p.z - (double)corner.z) < 0.6) {
			// 已經在轉角：往坡道口正前方走（繞過轉角）
			return v3(end_x + r + 0.9, 0, rz + clampd((double)goal.z - rz, -(b.sg_ramp_half + r + 0.9), b.sg_ramp_half + r + 0.9));
		}
		return corner;
	}
	return goal;
}

bool DecideRun::crosses_wall(const Vector3 &p, const Vector3 &goal) const {
	bool in_corridor = std::fabs((double)p.z - b.sg_gate_z) < b.sg_gate_half - 0.4 && (double)p.x > b.sg_bastion_x0 - 1.5 &&
			(double)p.x < b.sg_wall_x1 + 2.5;
	if (in_corridor) {
		return false;
	}
	double lo_x = b.sg_wall_x0 - 0.3;
	double hi_x = b.sg_wall_x1 + 0.3;
	bool goal_in_band = (double)goal.x > lo_x && (double)goal.x < hi_x;
	bool other_side = ((double)p.x < lo_x && (double)goal.x > hi_x) || ((double)p.x > hi_x && (double)goal.x < lo_x);
	return goal_in_band || other_side;
}

Vector3 DecideRun::to_ladder_up(const Vector3 &p, const Vector3 &goal, int p_ladder_pref) {
	int lk = p_ladder_pref >= 0 ? p_ladder_pref : best_ladder(p.z, goal.z);
	double lz = b.sg_ladder_z[lk];
	double foot_x = b.sg_wall_x0 - b.sg_ladder_run;
	if (b.sg_belfry[lk] && !sg_lad_up[lk]) {
		// 攻城塔還沒靠上城牆：跟在塔後面推（SiegeMap.belfry_back）
		last_queue = true;
		double back = (double)(real_t)((double)(real_t)sg_lad_x[lk] - b.sg_bel_hl - 1.0);
		return v3(back, 0, lz + clampd((double)p.z - lz, -1.2, 1.2));
	}
	// 正對梯腳時直接往上爬；否則先走到梯腳前方
	if (!sg_lad_up[lk]) {
		// 雲梯還沒架好：沒人扛就先去撿；有人扛（或已經在架）就到梯腳前面等（GDScript _to_ladder_up）
		if (!sg_lad_carried[lk] && sg_lad_raise[lk] <= 0.0 &&
				(double)Vector2((real_t)((double)p.x - sg_lad_x[lk]), (real_t)((double)p.z - sg_lad_z[lk])).length() > sg_carry_r - 0.5) {
			return v3(sg_lad_x[lk], 0, sg_lad_z[lk]);
		}
		if (moat_closed(lk) && (double)p.x < b.sg_moat_x1) {
			return moat_wait(p, lz);
		}
		last_queue = true;
		return v3(foot_x - 1.0, 0, lz + clampd((double)p.z - lz, -1.5, 1.5));
	}
	if (moat_closed(lk) && (double)p.x < b.sg_moat_x1) {
		return moat_wait(p, lz);
	}
	if (std::fabs((double)p.z - lz) < b.sg_ladder_half - 0.25 && (double)p.x > foot_x - 1.6) {
		last_climb = 1;
		return v3(b.sg_walk_x0 + 0.9, 0, lz);
	}
	last_queue = true;
	return v3(foot_x - 1.0, 0, lz + clampd((double)p.z - lz, -0.3, 0.3));
}

Vector3 DecideRun::through_gate(const Vector3 &p, double dir) const {
	// 先對準門洞，再直穿
	if (std::fabs((double)p.z - b.sg_gate_z) < b.sg_gate_half - 0.6 || ((double)p.x > b.sg_wall_x0 - 0.5 && (double)p.x < b.sg_wall_x1 + 0.5)) {
		return v3((double)p.x + dir * 6.0, 0, b.sg_gate_z + clampd((double)p.z - b.sg_gate_z, -1.2, 1.2));
	}
	double front = dir > 0.0 ? b.sg_wall_x0 - 3.5 : b.sg_wall_x1 + 3.0;
	return v3(front, 0, b.sg_gate_z);
}

Vector3 DecideRun::resolve(int level, const Vector3 &old, Vector3 p, double r, int climb) {
	last_level = level;
	switch (level) {
		case 0:
			return resolve_ground(old, p, r, climb);
		case 1:
			return resolve_wall(old, p, r, climb);
		case 2:
			return resolve_ladder(p, climb);
		default:
			break;
	}
	return p;
}

Vector3 DecideRun::resolve_ground(const Vector3 &old, Vector3 p, double r, int climb) {
	// 梯腳：往上爬
	if (climb > 0 && (double)p.x < b.sg_wall_x0 && (double)p.x > b.sg_wall_x0 - b.sg_ladder_run - 0.3) {
		int lk = nearest_ladder(p.z);
		if (std::fabs((double)p.z - b.sg_ladder_z[lk]) < b.sg_ladder_half) {
			last_level = 2;
			p.x = (real_t)maxd(p.x, b.sg_wall_x0 - b.sg_ladder_run + 0.05);
			p.z = (real_t)b.sg_ladder_z[lk];
			return p;
		}
	}
	// 城牆本體（城門破了以後門洞可以通過）
	if ((double)p.x > b.sg_wall_x0 - r && (double)p.x < b.sg_wall_x1 + r) {
		if (sg_gate_broken && std::fabs((double)p.z - b.sg_gate_z) < b.sg_gate_half - r) {
			// 門洞內
		} else if (sg_gate_broken && std::fabs((double)p.z - b.sg_gate_z) < b.sg_gate_half && (double)p.x > b.sg_wall_x0 && (double)p.x < b.sg_wall_x1) {
			p.z = (real_t)(b.sg_gate_z + signd((double)p.z - b.sg_gate_z) * (b.sg_gate_half - r));
		} else {
			p.x = (real_t)((double)old.x < (b.sg_wall_x0 + b.sg_wall_x1) * 0.5 ? b.sg_wall_x0 - r : b.sg_wall_x1 + r);
		}
	}
	// 城門兩側塔樓
	for (int si = 0; si < 2; si++) {
		double s = si == 0 ? -1.0 : 1.0;
		double zc = b.sg_gate_z + s * (b.sg_bastion_z0 + b.sg_bastion_z1) * 0.5;
		double hz = (b.sg_bastion_z1 - b.sg_bastion_z0) * 0.5 + r;
		if ((double)p.x > b.sg_bastion_x0 - r && (double)p.x < b.sg_bastion_x1 && std::fabs((double)p.z - zc) < hz) {
			double dx = (double)p.x - (b.sg_bastion_x0 - r);
			double dz = hz - std::fabs((double)p.z - zc);
			if (dx < dz) {
				p.x = (real_t)(b.sg_bastion_x0 - r);
			} else {
				p.z = (real_t)(zc + signd((double)p.z - zc) * hz);
			}
		}
	}
	// 坡道：從低的那端走上去；其他方向當成牆擋住
	for (double rz : b.sg_ramp_z) {
		if ((double)p.x > b.sg_wall_x1 && (double)p.x < b.sg_wall_x1 + b.sg_ramp_run + r && std::fabs((double)p.z - rz) < b.sg_ramp_half + r) {
			if (climb > 0 && (double)p.x > b.sg_wall_x1 + b.sg_ramp_run - 2.5 && std::fabs((double)p.z - rz) < b.sg_ramp_half) {
				last_level = 1;
				return p;
			}
			double ex = b.sg_wall_x1 + b.sg_ramp_run + r - (double)p.x;
			double ez = b.sg_ramp_half + r - std::fabs((double)p.z - rz);
			if (ex < ez) {
				p.x = (real_t)(b.sg_wall_x1 + b.sg_ramp_run + r);
			} else {
				p.z = (real_t)(rz + signd(std::fabs((double)p.z - rz) > 0.001 ? (double)p.z - rz : 1.0) * (b.sg_ramp_half + r));
			}
		}
	}
	// 攻城槌（實心障礙；城門破了以後不再擋路）
	if (!sg_gate_broken) {
		double rx = (double)p.x - (double)sg_ram_pos.x;
		double hx = b.sg_ram_len * 0.5 + r;
		double hz2 = b.sg_ram_half_w + r;
		if (std::fabs(rx) < hx && std::fabs((double)p.z - (double)sg_ram_pos.z) < hz2) {
			double ex2 = hx - std::fabs(rx);
			double ez2 = hz2 - std::fabs((double)p.z - (double)sg_ram_pos.z);
			if (ex2 < ez2) {
				p.x = (real_t)((double)sg_ram_pos.x + signd(rx) * hx);
			} else {
				double dz = (double)p.z - (double)sg_ram_pos.z;
				p.z = (real_t)((double)sg_ram_pos.z + signd(std::fabs(dz) > 0.001 ? dz : 1.0) * hz2);
			}
		}
	}
	// 護城河：在橋上（填平處）不會掉下去，其他地方推回岸上
	if (has_moat() && (double)p.x > b.sg_moat_x0 - r && (double)p.x < b.sg_moat_x1 + r && !moat_open(p.z)) {
		if (in_moat(old)) {
			int mc = moat_nearest(old.z);
			p.z = (real_t)clampd(p.z, moat_gap_z(mc) - moat_gap(mc) + 0.02, moat_gap_z(mc) + moat_gap(mc) - 0.02);
		} else {
			p.x = (real_t)((double)old.x < (b.sg_moat_x0 + b.sg_moat_x1) * 0.5 ? b.sg_moat_x0 - r : b.sg_moat_x1 + r);
		}
	}
	// 攻城塔（實心障礙，只能從塔後的梯腳進去）
	for (int k = 0; k < (int)b.sg_ladder_z.size() && k < SG_MAX_LADDERS; k++) {
		if (!b.sg_belfry[k]) {
			continue;
		}
		double bx = (double)p.x - sg_lad_x[k];
		double bz = (double)p.z - b.sg_ladder_z[k];
		double bhx = b.sg_bel_hl + r;
		double bhz = b.sg_bel_hw + r;
		if (std::fabs(bx) < bhx && std::fabs(bz) < bhz) {
			if (bhx - std::fabs(bx) < bhz - std::fabs(bz)) {
				p.x = (real_t)(sg_lad_x[k] + signd(bx) * bhx);
			} else {
				p.z = (real_t)(b.sg_ladder_z[k] + signd(std::fabs(bz) > 0.001 ? bz : 1.0) * bhz);
			}
		}
	}
	return p;
}

Vector3 DecideRun::resolve_wall(const Vector3 &old, Vector3 p, double r, int climb) {
	// 塔樓（塔頂＋樓梯）：只能從樓梯口進出（SiegeMap._resolve_wall 同）
	if (on_tower(old)) {
		double s = signd((double)old.z - b.sg_gate_z);
		double az = std::fabs((double)p.z - b.sg_gate_z);
		Vector3 a = v3(clampd(p.x, b.sg_tower_x0, b.sg_tower_x1 - r), p.y, b.sg_gate_z + s * clampd(az, b.sg_bastion_z0 + r, b.sg_bastion_z1));
		Vector3 c2 = v3(clampd(p.x, b.sg_walk_x0 + r, b.sg_tower_x1 - r), p.y, b.sg_gate_z + s * maxd(az, b.sg_bastion_z1));
		double da = ((double)a.x - (double)p.x) * ((double)a.x - (double)p.x) + ((double)a.z - (double)p.z) * ((double)a.z - (double)p.z);
		double dc = ((double)c2.x - (double)p.x) * ((double)c2.x - (double)p.x) + ((double)c2.z - (double)p.z) * ((double)c2.z - (double)p.z);
		Vector3 q = da <= dc ? a : c2;
		if (std::fabs((double)q.z - b.sg_gate_z) <= b.sg_stair_z1) {
			return q;
		}
		p = q;
	} else if (on_tower(p)) {
		bool entering = climb > 0 && std::fabs((double)old.z - b.sg_gate_z) >= b.sg_stair_z1 - 0.3 && (double)p.x >= b.sg_walk_x0 && (double)p.x <= b.sg_tower_x1;
		if (entering) {
			return p;
		}
		double s2 = signd((double)p.z - b.sg_gate_z);
		Vector3 best = v3(b.sg_tower_x1 + r, p.y, p.z);
		double bd = std::fabs((double)best.x - (double)p.x);
		if (std::fabs((double)p.z - b.sg_gate_z) < b.sg_bastion_z1 + 0.001) {
			double d1 = std::fabs((double)p.z - b.sg_gate_z) - (b.sg_bastion_z0 - r);
			if (d1 < bd) {
				bd = d1;
				best = v3(p.x, p.y, b.sg_gate_z + s2 * (b.sg_bastion_z0 - r));
			}
		}
		double d2 = b.sg_stair_z1 + r - std::fabs((double)p.z - b.sg_gate_z);
		if (d2 < bd) {
			best = v3(p.x, p.y, b.sg_gate_z + s2 * (b.sg_stair_z1 + r));
		}
		p = best;
	}
	// 坡道上
	if ((double)p.x > b.sg_wall_x1 - 0.05) {
		int on_ramp = -1;
		for (int k = 0; k < (int)b.sg_ramp_z.size(); k++) {
			if (std::fabs((double)p.z - b.sg_ramp_z[k]) < b.sg_ramp_half) {
				on_ramp = k;
			}
		}
		if (on_ramp >= 0) {
			double rz = b.sg_ramp_z[on_ramp];
			p.z = (real_t)clampd(p.z, rz - b.sg_ramp_half + r, rz + b.sg_ramp_half - r);
			if ((double)p.x >= b.sg_wall_x1 + b.sg_ramp_run + r + 0.02) {
				last_level = 0;
				p.x = (real_t)(b.sg_wall_x1 + b.sg_ramp_run + r + 0.08);
			}
			return p;
		}
		p.x = (real_t)(b.sg_wall_x1 - 0.05);
	}
	// 梯頂往下
	if ((double)p.x < b.sg_walk_x0 + r) {
		int lk = nearest_ladder(p.z);
		if (climb < 0 && std::fabs((double)p.z - b.sg_ladder_z[lk]) < b.sg_ladder_half) {
			last_level = 2;
			p.z = (real_t)b.sg_ladder_z[lk];
			p.x = (real_t)mind(p.x, b.sg_wall_x0 - 0.05);
			return p;
		}
		p.x = (real_t)(b.sg_walk_x0 + r);
	}
	return p;
}

Vector3 DecideRun::resolve_ladder(Vector3 p, int climb) {
	int lk = nearest_ladder(p.z);
	p.z = (real_t)b.sg_ladder_z[lk];
	double foot = b.sg_wall_x0 - b.sg_ladder_run;
	if ((double)p.x >= b.sg_walk_x0 - 0.1) {
		last_level = 1;
		p.x = (real_t)maxd(p.x, b.sg_walk_x0 + 0.4);
		return p;
	}
	if ((double)p.x <= foot) {
		if (climb < 0 || (double)p.x < foot - 0.2) {
			last_level = 0;
			p.x = (real_t)(foot - 0.4);
		} else {
			p.x = (real_t)foot;
		}
	}
	return p;
}

bool DecideRun::blocks_arrow(const Vector3 &p, double vx) const {
	double y = (double)p.y - sg_base_y;
	if ((double)p.x > b.sg_wall_x0 && (double)p.x < b.sg_wall_x1 && y < b.sg_wall_h) {
		if (std::fabs((double)p.z - b.sg_gate_z) < b.sg_gate_half && y < b.sg_gate_tunnel_h && (sg_gate_broken || (double)p.x > b.sg_wall_x0 + 0.5)) {
			return false;
		}
		return true;
	}
	if (vx > 0.0 && (double)p.x > b.sg_wall_x0 && (double)p.x < b.sg_walk_x0 - 0.1 && y < b.sg_wall_h + b.sg_parapet_h) {
		// 城垛：每 2 公尺有 0.8 公尺的缺口；梯頂整段缺口
		int lk = nearest_ladder(p.z);
		if (std::fabs((double)p.z - b.sg_ladder_z[lk]) < b.sg_ladder_half + 0.1) {
			return false;   // 梯口（2026-12-22 的矮牆只擋近戰，不擋箭）
		}
		return y < b.sg_wall_h + 0.55 || fposmod_d(p.z, 2.0) > 0.8;
	}
	if ((double)p.x > b.sg_bastion_x0 && (double)p.x < b.sg_tower_x1 && std::fabs((double)p.z - b.sg_gate_z) > b.sg_bastion_z0 &&
			std::fabs((double)p.z - b.sg_gate_z) < b.sg_bastion_z1 && y < b.sg_wall_h + b.sg_tower_h) {
		return true;
	}
	return false;
}

// SiegeMap.strike_blocked：近戰出手被城垛擋住（a 出手的人、bb 目標，腳底位置）
bool DecideRun::strike_blocked(const Vector3 &a, const Vector3 &bb) const {
	if (!b.sg_crenel) {
		return false;
	}
	double x0 = b.sg_wall_x0;
	double x1 = b.sg_walk_x0 - 0.1;
	if (((double)a.x < x0 && (double)bb.x < x0) || ((double)a.x > x1 && (double)bb.x > x1)) {
		return false;
	}
	double dx = (double)bb.x - (double)a.x;
	if (std::fabs(dx) < 0.001) {
		return false;
	}
	double t0 = clampd((x0 - (double)a.x) / dx, 0.0, 1.0);
	double t1 = clampd((x1 - (double)a.x) / dx, 0.0, 1.0);
	if (t0 > t1) {
		std::swap(t0, t1);
	}
	for (int k = 0; k < 5; k++) {
		double t = t0 + (t1 - t0) * (((double)k + 0.5) / 5.0);
		Vector3 p = a.lerp(bb, (real_t)t);
		double y = (double)p.y + b.sg_strike_h - sg_base_y - b.sg_wall_h;
		if (y < 0.0) {
			return true;
		}
		int lk = nearest_ladder(p.z);
		if (std::fabs((double)p.z - b.sg_ladder_z[lk]) < b.sg_ladder_half + 0.1) {
			if (y < b.sg_sill_h && !b.sg_belfry[lk]) {
				return true;
			}
			continue;
		}
		if (y < 0.55 || (y < b.sg_parapet_h && fposmod_d(p.z, 2.0) > 0.8)) {
			return true;
		}
	}
	return false;
}

// SiegeMap.belfry_blocks：攻城塔的塔身擋箭
bool DecideRun::belfry_blocks(const Vector3 &p) const {
	for (int k = 0; k < (int)b.sg_ladder_z.size() && k < SG_MAX_LADDERS; k++) {
		if (b.sg_belfry[k] && std::fabs((double)p.x - sg_lad_x[k]) < b.sg_bel_hl && std::fabs((double)p.z - b.sg_ladder_z[k]) < b.sg_bel_hw &&
				(double)p.y - sg_base_y < b.sg_wall_h + b.sg_bel_top) {
			return true;
		}
	}
	return false;
}

// SiegeMap.ram_roof_blocks：攻城槌頂棚擋箭（p0 → p1 是箭這一步的路徑）
bool DecideRun::ram_roof_blocks(const Vector3 &p0, const Vector3 &p1) const {
	double e = b.sg_roof_eave;
	if (e <= 0.0) {
		return false;
	}
	double dx = std::fabs((double)p1.x - (double)sg_ram_pos.x);
	if (dx > b.sg_ram_len * 0.5 + 0.15) {
		return false;
	}
	double dz1 = std::fabs((double)p1.z - (double)sg_ram_pos.z);
	if (dz1 > std::max(e, b.sg_ram_half_w)) {
		return false;
	}
	double slope = (b.sg_roof_ridge - b.sg_roof_eave_y) / e;
	double y1 = (double)p1.y - (double)sg_ram_pos.y;
	if (dz1 < b.sg_ram_half_w && dx < b.sg_ram_len * 0.5 && y1 > 0.35 && y1 < b.sg_roof_ridge - dz1 * slope) {
		return true;
	}
	if (dz1 > e) {
		return false;
	}
	double y0 = (double)p0.y - (double)sg_ram_pos.y;
	double dz0 = std::fabs((double)p0.z - (double)sg_ram_pos.z);
	return y1 <= b.sg_roof_ridge - dz1 * slope && y0 > b.sg_roof_ridge - dz0 * slope;
}

// ---------------------------------------------------------------------------
// BattleManager 攻城段落
// ---------------------------------------------------------------------------
int DecideRun::target_zone(int tg) const {
	if (tg == TARGET_PLAYER) {
		return zone_of_point(pl_pos);
	}
	return zone_of(lvl[tg], pos[tg].x);
}

int DecideRun::ladder_pref(int i) const {
	int sq = squad[i];
	if (sq_role[sq] == b.role_ram) {
		return -1;
	}
	int lk = sq_ladder[sq];
	return (lk >= 0 && lk < (int)b.sg_ladder_z.size()) ? lk : -1;
}

// SiegeMap.bastion_shadow：牆頂弓兵探出城垛往城外射，水平路線穿過城門塔樓（塔樓比牆頂高）就射不到
bool DecideRun::bastion_shadow(double from_z, const Vector3 &to) const {
	double x0 = b.sg_wall_x0 - 0.2;
	double dx = (double)to.x - x0;
	double dz = (double)to.z - from_z;
	for (int si = 0; si < 2; si++) {
		double sgn = si == 0 ? -1.0 : 1.0;
		double zlo = b.sg_gate_z + (sgn > 0.0 ? b.sg_bastion_z0 : -b.sg_bastion_z1);
		double zhi = b.sg_gate_z + (sgn > 0.0 ? b.sg_bastion_z1 : -b.sg_bastion_z0);
		double t0 = 0.0, t1 = 1.0;
		bool ok = true;
		const double ps[4] = { -dx, dx, -dz, dz };
		const double qs[4] = { x0 - b.sg_bastion_x0, b.sg_bastion_x1 - x0, from_z - zlo, zhi - from_z };
		for (int e = 0; e < 4; e++) {
			if (std::fabs(ps[e]) < 1e-9) {
				if (qs[e] < 0.0) {
					ok = false;
					break;
				}
			} else {
				double r = qs[e] / ps[e];
				if (ps[e] < 0.0) {
					t0 = std::max(t0, r);
				} else {
					t1 = std::min(t1, r);
				}
				if (t0 > t1) {
					ok = false;
					break;
				}
			}
		}
		if (ok) {
			return true;
		}
	}
	return false;
}

bool DecideRun::siege_can_target(int i, int j) const {
	int zj = zone_of(lvl[j], pos[j].x);
	if (utype[i] == b.ut_cav && (zj == b.zn_ladder || (zj == b.zn_wall && !sg_gate_broken))) {
		return false;
	}
	if (utype[i] == b.ut_arc && team[i] != sg_attacker && lvl[i] == 1 && lvl[j] == 0 && zj == b.zn_out &&
			(double)pos[i].x < b.sg_wall_x1 && !in_tower_top(pos[i]) && bastion_shadow((double)pos[i].z, pos[j])) {
		return false;
	}
	if (team[i] == sg_attacker || utype[i] == b.ut_arc || sg_sortie) {
		return true;
	}
	if (sq_role[squad[i]] == b.role_yard && zj != b.zn_in) {
		// 退守內院：不回頭追牆上的人，只還手貼身的（GDScript YARD_FIGHT）
		double dx = (double)pos[j].x - (double)pos[i].x;
		double dz = (double)pos[j].z - (double)pos[i].z;
		return lvl[i] == lvl[j] && dx * dx + dz * dz < 2.5 * 2.5;
	}
	if (zj == b.zn_out) {
		return false;
	}
	if (zj == b.zn_ladder) {
		return (double)pos[j].y > sg_base_y + b.sg_wall_h - 2.6;
	}
	return true;
}

// GDScript _siege_ladder_target：雲梯上、梯腳前、正在扛梯（還沒架好的梯子旁）的人
bool DecideRun::siege_ladder_target(int j) const {
	if (on_belfry(pos[j].z)) {
		return false;   // 攻城塔擋箭，不值得優先射
	}
	if (lvl[j] == 2) {
		return true;
	}
	if (lvl[j] != 0) {
		return false;
	}
	int lk = nearest_ladder(pos[j].z);
	double lz = b.sg_ladder_z[lk];
	if ((double)pos[j].x > b.sg_wall_x0 - b.sg_ladder_run - 4.0 && (double)pos[j].x < b.sg_wall_x0 && std::fabs((double)pos[j].z - lz) < 3.0) {
		return true;
	}
	if (!sg_lad_up[lk]) {
		double dx = (double)pos[j].x - sg_lad_x[lk];
		double dz = (double)pos[j].z - sg_lad_z[lk];
		return dx * dx + dz * dz < sg_carry_r * sg_carry_r;
	}
	return false;
}

// GDScript _siege_focus_mult：守方射推槌兵；攻方先射梯口的守軍，再射牆頂的弓弩手
double DecideRun::siege_focus_mult(int j, int my_team) const {
	if (my_team == sg_attacker) {
		if (at_ladder_mouth(j)) {
			return sg_arc_focus;
		}
		return (utype[j] == b.ut_arc && lvl[j] == 1) ? sg_arc_counter : 1.0;
	}
	return (sq_role[squad[j]] == b.role_ram && !sg_gate_broken) ? sg_arc_focus : 1.0;
}

// GDScript _at_ladder_mouth：守軍站在架好的雲梯梯口，攻方弓弩優先射
bool DecideRun::at_ladder_mouth(int j) const {
	if (lvl[j] != 1 || team[j] == sg_attacker || (double)pos[j].x >= b.sg_wall_x1 || sg_arc_focus <= 0.0) {
		return false;
	}
	int lk = nearest_ladder(pos[j].z);
	return sg_lad_up[lk] && std::fabs((double)pos[j].z - b.sg_ladder_z[lk]) < sg_mouth;
}

// GDScript _ladder_carrier：正在扛梯的攻方步兵
bool DecideRun::ladder_carrier(int i) const {
	if (team[i] != sg_attacker || on_belfry(pos[i].z) || lvl[i] != 0 || (utype[i] != b.ut_inf && utype[i] != b.ut_sword) || sq_role[squad[i]] == b.role_ram) {
		return false;
	}
	int lk = nearest_ladder(pos[i].z);
	if (sg_lad_up[lk] || !sg_lad_carried[lk] || sg_lad_raise[lk] > 0.0) {
		return false;
	}
	double dx = (double)pos[i].x - sg_lad_x[lk];
	double dz = (double)pos[i].z - sg_lad_z[lk];
	return dx * dx + dz * dz < sg_carry_r * sg_carry_r;
}

bool DecideRun::siege_can_target_player(int i) const {
	int zp = zone_of_point(pl_pos);
	if (utype[i] == b.ut_cav && (zp == b.zn_ladder || (zp == b.zn_wall && !sg_gate_broken))) {
		return false;
	}
	if (team[i] == sg_attacker || utype[i] == b.ut_arc || sg_sortie) {
		return true;
	}
	if (zp == b.zn_out) {
		return false;
	}
	if (zp == b.zn_ladder) {
		return (double)pl_pos.y > sg_base_y + b.sg_wall_h - 2.6;
	}
	return true;
}

bool DecideRun::arc_walled(int i) const {
	return arc_blocked[i] >= 3 && sq_order[squad[i]] == b.or_charge;
}

int DecideRun::siege_mode(int i, int tg, const Vector3 &tp) const {
	Vector3 p = pos[i];
	double dy = std::fabs((double)tp.y - (double)p.y);
	double hd = vlen2((double)tp.x - (double)p.x, (double)tp.z - (double)p.z);
	int sq = squad[i];
	if (sq_role[sq] == b.role_ram && !sg_gate_broken) {
		// 推槌兵：只還手貼身的敵人，其餘時間顧著推槌
		return (dy < 1.7 && hd < 2.6) ? 0 : 2;
	}
	int mz = zone_of(lvl[i], p.x);
	int tz = target_zone(tg);
	if (lvl[i] == 2 && team[i] == sg_attacker && tz == b.zn_wall && on_belfry(p.z)) {
		return 1;   // 攻城塔裡：先衝過吊橋，上了牆頂再打
	}
	int order = sq_order[sq];
	if (team[i] != sg_attacker && !sg_sortie) {
		// 守方：目標已經退到城外或梯子下半段，不追，回自己的位置
		if ((tg >= 0 && !siege_can_target(i, tg)) || (tg == TARGET_PLAYER && !siege_can_target_player(i))) {
			return 2;
		}
	}
	if (team[i] != sg_attacker && !sg_sortie && tz == b.zn_ladder && lvl[i] == 1) {
		// 守方對付正在爬梯的攻方：站在梯頂往下打，不自己爬下梯子
		return 0;
	}
	if (utype[i] == b.ut_arc && (hd > b.k_archer_min_range || dy > 1.7)) {
		if (hd <= archer_range((double)p.y - (double)tp.y) && !arc_walled(i)) {
			return 0;
		}
		if (order == b.or_charge) {
			return mz == tz ? 0 : 1;
		}
		return 2;
	}
	if (dy < ((sg_stall && lvl[i] == 2 && tg >= 0 && lvl[tg] == 2) ? sg_stall_dy : 1.7)) {
		if (lvl[i] == 0 && crosses_wall(p, tp)) {   // 隔著城牆：城門破了走城門，沒破就爬梯（GDScript 同）
			return 1;
		}
		// 高度差不大但在不同層：不在攻擊距離內就要走導航點
		int tl = 0;
		if (tg >= 0) {
			tl = lvl[tg];
		} else {
			int zp = zone_of_point(pl_pos);
			tl = zp == b.zn_wall ? 1 : (zp == b.zn_ladder ? 2 : 0);
		}
		if ((tl != lvl[i] || (tl == 1 && tower_split(p, tp))) && hd > (double)b.l_reach[lo[i]] + 0.6) {
			return 1;
		}
		// 梯上被城垛擋住打不到 → 再往上爬；牆頂上隔著塔樓 → 走走道繞過去（GDScript 同）
		if (b.sg_nav_fix && tl == 1 && ((lvl[i] == 2 && strike_blocked(p, tp)) ||
				(lvl[i] == 1 && hd > (double)b.l_reach[lo[i]] && tower_detour(p, tp) != tp))) {
			return 1;
		}
		return 0;
	}
	if (order != b.or_charge && sq_role[sq] != b.role_normal && hd > b.k_engage_radius) {
		return 2;
	}
	return 1;
}

Vector3 DecideRun::siege_objective(int i) {
	int sq = squad[i];
	if (sq_team[sq] == sg_attacker) {
		if (sg_gate_broken || zone_of(lvl[i], pos[i].x) == b.zn_wall) {
			obj_zone = b.zn_in;
			return v3(b.sg_inner_x, 0, clampd(pos[i].z, b.sg_gate_z - b.sg_inner_half, b.sg_gate_z + b.sg_inner_half));
		}
		int lk = ladder_pref(i);
		if (lk < 0) {
			lk = nearest_ladder(pos[i].z);
		}
		obj_zone = b.zn_wall;
		return v3(b.sg_walk_x0 + 1.4, 0, b.sg_ladder_z[lk]);
	}
	obj_zone = sq_zone[sq];
	return slot_position(sq, slot[i]);
}

// 雲梯排隊：每道梯子同時只能一個接一個爬（間距 LADDER_GAP），梯頂有敵人擋就上不去
void DecideRun::build_ladder_queue() {
	lad_ids.assign(b.sg_ladder_z.size(), std::vector<int>());
	for (int i = 0; i < cnt; i++) {
		if (lvl[i] == 2 && state[i] != b.st_dead_dc) {
			lad_ids[nearest_ladder(pos[i].z)].push_back(i);
		}
	}
}

// GDScript _ladder_open：人就在梯腳排隊點旁邊、梯子架好、梯腳空著 → 不用等，上去爬
bool DecideRun::ladder_open(const Vector3 &p) const {
	if (!b.sg_nav_fix) {
		return false;
	}
	int k = nearest_ladder(p.z);
	double dx = (double)p.x - (b.sg_wall_x0 - b.sg_ladder_run - 1.0);
	double dz = (double)p.z - b.sg_ladder_z[k];
	return sg_lad_up[k] && dx * dx + dz * dz < 2.9 && !ladder_foot_busy(b.sg_ladder_z[k]);
}

bool DecideRun::ladder_foot_busy(double z) const {
	int k = nearest_ladder(z);
	if (std::fabs(z - b.sg_ladder_z[k]) > b.sg_ladder_half + 0.5) {
		return false;
	}
	double foot = b.sg_wall_x0 - b.sg_ladder_run;
	for (int j : lad_ids[k]) {
		if (state[j] != b.st_dead_dc && (double)pos[j].x < foot + ladder_gap(k) * 1.5) {
			return true;
		}
	}
	return false;
}

double DecideRun::ladder_ahead_limit(int i) const {
	int k = nearest_ladder(pos[i].z);
	double lim = INF_D;
	double xi = pos[i].x;
	for (int j : lad_ids[k]) {
		if (j != i && state[j] != b.st_dead_dc && ((double)pos[j].x > xi || ((double)pos[j].x == xi && j > i))) {
			lim = mind(lim, (double)pos[j].x - ladder_gap(k));
		}
	}
	return lim != INF_D ? maxd(lim, xi) : INF_D;
}

bool DecideRun::ladder_top_blocked(int i, const Vector3 &p) const {
	double top = sg_base_y + b.sg_wall_h;
	double ex = b.sg_walk_x0 + 0.4;
	int rc = (int)std::ceil(1.3 / cell_size);
	int c0x = cell_x(ex);
	int c0z = cell_x(p.z);
	for (int cz = std::max(c0z - rc, 0); cz < std::min(c0z + rc + 1, grid_w); cz++) {
		for (int cx = std::max(c0x - rc, 0); cx < std::min(c0x + rc + 1, grid_w); cx++) {
			int j = cell_head[cz * grid_w + cx];
			while (j != -1) {
				if (team[j] != team[i] && state[j] != b.st_dead_dc && lvl[j] == 1) {
					double dx = (double)pos[j].x - ex;
					double dz = (double)pos[j].z - (double)p.z;
					if (dx * dx + dz * dz < 1.3 * 1.3 && std::fabs((double)pos[j].y - top) < 0.5) {
						return true;
					}
				}
				j = cell_next[j];
			}
		}
	}
	return false;
}

// GDScript _move_and_fight 迴圈裡的一個士兵（攻城戰）：決策、出手，接著立刻移動
void DecideRun::siege_one(int i, double delta) {
	prev_pos[i] = pos[i];
	if (state[i] == b.st_dead_dc) {
		if (hit_flash[i] > 0.0f) {
			hit_flash[i] = (float)((double)hit_flash[i] - delta);
		}
		Vector3 dv = vel[i];
		double lim = b.half - 4.0;
		if (dv.y != 0.0f) {
			// 從雲梯上摔下來：拋物線往城外落到地面
			Vector3 fp = pos[i] + dv * (real_t)delta;
			fp.x = (real_t)mind(fp.x, b.sg_wall_x0 - 0.3);
			fp = Vector3((real_t)clampd(fp.x, -lim, lim), fp.y, (real_t)clampd(fp.z, -lim, lim));
			double g = floor_y(lvl[i], fp);
			if ((double)fp.y <= g) {
				fp.y = (real_t)g;
				dv.y = 0.0f;
			} else {
				dv.y = (real_t)((double)dv.y - b.k_fall_g * delta);
			}
			pos[i] = fp;
			vel[i] = dv;
		} else if ((double)dv.length_squared() > 0.01) {
			Vector3 dp = pos[i] + dv * (real_t)delta;
			dp = Vector3((real_t)clampd(dp.x, -lim, lim), dp.y, (real_t)clampd(dp.z, -lim, lim));
			dp.y = (real_t)floor_y(lvl[i], dp);
			pos[i] = dp;
			vel[i] = dv * (real_t)maxd(0.0, 1.0 - 6.0 * delta);
		}
		return;
	}
	Vector3 p = pos[i];
	int tg = target[i];
	Vector3 desired;
	Vector3 face = facing[i];
	hit_flash[i] = (float)maxd((double)hit_flash[i] - delta, 0.0);
	atk_cooldown[i] = (float)((double)atk_cooldown[i] - delta);
	atk_anim[i] = (float)maxd((double)atk_anim[i] - delta, 0.0);
	int ut = utype[i];
	// 跑速／騎術技能的速度倍率（GDScript 一直有乘；2026-12-14 補上，國家兵種攻城時兩版才一致）
	double walk = b.u_walk_d[ut] * b.lr_spd(lo[i]);
	double run = b.u_run_d[ut] * b.lr_spd(lo[i]);
	if (ladder_carrier(i)) {
		walk *= sg_carry_speed;
		run *= sg_carry_speed;
	}
	trample_cd[i] = (float)maxd((double)trample_cd[i] - delta, 0.0);
	int climb = 0;
	bool use_slot = tg == NO_TARGET;
	bool cav = ut == b.ut_cav;
	bool drawn = false;                // 弓兵拿著副武器（2026-12-14 攻城戰也換，同野戰 / GDScript）
	if (side_out && !b.l_side.empty() && b.l_side[lo[i]] == 1 && stun[i] <= 0.0f) {
		drawn = sidearm_switch(i, p, tg);
	}
	if (stun[i] > 0.0f) {
		stun[i] = (float)((double)stun[i] - delta);
		use_slot = false;
	} else if (cav && disengage_t[i] > 0.0f) {
		disengage_t[i] = (float)((double)disengage_t[i] - delta);
		desired = face * (real_t)run;
		use_slot = false;
	} else if (tg != NO_TARGET) {
		Vector3 tp = target_pos(tg);
		bool nav = false;
		bool nav_queue = false;
		// 攻城戰：目標在別層（牆上／城外）就先走導航點（梯子、坡道、城門）
		int mode = siege_mode(i, tg, tp);
		if (mode == 2) {
			use_slot = true;
		} else if (mode == 1) {
			nav = true;
			tp = waypoint(lvl[i], p, tp, target_zone(tg), ladder_pref(i), cav);
			climb = last_climb;
			nav_queue = last_queue && !ladder_open(p);
		} else if (lvl[i] == 0 && tg >= 0 && lvl[tg] == 1) {
			// 敵人站在坡道下段、就在攻擊距離內：邊打邊往坡道上擠
			(void)waypoint(0, p, tp, b.zn_wall, ladder_pref(i), cav);
			climb = last_climb;
		} else if (lvl[i] == 0 && zone_of(0, p.x) == b.zn_in) {
			// 同一層但中間隔著坡道：先繞到坡道外端
			Vector3 dt = ramp_detour(p, tp, rad[i]);
			if (dt != tp) {
				nav = true;
				tp = dt;
			}
		}
		if (!use_slot) {
			Vector3 to = tp - p;
			to.y = 0.0;
			double d = (double)to.length();
			double reach = (double)b.l_reach[lo[i]] + ((tg == TARGET_PLAYER && pl_mounted) ? 0.9 : 0.0);
			double near = reach * 0.85;
			if (sg_stall && tg >= 0 && lvl[i] + lvl[tg] >= 3) {
				near = reach + sg_stall_reach;   // 一個在梯上、一個在牆頂（或都在梯上）
			}
			if (d > 0.001) {
				face = to / (real_t)d;
			}
			int sq_i = squad[i];
			if (nav) {
				desired = face * (real_t)run;
				if (nav_queue) {
					// 梯腳排隊：接近排隊點就放慢、到了站著等（GDScript 同一套）
					desired *= (real_t)clampd((d - sg_queue_stop) / sg_queue_slow, 0.0, 1.0);
				}
			} else if (drawn && d > reach * 0.85 && drawn_leashed(i, tp)) {
				use_slot = true;
			} else if (ut == b.ut_arc && !drawn && (d > b.k_archer_min_range || std::fabs((double)tp.y - (double)p.y) > 1.7)) {
				// 弓兵：射程內站定放箭，射程外前進；行進命令中先走到隊形位置再射
				if (sq_order[sq_i] == b.or_move && (double)p.distance_squared_to(slot_position(sq_i, slot[i])) > 9.0) {
					use_slot = true;
				} else if (d > archer_range_l(lo[i], (double)p.y - (double)tp.y) || arc_walled(i)) {
					if (sq_keep[sq_i] != 0 && sq_order[sq_i] != b.or_charge) {
						use_slot = true;
					} else {
						desired = face * (real_t)run;
					}
				} else if (atk_cooldown[i] <= 0.0f) {
					atk_anim[i] = (float)b.lr_shot_anim(lo[i]);
					atk_cooldown[i] = b._g_range(b.lr_shot_min(lo[i]), b.lr_shot_max(lo[i]));
					fire_arrow(i, p, tg, d, false);
				}
			} else if (d > near) {
				desired = face * (real_t)((d > 6.0 || cav) ? run : walk);
			} else {
				if (b.l_backoff[lo[i]] && d < (double)b.l_min_d[lo[i]]) {
					desired = -face * (real_t)walk * (real_t)0.6;
				} else if (drawn && tg >= 0 && b.l_backoff[lo[tg]] && d > (double)b.l_min_d[lo[tg]] * 0.8) {
					desired = face * (real_t)walk * (real_t)0.7;
				}
				if (cav && !b.is_ha(lo[i])) {     // 騎射手的 engage_t 記射了幾支箭（GDScript 同）
					engage_t[i] = (float)((double)engage_t[i] + delta);
					if (std::fmod((double)engage_t[i], b.K_CAV_THROW) > b.k_cav_melee_time) {
						engage_t[i] = (float)(std::floor((double)engage_t[i] / b.K_CAV_THROW) * b.K_CAV_THROW);
						disengage_t[i] = (float)b.k_cav_disengage;
						face = (-face).rotated(Vector3(0, 1, 0), b._g_range(-0.7, 0.7));
					}
				}
				if (atk_cooldown[i] <= 0.0f && atk_hit_at[i] <= 0.0f) {
					atk_anim[i] = 0.45f;
					atk_hit_at[i] = (float)(drawn ? b.k_side_windup : 0.25);
					atk_cooldown[i] = b._g_range(b.l_cd_min[lo[i]], b.l_cd_max[lo[i]]);
				}
			}
		}
	}
	if (use_slot) {
		int sq_i = squad[i];
		int order = sq_order[sq_i];
		bool has_goal = false;
		Vector3 goal;
		int goal_zone = 0;
		if (order != b.or_charge || (sq_role[sq_i] == b.role_ram && !sg_gate_broken)) {
			goal = slot_position(sq_i, slot[i]);
			has_goal = true;
			goal_zone = sq_zone[sq_i];
		}
		if (order == b.or_attack && sq_tsq[sq_i] >= 0 && sq_alive[sq_tsq[sq_i]] > 0) {
			goal = sq_center[sq_tsq[sq_i]];
			has_goal = true;
		} else if (order == b.or_charge && !has_goal) {
			goal = siege_objective(i);
			goal_zone = obj_zone;
			has_goal = true;
		}
		if (has_goal) {
			bool far = false;
			bool queue = false;
			if (lvl[i] == 2 || zone_of(lvl[i], p.x) != goal_zone || (lvl[i] == 1 && (tower_split(p, goal) || tower_detour(p, goal) != goal))) {
				goal = waypoint(lvl[i], p, goal, goal_zone, ladder_pref(i), cav);
				climb = last_climb;
				queue = last_queue && !ladder_open(p);
				far = true;
			} else if (lvl[i] == 0 && goal_zone == b.zn_in) {
				Vector3 dt2 = ramp_detour(p, goal, rad[i]);
				if (dt2 != goal) {
					goal = dt2;
					far = true;
				}
			}
			Vector3 to = goal - p;
			to.y = 0.0;
			double d = (double)to.length();
			if (d > 0.4 || far) {
				desired = to / (real_t)maxd(d, 0.001) * (real_t)((d > 8.0 || far) ? b.k_run_speed : b.k_walk_speed) *
						(real_t)(far ? 1.0 : mind(1.0, d / 1.5));
				if (queue) {
					// 梯腳排隊：接近排隊點就放慢、到了站著等（GDScript 同一套）
					desired *= (real_t)clampd((d - sg_queue_stop) / sg_queue_slow, 0.0, 1.0);
				}
				face = to / (real_t)maxd(d, 0.001);
			} else {
				face = sq_facing[squad[i]];
			}
		}
	}
	// 攻擊結算
	if (atk_hit_at[i] > 0.0f) {
		atk_hit_at[i] = (float)((double)atk_hit_at[i] - delta);
		if (atk_hit_at[i] <= 0.0f && tg != NO_TARGET) {
			resolve_strike(i, p, face, tg);
		}
	}
	// 騎兵在坡道、牆頂上（窄、陡）只用步行速度
	if (cav && lvl[i] != 0) {
		desired = desired.limit_length((real_t)walk);
	}
	siege_move_one(i, desired, face, climb, delta);
}

// GDScript _move_one 的攻城分支（deferred = false：衝撞傷害當場結算）
void DecideRun::siege_move_one(int i, Vector3 desired, Vector3 face, int climb, double delta) {
	Vector3 p = pos[i];
	Vector3 v = vel[i];
	int ut = utype[i];
	double run = b.u_run[ut] * b.lr_spd(lo[i]);   // 2026-12-14：同 GDScript _move_one 乘跑速／騎術倍率
	if (ladder_carrier(i)) {
		run *= sg_carry_speed;
	}
	if (lvl[i] == 0) {
		desired = moat_steer(p, desired);
	}
	Vector3 push;
	double my_r = rad[i];
	int my_team = team[i];
	double cav_speed = ut == b.ut_cav_mv ? (double)v.length() : 0.0;
	double block = 0.0;
	double ddl = vlen2(desired.x, desired.z);
	double ddx = ddl > 0.1 ? (double)desired.x / ddl : 0.0;
	double ddz = ddl > 0.1 ? (double)desired.z / ddl : 0.0;
	int cx = cell_x(p.x);
	int cz = cell_x(p.z);
	int contacts = 0;
	for (int gz = std::max(cz - 1, 0); gz < std::min(cz + 2, grid_w); gz++) {
		if (contacts >= b.max_contacts) {
			break;
		}
		for (int gx = std::max(cx - 1, 0); gx < std::min(cx + 2, grid_w); gx++) {
			if (contacts >= b.max_contacts) {
				break;
			}
			int j = cell_head[gz * grid_w + gx];
			while (j != -1 && contacts < b.max_contacts) {
				if (j != i && std::fabs((double)pos[j].y - (double)p.y) < 1.3) {
					double dx = (double)p.x - (double)pos[j].x;
					double dz = (double)p.z - (double)pos[j].z;
					double d2 = dx * dx + dz * dz;
					if (ddl > 0.1 && team[j] == my_team && d2 < 2.6 && state[j] != b.st_dead_mv) {
						double ahead_j = -(dx * ddx + dz * ddz);
						if (ahead_j > 0.0 && ahead_j * ahead_j > d2 * 0.6) {
							block = std::max(block, 1.0 - std::sqrt(d2) / 1.6);
						}
					}
					double sd = my_r + (double)rad[j] + 0.1;
					if (d2 < sd * sd && d2 > 0.000001) {
						contacts += 1;
						double dd = std::sqrt(d2);
						double k = (sd - dd) / dd;
						push.x = (real_t)((double)push.x + dx * k);
						push.z = (real_t)((double)push.z + dz * k);
						// 騎兵衝撞：高速撞上前方的敵兵 → 傷害＋擊飛，自己也減速（當場結算）
						if (cav_speed > b.cav_charge_speed && team[j] != my_team && trample_cd[j] <= 0.0f &&
								(-dx * (double)v.x - dz * (double)v.z) > 0.0) {
							trample_cd[j] = (float)trample_cooldown;
							Vector3 vdir = v / (real_t)cav_speed;
							double c_dmg = (10.0 + cav_speed * 1.5) * b.l_charge[lo[i]];
							Vector3 c_knock = vdir * (real_t)(0.5 + cav_speed * 0.08);
							apply_damage(j, c_dmg, c_knock, b.src_charge);
							ev(7, cav_speed, 0, pos[j] + Vector3(0, 1.0, 0));
							v *= (real_t)0.6;
							cav_speed = v.length();
						}
					}
				}
				j = cell_next[j];
			}
		}
	}
	// 地形障礙（岩石，含城內主堡）
	if (b.ob_w > 0) {
		int ocx = clampi_((int)(((double)p.x + b.half) / b.ob_cell), 0, b.ob_w - 1);
		int ocz = clampi_((int)(((double)p.z + b.half) / b.ob_cell), 0, b.ob_w - 1);
		for (const Vector3 &ob : b.ob_grid[(size_t)ocz * b.ob_w + ocx]) {
			double ox = (double)p.x - (double)ob.x;
			double oz = (double)p.z - (double)ob.y;
			double rr = (double)ob.z + my_r;
			double od2 = ox * ox + oz * oz;
			if (od2 < rr * rr && od2 > 0.000001) {
				double od = std::sqrt(od2);
				push.x = (real_t)((double)push.x + ox / od * (rr - od) * 2.0);
				push.z = (real_t)((double)push.z + oz / od * (rr - od) * 2.0);
			}
		}
	}
	// 玩家與馬
	if (mv_has_player && std::fabs((double)pl_pos.y - (double)p.y) < 1.5) {
		double rx = (double)p.x - (double)pl_pos.x;
		double rz = (double)p.z - (double)pl_pos.z;
		double rd2 = rx * rx + rz * rz;
		double min_d = mv_pl_radius + my_r;
		if (rd2 < min_d * min_d && rd2 > 0.000001) {
			double rd = std::sqrt(rd2);
			push.x = (real_t)((double)push.x + rx / rd * (min_d - rd) * 3.0);
			push.z = (real_t)((double)push.z + rz / rd * (min_d - rd) * 3.0);
			double ahead_d = rx * (double)mv_pl_fwd.x + rz * (double)mv_pl_fwd.z;
			if (pl_mounted && mv_pl_speed > trample_speed && team[i] != mv_pl_team && trample_cd[i] <= 0.0f && ahead_d > -0.3) {
				trample_cd[i] = (float)trample_cooldown;
				double lat_d = rx * -(double)mv_pl_fwd.z + rz * (double)mv_pl_fwd.x;
				Vector3 side_dir = Vector3(-mv_pl_fwd.z, 0, mv_pl_fwd.x) * (real_t)(lat_d >= 0.0 ? 1.0 : -1.0);
				Vector3 knock = (mv_pl_fwd * (real_t)0.3 + side_dir).normalized() * (real_t)(0.6 + mv_pl_speed * 0.1);
				bool killed = apply_damage(i, 6.0 + mv_pl_speed * 1.2, knock, b.src_player);
				v = vel[i];
				ev(8, mv_pl_speed, killed ? 1 : 0, p + Vector3(0, 1.0, 0));
			}
		}
		if (team[i] == mv_pl_team && mv_pl_speed > 3.0 && rd2 < 25.0) {
			double ahead = rx * (double)mv_pl_fwd.x + rz * (double)mv_pl_fwd.z;
			double lateral = rx * -(double)mv_pl_fwd.z + rz * (double)mv_pl_fwd.x;
			if (ahead > 0.0 && ahead < 5.0 && std::fabs(lateral) < 1.6) {
				double side = lateral >= 0.0 ? 1.0 : -1.0;
				desired += Vector3(-mv_pl_fwd.z, 0, mv_pl_fwd.x) * (real_t)side * (real_t)3.5;
			}
		}
	}
	// 地形：上坡變慢、下坡稍快（只在地面）
	double dl = vlen2(desired.x, desired.z);
	if (dl > 0.1 && lvl[i] == 0 && !in_moat(p)) {
		desired *= (real_t)b._move_factor(p.x, p.z, (double)desired.x / dl, (double)desired.z / dl);
	}
	if (ut == b.ut_cav_mv) {
		Vector3 want = face;
		double dlen = vlen2(desired.x, desired.z);
		if (dlen > 0.1) {
			want = desired / (real_t)dlen;
		}
		double cur = std::atan2((double)facing[i].x, (double)facing[i].z);
		double diff = wrapf_s(std::atan2((double)want.x, (double)want.z) - cur, -Math_PI, Math_PI);
		double tr = lerp_s(b.cav_turn_slow, b.cav_turn_fast, clampd(vlen2(v.x, v.z) / run, 0.0, 1.0));
		cur += clampd(diff, -tr * delta, tr * delta);
		face = Vector3((real_t)std::sin(cur), 0.0, (real_t)std::cos(cur));
		if (dlen > 0.1) {
			desired = face * (real_t)dlen * (real_t)clampd(std::cos(diff), 0.25, 1.0);
		}
		push *= (real_t)b.cav_push_scale;
	} else if (ddl > 0.1) {
		desired *= (real_t)(1.0 - block * 0.75);
		double cur_a = std::atan2((double)facing[i].x, (double)facing[i].z);
		double dif_a = wrapf_s(std::atan2((double)face.x, (double)face.z) - cur_a, -Math_PI, Math_PI);
		cur_a += clampd(dif_a, -9.0 * delta, 9.0 * delta);
		face = Vector3((real_t)std::sin(cur_a), 0.0, (real_t)std::cos(cur_a));
	} else {
		double cur_b = std::atan2((double)facing[i].x, (double)facing[i].z);
		double dif_b = wrapf_s(std::atan2((double)face.x, (double)face.z) - cur_b, -Math_PI, Math_PI);
		cur_b += clampd(dif_b, -9.0 * delta, 9.0 * delta);
		face = Vector3((real_t)std::sin(cur_b), 0.0, (real_t)std::cos(cur_b));
	}
	v = v.lerp(desired, (real_t)std::min(1.0, 8.0 * delta));
	Vector3 pv = push * (real_t)4.0;
	double pl = pv.length();
	if (pl > 4.0) {
		pv *= (real_t)(4.0 / pl);
	}
	Vector3 ps = push_s[i].lerp(pv, (real_t)std::min(1.0, 14.0 * delta));
	push_s[i] = ps;
	if (lvl[i] == 2) {
		// 雲梯上：只能沿梯子上下，速度有上限
		v.z = 0.0;
		double cs = on_belfry(p.z) ? b.sg_bel_climb : b.sg_ladder_speed;
		v.x = (real_t)clampd(v.x, -cs, cs);
		ps = Vector3((real_t)clampd(ps.x, -1.5, 1.5), 0, 0);
	}
	p.x = (real_t)((double)p.x + ((double)v.x + (double)ps.x) * delta);
	p.z = (real_t)((double)p.z + ((double)v.z + (double)ps.z) * delta);
	if (lvl[i] == 0 && climb > 0 && ladder_foot_busy(p.z)) {
		climb = 0;             // 梯腳有人正在爬：排隊等
	} else if (lvl[i] == 2) {
		p.x = (real_t)mind(p.x, ladder_ahead_limit(i));
	}
	p = resolve(lvl[i], pos[i], p, my_r, climb);
	if (lvl[i] == 2 && last_level == 1 && !on_belfry(p.z) && ladder_top_blocked(i, p)) {
		// 梯頂有敵人擋著：上不去，只能在梯頂跟他打
		p = pos[i];
		p.x = (real_t)mind(p.x, b.sg_walk_x0 - 0.15);
	} else {
		lvl[i] = (uint8_t)last_level;
	}
	double lim = b.half - 4.0;
	p.x = (real_t)clampd(p.x, -lim, lim);
	p.z = (real_t)clampd(p.z, -lim, lim);
	p.y = (real_t)floor_y(lvl[i], p);
	pos[i] = p;
	vel[i] = v;
	facing_w[i] = face;
	if (atk_anim[i] > 0.0f) {
		state[i] = (uint8_t)b.st_engage;
	} else if ((double)v.length_squared() > (state[i] == b.st_move_mv ? 0.09 : 0.36)) {
		state[i] = (uint8_t)b.st_move_mv;
	} else {
		state[i] = (uint8_t)b.st_idle;
	}
}

// ---------------------------------------------------------------------------
// 一個物理步
// ---------------------------------------------------------------------------
Array BattleSim::siege_pass(const Array &p_soa, const Array &p_sqa, const Array &p_arrows, const PackedFloat64Array &p_params,
		int64_t p_rng_state) {
	Array out;
	if (!sg_ready || !dc_ready || p_soa.size() < 31 || p_sqa.size() < 14 || p_arrows.size() < 8 || p_params.size() < 36 + 5 * (int64_t)sg_ladder_z.size() + 5) {
		ERR_PRINT("BattleSim.siege_pass: 尚未 siege_setup 或參數不足");
		return out;
	}
	SoaCopies s(p_soa);
	ArrowCopies a(p_arrows);
	PackedInt32Array alive = p_sqa[4];
	PackedByteArray sq_team = p_sqa[0], sq_order = p_sqa[1], sq_type = p_sqa[5], sq_form = p_sqa[6], sq_keep = p_sqa[7];
	PackedVector3Array sq_anchor = p_sqa[2], sq_facing = p_sqa[3], sq_center = p_sqa[9];
	PackedInt32Array sq_tsq = p_sqa[8];
	PackedFloat32Array sq_spread = p_sqa[10];
	PackedByteArray sq_role = p_sqa[11], sq_zone = p_sqa[12];
	PackedInt32Array sq_ladder = p_sqa[13];

	DecideRun r(*this);
	s.bind(r);
	s.bind_move(r);
	a.bind(r);
	r.squad_count = (int)sq_team.size();
	r.sq_team = sq_team.ptr();
	r.sq_order = sq_order.ptr();
	r.sq_type = sq_type.ptr();
	r.sq_form = sq_form.ptr();
	r.sq_keep = sq_keep.ptr();
	r.sq_anchor = sq_anchor.ptr();
	r.sq_facing = sq_facing.ptr();
	r.sq_center = sq_center.ptr();
	r.sq_alive = alive.ptrw();
	r.sq_tsq = sq_tsq.ptr();
	r.sq_spread = sq_spread.ptr();
	r.sq_role = sq_role.ptr();
	r.sq_zone = sq_zone.ptr();
	r.sq_ladder = sq_ladder.ptr();

	const double *pr = p_params.ptr();
	double sd = pr[2];
	r.battle_time = pr[3];
	r.pl_exists = pr[4] != 0.0;
	r.pl_targetable = pr[5] != 0.0;
	r.pl_pos = Vector3((real_t)pr[6], (real_t)pr[7], (real_t)pr[8]);
	r.pl_mounted = pr[9] != 0.0;
	r.pl_team_for_target = (int)pr[10];
	r.pl_vel = Vector3((real_t)pr[11], (real_t)pr[12], (real_t)pr[13]);
	r.immortal = pr[14] != 0.0;
	r.origin = pr[15];
	r.cell_size = pr[16];
	r.grid_w = std::max(1, (int)pr[17]);
	r.arrow_next = (int)pr[18];
	r.mv_has_player = pr[20] != 0.0;
	r.mv_pl_fwd = Vector3((real_t)pr[21], (real_t)pr[22], (real_t)pr[23]);
	r.mv_pl_speed = pr[24];
	r.mv_pl_radius = pr[25];
	r.mv_pl_team = (int)pr[26];
	r.trample_speed = pr[27];
	r.trample_cooldown = pr[28];
	r.siege = true;
	r.sg_attacker = (int)pr[29];
	r.sg_sortie = pr[30] != 0.0;
	r.sg_gate_broken = pr[31] != 0.0;
	r.sg_ram_pos = Vector3((real_t)pr[32], (real_t)pr[33], (real_t)pr[34]);
	r.sg_base_y = pr[35];
	{
		int nl = std::min((int)sg_ladder_z.size(), (int)DecideRun::SG_MAX_LADDERS);
		int o = 36;
		for (int k = 0; k < nl; k++) {
			r.sg_lad_up[k] = pr[o] != 0.0;
			r.sg_lad_carried[k] = pr[o + 1] != 0.0;
			r.sg_lad_raise[k] = pr[o + 2];
			r.sg_lad_x[k] = pr[o + 3];
			r.sg_lad_z[k] = pr[o + 4];
			o += 5;
		}
		r.sg_arc_ladder = pr[o] != 0.0;
		r.sg_arc_pref = pr[o + 1];
		r.sg_arc_ram_z = pr[o + 2];
		r.sg_carry_r = pr[o + 3];
		r.sg_carry_speed = pr[o + 4];
		if ((int)p_params.size() > o + 6) {
			r.sg_queue_stop = pr[o + 5];
			r.sg_queue_slow = pr[o + 6];
		}
		for (int k = 0; k < nl && o + 7 + k < (int)p_params.size(); k++) {
			r.sg_moat_done[k] = pr[o + 7 + k] != 0.0;
		}
		if ((int)p_params.size() > o + 9 + nl) {
			r.sg_stall = pr[o + 7 + nl] != 0.0;
			r.sg_stall_reach = pr[o + 8 + nl];
			r.sg_stall_dy = pr[o + 9 + nl];
		}
		if ((int)p_params.size() > o + 12 + nl) {
			r.sg_arc_focus = pr[o + 10 + nl];
			r.sg_arc_counter = pr[o + 11 + nl];
			r.sg_mouth = pr[o + 12 + nl];
		}
		if ((int)p_params.size() > o + 13 + nl) {
			r.sg_wall_shot = pr[o + 13 + nl];
		}
	}
	g_state = (uint64_t)p_rng_state;

	// 和 GDScript 同樣的順序：攻擊名額重算 → 個人決策 → 雲梯排隊 → 每個士兵行動、出手、移動
	r.recount();
	for (int i = 0; i < r.cnt; i++) {
		if (r.state[i] == st_dead_dc) {
			continue;
		}
		r.think_timer[i] = (float)((double)r.think_timer[i] - sd);
		if (r.think_timer[i] <= 0.0f) {
			r.think(i);
		}
	}
	r.build_ladder_queue();
	for (int i = 0; i < r.cnt; i++) {
		r.siege_one(i, sd);
	}

	out.push_back(s.changed());
	out.push_back(alive);
	out.push_back(a.all());
	out.push_back(r.events);
	out.push_back(bsrun_counters(r, r.think_calls, r.player_att_n));
	out.push_back((int64_t)g_state);
	out.push_back(r.arrow_next);
	return out;
}

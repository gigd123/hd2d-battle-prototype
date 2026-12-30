// 戰場運算引擎：第 2 步，野戰的空間網格、推擠、騎兵衝撞判定、轉向、速度與位置。
//
// 逐行對照 GDScript 參考版（scripts/battle/battle_manager.gd 的 _rebuild_grid、_move_one、
// scripts/world/battle_terrain.gd 的 get_height、move_factor、obstacles_near），--sim=check 會逐值比對。
// 為了和 GDScript 結果相同，型別照 GDScript 的規則：
// - GDScript 的 float 變數是 double；Vector2/Vector3 的分量與運算是 float（godot-cpp 的 Vector3 也是）。
// - 「向量 * 數字」先把數字轉成 float 再乘（和 Godot 的 Variant 運算一樣）。
// - 士兵依編號順序更新，後面的士兵看到的是前面士兵這一步已經移動後的位置（和 GDScript 版一樣）。
#include "battle_sim.h"

#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/core/math.hpp>
#include <godot_cpp/variant/vector2.hpp>

#include <algorithm>
#include <cmath>

using namespace godot;

namespace {

inline double clampd(double v, double lo, double hi) {
	return v < lo ? lo : (v > hi ? hi : v);
}

inline int clampi_(int v, int lo, int hi) {
	return v < lo ? lo : (v > hi ? hi : v);
}

inline bool approx_eq(double a, double b) {
	if (a == b) {
		return true;
	}
	double tol = 0.00001 * std::fabs(a);
	if (tol < 0.00001) {
		tol = 0.00001;
	}
	return std::fabs(a - b) < tol;
}

// GDScript 的 wrapf（double 版）
inline double wrapf_d(double value, double mn, double mx) {
	double range = mx - mn;
	if (std::fabs(range) < 0.00001) {
		return mn;
	}
	double result = value - (range * std::floor((value - mn) / range));
	if (approx_eq(result, mx)) {
		return mn;
	}
	return result;
}

inline double lerpd(double a, double b, double w) {
	return a + (b - a) * w;
}

// GDScript 的 Vector2(x, z).length()：float 運算
inline double len2f(float x, float z) {
	return (double)Vector2(x, z).length();
}

} // namespace

void BattleSim::move_setup(const PackedFloat64Array &p_consts, const PackedFloat64Array &p_u_run,
		const PackedFloat64Array &p_l_charge, const PackedFloat32Array &p_heights, const PackedFloat64Array &p_terrain,
		const PackedVector3Array &p_obstacles) {
	if (p_consts.size() < 11 || p_terrain.size() < 9) {
		ERR_PRINT("BattleSim.move_setup: 參數不足");
		mv_ready = false;
		return;
	}
	cav_charge_speed = p_consts[0];
	cav_turn_slow = p_consts[1];
	cav_turn_fast = p_consts[2];
	cav_push_scale = p_consts[3];
	max_contacts = (int)p_consts[4];
	ut_cav_mv = (int)p_consts[5];
	st_idle = (int)p_consts[6];
	st_move_mv = (int)p_consts[7];
	st_engage = (int)p_consts[8];
	st_dead_mv = (int)p_consts[9];
	map_margin = p_consts[10];
	mv_l_g_charge.clear();
	mv_l_set.clear();
	mv_l_set_reach.clear();
	mv_l_set_base.clear();
	mv_l_set_slow.clear();
	mv_set_max_reach = 0.0;
	mv_cr_on = false;
	const int64_t nl = p_l_charge.size();
	if (p_consts.size() >= 15) {
		mv_guard_cos = p_consts[11];
		mv_brace_slow = p_consts[12];
		mv_sw_charge = p_consts[13];
		mv_gd_wall = (int)p_consts[14];
		// 常數後面：舉盾衝撞倍率 nl 個 → 長槍截停常數 4 個 → 截停倍率、槍尖距離、平均傷害、截停後馬速各 nl 個
		int64_t end_g = std::min<int64_t>(p_consts.size(), 15 + nl);
		mv_l_g_charge.assign(p_consts.ptr() + 15, p_consts.ptr() + end_g);
		if (p_consts.size() >= 15 + nl + 4 + 4 * nl) {
			const double *c = p_consts.ptr() + 15 + nl;
			mv_set_per_speed = c[0];
			mv_set_wall = c[1];
			mv_set_cos = c[2];
			mv_set_max_reach = c[3];
			mv_l_set.assign(c + 4, c + 4 + nl);
			mv_l_set_reach.assign(c + 4 + nl, c + 4 + 2 * nl);
			mv_l_set_base.assign(c + 4 + 2 * nl, c + 4 + 3 * nl);
			mv_l_set_slow.assign(c + 4 + 3 * nl, c + 4 + 4 * nl);
			if (p_consts.size() >= 15 + nl + 4 + 4 * nl + 7) {
				const double *q = c + 4 + 4 * nl;
				mv_cr_on = q[0] != 0.0;
				mv_hold = q[1];
				mv_hold_speed = q[2];
				mv_side_push = q[3];
				mv_cav_gap = q[4];
				mv_push_turn = q[5];
				mv_side_max = q[6];
			}
		}
	}
	mv_l_g_charge.resize(nl, 1.0);
	mv_l_set.resize(nl, 0.0);
	mv_l_set_reach.resize(nl, 0.0);
	mv_l_set_base.resize(nl, 0.0);
	mv_l_set_slow.resize(nl, 1.0);
	u_run.assign(p_u_run.ptr(), p_u_run.ptr() + p_u_run.size());
	l_charge.assign(p_l_charge.ptr(), p_l_charge.ptr() + p_l_charge.size());
	heights.assign(p_heights.ptr(), p_heights.ptr() + p_heights.size());
	samples = (int)p_terrain[0];
	cell = p_terrain[1];
	half = p_terrain[2];
	uphill = p_terrain[3];
	downhill = p_terrain[4];
	ground_speed = p_terrain[5];
	has_water = p_terrain[6] != 0.0;
	water_level = p_terrain[7];
	ob_cell = p_terrain[8];
	cav_rules = p_terrain.size() > 9 && p_terrain[9] != 0.0;
	cav_uphill_quad = p_terrain.size() > 10 ? p_terrain[10] : 2.0;
	cav_ground_speed = p_terrain.size() > 11 ? p_terrain[11] : ground_speed;
	if (p_terrain.size() > 19) {
		mom_gain = p_terrain[12];
		mom_up_free = p_terrain[13];
		mom_uphill = p_terrain[14];
		mom_low_decay = p_terrain[15];
		mom_turn_free = p_terrain[16];
		mom_turn = p_terrain[17];
		mom_hit = p_terrain[18];
		mom_dmg_base = p_terrain[19];
		mom_dmg_max = p_terrain.size() > 20 ? p_terrain[20] : 1.25;
	}
	// 岩石格子：和 BattleTerrain._build_obstacle_grid 一樣（同樣的登記順序）
	double size_m = half * 2.0;
	ob_w = (int)std::ceil(size_m / ob_cell);
	ob_grid.assign((size_t)ob_w * ob_w, std::vector<Vector3>());
	for (int64_t k = 0; k < p_obstacles.size(); k++) {
		Vector3 ob = p_obstacles[k];
		double reach = (double)ob.z + 1.0;
		int x0 = clampi_((int)(((double)ob.x - reach + half) / ob_cell), 0, ob_w - 1);
		int x1 = clampi_((int)(((double)ob.x + reach + half) / ob_cell), 0, ob_w - 1);
		int z0 = clampi_((int)(((double)ob.y - reach + half) / ob_cell), 0, ob_w - 1);
		int z1 = clampi_((int)(((double)ob.y + reach + half) / ob_cell), 0, ob_w - 1);
		for (int cz = z0; cz <= z1; cz++) {
			for (int cx = x0; cx <= x1; cx++) {
				ob_grid[(size_t)cz * ob_w + cx].push_back(ob);
			}
		}
	}
	mv_ready = samples > 1 && (int64_t)heights.size() >= (int64_t)samples * samples;
}

double BattleSim::_height(double x, double z) const {
	double fx = clampd((x + half) / cell, 0.0, samples - 1.001);
	double fz = clampd((z + half) / cell, 0.0, samples - 1.001);
	int ix = (int)fx;
	int iz = (int)fz;
	double tx = fx - ix;
	double tz = fz - iz;
	int i = iz * samples + ix;
	double h00 = heights[i];
	double h10 = heights[i + 1];
	double h01 = heights[i + samples];
	double h11 = heights[i + samples + 1];
	return lerpd(lerpd(h00, h10, tx), lerpd(h01, h11, tx), tz);
}

double BattleSim::_move_factor(double x, double z, double dx, double dz, bool cav) const {
	double h0 = _height(x, z);
	double grade = (_height(x + dx * 1.5, z + dz * 1.5) - h0) / 1.5;
	double f = 1.0;
	if (grade > 0.0) {
		if (cav) {
			f = std::max(0.35, 1.0 - grade * grade * cav_uphill_quad);
		} else {
			f = std::max(0.35, 1.0 - grade * uphill);
		}
	} else {
		f = 1.0 + std::min(-grade, 0.4) * downhill;
	}
	double gs = cav ? cav_ground_speed : ground_speed;
	if (gs != 1.0) {
		f *= gs;
	}
	if (has_water && h0 < water_level) {
		double depth = water_level - h0;
		if (cav) {
			f *= lerpd(0.95, 0.35, clampd((depth - 0.1) / (0.8 - 0.1), 0.0, 1.0));
		} else {
			f *= lerpd(0.9, 0.42, clampd(depth / 0.7, 0.0, 1.0));
		}
	}
	return f;
}

// 一步的衝鋒動能變化（GDScript BattleManager.mom_step 同一套算式）
double BattleSim::_mom_step(double m, double spd, double grade, double turn_w, double delta) const {
	if (spd <= cav_charge_speed) {
		m -= mom_low_decay * delta;
	} else if (grade > mom_up_free) {
		m -= grade * grade * mom_uphill * delta;
	} else {
		m += mom_gain * delta;
	}
	if (turn_w > mom_turn_free) {
		double e = turn_w - mom_turn_free;
		m -= e * e * mom_turn * delta;
	}
	return clampd(m, 0.0, 1.0);
}

Array BattleSim::grid_rebuild(const PackedVector3Array &p_pos, const PackedByteArray &p_state,
		const PackedInt32Array &p_squad, const PackedVector3Array &p_squad_center, int p_squad_count, double p_origin,
		double p_cell, int p_grid_w) {
	int cnt = (int)p_pos.size();
	PackedInt32Array cell_head;
	cell_head.resize((int64_t)p_grid_w * p_grid_w);
	PackedInt32Array cell_next;
	cell_next.resize(cnt);
	PackedInt32Array sq_head;
	sq_head.resize(p_squad_count);
	PackedInt32Array sq_next;
	sq_next.resize(cnt);
	PackedVector3Array center = p_squad_center;
	center.resize(p_squad_count);
	PackedFloat32Array spread;
	spread.resize(p_squad_count);
	int32_t *ch = cell_head.ptrw();
	int32_t *cn = cell_next.ptrw();
	int32_t *sh = sq_head.ptrw();
	int32_t *sn = sq_next.ptrw();
	Vector3 *ctr = center.ptrw();
	float *spr = spread.ptrw();
	std::fill(ch, ch + (int64_t)p_grid_w * p_grid_w, -1);
	std::fill(sh, sh + p_squad_count, -1);
	std::fill(cn, cn + cnt, 0);
	std::fill(sn, sn + cnt, 0);
	std::vector<Vector3> sums((size_t)p_squad_count, Vector3());
	std::vector<int> ns((size_t)p_squad_count, 0);
	const Vector3 *pos = p_pos.ptr();
	const uint8_t *st = p_state.ptr();
	const int32_t *sq = p_squad.ptr();
	for (int i = 0; i < cnt; i++) {
		if (st[i] == st_dead_mv) {
			continue;
		}
		int cx = clampi_((int)(((double)pos[i].x - p_origin) / p_cell), 0, p_grid_w - 1);
		int cz = clampi_((int)(((double)pos[i].z - p_origin) / p_cell), 0, p_grid_w - 1);
		int c = cz * p_grid_w + cx;
		cn[i] = ch[c];
		ch[c] = i;
		int s = sq[i];
		sn[i] = sh[s];
		sh[s] = i;
		sums[s] += pos[i];
		ns[s] += 1;
	}
	for (int s = 0; s < p_squad_count; s++) {
		if (ns[s] > 0) {
			ctr[s] = sums[s] / (real_t)ns[s];
		}
		double far = 0.0;
		int j = sh[s];
		Vector3 c2 = ctr[s];
		while (j != -1) {
			far = std::max(far, (double)Vector2(pos[j].x - c2.x, pos[j].z - c2.z).length_squared());
			j = sn[j];
		}
		spr[s] = (float)std::sqrt(far);
	}
	Array out;
	out.push_back(cell_head);
	out.push_back(cell_next);
	out.push_back(sq_head);
	out.push_back(sq_next);
	out.push_back(center);
	out.push_back(spread);
	return out;
}

Array BattleSim::move_pass(int p_phase, int p_div, double p_delta, const PackedVector3Array &p_pos,
		const PackedVector3Array &p_vel, const PackedVector3Array &p_facing, const PackedVector3Array &p_push,
		const PackedByteArray &p_state, const PackedFloat32Array &p_trample_cd, const PackedByteArray &p_utype,
		const PackedByteArray &p_team, const PackedFloat32Array &p_rad, const PackedInt32Array &p_lo,
		const PackedFloat32Array &p_atk_anim, const PackedFloat32Array &p_set_ready, const PackedVector3Array &p_guard, const PackedVector3Array &p_desired, const PackedVector3Array &p_face,
		const PackedInt32Array &p_cell_head, const PackedInt32Array &p_cell_next, const PackedFloat64Array &p_params,
		const PackedFloat32Array &p_mom) {
	// 會改的陣列先複製一份（GDScript 那邊還持有原陣列），算完整塊傳回去
	PackedVector3Array o_pos = p_pos;
	PackedVector3Array o_vel = p_vel;
	PackedVector3Array o_facing = p_facing;
	PackedVector3Array o_push = p_push;
	PackedByteArray o_state = p_state;
	PackedFloat32Array o_tcd = p_trample_cd;
	PackedFloat32Array o_mom = p_mom;
	PackedFloat64Array events;
	Array out;
	if (!mv_ready || p_params.size() < 18 || p_div < 1) {
		ERR_PRINT("BattleSim.move_pass: 尚未 move_setup 或參數不足");
		out.push_back(o_pos);
		out.push_back(o_vel);
		out.push_back(o_facing);
		out.push_back(o_push);
		out.push_back(o_state);
		out.push_back(o_tcd);
		out.push_back(events);
		out.push_back(o_mom);
		return out;
	}
	int cnt = (int)p_pos.size();
	Vector3 *pos = o_pos.ptrw();
	Vector3 *vel = o_vel.ptrw();
	Vector3 *facing = o_facing.ptrw();
	Vector3 *push_s = o_push.ptrw();
	uint8_t *state = o_state.ptrw();
	float *trample_cd = o_tcd.ptrw();
	const bool has_mom = o_mom.size() == p_pos.size();
	float *cmom = o_mom.ptrw();
	const uint8_t *utype = p_utype.ptr();
	const uint8_t *team = p_team.ptr();
	const float *rad = p_rad.ptr();
	const int32_t *lo = p_lo.ptr();
	const float *atk_anim = p_atk_anim.ptr();
	// 長槍截停：每個人下一次能截停的時間（戰鬥時間，秒）；params[17] = 現在的戰鬥時間
	const bool has_set_ready = p_set_ready.size() == p_pos.size();
	const float *set_ready = p_set_ready.ptr();
	const double now = p_params[17];
	const bool has_guard = p_guard.size() == p_pos.size();
	const Vector3 *guard = p_guard.ptr();
	const Vector3 *desired_in = p_desired.ptr();
	const Vector3 *face_in = p_face.ptr();
	const int32_t *cell_head = p_cell_head.ptr();
	const int32_t *cell_next = p_cell_next.ptr();

	const double delta = p_delta;
	const bool has_player = p_params[1] != 0.0;
	const Vector3 pl_pos((real_t)p_params[2], (real_t)p_params[3], (real_t)p_params[4]);
	const Vector3 pl_fwd((real_t)p_params[5], (real_t)p_params[6], (real_t)p_params[7]);
	const double pl_speed = p_params[8];
	const double pl_radius = p_params[9];
	const bool pl_mounted = p_params[10] != 0.0;
	const int pl_team = (int)p_params[11];
	const double trample_speed = p_params[12];
	const double trample_cooldown = p_params[13];
	const double grid_origin = p_params[14];
	const double cell_size = p_params[15];
	const int grid_w = (int)p_params[16];
	const double pl_mom = p_params.size() > 18 ? p_params[18] : 1.0;
	const double lim = half - map_margin;
	bool pl_set_done = false;   // 這一輪已經有人刺中玩家的馬（一輪最多一次）

	for (int i = p_phase; i < cnt; i += p_div) {
		if (state[i] == st_dead_mv) {
			continue;
		}
		Vector3 desired = desired_in[i];
		Vector3 face = face_in[i];
		Vector3 p = pos[i];
		Vector3 v = vel[i];
		int ut = utype[i];
		double run = u_run[ut] * lr_spd(lo[i]);

		// 分離力（網格鄰居）
		Vector3 push;
		double fpx = 0.0, fpz = 0.0;   // 其中友軍推的部分
		double my_r = rad[i];
		int my_team = team[i];
		double cav_speed = ut == ut_cav_mv ? (double)v.length() : 0.0;
		// 衝鋒動能（只有野戰的騎兵；其他人固定 0）
		const bool use_mom = ut == ut_cav_mv && cav_rules && has_mom;
		double mom = use_mom ? (double)cmom[i] : 0.0;
		double block = 0.0;
		double ddl = len2f(desired.x, desired.z);
		double ddx = ddl > 0.1 ? (double)desired.x / ddl : 0.0;
		double ddz = ddl > 0.1 ? (double)desired.z / ddl : 0.0;
		int cx = clampi_((int)(((double)p.x - grid_origin) / cell_size), 0, grid_w - 1);
		int cz = clampi_((int)(((double)p.z - grid_origin) / cell_size), 0, grid_w - 1);
		// 長槍截停：衝鋒中衝進前方長槍／大劍兵的槍尖 → 被刺中（事件種類 2）、馬被截停（撞上之前就停下，後面不算衝撞）
		if (cav_speed > cav_charge_speed && mv_set_max_reach > 0.0) {
			double vdx = (double)v.x / cav_speed;
			double vdz = (double)v.z / cav_speed;
			int sj = -1;
			double best = INFINITY;
			int rc = (int)std::ceil((mv_set_max_reach + my_r) / cell_size);
			for (int gz = std::max(cz - rc, 0); gz < std::min(cz + rc + 1, grid_w); gz++) {
				for (int gx = std::max(cx - rc, 0); gx < std::min(cx + rc + 1, grid_w); gx++) {
					int j = cell_head[gz * grid_w + gx];
					while (j != -1) {
						int lj = lo[j];
						if (team[j] != my_team && mv_l_set[lj] > 0.0 && state[j] != st_dead_mv && atk_anim[j] <= 0.0f &&
								(!has_set_ready || (double)set_ready[j] <= now)) {
							double dx = (double)pos[j].x - (double)p.x;
							double dz = (double)pos[j].z - (double)p.z;
							double d = std::sqrt(dx * dx + dz * dz);
							if (d > 0.001 && d <= mv_l_set_reach[lj] + my_r && d < best) {
								double ux = dx / d;
								double uz = dz / d;
								if (ux * vdx + uz * vdz > mv_set_cos &&
										-((double)facing[j].x * ux + (double)facing[j].z * uz) > mv_guard_cos) {
									sj = j;
									best = d;
								}
							}
						}
						j = cell_next[j];
					}
				}
			}
			if (sj >= 0) {
				double sd = (mv_l_set_base[lo[sj]] + cav_speed * mv_set_per_speed) * mv_l_set[lo[sj]];
				if (has_guard) {
					Vector3 gs = guard[sj];
					if (gs.y == (real_t)mv_gd_wall && -((double)gs.x * vdx + (double)gs.z * vdz) > mv_guard_cos) {
						sd *= 1.0 + mv_set_wall * wall_str(sj);
					}
				}
				events.push_back(2.0);
				events.push_back(i);
				events.push_back(sd);
				events.push_back(sj);
				events.push_back(0.0);
				events.push_back(cav_speed);
				events.push_back(i);
				events.push_back(mom);
				events.push_back(cav_speed);
				v *= (real_t)mv_l_set_slow[lo[sj]];
				cav_speed = v.length();
			}
		}
		int contacts = 0;
		for (int gz = std::max(cz - 1, 0); gz < std::min(cz + 2, grid_w); gz++) {
			if (contacts >= max_contacts) {
				break;
			}
			for (int gx = std::max(cx - 1, 0); gx < std::min(cx + 2, grid_w); gx++) {
				if (contacts >= max_contacts) {
					break;
				}
				int j = cell_head[gz * grid_w + gx];
				while (j != -1 && contacts < max_contacts) {
					if (j != i) {
						double dx = (double)p.x - (double)pos[j].x;
						double dz = (double)p.z - (double)pos[j].z;
						double d2 = dx * dx + dz * dz;
						if (ddl > 0.1 && team[j] == my_team && d2 < 2.6 && state[j] != st_dead_mv) {
							double ahead_j = -(dx * ddx + dz * ddz);
							if (ahead_j > 0.0 && ahead_j * ahead_j > d2 * 0.6) {
								block = std::max(block, 1.0 - std::sqrt(d2) / 1.6);
							}
						}
						double sd = my_r + (double)rad[j] + 0.1;
						if (mv_cr_on && ut == ut_cav_mv && utype[j] == ut_cav_mv && team[j] == my_team && cav_speed < cav_charge_speed) {
							sd += mv_cav_gap;   // 慢下來的友軍騎兵多留一點
						}
						if (d2 < sd * sd && d2 > 0.000001) {
							contacts += 1;
							double dd = std::sqrt(d2);
							double k = (sd - dd) / dd;
							if (mv_cr_on && team[j] == my_team) {
								// 站定的人少被推，走動的人多讓開
								const bool hold_i = (double)v.length_squared() < mv_hold_speed * mv_hold_speed;
								if (hold_i != ((double)vel[j].length_squared() < mv_hold_speed * mv_hold_speed)) {
									k *= hold_i ? mv_hold : 2.0 - mv_hold;
								}
							}
							push.x = (real_t)((double)push.x + dx * k);
							push.z = (real_t)((double)push.z + dz * k);
							if (team[j] == my_team) {
								fpx += dx * k;
								fpz += dz * k;
							}
							// 騎兵衝撞：高速撞上前方的敵兵 → 傷害（事件）＋擊飛，自己也減速
							if (cav_speed > cav_charge_speed && team[j] != my_team && trample_cd[j] <= 0.0f &&
									(-dx * (double)v.x - dz * (double)v.z) > 0.0) {
								trample_cd[j] = (float)trample_cooldown;
								Vector3 vdir = v / (real_t)cav_speed;
								double c_dmg = (10.0 + cav_speed * 1.5) * l_charge[lo[i]];
								double mom0 = mom;
								if (use_mom) {
									c_dmg *= _mom_dmg_mult(mom);
									mom *= mom_hit;
								}
								// 楔形（排得整齊時）：衝撞更痛、撞人後馬速保留較多（衝得進去）
								double wedge = wedge_str(i);
								if (wedge > 0.0) {
									c_dmg *= 1.0 + k_wedge_dmg * wedge;
								}
								Vector3 c_knock = vdir * (real_t)(0.5 + cav_speed * 0.08);
								bool braced = false;
								if (has_guard) {
									// 撞上舉盾的人（盾朝著馬）：傷害、擊退都減輕，馬也被擋得比較慢
									Vector3 gj = guard[j];
									if (gj.y > 0.0f && atk_anim[j] <= 0.0f && mv_l_g_charge[lo[j]] < 1.0 &&
											(double)Vector3(gj.x, 0, gj.z).dot(-vdir) > mv_guard_cos) {
										double gm = mv_l_g_charge[lo[j]] * (gj.y == (real_t)mv_gd_wall ? wall_mult(mv_sw_charge, wall_str(j)) : 1.0);
										c_dmg *= gm;
										c_knock *= (real_t)gm;
										braced = true;
									}
								}
								// 緊密／鬆散（被撞的那一隊）：傷害、擊退、撞人後馬速（GDScript 同一套）
								double dm[3];
								density_mults(dense_of(j), dm);
								c_dmg *= dm[0];
								c_knock *= (real_t)dm[1];
								if (state[j] != st_dead_mv) {
									vel[j] = vel[j] + Vector3(c_knock.x, 0, c_knock.z) * (real_t)8.0;
									// 撞在舉起的盾上：事件 4，最後一格改放衝撞的騎兵（GDScript 段末算盾的耐久）
									events.push_back(braced ? 4.0 : 0.0);
									events.push_back(j);
									events.push_back(c_dmg);
									events.push_back(c_knock.x);
									events.push_back(c_knock.z);
									events.push_back(braced ? (double)i : cav_speed);
									events.push_back(i);
									events.push_back(mom0);
									events.push_back(cav_speed);
								}
								v *= (real_t)((braced ? mv_brace_slow : (wedge > 0.0 ? 0.6 + (k_wedge_keep - 0.6) * wedge : 0.6)) * dm[2]);
								cav_speed = v.length();
							}
						}
					}
					j = cell_next[j];
				}
			}
		}
		// 地形障礙（岩石、樹）。野戰是實心的（步騎都一樣）：推力另外算（騎兵不打折）、往樹裡走的分量改成沿著樹幹繞
		Vector3 ob_push;
		Vector3 tree_n;
		bool tree_hit = false;
		if (ob_w > 0) {
			int ocx = clampi_((int)(((double)p.x + half) / ob_cell), 0, ob_w - 1);
			int ocz = clampi_((int)(((double)p.z + half) / ob_cell), 0, ob_w - 1);
			for (const Vector3 &ob : ob_grid[(size_t)ocz * ob_w + ocx]) {
				double ox = (double)p.x - (double)ob.x;
				double oz = (double)p.z - (double)ob.y;
				double rr = (double)ob.z + my_r;
				double od2 = ox * ox + oz * oz;
				if (od2 < rr * rr && od2 > 0.000001) {
					double od = std::sqrt(od2);
					if (cav_rules) {
						ob_push.x = (real_t)((double)ob_push.x + ox / od * (rr - od) * 2.0);
						ob_push.z = (real_t)((double)ob_push.z + oz / od * (rr - od) * 2.0);
						tree_n = Vector3((real_t)(ox / od), 0, (real_t)(oz / od));
						tree_hit = true;
					} else {
						push.x = (real_t)((double)push.x + ox / od * (rr - od) * 2.0);
						push.z = (real_t)((double)push.z + oz / od * (rr - od) * 2.0);
					}
				}
			}
		}
		if (tree_hit) {
			double din = (double)desired.x * (double)tree_n.x + (double)desired.z * (double)tree_n.z;
			if (din < 0.0) {
				double dmag = len2f(desired.x, desired.z);
				desired -= tree_n * (real_t)din;
				double tl = len2f(desired.x, desired.z);
				if (tl < dmag * 0.3) {
					Vector3 side(-tree_n.z, 0, tree_n.x);
					if ((double)side.x * (double)desired.x + (double)side.z * (double)desired.z < 0.0) {
						side = -side;
					}
					desired = side * (real_t)dmag * (real_t)0.5;
				}
			}
		}
		// 玩家與馬：重疊就推開；高速奔馳時前方的士兵會往側邊閃避
		if (has_player) {
			double rx = (double)p.x - (double)pl_pos.x;
			double rz = (double)p.z - (double)pl_pos.z;
			double rd2 = rx * rx + rz * rz;
			double min_d = pl_radius + my_r;
			// 長槍截停玩家的馬（和電腦騎兵同一套規則）：玩家騎馬衝進這個人的槍尖 → 刺中玩家（事件種類 3）、馬被截停（GDScript 處理）
			bool stabbed_pl = false;
			if (pl_mounted && pl_speed > trample_speed && team[i] != pl_team && !pl_set_done && mv_l_set[lo[i]] > 0.0 &&
					atk_anim[i] <= 0.0f && (!has_set_ready || (double)set_ready[i] <= now)) {
				double sd2 = std::sqrt(rd2);
				if (sd2 > 0.001 && sd2 <= mv_l_set_reach[lo[i]] + pl_radius) {
					double ux = rx / sd2;
					double uz = rz / sd2;
					if (ux * (double)pl_fwd.x + uz * (double)pl_fwd.z > mv_set_cos &&
							-((double)facing[i].x * ux + (double)facing[i].z * uz) > mv_guard_cos) {
						double pl_set = (mv_l_set_base[lo[i]] + pl_speed * mv_set_per_speed) * mv_l_set[lo[i]];
						if (has_guard) {
							Vector3 gs = guard[i];
							if (gs.y == (real_t)mv_gd_wall && -((double)gs.x * (double)pl_fwd.x + (double)gs.z * (double)pl_fwd.z) > mv_guard_cos) {
								pl_set *= 1.0 + mv_set_wall * wall_str(i);
							}
						}
						events.push_back(3.0);
						events.push_back(i);
						events.push_back(pl_set);
						events.push_back(0.0);
						events.push_back(0.0);
						events.push_back(pl_speed);
						events.push_back(-1.0);
						events.push_back(pl_mom);
						events.push_back(pl_speed);
						pl_set_done = true;
						stabbed_pl = true;
					}
				}
			}
			if (rd2 < min_d * min_d && rd2 > 0.000001) {
				double rd = std::sqrt(rd2);
				push.x = (real_t)((double)push.x + rx / rd * (min_d - rd) * 3.0);
				push.z = (real_t)((double)push.z + rz / rd * (min_d - rd) * 3.0);
				double ahead_d = rx * (double)pl_fwd.x + rz * (double)pl_fwd.z;
				if (pl_mounted && pl_speed > trample_speed && team[i] != pl_team && trample_cd[i] <= 0.0f &&
						ahead_d > -0.3 && !stabbed_pl) {
					trample_cd[i] = (float)trample_cooldown;
					double lat_d = rx * -(double)pl_fwd.z + rz * (double)pl_fwd.x;
					Vector3 side_dir = Vector3(-pl_fwd.z, 0, pl_fwd.x) * (real_t)(lat_d >= 0.0 ? 1.0 : -1.0);
					Vector3 knock = (pl_fwd * (real_t)0.3 + side_dir).normalized() * (real_t)(0.6 + pl_speed * 0.1);
					double t_dmg = (6.0 + pl_speed * 1.2) * _mom_dmg_mult(pl_mom);
					bool pl_braced = false;
					if (has_guard) {
						// 舉盾擋住玩家的馬：傷害、擊退都減輕
						Vector3 gi = guard[i];
						if (gi.y > 0.0f && atk_anim[i] <= 0.0f && mv_l_g_charge[lo[i]] < 1.0 &&
								(double)Vector3(gi.x, 0, gi.z).dot(-pl_fwd) > mv_guard_cos) {
							double gm = mv_l_g_charge[lo[i]] * (gi.y == (real_t)mv_gd_wall ? wall_mult(mv_sw_charge, wall_str(i)) : 1.0);
							t_dmg *= gm;
							knock *= (real_t)gm;
							pl_braced = true;
						}
					}
					// 緊密／鬆散：玩家騎馬撞進去也一樣（只乘傷害、擊退）
					double pdm[3];
					density_mults(dense_of(i), pdm);
					t_dmg *= pdm[0];
					knock *= (real_t)pdm[1];
					vel[i] = vel[i] + Vector3(knock.x, 0, knock.z) * (real_t)8.0;
					events.push_back(1.0);
					events.push_back(i);
					events.push_back(t_dmg);
					events.push_back(knock.x);
					events.push_back(knock.z);
					events.push_back(pl_speed);
					events.push_back(-1.0);
					events.push_back(pl_mom);
					events.push_back(pl_speed);
					v = vel[i];
				}
			}
			// 只有友軍會讓路；敵軍不閃避
			if (team[i] == pl_team && pl_speed > 3.0 && rd2 < 25.0) {
				double ahead = rx * (double)pl_fwd.x + rz * (double)pl_fwd.z;
				double lateral = rx * -(double)pl_fwd.z + rz * (double)pl_fwd.x;
				if (ahead > 0.0 && ahead < 5.0 && std::fabs(lateral) < 1.6) {
					double side = lateral >= 0.0 ? 1.0 : -1.0;
					desired += Vector3(-pl_fwd.z, 0, pl_fwd.x) * (real_t)side * (real_t)3.5;
				}
			}
		}

		// 地形：上坡變慢、下坡稍快，涉水與積雪減速
		double turn_w = 0.0;
		double dl = len2f(desired.x, desired.z);
		if (dl > 0.1) {
			desired *= (real_t)_move_factor(p.x, p.z, (double)desired.x / dl, (double)desired.z / dl, ut == ut_cav_mv && cav_rules);
		}
		if (ut == ut_cav_mv) {
			// 馬不能橫著走：身體朝向以有限速度轉向目標方向，速度只沿身體朝向
			Vector3 want = face;
			double dlen = len2f(desired.x, desired.z);
			if (dlen > 0.1) {
				want = desired / (real_t)dlen;
				if (mv_cr_on && cav_speed < cav_charge_speed) {
					want += Vector3((real_t)(fpx * mv_push_turn), 0, (real_t)(fpz * mv_push_turn));   // 被友軍擠：轉向空的那邊走開
				}
			}
			double cur = std::atan2((double)facing[i].x, (double)facing[i].z);
			double diff = wrapf_d(std::atan2((double)want.x, (double)want.z) - cur, -Math_PI, Math_PI);
			double tr = lerpd(cav_turn_slow, cav_turn_fast, clampd(len2f(v.x, v.z) / run, 0.0, 1.0));
			double turn_d = clampd(diff, -tr * delta, tr * delta);
			cur += turn_d;
			turn_w = std::fabs(turn_d) / std::max(delta, 0.0001);
			face = Vector3((real_t)std::sin(cur), 0.0, (real_t)std::cos(cur));
			if (mv_cr_on) {
				// 速度跟著馬頭轉，轉彎不往外滑
				const double tc = std::cos(turn_d);
				const double ts = std::sin(turn_d);
				v = Vector3((real_t)((double)v.x * tc + (double)v.z * ts), v.y, (real_t)((double)v.z * tc - (double)v.x * ts));
			}
			if (dlen > 0.1) {
				desired = face * (real_t)dlen * (real_t)clampd(std::cos(diff), 0.25, 1.0);
			}
			push *= (real_t)cav_push_scale;
			if (mv_cr_on) {
				// 往馬身側面的推力打折，馬不會被人群橫著推走
				const double pf = (double)push.x * (double)face.x + (double)push.z * (double)face.z;
				push = Vector3((real_t)((double)face.x * pf + ((double)push.x - (double)face.x * pf) * mv_side_push), 0,
						(real_t)((double)face.z * pf + ((double)push.z - (double)face.z * pf) * mv_side_push));
			}
			push += ob_push;
		} else if (ddl > 0.1) {
			desired *= (real_t)(1.0 - block * 0.75);
			double cur_a = std::atan2((double)facing[i].x, (double)facing[i].z);
			double dif_a = wrapf_d(std::atan2((double)face.x, (double)face.z) - cur_a, -Math_PI, Math_PI);
			cur_a += clampd(dif_a, -9.0 * delta, 9.0 * delta);
			face = Vector3((real_t)std::sin(cur_a), 0.0, (real_t)std::cos(cur_a));
		} else {
			double cur_b = std::atan2((double)facing[i].x, (double)facing[i].z);
			double dif_b = wrapf_d(std::atan2((double)face.x, (double)face.z) - cur_b, -Math_PI, Math_PI);
			cur_b += clampd(dif_b, -9.0 * delta, 9.0 * delta);
			face = Vector3((real_t)std::sin(cur_b), 0.0, (real_t)std::cos(cur_b));
		}
		if (ut != ut_cav_mv) {
			push += ob_push;
		}
		v = v.lerp(desired, (real_t)std::min(1.0, 8.0 * delta));
		if (tree_hit) {
			// 實心樹：撞上去的那部分速度沒了；騎兵掉多少速度就掉多少比例的動能
			double vin = (double)v.x * (double)tree_n.x + (double)v.z * (double)tree_n.z;
			if (vin < 0.0) {
				double sp0 = len2f(v.x, v.z);
				v -= tree_n * (real_t)vin;
				if (use_mom && sp0 > 0.001) {
					mom *= len2f(v.x, v.z) / sp0;
				}
			}
		}
		if (use_mom) {
			double hs = len2f(v.x, v.z);
			double g = 0.0;
			if (hs > 0.1) {
				g = (_height((double)p.x + (double)v.x / hs * 1.5, (double)p.z + (double)v.z / hs * 1.5) - _height(p.x, p.z)) / 1.5;
			}
			mom = _mom_step(mom, hs, g, turn_w, delta);
		}
		if (has_mom && cav_rules) {
			cmom[i] = (float)mom;
		}
		// 推擠速度平滑＋上限
		Vector3 pv = push * (real_t)4.0;
		double pl = pv.length();
		if (pl > 4.0) {
			pv *= (real_t)(4.0 / pl);
		}
		Vector3 ps = push_s[i].lerp(pv, (real_t)std::min(1.0, 14.0 * delta));
		if (mv_cr_on && ut == ut_cav_mv && !tree_hit) {
			// 側推不超過前後走動速度的一定比例，馬不會橫著滑
			const double fx = face.x, fz = face.z;
			const double pf = (double)ps.x * fx + (double)ps.z * fz;
			const double lx = (double)ps.x - fx * pf, lz = (double)ps.z - fz * pf;
			const double ll = std::sqrt(lx * lx + lz * lz);
			const double lm = std::fabs(pf + (double)v.x * fx + (double)v.z * fz) * mv_side_max;
			if (ll > lm) {
				ps = Vector3((real_t)(fx * pf + lx * lm / ll), 0, (real_t)(fz * pf + lz * lm / ll));
			}
		}
		push_s[i] = ps;
		p.x = (real_t)((double)p.x + ((double)v.x + (double)ps.x) * delta);
		p.z = (real_t)((double)p.z + ((double)v.z + (double)ps.z) * delta);
		p.x = (real_t)clampd(p.x, -lim, lim);
		p.z = (real_t)clampd(p.z, -lim, lim);
		p.y = (real_t)_height(p.x, p.z);
		pos[i] = p;
		vel[i] = v;
		facing[i] = face;
		if (atk_anim[i] > 0.0f) {
			state[i] = (uint8_t)st_engage;
		} else if ((double)v.length_squared() > (state[i] == st_move_mv ? 0.09 : 0.36)) {
			state[i] = (uint8_t)st_move_mv;
		} else {
			state[i] = (uint8_t)st_idle;
		}
	}
	out.push_back(o_pos);
	out.push_back(o_vel);
	out.push_back(o_facing);
	out.push_back(o_push);
	out.push_back(o_state);
	out.push_back(o_tcd);
	out.push_back(events);
	out.push_back(o_mom);
	return out;
}

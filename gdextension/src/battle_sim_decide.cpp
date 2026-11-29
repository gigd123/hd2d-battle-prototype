// 戰場運算引擎：第 3 步，野戰的個人決策（找敵、選目標）、出手與傷害結算、弓兵放箭、箭矢飛行與命中。
//
// 逐行對照 GDScript 參考版（scripts/battle/battle_manager.gd 的 _recount_attackers、_think、_find_enemy、
// _find_enemy_global、_nearest_by_squads、_nearest_in_squad、slot_position、_move_and_fight 的決策段、
// _resolve_strike、apply_damage、_kill、_archer_refuge、_fire_arrow、_update_arrows、_step_arrow），
// --sim=check 會逐值比對。
//
// 亂數：和 GDScript 共用同一個戰鬥亂數序列（BattleManager.rng，Godot 的 RandomNumberGenerator = PCG32）。
// 呼叫時把 rng.state 傳進來，這裡用和 Godot 完全相同的算法往下抽，結束時把新的 state 傳回去。
// 這樣 C++ 版和 GDScript 版抽到的亂數、順序都一樣，整場戰鬥可以逐值比對；亂數仍然只屬於這一場戰鬥。
//
// 會影響戰鬥以外物件的事（玩家受傷、音效特效、陣亡統計）不在這裡做，記成事件傳回 GDScript 依序處理
// （GDScript 參考版也是同樣先記下、整段跑完再處理）。
// 型別規則同第 2 步：GDScript 的 float 是 double；Vector2/Vector3 是 float；存進 Packed 陣列才轉成 float。
#include "battle_sim.h"

#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/core/math.hpp>
#include <godot_cpp/variant/vector2.hpp>

#include <algorithm>
#include <cmath>

using namespace godot;

namespace {

const int NO_TARGET = -1;
const int TARGET_PLAYER = -2;
const double INF_D = INFINITY;

inline double clampd(double v, double lo, double hi) {
	return v < lo ? lo : (v > hi ? hi : v);
}
inline int clampi_(int v, int lo, int hi) {
	return v < lo ? lo : (v > hi ? hi : v);
}
inline double maxd(double a, double b) {
	return a > b ? a : b;
}
inline double mind(double a, double b) {
	return a < b ? a : b;
}

template <typename T>
std::vector<T> to_vec(const Variant &v) {
	std::vector<T> out;
	switch (v.get_type()) {
		case Variant::PACKED_FLOAT32_ARRAY: {
			PackedFloat32Array a = v;
			for (int64_t k = 0; k < a.size(); k++) out.push_back((T)a[k]);
		} break;
		case Variant::PACKED_FLOAT64_ARRAY: {
			PackedFloat64Array a = v;
			for (int64_t k = 0; k < a.size(); k++) out.push_back((T)a[k]);
		} break;
		case Variant::PACKED_INT32_ARRAY: {
			PackedInt32Array a = v;
			for (int64_t k = 0; k < a.size(); k++) out.push_back((T)a[k]);
		} break;
		case Variant::PACKED_BYTE_ARRAY: {
			PackedByteArray a = v;
			for (int64_t k = 0; k < a.size(); k++) out.push_back((T)a[k]);
		} break;
		case Variant::ARRAY: {
			Array a = v;
			for (int64_t k = 0; k < a.size(); k++) out.push_back((T)(double)a[k]);
		} break;
		default:
			break;
	}
	return out;
}

} // namespace

// ---------------------------------------------------------------------------
// 和 Godot RandomNumberGenerator 相同的亂數（core/math/random_pcg.h、thirdparty/misc/pcg.cpp）
// ---------------------------------------------------------------------------
uint32_t BattleSim::_g_rand() {
	uint64_t old = g_state;
	g_state = old * 6364136223846793005ULL + G_INC;
	uint32_t xorshifted = (uint32_t)(((old >> 18u) ^ old) >> 27u);
	uint32_t rot = (uint32_t)(old >> 59u);
	return (xorshifted >> rot) | (xorshifted << ((-rot) & 31));
}

static inline int clz32(uint32_t x) {
#if defined(__GNUC__) || defined(__clang__)
	return __builtin_clz(x);
#else
	int n = 0;
	while (!(x & 0x80000000u)) {
		x <<= 1;
		n++;
	}
	return n;
#endif
}

float BattleSim::_g_randf() {
	uint32_t proto_exp_offset = _g_rand();
	if (proto_exp_offset == 0) {
		return 0;
	}
	return std::ldexp((float)(_g_rand() | 0x80000001u), -32 - clz32(proto_exp_offset));
}

// GDScript rng.randf_range(a, b)：參數轉成 float，float 運算
float BattleSim::_g_range(double p_from, double p_to) {
	float from = (float)p_from;
	float to = (float)p_to;
	float r = _g_randf();
	return r * (to - from) + from;
}

// GDScript rng.randfn(mean, dev)（float 版 Box-Muller，和 Godot 一樣的運算型別）
float BattleSim::_g_randfn(double p_mean, double p_dev) {
	float mean = (float)p_mean;
	float dev = (float)p_dev;
	float temp = _g_randf();
	if (temp < 0.00001) {
		temp += 0.00001;
	}
	float c = std::cos((float)6.283185307179586 * _g_randf());
	return (float)(mean + dev * (c * std::sqrt(-2.0 * std::log(temp))));
}

// ---------------------------------------------------------------------------
// 開戰時傳入的常數與武器配置表
// ---------------------------------------------------------------------------
void BattleSim::decide_setup(const PackedFloat64Array &p_consts, const Array &p_units, const Array &p_loadout) {
	dc_ready = false;
	if (p_consts.size() < 43 || p_units.size() < 4 || p_loadout.size() < 15) {
		ERR_PRINT("BattleSim.decide_setup: 參數不足");
		return;
	}
	const double *c = p_consts.ptr();
	k_search_radius = c[0];
	k_engage_radius = c[1];
	k_leash = c[2];
	k_archer_range = c[3];
	k_hg_range_max = c[4];
	k_hg_range_per_m = c[5];
	k_archer_min_range = c[6];
	k_point_blank = c[7];
	k_close_cd_min = c[8];
	k_close_cd_max = c[9];
	k_close_spread = c[10];
	k_close_dmg = c[11];
	k_refuge_range = c[12];
	k_cav_melee_time = c[13];
	k_cav_disengage = c[14];
	k_max_attackers = (int)c[15];
	k_max_attackers_player = (int)c[16];
	k_think_near = c[17];
	k_think_far = c[18];
	k_walk_speed = c[19];
	k_run_speed = c[20];
	k_arrow_speed = c[21];
	k_arrow_gravity = c[22];
	k_hg_dmg_per_m = c[23];
	k_max_arrows = (int)c[24];
	k_arrow_dmg_min = c[25];
	k_arrow_dmg_max = c[26];
	k_arrow_dmg_player = c[27];
	k_arrow_stuck = c[28];
	ut_inf = (int)c[29];
	ut_arc = (int)c[30];
	ut_cav = (int)c[31];
	ut_sword = (int)c[32];
	or_move = (int)c[33];
	or_charge = (int)c[34];
	or_attack = (int)c[35];
	fm_tight = (int)c[36];
	fm_loose = (int)c[37];
	fm_wedge = (int)c[38];
	st_dead_dc = (int)c[39];
	src_melee = (int)c[40];
	src_arrow = (int)c[41];
	src_player = (int)c[42];
	u_walk_d = to_vec<double>(p_units[0]);
	u_run_d = to_vec<double>(p_units[1]);
	u_spacing = to_vec<double>(p_units[2]);
	u_height = to_vec<double>(p_units[3]);
	l_reach = to_vec<float>(p_loadout[0]);
	l_dmg_min = to_vec<float>(p_loadout[1]);
	l_dmg_max = to_vec<float>(p_loadout[2]);
	l_cd_min = to_vec<float>(p_loadout[3]);
	l_cd_max = to_vec<float>(p_loadout[4]);
	l_cos_half = to_vec<float>(p_loadout[5]);
	l_max_t = to_vec<int>(p_loadout[6]);
	l_acc = to_vec<float>(p_loadout[7]);
	l_block = to_vec<float>(p_loadout[8]);
	l_arrow = to_vec<float>(p_loadout[9]);
	l_min_d = to_vec<float>(p_loadout[10]);
	l_close = to_vec<float>(p_loadout[11]);
	l_backoff = to_vec<uint8_t>(p_loadout[12]);
	l_knock = to_vec<float>(p_loadout[13]);
	l_vs_cav = to_vec<float>(p_loadout[14]);
	dc_ready = mv_ready && u_walk_d.size() >= 4 && !l_reach.empty();
}

// ---------------------------------------------------------------------------
// 一次呼叫期間用到的陣列與玩家資訊
// ---------------------------------------------------------------------------
namespace godot {

struct DecideRun {
	BattleSim &b;
	int cnt = 0;
	int squad_count = 0;
	// 士兵
	Vector3 *pos = nullptr, *prev_pos = nullptr, *vel = nullptr;
	const Vector3 *facing = nullptr;
	const uint8_t *team = nullptr;
	const int32_t *squad = nullptr, *slot = nullptr;
	float *hp = nullptr;
	uint8_t *state = nullptr;
	int32_t *target = nullptr;
	float *think_timer = nullptr, *atk_cooldown = nullptr, *atk_anim = nullptr, *atk_hit_at = nullptr;
	float *stun = nullptr, *hit_flash = nullptr, *dead_time = nullptr;
	int32_t *attackers = nullptr;
	float *trample_cd = nullptr;
	const uint8_t *utype = nullptr;
	float *engage_t = nullptr, *disengage_t = nullptr;
	const uint8_t *lo = nullptr;
	const int32_t *cell_head = nullptr, *cell_next = nullptr, *sq_head = nullptr, *sq_next = nullptr;
	const float *rad = nullptr;
	uint8_t *arc_blocked = nullptr;
	// 小隊
	const uint8_t *sq_team = nullptr, *sq_order = nullptr, *sq_type = nullptr, *sq_form = nullptr, *sq_keep = nullptr;
	const Vector3 *sq_anchor = nullptr, *sq_facing = nullptr, *sq_center = nullptr;
	int32_t *sq_alive = nullptr;
	const int32_t *sq_tsq = nullptr;
	const float *sq_spread = nullptr;
	// 箭
	Vector3 *a_pos = nullptr, *a_vel = nullptr;
	uint8_t *a_team = nullptr, *a_state = nullptr;
	int32_t *a_src = nullptr;
	float *a_life = nullptr, *a_mult = nullptr, *a_dmg = nullptr;
	int arrow_next = 0;
	// 網格
	double origin = 0.0, cell_size = 1.6;
	int grid_w = 1;
	// 玩家
	bool pl_exists = false, pl_targetable = false, pl_mounted = false;
	Vector3 pl_pos, pl_vel;
	int pl_team_for_target = 0;
	bool immortal = false;
	double battle_time = 0.0;
	int player_att_n = 0;
	int think_calls = 0;
	// 輸出
	PackedFloat64Array events;
	int counters[8] = { 0, 0, 0, 0, 0, 0, 0, 0 };   // 近戰擊殺 ×2、放箭 ×2、箭命中 ×2、箭擊殺 ×2

	explicit DecideRun(BattleSim &p_b) :
			b(p_b) {}

	void ev(double kind, double a, double bb, const Vector3 &p) {
		events.push_back(kind);
		events.push_back(a);
		events.push_back(bb);
		events.push_back(p.x);
		events.push_back(p.y);
		events.push_back(p.z);
	}

	Vector3 target_pos(int tg) const {
		if (tg == TARGET_PLAYER) {
			return pl_exists ? pl_pos : Vector3();
		}
		return pos[tg];
	}

	Vector3 slot_position(int sq, int k) const {
		Vector3 f = sq_facing[sq];
		Vector3 right(-f.z, 0, f.x);
		double sp = b.u_spacing[sq_type[sq]];
		double lat = 0.0;
		double back = 0.0;
		if (sq_form[sq] == b.fm_wedge) {
			int row = (int)std::floor((std::sqrt(8.0 * k + 1.0) - 1.0) * 0.5);
			int idx = k - row * (row + 1) / 2;
			lat = (idx - row * 0.5) * sp * 1.15;
			back = row * sp;
		} else {
			double m = sq_form[sq] == b.fm_tight ? 0.72 : (sq_form[sq] == b.fm_loose ? 1.9 : 1.0);
			lat = ((k % 5) - 2) * sp * m;
			back = (k / 5) * sp * m;
		}
		return sq_anchor[sq] + right * (real_t)lat - f * (real_t)back;
	}

	int cell_x(double x) const {
		return clampi_((int)((x - origin) / cell_size), 0, grid_w - 1);
	}

	void recount() {
		std::fill(attackers, attackers + cnt, 0);
		player_att_n = 0;
		for (int i = 0; i < cnt; i++) {
			int tg = target[i];
			if (state[i] == b.st_dead_dc) {
				continue;
			}
			if (tg >= 0) {
				attackers[tg] += 1;
			} else if (tg == TARGET_PLAYER) {
				player_att_n += 1;
			}
		}
	}

	int nearest_in_squad(const Vector3 &p, int s) const {
		int best = NO_TARGET;
		double best_d = INF_D;
		int j = sq_head[s];
		while (j != -1) {
			double d = (double)p.distance_squared_to(pos[j]);
			if (d < best_d) {
				best_d = d;
				best = j;
			}
			j = sq_next[j];
		}
		return best;
	}

	int nearest_by_squads(int i, const Vector3 &p, int my_team, double max_d) {
		std::vector<float> lb((size_t)squad_count);
		for (int s = 0; s < squad_count; s++) {
			if (sq_team[s] == my_team || sq_alive[s] <= 0) {
				lb[s] = INFINITY;
			} else {
				lb[s] = (float)maxd((double)Vector2(sq_center[s].x - p.x, sq_center[s].z - p.z).length() - (double)sq_spread[s], 0.0);
			}
		}
		int best = NO_TARGET;
		double best_d = max_d < INF_D ? max_d * max_d : INF_D;
		int cur = i >= 0 ? target[i] : NO_TARGET;
		while (true) {
			int ns = -1;
			double nd = INF_D;
			for (int s = 0; s < squad_count; s++) {
				if ((double)lb[s] < nd) {
					nd = lb[s];
					ns = s;
				}
			}
			if (ns < 0 || nd * nd > best_d) {
				break;
			}
			lb[ns] = INFINITY;
			int j = sq_head[ns];
			while (j != -1) {
				double d = (double)p.distance_squared_to(pos[j]);
				if (attackers[j] >= b.k_max_attackers && cur != j && d > 4.0) {
					d *= 4.0;
				}
				if (d < best_d) {
					best_d = d;
					best = j;
				}
				j = sq_next[j];
			}
		}
		return best;
	}

	int find_enemy(int i, const Vector3 &p, int my_team, double radius) {
		int best = NO_TARGET;
		double best_d = radius * radius;
		if (radius > 8.0) {
			return nearest_by_squads(i, p, my_team, radius);
		}
		int r_cells = (int)std::ceil(radius / cell_size);
		int c0x = cell_x(p.x);
		int c0z = cell_x(p.z);
		for (int ring = 0; ring < r_cells + 1; ring++) {
			if (best != NO_TARGET && (double)(ring - 1) * cell_size > std::sqrt(best_d)) {
				break;
			}
			for (int cz = c0z - ring; cz < c0z + ring + 1; cz++) {
				if (cz < 0 || cz >= grid_w) {
					continue;
				}
				for (int cx = c0x - ring; cx < c0x + ring + 1; cx++) {
					if (cx < 0 || cx >= grid_w) {
						continue;
					}
					if (std::max(std::abs(cx - c0x), std::abs(cz - c0z)) != ring) {
						continue;
					}
					int j = cell_head[cz * grid_w + cx];
					while (j != -1) {
						if (team[j] != my_team) {
							double d = (double)p.distance_squared_to(pos[j]);
							if (attackers[j] >= b.k_max_attackers && target[i] != j && d > 4.0) {
								d *= 4.0;
							}
							if (d < best_d) {
								best_d = d;
								best = j;
							}
						}
						j = cell_next[j];
					}
				}
			}
		}
		return best;
	}

	int find_enemy_global(const Vector3 &p, int my_team) const {
		int best_s = -1;
		double best_sd = INF_D;
		for (int s = 0; s < squad_count; s++) {
			if (sq_team[s] == my_team || sq_alive[s] <= 0) {
				continue;
			}
			double d = (double)Vector2(sq_center[s].x - p.x, sq_center[s].z - p.z).length() - (double)sq_spread[s];
			if (d < best_sd) {
				best_sd = d;
				best_s = s;
			}
		}
		if (best_s < 0) {
			return NO_TARGET;
		}
		return nearest_in_squad(p, best_s);
	}

	void think(int i) {
		think_calls += 1;
		int my_team = team[i];
		int sq = squad[i];
		int order = sq_order[sq];
		Vector3 p = pos[i];
		int tg = target[i];
		if (tg >= 0 && (state[tg] == b.st_dead_dc || (double)p.distance_squared_to(pos[tg]) > 900.0)) {
			tg = NO_TARGET;
		}
		if (tg == TARGET_PLAYER && !pl_targetable) {
			tg = NO_TARGET;
		}
		double radius = (order == b.or_charge || order == b.or_attack) ? b.k_search_radius : b.k_engage_radius;
		bool leash = sq_keep[sq] == 1 && order != b.or_charge && order != b.or_attack;
		if (leash) {
			radius = (double)b.l_reach[lo[i]] + b.k_leash + 1.0;
		}
		if (utype[i] == b.ut_arc) {
			radius = maxd(radius, b.k_archer_range + b.k_hg_range_max);
		}
		int best = NO_TARGET;
		if (order == b.or_attack && sq_tsq[sq] >= 0 && sq_alive[sq_tsq[sq]] > 0) {
			best = find_enemy(i, p, my_team, 3.0);
			if (best == NO_TARGET) {
				best = nearest_in_squad(p, sq_tsq[sq]);
			}
		} else {
			best = find_enemy(i, p, my_team, radius);
		}
		if (best != NO_TARGET) {
			tg = best;
		} else if (tg == NO_TARGET && order == b.or_charge) {
			tg = find_enemy_global(p, my_team);
		}
		if (leash && tg >= 0 && utype[i] != b.ut_arc &&
				(double)pos[tg].distance_to(slot_position(sq, slot[i])) > (double)b.l_reach[lo[i]] + b.k_leash + 1.5) {
			tg = NO_TARGET;
		}
		if (my_team != pl_team_for_target && pl_targetable) {
			double pd = (double)p.distance_to(pl_pos);
			double cur_d = 1e9;
			if (tg >= 0) {
				cur_d = (double)p.distance_to(pos[tg]);
			}
			if (pd < radius && pd < cur_d && player_att_n < b.k_max_attackers_player) {
				tg = TARGET_PLAYER;
			}
		}
		if (tg != target[i]) {
			if (target[i] >= 0) {
				attackers[target[i]] -= 1;
			}
			if (tg >= 0) {
				attackers[tg] += 1;
			}
		}
		target[i] = tg;
		bool near_player = pl_exists && (double)p.distance_squared_to(pl_pos) < 400.0;
		bool engaged = tg != NO_TARGET && (double)target_pos(tg).distance_squared_to(p) < 64.0;
		think_timer[i] = (float)(((engaged || near_player) ? b.k_think_near : b.k_think_far) * (double)b._g_range(0.8, 1.2));
	}

	void kill(int i, int src) {
		state[i] = (uint8_t)b.st_dead_dc;
		hp[i] = 0.0f;
		dead_time[i] = (float)battle_time;
		target[i] = NO_TARGET;
		atk_anim[i] = 0.0f;
		sq_alive[squad[i]] -= 1;
		ev(6, i, src, Vector3());
	}

	bool apply_damage(int i, double dmg, const Vector3 &knock, int src) {
		if (state[i] == b.st_dead_dc) {
			return false;
		}
		hit_flash[i] = 0.15f;
		stun[i] = (float)(0.25 + (double)knock.length() * 0.15);
		atk_hit_at[i] = 0.0f;
		vel[i] = vel[i] + Vector3(knock.x, 0, knock.z) * (real_t)8.0;
		if (immortal) {
			return false;
		}
		hp[i] = (float)((double)hp[i] - dmg);
		if (hp[i] <= 0.0f) {
			kill(i, src);
			return true;
		}
		return false;
	}

	struct Cand {
		float x;
		float y;
		bool operator<(const Cand &o) const {
			if (x == o.x) {
				return y < o.y;
			}
			return x < o.x;
		}
	};

	void resolve_strike(int i, const Vector3 &p, const Vector3 &face, int tg) {
		int l = lo[i];
		Vector3 fx_point = p + face * (real_t)0.6 + Vector3(0, 1.2, 0);
		double acc = b.l_acc[l];
		if (tg == TARGET_PLAYER) {
			Vector3 tp = target_pos(tg);
			double reach_p = (double)b.l_reach[l] + 0.4 + (pl_mounted ? 0.9 : 0.0);
			if ((double)Vector2(tp.x - p.x, tp.z - p.z).length() <= reach_p && (double)b._g_randf() < acc) {
				double pd = b._g_range(b.l_dmg_min[l], b.l_dmg_max[l]);
				ev(3, pd, 0, p);
				ev(0, 1, 0, fx_point);
			} else {
				ev(0, 0, 0, fx_point);
			}
			return;
		}
		double reach2 = (double)b.l_reach[l] + 0.4;
		double cos_half = b.l_cos_half[l];
		int my_team = team[i];
		std::vector<Cand> cand;
		int rc = (int)std::ceil(reach2 / cell_size);
		int cx = cell_x(p.x);
		int cz = cell_x(p.z);
		for (int gz = std::max(cz - rc, 0); gz < std::min(cz + rc + 1, grid_w); gz++) {
			for (int gx = std::max(cx - rc, 0); gx < std::min(cx + rc + 1, grid_w); gx++) {
				int j = cell_head[gz * grid_w + gx];
				while (j != -1) {
					if (team[j] != my_team && state[j] != b.st_dead_dc) {
						double dx = (double)pos[j].x - (double)p.x;
						double dz = (double)pos[j].z - (double)p.z;
						double d = std::sqrt(dx * dx + dz * dz);
						if (d <= reach2 && (j == tg || d < 0.3 || (dx * face.x + dz * face.z) / d >= cos_half)) {
							cand.push_back(Cand{ (float)(j == tg ? -1.0 : d), (float)j });
						}
					}
					j = cell_next[j];
				}
			}
		}
		if (cand.empty()) {
			ev(0, 0, 0, fx_point);
			return;
		}
		std::sort(cand.begin(), cand.end());
		bool landed = false;
		int n = std::min((int)cand.size(), b.l_max_t[l]);
		for (int k = 0; k < n; k++) {
			int j = (int)cand[k].y;
			if ((double)b._g_randf() >= acc) {
				continue;
			}
			Vector3 to = pos[j] - p;
			to.y = 0.0;
			double d = (double)to.length();
			Vector3 dir = d > 0.001 ? to / (real_t)d : face;
			if (b.l_block[lo[j]] > 0.0f && stun[j] <= 0.0f && (double)facing[j].dot(-dir) > 0.3 &&
					(double)b._g_randf() < (double)b.l_block[lo[j]]) {
				continue;
			}
			double dmg = b._g_range(b.l_dmg_min[l], b.l_dmg_max[l]);
			if (d < (double)b.l_min_d[l]) {
				dmg *= (double)b.l_close[l];
			}
			if (utype[j] == b.ut_cav) {
				dmg *= (double)b.l_vs_cav[l];
			}
			if (apply_damage(j, dmg, dir * (real_t)0.15 * (real_t)b.l_knock[l], b.src_melee)) {
				counters[0 + my_team] += 1;
			}
			landed = true;
		}
		ev(0, landed ? 1 : 0, 0, fx_point);
	}

	double archer_range(double dh) const {
		return b.k_archer_range + clampd(dh * b.k_hg_range_per_m, -6.0, b.k_hg_range_max);
	}

	bool archer_refuge(int i, const Vector3 &p, int tg, Vector3 &r_best) const {
		bool mounted_threat = (tg >= 0 && utype[tg] == b.ut_cav) || (tg == TARGET_PLAYER && pl_mounted);
		if (!mounted_threat) {
			return false;
		}
		Vector3 tp = target_pos(tg);
		Vector2 from_threat = Vector2(p.x - tp.x, p.z - tp.z).normalized();
		bool found = false;
		double best_d = b.k_refuge_range;
		for (int s = 0; s < squad_count; s++) {
			if (sq_team[s] != team[i] || sq_alive[s] == 0) {
				continue;
			}
			if (sq_type[s] != b.ut_inf && sq_type[s] != b.ut_sword) {
				continue;
			}
			Vector3 c = sq_center[s];
			Vector2 to(c.x - p.x, c.z - p.z);
			double dc = (double)to.length();
			if (dc < (double)sq_spread[s] * 0.6 + 2.0) {
				return false;
			}
			if (dc < best_d && (double)to.dot(from_threat) > -0.3 * dc) {
				best_d = dc;
				r_best = c;
				found = true;
			}
		}
		return found;
	}

	void fire_arrow(int i, const Vector3 &p, int tg, double d, bool close) {
		Vector3 start = p + Vector3(0, 1.5, 0);
		Vector3 tp = target_pos(tg);
		Vector3 tvel = tg >= 0 ? vel[tg] : pl_vel;
		double flight = clampd(d / b.k_arrow_speed, 0.45, 2.0);
		double aim_h = 1.0;
		if (tg == TARGET_PLAYER && pl_mounted) {
			aim_h = 1.8;
		}
		double spread = d * 0.035 + (close ? b.k_close_spread : 0.0);
		// GDScript 由左到右算參數：先 x 再 z
		float rx = b._g_randfn(0.0, spread);
		float rz = b._g_randfn(0.0, spread);
		Vector3 aim = tp + tvel * (real_t)flight + Vector3(rx, (real_t)aim_h, rz);
		Vector3 v0 = (aim - start) / (real_t)flight + Vector3(0, (real_t)(0.5 * b.k_arrow_gravity * flight), 0);
		int k = arrow_next;
		arrow_next = (k + 1) % b.k_max_arrows;
		a_pos[k] = start;
		a_vel[k] = v0;
		a_team[k] = team[i];
		a_src[k] = i;
		a_state[k] = 1;
		a_life[k] = 4.0f;
		a_mult[k] = (float)(1.0 + clampd(((double)p.y - (double)tp.y) * b.k_hg_dmg_per_m, -0.15, 0.35));
		if (close) {
			a_mult[k] = (float)((double)a_mult[k] * b.k_close_dmg);
		}
		a_dmg[k] = 0.0f;
		counters[2 + team[i]] += 1;
		ev(1, 0, 0, start);
	}

	// GDScript _move_and_fight 的決策段（野戰），結果放進 desired / face
	void decide_one(int i, double delta, Vector3 *desired_out, Vector3 *face_out) {
		prev_pos[i] = pos[i];
		if (state[i] == b.st_dead_dc) {
			if (hit_flash[i] > 0.0f) {
				hit_flash[i] = (float)((double)hit_flash[i] - delta);
			}
			Vector3 dv = vel[i];
			if ((double)dv.length_squared() > 0.01) {
				Vector3 dp = pos[i] + dv * (real_t)delta;
				double lim = b.half - 4.0;
				dp = Vector3((real_t)clampd(dp.x, -lim, lim), dp.y, (real_t)clampd(dp.z, -lim, lim));
				dp.y = (real_t)b._height(dp.x, dp.z);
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
		double walk = b.u_walk_d[ut];
		double run = b.u_run_d[ut];
		trample_cd[i] = (float)maxd((double)trample_cd[i] - delta, 0.0);
		bool use_slot = tg == NO_TARGET;
		if (stun[i] > 0.0f) {
			stun[i] = (float)((double)stun[i] - delta);
			use_slot = false;
		} else if (ut == b.ut_cav && disengage_t[i] > 0.0f) {
			disengage_t[i] = (float)((double)disengage_t[i] - delta);
			desired = face * (real_t)run;
			use_slot = false;
		} else if (tg != NO_TARGET) {
			Vector3 tp = target_pos(tg);
			Vector3 to = tp - p;
			to.y = 0.0;
			double d = (double)to.length();
			double reach = (double)b.l_reach[lo[i]] + ((tg == TARGET_PLAYER && pl_mounted) ? 0.9 : 0.0);
			if (d > 0.001) {
				face = to / (real_t)d;
			}
			int sq_i = squad[i];
			if (ut == b.ut_arc && d > b.k_archer_min_range) {
				if (sq_order[sq_i] == b.or_move && (double)p.distance_squared_to(slot_position(sq_i, slot[i])) > 9.0) {
					use_slot = true;
				} else if (d > archer_range((double)p.y - (double)tp.y)) {
					if (sq_keep[sq_i] == 1 && sq_order[sq_i] != b.or_charge) {
						use_slot = true;
					} else {
						desired = face * (real_t)run;
					}
				} else if (atk_cooldown[i] <= 0.0f) {
					atk_anim[i] = 0.6f;
					atk_cooldown[i] = b._g_range(2.4, 3.2);
					fire_arrow(i, p, tg, d, false);
				}
			} else if (ut == b.ut_arc && d > b.k_point_blank) {
				Vector3 refuge;
				if (archer_refuge(i, p, tg, refuge)) {
					Vector3 away = refuge - p;
					away.y = 0.0;
					desired = away.normalized() * (real_t)run;
					face = desired / (real_t)run;
				} else if (atk_cooldown[i] <= 0.0f) {
					atk_anim[i] = 0.6f;
					atk_cooldown[i] = b._g_range(b.k_close_cd_min, b.k_close_cd_max);
					fire_arrow(i, p, tg, d, true);
				}
			} else if (d > reach * 0.85) {
				desired = face * (real_t)((d > 6.0 || ut == b.ut_cav) ? run : walk);
			} else {
				if (b.l_backoff[lo[i]] && d < (double)b.l_min_d[lo[i]]) {
					desired = -face * (real_t)walk * (real_t)0.6;
				}
				if (ut == b.ut_cav) {
					engage_t[i] = (float)((double)engage_t[i] + delta);
					if ((double)engage_t[i] > b.k_cav_melee_time) {
						engage_t[i] = 0.0f;
						disengage_t[i] = (float)b.k_cav_disengage;
						face = (-face).rotated(Vector3(0, 1, 0), b._g_range(-0.7, 0.7));
					}
				}
				if (atk_cooldown[i] <= 0.0f && atk_hit_at[i] <= 0.0f) {
					atk_anim[i] = 0.45f;
					atk_hit_at[i] = 0.25f;
					atk_cooldown[i] = b._g_range(b.l_cd_min[lo[i]], b.l_cd_max[lo[i]]);
				}
			}
		}
		if (use_slot) {
			int sq_i = squad[i];
			int order = sq_order[sq_i];
			bool has_goal = false;
			Vector3 goal;
			if (order != b.or_charge) {
				goal = slot_position(sq_i, slot[i]);
				has_goal = true;
			}
			if (order == b.or_attack && sq_tsq[sq_i] >= 0 && sq_alive[sq_tsq[sq_i]] > 0) {
				goal = sq_center[sq_tsq[sq_i]];
				has_goal = true;
			}
			if (has_goal) {
				Vector3 to = goal - p;
				to.y = 0.0;
				double d = (double)to.length();
				if (d > 0.4) {
					desired = to / (real_t)maxd(d, 0.001) * (real_t)(d > 8.0 ? b.k_run_speed : b.k_walk_speed) *
							(real_t)mind(1.0, d / 1.5);
					face = to / (real_t)maxd(d, 0.001);
				} else {
					face = sq_facing[squad[i]];
				}
			}
		}
		if (atk_hit_at[i] > 0.0f) {
			atk_hit_at[i] = (float)((double)atk_hit_at[i] - delta);
			if (atk_hit_at[i] <= 0.0f && tg != NO_TARGET) {
				resolve_strike(i, p, face, tg);
			}
		}
		desired_out[i] = desired;
		face_out[i] = face;
	}

	void step_arrow(int k, double delta, const Vector3 &g, bool pl_ok, const Vector3 &pl_center, double pl_r, int pl_team) {
		Vector3 v = a_vel[k] + g * (real_t)delta;
		Vector3 p = a_pos[k] + v * (real_t)delta;
		a_vel[k] = v;
		a_pos[k] = p;
		a_life[k] = (float)((double)a_life[k] - delta);
		double ground = b._height(p.x, p.z);
		if ((double)p.y <= ground + 0.05 || a_life[k] <= 0.0f) {
			a_state[k] = 2;
			a_life[k] = (float)b.k_arrow_stuck;
			a_pos[k] = Vector3(p.x, (real_t)(ground + 0.2), p.z);
			ev(2, 0, 0, a_pos[k]);
			return;
		}
		if ((double)p.y - ground > 3.0) {
			return;
		}
		int tm = a_team[k];
		int hit = -1;
		int cx = cell_x(p.x);
		int cz = cell_x(p.z);
		for (int gz = std::max(cz - 1, 0); gz < std::min(cz + 2, grid_w); gz++) {
			if (hit != -1) {
				break;
			}
			for (int gx = std::max(cx - 1, 0); gx < std::min(cx + 2, grid_w); gx++) {
				int j = cell_head[gz * grid_w + gx];
				while (j != -1) {
					if (team[j] != tm && state[j] != b.st_dead_dc) {
						double dx = (double)p.x - (double)pos[j].x;
						double dz = (double)p.z - (double)pos[j].z;
						double r = (double)rad[j] + 0.15;
						if (dx * dx + dz * dz < r * r && p.y >= pos[j].y && (double)p.y <= (double)pos[j].y + b.u_height[utype[j]]) {
							hit = j;
							break;
						}
					}
					j = cell_next[j];
				}
				if (hit != -1) {
					break;
				}
			}
		}
		if (hit != -1) {
			Vector3 flat = Vector3(v.x, 0, v.z).normalized();
			if (a_dmg[k] > 0.0f) {
				bool killed = apply_damage(hit, a_dmg[k], flat * (real_t)0.35, b.src_player);
				if (pl_exists) {
					ev(5, a_dmg[k], killed ? 1 : 0, p);
				}
			} else {
				counters[4 + tm] += 1;
				if (a_src[k] >= 0 && a_src[k] < cnt) {
					arc_blocked[a_src[k]] = 0;
				}
				double cover = 1.0;
				if (b.l_arrow[lo[hit]] < 1.0f && (double)facing[hit].dot(-flat) > 0.3) {
					cover *= (double)b.l_arrow[lo[hit]];
				}
				if (apply_damage(hit, (double)b._g_range(b.k_arrow_dmg_min, b.k_arrow_dmg_max) * (double)a_mult[k] * cover,
							flat * (real_t)0.25, b.src_arrow)) {
					counters[6 + tm] += 1;
				}
			}
			a_state[k] = 0;
			ev(2, 1, 0, p);
			return;
		}
		if (pl_ok && tm != pl_team && (double)p.distance_to(pl_center) < pl_r) {
			ev(4, b.k_arrow_dmg_player * (double)a_mult[k], 0, p - v.normalized());
			a_state[k] = 0;
			ev(2, 1, 0, p);
		}
	}
};

} // namespace godot

// ---------------------------------------------------------------------------
// 陣列的接法：soa / sqa / arr 的順序見 battle_sim.h
// ---------------------------------------------------------------------------
namespace {

struct SoaCopies {
	PackedVector3Array pos, prev_pos, vel, facing;
	PackedByteArray team;
	PackedInt32Array squad, slot;
	PackedFloat32Array hp;
	PackedByteArray state;
	PackedInt32Array target;
	PackedFloat32Array think_timer, atk_cooldown, atk_anim, atk_hit_at, stun, hit_flash, dead_time;
	PackedInt32Array attackers;
	PackedFloat32Array trample_cd;
	PackedByteArray utype;
	PackedFloat32Array engage_t, disengage_t;
	PackedByteArray lo;
	PackedInt32Array cell_head, cell_next, sq_head, sq_next;
	PackedFloat32Array rad;
	PackedByteArray arc_blocked;

	explicit SoaCopies(const Array &s) {
		pos = s[0];
		prev_pos = s[1];
		vel = s[2];
		facing = s[3];
		team = s[4];
		squad = s[5];
		slot = s[6];
		hp = s[7];
		state = s[8];
		target = s[9];
		think_timer = s[10];
		atk_cooldown = s[11];
		atk_anim = s[12];
		atk_hit_at = s[13];
		stun = s[14];
		hit_flash = s[15];
		dead_time = s[16];
		attackers = s[17];
		trample_cd = s[18];
		utype = s[19];
		engage_t = s[20];
		disengage_t = s[21];
		lo = s[22];
		cell_head = s[23];
		cell_next = s[24];
		sq_head = s[25];
		sq_next = s[26];
		rad = s[27];
		arc_blocked = s[28];
	}

	void bind(DecideRun &r) {
		r.cnt = (int)pos.size();
		r.pos = pos.ptrw();
		r.prev_pos = prev_pos.ptrw();
		r.vel = vel.ptrw();
		r.facing = facing.ptr();
		r.team = team.ptr();
		r.squad = squad.ptr();
		r.slot = slot.ptr();
		r.hp = hp.ptrw();
		r.state = state.ptrw();
		r.target = target.ptrw();
		r.think_timer = think_timer.ptrw();
		r.atk_cooldown = atk_cooldown.ptrw();
		r.atk_anim = atk_anim.ptrw();
		r.atk_hit_at = atk_hit_at.ptrw();
		r.stun = stun.ptrw();
		r.hit_flash = hit_flash.ptrw();
		r.dead_time = dead_time.ptrw();
		r.attackers = attackers.ptrw();
		r.trample_cd = trample_cd.ptrw();
		r.utype = utype.ptr();
		r.engage_t = engage_t.ptrw();
		r.disengage_t = disengage_t.ptrw();
		r.lo = lo.ptr();
		r.cell_head = cell_head.ptr();
		r.cell_next = cell_next.ptr();
		r.sq_head = sq_head.ptr();
		r.sq_next = sq_next.ptr();
		r.rad = rad.ptr();
		r.arc_blocked = arc_blocked.ptrw();
	}

	// 只傳回會改的陣列（順序見 battle_sim.h）
	Array changed() const {
		Array o;
		o.push_back(pos);
		o.push_back(prev_pos);
		o.push_back(vel);
		o.push_back(hp);
		o.push_back(state);
		o.push_back(target);
		o.push_back(think_timer);
		o.push_back(atk_cooldown);
		o.push_back(atk_anim);
		o.push_back(atk_hit_at);
		o.push_back(stun);
		o.push_back(hit_flash);
		o.push_back(dead_time);
		o.push_back(attackers);
		o.push_back(trample_cd);
		o.push_back(engage_t);
		o.push_back(disengage_t);
		o.push_back(arc_blocked);
		return o;
	}
};

struct ArrowCopies {
	PackedVector3Array pos, vel;
	PackedByteArray team;
	PackedInt32Array src;
	PackedByteArray state;
	PackedFloat32Array life, mult, dmg;

	explicit ArrowCopies(const Array &a) {
		pos = a[0];
		vel = a[1];
		team = a[2];
		src = a[3];
		state = a[4];
		life = a[5];
		mult = a[6];
		dmg = a[7];
	}
	void bind(DecideRun &r) {
		r.a_pos = pos.ptrw();
		r.a_vel = vel.ptrw();
		r.a_team = team.ptrw();
		r.a_src = src.ptrw();
		r.a_state = state.ptrw();
		r.a_life = life.ptrw();
		r.a_mult = mult.ptrw();
		r.a_dmg = dmg.ptrw();
	}
	Array all() const {
		Array o;
		o.push_back(pos);
		o.push_back(vel);
		o.push_back(team);
		o.push_back(src);
		o.push_back(state);
		o.push_back(life);
		o.push_back(mult);
		o.push_back(dmg);
		return o;
	}
};

} // namespace

Array BattleSim::decide_pass(const Array &p_soa, const Array &p_sqa, const Array &p_arrows, const PackedVector3Array &p_desired,
		const PackedVector3Array &p_face, const PackedFloat64Array &p_params, int64_t p_rng_state) {
	Array out;
	if (!dc_ready || p_soa.size() < 29 || p_sqa.size() < 11 || p_arrows.size() < 8 || p_params.size() < 20) {
		ERR_PRINT("BattleSim.decide_pass: 尚未 decide_setup 或參數不足");
		return out;
	}
	SoaCopies s(p_soa);
	ArrowCopies a(p_arrows);
	PackedInt32Array alive = p_sqa[4];
	PackedVector3Array desired = p_desired;
	PackedVector3Array face = p_face;
	PackedByteArray sq_team = p_sqa[0], sq_order = p_sqa[1], sq_type = p_sqa[5], sq_form = p_sqa[6], sq_keep = p_sqa[7];
	PackedVector3Array sq_anchor = p_sqa[2], sq_facing = p_sqa[3], sq_center = p_sqa[9];
	PackedInt32Array sq_tsq = p_sqa[8];
	PackedFloat32Array sq_spread = p_sqa[10];

	DecideRun r(*this);
	s.bind(r);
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

	const double *pr = p_params.ptr();
	int phase = (int)pr[0];
	int div = std::max(1, (int)pr[1]);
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
	g_state = (uint64_t)p_rng_state;

	if (desired.size() != r.cnt) {
		desired.resize(r.cnt);
		face.resize(r.cnt);
	}
	Vector3 *dw = desired.ptrw();
	Vector3 *fw = face.ptrw();
	std::fill(dw, dw + r.cnt, Vector3());

	r.recount();
	for (int i = phase; i < r.cnt; i += div) {
		if (r.state[i] == st_dead_dc) {
			continue;
		}
		r.think_timer[i] = (float)((double)r.think_timer[i] - sd);
		if (r.think_timer[i] <= 0.0f) {
			r.think(i);
		}
	}
	for (int i = phase; i < r.cnt; i += div) {
		r.decide_one(i, sd, dw, fw);
	}

	PackedInt32Array counters;
	counters.resize(10);
	for (int k = 0; k < 8; k++) {
		counters[k] = r.counters[k];
	}
	counters[8] = r.think_calls;
	counters[9] = r.player_att_n;
	out.push_back(s.changed());
	out.push_back(alive);
	out.push_back(a.all());
	out.push_back(desired);
	out.push_back(face);
	out.push_back(r.events);
	out.push_back(counters);
	out.push_back((int64_t)g_state);
	out.push_back(r.arrow_next);
	return out;
}

Array BattleSim::arrow_pass(const Array &p_soa, const PackedInt32Array &p_squad_alive, const Array &p_arrows,
		const PackedFloat64Array &p_params, int64_t p_rng_state) {
	Array out;
	if (!dc_ready || p_soa.size() < 29 || p_arrows.size() < 8 || p_params.size() < 13) {
		ERR_PRINT("BattleSim.arrow_pass: 尚未 decide_setup 或參數不足");
		return out;
	}
	SoaCopies s(p_soa);
	ArrowCopies a(p_arrows);
	PackedInt32Array alive = p_squad_alive;
	DecideRun r(*this);
	s.bind(r);
	a.bind(r);
	r.sq_alive = alive.ptrw();
	const double *pr = p_params.ptr();
	double delta = pr[0];
	bool pl_ok = pr[1] != 0.0;
	Vector3 pl_center((real_t)pr[2], (real_t)pr[3], (real_t)pr[4]);
	double pl_r = pr[5];
	int pl_team = (int)pr[6];
	r.battle_time = pr[7];
	r.immortal = pr[8] != 0.0;
	r.origin = pr[9];
	r.cell_size = pr[10];
	r.grid_w = std::max(1, (int)pr[11]);
	r.pl_exists = pr[12] != 0.0;
	g_state = (uint64_t)p_rng_state;

	Vector3 g(0, (real_t)(-k_arrow_gravity), 0);
	int in_flight = 0;
	int n_arrows = (int)a.state.size();
	for (int k = 0; k < n_arrows; k++) {
		int st = r.a_state[k];
		if (st == 0) {
			continue;
		}
		if (st == 2) {
			r.a_life[k] = (float)((double)r.a_life[k] - delta);
			if (r.a_life[k] <= 0.0f) {
				r.a_state[k] = 0;
			}
			continue;
		}
		in_flight += 1;
		int steps = r.a_dmg[k] <= 0.0f ? 1 : clampi_((int)std::ceil((double)r.a_vel[k].length() * delta / 0.35), 1, 6);
		for (int sub = 0; sub < steps; sub++) {
			if (r.a_state[k] != 1) {
				break;
			}
			r.step_arrow(k, delta / steps, g, pl_ok, pl_center, pl_r, pl_team);
		}
	}
	PackedInt32Array counters;
	counters.resize(10);
	for (int k = 0; k < 8; k++) {
		counters[k] = r.counters[k];
	}
	counters[8] = in_flight;
	counters[9] = 0;
	out.push_back(s.changed());
	out.push_back(alive);
	out.push_back(a.all());
	out.push_back(r.events);
	out.push_back(counters);
	out.push_back((int64_t)g_state);
	return out;
}

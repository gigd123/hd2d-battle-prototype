// 戰場運算引擎內部用：一次批次呼叫（決策、攻城、箭矢）期間的陣列指標與共用運算。
// 只給 battle_sim_decide.cpp、battle_sim_siege.cpp 引用，不是對外接口。
#pragma once

#include "battle_sim.h"

#include <godot_cpp/core/math.hpp>
#include <godot_cpp/variant/vector2.hpp>

#include <algorithm>
#include <cmath>
#include <vector>

namespace bsrun {

using namespace godot;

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
inline double signd(double x) {
	return x > 0.0 ? 1.0 : (x < 0.0 ? -1.0 : 0.0);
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

} // namespace bsrun

using namespace bsrun;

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
	const int32_t *lo = nullptr;
	const int32_t *cell_head = nullptr, *cell_next = nullptr, *sq_head = nullptr, *sq_next = nullptr;
	const float *rad = nullptr;
	uint8_t *arc_blocked = nullptr;
	uint8_t *side_out = nullptr;           // 弓兵拿著副武器（1）；沒傳就是 nullptr（不換副武器）
	float *horse_hp = nullptr;             // 馬的血量（> 0 = 騎在活馬上）；沒傳就是 nullptr（一律打騎士）
	float *shield_hp = nullptr;            // 盾牌耐久（> 0 還在、0 沒有或已破、-1 不算耐久）；沒傳就是 nullptr（= 全部 -1，舊行為）
	const Vector3 *guard = nullptr;        // 舉盾：x、z = 方向，y = 種類（0 沒舉、1 擋箭、2 不減速、3 盾牆）；沒傳就是 nullptr（都沒舉）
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
	// 追蹤的士兵（電腦主將，人物成長用）：它們打中、射中別人時多記事件 13（GDScript 同一套）
	int track0 = -1, track1 = -1;
	// 夥伴（watch_setup 傳進來）也記，但沒有主將的能力倍率（tslot 照舊只看兩位主將）
	bool tracked(int i) const { return i >= 0 && (i == track0 || i == track1 || (i < (int)b.watch.size() && b.watch[i])); }
	// 主將的人物能力（2026-12-17，GDScript BattleLordGrowth 算好傳進來）：近戰出手間隔、放箭間隔、近戰傷害、箭傷倍率
	double tr_cd[2] = { 1.0, 1.0 }, tr_scd[2] = { 1.0, 1.0 }, tr_dmg[2] = { 1.0, 1.0 }, tr_adm[2] = { 1.0, 1.0 };
	int tslot(int i) const { return i < 0 ? -1 : (i == track0 ? 0 : (i == track1 ? 1 : -1)); }
	Vector3 pl_pos, pl_vel;
	int pl_team_for_target = 0;
	bool immortal = false;
	double battle_time = 0.0;
	int player_att_n = 0;
	int think_calls = 0;
	// 攻城戰（第 4 步，battle_sim_siege.cpp）：siege = false 時下面都不用
	bool siege = false;
	uint8_t *lvl = nullptr;                // 所在層：0 地面、1 牆頂／坡道、2 雲梯上
	Vector3 *facing_w = nullptr, *push_s = nullptr;  // 攻城戰在同一段裡移動，會改朝向與推擠
	const uint8_t *sq_role = nullptr, *sq_zone = nullptr;
	const int32_t *sq_ladder = nullptr;
	int sg_attacker = 1;
	bool sg_sortie = false, sg_gate_broken = false;
	bool sg_stall = false;                 // 僵持（GDScript siege_stall、STALL_REACH、STALL_LADDER_DY）
	double sg_stall_reach = 0.0, sg_stall_dy = 1.7;
	Vector3 sg_ram_pos;
	double sg_base_y = 0.0;
	// 2026-12-18 雲梯由攻方扛去架設、守方遠程優先射梯（GDScript SiegeMap.ladder_*、_siege_ladder_target、_ladder_carrier）
	static const int SG_MAX_LADDERS = 8;
	bool sg_lad_up[SG_MAX_LADDERS] = { true, true, true, true, true, true, true, true };
	bool sg_lad_carried[SG_MAX_LADDERS] = {};
	double sg_lad_raise[SG_MAX_LADDERS] = {};
	double sg_lad_x[SG_MAX_LADDERS] = {}, sg_lad_z[SG_MAX_LADDERS] = {};
	bool sg_arc_ladder = false;
	double sg_arc_focus = 0.0, sg_arc_counter = 1.0, sg_mouth = 0.0;             // 雙方弓弩優先目標的距離平方折數（GDScript SIEGE_ARC_FOCUS；0 = 關）
	double sg_arc_pref = 1.0, sg_arc_ram_z = 0.0, sg_carry_r = 2.5, sg_carry_speed = 1.0;
	// 梯腳排隊點：站著等的距離、放慢的範圍（GDScript QUEUE_STOP、QUEUE_SLOW）
	double sg_queue_stop = 1.0, sg_queue_slow = 3.0;
	int last_climb = 0, last_level = 0, obj_zone = 0;
	bool last_queue = false;    // waypoint 回傳的是梯腳排隊點（GDScript SiegeMap.last_queue）
	std::vector<std::vector<int>> lad_ids;
	// 攻城戰移動用的玩家資訊（和 GDScript _player_ctx 相同：玩家活著才算）
	bool mv_has_player = false;
	Vector3 mv_pl_fwd;
	double mv_pl_speed = 0.0, mv_pl_radius = 0.5;
	int mv_pl_team = -1;
	double trample_speed = 0.0, trample_cooldown = 0.0;
	// 輸出
	PackedFloat64Array events;
	int counters[20] = { 0 };   // 近戰擊殺 ×2、放箭 ×2、箭命中 ×2、箭擊殺 ×2、箭插在城牆上 ×2、弓兵拔短刀 ×2、盾擋下 ×2（擋的那一方）、陌刀斬中衝鋒騎兵 ×2、其中斬死 ×2、穿隙爆擊 ×2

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
		if (siege && sq_role[sq] == b.role_ram && !sg_gate_broken) {
			// SiegeMap.ram_slot：攻城槌旁第 k 個推槌兵的位置（兩側各一排）
			int kk = k + std::max((int)sq_ladder[sq], 0);
			double side = kk % 2 == 0 ? -1.0 : 1.0;
			double along = (double)(kk / 2);
			return Vector3((real_t)((double)sg_ram_pos.x + b.sg_ram_len * 0.5 - 0.6 - along * 0.85), 0,
					(real_t)((double)sg_ram_pos.z + side * (b.sg_ram_half_w + 0.8)));
		}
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
			double m = sq_form[sq] == b.fm_tight ? 0.72 : (sq_form[sq] == b.fm_loose ? 1.9 : (sq_form[sq] == b.fm_shieldwall ? b.k_sw_spacing : 1.0));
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

	// GDScript _crowd_spread：近戰分散只管野戰的近戰兵
	bool crowd_spread(int i) const {
		return b.cr_on && !siege && i >= 0 && utype[i] != b.ut_arc && !b.is_ha(lo[i]);
	}

	// GDScript _crowd_mult：越多人盯著 j，他看起來越遠（距離平方倍率）
	double crowd_mult(int i, int j) const {
		const bool mine = target[i] == j;
		const double cap = (utype[i] == b.ut_cav ? b.cr_cap_cav : b.cr_cap) + (utype[j] == b.ut_cav ? 1.0 : 0.0);
		const double over = (double)attackers[j] - (mine ? 1.0 : 0.0) - cap + 1.0;
		const double m = over > 0.0 ? 1.0 + b.cr_step * over : 1.0;
		return m * m * (mine ? b.cr_keep : 1.0);
	}

	// GDScript _player_closer：玩家是不是比目前選中的士兵更該打（人數不算自己）
	bool player_closer(int i, double pd, int tg, double cur_d) const {
		const bool mine = target[i] == TARGET_PLAYER;
		const double over = (double)player_att_n - (mine ? 1.0 : 0.0) - (double)b.k_max_attackers_player + 1.0;
		if (!crowd_spread(i)) {
			return pd < cur_d && over <= 0.0;
		}
		const double m = over > 0.0 ? 1.0 + b.cr_step * over : 1.0;
		const double a = pd * pd * m * m * (mine ? b.cr_keep : 1.0);
		return a < cur_d * cur_d * (tg >= 0 ? crowd_mult(i, tg) : 1.0);
	}

	// GDScript _crowd_steer：往目標走時繞開擋路的友軍；五個方向都擠時步兵原地等
	Vector3 crowd_steer(int i, const Vector3 &p, const Vector3 &dir, double spd) const {
		const bool cav = utype[i] == b.ut_cav;
		const double look = cav ? b.st_look_cav : b.st_look;
		const double sgn = (i & 1) == 1 ? 1.0 : -1.0;
		Vector3 cd[5];
		double cost[5];
		for (int k = 0; k < 5; k++) {
			const double c = b.st_dirs[k][0];
			const double n = b.st_dirs[k][1] * sgn;
			cd[k] = Vector3((real_t)((double)dir.x * c + (double)dir.z * n), 0, (real_t)((double)dir.z * c - (double)dir.x * n));
			cost[k] = b.st_dirs[k][2];
		}
		const int cx = cell_x(p.x);
		const int cz = cell_x(p.z);
		const int rc = (int)std::ceil((look + (double)rad[i] + 0.9) / cell_size);
		for (int gz = std::max(cz - rc, 0); gz < std::min(cz + rc + 1, grid_w); gz++) {
			for (int gx = std::max(cx - rc, 0); gx < std::min(cx + rc + 1, grid_w); gx++) {
				int j = cell_head[gz * grid_w + gx];
				while (j != -1) {
					if (j != i && team[j] == team[i] && state[j] != b.st_dead_dc) {
						const double r = (double)rad[i] + (double)rad[j] + 0.15;
						for (int k = 0; k < 5; k++) {
							const double dx = (double)p.x + (double)cd[k].x * look - (double)pos[j].x;
							const double dz = (double)p.z + (double)cd[k].z * look - (double)pos[j].z;
							const double d2 = dx * dx + dz * dz;
							if (d2 < r * r) {
								cost[k] += 1.0 - std::sqrt(d2) / r;
							}
						}
					}
					j = cell_next[j];
				}
			}
		}
		int bk = 0;
		for (int k = 1; k < 5; k++) {
			if (cost[k] < cost[bk] - 0.05) {
				bk = k;
			}
		}
		if (!cav && cost[bk] > b.st_wait) {
			return Vector3();
		}
		return cd[bk] * (real_t)spd;
	}

	int nearest_in_squad(const Vector3 &p, int s, int i = -1) const {
		int best = NO_TARGET;
		double best_d = INF_D;
		const bool spread = crowd_spread(i);
		int j = sq_head[s];
		while (j != -1) {
			double d = (double)p.distance_squared_to(pos[j]);
			if (spread) {
				d *= crowd_mult(i, j);
			}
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
		// 偏好重甲（弩兵，AI 標籤 anti_armor）：GDScript _nearest_by_squads 同一套
		const bool pref = i >= 0 && !siege && (b.lr_tags(lo[i]) & b.tag_anti_armor) != 0 && !b.l_armor.empty();
		double prune = pref ? b.k_armor_pref_base : 1.0;
		const bool spread = crowd_spread(i);
		if (spread) {
			prune *= b.cr_keep;
		}
		// 攻城守方遠程（離攻城槌遠的）優先射梯上、梯腳、扛梯的人（GDScript 同一套）
		const bool lpref = i >= 0 && siege && sg_arc_ladder && utype[i] == b.ut_arc && team[i] != sg_attacker &&
				std::fabs((double)pos[i].z - (double)sg_ram_pos.z) > sg_arc_ram_z;
		if (lpref) {
			prune = sg_arc_pref;
		}
		// 雙方弓弩的任務：守方射推槌兵、攻方壓制牆頂弓弩手（GDScript _siege_focus_mult）
		const bool focus = i >= 0 && siege && sg_arc_focus > 0.0 && !lpref && utype[i] == b.ut_arc;
		if (focus) {
			prune = sg_arc_focus;
		}
		while (true) {
			int ns = -1;
			double nd = INF_D;
			for (int s = 0; s < squad_count; s++) {
				if ((double)lb[s] < nd) {
					nd = lb[s];
					ns = s;
				}
			}
			if (ns < 0 || nd * nd * prune > best_d) {
				break;
			}
			lb[ns] = INFINITY;
			int j = sq_head[ns];
			while (j != -1) {
				double d = (double)p.distance_squared_to(pos[j]);
				if (spread) {
					d *= crowd_mult(i, j);
				} else if (attackers[j] >= b.k_max_attackers && cur != j && d > 4.0) {
					d *= 4.0;
				}
				if (pref) {
					d *= b.k_armor_pref_base + (1.0 - b.k_armor_pref_base) * (double)b.l_armor[lo[j]];
				}
				if (lpref && siege_ladder_target(j)) {
					d *= sg_arc_pref;
				}
				if (focus) {
					d *= siege_focus_mult(j, my_team);
				}
				if (d < best_d && (!siege || i < 0 || siege_can_target(i, j))) {
					best_d = d;
					best = j;
				}
				j = sq_next[j];
			}
		}
		return best;
	}

	// GDScript _near_threat：遠程兵身邊最近的敵人（士兵或玩家，不看圍攻人數）
	int near_threat(int i, const Vector3 &p, int my_team) {
		int best = NO_TARGET;
		double best_d = b.k_near_r * b.k_near_r;
		const int rc = (int)std::ceil(b.k_near_r / cell_size);
		const int c0x = cell_x(p.x);
		const int c0z = cell_x(p.z);
		for (int cz = std::max(c0z - rc, 0); cz < std::min(c0z + rc + 1, grid_w); cz++) {
			for (int cx = std::max(c0x - rc, 0); cx < std::min(c0x + rc + 1, grid_w); cx++) {
				int j = cell_head[cz * grid_w + cx];
				while (j != -1) {
					if (team[j] != my_team && state[j] != b.st_dead_dc) {
						double d = (double)p.distance_squared_to(pos[j]);
						if (d < best_d && (!siege || (std::fabs((double)pos[j].y - (double)p.y) <= 1.7 && siege_can_target(i, j)))) {
							best_d = d;
							best = j;
						}
					}
					j = cell_next[j];
				}
			}
		}
		if (my_team != pl_team_for_target && pl_targetable) {
			if ((double)p.distance_squared_to(pl_pos) < best_d &&
					(!siege || (std::fabs((double)pl_pos.y - (double)p.y) <= 1.7 && siege_can_target_player(i)))) {
				best = TARGET_PLAYER;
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
		const bool spread = crowd_spread(i);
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
						if (team[j] != my_team && (!siege || siege_can_target(i, j))) {
							double d = (double)p.distance_squared_to(pos[j]);
							if (spread) {
								d *= crowd_mult(i, j);
							} else if (attackers[j] >= b.k_max_attackers && target[i] != j && d > 4.0) {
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
		if (siege && tg >= 0 && !siege_can_target(i, tg)) {
			tg = NO_TARGET;
		}
		double radius = (order == b.or_charge || order == b.or_attack) ? b.k_search_radius : b.k_engage_radius;
		bool leash = (sq_keep[sq] != 0 || sq_form[sq] == b.fm_shieldwall) && order != b.or_charge && order != b.or_attack;
		if (leash) {
			radius = (double)b.l_reach[lo[i]] + b.k_leash + 1.0;
		}
		if (utype[i] == b.ut_arc || b.is_ha(lo[i])) {
			radius = maxd(radius, b.lr_range(lo[i]) + b.k_hg_range_max);
		}
		int best = NO_TARGET;
		bool ha = b.is_ha(lo[i]) && !siege;   // 騎射手一律盯最近的敵人（GDScript 同）
		if (order == b.or_attack && sq_tsq[sq] >= 0 && sq_alive[sq_tsq[sq]] > 0 && !ha) {
			best = find_enemy(i, p, my_team, 3.0);
			if (best == NO_TARGET) {
				best = nearest_in_squad(p, sq_tsq[sq], i);
			}
		} else {
			best = find_enemy(i, p, my_team, radius);
		}
		if (best != NO_TARGET) {
			tg = best;
		} else if (tg == NO_TARGET && order == b.or_charge) {
			// 攻城戰：有些敵人打不到（隔著城牆、不同層），不能只看最近的小隊
			tg = siege ? nearest_by_squads(i, p, my_team, INF_D) : find_enemy_global(p, my_team);
		}
		if (leash && tg >= 0 && utype[i] != b.ut_arc && !b.is_ha(lo[i]) &&
				(double)pos[tg].distance_to(slot_position(sq, slot[i])) > (double)b.l_reach[lo[i]] + b.k_leash + 1.5) {
			tg = NO_TARGET;
		}
		if (my_team != pl_team_for_target && pl_targetable) {
			double pd = (double)p.distance_to(pl_pos);
			double cur_d = 1e9;
			if (tg >= 0) {
				cur_d = (double)p.distance_to(pos[tg]);
			}
			if (pd < radius && player_closer(i, pd, tg, cur_d) && (!siege || siege_can_target_player(i))) {
				tg = TARGET_PLAYER;
			}
		}
		if (b.k_near_r > 0.0 && (utype[i] == b.ut_arc || b.is_ha(lo[i]))) {
			int nt = near_threat(i, p, my_team);
			if (nt != NO_TARGET) {
				tg = nt;                 // 遠程兵：貼身的敵人優先
			}
		}
		if (order == b.or_rout) {
			tg = NO_TARGET; // 潰散：不找目標、不出手，只顧著跑
		}
		if (tg != target[i]) {
			if (target[i] >= 0) {
				attackers[target[i]] -= 1;
			} else if (target[i] == TARGET_PLAYER) {
				player_att_n -= 1;
			}
			if (tg >= 0) {
				attackers[tg] += 1;
			} else if (tg == TARGET_PLAYER) {
				player_att_n += 1;
			}
		}
		target[i] = tg;
		bool near_player = pl_exists && (double)p.distance_squared_to(pl_pos) < 400.0;
		bool engaged = tg != NO_TARGET && (double)target_pos(tg).distance_squared_to(p) < 64.0;
		think_timer[i] = (float)(((engaged || near_player) ? b.k_think_near : b.k_think_far) * (double)b._g_range(0.8, 1.2));
	}

	// ---- 攻城戰（定義在 battle_sim_siege.cpp）----
	double floor_y(int level, const Vector3 &p) const;
	int zone_of(int level, double x) const;
	int zone_of_point(const Vector3 &p) const;
	int nearest_ladder(double z) const;
	int nearest_ramp(double z, double goal_z) const;
	Vector3 waypoint(int level, const Vector3 &p, Vector3 goal, int goal_zone, int ladder_pref, bool no_ladder);
	Vector3 ramp_detour(const Vector3 &p, const Vector3 &goal, double r) const;
	bool crosses_wall(const Vector3 &p, const Vector3 &goal) const;
	int best_ladder(double z, double goal_z) const;
	Vector3 to_ladder_up(const Vector3 &p, const Vector3 &goal, int ladder_pref);
	Vector3 through_gate(const Vector3 &p, double dir) const;
	Vector3 resolve(int level, const Vector3 &old, Vector3 p, double r, int climb);
	Vector3 resolve_ground(const Vector3 &old, Vector3 p, double r, int climb);
	Vector3 resolve_wall(const Vector3 &old, Vector3 p, double r, int climb);
	bool in_tower_top(const Vector3 &p) const;
	bool in_stair(const Vector3 &p) const;
	bool on_tower(const Vector3 &p) const;
	bool tower_split(const Vector3 &a, const Vector3 &c) const;
	Vector3 tower_route(const Vector3 &p, const Vector3 &goal, bool goal_on_wall);
	Vector3 resolve_ladder(Vector3 p, int climb);
	bool blocks_arrow(const Vector3 &p, double vx) const;
	bool ram_roof_blocks(const Vector3 &p0, const Vector3 &p1) const;
	bool strike_blocked(const Vector3 &a, const Vector3 &bb) const;
	int target_zone(int tg) const;
	int ladder_pref(int i) const;
	bool bastion_shadow(double from_z, const Vector3 &to) const;
	bool siege_can_target(int i, int j) const;
	bool siege_ladder_target(int j) const;
	double siege_focus_mult(int j, int my_team) const;
	bool at_ladder_mouth(int j) const;
	bool ladder_carrier(int i) const;
	bool siege_can_target_player(int i) const;
	int siege_mode(int i, int tg, const Vector3 &tp) const;
	Vector3 siege_objective(int i);
	bool arc_walled(int i) const;
	void build_ladder_queue();
	bool ladder_foot_busy(double z) const;
	bool ladder_open(const Vector3 &p) const;
	Vector3 tower_detour(const Vector3 &p, const Vector3 &goal) const;
	Vector3 waypoint_raw(int level, const Vector3 &p, Vector3 goal, int goal_zone, int p_ladder_pref, bool no_ladder);
	double ladder_ahead_limit(int i) const;
	bool ladder_top_blocked(int i, const Vector3 &p) const;
	bool on_belfry(double z) const { return b.sg_belfry[nearest_ladder(z)]; }
	bool belfry_blocks(const Vector3 &p) const;
	// 護城河（SiegeMap.moat_*）：c = -1 是橋，其他是第幾道雲梯前面
	bool sg_moat_done[SG_MAX_LADDERS] = {};
	bool has_moat() const { return b.sg_moat_x1 > b.sg_moat_x0; }
	bool moat_closed(int k) const { return has_moat() && !sg_moat_done[k]; }
	double moat_gap(int c) const { return c < 0 ? b.sg_moat_bridge : (sg_moat_done[c] ? b.sg_moat_fill : 0.0); }
	double moat_gap_z(int c) const { return c < 0 ? b.sg_gate_z : b.sg_ladder_z[c]; }
	int moat_nearest(double z) const;
	bool moat_open(double z) const;
	bool in_moat(const Vector3 &p) const { return has_moat() && (double)p.x > b.sg_moat_x0 && (double)p.x < b.sg_moat_x1; }
	Vector3 moat_steer(const Vector3 &p, const Vector3 &desired) const;
	Vector3 moat_wait(const Vector3 &p, double lz);
	double ladder_gap(int k) const { return b.sg_belfry[k] ? b.sg_bel_gap : b.k_ladder_gap; }
	void siege_one(int i, double delta);
	void siege_move_one(int i, Vector3 desired, Vector3 face, int climb, double delta);

	void kill(int i, int src) {
		state[i] = (uint8_t)b.st_dead_dc;
		hp[i] = 0.0f;
		dead_time[i] = (float)battle_time;
		target[i] = NO_TARGET;
		atk_anim[i] = 0.0f;
		sq_alive[squad[i]] -= 1;
		ev(6, i, src, Vector3());
		if (siege && lvl[i] == 2) {
			// 從雲梯上被打下來：往城外摔下去，落到梯腳（摔落在 siege_one 的屍體段落）
			lvl[i] = 0;
			Vector3 v = vel[i];
			v.x = (real_t)mind((double)v.x, -b.k_fall_vx);
			v.y = (real_t)b.k_fall_vy;
			vel[i] = v;
		}
	}

	// pm_in：dmg 裡已經乘上的破甲倍率（照騎士的盔甲算的）；打在馬身上時除掉，馬只吃馬鎧（GDScript 同）
	bool apply_damage(int i, double dmg, const Vector3 &knock, int src, double pm_in = 1.0) {
		if (state[i] == b.st_dead_dc) {
			return false;
		}
		hit_flash[i] = 0.15f;
		stun[i] = (float)(0.25 + (double)knock.length() * 0.15);
		if (atk_hit_at[i] > 0.0f && side_out && side_out[i] == 1) {
			atk_cooldown[i] = (float)mind((double)atk_cooldown[i], b.k_side_recover);   // GDScript 同：拿短刀被打斷很快能再出手
		}
		atk_hit_at[i] = 0.0f;
		vel[i] = vel[i] + Vector3(knock.x, 0, knock.z) * (real_t)8.0;
		if (immortal) {
			return false;
		}
		// 騎在活馬上：這一擊可能打在馬身上（GDScript 的 apply_damage 同一套、同樣的擲骰順序；機率 0 或 1 時不擲）
		if (horse_hp && horse_hp[i] > 0.0f) {
			double ch = src == b.src_melee ? b.k_horse_melee : (src == b.src_arrow ? b.k_horse_arrow : (src == b.src_charge_dc ? b.k_horse_charge : 0.0));
			if (ch >= 1.0 || (ch > 0.0 && (double)b._g_randf() < ch)) {
				double ha = b.l_horse_armor.empty() ? 1.0 : (double)b.l_horse_armor[lo[i]];
				horse_hp[i] = (float)((double)horse_hp[i] - (pm_in != 1.0 ? dmg / pm_in : dmg) * ha);
				if (horse_hp[i] <= 0.0f) {
					horse_hp[i] = 0.0f;
					stun[i] = (float)b.k_horse_knockdown;
					ev(10, i, src, pos[i]);   // 換配置、統計在 GDScript 段末做（落馬）
					// 摔下馬：騎士受摔傷（越快摔得越重），可能就這樣摔死
					Vector3 v = vel[i];
					double armor = b.l_armor.empty() ? 1.0 : (double)b.l_armor[lo[i]];
					hp[i] = (float)((double)hp[i] - (b.k_horse_fall + (double)Vector2(v.x, v.z).length() * b.k_horse_fall_speed) * armor);
					if (hp[i] <= 0.0f) {
						kill(i, src);
						return true;
					}
				}
				return false;
			}
			dmg *= b.k_mounted_rider;
		}
		// 盔甲減傷（GDScript 的 apply_damage 同一套）
		double armor = b.l_armor.empty() ? 1.0 : (double)b.l_armor[lo[i]];
		hp[i] = (float)((double)hp[i] - dmg * armor);
		if (hp[i] <= 0.0f) {
			kill(i, src);
			return true;
		}
		return false;
	}

	inline float shp(int j) const { return shield_hp ? shield_hp[j] : -1.0f; }

	// 盾擋下一擊：扣盾的耐久；打破了 → 事件 11（GDScript 段末換成沒盾的配置）、破盾傷害與硬直（GDScript 的 _shield_hit 同一套）
	bool shield_hit(int j, double dmg, double sd, double bk, int react, const Vector3 &dir, int src) {
		if (!shield_hp || shield_hp[j] <= 0.0f) {
			return false;
		}
		shield_hp[j] = (float)((double)shield_hp[j] - dmg * sd);
		if (shield_hp[j] > 0.0f) {
			return false;
		}
		shield_hp[j] = 0.0f;
		ev(11, j, react, pos[j]);
		if (react == b.br_none || react < 0 || react > 3) {
			return false;
		}
		bool killed = false;
		if (bk > 0.0) {
			killed = apply_damage(j, dmg * bk, dir * (real_t)b.k_break_knock[react], src);
		}
		if (!killed) {
			stun[j] = (float)maxd((double)stun[j], b.k_break_stun[react]);
		}
		return killed;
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
			if ((double)Vector2(tp.x - p.x, tp.z - p.z).length() <= reach_p && (double)b._g_randf() < acc &&
					(!siege || (std::fabs((double)tp.y - (double)p.y) < 1.8 && !strike_blocked(p, tp)))) {
				double pd = b._g_range(b.l_dmg_min[l], b.l_dmg_max[l]);
				if (tslot(i) >= 0) {
					pd *= tr_dmg[tslot(i)];   // 主將近戰技能
				}
				if (siege && lvl[i] == 2 && !on_belfry(p.z)) {
					pd *= b.k_ladder_deal_mult;
				}
				if (b.lr_crit(l) > 0.0 && (double)b._g_randf() < b.lr_crit(l)) {
					pd *= b.k_crit_mult_lord;
					counters[18 + team[i]] += 1;
				}
				ev(3, pd, l, p);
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
					if (team[j] != my_team && state[j] != b.st_dead_dc && (!siege || std::fabs((double)pos[j].y - (double)p.y) < ((sg_stall && lvl[i] == 2 && lvl[j] == 2) ? sg_stall_dy : 1.8))) {
						double dx = (double)pos[j].x - (double)p.x;
						double dz = (double)pos[j].z - (double)p.z;
						double d = std::sqrt(dx * dx + dz * dz);
						if (d <= reach2 && (j == tg || d < 0.3 || (dx * face.x + dz * face.z) / d >= cos_half) &&
								!(siege && (lvl[i] == 2 || lvl[j] == 2) && strike_blocked(p, pos[j]))) {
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
			Vector3 gj = guard ? guard[j] : Vector3();
			bool blocked = false;
			if (gj.y > 0.0f && atk_anim[j] <= 0.0f && stun[j] <= 0.0f && b.l_g_block[lo[j]] > 0.0f && shp(j) != 0.0f &&
					(double)Vector3(gj.x, 0, gj.z).dot(-dir) > b.k_guard_cos) {
				// 舉盾中、攻擊從舉盾方向來：擋下機率較高（盾牆再加一點）
				blocked = (double)b._g_randf() < (double)b.l_g_block[lo[j]] + (gj.y == (real_t)b.gd_wall ? b.k_sw_block_add * b.wall_str(j) : 0.0);
			} else if (b.l_block[lo[j]] > 0.0f && stun[j] <= 0.0f && shp(j) != 0.0f && (double)facing[j].dot(-dir) > 0.3 &&
					(double)b._g_randf() < (double)b.l_block[lo[j]]) {
				blocked = true;
			}
			if (blocked && shp(j) < 0.0f) {
				continue;   // 盾不算耐久：照舊擋下就沒事
			}
			double dmg = b._g_range(b.l_dmg_min[l], b.l_dmg_max[l]);
			if (tslot(i) >= 0) {
				dmg *= tr_dmg[tslot(i)];   // 主將近戰技能
			}
			if (d < (double)b.l_min_d[l]) {
				dmg *= (double)b.l_close[l];
			}
			bool charging = false;
			if (utype[j] == b.ut_cav) {
				dmg *= (double)b.l_vs_cav[l];
				// 陌刀：砍中正朝自己衝鋒的騎兵（GDScript _cav_charging_at）
				charging = !siege && b.lr_vs_charge(l) != 1.0 && cav_charging_at(j, p);
				if (charging) {
					dmg *= b.lr_vs_charge(l);
				}
			}
			if (siege && lvl[i] == 2 && !on_belfry(p.z)) {
				dmg *= b.k_ladder_deal_mult;
			}
			if (blocked) {
				// 盾完全擋下這一擊，只扣盾的耐久（GDScript 同一套）
				counters[12 + team[j]] += 1;
				if (shield_hit(j, dmg, (double)b.l_shield_dmg[l], (double)b.l_break_dmg[l], b.l_break_react[l], dir, b.src_melee)) {
					counters[0 + my_team] += 1;
				}
				landed = true;
				continue;
			}
			double pr = b.lr_mpierce(l);
			if (utype[j] == b.ut_cav) {
				pr = std::max(pr, b.lr_cav_pierce(l));
			}
			double pm = pr > 0.0 ? armor_pierce_mult(pr, j) : 1.0;
			if (b.lr_crit(l) > 0.0 && (double)b._g_randf() < b.lr_crit(l)) {
				pm = crit_mult(j);   // 穿隙爆擊：不算盔甲與破甲
				counters[18 + my_team] += 1;
			}
			dmg *= pm;
			bool killed = apply_damage(j, dmg, dir * (real_t)0.15 * (real_t)b.l_knock[l], b.src_melee, pm);
			if (killed) {
				counters[0 + my_team] += 1;
			}
			if (tracked(i)) {
				ev(13, i, j, Vector3((real_t)dmg, killed ? 1 : 0, 0));   // 主將近戰打中（傷害、打死）
			}
			if (charging) {
				counters[14 + my_team] += 1;
				if (killed) {
					counters[16 + my_team] += 1;
				} else if (utype[j] == b.ut_cav) {
					vel[j] = vel[j] * (real_t)b.lr_charge_stop(l);
				}
			}
			landed = true;
		}
		ev(0, landed ? 1 : 0, 0, fx_point);
	}

	// GDScript _cav_charging_at：騎兵 j 正朝 p 衝鋒（馬速超過衝撞門檻、馬頭對著 p 左右約 60° 內）
	bool cav_charging_at(int j, const Vector3 &p) const {
		Vector3 v = vel[j];
		double sp = std::sqrt((double)v.x * (double)v.x + (double)v.z * (double)v.z);
		if (sp <= b.cav_charge_speed) {
			return false;
		}
		double dx = (double)p.x - (double)pos[j].x;
		double dz = (double)p.z - (double)pos[j].z;
		double d = std::sqrt(dx * dx + dz * dz);
		return d > 0.001 && ((double)v.x * dx + (double)v.z * dz) > 0.5 * sp * d;
	}
	// GDScript _crit_mult：先除掉盔甲（apply_damage 會再乘回來）
	double crit_mult(int hit) const {
		double a = b.l_armor.empty() ? 1.0 : (double)b.l_armor[lo[hit]];
		return (tslot(hit) >= 0 ? b.k_crit_mult_lord : b.k_crit_mult) / std::max(a, 0.01);
	}
	// GDScript _proj_crit：士兵射的箭的爆擊率
	double proj_crit(int k) const {
		int src = a_src[k];
		return (a_dmg[k] > 0.0f || src < 0 || src >= cnt) ? 0.0 : b.lr_pcrit(lo[src]);
	}
	// GDScript _armor_pierce_mult：近戰破甲
	double armor_pierce_mult(double pierce, int hit) const {
		if (b.l_armor.empty()) {
			return 1.0;
		}
		double a = (double)b.l_armor[lo[hit]];
		if (pierce <= 0.0 || a >= 1.0 || a <= 0.0) {
			return 1.0;
		}
		return (1.0 - (1.0 - a) * (1.0 - pierce)) / a;
	}

	double archer_range(double dh) const {
		return b.k_archer_range + clampd(dh * b.k_hg_range_per_m, -6.0, b.k_hg_range_max);
	}
	// GDScript archer_range_l：配置 l 的有效射程
	double archer_range_l(int l, double dh) const {
		if (b.tag_javelin != 0 && (b.lr_tags(l) & b.tag_javelin) != 0) {
			return std::min(b.lr_range(l), b.k_jav_range);   // 投矛兵：到合理距離才丟、不吃高地射程（GDScript 同）
		}
		return b.lr_range(l) + clampd(dh * b.k_hg_range_per_m, -6.0, b.k_hg_range_max);
	}
	// GDScript _pierce_mult：穿甲（盔甲減傷只剩 1 − pierce）
	double pierce_mult(int k, int hit) const {
		int src = a_src[k];
		if (src < 0 || src >= cnt) {
			return 1.0;
		}
		double pr = b.lr_pierce(lo[src]);
		if (pr <= 0.0 || b.l_armor.empty()) {
			return 1.0;
		}
		double a = (double)b.l_armor[lo[hit]];
		if (a >= 1.0 || a <= 0.0) {
			return 1.0;
		}
		return (1.0 - (1.0 - a) * (1.0 - pr)) / a;
	}
	// GDScript _proj_shield：投射物打在盾上的破盾係數
	double proj_shield(int k) const {
		int src = a_src[k];
		if (a_dmg[k] > 0.0f || src < 0 || src >= cnt) {
			return b.k_arrow_shield_dmg;
		}
		return b.lr_pshield(lo[src]);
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

	// GDScript _ha_flee_dir：騎射手拉開距離的方向（背對敵人；靠近地圖邊緣不往邊外跑）
	Vector3 ha_flee_dir(const Vector3 &p, const Vector3 &face) const {
		Vector3 a1 = (-face).rotated(Vector3(0, 1, 0), (real_t)b.k_ha_flee_angle);
		Vector3 a2 = (-face).rotated(Vector3(0, 1, 0), (real_t)(-b.k_ha_flee_angle));
		double s1 = (double)a1.x * (double)p.x + (double)a1.z * (double)p.z;
		double s2 = (double)a2.x * (double)p.x + (double)a2.z * (double)p.z;
		Vector3 away = s1 <= s2 ? a1 : a2;
		double lim = b.half - b.k_ha_edge;
		if (std::fabs((double)p.x) > lim && (double)away.x * (double)p.x > 0.0) {
			away.x = 0.0;
		}
		if (std::fabs((double)p.z) > lim && (double)away.z * (double)p.z > 0.0) {
			away.z = 0.0;
		}
		if ((double)away.x * (double)away.x + (double)away.z * (double)away.z < 0.04) {
			away = Vector3(-face.z, 0.0, face.x);
			if ((double)away.x * (double)p.x + (double)away.z * (double)p.z > 0.0) {
				away = -away;
			}
		}
		away.y = 0.0;
		return away.normalized();
	}

	// GDScript _ha_covered：從 from 射過去，j 的盾擋不擋得到（舉盾方向、正面盾；不擲骰）
	bool ha_covered(int j, const Vector3 &from) const {
		if (shp(j) == 0.0f) {
			return false;
		}
		Vector3 dir = Vector3(from.x - pos[j].x, 0.0, from.z - pos[j].z);
		if ((double)dir.length_squared() < 0.0001) {
			return false;
		}
		dir = dir.normalized();
		Vector3 gh = guard ? guard[j] : Vector3();
		if (gh.y > 0.0f && b.l_g_arrow[lo[j]] < 1.0f && (double)Vector3(gh.x, 0, gh.z).dot(dir) > b.k_guard_cos) {
			return true;
		}
		return b.l_arrow[lo[j]] < 1.0f && (double)facing[j].dot(dir) > 0.3;
	}

	// GDScript _ha_pref：挑放箭目標的距離平方倍率（盾對著自己的加倍、受傷的優先）
	double ha_pref(int j, const Vector3 &from) const {
		double m = clampd((double)hp[j] / b.k_ha_full_hp, b.k_ha_wounded_min, 1.0);
		if (ha_covered(j, from)) {
			m *= b.k_ha_shielded_pen;
		}
		return m;
	}

	// GDScript _ha_shoot：騎射手放箭，射程內挑盾沒對著自己、受傷的敵人
	void ha_shoot(int i, const Vector3 &p, int tg, double d) {
		const double rmax = b.lr_range(lo[i]);
		int best = tg;
		double best_d = d * d * (tg >= 0 ? ha_pref(tg, p) : 1.0);
		const int my_team = team[i];
		for (int s = 0; s < squad_count; s++) {
			if (sq_team[s] == my_team || sq_alive[s] <= 0) {
				continue;
			}
			double lb = maxd((double)Vector2(sq_center[s].x - p.x, sq_center[s].z - p.z).length() - (double)sq_spread[s], 0.0);
			if (lb > rmax || lb * lb * b.k_ha_wounded_min >= best_d) {
				continue;
			}
			int j = sq_head[s];
			while (j != -1) {
				if (state[j] != b.st_dead_dc) {
					double dj = (double)p.distance_squared_to(pos[j]);
					if (dj <= rmax * rmax && dj * b.k_ha_wounded_min < best_d) {
						dj *= ha_pref(j, p);
						if (dj < best_d) {
							best_d = dj;
							best = j;
						}
					}
				}
				j = sq_next[j];
			}
		}
		if (best != tg) {
			fire_arrow(i, p, best, std::sqrt((double)p.distance_squared_to(pos[best])), false);
		} else {
			fire_arrow(i, p, tg, d, false);
		}
	}

	// GDScript _ha_orbit_dir：騎射手繞圈的方向（槽位單數逆時針、雙數順時針；太遠往內、太近往外；地圖邊緣反過來繞）
	Vector3 ha_orbit_dir(int i, const Vector3 &p, const Vector3 &face, double d, double rng_m) const {
		const double sgn = (slot[i] & 1) == 0 ? 1.0 : -1.0;
		Vector3 tan = Vector3((real_t)(-(double)face.z * sgn), 0.0, (real_t)((double)face.x * sgn));
		const double lim = b.half - b.k_ha_edge;
		if ((std::fabs((double)p.x) > lim && (double)tan.x * (double)p.x > 0.0) || (std::fabs((double)p.z) > lim && (double)tan.z * (double)p.z > 0.0)) {
			tan = -tan;
		}
		const double pull = clampd((d - rng_m * b.k_ha_orbit_dist) / b.k_ha_orbit_pull, -b.k_ha_orbit_turn, b.k_ha_orbit_turn);
		Vector3 v = tan + face * (real_t)pull;
		v.y = 0.0;
		return v.normalized();
	}

	void fire_arrow(int i, const Vector3 &p, int tg, double d, bool close) {
		Vector3 start = p + Vector3(0, (real_t)(utype[i] == b.ut_cav ? b.k_ha_shot_h : 1.5), 0);
		Vector3 tp = target_pos(tg);
		if (siege && lvl[i] == 1 && in_tower_top(p) && (double)tp.y < (double)p.y) {
			// 塔頂往下射：箭從塔樓朝目標那一面的外側出發（GDScript 同）
			if ((double)tp.x < b.sg_bastion_x0) {
				start.x = (real_t)(b.sg_bastion_x0 - 0.2);
			} else if (std::fabs((double)tp.z - b.sg_gate_z) < b.sg_bastion_z0) {
				start.z = (real_t)(b.sg_gate_z + signd((double)p.z - b.sg_gate_z) * (b.sg_bastion_z0 - 0.2));
			}
		} else if (siege && lvl[i] == 1 && (double)p.x < b.sg_wall_x1 && (double)tp.x < b.sg_wall_x0) {
			// 牆頂弓兵探出城垛往下射：箭從女兒牆外側出發，射得到牆腳
			start.x = (real_t)(b.sg_wall_x0 - 0.2);
		}
		Vector3 tvel = tg >= 0 ? vel[tg] : pl_vel;
		double flight = clampd(d / b.k_arrow_speed, 0.45, 2.0);
		double aim_h = 1.0;
		if (tg == TARGET_PLAYER && pl_mounted) {
			aim_h = 1.8;
		}
		const int l = lo[i];
		double spread = d * b.lr_spread(l) + (close ? b.k_close_spread : 0.0);
		if (b.lr_move_spread(l) > 0.0) {
			// 騎射：邊跑邊射越快越散（GDScript 同；CharacterStats.HA_MOVE_REF = b.k_ha_move_ref）
			spread *= 1.0 + b.lr_move_spread(l) * clampd((double)Vector2(vel[i].x, vel[i].z).length() / b.k_ha_move_ref, 0.0, 1.0);
		}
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
		a_mult[k] = (float)((1.0 + clampd(((double)p.y - (double)tp.y) * b.k_hg_dmg_per_m, -0.15, 0.35)) * b.lr_pdmg(l));
		if (close) {
			a_mult[k] = (float)((double)a_mult[k] * b.k_close_dmg);
		}
		a_dmg[k] = 0.0f;
		counters[2 + team[i]] += 1;
		// 有彈藥數的（投矛）：丟了幾支記在 engage_t；丟完 → GDScript 段末換配置（事件 12）
		if (b.lr_ammo(l) > 0 && utype[i] == b.ut_cav && b.tag_throw != 0 && (b.lr_tags(l) & b.tag_throw) != 0) {
			engage_t[i] = (float)((double)engage_t[i] + b.K_CAV_THROW);   // 騎兵的投擲斧（GDScript CAV_THROW_UNIT）
		} else if (b.lr_ammo(l) > 0) {
			engage_t[i] = (float)((double)engage_t[i] + 1.0);
			if ((double)engage_t[i] >= (double)b.lr_ammo(l) && b.lr_spent(l) >= 0) {
				ev(12, i, 0, p);
			}
		}
		ev(1, tg, flight, start);   // 目標與飛行時間：GDScript 段末用來讓目標小隊先舉盾
	}

	// GDScript _sidearm_switch：弓兵換副武器，回傳這一步是否拿著副武器
	bool sidearm_switch(int i, const Vector3 &p, int tg) {
		if (tg == NO_TARGET) {
			if (side_out[i] == 1) {
				side_out[i] = 0;
				atk_cooldown[i] = (float)maxd((double)atk_cooldown[i], b.k_side_switch);
			}
			return false;
		}
		Vector3 tp = target_pos(tg);
		double d = (double)Vector2(tp.x - p.x, tp.z - p.z).length();
		if (siege && std::fabs((double)tp.y - (double)p.y) > 1.7) {
			d = INF_D;                   // 攻城戰：目標在別層砍不到，照舊用弓（GDScript SIDEARM_SIEGE_DY）
		}
		bool mounted = (tg >= 0 && utype[tg] == b.ut_cav) || (tg == TARGET_PLAYER && pl_mounted);
		if (side_out[i] == 0) {
			bool near_draw = !mounted;
			if (mounted && b.k_near_r > 0.0) {
				// 騎兵幾乎停下來（停在旁邊砍人）：跟步行的敵人一樣早拔
				const Vector3 tv = tg >= 0 ? vel[tg] : pl_vel;
				near_draw = (double)Vector2(tv.x, tv.z).length() < b.k_near_cav_slow;
			}
			if (d < (near_draw ? b.k_side_draw : b.k_point_blank)) {
				side_out[i] = 1;
				atk_cooldown[i] = (float)maxd((double)atk_cooldown[i], b.k_side_switch);
				atk_anim[i] = 0.0f;
				counters[10 + team[i]] += 1;
			}
		} else if (d > (mounted ? b.k_side_sheathe_cav : b.k_side_sheathe)) {
			side_out[i] = 0;
			atk_cooldown[i] = (float)maxd((double)atk_cooldown[i], b.k_side_switch);
		}
		return side_out[i] == 1;
	}

	// GDScript _archer_stepback：步行的敵人在近射距離內、沒人衝著自己來 → 先往後退開
	bool archer_stepback(int i, const Vector3 &p, int tg) const {
		if (b.k_stepback_leash < 0.0 || attackers[i] > 0) {
			return false;
		}
		if (tg == TARGET_PLAYER || (tg >= 0 && utype[tg] == b.ut_cav)) {
			return false;
		}
		int sq = squad[i];
		int order = sq_order[sq];
		if (sq_keep[sq] != 0 || sq_form[sq] == b.fm_shieldwall || order == b.or_move || order == b.or_rout) {
			return false;
		}
		if (order == b.or_charge || order == b.or_attack) {
			return true;
		}
		return (double)p.distance_to(slot_position(sq, slot[i])) < b.k_stepback_leash;
	}

	// GDScript _drawn_leashed：拿著短刀的弓兵遵守保持陣型
	bool drawn_leashed(int i, const Vector3 &tp) const {
		int sq = squad[i];
		int order = sq_order[sq];
		if (order == b.or_charge || order == b.or_attack) {
			return false;
		}
		if (sq_keep[sq] == 0 && sq_form[sq] != b.fm_shieldwall && order != b.or_move) {
			return false;
		}
		return (double)tp.distance_to(slot_position(sq, slot[i])) > (double)b.l_reach[lo[i]] + b.k_leash + 1.5;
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
		double walk = b.u_walk_d[ut] * b.lr_spd(lo[i]);
		double run = b.u_run_d[ut] * b.lr_spd(lo[i]);
		trample_cd[i] = (float)maxd((double)trample_cd[i] - delta, 0.0);
		bool use_slot = tg == NO_TARGET;
		bool drawn = false;
		if (side_out && !b.l_side.empty() && b.l_side[lo[i]] == 1 && stun[i] <= 0.0f) {
			drawn = sidearm_switch(i, p, tg);
		}
		if (stun[i] > 0.0f) {
			stun[i] = (float)((double)stun[i] - delta);
			use_slot = false;
		} else if (ut == b.ut_cav && disengage_t[i] > 0.0f) {
			disengage_t[i] = (float)((double)disengage_t[i] - delta);
			if (tg != NO_TARGET && !siege && b.is_ha(lo[i])) {
				// 騎射手拉開距離（GDScript 同）：每一步重新朝背對目標的方向轉
				Vector3 tf = target_pos(tg) - p;
				tf.y = 0.0;
				if ((double)tf.length_squared() > 0.000001) {
					face = ha_flee_dir(p, tf.normalized());
				}
				// 回身射（GDScript 同）：跑開途中目標還在射程內就照樣放箭
				if (b.ha_v2) {
					double fd = (double)tf.length();
					if (!drawn && atk_cooldown[i] <= 0.0f && fd <= archer_range_l(lo[i], (double)p.y - (double)target_pos(tg).y)) {
						atk_anim[i] = (float)b.lr_shot_anim(lo[i]);
						atk_cooldown[i] = b._g_range(b.lr_shot_min(lo[i]), b.lr_shot_max(lo[i]));
						ha_shoot(i, p, tg, fd);
					}
				}
			}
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
			if (drawn && d > reach * 0.85 && drawn_leashed(i, tp)) {
				use_slot = true;
			} else if (ut == b.ut_arc && !drawn && d > b.k_archer_min_range) {
				if (sq_order[sq_i] == b.or_move && (double)p.distance_squared_to(slot_position(sq_i, slot[i])) > 9.0) {
					use_slot = true;
				} else if (d > archer_range_l(lo[i], (double)p.y - (double)tp.y) || (!siege && arc_blocked[i] == 255)) {
					if (sq_keep[sq_i] != 0 && sq_order[sq_i] != b.or_charge) {
						use_slot = true;
					} else {
						desired = face * (real_t)run;
					}
				} else if (atk_cooldown[i] <= 0.0f) {
					atk_anim[i] = (float)b.lr_shot_anim(lo[i]);
					atk_cooldown[i] = b._g_range(b.lr_shot_min(lo[i]), b.lr_shot_max(lo[i]));
					if (tslot(i) >= 0) {
						atk_cooldown[i] = (float)((double)atk_cooldown[i] * tr_scd[tslot(i)]);   // 主將熟練度
					}
					fire_arrow(i, p, tg, d, false);
				}
			} else if (ut == b.ut_arc && !drawn && d > b.k_point_blank) {
				Vector3 refuge;
				bool has_refuge = archer_refuge(i, p, tg, refuge);
				if (!b.l_side.empty() && b.l_side[lo[i]] == 1 && !has_refuge && archer_stepback(i, p, tg)) {
					desired = -face * (real_t)walk;
				} else if (has_refuge) {
					Vector3 away = refuge - p;
					away.y = 0.0;
					desired = away.normalized() * (real_t)run;
					face = desired / (real_t)run;
				} else if (atk_cooldown[i] <= 0.0f) {
					atk_anim[i] = (float)b.lr_shot_anim(lo[i]);
					atk_cooldown[i] = b._g_range(b.k_close_cd_min * (b.lr_shot_min(lo[i]) / 2.4), b.k_close_cd_max * (b.lr_shot_max(lo[i]) / 3.2));
					if (tslot(i) >= 0) {
						atk_cooldown[i] = (float)((double)atk_cooldown[i] * tr_scd[tslot(i)]);
					}
					fire_arrow(i, p, tg, d, true);
				}
			} else if (ut == b.ut_cav && !drawn && !siege && b.is_ha(lo[i]) &&
					!(d < reach && ((tg == TARGET_PLAYER && pl_mounted) || (tg >= 0 && utype[tg] == b.ut_cav)))) {
				// 騎射（GDScript 同一段）：敵人靠近就騎開，射程內停下放箭
				bool mounted_tg = (tg == TARGET_PLAYER && pl_mounted) || (tg >= 0 && utype[tg] == b.ut_cav);
				double kite = mounted_tg ? b.k_ha_kite_cav : b.k_ha_kite_foot;
				if (d < kite) {
					face = ha_flee_dir(p, face);
					disengage_t[i] = (float)b.k_ha_flee;
					desired = face * (real_t)run;
				} else if (d > archer_range_l(lo[i], (double)p.y - (double)tp.y) || (!siege && arc_blocked[i] == 255)) {
					if (sq_order[sq_i] == b.or_move || (sq_keep[sq_i] != 0 && sq_order[sq_i] != b.or_charge)) {
						use_slot = true;
					} else {
						desired = face * (real_t)run;
					}
				} else if (b.ha_v2) {
					// 射程內：繞著目標騎、邊騎邊射（行進命令、保持陣型時停下放箭）（GDScript 同）
					if (sq_order[sq_i] != b.or_move && (sq_keep[sq_i] == 0 || sq_order[sq_i] == b.or_charge)) {
						face = ha_orbit_dir(i, p, face, d, archer_range_l(lo[i], (double)p.y - (double)tp.y));
						desired = face * (real_t)(run * b.k_ha_orbit_speed);
					}
					if (atk_cooldown[i] <= 0.0f) {
						atk_anim[i] = (float)b.lr_shot_anim(lo[i]);
						atk_cooldown[i] = b._g_range(b.lr_shot_min(lo[i]), b.lr_shot_max(lo[i]));
						ha_shoot(i, p, tg, d);
					}
				} else if (atk_cooldown[i] <= 0.0f) {
					atk_anim[i] = (float)b.lr_shot_anim(lo[i]);
					atk_cooldown[i] = b._g_range(b.lr_shot_min(lo[i]), b.lr_shot_max(lo[i]));
					fire_arrow(i, p, tg, d, false);
				}
			} else if (d > reach * 0.85) {
				desired = face * (real_t)((d > 6.0 || ut == b.ut_cav) ? run : walk);
				if (d < b.st_r + (ut == b.ut_cav ? b.st_r_cav : 0.0) && crowd_spread(i) &&
						!(ut == b.ut_cav && (double)vel[i].length() > b.cav_charge_speed)) {
					desired = crowd_steer(i, p, face, (d > 6.0 || ut == b.ut_cav) ? run : walk);
				}
				// 近戰兵帶投擲武器（狂戰士投擲斧）：GDScript 同一段
				const int tl = lo[i];
				if (b.tag_throw != 0 && (b.lr_tags(tl) & b.tag_throw) != 0 && !siege && !drawn && d >= b.k_throw_min &&
						d <= b.lr_range(tl) && (ut == b.ut_cav ? std::floor((double)engage_t[i] / b.K_CAV_THROW) : (double)engage_t[i]) < (double)b.lr_ammo(tl) && atk_cooldown[i] <= 0.0f && atk_hit_at[i] <= 0.0f) {
					atk_anim[i] = (float)b.lr_shot_anim(tl);
					atk_cooldown[i] = b._g_range(b.lr_shot_min(tl), b.lr_shot_max(tl));
					fire_arrow(i, p, tg, d, false);
				}
			} else {
				if (b.l_backoff[lo[i]] && d < (double)b.l_min_d[lo[i]]) {
					desired = -face * (real_t)walk * (real_t)0.6;
				} else if (drawn && tg >= 0 && b.l_backoff[lo[tg]] && d > (double)b.l_min_d[lo[tg]] * 0.8) {
					desired = face * (real_t)walk * (real_t)0.7;
				}
				if (ut == b.ut_cav && !b.is_ha(lo[i])) {
					engage_t[i] = (float)((double)engage_t[i] + delta);
					if (std::fmod((double)engage_t[i], b.K_CAV_THROW) > b.k_cav_melee_time) {
						engage_t[i] = (float)(std::floor((double)engage_t[i] / b.K_CAV_THROW) * b.K_CAV_THROW);
						disengage_t[i] = (float)b.k_cav_disengage;
						face = (-face).rotated(Vector3(0, 1, 0), b._g_range(-0.7, 0.7));
					}
				} else if (ut == b.ut_cav && !drawn && b.ha_v2) {
					// 騎射手被貼身：拔劍不用等放箭的冷卻（GDScript 同）
					atk_cooldown[i] = (float)mind((double)atk_cooldown[i], (double)b.l_cd_max[lo[i]]);
				}
				if (atk_cooldown[i] <= 0.0f && atk_hit_at[i] <= 0.0f) {
					atk_anim[i] = 0.45f;
					atk_hit_at[i] = (float)(drawn ? b.k_side_windup : 0.25);
					atk_cooldown[i] = b._g_range(b.l_cd_min[lo[i]], b.l_cd_max[lo[i]]);
					if (tslot(i) >= 0) {
						atk_cooldown[i] = (float)((double)atk_cooldown[i] * tr_cd[tslot(i)]);   // 主將熟練度
					}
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
				if (order == b.or_rout) {
					// 潰散：用自己兵種的跑步速度（× k_rout_speed）跑向集結點（地圖邊緣）
					if (d > 0.4) {
						desired = to / (real_t)maxd(d, 0.001) * (real_t)(run * b.k_rout_speed);
						face = to / (real_t)maxd(d, 0.001);
					}
				} else if (d > 0.4) {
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
		// 舉盾擋箭的步兵、盾牆：走慢一點
		if (guard) {
			real_t gk = guard[i].y;
			if (gk == (real_t)b.gd_arrow) {
				desired = desired.limit_length((real_t)(walk * b.k_guard_speed));
			} else if (gk == (real_t)b.gd_wall) {
				desired = desired.limit_length((real_t)(walk * b.k_sw_speed));
			}
		}
		desired_out[i] = desired;
		face_out[i] = face;
	}

	void step_arrow(int k, double delta, const Vector3 &g, bool pl_ok, const Vector3 &pl_center, double pl_r, int pl_team) {
		Vector3 v = a_vel[k] + g * (real_t)delta;
		Vector3 p0 = a_pos[k];
		Vector3 p = p0 + v * (real_t)delta;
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
		if (siege && blocks_arrow(p, v.x)) {
			// 插在城牆、女兒牆或城門上
			counters[8 + a_team[k]] += 1;
			int src = a_src[k];
			if (src >= 0 && src < cnt && ((double)p.x > b.sg_walk_x0 || (double)p.y - sg_base_y < b.sg_wall_h)) {
				arc_blocked[src] = (uint8_t)std::min((int)arc_blocked[src] + 1, 255);
			}
			a_state[k] = 2;
			a_life[k] = (float)b.k_arrow_stuck;
			ev(2, 0, 0, p);
			return;
		}
		if (siege && belfry_blocks(p)) {
			counters[8 + a_team[k]] += 1;
			a_state[k] = 2;
			a_life[k] = (float)b.k_arrow_stuck;
			ev(2, 0, 0, p);
			return;
		}
		if (siege && ram_roof_blocks(p0, p)) {
			// 插在攻城槌頂棚或車身上（2026-12-22）
			counters[8 + a_team[k]] += 1;
			a_state[k] = 2;
			a_life[k] = (float)b.k_arrow_stuck;
			ev(2, 0, 0, p);
			return;
		}
		if ((double)p.y - ground > (siege ? b.sg_wall_h + 3.0 : 3.0)) {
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
			// 盾擋箭（士兵和玩家射的箭同一套）
			double cover = 1.0;
			if (siege && lvl[hit] == 1 && (double)pos[hit].x < b.sg_wall_x1) {
				cover = b.k_wall_arrow_mult;
			}
			Vector3 gh = guard ? guard[hit] : Vector3();
			double sm = 1.0;
			if (gh.y > 0.0f && atk_anim[hit] <= 0.0f && b.l_g_arrow[lo[hit]] < 1.0f && shp(hit) != 0.0f &&
					(double)Vector3(gh.x, 0, gh.z).dot(-flat) > b.k_guard_cos) {
				sm = (double)b.l_g_arrow[lo[hit]] * (gh.y == (real_t)b.gd_wall ? BattleSim::wall_mult(b.k_sw_arrow, b.wall_str(hit)) : 1.0);
			} else if (b.l_arrow[lo[hit]] < 1.0f && shp(hit) != 0.0f && (double)facing[hit].dot(-flat) > 0.3) {
				sm = (double)b.l_arrow[lo[hit]];
			}
			// 盾不算耐久：照舊乘箭傷倍率。算耐久：擋下機率 = 1 − 倍率，擋下的箭只扣盾的耐久（GDScript 同一套）
			bool shield_block = false;
			if (shp(hit) < 0.0f) {
				cover *= sm;
			} else if (sm < 1.0) {
				shield_block = (double)b._g_randf() >= sm;
			}
			if (shield_block) {
				counters[12 + team[hit]] += 1;
				double bd = a_dmg[k] > 0.0f ? (double)a_dmg[k] : (double)b._g_range(b.k_arrow_dmg_min, b.k_arrow_dmg_max) * (double)a_mult[k];
				shield_hit(hit, bd * cover, proj_shield(k), 0.0, b.br_none, flat, a_dmg[k] > 0.0f ? b.src_player : b.src_arrow);
				if (a_dmg[k] <= 0.0f) {
					counters[4 + tm] += 1;
					if (a_src[k] >= 0 && a_src[k] < cnt) {
						arc_blocked[a_src[k]] = 0;
					}
					if (!siege) {
						ev(9, hit, 0, flat);
					}
				}
			} else if (a_dmg[k] > 0.0f) {
				double pdmg = (double)a_dmg[k] * cover;
				double ppm = 1.0;
				if (a_mult[k] > 1.0f) {
					ppm = crit_mult(hit);   // 玩家的箭射出時就擲好爆擊
					pdmg *= ppm;
					counters[18 + tm] += 1;
				}
				bool killed = apply_damage(hit, pdmg, flat * (real_t)0.35, b.src_player, ppm);
				if (pl_exists) {
					const bool crit = ppm != 1.0;
					ev(5, crit ? pdmg * (b.l_armor.empty() ? 1.0 : (double)b.l_armor[lo[hit]]) : pdmg, (killed ? 1 : 0) + (crit ? 2 : 0), p);
				}
			} else {
				counters[4 + tm] += 1;
				if (a_src[k] >= 0 && a_src[k] < cnt) {
					arc_blocked[a_src[k]] = 0;
				}
				double apm = pierce_mult(k, hit);
				double pc = proj_crit(k);
				if (pc > 0.0 && (double)b._g_randf() < pc) {
					apm = crit_mult(hit);
					counters[18 + tm] += 1;
				}
				double adm = (double)b._g_range(b.k_arrow_dmg_min, b.k_arrow_dmg_max) * (double)a_mult[k] * cover * apm;
				if (tslot(a_src[k]) >= 0) {
					adm *= tr_adm[tslot(a_src[k])];   // 主將弓術
				}
				bool akill = apply_damage(hit, adm, flat * (real_t)0.25, b.src_arrow, apm);
				if (akill) {
					counters[6 + tm] += 1;
				}
				if (tracked(a_src[k])) {
					ev(13, a_src[k], hit, Vector3((real_t)adm, akill ? 1 : 0, 1));   // 主將的箭射中
				}
				if (!siege) {
					ev(9, hit, 0, flat);   // 小隊被箭射中 → GDScript 段末讓持盾的人舉盾
				}
			}
			a_state[k] = 0;
			ev(2, 1, 0, p);
			return;
		}
		if (pl_ok && tm != pl_team && (double)p.distance_to(pl_center) < pl_r) {
			double ad = b.k_arrow_dmg_player * (double)a_mult[k];
			double pc = proj_crit(k);
			if (pc > 0.0 && (double)b._g_randf() < pc) {
				ad *= b.k_crit_mult_lord;
				counters[18 + tm] += 1;
			}
			ev(4, ad, 0, p - v.normalized());
			a_state[k] = 0;
			ev(2, 1, 0, p);
		}
	}
};

} // namespace godot

namespace godot {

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
	PackedInt32Array lo;
	PackedInt32Array cell_head, cell_next, sq_head, sq_next;
	PackedFloat32Array rad;
	PackedByteArray arc_blocked;
	PackedByteArray lvl;
	PackedVector3Array push_s;
	PackedVector3Array guard;
	PackedByteArray side_out;
	PackedFloat32Array horse_hp;
	PackedFloat32Array shield_hp;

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
		lvl = s[29];
		push_s = s[30];
		if (s.size() > 31) {
			guard = s[31];
		}
		if (s.size() > 32) {
			side_out = s[32];
		}
		if (s.size() > 33) {
			horse_hp = s[33];
		}
		if (s.size() > 34) {
			shield_hp = s[34];
		}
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
		r.lvl = lvl.ptrw();
		r.guard = guard.size() == pos.size() ? guard.ptr() : nullptr;
		r.side_out = side_out.size() == pos.size() ? side_out.ptrw() : nullptr;
		r.horse_hp = horse_hp.size() == pos.size() ? horse_hp.ptrw() : nullptr;
		r.shield_hp = shield_hp.size() == pos.size() ? shield_hp.ptrw() : nullptr;
	}

	// 攻城戰：同一段裡也做移動，朝向與推擠要可寫
	void bind_move(DecideRun &r) {
		r.facing_w = facing.ptrw();
		r.facing = r.facing_w;
		r.push_s = push_s.ptrw();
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
		o.push_back(facing);
		o.push_back(push_s);
		o.push_back(lvl);
		o.push_back(side_out);
		o.push_back(horse_hp);
		o.push_back(shield_hp);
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

// 計數：[近戰擊殺 ×2, 放箭 ×2, 箭命中 ×2, 箭擊殺 ×2, c8, c9, 箭插在城牆上 ×2]
inline PackedInt32Array bsrun_counters(const DecideRun &r, int c8, int c9) {
	PackedInt32Array counters;
	counters.resize(22);
	for (int k = 0; k < 8; k++) {
		counters[k] = r.counters[k];
	}
	counters[8] = c8;
	counters[9] = c9;
	counters[10] = r.counters[8];
	counters[11] = r.counters[9];
	counters[12] = r.counters[10];
	counters[13] = r.counters[11];
	counters[14] = r.counters[12];
	counters[15] = r.counters[13];
	for (int k = 16; k < 22; k++) {
		counters[k] = r.counters[k - 2];
	}
	return counters;
}

} // namespace godot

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

#include "battle_sim_run.h"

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
	if (p_consts.size() < 52 || p_units.size() < 4 || p_loadout.size() < 18) {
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
	fm_shieldwall = (int)c[43];
	k_guard_cos = c[44];
	k_guard_speed = c[45];
	k_sw_speed = c[46];
	k_sw_arrow = c[47];
	k_sw_block_add = c[48];
	gd_arrow = (int)c[49];
	gd_wall = (int)c[50];
	k_sw_spacing = c[51];
	// 士氣（潰散）：舊的 GDScript 沒傳就當沒有這個命令
	or_rout = p_consts.size() > 53 ? (int)c[52] : -1;
	k_rout_speed = p_consts.size() > 53 ? c[53] : 1.0;
	if (p_consts.size() > 57) {
		k_side_draw = c[54];
		k_side_sheathe = c[55];
		k_side_sheathe_cav = c[56];
		k_side_switch = c[57];
	}
	if (p_consts.size() > 62) {
		k_horse_melee = c[58];
		k_horse_arrow = c[59];
		k_horse_charge = c[60];
		k_horse_knockdown = c[61];
		src_charge_dc = (int)c[62];
	}
	if (p_consts.size() > 64) {
		k_horse_fall = c[63];
		k_horse_fall_speed = c[64];
	}
	k_mounted_rider = p_consts.size() > 65 ? c[65] : 1.0;
	if (p_consts.size() > 68) {
		k_stepback_leash = c[66];
		k_side_windup = c[67];
		k_side_recover = c[68];
	}
	if (p_consts.size() > 80) {
		k_armor_pref_base = c[79];
		tag_anti_armor = (int)c[80];
	}
	if (p_consts.size() > 82) {
		k_throw_min = c[81];
		tag_throw = (int)c[82];
	}
	if (p_consts.size() > 84) {
		tag_javelin = (int)c[83];
		k_jav_range = c[84];
	}
	if (p_consts.size() > 90) {
		tag_horse_archer = (int)c[85];
		k_ha_kite_foot = c[86];
		k_ha_kite_cav = c[87];
		k_ha_flee = c[88];
		k_ha_edge = c[89];
		k_ha_shot_h = c[90];
		k_ha_flee_angle = p_consts.size() > 91 ? c[91] : 0.0;
		ha_v2 = p_consts.size() > 99;
		if (ha_v2) {
			k_ha_orbit_dist = c[92];
			k_ha_orbit_speed = c[93];
			k_ha_orbit_pull = c[94];
			k_ha_orbit_turn = c[95];
			// c[96] 保留（以前的 HA_OUTRUN，跑不掉就迎上去，2026-12-18 Leo 改回一律拉打）
			k_ha_shielded_pen = c[97];
			k_ha_full_hp = c[98];
			k_ha_wounded_min = c[99];
		}
		k_ha_move_ref = p_consts.size() > 100 ? c[100] : 9.5;   // 騎射：邊跑邊射散布的參考速度（2026-12-23）
	} else {
		tag_horse_archer = 0;
	}
	k_near_r = p_consts.size() > 102 ? c[101] : 0.0;
	k_near_cav_slow = p_consts.size() > 102 ? c[102] : 0.0;
	k_crit_mult = p_consts.size() > 104 ? c[103] : 2.5;
	k_crit_mult_lord = p_consts.size() > 104 ? c[104] : 1.5;
	if (p_consts.size() > 78) {
		k_arrow_shield_dmg = c[69];
		br_none = (int)c[70];
		for (int q = 0; q < 4; q++) {
			k_break_stun[q] = c[71 + q];
			k_break_knock[q] = c[75 + q];
		}
	}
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
	l_g_arrow = to_vec<float>(p_loadout[15]);
	l_g_block = to_vec<float>(p_loadout[16]);
	l_g_charge = to_vec<float>(p_loadout[17]);
	l_armor = p_loadout.size() > 18 ? to_vec<float>(p_loadout[18]) : std::vector<float>();
	l_side = p_loadout.size() > 19 ? to_vec<uint8_t>(p_loadout[19]) : std::vector<uint8_t>();
	l_horse_armor = p_loadout.size() > 20 ? to_vec<float>(p_loadout[20]) : std::vector<float>();
	l_shield_dmg = p_loadout.size() > 23 ? to_vec<float>(p_loadout[21]) : std::vector<float>();
	l_break_dmg = p_loadout.size() > 23 ? to_vec<float>(p_loadout[22]) : std::vector<float>();
	l_break_react = p_loadout.size() > 23 ? to_vec<int>(p_loadout[23]) : std::vector<int>();
	if (p_loadout.size() > 35) {
		l_range = to_vec<double>(p_loadout[24]);
		l_shot_min = to_vec<double>(p_loadout[25]);
		l_shot_max = to_vec<double>(p_loadout[26]);
		l_shot_anim = to_vec<double>(p_loadout[27]);
		l_pdmg = to_vec<double>(p_loadout[28]);
		l_pierce = to_vec<double>(p_loadout[29]);
		l_spread = to_vec<double>(p_loadout[30]);
		l_ammo = to_vec<int>(p_loadout[31]);
		l_spent = to_vec<int>(p_loadout[32]);
		l_pshield = to_vec<double>(p_loadout[33]);
		l_spd = to_vec<double>(p_loadout[34]);
		l_tags = to_vec<int>(p_loadout[35]);
	} else {
		l_range.clear(); l_shot_min.clear(); l_shot_max.clear(); l_shot_anim.clear(); l_pdmg.clear(); l_pierce.clear();
		l_spread.clear(); l_ammo.clear(); l_spent.clear(); l_pshield.clear(); l_spd.clear(); l_tags.clear();
	}
	if (p_loadout.size() > 38) {
		l_mpierce = to_vec<double>(p_loadout[36]);
		l_vs_charge = to_vec<double>(p_loadout[37]);
		l_charge_stop = to_vec<double>(p_loadout[38]);
	} else {
		l_mpierce.clear(); l_vs_charge.clear(); l_charge_stop.clear();
	}
	if (p_loadout.size() > 39) {
		l_cav_pierce = to_vec<double>(p_loadout[39]);
	} else {
		l_cav_pierce.clear();
	}
	if (p_loadout.size() > 40) {
		l_move_spread = to_vec<double>(p_loadout[40]);
	} else {
		l_move_spread.clear();
	}
	if (p_loadout.size() > 42) {
		l_crit = to_vec<double>(p_loadout[41]);
		l_pcrit = to_vec<double>(p_loadout[42]);
	} else {
		l_crit.clear(); l_pcrit.clear();
	}
	dc_ready = mv_ready && u_walk_d.size() >= 4 && !l_reach.empty();
}

// ---------------------------------------------------------------------------
// 一次呼叫期間用到的陣列與玩家資訊
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// 陣列的接法：soa / sqa / arr 的順序見 battle_sim.h
// ---------------------------------------------------------------------------
Array BattleSim::decide_pass(const Array &p_soa, const Array &p_sqa, const Array &p_arrows, const PackedVector3Array &p_desired,
		const PackedVector3Array &p_face, const PackedFloat64Array &p_params, int64_t p_rng_state) {
	Array out;
	if (!dc_ready || p_soa.size() < 31 || p_sqa.size() < 11 || p_arrows.size() < 8 || p_params.size() < 20) {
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
	if (p_params.size() >= 22) {
		r.track0 = (int)pr[20];
		r.track1 = (int)pr[21];
	}
	if (p_params.size() >= 30) {
		for (int t = 0; t < 2; t++) {
			r.tr_cd[t] = pr[22 + t];
			r.tr_scd[t] = pr[24 + t];
			r.tr_dmg[t] = pr[26 + t];
			r.tr_adm[t] = pr[28 + t];
		}
	}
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

	PackedInt32Array counters = bsrun_counters(r, r.think_calls, r.player_att_n);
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
	if (!dc_ready || p_soa.size() < 31 || p_arrows.size() < 8 || p_params.size() < 13) {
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
	if (p_params.size() >= 16 && pr[13] != 0.0) {
		r.siege = true;
		r.sg_base_y = pr[14];
		r.sg_gate_broken = pr[15] != 0.0;
	}
	if (p_params.size() >= 18) {
		r.track0 = (int)pr[16];
		r.track1 = (int)pr[17];
	}
	if (p_params.size() >= 20) {
		r.tr_adm[0] = pr[18];
		r.tr_adm[1] = pr[19];
	}
	if (p_params.size() >= 23) {
		r.sg_ram_pos = Vector3((real_t)pr[20], (real_t)pr[21], (real_t)pr[22]);   // 攻城槌位置（頂棚擋箭）
		for (int k = 0; k < (int)sg_ladder_z.size() && k < DecideRun::SG_MAX_LADDERS && 23 + k < (int)p_params.size(); k++) {
			r.sg_lad_x[k] = pr[23 + k];   // 攻城塔擋箭
		}
		const int nl = (int)sg_ladder_z.size();
		if (nl <= DecideRun::SG_MAX_LADDERS && (int)p_params.size() >= 26 + nl * 2) {
			for (int k = 0; k < nl; k++) {
				r.sg_lad_up[k] = pr[23 + nl + k] != 0.0;
			}
			r.sg_attacker = (int)pr[23 + nl * 2];   // 梯口的守軍沒有城垛掩護（at_ladder_mouth）
			r.sg_arc_focus = pr[24 + nl * 2];
			r.sg_mouth = pr[25 + nl * 2];
			if ((int)p_params.size() >= 27 + nl * 2) {
				r.sg_mouth_cover = pr[26 + nl * 2];
			}
		}
	}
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
	PackedInt32Array counters = bsrun_counters(r, in_flight, 0);
	out.push_back(s.changed());
	out.push_back(alive);
	out.push_back(a.all());
	out.push_back(r.events);
	out.push_back(counters);
	out.push_back((int64_t)g_state);
	return out;
}

// 戰場運算引擎（C++ 核心）。一場戰鬥一個實例，由 GDScript 的 BattleManager 建立與持有。
//
// 設計原則（見 README「C++ 戰場運算引擎」）：
// - 遊戲規則、數值、指揮、玩家操作都留在 GDScript；這裡只做「每個士兵都要算一次」的重複運算。
// - 跨語言一律批次：一次呼叫處理全部士兵，陣列整塊傳進來（Packed 陣列是參照計數，傳遞不複製資料）。
// - 不在呼叫之間保留 GDScript 陣列的參照（否則 GDScript 下次寫入時會觸發整塊複製）。
// - 數值與常數由 GDScript 在開戰時傳進來，不寫死在這裡。
//
// 目前進度：
// - 第 1 步：士兵畫面資料（MultiMesh 緩衝區、腳下陰影、箭矢）。
// - 第 2 步：野戰的空間網格、推擠、騎兵衝撞判定、轉向、速度與位置（battle_sim_move.cpp）。
// - 第 3 步：野戰的個人決策（找敵）、行動決定、出手與傷害、放箭、箭矢飛行與命中（battle_sim_decide.cpp）。
// - 第 4 步：攻城戰的決策、出手、移動與跨層（雲梯、坡道、城門），攻城箭矢（battle_sim_siege.cpp）。
//   士兵陣列目前仍由 GDScript 持有，每步整塊傳進來、整塊傳回去（見 README「第 2 步」的說明）。
#pragma once

#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/variant/packed_byte_array.hpp>
#include <godot_cpp/variant/packed_color_array.hpp>
#include <godot_cpp/variant/packed_float32_array.hpp>
#include <godot_cpp/variant/packed_float64_array.hpp>
#include <godot_cpp/variant/packed_int32_array.hpp>
#include <godot_cpp/variant/packed_vector3_array.hpp>
#include <godot_cpp/variant/rid.hpp>
#include <godot_cpp/variant/typed_array.hpp>
#include <godot_cpp/variant/array.hpp>
#include <godot_cpp/variant/vector3.hpp>

#include <cstdint>
#include <vector>

namespace godot {

struct DecideRun;

class BattleSim : public RefCounted {
	GDCLASS(BattleSim, RefCounted)
	friend struct DecideRun;

public:
	// 動作表：每種武器配置一列，ANIM_STRIDE 個數字
	// [0] 1 = 預渲染圖集、0 = 佔位圖；[1] 佔位圖是否為騎兵（走路換幀較快）；[2] 1 = 有舉盾圖（帶盾的預渲染配置）
	// 之後 9 個動作各 4 個數字（起始列、幀數、每秒幀數、是否循環）：idle、walk、run、attack、walk_attack、death、
	// guard、guard_walk、guard_run（舉盾：畫士兵原本的盾舉在身前）
	// [39]（2026-12-13）出手動作秒數（攻擊進度 = 1 − atk_anim ÷ 這個；弓 0.6、近戰 0.45、弩含上弦比較長）
	// [40..43]（2026-12-24）騎兵邊跑邊出手的馬腳：奔馳幀數、fps、小跑幀數、fps（奔馳幀數 0 = 沒有）；見 soldier_art.gd 的 legs
	enum { ANIM_HEAD = 3, ANIM_STRIDE = 44, ACT_IDLE = 0, ACT_WALK, ACT_RUN, ACT_ATTACK, ACT_WALK_ATTACK, ACT_DEATH,
		ACT_GUARD, ACT_GUARD_WALK, ACT_GUARD_RUN };
	// 每個士兵在 MultiMesh 緩衝區佔的浮點數：12（transform）+ 4（color）+ 4（custom）
	enum { STRIDE = 20, SHADOW_STRIDE = 12, ARROW_STRIDE = 12 };

private:
	// ---- 獨立亂數（PCG32）：固定演算法，相同種子、相同呼叫順序 → 相同結果，與 GDScript 的亂數無關 ----
	uint64_t rng_state = 0x853c49e6748fea9bULL;
	uint64_t rng_inc = 0xda3e39cb94b95bdbULL;
	uint32_t _rng_next();

	// ---- 畫面資料 ----
	int n = 0;
	int max_arrows = 0;
	std::vector<RID> mm_rids;                 // 每種武器配置一個 MultiMesh（沒用到的是無效 RID）
	std::vector<PackedFloat32Array> bufs;     // 每種武器配置的實例資料
	PackedFloat32Array shadow_buf;
	PackedFloat32Array arrow_buf;
	RID shadow_rid;
	RID arrow_rid;
	std::vector<int> kind;                    // 士兵 i 的武器配置
	std::vector<int32_t> off;                 // 士兵 i 在該配置緩衝區的起點
	std::vector<uint8_t> gone;                // 1 = 屍體已消失，之後跳過
	std::vector<uint8_t> culled;              // 1 = 在鏡頭後方、已隱藏
	std::vector<float> phase;                 // 走路步伐相位
	std::vector<double> anim;                 // 動作表（見 ANIM_STRIDE）
	double last_now = 0.0;
	// 常數（由 GDScript 傳入）：狀態 MOVE、DEAD，兵種 ARCHER、CAVALRY，佔位圖的列 IDLE、WALK、ATTACK、DEAD
	int st_move = 1, st_dead = 3, ut_archer = 1, ut_cavalry = 2;
	int row_idle = 0, row_walk = 1, row_attack = 2, row_dead = 3;

	int _row(int lo, int act, double t, double progress) const;
	void _hide(int i);

	// ---- 移動與推擠（第 2 步）：開戰時由 move_setup 傳入 ----
	bool mv_ready = false;
	std::vector<double> l_charge;             // 每種武器配置的衝撞傷害倍率
	std::vector<double> u_run;                // 每個兵種的跑步速度
	double cav_charge_speed = 6.0, cav_turn_slow = 3.2, cav_turn_fast = 1.6, cav_push_scale = 0.35;
	int max_contacts = 8, ut_cav_mv = 2, st_idle = 0, st_move_mv = 1, st_engage = 2, st_dead_mv = 3;
	double map_margin = 4.0;
	// 舉盾（擋騎兵衝撞）：move_setup 常數 [11..14]，後面接每種武器配置的 guard_charge
	double mv_guard_cos = 0.5, mv_brace_slow = 0.4, mv_sw_charge = 0.6;
	int mv_gd_wall = 3;
	std::vector<double> mv_l_g_charge;
	// 長槍截停（GDScript 的 SET_SPEAR_*、UnitDefs 的 set_spear／set_slow）：沒傳＝全 0＝不截停
	// 近戰分散的推擠、騎兵橫移修正（GDScript CROWD_HOLD、CAV_SIDE_PUSH、CAV_PUSH_TURN、CAV_SIDE_MAX；沒傳就關掉）
	bool mv_cr_on = false;
	double mv_hold = 1.0, mv_hold_speed = 0.4, mv_side_push = 1.0, mv_cav_gap = 0.0, mv_push_turn = 0.0, mv_side_max = 0.0;
	double mv_set_per_speed = 0.0, mv_set_wall = 0.0, mv_set_cos = 1.0, mv_set_max_reach = 0.0;
	std::vector<double> mv_l_set, mv_l_set_reach, mv_l_set_base, mv_l_set_slow;
	// 地形（和 BattleTerrain 同一套高度表與規則）
	std::vector<float> heights;
	int samples = 0;
	double cell = 1.0, half = 80.0, uphill = 1.1, downhill = 0.35, ground_speed = 1.0, water_level = 0.0;
	bool has_water = false;
	// 岩石：和 BattleTerrain._ob_grid 一樣的 8 公尺格子
	double ob_cell = 8.0;
	int ob_w = 0;
	std::vector<std::vector<Vector3>> ob_grid;
	// 網格重建的結果（GDScript 取回去給找敵、箭矢等用）
	double _height(double x, double z) const;
	// 騎兵地形（terrain 第 10～12 個數字）：騎兵規則開關（野戰 1、攻城戰 0；也管實心樹、衝鋒動能）、上坡 坡度² 係數、雪地倍率
	bool cav_rules = false;
	double cav_uphill_quad = 2.0, cav_ground_speed = 1.0;
	double _move_factor(double x, double z, double dx, double dz, bool cav = false) const;
	// 衝鋒動能（terrain 第 13～21 個數字，GDScript 的 MOM_*）
	double mom_gain = 0.5, mom_up_free = 0.12, mom_uphill = 6.0, mom_low_decay = 1.5, mom_turn_free = 0.5, mom_turn = 0.6,
			mom_hit = 0.4, mom_dmg_base = 0.8, mom_dmg_max = 1.25;
	double _mom_step(double m, double spd, double grade, double turn_w, double delta) const;
	double _mom_dmg_mult(double m) const { return mom_dmg_base + (mom_dmg_max - mom_dmg_base) * m; }

	// ---- 第 3 步：決策、出手、箭矢（battle_sim_decide.cpp）：開戰時由 decide_setup 傳入 ----
	// 戰鬥亂數：和 Godot RandomNumberGenerator 同一套 PCG32，state 每次呼叫由 GDScript 傳進來、算完傳回去
	static const uint64_t G_INC = (1442695040888963407ULL << 1u) | 1u;
	uint64_t g_state = 0;
	uint32_t _g_rand();
	float _g_randf();
	float _g_range(double p_from, double p_to);
	float _g_randfn(double p_mean, double p_dev);
	bool dc_ready = false;
	double k_search_radius = 30, k_engage_radius = 16, k_leash = 3.5, k_archer_range = 42, k_hg_range_max = 12,
		   k_hg_range_per_m = 1.5, k_archer_min_range = 6, k_point_blank = 2.2, k_close_cd_min = 3.6, k_close_cd_max = 4.8,
		   k_close_spread = 0.45, k_close_dmg = 0.6, k_refuge_range = 35, k_cav_melee_time = 4, k_cav_disengage = 2.2,
		   k_think_near = 0.15, k_think_far = 0.6, k_walk_speed = 3, k_run_speed = 4.2, k_arrow_speed = 24,
		   k_arrow_gravity = 12, k_hg_dmg_per_m = 0.04, k_arrow_dmg_min = 10, k_arrow_dmg_max = 15,
		   k_arrow_dmg_player = 8, k_arrow_stuck = 4;
	int k_max_attackers = 3, k_max_attackers_player = 4, k_max_arrows = 384;
	int ut_inf = 0, ut_arc = 1, ut_cav = 2, ut_sword = 3, or_move = 3, or_charge = 2, or_attack = 4;
	int fm_tight = 1, fm_loose = 2, fm_wedge = 3, st_dead_dc = 3, src_melee = 0, src_arrow = 1, src_player = 3;
	// 舉盾與盾牆（decide_setup 常數 [43..51]）
	int fm_shieldwall = 4, gd_arrow = 1, gd_wall = 3;
	double k_guard_cos = 0.5, k_guard_speed = 0.6, k_sw_speed = 0.5, k_sw_arrow = 0.5, k_sw_block_add = 0.15, k_sw_spacing = 0.62;
	// 士氣（decide_setup 常數 [52..53]）：潰散命令編號（-1 = 沒有）、潰散時的速度倍率（× 跑步速度）
	int or_rout = -1;
	double k_rout_speed = 1.0;
	// 士兵自主反應：弓兵換副武器（decide_setup 常數 [54..57]）：拔刀距離（步行敵人）、收刀距離（步行／騎兵）、換武器秒數
	double k_side_draw = 3.0, k_side_sheathe = 7.0, k_side_sheathe_cav = 3.5, k_side_switch = 0.6;
	// 馬匹獨立血量（decide_setup 常數 [58..62]）：近戰／箭／衝撞打在馬身上的機率、落馬倒地秒數、衝撞的死因編號。
	// 沒傳 = 全 0 = 一律打騎士（士兵陣列沒傳馬的血量時也一樣，和舊版逐值相同）
	double k_horse_melee = 0.0, k_horse_arrow = 0.0, k_horse_charge = 0.0, k_horse_knockdown = 1.5;
	double k_horse_fall = 0.0, k_horse_fall_speed = 0.0;
	// 弓兵近身自保（常數 [66..68]）：後退時離隊形位置的上限（< 0 = 不後退）、短刀蓄力秒數、短刀被打斷後冷卻上限。沒傳 = 舊版行為
	double k_stepback_leash = -1.0, k_side_windup = 0.25, k_side_recover = 1e9;
	double k_mounted_rider = 1.0;   // 騎在活馬上的騎士受到的傷害倍率（常數 [65]）   // 摔傷 = k_horse_fall + 速度 × k_horse_fall_speed（常數 [63..64]）
	int src_charge_dc = 2;
	// 馬受到的傷害倍率（1 − 馬鎧減傷）；loadout 第 20 個陣列，沒傳 = 全 1
	std::vector<float> l_horse_armor;
	// 盾牌耐久與破盾（常數 [69..78]、loadout 第 21～23 個陣列）：箭的破盾係數、「沒有反應」的編號、四種反應的硬直秒數與推開距離；
	// 每種配置的近戰破盾係數、破盾額外傷害係數、破盾反應。士兵陣列沒傳 shield_hp（或值是 -1）= 盾不算耐久（舊行為）
	double k_arrow_shield_dmg = 1.0;
	int br_none = 0;
	double k_break_stun[4] = { 0.0, 0.0, 0.0, 0.0 }, k_break_knock[4] = { 0.0, 0.0, 0.0, 0.0 };
	std::vector<float> l_shield_dmg, l_break_dmg;
	std::vector<int> l_break_react;
	std::vector<double> u_walk_d, u_run_d, u_spacing, u_height;
	std::vector<float> l_reach, l_dmg_min, l_dmg_max, l_cd_min, l_cd_max, l_cos_half, l_acc, l_block, l_arrow, l_min_d,
			l_close, l_knock, l_vs_cav, l_g_arrow, l_g_block, l_g_charge;
	// 盔甲：每種武器配置受到的傷害倍率（1 − armor_reduce）；decide_setup 的 loadout 第 18 個陣列，沒傳 = 全 1（舊行為）
	std::vector<float> l_armor;
	// 1 = 弓類主武器＋有副武器（近身會換副武器）；loadout 第 19 個陣列，沒傳 = 全 0（舊行為）
	std::vector<uint8_t> l_side;
	std::vector<int> l_max_t;
	// 遠程與速度（2026-12-13，弩、重弩、強弓、投矛、輕重馬；loadout 第 24～35 個陣列，沒傳 = 原本的弓、速度 1）：
	// 射程、放箭間隔、出手動作秒數、投射物傷害倍率、穿甲、散布、彈藥數、彈藥用完換的配置、投射物破盾係數、速度倍率、AI 標籤位元
	std::vector<double> l_range, l_shot_min, l_shot_max, l_shot_anim, l_pdmg, l_pierce, l_spread, l_pshield, l_spd;
	std::vector<int> l_ammo, l_spent, l_tags;
	double k_armor_pref_base = 0.35;   // 弩兵偏好重甲（常數 [79]）
	int tag_anti_armor = 1;
	double k_throw_min = 6.0;          // 近戰兵投擲武器最近距離（常數 [81]，GDScript THROW_MIN_RANGE）
	int tag_javelin = 0;               // 投矛兵標籤位元（常數 [83]）；0 = 舊版沒傳 → 照射程丟
	double k_jav_range = 18.0;         // 投矛兵投擲距離上限（常數 [84]，不吃高地射程）
	// 騎射（2026-12-17，常數 [85..91]，GDScript 的 Tag.HORSE_ARCHER、HA_*）：標籤位元 0 = 舊版沒傳 → 沒有騎射
	int tag_horse_archer = 0;
	double k_ha_kite_foot = 18.0, k_ha_kite_cav = 28.0, k_ha_flee = 2.2, k_ha_edge = 24.0, k_ha_shot_h = 2.3, k_ha_flee_angle = 0.6, k_ha_move_ref = 9.5;
	double k_near_r = 0.0, k_near_cav_slow = 0.0;   // 遠程兵近身威脅優先（GDScript NEAR_THREAT、NEAR_CAV_SLOW；0 = 關掉）
	// 騎射加強（2026-12-18，常數 [92..99]，GDScript HA_ORBIT_*、HA_SHIELDED_PEN、HA_FULL_HP、HA_WOUNDED_MIN）：
	// 繞圈邊騎邊射、回身射、挑盾沒對著自己／受傷的人射、貼身拔劍不等放箭冷卻。[96] 保留不用。沒傳（舊版）= 停下放箭的舊行為
	bool ha_v2 = false;
	double k_ha_orbit_dist = 0.75, k_ha_orbit_speed = 0.8, k_ha_orbit_pull = 10.0, k_ha_orbit_turn = 0.7,
			k_ha_shielded_pen = 4.0, k_ha_full_hp = 100.0, k_ha_wounded_min = 0.3;
	inline bool is_ha(int l) const { return tag_horse_archer != 0 && (lr_tags(l) & tag_horse_archer) != 0; }
	static constexpr double K_CAV_THROW = 100.0;   // 騎兵丟出的把數記在 engage_t 的百位以上（GDScript CAV_THROW_UNIT，兩邊要一起改）
	int tag_throw = 0;                 // 配置帶投擲武器的標籤位元（常數 [82]）；0 = 舊版沒傳 → 不丟
	inline double lr_range(int l) const { return l_range.empty() ? k_archer_range : l_range[l]; }
	inline double lr_shot_min(int l) const { return l_shot_min.empty() ? 2.4 : l_shot_min[l]; }
	inline double lr_shot_max(int l) const { return l_shot_max.empty() ? 3.2 : l_shot_max[l]; }
	inline double lr_shot_anim(int l) const { return l_shot_anim.empty() ? 0.6 : l_shot_anim[l]; }
	inline double lr_pdmg(int l) const { return l_pdmg.empty() ? 1.0 : l_pdmg[l]; }
	inline double lr_pierce(int l) const { return l_pierce.empty() ? 0.0 : l_pierce[l]; }
	inline double lr_spread(int l) const { return l_spread.empty() ? 0.035 : l_spread[l]; }
	inline double lr_pshield(int l) const { return l_pshield.empty() ? k_arrow_shield_dmg : l_pshield[l]; }
	inline double lr_spd(int l) const { return l_spd.empty() ? 1.0 : l_spd[l]; }
	inline int lr_ammo(int l) const { return l_ammo.empty() ? 0 : l_ammo[l]; }
	inline int lr_spent(int l) const { return l_spent.empty() ? -1 : l_spent[l]; }
	inline int lr_tags(int l) const { return l_tags.empty() ? 0 : l_tags[l]; }
	// 雙手武器重新定位（2026-12-14，loadout 第 36～38 個陣列，沒傳 = 沒有效果）：近戰破甲、砍中正朝自己衝鋒的騎兵的傷害倍率與馬速剩多少
	std::vector<double> l_mpierce, l_vs_charge, l_charge_stop, l_cav_pierce;   // l_cav_pierce：loadout 第 39 個陣列
	std::vector<double> l_move_spread;   // 騎射：全速時多出來的散布比例（loadout 第 40 個陣列，2026-12-23）
	// 穿隙爆擊（2026-12-24，loadout 第 41、42 個陣列，沒傳 = 沒有）：近戰、投射物的爆擊率；倍率是常數 [103]、[104]
	std::vector<double> l_crit, l_pcrit;
	// 近戰分散（GDScript CROWD_*、STEER_*；常數 [105] 起，沒傳就關掉 = 舊行為）
	bool cr_on = false;
	double cr_cap = 3.0, cr_cap_cav = 2.0, cr_step = 0.5, cr_keep = 1.0;
	double st_r = 6.0, st_r_cav = 3.0, st_look = 1.1, st_look_cav = 2.4, st_wait = 0.6;
	double st_dirs[5][3] = {};
	double k_crit_mult = 2.5, k_crit_mult_lord = 1.5;
	inline double lr_crit(int l) const { return l_crit.empty() ? 0.0 : l_crit[l]; }
	inline double lr_pcrit(int l) const { return l_pcrit.empty() ? 0.0 : l_pcrit[l]; }
	inline double lr_mpierce(int l) const { return l_mpierce.empty() ? 0.0 : l_mpierce[l]; }
	inline double lr_vs_charge(int l) const { return l_vs_charge.empty() ? 1.0 : l_vs_charge[l]; }
	inline double lr_charge_stop(int l) const { return l_charge_stop.empty() ? 1.0 : l_charge_stop[l]; }
	inline double lr_cav_pierce(int l) const { return l_cav_pierce.empty() ? 0.0 : l_cav_pierce[l]; }
	inline double lr_move_spread(int l) const { return l_move_spread.empty() ? 0.0 : l_move_spread[l]; }

	// ---- 陣型完整性（set_formation，GDScript 的 BattleFormation 每 0.25 秒算一次後傳進來）----
	// form_str[i]：盾牆步兵 = 盾牆強度（0～1，乘在盾牆加成上）；楔形騎兵 = 楔形強度（0～1）；其他人不用。
	// 沒傳（空陣列）= 盾牆照舊全額、沒有楔形加成（和沒有陣型完整性的版本逐值相同）
	std::vector<float> form_str;
	double k_wedge_dmg = 0.0, k_wedge_keep = 0.6;
	inline double wall_str(int i) const { return i < (int)form_str.size() ? (double)form_str[i] : 1.0; }
	inline double wedge_str(int i) const { return i < (int)form_str.size() ? (double)form_str[i] : 0.0; }
	// ---- 緊密／鬆散（set_density）：form_dense[i] = +強度（緊密小隊）／−強度（鬆散小隊）／0；GDScript 的 BattleFormation.density_mults 同一套 ----
	std::vector<float> form_dense;
	double k_tight_charge = 0.0, k_tight_knock = 0.0, k_tight_slow = 0.0, k_loose_charge = 0.0, k_loose_fast = 0.0;
	inline double dense_of(int i) const { return i < (int)form_dense.size() ? (double)form_dense[i] : 0.0; }
	// 被衝撞的倍率：m[0] 傷害、m[1] 擊退、m[2] 撞人後馬速
	inline void density_mults(double d, double *m) const {
		if (d > 0.0) {
			m[0] = 1.0 - k_tight_charge * d; m[1] = 1.0 - k_tight_knock * d; m[2] = 1.0 - k_tight_slow * d;
		} else if (d < 0.0) {
			m[0] = 1.0 - k_loose_charge * d; m[1] = 1.0; m[2] = 1.0 - k_loose_fast * d;
		} else {
			m[0] = 1.0; m[1] = 1.0; m[2] = 1.0;
		}
	}
	// 盾牆加成依強度縮放：1 + (倍率 − 1) × 強度；強度 1 時直接用原倍率（和舊版逐值相同）
	static inline double wall_mult(double k, double s) { return s >= 1.0 ? k : 1.0 + (k - 1.0) * s; }
	// 另外要記事件 13 的士兵（玩家的夥伴）：開戰時傳編號，沒傳就只有兩方主將
	std::vector<uint8_t> watch;
	void watch_setup(const PackedInt32Array &p_ids);
	void set_formation(const PackedFloat32Array &p_strength, const PackedFloat64Array &p_consts);
	void set_density(const PackedFloat32Array &p_dense, const PackedFloat64Array &p_consts);
	std::vector<uint8_t> l_backoff;

	// ---- 第 4 步：攻城戰（battle_sim_siege.cpp）：開戰時由 siege_setup 傳入（SiegeMap 與 BattleManager 的常數）----
	bool sg_ready = false;
	double sg_wall_x0 = 8, sg_wall_x1 = 12, sg_walk_x0 = 8.7, sg_wall_h = 6.5, sg_parapet_h = 1.15, sg_gate_half = 2.5,
		   sg_gate_tunnel_h = 4.9, sg_ladder_run = 3.4, sg_ladder_half = 0.7, sg_ladder_speed = 1.0, sg_ramp_run = 9.0,
		   sg_ramp_half = 1.5, sg_bastion_x0 = 5.4, sg_bastion_x1 = 8.0, sg_bastion_z0 = 3.0, sg_bastion_z1 = 6.6,
		   sg_ram_len = 4.4, sg_ram_half_w = 0.8;
	double sg_gate_z = 0.0, sg_inner_x = 30.0, sg_inner_half = 20.0; bool sg_nav_fix = false; int role_yard = -1;    // 城門中線、攻方進城後的目標（SiegeLayout）
	std::vector<double> sg_ladder_z, sg_ramp_z;
	// 攻城塔（2026-12-25）：consts[47..51] = 塔身前後長度的一半、半寬、塔頂比牆頂高多少、上塔速度、前後間距，consts[58..] 每道雲梯一格（1 = 這一道是攻城塔）
	double sg_bel_hl = 1.6, sg_bel_hw = 1.5, sg_bel_top = 2.4, sg_bel_climb = 2.0, sg_bel_gap = 0.6;
	bool sg_belfry[8] = {};
	// 護城河（2026-12-25）：consts[52..57] = 兩岸的 x（相等 = 沒有）、橋的半寬、填平處的半寬、等待的人離岸多遠、離岸多近開始繞
	double sg_moat_x0 = 0.0, sg_moat_x1 = 0.0, sg_moat_bridge = 2.9, sg_moat_fill = 2.2, sg_moat_wait = 2.2, sg_moat_look = 2.0;
	double k_fall_vx = 1.5, k_fall_vy = 0.9, k_fall_g = 14.0;
	// 城門塔樓頂與樓梯（2026-12-16）：consts[31..35]，舊版沒傳就用預設值
	double sg_tower_h = 2.6, sg_tower_x0 = 5.9, sg_tower_x1 = 10.2, sg_stair_run = 4.2, sg_stair_z1 = 10.8;
	// 攻城槌頂棚擋箭（2026-12-22）：consts[36..38] = 屋簷半寬（0 = 不擋）、屋脊高、屋簷高
	double sg_roof_eave = 0.0, sg_roof_ridge = 2.9, sg_roof_eave_y = 2.1;
	// 城垛擋近戰＋梯口矮牆（2026-12-22）：consts[39..41] = 開關、矮牆高、出手胸口高
	bool sg_crenel = false;
	double sg_sill_h = 0.55, sg_strike_h = 1.2;
	double k_ladder_deal_mult = 0.8, k_wall_arrow_mult = 0.5, k_ladder_gap = 0.9, k_trample_speed = 0.0;
	int role_normal = 0, role_ram = 1, src_charge = 2;
	int zn_out = 0, zn_in = 1, zn_wall = 2, zn_ladder = 3;

protected:
	static void _bind_methods();

public:
	String version() const;

	// 亂數
	void seed_rng(int64_t p_seed);
	double randf();
	int64_t randi_range(int64_t from, int64_t to);

	// 跨語言批次傳遞的量測：讀入一整塊位置陣列、回傳一整塊結果（第 0.5 步驗證用）
	PackedFloat32Array bench_roundtrip(const PackedVector3Array &p_pos);

	// 畫面：開戰（或士兵數改變）時呼叫一次
	void render_setup(const PackedInt32Array &p_loadout, const PackedByteArray &p_team, const PackedColorArray &p_team_colors,
			const TypedArray<RID> &p_mm_rids, const PackedFloat64Array &p_anim, const PackedInt32Array &p_consts,
			const RID &p_shadow_rid, const RID &p_arrow_rid, int p_max_arrows);
	// 畫面：每幀一次，處理全部士兵。params = [now, 內插0, 內插1, 兩組輪流, 屍體保留秒數,
	//   鏡頭位置 xyz, 鏡頭 basis.x xyz, 鏡頭 basis.z xyz, 方向數, 鏡像]
	void render_frame(const PackedVector3Array &p_pos, const PackedVector3Array &p_prev_pos,
			const PackedVector3Array &p_facing, const PackedVector3Array &p_vel, const PackedByteArray &p_state,
			const PackedByteArray &p_utype, const PackedFloat32Array &p_atk_anim, const PackedFloat32Array &p_hit_flash,
			const PackedFloat32Array &p_dead_time, const PackedVector3Array &p_guard, const PackedFloat64Array &p_params,
			bool p_upload);
	void render_arrows(const PackedVector3Array &p_pos, const PackedVector3Array &p_vel, const PackedByteArray &p_state,
			bool p_upload, const PackedFloat32Array &p_scale = PackedFloat32Array());

	// 移動與推擠（第 2 步）
	// consts = [CAV_CHARGE_SPEED, CAV_TURN_SLOW, CAV_TURN_FAST, CAV_PUSH_SCALE, MAX_CONTACTS, 騎兵編號,
	//   狀態 IDLE, MOVE, ENGAGE, DEAD, 地圖邊界留白]；terrain = [取樣數, 間距, 半邊長, 上坡懲罰, 下坡加成, 地面倍率, 有水, 水位, 障礙格大小]
	void move_setup(const PackedFloat64Array &p_consts, const PackedFloat64Array &p_u_run, const PackedFloat64Array &p_l_charge,
			const PackedFloat32Array &p_heights, const PackedFloat64Array &p_terrain, const PackedVector3Array &p_obstacles);
	// 網格重建：回傳 [cell_head, cell_next, sq_head, sq_next, squad_center, squad_spread]
	Array grid_rebuild(const PackedVector3Array &p_pos, const PackedByteArray &p_state, const PackedInt32Array &p_squad,
			const PackedVector3Array &p_squad_center, int p_squad_count, double p_origin, double p_cell, int p_grid_w);
	// 一組士兵（編號 % div == phase）的推擠、衝撞、轉向、速度與位置。
	// params = [delta, 有玩家, 玩家位置 xyz, 玩家前進方向 xyz, 玩家速度, 玩家半徑, 玩家騎馬, 玩家陣營,
	//   玩家衝撞速度門檻, 衝撞冷卻, 網格原點, 網格大小, 網格邊長]
	// 回傳 [pos, vel, facing, push_s, state, trample_cd, events, mom]；events 每筆 9 個數字（見 GDScript _apply_move_events）
	Array move_pass(int p_phase, int p_div, double p_delta, const PackedVector3Array &p_pos, const PackedVector3Array &p_vel,
			const PackedVector3Array &p_facing, const PackedVector3Array &p_push, const PackedByteArray &p_state,
			const PackedFloat32Array &p_trample_cd, const PackedByteArray &p_utype, const PackedByteArray &p_team,
			const PackedFloat32Array &p_rad, const PackedInt32Array &p_lo, const PackedFloat32Array &p_atk_anim,
			const PackedFloat32Array &p_set_ready, const PackedVector3Array &p_guard, const PackedVector3Array &p_desired, const PackedVector3Array &p_face, const PackedInt32Array &p_cell_head,
			const PackedInt32Array &p_cell_next, const PackedFloat64Array &p_params, const PackedFloat32Array &p_mom);

	// 決策、出手、箭矢（第 3 步，野戰）
	// consts 見 GDScript _native_decide_ready；units = [U_WALK, U_RUN, U_SPACING, U_HEIGHT]；
	// loadout = 武器配置表 [reach, dmg_min, dmg_max, cd_min, cd_max, cos_half, max_t, acc, block, arrow, min_d, close, backoff, knock, vs_cav]
	void decide_setup(const PackedFloat64Array &p_consts, const Array &p_units, const Array &p_loadout);
	// 一組士兵（編號 % div == phase）的攻擊名額重算、個人決策（找敵）、行動決定、出手結算、放箭。
	// soa = 29 個士兵陣列（順序見 GDScript _decide_soa）；sqa = 11 個小隊陣列；arrows = 8 個箭矢陣列；
	// params 見 GDScript _decide_params；rng_state = BattleManager.rng.state。
	// 回傳 [改過的士兵陣列（18 個，順序見 GDScript _decide_take）, squad_alive, 箭矢陣列, desired, face, 事件, 計數, 新 rng state, 下一支箭位置]
	Array decide_pass(const Array &p_soa, const Array &p_sqa, const Array &p_arrows, const PackedVector3Array &p_desired,
			const PackedVector3Array &p_face, const PackedFloat64Array &p_params, int64_t p_rng_state);
	// 箭矢飛行與命中（每個物理步、全部箭）。回傳 [改過的士兵陣列, squad_alive, 箭矢陣列, 事件, 計數, 新 rng state]
	Array arrow_pass(const Array &p_soa, const PackedInt32Array &p_squad_alive, const Array &p_arrows,
			const PackedFloat64Array &p_params, int64_t p_rng_state);

	// 攻城戰（第 4 步）
	// consts 見 GDScript _native_siege_ready（SiegeMap 幾何常數、雲梯與坡道位置、攻城相關倍率與列舉值）
	void siege_setup(const PackedFloat64Array &p_consts, const PackedFloat64Array &p_ladder_z, const PackedFloat64Array &p_ramp_z);
	// 攻城戰一個物理步的士兵運算：攻擊名額重算、個人決策、行動、出手、放箭、移動推擠、跨層（雲梯、坡道、城門）。
	// 和 GDScript 版一樣每個士兵決策完立刻移動（後面的士兵看到前面士兵移動後的位置）。
	// soa / sqa / arrows 同 decide_pass（sqa 多 3 個攻城小隊陣列）；params 見 GDScript _siege_params。
	// 回傳 [改過的士兵陣列（21 個）, squad_alive, 箭矢陣列, 事件, 計數, 新 rng state, 下一支箭位置]
	Array siege_pass(const Array &p_soa, const Array &p_sqa, const Array &p_arrows, const PackedFloat64Array &p_params,
			int64_t p_rng_state);

	// 測試用：取回目前的緩衝區，和 GDScript 版逐值比對
	PackedFloat32Array get_render_buffer(int k) const;
	PackedFloat32Array get_shadow_buffer() const { return shadow_buf; }
	PackedFloat32Array get_arrow_buffer() const { return arrow_buf; }
};

} // namespace godot

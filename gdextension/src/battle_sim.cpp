// 戰場運算引擎（C++ 核心）的實作。說明見 battle_sim.h。
//
// 畫面資料的算法逐行對照 GDScript 版（scripts/battle/soldier_renderer.gd、multimesh_soldier_renderer.gd、
// soldier_art.gd 的 row_for/_row、direction_util.gd 的 resolve_with），結果必須逐值相同：
// 中間運算用 double（GDScript 的 float），存進 Packed 陣列時才轉成 float（和 GDScript 一樣）。
#include "battle_sim.h"

#include <godot_cpp/classes/rendering_server.hpp>
#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/core/math.hpp>
#include <godot_cpp/variant/color.hpp>
#include <godot_cpp/variant/vector3.hpp>

#include <algorithm>
#include <cmath>

using namespace godot;

static const double TAU_D = 6.283185307179586;
static const int MAX_DIRECTIONS = 8;

void BattleSim::_bind_methods() {
	ClassDB::bind_method(D_METHOD("version"), &BattleSim::version);
	ClassDB::bind_method(D_METHOD("seed_rng", "seed"), &BattleSim::seed_rng);
	ClassDB::bind_method(D_METHOD("randf"), &BattleSim::randf);
	ClassDB::bind_method(D_METHOD("randi_range", "from", "to"), &BattleSim::randi_range);
	ClassDB::bind_method(D_METHOD("bench_roundtrip", "pos"), &BattleSim::bench_roundtrip);
	ClassDB::bind_method(D_METHOD("render_setup", "loadout", "team", "team_colors", "mm_rids", "anim", "consts",
								 "shadow_rid", "arrow_rid", "max_arrows"),
			&BattleSim::render_setup);
	ClassDB::bind_method(D_METHOD("render_frame", "pos", "prev_pos", "facing", "vel", "state", "utype", "atk_anim",
								 "hit_flash", "dead_time", "guard", "params", "upload"),
			&BattleSim::render_frame);
	ClassDB::bind_method(D_METHOD("render_arrows", "pos", "vel", "state", "upload", "scale"), &BattleSim::render_arrows,
			DEFVAL(PackedFloat32Array()));
	ClassDB::bind_method(D_METHOD("get_render_buffer", "k"), &BattleSim::get_render_buffer);
	ClassDB::bind_method(D_METHOD("get_shadow_buffer"), &BattleSim::get_shadow_buffer);
	ClassDB::bind_method(D_METHOD("get_arrow_buffer"), &BattleSim::get_arrow_buffer);
	ClassDB::bind_method(D_METHOD("move_setup", "consts", "u_run", "l_charge", "heights", "terrain", "obstacles"),
			&BattleSim::move_setup);
	ClassDB::bind_method(D_METHOD("grid_rebuild", "pos", "state", "squad", "squad_center", "squad_count", "origin",
								 "cell", "grid_w"),
			&BattleSim::grid_rebuild);
	ClassDB::bind_method(D_METHOD("move_pass", "phase", "div", "delta", "pos", "vel", "facing", "push", "state",
								 "trample_cd", "utype", "team", "rad", "lo", "atk_anim", "set_ready", "guard", "desired", "face", "cell_head",
								 "cell_next", "params", "mom"),
			&BattleSim::move_pass);
	ClassDB::bind_method(D_METHOD("decide_setup", "consts", "units", "loadout"), &BattleSim::decide_setup);
	ClassDB::bind_method(D_METHOD("watch_setup", "ids"), &BattleSim::watch_setup);
	ClassDB::bind_method(D_METHOD("set_formation", "strength", "consts"), &BattleSim::set_formation);
	ClassDB::bind_method(D_METHOD("set_density", "dense", "consts"), &BattleSim::set_density);
	ClassDB::bind_method(D_METHOD("decide_pass", "soa", "sqa", "arrows", "desired", "face", "params", "rng_state"),
			&BattleSim::decide_pass);
	ClassDB::bind_method(D_METHOD("arrow_pass", "soa", "squad_alive", "arrows", "params", "rng_state"),
			&BattleSim::arrow_pass);
	ClassDB::bind_method(D_METHOD("siege_setup", "consts", "ladder_z", "ramp_z"), &BattleSim::siege_setup);
	ClassDB::bind_method(D_METHOD("siege_pass", "soa", "sqa", "arrows", "params", "rng_state"), &BattleSim::siege_pass);
}

String BattleSim::version() const {
	return "battlesim 0.6 (step 4 + shields + formation cohesion)";
}

// ---------------------------------------------------------------------------
// 獨立亂數：PCG32（O'Neill 2014）
// ---------------------------------------------------------------------------
uint32_t BattleSim::_rng_next() {
	uint64_t old = rng_state;
	rng_state = old * 6364136223846793005ULL + rng_inc;
	uint32_t xorshifted = (uint32_t)(((old >> 18u) ^ old) >> 27u);
	uint32_t rot = (uint32_t)(old >> 59u);
	return (xorshifted >> rot) | (xorshifted << ((-rot) & 31));
}

void BattleSim::seed_rng(int64_t p_seed) {
	rng_state = 0;
	rng_inc = ((uint64_t)p_seed << 1u) | 1u;
	_rng_next();
	rng_state += 0x853c49e6748fea9bULL ^ (uint64_t)p_seed;
	_rng_next();
}

double BattleSim::randf() {
	return (double)_rng_next() / 4294967296.0;
}

int64_t BattleSim::randi_range(int64_t from, int64_t to) {
	if (to < from) {
		std::swap(from, to);
	}
	uint64_t span = (uint64_t)(to - from) + 1;
	return from + (int64_t)(_rng_next() % span);
}

// ---------------------------------------------------------------------------
PackedFloat32Array BattleSim::bench_roundtrip(const PackedVector3Array &p_pos) {
	PackedFloat32Array out;
	int64_t cnt = p_pos.size();
	out.resize(cnt);
	const Vector3 *src = p_pos.ptr();
	float *dst = out.ptrw();
	for (int64_t i = 0; i < cnt; i++) {
		dst[i] = src[i].x + src[i].z;
	}
	return out;
}

// ---------------------------------------------------------------------------
// 畫面資料
// ---------------------------------------------------------------------------
void BattleSim::render_setup(const PackedInt32Array &p_loadout, const PackedByteArray &p_team,
		const PackedColorArray &p_team_colors, const TypedArray<RID> &p_mm_rids, const PackedFloat64Array &p_anim,
		const PackedInt32Array &p_consts, const RID &p_shadow_rid, const RID &p_arrow_rid, int p_max_arrows) {
	n = (int)p_loadout.size();
	int nk = (int)p_mm_rids.size();
	if (p_consts.size() >= 8) {
		st_move = p_consts[0];
		st_dead = p_consts[1];
		ut_archer = p_consts[2];
		ut_cavalry = p_consts[3];
		row_idle = p_consts[4];
		row_walk = p_consts[5];
		row_attack = p_consts[6];
		row_dead = p_consts[7];
	}
	anim.assign(p_anim.ptr(), p_anim.ptr() + p_anim.size());
	mm_rids.assign(nk, RID());
	for (int k = 0; k < nk; k++) {
		mm_rids[k] = p_mm_rids[k];
	}
	// 每種配置的實例編號：依士兵順序排（和 GDScript 版的 _slot 一樣）
	std::vector<int> counts(nk, 0);
	kind.assign(n, 0);
	off.assign(n, 0);
	for (int i = 0; i < n; i++) {
		int l = p_loadout[i];
		kind[i] = l;
		off[i] = counts[l] * STRIDE;
		counts[l]++;
	}
	bufs.assign(nk, PackedFloat32Array());
	for (int k = 0; k < nk; k++) {
		bufs[k].resize((int64_t)counts[k] * STRIDE);
		float *b = bufs[k].ptrw();
		std::fill(b, b + (int64_t)counts[k] * STRIDE, 0.0f);
		for (int s = 0; s < counts[k]; s++) {
			float *o = b + (int64_t)s * STRIDE;
			o[0] = 1.0f;
			o[5] = 1.0f;
			o[10] = 1.0f;
			o[7] = -10000.0f;
		}
	}
	// 陣營色固定，建立時寫進實例顏色
	for (int i = 0; i < n; i++) {
		Color c = p_team_colors[p_team[i]];
		float *o = bufs[kind[i]].ptrw() + off[i];
		o[12] = c.r;
		o[13] = c.g;
		o[14] = c.b;
		o[15] = 1.0f;
	}
	shadow_rid = p_shadow_rid;
	shadow_buf.resize((int64_t)n * SHADOW_STRIDE);
	{
		float *b = shadow_buf.ptrw();
		std::fill(b, b + (int64_t)n * SHADOW_STRIDE, 0.0f);
		for (int i = 0; i < n; i++) {
			float *o = b + (int64_t)i * SHADOW_STRIDE;
			o[0] = 1.0f;
			o[5] = 1.0f;
			o[10] = 1.0f;
			o[7] = -10000.0f;
		}
	}
	arrow_rid = p_arrow_rid;
	max_arrows = p_max_arrows;
	arrow_buf.resize((int64_t)max_arrows * ARROW_STRIDE);
	gone.assign(n, 0);
	culled.assign(n, 0);
	phase.assign(n, 0.0f);
	for (int i = 0; i < n; i++) {
		phase[i] = (float)(i * 0.37);
	}
	last_now = 0.0;
}

// soldier_art.gd 的 _row()
int BattleSim::_row(int lo, int act, double t, double progress) const {
	const double *a = anim.data() + (size_t)lo * ANIM_STRIDE + ANIM_HEAD + act * 4;
	int start = (int)a[0];
	int frames = (int)a[1];
	double fps = a[2];
	bool loop = a[3] != 0.0;
	int64_t f;
	if (progress >= 0.0) {
		f = CLAMP((int64_t)std::floor(progress * frames), (int64_t)0, (int64_t)frames - 1);
	} else if (loop) {
		f = (int64_t)std::floor(t * fps) % frames;
		if (f < 0) {
			f += frames;
		}
	} else {
		f = CLAMP((int64_t)std::floor(t * fps), (int64_t)0, (int64_t)frames - 1);
	}
	return start + (int)f;
}

void BattleSim::render_frame(const PackedVector3Array &p_pos, const PackedVector3Array &p_prev_pos,
		const PackedVector3Array &p_facing, const PackedVector3Array &p_vel, const PackedByteArray &p_state,
		const PackedByteArray &p_utype, const PackedFloat32Array &p_atk_anim, const PackedFloat32Array &p_hit_flash,
		const PackedFloat32Array &p_dead_time, const PackedVector3Array &p_guard, const PackedFloat64Array &p_params,
		bool p_upload) {
	if (p_pos.size() != n || p_params.size() < 16) {
		return;
	}
	const double *pr = p_params.ptr();
	const double now = pr[0];
	const double fr0 = pr[1];
	const double fr1 = pr[2];
	const bool two = pr[3] != 0.0;
	const double corpse_time = pr[4];
	const double cpx = pr[5], cpy = pr[6], cpz = pr[7];
	const double bxx = pr[8], bxz = pr[10];
	const double bzx = pr[11], bzy = pr[12], bzz = pr[13];
	const int dir_count = (int)pr[14];
	const bool mirror = pr[15] != 0.0;
	// 鏡頭前方（-basis.z）：判斷士兵是否在鏡頭後方
	const double cfx = -bzx, cfy = -bzy, cfz = -bzz;
	// 方向判斷用的水平鏡頭軸（direction_util.gd 的 resolve_with）
	const double crx = bxx, crz = bxz;
	const double cwx = -bzx, cwz = -bzz;
	const double step = TAU_D / (double)dir_count;
	const int col_mul = MAX_DIRECTIONS / dir_count;

	const Vector3 *pos = p_pos.ptr();
	const Vector3 *prev = p_prev_pos.ptr();
	const Vector3 *facing = p_facing.ptr();
	const Vector3 *vel = p_vel.ptr();
	const uint8_t *state = p_state.ptr();
	const uint8_t *utype = p_utype.ptr();
	const float *atk_anim = p_atk_anim.ptr();
	const float *hit_flash = p_hit_flash.ptr();
	const float *dead_time = p_dead_time.ptr();
	// 舉盾：x、z = 方向，y = 種類（> 0 舉著）；沒傳或長度不對就當都沒舉
	const Vector3 *guard = p_guard.size() == p_pos.size() ? p_guard.ptr() : nullptr;

	const double anim_dt = CLAMP(now - last_now, 0.0, 0.1);
	last_now = now;

	std::vector<float *> bp(bufs.size(), nullptr);
	for (size_t k = 0; k < bufs.size(); k++) {
		if (bufs[k].size() > 0) {
			bp[k] = bufs[k].ptrw();
		}
	}
	float *sb = shadow_buf.ptrw();

	for (int i = 0; i < n; i++) {
		if (gone[i]) {
			continue;
		}
		const int st = state[i];
		const int ut = utype[i];
		const float w = (float)((two && (i & 1) == 1) ? fr1 : fr0);
		const Vector3 p = prev[i].lerp(pos[i], w);
		const bool dead = st == st_dead;
		const bool visible_now = !dead || (now - (double)dead_time[i]) < corpse_time;
		float *o = bp[kind[i]] + off[i];
		float *so = sb + (int64_t)i * SHADOW_STRIDE;
		if (!visible_now) {
			gone[i] = 1;
			o[3] = p.x;
			o[7] = -10000.0f;
			o[11] = p.z;
			o[16] = 0.0f;
			o[17] = 0.0f;
			o[18] = 0.0f;
			o[19] = 1.0f;
			so[7] = -10000.0f;
			continue;
		}
		if (((double)p.x - cpx) * cfx + ((double)p.y - cpy) * cfy + ((double)p.z - cpz) * cfz < -2.0) {
			if (!culled[i]) {
				culled[i] = 1;
				o[3] = p.x;
				o[7] = -10000.0f;
				o[11] = p.z;
				o[16] = 0.0f;
				o[17] = 0.0f;
				o[18] = 0.0f;
				o[19] = 0.0f;
				so[7] = -10000.0f;
			}
			continue;
		}
		culled[i] = 0;
		const int lo = kind[i];
		const double *at = anim.data() + (size_t)lo * ANIM_STRIDE;
		const bool baked = at[0] != 0.0;
		const double a = atk_anim[i];
		// 舉盾中（沒在出手）：畫原本的盾舉在身前的姿勢，身體轉向舉盾方向（soldier_renderer.gd 的 guarding）
		bool guarding = false;
		Vector3 f = facing[i];
		if (guard && !dead && a <= 0.0 && at[2] != 0.0) {
			const Vector3 g = guard[i];
			if (g.y > 0.0f && g.x * g.x + g.z * g.z > 0.01f) {
				guarding = true;
				if (ut != ut_cavalry) {   // 騎兵只舉盾、馬身不轉（soldier_renderer.gd 同）
					f = Vector3(g.x, 0.0f, g.z);
				}
			}
		}
		// 方向
		const double fx = (double)f.x * crx + (double)f.z * crz;
		const double fz = (double)f.x * cwx + (double)f.z * cwz;
		const double ang = std::atan2(fx, -fz);
		int64_t idx = (int64_t)std::round(ang / step);
		idx = ((idx % dir_count) + dir_count) % dir_count;
		int col = (int)idx * col_mul;
		int flip = 0;
		if (mirror && col > 0 && col < 4) {
			col = 8 - col;
			flip = 1;
		}
		// 動作與列
		int row;
		if (dead) {
			const double t = now - (double)dead_time[i];
			row = baked ? _row(lo, ACT_DEATH, t, -1.0) : row_dead;
		} else if (a > 0.0) {
			const bool walking = (double)vel[i].length() > 0.8;
			const double progress = 1.0 - a / (at[39] > 0.0 ? at[39] : (ut == ut_archer ? 0.6 : 0.45));
			if (baked && walking && at[40] > 0.0) {
				// 騎兵邊跑邊出手：騎士照出手進度、馬腳照步伐相位（soldier_art.gd 的 ride_attack_row()）
				const double spd = (double)vel[i].length();
				const bool run = spd > 7.0;
				phase[i] = (float)((double)phase[i] + anim_dt * std::max(0.6, spd / (run ? 4.0 : 3.0)));
				const double *wa = at + ANIM_HEAD + ACT_WALK_ATTACK * 4;
				const int64_t af = (int64_t)wa[1];
				const int64_t f = CLAMP((int64_t)std::floor(progress * af), (int64_t)0, af - 1);
				const int64_t legs = (int64_t)at[run ? 40 : 42];
				const int64_t g = (int64_t)std::floor((double)phase[i] * at[run ? 41 : 43]) % legs;
				row = (int)wa[0] + (int)((run ? 0 : af * (int64_t)at[40]) + f * legs + g);
			} else if (baked) {
				row = _row(lo, walking ? ACT_WALK_ATTACK : ACT_ATTACK, 0.0, progress);
			} else {
				row = progress > 0.44 ? row_attack : row_idle;
			}
		} else if (st == st_move) {
			const double spd = (double)vel[i].length();
			const double run_at = ut == ut_cavalry ? 7.0 : 3.6;
			const bool run = spd > run_at;
			phase[i] = (float)((double)phase[i] + anim_dt * std::max(0.6, spd / (run ? 4.0 : 3.0)));
			const double t = (double)phase[i];
			if (baked) {
				row = _row(lo, guarding ? (run ? ACT_GUARD_RUN : ACT_GUARD_WALK) : (run ? ACT_RUN : ACT_WALK), t, -1.0);
			} else {
				const double rate = at[1] != 0.0 ? 9.0 : 5.0;
				row = ((int64_t)(t * rate)) % 2 == 0 ? row_walk : row_idle;
			}
		} else {
			const double t = now + i * 0.37;
			row = baked ? _row(lo, guarding ? ACT_GUARD : ACT_IDLE, t, -1.0) : row_idle;
		}
		const float flash = (hit_flash[i] > 0.0f && !dead) ? 1.0f : 0.0f;
		o[3] = p.x;
		o[7] = p.y;
		o[11] = p.z;
		o[16] = (float)(row * 8 + col);
		o[17] = flip == 1 ? 1.0f : 0.0f;
		o[18] = flash;
		o[19] = dead ? 1.0f : 0.0f;
		// 腳下陰影（騎兵較大）
		if (!dead) {
			const float sc = ut == ut_cavalry ? 2.2f : 1.0f;
			so[0] = sc;
			so[10] = sc;
			so[3] = p.x;
			so[7] = (float)((double)p.y + 0.06);
			so[11] = p.z;
		} else {
			so[7] = -10000.0f;
		}
	}
	if (p_upload) {
		RenderingServer *rs = RenderingServer::get_singleton();
		for (size_t k = 0; k < bufs.size(); k++) {
			if (mm_rids[k].is_valid() && bufs[k].size() > 0) {
				rs->multimesh_set_buffer(mm_rids[k], bufs[k]);
			}
		}
		if (shadow_rid.is_valid() && n > 0) {
			rs->multimesh_set_buffer(shadow_rid, shadow_buf);
		}
	}
}

void BattleSim::render_arrows(const PackedVector3Array &p_pos, const PackedVector3Array &p_vel,
		const PackedByteArray &p_state, bool p_upload, const PackedFloat32Array &p_scale) {
	// p_scale（2026-12-13）：每支 2 個數字 [長度倍率, 粗細倍率]（弩矢短粗、投矛長）；空 = 全部是箭（舊行為）
	const bool scaled = p_scale.size() >= (int64_t)max_arrows * 2;
	const float *sc = scaled ? p_scale.ptr() : nullptr;
	if (p_state.size() != max_arrows || max_arrows == 0) {
		return;
	}
	float *b = arrow_buf.ptrw();
	std::fill(b, b + (int64_t)max_arrows * ARROW_STRIDE, 0.0f);
	const Vector3 *pp = p_pos.ptr();
	const Vector3 *vp = p_vel.ptr();
	const uint8_t *sp = p_state.ptr();
	for (int k = 0; k < max_arrows; k++) {
		float *o = b + (int64_t)k * ARROW_STRIDE;
		if (sp[k] == 0) {
			o[7] = -10000.0f;
			o[0] = 1.0f;
			o[5] = 1.0f;
			o[10] = 1.0f;
			continue;
		}
		const Vector3 v = vp[k];
		const Vector3 z = (double)v.length_squared() > 0.0001 ? v.normalized() : Vector3(0, 0, -1);
		Vector3 x = Vector3(0, 1, 0).cross(z);
		x = (double)x.length_squared() > 0.0001 ? x.normalized() : Vector3(1, 0, 0);
		Vector3 y = z.cross(x);
		const Vector3 p = pp[k];
		Vector3 zs = z;
		if (sc) {
			zs = z * sc[k * 2];
			x = x * sc[k * 2 + 1];
			y = y * sc[k * 2 + 1];
		}
		o[0] = x.x; o[1] = y.x; o[2] = zs.x; o[3] = p.x;
		o[4] = x.y; o[5] = y.y; o[6] = zs.y; o[7] = p.y;
		o[8] = x.z; o[9] = y.z; o[10] = zs.z; o[11] = p.z;
	}
	if (p_upload && arrow_rid.is_valid()) {
		RenderingServer::get_singleton()->multimesh_set_buffer(arrow_rid, arrow_buf);
	}
}

PackedFloat32Array BattleSim::get_render_buffer(int k) const {
	if (k < 0 || k >= (int)bufs.size()) {
		return PackedFloat32Array();
	}
	return bufs[k];
}

// 陣型完整性：每個士兵一個強度（見 battle_sim.h 的 form_str）；consts = [楔形衝撞傷害加成, 楔形撞人後保留的馬速]
void BattleSim::watch_setup(const PackedInt32Array &p_ids) {
	watch.clear();
	for (int k = 0; k < p_ids.size(); k++) {
		const int i = p_ids[k];
		if (i < 0) {
			continue;
		}
		if (i >= (int)watch.size()) {
			watch.resize(i + 1, 0);
		}
		watch[i] = 1;
	}
}

void BattleSim::set_formation(const PackedFloat32Array &p_strength, const PackedFloat64Array &p_consts) {
	form_str.assign(p_strength.ptr(), p_strength.ptr() + p_strength.size());
	if (p_consts.size() >= 2) {
		k_wedge_dmg = p_consts[0];
		k_wedge_keep = p_consts[1];
	}
}

// 緊密／鬆散：每個士兵一個密集度（見 battle_sim.h 的 form_dense）；consts = [緊密減傷, 緊密減擊退, 緊密多減馬速, 鬆散增傷, 鬆散少減馬速]
void BattleSim::set_density(const PackedFloat32Array &p_dense, const PackedFloat64Array &p_consts) {
	form_dense.assign(p_dense.ptr(), p_dense.ptr() + p_dense.size());
	if (p_consts.size() >= 5) {
		k_tight_charge = p_consts[0];
		k_tight_knock = p_consts[1];
		k_tight_slow = p_consts[2];
		k_loose_charge = p_consts[3];
		k_loose_fast = p_consts[4];
	}
}

// 戰場運算引擎（C++ 核心）。一場戰鬥一個實例，由 GDScript 的 BattleManager 建立與持有。
//
// 設計原則（見 README「C++ 戰場運算引擎」）：
// - 遊戲規則、數值、指揮、玩家操作都留在 GDScript；這裡只做「每個士兵都要算一次」的重複運算。
// - 跨語言一律批次：一次呼叫處理全部士兵，陣列整塊傳進來（Packed 陣列是參照計數，傳遞不複製資料）。
// - 不在呼叫之間保留 GDScript 陣列的參照（否則 GDScript 下次寫入時會觸發整塊複製）。
// - 數值與常數由 GDScript 在開戰時傳進來，不寫死在這裡。
//
// 目前進度：第 1 步，士兵畫面資料（MultiMesh 緩衝區、腳下陰影、箭矢）。
// 士兵模擬資料仍由 GDScript 擁有；第 2 步搬移動與推擠時，士兵陣列的擁有者才改成這個類別。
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

#include <cstdint>
#include <vector>

namespace godot {

class BattleSim : public RefCounted {
	GDCLASS(BattleSim, RefCounted)

public:
	// 動作表：每種武器配置一列，ANIM_STRIDE 個數字
	// [0] 1 = 預渲染圖集、0 = 佔位圖；[1] 佔位圖是否為騎兵（走路換幀較快）
	// 之後 6 個動作各 4 個數字（起始列、幀數、每秒幀數、是否循環）：idle、walk、run、attack、walk_attack、death
	enum { ANIM_STRIDE = 26, ACT_IDLE = 0, ACT_WALK, ACT_RUN, ACT_ATTACK, ACT_WALK_ATTACK, ACT_DEATH };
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
	std::vector<uint8_t> kind;                // 士兵 i 的武器配置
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
	void render_setup(const PackedByteArray &p_loadout, const PackedByteArray &p_team, const PackedColorArray &p_team_colors,
			const TypedArray<RID> &p_mm_rids, const PackedFloat64Array &p_anim, const PackedInt32Array &p_consts,
			const RID &p_shadow_rid, const RID &p_arrow_rid, int p_max_arrows);
	// 畫面：每幀一次，處理全部士兵。params = [now, 內插0, 內插1, 兩組輪流, 屍體保留秒數,
	//   鏡頭位置 xyz, 鏡頭 basis.x xyz, 鏡頭 basis.z xyz, 方向數, 鏡像]
	void render_frame(const PackedVector3Array &p_pos, const PackedVector3Array &p_prev_pos,
			const PackedVector3Array &p_facing, const PackedVector3Array &p_vel, const PackedByteArray &p_state,
			const PackedByteArray &p_utype, const PackedFloat32Array &p_atk_anim, const PackedFloat32Array &p_hit_flash,
			const PackedFloat32Array &p_dead_time, const PackedFloat64Array &p_params, bool p_upload);
	void render_arrows(const PackedVector3Array &p_pos, const PackedVector3Array &p_vel, const PackedByteArray &p_state,
			bool p_upload);

	// 測試用：取回目前的緩衝區，和 GDScript 版逐值比對
	PackedFloat32Array get_render_buffer(int k) const;
	PackedFloat32Array get_shadow_buffer() const { return shadow_buf; }
	PackedFloat32Array get_arrow_buffer() const { return arrow_buf; }
};

} // namespace godot

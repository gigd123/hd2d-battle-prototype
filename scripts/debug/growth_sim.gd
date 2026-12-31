extends SceneTree
## 人物成長速度估算（2026-12-17 第二版）：
##   godot --headless --path . -s res://scripts/debug/growth_sim.gd
## 1. 三種玩家（一般／積極／高手）每場固定的出手、命中、擊殺、傷害，用 CharacterStats 的真實規則一場一場累積，
##    印出第 1、3、5、10、20、30、50 場後的等級與主武器熟練度，以及到 5／10／20 級、熟練度 50／80／100／120／150／200 要幾場。
## 2. 熟練度 0／20／50／80／100／120／150／200 時，玩家每把武器一刀（蓄力＋揮出＋收招）的實際秒數與每 10 秒能出手幾次。
## 每場數字是假設（命中率、每刀傷害），不是實測；勝負都算勝（+XP_WIN）。

const PLAYERS := [
	# 名稱, 出手, 命中, 擊殺, 每次命中平均傷害
	["一般玩家", 23, 27, 7, 30.0],    # 2026-12-17 growth_bench 實測平均（擊殺 7.5）
	["積極戰鬥", 39, 42, 11, 32.0],   # 實測擊殺 11.5
	["戰場高手", 52, 64, 20, 35.0],   # 實測擊殺 20.2
]


## 被殺的士兵階級輪流取（實測是預設軍團，全是第 1 階）
const TIERS := [1]


func _init() -> void:
	print("[sim] 每場數字＝growth_bench 實測平均（100v100、第 1 階）；勝負各半算")
	for pdef in PLAYERS:
		var st := CharacterStats.from_profile("knight")
		var marks := {}
		var at_lv := {}
		var at_p := {}
		for n in range(1, 601):
			st.begin_battle()
			for i in int(pdef[1]):
				st.on_swing("one_hand")
			for i in int(pdef[2]):
				st.on_hit("one_hand", float(pdef[4]), i < int(pdef[3]))
				if i < int(pdef[3]):
					st.on_kill(TIERS[i % TIERS.size()])
			st.end_battle(n % 2 == 0)
			if n in [1, 5, 10, 50, 100, 150, 200, 300]:
				marks[n] = "%d 級／%d" % [st.level, int(st.prof["one_hand"])]
			for lv in [5, 10, 20]:
				if st.level >= lv and not at_lv.has(lv):
					at_lv[lv] = n
			for pv in [50, 80, 100, 120, 150, 200]:
				if int(st.prof["one_hand"]) >= pv and not at_p.has(pv):
					at_p[pv] = n
		var kx := 0.0
		for i in int(pdef[3]):
			kx += CharacterStats.kill_xp(TIERS[i % TIERS.size()])
		var xp1 := int(pdef[2]) * float(pdef[4]) * CharacterStats.XP_PER_DMG + kx + CharacterStats.XP_WIN
		var raw1 := int(pdef[1]) * CharacterStats.PROF_RAW_SWING + int(pdef[2]) * CharacterStats.PROF_RAW_HIT + int(pdef[3]) * CharacterStats.PROF_RAW_KILL
		print("[sim] %s：每場經驗 %d、練習量 %d" % [pdef[0], roundi(xp1), roundi(raw1)])
		var bits: Array[String] = []
		for n in [1, 5, 10, 50, 100, 150, 200, 300]:
			bits.append("第 %d 場 %s" % [n, marks[n]])
		print("[sim]   " + "　".join(bits))
		var b2: Array[String] = []
		for lv in [5, 10, 20]:
			b2.append("%d 級 %s 場" % [lv, str(at_lv.get(lv, ">600"))])
		for pv in [50, 80, 100, 120, 150, 200]:
			b2.append("熟練 %d %s 場" % [pv, str(at_p.get(pv, ">600"))])
		print("[sim]   " + "　".join(b2))

	print("[sim] --- 熟練度對一刀時間（蓄力＋揮出＋收招，步行）---")
	var levels := [0, 20, 50, 80, 100, 120, 150, 200]
	var head := "[sim] 武器　　　"
	for p in levels:
		head += "　%3d" % p
	print(head + "　（秒；括號＝每 10 秒幾刀）")
	var ws: Array = []
	for w in WeaponDefs.ALL:
		if w.get("player", true):
			ws.append(WeaponDefs.by_id(String(w["id"])))
	ws.append(HeroDefs.weapon())
	for w in ws:
		var line := "[sim] %s（%s）" % [w["name"], CharacterStats.class_name_of(CharacterStats.weapon_class(w))]
		for p in levels:
			var m := CharacterStats.hero_time_mult(float(p))
			var t: float
			if w["kind"] == "bow":
				t = (float(w["draw_time"]) + float(w["recover"])) * m      # 拉滿＋收招
			else:
				t = (float(w["windup"]) + float(w["swing"]) + float(w["recover"])) * m
			line += "　%.3f(%.1f)" % [t, 10.0 / t]
		print(line)
	print("[sim] 倍率：" + "　".join(levels.map(func(p): return "%d → ×%.3f（快 %.1f%%）" % [p, CharacterStats.hero_time_mult(float(p)), (1.0 - CharacterStats.hero_time_mult(float(p))) * 100.0])))
	quit()

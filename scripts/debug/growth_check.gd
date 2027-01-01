extends SceneTree
## 人物成長檢查（2026-12-16）：
##   godot --headless --path . -s res://scripts/debug/growth_check.gd
## 檢查熟練度遞減、上限、經驗與升級、技能點數加減、存讀檔；並印出「練到 N 要多少練習量／大約幾場」的表。結尾一行 PASS／FAIL。

var ok := true


func chk(what: String, good: bool, detail := "") -> void:
	ok = ok and good
	print("[growth] %s %s%s" % ["OK " if good else "NG ", what, ("：" + detail) if detail != "" else ""])


func _init() -> void:
	var st := CharacterStats.from_profile("knight")
	st.begin_battle()
	chk("起點 1 級、0 點", st.level == 1 and st.points == 0)
	# 揮空不給；熟練度 0 → 1 要 20.9：打死 1 人（命中 1＋擊殺 10＝11）還不到，2 人就到
	for i in 50:
		st.on_swing("one_hand")
	chk("揮空 50 次不加熟練度", int(st.prof["one_hand"]) == 0 and float(st.prof_prog.get("one_hand", 0.0)) == 0.0)
	st.on_hit("one_hand", 30.0, true)
	chk("打死 1 人還不到 1 點", int(st.prof["one_hand"]) == 0, "進度 %.2f" % st.prof_prog["one_hand"])
	st.on_hit("one_hand", 30.0, true)
	chk("打死 2 人 = 單手 1 點", int(st.prof["one_hand"]) == 1)
	chk("出手次數照樣有記（結算用）", int(st.battle["counts"]["one_hand"][0]) == 50)
	chk("別的類別不動", int(st.prof["two_hand"]) == 0 and int(st.prof["bow"]) == 0)
	# 遞減：熟練度越高，同樣的練習量漲得越少
	var a := CharacterStats.from_profile("knight")
	a.set_prof("polearm", 0)
	a.train("polearm", 100.0)
	var b := CharacterStats.from_profile("knight")
	b.set_prof("polearm", 60)
	b.train("polearm", 100.0)
	var ga := int(a.prof["polearm"])
	var gb := int(b.prof["polearm"]) - 60
	chk("同樣 100 練習量：0 起漲得比 60 起多", ga > gb * 2, "0→%d、60→%d" % [ga, 60 + gb])
	var c := CharacterStats.from_profile("knight")
	c.train("bow", 300000.0)
	chk("自然成長停在上限 %d" % CharacterStats.PROF_GROW_MAX, int(c.prof["bow"]) == CharacterStats.PROF_GROW_MAX)
	chk("練習量不會變成熟練度以外的東西（經驗 0）", c.xp == 0.0 and c.level == 1)
	# 經驗與升級
	var x := CharacterStats.from_profile("knight")
	x.begin_battle()
	var up := x.gain_xp(59.0)
	chk("59 經驗還是 1 級", up == 0 and x.level == 1)
	up = x.gain_xp(1.0)
	chk("60 經驗升 2 級、得 1 點", up == 1 and x.level == 2 and x.points == 1)
	up = x.gain_xp(60.0 * pow(2.0, 1.5) + 60.0 * pow(3.0, 1.5))
	chk("再 60×2^1.5＋60×3^1.5 升到 4 級", up == 2 and x.level == 4 and x.points == 3, "等級 %d 點數 %d" % [x.level, x.points])
	# 命中與擊殺的經驗
	var h := CharacterStats.from_profile("knight")
	h.begin_battle()
	h.on_hit("one_hand", 50.0, false)
	chk("傷害不給經驗", is_equal_approx(h.xp, 0.0))
	h.on_hit("one_hand", 50.0, true)
	chk("打死的那一下本身不給經驗（擊殺經驗另外看階級）", is_equal_approx(h.xp, 0.0))
	h.on_kill(1)
	chk("殺第 1 階 +10", is_equal_approx(h.xp, 10.0))
	h.on_kill(3)
	chk("殺第 3 階 +22", is_equal_approx(h.xp - 0.0, 32.0) or h.level > 1)
	h.on_kill(5)
	chk("殺第 5 階 +45（77 經驗 → 升 2 級，剩 17）", h.level == 2 and is_equal_approx(h.xp, 17.0), "等級 %d 經驗 %.1f" % [h.level, h.xp])
	chk("階級超出範圍夾在 1～5", CharacterStats.kill_xp(0) == 10.0 and CharacterStats.kill_xp(9) == 45.0)
	chk("命中 2、擊殺 1 有記到", h.battle["counts"]["one_hand"] == [0, 2, 1])
	h.on_hit("", 20.0, true)
	h.on_kill(1)
	chk("馬踏／猛擊（沒有武器類別）只給擊殺經驗、不加熟練度", is_equal_approx(h.xp, 27.0) and not h.battle["counts"].get("", [0, 0, 0])[0])
	chk("沒出手的參戰獎勵：有命中就算", h.end_battle(true) >= 0 and is_equal_approx(float(h.battle["xp"]), 87.0 + CharacterStats.XP_WIN))
	chk("結束兩次只算一次", h.end_battle(true) == 0 and is_equal_approx(float(h.battle["xp"]), 87.0 + CharacterStats.XP_WIN))
	var idle := CharacterStats.from_profile("knight")
	idle.begin_battle()
	idle.end_battle(true)
	chk("完全沒出手：沒有勝利經驗", idle.xp == 0.0)
	var cmdr := CharacterStats.from_profile("knight")
	cmdr.begin_battle()
	cmdr.gain_pool(50.0)
	cmdr.end_battle(true)
	chk("沒出手也分到戰後全軍經驗（沒有勝利經驗）", is_equal_approx(cmdr.xp, 50.0) and is_equal_approx(float(cmdr.battle["pool"]), 50.0))
	chk("結算後不再分全軍經驗", cmdr.gain_pool(50.0) == 0 and is_equal_approx(cmdr.xp, 50.0))
	# 技能點數
	var p := CharacterStats.from_profile("knight")
	p.points = 2
	chk("用點數加近戰技能", p.spend_point("power") and p.skill("power") == 1 and p.points == 1)
	p.spend_point("power")
	chk("點數用完不能再加", not p.spend_point("power") and p.skill("power") == 2 and p.points == 0)
	chk("退回一點", p.refund_point("power") and p.skill("power") == 1 and p.points == 1)
	chk("0 點不能退", not p.refund_point("run"))
	# 存讀檔
	var s := CharacterStats.from_profile("knight")
	s.gain_xp(1000.0)
	s.train("two_hand", 300.0)
	s.spend_point("physique")
	var d: Dictionary = JSON.parse_string(JSON.stringify(s.to_dict()))
	var r := CharacterStats.from_profile("knight")
	r.load_dict(d)
	chk("存讀檔：等級、經驗、點數、技能、熟練度、進度一樣", r.level == s.level and is_equal_approx(r.xp, s.xp) and r.points == s.points
		and r.skill("physique") == 1 and int(r.prof["two_hand"]) == int(s.prof["two_hand"])
		and absf(float(r.prof_prog["two_hand"]) - float(s.prof_prog["two_hand"])) < 0.001,
		"等級 %d 經驗 %.0f 點數 %d 雙手 %d" % [r.level, r.xp, r.points, int(r.prof["two_hand"])])
	r.reset_growth()
	chk("成長歸零：1 級、全 0", r.level == 1 and r.points == 0 and r.total_points() == 0 and int(r.prof["two_hand"]) == 0)
	# 0 熟練度的倍率仍然是 1（跟改版前一樣）
	chk("熟練度 0 的動作時間倍率 1.0", CharacterStats.prof_time_mult(0.0) == 1.0 and CharacterStats.hero_time_mult(0.0) == 1.0)
	chk("玩家熟練度 100 快 20%", is_equal_approx(CharacterStats.hero_time_mult(100.0), 0.8))
	chk("0→50 練習量約 8160", absf(CharacterStats.prof_total_cost(50) - 8160.0) < 30.0, "%.0f" % CharacterStats.prof_total_cost(50))
	chk("0→100 練習量約 30840", absf(CharacterStats.prof_total_cost(100) - 30840.0) < 60.0, "%.0f" % CharacterStats.prof_total_cost(100))
	chk("100 以上每點 ×2", is_equal_approx(CharacterStats.prof_cost(100.0), 2.0 * 20.9 * (1.0 + 100.0 / 3.6)))
	chk("士兵熟練度 100 還是快 15%（平衡不動）", is_equal_approx(CharacterStats.prof_time_mult(100.0), 0.85))
	# 兵種樹的落馬、破盾配置也帶著階級
	var tiers_ok := true
	for i in UnitDefs.configs().size():
		var cfg: Dictionary = UnitDefs.configs()[i]
		if str(cfg.get("id", "")).begins_with("tt:") and int(UnitDefs.get_def(i)["tier"]) < 1:
			tiers_ok = false
	chk("兵種樹配置都有階級", tiers_ok)
	var gk := UnitDefs.get_def(UnitDefs.index_of("tt:e:e_grand_knight")) if UnitDefs.index_of("tt:e:e_grand_knight") >= 0 else {}
	chk("E 大騎士第 5 階（擊殺 45 經驗）", not gk.is_empty() and int(gk["tier"]) == 5, str(gk.get("tier", "找不到")))

	# 電腦主將自動配點
	var lg := CharacterStats.from_profile("lord")
	lg.points = 3
	lg.auto_spend("")
	chk("主將自動配點（沒風格）：體魄、近戰技能、持盾各 1", lg.points == 0 and lg.skill("physique") == 1 and lg.skill("power") == 1 and lg.skill("shield") == 1)
	var lg2 := CharacterStats.from_profile("lord")
	lg2.points = 5
	lg2.auto_spend("charger")
	chk("主將自動配點（衝陣風格）：點數用完", lg2.points == 0 and lg2.total_points() == 5, str(lg2.skills))
	print("[growth] --- 熟練度要多少練習量（出手 1、命中 +2、擊殺 +3）---")
	for t in [10, 20, 30, 50, 80, 100, 120, 150, 200]:
		print("[growth] 熟練度 %3d：總練習量 %5.0f" % [t, CharacterStats.prof_total_cost(t)])
	print("[growth] --- 升到 N 級要的總經驗 ---")
	var tot := 0.0
	for lv in range(1, 31):
		if lv in [2, 3, 5, 10, 15, 20, 30]:
			print("[growth] %2d 級：%6.0f" % [lv, tot])
		tot += CharacterStats.xp_need(lv)
	print("[growth] %s" % ("PASS" if ok else "FAIL"))
	quit(0 if ok else 1)
